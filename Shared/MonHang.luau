--!strict
-- MonHang (ModuleScript, ReplicatedStorage/Shared) — dùng chung client + server. TỰ SINH từ CongCu/DonHang/gen_mon.py
-- 40 món của Bản 1.0 (#93, tài liệu "DANH SÁCH 40 MÓN BẢN 1.0.md"). Sửa món: sửa gen_mon.py rồi sinh lại.
-- so: số món trong bảng 126 món · loai: A đồ ăn / B tạp hóa / C hàng giá trị · dacTinh: nong 🔥 lanh 🧊 vo 💥 do 💧 song 🐔 ck 📦 nang ⚖️ mui 👃
--   ("mua" = đổi theo mùa: hè 🧊💧, đông 🔥💧) · hiem: T thường / I ít gặp / H hiếm / D theo giờ
-- gio: các khung giờ bán theo GIỜ GAME {từ, đến} (đến < từ = qua nửa đêm) · lay: số điểm trong Shared/DiemKhu1, "nha" = nhà khách gửi
-- giao: nha (nhà ống) / truong (cổng trường) / benhvien (cổng bệnh viện) · tt: ca = 💳 hoặc 💵 / tra = luôn 💳 · dacSan: tên phố (📍)

export type Mon = {
	so: number, icon: string, ten: string, loai: string, dacTinh: { string }, giaTri: number, hiem: string,
	gio: { { number } }, lay: { number } | string, giao: string, tt: string, dacSan: string?, ghiChu: string,
}

local MonHang = {}

MonHang.DS = {
	{ so = 1, icon = "🍜", ten = "Phở bò tái chín", loai = "A", dacTinh = { "nong", "do" }, giaTri = 60000, hiem = "T",
		gio = { { 5, 10 }, { 18, 23 } }, lay = { 1 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Nước dùng để riêng nha anh" },
	{ so = 2, icon = "🥖", ten = "Bánh mì pate trứng", loai = "A", dacTinh = { "nong" }, giaTri = 25000, hiem = "T",
		gio = { { 0, 24 } }, lay = { 2 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Nhiều pate, ít tương ớt" },
	{ so = 3, icon = "🍚", ten = "Xôi xéo hành phi", loai = "A", dacTinh = { "nong" }, giaTri = 20000, hiem = "T",
		gio = { { 5, 11 } }, lay = { 3 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Nhiều hành phi giúp em nha" },
	{ so = 5, icon = "🥢", ten = "Bún chả que tre", loai = "A", dacTinh = { "nong" }, giaTri = 50000, hiem = "T",
		gio = { { 10, 15 } }, lay = { 4, 56 }, giao = "nha", tt = "ca", dacSan = "Hàng Quạt", ghiChu = "Chả viên nhiều hơn chả miếng" },
	{ so = 6, icon = "🍢", ten = "Bún đậu mắm tôm", loai = "A", dacTinh = { "mui" }, giaTri = 55000, hiem = "T",
		gio = { { 10, 21 } }, lay = { 5, 57 }, giao = "nha", tt = "ca", dacSan = "Hàng Khay", ghiChu = "MẮM TÔM, KHÔNG PHẢI NƯỚC MẮM!" },
	{ so = 12, icon = "🥤", ten = "Trà sữa 100% đường", loai = "A", dacTinh = { "do" }, giaTri = 45000, hiem = "T",
		gio = { { 8, 23 } }, lay = { 8 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Ít đá, nhiều trân châu, 100% đường. Em đang ăn kiêng ạ" },
	{ so = 13, icon = "☕", ten = "Cà phê trứng", loai = "A", dacTinh = { "nong", "do" }, giaTri = 35000, hiem = "T",
		gio = { { 6, 22 } }, lay = { 9, 10 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Đổ là mất cả lớp kem trứng đấy" },
	{ so = 15, icon = "🧊", ten = "1 cốc trà đá ship 1 km", loai = "A", dacTinh = { "do" }, giaTri = 3000, hiem = "H",
		gio = { { 6, 23 } }, lay = { 37, 38, 39 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Khát quá không đi nổi" },
	{ so = 16, icon = "🍦", ten = "Kem que phố cổ (10 que)", loai = "A", dacTinh = { "lanh" }, giaTri = 80000, hiem = "T",
		gio = { { 8, 23 } }, lay = { 11, 52 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Tan là em không nhận đâu nha" },
	{ so = 18, icon = "🥭", ten = "Hoa quả dầm", loai = "A", dacTinh = { "lanh" }, giaTri = 35000, hiem = "T",
		gio = { { 9, 22 } }, lay = { 49 }, giao = "nha", tt = "ca", dacSan = "Tô Tịch", ghiChu = "Sữa chua để riêng" },
	{ so = 20, icon = "🍗", ten = "Gà rán 1 xô", loai = "A", dacTinh = { "nong" }, giaTri = 150000, hiem = "T",
		gio = { { 10, 23 } }, lay = { 13 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Xô to cho cả phòng trọ" },
	{ so = 23, icon = "🎂", ten = "Bánh sinh nhật 2 tầng", loai = "A", dacTinh = { "vo" }, giaTri = 300000, hiem = "T",
		gio = { { 8, 21 } }, lay = { 12 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Phanh gấp là thành bánh 1 tầng" },
	{ so = 27, icon = "🍜", ten = "Mì tôm trứng lúc 2 giờ sáng", loai = "A", dacTinh = { "nong" }, giaTri = 20000, hiem = "D",
		gio = { { 23, 5 } }, lay = { 7 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Anh ơi cứu em, em đang ôn thi" },
	{ so = 101, icon = "🥗", ten = "Nộm bò khô", loai = "A", dacTinh = { "do" }, giaTri = 35000, hiem = "T",
		gio = { { 13, 21 } }, lay = { 45 }, giao = "nha", tt = "ca", dacSan = "Phố Hồ Hoàn Kiếm", ghiChu = "Nước chấm để riêng, đổ ra là thành nộm khô thật" },
	{ so = 102, icon = "🍢", ten = "Nem chua nướng (10 que)", loai = "A", dacTinh = { "nong" }, giaTri = 50000, hiem = "T",
		gio = { { 15, 23 } }, lay = { 46 }, giao = "nha", tt = "ca", dacSan = "Ấu Triệu", ghiChu = "Xém cạnh, nhiều tương ớt nha" },
	{ so = 103, icon = "🍟", ten = "Nem chua rán + khoai chiên", loai = "A", dacTinh = { "nong" }, giaTri = 60000, hiem = "T",
		gio = { { 15, 23 } }, lay = { 47 }, giao = "nha", tt = "ca", dacSan = "Ngõ Tạm Thương", ghiChu = "Thêm củ đậu chấm muối nha anh" },
	{ so = 104, icon = "🍧", ten = "Chè Hàng Cân theo mùa", loai = "A", dacTinh = { "mua" }, giaTri = 30000, hiem = "T",
		gio = { { 9, 23 } }, lay = { 53 }, giao = "nha", tt = "ca", dacSan = "Hàng Cân", ghiChu = "Nhiều thạch, ít đá nha" },
	{ so = 105, icon = "🍗", ten = "Chân gà, mề gà nướng mật ong", loai = "A", dacTinh = { "nong" }, giaTri = 60000, hiem = "T",
		gio = { { 17, 23 } }, lay = { 48 }, giao = "nha", tt = "ca", dacSan = "Ngõ Gạch", ghiChu = "Nướng xém cạnh giúp em nha" },
	{ so = 106, icon = "🍜", ten = "Bún thang", loai = "A", dacTinh = { "nong", "do" }, giaTri = 50000, hiem = "T",
		gio = { { 5, 10 } }, lay = { 54 }, giao = "nha", tt = "ca", dacSan = "Cầu Gỗ", ghiChu = "Nước dùng trong, đổ là hết thanh tao" },
	{ so = 108, icon = "🥩", ten = "Bò nướng than hoa", loai = "A", dacTinh = { "nong" }, giaTri = 120000, hiem = "T",
		gio = { { 17, 23 } }, lay = { 55 }, giao = "nha", tt = "ca", dacSan = "Mã Mây", ghiChu = "Nhớ mang thêm rau sống với nước chấm" },
	{ so = 117, icon = "🍱", ten = "Hộp cơm mẹ nấu, con quên mang", loai = "A", dacTinh = { "nong" }, giaTri = 0, hiem = "I",
		gio = { { 10, 11.5 } }, lay = "nha", giao = "truong", tt = "tra", dacSan = nil, ghiChu = "Mẹ nhờ mang cơm cho con, đưa bác bảo vệ giúp cô nhé" },
	{ so = 31, icon = "🧻", ten = "Giấy vệ sinh 1 lốc", loai = "B", dacTinh = { "ck" }, giaTri = 90000, hiem = "I",
		gio = { { 0, 24 } }, lay = { 14, 15, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "NHANH LÊN ANH ƠI!!!" },
	{ so = 32, icon = "💧", ten = "Bình nước 20 lít", loai = "B", dacTinh = { "nang" }, giaTri = 60000, hiem = "T",
		gio = { { 6, 21 } }, lay = { 16 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Nhà em ở tầng 5 nha anh" },
	{ so = 35, icon = "🥚", ten = "Khay 30 trứng gà", loai = "B", dacTinh = { "vo" }, giaTri = 90000, hiem = "T",
		gio = { { 6, 21 } }, lay = { 14, 15, 17 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Kẻ thù số 1: ổ gà. Đi êm nha" },
	{ so = 36, icon = "🛒", ten = "Đi chợ hộ mẹ (rau, thịt, cá)", loai = "B", dacTinh = { "do" }, giaTri = 200000, hiem = "T",
		gio = { { 5, 18 } }, lay = { 17 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Mẹ dặn: mớ rau muống phải non" },
	{ so = 37, icon = "🐟", ten = "Cá rô đồng còn sống (túi nước)", loai = "B", dacTinh = { "song", "do" }, giaTri = 120000, hiem = "I",
		gio = { { 5, 18 } }, lay = { 17 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Cá quẫy mạnh lắm, đi êm thôi" },
	{ so = 49, icon = "🪑", ten = "Chồng 10 ghế nhựa đỏ", loai = "B", dacTinh = { "ck" }, giaTri = 400000, hiem = "T",
		gio = { { 6, 21 } }, lay = { 14, 15 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Mai nhà có cỗ, cần gấp 10 ghế" },
	{ so = 110, icon = "🛏️", ten = "Bộ chăn ga gối", loai = "B", dacTinh = { "ck" }, giaTri = 500000, hiem = "T",
		gio = { { 8, 21 } }, lay = { 59 }, giao = "nha", tt = "ca", dacSan = "Hàng Bông", ghiChu = "Che gần nửa người lái, đi cẩn thận" },
	{ so = 111, icon = "🥘", ten = "Ấm, nồi gò thiếc + đồ chơi sắt tây", loai = "B", dacTinh = { "ck" }, giaTri = 250000, hiem = "T",
		gio = { { 8, 21 } }, lay = { 60 }, giao = "nha", tt = "ca", dacSan = "Hàng Thiếc", ghiChu = "Qua ổ gà là kêu leng keng cả phố" },
	{ so = 112, icon = "🍽️", ten = "Mâm đồng", loai = "B", dacTinh = { "nang" }, giaTri = 600000, hiem = "T",
		gio = { { 8, 21 } }, lay = { 61 }, giao = "nha", tt = "ca", dacSan = "Hàng Đồng", ghiChu = "Mâm nặng lắm, cẩn thận nha" },
	{ so = 120, icon = "🛏️", ten = "Đồ dùng cho người nhà trông bệnh", loai = "B", dacTinh = { "ck" }, giaTri = 250000, hiem = "T",
		gio = { { 7, 22 } }, lay = { 75, 76, 77, 78, 79 }, giao = "benhvien", tt = "ca", dacSan = nil, ghiChu = "Giao ở cổng cho người nhà giúp em nhé" },
	{ so = 122, icon = "🧺", ten = "Đơn siêu thị cả tuần (2 túi to)", loai = "B", dacTinh = { "nang", "ck" }, giaTri = 600000, hiem = "T",
		gio = { { 7, 22 } }, lay = { 75, 76, 77, 78, 79 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Đơn cả tuần, 2 túi to nha anh" },
	{ so = 123, icon = "🌙", ten = "Đồ ăn đêm cửa hàng 24h", loai = "B", dacTinh = { "ck" }, giaTri = 120000, hiem = "D",
		gio = { { 23, 5 } }, lay = { 80, 81, 82, 83, 84 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Cả phòng đang ôn thi, cứu tụi em!" },
	{ so = 56, icon = "📱", ten = "Điện thoại màn hình gập", loai = "C", dacTinh = { "vo" }, giaTri = 25000000, hiem = "I",
		gio = { { 8, 22 } }, lay = { 20 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Gập sẵn rồi, rơi là gập đôi lần nữa" },
	{ so = 57, icon = "🎧", ten = "Tai nghe không dây", loai = "C", dacTinh = {}, giaTri = 3000000, hiem = "T",
		gio = { { 8, 22 } }, lay = { 20 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Hộp còn nguyên seal nha anh" },
	{ so = 61, icon = "⌚", ten = "Đồng hồ thông minh", loai = "C", dacTinh = {}, giaTri = 5000000, hiem = "T",
		gio = { { 8, 22 } }, lay = { 20 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Để đếm bước chân" },
	{ so = 63, icon = "👟", ten = "Giày thể thao bản giới hạn", loai = "C", dacTinh = {}, giaTri = 6000000, hiem = "I",
		gio = { { 8, 22 } }, lay = { 21 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Săn 3 tháng mới được, hộp móp là em khóc" },
	{ so = 71, icon = "💻", ten = "Laptop sửa xong trả khách", loai = "C", dacTinh = { "vo" }, giaTri = 15000000, hiem = "T",
		gio = { { 8, 21 } }, lay = { 22 }, giao = "nha", tt = "ca", dacSan = nil, ghiChu = "Đồ án tốt nghiệp ở trong đó anh ơi!!!" },
	{ so = 114, icon = "📿", ten = "Vòng, lắc bạc thủ công", loai = "C", dacTinh = {}, giaTri = 1500000, hiem = "T",
		gio = { { 8, 21 } }, lay = { 63 }, giao = "nha", tt = "tra", dacSan = "Hàng Bạc", ghiChu = "Hàng thủ công, cẩn thận giúp em" },
	{ so = 115, icon = "👘", ten = "Áo dài lụa", loai = "C", dacTinh = { "do" }, giaTri = 1800000, hiem = "T",
		gio = { { 8, 21 } }, lay = { 64 }, giao = "nha", tt = "tra", dacSan = "Hàng Gai", ghiChu = "Gấp cẩn thận, nhăn là em không nhận" },
} :: { Mon }

MonHang.TEN_LOAI = { A = "Đồ ăn", B = "Tạp hóa", C = "Hàng giá trị" } :: { [string]: string }
MonHang.ICON_LOAI = { A = "🍜", B = "📦", C = "📱" } :: { [string]: string }
MonHang.ICON_DAC_TINH = { nong = "🔥", lanh = "🧊", vo = "💥", ['do'] = "💧", song = "🐔", ck = "📦", nang = "⚖️", mui = "👃" } :: { [string]: string }

-- đang trong giờ bán? (gio: giờ game 0–24)
function MonHang.DangBan(m: Mon, gio: number): boolean
	for _, k in m.gio do
		local a, b = k[1], k[2]
		if (a <= b and gio >= a and gio < b) or (a > b and (gio >= a or gio < b)) then
			return true
		end
	end
	return false
end

-- đặc tính thật của món lúc này (món "mua" đổi theo mùa theo NGÀY THẬT giờ Việt Nam: tháng 5–8 là hè)
function MonHang.DacTinh(m: Mon, thangVN: number): { string }
	if m.dacTinh[1] == "mua" then
		return if thangVN >= 5 and thangVN <= 8 then { "lanh", "do" } else { "nong", "do" }
	end
	return m.dacTinh
end

return MonHang
