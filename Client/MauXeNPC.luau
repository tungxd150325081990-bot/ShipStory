--!strict
-- MauXeNPC (ModuleScript, StarterPlayerScripts/Client) — CHỈ HIỂN THỊ — bước 5.8 Phần 1 (#157)
-- Hình dáng xe NPC trang trí: trả về danh sách khối của từng xe, Client/GiaoThong tạo Part và cho chạy.
--   • Xe máy: xe ga, xe số, xe đạp có tay lái, yên, chắn bùn; người lái đủ tay, cẳng chân, mũ bảo hiểm tròn.
--   • Kiểu chở (theo số thứ tự xe): chở 2 người, xe ôm áo đỏ mận, shipper khác có thùng hàng, thùng xốp, chậu cây, xô hoa, túi treo.
--   • Ô tô con, taxi (đèn nóc "TAXI"), xe buýt (khung cửa sổ, 2 cửa lên xuống, biển tuyến).
-- Không tên / logo / màu của hãng thật nào.
-- Khối có nho = true là chi tiết nhỏ: xe ở xa (> ~40 m) thì GiaoThong cất đi cho nhẹ máy.
-- Gốc xe = điểm trên mặt đường dưới yên, đầu xe hướng −Z. THỨ TỰ KHỐI ĐẦU GiaoThong dùng tới, đừng đổi:
--   xe máy / xe đạp: [1] bánh trước, [2] bánh sau, [3] thân (không xoay) · ô tô / buýt: [1] thân, [2] bánh sau, [3] bánh trước.

export type Khoi = {
	kt: Vector3, vt: CFrame, mau: Color3,
	hinh: Enum.PartType?, vaiTro: string?, -- "pha" / "hau" (đèn) / "chan" (chân trái, chống xuống đất khi dừng)
	nho: boolean?, chu: string?, -- chữ hiện ở mặt trước + mặt sau khối
}

local M = {}

M.CHAN_DUNG = CFrame.new(-1.0, 1.1, -0.35) * CFrame.Angles(0, 0, math.rad(-14)) -- chân trái lúc dừng xe

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local TRU = Enum.PartType.Cylinder
local CAU = Enum.PartType.Ball
local NEM = Enum.PartType.Wedge

local DEN, XAM, KINH = rgb(28, 28, 30), rgb(120, 122, 128), rgb(55, 65, 80)
local TRANG = rgb(238, 238, 234)
local PHA, HAU = rgb(210, 210, 200), rgb(150, 25, 25)
local MAU_XE = { rgb(200, 60, 50), rgb(40, 80, 160), rgb(235, 235, 230), rgb(35, 35, 40), rgb(150, 150, 155), rgb(60, 140, 90), rgb(210, 170, 60) }
local MAU_AO = { rgb(70, 90, 140), rgb(150, 60, 60), rgb(60, 110, 70), rgb(210, 190, 150), rgb(110, 110, 120), rgb(200, 120, 60), rgb(230, 230, 225), rgb(225, 150, 170) }
local MAU_QUAN = { rgb(45, 50, 60), rgb(60, 75, 110), rgb(95, 80, 65), rgb(30, 30, 34) }
local MAU_DA = { rgb(234, 196, 160), rgb(214, 170, 130), rgb(190, 145, 110) }
local MAU_MU = { rgb(240, 240, 235), rgb(200, 40, 40), rgb(30, 30, 35), rgb(240, 200, 40), rgb(40, 110, 200), rgb(230, 120, 170), rgb(90, 160, 90) }
local MAU_OTO = { rgb(240, 240, 238), rgb(175, 178, 182), rgb(30, 30, 34), rgb(170, 30, 35), rgb(40, 70, 130), rgb(110, 115, 120) }
local XE_OM = rgb(125, 35, 60) -- áo + mũ xe ôm: đỏ mận, tự đặt
local MAU_THUNG = { rgb(70, 95, 125), rgb(120, 85, 60), rgb(90, 90, 96) } -- thùng của shipper khác, tự đặt

local function chon(ds: { Color3 }, so: number): Color3
	return ds[so % #ds + 1]
end

type DS = { Khoi }
local function hop(ds: DS, kt: Vector3, vt: CFrame, mau: Color3, nho: boolean?)
	table.insert(ds, { kt = kt, vt = vt, mau = mau, nho = nho })
end
local function hinh(ds: DS, h: Enum.PartType, kt: Vector3, vt: CFrame, mau: Color3, nho: boolean?)
	table.insert(ds, { kt = kt, vt = vt, mau = mau, hinh = h, nho = nho })
end
local function den(ds: DS, vai: string, kt: Vector3, vt: CFrame)
	table.insert(ds, { kt = kt, vt = vt, mau = if vai == "pha" then PHA else HAU, vaiTro = vai })
end
-- thanh nối 2 điểm (tay, càng xe, khung xe đạp)
local function thanh(ds: DS, a: Vector3, b: Vector3, day: number, mau: Color3, nho: boolean?)
	hop(ds, Vector3.new(day, day, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), mau, nho)
end

-- người ngồi: z = chỗ ngồi dọc xe, yen = độ cao mặt yên; lai = true: người lái (2 tay cầm lái, chân trái chống khi dừng)
local function nguoi(ds: DS, z: number, yen: number, lai: boolean, ao: Color3, quan: Color3, da: Color3, mu: Color3, tayLai: Vector3?)
	hop(ds, Vector3.new(1.35, 0.6, 1.7), CFrame.new(0, yen + 0.3, z - 0.6), quan) -- đùi
	hop(ds, Vector3.new(1.45, 1.8, 0.85), CFrame.new(0, yen + 1.45, z) * CFrame.Angles(math.rad(if lai then -6 else 0), 0, 0), ao)
	hop(ds, Vector3.new(0.85, 0.85, 0.85), CFrame.new(0, yen + 2.78, z - 0.1), da)
	hinh(ds, CAU, Vector3.one * 1.28, CFrame.new(0, yen + 3.08, z + 0.06), mu) -- mũ bảo hiểm trùm nửa đầu
	local cang = Vector3.new(0.42, 1.6, 0.48)
	if lai then
		table.insert(ds, { kt = cang, vt = CFrame.new(-0.52, yen - 0.55, z - 1.2), mau = quan, vaiTro = "chan" })
	else
		hop(ds, cang, CFrame.new(-0.62, yen - 0.45, z - 1.0), quan, true)
	end
	hop(ds, cang, CFrame.new(if lai then 0.52 else 0.62, yen - (if lai then 0.55 else 0.45), z - (if lai then 1.2 else 1.0)), quan, not lai)
	for _, ben in { -1, 1 } do
		local vai = Vector3.new(ben * 0.86, yen + 2.05, z)
		local tay = if tayLai then Vector3.new(ben * tayLai.X, tayLai.Y, tayLai.Z) else Vector3.new(ben * 0.62, yen + 0.7, z - 1.05)
		thanh(ds, vai, tay, 0.36, ao, true)
	end
end

-- hàng chở sau yên
local function hangSau(ds: DS, loai: string, so: number)
	if loai == "Shipper" then
		hop(ds, Vector3.new(1.7, 1.6, 1.6), CFrame.new(0, 3.45, 2.25), chon(MAU_THUNG, so))
		hop(ds, Vector3.new(1.74, 0.16, 1.64), CFrame.new(0, 3.75, 2.25), TRANG, true) -- viền phản quang
	elseif loai == "ThungXop" then
		for i = 0, 2 do
			hop(ds, Vector3.new(2.1, 0.95, 1.6), CFrame.new((i % 2) * 0.12 - 0.05, 3.1 + i * 0.99, 2.2), if i == 1 then rgb(225, 228, 230) else TRANG)
		end
		hop(ds, Vector3.new(0.12, 3.0, 1.64), CFrame.new(0, 4.1, 2.2), rgb(200, 60, 50), true) -- dây chằng
	elseif loai == "ChauCay" then
		hop(ds, Vector3.new(1.3, 0.9, 1.3), CFrame.new(0, 3.05, 2.3), rgb(170, 95, 65))
		hop(ds, Vector3.new(1.9, 1.5, 1.9), CFrame.new(0, 4.2, 2.3) * CFrame.Angles(0, 0.5, 0), rgb(70, 125, 60))
		hop(ds, Vector3.new(1.3, 1.3, 1.3), CFrame.new(0.1, 5.4, 2.3) * CFrame.Angles(0.3, 0.9, 0.2), rgb(85, 145, 70))
	elseif loai == "Hoa" then
		local mau = { rgb(235, 90, 120), rgb(250, 205, 70), rgb(245, 245, 240) }
		for i, ben in { -1, 1 } do
			hop(ds, Vector3.new(0.95, 1.2, 1.1), CFrame.new(ben * 0.95, 2.6, 2.2), rgb(90, 120, 150)) -- xô
			hop(ds, Vector3.new(1.15, 0.5, 1.3), CFrame.new(ben * 0.98, 3.4, 2.2) * CFrame.Angles(0, 0.4, 0), rgb(75, 130, 70), true)
			hop(ds, Vector3.new(1.05, 0.55, 1.2), CFrame.new(ben * 1.0, 3.85, 2.2) * CFrame.Angles(0.1, 0.9, 0), mau[(so + i) % 3 + 1])
		end
	elseif loai == "TuiTreo" then
		hop(ds, Vector3.new(0.75, 0.95, 0.4), CFrame.new(0.75, 2.25, -1.55), chon({ TRANG, rgb(220, 70, 70), rgb(70, 140, 210) }, so), true)
	end
end

local KIEU_CHO = { "ThungXop", "", "Cho2", "Shipper", "TuiTreo", "XeOm", "ChauCay", "" }

local function xeMay(kieu: string, so: number): DS
	local ds: DS = {}
	local son, da = chon(MAU_XE, so), chon(MAU_DA, so)
	local lech = so // #KIEU_CHO -- cùng kiểu chở vẫn khác màu áo
	local ao, quan, mu = chon(MAU_AO, so * 3 + lech), chon(MAU_QUAN, so + lech), chon(MAU_MU, so)

	if kieu == "Dap" then
		hinh(ds, TRU, Vector3.new(0.16, 2.3, 2.3), CFrame.new(0, 1.15, -1.95), DEN)
		hinh(ds, TRU, Vector3.new(0.16, 2.3, 2.3), CFrame.new(0, 1.15, 1.9), DEN)
		hop(ds, Vector3.new(0.18, 0.18, 2.0), CFrame.new(0, 2.35, -0.35), son) -- gióng ngang
		thanh(ds, Vector3.new(0, 3.0, -1.35), Vector3.new(0, 1.15, -1.95), 0.18, son) -- càng trước
		thanh(ds, Vector3.new(0, 2.3, -1.3), Vector3.new(0, 0.95, 0.35), 0.18, son)
		thanh(ds, Vector3.new(0, 2.6, 0.75), Vector3.new(0, 0.95, 0.35), 0.18, son)
		thanh(ds, Vector3.new(0, 2.1, 0.7), Vector3.new(0, 1.15, 1.9), 0.16, son, true)
		hop(ds, Vector3.new(0.6, 0.22, 0.9), CFrame.new(0, 2.75, 0.85), DEN)
		hinh(ds, TRU, Vector3.new(1.7, 0.14, 0.14), CFrame.new(0, 3.1, -1.3), XAM, true)
		hop(ds, Vector3.new(1.1, 0.75, 0.8), CFrame.new(0, 2.75, -1.95), rgb(150, 150, 150), true) -- giỏ trước
		hop(ds, Vector3.new(0.7, 0.1, 1.2), CFrame.new(0, 2.42, 1.9), XAM, true) -- yên sau
		den(ds, "pha", Vector3.new(0.25, 0.25, 0.12), CFrame.new(0, 2.2, -2.1))
		den(ds, "hau", Vector3.new(0.28, 0.2, 0.1), CFrame.new(0, 2.25, 2.52))
		nguoi(ds, 0.75, 2.82, true, ao, quan, da, mu, Vector3.new(0.72, 3.15, -1.25))
		return ds
	end

	local cho = KIEU_CHO[so % #KIEU_CHO + 1]
	if cho == "ChauCay" and so % 16 >= 8 then
		cho = "Hoa"
	elseif cho == "XeOm" and so % 16 >= 8 then
		cho = "Cho2" -- xe ôm chỉ khoảng 1/16 số xe
	end
	if cho == "XeOm" then
		ao, mu = XE_OM, XE_OM
	end
	local ga = kieu == "Ga"
	local r = if ga then 1.85 else 2.05
	hinh(ds, TRU, Vector3.new(0.45, r, r), CFrame.new(0, r / 2, -2.25), DEN)
	hinh(ds, TRU, Vector3.new(0.5, r, r), CFrame.new(0, r / 2, 2.15), DEN)
	if ga then
		hop(ds, Vector3.new(1.1, 1.05, 2.5), CFrame.new(0, 1.8, 1.05), son) -- bầu sau
		hop(ds, Vector3.new(1.15, 2.0, 0.4), CFrame.new(0, 1.95, -1.5) * CFrame.Angles(math.rad(15), 0, 0), son) -- yếm (ngả đầu trên về sau)
		hop(ds, Vector3.new(1.05, 0.28, 1.7), CFrame.new(0, 1.0, -0.5), DEN) -- sàn để chân
	else
		hop(ds, Vector3.new(0.62, 0.75, 2.7), CFrame.new(0, 1.95, 0.75), son) -- thân sau
		thanh(ds, Vector3.new(0, 2.75, -1.45), Vector3.new(0, 1.7, -0.2), 0.5, son) -- ống giữa
		hop(ds, Vector3.new(1.25, 1.35, 0.2), CFrame.new(0, 1.9, -1.3) * CFrame.Angles(math.rad(15), 0, 0), TRANG) -- yếm
		hop(ds, Vector3.new(0.55, 0.65, 1.1), CFrame.new(0, 1.1, 0.05), XAM) -- máy
	end
	hop(ds, Vector3.new(0.85, 0.28, 2.6), CFrame.new(0, 2.43, 1.0), DEN) -- yên
	hop(ds, Vector3.new(0.8, 0.55, 0.65), CFrame.new(0, 3.0, -1.6), son) -- đầu xe
	hinh(ds, TRU, Vector3.new(2.0, 0.16, 0.16), CFrame.new(0, 3.2, -1.4), DEN, true) -- tay lái
	hop(ds, Vector3.new(0.58, 0.16, 1.25), CFrame.new(0, r + 0.05, -2.15), son, true) -- chắn bùn trước
	thanh(ds, Vector3.new(0, 2.8, -1.65), Vector3.new(0, r / 2, -2.25), 0.3, XAM, true) -- càng trước
	den(ds, "pha", Vector3.new(0.52, 0.36, 0.14), CFrame.new(0, 3.0, -1.97))
	den(ds, "hau", Vector3.new(0.6, 0.26, 0.14), CFrame.new(0, 2.1, 2.38))
	hop(ds, Vector3.new(0.62, 0.46, 0.06), CFrame.new(0, 1.6, 2.4), TRANG, true) -- biển số trơn

	local tayLai = Vector3.new(0.85, 3.25, -1.35)
	nguoi(ds, if cho == "Cho2" or cho == "XeOm" then 0.2 else 0.4, 2.55, true, ao, quan, da, mu, tayLai)
	if cho == "Cho2" or cho == "XeOm" then
		nguoi(ds, 1.6, 2.6, false, chon(MAU_AO, so * 5 + 2 + lech * 3), chon(MAU_QUAN, so + 2), chon(MAU_DA, so + 1), if cho == "XeOm" then XE_OM else chon(MAU_MU, so * 3 + 1))
	else
		hangSau(ds, cho, so)
	end
	return ds
end

local function oto(so: number, taxi: boolean): DS
	local ds: DS = {}
	local son = if taxi then rgb(240, 232, 208) else chon(MAU_OTO, so)
	hop(ds, Vector3.new(5.7, 1.75, 12.8), CFrame.new(0, 2.0, 0), son) -- thân
	hinh(ds, TRU, Vector3.new(5.85, 2.2, 2.2), CFrame.new(0, 1.1, 4.1), DEN)
	hinh(ds, TRU, Vector3.new(5.85, 2.2, 2.2), CFrame.new(0, 1.1, -4.1), DEN)
	hop(ds, Vector3.new(5.0, 1.7, 4.4), CFrame.new(0, 3.7, 0.9), KINH) -- khoang kính
	hinh(ds, NEM, Vector3.new(5.0, 1.7, 2.0), CFrame.new(0, 3.7, -2.3), KINH) -- kính trước (dốc)
	hinh(ds, NEM, Vector3.new(5.0, 1.7, 1.5), CFrame.new(0, 3.7, 3.85) * CFrame.Angles(0, math.pi, 0), KINH) -- kính sau
	hop(ds, Vector3.new(5.06, 0.22, 4.5), CFrame.new(0, 4.62, 0.9), son) -- nóc
	hop(ds, Vector3.new(5.08, 1.7, 0.28), CFrame.new(0, 3.7, 0.9), son, true) -- trụ cửa
	for _, ben in { -1, 1 } do
		den(ds, "pha", Vector3.new(1.3, 0.45, 0.14), CFrame.new(ben * 2.05, 2.35, -6.42))
		den(ds, "hau", Vector3.new(1.2, 0.45, 0.14), CFrame.new(ben * 2.1, 2.45, 6.42))
		hop(ds, Vector3.new(0.5, 0.4, 0.35), CFrame.new(ben * 2.85, 3.15, -2.3), son, true) -- gương
	end
	hop(ds, Vector3.new(5.75, 0.5, 0.3), CFrame.new(0, 1.35, -6.4), DEN, true) -- cản trước
	hop(ds, Vector3.new(5.75, 0.5, 0.3), CFrame.new(0, 1.35, 6.4), DEN, true) -- cản sau
	hop(ds, Vector3.new(1.7, 0.45, 0.08), CFrame.new(0, 2.0, 6.44), TRANG, true) -- biển số trơn
	if taxi then
		hop(ds, Vector3.new(5.76, 0.4, 12.0), CFrame.new(0, 2.05, 0), rgb(110, 70, 140)) -- sọc tím, màu tự đặt
		table.insert(ds, { kt = Vector3.new(1.9, 0.6, 0.7), vt = CFrame.new(0, 5.0, 0.4), mau = PHA, vaiTro = "pha", chu = "TAXI" })
	end
	return ds
end

local function buyt(): DS
	local ds: DS = {}
	local son, soc = rgb(235, 235, 230), rgb(60, 120, 200)
	hop(ds, Vector3.new(7.0, 6.2, 28), CFrame.new(0, 4.4, 0), son)
	hinh(ds, TRU, Vector3.new(7.15, 2.6, 2.6), CFrame.new(0, 1.3, 8.6), DEN)
	hinh(ds, TRU, Vector3.new(7.15, 2.6, 2.6), CFrame.new(0, 1.3, -9.2), DEN)
	hop(ds, Vector3.new(7.06, 2.0, 25.6), CFrame.new(0, 5.6, 0.4), KINH) -- dải cửa sổ
	for i = -2, 2 do
		hop(ds, Vector3.new(7.1, 2.0, 0.3), CFrame.new(0, 5.6, 0.4 + i * 4.4), son, true) -- khung cửa sổ
	end
	hop(ds, Vector3.new(6.4, 2.9, 0.1), CFrame.new(0, 5.0, -14.03), KINH) -- kính lái
	hop(ds, Vector3.new(7.06, 0.7, 28.06), CFrame.new(0, 2.4, 0), soc)
	for _, z in { -11.7, 2.2 } do
		hop(ds, Vector3.new(0.12, 5.0, 2.6), CFrame.new(3.53, 4.2, z), rgb(80, 92, 108)) -- cửa lên xuống bên phải
		hop(ds, Vector3.new(0.14, 5.0, 0.14), CFrame.new(3.54, 4.2, z), DEN, true)
	end
	hop(ds, Vector3.new(4.6, 0.6, 6), CFrame.new(0, 7.75, 3), rgb(205, 207, 208), true) -- máy lạnh trên nóc
	table.insert(ds, { kt = Vector3.new(5.0, 0.8, 0.12), vt = CFrame.new(0, 6.95, -14.04), mau = DEN, chu = "BỜ HỒ - PHỐ CỔ" })
	for _, ben in { -1, 1 } do
		den(ds, "pha", Vector3.new(1.2, 0.5, 0.15), CFrame.new(ben * 2.5, 2.9, -14.08))
		den(ds, "hau", Vector3.new(0.7, 1.1, 0.15), CFrame.new(ben * 2.9, 3.1, 14.08))
		hop(ds, Vector3.new(0.35, 1.1, 0.3), CFrame.new(ben * 3.75, 5.6, -14.0), DEN, true) -- gương
	end
	hop(ds, Vector3.new(5.6, 1.9, 0.1), CFrame.new(0, 5.6, 14.03), KINH) -- kính sau
	return ds
end

-- danh sách khối của xe thứ `so`, kieu = "Ga" / "So" / "Dap" / "Oto" / "Buyt"; ô tô số lẻ là taxi
function M.Tao(kieu: string, so: number): { Khoi }
	if kieu == "Buyt" then
		return buyt()
	elseif kieu == "Oto" then
		return oto(so, so % 2 == 1)
	end
	return xeMay(kieu, so)
end

return M
