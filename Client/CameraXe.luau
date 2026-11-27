--!strict
-- CameraXe (ModuleScript, StarterPlayerScripts/Client) — bước 3.2 (#44, #45, #83)
-- Camera khi lái xe, chạy trên máy người chơi (chỉ hiển thị, không ảnh hưởng tiền / luật).
--   • Góc PHỐ: sau xe, chạy nhanh thì lùi xa + cao hơn + góc nhìn rộng hơn.
--   • Góc NGÕ: vào ngõ thì hạ thấp, lại gần (thấy rõ 2 bên tường, lối rẽ). Phải ở trong ngõ ~1 giây mới đổi,
--     vừa đổi xong 2 giây sau mới được đổi lại (chống nhảy góc). Tắt được (CaiDat.TuDoiGocNgo).
--   • Mức "Góc nhìn" người chơi chọn: Tự động (phố / ngõ) · Gần · Xa (Gần / Xa không tự đổi theo ngõ).
--   • Đổi góc mượt (~0,6 giây). Nhà / cột che giữa xe và camera thì LÀM MỜ vật che (chỉ trên máy mình),
--     không giật camera vào sát xe; chạm sàn / dốc thì mới kéo camera lại gần.
--   • Phóng to / thu nhỏ: chụm 2 ngón (điện thoại), lăn chuột (máy tính), trong khoảng 0,7× – 1,4×.
--   • Xuống xe: camera trượt mượt ra sau lưng nhân vật rồi trả lại camera đi bộ mặc định của Roblox.
--   • Cảnh đặc biệt (làm ở các bước sau: ngồi trà đá 4.5, đổ xăng 3.3, gọi cửa / cầu thang 3.8):
--     CameraXe.VaoCanh(ten, hamLayCFrame) / CameraXe.RaCanh() — camera bay mượt tới góc của cảnh rồi quay lại.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local CameraXe = {}

type ThongSo = { xa: number, xaNhanh: number, cao: number, caoNhanh: number, fovThem: number, tamCao: number }
-- xa / cao: khoảng cách & độ cao camera so với xe (studs, 1 stud = 0,28 m) lúc đứng yên; "Nhanh" là lúc chạy tối đa
local THONG_SO: { [string]: ThongSo } = {
	Pho = { xa = 11, xaNhanh = 18, cao = 4.5, caoNhanh = 6.5, fovThem = 10, tamCao = 3.2 }, -- ≈ 3,1 → 5 m
	Ngo = { xa = 7.5, xaNhanh = 9.5, cao = 2.6, caoNhanh = 3.2, fovThem = 4, tamCao = 2.9 }, -- ≈ 2,1 → 2,7 m, thấp
	Gan = { xa = 8, xaNhanh = 10, cao = 3.4, caoNhanh = 4, fovThem = 6, tamCao = 3 },
	Xa = { xa = 17, xaNhanh = 24, cao = 6.5, caoNhanh = 8.5, fovThem = 12, tamCao = 3.4 },
}
local FOV_GOC = 70
local TG_VAO_NGO = 1.0 -- giây phải ở trong ngõ mới đổi sang góc ngõ
local TG_RA_NGO = 0.8 -- giây ra phố mới trả về góc phố
local TG_KHOA_DOI = 2.0 -- vừa đổi góc xong thì chờ chừng này mới được đổi lại
local DO_MUOT = 5 -- tốc độ đuổi theo thông số mới (≈ 95% sau 0,6 giây)
local DO_MO = 0.7 -- độ mờ của vật che (LocalTransparencyModifier, chỉ máy mình thấy)
local SO_VAT_MO_TOI_DA = 3
local ZOOM_MIN, ZOOM_MAX = 0.7, 1.4
local MUC = { "TuDong", "Gan", "Xa" }
local TEN_MUC = { TuDong = "Tự động", Gan = "Gần", Xa = "Xa" }

-- ========== TRẠNG THÁI ==========
CameraXe.muc = "TuDong" -- mức người chơi chọn
CameraXe.tuDoiNgo = true -- tự đổi sang góc ngõ (chỉ khi mức Tự động)
CameraXe.yaw = 0 -- góc camera đang dùng (đuổi theo hướng xe) — bản đồ nhỏ, chỉ đường dùng góc này
CameraXe.goc = "Pho" -- góc đang dùng: "Pho" / "Ngo" / "Gan" / "Xa"
CameraXe.zoom = 1
CameraXe.boQuaPhimO = false -- true: phím O đang dùng việc khác (công cụ thử "đơn thử" trong Studio) → O không thu nhỏ
CameraXe.boQuaChum = nil :: (() -> boolean)? -- trả true thì bỏ qua chụm 2 ngón (vd đang giữ cần lái)

local hoatDong = false
local lechNhin, tgTuLucVuot = 0, 99
local tgNgo, tgPho, tgDoiCuoi = 0, 0, -99
local hienTai: ThongSo = table.clone(THONG_SO.Pho) -- thông số đang dùng (trượt dần về thông số đích)
local loaiTru: { Instance } = {}
local thamSo = RaycastParams.new()
thamSo.FilterType = Enum.RaycastFilterType.Exclude
thamSo.RespectCanCollide = true
local dangMo: { [BasePart]: boolean } = {}
local canh: { ten: string, layCF: () -> (CFrame, number?) }? = nil
local tronCanh = 0 -- 0 = góc lái, 1 = góc cảnh đặc biệt
local zoomChum = 1

-- ========== LÀM MỜ VẬT CHE ==========
local function boMoHet()
	for p in dangMo do
		if p.Parent then
			p.LocalTransparencyModifier = 0
		end
	end
	table.clear(dangMo)
end

-- dò từ tâm nhìn tới camera: vật che đứng thì làm mờ, chạm sàn / dốc / quá nhiều vật thì trả về vị trí camera kéo gần
local function xuLyVatChe(tam: Vector3, viTriCam: Vector3): Vector3
	local moMoi: { [BasePart]: boolean } = {}
	local boQua = table.clone(loaiTru)
	local huong = viTriCam - tam
	local ketQua = viTriCam
	for _ = 1, SO_VAT_MO_TOI_DA + 1 do
		thamSo.FilterDescendantsInstances = boQua
		local va = workspace:Raycast(tam, huong, thamSo)
		if not va then
			break
		end
		local p = va.Instance
		local laSan = va.Normal.Y > 0.6 or not p:IsA("BasePart") or p:IsA("Terrain")
		if laSan or #boQua - #loaiTru >= SO_VAT_MO_TOI_DA then
			ketQua = tam + huong.Unit * math.max(2, va.Distance - 0.6)
			break
		end
		moMoi[p :: BasePart] = true
		table.insert(boQua, p)
	end
	for p in dangMo do
		if not moMoi[p] and p.Parent then
			p.LocalTransparencyModifier = 0
		end
	end
	for p in moMoi do
		p.LocalTransparencyModifier = DO_MO
	end
	dangMo = moMoi
	return ketQua
end

-- ========== ĐIỀU KHIỂN TỪ SCRIPT LÁI XE ==========
-- Bắt đầu lái: huong = hướng xe; dsLoaiTru = những thứ tia dò bỏ qua (nhân vật, xe…)
function CameraXe.BatDau(huong: number, dsLoaiTru: { Instance })
	hoatDong = true
	CameraXe.yaw = huong
	lechNhin, tgTuLucVuot = 0, 99
	tgNgo, tgPho, tgDoiCuoi = 0, 0, -99
	loaiTru = dsLoaiTru
	CameraXe.goc = if CameraXe.muc == "TuDong" then "Pho" else CameraXe.muc
	hienTai = table.clone(THONG_SO[CameraXe.goc])
end

-- dịch chuyển tức thời (công cụ thử): camera quay ngay về sau xe
function CameraXe.DatHuong(huong: number)
	CameraXe.yaw = huong
	lechNhin = 0
end

-- vuốt màn hình / kéo chuột phải: nhìn quanh (thả tay 1 giây thì tự quay về sau xe)
function CameraXe.Vuot(dx: number)
	lechNhin = math.clamp(lechNhin - dx * 0.008, -math.pi, math.pi)
	tgTuLucVuot = 0
end

-- đổi mức Góc nhìn: không truyền thì sang mức kế tiếp. Trả về tên hiển thị.
function CameraXe.DoiMuc(muc: string?): string
	local moi = muc
	if not moi or not TEN_MUC[moi] then
		local i = table.find(MUC, CameraXe.muc) or 1
		moi = MUC[i % #MUC + 1]
	end
	CameraXe.muc = moi :: string
	tgDoiCuoi = -99 -- đổi tay thì đổi ngay, không chờ khoá
	return TEN_MUC[CameraXe.muc]
end

function CameraXe.TenMuc(): string
	return TEN_MUC[CameraXe.muc] or ""
end

-- Mỗi khung hình khi đang lái.
--   viTriXe: điểm chạm đất của xe · huong: hướng xe · tiLeTocDo: |vận tốc| / tốc độ tối đa (0..1)
--   laNgo: xe đang ở đoạn ngõ (theo mạng lưới đường)
function CameraXe.CapNhat(dt: number, viTriXe: Vector3, huong: number, tiLeTocDo: number, laNgo: boolean)
	local cam = workspace.CurrentCamera
	if not (cam and hoatDong) then
		return
	end
	-- phím I / O giữ để phóng to / thu nhỏ (giống camera đi bộ của Roblox), khoảng 0,7× – 1,4×
	if not UserInputService:GetFocusedTextBox() then
		local vao = UserInputService:IsKeyDown(Enum.KeyCode.I)
		local ra = UserInputService:IsKeyDown(Enum.KeyCode.O) and not CameraXe.boQuaPhimO
		if vao ~= ra then
			CameraXe.zoom = math.clamp(CameraXe.zoom * (1 + (if vao then -1.2 else 1.2) * dt), ZOOM_MIN, ZOOM_MAX)
		end
	end
	cam.CameraType = Enum.CameraType.Scriptable

	-- 1) chọn góc (có chống nhảy góc)
	local dich = CameraXe.goc
	if CameraXe.muc ~= "TuDong" then
		dich = CameraXe.muc
	else
		if laNgo and CameraXe.tuDoiNgo then
			tgNgo, tgPho = tgNgo + dt, 0
		else
			tgPho, tgNgo = tgPho + dt, 0
		end
		local khoa = os.clock() - tgDoiCuoi < TG_KHOA_DOI
		if CameraXe.goc ~= "Ngo" and tgNgo >= TG_VAO_NGO and not khoa then
			dich = "Ngo"
		elseif CameraXe.goc ~= "Pho" and (CameraXe.goc ~= "Ngo" or (tgPho >= TG_RA_NGO and not khoa)) then
			dich = "Pho"
		end
	end
	if dich ~= CameraXe.goc then
		CameraXe.goc = dich
		tgDoiCuoi = os.clock()
	end

	-- 2) thông số trượt dần về góc đích (đổi góc mượt)
	local muc = THONG_SO[CameraXe.goc]
	local a = 1 - math.exp(-DO_MUOT * dt)
	for k, v in muc :: any do
		(hienTai :: any)[k] += (v - (hienTai :: any)[k]) * a
	end

	-- 3) hướng camera đuổi theo hướng xe; thả tay vuốt 1 giây thì góc nhìn quanh tự về 0
	local lech = (huong - CameraXe.yaw + math.pi) % (2 * math.pi) - math.pi
	CameraXe.yaw += lech * (1 - math.exp(-4 * dt))
	tgTuLucVuot += dt
	if tgTuLucVuot > 1 then
		lechNhin *= math.exp(-5 * dt)
	end

	-- 4) vị trí camera
	local t = math.clamp(tiLeTocDo, 0, 1)
	local z = CameraXe.zoom
	local xa = (hienTai.xa + (hienTai.xaNhanh - hienTai.xa) * t) * z
	local cao = (hienTai.cao + (hienTai.caoNhanh - hienTai.cao) * t) * (0.6 + 0.4 * z)
	local quay = CFrame.Angles(0, CameraXe.yaw + lechNhin, 0)
	local tamNhin = viTriXe + Vector3.new(0, hienTai.tamCao, 0)
	local viTriCam = tamNhin - quay.LookVector * xa + Vector3.new(0, cao, 0)
	viTriCam = xuLyVatChe(tamNhin, viTriCam)
	local cfLai = CFrame.lookAt(viTriCam, tamNhin + quay.LookVector * 6 + Vector3.new(0, 0.5, 0))
	local fov = FOV_GOC + hienTai.fovThem * t

	-- 5) cảnh đặc biệt (nếu có) phủ lên góc lái, chuyển mượt
	tronCanh += ((if canh then 1 else 0) - tronCanh) * (1 - math.exp(-6 * dt))
	if tronCanh > 0.001 and canh then
		local ok, cfCanh, fovCanh = pcall(canh.layCF)
		if ok and typeof(cfCanh) == "CFrame" then
			cfLai = cfLai:Lerp(cfCanh, tronCanh)
			fov += ((fovCanh or FOV_GOC) - fov) * tronCanh
		end
	end
	cam.CFrame = cfLai
	cam.FieldOfView = fov
