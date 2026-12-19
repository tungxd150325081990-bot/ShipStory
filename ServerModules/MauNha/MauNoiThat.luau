--!strict
-- MauNoiThat (ModuleScript, ServerStorage/ServerModules/MauNha) — NỘI THẤT ~40 QUÁN / CỬA HÀNG VÀO ĐƯỢC (bước 5.6 Phần 4, #54, #146 D3)
-- MauCuaHang.dung gọi file này khi LoaiHang = "NT_<Kieu>_<Hang>" (ThayNhaKhu1.NoiThat() gán cho các điểm "vao" của Shared/DiemKhu1):
--   Kieu: QuanAn (quán ăn) · CaPhe (cà phê, trà sữa, tiệm bánh, kem) · TapHoa (tạp hóa, đại lý, hoa quả, sách)
--         SieuThi (siêu thị mini) · PhoNghe (hàng phố nghề) · DichVu (điện máy, điện thoại, quần áo)
--   Hang: màu / món bày (VaiVoc, GiaDung, DenLong, DoBac, DoDien, QuanAo, HoaQua, Sach, Banh, Kem, ...).
-- • Tầng 1 khoét rỗng sâu tối đa 24 studs (≈ 6,7 m): sàn gạch (Tag "SanQuan": Client/DiTrongNha làm mờ tường che camera),
--   2 tường bên, tường sau, trần; mặt tiền mở hết bề ngang giữa 2 trụ. Vỏ (Than*, Tuong*, NenQuan) va chạm + cho tia dò như thân cũ.
--   Gian rộng hơn 26 studs: chỉ khoét giữa 26 studs, 2 bên còn lại là nhà đóng cửa cuốn.
--   LoaiHang có đuôi "@x0,x1,sau" (nhà bị khối bên cạnh đè): chỉ khoét trong khoảng ngang x0..x1, sâu tối đa "sau".
-- • Quầy lấy hàng cách cửa ≤ 16 studs (≈ 4,5 m, D3). Khối ẩn "ChoLayHang" đứng trước quầy 1,3 studs, nhìn vào quầy:
--   OrderService đặt vòng sáng lấy hàng ở đây, chủ quán (Client/GiaoTanCua) đứng sau quầy cách 3,2 studs.
-- • Người bày sẵn (Client/PhoBanHang): 1 người làm (bếp / kệ sau, khác chỗ chủ quán đưa hàng) + vài khách (Tag "ChoNguoiCuaHang").
-- • Ghế quán ăn / cà phê có khối ẩn "GheAn" (5.6 Phần 4b, #151): ServerModules/QuanAnVao đặt Seat để ngồi gọi món.
-- • Quầy, kệ, bàn: va chạm nhưng KHÔNG cho tia dò (không làm lệch vòng sáng / chỗ chủ quán). Đồ nhỏ không va chạm.
--   Đèn tuýp Neon, không dùng đèn thật (PointLight) cho nhẹ máy. Quán luôn mở (không cửa cuốn đêm): đơn có thể tới lúc khuya.
-- Toạ độ như MauNhaChung: mặt tiền z = −D/2 nhìn ra −Z; d = độ sâu tính từ mặt tiền vào trong. Đơn vị studs (1 stud = 0,28 m).

local CollectionService = game:GetService("CollectionService")

local NT = {}

NT.SAU_TOI_DA = 24 -- lòng quán sâu tối đa ≈ 6,7 m
NT.QUAY_TOI_DA = 16 -- mặt quầy cách cửa tối đa ≈ 4,5 m (D3: ≤ ~5 m)
NT.RONG_TOI_DA = 26 -- lòng quán rộng tối đa ≈ 7,3 m
NT.SAU_QUAY = 3.2 -- chủ quán đứng sau chỗ shipper đứng 3,2 studs (qua quầy)

local MAU_TRANG = Color3.fromRGB(240, 238, 230)
local MAU_GO = Color3.fromRGB(120, 80, 48)
local MAU_GO_SANG = Color3.fromRGB(176, 132, 86)
local MAU_INOX = Color3.fromRGB(200, 203, 208)
local MAU_KINH = Color3.fromRGB(190, 215, 225)
local MAU_TOI = Color3.fromRGB(40, 42, 46)
local MAU_GHE = { Color3.fromRGB(40, 110, 200), Color3.fromRGB(210, 50, 50), Color3.fromRGB(240, 190, 40) }
local MAU_HANG = { Color3.fromRGB(220, 70, 60), Color3.fromRGB(250, 200, 60), Color3.fromRGB(70, 150, 220), Color3.fromRGB(90, 180, 90),
	Color3.fromRGB(240, 240, 235), Color3.fromRGB(200, 120, 60), Color3.fromRGB(150, 80, 170) }
local MAU_SAN = { Color3.fromRGB(214, 206, 192), Color3.fromRGB(196, 190, 182), Color3.fromRGB(222, 214, 200), Color3.fromRGB(170, 120, 90) }
-- màu hàng theo loại
local HANG_MAU: { [string]: { Color3 } } = {
	VaiVoc = { Color3.fromRGB(200, 40, 60), Color3.fromRGB(240, 200, 80), Color3.fromRGB(60, 120, 200), Color3.fromRGB(240, 240, 235), Color3.fromRGB(120, 60, 150) },
	GiaDung = { Color3.fromRGB(200, 202, 206), Color3.fromRGB(190, 150, 70), Color3.fromRGB(170, 110, 60) },
	DenLong = { Color3.fromRGB(220, 40, 40), Color3.fromRGB(250, 190, 40), Color3.fromRGB(230, 90, 40) },
	DoBac = { Color3.fromRGB(215, 218, 224), Color3.fromRGB(190, 192, 198) },
	DoDien = { Color3.fromRGB(240, 240, 235), Color3.fromRGB(60, 60, 64), Color3.fromRGB(70, 150, 220) },
	HoaQua = { Color3.fromRGB(230, 60, 40), Color3.fromRGB(250, 200, 40), Color3.fromRGB(90, 170, 60), Color3.fromRGB(240, 130, 40) },
	Sach = { Color3.fromRGB(180, 50, 50), Color3.fromRGB(50, 90, 160), Color3.fromRGB(230, 220, 190), Color3.fromRGB(60, 130, 90) },
}

type G = {
	C: any,
	k: any,
	iw: number, -- bề ngang lòng quán (giữa 2 tường bên)
	sau: number, -- độ sâu lòng quán
	cao: number, -- trần cao bao nhiêu so với sàn
	ng: Random,
	hang: string,
	mau: { Color3 },
}

-- khối đồ đạc: x ngang, y đáy (từ sàn), d sâu tâm (từ mặt tiền). vaCham = to (quầy, kệ, bàn): va chạm, không cho tia dò
local function vat(g: G, ten: string, x: number, y: number, d: number, sx: number, sy: number, sz: number, mau: Color3, vl: Enum.Material?, vaCham: boolean?, loai: string?, xoay: CFrame?): BasePart
	local nuaCao = sy / 2
	if xoay then
		nuaCao = (math.abs(xoay.RightVector.Y) * sx + math.abs(xoay.UpVector.Y) * sy + math.abs(xoay.LookVector.Y) * sz) / 2
	end
	local cf = CFrame.new(x, g.k.y0 + y + nuaCao, g.k.zM + d)
	if xoay then
		cf *= xoay
	end
	local p = g.C.khoi(g.k, ten, cf, Vector3.new(sx, sy, sz), mau, vl or Enum.Material.SmoothPlastic, loai)
	if vaCham then
		p.CanCollide = true
	end
	return p
end

-- khối vỏ (thay thân nhà): va chạm + cho tia dò + đổ bóng
local function vo(g: G, ten: string, cf: CFrame, size: Vector3, mau: Color3, vl: Enum.Material?): BasePart
	local p = g.C.khoi(g.k, ten, cf, size, mau, vl or Enum.Material.Plaster)
	p.CanCollide = true
	p.CanQuery = true
	p.CastShadow = true
	return p
end

-- chỗ đứng người bày sẵn (Client/PhoBanHang): khối ẩn nhìn theo (nhinX, nhinD)
local function nguoi(g: G, vai: string, x: number, d: number, nhinX: number, nhinD: number)
	local viTri = Vector3.new(x, g.k.y0, g.k.zM + d)
	local p = g.C.khoi(g.k, "ChoNguoi", CFrame.lookAt(viTri, viTri + Vector3.new(nhinX, 0, nhinD)), Vector3.new(0.2, 0.2, 0.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	p.Transparency = 1
	p:SetAttribute("Vai", vai)
	p:SetAttribute("DemMo", true)
	CollectionService:AddTag(p, "ChoNguoiCuaHang")
end

local function chon<T>(g: G, ds: { T }): T
	return ds[g.ng:NextInteger(1, #ds)]
end

-- ======= QUẦY LẤY HÀNG (D3) =======
-- Quầy dài L sát tường bên "ben", mặt trước ở độ sâu dQ − 0,5. Khối ẩn ChoLayHang trước quầy 1,3 studs.
-- Trả về x tâm quầy.
local function quayLay(g: G, dQ: number, L: number, ben: number, mauQuay: Color3, kinh: boolean?): number
	local x = ben * (g.iw / 2 - L / 2 - 0.1)
	vat(g, "QuayLayHang", x, 0, dQ, L, 3.1, 1.0, mauQuay, Enum.Material.Wood, true)
	vat(g, "MatQuay", x, 3.1, dQ, L + 0.2, 0.15, 1.25, MAU_GO_SANG, Enum.Material.Wood)
	if kinh then
		-- tủ kính bày hàng trên mặt quầy (nửa phía ngoài cửa)
		local tk = vat(g, "TuKinhQuay", x - ben * L / 4, 3.25, dQ, L / 2 - 0.2, 1.2, 0.9, MAU_KINH, Enum.Material.Glass)
		tk.Transparency = 0.5
	end
	local viTri = Vector3.new(x, g.k.y0, g.k.zM + dQ - 0.5 - 1.3)
	local cho = g.C.khoi(g.k, "ChoLayHang", CFrame.lookAt(viTri, viTri + Vector3.new(0, 0, 1)), Vector3.new(0.2, 0.2, 0.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	cho.Transparency = 1
	cho:SetAttribute("SauQuay", NT.SAU_QUAY)
	return x
end

-- kệ sát tường bên từ độ sâu d1 tới d2: khung + 3 dải hàng
local function keTuong(g: G, ben: number, d1: number, d2: number, mau: { Color3 })
	if d2 - d1 < 2 then
		return
	end
	local x = ben * (g.iw / 2 - 0.65)
	local dd = (d1 + d2) / 2
	vat(g, "KeTuong", x, 0, dd, 1.2, 6.4, d2 - d1, MAU_GO, Enum.Material.Wood, true)
	for t = 0, 2 do
		vat(g, "HangKe", x - ben * 0.62, 0.8 + t * 2, dd, 0.3, 1.2, d2 - d1 - 0.4, chon(g, mau))
	end
end

-- kệ đôi giữa lối (siêu thị): dọc theo chiều sâu
local function keGiua(g: G, x: number, d1: number, d2: number, mau: { Color3 })
	local dd = (d1 + d2) / 2
	vat(g, "KeGiua", x, 0, dd, 1.6, 4.6, d2 - d1, MAU_TRANG, Enum.Material.Metal, true)
	for _, ben in { -1, 1 } do
		for t = 0, 1 do
			vat(g, "HangKe", x + ben * 0.85, 0.8 + t * 2, dd, 0.25, 1.2, d2 - d1 - 0.4, chon(g, mau))
		end
	end
end

local function tuLanh(g: G, x: number, d: number, rong: number)
	vat(g, "TuLanh", x, 0, d, rong, 6.2, 1.6, MAU_TRANG, Enum.Material.SmoothPlastic, true)
	local cua = vat(g, "CuaTuLanh", x, 0.6, d - 0.82, rong - 0.4, 5.0, 0.08, MAU_KINH, Enum.Material.Glass)
	cua.Transparency = 0.4
	for t = 0, 2 do
		vat(g, "HangLanh", x, 1.0 + t * 1.6, d - 0.3, rong - 0.6, 1.0, 0.8, chon(g, MAU_HANG))
	end
end

-- bàn + ghế nhựa thấp (quán ăn vỉa hè đưa vào trong)
-- 5.6 Phần 4b (#151): mỗi ghế có khối ẩn "GheAn" trên mặt ghế, nhìn vào bàn (Attribute BanCao = cao mặt bàn,
-- BanCach = cách tâm bàn): ServerModules/QuanAnVao đặt Seat thật ở đó cho người chơi ngồi gọi món.
-- coKhach = bên ghế (−1 / 1) có khách NPC đứng (PhoBanHang) → ghế đó không cho ngồi.
local GHE_CAO = 1.4
local GHE_CACH = 2.0
local function banGhe(g: G, x: number, d: number, tron: boolean, coKhach: number?)
	local banCao = if tron then 2.4 else 2.2
	if tron then
		vat(g, "Ban", x, 0, d, 2.4, 2.6, 2.4, MAU_GO_SANG, Enum.Material.Wood, true, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
	else
		vat(g, "Ban", x, 0, d, 2.6, 2.2, 2.0, chon(g, { MAU_INOX, Color3.fromRGB(40, 110, 200) }), Enum.Material.Metal, true)
	end
	for _, ben in { -1, 1 } do
		vat(g, "Ghe", x + ben * GHE_CACH, 0, d, 1.1, GHE_CAO, 1.1, chon(g, MAU_GHE), Enum.Material.Plastic)
		if ben ~= coKhach then
			local viTri = Vector3.new(x + ben * GHE_CACH, g.k.y0 + GHE_CAO, g.k.zM + d)
			local cho = g.C.khoi(g.k, "GheAn", CFrame.lookAt(viTri, viTri + Vector3.new(-ben, 0, 0)), Vector3.new(0.2, 0.2, 0.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
			cho.Transparency = 1
			cho:SetAttribute("BanCao", banCao - GHE_CAO)
			cho:SetAttribute("BanCach", GHE_CACH)
		end
	end
end

local function bangMenu(g: G, x: number, rong: number)
	-- bảng thực đơn trên tường sau (khối tối + 4 dòng sáng), không có chữ / thương hiệu
	vat(g, "BangMenu", x, 5.0, g.sau - 0.12, rong, 2.6, 0.12, MAU_TOI)
	for i = 0, 3 do
		vat(g, "DongMenu", x, 5.35 + i * 0.55, g.sau - 0.2, rong - 0.8, 0.14, 0.05, Color3.fromRGB(240, 230, 200), Enum.Material.Neon)
	end
end

-- ======= 6 KIỂU NỘI THẤT =======
-- mỗi hàm trả về: dQ (độ sâu tâm quầy), L (dài quầy), có tủ kính không; rồi tự bày đồ
local KIEU: { [string]: (g: G, ben: number) -> (number, number, boolean) } = {}

-- Quán ăn: quầy nồi nước dùng gần cửa, bếp sát tường sau, bàn inox + ghế nhựa
KIEU.QuanAn = function(g, ben)
	local dQ = math.min(4.5, g.sau - 4)
	local L = math.clamp(g.iw * 0.4, 3.2, 6)
	local xq = ben * (g.iw / 2 - L / 2 - 0.1)
	vat(g, "NoiNuocDung", xq + ben * (L / 2 - 1.0), 3.25, dQ, 1.5, 1.6, 1.5, MAU_INOX, Enum.Material.Metal, false, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
	-- bếp sau
	local bepRong = math.min(g.iw * 0.6, 8)
	vat(g, "Bep", 0, 0, g.sau - 1.0, bepRong, 3.0, 1.8, MAU_INOX, Enum.Material.Metal, true)
	vat(g, "Noi", -bepRong / 4, 3.0, g.sau - 1.0, 1.3, 1.2, 1.3, Color3.fromRGB(150, 152, 156), Enum.Material.Metal, false, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
	vat(g, "Chao", bepRong / 4, 3.0, g.sau - 1.0, 1.6, 0.4, 1.6, MAU_TOI, Enum.Material.Metal, false, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
	nguoi(g, "Chu", 0, g.sau - 2.6, 0, 1) -- người nấu quay vào bếp
	-- bàn ghế: lưới cột cách 6, hàng cách 5,5, chừa lối đi trước quầy
	local soCot = math.max(1, math.floor((g.iw - 1) / 6.2))
	local soBan, khach = 0, 0
	local d = 3.4
	while d <= g.sau - 4.2 and soBan < 6 do
		for c = 1, soCot do
			local x = -g.iw / 2 + g.iw * (c - 0.5) / soCot
			local vuongQuay = (x * ben > g.iw / 2 - L - 2.6) and math.abs(d - dQ) < 4.2
			if not vuongQuay and soBan < 6 then
				local coKhach = khach < 2 and g.ng:NextNumber() < 0.6
				banGhe(g, x, d, false, if coKhach then -1 else nil)
				soBan += 1
				if coKhach then
					nguoi(g, "Khach", x - GHE_CACH, d, 1, 0)
					khach += 1
				end
			end
		end
		d += 5.5
	end
	bangMenu(g, -ben * (g.iw / 4), math.min(g.iw * 0.35, 5))
	return dQ, L, true
end

-- Cà phê / trà sữa / tiệm bánh / kem: quầy pha + tủ bánh, bàn tròn
KIEU.CaPhe = function(g, ben)
	local dQ = math.clamp(g.sau - 5, 3.5, 9)
	local L = math.clamp(g.iw * 0.55, 3.2, 8)
	-- kệ ly trên tường sau phía quầy + máy pha trên mặt quầy
	local xk = ben * (g.iw / 2 - L / 2 - 0.1)
	vat(g, "KeLy", xk, 3.4, g.sau - 0.45, math.min(L, 5), 3.0, 0.8, MAU_GO, Enum.Material.Wood)
	for i = 0, 2 do
		vat(g, "Ly", xk, 3.7 + i * 0.95, g.sau - 0.75, math.min(L, 5) - 0.6, 0.5, 0.3, chon(g, { MAU_TRANG, Color3.fromRGB(200, 150, 90) }))
	end
	vat(g, "MayPha", xk + ben * (L / 2 - 0.9), 3.25, dQ + 0.1, 1.2, 1.4, 0.8, MAU_INOX, Enum.Material.Metal)
	local coTu = g.hang == "Kem" or g.hang == "Banh"
	if coTu then
		-- tủ kem / tủ bánh ở góc sau phía bên kia
		tuLanh(g, -ben * (g.iw / 2 - 1.2), g.sau - 1.0, 2.2)
	end
	nguoi(g, "Chu", xk - ben * math.min(L / 2 - 0.6, 1.6), math.min(dQ + 1.5, g.sau - 1.2), 0, -1)
	-- bàn tròn phía còn lại
	local khach = 0
	local soBan = 0
	local d = 3.0
	while d <= g.sau - (if coTu then 4.6 else 2.6) and soBan < 4 do
		local x = -ben * (g.iw / 2 - 2.6)
		local coKhach = khach < 2 and g.ng:NextNumber() < 0.6
		banGhe(g, x, d, true, if coKhach then ben else nil)
		soBan += 1
		if g.iw >= 16 and soBan < 4 then
			banGhe(g, x + ben * 6.2, d + 2.5, true)
			soBan += 1
		end
		if coKhach then
			nguoi(g, "Khach", x + ben * GHE_CACH, d, -ben, 0)
			khach += 1
		end
		d += 5.6
	end
	bangMenu(g, ben * (g.iw / 2 - L / 2), math.min(L, 5))
	return dQ, L, true
end

-- Tạp hóa / đại lý / hoa quả / sách: kệ 2 bên tường, quầy gần cửa, tủ nước cuối
KIEU.TapHoa = function(g, ben)
	local dQ = math.min(4, g.sau - 4)
	local L = math.clamp(g.iw * 0.35, 3.2, 5)
	keTuong(g, ben, dQ + 2.8, g.sau - 0.3, g.mau)
	if g.hang == "HoaQua" then
		-- sạp hoa quả thấp bày dọc tường bên kia
		local d = 1.5
		while d <= g.sau - 3 do
			vat(g, "SapHoaQua", -ben * (g.iw / 2 - 1.4), 0, d + 1.2, 2.6, 2.4, 2.4, MAU_GO_SANG, Enum.Material.WoodPlanks, true)
			for i = -1, 1, 2 do
				vat(g, "HoaQua", -ben * (g.iw / 2 - 1.4) + i * 0.6, 2.4, d + 1.2, 1.0, 0.9, 2.0, chon(g, g.mau), Enum.Material.SmoothPlastic)
			end
			d += 3.2
		end
	else
		keTuong(g, -ben, 1.0, g.sau - 0.3, g.mau)
	end
	if g.iw >= 14 and g.sau >= 12 then
		keGiua(g, 0, 7, g.sau - 3.5, g.mau)
	end
	tuLanh(g, 0, g.sau - 1.0, math.min(2.4, g.iw * 0.25)) -- tủ nước giữa tường sau
	nguoi(g, "Chu", -ben * 1.0, g.sau - 2.6, 0, -1)
	if g.ng:NextNumber() < 0.7 then
		nguoi(g, "Khach", -ben * (g.iw / 2 - 3.4), math.min(g.sau - 3, 7), -ben, 0)
	end
	return dQ, L, false
end

-- Siêu thị mini: quầy thu ngân gần cửa, nhiều dãy kệ, tủ lạnh tường sau
KIEU.SieuThi = function(g, ben)
	local dQ = math.min(4, g.sau - 4)
	local L = math.clamp(g.iw * 0.3, 3.2, 5)
	vat(g, "GioHang", -ben * (g.iw / 2 - 0.9), 0, 1.2, 1.2, 1.6, 1.2, Color3.fromRGB(220, 60, 50), Enum.Material.Plastic)
	keTuong(g, ben, dQ + 2.8, g.sau - 3.2, g.mau)
	keTuong(g, -ben, 3.0, g.sau - 3.2, g.mau)
	-- dãy kệ đôi giữa: lối đi giữa các dãy ≥ 2,6 studs
	local S = g.iw - 2.6
	local soDay = if g.sau >= 14 then math.clamp(math.floor(S / 4.2) - 1, 0, 4) else 0
	local loi: { number } = {} -- x giữa các lối đi (chỗ khách đứng)
	for i = 1, soDay do
		keGiua(g, -S / 2 + S * i / (soDay + 1), 8, g.sau - 4.2, g.mau)
	end
	for i = 0, soDay do
		table.insert(loi, -S / 2 + S * (i + 0.5) / (soDay + 1))
	end
	local soTu = math.clamp(math.floor(g.iw / 3.2), 1, 6)
	for i = 1, soTu do
		tuLanh(g, -g.iw / 2 + g.iw * (i - 0.5) / soTu, g.sau - 0.9, math.min(2.8, g.iw / soTu - 0.2))
	end
	nguoi(g, "Chu", -ben * 1.5, g.sau - 3.0, 0, -1)
	for i = 1, 2 do
		if g.ng:NextNumber() < 0.6 then
			nguoi(g, "Khach", loi[g.ng:NextInteger(1, #loi)], math.min(g.sau - 3.6, 7 + i * 3), 1, 0)
		end
	end
	return dQ, L, false
end

-- Hàng phố nghề (chăn ga, thiếc, đồng, đèn lồng, bạc, lụa): kệ tường + bàn bày giữa, quầy giữa nhà
KIEU.PhoNghe = function(g, ben)
	local dQ = math.clamp(g.sau - 5, 4, 12)
	local L = math.clamp(g.iw * 0.4, 3.2, 6)
	keTuong(g, -ben, 1.2, g.sau - 0.3, g.mau)
	keTuong(g, ben, dQ + 2.8, g.sau - 0.3, g.mau)
	-- bàn bày giữa
	local bw = math.min(g.iw * 0.3, 4)
	vat(g, "BanBay", -ben * 0.8, 0, math.max(2.6, dQ - 2.2), bw, 2.8, 2.2, MAU_GO, Enum.Material.Wood, true)
	for i = -1, 1 do
		local mon = vat(g, "MonBay", -ben * 0.8 + i * bw / 3, 2.8, math.max(2.6, dQ - 2.2), bw / 3 - 0.2, 0.7, 1.4, chon(g, g.mau), if g.hang == "VaiVoc" then Enum.Material.Fabric else Enum.Material.Metal)
		if g.hang == "DoBac" then
			mon.Reflectance = 0.2
		end
	end
	if g.hang == "DenLong" then
		-- đèn lồng treo trần (sáng Neon)
		local so = math.clamp(math.floor(g.iw / 3), 2, 6)
		for i = 1, so do
			for _, d in { 2.5, math.min(7, g.sau - 2) } do
				vat(g, "DenLong", -g.iw / 2 + g.iw * (i - 0.5) / so, g.cao - 2.6, d, 1.4, 1.6, 1.4, chon(g, g.mau), Enum.Material.Neon, false, "Cylinder", CFrame.Angles(0, 0, math.rad(90)))
			end
		end
	end
	nguoi(g, "Chu", -ben * 1.2, g.sau - 2.4, 0, -1)
	if g.ng:NextNumber() < 0.7 then
		nguoi(g, "Khach", -ben * (g.iw / 2 - 2.4), math.min(g.sau - 3, 5.5), -ben, 0)
	end
	return dQ, L, g.hang == "DoBac"
end

-- Dịch vụ (điện máy, điện thoại, quần áo, sửa laptop): tủ kính dọc 1 bên, kệ / sào treo đồ bên kia
KIEU.DichVu = function(g, ben)
	local dQ = math.clamp(g.sau - 5, 4, 10)
	local L = math.clamp(g.iw * 0.45, 3.2, 6)
	if g.hang == "QuanAo" then
		-- sào treo quần áo dọc tường bên kia + gương
		local d = 1.5
		while d <= g.sau - 3 do
			vat(g, "SaoTreo", -ben * (g.iw / 2 - 1.2), 5.4, d + 1.4, 0.15, 0.15, 2.8, MAU_INOX, Enum.Material.Metal)
			vat(g, "QuanAo", -ben * (g.iw / 2 - 1.2), 2.2, d + 1.4, 0.5, 3.1, 2.6, chon(g, MAU_HANG), Enum.Material.Fabric)
			d += 3.2
		end
		vat(g, "Guong", ben * (g.iw / 2 - 0.08), 1.0, math.max(1.6, dQ - 2.6), 0.08, 5.0, 1.8, MAU_KINH, Enum.Material.Glass).Reflectance = 0.4
	else
		-- tủ kính điện thoại / laptop dọc tường bên kia
		local d = 1.5
		while d <= g.sau - 3.5 do
			vat(g, "TuKinh", -ben * (g.iw / 2 - 1.0), 0, d + 1.5, 1.8, 3.0, 2.8, MAU_TOI, Enum.Material.SmoothPlastic, true)
			local k = vat(g, "MatKinh", -ben * (g.iw / 2 - 1.0), 3.0, d + 1.5, 1.8, 0.8, 2.8, MAU_KINH, Enum.Material.Glass)
			k.Transparency = 0.5
			vat(g, "DienThoai", -ben * (g.iw / 2 - 1.0), 3.0, d + 1.5, 1.0, 0.12, 2.0, chon(g, { MAU_TOI, Color3.fromRGB(70, 150, 220) }), Enum.Material.Glass)
			d += 3.4
		end
		-- màn hình treo tường bên quầy
		vat(g, "ManHinh", ben * (g.iw / 4), 4.4, g.sau - 0.15, math.min(3.6, g.iw / 2 - 1), 2.2, 0.2, MAU_TOI, Enum.Material.Glass)
	end
	keTuong(g, ben, dQ + 2.8, g.sau - 0.3, g.mau)
	nguoi(g, "Chu", ben * 0.6, g.sau - 2.0, 0, -1)
	if g.ng:NextNumber() < 0.7 then
		nguoi(g, "Khach", -ben * (g.iw / 2 - 2.8), math.min(g.sau - 3, 5), -ben, 0)
	end
	return dQ, L, g.hang ~= "QuanAo"
end

-- ======= DỰNG =======
-- loai = "NT_<Kieu>_<Hang>". Thay toàn bộ phần thân nhà của khung k (nhà hoặc 1 gian của nhà nhiều gian).
function NT.dung(C: any, k: any, loai: string)
	local kieu, hang = string.match(loai, "^NT_(%a+)_?(%a*)")
	local lam = KIEU[kieu or ""] or KIEU.TapHoa
	-- khối nhà bên cạnh đè lên một phần nhà này (bản đồ chồng khối): ThayNhaKhu1.NoiThat() ghi đuôi "@x0,x1,sau"
	-- = khoảng ngang (toạ độ cả nhà) + độ sâu còn trống → chỉ khoét lòng quán trong khoảng đó, 2 bên là thân nhà đóng
	local xa, xb, sauTrong = string.match(loai, "@([%-%d%.]+),([%-%d%.]+),([%d%.]+)$")
	local sauToiDa = NT.SAU_TOI_DA
	if xa and xb and sauTrong then
		local ox = k.ox or 0
		local a = math.clamp((tonumber(xa) :: number) - ox, -k.W / 2, k.W / 2)
		local b = math.clamp((tonumber(xb) :: number) - ox, -k.W / 2, k.W / 2)
		if b - a >= 6 then
			for _, doan in { { -k.W / 2, a }, { b, k.W / 2 } } do
				local w = doan[2] - doan[1]
				if w > 0.05 then
					local kb = C.khungCon(k, (doan[1] + doan[2]) / 2, w)
					C.than(kb)
					if w >= 3 then
						C.tang1(kb, 1)
					end
				end
			end
			k = C.khungCon(k, (a + b) / 2, b - a)
			sauToiDa = math.min(sauToiDa, tonumber(sauTrong) :: number)
		end
	end
	-- gian quá rộng: khoét giữa RONG_TOI_DA, 2 bên là nhà đóng
	local tw = math.clamp(k.W * 0.06, 0.6, 1.2) -- tường bên dày
	if k.W > NT.RONG_TOI_DA + 2 * tw + 4 then
		local wGiua = NT.RONG_TOI_DA + 2 * tw
		local wBen = (k.W - wGiua) / 2
		for _, ben in { -1, 1 } do
			local kb = C.khungCon(k, ben * (wGiua / 2 + wBen / 2), wBen)
			C.than(kb)
			C.tang1(kb, 1)
		end
		k = C.khungCon(k, 0, wGiua)
	end
	local sau = math.clamp(math.min(k.D - 1.5, sauToiDa), 6, NT.SAU_TOI_DA)
	local cao = math.min(9.6, k.h - 1.2) -- trần lòng quán (tia dò mặt đất của client bắt đầu ở y = 14 > trần)
	local yTran = k.y0 + cao
	local day = -k.H / 2
	local ng = Random.new(math.floor(k.ng:NextNumber() * 1e6))
	local g: G = {
		C = C,
		k = k,
		iw = k.W - 2 * tw,
		sau = sau,
		cao = cao,
		ng = ng,
		hang = hang or "",
		mau = HANG_MAU[hang or ""] or MAU_HANG,
	}
	-- ===== vỏ: thay "thân nhà" 1 khối =====
	vo(g, "ThanTren", CFrame.new(0, (yTran + k.H / 2) / 2, 0), Vector3.new(k.W, k.H / 2 - yTran, k.D), k.son)
	if k.D - sau > 0.05 then
		vo(g, "ThanSau", CFrame.new(0, (day + yTran) / 2, (k.zM + sau + k.D / 2) / 2), Vector3.new(k.W, yTran - day, k.D - sau), MAU_TRANG)
	end
	-- sàn nhô 0,05 stud trên mặt đất Terrain (y = 4): tia dò xuống chạm sàn quán trước (Client/DiTrongNha nhận ra đang ở trong quán)
	local nen = vo(g, "NenQuan", CFrame.new(0, (day + k.y0 + 0.05) / 2, k.zM + sau / 2), Vector3.new(k.W, k.y0 + 0.05 - day, sau), chon(g, MAU_SAN), Enum.Material.CeramicTiles)
	CollectionService:AddTag(nen, "SanQuan")
	for _, b in { -1, 1 } do
		vo(g, "TuongBen", CFrame.new(b * (k.W / 2 - tw / 2), (k.y0 + yTran) / 2, k.zM + sau / 2), Vector3.new(tw, cao, sau), k.son)
		-- mặt trong tường sơn trắng (khối mỏng không va chạm)
		vat(g, "TuongTrong", b * (g.iw / 2 - 0.03), 0, sau / 2, 0.06, cao, sau - 0.1, MAU_TRANG, Enum.Material.Plaster)
	end
	if k.D - sau <= 0.05 then
		-- lòng quán chạm hết chiều sâu khối: tường sau mỏng
		vo(g, "TuongSau", CFrame.new(0, (k.y0 + yTran) / 2, k.zM + sau - 0.3), Vector3.new(g.iw, cao, 0.6), MAU_TRANG)
	end
	-- trần trắng + 2 dải đèn tuýp
	vat(g, "Tran", 0, cao - 0.08, sau / 2, g.iw, 0.08, sau, MAU_TRANG, Enum.Material.SmoothPlastic)
	for _, d in { sau * 0.3, sau * 0.75 } do
		vat(g, "DenTuyp", 0, cao - 0.25, d, math.min(g.iw * 0.5, 6), 0.15, 0.3, Color3.fromRGB(245, 250, 255), Enum.Material.Neon)
	end
	-- hộp cuốn trên miệng quán (cửa cuốn luôn cuộn: quán vào được không đóng)
	C.khoi(k, "HopCuon", CFrame.new(0, yTran + 0.25, k.zM - 0.02 - 0.175), Vector3.new(g.iw + 0.4, 0.5, 0.35), Color3.fromRGB(110, 112, 116), Enum.Material.Metal)
	-- ===== bày đồ + quầy lấy hàng =====
	local ben = if ng:NextNumber() < 0.5 then -1 else 1
	local dQ, L, kinh = lam(g, ben)
	dQ = math.clamp(dQ, 3.2, math.max(3.2, math.min(NT.QUAY_TOI_DA, sau - 3.5)))
	quayLay(g, dQ, math.min(L, g.iw - 2.8), ben, MAU_GO, kinh)
end

return NT
