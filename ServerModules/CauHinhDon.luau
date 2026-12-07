--!strict
-- CauHinhDon (ModuleScript, ServerStorage/ServerModules) — CHỈ SERVER đọc (bước 3.6, #93)
-- MỌI CON SỐ của đơn hàng nằm ở đây: muốn chỉnh tiền công, thời gian, tỉ lệ… chỉ sửa file này.
-- Nguồn: LỘ TRÌNH mục D5 (công thức tiền công), #78 (thời gian cho phép), #91 (nổ đơn), #92 (chuỗi nhận đơn),
-- "TÍNH NĂNG 100 MÓN HÀNG SHIP.md" (đặc tính, độ hiếm), "TÍNH NĂNG BOM HÀNG.md" (sao khách, COD).

local C = {}

-- ===== Tiền công (D5.1) =====
C.PHI_CO_BAN = 7500 -- đ
C.DON_GIA_KM = 32000 -- đ / km
C.HE_SO_LOAI = { A = 1.0, B = 1.4, C = 1.8 } -- đồ ăn / tạp hóa / hàng giá trị (D5.3)
C.XE_TOI_THIEU = { A = 1, B = 2, C = 3 } -- cấp xe tối thiểu: xe đạp / xe số / xe ga tầm trung
C.PHU_PHI_COD = 1.05 -- đơn thu hộ +5% (D5.6)
C.TI_LE_COD = 0.4 -- khoảng 40% đơn là thu hộ
C.THUONG_DAC_BIET = { H = 1.2, song = 1.1 } -- món hiếm +20%, hàng sống +10% (không cộng dồn, lấy mức cao nhất)
C.TI_LE_BO = 0.1 -- 10% đơn được khách bo
C.KHACH_BO = 1.1 -- bo thêm 10% tiền công
-- 3.9 (#102): câu khách nhận xét theo số sao (sau này gom vào Shared/CauThoai ở bước 5.1). Giữ luật Mild.
C.NHAN_XET = {
	[5] = { "Nhanh quá, cảm ơn em nhé!", "Hàng còn nguyên, giao chuẩn luôn!", "Shipper có tâm, 5 sao!", "Vừa đói đã có, tuyệt vời!" },
	[4] = { "Đúng giờ, cảm ơn em.", "Ổn áp, lần sau lại đặt.", "Giao cẩn thận, cảm ơn nhé." },
	[3] = { "Hơi lâu một chút, nhưng không sao.", "Lần sau nhanh hơn chút nhé em.", "Chờ hơi lâu nhưng vẫn ổn." },
	[2] = { "Đợi lâu quá em ơi…", "Trễ nhiều quá, lần sau cố gắng nhé.", "Đói meo rồi mới tới…" },
	[1] = { "Hàng bị hỏng mất rồi em ạ.", "Đổ hết rồi, buồn ghê." },
} :: { [number]: { string } }
C.TRAN_THOI_DIEM = 1.4 -- trần cộng dồn hệ số thời điểm (D5.5)

-- ===== 4 dải quãng đường giao (D5.2, km) + thưởng đường xa =====
C.DAI = {
	{ ten = "Gần", tu = 0.0, den = 0.2, xa = 1.0 },
	{ ten = "Trung bình", tu = 0.2, den = 0.5, xa = 1.0 },
	{ ten = "Xa", tu = 0.5, den = 1.0, xa = 1.1 },
	{ ten = "Liên khu", tu = 1.0, den = 1.7, xa = 1.2 },
}
-- tỉ lệ chọn dải theo cấp xe (xe đạp chỉ Gần / Trung bình; xe số thêm Xa; xe ga thêm Liên khu)
C.DAI_THEO_CAP = {
	[1] = { 0.5, 0.5, 0, 0 },
	[2] = { 0.2, 0.45, 0.35, 0 },
	[3] = { 0.1, 0.35, 0.35, 0.2 },
}
-- tỉ lệ chọn loại hàng theo cấp xe (xe số chạy cả đồ ăn, xe ga chạy cả 3 loại — D5.9)
C.LOAI_THEO_CAP = {
	[1] = { A = 1 },
	[2] = { A = 0.4, B = 0.6 },
	[3] = { A = 0.2, B = 0.4, C = 0.4 },
}

-- ===== Độ hiếm ("TÍNH NĂNG 100 MÓN HÀNG SHIP.md", mục 1) =====
C.TI_LE_HIEM = 1 / 50 -- món H
C.TI_LE_IT_GAP = 1 / 15 -- món I

-- ===== Sao khách (TÍNH NĂNG BOM HÀNG: khách 5★ … 1★) =====
C.TI_LE_SAO = { [5] = 0.4, [4] = 0.3, [3] = 0.18, [2] = 0.08, [1] = 0.04 }
C.SAO_TOI_THIEU_HANG_GIA_TRI = 3
-- ===== 3.10 Bom hàng (#103, TÍNH NĂNG BOM HÀNG) — chỉ đơn 💵 thu hộ =====
C.TI_LE_BOM = { [5] = 0.01, [4] = 0.03, [3] = 0.06, [2] = 0.12, [1] = 0.20 } -- theo sao khách, trung bình ≈ 4%
C.KC_BAO_KHACH = 120 -- studs ≈ 33 m: app tự gọi báo khách → server quyết định bom (cùng lúc khách ra đứng chờ, #98)
C.BOM_MIEN_GIAY_DAU = 600 -- người mới: 10 phút chơi đầu không bị bom
C.BOM_MIEN_SO_COD_DAU = 5 -- …và 5 đơn thu hộ đầu tiên
C.BOM_CACH_TOI_THIEU = 9 -- không bom 2 đơn liền; tối đa 1 lần bom trong 10 đơn thu hộ
C.BOM_BU = 0.3 -- bị bom: app bù 30% tiền công
C.BOM_TRA_THEM = 0.2 -- mang trả hàng về quán: +20% (tổng 50%)
C.BOM_TRA_GIAY = 180 -- 3 phút để mang trả
C.BOM_LUOT_GOI_LAI = 2 -- gọi lại tối đa 2 lần
C.BOM_GOI_LAI_GIAY = 8 -- mỗi lần gọi lại chuông đổ ~8 giây
C.BOM_GOI_LAI_NGHE = 0.35 -- ~35% khách nghe máy & ra nhận
C.BOM_CHO_XUONG = 15 -- "em đang xuống": chờ 15 giây
C.BOM_DANG_XUONG_RA = 0.6 -- …60% khách xuống thật
C.BOM_NGHE_CAU = 5 -- đổi ý / vắng / không đặt: nghe câu thoại ~5 giây rồi chốt bom
C.BOM_CHO_TOI_DA = 60 -- bỏ mặc cuộc gọi quá 60 giây thì tự chốt bom
C.TI_LE_TINH_HUONG = { KhongNghe = 0.35, DangXuong = 0.2, DoiY = 0.2, VangNha = 0.15, KhongDat = 0.1 }
-- câu thoại hài, nhẹ nhàng, không xúc phạm (sau này gom vào Shared/CauThoai ở 5.1)
C.TINH_HUONG_BOM = {
	KhongNghe = { cau = "Tút… tút… tút… Khách không nghe máy.", cuu = true },
	DangXuong = { cau = "“Anh chờ em một tí, em đang xuống!”", cuu = true },
	DoiY = { cau = "“Thôi anh ơi, em không lấy nữa…”", cuu = false },
	VangNha = { cau = "“Em đi vắng rồi, mai anh giao lại nhé!”", cuu = false },
	KhongDat = { cau = "“Ơ, em có đặt gì đâu ạ?”", cuu = false },
} :: { [string]: { cau: string, cuu: boolean } }
C.CAU_CUU_DON = { "“Alo, em xuống ngay đây ạ!”", "“Xin lỗi anh, em vừa tắm xong, em ra đây!”", "“Em đây em đây, chờ em xíu!”" }

-- ===== Chọn quán (D5.1: ưu tiên quán cách người chơi 80–170 m) =====
C.QUAN_GAN_TU = 286 -- studs ≈ 80 m
C.QUAN_GAN_DEN = 607 -- studs ≈ 170 m
C.QUAN_XA_NHAT = 900 -- studs ≈ 250 m: món nào không có quán trong tầm này thì tạm không ra đơn món đó
C.QUAN_GAN_NHAT = 60 -- studs: không ra đơn ở quán ngay dưới chân

-- ===== Thời gian cho phép (#78): Σ đoạn ÷ min(tốc độ xe, giới hạn phố) × 1,4 + 30 giây =====
C.HE_SO_THOI_GIAN = 1.4
C.CONG_THEM_GIAY = 30
C.THEM_GIAY_DI_BO = 40 -- 3.8 (#98): xuống xe đi bộ tới cửa quán + cửa nhà khách (~20 giây mỗi đầu)
C.DUNG_GIO = { -- (tỉ lệ thời gian đã dùng ≤ …, hệ số, tên) — D5.4
	{ 0.75, 1.15, "Giao nhanh" },
	{ 1.0, 1.0, "Đúng giờ" },
	{ 1.5, 0.8, "Trễ" },
	{ math.huge, 0.5, "Trễ nhiều" },
}
C.HE_SO_TOI_THIEU = 0.5 -- tổng hệ số giờ × đặc tính không bao giờ dưới ×0,5

-- ===== Đặc tính hàng =====
C.NGUYEN_VEN = 1.05 -- 💥💧🐔 còn vạch / 🔥🧊 giao đúng giờ: +5%
C.HANG_HU = 0.85 -- 💥💧🐔 mất hết vạch: −15%
C.SO_VACH = 3
C.SO_VACH_DAY_CHANG = 4 -- 4.8 (#134): hàng 💥 có dây chằng (Shared/DoShipperChung)
C.TRE_TUI_NHIET = 1.2 -- 4.8 (#134): có túi giữ nhiệt thì trễ tới 20% vẫn "còn nóng / mát"
C.VACH_GIAM_TOC = 38 -- studs/s²: giảm tốc mạnh hơn mức này (phanh gấp, đâm) thì mất 1 vạch…
C.VACH_TOC_DO_TU = 20 -- …khi đang chạy nhanh hơn ~20 km/h
C.VACH_NAY = 14 -- studs/s: vận tốc dọc đổi đột ngột (leo vỉa hè, ổ gà, rơi) — chỉ tính với 💧 dễ đổ
C.VACH_NGHI = 1.5 -- giây: mất 1 vạch rồi thì chờ chừng này mới tính tiếp

-- ===== Nổ đơn (#91) & chuỗi (#92) =====
C.CHO_NO_TU, C.CHO_NO_DEN = 6, 12 -- giây đủ điều kiện liên tục rồi mới nổ 1 đơn
C.HET_HAN_NO = 15 -- giây để nhận
C.KHOA_SAU_HUY = 60 -- hủy đơn đã nhận: 60 giây không có đơn mới
C.CHUOI_DU = 5 -- nhận liên tiếp 5 đơn…
C.THUONG_CHUOI = 1.1 -- …đơn thứ 5 được +10%

-- ===== Chợ đơn (#97): danh sách riêng từng người để tự chọn =====
C.SO_DON_CHO = 5 -- số đơn trong chợ
C.HET_HAN_CHO_TU, C.HET_HAN_CHO_DEN = 150, 210 -- mỗi đơn ở chợ khoảng 3 phút (lệch nhau để không hết hạn cùng lúc)
C.CHO_LAM_MOI = 10 -- giây: bấm "Làm mới" tối đa 1 lần / 10 giây
C.CHO_XEM_CACH = 2 -- giây: client xin danh sách tối đa 1 lần / 2 giây

-- ===== Kiểm tra lấy / giao (chống hack, D5.12) =====
C.KC_TOI_CUA = 80 -- (cũ, trước 3.8 — không dùng nữa) studs ≈ 22 m: phải đứng trong tầm này quanh cửa quán / nhà khách (#64 đỗ gần cửa ≤ 21 m)
C.KC_TOI_DUONG = 35 -- (cũ, không dùng nữa) hoặc trong tầm này quanh điểm trên đường trước cửa
C.NHANH_TOI_DA = 1.25 -- không thể đi nhanh hơn tốc độ tối đa của xe × 1,25 (trừ hao)
-- 3.8 (#98): lấy / giao phải XUỐNG XE, đứng ở vòng sáng trước cửa
C.KC_GOI_CUA = 14 -- studs ≈ 4 m quanh chỗ đứng trước cửa (client hiện nút khi ≤ 10 studs; trừ hao trễ mạng)
C.DI_BO_NANG = 0.8 -- ôm hàng ⚖️ nặng / 📦 cồng kềnh: đi bộ chậm còn 80%
-- 3.8 phần 2 (#100): giao tận tầng nhà tập thể
C.TI_LE_LEN_TANG = 0.10 -- ~10% đơn giao lên phòng trên tầng (nếu có phòng hợp quãng đường)
C.THEM_TIEN_MOI_TANG = 0.05 -- từ tầng 2: mỗi tầng +5% tiền công (tầng 3 = +10%)
C.THEM_GIAY_MOI_TANG = 20 -- giây thêm vào thời gian cho phép cho mỗi tầng phải leo
C.KC_GOI_CUA_PHONG = 6 -- studs ≈ 1,7 m quanh chỗ đứng trước cửa phòng (phòng cách nhau 11 studs)
C.TANG_HRP_TU, C.TANG_HRP_DEN = 1, 5.5 -- studs: HumanoidRootPart cao hơn mặt sàn hành lang trong khoảng này = đang đứng đúng tầng (đứng thẳng ≈ 3)

C.TEN_KHACH = { "Chị Lan", "Anh Tuấn", "Cô Mai", "Bác Hùng", "Em Linh", "Anh Minh", "Chị Hoa", "Chú Bình", "Bạn Nam", "Cô Thảo",
	"Anh Dũng", "Chị Ngọc", "Bác Hưng", "Em Vy", "Cô Hằng", "Chú Tâm" }

-- ===== 4.4 Ngõ cụt (#41, #52, #127) =====
C.NGO_CUT_TU_DON = 10 -- người mới: phải giao xong ít nhất 10 đơn mới có thể bị chỉ đường dẫn nhầm vào ngõ cụt
C.NGO_CUT_CACH_DON = 10 -- tối đa 1 lần dẫn nhầm mỗi 10 đơn
C.NGO_CUT_LOI_TOI_THIEU = 8 -- giây: tuyến qua "lối tắt" phải nhanh hơn tuyến thật ít nhất ngần này mới tính là dính
C.NGO_CUT_BU_TU, C.NGO_CUT_BU_DEN = 25, 60 -- giây cộng bù khi bị dẫn nhầm (tính theo quãng vào + ra ngõ)
C.NGO_CUT_KC_KIEM = 70 -- studs: server chỉ nhận "đã vào ngõ cụt" khi người chơi đứng cách cuối ngõ ≤ ngần này
return C
