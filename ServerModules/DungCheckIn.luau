--!strict
-- DungCheckIn (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG, chỉ chạy trong Studio (Edit) — bước 5.9
-- Chạy (thanh lệnh hoặc execute):
--   require(game.ServerStorage.ServerModules.DungCheckIn:Clone()).Dung()  -- dựng / dựng lại
--   require(game.ServerStorage.ServerModules.DungCheckIn:Clone()).Bo()    -- bỏ hết, trả gầm cầu về khối thô cũ
-- • Workspace/Khu1/CheckIn/<mã chỗ>: biển 📸 + vòng sáng chỗ đứng ("Vong", Client/CheckIn ẩn lúc chụp); HangMa có thêm 3 dây đèn lồng.
-- • Workspace/Khu1/DiemChucNang/Diem41: thay 2 trụ + tấm mái thô bằng vòm gạch (khối cũ cất ở ServerStorage/_Diem41Tho).
--   Vòm dọc vỉa hè, lòng rộng 8,8 studs: người đi bộ (LoiDiBoKhu1) đi xuyên giữa, không phải chạy lại DoLoiDiBo.
-- • Chạy lại DungKhu1.DungDiem() thì Diem41 về khối thô → chạy lại Dung().
-- Chỉ trụ vòm có va chạm. Đơn vị studs (1 stud = 0,28 m).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Dung = {}

local Y0 = 4 -- mặt đất
local TEN_CAT = "_Diem41Tho"

local function khoi(ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material, cha: Instance, hinh: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = vl
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if hinh then
		p.Shape = hinh
	end
	p.Parent = cha
	return p
end

-- ===================== BIỂN 📸 + VÒNG SÁNG =====================
local function bien(cho: any, cha: Instance)
	local nhin = Vector3.new(cho.dung.X - cho.bien.X, 0, cho.dung.Z - cho.bien.Z).Unit
	local cf = CFrame.lookAt(cho.bien, cho.bien + nhin)
	khoi("CotBien", Vector3.new(0.3, 5.2, 0.3), cf * CFrame.new(0, 2.6, 0), Color3.fromRGB(70, 74, 82), Enum.Material.Metal, cha)
	khoi("DeBien", Vector3.new(1.6, 0.25, 1.6), cf * CFrame.new(0, 0.12, 0), Color3.fromRGB(70, 74, 82), Enum.Material.Concrete, cha)
	local bang = khoi("BangBien", Vector3.new(3.6, 2.2, 0.2), cf * CFrame.new(0, 5.6, 0), cho.mau, Enum.Material.SmoothPlastic, cha)
	for _, mat in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local sg = Instance.new("SurfaceGui")
		sg.Face = mat
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 50
		sg.MaxDistance = 120
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(0.92, 0.9)
		t.Position = UDim2.fromScale(0.04, 0.05)
		t.Font = Enum.Font.GothamBold
		t.TextScaled = true
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Text = "📸\nCHECK-IN"
		t.Parent = sg
		sg.Parent = bang
	end
	-- vòng sáng phẳng ở chỗ đứng (trụ nằm ngang trục X → xoay 90° cho nằm bẹt)
	local vong = khoi("Vong", Vector3.new(0.08, 4.4, 4.4), CFrame.new(cho.dung + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		cho.mau:Lerp(Color3.new(1, 1, 1), 0.35), Enum.Material.Neon, cha, Enum.PartType.Cylinder)
	vong.Transparency = 0.45
end

-- ===================== DÂY ĐÈN LỒNG HÀNG MÃ =====================
local MAU_DEN = { Color3.fromRGB(205, 36, 30), Color3.fromRGB(214, 84, 28), Color3.fromRGB(222, 138, 44) }
local function dayDen(a: Vector3, b: Vector3, vong: number, soDen: number, lech: number, cha: Instance)
	local SO_DOAN = 8
	local function diem(t: number): Vector3
		return a:Lerp(b, t) - Vector3.new(0, 4 * vong * t * (1 - t), 0) -- dây võng hình parabol
	end
	for i = 1, SO_DOAN do
		local p, q = diem((i - 1) / SO_DOAN), diem(i / SO_DOAN)
		khoi("DayDen", Vector3.new(0.08, 0.08, (q - p).Magnitude), CFrame.lookAt((p + q) / 2, q), Color3.fromRGB(40, 40, 44), Enum.Material.SmoothPlastic, cha)
	end
	for i = 1, soDen do
		local p = diem((i - 0.5) / soDen)
		local mau = MAU_DEN[(i + lech) % #MAU_DEN + 1]
		khoi("DenLong", Vector3.new(1.9, 1.9, 1.9), CFrame.new(p - Vector3.new(0, 1.35, 0)), mau, Enum.Material.Neon, cha, Enum.PartType.Ball)
		khoi("TuaDen", Vector3.new(0.35, 1, 0.35), CFrame.new(p - Vector3.new(0, 2.7, 0)), Color3.fromRGB(240, 180, 50), Enum.Material.Fabric, cha)
	end
end

-- ===================== VÒM GẦM CẦU PHÙNG HƯNG =====================
-- khung tọa độ: +X dọc phố về phía bắc, −Z ra lòng đường, +Z vào nhà. Tâm = giữa vỉa hè chỗ Diem41.
local MAU_GACH = Color3.fromRGB(150, 118, 98)
local MAU_DA = Color3.fromRGB(190, 172, 146)
local function vom(cha: Instance)
	local goc = Vector3.new(-2415.9, Y0, -680.6)
	local cf = CFrame.lookAt(goc, goc + Vector3.new(-0.983, 0, -0.182))
	local DAY_MAI, DAI = 15.5, 26 -- đáy mái (y thật), chiều dài vòm
	local function dat(ten: string, x: number, y: number, z: number, kt: Vector3, mau: Color3, xoay: CFrame?, vl: Enum.Material?): Part
		return khoi(ten, kt, cf * CFrame.new(x, y - Y0, z) * (xoay or CFrame.identity), mau, vl or Enum.Material.Brick, cha)
	end
	-- cung vòm: nua = nửa khẩu độ, chan = độ cao chân cung, dinh = độ cao đỉnh; doc = true: mặt vòm nhìn ra đường, false: nhìn dọc phố
	local function cung(tamNgang: number, tamDoc: number, nua: number, chan: number, dinh: number, soDa: number, soCot: number, day: number, doc: boolean, lap: boolean)
		local cao = dinh - chan
		local r = (nua * nua + cao * cao) / (2 * cao)
		local yTam = dinh - r
		local gocNua = if cao >= nua then math.pi / 2 else math.asin(nua / r)
		local DAY_DA = 1.1
		local buoc = 2 * gocNua / soDa
		for i = 1, soDa do
			local g = -gocNua + (i - 0.5) * buoc
			local u, y = (r + DAY_DA / 2) * math.sin(g), yTam + (r + DAY_DA / 2) * math.cos(g)
			local kt = 2 * (r + DAY_DA) * math.tan(buoc / 2)
			if doc then
				dat("DaVom", tamNgang + u, y, tamDoc, Vector3.new(kt, DAY_DA, day + 0.3), MAU_DA:Lerp(MAU_GACH, if i % 2 == 0 then 0.25 else 0), CFrame.Angles(0, 0, -g), Enum.Material.Concrete)
			else
				dat("DaVom", tamDoc, y, tamNgang + u, Vector3.new(day + 0.3, DAY_DA, kt), MAU_DA:Lerp(MAU_GACH, if i % 2 == 0 then 0.25 else 0), CFrame.Angles(g, 0, 0), Enum.Material.Concrete)
			end
		end
		if not lap then
			return
		end
		-- lấp gạch từ lưng cung lên đáy mái
		local rong = 2 * nua / soCot
		for i = 1, soCot do
			local u = -nua + (i - 0.5) * rong
			local mep = math.min(math.abs(u) + rong / 2, r + DAY_DA - 0.01)
			local duoi = yTam + math.sqrt((r + DAY_DA) ^ 2 - mep * mep)
			local h = DAY_MAI - duoi
			if h > 0.05 then
				if doc then
					dat("GachVom", tamNgang + u, duoi + h / 2, tamDoc, Vector3.new(rong, h, day), MAU_GACH)
				else
					dat("GachVom", tamDoc, duoi + h / 2, tamNgang + u, Vector3.new(day, h, rong), MAU_GACH)
				end
			end
		end
	end
	local Z_NGOAI, Z_TRONG, DAY_TUONG = -3.7, 6.5, 1.4
	for _, z in { Z_NGOAI, Z_TRONG } do
		for _, x in { -11, 11 } do
			local tru = dat("TruVom", x, (Y0 + DAY_MAI) / 2, z, Vector3.new(4, DAY_MAI - Y0, DAY_TUONG), MAU_GACH)
			tru.CanCollide = true
			dat("ChanTru", x, Y0 + 0.6, z, Vector3.new(4.4, 1.2, DAY_TUONG + 0.4), MAU_DA, nil, Enum.Material.Concrete)
		end
		cung(0, z, 9, 10, 14.3, 9, 12, DAY_TUONG, true, true)
	end
	-- 4 gờ vòm bắc ngang lòng vòm, đều tì lên trụ (2 gờ ngoài cùng có lấp gạch)
	local tam = (Z_NGOAI + DAY_TUONG / 2 + Z_TRONG - DAY_TUONG / 2) / 2
	local nua = (Z_TRONG - Z_NGOAI - DAY_TUONG) / 2
	for _, x in { -12.2, -9.8, 9.8, 12.2 } do
		cung(tam, x, nua, 10, 10 + nua, 7, 6, 1.4, false, math.abs(x) > 12)
	end
	-- mái + gờ lan can
	local rongMai = Z_TRONG - Z_NGOAI + DAY_TUONG + 0.8
	local mai = dat("MatCau", 0, DAY_MAI + 0.7, tam, Vector3.new(DAI + 1, 1.4, rongMai), MAU_GACH:Lerp(Color3.new(0, 0, 0), 0.12))
	mai.CanCollide, mai.CanQuery = true, true
	for _, z in { tam - rongMai / 2 + 0.3, tam + rongMai / 2 - 0.3 } do
		dat("LanCanCau", 0, DAY_MAI + 2.1, z, Vector3.new(DAI + 1, 1.4, 0.6), MAU_DA, nil, Enum.Material.Concrete)
	end
	-- 4 đèn vàng treo dưới vòm (Neon), 2 đèn có ánh sáng thật
	for i, x in { -9, -3.5, 3.5, 9 } do
		local den = dat("DenVom", x, 13.2, tam, Vector3.new(0.9, 0.9, 0.9), Color3.fromRGB(255, 205, 120), nil, Enum.Material.Neon)
		den.Shape = Enum.PartType.Ball
		dat("DayTreo", x, 14.55, tam, Vector3.new(0.08, 1.9, 0.08), Color3.fromRGB(40, 40, 44), nil, Enum.Material.SmoothPlastic)
		if i == 1 or i == 4 then
			local l = Instance.new("PointLight")
			l.Color = Color3.fromRGB(255, 196, 120)
			l.Range = 18
			l.Brightness = 0.9
			l.Shadows = false
			l.Parent = den
		end
	end
end

-- ===================== CHẠY =====================
local function thuMucKhu(): Instance
	local khu = workspace:FindFirstChild("Khu1")
	assert(khu, "Chưa có Workspace/Khu1")
	return khu
end

function Dung.Dung(): string
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local CK = require((ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CheckInChung") :: ModuleScript):Clone()) :: any
	local khu = thuMucKhu()
	local cu = khu:FindFirstChild("CheckIn")
	if cu then
		cu:Destroy()
	end
	local thuMuc = Instance.new("Folder")
	thuMuc.Name = "CheckIn"
	for _, cho in CK.DS do
		local m = Instance.new("Model")
		m.Name = cho.ma
		bien(cho, m)
		if cho.ma == "HangMa" then
			-- từ mặt nhà dãy bắc sang mặt nhà dãy nam, đáy đèn cao hơn 11 studs so với lòng đường (xe buýt đi lọt)
			dayDen(Vector3.new(-1482, 19, -2073.5), Vector3.new(-1479.5, 19, -2016.8), 1.5, 7, 0, m)
			dayDen(Vector3.new(-1491, 19, -2069.3), Vector3.new(-1487.5, 19, -2016), 1.5, 7, 1, m)
			dayDen(Vector3.new(-1503, 19, -2069.3), Vector3.new(-1491.5, 19, -2016.5), 1.5, 7, 2, m)
		end
		m.Parent = thuMuc
	end
	thuMuc.Parent = khu

	-- vòm: cất khối thô lần đầu, các lần sau chỉ xóa khối vòm rồi dựng lại
	local diem = khu:FindFirstChild("DiemChucNang")
	local d41 = diem and diem:FindFirstChild("Diem41")
	assert(d41, "Không thấy DiemChucNang/Diem41")
	local cat = ServerStorage:FindFirstChild(TEN_CAT)
	local tho: { Instance } = {}
	for _, c in d41:GetChildren() do
		if c:IsA("BasePart") and c.Name ~= "Moc" then
			if (c.Name == "TruCau" or c.Name == "MatCau") and not d41:GetAttribute("VomGach") then
				table.insert(tho, c)
			else
				c:Destroy()
			end
		end
	end
	if #tho > 0 then
		if cat then
			cat:Destroy()
		end
		local f = Instance.new("Folder")
		f.Name = TEN_CAT
		for _, c in tho do
			c.Parent = f
		end
		f.Parent = ServerStorage
	end
	vom(d41)
	d41:SetAttribute("VomGach", true)
	local n = 0
	for _, g in { thuMuc :: Instance, d41 } do
		for _, c in g:GetDescendants() do
			if c:IsA("BasePart") then
				n += 1
			end
		end
	end
	return string.format("Đã dựng 3 chỗ check-in + vòm gầm cầu: %d khối", n)
end

function Dung.Bo(): string
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local khu = thuMucKhu()
	local cu = khu:FindFirstChild("CheckIn")
	if cu then
		cu:Destroy()
	end
	local diem = khu:FindFirstChild("DiemChucNang")
	local d41 = diem and diem:FindFirstChild("Diem41")
	local cat = ServerStorage:FindFirstChild(TEN_CAT)
	if d41 and cat then
		for _, c in d41:GetChildren() do
			if c:IsA("BasePart") and c.Name ~= "Moc" then
				c:Destroy()
			end
		end
		for _, c in cat:GetChildren() do
			c.Parent = d41
		end
		cat:Destroy()
		d41:SetAttribute("VomGach", nil)
	end
	return "Đã bỏ chỗ check-in, gầm cầu về khối thô"
end

return Dung
