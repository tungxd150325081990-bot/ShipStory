--!strict
-- DiTrongNha (ModuleScript, StarterPlayerScripts/Client) — #106 (29/11/2026): đi bộ trong nhà tập thể dễ hơn
-- #107: sửa nút LÙI (đã thay ở #109) · #108: camera kiểu xe · #109: điều khiển kiểu lái xe (trái / phải = xoay người)
-- CHỈ ẢNH HƯỞNG MÁY MÌNH, chỉ khi ĐANG ĐI BỘ trong nhà tập thể (đứng trên hành lang / cầu thang / chiếu nghỉ):
--   • Điều khiển KIỂU LÁI XE (#109): tiến = đi về trước mặt, lùi = lùi chậm, trái / phải = xoay người
--     (đứng yên thì chỉ xoay, không bước ngang). Đang tiến thẳng trong hành lang / vế thang thì tự nắn thẳng lối đi.
--   • Camera (#108) GIỐNG LÚC LÁI XE: luôn ở SAU LƯNG nhân vật (≈ 2,2 m), xoay theo hướng nhân vật (cả lúc đứng yên);
--     vuốt nửa phải màn hình / giữ chuột phải kéo để nhìn quanh, thả tay 1 giây thì tự về sau lưng;
--     tường / sàn tầng trên che giữa nhân vật và camera thì LÀM MỜ (chỉ máy mình). Ra khỏi nhà / lên xe thì trả camera cũ.
-- Không gửi gì lên server; chỉ đổi hướng đi (Humanoid:Move) và góc camera.
-- #116: Ở NHÀ TRỌI (sân, hành lang, cầu thang ngoài trời) giữ điều khiển + camera thường của Roblox, chỉ thêm:
--   tường, trần, sàn tầng trên của nhà trọ che camera thì LÀM MỜ (LocalTransparencyModifier, chỉ máy mình).
--   Khối đã mờ từ 25% trở lên thì camera mặc định của Roblox không kéo camera vào sát người nữa.
--   (Không dùng DevCameraOcclusionMode = Invisicam vì máy người chơi không được đổi thuộc tính này.)
-- 5.6 Phần 4: trong 40 quán vào được (sàn Tag "SanQuan") cũng làm mờ tường / trần quán che camera như nhà trọ.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local nguoiChoi = Players.LocalPlayer
local DiTrongNha = {}

local GOC_BAT = math.cos(math.rad(30)) -- #112: người lệch lối đi dưới 30° thì tự nắn thẳng (trước 55°: xoay ở chiếu nghỉ bị kéo về)
local XOAY_CAM = 6 -- tốc độ camera đuổi theo hướng nhân vật (nhanh hơn camera xe một chút vì người xoay tại chỗ nhanh)
local CAM_XA = 8 -- studs sau lưng (≈ 2,2 m)
local CAM_CAO = 2.2 -- studs cao hơn tầm mắt
local NHIN_TRUOC = 4 -- nhìn tới điểm trước mặt nhân vật chừng này studs
local TG_VE_SAU = 1 -- thả tay vuốt 1 giây thì góc nhìn quanh tự về 0 (như lúc lái xe)
local DO_MO = 0.7 -- độ mờ vật che (LocalTransparencyModifier, chỉ máy mình thấy)
local SO_VAT_MO = 3

local thamSo = RaycastParams.new()
thamSo.FilterType = Enum.RaycastFilterType.Exclude
thamSo.RespectCanCollide = true -- bỏ qua bậc thang trang trí (không va chạm), chỉ lấy dốc vô hình bên dưới
thamSo.CollisionGroup = "NguoiChoi" -- #123: bỏ qua người chơi khác (không coi người khác là sàn / tường)

local VUNG_CHET = 0.2 -- cần lái đẩy dưới 20% theo 1 chiều thì coi như không đẩy chiều đó
local TOC_XOAY = math.rad(150) -- xoay người 150°/giây khi giữ trái / phải hết cỡ
local TOC_LUI = 0.5 -- lùi bằng nửa tốc độ đi
local CACH_TUONG_XOAY = 1.8 -- studs: đang xoay mà tường gần hơn thì lùi ra cho đủ chỗ xoay

local tatXoay = false -- đang tắt AutoRotate (người chỉ xoay theo phím trái / phải)
local yawGiu: number? = nil -- hướng người game đang giữ (#112)
local trongNha = false
-- camera kiểu xe
local camBat = false -- đang điều khiển camera (Scriptable)
local camYaw = 0
local lechNhin = 0 -- góc nhìn quanh do người chơi vuốt
local tgTuLucVuot = 99
local giuChuotPhai = false
local khoaChuot = false -- #162: đang khóa con trỏ tại chỗ (Roblox chỉ báo chuột dời bao xa khi con trỏ bị khóa)
local tgNgoai = 0
local dangMo: { [BasePart]: boolean } = {}
local thamSoCam = RaycastParams.new()
thamSoCam.FilterType = Enum.RaycastFilterType.Exclude
thamSoCam.RespectCanCollide = true

-- đang đứng trên gì của nhà tập thể? → (loại, khối)
--   "hanhLang" (sàn hành lang dài), "thang" (vế cầu thang), "nghi" (chiếu nghỉ / đầu cầu thang), nil = ngoài nhà
local function loaiSan(p: Instance): string?
	if p.Name == "HanhLang" and p:IsA("BasePart") then
		return if p.Size.X > 8 then "hanhLang" else "nghi" -- tấm ngắn = đầu cầu thang (nhà dựng trước #110)
	elseif p.Name == "CauThang" then
		return "thang"
	elseif p.Name == "ChieuNghi" then
		return "nghi"
	end
	return nil
end

-- #109: dò bằng khối cầu (bán kính 1 stud) để đứng sát mép sàn (trước cửa phòng, sát tường) vẫn nhận ra;
-- chạm khối khác của nhà (cửa, lan can, tường…) thì bỏ qua dò tiếp; mất sàn chốc lát (khe giữa 2 khối) vẫn giữ kết quả cũ 0,5 giây
local cuoiLoai: string?, cuoiKhoi: BasePart?, cuoiLuc = nil, nil, -math.huge
-- Sửa 11/12 (soát lại): dùng lại 1 bảng bỏ qua (không tạo bảng mới mỗi khung hình), chỉ gán lại bộ lọc khi bảng đổi
local boQuaDo: { Instance } = {}
local boNv: { Instance } = {}
local function dungTren(hrp: BasePart): (string?, BasePart?)
	local khu = workspace:FindFirstChild("Khu1")
	local nha = khu and khu:FindFirstChild("Nha")
	if not nha then
		return nil, nil
	end
	table.clear(boQuaDo)
	boQuaDo[1] = hrp.Parent :: Instance
	thamSo.FilterDescendantsInstances = boQuaDo
	local goc = hrp.Position
	for lan = 1, 6 do
		-- lượt đầu dò thẳng xuống bằng tia (đúng chỗ đang đứng); không trúng sàn thì dò bằng khối cầu (đứng sát mép sàn)
		local kq = if lan == 1 then workspace:Raycast(goc, Vector3.new(0, -6, 0), thamSo)
			else workspace:Spherecast(goc, 1, Vector3.new(0, -6, 0), thamSo)
		if not kq then
			if lan == 1 then
				continue
			end
			break
		end
		local p = kq.Instance
		local loai = loaiSan(p)
		if loai then
			cuoiLoai, cuoiKhoi, cuoiLuc = loai, p :: BasePart, os.clock()
			return loai, p :: BasePart
		end
		if not p:IsDescendantOf(nha) then
			if lan == 1 then
				continue -- tia chạm đất: thử lại bằng khối cầu
			end
			break -- chạm đất / vỉa hè ngoài nhà
		end
		if lan > 1 then
			table.insert(boQuaDo, p)
			thamSo.FilterDescendantsInstances = boQuaDo
		end
	end
	if cuoiKhoi and cuoiKhoi.Parent and os.clock() - cuoiLuc < 0.5 then
		return cuoiLoai, cuoiKhoi
	end
	return nil, nil
end

-- (1) điều khiển KIỂU LÁI XE (#109) — chạy SAU bộ điều khiển có sẵn của Roblox (ưu tiên Input) để ghi đè Humanoid:Move
--   • Tiến (W / đẩy cần lên): đi về phía trước mặt nhân vật. Lùi (S / kéo xuống): lùi chậm, vẫn quay mặt về trước.
--   • Trái / phải (A D / kéo ngang): XOAY người tại chỗ (đứng yên thì chỉ xoay, không bước ngang); vừa tiến vừa
--     kéo ngang thì vừa đi vừa rẽ như lái xe. Camera luôn ở sau lưng nên xoay người = xoay hướng nhìn.
--   • Đi thẳng hành lang / vế thang: đang tiến mà không rẽ, hướng lệch lối đi dưới 55° → tự nắn thẳng + kéo về giữa.
local function traXoay()
	yawGiu = nil
	if tatXoay then
		tatXoay = false
		local nv = nguoiChoi.Character
		local hum = nv and nv:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.AutoRotate = true
		end
	end
end

-- Sửa 11/12 (soát lại): ngoài nhà tập thể chỉ dò sàn 5 lần/giây (trước: tia + khối cầu mỗi khung hình kể cả ngoài đường);
-- đang trong nhà / vừa ra (camera kiểu xe còn bật, còn đang giữ hướng) thì vẫn dò mỗi khung hình như cũ
local NHIP_DO_NGOAI = 0.2
local demDoNgoai = NHIP_DO_NGOAI
local function nanHuongDi(dangLai: () -> boolean, dt: number)
	if dangLai() then
		traXoay()
		return
	end
	local nv = nguoiChoi.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hum or not hrp or hum.Sit or hum.Health <= 0 then
		return
	end
	if not (trongNha or camBat or tatXoay) then
		demDoNgoai += dt
		if demDoNgoai < NHIP_DO_NGOAI then
			return
		end
	end
	demDoNgoai = 0
	local loai, khoi = dungTren(hrp)
	trongNha = loai ~= nil
	if not khoi then
		if not camBat then
			traXoay() -- ra khỏi nhà hẳn (camera đã trả) thì trả lại xoay người mặc định
		end
		return
	end
	if not tatXoay then
		tatXoay = true
		hum.AutoRotate = false -- người chỉ xoay theo phím trái / phải
	end
	dt = math.min(dt, 0.05)
	-- phím / cần lái so với camera: x = phải, tien = lên
	local md = hum.MoveDirection
	local tien, re = 0, 0
	if md.Magnitude > 0.05 then
		local lvCam = workspace.CurrentCamera.CFrame.LookVector
		local nhap = CFrame.Angles(0, math.atan2(-lvCam.X, -lvCam.Z), 0):VectorToObjectSpace(md)
		tien, re = -nhap.Z, nhap.X
		if math.abs(tien) < VUNG_CHET then
			tien = 0
		end
		if math.abs(re) < VUNG_CHET then
			re = 0
		end
	end
	-- xoay người theo trái / phải (phải = góc giảm)
	local lv = hrp.CFrame.LookVector
	local yawThat = math.atan2(-lv.X, -lv.Z)
	-- #112: GIỮ hướng người theo hướng game đã chốt (yawGiu): cọ vào tường thì va chạm vật lý hay xoay người đi,
	-- nên mỗi khung hình đặt lại đúng hướng; chỉ phím trái / phải (hoặc nắn thẳng lối đi) mới đổi hướng
	local yaw = yawGiu or yawThat
	local yawMoi = yaw - math.clamp(re, -1, 1) * TOC_XOAY * dt
	local truoc = Vector3.new(-math.sin(yawMoi), 0, -math.cos(yawMoi))
	local huong = Vector3.zero
	-- đang rẽ mà phía trước sát tường / cửa thì chỉ xoay, không đẩy vào tường (đẩy vào tường thì va chạm giữ người lại, không xoay được)
	if tien > 0 and re ~= 0 then
		boNv[1] = nv :: Instance -- Sửa 11/12 (soát lại): dùng lại bảng
		thamSoCam.FilterDescendantsInstances = boNv
		local truocNow = Vector3.new(lv.X, 0, lv.Z).Unit
		if workspace:Raycast(hrp.Position, truocNow * 2.2, thamSoCam) then
			tien = 0
		end
	end
	if tien > 0 then
		huong = truoc * math.min(1, tien)
		-- nắn thẳng theo lối đi khi đang tiến mà không rẽ
		if loai ~= "nghi" and re == 0 then
			local truc: Vector3
			local ngang: Vector3
			if loai == "hanhLang" then
				truc, ngang = khoi.CFrame.RightVector, khoi.CFrame.ZVector
			else
				local l = khoi.CFrame.LookVector
				truc = Vector3.new(l.X, 0, l.Z).Unit
				ngang = khoi.CFrame.RightVector
			end
			local d = truoc:Dot(truc)
			if math.abs(d) >= GOC_BAT then
				local dich = truc * (if d > 0 then 1 else -1)
				-- người xoay dần cho thẳng lối đi
				local gocDich = math.atan2(-dich.X, -dich.Z)
				local lech = (gocDich - yawMoi + math.pi) % (2 * math.pi) - math.pi
				yawMoi += lech * (1 - math.exp(-8 * dt))
				local h = dich
				local lechNgang = (hrp.Position - khoi.Position):Dot(ngang)
				if math.abs(lechNgang) > 0.6 then
					h += -ngang * math.clamp(lechNgang * 0.35, -0.45, 0.45)
				end
				huong = Vector3.new(h.X, 0, h.Z).Unit * math.min(1, tien)
			end
		end
	elseif tien < 0 then
		huong = -truoc * math.min(1, -tien) * TOC_LUI -- lùi chậm, mặt vẫn nhìn về trước
	end
	yawGiu = yawMoi
	local lechThat = math.abs((yawMoi - yawThat + math.pi) % (2 * math.pi) - math.pi)
	if lechThat > 0.002 then
		-- #112: đang xoay mà sát tường (vd chiếu nghỉ hẹp) thì lùi nhẹ ra khỏi tường để xoay được
		-- (chạm tường thì va chạm vật lý xoay người về lại sát tường, giữ mãi không quay được)
		local dichRa = Vector3.zero
		if re ~= 0 then
			boNv[1] = nv :: Instance -- Sửa 11/12 (soát lại): dùng lại bảng
			thamSoCam.FilterDescendantsInstances = boNv
			local lvNgang = Vector3.new(lv.X, 0, lv.Z).Unit
			for _, h in { lvNgang, truoc } do
				local va = workspace:Raycast(hrp.Position, h * CACH_TUONG_XOAY, thamSoCam)
				if va then
					local ph = Vector3.new(va.Normal.X, 0, va.Normal.Z)
					if ph.Magnitude > 0.1 then
						dichRa += ph.Unit * (CACH_TUONG_XOAY - va.Distance)
					end
				end
			end
			if dichRa.Magnitude > 0.15 then
				dichRa = dichRa.Unit * 0.15 -- tối đa 0,15 stud mỗi khung hình cho mượt
			end
		end
		hrp.CFrame = CFrame.new(hrp.Position + dichRa) * CFrame.Angles(0, yawMoi, 0)
	end
	hum:Move(huong, false)
end

-- (2) camera kiểu xe khi đi trong nhà — chạy SAU camera có sẵn của Roblox
local function boMoHet()
	for p in dangMo do
		if p.Parent then
			p.LocalTransparencyModifier = 0
		end
	end
	table.clear(dangMo)
end

-- dò từ tầm mắt tới camera: tường / trần che thì làm mờ; chạm sàn / dốc thì kéo camera lại gần
local function xuLyVatChe(tam: Vector3, viTriCam: Vector3, nv: Model): Vector3
	local moMoi: { [BasePart]: boolean } = {}
	local boQua: { Instance } = { nv }
	local huong = viTriCam - tam
	local ketQua = viTriCam
	local soMo = 0
	for _ = 1, SO_VAT_MO + 4 do
		thamSoCam.FilterDescendantsInstances = boQua
		local va = workspace:Raycast(tam, huong, thamSoCam)
		if not va then
			break
		end
		local p = va.Instance
		if p:IsA("BasePart") and p.Transparency >= 0.99 then
			table.insert(boQua, p) -- vách chắn vô hình (lan can ẩn cầu thang, #112): bỏ qua, không tính
			continue
		end
		if va.Normal.Y > 0.6 or not p:IsA("BasePart") or p:IsA("Terrain") or soMo >= SO_VAT_MO then
			ketQua = tam + huong.Unit * math.max(2, va.Distance - 0.6)
			break
		end
		moMoi[p :: BasePart] = true
		soMo += 1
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

-- #162: giữ chuột phải thì khóa con trỏ để đọc được độ dời, thả ra / ra khỏi nhà / lên xe thì mở lại
local function datKhoaChuot(khoa: boolean)
	if khoa ~= khoaChuot then
		khoaChuot = khoa
		UserInputService.MouseBehavior = if khoa then Enum.MouseBehavior.LockCurrentPosition else Enum.MouseBehavior.Default
	end
end

local function tatCam(traCustom: boolean)
	if not camBat then
		return
	end
	camBat = false
	datKhoaChuot(false)
	boMoHet()
	traXoay()
	local cam = workspace.CurrentCamera
	if traCustom and cam then
		cam.CameraType = Enum.CameraType.Custom -- camera đi bộ có sẵn tính tiếp từ góc hiện tại
	end
end

local function gocNgang(v: Vector3): number
	return math.atan2(-v.X, -v.Z)
end

local function camTheoNguoi(dt: number, dangLai: () -> boolean)
	local cam = workspace.CurrentCamera
	local nv = nguoiChoi.Character
	local hum = nv and nv:FindFirstChildOfClass("Humanoid")
	local hrp = nv and nv:FindFirstChild("HumanoidRootPart") :: BasePart?
	if dangLai() then
		tatCam(false) -- đang lái: CameraXe lo camera
		return
	end
	if not (cam and nv and hum and hrp and hum.Health > 0) then
		tatCam(true)
		return
	end
	-- ra khỏi nhà phải quá 0,4 giây mới trả camera (khe giữa cầu thang / hành lang không làm camera giật)
	if trongNha then
		tgNgoai = 0
	else
		tgNgoai += dt
		if not camBat or tgNgoai > 0.4 then
			tatCam(true)
			return
		end
	end
	if cam.CameraType ~= Enum.CameraType.Custom and cam.CameraType ~= Enum.CameraType.Scriptable then
		return -- cảnh đặc biệt khác đang dùng camera
	end
	dt = math.min(dt, 0.05)
	if not camBat then
		-- vừa vào nhà: bắt đầu từ góc camera đang có, trượt mượt ra sau lưng
		camBat = true
		camYaw = gocNgang(cam.CFrame.LookVector)
		lechNhin, tgTuLucVuot = 0, 99
	end
	cam.CameraType = Enum.CameraType.Scriptable
	-- 1) hướng camera đuổi theo hướng nhân vật (giống camera xe đuổi theo hướng xe)
	local lv = hrp.CFrame.LookVector
	if Vector3.new(lv.X, 0, lv.Z).Magnitude > 0.05 then
		local lech = (gocNgang(lv) - camYaw + math.pi) % (2 * math.pi) - math.pi
		camYaw += lech * (1 - math.exp(-XOAY_CAM * dt))
	end
	if giuChuotPhai and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		giuChuotPhai = false -- phòng khi không nhận được sự kiện thả chuột (vd chuyển sang cửa sổ khác)
	end
	datKhoaChuot(giuChuotPhai)
	tgTuLucVuot = if giuChuotPhai then 0 else tgTuLucVuot + dt -- còn giữ chuột thì giữ nguyên góc (#162)
	if tgTuLucVuot > TG_VE_SAU then
		lechNhin *= math.exp(-5 * dt)
	end
	-- 2) vị trí: sau lưng, cao hơn tầm mắt một chút, nhìn hơi về phía trước
	local quay = CFrame.Angles(0, camYaw + lechNhin, 0)
	local tam = hrp.Position + Vector3.new(0, 1.6, 0)
	local viTri = tam - quay.LookVector * CAM_XA + Vector3.new(0, CAM_CAO, 0)
	viTri = xuLyVatChe(tam, viTri, nv)
	cam.CFrame = CFrame.lookAt(viTri, tam + quay.LookVector * NHIN_TRUOC)
end

function DiTrongNha.KhoiTao(dangLai: () -> boolean)
	-- vuốt nửa phải màn hình / giữ chuột phải kéo → nhìn quanh (thả tay 1 giây thì camera tự về sau lưng)
	UserInputService.InputBegan:Connect(function(input: InputObject, daXuLy: boolean)
		if not daXuLy and input.UserInputType == Enum.UserInputType.MouseButton2 then
			giuChuotPhai = true
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			giuChuotPhai = false
			datKhoaChuot(false)
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject, daXuLy: boolean)
		if not camBat then
			return
		end
		local keo = false
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			keo = giuChuotPhai
		elseif input.UserInputType == Enum.UserInputType.Touch and not daXuLy then
			keo = input.Position.X > workspace.CurrentCamera.ViewportSize.X * 0.5 -- nửa trái là cần đi bộ
		end
		if keo then
			lechNhin = math.clamp(lechNhin - input.Delta.X * 0.008, -math.pi, math.pi)
			tgTuLucVuot = 0
		end
	end)
	nguoiChoi.CharacterAdded:Connect(function()
		tatCam(true)
	end)
	RunService:BindToRenderStep("DiTrongNha_HuongDi", Enum.RenderPriority.Input.Value + 1, function(dt: number)
		nanHuongDi(dangLai, dt)
	end)
	-- #116: đang đi bộ trên bất kỳ khối nào của nhà trọ (Workspace/Khu1/NhaTro) → vật che camera của nhà trọ tự mờ
	local thamSoNT = RaycastParams.new()
	thamSoNT.FilterType = Enum.RaycastFilterType.Exclude
	thamSoNT.RespectCanCollide = true
	thamSoNT.CollisionGroup = "NguoiChoi" -- #123
	local thamSoMo = RaycastParams.new()
	thamSoMo.FilterType = Enum.RaycastFilterType.Exclude
	thamSoMo.RespectCanCollide = false -- làm mờ cả cửa, cửa sổ, biển số phòng (không va chạm) dán trên tường
	local SO_VAT_MO_NT = 6
	local demNT, oNhaTro = 0, false
	local nhaTro: Instance? = nil
	local daMo: { [BasePart]: boolean } = {}
	local function boMo(giu: { [BasePart]: boolean }?)
		for p in daMo do
			if not (giu and giu[p]) then
				p.LocalTransparencyModifier = 0
				daMo[p] = nil
			end
		end
	end
	-- độ xa camera người chơi đang chọn: nhớ lại lúc camera không bị vật che kéo vào (Roblox không cho đọc trực tiếp)
	local zoomNho = 15
	-- 4 lần / giây: có đang đứng trên nhà trọ không
	RunService.Heartbeat:Connect(function(dt: number)
		demNT += dt
		if demNT < 0.25 then
			return
		end
		demNT = 0
		local nv = nguoiChoi.Character
		local h = nv and nv:FindFirstChild("HumanoidRootPart")
		local khu = workspace:FindFirstChild("Khu1")
		local nt = khu and khu:FindFirstChild("NhaTro")
		local trong = false
		if nv and h and h:IsA("BasePart") and nt and not dangLai() then
			thamSoNT.FilterDescendantsInstances = { nv }
			local kq = workspace:Raycast(h.Position, Vector3.new(0, -8, 0), thamSoNT)
			trong = kq ~= nil and kq.Instance:IsDescendantOf(nt)
			-- 5.6 Phần 4: đứng trên sàn quán vào được (Tag "SanQuan") → làm mờ vỏ quán che camera như nhà trọ
			if not trong and kq and CollectionService:HasTag(kq.Instance, "SanQuan") and kq.Instance.Parent then
				trong, nt = true, kq.Instance.Parent
			end
		end
		oNhaTro, nhaTro = trong, nt
	end)
	-- mỗi khung hình (sau camera của Roblox): dò từ đầu nhân vật ra chỗ camera muốn đứng, làm mờ tối đa 3 khối nhà trọ che ở giữa
	RunService:BindToRenderStep("DiTrongNha_NhaTro", Enum.RenderPriority.Camera.Value + 2, function()
		local nt = nhaTro
		local nv = nguoiChoi.Character
		if not (oNhaTro and nt and nv) or camBat then
			if next(daMo) then
				boMo(nil)
			end
			return
		end
		local cam = workspace.CurrentCamera
		local tam = cam.Focus.Position
		local sau = -cam.CFrame.LookVector
		local d = (cam.CFrame.Position - tam).Magnitude
		zoomNho = math.max(zoomNho, d)
		-- ngay sau lưng camera có khối nhà trọ không? không có = camera đang đúng độ xa người chơi chọn (kể cả khi vừa thu nhỏ)
		thamSoMo.FilterDescendantsInstances = { nv }
		local sat = workspace:Raycast(tam, sau * (d + 1), thamSoMo)
		if not (sat and sat.Instance:IsDescendantOf(nt)) then
			zoomNho = math.clamp(d, 0.5, 40)
		end
		local huong = sau * (zoomNho + 0.5)
		local boQua: { Instance } = { nv }
		local moi: { [BasePart]: boolean } = {}
		for _ = 1, SO_VAT_MO_NT do
			thamSoMo.FilterDescendantsInstances = boQua
			local kq = workspace:Raycast(tam, huong, thamSoMo)
			if not kq or not kq.Instance:IsDescendantOf(nt) then
				break
			end
			local p = kq.Instance
			if p:IsA("BasePart") and p.Transparency < 0.99 then
				moi[p] = true
				daMo[p] = true
				p.LocalTransparencyModifier = DO_MO
			end
			table.insert(boQua, p)
		end
		boMo(moi)
	end)
	RunService:BindToRenderStep("DiTrongNha_Camera", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		camTheoNguoi(dt, dangLai)
	end)
end

return DiTrongNha
