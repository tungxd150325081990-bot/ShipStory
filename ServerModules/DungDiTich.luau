--!strict
-- DungDiTich (ModuleScript, ServerStorage/ServerModules) — CÔNG CỤ DỰNG, chỉ chạy trong Studio (Edit) — bước 5.10 (#160)
-- Thay khối đỏ giữ chỗ của di tích bằng mô hình đúng dáng, đúng số đo thật. CHỈ LÀM CẢNH: không nút, không giao hàng (#41).
-- Trên đảo không va chạm (không ai tới được); trên bờ (ThapBut: cổng Đài Nghiên đóng, núi đá, trụ cổng, gốc cây) có va chạm.
-- Mã: ThapRua · NgocSon (đền, Trấn Ba, Đắc Nguyệt Lâu, cầu Thê Húc) · ThapBut (Tháp Bút, Đài Nghiên, cổng ngoài)
--     CayThong (cây thông trước Nhà thờ, cất / dựng riêng theo mùa) · QuanNhaTho (dãy 4 quán bên trái sân nhà thờ + bàn ghế)
--     NhaThoLon (chỉ vỏ ngoài + dây LED) · NhaCoPho (21 nhà cổ mái ngói cùng 1 mẫu, đóng cửa, không tên) · BonHoa (2 bồn hoa tròn)
-- Chạy (thanh lệnh hoặc execute):
--   require(game.ServerStorage.ServerModules.DungDiTich:Clone()).Dung("ThapRua")  -- dựng / dựng lại 1 di tích (bỏ trống = tất cả)
--   require(game.ServerStorage.ServerModules.DungDiTich:Clone()).Bo("ThapRua")    -- bỏ, trả khối đỏ về chỗ cũ (bỏ trống = tất cả)
-- • Mô hình ở Workspace/Khu1/DiTich/<mã>. Khối cũ (Model Nha_<mã nhà>) cất ở ServerStorage/_DiTichTho, nhớ ô cũ bằng Attribute "OCu".
-- • Chạy lại DungKhu1.Dung() thì khối đỏ hiện lại → chạy lại Dung().
-- • Đèn đêm: Model gắn Tag "DenDuong" (Bong + VungSang) → Client/NgayDem tự bật 18:30–05:30, không cần script mới.
-- Đơn vị studs (1 stud = 0,28 m; 1 m = 3,571 studs). X = Đông, Z = Nam, mặt đất y = 4, mặt hồ y = 0.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local M = {}

local Y0 = 4
local TEN_CAT = "_DiTichTho"
local V3 = Vector3.new
local RGB = Color3.fromRGB

-- ===================== KHỐI CƠ BẢN =====================
local function datChung(p: any, ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material, cha: Instance)
	p.Name = ten
	p.Size = kt
	p.CFrame = cf
	p.Color = mau
	p.Material = vl
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = math.min(kt.X, kt.Y, kt.Z) >= 0.9 -- chi tiết mảnh không đổ bóng cho nhẹ máy
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = cha
end

local function hop(ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material, cha: Instance): Part
	local p = Instance.new("Part")
	datChung(p, ten, kt, cf, mau, vl, cha)
	return p
end

-- nêm: góc vuông ở phía (−Y, +Z) của cf (đúng hình WedgePart)
local function nem(ten: string, kt: Vector3, cf: CFrame, mau: Color3, vl: Enum.Material, cha: Instance): WedgePart
	local p = Instance.new("WedgePart")
	datChung(p, ten, kt, cf, mau, vl, cha)
	return p
end

-- mặt phẳng tam giác nằm ngang dày `day`, ghép từ 2 nêm
local function tamGiac(ten: string, a: Vector3, b: Vector3, c: Vector3, day: number, mau: Color3, vl: Enum.Material, cha: Instance)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local phai = ac:Cross(ab).Unit
	local len = bc:Cross(phai).Unit
	local sau = bc.Unit
	local cao = math.abs(ab:Dot(len))
	nem(ten, V3(day, cao, math.abs(ab:Dot(sau))), CFrame.fromMatrix((a + b) / 2, phai, len, sau), mau, vl, cha)
	nem(ten, V3(day, cao, math.abs(ac:Dot(sau))), CFrame.fromMatrix((a + c) / 2, -phai, len, -sau), mau, vl, cha)
end

-- mái dốc 4 phía: đáy rong × sau, đỉnh rongTren × sauTren, cao `cao`; cf = tâm đáy mái (lõi + 4 nêm + 4 nêm góc)
local function maiDoc(cf: CFrame, rong: number, sau: number, cao: number, rongTren: number, sauTren: number, mau: Color3, vl: Enum.Material, cha: Instance)
	local dx, dz = (rong - rongTren) / 2, (sau - sauTren) / 2
	local y = cao / 2
	hop("Mai", V3(rongTren, cao, sauTren), cf * CFrame.new(0, y, 0), mau, vl, cha)
	for _, s in { -1, 1 } do
		-- mái trước / sau: phía cao (+Z của nêm) quay vào trong
		nem("Mai", V3(rongTren, cao, dz), cf * CFrame.new(0, y, s * (sauTren + dz) / 2) * CFrame.Angles(0, if s == 1 then math.pi else 0, 0), mau, vl, cha)
		nem("Mai", V3(sauTren, cao, dx), cf * CFrame.new(s * (rongTren + dx) / 2, y, 0) * CFrame.Angles(0, if s == 1 then -math.pi / 2 else math.pi / 2, 0), mau, vl, cha)
	end
	-- nêm góc: đỉnh ở (+X, −Z) của khối, xoay cho đỉnh quay vào tâm mái
	for _, g in { { -1, 1, 0 }, { 1, 1, 90 }, { 1, -1, 180 }, { -1, -1, 270 } } do
		local ngang = g[3] % 180 == 0
		local p = Instance.new("CornerWedgePart")
		datChung(p, "Mai", V3(if ngang then dx else dz, cao, if ngang then dz else dx),
			cf * CFrame.new(g[1] * (rongTren + dx) / 2, y, g[2] * (sauTren + dz) / 2) * CFrame.Angles(0, math.rad(g[3]), 0), mau, vl, cha)
	end
end

-- 4 đầu đao cong lên ở góc mái / góc gờ
local function dauDao(cf: CFrame, rong: number, sau: number, dai: number, day: number, mau: Color3, vl: Enum.Material, cha: Instance)
	for _, i in { -1, 1 } do
		for _, j in { -1, 1 } do
			local goc = V3(i * rong / 2, 0, j * sau / 2)
			local huong = V3(i, 0.95, j).Unit
			hop("DauDao", V3(day, day, dai), cf * CFrame.lookAt(goc + huong * (dai * 0.4), goc + huong * dai), mau, vl, cha)
		end
	end
end

-- tường có cửa vòm nhọn KHOÉT THẬT: cf = giữa chân tường, +X dọc tường, +Y lên, dày theo Z
local function tuongVom(cf: CFrame, dai: number, cao: number, day: number, soCua: number, rongCua: number, caoCua: number, mau: Color3, vl: Enum.Material, cha: Instance)
	local buoc = dai / soCua
	local b = rongCua / 2
	local chan = caoCua - rongCua * 0.95 -- độ cao bắt đầu cong
	local bGay, yGay = b * 0.64, chan + rongCua * 0.58 -- điểm gãy của nửa vòm (2 đoạn thẳng giả đường cong)
	local function tam(i: number): number
		return -dai / 2 + (i - 0.5) * buoc
	end
	-- trụ giữa các cửa: đoạn dưới hẹp, đoạn trên (từ điểm gãy) rộng hơn
	for i = 0, soCua do
		local t1 = if i == 0 then -dai / 2 else tam(i) + b
		local t2 = if i == soCua then dai / 2 else tam(i + 1) - b
		hop("Tuong", V3(t2 - t1, yGay, day), cf * CFrame.new((t1 + t2) / 2, yGay / 2, 0), mau, vl, cha)
		local r1 = if i == 0 then t1 else t1 - (b - bGay)
		local r2 = if i == soCua then t2 else t2 + (b - bGay)
		hop("Tuong", V3(r2 - r1, caoCua - yGay, day), cf * CFrame.new((r1 + r2) / 2, (yGay + caoCua) / 2, 0), mau, vl, cha)
	end
	hop("Tuong", V3(dai, cao - caoCua, day), cf * CFrame.new(0, (cao + caoCua) / 2, 0), mau, vl, cha)
	-- nêm ở 2 vai vòm: góc vuông nằm trên + phía ngoài
	for i = 1, soCua do
		for _, s in { -1, 1 } do
			for _, d in { { b, chan, bGay, yGay }, { bGay, yGay, 0, caoCua } } do
				local xa, ya, xb, yb = d[1], d[2], d[3], d[4]
				local ngoai, xuong = V3(s, 0, 0), V3(0, -1, 0)
				local giua = CFrame.fromMatrix(V3(tam(i) + s * (xa + xb) / 2, (ya + yb) / 2, 0), xuong:Cross(ngoai), xuong, ngoai)
				nem("VaiVom", V3(day, yb - ya, xa - xb), cf * giua, mau, vl, cha)
			end
		end
	end
end

-- cây: thân nghiêng nhẹ + 4 tán tròn (cùng màu lá với cây đa ở quán trà đá)
local MAU_LA = { RGB(58, 112, 52), RGB(72, 128, 60), RGB(48, 98, 46), RGB(84, 138, 66) }
local function cay(goc: Vector3, co: number, nghieng: Vector3, cha: Instance)
	local ngon = goc + (V3(0, 12, 0) + nghieng) * co
	hop("ThanCay", V3(1.3 * co, 1.3 * co, (ngon - goc).Magnitude + 1), CFrame.lookAt((goc + ngon) / 2, ngon), RGB(98, 78, 58), Enum.Material.Wood, cha)
	for i, t in { { 0, 2.5, 0, 11 }, { 4.2, 0.6, 2.4, 8.5 }, { -4.2, 1, -1.6, 9 }, { 0.4, 0.4, -4.4, 8 } } do
		local la = hop("TanLa", Vector3.one * t[4] * co, CFrame.new(ngon + V3(t[1], t[2], t[3]) * co), MAU_LA[i], Enum.Material.LeafyGrass, cha)
		la.Shape = Enum.PartType.Ball
	end
end

-- đèn đêm dùng lại hệ đèn đường: Bong sáng Neon, VungSang (khối vàng rất mờ) hiện lên lúc tối
local function denDem(ten: string, bongKt: Vector3, bongCF: CFrame, vungKt: Vector3, vungCF: CFrame, mau: Color3, mo: boolean, cha: Instance)
	local m = Instance.new("Model")
	m.Name = ten
	local bong = hop("Bong", bongKt, bongCF, RGB(210, 210, 200), Enum.Material.SmoothPlastic, m)
	local vung = hop("VungSang", vungKt, vungCF, mau, Enum.Material.Neon, m)
	vung.Transparency = 1
	vung.CastShadow, bong.CastShadow = false, false
	if mo then
		m:SetAttribute("Ngo", true) -- NgayDem để vùng sáng mờ hơn (0,9 thay vì 0,84)
	end
	m:SetAttribute("Xa", 1100) -- sáng cả khi nhìn từ bờ bên kia (đèn phố chỉ 535 studs)
	m.PrimaryPart = bong
	m.Parent = cha
	CollectionService:AddTag(m, "DenDuong")
end

-- ===================== PHẦN 1: THÁP RÙA =====================
-- Số đo thật: tầng một 6,28 × 4,54 m, 10 cửa; tầng hai 4,8 × 3,64 m; tầng ba 2,97 × 1,9 m, cửa tròn; vọng lâu ≈ 2 m; cao 8,8 m.
-- Cạnh dài chạy bắc – nam: mặt 3 cửa quay ra bờ đông và bờ tây (chỗ chụp ảnh check-in 5.9).
local MAU_TUONG, MAU_GO, MAU_SAM = RGB(181, 177, 164), RGB(158, 154, 141), RGB(128, 126, 114)
local GO_CO: { { number } } = { -- viền thảm cỏ (lùi vào trong dải đá lát sát kè khoảng 3 studs)
	{ 73.5, 1411 }, { 77, 1402 }, { 85, 1395.5 }, { 98, 1401 }, { 113, 1401 }, { 122, 1395 }, { 137, 1402 }, { 142, 1413 }, { 142.8, 1459 }, { 139.5, 1469.5 }, { 133, 1474 }, { 92, 1477 }, { 79, 1473 }, { 73.2, 1459 },
}
local function thapRua(cha: Instance)
	local VUA, DA = Enum.Material.Plaster, Enum.Material.Concrete
	local thap = Instance.new("Model")
	thap.Name = "Thap"
	local g = CFrame.new(108.7, Y0, 1432.3) * CFrame.Angles(0, math.rad(90), 0) -- +X = hướng bắc, ±Z = đông / tây
	-- bệ 2 bậc cao 0,8 m, chân ngả rêu
	hop("Be", V3(25.5, 1.4, 19.4), g * CFrame.new(0, 0.7, 0), RGB(112, 116, 98), DA, thap)
	hop("Be", V3(24, 1.5, 18), g * CFrame.new(0, 2.15, 0), MAU_GO, DA, thap)
	local function tang(y: number, dai: number, rong: number, cao: number, rongCua: number, caoCua: number)
		local DAY = 1.1
		for _, s in { -1, 1 } do
			tuongVom(g * CFrame.new(0, y, s * (rong - DAY) / 2), dai, cao, DAY, 3, rongCua, caoCua, MAU_TUONG, VUA, thap)
			tuongVom(g * CFrame.new(s * (dai - DAY) / 2, y, 0) * CFrame.Angles(0, math.pi / 2, 0), rong - 2 * DAY, cao, DAY, 2, rongCua, caoCua, MAU_TUONG, VUA, thap)
		end
		hop("Go", V3(dai + 1.6, 0.55, rong + 1.6), g * CFrame.new(0, y + cao + 0.27, 0), MAU_GO, DA, thap)
		hop("Go", V3(dai + 2.8, 0.5, rong + 2.8), g * CFrame.new(0, y + cao + 0.8, 0), MAU_SAM, DA, thap)
		dauDao(g * CFrame.new(0, y + cao + 0.9, 0), dai + 2.4, rong + 2.4, 2.1, 0.62, MAU_SAM, DA, thap)
	end
	tang(2.9, 22.4, 16.2, 8.4, 3.7, 6.6)
	tang(12.35, 17.1, 13, 6.6, 2.8, 5.2)
	-- tầng ba + cửa tròn
	hop("Tuong", V3(10.6, 4.7, 6.8), g * CFrame.new(0, 22.35, 0), MAU_TUONG, VUA, thap)
	for _, s in { -1, 1 } do
		for _, v in { { 3.1, 0.24, MAU_SAM }, { 2.4, 0.34, RGB(52, 52, 48) } } do
			local tron = hop("CuaTron", V3(v[2] :: number, v[1] :: number, v[1] :: number), g * CFrame.new(0, 22.4, s * 3.42) * CFrame.Angles(0, math.pi / 2, 0), v[3] :: Color3, DA, thap)
			tron.Shape = Enum.PartType.Cylinder
		end
	end
	hop("Go", V3(12.4, 0.6, 8.6), g * CFrame.new(0, 25, 0), MAU_SAM, DA, thap)
	dauDao(g * CFrame.new(0, 25.15, 0), 12, 8.2, 1.8, 0.55, MAU_SAM, DA, thap)
	-- vọng lâu: 4 trụ, lòng tối, mái cong
	for _, i in { -1, 1 } do
		for _, j in { -1, 1 } do
			hop("TruLau", V3(1, 2.5, 1), g * CFrame.new(i * 2.7, 26.5, j * 2.7), MAU_TUONG, VUA, thap)
		end
	end
	hop("LongLau", V3(4.4, 2.5, 4.4), g * CFrame.new(0, 26.5, 0), RGB(98, 96, 88), VUA, thap)
	maiDoc(g * CFrame.new(0, 27.7, 0), 8.8, 8.8, 2.9, 3, 1.2, MAU_SAM, DA, thap)
	dauDao(g * CFrame.new(0, 27.8, 0), 8.4, 8.4, 2, 0.55, MAU_SAM, DA, thap)
	hop("DinhMai", V3(3.6, 0.8, 1), g * CFrame.new(0, 31, 0), MAU_GO, DA, thap)
	thap.Parent = cha

	-- gò: thảm cỏ + 3 cây nhỏ, chừa trống phía tây cho khung ảnh check-in
	local go = Instance.new("Model")
	go.Name = "Go"
	local tamCo = V3(108.5, Y0 + 0.02, 1436)
	for i, a in GO_CO do
		local b = GO_CO[i % #GO_CO + 1]
		tamGiac("Co", tamCo, V3(a[1], Y0 + 0.02, a[2]), V3(b[1], Y0 + 0.02, b[2]), 0.3, RGB(104, 138, 74), Enum.Material.Grass, go)
	end
	cay(V3(88, Y0, 1409), 0.62, V3(-1, 0, -1), go)
	cay(V3(135, Y0, 1405), 0.75, V3(2.5, 0, -1.5), go)
	cay(V3(133, Y0, 1467), 0.55, V3(1, 0, 1), go)
	go.Parent = cha

	-- đèn đêm KHÔNG dùng đèn thật (#38): ánh vàng trong lòng 2 tầng nhìn thấy qua cửa vòm + lớp ánh ấm mỏng phủ ngoài tường
	local den = Instance.new("Model")
	den.Name = "Den"
	local BONG = V3(4, 0.3, 1.2)
	for i, d in { { 3.05, 19.6, 13.4, 6.4 }, { 12.5, 14.4, 10.2, 5 } } do
		denDem("DenTang" .. i, BONG, g * CFrame.new(0, d[1], 0), V3(d[2], d[4], d[3]), g * CFrame.new(0, d[1] + d[4] / 2, 0), RGB(255, 170, 84), false, den)
	end
	for i, d in { { 2.95, 22.7, 16.5, 8.3 }, { 12.4, 17.4, 13.3, 6.5 }, { 20.1, 10.9, 7.1, 4.6 } } do
		-- bóng của lớp phủ giấu trong bệ / trong tường, chỉ để NgayDem đo khoảng cách
		denDem("DenVach" .. i, V3(1, 0.3, 1), g * CFrame.new(0, 2.2, 0), V3(d[2], d[4], d[3]), g * CFrame.new(0, d[1] + d[4] / 2, 0), RGB(255, 158, 66), true, den)
	end
	den.Parent = cha
end

-- ===================== PHẦN 2: CỤM ĐỀN NGỌC SƠN =====================
-- Mặt bằng theo bản đồ thật: cầu Thê Húc 46 m, 15 nhịp; đền 3 lớp nhà + 1 nhà bên; đình Trấn Ba ở mũi nam; lầu Đắc Nguyệt ở đầu cầu phía đảo.
-- Không chữ, không biểu tượng, không vào được: cổng Đài Nghiên đóng cửa, 2 đoạn tường nối ra mép hồ (va chạm thật).
local NGOI, SONG = RGB(158, 74, 50), RGB(122, 56, 40)
local VANG, DO, DO_DAM = RGB(222, 200, 148), RGB(188, 42, 32), RGB(150, 34, 26)
local CUA, GACH, NAP = RGB(104, 42, 30), RGB(203, 194, 170), RGB(143, 138, 124)
local DA_BE = RGB(157, 153, 141)
local V_NGOI, V_VUA, V_GO, V_DA = Enum.Material.ClayRoofTiles, Enum.Material.Plaster, Enum.Material.Wood, Enum.Material.Concrete
local MAU_AM, MAU_PHU = RGB(255, 170, 84), RGB(255, 158, 66)
local QUAY_X = CFrame.Angles(0, 0, math.pi / 2) -- dựng đứng khối trụ (trục trụ là +X)

-- khối trụ đứng: cf = tâm đáy
local function tru(ten: string, bk: number, cao: number, cf: CFrame, mau: Color3, vl: Enum.Material, cha: Instance): Part
	local p = hop(ten, V3(cao, bk * 2, bk * 2), cf * CFrame.new(0, cao / 2, 0) * QUAY_X, mau, vl, cha)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function vaCham(m: Instance)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "TanLa" and p.Name ~= "BonCo" and p.Name ~= "VungSang" and p.Name ~= "Bong" then
			p.CanCollide = true
		end
	end
end

-- dây đèn trang trí (anh 25/12: "chăng cả đèn lên tháp bút và cổng"): khối "Bong" sáng Neon lúc tối, ban ngày xám nhạt
local function thanhDen(kt: Vector3, cf: CFrame, den: Instance): Part
	local m = Instance.new("Model")
	m.Name = "DayDen"
	local bong = hop("Bong", kt, cf, RGB(210, 210, 200), Enum.Material.SmoothPlastic, m)
	bong.CastShadow = false
	m.PrimaryPart = bong
	m.Parent = den
	CollectionService:AddTag(m, "DenDuong")
	return bong
end

-- dây võng từ a tới b, treo soBong bóng tròn
local function dayBong(a: Vector3, b: Vector3, vong: number, soBong: number, den: Instance)
	local truoc = a
	for i = 1, soBong + 1 do
		local t = i / (soBong + 1)
		local p = a + (b - a) * t - V3(0, vong * 4 * t * (1 - t), 0)
		hop("DayDien", V3(0.08, 0.08, (p - truoc).Magnitude), CFrame.lookAt((truoc + p) / 2, p), RGB(40, 40, 44), Enum.Material.SmoothPlastic, den)
		if i <= soBong then
			thanhDen(V3(0.6, 0.6, 0.6), CFrame.new(p - V3(0, 0.3, 0)), den).Shape = Enum.PartType.Ball
		end
		truoc = p
	end
end

-- mái ngói cổ: mái dốc 4 phía + bờ nóc + 4 đầu đao
local function maiNgoi(cf: CFrame, rong: number, sau: number, cao: number, rongTren: number, sauTren: number, dao: number, cha: Instance)
	maiDoc(cf, rong, sau, cao, rongTren, sauTren, NGOI, V_NGOI, cha)
	dauDao(cf * CFrame.new(0, 0.15, 0), rong - 0.8, sau - 0.8, dao, 0.7, SONG, V_NGOI, cha)
end

-- 1 lớp nhà ngói: cf = tâm nền, mặt trước quay +Z (hàng cột đỏ + cửa bức bàn đóng kín)
local function nhaNgoi(ten: string, cf: CFrame, rong: number, sau: number, cao: number, cha: Instance, den: Instance)
	local m = Instance.new("Model")
	m.Name = ten
	hop("Nen", V3(rong + 2, 0.8, sau + 2), cf * CFrame.new(0, 0.4, 0), DA_BE, V_DA, m)
	hop("Tuong", V3(rong, cao, sau * 0.72), cf * CFrame.new(0, 0.8 + cao / 2, -sau * 0.1), VANG, V_VUA, m)
	local n = math.floor(rong / 9 + 0.5)
	local buoc = (rong - 1.6) / n
	for i = 0, n do
		tru("Cot", 0.55, cao, cf * CFrame.new(-rong / 2 + 0.8 + i * buoc, 0.8, sau / 2 - 0.8), DO, V_GO, m)
	end
	for i = 1, n do
		hop("Cua", V3(buoc - 2.4, cao * 0.76, 0.4), cf * CFrame.new(-rong / 2 + 0.8 + (i - 0.5) * buoc, 0.8 + cao * 0.38, sau * 0.26 + 0.1), CUA, V_GO, m)
	end
	local caoMai = sau * 0.36
	maiNgoi(cf * CFrame.new(0, 0.8 + cao, 0), rong + 5, sau + 5, caoMai, rong - 2, 0.8, 3.2, m)
	hop("BoNoc", V3(rong - 1, 1, 1.2), cf * CFrame.new(0, 0.8 + cao + caoMai + 0.3, 0), SONG, V_NGOI, m)
	m.Parent = cha
	denDem("Den" .. ten, V3(1, 0.3, 1), cf * CFrame.new(0, 0.4, 0), V3(rong + 0.5, cao - 0.2, sau * 0.96), cf * CFrame.new(0, 0.9 + cao / 2, 0), MAU_PHU, true, den)
end

-- bồn cỏ tròn dưới gốc + cây
local function cayBon(x: number, z: number, co: number, nghieng: Vector3, cha: Instance)
	tru("BonCo", 5 * co, 0.6, CFrame.new(x, Y0 - 0.25, z), RGB(104, 138, 74), Enum.Material.Grass, cha)
	cay(V3(x, Y0, z), co, nghieng, cha)
end

local function cauTheHuc(cha: Instance, den: Instance)
	local m = Instance.new("Model")
	m.Name = "CauTheHuc"
	local a, b = V3(376, Y0, 297), V3(208, Y0, 280.4)
	local u = (b - a).Unit
	local g = CFrame.fromMatrix(a, u, V3(0, 1, 0), u:Cross(V3(0, 1, 0))) -- +X chạy từ bờ ra đảo
	local dai, SO_NHIP = (b - a).Magnitude, 15
	local function cao(t: number): number -- mặt cầu vồng lên 5,2 studs ở giữa
		return 5.2 * 4 * t * (1 - t)
	end
	-- khối nằm nghiêng theo đoạn t0 → t1 của mặt cầu
	local function doan(t0: number, t1: number): (CFrame, number)
		local dx, dy = (t1 - t0) * dai, cao(t1) - cao(t0)
		return g * CFrame.new((t0 + t1) / 2 * dai, (cao(t0) + cao(t1)) / 2, 0) * CFrame.Angles(0, 0, math.atan2(dy, dx)), math.sqrt(dx * dx + dy * dy)
	end
	for i = 0, SO_NHIP - 1 do
		local cf, l = doan(i / SO_NHIP, (i + 1) / SO_NHIP)
		hop("MatCau", V3(l + 0.2, 0.7, 9.3), cf, RGB(141, 90, 58), Enum.Material.WoodPlanks, m)
		for _, s in { -1, 1 } do
			hop("LanCan", V3(l + 0.2, 0.45, 0.5), cf * CFrame.new(0, 3.7, s * 4.5), DO, V_GO, m)
			hop("LanCan", V3(l + 0.2, 0.35, 0.35), cf * CFrame.new(0, 1.5, s * 4.5), DO, V_GO, m)
			hop("DamBien", V3(l + 0.2, 1, 0.6), cf * CFrame.new(0, -0.4, s * 4.6), DO_DAM, V_GO, m)
			hop("ConTien", V3(0.35, 2.2, 0.35), cf * CFrame.new(0, 2.6, s * 4.5), DO, V_GO, m)
			thanhDen(V3(l - 0.5, 0.18, 0.2), cf * CFrame.new(0, 3.42, s * 4.62), den) -- dây đèn chạy dưới tay vịn
		end
	end
	for i = 0, SO_NHIP do
		local t = i / SO_NHIP
		for _, s in { -1, 1 } do
			hop("TruLanCan", V3(0.65, 4.6, 0.65), g * CFrame.new(t * dai, cao(t) + 1.9, s * 4.5), DO, V_GO, m)
			if i > 1 and i < SO_NHIP then
				tru("CocCau", 0.6, cao(t) + 7, g * CFrame.new(t * dai, -7.8, s * 3.9), DO_DAM, V_GO, m)
			end
		end
		if i > 0 and i < SO_NHIP then
			hop("XaNgang", V3(0.7, 0.8, 9.6), g * CFrame.new(t * dai, cao(t) - 0.9, 0), DO_DAM, V_GO, m)
		end
	end
	m.Parent = cha
	-- đèn: 5 đoạn × 3 nhịp × 2 bên, lớp ánh đỏ mỏng ôm lan can; bóng nhỏ trên đầu trụ
	for i = 0, 4 do
		local t0, t1 = i * 3 / SO_NHIP, (i + 1) * 3 / SO_NHIP
		local cf, l = doan(t0, t1)
		local tb = (i * 3 + 1) / SO_NHIP
		for _, s in { -1, 1 } do
			denDem("DenCau", V3(0.7, 0.7, 0.7), g * CFrame.new(tb * dai, cao(tb) + 4.5, s * 4.5),
				V3(l - 0.1, 5.2, 0.8), cf * CFrame.new(0, 1.6, s * 4.55), RGB(255, 96, 44), false, den)
		end
	end
end

local function ngocSon(cha: Instance)
	local den = Instance.new("Model")
	den.Name = "Den"
	-- đền: 3 lớp nhà nối nhau + nhà bên phía tây, tường bao phía đông
	local g = CFrame.new(139.4, Y0, 303.5) * CFrame.Angles(0, math.rad(8.4), 0)
	local dn = Instance.new("Model")
	dn.Name = "DenNgocSon"
	nhaNgoi("NhaTruoc", g * CFrame.new(14, 0, 24), 54, 22, 11.5, dn, den)
	nhaNgoi("NhaGiua", g * CFrame.new(14, 0, -3), 50, 20, 13, dn, den)
	nhaNgoi("NhaSau", g * CFrame.new(14, 0, -28), 50, 20, 11.5, dn, den)
	nhaNgoi("NhaBen", g * CFrame.new(-30, 0, 2) * CFrame.Angles(0, math.pi / 2, 0), 34, 15, 9.5, dn, den)
	hop("TuongBao", V3(1, 5, 46), g * CFrame.new(42.5, 2.5, -14), VANG, V_VUA, dn)
	hop("NapTuong", V3(1.8, 0.7, 46.4), g * CFrame.new(42.5, 5.3, -14), NGOI, V_NGOI, dn)
	dn.Parent = cha

	-- đình Trấn Ba: nhà vuông không tường, 2 tầng mái
	local t = CFrame.new(158.8, Y0, 398.9) * CFrame.Angles(0, math.rad(8.9), 0)
	local tb = Instance.new("Model")
	tb.Name = "TranBa"
	hop("Nen", V3(34, 1.2, 30), t * CFrame.new(0, 0.6, 0), DA_BE, V_DA, tb)
	for _, i in { -1, 1 } do
		for _, j in { -1, 1 } do
			hop("TruDa", V3(1.5, 9.5, 1.5), t * CFrame.new(i * 12.5, 5.9, j * 11), GACH, V_DA, tb)
			tru("Cot", 0.75, 14, t * CFrame.new(i * 6.5, 1.2, j * 5.6), DO, V_GO, tb)
		end
	end
	maiNgoi(t * CFrame.new(0, 10.6, 0), 33, 30, 4.4, 17, 14.5, 3.4, tb)
	hop("CoDiem", V3(16, 2.8, 13.5), t * CFrame.new(0, 16, 0), VANG, V_VUA, tb)
	maiNgoi(t * CFrame.new(0, 17.2, 0), 21, 18.5, 5, 6, 0.8, 2.8, tb)
	hop("BoNoc", V3(7, 0.9, 1.1), t * CFrame.new(0, 22.5, 0), SONG, V_NGOI, tb)
	tb.Parent = cha
	-- đình không có tường nên không dùng khối sáng to (nhìn như hộp kính): đèn treo giữa đình, ánh hắt lên trần và xuống nền
	denDem("DenTran", V3(1.6, 1.6, 1.6), t * CFrame.new(0, 9.4, 0), V3(25, 0.7, 22), t * CFrame.new(0, 10.3, 0), MAU_AM, false, den)
	denDem("DenNen", V3(1, 0.3, 1), t * CFrame.new(0, 0.6, 0), V3(28, 0.08, 25), t * CFrame.new(0, 1.25, 0), MAU_AM, false, den)
	denDem("DenCoDiem", V3(1, 0.3, 1), t * CFrame.new(0, 0.6, 0), V3(16.4, 2.2, 13.9), t * CFrame.new(0, 16, 0), MAU_PHU, true, den)

	-- lầu Đắc Nguyệt: cổng 2 tầng ở đầu cầu phía đảo, cửa sổ tròn
	local l = CFrame.new(203.5, Y0, 280) * CFrame.Angles(0, math.rad(5.6), 0)
	local dl = Instance.new("Model")
	dl.Name = "DacNguyetLau"
	for _, s in { -1, 1 } do
		hop("Tuong", V3(9, 9.5, 5), l * CFrame.new(0, 4.75, s * 5.2), VANG, V_VUA, dl)
		local cs = hop("CuaTron", V3(0.3, 4.4, 4.4), l * CFrame.new(s * 3.8, 13.9, 0), CUA, V_GO, dl)
		cs.Shape = Enum.PartType.Cylinder
	end
	hop("Tuong", V3(9, 2.8, 5.6), l * CFrame.new(0, 8.1, 0), VANG, V_VUA, dl)
	hop("Go", V3(10.6, 0.8, 17), l * CFrame.new(0, 9.8, 0), SONG, V_NGOI, dl)
	hop("Tuong", V3(7.4, 7.4, 10.4), l * CFrame.new(0, 13.8, 0), VANG, V_VUA, dl)
	maiNgoi(l * CFrame.new(0, 17.4, 0), 12.5, 15.5, 3.8, 0.8, 9, 2.6, dl)
	hop("BoNoc", V3(1.1, 0.9, 10), l * CFrame.new(0, 21.5, 0), SONG, V_NGOI, dl)
	dl.Parent = cha
	denDem("DenLau1", V3(1, 0.3, 1), l * CFrame.new(0, 8.1, 0), V3(9.4, 9.2, 15.8), l * CFrame.new(0, 4.7, 0), MAU_PHU, true, den)
	denDem("DenLau2", V3(1, 0.3, 1), l * CFrame.new(0, 13, 0), V3(8, 7, 11), l * CFrame.new(0, 13.8, 0), MAU_PHU, true, den)

	cauTheHuc(cha, den)

	-- cây quanh đảo, sát mép nước
	local cx = Instance.new("Model")
	cx.Name = "Cay"
	for i, c in { { 83, 276, 1 }, { 82, 309, 0.9 }, { 88, 338, 1.1 }, { 112, 366, 1 }, { 184, 357, 0.95 }, { 199, 339, 1.05 }, { 207, 318, 0.9 }, { 181, 250, 1 }, { 102, 257, 0.9 }, { 130, 389, 0.8 } } do
		cayBon(c[1], c[2], c[3], V3((i % 3 - 1) * 1.6, 0, (i % 2) * 1.4 - 0.7), cx)
	end
	cx.Parent = cha
	den.Parent = cha
end

-- bờ hồ phía đông: cổng Đài Nghiên (đóng), Tháp Bút trên núi đá, cổng ngoài 4 trụ, cây. Người chơi đi tới được nên có va chạm.
local function thapBut(cha: Instance)
	local den = Instance.new("Model")
	den.Name = "Den"
	local g = CFrame.new(388, Y0, 295.6) * CFrame.Angles(0, math.rad(5), 0)
	local dn = Instance.new("Model")
	dn.Name = "DaiNghien"
	for _, s in { -1, 1 } do
		hop("Tuong", V3(4, 13, 7.6), g * CFrame.new(0, 6.5, s * 7.6), GACH, V_VUA, dn)
		hop("Tuong", V3(1, 8, 14), g * CFrame.new(0, 4, s * 18), GACH, V_VUA, dn)
		hop("NapTuong", V3(1.8, 0.7, 14.4), g * CFrame.new(0, 8.2, s * 18), NAP, V_DA, dn)
		hop("CanhCua", V3(0.6, 8.8, 3.75), g * CFrame.new(-0.6, 4.4, s * 1.9), CUA, V_GO, dn)
		hop("ThanhCua", V3(0.3, 0.5, 3.5), g * CFrame.new(-0.2, 3, s * 1.9), DO_DAM, V_GO, dn)
		hop("ThanhCua", V3(0.3, 0.5, 3.5), g * CFrame.new(-0.2, 6.4, s * 1.9), DO_DAM, V_GO, dn)
	end
	hop("Tuong", V3(4, 4.2, 7.8), g * CFrame.new(0, 10.9, 0), GACH, V_VUA, dn)
	hop("Go", V3(5.4, 0.8, 24.4), g * CFrame.new(0, 13.4, 0), NAP, V_DA, dn)
	-- nghiên đá trên nóc: đĩa tròn trên 3 chân
	for _, c in { { 1.5, 0 }, { -0.9, 1.6 }, { -0.9, -1.6 } } do
		hop("ChanNghien", Vector3.one * 1.5, g * CFrame.new(c[1], 14.4, c[2]), RGB(89, 97, 95), V_DA, dn).Shape = Enum.PartType.Ball
	end
	tru("Nghien", 3, 1.6, g * CFrame.new(0, 14.9, 0), RGB(89, 97, 95), Enum.Material.Slate, dn)
	tru("LongNghien", 2.2, 0.1, g * CFrame.new(0, 16.5, 0), RGB(50, 54, 54), Enum.Material.Slate, dn)
	-- tường nối 2 đầu cổng ra mép hồ: khoảng sân đầu cầu không vào được
	for _, d in { { -24.6, 370, 275.6 }, { 24.6, 366, 321.6 } } do
		local dau = (g * CFrame.new(0, 0, d[1])).Position
		local cuoi = V3(d[2], Y0, d[3])
		local cf = CFrame.lookAt((dau + cuoi) / 2, cuoi)
		local l = (cuoi - dau).Magnitude
		hop("Tuong", V3(1, 8, l + 1), cf * CFrame.new(0, 4, 0), GACH, V_VUA, dn)
		hop("NapTuong", V3(1.8, 0.7, l + 1.4), cf * CFrame.new(0, 8.2, 0), NAP, V_DA, dn)
	end
	vaCham(dn)
	dn.Parent = cha
	for i, s in { -1, 1 } do
		denDem("DenCong" .. i, V3(0.8, 1.3, 0.8), g * CFrame.new(2.4, 9, s * 5.4), V3(0.06, 10, 10), g * CFrame.new(5.5, 0.12, s * 5.4) * QUAY_X, MAU_AM, true, den)
		den:FindFirstChild("DenCong" .. i):FindFirstChild("VungSang").Shape = Enum.PartType.Cylinder
	end

	denDem("DenVach", V3(1, 0.3, 1), g * CFrame.new(0, 11, 0), V3(4.3, 12.8, 23.3), g * CFrame.new(0, 6.6, 0), MAU_PHU, true, den)
	thanhDen(V3(0.2, 0.22, 24), g * CFrame.new(2.75, 13.1, 0), den) -- viền đèn dưới gờ nóc
	dayBong(g * V3(2.6, 11.8, -11), g * V3(2.6, 11.8, 11), 1.6, 9, den)
	for _, s in { -1, 1 } do
		denDem("DenTuong", V3(0.5, 0.3, 0.5), g * CFrame.new(0, 5, s * 18), V3(1.3, 7.6, 14), g * CFrame.new(0, 4, s * 18.1), MAU_PHU, true, den)
		dayBong(g * V3(1, 7.9, s * 11.6), g * V3(1, 7.9, s * 24.8), 1.2, 5, den)
	end

	-- núi đá + Tháp Bút 5 tầng, ngọn hình ngòi bút
	local k = CFrame.new(515, Y0, 344)
	local tb = Instance.new("Model")
	tb.Name = "ThapBut"
	for i, d in {
		{ 30, 9, 28, 0, 1.5, 0, 12 }, { 24, 9, 23, -1.5, 4.5, 1, 40 }, { 17, 8, 17, 0.8, 8, -0.8, 65 }, { 12.5, 6, 12.5, 0, 10.5, 0, 20 },
		{ 12, 9, 10, -13, 2, 6, 25 }, { 10, 8, 11, 12.5, 2.2, -8, 50 }, { 11, 7, 9, 10, 2, 10.5, 70 }, { 9, 7, 10, -10, 2.6, -11, 15 }, { 7, 6, 7, -8.5, 7, 7.5, 33 }, { 7, 6, 6, 8, 7.2, -7, 10 },
	} do
		local nghieng = if i == 4 then 0 else ((i % 3) - 1) * 7
		hop("NuiDa", V3(d[1], d[2], d[3]), k * CFrame.new(d[4], d[5], d[6]) * CFrame.Angles(math.rad(nghieng), math.rad(d[7]), math.rad(((i + 1) % 3 - 1) * 6)), if i % 2 == 0 then RGB(140, 143, 133) else RGB(124, 128, 118), Enum.Material.Rock, tb)
	end
	local y = 13.3
	for i, d in { { 8, 7.4 }, { 7, 6.6 }, { 6, 5.8 }, { 5, 5 }, { 4, 4.2 } } do
		hop("Tang", V3(d[1], d[2], d[1]), k * CFrame.new(0, y + d[2] / 2, 0), RGB(183, 179, 165), V_DA, tb)
		hop("Go", V3(d[1] + 1, 0.6, d[1] + 1), k * CFrame.new(0, y + d[2], 0), RGB(151, 147, 138), V_DA, tb)
		denDem("DenThap" .. i, V3(1, 0.3, 1), k * CFrame.new(0, 14, 0), V3(d[1] + 0.4, d[2] - 0.5, d[1] + 0.4), k * CFrame.new(0, y + d[2] / 2, 0), MAU_PHU, false, den)
		-- viền đèn: 4 cạnh dưới gờ + 4 góc tháp
		local w = d[1] / 2
		for _, s in { -1, 1 } do
			thanhDen(V3(d[1] + 1.3, 0.2, 0.2), k * CFrame.new(0, y + d[2] - 0.2, s * (w + 0.55)), den)
			thanhDen(V3(0.2, 0.2, d[1] + 0.9), k * CFrame.new(s * (w + 0.55), y + d[2] - 0.2, 0), den)
			for _, r in { -1, 1 } do
				thanhDen(V3(0.22, d[2] - 1, 0.22), k * CFrame.new(s * (w + 0.1), y + d[2] / 2 - 0.1, r * (w + 0.1)), den)
			end
		end
		y += d[2] + 0.3
	end
	tru("CoBut", 1, 1, k * CFrame.new(0, y, 0), RGB(151, 147, 138), V_DA, tb)
	maiDoc(k * CFrame.new(0, y + 0.9, 0), 2.6, 2.6, 4, 0.3, 0.3, RGB(151, 147, 138), V_DA, tb)
	vaCham(tb)
	tb.Parent = cha

	-- cổng ngoài: 4 trụ + 2 mảng tường thấp, lối giữa để trống đi qua được
	local q = CFrame.new(546, Y0, 305) * CFrame.Angles(0, math.rad(5), 0)
	local cn = Instance.new("Model")
	cn.Name = "CongNgoai"
	for _, d in { { -15, 12 }, { -7, 17 }, { 7, 17 }, { 15, 12 } } do
		hop("Tru", V3(3, d[2], 3), q * CFrame.new(0, d[2] / 2, d[1]), GACH, V_VUA, cn)
		hop("Go", V3(3.9, 0.8, 3.9), q * CFrame.new(0, d[2] + 0.3, d[1]), NAP, V_DA, cn)
		hop("DauTru", V3(2, 2, 2), q * CFrame.new(0, d[2] + 1.6, d[1]), GACH, V_VUA, cn)
	end
	for _, s in { -1, 1 } do
		hop("Tuong", V3(1, 8, 5.2), q * CFrame.new(0, 4, s * 11), GACH, V_VUA, cn)
		hop("NapTuong", V3(1.8, 0.7, 5.2), q * CFrame.new(0, 8.2, s * 11), NAP, V_DA, cn)
	end
	vaCham(cn)
	cn.Parent = cha
	for i, d in { { -15, 12 }, { -7, 17 }, { 7, 17 }, { 15, 12 } } do
		denDem("DenTru" .. i, V3(1, 0.3, 1), q * CFrame.new(0, 5, d[1]), V3(3.3, d[2] - 0.2, 3.3), q * CFrame.new(0, d[2] / 2, d[1]), MAU_PHU, true, den)
		for _, s in { -1, 1 } do -- viền đèn dưới mũ trụ, 2 mặt trước / sau
			thanhDen(V3(0.2, 0.22, 3.9), q * CFrame.new(s * 2, d[2] - 0.15, d[1]), den)
		end
	end
	dayBong(q * V3(1.7, 16, -5.6), q * V3(1.7, 16, 5.6), 1.8, 7, den) -- cao trên 14 studs, xe và người đi dưới thoải mái
	for _, s in { -1, 1 } do
		dayBong(q * V3(1.7, 15.5, s * 8), q * V3(1.7, 11, s * 14.4), 1, 4, den)
	end

	-- cây bờ hồ
	local cx = Instance.new("Model")
	cx.Name = "Cay"
	for i, c in { { 406, 330, 1 }, { 445, 269, 1.05 }, { 420, 266, 0.95 }, { 482, 381, 1.1 }, { 554, 341, 1 }, { 536, 373, 0.95 }, { 492, 250, 1.1 }, { 509, 268, 1 } } do
		cayBon(c[1], c[2], c[3], V3((i % 3 - 1) * 1.6, 0, (i % 2) * 1.4 - 0.7), cx)
	end
	cayBon(384, 333.5, 0.95, V3(-7, -1, 0), cx) -- cây lộc vừng ngả ra mặt nước
	vaCham(cx)
	cx.Parent = cha
	den.Parent = cha
end

-- ===================== PHẦN 3: TRONG PHỐ =====================
-- Chỉ vỏ ngoài: cửa đóng, không chữ, không biểu tượng. Khối tàng hình "VaCham" chặn người và xe đúng bằng khuôn nhà.
local GO_NAU, GO_CUA = RGB(112, 66, 44), RGB(84, 48, 34)
local NGOI_CU: { Color3 } = { RGB(150, 78, 56), RGB(134, 72, 56), RGB(142, 88, 66) }
local TUONG_CU: { Color3 } = { RGB(222, 200, 148), RGB(214, 206, 184), RGB(206, 182, 134) }

local function chan(kt: Vector3, cf: CFrame, cha: Instance)
	local p = hop("VaCham", kt, cf, RGB(200, 200, 200), Enum.Material.SmoothPlastic, cha)
	p.Transparency = 1
	p.CanCollide = true
	p.CastShadow = false
end

-- 1 lớp nhà cổ: cf = giữa nền, mặt trước +Z; rong × sau = cỡ mái (kể cả hiên)
local function lopNha(cf: CFrame, rong: number, sau: number, cao: number, kieu: number, cha: Instance)
	local r, s = rong - 3.4, sau - 3.4
	hop("Nen", V3(r + 1.6, 0.8, s + 1.6), cf * CFrame.new(0, 0.4, 0), DA_BE, V_DA, cha)
	hop("Tuong", V3(r, cao, s * 0.74), cf * CFrame.new(0, 0.8 + cao / 2, -s * 0.11), TUONG_CU[kieu], V_VUA, cha)
	local n = math.clamp(math.floor(r / 9 + 0.5), 1, 7)
	local buoc = (r - 1.4) / n
	for i = 0, n do
		tru("Cot", 0.5, cao, cf * CFrame.new(-r / 2 + 0.7 + i * buoc, 0.8, s / 2 - 0.7), GO_NAU, V_GO, cha)
	end
	for i = 1, n do
		hop("Cua", V3(buoc - 2, cao * 0.76, 0.4), cf * CFrame.new(-r / 2 + 0.7 + (i - 0.5) * buoc, 0.8 + cao * 0.38, s * 0.26 + 0.1), GO_CUA, V_GO, cha)
	end
	local caoMai = math.clamp(math.min(rong, sau) * 0.38, 4, 10)
	local doc = rong >= sau -- nóc chạy theo cạnh dài
	maiDoc(cf * CFrame.new(0, 0.8 + cao, 0), rong, sau, caoMai, if doc then math.max(rong - 7, 1) else 0.8, if doc then 0.8 else math.max(sau - 7, 1), NGOI_CU[kieu], V_NGOI, cha)
	dauDao(cf * CFrame.new(0, 0.95 + cao, 0), rong - 0.8, sau - 0.8, 2.4, 0.6, SONG, V_NGOI, cha)
	hop("BoNoc", if doc then V3(math.max(rong - 6, 2), 0.9, 1.1) else V3(1.1, 0.9, math.max(sau - 6, 2)), cf * CFrame.new(0, 1.1 + cao + caoMai, 0), SONG, V_NGOI, cha)
	-- đèn hiên: 1 đèn lồng trơn giữa hiên + ánh hắt lên hàng cửa
	denDem("DenHien", V3(1, 1.3, 1), cf * CFrame.new(0, cao - 0.6, s / 2 - 0.7 - (if n % 2 == 0 then 1 else 0)), V3(r - 0.4, cao - 0.4, 0.06), cf * CFrame.new(0, 0.9 + cao / 2, s * 0.26 + 0.36), MAU_PHU, true, cha)
end

-- cổng + tường rào mặt trước: cf = giữa chân tường, mặt ngoài +Z
local function congTuong(cf: CFrame, rong: number, kieu: number, cha: Instance)
	local mau = TUONG_CU[kieu]
	local nua = rong / 2
	for _, s in { -1, 1 } do
		for _, x in { 3.6, nua - 0.9 } do
			local cao = if x == 3.6 then 11.5 else 9.5
			hop("TruCong", V3(1.5, cao, 1.5), cf * CFrame.new(s * x, cao / 2, 0), mau, V_VUA, cha)
			hop("MuTru", V3(2, 0.5, 2), cf * CFrame.new(s * x, cao + 0.25, 0), NAP, V_DA, cha)
		end
		local dai = nua - 1.6 - 4.3
		if dai > 0.4 then
			hop("TuongRao", V3(dai, 7, 0.9), cf * CFrame.new(s * (4.3 + dai / 2), 3.5, 0), mau, V_VUA, cha)
			hop("NapTuong", V3(dai, 0.6, 1.6), cf * CFrame.new(s * (4.3 + dai / 2), 7.3, 0), NGOI_CU[kieu], V_NGOI, cha)
		end
		hop("CanhCong", V3(2.8, 7.4, 0.4), cf * CFrame.new(s * 1.42, 3.7, 0), GO_CUA, V_GO, cha)
		-- mái cổng 2 dốc
		nem("MaiCong", V3(9.6, 1.9, 1.9), cf * CFrame.new(0, 9.3, s * 0.95) * CFrame.Angles(0, if s == 1 then math.pi else 0, 0), NGOI_CU[kieu], V_NGOI, cha)
	end
	hop("DamCong", V3(5.8, 1, 1), cf * CFrame.new(0, 7.9, 0), mau, V_VUA, cha)
	denDem("DenCong", V3(0.9, 1.2, 0.9), cf * CFrame.new(0, 6.7, 1), V3(5.6, 7, 0.06), cf * CFrame.new(0, 3.6, 0.26), MAU_PHU, true, cha)
end

-- { x, z, hướng mặt trước (độ, +Z quay quanh Y), rộng mặt tiền, sâu } -- mã nhà
-- Đo từ khối đỏ cũ, đã cắt phần chồng lên nhà bên và chọn cạnh quay ra phố / khoảng trống gần nhất.
local CHO_NHA_CO: { { number } } = {
	{ 852.7, -314.4, 1.1, 18.3, 44.4 }, -- 1507906001
	{ -2218, 187.7, 24.7, 84, 38.8 }, -- 1255802866
	{ -1966.5, -717.9, -5.9, 32.6, 62.4 }, -- 1557804659
	{ -1580.8, 46.3, 125.2, 27.2, 54.1 }, -- 700853377
	{ -1463.6, -1799.9, 171.9, 16.3, 71 }, -- 700853383
	{ -1292.5, -2382.2, -65.2, 23, 53.3 }, -- 1507896803
	{ -631, -2002.1, 3.2, 27.5, 106.8 }, -- 700840718
	{ 242.1, -2184.3, 19.5, 81.3, 27 }, -- 700840693
	{ -1663, -2518.1, -2.1, 18.4, 36.3 }, -- 700620997
	{ -372.1, -1744.5, 13.3, 49, 166.6 }, -- 700840711
	{ -1710.5, 272.3, -66.4, 60.9, 27.4 }, -- 700853374
	{ -1404.3, -993.2, 4, 27.4, 49.5 }, -- 1507957173
	{ -1881.5, -1702.9, 81.6, 39.5, 52.5 }, -- 1557804650
	{ 1204.4, -856.5, 113, 45.4, 24.8 }, -- 1212915428
	{ -1528.9, -1465.7, 168.5, 46.8, 28 }, -- 1511124667
	{ -1807.6, -842.4, -178.9, 19.9, 37.2 }, -- 700853379
	{ -1518.8, -227.5, 13.9, 23.5, 30.2 }, -- 1557804638
	{ -935.5, -1768.2, 122.9, 24, 57 }, -- 1557804643
	{ 84.3, -1920.8, 11.3, 76.7, 222 }, -- 700840708
	{ -425.1, 982.3, -65.2, 26.9, 55.9 }, -- 701882971
	{ -952, -3702.1, 131.1, 35.3, 41.1 }, -- 1289252435
}

local function nhaCoPho(cha: Instance)
	for i, c in CHO_NHA_CO do
		local W, D = c[4] - 0.6, c[5] - 0.6
		local g = CFrame.new(c[1], Y0, c[2]) * CFrame.Angles(0, math.rad(c[3]), 0)
		local kieu = (i - 1) % 3 + 1
		local m = Instance.new("Model")
		m.Name = "NhaCo" .. i
		local cao = if W < 20 then 9.5 else 10.5
		local mai = math.min(W, 62)
		if D < 42 then
			lopNha(g, mai, D, cao, kieu, m)
			chan(V3(mai - 2, 22, D - 2), g * CFrame.new(0, 11, 0), m)
		else
			-- sân gạch, tường rào 3 phía, cổng đóng, 1–3 lớp nhà
			hop("San", V3(W, 0.2, D), g * CFrame.new(0, 0, 0), RGB(150, 92, 70), Enum.Material.Brick, m)
			congTuong(g * CFrame.new(0, 0, D / 2 - 1), W, kieu, m)
			for _, s in { -1, 1 } do
				hop("TuongRao", V3(0.8, 6.5, D - 2), g * CFrame.new(s * (W / 2 - 0.4), 3.25, -1), TUONG_CU[kieu], V_VUA, m)
				hop("NapTuong", V3(1.2, 0.5, D - 2), g * CFrame.new(s * (W / 2 - 0.6), 6.75, -1), NGOI_CU[kieu], V_NGOI, m)
			end
			local so = if D > 150 then 3 elseif D > 90 then 2 else 1
			local sauLop = math.min(26, if so == 1 then D - 13 else 26)
			local zSau, zTruoc = -D / 2 + 0.6 + sauLop / 2, D / 2 - 13 - sauLop / 2
			for k = 1, so do
				local zz = if so == 1 then zSau else zTruoc + (zSau - zTruoc) * (k - 1) / (so - 1)
				lopNha(g * CFrame.new(0, 0, zz), math.min(mai, W - 1.8), sauLop, cao + (if k == so and so > 1 then 1.5 else 0), kieu, m)
				if k < so and W > 24 then -- cây ở khoảng sân giữa 2 lớp nhà
					local zc = zz + (zSau - zTruoc) / (so - 1) / 2
					for _, s in { -1, 1 } do
						local q = g * CFrame.new(s * (W / 2 - 8), 0, zc)
						cay(q.Position, 0.62, V3(0, 0, 0), m)
					end
				end
			end
			chan(V3(W, 24, D - 0.4), g * CFrame.new(0, 12, 0), m)
		end
		m.Parent = cha
	end
end

-- ===================== TRƯỚC NHÀ THỜ LỚN (anh 25/12: LED nhà thờ, cây thông, dãy quán) =====================
local GOC_NT = CFrame.new(-1175.1, Y0, 1131) * CFrame.Angles(0, math.rad(30.4), 0) -- +X = mặt tiền nhà thờ, −Z = phía phố Ấu Triệu

-- thanh LED thẳng nối 2 điểm (toạ độ theo g), sáng khi trời tối, thấy từ 250 m
local function led(g: CFrame, a: Vector3, b: Vector3, day: number, den: Instance)
	local dai = (b - a).Magnitude
	local dung = math.abs(b.Y - a.Y) > dai * 0.999
	local t = if dung
		then thanhDen(V3(day, dai, day), g * CFrame.new((a + b) / 2), den)
		else thanhDen(V3(day, day, dai), g * CFrame.lookAt((a + b) / 2, b), den);
	(t.Parent :: Instance):SetAttribute("Xa", 900)
end

-- LED viền ô vòm / vòng tròn trên mặt phẳng f (+Z quay ra ngoài)
local function ledVom(f: CFrame, bk: number, chan: number, den: Instance)
	for _, s in { -1, 1 } do
		led(f, V3(s * bk, 0, 0), V3(s * bk, chan, 0), 0.35, den)
	end
	for i = 0, 4 do
		local a, b = math.pi * i / 5, math.pi * (i + 1) / 5
		led(f, V3(math.cos(a) * bk, chan + math.sin(a) * bk, 0), V3(math.cos(b) * bk, chan + math.sin(b) * bk, 0), 0.35, den)
	end
end

local function ledNhaTho(den: Instance)
	local g = GOC_NT
	for _, s in { -1, 1 } do
		-- 2 tháp: cạnh đứng, gờ ngang, viền ô cửa
		for _, j in { -1, 1 } do
			local z = s * 24.5 + j * 9.6
			led(g, V3(116.1, 1, z), V3(116.1, 111.5, z), 0.45, den)
			led(g, V3(104 + j * 10, 1, s * 36.2), V3(104 + j * 10, 111.5, s * 36.2), 0.45, den)
		end
		for _, y in { 34, 66, 95, 107 } do
			led(g, V3(116.6, y, s * 24.5 - 11.9), V3(116.6, y, s * 24.5 + 11.9), 0.4, den)
			led(g, V3(91.6, y, s * 36.6), V3(116.4, y, s * 36.6), 0.4, den)
		end
		for _, d in { { 10, 15 }, { 40, 17 }, { 71, 16 } } do
			ledVom(g * CFrame.new(115.5, d[1], s * 24.5) * CFrame.Angles(0, math.pi / 2, 0), 3.4, d[2], den)
		end
		-- mái hồi giữa, khung cửa chính
		led(g, V3(112.3, 68.3, s * 14.4), V3(112.3, 81.2, 0), 0.45, den)
		led(g, V3(112.9, 0.8, s * 6.2), V3(112.9, 21.2, s * 6.2), 0.4, den)
		-- thân nhà: mép mái + các trụ ốp
		led(g, V3(-98, 44, s * 25.3), V3(92, 44, s * 25.3), 0.45, den)
		for i = 0, 7 do
			led(g, V3(-88 + i * 23.5, 1, s * 27.7), V3(-88 + i * 23.5, 38, s * 27.7), 0.35, den)
		end
	end
	led(g, V3(112.9, 21.2, -6.2), V3(112.9, 21.2, 6.2), 0.4, den)
	led(g, V3(113, 36, -14), V3(113, 36, 14), 0.4, den)
	led(g, V3(-90, 64.3, 0), V3(90, 64.3, 0), 0.45, den)
	for i = 0, 15 do
		local a, b = math.pi * i / 8, math.pi * (i + 1) / 8
		led(g, V3(112.8, 51 + math.cos(a) * 7.4, math.sin(a) * 7.4), V3(112.8, 51 + math.cos(b) * 7.4, math.sin(b) * 7.4), 0.4, den)
	end
	-- dây bóng võng giữa 2 tháp
	for _, y in { 92, 104 } do
		dayBong((g * CFrame.new(112, y, -13)).Position, (g * CFrame.new(112, y, 13)).Position, 5, 9, den)
	end
end

-- Cây thông trang trí cao ~18 m trước cửa, lệch về phía tháp phải để không che cửa chính và dãy quán bên trái. Cất / dựng riêng bằng mã "CayThong".
local function cayThong(cha: Instance)
	local g = GOC_NT * CFrame.new(156, 0, -25)
	local LA: { Color3 } = { RGB(38, 88, 52), RGB(46, 100, 58) }
	local MAU_CHAU: { Color3 } = { RGB(206, 48, 58), RGB(236, 188, 80), RGB(70, 130, 210), RGB(235, 235, 240) }
	local MAU_DEN: { Color3 } = { RGB(255, 96, 110), RGB(255, 206, 96), RGB(96, 176, 255), RGB(120, 235, 140) }
	local den = Instance.new("Model")
	den.Name = "Den"
	tru("ThamTuyet", 17, 0.35, g, RGB(238, 242, 246), Enum.Material.Sand, cha)
	tru("Than", 1.9, 10, g, RGB(92, 64, 44), V_GO, cha)
	local vong = 0
	for i, a in { 11.8, 10.4, 9, 7.6, 6.1, 4.6, 3 } do
		local y = 5.5 + (i - 1) * 7.6
		for k = 0, 1 do
			maiDoc(g * CFrame.new(0, y + k * 0.05, 0) * CFrame.Angles(0, k * math.pi / 4, 0), a * 2, a * 2, 11.5, a * 0.5, a * 0.5, LA[k + 1], Enum.Material.LeafyGrass, cha)
		end
		-- mép tán hình sao 16 đỉnh: 8 mũi nhọn, 8 khe
		local function dinh(k: number, ra: number, len: number): Vector3
			local goc = k * math.pi / 8
			local r = if k % 2 == 0 then a * math.sqrt(2) else a / math.cos(math.pi / 8)
			return V3(math.cos(goc) * (r + ra), y + len, math.sin(goc) * (r + ra))
		end
		for k = 0, 15 do
			led(g, dinh(k, 0.1, 0.1), dinh(k + 1, 0.1, 0.1), 0.32, den)
			if k % 2 == 0 then
				vong += 1
				-- quả châu treo ở mũi tán, bóng màu ở lưng tán
				local qc = hop("QuaChau", Vector3.one * (if i < 5 then 1.7 else 1.2), g * CFrame.new(dinh(k, -0.4, -0.8)), MAU_CHAU[vong % 4 + 1], Enum.Material.SmoothPlastic, cha)
				qc.Shape = Enum.PartType.Ball
				qc.Reflectance = 0.15
			end
			local goc = (k + 0.5) * math.pi / 8
			local len = if k % 2 == 0 then 5.4 else 2.6 -- 2 vòng so le trên lưng tán
			local r = a * (1.13 - 0.068 * len)
			local bm = hop("BongMau", Vector3.one * 0.95, g * CFrame.new(math.cos(goc) * r, y + len, math.sin(goc) * r), MAU_DEN[(k + i) % 4 + 1], Enum.Material.Neon, cha)
			bm.Shape = Enum.PartType.Ball
			bm.CastShadow = false
		end
	end
	-- bông tuyết trên ngọn
	for m = 0, 1 do
		for k = 0, 2 do
			local t = hop("BongTuyet", V3(0.5, 6, 0.5), g * CFrame.new(0, 64.6, 0) * CFrame.Angles(0, m * math.pi / 2, 0) * CFrame.Angles(k * math.pi / 3, 0, 0), RGB(255, 240, 205), Enum.Material.Neon, cha)
			t.CastShadow = false
		end
	end
	-- hộp quà quanh gốc
	for k = 0, 9 do
		local goc = k * math.pi / 5 + 0.2
		local c = 2.2 + (k * 7 % 4) * 0.45
		local q = g * CFrame.new(math.cos(goc) * 12.6, 0.35 + c / 2, math.sin(goc) * 12.6) * CFrame.Angles(0, k * 1.3, 0)
		hop("HopQua", V3(c, c, c), q, MAU_CHAU[k % 4 + 1], Enum.Material.SmoothPlastic, cha)
		hop("Ruy", V3(c + 0.06, c + 0.06, 0.4), q, MAU_CHAU[(k + 1) % 4 + 1], Enum.Material.SmoothPlastic, cha)
		hop("Ruy", V3(0.4, c + 0.06, c + 0.06), q, MAU_CHAU[(k + 1) % 4 + 1], Enum.Material.SmoothPlastic, cha)
	end
	-- hàng rào trắng thấp
	for k = 0, 15 do
		local a, b = k * math.pi / 8, (k + 1) * math.pi / 8
		local p, q = V3(math.cos(a) * 16.6, 0, math.sin(a) * 16.6), V3(math.cos(b) * 16.6, 0, math.sin(b) * 16.6)
		hop("CocRao", V3(0.5, 2.6, 0.5), g * CFrame.new(p + V3(0, 1.3, 0)), RGB(245, 245, 245), V_GO, cha)
		hop("ThanhRao", V3(0.25, 0.4, (q - p).Magnitude), g * CFrame.lookAt((p + q) / 2 + V3(0, 1.9, 0), q + V3(0, 1.9, 0)), RGB(245, 245, 245), V_GO, cha)
	end
	chan(V3(26, 60, 26), g * CFrame.new(0, 30, 0), cha)
	den.Parent = cha
end

-- biển chữ chung chung (không tên thương hiệu)
local function bienChu(kt: Vector3, cf: CFrame, chu: string, nen: Color3, mauChu: Color3, cha: Instance)
	local p = hop("BienHieu", kt, cf, nen, Enum.Material.SmoothPlastic, cha)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- mặt +Z
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0 -- tối vẫn đọc được
	local t = Instance.new("TextLabel")
	t.BackgroundColor3 = nen
	t.BorderSizePixel = 0
	t.Size = UDim2.fromScale(1, 1)
	t.TextScaled = true
	t.TextColor3 = mauChu
	t.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
	t.Text = chu
	t.Parent = gui
	gui.Parent = p
end

-- chỗ đứng cho chủ quán / khách: Client/PhoBanHang tự dựng người khi có người chơi ở gần
local function choNguoi(vai: string, cf: CFrame, nhin: Vector3, cha: Instance)
	local dau = cf.Position
	local p = hop("ChoNguoi", V3(0.2, 0.2, 0.2), CFrame.lookAt(dau, dau + cf:VectorToWorldSpace(nhin)), RGB(255, 255, 255), Enum.Material.SmoothPlastic, cha)
	p.Transparency = 1
	p.CastShadow = false
	p:SetAttribute("Vai", vai)
	p:SetAttribute("DemMo", true)
	CollectionService:AddTag(p, "ChoNguoiCuaHang")
end

-- mốc ẩn cho ServerModules/QuanAnVao: "GheAnSan" = mặt ghế ngồi gọi món, "ChaoSan" = trước quầy (chủ quán chào)
local function mocQuan(tag: string, cf: CFrame, quan: number, cha: Instance): Part
	local p = hop(tag, V3(0.2, 0.2, 0.2), cf, RGB(255, 255, 255), Enum.Material.SmoothPlastic, cha)
	p.Transparency = 1
	p.CastShadow = false
	p:SetAttribute("QuanAn", quan)
	CollectionService:AddTag(p, tag)
	return p
end

local TRE = RGB(196, 160, 104)
-- hàng bày trên mặt quầy: cf = giữa mặt quầy, rộng ~10, sâu ~2
local BAY_HANG: { [string]: (CFrame, Instance) -> () } = {
	TraChanh = function(cf, cha)
		for i = 0, 5 do
			local c = tru("CocTraChanh", 0.42, 1.2, cf * CFrame.new(-4.4 + i * 0.95, 0, if i % 2 == 0 then 0.45 else -0.3), RGB(222, 226, 120), Enum.Material.SmoothPlastic, cha)
			c.Transparency = 0.12
		end
		tru("BinhTra", 0.85, 2, cf * CFrame.new(2, 0, -0.1), RGB(206, 176, 84), Enum.Material.SmoothPlastic, cha).Transparency = 0.2
		tru("RoChanh", 1, 0.6, cf * CFrame.new(4, 0, 0), TRE, V_GO, cha)
		for i = 0, 4 do
			local a = i * math.pi * 2 / 5
			hop("QuaChanh", Vector3.one * 0.75, cf * CFrame.new(4 + math.cos(a) * 0.5, 0.75, math.sin(a) * 0.5), if i % 2 == 0 then RGB(120, 176, 60) else RGB(236, 214, 70), Enum.Material.SmoothPlastic, cha).Shape = Enum.PartType.Ball
		end
	end,
	HuongDuong = function(cf, cha)
		for i = -1, 1 do
			tru("MetTre", 1.25, 0.5, cf * CFrame.new(i * 2.9 - 0.6, 0, 0), TRE, V_GO, cha)
			tru("HatHuongDuong", 1.05, 0.75, cf * CFrame.new(i * 2.9 - 0.6, 0, 0), RGB(58, 52, 50), Enum.Material.Pebble, cha)
		end
		for i = 0, 2 do
			hop("TuiGiay", V3(0.8, 1.3, 0.6), cf * CFrame.new(4.2, 0.65, -0.7 + i * 0.7), RGB(214, 178, 126), Enum.Material.SmoothPlastic, cha)
		end
	end,
	XoiCom = function(cf, cha)
		for i = 0, 1 do
			local q = cf * CFrame.new(-3.4 + i * 3.2, 0, 0)
			tru("ThungXoi", 1.35, 1, q, TRE, V_GO, cha)
			tru("XoiCom", 1.15, 1.35, q, RGB(150, 182, 84), Enum.Material.Sand, cha)
			tru("DauXanh", 0.7, 1.5, q, RGB(240, 208, 104), Enum.Material.Sand, cha)
		end
		tru("LaSen", 1.2, 0.3, cf * CFrame.new(2.6, 0, 0), RGB(62, 116, 58), Enum.Material.SmoothPlastic, cha)
		for i = 0, 2 do
			hop("GoiXoi", V3(0.9, 0.6, 0.9), cf * CFrame.new(4.4, 0.3, -0.9 + i * 0.95) * CFrame.Angles(0, i * 0.4, 0), RGB(74, 130, 64), Enum.Material.SmoothPlastic, cha)
		end
	end,
}

-- 1 nhà ống bán hàng: cf = giữa chân mặt tiền, +Z ra phố; tầng 1 mở, tầng trên có ban công
local function nhaQuan(cf: CFrame, rong: number, tang: number, mau: Color3, bat: Color3, hang: string, chu: string, nenBien: Color3, mauChu: Color3, maiNgoiCu: boolean, cha: Instance, den: Instance)
	local SAU, T1, GO_XANH, TRANG = 25, 11, RGB(62, 98, 84), RGB(240, 236, 224)
	local cao = tang * 12.1
	hop("NenQuan", V3(rong, 0.16, 8.4), cf * CFrame.new(0, 0.08, -4), RGB(176, 120, 92), Enum.Material.SmoothPlastic, cha)
	hop("Than", V3(rong, T1, SAU - 8), cf * CFrame.new(0, T1 / 2, -8 - (SAU - 8) / 2), TRANG, V_VUA, cha).CanCollide = true
	hop("Than", V3(rong, cao - T1, SAU), cf * CFrame.new(0, (cao + T1) / 2, -SAU / 2), mau, V_VUA, cha).CanCollide = true
	for _, s in { -1, 1 } do
		hop("Tru", V3(1, T1, 8), cf * CFrame.new(s * (rong / 2 - 0.5), T1 / 2, -4), mau, V_VUA, cha).CanCollide = true
	end
	bienChu(V3(rong - 1.6, 2.4, 0.35), cf * CFrame.new(0, T1 + 1.3, 0.2), chu, nenBien, mauChu, cha)
	-- bạt che kẻ sọc
	local buoc = (rong - 1) / 6
	for i = 0, 5 do
		hop("BatChe", V3(buoc, 0.14, 4.2), cf * CFrame.new(-rong / 2 + 0.5 + (i + 0.5) * buoc, T1 - 0.75, 1.95) * CFrame.Angles(math.rad(20), 0, 0), if i % 2 == 0 then bat else TRANG, Enum.Material.Fabric, cha)
	end
	-- quầy + kệ sau + người
	hop("Quay", V3(11, 3.1, 2.2), cf * CFrame.new(-1.6, 1.7, -2.6), RGB(140, 96, 62), V_GO, cha).CanCollide = true
	BAY_HANG[hang](cf * CFrame.new(-1.6, 3.25, -2.6), cha)
	hop("Ke", V3(rong - 5, 0.3, 1.3), cf * CFrame.new(0, 5.6, -7.3), RGB(140, 96, 62), V_GO, cha)
	hop("HangKe", V3(rong - 6, 1.3, 0.9), cf * CFrame.new(0, 6.4, -7.3), bat, Enum.Material.SmoothPlastic, cha)
	choNguoi("Chu", cf * CFrame.new(-1.6, 0.16, -5), V3(0, 0, 1), cha)
	choNguoi("Khach", cf * CFrame.new(2.2, 0.05, 0.6), V3(-0.4, 0, -1), cha)
	denDem("DenQuan", V3(rong - 6, 0.3, 0.4), cf * CFrame.new(0, T1 - 0.3, -4.5), V3(rong - 2.2, T1 - 0.4, 0.06), cf * CFrame.new(0, T1 / 2, -7.94), MAU_AM, false, den)
	-- 1 đèn thật nhỏ, không đổ bóng, cho thấy hàng trên quầy lúc tối
	local pl = Instance.new("PointLight")
	pl.Color, pl.Range, pl.Brightness, pl.Shadows = RGB(255, 222, 170), 15, 0.9, false
	pl.Parent = hop("DenTran", V3(2, 0.2, 0.5), cf * CFrame.new(0, T1 - 1.2, -3), RGB(250, 244, 226), Enum.Material.SmoothPlastic, cha)
	-- các tầng trên
	for t = 2, tang do
		local y = (t - 1) * 12.1
		if t > 2 then
			hop("BanCong", V3(rong - 1, 0.4, 2.6), cf * CFrame.new(0, y, 1.3), TRANG, V_VUA, cha)
			hop("LanCan", V3(rong - 1, 0.25, 0.25), cf * CFrame.new(0, y + 3, 2.5), RGB(52, 56, 60), Enum.Material.Metal, cha)
			for i = 0, 6 do
				hop("LanCan", V3(0.16, 2.8, 0.16), cf * CFrame.new(-rong / 2 + 0.6 + i * (rong - 1.2) / 6, y + 1.6, 2.5), RGB(52, 56, 60), Enum.Material.Metal, cha)
			end
		end
		for _, s in { -1, 1 } do
			local day, caoCua = if t == 2 then y + 3 else y + 0.3, if t == 2 then 6 else 8
			hop("KhungCua", V3(5, caoCua + 0.6, 0.2), cf * CFrame.new(s * rong * 0.23, day + caoCua / 2, 0.08), TRANG, V_VUA, cha)
			if (t + tang) % 2 == 0 and s == 1 then -- ô cửa có người ở nhà, tối sáng đèn
				denDem("DenCuaSo", V3(4, caoCua, 0.1), cf * CFrame.new(s * rong * 0.23, day + caoCua / 2, 0.16), V3(0.2, 0.2, 0.2), cf * CFrame.new(0, y + 5, -3), MAU_AM, true, den)
			else
				hop("CanhCua", V3(4.2, caoCua, 0.3), cf * CFrame.new(s * rong * 0.23, day + caoCua / 2, 0.14), GO_XANH, Enum.Material.WoodPlanks, cha)
			end
		end
	end
	if maiNgoiCu then
		maiDoc(cf * CFrame.new(0, cao, -SAU / 2), rong, SAU + 1.6, 6, rong - 0.4, 0.8, NGOI_CU[2], V_NGOI, cha)
	else
		hop("GoMai", V3(rong, 0.8, SAU + 1), cf * CFrame.new(0, cao + 0.4, -SAU / 2 + 0.5), TRANG, V_VUA, cha)
		hop("LanCanMai", V3(rong, 2.4, 0.6), cf * CFrame.new(0, cao + 2, 0.2), mau, V_VUA, cha)
		tru("BonNuoc", 2, 4.4, cf * CFrame.new(rong * 0.2, cao + 0.8, -SAU * 0.7), RGB(196, 202, 206), Enum.Material.Metal, cha)
	end
end

-- Dãy 4 nhà bán trà chanh, hướng dương, xôi cốm bên TRÁI khi đứng nhìn vào nhà thờ (anh sửa 25/12), quay mặt ra sân + bàn ghế nhựa.
-- Khối nhà trong lõi 1361712264 vướng chỗ nên lùi ra sau 12 studs (khối gốc cất ở _DiTichTho).
local function quanNhaTho(cha: Instance)
	local den = Instance.new("Model")
	den.Name = "Den"
	local g = GOC_NT * CFrame.new(186, 0, 61) * CFrame.Angles(0, math.rad(180 - 5.9), 0) -- +Z quay ra sân, lưng song song nhà số 2 Nhà Chung
	local lui = GOC_NT * CFrame.new(162.1, 0, 101.5) * CFrame.Angles(0, math.rad(174.3), 0)
	hop("NhaLui", V3(28.6, 38.4, 25.2), lui * CFrame.new(0, 17.2, 0), RGB(232, 214, 160), V_VUA, cha).CanCollide = true
	hop("BonNuoc", V3(4, 2.6, 2.6), lui * CFrame.new(-3.4, 37.7, 1.5), RGB(205, 208, 212), Enum.Material.Metal, cha)
	local XANH, NAU, TRANG = RGB(44, 122, 74), RGB(92, 56, 30), RGB(255, 252, 240)
	local R = 18.6
	for i, n in {
		{ 3, RGB(236, 208, 134), XANH, "TraChanh", "TRÀ CHANH", XANH, TRANG, true },
		{ 2, RGB(214, 224, 206), RGB(226, 160, 50), "HuongDuong", "HƯỚNG DƯƠNG", RGB(250, 206, 78), NAU, true },
		{ 4, RGB(240, 224, 196), RGB(104, 150, 70), "XoiCom", "XÔI CỐM", RGB(98, 142, 62), TRANG, false },
		{ 3, RGB(226, 190, 150), RGB(190, 70, 60), "TraChanh", "TRÀ CHANH · HƯỚNG DƯƠNG", RGB(176, 60, 52), TRANG, true },
	} :: { any } do
		local m = Instance.new("Model")
		m.Name = "Nha" .. i
		nhaQuan(g * CFrame.new((i - 2.5) * R, 0, 0), R, n[1], n[2], n[3], n[4], n[5], n[6], n[7], n[8], m, den)
		mocQuan("ChaoSan", g * CFrame.new((i - 2.5) * R - 1.6, 0.16, -1.8), 7000 + i, m):SetAttribute("Kieu", "SanNhaTho")
		m.Parent = cha
	end
	-- bàn thấp + ghế nhựa trên sân, ngay trước cửa quán
	local GHE: { Color3 } = { RGB(206, 52, 52), RGB(40, 104, 190), RGB(46, 140, 90) }
	local san = Instance.new("Model")
	san.Name = "BanGhe"
	for h = 0, 1 do
		for i = 0, 4 do
			local q = g * CFrame.new(-33 + i * 15.5 + h * 5, 0, 9.5 + h * 7.5) * CFrame.Angles(0, (i * 3 + h) * 0.5, 0)
			hop("Ban", V3(2.3, 0.25, 2.3), q * CFrame.new(0, 1.6, 0), GHE[(i + h + 1) % 3 + 1], Enum.Material.SmoothPlastic, san)
			hop("ChanBan", V3(1.5, 1.5, 1.5), q * CFrame.new(0, 0.75, 0), GHE[(i + h + 1) % 3 + 1], Enum.Material.SmoothPlastic, san)
			for k = 0, 3 do
				local v = q * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, 0, 2.7)
				hop("Ghe", V3(1.3, 1.25, 1.3), v * CFrame.new(0, 0.63, 0), GHE[(i + h) % 3 + 1], Enum.Material.SmoothPlastic, san)
				-- ngồi gọi món được: ghế thuộc quán ngay trước mặt (mã 7001–7004, Shared/NangLuongChung.THUC_DON)
				local quan = 7000 + math.clamp(math.floor((-33 + i * 15.5 + h * 5) / R + 2) + 1, 1, 4)
				local mg = mocQuan("GheAnSan", v * CFrame.new(0, 1.26, 0), quan, san)
				mg:SetAttribute("BanCao", 0.47)
				mg:SetAttribute("BanCach", 2.7)
			end
			-- đồ bày sẵn ở góc bàn, chừa chỗ trước mặt từng ghế cho món gọi
			for _, s in { -1, 1 } do
				tru("CocTraChanh", 0.24, 0.75, q * CFrame.new(s * 0.84, 1.72, s * 0.84), RGB(222, 226, 120), Enum.Material.SmoothPlastic, san)
			end
			tru("DiaHuongDuong", 0.3, 0.14, q * CFrame.new(0.8, 1.72, -0.8), RGB(58, 52, 50), Enum.Material.Pebble, san)
		end
	end
	-- dây bóng đèn trên chỗ ngồi
	for _, z in { 5.8, 20.5 } do
		local dau: Vector3? = nil
		for i = 0, 3 do
			local c = g * CFrame.new(-37.5 + i * 25, 0, z)
			tru("CotDay", 0.22, 10.5, c, RGB(60, 60, 64), Enum.Material.Metal, san)
			local dinh = c.Position + V3(0, 10.3, 0)
			if dau then
				dayBong(dau, dinh, 1.5, 6, den)
			end
			dau = dinh
		end
	end
	choNguoi("Khach", g * CFrame.new(-25, 0.05, 14), V3(1, 0, 0.3), san)
	choNguoi("Khach", g * CFrame.new(7, 0.05, 13), V3(-1, 0, 0.2), san)
	san.Parent = cha
	den.Parent = cha
end

-- Nhà thờ Lớn: chỉ vỏ đá xám, 2 tháp chuông vuông cao 31,5 m, dài 65 m. Không thánh giá, không tượng, không chữ.
local function nhaThoLon(cha: Instance)
	local DA, DA2, DA3, KINH = RGB(143, 141, 134), RGB(124, 122, 116), RGB(104, 102, 98), RGB(52, 64, 72)
	local g = CFrame.new(-1175.1, Y0, 1131) * CFrame.Angles(0, math.rad(30.4), 0) -- +X = mặt tiền, quay ra phố Nhà Thờ
	hop("Nen", V3(233, 1, 74), g * CFrame.new(0, 0.2, 0), NAP, V_DA, cha)
	-- thân nhà + mái dốc
	hop("Than", V3(190, 44, 46), g * CFrame.new(-1, 22, 0), DA, V_DA, cha)
	maiDoc(g * CFrame.new(-1, 44, 0), 196, 50, 20, 180, 0.8, RGB(112, 80, 68), V_NGOI, cha)
	tru("HauCung", 19, 38, g * CFrame.new(-96, 0, 0), DA, V_DA, cha)
	tru("MaiHauCung", 20, 1.2, g * CFrame.new(-96, 38, 0), DA3, V_DA, cha)
	for i = 0, 7 do
		for _, s in { -1, 1 } do
			local x = -88 + i * 23.5
			hop("TruOp", V3(3.4, 38, 5), g * CFrame.new(x, 19, s * 25), DA2, V_DA, cha)
			nem("DauTruOp", V3(3.4, 5, 5), g * CFrame.new(x, 40.5, s * 25) * CFrame.Angles(0, if s == 1 then math.pi else 0, 0), DA2, V_DA, cha)
			if i < 7 then
				hop("CuaSo", V3(6, 18, 0.6), g * CFrame.new(x + 11.75, 21, s * 23.1), KINH, Enum.Material.SmoothPlastic, cha)
				local v = tru("VomCuaSo", 3, 0.6, g * CFrame.new(x + 11.75, 30, s * 23.1), KINH, Enum.Material.SmoothPlastic, cha)
				v.CFrame = g * CFrame.new(x + 11.75, 30, s * 23.1) * CFrame.Angles(0, math.pi / 2, 0)
			end
		end
	end
	-- mặt tiền: 2 tháp + phần giữa
	for _, s in { -1, 1 } do
		local t = g * CFrame.new(104, 0, s * 24.5)
		hop("Thap", V3(22, 106, 21), t * CFrame.new(0, 53, 0), DA, V_DA, cha)
		for _, i in { -1, 1 } do
			for _, j in { -1, 1 } do
				hop("TruGoc", V3(3.8, 112, 3.8), t * CFrame.new(i * 10, 56, j * 9.6), DA2, V_DA, cha)
			end
		end
		for _, y in { 34, 66, 95 } do
			hop("GoThap", V3(24.8, 1.6, 23.8), t * CFrame.new(0, y, 0), DA3, V_DA, cha)
		end
		hop("DinhThap", V3(24.8, 1.6, 23.8), t * CFrame.new(0, 107, 0), DA3, V_DA, cha)
		-- cửa sổ vòm tối 3 tầng ở mặt trước và mặt ngoài
		for _, d in { { 10, 15 }, { 40, 17 }, { 71, 16 } } do
			for _, f in { t * CFrame.new(11.05, d[1], 0) * CFrame.Angles(0, math.pi / 2, 0), t * CFrame.new(0, d[1], s * 10.55) } do
				hop("CuaThap", V3(6, d[2], 0.4), f * CFrame.new(0, d[2] / 2, 0), KINH, Enum.Material.SmoothPlastic, cha)
				local v = tru("VomThap", 3, 0.4, f, KINH, Enum.Material.SmoothPlastic, cha)
				v.CFrame = f * CFrame.new(0, d[2], 0) * CFrame.Angles(0, math.pi / 2, 0)
			end
		end
	end
	hop("Giua", V3(18, 68, 29), g * CFrame.new(103, 34, 0), DA, V_DA, cha)
	hop("GoGiua", V3(19.4, 1.6, 29), g * CFrame.new(103, 36, 0), DA3, V_DA, cha)
	for _, s in { -1, 1 } do
		nem("DauHoi", V3(18, 13, 14.5), g * CFrame.new(103, 74.5, s * 7.25) * CFrame.Angles(0, if s == 1 then math.pi else 0, 0), DA2, V_DA, cha)
	end
	local cs = tru("VienCuaTron", 7, 0.6, g, DA3, V_DA, cha)
	cs.CFrame = g * CFrame.new(112.2, 51, 0)
	local ct = tru("CuaTron", 5.6, 0.6, g, KINH, Enum.Material.SmoothPlastic, cha)
	ct.CFrame = g * CFrame.new(112.4, 51, 0)
	hop("VienCua", V3(0.8, 21, 12), g * CFrame.new(112.2, 10.5, 0), DA3, V_DA, cha)
	hop("CuaChinh", V3(0.6, 17, 8.6), g * CFrame.new(112.6, 9, 0), GO_CUA, V_GO, cha)
	for i = 1, 3 do
		hop("BacThem", V3(1.6, 1.2 - i * 0.3, 26), g * CFrame.new(112.2 + i * 1.5, 0.6 + (1.2 - i * 0.3) / 2 - 0.3, 0), NAP, V_DA, cha)
	end
	chan(V3(196, 40, 56), g * CFrame.new(-1, 20, 0), cha)
	chan(V3(28, 40, 38), g * CFrame.new(-102, 20, 0), cha)
	chan(V3(23, 60, 73), g * CFrame.new(104, 30, 0), cha)
	-- đèn đêm: hắt mặt tiền + sáng trong cửa sổ, bóng đo khoảng cách giấu trong tường
	local BONG, trong = V3(1, 0.3, 1), CFrame.new(0, 3, 0)
	local den = Instance.new("Model")
	den.Name = "Den"
	for _, s in { -1, 1 } do
		denDem("DenThap", BONG, g * CFrame.new(104, 3, s * 24.5), V3(0.06, 104, 16.4), g * CFrame.new(115.35, 54, s * 24.5), MAU_PHU, true, den)
		denDem("DenThan", BONG, g * trong, V3(186, 40, 0.06), g * CFrame.new(-1, 21, s * 23.5), MAU_PHU, true, den)
	end
	denDem("DenGiua", BONG, g * CFrame.new(103, 3, 0), V3(0.06, 66, 28), g * CFrame.new(113, 34, 0), MAU_PHU, true, den)
	denDem("DenCuaTron", BONG, g * CFrame.new(103, 4, 0), V3(0.06, 9, 9), g * CFrame.new(112.85, 51, 0), MAU_AM, false, den)
	local vt = (den :: any).DenCuaTron.VungSang :: Part
	vt.Shape = Enum.PartType.Cylinder -- tròn theo cửa
	ledNhaTho(den)
	den.Parent = cha
end

-- bồn hoa tròn: bó đá, cỏ, 2 vòng hoa đồng tâm và bụi cây cắt tròn
local function bonHoa(cha: Instance)
	local HOA: { Color3 } = { RGB(226, 120, 160), RGB(244, 240, 232), RGB(168, 110, 190), RGB(238, 160, 90) }
	for i, c in { { 648.4, 172.2, 6.5 }, { 375.6, 2256.2, 19 } } do
		local g = CFrame.new(c[1], Y0, c[2])
		local r = c[3]
		local m = Instance.new("Model")
		m.Name = "BonHoa" .. i
		tru("BoDa", r, 1.4, g * CFrame.new(0, -0.2, 0), GACH, V_DA, m).CanCollide = true
		tru("Co", r - 0.8, 1.5, g * CFrame.new(0, -0.1, 0), RGB(96, 140, 70), Enum.Material.Grass, m).CanCollide = true
		tru("Hoa", r * 0.78, 1.8, g * CFrame.new(0, -0.1, 0), HOA[1], Enum.Material.LeafyGrass, m)
		tru("Co", r * 0.6, 2, g * CFrame.new(0, -0.1, 0), RGB(84, 128, 62), Enum.Material.LeafyGrass, m)
		tru("Hoa", r * 0.44, 2.3, g * CFrame.new(0, -0.1, 0), HOA[2], Enum.Material.LeafyGrass, m)
		tru("Hoa", r * 0.28, 2.7, g * CFrame.new(0, -0.1, 0), HOA[3], Enum.Material.LeafyGrass, m)
		local bui = hop("BuiCay", Vector3.one * r * 0.4, g * CFrame.new(0, 2.6 + r * 0.1, 0), MAU_LA[2], Enum.Material.LeafyGrass, m)
		bui.Shape = Enum.PartType.Ball
		local so = if r > 10 then 12 else 6
		for k = 1, so do
			local a = k / so * math.pi * 2
			local b = hop("BuiHoa", Vector3.one * r * 0.17, g * CFrame.new(math.cos(a) * r * 0.69, 1.6 + r * 0.02, math.sin(a) * r * 0.69), if k % 2 == 0 then HOA[4] else MAU_LA[4], Enum.Material.LeafyGrass, m)
			b.Shape = Enum.PartType.Ball
		end
		m.Parent = cha
	end
end

-- ===================== BẢNG DI TÍCH =====================
type DiTich = { maNha: { string }, dung: (Instance) -> (), gan: boolean? } -- gan = trên bờ, tải theo khoảng cách như nhà thường
local DS: { [string]: DiTich } = {
	ThapRua = { maNha = { "178995269" }, dung = thapRua },
	NgocSon = { maNha = { "178995262", "178995271" }, dung = ngocSon },
	ThapBut = { maNha = { "1580455261" }, dung = thapBut, gan = true },
	NhaThoLon = { maNha = { "28912942" }, dung = nhaThoLon, gan = true },
	CayThong = { maNha = {}, dung = cayThong, gan = true },
	QuanNhaTho = { maNha = { "1361712264" }, dung = quanNhaTho, gan = true },
	-- 2 mã cuối nằm lọt trong nhà cao hơn nên chỉ cất khối đỏ, không dựng
	NhaCoPho = { maNha = {
		"1507906001", "1255802866", "1557804659", "700853377", "700853383", "1507896803",
		"700840718", "700840693", "700620997", "700840711", "700853374", "1507957173",
		"1557804650", "1212915428", "1511124667", "700853379", "1557804638", "1557804643",
		"700840708", "701882971", "1289252435", "1510732443", "700620994",
	}, dung = nhaCoPho, gan = true },
	BonHoa = { maNha = { "700853410", "1220678563" }, dung = bonHoa, gan = true },
}

-- ===================== CHẠY =====================
local function layKhu(): Instance
	assert(not RunService:IsRunning(), "Chỉ chạy công cụ ở chế độ Edit")
	local khu = workspace:FindFirstChild("Khu1")
	assert(khu, "Chưa có Workspace/Khu1")
	return khu
end

local function timNha(khu: Instance, ma: string): (Instance?, Instance?)
	local nha = khu:FindFirstChild("Nha")
	if nha then
		for _, o in nha:GetChildren() do
			local m = o:FindFirstChild("Nha_" .. ma)
			if m then
				return m, o
			end
		end
	end
	return nil, nil
end

local function demKhoi(m: Instance): number
	local n = 0
	for _, c in m:GetDescendants() do
		if c:IsA("BasePart") then
			n += 1
		end
	end
	return n
end

local function cacMa(ma: string?): { string }
	if ma then
		assert(DS[ma], "Không có di tích " .. ma)
		return { ma }
	end
	local t = {}
	for k in DS do
		table.insert(t, k)
	end
	table.sort(t)
	return t
end

function M.Dung(ma: string?): string
	local khu = layKhu()
	local kq = {}
	for _, k in cacMa(ma) do
		local thuMuc = khu:FindFirstChild("DiTich")
		if not thuMuc then
			thuMuc = Instance.new("Folder")
			assert(thuMuc)
			thuMuc.Name = "DiTich"
			thuMuc.Parent = khu
		end
		-- dựng xong ở ngoài rồi mới thay, lỗi giữa chừng thì bản đồ còn nguyên
		local m = Instance.new("Model")
		m.Name = k
		if not DS[k].gan then
			m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- nhìn từ khắp bờ hồ, luôn tải sẵn (ảnh check-in không thiếu tháp)
		end
		DS[k].dung(m)
		local cat = ServerStorage:FindFirstChild(TEN_CAT)
		if not cat then
			cat = Instance.new("Folder")
			assert(cat)
			cat.Name = TEN_CAT
			cat.Parent = ServerStorage
		end
		for _, maNha in DS[k].maNha do
			local nha, o = timNha(khu, maNha)
			if nha and o then
				local cu = cat:FindFirstChild(nha.Name)
				if cu then
					cu:Destroy()
				end
				nha:SetAttribute("OCu", o.Name)
				nha.Parent = cat
			end
		end
		local truoc = thuMuc:FindFirstChild(k)
		if truoc then
			truoc:Destroy()
		end
		m.Parent = thuMuc
		table.insert(kq, string.format("%s: %d khối", k, demKhoi(m)))
	end
	return "Đã dựng " .. table.concat(kq, ", ")
end

function M.Bo(ma: string?): string
	local khu = layKhu()
	local thuMuc = khu:FindFirstChild("DiTich")
	local cat = ServerStorage:FindFirstChild(TEN_CAT)
	local nhaGoc = khu:FindFirstChild("Nha")
	for _, k in cacMa(ma) do
		local m = thuMuc and thuMuc:FindFirstChild(k)
		if m then
			m:Destroy()
		end
		for _, maNha in DS[k].maNha do
			local nha = cat and cat:FindFirstChild("Nha_" .. maNha)
			local o = nha and nhaGoc and nhaGoc:FindFirstChild(tostring(nha:GetAttribute("OCu")))
			if nha and o then
				nha:SetAttribute("OCu", nil)
				nha.Parent = o
			end
		end
	end
	return "Đã bỏ, trả khối giữ chỗ về như cũ"
end

return M
