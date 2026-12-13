--!strict
-- QuanTraDa (ModuleScript, ServerStorage/ServerModules) — bước 4.5 (#128): dựng 3 quán trà đá chém gió lúc mở server
-- (khối thô, không sửa place). Mỗi quán trên vỉa hè: bà chủ ngồi ghế đẩu sau tủ kính nhỏ (ấm trà, phích đá, hũ hướng
-- dương), 4 ghế nhựa thấp cho người chơi (sửa 13/12: trước 6 ghế sát nhau) xếp 1 hàng quay mặt ra phố + 2 bàn thấp, 2 khách NPC ngồi 2 đầu quay vào nói chuyện,
-- ô che + bóng đèn tối tự sáng (Tag "DenSap", máy người chơi bật / tắt như sạp chợ họp).
-- Người là Model riêng (Tag "NguoiDong", Attribute "Kieu" = "ChuQuanTra" | "KhachTra") — Client/GiaoThong cho cử động.
-- Ghế người chơi: Seat (CanTouch = false để không tự ngồi khi đi ngang; server gọi Seat:Sit), Tag "GheTraDa",
-- Attribute "Quan" (số điểm), "So" (1–4). Khối thô cũ của điểm (bàn, ghế, ô) bị ẩn đi.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DiemKhu1 = require(Shared:WaitForChild("DiemKhu1") :: ModuleScript) :: any
local N = require(Shared:WaitForChild("NangLuongChung") :: ModuleScript) :: any

local QuanTraDa = {}
export type Quan = { diem: number, ten: string, ghe: { Seat }, choMua: Vector3, F: CFrame }
QuanTraDa.DS = {} :: { [number]: Quan }

local thamSo = RaycastParams.new()
thamSo.FilterType = Enum.RaycastFilterType.Include
local function matDat(x: number, z: number): (number, string)
	local kq = workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -100, 0), thamSo)
	if kq then
		return kq.Position.Y, kq.Instance.Name
	end
	return 4, ""
end

