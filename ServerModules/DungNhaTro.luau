--!strict
-- DungNhaTro (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG BẢN ĐỒ, CHỈ CHẠY TRONG EDIT (#114)
-- Dựng khối thô NHÀ TRỌ + GARA mới ở bãi đất góc Hồng Hà – Trần Quang Khải (phương án A, chủ dự án chốt 30/11).
--   • Dãy nhà trọ 3 tầng hình chữ U ôm sân: hành lang nhìn ra sân, cửa phòng + biển số phòng trên khung cửa (không vào trong phòng).
--   • 2 cầu thang ngoài (đầu bắc + đầu nam của dãy sau), chiếu nghỉ nối thẳng vào hành lang tầng 2, tầng 3 (không có biển tầng, #117).
--   • Mái che để xe + ổ sạc gara, quầy cô chủ trọ, tường rào + cổng 2 làn, đường vào từ Trần Quang Khải.
--   • 15 điểm xuất hiện (SpawnLocation ẩn) rải khắp sân: vào game là đứng ở sân nhà trọ.
--   • Nhà xe (#118): chòi bác trông xe + chỗ đưa vé + 6 ô bày xe (thay vòng GARA hồng).
--   • Bảng hiệu trên cổng do DungKhu1.DungDiem dựng (điểm 35, loai "nhatro" trong Shared/DiemKhu1).
-- Chạy trong thanh lệnh Studio (chế độ Edit), xong thì lưu place:
--   require(game.ServerStorage.ServerModules.DungNhaTro:Clone()).Dung()
-- Khi dựng lại cả Khu 1: DungKhu1.Dung → DungNha → DungDiem → DungNhaTro.Dung.
-- Toạ độ trong khu đất (đơn vị studs): s chạy từ mép phố Trần Quang Khải vào trong (0 → S),
-- t chạy dọc phố từ phía Hồng Hà (0 → T). Chiều cao y là toạ độ thật trong game.

local DungNhaTro = {}

-- ===================== KHU ĐẤT =====================
-- 3 góc khu đất (đổi từ OpenStreetMap: x / 0,28 ; z = -y / 0,28)
local A1 = Vector3.new(2324, 0, 1139) -- góc giáp Trần Quang Khải, phía Hồng Hà
local A2 = Vector3.new(2447, 0, 1075) -- góc sâu trong, phía Hồng Hà
local ES = (A2 - A1).Unit -- trục s: từ phố vào trong
local ET = ES:Cross(Vector3.yAxis).Unit -- trục t: dọc phố
local S = 138.7 -- sâu ≈ 39 m
local T = 239.3 -- dài ≈ 67 m
local GOC = CFrame.fromMatrix(A1, ES, Vector3.yAxis, ET) -- x = s, y = y, z = t

local Y0 = 4.05 -- mặt sân (bằng mặt vỉa hè)
local TANG = 12 -- cao mỗi tầng ≈ 3,4 m
local SO_TANG = 3
local CAO_NHA = TANG * SO_TANG

-- cánh nhà (theo sơ đồ đã duyệt)
local SAU_PHONG = 22 -- chiều sâu dãy phòng ≈ 6,2 m
local HL = 8 -- bề rộng hành lang ≈ 2,2 m
local S_SAU = S - SAU_PHONG - HL -- 108,7: mép sân phía dãy sau (hành lang dãy sau từ S_SAU tới S_SAU + HL)
local T_BAC = SAU_PHONG + HL -- 30: mép sân phía cánh bắc
local T_NAM = T - SAU_PHONG - HL -- 209,3: mép sân phía cánh nam

-- cổng, quầy, mái che, gara
local CONG_T1, CONG_T2 = 104, 136 -- cổng 2 làn ≈ 9 m
local DUONG_VAO = 31 -- đường vào từ mép vỉa hè Trần Quang Khải tới cổng ≈ 8,7 m

-- màu
local MAU_TUONG = Color3.fromRGB(238, 222, 186) -- vàng kem kiểu nhà trọ Hà Nội
local MAU_TUONG_SAU = Color3.fromRGB(226, 208, 170)
local MAU_SAN = Color3.fromRGB(168, 166, 160)
local MAU_HANH_LANG = Color3.fromRGB(196, 186, 170)
local MAU_LAN_CAN = Color3.fromRGB(70, 92, 84)
local MAU_CUA = Color3.fromRGB(120, 78, 48)
local MAU_KINH = Color3.fromRGB(150, 190, 210)
local MAU_COT = Color3.fromRGB(220, 214, 200)
local MAU_RAO = Color3.fromRGB(214, 200, 170)

-- ===================== HÀM DỰNG KHỐI =====================
local function datChung(p: BasePart, ten: string, mau: Color3, vl: Enum.Material?, vaCham: boolean?)
	p.Name = ten
	p.Anchored = true
	p.Color = mau
	p.Material = vl or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CanCollide = vaCham ~= false
	p.CanTouch = false
	p.CastShadow = vaCham ~= false
end

-- hộp theo toạ độ khu đất: s1..s2, y1..y2 (thật), t1..t2
local function hop(cha: Instance, ten: string, s1: number, s2: number, y1: number, y2: number, t1: number, t2: number, mau: Color3, vl: Enum.Material?, vaCham: boolean?): Part
	local p = Instance.new("Part")
	datChung(p, ten, mau, vl, vaCham)
	p.Size = Vector3.new(math.max(math.abs(s2 - s1), 0.05), math.max(math.abs(y2 - y1), 0.05), math.max(math.abs(t2 - t1), 0.05))
	p.CFrame = GOC * CFrame.new((s1 + s2) / 2, (y1 + y2) / 2, (t1 + t2) / 2)
	p.Parent = cha
	return p
end

-- điểm thật từ toạ độ khu đất
local function diem(s: number, y: number, t: number): Vector3
	return GOC * Vector3.new(s, y, t)
end
local HUONG_S = ES -- vào trong
local HUONG_T = ET -- dọc phố về phía nam

-- tấm dốc chạy dọc trục t: mặt trên đi qua (tA, yA) và (tB, yB), rộng s1..s2, dày 1
local function doc(cha: Instance, ten: string, s1: number, s2: number, tA: number, yA: number, tB: number, yB: number, mau: Color3, vaCham: boolean, caoThem: number?, day: number?): Part
	local t1, y1, t2, y2 = tA, yA, tB, yB
	if t1 > t2 then
		t1, y1, t2, y2 = tB, yB, tA, yA
	end
	local dai = math.sqrt((t2 - t1) ^ 2 + (y2 - y1) ^ 2)
	local goc = -math.atan2(y2 - y1, t2 - t1) -- xoay quanh trục s: đầu t lớn nâng lên khi y2 > y1
	local d = day or 1
	local p = Instance.new("Part")
	datChung(p, ten, mau, Enum.Material.Concrete, vaCham)
	p.Size = Vector3.new(math.abs(s2 - s1), d, dai)
	p.CFrame = GOC * CFrame.new((s1 + s2) / 2, (y1 + y2) / 2, (t1 + t2) / 2) * CFrame.Angles(goc, 0, 0) * CFrame.new(0, (caoThem or 0) - d / 2, 0)
	p.Parent = cha
	return p
end

local function nhanNoi(p: BasePart, chu: string, cao: number)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Nhan"
	bb.Size = UDim2.fromOffset(200, 36)
	bb.StudsOffset = Vector3.new(0, cao, 0)
	bb.MaxDistance = 90
	bb.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	t.BackgroundTransparency = 0.25
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = chu
	t.Parent = bb
	local bo = Instance.new("UICorner")
	bo.CornerRadius = UDim.new(0, 10)
	bo.Parent = t
	local dem = Instance.new("UIPadding")
	dem.PaddingLeft, dem.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	dem.PaddingTop, dem.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4)
	dem.Parent = t
	bb.Parent = p
end

-- tấm phẳng dán lên mặt tường: tâm `tam` (thật), quay mặt trước ra `ra`
local function tamTuong(cha: Instance, ten: string, tam: Vector3, ra: Vector3, rong: number, cao: number, day: number, mau: Color3, vl: Enum.Material?): Part
	local p = Instance.new("Part")
	datChung(p, ten, mau, vl, false)
	p.CastShadow = false
	p.CanQuery = true -- #116: để camera trong nhà trọ dò thấy và làm mờ khi cửa / cửa sổ / biển che nhân vật
	p.Size = Vector3.new(rong, cao, day)
	p.CFrame = CFrame.lookAt(tam, tam + ra)
	p.Parent = cha
	return p
end

local function chuLenMat(p: BasePart, chu: string, mauChu: Color3, ppS: number)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppS
	sg.MaxDistance = 80
	sg.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(0.9, 0.8)
	t.Position = UDim2.fromScale(0.05, 0.1)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.TextColor3 = mauChu
	t.Text = chu
	t.Parent = sg
	sg.Parent = p
end

-- người khối thô (giống người bán xe), chân chạm đất tại `goc`, nhìn theo LookVector của goc
local function nguoi(cha: Instance, ten: string, goc: CFrame, mauAo: Color3)
	local m = Instance.new("Model")
	m.Name = ten
	local da = Color3.fromRGB(234, 192, 150)
	local quan = Color3.fromRGB(60, 50, 60)
	local function k(tenP: string, kt: Vector3, cf: CFrame, mau: Color3)
		local p = Instance.new("Part")
		datChung(p, tenP, mau, nil, false)
		p.CanQuery = false
		p.Size = kt
		p.CFrame = cf
		p.Parent = m
	end
	k("ChanTrai", Vector3.new(0.9, 2.2, 0.9), goc * CFrame.new(-0.5, 1.1, 0), quan)
	k("ChanPhai", Vector3.new(0.9, 2.2, 0.9), goc * CFrame.new(0.5, 1.1, 0), quan)
	k("Than", Vector3.new(2, 2.2, 1), goc * CFrame.new(0, 3.3, 0), mauAo)
	k("TayTrai", Vector3.new(0.8, 2.1, 0.8), goc * CFrame.new(-1.4, 3.3, 0), mauAo)
	k("TayPhai", Vector3.new(0.8, 2.1, 0.8), goc * CFrame.new(1.4, 3.3, 0), mauAo)
	k("Dau", Vector3.new(1.3, 1.3, 1.3), goc * CFrame.new(0, 5.05, 0), da)
	k("Toc", Vector3.new(1.4, 0.9, 1.4), goc * CFrame.new(0, 5.5, 0.12), Color3.fromRGB(35, 30, 28))
	m.Parent = cha
end

-- ===================== CÁC PHẦN CỦA NHÀ TRỌ =====================
-- Sân + đường vào
local function dungSan(cha: Instance)
	hop(cha, "SanNhaTro", 0, S, Y0 - 1, Y0, 0, T, MAU_SAN, Enum.Material.Concrete)
	hop(cha, "DuongVaoNhaTro", -DUONG_VAO, 0.5, Y0 - 1, Y0 + 0.01, CONG_T1, CONG_T2, Color3.fromRGB(70, 72, 76), Enum.Material.Asphalt)
	-- vạch giữa 2 làn đường vào (vẽ nét đứt)
	for s = -DUONG_VAO + 2, 30, 6 do
		hop(cha, "VachDuongVao", s, s + 3, Y0 + 0.01, Y0 + 0.03, (CONG_T1 + CONG_T2) / 2 - 0.25, (CONG_T1 + CONG_T2) / 2 + 0.25, Color3.fromRGB(235, 235, 235), nil, false)
	end
end

-- Tường rào + cổng (mặt giáp Trần Quang Khải, s = 0)
local function dungRao(cha: Instance)
	local CAO_RAO = 7 -- ≈ 2 m
	hop(cha, "TuongRao", 0, 1, Y0, Y0 + CAO_RAO, SAU_PHONG, CONG_T1 - 1, MAU_RAO, Enum.Material.Plaster)
	hop(cha, "TuongRao", 0, 1, Y0, Y0 + CAO_RAO, CONG_T2 + 1, T - SAU_PHONG, MAU_RAO, Enum.Material.Plaster)
	-- 2 trụ cổng + dầm cổng (bảng hiệu "NHÀ TRỌ + GARA" do DungDiem gắn ngay trên dầm)
	for _, t in { CONG_T1 - 1, CONG_T2 + 1 } do
		hop(cha, "TruCong", -0.5, 1.5, Y0, Y0 + 17.5, t - 1, t + 1, Color3.fromRGB(150, 70, 55), Enum.Material.Brick)
	end
	hop(cha, "DamCong", -0.3, 1.3, Y0 + 9.4, Y0 + 10.8, CONG_T1 - 2, CONG_T2 + 2, Color3.fromRGB(150, 70, 55), Enum.Material.Brick)
end

-- Cửa phòng + cửa sổ + số phòng trên mặt hành lang của một dãy
-- p0, p1: toạ độ (s, t) 2 đầu đoạn mặt tường phía hành lang; ra: hướng ra hành lang (thật); soPhong: số phòng trên đoạn
local demPhong = 0
local function dungCuaPhong(cha: Instance, p0: Vector2, p1: Vector2, ra: Vector3, soPhong: number, batDau: number)
	local doc = (p1 - p0)
	local dai = doc.Magnitude
	local rongPhong = dai / soPhong
	for tang = 1, SO_TANG do
		local y = Y0 + (tang - 1) * TANG
		for i = 1, soPhong do
			local a = p0 + doc.Unit * (rongPhong * (i - 1))
			local cua2 = a + doc.Unit * 4.5
			local so2 = a + doc.Unit * 11.5
			local cua = diem(cua2.X, y + 3.6, cua2.Y) + ra * 0.15
			local p = tamTuong(cha, "CuaPhong", cua, ra, 4, 7.2, 0.3, MAU_CUA, Enum.Material.Wood)
			p:SetAttribute("SoPhong", tang * 100 + batDau + i - 1)
			-- biển số phòng gắn trên khung cửa (nền kem chữ tối, giống biển số phòng nhà tập thể)
			local bien = tamTuong(cha, "BienSoPhong", diem(cua2.X, y + 8.1, cua2.Y) + ra * 0.1, ra, 2.4, 0.95, 0.12, Color3.fromRGB(240, 232, 210))
			chuLenMat(bien, string.format("%d%02d", tang, batDau + i - 1), Color3.fromRGB(45, 40, 38), 50)
			local cs = diem(so2.X, y + 5, so2.Y) + ra * 0.12
			tamTuong(cha, "CuaSo", cs, ra, 5, 3.6, 0.2, MAU_KINH, Enum.Material.Glass)
			demPhong += 1
		end
	end
end

-- cửa sổ trên mặt ngoài (nhìn ra phố)
local function dungCuaSoNgoai(cha: Instance, p0: Vector2, p1: Vector2, ra: Vector3, so: number)
	local doc = (p1 - p0)
	for tang = 1, SO_TANG do
		local y = Y0 + (tang - 1) * TANG + 6
		for i = 1, so do
			local q = p0 + doc * ((i - 0.5) / so)
			tamTuong(cha, "CuaSoNgoai", diem(q.X, y, q.Y) + ra * 0.12, ra, 4.5, 4, 0.2, MAU_KINH, Enum.Material.Glass)
		end
	end
end

-- 3 dãy phòng (khối đặc), hành lang tầng 2, 3, mái hành lang, cột, lan can
local function dungDayPhong(cha: Instance)
	local cao = Y0 + CAO_NHA
	-- khối dãy phòng
	hop(cha, "DayPhongBac", 0, S_SAU + HL, Y0, cao, 0, SAU_PHONG, MAU_TUONG, Enum.Material.Plaster)
	hop(cha, "DayPhongSau", S_SAU + HL, S, Y0, cao, 0, T, MAU_TUONG_SAU, Enum.Material.Plaster)
	hop(cha, "DayPhongNam", 0, S_SAU + HL, Y0, cao, T - SAU_PHONG, T, MAU_TUONG, Enum.Material.Plaster)
	-- tường chắn mái (bao quanh mái bằng)
	hop(cha, "TuongMai", 0, S, cao, cao + 2, 0, 0.8, MAU_TUONG_SAU, Enum.Material.Plaster)
	hop(cha, "TuongMai", 0, S, cao, cao + 2, T - 0.8, T, MAU_TUONG_SAU, Enum.Material.Plaster)
	hop(cha, "TuongMai", S - 0.8, S, cao, cao + 2, 0, T, MAU_TUONG_SAU, Enum.Material.Plaster)
	hop(cha, "TuongMai", 0, 0.8, cao, cao + 2, 0, SAU_PHONG, MAU_TUONG_SAU, Enum.Material.Plaster)
	hop(cha, "TuongMai", 0, 0.8, cao, cao + 2, T - SAU_PHONG, T, MAU_TUONG_SAU, Enum.Material.Plaster)
	-- sàn hành lang tầng 2, 3 + mái hành lang (sàn dãy sau phủ luôn 2 góc)
	for tang = 2, SO_TANG + 1 do
		local y = Y0 + (tang - 1) * TANG
		local ten = if tang <= SO_TANG then "SanHanhLangNhaTro" else "MaiHanhLang"
		hop(cha, ten, 0, S_SAU, y - 1, y, SAU_PHONG, T_BAC, MAU_HANH_LANG, Enum.Material.Concrete)
		hop(cha, ten, S_SAU, S_SAU + HL, y - 1, y, SAU_PHONG, T - SAU_PHONG, MAU_HANH_LANG, Enum.Material.Concrete)
		hop(cha, ten, 0, S_SAU, y - 1, y, T_NAM, T - SAU_PHONG, MAU_HANH_LANG, Enum.Material.Concrete)
	end
	-- nền hành lang tầng 1 (lát gạch, chỉ là lớp màu mỏng)
	hop(cha, "NenHanhLang", 0.8, S_SAU, Y0, Y0 + 0.02, SAU_PHONG, T_BAC, MAU_HANH_LANG, Enum.Material.Slate, false)
	hop(cha, "NenHanhLang", S_SAU, S_SAU + HL, Y0, Y0 + 0.02, SAU_PHONG, T - SAU_PHONG, MAU_HANH_LANG, Enum.Material.Slate, false)
	hop(cha, "NenHanhLang", 0.8, S_SAU, Y0, Y0 + 0.02, T_NAM, T - SAU_PHONG, MAU_HANH_LANG, Enum.Material.Slate, false)

	-- cột mép hành lang (đặt trong mép sàn, không lấn ra sân / cầu thang)
	local function cot(s: number, t: number)
		hop(cha, "CotHanhLang", s - 0.5, s + 0.5, Y0, Y0 + CAO_NHA, t - 0.5, t + 0.5, MAU_COT, Enum.Material.Concrete)
	end
	for _, s in { 1.3, 19, 37, 55, 73, 91 } do
		cot(s, T_BAC - 0.5)
		cot(s, T_NAM + 0.5)
	end
	for _, t in { T_BAC - 0.5, 52, 77, 104, 120, 136, 162, 187, T_NAM + 0.5 } do
		cot(S_SAU + 0.5, t)
	end

	-- lan can tầng 2, 3 và mái (để trống chỗ chiếu nghỉ cầu thang nối vào)
	local CAO_LC = 3.4
	local function lanCanT(y: number, s1: number, s2: number, t: number)
		hop(cha, "LanCanNhaTro", s1, s2, y, y + CAO_LC, t - 0.2, t + 0.2, MAU_LAN_CAN, Enum.Material.Metal)
	end
	local function lanCanS(y: number, t1: number, t2: number)
		if t2 - t1 > 0.5 then
			hop(cha, "LanCanNhaTro", S_SAU, S_SAU + 0.4, y, y + CAO_LC, t1, t2, MAU_LAN_CAN, Enum.Material.Metal)
		end
	end
	for tang = 2, SO_TANG + 1 do
		local y = Y0 + (tang - 1) * TANG
		lanCanT(y, 0, S_SAU, T_BAC - 0.2)
		lanCanT(y, 0, S_SAU, T_NAM + 0.2)
		-- đầu hành lang phía phố (s = 0): chắn để khỏi rơi xuống tường rào
		hop(cha, "LanCanNhaTro", 0, 0.4, y, y + CAO_LC, SAU_PHONG, T_BAC, MAU_LAN_CAN, Enum.Material.Metal)
		hop(cha, "LanCanNhaTro", 0, 0.4, y, y + CAO_LC, T_NAM, T - SAU_PHONG, MAU_LAN_CAN, Enum.Material.Metal)
		-- dãy sau: chừa lối chiếu nghỉ
		local ho: { { number } } = {}
		if tang == 2 then
			ho = { { 60, 68 }, { T - 68, T - 60 } }
		elseif tang == 3 then
			ho = { { 88, 96 }, { T - 96, T - 88 } }
		end
		local tDau = T_BAC
		for _, h in ho do
			lanCanS(y, tDau, h[1])
			tDau = h[2]
		end
		lanCanS(y, tDau, T_NAM)
	end

	-- cửa phòng: cánh bắc 6 phòng, dãy sau 10 phòng, cánh nam 6 phòng → 22 phòng mỗi tầng
	dungCuaPhong(cha, Vector2.new(1, SAU_PHONG), Vector2.new(S_SAU, SAU_PHONG), HUONG_T, 6, 1)
	dungCuaPhong(cha, Vector2.new(S_SAU + HL, T_BAC), Vector2.new(S_SAU + HL, T_NAM), -HUONG_S, 10, 7)
	dungCuaPhong(cha, Vector2.new(S_SAU, T - SAU_PHONG), Vector2.new(1, T - SAU_PHONG), -HUONG_T, 6, 17)
	-- cửa sổ mặt ngoài: phía Hồng Hà (t = 0), phía nam (t = T), mặt sau (s = S), 2 đầu hồi giáp phố (s = 0)
	dungCuaSoNgoai(cha, Vector2.new(0, 0), Vector2.new(S, 0), -HUONG_T, 8)
	dungCuaSoNgoai(cha, Vector2.new(S, T), Vector2.new(0, T), HUONG_T, 8)
	dungCuaSoNgoai(cha, Vector2.new(S, 0), Vector2.new(S, T), HUONG_S, 12)
	dungCuaSoNgoai(cha, Vector2.new(0, 0), Vector2.new(0, SAU_PHONG), -HUONG_S, 1)
	dungCuaSoNgoai(cha, Vector2.new(0, T - SAU_PHONG), Vector2.new(0, T), -HUONG_S, 1)
end

-- Cầu thang ngoài: 2 vế thẳng nối chiếu nghỉ tầng 2, tầng 3 (dựa lưng vào mép hành lang dãy sau)
-- chieu = 1: đi lên theo chiều t tăng (đầu bắc); -1: theo chiều t giảm (đầu nam)
local function dungCauThang(cha: Instance, tBatDau: number, chieu: number)
	local s1, s2 = S_SAU - 8, S_SAU -- rộng 8 studs ≈ 2,2 m
	local VE, NGHI = 20, 8 -- mỗi vế dài 20 studs (dốc ≈ 31°), chiếu nghỉ 8 studs
	local function t(d: number): number
		return tBatDau + chieu * d
	end
	local SO_BAC = 8
	for ve = 0, SO_TANG - 2 do
		local yA = Y0 + ve * TANG
		local yB = yA + TANG
		local dA = ve * (VE + NGHI)
		local dB = dA + VE
		local buoc = VE / SO_BAC
		local cao = TANG / SO_BAC
		-- mặt dốc va chạm (ẩn). Sửa 14/12 (anh thử trên điện thoại: chân lún vào bậc): trước dốc đi qua góc trong
		--   chân các bậc nên nhân vật lún tới 1 bậc (1,5 stud). Nay dốc đi qua MŨI các bậc (lùi 1 bậc ra chân thang,
		--   nhô 0,05) → chân luôn đặt trên mặt bậc, không lún
		local m = doc(cha, "CauThangNhaTro", s1, s2, t(dA - buoc), yA, t(dB - buoc), yB, Color3.new(1, 1, 1), true, 0.05)
		m.Transparency = 1
		m.CastShadow = false
		-- bậc nhìn thấy: Sửa 14/12 CÓ va chạm (trước không va chạm → đi xuyên vào khối bậc từ gầm / bên cạnh).
		--   Dốc ẩn luôn cao hơn mặt bậc nên đi lên / xuống vẫn êm, không vấp bậc
		for k = 1, SO_BAC do
			local tk1, tk2 = t(dA + (k - 1) * buoc), t(dA + k * buoc)
			hop(cha, "BacThang", s1, s2, (if ve == 0 then Y0 else yA - 1), yA + k * cao, math.min(tk1, tk2), math.max(tk1, tk2), Color3.fromRGB(184, 176, 164), Enum.Material.Concrete)
		end
		-- lan can 2 bên vế thang (va chạm, đi theo dốc): phía sân + phía hành lang
		--   cao thêm 1 bậc (từ góc trong chân bậc lên 3,4 + 1,5) để vẫn cao 3,4 stud tính từ mũi bậc chỗ chân đặt
		doc(cha, "LanCanThang", s1, s1 + 0.4, t(dA), yA, t(dB), yB, MAU_LAN_CAN, true, 3.4 + cao, 3.4 + cao)
		doc(cha, "LanCanThang", s2 - 0.4, s2, t(dA), yA, t(dB), yB, MAU_LAN_CAN, true, 3.4 + cao, 3.4 + cao)
		-- chiếu nghỉ nối vào hành lang tầng trên
		local n1, n2 = t(dB), t(dB + NGHI)
		local tMin, tMax = math.min(n1, n2), math.max(n1, n2)
		hop(cha, "ChieuNghiNhaTro", s1, s2, yB - 1, yB, tMin, tMax, MAU_HANH_LANG, Enum.Material.Concrete)
		hop(cha, "LanCanNhaTro", s1, s1 + 0.4, yB, yB + 3.4, tMin, tMax, MAU_LAN_CAN, Enum.Material.Metal)
		if ve == SO_TANG - 2 then
			-- chiếu nghỉ trên cùng: chắn đầu cuối
			local tc = t(dB + NGHI)
			hop(cha, "LanCanNhaTro", s1, s2, yB, yB + 3.4, tc - 0.2, tc + 0.2, MAU_LAN_CAN, Enum.Material.Metal)
		end
		-- (#117: bỏ biển "TẦNG n" ở chiếu nghỉ: nhà trọ chỉ 3 tầng, lên là biết, số phòng đã có số tầng)
	end
end

-- Mái che để xe + ổ sạc gara (sát cánh bắc)
local function dungMaiChe(cha: Instance)
	local s1, s2, t1, t2 = 16, 96, 32, 52 -- chừa ≈ 1 m với cầu thang đầu bắc
	local yMai = Y0 + 10
	for _, s in { s1 + 1, (s1 + s2) / 2, s2 - 1 } do
		for _, t in { t1 + 1, t2 - 1 } do
			hop(cha, "CotMaiChe", s - 0.5, s + 0.5, Y0, yMai, t - 0.5, t + 0.5, Color3.fromRGB(90, 96, 104), Enum.Material.Metal)
		end
	end
	local mai = hop(cha, "MaiCheXe", s1 - 1, s2 + 1, yMai, yMai + 0.5, t1 - 1, t2 + 1, Color3.fromRGB(64, 110, 160), Enum.Material.CorrodedMetal)
	nhanNoi(mai, "Chỗ để xe · sạc xe điện", 3)
	-- vạch ô đỗ
	for s = s1, s2, 6 do
		hop(cha, "VachDoXe", s - 0.15, s + 0.15, Y0, Y0 + 0.02, t1 + 2, t2 - 1, Color3.fromRGB(240, 240, 240), nil, false)
	end
	-- ổ sạc: trụ xanh sát phía cánh bắc, có đèn Neon
	for _, s in { 25, 37, 49, 64, 76, 88 } do
		hop(cha, "TruSacGara", s - 0.6, s + 0.6, Y0, Y0 + 3.6, t1 - 0.2, t1 + 0.6, Color3.fromRGB(40, 170, 110), Enum.Material.SmoothPlastic)
		hop(cha, "DenSac", s - 0.4, s + 0.4, Y0 + 2.8, Y0 + 3.2, t1 + 0.6, t1 + 0.7, Color3.fromRGB(120, 255, 170), Enum.Material.Neon, false)
	end
end

-- Quầy cô chủ trọ (cạnh cổng, quay ra sân)
local function dungQuay(cha: Instance)
	local s1, s2, t1, t2 = 8, 24, 70, 96
	local yMai = Y0 + 9
	local MAU = Color3.fromRGB(196, 92, 82)
	hop(cha, "TuongQuay", s1, s1 + 1, Y0, yMai, t1, t2, MAU_TUONG, Enum.Material.Plaster)
	hop(cha, "TuongQuay", s1, s2, Y0, yMai, t1, t1 + 1, MAU_TUONG, Enum.Material.Plaster)
	hop(cha, "TuongQuay", s1, s2, Y0, yMai, t2 - 1, t2, MAU_TUONG, Enum.Material.Plaster)
	hop(cha, "MaiQuay", s1 - 1, s2 + 1.5, yMai, yMai + 0.6, t1 - 1, t2 + 1, MAU, Enum.Material.SmoothPlastic)
	local quay = hop(cha, "QuayChuTro", s2 - 2.4, s2 - 0.6, Y0, Y0 + 3.2, t1 + 5, t2 - 5, Color3.fromRGB(150, 110, 70), Enum.Material.Wood)
	hop(cha, "MatQuay", s2 - 2.6, s2 - 0.4, Y0 + 3.2, Y0 + 3.4, t1 + 4.8, t2 - 4.8, Color3.fromRGB(235, 230, 220), nil, false)
	local tg = (t1 + t2) / 2
	nguoi(cha, "CoChuTro", CFrame.lookAt(diem(s2 - 5, Y0, tg), diem(s2 + 5, Y0, tg)), Color3.fromRGB(214, 112, 150))
	nhanNoi(quay, "Cô chủ trọ", 6.5)
end

-- Nhà xe (#118): chòi bác trông xe sát đầu tây mái che + chỗ đứng đưa vé + 6 ô bày xe trong sân.
-- Gara là danh sách trên màn hình (#86); đứng ở chỗ đưa vé bấm "🎫 Đưa vé lấy xe" thì xe của MÌNH hiện ra ở 6 ô bày xe
-- (chỉ máy mình thấy, Client/CuaHangXe tự dựng từ ReplicatedStorage/MauXeGara), camera quay ra xem để chọn.
local NHA_XE = {
	choi = { 4, 14, 38, 50 }, -- s1, s2, t1, t2 của chòi
	choDung = { 9, 55 }, -- chỗ đứng đưa vé (trước ô cửa chòi)
	tBay = 62, -- hàng bày xe
	sBay = { 30, 42, 54, 66, 78, 90 },
	cam = { 60, 9.5, 88 }, -- chỗ camera nhìn hàng xe (s, cao hơn sân, t)
}
local function dungNhaXe(cha: Instance)
	local f = Instance.new("Folder")
	f.Name = "NhaXe"
	f.Parent = cha
	local c = NHA_XE.choi
	local s1, s2, t1, t2 = c[1], c[2], c[3], c[4]
	local yMai = Y0 + 8.5
	local MAU_CHOI = Color3.fromRGB(70, 120, 90)
	-- tường 3 phía, phía sân (t = t2) có ô cửa sổ + bệ
	hop(f, "TuongChoi", s1, s1 + 0.6, Y0, yMai, t1, t2, MAU_CHOI, Enum.Material.SmoothPlastic)
	hop(f, "TuongChoi", s2 - 0.6, s2, Y0, yMai, t1, t2, MAU_CHOI, Enum.Material.SmoothPlastic)
	hop(f, "TuongChoi", s1, s2, Y0, yMai, t1, t1 + 0.6, MAU_CHOI, Enum.Material.SmoothPlastic)
	hop(f, "TuongChoi", s1, s2, Y0, Y0 + 3.4, t2 - 0.6, t2, MAU_CHOI, Enum.Material.SmoothPlastic)
	hop(f, "TuongChoi", s1, s2, Y0 + 7.2, yMai, t2 - 0.6, t2, MAU_CHOI, Enum.Material.SmoothPlastic)
	hop(f, "BeCuaSo", s1 + 0.6, s2 - 0.6, Y0 + 3.4, Y0 + 3.6, t2 - 0.8, t2 + 0.6, Color3.fromRGB(150, 110, 70), Enum.Material.Wood)
	hop(f, "MaiChoi", s1 - 0.8, s2 + 0.8, yMai, yMai + 0.5, t1 - 0.8, t2 + 1.4, Color3.fromRGB(196, 92, 82), Enum.Material.SmoothPlastic)
	-- biển "TRÔNG XE" trên ô cửa
	local bien = tamTuong(f, "BienTrongXe", diem((s1 + s2) / 2, Y0 + 7.85, t2 + 0.1), HUONG_T, 6, 1.1, 0.15, Color3.fromRGB(245, 230, 120))
	chuLenMat(bien, "TRÔNG XE", Color3.fromRGB(40, 40, 40), 40)
	-- bác trông xe ngồi trong chòi nhìn ra sân (khối thô, áo xanh, mũ vải; không đồng phục, không phù hiệu)
	local tg = (s1 + s2) / 2
	nguoi(f, "BacTrongXe", CFrame.lookAt(diem(tg, Y0, t2 - 3), diem(tg, Y0, t2 + 5)), Color3.fromRGB(60, 110, 160))
	local muNon = Instance.new("Part")
	datChung(muNon, "MuBac", Color3.fromRGB(120, 140, 90), nil, false)
	muNon.CanQuery = false
	muNon.Shape = Enum.PartType.Cylinder
	muNon.Size = Vector3.new(0.5, 1.8, 1.8)
	muNon.CFrame = CFrame.new(diem(tg, Y0 + 5.9, t2 - 3)) * CFrame.Angles(0, 0, math.rad(90))
	muNon.Parent = f:FindFirstChild("BacTrongXe") or f
	-- chỗ đứng đưa vé: vạch vàng trên sân + mốc ẩn (CuaHangXe đọc vị trí gara ở đây; LookVector = hướng ra sân)
	local d = NHA_XE.choDung
	local pDung = diem(d[1], Y0, d[2])
	hop(f, "VachDuaVe", d[1] - 2.5, d[1] + 2.5, Y0, Y0 + 0.02, d[2] - 2, d[2] + 2, Color3.fromRGB(245, 200, 40), nil, false).Transparency = 0.35
	local moc = Instance.new("Part")
	datChung(moc, "ChoLayXe", Color3.new(1, 1, 1), nil, false)
	moc.CanQuery = false
	moc.Transparency = 1
	moc.Size = Vector3.new(1, 0.1, 1)
	moc.CFrame = CFrame.lookAt(pDung + Vector3.new(0, 0.05, 0), pDung + Vector3.new(0, 0.05, 0) + HUONG_T)
	moc.Parent = f
	nhanNoi(bien, "Bác trông xe · đổi xe", 4)
	-- 6 ô bày xe (mốc ẩn, xe quay chéo 35° ra phía camera)
	for i, sb in NHA_XE.sBay do
		local p = diem(sb, Y0, NHA_XE.tBay)
		local o = Instance.new("Part")
		datChung(o, "ChoBayXe" .. i, Color3.new(1, 1, 1), nil, false)
		o.CanQuery = false
		o.Transparency = 1
		o.Size = Vector3.new(1, 0.1, 1)
		o.CFrame = CFrame.lookAt(p, p + HUONG_T) * CFrame.Angles(0, math.rad(-35), 0)
		o.Parent = f
	end
	local cp = diem(NHA_XE.cam[1], Y0 + NHA_XE.cam[2], NHA_XE.cam[3])
	local nhin = diem(NHA_XE.cam[1], Y0 + 2, NHA_XE.tBay)
	local cam = Instance.new("Part")
	datChung(cam, "CamNhaXe", Color3.new(1, 1, 1), nil, false)
	cam.CanQuery = false
	cam.Transparency = 1
	cam.Size = Vector3.new(0.5, 0.5, 0.5)
	cam.CFrame = CFrame.lookAt(cp, nhin)
	cam.Parent = f
end

-- Điểm xuất hiện: SpawnLocation ẩn, không va chạm, quay mặt về phía cổng
local DIEM_XUAT_HIEN = {
	{ 48, 80 }, { 66, 80 }, { 84, 80 }, -- #118: lùi khỏi hàng bày xe của nhà xe (t = 62)
	{ 48, 94 }, { 66, 94 }, { 84, 94 },
	{ 62, 120 }, { 80, 120 }, { 96, 120 },
	{ 48, 156 }, { 66, 156 }, { 84, 156 },
	{ 48, 174 }, { 66, 174 }, { 84, 174 },
}
local function dungXuatHien(cha: Instance): number
	local cong = diem(0, Y0, (CONG_T1 + CONG_T2) / 2)
	for i, d in DIEM_XUAT_HIEN do
		local sp = Instance.new("SpawnLocation")
		datChung(sp, "XuatHien" .. i, Color3.new(1, 1, 1), nil, false)
		sp.CanQuery = false
		sp.CastShadow = false
		sp.Transparency = 1
		sp.Size = Vector3.new(5, 0.2, 5)
		local p = diem(d[1], Y0 + 0.1, d[2])
		sp.CFrame = CFrame.lookAt(p, Vector3.new(cong.X, p.Y, cong.Z))
		sp.Neutral = true
		sp.Duration = 0 -- không hiện khiên bảo vệ
		sp.AllowTeamChangeOnTouch = false
		sp.Enabled = true
		local decal = sp:FindFirstChildOfClass("Decal")
		if decal then
			decal:Destroy()
		end
		sp.Parent = cha
	end
	return #DIEM_XUAT_HIEN
end

-- ===================== CHẠY =====================
-- Trả về toạ độ cổng (giữa 2 trụ, trên mặt rào) + hướng ra phố: dùng cho điểm 35 trong Shared/DiemKhu1
function DungNhaTro.DiemCong(): (Vector3, Vector3)
	return diem(0, 0, (CONG_T1 + CONG_T2) / 2), -ES
end

function DungNhaTro.Dung(): string
	local khu = workspace:FindFirstChild("Khu1")
	assert(khu, "Chưa có Workspace/Khu1: chạy DungKhu1.Dung() trước")
	local cu = khu:FindFirstChild("NhaTro")
	if cu then
		cu:Destroy()
	end
	-- bỏ điểm xuất hiện cũ ở bờ Hồ Gươm (SpawnLocation mặc định đặt thẳng trong Workspace)
	for _, c in workspace:GetChildren() do
		if c:IsA("SpawnLocation") then
			c:Destroy()
		end
	end
	local m = Instance.new("Model")
	m.Name = "NhaTro"
	m:SetAttribute("Ten", "Nhà trọ + gara (nhà của người chơi)")
	m:SetAttribute("DiaChi", "Góc Hồng Hà – Trần Quang Khải")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic -- cả khối nhà tải về cùng lúc (không bị thiếu tường khi mới vào)
	demPhong = 0
	local phan: { (Instance) -> () } = { dungSan, dungRao, dungDayPhong, function(c)
		dungCauThang(c, 40, 1)
	end, function(c)
		dungCauThang(c, T - 40, -1)
	end, dungMaiChe, dungQuay, dungNhaXe }
	-- dựng từng phần trong Folder tạm ngoài DataModel rồi mới gắn vào (tránh treo Studio)
	m.Parent = khu
	local dem = 0
	for _, f in phan do
		local tam = Instance.new("Folder")
		f(tam)
		for _, c in tam:GetChildren() do
			c.Parent = m
			dem += 1
		end
		tam:Destroy()
		task.wait()
	end
	local soXH = dungXuatHien(m)
	m.PrimaryPart = m:FindFirstChild("SanNhaTro") :: BasePart?
	return string.format("Đã dựng nhà trọ: %d khối, %d cửa phòng (3 tầng × 22), %d điểm xuất hiện", dem, demPhong, soXH)
end

return DungNhaTro
