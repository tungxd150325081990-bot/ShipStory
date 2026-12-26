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
--   • Xoay nhìn quanh như lúc đi bộ (#162): giữ chuột phải kéo / vuốt nửa phải màn hình → xoay ngang trọn vòng + lên xuống.
--     Còn giữ tay hoặc xe đang dừng thì giữ nguyên góc; xe chạy và đã thả tay 1 giây thì camera từ từ về sau xe.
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
-- xoay nhìn quanh (#162): độ nhạy lấy đúng số của camera đi bộ mặc định Roblox (radian / điểm ảnh)
local NHAY_CHUOT = Vector2.new(0.008727, 0.00672)
local NHAY_CHAM = Vector2.new(0.01745, 0.01152)
local GOC_DOC_MIN, GOC_DOC_MAX = math.rad(-35), math.rad(75) -- góc camera so với phương ngang (âm = thấp, ngước lên nhìn nhà)
local TG_THA_TAY = 1.0 -- giây sau khi thả tay thì camera mới được về sau xe (#61)
local TG_CHAY_LAI = 0.3 -- xe dừng rồi chạy lại chừng này giây thì camera mới bắt đầu về
local TOC_DO_VE = 4 -- tốc độ về sau xe (≈ 95% sau 0,75 giây)
local TI_LE_DUNG = 0.02 -- dưới 2% tốc độ tối đa coi như xe đang dừng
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
local lechDoc = 0 -- góc xoay lên / xuống thêm so với góc chuẩn (dương = camera cao hơn, nhìn xuống)
local tgChay = 0 -- xe đã chạy liên tục được bao lâu
local khoaChuot = false -- đang giữ chuột phải để xoay (con trỏ đứng yên tại chỗ)
local chamNhin: InputObject? = nil -- ngón tay đang vuốt nhìn quanh
local tgChum = -99 -- lần cuối chụm 2 ngón (đang chụm thì không xoay)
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

-- ========== XOAY NHÌN QUANH (#162) ==========
-- Roblox chỉ báo chuột đi được bao xa (Delta) khi con trỏ bị khóa, nên giữ chuột phải thì khóa con trỏ tại chỗ, thả ra thì mở.
local function datKhoaChuot(khoa: boolean)
	if khoa == khoaChuot then
		return
	end
	khoaChuot = khoa
	UserInputService.MouseBehavior = if khoa then Enum.MouseBehavior.LockCurrentPosition else Enum.MouseBehavior.Default
end

-- người chơi còn đang giữ chuột phải / ngón tay chưa nhấc lên
local function dangGiuNhin(): boolean
	if khoaChuot and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		datKhoaChuot(false) -- phòng khi không nhận được sự kiện thả chuột (vd chuyển sang cửa sổ khác)
	end
	if chamNhin and (chamNhin.UserInputState == Enum.UserInputState.End or chamNhin.UserInputState == Enum.UserInputState.Cancel) then
		chamNhin = nil
	end
	return khoaChuot or chamNhin ~= nil
end

-- cài đặt "Độ nhạy chuột" và "Đảo chiều dọc" của người chơi trong menu Roblox
local function docCaiDatChuot(): (number, number)
	local nhay, dao = 1, 1
	pcall(function()
		local cd = UserSettings():GetService("UserGameSettings")
		nhay, dao = cd.MouseSensitivity, cd:GetCameraYInvertValue()
	end)
	return nhay, dao
end

-- ========== ĐIỀU KHIỂN TỪ SCRIPT LÁI XE ==========
-- Bắt đầu lái: huong = hướng xe; dsLoaiTru = những thứ tia dò bỏ qua (nhân vật, xe…)
function CameraXe.BatDau(huong: number, dsLoaiTru: { Instance })
	hoatDong = true
	CameraXe.yaw = huong
	lechNhin, lechDoc, tgTuLucVuot, tgChay = 0, 0, 99, 0
	chamNhin = nil
	tgNgo, tgPho, tgDoiCuoi = 0, 0, -99
	loaiTru = dsLoaiTru
	CameraXe.goc = if CameraXe.muc == "TuDong" then "Pho" else CameraXe.muc
	hienTai = table.clone(THONG_SO[CameraXe.goc])
end

-- dịch chuyển tức thời (công cụ thử): camera quay ngay về sau xe
function CameraXe.DatHuong(huong: number)
	CameraXe.yaw = huong
	lechNhin, lechDoc = 0, 0
end

-- vuốt màn hình / kéo chuột phải: xoay nhìn quanh cả ngang lẫn dọc như camera đi bộ (xe chạy + thả tay 1 giây thì tự về sau xe)
function CameraXe.Vuot(input: InputObject)
	if canh or os.clock() - tgChum < 0.15 then
		return -- đang ở cảnh đặc biệt (đổ xăng…) hoặc đang chụm 2 ngón phóng to
	end
	local laCham = input.UserInputType == Enum.UserInputType.Touch
	local nhay = if laCham then NHAY_CHAM else NHAY_CHUOT
	local nhayChuot, dao = docCaiDatChuot()
	if laCham then
		chamNhin = input
	else
		nhay *= nhayChuot
	end
	lechNhin = (lechNhin - input.Delta.X * nhay.X + math.pi) % (2 * math.pi) - math.pi
	-- giữ góc cộng dồn trong khoảng cho phép để kéo ngược lại là camera đi ngay, không bị "trễ"
	local gocChuan = math.atan2(hienTai.cao, hienTai.xa)
	lechDoc = math.clamp(lechDoc + input.Delta.Y * nhay.Y * dao, GOC_DOC_MIN - gocChuan, GOC_DOC_MAX - gocChuan)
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

	-- 3) hướng camera đuổi theo hướng xe; góc người chơi tự xoay: giữ nguyên khi còn giữ tay hoặc xe đang dừng,
	--    xe chạy và đã thả tay 1 giây thì từ từ về 0 (#61, #162)
	local lech = (huong - CameraXe.yaw + math.pi) % (2 * math.pi) - math.pi
	CameraXe.yaw += lech * (1 - math.exp(-4 * dt))
	tgTuLucVuot = if dangGiuNhin() then 0 else tgTuLucVuot + dt
	tgChay = if tiLeTocDo > TI_LE_DUNG then tgChay + dt else 0
	if tgTuLucVuot > TG_THA_TAY and tgChay > TG_CHAY_LAI then
		local giuLai = math.exp(-TOC_DO_VE * dt)
		lechNhin *= giuLai
		lechDoc *= giuLai
	end

	-- 4) vị trí camera
	local t = math.clamp(tiLeTocDo, 0, 1)
	local z = CameraXe.zoom
	local xa = (hienTai.xa + (hienTai.xaNhanh - hienTai.xa) * t) * z
	local cao = (hienTai.cao + (hienTai.caoNhanh - hienTai.cao) * t) * (0.6 + 0.4 * z)
	local quay = CFrame.Angles(0, CameraXe.yaw + lechNhin, 0)
	local tamNhin = viTriXe + Vector3.new(0, hienTai.tamCao, 0)
	-- camera đi trên mặt cầu quanh xe: chưa xoay dọc thì đúng bằng góc chuẩn (xa, cao) như trước
	local banKinh = math.sqrt(xa * xa + cao * cao)
	local gocDoc = math.clamp(math.atan2(cao, xa) + lechDoc, GOC_DOC_MIN, GOC_DOC_MAX)
	local viTriCam = tamNhin - quay.LookVector * (banKinh * math.cos(gocDoc)) + Vector3.new(0, banKinh * math.sin(gocDoc), 0)
	viTriCam = xuLyVatChe(tamNhin, viTriCam)
	-- bình thường nhìn hơi quá đầu xe; xoay dọc càng nhiều thì nhìn thẳng vào xe (giống camera đi bộ)
	local nhinTruoc = 1 - math.clamp(math.abs(lechDoc) / math.rad(25), 0, 1)
	local cfLai = CFrame.lookAt(viTriCam, tamNhin + (quay.LookVector * 6 + Vector3.new(0, 0.5, 0)) * nhinTruoc)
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
	datKhoaChuot(false)
	chamNhin = nil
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

-- ========== GIỮ CHUỘT PHẢI ĐỂ XOAY ==========
UserInputService.InputBegan:Connect(function(input: InputObject, daXuLy: boolean)
	if hoatDong and not daXuLy and input.UserInputType == Enum.UserInputType.MouseButton2 then
		datKhoaChuot(true)
	end
end)
UserInputService.InputEnded:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		datKhoaChuot(false)
	end
end)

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
	tgChum = os.clock()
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
