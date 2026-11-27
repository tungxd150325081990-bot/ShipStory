# -*- coding: utf-8 -*-
"""Danh sách câu thu giọng chỉ đường ShipStory (bước 3.5, #87, #88).
NGUỒN DUY NHẤT: kịch bản đọc, công cụ cắt giọng và module Shared/GiongDocDoan đều sinh từ file này.
Đổi thứ tự / thêm câu ở đây rồi chạy lại tao_kich_ban.py (và thu lại phần thay đổi)."""

# Đo thử 27/11 bằng máy nghe tiếng Việt: "Còn … mét nữa", "rẽ nhẹ", "đến nơi" rõ hơn "Sau … mét", "chếch", "tới nơi".
# Bản 2 (#90): câu chỉ đường ghép tối đa ở CHỖ NGẮT DẤU PHẨY cho mượt — mỗi "hướng + tên phố" là 1 câu liền
# ("Rẽ trái vào Hàng Bạc."), không ghép giữa chừng câu nữa.
#
# File "cau" – các mẩu câu. Mỗi mục: (mã, chữ hiển thị, (câu mồi cho giọng máy, đoạn cần lấy trong câu mồi)).
# Mẩu ngắn được máy đọc TRONG CẢ CÂU MỒI rồi cắt đúng các chữ cần lấy (theo vị trí từng âm giọng máy trả về).
KHOANG_CACH = [("sau_50", "Còn năm mươi mét nữa"), ("sau_100", "Còn một trăm mét nữa"), ("sau_200", "Còn hai trăm mét nữa")]
# Các hướng có file riêng "hướng + tên phố" (đi thẳng sang phố khác thì không đọc, #90)
HUONG = [("re_trai", "rẽ trái"), ("re_phai", "rẽ phải"), ("cheo_trai", "rẽ nhẹ sang trái"), ("cheo_phai", "rẽ nhẹ sang phải")]
BEN = [("quan_trai", "quán ở bên trái"), ("quan_phai", "quán ở bên phải"),
       ("nha_trai", "nơi giao ở bên trái"), ("nha_phai", "nơi giao ở bên phải")]


def _hoa(c: str) -> str:
    return c[:1].upper() + c[1:]


CAU = [("bat_dau", "Bắt đầu chỉ đường.", ("Bắt đầu chỉ đường.", "Bắt đầu chỉ đường."))]
for _ma, _kc in KHOANG_CACH:  # "Còn hai trăm mét nữa," (đứng trước "Rẽ trái vào Hàng Bạc.")
    CAU.append((_ma, _kc + ",", (_kc + ", rẽ trái vào Hàng Bạc.", _kc + ",")))
for _ma, _hd in HUONG + [("quay_dau", "quay đầu xe")]:  # hướng không kèm tên phố (đường không tên)
    CAU.append((_ma, _hoa(_hd) + ".", (_hoa(_hd) + ".", _hoa(_hd) + ".")))
CAU.append(("sau_do", "Sau đó,", ("Sau đó, rẽ phải vào Hàng Đào.", "Sau đó,")))  # 2 chỗ rẽ sát nhau
for _ma_kc, _kc in KHOANG_CACH[:2]:  # gần tới nơi: "Còn một trăm mét nữa, quán ở bên phải."
    for _ma_b, _b in BEN:
        CAU.append((_ma_kc + "." + _ma_b, _kc + ", " + _b + ".", (_kc + ", " + _b + ".", _kc + ", " + _b + ".")))
CAU += [
    ("quay_dau_ngay", "Hãy quay đầu xe.", ("Hãy quay đầu xe.", "Hãy quay đầu xe.")),
    ("tim_lai", "Đang tìm đường khác.", ("Đang tìm đường khác.", "Đang tìm đường khác.")),
    ("toi_quan", "Đã đến quán, dừng xe lấy hàng nhé.", ("Đã đến quán, dừng xe lấy hàng nhé.", "Đã đến quán, dừng xe lấy hàng nhé.")),
    ("toi_nha", "Đã đến nơi giao, dừng xe giao hàng nhé.", ("Đã đến nơi giao, dừng xe giao hàng nhé.", "Đã đến nơi giao, dừng xe giao hàng nhé.")),
    ("toi_noi", "Bạn đã đến nơi.", ("Bạn đã đến nơi.", "Bạn đã đến nơi.")),
]

# File "re_trai", "re_phai", "cheo_trai", "cheo_phai": mỗi file 133 câu "<Hướng> <câu đọc tên phố>." đọc liền 1 câu
MAU_RE = "{} {}."

# Tên đường trong bản đồ (Shared/BanDoKhu1.ten) không đọc: không tên / lối đi nội bộ → chỉ đọc "rẽ trái"
KHONG_DOC = {"", "Lối đi nội bộ Chợ Hàng Da"}

