--!strict
-- ThongSoXe (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server
-- Bảng thông số các mẫu xe (theo "TÍNH NĂNG DANH SÁCH XE.md"). Bản 1.0 có 19 xe cấp 1–3 (#48, #49);
-- thêm 2 xe gốc cấp 4–5 (Sếp Ơi, Ngầu Lòi) chỉ để thử trong Studio (banCap = false, chưa bán ở 1.0).
-- 5.3: thêm 4 xe nhiệm vụ cấp 1–3 (nhiemVu = true, banCap = false) cho Hộp Quà Chăm Chỉ.
--   ma      : mã lưu trong hồ sơ (không dấu, không đổi về sau; tên hiển thị đổi được)
--   khung   : khung xe dùng chung theo loại ("XeDap", "XeSo", "XeGa") — mỗi cấp 1 khung + 1 cách lái (#3.1)
--   maxKmh  : tốc độ tối đa; tgBoc: hệ số tăng tốc "bốc đầu, êm dần" (#79, càng nhỏ càng bốc); phanh: studs/s²
--   lach    : hệ số lách khi tắc (Giai đoạn 4); dien: xe điện (pin thay xăng, Giai đoạn 3.3)
--   bang    : bằng lái cần có ("" = không cần, "A1", "A")
-- Giá và thông số do SERVER quyết định khi mua / khi kiểm tra tốc độ; client chỉ đọc để hiển thị và lái.

export type MauXe = {
	ma: string,
	ten: string,
	cap: number,
	khung: string,
	gia: number,
	maxKmh: number,
	tgBoc: number,
	phanh: number,
	lach: number,
	dien: boolean,
	bang: string,
	xang: number, -- chênh tiền xăng / km so với xe gốc cùng cấp (−0,3 = tốn ít hơn 30% → đi xa hơn với 1 bình)
	mau: { number }, -- màu sơn R, G, B
	banCap: boolean, -- true = bán ở Bản 1.0
	-- bước 3.11 (#113): cửa hàng xe
	capShipper: number, -- cấp shipper tối thiểu để mua (1 = có sẵn)
	ben: number, -- độ bền so với xe gốc, điểm %: +25 = bền hơn 25% (hao mòn chậm hơn, dùng ở 4.7), −15 = kém bền
	em: number, -- độ êm so với xe gốc, điểm %: +30 = êm hơn (hàng 💥 ít mất vạch, dùng sau), −20 = xóc hơn
	gioiThieu: string, -- 1 câu giới thiệu vui trên thẻ xe
	-- 5.3 (#35): xe nhiệm vụ — chỉ có từ Hộp Quà Chăm Chỉ (banCap = false, không bán / không bán lại được; gia chỉ là giá tham chiếu),
	--   chỉ lái được khi đã tự mua 1 xe cùng cấp + có bằng phù hợp (luật ở Shared/NhiemVuChung.DuCapXe)
	nhiemVu: boolean?,
}

local DS: { MauXe } = {
	-- CẤP 1: XE ĐẠP
	{ ma = "ChienMaCuaBo", ten = "Chiến Mã Của Bố", cap = 1, khung = "XeDap", gia = 0, maxKmh = 29, tgBoc = 4.5, phanh = 12, lach = 1.2, dien = false, bang = "", xang = 0, mau = { 60, 140, 90 }, banCap = true, capShipper = 1, ben = 0, em = 0, gioiThieu = "Xe đạp cũ của bố, ai cũng từng có" },
	{ ma = "LachKheMini", ten = "Lách Khe Mini", cap = 1, khung = "XeDap", gia = 30000, maxKmh = 27, tgBoc = 4.6, phanh = 12, lach = 1.3, dien = false, bang = "", xang = 0, mau = { 240, 120, 160 }, banCap = true, capShipper = 1, ben = 0, em = 0, gioiThieu = "Nhỏ xíu, khe nào cũng lách" },
	{ ma = "XeDapOngNgoai", ten = "Xe Đạp Ông Ngoại", cap = 1, khung = "XeDap", gia = 50000, maxKmh = 29, tgBoc = 4.8, phanh = 12, lach = 1.2, dien = false, bang = "", xang = 0, mau = { 40, 60, 50 }, banCap = true, capShipper = 1, ben = 0, em = 30, gioiThieu = "Khung sắt cổ, nặng nhưng chắc" },
	{ ma = "OffroadViaHe", ten = "Off-road Vỉa Hè", cap = 1, khung = "XeDap", gia = 80000, maxKmh = 30, tgBoc = 4.5, phanh = 12, lach = 1.2, dien = false, bang = "", xang = 0, mau = { 230, 160, 30 }, banCap = true, capShipper = 3, ben = -15, em = 0, gioiThieu = "\"Phượt\" ổ gà như đi núi" },
	{ ma = "KhoiDapPro", ten = "Khỏi Đạp Pro", cap = 1, khung = "XeDap", gia = 120000, maxKmh = 32, tgBoc = 4.0, phanh = 12, lach = 1.2, dien = true, bang = "", xang = 0, mau = { 50, 150, 220 }, banCap = true, capShipper = 5, ben = 0, em = 0, gioiThieu = "Xe đạp điện, lười đạp vẫn chạy" },
	-- CẤP 2: XE SỐ
	{ ma = "ChuaCoBang50", ten = "Chưa Có Bằng 50", cap = 2, khung = "XeSo", gia = 180000, maxKmh = 42, tgBoc = 5.2, phanh = 18, lach = 1.15, dien = false, bang = "", xang = -0.3, mau = { 200, 200, 190 }, banCap = true, capShipper = 1, ben = 0, em = 0, gioiThieu = "Xe 50 cc cho người chưa thi bằng" },
	{ ma = "Retro81", ten = "Retro 81", cap = 2, khung = "XeSo", gia = 220000, maxKmh = 47, tgBoc = 5.1, phanh = 18, lach = 1.15, dien = false, bang = "A1", xang = -0.25, mau = { 140, 30, 30 }, banCap = true, capShipper = 1, ben = 0, em = 0, gioiThieu = "Dáng cổ, chụp ảnh \"vintage\" là hết ý" },
	{ ma = "LiDon", ten = "Lì Đòn", cap = 2, khung = "XeSo", gia = 250000, maxKmh = 50, tgBoc = 5.0, phanh = 18, lach = 1.1, dien = false, bang = "A1", xang = 0, mau = { 200, 60, 50 }, banCap = true, capShipper = 1, ben = 25, em = 0, gioiThieu = "Đi chục năm không chết máy" },
	{ ma = "AnItXang", ten = "Ăn Ít Xăng", cap = 2, khung = "XeSo", gia = 270000, maxKmh = 50, tgBoc = 5.0, phanh = 18, lach = 1.1, dien = false, bang = "A1", xang = -0.15, mau = { 30, 90, 170 }, banCap = true, capShipper = 1, ben = 15, em = 0, gioiThieu = "Uống xăng như mèo" },
	{ ma = "LenLoiPro", ten = "Len Lỏi Pro", cap = 2, khung = "XeSo", gia = 300000, maxKmh = 51, tgBoc = 4.9, phanh = 18, lach = 1.15, dien = false, bang = "A1", xang = 0, mau = { 20, 20, 25 }, banCap = true, capShipper = 1, ben = 10, em = 0, gioiThieu = "Gọn, luồn lách giỏi" },
	{ ma = "EmNhuRu", ten = "Êm Như Ru", cap = 2, khung = "XeSo", gia = 340000, maxKmh = 52, tgBoc = 5.0, phanh = 18, lach = 1.1, dien = false, bang = "A1", xang = 0, mau = { 150, 110, 70 }, banCap = true, capShipper = 8, ben = 0, em = 25, gioiThieu = "Yên dài, đi êm như ru" },
	{ ma = "GetGo", ten = "Gét Gô", cap = 2, khung = "XeSo", gia = 600000, maxKmh = 55, tgBoc = 4.4, phanh = 19, lach = 1.0, dien = false, bang = "A1", xang = 0.2, mau = { 220, 30, 40 }, banCap = true, capShipper = 10, ben = 0, em = 0, gioiThieu = "\"Let's go\", vặn ga là đi" },
	{ ma = "PoKeuTo150", ten = "Pô Kêu To 150", cap = 2, khung = "XeSo", gia = 650000, maxKmh = 56, tgBoc = 4.6, phanh = 19, lach = 1.0, dien = false, bang = "A1", xang = 0.25, mau = { 40, 70, 160 }, banCap = true, capShipper = 10, ben = 0, em = -20, gioiThieu = "Cả phố nghe tiếng" },
	{ ma = "ThaXich", ten = "Thả Xích", cap = 2, khung = "XeSo", gia = 700000, maxKmh = 57, tgBoc = 4.7, phanh = 19, lach = 0.95, dien = false, bang = "A1", xang = 0.3, mau = { 250, 250, 250 }, banCap = true, capShipper = 12, ben = 0, em = 0, gioiThieu = "Nhanh nhất cấp, \"thả xích\" là phi" },
	-- CẤP 3: XE GA TẦM TRUNG
	{ ma = "NheTenh", ten = "Nhẹ Tênh", cap = 3, khung = "XeGa", gia = 1100000, maxKmh = 58, tgBoc = 5.2, phanh = 20, lach = 1.05, dien = false, bang = "A1", xang = -0.1, mau = { 245, 235, 215 }, banCap = true, capShipper = 1, ben = 0, em = 0, gioiThieu = "Nhẹ, gọn, dắt một tay" },
	{ ma = "CopVoCuc", ten = "Cốp Vô Cực", cap = 3, khung = "XeGa", gia = 1200000, maxKmh = 59, tgBoc = 5.2, phanh = 20, lach = 1.0, dien = false, bang = "A1", xang = 0, mau = { 240, 240, 235 }, banCap = true, capShipper = 1, ben = 0, em = 0, gioiThieu = "Cốp rộng, chở gì cũng vừa" },
	{ ma = "ImReXanh", ten = "Im Re Xanh", cap = 3, khung = "XeGa", gia = 1350000, maxKmh = 57, tgBoc = 4.8, phanh = 20, lach = 1.05, dien = true, bang = "A1", xang = 0, mau = { 60, 190, 150 }, banCap = true, capShipper = 1, ben = 0, em = 30, gioiThieu = "Xe điện chạy im re, NPC giật mình" },
	{ ma = "ChienThanLuot", ten = "Chiến Thần Lướt", cap = 3, khung = "XeGa", gia = 1500000, maxKmh = 61, tgBoc = 5.0, phanh = 20, lach = 1.0, dien = false, bang = "A1", xang = 0.1, mau = { 90, 90, 100 }, banCap = true, capShipper = 15, ben = 0, em = 0, gioiThieu = "Nhanh nhất cấp, dáng thể thao" },
	{ ma = "SongAo", ten = "Sống Ảo", cap = 3, khung = "XeGa", gia = 1700000, maxKmh = 60, tgBoc = 5.2, phanh = 20, lach = 1.0, dien = false, bang = "A1", xang = 0, mau = { 170, 210, 190 }, banCap = true, capShipper = 15, ben = 15, em = 0, gioiThieu = "Dáng đẹp, chuyên chụp ảnh check-in" },
	-- 5.3 (#35, DANH SÁCH XE §3.6 #30–#33): 4 XE NHIỆM VỤ — chỉ ra từ 🎁 Hộp Quà Chăm Chỉ, không bán ở cửa hàng / chợ xe cũ.
	--   gia = GIÁ THAM CHIẾU (hao mòn, giá sửa, mức phạt theo % giá xe như xe cùng cấp) — KHÔNG bán, không bán lại.
	--   Dùng tạm khung có sẵn (Hoài Cổ Bạch Bạch = xe ga cổ → khung XeGa, sửa 14/12; mô hình riêng ở 5.4: đặt Model tên = mã xe vào ServerStorage/MauXe là KhungXe tự dùng).
	--   Ba gác: "hàng 📦⚖️ không giảm tốc" ghi trong giới thiệu; hiện game chưa có giảm tốc xe khi chở hàng nặng nên chưa cần luật riêng.
	{ ma = "XeScooter", ten = "Xe Scooter Lướt Phố", cap = 1, khung = "XeDap", gia = 30000, maxKmh = 27, tgBoc = 4.3, phanh = 12, lach = 1.3, dien = false, bang = "", xang = 0, mau = { 110, 200, 230 }, banCap = false, capShipper = 1, ben = 0, em = -10, gioiThieu = "Đẩy chân một cái, lướt nửa con phố", nhiemVu = true },
	{ ma = "BaGac", ten = "Xe Ba Gác", cap = 2, khung = "XeSo", gia = 250000, maxKmh = 40, tgBoc = 5.6, phanh = 17, lach = 0.9, dien = false, bang = "A1", xang = 0.1, mau = { 70, 110, 60 }, banCap = false, capShipper = 1, ben = 25, em = 0, gioiThieu = "Chở cả tủ lạnh, hàng nặng không giảm tốc", nhiemVu = true },
	{ ma = "XeLoi", ten = "Xe Lôi", cap = 2, khung = "XeSo", gia = 250000, maxKmh = 38, tgBoc = 5.8, phanh = 17, lach = 0.9, dien = false, bang = "A1", xang = 0, mau = { 30, 110, 170 }, banCap = false, capShipper = 1, ben = 0, em = 35, gioiThieu = "Chậm mà êm, trứng ngồi yên như ngủ", nhiemVu = true },
	{ ma = "HoaiCoBachBach", ten = "Hoài Cổ Bạch Bạch", cap = 3, khung = "XeGa", gia = 1200000, maxKmh = 56, tgBoc = 5.0, phanh = 19, lach = 1.05, dien = false, bang = "A1", xang = 0.1, mau = { 120, 40, 40 }, banCap = false, capShipper = 1, ben = 10, em = 10, gioiThieu = "Nổ máy kêu \"bạch bạch\", cả phố quay lại nhìn", nhiemVu = true },
	-- XE GỐC CẤP 4–5: CHỈ ĐỂ THỬ TRONG STUDIO (bán từ bản 1.2)
	{ ma = "SepOi", ten = "Sếp Ơi", cap = 4, khung = "XeGa", gia = 4500000, maxKmh = 68, tgBoc = 5.4, phanh = 22, lach = 0.9, dien = false, bang = "A1", xang = 0, mau = { 40, 40, 45 }, banCap = false, capShipper = 1, ben = 0, em = 0, gioiThieu = "Đi xe này NPC tự gọi \"Sếp ơi!\"" },
	{ ma = "NgauLoi", ten = "Ngầu Lòi", cap = 5, khung = "XeSo", gia = 15000000, maxKmh = 79, tgBoc = 4.6, phanh = 18, lach = 0.8, dien = false, bang = "A", xang = 0, mau = { 255, 140, 0 }, banCap = false, capShipper = 1, ben = 0, em = 0, gioiThieu = "PKL đầu tiên, ngầu không cần nói" },
}

-- ===================== XĂNG / PIN (bước 3.3, #85) =====================
-- Đầy bình xăng đi được 12 km với xe gốc (chủ dự án chốt 25/11). Tiền xăng / km theo bảng D5 (LỘ TRÌNH):
-- xe số 2.300đ · xe ga 3.300đ · ga cao cấp 4.600đ · PKL 6.900đ. Xe có cột "Xăng" riêng thì 1 bình đi xa / gần hơn
-- (cùng giá đổ đầy trong 1 cấp). Xe điện: số km 1 lần sạc theo DANH SÁCH XE × 4/3 (cùng tỉ lệ bình xăng 9 → 12 km).
local KM_MOT_BINH = 12
local GIA_XANG_KM = { [2] = 2300, [3] = 3300, [4] = 4600, [5] = 6900 }
local LIT_MOT_BINH = { [2] = 4.0, [3] = 5.5, [4] = 7.5, [5] = 12 } -- chỉ để hiện số lít khi đổ xăng
local PIN: { [string]: { km: number, gia: number } } = {
	KhoiDapPro = { km = 4, gia = 2000 }, -- DANH SÁCH XE: ~3 km, 2.000đ
	ImReXanh = { km = 8, gia = 5000 }, -- DANH SÁCH XE: ~6 km, 5.000đ
}

export type NhienLieu = {
	coTon: boolean, -- false: xe đạp thường, không tốn gì
	dien: boolean,
	binhKm: number, -- đầy bình / đầy pin đi được bao nhiêu km
	giaDay: number, -- tiền đổ đầy / sạc đầy khi cạn
	binhLit: number, -- dung tích (lít) để hiện khi đổ xăng (xe điện = 0)
}

local theoMa: { [string]: MauXe } = {}
for _, x in DS do
	theoMa[x.ma] = x
end

local ThongSoXe = {}
ThongSoXe.DS = DS
ThongSoXe.XE_KHOI_DAU = "ChienMaCuaBo"
ThongSoXe.TEN_CAP = { [1] = "Xe đạp", [2] = "Xe số", [3] = "Xe ga", [4] = "Xe ga cao cấp", [5] = "Phân khối lớn" }

-- Thông số theo mã; mã lạ thì trả về nil
function ThongSoXe.Lay(ma: string): MauXe?
	return theoMa[ma]
end

-- Thông số xăng / pin của 1 mẫu xe
function ThongSoXe.NhienLieu(x: MauXe): NhienLieu
	if x.dien then
		local p = PIN[x.ma] or { km = 8, gia = 5000 }
		return { coTon = true, dien = true, binhKm = p.km, giaDay = p.gia, binhLit = 0 }
	end
	local giaKm = GIA_XANG_KM[x.cap]
	if not giaKm then
		return { coTon = false, dien = false, binhKm = 0, giaDay = 0, binhLit = 0 } -- xe đạp thường
	end
	return {
		coTon = true,
		dien = false,
		binhKm = KM_MOT_BINH / (1 + x.xang),
		giaDay = KM_MOT_BINH * giaKm,
		binhLit = LIT_MOT_BINH[x.cap] or 4,
	}
end

-- Màu sơn dạng Color3
function ThongSoXe.MauSon(x: MauXe): Color3
	return Color3.fromRGB(x.mau[1], x.mau[2], x.mau[3])
end

return ThongSoXe
