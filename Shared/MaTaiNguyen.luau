--!strict
-- MaTaiNguyen (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server
-- MỘT CHỖ DUY NHẤT ghi mã các tài nguyên tự tải lên Roblox (ảnh, âm thanh, mô hình…) theo #75:
-- khi chuyển game sang tài khoản khác chỉ cần tải lại tài nguyên và sửa file này.
-- Gamepass / sản phẩm Robux sẽ thêm vào đây ở Giai đoạn 7.
-- Ghi 0 = chưa có (game tự dùng phương án thay thế, không lỗi).

local MaTaiNguyen = {}

-- Giọng đọc chỉ đường kiểu GPS (bước 3.5, #88, #89, #90): GIỌNG MÁY Piper "vi_VN-vais1000-medium" (dữ liệu VAIS-1000,
-- giấy phép CC BY 4.0 → phải ghi công trong màn Credits). Tạo bằng CongCu/GiongDoc/tao_giong_may.py, tải lên 27/11.
-- Vị trí từng câu trong file nằm ở Shared/GiongDocDoan (tự sinh). Ghi 0 = chưa có → phát tiếng "ting".
MaTaiNguyen.GIONG_DOC = {
	cau = 97690526730884, -- Giong_cau.ogg: 23 mẩu câu ("Còn hai trăm mét nữa,", "Sau đó,", "Đã đến quán…")
	re_trai = 131640372556522, -- Giong_re_trai.ogg: "Rẽ trái vào <133 tên phố>."
	re_phai = 93034562407342, -- Giong_re_phai.ogg: "Rẽ phải vào …"
	cheo_trai = 113403322009742, -- Giong_cheo_trai.ogg: "Rẽ nhẹ sang trái vào …"
	cheo_phai = 97423726022470, -- Giong_cheo_phai.ogg: "Rẽ nhẹ sang phải vào …"
} :: { [string]: number }

-- Âm thanh phố phường (bước 5.7, #155), tải lên 19/12 bằng Open Cloud. Vị trí từng mẩu ở Shared/AmThanhChung.
--   dai: giọng Đài Giao thông Phố (giọng máy Piper như GIONG_DOC, ghi công Credits) — CongCu/GiongDoc/tao_dai_rao.py
--   rao: 7 câu rao hàng rong (giọng máy) — cùng công cụ
--   xeApp: tiếng máy xe + chuông app, tự tổng hợp bằng công thức — CongCu/GiongDoc/tao_am_xe_app.py
MaTaiNguyen.AM_THANH = {
	dai = 131026388723439, -- Giong_dai.ogg (146 giây, 154 mẩu)
	rao = 99833789868525, -- Giong_rao.ogg (15 giây, 7 câu)
	xeApp = 127844947032135, -- AmXeApp.ogg (15 giây, 8 âm)
} :: { [string]: number }

-- Bản đồ lớn trong app Ship Phố: 4 ô ảnh vẽ sẵn (#42), thứ tự trái trên, phải trên, trái dưới, phải dưới.
-- Để trống thì app tự vẽ bản đồ bằng nét (đã đủ dùng; ảnh chỉ để đẹp và nhẹ hơn trên điện thoại).
MaTaiNguyen.BAN_DO_O = {} :: { number }

return MaTaiNguyen
