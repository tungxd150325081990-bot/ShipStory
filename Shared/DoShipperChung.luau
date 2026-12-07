--!strict
-- DoShipperChung (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 4.8, #134, chủ dự án chốt 07/12)
-- Mọi con số của CỬA HÀNG ĐỒ SHIPPER (điểm 36, số 27 Hàng Bông) ở 1 chỗ để cân bằng ở 6.7.
-- Chỉ bán bằng tiền game, không bán bằng Robux (#40). Server tự tra giá ở đây, client chỉ gửi mã món.

local DoShipperChung = {}

DoShipperChung.DIEM = 36 -- Shared/DiemKhu1: "Cửa hàng đồ shipper", số 27 Hàng Bông
DoShipperChung.KC_CUA_HANG = 14 -- studs (≈ 4 m): đứng gần quầy chừng này mới mua được

-- ===== Mũ bảo hiểm: không hao mòn, người mới được tặng mũ trắng; mũ màu chỉ để đẹp =====
export type MauMu = { ma: string, ten: string, gia: number, mau: Color3, bong: boolean? }
DoShipperChung.MU = {
	{ ma = "Trang", ten = "Mũ trắng", gia = 0, mau = Color3.fromRGB(240, 240, 236) }, -- tặng sẵn, không bán
	{ ma = "Xam", ten = "Mũ xám", gia = 50000, mau = Color3.fromRGB(130, 134, 140) },
	{ ma = "XanhReu", ten = "Mũ xanh rêu", gia = 50000, mau = Color3.fromRGB(86, 110, 70) },
	{ ma = "Do", ten = "Mũ đỏ", gia = 150000, mau = Color3.fromRGB(210, 40, 40), bong = true },
	{ ma = "XanhDuong", ten = "Mũ xanh dương", gia = 150000, mau = Color3.fromRGB(40, 110, 220), bong = true },
	{ ma = "Vang", ten = "Mũ vàng", gia = 150000, mau = Color3.fromRGB(245, 196, 30), bong = true },
	{ ma = "DenBong", ten = "Mũ đen bóng", gia = 150000, mau = Color3.fromRGB(28, 28, 32), bong = true },
} :: { MauMu }
DoShipperChung.MU_TANG = "Trang"
function DoShipperChung.LayMu(ma: any): MauMu?
	for _, m in DoShipperChung.MU do
		if m.ma == ma then
			return m
		end
	end
	return nil
end
DoShipperChung.GIAY_DOI_MU = 0.8 -- đội / tháo mũ mất chừng này (nhân vật đứng yên)
DoShipperChung.TOC_DOI_MU = 3 -- km/h: xe phải gần như đứng yên mới đội / tháo được

-- (biểu tượng 🥡 cho túi giữ nhiệt: 🎒 là nút "Túi đồ" trên màn hình)
-- ===== Đồ dùng có số lượt (hao theo đúng việc của nó), mua thêm cộng dồn tối đa 2 bộ =====
export type DoDung = { ma: string, ten: string, gia: number, luot: number, donVi: string, moTa: string }
DoShipperChung.DO = {
	{ ma = "TuiNhiet", ten = "🥡 Túi giữ nhiệt", gia = 120000, luot = 30, donVi = "đơn",
		moTa = "Hàng 🔥 / 🧊 giao trễ tới 20% thời gian vẫn được +5% \"còn nóng / mát\". Trừ 1 lượt mỗi đơn 🔥 / 🧊." },
	{ ma = "DayChang", ten = "🔗 Dây chằng hàng", gia = 20000, luot = 30, donVi = "đơn",
		moTa = "Hàng 💥 dễ vỡ có 4 vạch an toàn thay vì 3. Trừ 1 lượt mỗi đơn 💥." },
	{ ma = "AoMua", ten = "🧥 Bộ đồ đi mưa", gia = 40000, luot = 10, donVi = "trận mưa",
		moTa = "Trời mưa tự mặc khi lái xe; không có thì năng lượng tụt nhanh hơn 10%. Trừ 1 lượt mỗi trận mưa." },
} :: { DoDung }
DoShipperChung.BO_TOI_DA = 2 -- còn lượt vẫn mua thêm được, tối đa 2 bộ (vd túi giữ nhiệt 60 lượt)
DoShipperChung.NHAC_SAP_HET = 3 -- còn chừng này lượt thì nhắc 1 lần
function DoShipperChung.LayDo(ma: any): DoDung?
	for _, d in DoShipperChung.DO do
		if d.ma == ma then
			return d
		end
	end
	return nil
end

DoShipperChung.SO_VACH_DAY_CHANG = 4 -- 💥 có dây chằng: 4 vạch (thường 3, CauHinhDon.SO_VACH)
DoShipperChung.TRE_TUI_NHIET = 1.2 -- có túi giữ nhiệt: trễ tới 20% vẫn "còn nóng / mát"
DoShipperChung.MUA_TUT_THEM = 1.1 -- mưa mà không mặc bộ đồ đi mưa: năng lượng tụt nhanh hơn 10% (khi lái xe)

return DoShipperChung