end

-- Cảnh đặc biệt (dùng ở các bước sau): hamLayCFrame trả về CFrame camera (và FOV nếu muốn) mỗi khung hình
function CameraXe.VaoCanh(ten: string, hamLayCFrame: () -> (CFrame, number?))
	canh = { ten = ten, layCF = hamLayCFrame }
end
function CameraXe.RaCanh()
	canh = nil
end

-- Xuống xe: trượt camera ra sau lưng nhân vật trong ~0,5 giây rồi trả cho camera đi bộ mặc định của Roblox
local phienKetThuc = 0
function CameraXe.KetThuc(hrp: BasePart?)
	if not hoatDong then
		return
	end
	hoatDong = false
	boMoHet()
	canh, tronCanh = nil, 0
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	phienKetThuc += 1
	local phien = phienKetThuc
	local cfDau, fovDau = cam.CFrame, cam.FieldOfView
	local tg = 0
	local ketNoi: RBXScriptConnection? = nil
	ketNoi = RunService.RenderStepped:Connect(function(dt: number)
		tg += dt
		local x = math.clamp(tg / 0.5, 0, 1)
		local muot = x * x * (3 - 2 * x)
		if phien ~= phienKetThuc or hoatDong or not (hrp and hrp.Parent) or x >= 1 then
			if ketNoi then
				ketNoi:Disconnect()
			end
			if not hoatDong and phien == phienKetThuc then
				cam.FieldOfView = FOV_GOC
				cam.CameraType = Enum.CameraType.Custom -- camera đi bộ mặc định giữ hướng nhìn hiện tại
			end
			return
		end
		local h = hrp :: BasePart
		local sau = Vector3.new(h.CFrame.LookVector.X, 0, h.CFrame.LookVector.Z)
		sau = if sau.Magnitude > 0.01 then sau.Unit else Vector3.new(0, 0, -1)
		local dich = CFrame.lookAt(h.Position - sau * 11 + Vector3.new(0, 4, 0), h.Position + Vector3.new(0, 1.5, 0))
		cam.CFrame = cfDau:Lerp(dich, muot)
		cam.FieldOfView = fovDau + (FOV_GOC - fovDau) * muot
	end)
end

-- ========== PHÓNG TO / THU NHỎ ==========
UserInputService.InputChanged:Connect(function(input: InputObject, daXuLy: boolean)
	if hoatDong and not daXuLy and input.UserInputType == Enum.UserInputType.MouseWheel then
		CameraXe.zoom = math.clamp(CameraXe.zoom * (1 - input.Position.Z * 0.08), ZOOM_MIN, ZOOM_MAX)
	end
end)
UserInputService.TouchPinch:Connect(function(_, tiLe: number, _, trangThai: Enum.UserInputState, daXuLy: boolean)
	if not hoatDong or daXuLy or (CameraXe.boQuaChum and CameraXe.boQuaChum()) then
		return
	end
	if trangThai == Enum.UserInputState.Begin then
		zoomChum = CameraXe.zoom
	elseif tiLe > 0 then
		CameraXe.zoom = math.clamp(zoomChum / tiLe, ZOOM_MIN, ZOOM_MAX) -- chụm vào = xa ra, mở rộng = lại gần
	end
end)

-- dọn khi nhân vật mới xuất hiện (chết / hồi sinh)
Players.LocalPlayer.CharacterAdded:Connect(function()
	boMoHet()
end)

return CameraXe