local function khoi(m: Instance, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vaCham: boolean?, hinh: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = vaCham == true
	p.CanTouch = false
	p.CastShadow = false
	if hinh then
		p.Shape = hinh
	end
	p.Parent = m
	return p
end

-- người khối thô có khớp (giống hàng vá xe #126): 2 đùi, 2 cẳng, thân, đầu, 2 tay; H = độ cao hông lúc ngồi
local DA = Color3.fromRGB(214, 170, 130)
-- Sửa 13/12 (anh yêu cầu): khối chắn VÔ HÌNH để không đi xuyên bàn, tủ, người, cột ô. CanQuery = false nên
-- camera (Poppercam) và các tia dò của game bỏ qua → camera vẫn xoay / kéo như bình thường, không bị giật sát vào.
local function chan(m: Instance, kt: Vector3, cf: CFrame)
	local p = Instance.new("Part")
	p.Name = "VaCham"
	p.Size = kt
	p.CFrame = cf
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = m
end

local function nguoi(ten: string, F: CFrame, mauAo: Color3, mauQuan: Color3, H: number, kieu: string, toc: Color3?): Model
	local nm = Instance.new("Model")
	nm.Name = ten
	local f = math.sqrt(math.max(0, 1.69 - (1.3 - H) ^ 2))
	for k, x in { -0.38, 0.38 } do
		local hong = F * Vector3.new(x, H, 0)
		local goi = F * Vector3.new(x, 1.3, -f)
		khoi(nm, "Dui" .. k, Vector3.new(0.65, 1.3, 0.65), CFrame.lookAt((hong + goi) / 2, goi) * CFrame.Angles(-math.pi / 2, 0, 0), mauQuan)
		khoi(nm, "Cang" .. k, Vector3.new(0.6, 1.3, 0.6), F * CFrame.new(x, 0.65, -f), mauQuan)
	end
	khoi(nm, "Than", Vector3.new(1.5, 1.8, 0.8), F * CFrame.new(0, H + 0.9, 0), mauAo)
	khoi(nm, "Dau", Vector3.new(1.0, 1.0, 1.0), F * CFrame.new(0, H + 2.3, 0), DA)
	khoi(nm, "Tay1", Vector3.new(0.45, 1.4, 0.45), F * CFrame.new(-0.95, H + 0.9, 0), mauAo)
	khoi(nm, "Tay2", Vector3.new(0.45, 1.4, 0.45), F * CFrame.new(0.95, H + 0.9, 0), mauAo)
	if toc then -- tóc búi / tóc ngắn: 1 khối "Mu" theo đầu (client đặt theo đầu)
		khoi(nm, "Mu", Vector3.new(1.05, 0.35, 1.05), F * CFrame.new(0, H + 2.9, 0), toc)
	end
	nm:SetAttribute("GocNgoi", F)
	nm:SetAttribute("CaoHong", H)
	nm:SetAttribute("Kieu", kieu)
	nm.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	return nm
end

local MAU_GHE = { Color3.fromRGB(205, 40, 40), Color3.fromRGB(40, 110, 190) }
local NAU_TRA = Color3.fromRGB(150, 95, 45)

local function dungQuan(i: number, cha: Instance): Quan?
	local d = DiemKhu1.diem[i]
	if not d then
		return nil
	end
	local p = Vector2.new(d[6], d[7])
	local h = Vector2.new(d[8], d[9])
	if h.Magnitude < 0.01 then
		return nil
	end
	h = h.Unit
	-- đo vỉa hè: tường nhà phía sau (w) và mép bó vỉa phía trước (c)
	local y0 = matDat(p.X, p.Y)
	local w, c = 6, 6
	local kqT = workspace:Raycast(Vector3.new(p.X, y0 + 3, p.Y), Vector3.new(-h.X, 0, -h.Y) * 20, thamSo)
	if kqT then
		w = kqT.Distance
	end
	for k = 0, 16, 0.5 do
		local q = p + h * k
		local _, ten = matDat(q.X, q.Y)
		if ten ~= "" and not string.find(ten, "ViaHe", 1, true) and not string.find(ten, "NenLot", 1, true) then
			c = k
			break
		end
	end
	-- khung F: gốc giữa vỉa hè chỗ điểm, −Z quay ra phố
	local F = CFrame.lookAt(Vector3.new(p.X, y0, p.Y), Vector3.new(p.X + h.X, y0, p.Y + h.Y))
	local function tai(x: number, z: number, yaw: number?): CFrame
		local cf = F * CFrame.new(x, 0, z)
		local y = matDat(cf.X, cf.Z)
		return CFrame.new(cf.X, y, cf.Z) * F.Rotation * CFrame.Angles(0, yaw or 0, 0)
	end
	local m = Instance.new("Model")
	m.Name = "QuanTra" .. i
	m:SetAttribute("Diem", i)
	-- chiều sâu cần: bà chủ (sát tường) → tủ → hàng ghế → bàn thấp (sát bó vỉa) ≈ 6,4 studs
	local sau = w + c
	local zB = math.min(w - 0.9, 3.2) -- ghế đẩu bà chủ
	local zS = zB - 3.0 -- hàng ghế khách (quay mặt ra phố)
	-- Sửa 13/12 (anh góp ý khi thử): bàn lùi xa ghế ~2,3 studs (≈ 65 cm) để ống chân người ngồi không cắm vào bàn
	local zT = zS - 2.3 -- bàn thấp
	local baBenHong = sau < 6.8 -- vỉa hè hẹp: bà chủ + tủ ngồi ở đầu dãy, quay vào trong
	if baBenHong then
		zS = math.max(-c + 2.2, math.min(w - 1.0, 0.6))
		zT = zS - 2.3
	end
	zT = math.max(zT, -c + 0.6) -- bàn không lấn ra bó vỉa
	-- 4 ghế nhựa thấp của người chơi. Sửa 13/12: cách nhau 1,9 studs (≈ 53 cm, như ghế nhựa ngoài quán thật);
	-- trước 6 ghế cách 1,4 studs → vai người ngồi cạnh đè lên nhau, ghế đầu dãy sát khách NPC
	local ghe: { Seat } = {}
	local xs = { -3.8, -1.9, 1.9, 3.8 }
	for k, x in xs do
		local g = tai(x, zS)
		khoi(m, "ChanGhe", Vector3.new(1.15, 0.9, 1.15), g * CFrame.new(0, 0.45, 0), MAU_GHE[(k % 2) + 1], true)
		local s = Instance.new("Seat")
		s.Name = "GheKhach"
		s.Size = Vector3.new(1.3, 0.3, 1.3)
		s.CFrame = g * CFrame.new(0, 1.05, 0)
		s.Color = MAU_GHE[(k % 2) + 1]
		s.Material = Enum.Material.SmoothPlastic
		s.Anchored = true
		s.CanTouch = false -- không tự ngồi khi đi ngang; server gọi Sit khi người chơi giữ nút
		s.CastShadow = false
		s:SetAttribute("Quan", i)
		s:SetAttribute("So", k)
		s.Parent = m
		CollectionService:AddTag(s, "GheTraDa")
		table.insert(ghe, s)
	end
	-- 2 bàn thấp + cốc trà đá, đĩa hướng dương
	for _, x in { -2.8, 2.8 } do
		local b = tai(x, zT)
		khoi(m, "BanThap", Vector3.new(3.8, 0.15, 0.9), b * CFrame.new(0, 1.15, 0), Color3.fromRGB(165, 120, 75), true)
		khoi(m, "ChanBan", Vector3.new(3.4, 1.05, 0.65), b * CFrame.new(0, 0.55, 0), Color3.fromRGB(140, 100, 60), true)
		chan(m, Vector3.new(3.8, 3, 0.9), b * CFrame.new(0, 1.5, 0)) -- Sửa 13/12: không bước qua / đi xuyên bàn
		for k, dx in { -1.2, 0.1, 1.1 } do
			khoi(m, "Coc", Vector3.new(0.5, 0.32, 0.32), b * CFrame.new(dx, 1.47, (k % 2) * 0.16 - 0.08) * CFrame.Angles(0, 0, math.pi / 2), NAU_TRA, false, Enum.PartType.Cylinder).Transparency = 0.2
		end
		khoi(m, "DiaHat", Vector3.new(0.08, 0.7, 0.7), b * CFrame.new(-0.55, 1.26, 0.1) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(230, 230, 225), false, Enum.PartType.Cylinder)
		khoi(m, "HatHuongDuong", Vector3.new(0.14, 0.5, 0.5), b * CFrame.new(-0.55, 1.33, 0.1) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(70, 60, 50), false, Enum.PartType.Cylinder)
	end
	-- bà chủ quán + tủ kính nhỏ (ấm trà, phích đá to, hũ hướng dương, chồng cốc, biển bìa "TRÀ ĐÁ")
	local gocBa: CFrame, gocTu: CFrame
	local benBa = -1 -- vỉa hè hẹp: bà chủ ngồi đầu dãy bên trái (−1) hay bên phải (+1), khách NPC ngồi đầu kia
	if baBenHong then
		-- chọn đầu dãy không vướng nhà (mặt tiền nhà có chỗ nhô ra vỉa hè)
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Include
		op.FilterDescendantsInstances = thamSo.FilterDescendantsInstances
		local zN = math.min(zS - 0.5, w - 1.5) -- người ngồi quay ngang: lùi ra phía phố cho tay không chạm tường
		local function trong(x: number): boolean
			local cf = tai(x, zN)
			for _, ph in workspace:GetPartBoundsInBox(cf * CFrame.new(0, 2.2, 0), Vector3.new(3.2, 3.6, 2.0), op) do
				if ph.Name ~= "ViaHe" and ph.Name ~= "Duong" and ph.Name ~= "BoVia" and not string.find(ph.Name, "NenLot", 1, true) then
					return false
				end
			end
			return true
		end
		local xBa = -7.4
		for _, x in { -7.4, 7.4, -6.7, 6.7 } do
			if trong(x) then
				xBa = x
				break
			end
		end
		benBa = if xBa < 0 then -1 else 1
		gocBa = tai(xBa, zN, if benBa < 0 then -math.pi / 2 else math.pi / 2) -- đầu dãy, quay vào trong
		gocTu = gocBa * CFrame.new(0, 0, -1.35)
	else
		gocBa = tai(0, zB) -- sát tường, quay ra phố
		gocTu = gocBa * CFrame.new(0, 0, -1.35)
	end
	khoi(m, "GheDau", Vector3.new(1.0, 0.8, 1.0), gocBa * CFrame.new(0, 0.4, 0), Color3.fromRGB(40, 110, 190), true)
	local rongTu = if baBenHong then 1.7 else 2.6 -- vỉa hè hẹp: tủ nhỏ lại cho khỏi lấn vào tường
	khoi(m, "TuTra", Vector3.new(rongTu, 1.6, 1.0), gocTu * CFrame.new(0, 0.8, 0), Color3.fromRGB(120, 85, 55), true)
	chan(m, Vector3.new(math.max(rongTu, 1.4), 4.5, 2.6), gocBa * CFrame.new(0, 2.25, -0.65)) -- Sửa 13/12: cô chủ quán + ghế đẩu + tủ
	local kinh = khoi(m, "KinhTu", Vector3.new(rongTu - 0.2, 0.9, 0.05), gocTu * CFrame.new(0, 1.05, -0.53), Color3.fromRGB(200, 230, 240))
	kinh.Transparency = 0.6
	local k2 = rongTu / 2.6 -- dồn đồ trên tủ theo bề ngang tủ
	khoi(m, "Am", Vector3.new(0.6, 0.6, 0.6), gocTu * CFrame.new(-0.8 * k2, 1.9, 0), Color3.fromRGB(235, 225, 200), false, Enum.PartType.Ball)
	khoi(m, "VoiAm", Vector3.new(0.12, 0.12, 0.45), gocTu * CFrame.new(-0.8 * k2, 1.95, -0.4) * CFrame.Angles(math.rad(-30), 0, 0), Color3.fromRGB(235, 225, 200))
	khoi(m, "PhichDa", Vector3.new(1.0, 0.8, 0.8), gocTu * CFrame.new(0.1 * k2, 2.1, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(210, 50, 45), false, Enum.PartType.Cylinder)
	khoi(m, "HuHat", Vector3.new(0.6, 0.5, 0.5), gocTu * CFrame.new(0.95 * k2, 1.9, 0.1) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(220, 230, 235), false, Enum.PartType.Cylinder).Transparency = 0.3
	for k = 0, 3 do
		khoi(m, "ChongCoc", Vector3.new(0.3, 0.32, 0.32), gocTu * CFrame.new(0.95 * k2, 1.75 + k * 0.08, -0.35) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(240, 240, 235), false, Enum.PartType.Cylinder)
	end
	local bia = khoi(m, "BienTra", Vector3.new(math.min(1.6, rongTu - 0.2), 0.7, 0.06), gocTu * CFrame.new(0, 0.85, -0.56), Color3.fromRGB(196, 160, 110))
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.PixelsPerStud = 50
	sg.LightInfluence = 1
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.fromScale(1, 1)
	tl.BackgroundTransparency = 1
	tl.Text = "TRÀ ĐÁ"
	tl.TextScaled = true
	tl.Font = Enum.Font.GothamBlack
	tl.TextColor3 = Color3.fromRGB(150, 25, 25)
	tl.Parent = sg
	sg.Parent = bia
	local ba = nguoi("BaChuQuan", gocBa, Color3.fromRGB(150, 60, 90), Color3.fromRGB(40, 40, 45), 1.1, "ChuQuanTra", Color3.fromRGB(30, 25, 25))
	khoi(ba, "CamTay", Vector3.new(0.5, 0.45, 0.45), gocBa * CFrame.new(0.6, 2.0, -0.7), Color3.fromRGB(235, 225, 200), false, Enum.PartType.Ball) -- ấm trà trên tay
	ba.Parent = m
	CollectionService:AddTag(ba, "NguoiDong")
	-- 2 khách NPC ngồi 2 đầu dãy, quay vào nói chuyện (cầm cốc trà)
	local khach = {
		{ x = if baBenHong then 6.6 else -6.6, yaw = if baBenHong then math.pi / 2 else -math.pi / 2, ao = Color3.fromRGB(70, 110, 160) },
		{ x = 6.6, yaw = math.pi / 2, ao = Color3.fromRGB(225, 225, 230) },
	}
	if baBenHong then -- 2 khách ngồi đầu dãy bên kia, quay vào trong
		local x = -benBa * 6.6 -- sửa 13/12: 6,0 → 6,6 cho khỏi sát ghế người chơi
		local yaw = if benBa < 0 then math.pi / 2 else -math.pi / 2
		khach[1] = { x = x - benBa * 0.2, yaw = yaw - 0.4, ao = Color3.fromRGB(70, 110, 160) }
		khach[2] = { x = x, yaw = yaw + 0.4, ao = Color3.fromRGB(225, 225, 230) }
	end
	for k, kh in khach do
		local zk = if baBenHong then math.min(zS + (if k == 1 then -1.3 else 0.2), w - 1.5) else zS
		local g = tai(kh.x, zk, kh.yaw)
		khoi(m, "GheNpc", Vector3.new(1.15, 1.2, 1.15), g * CFrame.new(0, 0.6, 0), MAU_GHE[k], true)
		chan(m, Vector3.new(1.6, 4.5, 2.0), g * CFrame.new(0, 2.25, -0.3)) -- Sửa 13/12: khách NPC + ghế
		local nk = nguoi("KhachTra" .. k, g, kh.ao, Color3.fromRGB(50, 55, 65), 1.5, "KhachTra", if k == 1 then Color3.fromRGB(25, 25, 25) else nil)
		khoi(nk, "CamTay", Vector3.new(0.5, 0.32, 0.32), g * CFrame.new(0.6, 2.2, -0.8) * CFrame.Angles(0, 0, math.pi / 2), NAU_TRA, false, Enum.PartType.Cylinder)
		nk.Parent = m
		CollectionService:AddTag(nk, "NguoiDong")
	end
	-- ô che to + bóng đèn tối tự sáng
	local o = tai(0, (zS + zT) / 2)
	khoi(m, "CotO", Vector3.new(0.2, 7.2, 0.2), o * CFrame.new(0, 3.6, 0), Color3.fromRGB(220, 220, 220))
	chan(m, Vector3.new(0.6, 6, 0.6), o * CFrame.new(0, 3, 0)) -- Sửa 13/12: cột ô
	khoi(m, "O", Vector3.new(0.25, 10, 10), o * CFrame.new(0, 7.0, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(40, 120, 80), false, Enum.PartType.Cylinder)
	khoi(m, "O", Vector3.new(0.25, 5, 5), o * CFrame.new(0, 7.25, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(245, 245, 240), false, Enum.PartType.Cylinder)
	for _, dx in { -2.5, 2.5 } do
		khoi(m, "Day", Vector3.new(0.06, 0.6, 0.06), o * CFrame.new(dx, 6.5, 0), Color3.fromRGB(25, 25, 25))
		local bong = khoi(m, "BongDen", Vector3.new(0.5, 0.6, 0.5), o * CFrame.new(dx, 5.95, 0), Color3.fromRGB(200, 195, 170), false, Enum.PartType.Ball)
		CollectionService:AddTag(bong, "DenSap")
		local vung = khoi(m, "VungSang", Vector3.new(0.05, 8, 8), o * CFrame.new(dx, 0.1, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(255, 205, 130), false, Enum.PartType.Cylinder)
		vung.Transparency = 1
		vung.Material = Enum.Material.Neon
		CollectionService:AddTag(vung, "VungDenSap")
	end
	m.PrimaryPart = ghe[1]
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = cha
	return { diem = i, ten = d[3], ghe = ghe, choMua = (gocBa * CFrame.new(0, 0, -2.4)).Position, F = F }
end

function QuanTraDa.Dung()
	local khu = workspace:FindFirstChild("Khu1")
	local dsDat = {}
	if khu then
		for _, ten in { "Duong", "ViaHe", "BoVia", "NenLot" } do
			local f = khu:FindFirstChild(ten)
			if f then
				table.insert(dsDat, f)
			end
		end
		local nha = khu:FindFirstChild("Nha")
		if nha then
			table.insert(dsDat, nha)
		end
	end
	thamSo.FilterDescendantsInstances = dsDat
	-- ẩn khối thô cũ (bàn, ghế, ô) của các điểm quán trà đá + trạm sạc cạnh quán
	local diemCN = khu and khu:FindFirstChild("DiemChucNang")
	if diemCN then
		for _, ten in { "Diem25", "Diem26", "Diem37", "Diem38", "Diem39" } do
			local f = diemCN:FindFirstChild(ten, true)
			if f then
				for _, c in f:GetDescendants() do
					local laTramCu = (ten == "Diem25" or ten == "Diem26") -- #129: trạm sạc đã dời đi (Shared/TramXang.DOI_DOC_PHO)
					if laTramCu and (c:IsA("SurfaceGui") or c:IsA("BillboardGui")) then
						c.Enabled = false
					end
					if c:IsA("BasePart") and (laTramCu or c.Name == "BanThap" or c.Name == "GheNhua" or c.Name == "CotO" or c.Name == "OChe") then
						c.Transparency = 1
						c.CanCollide = false
						c.CanQuery = false
					end
				end
			end
		end
	end
	local cha = Instance.new("Folder")
	cha.Name = "QuanTraDa"
	for _, i in N.QUAN_TRA do
		local q = dungQuan(i, cha)
		if q then
			QuanTraDa.DS[i] = q
		end
	end
	cha.Parent = workspace
end

return QuanTraDa
