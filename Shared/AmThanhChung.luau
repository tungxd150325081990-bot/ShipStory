--!strict
-- AmThanhChung (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server — bước 5.7 (#155)
-- Bảng số + vị trí từng mẩu âm thanh của "Âm thanh phố phường". Mã file tự tải lên nằm ở Shared/MaTaiNguyen.AM_THANH (#75).
--   • DAI / DAI_PHO: vị trí (giây) từng mẩu trong file giọng Đài Giao thông Phố (giọng máy Piper, như #89):
--     câu cố định + phần trước / sau tên phố của 7 loại sự cố + 133 tên phố (cùng thứ tự Shared/GiongDocDoan.TEN_PHO).
--   • RAO: 7 câu rao hàng rong · XE_APP: tiếng máy xe (lặp liền) + chuông app (tự tổng hợp, không giấy phép ngoài).
--   • PSE: âm không khí phố có sẵn trên Roblox của Pro Sound Effects (đối tác cấp phép của Roblox, dùng tự do).
--   • DIEM_RAO: chỗ người bán rong rao trên vỉa hè (tới 5.8 có người bán rong thì gắn tiếng vào họ).
-- Sinh lại giọng: CongCu/GiongDoc/tao_dai_rao.py (→ vi_tri.json), âm xe: tao_am_xe_app.py (→ vi_tri_am.json), rồi chép số vào đây.

local M = {}

-- 3 nhóm âm lượng (Cài đặt trong app Ship Phố). Mức chọn: 100 → 75 → 50 → 25 → 0 (Tắt). Hồ sơ: CaiDat.AmXe / AmPho / AmGiong.
M.MUC_AM_LUONG = { 100, 75, 50, 25, 0 }
M.NHOM = {
	Xe = { caiDat = "AmXe", nhan = "🛵 Tiếng xe & còi" },
	Pho = { caiDat = "AmPho", nhan = "🏙️ Tiếng phố, mưa, rao" },
	Giong = { caiDat = "AmGiong", nhan = "🗣️ Giọng đọc & chuông app" },
}

-- Tiếng máy xe: cao độ (PlaybackSpeed) và âm lượng theo tỉ lệ tốc độ r = km/h ÷ tốc độ tối đa của mẫu xe (0..1)
M.MAY_XE = {
	SO_XE_TOI_DA = 6, -- chỉ phát tiếng máy cho 6 xe gần camera nhất (kể cả xe mình)
	BAN_KINH = 150, -- studs ≈ 42 m: xa hơn thì không tạo tiếng máy
	NGHE_XA = 140, -- RollOffMaxDistance (≈ 40 m, như còi #84)
	XeSo = { caoMin = 0.8, caoMax = 1.35, soSo = 4, toMin = 0.32, toMax = 0.6 }, -- có 4 số: lên số thì tiếng trầm lại
	XeGa = { caoMin = 0.8, caoMax = 1.8, toMin = 0.28, toMax = 0.5 }, -- côn tự động: cao độ lên đều
	XeDien = { caoMin = 0.7, caoMax = 1.5, toMin = 0.06, toMax = 0.25 }, -- chỉ rì nhẹ
	XeDap = { caoMin = 0.6, caoMax = 1.6, toMin = 0, toMax = 0.35 }, -- tạch tạch líp, đứng yên thì im
}

-- Không khí phố (âm lượng gốc, trước khi nhân mức Cài đặt)
M.KHONG_KHI = {
	phoNgay = 0.22, phoCaoDiem = 0.32, phoDem = 0.08, -- tiếng phố làm nền theo giờ
	cho = 0.45, -- trong chợ Đồng Xuân (06:00–22:00)
	chim = 0.2, chimTu = 5, chimDen = 8, -- chim hót sáng sớm
	de = 0.2, deTu = 19, deDen = 5, -- tiếng dế đêm
	trongNha = 0.4, -- có mái trên đầu (trong nhà, dưới mái): tiếng ngoài trời nhỏ còn 40%
	khiMua = 0.5, -- trời mưa: tiếng phố nhỏ đi (tiếng mưa át)
}
M.PSE = {
	pho = 9112887235, -- Tokyo Fish Market 1: phố nhỏ, xe máy, tiếng người, thưa (46 giây, lặp)
	cho = 9120112286, -- Tokyo Fish Market 2: người bán, khách, đóng gói hàng (51 giây)
	chim = 9112804747, -- Jungle Birds 2: chim hót nhẹ (72 giây, lặp)
	de = 9112826565, -- Malaysian Forest 1: dế + ve đêm khuya, xa xa có gà gáy, chó sủa (36 giây, lặp)
}

-- Tiếng rao: mỗi chỗ 1 người bán, rao lại sau 18–40 giây, 06:00–21:00; chỉ tạo loa ở chỗ cách camera ≤ 300 studs
M.RAO_CAU_HINH = { cachMin = 18, cachMax = 40, tu = 6, den = 21, banKinh = 300, ngheXa = 160, to = 0.85, cao = 0.93 }
M.DIEM_RAO = { -- { phố, x, y, z, câu rao (số thứ tự trong M.RAO) }
	{ "Hàng Bạc", -231.3, 4.1, -1011.1, 1 },
	{ "Hàng Đào", -377.0, 4.1, -804.3, 7 },
	{ "Hàng Buồm", 112.5, 4.1, -1751.3, 2 },
	{ "Hàng Gai", -805.0, 4.1, -130.3, 5 },
	{ "Lò Sũ", 1175.9, 4.1, 70.6, 3 },
	{ "Hàng Bè", 690.1, 4.1, -439.4, 4 },
	{ "Hàng Mã", -1093.8, 4.1, -2116.9, 6 },
	{ "Hàng Bông", -2303.8, 4.1, 743.3, 1 },
	{ "Hàng Bồ", -1112.7, 4.1, -963.5, 3 },
	{ "Đinh Liệt", -50.6, 4.1, -463.7, 6 },
	{ "Hàng Chiếu", -207.3, 4.1, -2238.2, 2 },
}

-- Đài Giao thông Phố: bản tin mới (cách bản trước ≥ 120 giây) mở bằng nhạc hiệu + lời chào, kết bằng 1 câu chúc
M.DAI_CAU_HINH = { cachBanTin = 120, to = 0.9 }

-- ===== Vị trí từng mẩu (giây): { bắt đầu, dài } — sinh từ vi_tri.json / vi_tri_am.json, đừng sửa tay =====
M.DAI = {
	NhacHieu = { 0.100, 1.600 },
	MoDau1 = { 1.850, 3.831 },
	MoDau2 = { 5.831, 4.226 },
	TroiMua1 = { 10.207, 3.866 },
	GioCaoDiem1 = { 14.223, 4.400 },
	KetThuc1 = { 18.774, 2.705 },
	KetThuc2 = { 21.629, 3.413 },
	OtoChetMay_Truoc = { 25.192, 1.671 },
	OtoChetMay_Sau = { 27.013, 1.193 },
	BaGac_Truoc = { 28.355, 1.647 },
	BaGac_Sau = { 30.153, 1.146 },
	ThungLop_Truoc = { 31.449, 1.531 },
	ThungLop_Sau = { 33.130, 0.461 },
	DaoDuong_Truoc = { 33.741, 0.962 },
	DaoDuong_Sau = { 34.854, 0.670 },
	CayDo_Truoc = { 35.674, 0.811 },
	CayDo_Sau = { 36.635, 1.146 },
	Ngap_Truoc = { 37.931, 1.160 },
	Ngap_Sau = { 39.241, 0.937 },
	ChoHop_Truoc = { 40.328, 0.486 },
	ChoHop_Sau = { 40.965, 1.181 },
} :: { [string]: { number } }
-- tên phố: thứ tự i = Shared/GiongDocDoan.TEN_PHO[tên bản đồ] (133 tên)
M.DAI_PHO = {
	{ 42.296, 0.475 }, { 42.920, 0.521 }, { 43.591, 0.591 }, { 44.332, 0.544 }, { 45.027, 0.521 }, { 45.698, 0.498 },
	{ 46.346, 0.510 }, { 47.005, 0.521 }, { 47.677, 0.533 }, { 48.359, 1.241 }, { 49.750, 0.823 }, { 50.723, 1.032 },
	{ 51.905, 0.533 }, { 52.588, 0.777 }, { 53.515, 0.521 }, { 54.186, 0.730 }, { 55.066, 0.486 }, { 55.703, 0.568 },
	{ 56.420, 0.591 }, { 57.161, 0.707 }, { 58.018, 0.753 }, { 58.921, 0.811 }, { 59.883, 0.544 }, { 60.577, 0.533 },
	{ 61.260, 0.742 }, { 62.152, 0.753 }, { 63.055, 0.556 }, { 63.761, 0.591 }, { 64.502, 0.568 }, { 65.220, 0.568 },
	{ 65.937, 0.637 }, { 66.724, 0.579 }, { 67.454, 0.602 }, { 68.206, 0.544 }, { 68.901, 0.742 }, { 69.792, 0.649 },
	{ 70.591, 0.602 }, { 71.344, 0.544 }, { 72.038, 0.533 }, { 72.721, 0.602 }, { 73.473, 0.556 }, { 74.179, 0.475 },
	{ 74.804, 0.579 }, { 75.533, 0.568 }, { 76.251, 0.486 }, { 76.887, 0.521 }, { 77.558, 0.498 }, { 78.206, 0.452 },
	{ 78.808, 0.568 }, { 79.525, 0.544 }, { 80.220, 0.440 }, { 80.810, 0.452 }, { 81.411, 0.486 }, { 82.048, 0.730 },
	{ 82.928, 0.765 }, { 83.843, 0.556 }, { 84.549, 0.742 }, { 85.441, 0.510 }, { 86.100, 0.521 }, { 86.771, 0.556 },
	{ 87.477, 0.405 }, { 88.032, 0.556 }, { 88.738, 0.672 }, { 89.561, 0.765 }, { 90.476, 0.695 }, { 91.321, 0.544 },
	{ 92.015, 0.568 }, { 92.733, 0.765 }, { 93.648, 0.591 }, { 94.389, 0.544 }, { 95.083, 0.579 }, { 95.812, 0.544 },
	{ 96.507, 1.009 }, { 97.666, 0.544 }, { 98.360, 0.510 }, { 99.020, 0.788 }, { 99.958, 0.602 }, { 100.710, 0.463 },
	{ 101.323, 0.719 }, { 102.192, 0.544 }, { 102.886, 0.510 }, { 103.546, 0.568 }, { 104.263, 0.510 }, { 104.923, 0.568 },
	{ 105.641, 0.602 }, { 106.393, 0.521 }, { 107.064, 0.719 }, { 107.933, 0.788 }, { 108.871, 0.498 }, { 109.519, 0.533 },
	{ 110.202, 0.533 }, { 110.885, 0.579 }, { 111.614, 0.579 }, { 112.343, 0.556 }, { 113.049, 0.556 }, { 113.755, 0.463 },
	{ 114.368, 0.742 }, { 115.260, 0.544 }, { 115.954, 0.556 }, { 116.660, 0.556 }, { 117.366, 0.556 }, { 118.072, 0.649 },
	{ 118.871, 0.428 }, { 119.450, 0.579 }, { 120.179, 0.498 }, { 120.827, 0.951 }, { 121.927, 0.765 }, { 122.842, 0.556 },
	{ 123.548, 0.649 }, { 124.347, 0.672 }, { 125.169, 0.765 }, { 126.084, 0.510 }, { 126.744, 0.835 }, { 127.729, 1.253 },
	{ 129.131, 0.811 }, { 130.093, 0.904 }, { 131.147, 0.951 }, { 132.248, 0.730 }, { 133.128, 0.800 }, { 134.078, 0.579 },
	{ 134.807, 0.533 }, { 135.490, 0.614 }, { 136.254, 0.568 }, { 136.971, 0.742 }, { 137.863, 0.533 }, { 138.546, 0.533 },
	{ 139.229, 1.102 }, { 140.480, 0.486 }, { 141.117, 1.380 }, { 142.647, 0.544 }, { 143.342, 0.533 }, { 144.024, 0.928 },
	{ 145.102, 0.765 },
} :: { { number } }
M.RAO = { -- 7 câu rao (giọng máy, đọc chậm)
	{ 0.100, 2.043 }, -- Bánh mì nóng giòn đây! Bánh mì đây!
	{ 2.293, 2.252 }, -- Xôi nóng đây! Xôi xéo, xôi lạc đây!
	{ 4.696, 1.637 }, -- Ai đồng nát sắt vụn bán không?
	{ 6.483, 2.183 }, -- Bánh bao nóng đây! Bánh bao nhân thịt đây!
	{ 8.815, 2.299 }, -- Ai chổi lông gà, chổi quét nhà không?
	{ 11.264, 1.800 }, -- Bỏng ngô đây! Bỏng ngô nóng giòn đây!
	{ 13.214, 1.974 }, -- Hoa quả tươi đây! Cam, xoài, ổi đây!
} :: { { number } }
M.XE_APP = { -- AmXeApp.ogg (tự tổng hợp: CongCu/GiongDoc/tao_am_xe_app.py)
	XeSo = { 0.1000, 2.0000 },
	XeGa = { 2.5000, 2.0000 },
	XeDien = { 4.9000, 1.0000 },
	XeDap = { 6.3000, 1.0000 },
	DonMoi = { 7.7000, 1.0200 },
	TienVe = { 9.1200, 0.8800 },
	ChuongGoi = { 10.4000, 1.5700 },
	Tut = { 12.3700, 2.0999 },
} :: { [string]: { number } }

return M
