--!strict
-- DungDenHo (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG, chỉ chạy trong Studio (Edit) — bước 5.10 (#160)
-- Dựng đèn trang trí quanh Hồ Gươm:
--   • vòng cột gang xanh đen, 3 bóng tròn, cách nhau khoảng 16 m, sát mép hồ;
--   • dây LED chạy dọc mép kè đá quanh hồ và quanh gò Tháp Rùa, kèm ánh sáng hắt xuống mặt kè.
-- Chạy (thanh lệnh hoặc execute):
--   require(game.ServerStorage.ServerModules.DungDenHo:Clone()).Dung()  -- dựng / dựng lại
--   require(game.ServerStorage.ServerModules.DungDenHo:Clone()).Bo()    -- bỏ hết
-- • Mô hình ở Workspace/Khu1/DenHo. Cột không va chạm (giống đèn đường phố), không đèn thật (PointLight) cho nhẹ điện thoại (#38).
-- • Mỗi cột có 3 Model, mỗi đoạn LED 1 Model, đều gắn Tag "DenDuong" (Bong + VungSang) → Client/NgayDem tự bật 18:30–05:30.
--   Attribute "Xa" (studs) = nhìn thấy sáng từ xa hơn đèn phố, để đứng bờ này thấy đèn bờ kia.
-- • CHO: chỗ đặt tính từ mép hồ (BanDoKhu1.hoVien), đã tránh lối đi bộ 5.8, chỗ chụp ảnh 5.9, 3 lối xuống bậc, nhà, đèn đường.
-- • LED: mép nước (BanDoKhu1.hoKe) đã gộp điểm, chạy men thành đá 3 lối xuống bậc; chừa chỗ nhà nằm sát nước.
--   Lối xuống bậc: viền LED ở mũi từng bậc và ở đầu bến đá (số đo bậc theo DungKhu1).
-- Đơn vị studs (1 stud = 0,28 m). X = Đông, Z = Nam, mặt đất y = 4, mặt hồ y = 0.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local M = {}

local Y0 = 4
local XA = 1100 -- studs ≈ 300 m
local V3 = Vector3.new
local RGB = Color3.fromRGB
local MAU_GANG = RGB(38, 58, 50)
local MAU_KINH = RGB(210, 210, 200) -- màu bóng khi tắt, giống Client/NgayDem
local MAU_DAT = RGB(255, 178, 96) -- vũng sáng trên đá lát
local MAU_NUOC = RGB(255, 168, 84) -- vệt sáng trên mặt nước
local MAU_KE = RGB(255, 170, 84) -- ánh LED hắt xuống mặt kè đá

-- { x, z, góc quay (độ) để mặt sau của cột (+Z) nhìn ra hồ }
local CHO: { { number } } = {
	{ 394.1, 263.1, 201 }, { 438.2, 233.7, 242 }, { 443.6, 180, 285 }, { 428, 126.4, 292 }, { 402.8, 76.5, 299 }, { 369.2, 32.3, 316 }, { 323.1, 0.9, 331 },
	{ 271.2, -18.4, 348 }, { 216.1, -28, 352 }, { 160.8, -35.5, 352 }, { 105.4, -42.9, 354 }, { 49.7, -48.4, 354 }, { -5.9, -53.6, 356 }, { -61.7, -57.5, 356 },
	{ -117.5, -59.2, 358 }, { -171.6, -47.3, 21 }, { -213, -10.6, 50 }, { -249.1, 32, 50 }, { -279.9, 78.6, 63 }, { -298.6, 240, 102 }, { -287.2, 294.8, 102 },
	{ -273.2, 348.9, 105 }, { -258.9, 402.9, 105 }, { -244.6, 456.9, 105 }, { -234.8, 511.9, 98 }, { -227, 567.2, 98 }, { -219.7, 622.6, 96 }, { -213.5, 678.2, 96 },
	{ -205.7, 733.5, 100 }, { -196.2, 788.6, 100 }, { -186.7, 843.7, 100 }, { -177.2, 898.7, 100 }, { -175.9, 954.6, 91 }, { -177.3, 1010.4, 84 }, { -182.6, 1066, 84 },
	{ -184.8, 1088.3, 84 }, { -190.3, 1144.8, 84 }, { -195.7, 1201.3, 84 }, { -201.2, 1257.8, 84 }, { -203.6, 1314.5, 88 }, { -196.9, 1370.6, 106 }, { -184, 1425.8, 100 },
	{ -175.4, 1481.9, 97 }, { -167.3, 1538.1, 100 }, { -157.2, 1593.9, 100 }, { -139.8, 1647.9, 103 }, { -130.5, 1703.8, 97 }, { -119, 1759.2, 109 }, { -94.5, 1810.3, 118 },
	{ -66.7, 1859.8, 120 }, { -41.9, 1910.7, 113 }, { -20.1, 1963.1, 113 }, { 8.3, 2012.1, 128 }, { 47, 2053.5, 135 }, { 93.8, 2084, 158 }, { 137.9, 2117.4, 112 },
	{ 172, 2161.7, 139 }, { 222.7, 2185.5, 166 }, { 278.9, 2192.8, 180 }, { 301.3, 2192.7, 180 }, { 355.4, 2182.1, 197 }, { 406.3, 2160.2, 216 }, { 433.5, 2113.4, 253 },
	{ 443.8, 2058.8, 260 }, { 452.9, 2003.9, 262 }, { 460.5, 1948.8, 262 }, { 468.1, 1893.7, 262 }, { 475.7, 1838.6, 262 }, { 483.3, 1783.5, 262 }, { 491.6, 1728.4, 261 },
	{ 500.8, 1673.6, 261 }, { 509.9, 1618.7, 261 }, { 518.7, 1563.8, 262 }, { 526.6, 1508.7, 262 }, { 534.5, 1453.6, 262 }, { 542.3, 1398.6, 262 }, { 549.7, 1343.4, 262 },
	{ 557.1, 1288.3, 262 }, { 564.4, 1233.1, 262 }, { 571.8, 1178, 262 }, { 579.2, 1122.8, 262 }, { 582.6, 1067.7, 285 }, { 567.7, 1014.2, 288 }, { 552.9, 960.6, 283 },
	{ 532.1, 909.2, 295 }, { 501.8, 862.7, 293 }, { 493, 808.4, 268 }, { 494.7, 752.8, 270 }, { 490.5, 697.6, 283 }, { 478.9, 643.3, 280 }, { 474.8, 588.1, 267 },
	{ 486.8, 534, 255 }, { 499, 479.8, 258 }, { 493.6, 425.4, 293 }, { 465.9, 377.2, 301 }, { 423.5, 344, 343 }, { 371.9, 328.7, 291 }, { 373.2, 277.8, 254 },
}

-- dây LED: mỗi dòng là 1 đường gấp khúc { x1, z1, x2, z2, ... }, đi theo chiều có nước ở phía (dz, −dx)
local LED: { { number } } = {
	{
		-301.5, 196.3, -301.2, 199.1, -299.4, 209.6, -291, 251.6, -281.9, 293.5, -279.4, 303.8, -268.3, 345.3, -257.3, 386.9, -246.2, 428.4,
		-235.2, 469.9, -233.3, 480.6, -227.4, 523.2, -221.6, 565.7, -215.7, 608.3, -212.2, 640.3, -208.6, 672.2, -205.1, 704.2, -199.1, 741.2,
		-193, 778.2, -185.9, 817, -178.9, 855.7, -171.8, 894.5, -170.9, 905.4, -170, 926.9, -169.7, 948.4, -169.8, 991.5, -172.5, 1023.7,
		-174.9, 1046.9, -177.4, 1070.1, -156.1, 1072.5, -156.2, 1074,
	},
	{
		370.5, 242.2, 371.7, 241.3, 386.8, 259.8, 405.5, 252.8, 414.5, 247.9, 422.9, 241.7, 430.4, 234.7, 436.3, 226.6, 440.3, 217.4, 441.6, 207.5, 441.2, 197.2,
		439.5, 186.9, 431.8, 155.9, 425.7, 135.5, 417.8, 115.9, 413.2, 106.3, 402.9, 87.6, 392.5, 69, 386.8, 60.2, 373.2, 44,
		365.8, 36.7, 340.3, 17.6, 331.6, 11.8, 303.5, -3.4, 294.1, -7.6, 284, -10, 242.1, -18.9, 231.6, -20.7, 189.1, -26.3,
		146.5, -31.9, 104, -37.5, 72, -40.6, 40, -43.8, 8, -46.9, -29.4, -49.5, -66.8, -52.1, -93.5, -52.9, -120.3, -53.7,
		-130.7, -53.7, -140.9, -51.7, -151.1, -49.2, -161.1, -46, -170.6, -41.9, -179.4, -36.4, -187.8, -30.2, -195.5, -23.2, -216.2, 1.1,
		-233.2, 21.8, -250.2, 42.4, -273.3, 78.2, -288, 106.4, -288.3, 107.4,
	},
	{
		-157.5, 1085.9, -157.7, 1087.5, -179, 1085.2, -182.5, 1118.6, -186, 1151.8, -189.2, 1187.4, -192.5, 1223, -195.7, 1258.6, -196.8, 1285.3, -197.9, 1312.1, -198.1, 1322.6,
		-197.5, 1333.2, -195.6, 1354.3, -193, 1364.3, -186.7, 1384.8, -183.9, 1395.4, -179.1, 1421.8, -174.2, 1448.3, -172.6, 1459, -167.4, 1501.6,
		-164.4, 1522.8, -158.7, 1554.4, -153, 1586.1, -150.9, 1596.3, -143.3, 1616.1, -136.6, 1636.8, -129.2, 1668.4, -127.5, 1679.1, -122.6, 1721.7,
		-120.9, 1732.2, -118.7, 1742.5, -115.7, 1752.6, -108.2, 1772.3, -95.8, 1795.9, -83.3, 1819.6, -67.2, 1847.4, -51, 1875.3, -46.3, 1885.2,
		-38.5, 1905.3, -30.3, 1925.1, -13.6, 1964.6, -9.2, 1974.2, -4, 1983.4, 7.2, 2001.4, 20, 2018.3, 27, 2026.1, 46, 2044.8,
		65.1, 2063.5, 73.2, 2069.5, 92.8, 2077.4, 102.7, 2081.9, 121.9, 2092, 131, 2098.6, 138.9, 2106.9, 147.9, 2126.6, 153.7, 2135.3,
		159.8, 2143.6, 167.4, 2150.7, 183.5, 2164.3, 192.4, 2169.3, 212.1, 2176.8, 222.1, 2179.9, 264.1, 2186.7, 274.6, 2187.4, 282.4, 2187.4, 282.4, 2165.8, 284, 2165.8,
	},
	{
		296, 2165.7, 297.6, 2165.7, 297.6, 2187.3, 317.2, 2187.2, 327.3, 2185.6, 367.8, 2172.4, 377.6, 2168.5, 396.7, 2159.6, 405.2, 2154, 412.5, 2146.7, 419.1, 2139.1,
		422.8, 2129.7, 428.9, 2109.4, 434.6, 2077.8, 440.2, 2046.3, 445.9, 2014.7, 452, 1970.4, 458.1, 1926.1, 464.2, 1881.8, 470.3, 1837.5,
		476.4, 1793.2, 482.5, 1748.9, 489.6, 1706.6, 496.6, 1664.2, 503.7, 1621.8, 510.8, 1579.5, 513.9, 1558.3, 520, 1515.8, 526, 1473.3,
		532, 1430.9, 538.1, 1388.4, 542.9, 1352.2, 547.7, 1316.1, 552.6, 1279.9, 557.4, 1243.8, 562.2, 1207.6, 567.6, 1168.6, 572.9, 1129.7,
		578.3, 1090.7, 579, 1080.5, 577.5, 1070.4, 569.4, 1039.4, 566.6, 1029.1, 553.6, 988.2, 551.1, 977.6, 546.9, 956.7, 543.3, 947,
		530.3, 917.8, 525.1, 908.8, 506.5, 882.6, 500.4, 873.5, 495.8, 863.5, 491.7, 853.2, 489.3, 842.4, 487.1, 820.6, 488.2, 788.4,
		489.3, 756.2, 489.1, 724.1, 488.6, 713.7, 482.6, 687.7, 476.5, 661.6, 470, 630, 468.2, 619.2, 468.1, 608.1, 468.9, 586.6,
		469.8, 575.6, 472.4, 564.9, 483.9, 523.5, 493, 481.8, 494.7, 471.5, 494.9, 450.5, 493.5, 440.3, 490.4, 430.6, 485.9, 421.2,
		475.1, 402.9, 458.3, 375.5, 452.4, 367.1, 444.9, 360.2, 436.7, 354.2, 427.2, 350.6, 417.1, 348.1, 385.1, 343.7, 374.2, 339.6,
		366, 330.6, 364.1, 319.1, 363.4, 308, 364.9, 286.1, 367.9, 274.9, 373.7, 267.9, 360, 250.8, 361.2, 249.8,
	},
	{
		79.9, 1389.4, 92, 1386, 101.9, 1390.9, 107.9, 1392.6, 116.2, 1386.4, 128.6, 1388.3, 139.3, 1393.8, 147.1, 1403.1, 150.2, 1414.6,
		150.7, 1459.5, 147.6, 1471.1, 139, 1480, 127.4, 1483.2, 93.8, 1485.1, 82, 1483.3, 71.7, 1476.7, 66.6, 1465.5, 65.8, 1453.9,
		67, 1409.2, 70.9, 1397.8, 79.9, 1389.4,
	},
}

-- 3 lối xuống bậc { x, z, hướng ra hồ x, z } (BanDoKhu1.hoBac)
local BAC: { { number } } = {
	{ 381.3, 265.1, -0.63, -0.777 },
	{ -181.3, 1077.4, 0.994, 0.105 },
	{ 290.1, 2190.3, -0.004, -1 },
}

local function khoi(ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material, hinh: Enum.PartType, cha: Instance): Part
	local p = Instance.new("Part")
	p.Name = ten
	p.Shape = hinh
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
	p.Parent = cha
	return p
end

-- 1 bóng (số = bóng tròn, Vector3 = thanh LED) + (nếu có) 1 vùng sáng đi kèm; NgayDem đổi vật liệu bóng và độ trong của vùng sáng
local function bong(ten: string, co: number | Vector3, cf: CFrame, vungKt: Vector3?, vungCF: CFrame?, vungHinh: Enum.PartType?, vungMau: Color3?, boTron: boolean, cha: Instance)
	local m = Instance.new("Model")
	m.Name = ten
	local b = if typeof(co) == "number"
		then khoi("Bong", Vector3.one * co, cf, MAU_KINH, Enum.Material.SmoothPlastic, Enum.PartType.Ball, m)
		else khoi("Bong", co, cf, MAU_KINH, Enum.Material.SmoothPlastic, Enum.PartType.Block, m)
	if vungKt and vungCF and vungHinh and vungMau then
		local v = khoi("VungSang", vungKt, vungCF, vungMau, Enum.Material.Neon, vungHinh, m)
		v.Transparency = 1
		if boTron then -- vệt trên nước: bo thành hình bầu dục cho mềm
			local luoi = Instance.new("SpecialMesh")
			luoi.MeshType = Enum.MeshType.Sphere
			luoi.Parent = v
		end
	end
	m:SetAttribute("Xa", XA)
	m.PrimaryPart = b
	m.Parent = cha
	CollectionService:AddTag(m, "DenDuong")
end

local function motCot(x: number, z: number, goc: number, cha: Instance)
	local g = CFrame.new(x, Y0, z) * CFrame.Angles(0, math.rad(goc), 0)
	local dung = CFrame.Angles(0, 0, math.pi / 2) -- hình trụ nằm dọc trục X → dựng đứng
	local gang, tru, hopK = Enum.Material.Metal, Enum.PartType.Cylinder, Enum.PartType.Block
	khoi("De", V3(1.7, 0.7, 1.7), g * CFrame.new(0, 0.35, 0), MAU_GANG, gang, hopK, cha)
	khoi("De", V3(1.9, 1, 1), g * CFrame.new(0, 1.65, 0) * dung, MAU_GANG, gang, tru, cha)
	khoi("Cot", V3(9, 0.5, 0.5), g * CFrame.new(0, 7, 0) * dung, MAU_GANG, gang, tru, cha)
	khoi("Tay", V3(3.7, 0.3, 0.3), g * CFrame.new(0, 9.7, 0), MAU_GANG, gang, hopK, cha)
	-- bóng giữa ở đỉnh cột + vệt sáng trên mặt nước; 2 bóng bên trên tay đèn, 1 bóng kèm vũng sáng dưới chân
	bong("DenGiua", 2, g * CFrame.new(0, 12.4, 0), V3(3.2, 0.7, 18), g * CFrame.new(0, -3.8, 15), hopK, MAU_NUOC, true, cha)
	bong("DenTrai", 1.7, g * CFrame.new(-1.75, 10.65, 0), V3(0.12, 13, 13), g * CFrame.new(0, 0.02, -4.2) * dung, tru, MAU_DAT, false, cha)
	bong("DenPhai", 1.7, g * CFrame.new(1.75, 10.65, 0), nil, nil, nil, nil, false, cha)
end

-- 1 đoạn LED từ a tới b: thanh sáng ở mép trên kè + tấm sáng mờ phủ mặt kè xuống sát nước
local function motDoanLed(ax: number, az: number, bx: number, bz: number, cha: Instance)
	local a, b = V3(ax, Y0, az), V3(bx, Y0, bz)
	local dai = (b - a).Magnitude
	local giua = CFrame.lookAt((a + b) / 2, b) -- −Z dọc đoạn, −X hướng ra nước
	bong("Led", V3(0.35, 0.5, dai + 0.3), giua * CFrame.new(-0.12, -0.15, 0), V3(0.06, 3.3, dai), giua * CFrame.new(-0.1, -2.05, 0), Enum.PartType.Block, MAU_KE, false, cha)
end

-- LED của 1 lối xuống: 6 mũi bậc (rộng 12, mỗi bậc sâu 3, thấp dần 0,6) + gờ đầu bến sát mặt nước
local function motLoiBac(b: { number }, cha: Instance)
	local goc = V3(b[1], Y0, b[2])
	local g = CFrame.lookAt(goc, goc + V3(b[3], 0, b[4])) -- −Z hướng ra hồ
	for k = 0, 5 do
		local s = if k == 0 then -1.5 else 3 * k
		bong("LedBac", V3(12, 0.14, 0.28), g * CFrame.new(0, -0.6 * k - 0.03, 0.08 - s), V3(12, 0.42, 0.03), g * CFrame.new(0, -0.6 * k - 0.38, -s - 0.03), Enum.PartType.Block, MAU_KE, false, cha)
	end
	bong("LedBac", V3(12.2, 0.2, 0.3), g * CFrame.new(0, 0.62 - Y0, -24.56), nil, nil, nil, nil, false, cha)
end

local function layKhu(): Instance
	assert(not RunService:IsRunning(), "Chỉ chạy ở chế độ Edit (bấm Stop trước)")
	return assert(workspace:FindFirstChild("Khu1"), "Chưa có Workspace.Khu1")
end

function M.Dung(): string
	local khu = layKhu()
	local m = Instance.new("Model")
	m.Name = "DenHo"
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- luôn tải sẵn, vòng đèn không thiếu đoạn khi nhìn qua hồ
	for _, c in CHO do
		motCot(c[1], c[2], c[3], m)
	end
	local soLed = 0
	for _, d in LED do
		for i = 1, #d - 3, 2 do
			motDoanLed(d[i], d[i + 1], d[i + 2], d[i + 3], m)
			soLed += 1
		end
	end
	for _, b in BAC do
		motLoiBac(b, m)
	end
	local cu = khu:FindFirstChild("DenHo")
	if cu then
		cu:Destroy()
	end
	m.Parent = khu
	return string.format("Đã dựng %d cột đèn, %d đoạn LED quanh hồ", #CHO, soLed)
end

function M.Bo(): string
	local cu = layKhu():FindFirstChild("DenHo")
	if cu then
		cu:Destroy()
	end
	return "Đã bỏ đèn quanh hồ"
end

return M
