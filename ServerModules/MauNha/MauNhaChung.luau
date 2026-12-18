--!strict
-- MauNhaChung (ModuleScript, ServerStorage/ServerModules/MauNha) — hàm dùng chung cho các mẫu nhà ống (bước 5.6, #55, #146)
-- Mỗi mẫu nhà là 1 ModuleScript "máy dựng" (Generator) của ProceduralModel: sửa 1 mẫu thì mọi nhà dùng mẫu đó tự dựng lại.
-- Sửa file chung này (hoặc MauCuaHang) thì chạy ThayNhaKhu1.DungLai() để các nhà dựng lại (máy dựng không tự biết file chung đã đổi).
-- Toạ độ trong mẫu: gốc ở TÂM khối nhà; mặt tiền ở z = −D/2, nhìn ra phố theo hướng −Z; X = bề ngang mặt tiền; Y hướng lên.
-- Chân khối ở y = −H/2 (mặt đất thấp của map); sàn tầng 1 = mặt vỉa hè, cao hơn chân CHAN studs.
-- Chỉ THÂN NHÀ va chạm + cho tia dò (OrderService, GiaoThong, DiTrongNha, QuanTraDa dò tường nhà);
-- đồ gắn mặt tiền không va chạm, không bị tia dò, không đổ bóng (nhẹ máy điện thoại).
-- Đơn vị studs (1 stud = 0,28 m).

local C = {}

C.CHAN = 2 -- studs từ chân khối tới mặt vỉa hè (CAO_NEN − CAO_DAT_THAP trong DungKhu1)
C.CAO_CUA_T1 = 8.6 -- cửa tầng 1 cao ≈ 2,4 m
C.Y_BIEN_SO = 10.35 -- tâm biển số nhà cao hơn mặt vỉa hè 10,35 studs (≈ 2,9 m), ngay trên hộp cửa cuốn / miệng gian hàng
C.NHO_BIEN_SO = 0.48 -- biển số cách tường 0,48 studs (ra trước hộp cửa cuốn)
C.Y_BAT = 11.2 -- mép dưới mái hiên ngói nhà cổ (≈ 3,1 m), cao hơn đầu biển số

-- Màu sơn mặt tiền nhà ống Hà Nội (vàng, kem, hồng nhạt, xanh nhạt, xám trắng...)
C.MAU_SON = {
	Color3.fromRGB(236, 205, 120), -- 1 vàng
	Color3.fromRGB(240, 226, 190), -- 2 kem
	Color3.fromRGB(228, 190, 170), -- 3 hồng nhạt
	Color3.fromRGB(196, 214, 190), -- 4 xanh lá nhạt
	Color3.fromRGB(205, 205, 200), -- 5 xám trắng
	Color3.fromRGB(222, 180, 110), -- 6 vàng đất
	Color3.fromRGB(214, 222, 228), -- 7 xanh trắng
	Color3.fromRGB(245, 240, 230), -- 8 trắng ngà
	Color3.fromRGB(190, 210, 222), -- 9 xanh da trời nhạt
	Color3.fromRGB(232, 214, 160), -- 10 vàng chanh nhạt
	Color3.fromRGB(230, 184, 78), -- 11 vàng Pháp (vàng nghệ)
	Color3.fromRGB(242, 232, 208), -- 12 trắng kem Pháp
}
C.SON_NHA_CO = { 1, 2, 6, 10, 5 } -- nhà cổ phố cổ: tông vàng / kem đã cũ
C.SON_PHAP = { 11, 11, 11, 12, 1 } -- nhà kiểu Pháp: phần lớn vàng nghệ
C.MAU_TRANG = Color3.fromRGB(236, 234, 226) -- gờ chỉ, viền cửa sơn trắng

local MAU_KINH = Color3.fromRGB(58, 84, 92) -- kính cửa xanh rêu sẫm
local MAU_KHUNG = { Color3.fromRGB(235, 235, 230), Color3.fromRGB(120, 82, 52), Color3.fromRGB(170, 172, 176) } -- trắng, gỗ, nhôm
local MAU_SAT = Color3.fromRGB(38, 40, 42) -- sắt sơn đen
local MAU_CUON = { Color3.fromRGB(150, 156, 160), Color3.fromRGB(96, 120, 150), Color3.fromRGB(120, 140, 120), Color3.fromRGB(170, 160, 140) }
local MAU_TOI = Color3.fromRGB(42, 38, 36) -- lòng cửa tối (sau cửa sắt xếp, ô thoáng)
local MAU_GO = Color3.fromRGB(112, 70, 40)
local MAU_CHOP = Color3.fromRGB(62, 112, 84) -- cửa chớp gỗ sơn xanh
local MAU_NGOI = Color3.fromRGB(150, 74, 48)
local MAU_BE_TONG = Color3.fromRGB(196, 194, 188)
local MAU_INOX = Color3.fromRGB(205, 208, 212)
local MAU_TON = { Color3.fromRGB(70, 110, 150), Color3.fromRGB(150, 70, 50), Color3.fromRGB(150, 150, 150) }

export type Khung = {
	cha: Instance,
	W: number, -- bề ngang mặt tiền
	H: number, -- cao cả khối (từ chân)
	D: number, -- chiều sâu nhà
	T: number, -- số tầng
	h: number, -- cao 1 tầng
	y0: number, -- sàn tầng 1 (mặt vỉa hè)
	zM: number, -- mặt tiền (z = −D/2)
	son: Color3,
	ng: Random, -- số ngẫu nhiên cố định theo mã nhà (dựng lại ra y hệt)
	ox: number?, -- lệch ngang của gian (nhà nhiều gian, xem C.khungCon); nil = giữa nhà
	kinh: boolean, -- ban công "sat" của nhà này làm lan can kính (1 khối, nhà mới) thay song sắt
}

-- Đọc thông số ProceduralModel → khung dựng
function C.khung(params: any, cha: Instance, bangSon: { number }?): Khung
	local s: Vector3 = params.Size
	local a = params.Attributes
	local T = math.max(1, math.floor(tonumber(a.Tang) or 3))
	local soSon = math.clamp(math.floor(tonumber(a.Son) or 1), 1, #C.MAU_SON)
	if bangSon then
		soSon = bangSon[(soSon - 1) % #bangSon + 1]
	end
	return {
		cha = cha,
		W = s.X,
		H = s.Y,
		D = s.Z,
		T = T,
		h = (s.Y - C.CHAN) / T,
		y0 = -s.Y / 2 + C.CHAN,
		zM = -s.Z / 2,
		son = C.MAU_SON[soSon],
		ng = Random.new(math.floor(tonumber(a.Hat) or 0)),
		kinh = Random.new(math.floor(tonumber(a.Hat) or 0) + 3):NextNumber() < 0.3, -- ngẫu nhiên riêng, không làm lệch màu / kiểu cũ
	}
end

-- Tạo 1 khối trang trí (không va chạm, không bị tia dò, không đổ bóng)
function C.khoi(k: Khung, ten: string, cf: CFrame, size: Vector3, mau: Color3, vl: Enum.Material, loai: string?): BasePart
	local p: BasePart
	if loai == "Wedge" then
		p = Instance.new("WedgePart")
	else
		local q = Instance.new("Part")
		if loai == "Cylinder" then
			q.Shape = Enum.PartType.Cylinder
		elseif loai == "Ball" then
			q.Shape = Enum.PartType.Ball
		end
		p = q
	end
	p.Name = ten
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = vl
	p.Color = mau
	p.Size = size
	p.CFrame = if k.ox then CFrame.new(k.ox, 0, 0) * cf else cf
	p.Parent = k.cha
	return p
end

-- Khung con cho 1 gian của nhà nhiều gian: tâm gian lệch x so với tâm khung cha, rộng w (mọi hàm dựng dùng được như nhà riêng)
function C.khungCon(k: Khung, x: number, w: number, son: Color3?): Khung
	local c = table.clone(k)
	c.W = w
	c.ox = (k.ox or 0) + x
	if son then
		c.son = son
	end
	return c
end

-- Tấm gắn lên mặt tiền: tâm ngang x, đáy yDay, rộng × cao, dày "nho"; lui = cách tường bao nhiêu
function C.tam(k: Khung, ten: string, x: number, yDay: number, rong: number, cao: number, nho: number, mau: Color3, vl: Enum.Material, lui: number?): BasePart
	local z = k.zM - (lui or 0.02) - nho / 2
	return C.khoi(k, ten, CFrame.new(x, yDay + cao / 2, z), Vector3.new(rong, cao, nho), mau, vl)
end

function C.chon<T>(k: Khung, ds: { T }): T
	return ds[k.ng:NextInteger(1, #ds)]
end

-- THÂN NHÀ: khối tường sơn, giữ đúng kích thước khối thô cũ. Chỉ khối này va chạm + cho tia dò.
function C.than(k: Khung): BasePart
	local p = C.khoi(k, "Than", CFrame.new(), Vector3.new(k.W, k.H, k.D), k.son, Enum.Material.Plaster)
	p.CanCollide = true
	p.CanQuery = true
	p.CastShadow = true
	return p
end

-- ============ TẦNG 1 ĐÓNG (3 kiểu: 1 cửa cuốn · 3 cửa sắt xếp · 4 cửa gỗ) ============
-- Kiểu 2 (cửa hàng mở) dựng bằng MauCuaHang.dung, không qua hàm này.
function C.tang1(k: Khung, kieu: number)
	local tru = math.clamp(k.W * 0.08, 0.6, 1.5) -- cột hai bên cửa
	local ow = math.max(2, k.W - 2 * tru)
	local y0, cao = k.y0, C.CAO_CUA_T1
	if kieu == 1 then
		C.tam(k, "CuaCuon", 0, y0, ow, cao, 0.15, C.chon(k, MAU_CUON), Enum.Material.Metal)
		C.tam(k, "HopCuon", 0, y0 + cao, ow + 0.4, 0.5, 0.35, Color3.fromRGB(110, 112, 116), Enum.Material.Metal)
	elseif kieu == 3 then
		C.tam(k, "LongCua", 0, y0, ow, cao, 0.1, MAU_TOI, Enum.Material.SmoothPlastic)
		local mauSat = Color3.fromRGB(52, 86, 70)
		C.tam(k, "RayTren", 0, y0 + cao - 0.35, ow, 0.35, 0.18, mauSat, Enum.Material.Metal, 0.12)
		C.tam(k, "RayDuoi", 0, y0, ow, 0.3, 0.18, mauSat, Enum.Material.Metal, 0.12)
		local soNan = math.clamp(math.floor(ow / 1.6), 2, 6)
		for i = 1, soNan do
			C.tam(k, "NanSat", -ow / 2 + ow * (i - 0.5) / soNan, y0 + 0.3, 0.22, cao - 0.65, 0.14, mauSat, Enum.Material.Metal, 0.14)
		end
	else
		local cw = ow / 2 - 0.05
		C.tam(k, "CuaGo", -ow / 4, y0, cw, cao - 1.0, 0.18, MAU_GO, Enum.Material.WoodPlanks)
		C.tam(k, "CuaGo", ow / 4, y0, cw, cao - 1.0, 0.18, MAU_GO, Enum.Material.WoodPlanks)
		C.tam(k, "OThoang", 0, y0 + cao - 1.0, ow, 1.0, 0.1, MAU_TOI, Enum.Material.SmoothPlastic)
	end
end

-- ============ CỬA SỔ / CỬA BAN CÔNG ============
-- kieu "kinh": khung + kính · "chop": kính tối + 2 cánh chớp gỗ mở hai bên
function C.cua(k: Khung, x: number, yDay: number, rong: number, cao: number, kieu: string, lui: number?)
	local l = lui or 0.02
	if kieu == "chop" then
		C.tam(k, "KinhCua", x, yDay, rong, cao, 0.08, MAU_TOI, Enum.Material.SmoothPlastic, l)
		C.tam(k, "CanhChop", x - rong / 2 - rong / 4 - 0.05, yDay, rong / 2, cao, 0.12, MAU_CHOP, Enum.Material.WoodPlanks, l)
		C.tam(k, "CanhChop", x + rong / 2 + rong / 4 + 0.05, yDay, rong / 2, cao, 0.12, MAU_CHOP, Enum.Material.WoodPlanks, l)
	else
		C.tam(k, "KhungCua", x, yDay - 0.2, rong + 0.5, cao + 0.4, 0.08, C.chon(k, MAU_KHUNG), Enum.Material.SmoothPlastic, l)
		C.tam(k, "Kinh", x, yDay, rong, cao, 0.14, MAU_KINH, Enum.Material.Glass, l)
	end
end

-- Hàng cửa sổ trải đều bề ngang (nhà rộng có 2–4 cửa)
function C.hangCua(k: Khung, yDay: number, cao: number, kieu: string, maiHat: boolean, toiDa: number?)
	local n = math.clamp(math.floor(k.W / 10), 1, toiDa or 4)
	local o = k.W / n
	local rong = math.min(o - 2.4, if kieu == "chop" then 4 else 6.5)
	if kieu == "chop" then
		rong = math.min(rong, (o - 1) / 2)
	end
	if rong < 1.5 then
		return
	end
	for i = 1, n do
		local x = -k.W / 2 + o * (i - 0.5)
		C.cua(k, x, yDay, rong, cao, kieu)
		if maiHat then
			C.tam(k, "MaiHat", x, yDay + cao + 0.4, rong + 1.4, 0.25, 1.2, MAU_BE_TONG, Enum.Material.Concrete)
		end
	end
end

-- ============ BAN CÔNG (sàn bê tông nhô ~0,7 m + lan can) ============
-- lanCan: "sat" = tay vịn + song sắt · "xay" = tường lửng sơn cùng màu nhà
function C.banCong(k: Khung, yF: number, lanCan: string)
	local bw, sau = k.W - 0.3, 2.6
	local zN = k.zM - 0.02 - sau -- mép ngoài ban công
	C.khoi(k, "SanBanCong", CFrame.new(0, yF + 0.25, k.zM - 0.02 - sau / 2), Vector3.new(bw, 0.5, sau), MAU_BE_TONG, Enum.Material.Concrete)
	if lanCan == "xay" then
		C.khoi(k, "TuongLung", CFrame.new(0, yF + 0.5 + 1.6, zN + 0.15), Vector3.new(bw, 3.2, 0.3), k.son, Enum.Material.Plaster)
	elseif k.kinh then
		-- lan can kính khung nhôm (nhà mới sửa): 1 tấm kính + tay vịn
		C.khoi(k, "LanCanKinh", CFrame.new(0, yF + 0.5 + 1.5, zN + 0.1), Vector3.new(bw, 3.0, 0.15), Color3.fromRGB(150, 190, 200), Enum.Material.Glass).Transparency = 0.4
		C.khoi(k, "TayVin", CFrame.new(0, yF + 0.5 + 3.1, zN + 0.1), Vector3.new(bw, 0.2, 0.25), Color3.fromRGB(170, 172, 176), Enum.Material.Metal)
	else
		C.khoi(k, "TayVin", CFrame.new(0, yF + 0.5 + 3.2, zN + 0.1), Vector3.new(bw, 0.2, 0.2), MAU_SAT, Enum.Material.Metal)
		local soSong = math.clamp(math.floor(bw / 4.5), 1, 2) -- ít song cho nhẹ máy (2–3 song)
		for i = 0, soSong do
			local x = -bw / 2 + 0.1 + (bw - 0.2) * i / soSong
			C.khoi(k, "SongSat", CFrame.new(x, yF + 0.5 + 1.8, zN + 0.1), Vector3.new(0.14, 2.6, 0.14), MAU_SAT, Enum.Material.Metal)
		end
	end
end

-- Cục nóng điều hoà treo tường cạnh cửa
-- Chỉ nhà rộng từ 15 studs (≈ 4,2 m): còn chỗ cạnh cửa ban công / chuồng cọp, không đè lên cửa
function C.dieuHoa(k: Khung, yF: number)
	if k.W < 15 then
		return
	end
	local ben = if k.ng:NextNumber() < 0.5 then -1 else 1
	C.tam(k, "DieuHoa", ben * (k.W / 2 - 1.7), yF + 6.2, 2.4, 1.8, 0.9, Color3.fromRGB(226, 228, 226), Enum.Material.SmoothPlastic, 0.05)
end

-- "Chuồng cọp": lồng sắt nhô ra ngoài cửa sổ (kiểu nhà Hà Nội cũ)
function C.chuongCop(k: Khung, yF: number)
	local cw = math.min(k.W - 2.4, 8)
	if cw < 3 then
		return
	end
	local yDay = yF + 2.2
	local cao = 6.4
	local sau = 1.6
	C.cua(k, 0, yDay + 0.4, cw - 1, cao - 1, "kinh")
	local zN = k.zM - 0.02 - sau
	C.khoi(k, "DayLong", CFrame.new(0, yDay, k.zM - 0.02 - sau / 2), Vector3.new(cw + 0.4, 0.3, sau), MAU_BE_TONG, Enum.Material.Concrete)
	C.khoi(k, "NapLong", CFrame.new(0, yDay + cao, k.zM - 0.02 - (sau + 0.3) / 2), Vector3.new(cw + 0.8, 0.22, sau + 0.3), MAU_TON[1], Enum.Material.Metal)
	C.khoi(k, "ThanhNgang", CFrame.new(0, yDay + cao * 0.5, zN + 0.08), Vector3.new(cw + 0.2, 0.14, 0.14), MAU_SAT, Enum.Material.Metal)
	local soSong = math.clamp(math.floor(cw / 3.5), 1, 2)
	for i = 0, soSong do
		local x = -cw / 2 + cw * i / soSong
		C.khoi(k, "SongLong", CFrame.new(x, yDay + cao / 2, zN + 0.08), Vector3.new(0.14, cao, 0.14), MAU_SAT, Enum.Material.Metal)
	end
end

-- ============ MÁI ============
-- Tường chắn mái phía mặt tiền
function C.lanCanMai(k: Khung)
	C.khoi(k, "TuongChanMai", CFrame.new(0, k.H / 2 + 0.8, k.zM + 0.2), Vector3.new(k.W, 1.6, 0.4), k.son, Enum.Material.Plaster)
end

-- Bồn nước inox nằm ngang trên chân đế (đặc trưng mái nhà Hà Nội)
function C.bonNuoc(k: Khung, yDe: number, zTam: number)
	if k.W < 7 then
		return
	end
	local dai = math.min(4.6, k.W - 2)
	local x = k.ng:NextNumber(-1, 1) * math.max(0, k.W / 2 - dai / 2 - 0.8)
	C.khoi(k, "DeBon", CFrame.new(x, yDe + 0.4, zTam), Vector3.new(dai - 0.6, 0.8, 1.8), Color3.fromRGB(90, 92, 96), Enum.Material.Metal)
	C.khoi(k, "BonNuoc", CFrame.new(x, yDe + 0.8 + 1.3, zTam), Vector3.new(dai, 2.6, 2.6), MAU_INOX, Enum.Material.Metal, "Cylinder")
end

-- Tum cầu thang trên sân thượng (lợp tôn) + bồn nước trên nóc tum
function C.tum(k: Khung)
	local sau = math.min(16, k.D * 0.3)
	if sau < 6 or k.W < 7 then
		C.bonNuoc(k, k.H / 2, k.zM + math.min(k.D * 0.5, 14))
		return
	end
	local w = k.W - 1.2
	local cao = k.h * 0.72
	local z = k.zM + math.min(k.D * 0.35, 22) + sau / 2
	C.khoi(k, "Tum", CFrame.new(0, k.H / 2 + cao / 2, z), Vector3.new(w, cao, sau), k.son, Enum.Material.Plaster)
	C.khoi(k, "MaiTon", CFrame.new(0, k.H / 2 + cao + 0.15, z) * CFrame.Angles(math.rad(4), 0, 0), Vector3.new(w + 0.8, 0.2, sau + 1.2), C.chon(k, MAU_TON), Enum.Material.Metal)
	C.bonNuoc(k, k.H / 2 + cao + 0.3, z)
end

-- Gờ chỉ ngang mặt tiền (nhà kiểu Pháp, nhà khối cao): dải sơn trắng nhô ra
function C.goChi(k: Khung, y: number, cao: number?, nho: number?)
	C.tam(k, "GoChi", 0, y, k.W + 0.2, cao or 0.6, nho or 0.45, C.MAU_TRANG, Enum.Material.Plaster)
end

-- Mái ngói nhà cổ: dốc về phía phố, bờ nóc ở giữa nhà phía trước
function C.maiNgoi(k: Khung)
	local sau = math.min(k.D * 0.4, 28)
	local cao = math.clamp(sau * 0.42, 3, 8)
	C.khoi(k, "MaiNgoi", CFrame.new(0, k.H / 2 + cao / 2, k.zM - 0.6 + sau / 2), Vector3.new(k.W + 0.3, cao, sau), MAU_NGOI, Enum.Material.ClayRoofTiles, "Wedge")
	C.khoi(k, "BoNoc", CFrame.new(0, k.H / 2 + cao, k.zM - 0.6 + sau), Vector3.new(k.W + 0.3, 0.6, 0.8), Color3.fromRGB(120, 60, 42), Enum.Material.ClayRoofTiles)
end

-- Mái hiên ngói nhỏ giữa tầng 1 và tầng 2 (nhà cổ)
function C.maiHien(k: Khung)
	local sau, cao = 2.2, 0.9
	C.khoi(k, "MaiHien", CFrame.new(0, k.y0 + C.Y_BAT + cao / 2, k.zM - 0.02 - sau / 2), Vector3.new(k.W - 0.2, cao, sau), MAU_NGOI, Enum.Material.ClayRoofTiles, "Wedge")
end

return C
