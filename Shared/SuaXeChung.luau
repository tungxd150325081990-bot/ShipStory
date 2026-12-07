--!strict
-- SuaXeChung (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server (bước 4.7, #132, chủ dự án chốt 07/12)
-- Mọi con số của ĐỘ BỀN XE, THỦNG XĂM, VÁ XE, TIỆM SỬA XE, MUA XE CŨ ở 1 chỗ để cân bằng ở 6.7.

local SuaXeChung = {}

-- ===== Độ bền =====
SuaXeChung.KM_MOI_PHAN = 1.5 -- chạy 1,5 km mất 1% độ bền (xe gốc) — chủ dự án chốt 07/12 (tài liệu cũ 0,5 km)
SuaXeChung.BEN_TOI_THIEU = 30 -- %, không xuống thấp hơn
SuaXeChung.BEN_THAP = 50 -- % dưới mức này: nhắc 1 lần, dễ thủng xăm gấp đôi
SuaXeChung.DAM_MANH_KMH = 25 -- đâm vật cố định (tường, nhà, cột, xe tải đỗ…) hoặc khối ô tô / buýt NPC khi nhanh hơn chừng này…
SuaXeChung.DAM_MANH_MAT = 0.5 -- …mất thêm 0,5% độ bền (tối đa 1 lần / 3 giây) — chủ dự án chốt 07/12 (#133); xe máy NPC + người chơi khác không tính
SuaXeChung.DAM_MANH_CACH = 3

-- hệ số hao mòn theo cột "Bền" của mẫu xe (ThongSoXe.ben): +25 → hao chậm 25% (×0,75); −15 → hao nhanh 15% (×1,15)
function SuaXeChung.HeSoHao(ben: number?): number
	return math.max(0.2, 1 - (ben or 0) / 100)
end
-- xe gốc 0đ (Chiến Mã Của Bố) không hao mòn
function SuaXeChung.CoHaoMon(gia: number): boolean
	return gia > 0
end

-- ===== Thủng xăm =====
SuaXeChung.KM_MOI_LAN_THUNG = 15 -- trung bình 15 km thủng 1 lần (≈ 40–50 phút lái)
SuaXeChung.KHONG_THUNG_DAU = 10 * 60 -- 10 phút chơi đầu không thủng (đồng hồ cá nhân)
SuaXeChung.CACH_THUNG = 15 * 60 -- 15 phút sau lần thủng trước mới thủng tiếp
SuaXeChung.TOC_THUNG = 10 -- km/h tối đa khi đang thủng xăm (lết)
SuaXeChung.BU_DON = 120 -- giây cộng thêm cho đơn đang chạy khi bị thủng

-- ===== Vá / sửa =====
SuaXeChung.GIA_VA_VIA_HE = 20000
SuaXeChung.GIA_VA_TIEM = 30000
SuaXeChung.GIA_VA_LUU_DONG = 40000
SuaXeChung.GIAY_VA = 10 -- thợ vá mất 10 giây
-- vá lưu động (#133): thợ xuất phát từ hàng vá / tiệm có đường đi ngắn nhất tới xe, chạy xe máy theo đường phố thật
SuaXeChung.KMH_THO = 35 -- km/h tốc độ thợ chạy → thời gian chờ theo quãng đường thật
SuaXeChung.THO_DOI_DUONG = 20 -- studs: xe bị dắt / lết đi xa hơn chừng này so với chỗ đã báo thì thợ đổi đường
SuaXeChung.THO_TOI_DA = 5 * 60 -- giây: quá lâu chưa gặp được xe thì thợ về (không lấy tiền)
SuaXeChung.CHO_MIEN_PHI = 5 * 60 -- không đủ tiền: vá lưu động miễn phí, tối đa 1 lần / 5 phút
SuaXeChung.SUA_MOI_PHAN = 0.005 -- sửa 1% độ bền = 0,5% giá mua xe
SuaXeChung.GIAY_SUA = 8
SuaXeChung.KC_DICH_VU = 16 -- studs (≈ 4,5 m): xe (và người, nếu đang đi bộ) phải ở gần chỗ vá / tiệm chừng này

-- điểm trong Shared/DiemKhu1: 3 hàng vá xe vỉa hè + 1 tiệm sửa xe
SuaXeChung.HANG_VA = { 31, 33, 34 }
SuaXeChung.TIEM_SUA = 32

-- tiền sửa độ bền từ `ben` lên 100% (làm tròn lên 100đ)
function SuaXeChung.GiaSua(giaMua: number, ben: number): number
	local thieu = math.max(0, 100 - ben)
	return math.ceil(giaMua * SuaXeChung.SUA_MOI_PHAN * thieu / 100) * 100
end

-- ===== Mua xe cũ ở Chú Tư =====
SuaXeChung.SO_XE_CU = 3
SuaXeChung.DOI_XE_CU = 20 * 60 -- giây: đổi danh sách xe cũ
SuaXeChung.TI_LE_GIA_CU = 0.7
SuaXeChung.BEN_XE_CU = 70

return SuaXeChung