# Tên đường trong bản đồ → câu đọc khác tên gốc (gộp hoặc đọc cho tự nhiên)
DOC_KHAC = {
    "Hướng đi Trần Quang Khải": "vào Trần Quang Khải",
    "Hướng đi cầu Chương Dương": "theo hướng cầu Chương Dương",
    "Vòng xoay Cầu Chương Dương": "vào vòng xoay cầu Chương Dương",
    "Vòng xoay Đường Thành - Hàng Da": "vào vòng xoay Đường Thành",
    "Hàng Muối (Mặt Sau)": "vào Hàng Muối",
    "Ngõ 22 Phố Hàng Vôi": "vào ngõ hai mươi hai Hàng Vôi",
    "Ngõ 14 Lê Phụng Hiểu": "vào ngõ mười bốn Lê Phụng Hiểu",
    "Ngõ Hàng Khoai 1": "vào ngõ Hàng Khoai một",
    "Ngõ Hàng Khoai 2": "vào ngõ Hàng Khoai hai",
    "Nhà Hoả": "vào Nhà Hỏa",
    "Hồ Hoàn Kiếm": "vào phố Hồ Hoàn Kiếm",
}

# 136 tên đường Khu 1 (đúng thứ tự Shared/BanDoKhu1.ten, 27/11/2026)
TEN_BAN_DO = """Mã Mây|Hàng Cót|Tràng Tiền|Hàng Mắm|Lãn Ông|Hàng Thiếc|Nhà Hoả|Hàng Ngang|Hàng Đường|Vòng xoay Cầu Chương Dương|Hướng đi Trần Quang Khải|Hướng đi cầu Chương Dương|Trần Quang Khải|Hà Trung|Trần Nguyên Hãn|Tông Đản|Lý Đạo Thành|Nhà Chung|Chân Cầm|Đường Thành|Nguyễn Quang Bích|Lương Văn Can|Lý Thái Tổ|Lò Sũ|Tràng Thi|Nguyễn Thiện Thuật|Đào Duy Từ|Bát Sứ|Hàng Phèn|Hàng Khay|Hàng Trống|Lý Quốc Sư|Hàng Mành|Hàng Gai|Hàng Dầu|Nguyễn Hữu Huân|Hàng Buồm|Đồng Xuân|Hàng Than|Hàng Cân|Chả Cá|Hàng Lược|Hàng Mã|Hàng Điếu|Hàng Gà|Ngõ Gạch|Hàng Bồ|Hàng Quạt|Thuốc Bắc|Hàng Vải|Cao Thắng|Lê Thạch|Đinh Lễ|Lê Lai|Lê Phụng Hiểu|Nguyễn Văn Tố|Hàng Hòm|Ngõ Yên Thái|Hàng Da|Ngõ Trạm|Hàng Giầy|Gia Ngư|Hàng Nón|Nguyễn Xí|Ngõ Cầu Gỗ|Ngõ Hội Vũ|Nguyễn Thiếp|Hàng Khoai|Ô Quan Chưởng|Hàng Chiếu|Chợ Gạo|Đông Thái|Cổ Tân|Ngõ Đào Duy Từ|Ngõ Huyện|Ấu Triệu|Ngõ Thọ Xương|Hàng Muối|Hàng Đậu|Lê Thái Tổ||Phùng Hưng|Cầu Đông|Hàng Vôi|Hàng Tre|Hàng Chĩnh|Nguyễn Siêu|Thanh Hà|Trần Nhật Duật|Lương Ngọc Quyến|Ngô Quyền|Hàng Bông|Hàng Bút|Gầm Cầu|Hàng Cá|Lò Rèn|Hàng Đào|Đinh Liệt|Ngõ Trung Yên|Hàng Bè|Hàng Đồng|Hàng Rươi|Hàng Chai|Báo Khánh|Tô Tịch|Nhà Thờ|Cửa Đông|Ngõ Nguyễn Hữu Huân|Đinh Tiên Hoàng|Tạ Hiện|Quán Sứ|Ngõ Phất Lộc|Ngõ Hài Tượng|Cổng Đục|Ngõ Phủ Doãn|Ngõ 22 Phố Hàng Vôi|Ngõ Đồng Xuân|Ngõ Hàng Khoai 1|Ngõ Hàng Khoai 2|Ngõ Hàng Đậu|Ngõ Tạm Thương|Hàng Muối (Mặt Sau)|Thợ Nhuộm|Bát Đàn|Phủ Doãn|Hàng Giấy|Ngõ Hàng Hành|Hàng Bạc|Quang Trung|Hồ Hoàn Kiếm|Lối đi nội bộ Chợ Hàng Da|Hồng Phúc|Ngõ 14 Lê Phụng Hiểu|Hàng Thùng|Cầu Gỗ|Vòng xoay Đường Thành - Hàng Da|Phạm Ngũ Lão""".split("|")


def cau_doc_pho(ten: str):
    """Câu đọc cho 1 tên đường bản đồ (None = không đọc). Ngõ viết thường chữ 'ngõ' cho tự nhiên."""
    if ten in KHONG_DOC:
        return None
    if ten in DOC_KHAC:
        return DOC_KHAC[ten]
    if ten.startswith("Ngõ "):
        return "vào ngõ " + ten[4:]
    return "vào " + ten


def danh_sach_pho():
    """[(câu đọc, [tên bản đồ…])] theo thứ tự xuất hiện, không lặp câu."""
    ds, vi_tri = [], {}
    for ten in TEN_BAN_DO:
        c = cau_doc_pho(ten)
        if c is None:
            continue
        if c in vi_tri:
            ds[vi_tri[c]][1].append(ten)
        else:
            vi_tri[c] = len(ds)
            ds.append((c, [ten]))
    return ds
