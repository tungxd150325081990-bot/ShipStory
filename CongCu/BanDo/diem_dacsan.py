# Bước 1.6b (#58) — chọn nhà cho ~20 điểm lấy hàng đặc sản phố, xuất thêm vào Shared/DiemKhu1.
import sys, math, re
sys.path.insert(0, '/home/claude/map')
from nha_doc import doc
nha, ten = doc()
S = 1 / 0.28
LAT0, LON0 = 21.0315, 105.8520
KX = math.cos(math.radians(LAT0)) * 111320; KY = 110574
def tu_latlon(lat, lon): return ((lon - LON0) * KX * S, -(lat - LAT0) * KY * S)

src = open('/mnt/user-data/outputs/DiemKhu1.luau', encoding='utf-8').read()
da_dung = set(int(m) for m in re.findall(r'"(?:vao|via|khoa)", (-?\d+),', src))
bo = set(int(m) for m in re.findall(r'(\d{6,})', open('/mnt/user-data/outputs/SuaNhaKhu1.luau', encoding='utf-8').read().split('SuaNha.doi')[0]))

def mat_tien(h):
    g = h['goc']; s, c = math.sin(g), math.cos(g)
    if h['mat'] == 3: u, w, d = (s, c), h['rong'], h['sau'] / 2
    elif h['mat'] == 4: u, w, d = (-s, -c), h['rong'], h['sau'] / 2
    elif h['mat'] == 1: u, w, d = (c, -s), h['sau'], h['rong'] / 2
    else: u, w, d = (-c, s), h['sau'], h['rong'] / 2
    return (h['x'] + u[0] * d, h['z'] + u[1] * d), u, w

# (phố, loại điểm, nhóm, tên, số nhà tránh (quán nổi tiếng thật), gợi ý vị trí (x, z) hoặc None)
TO_TICH = tu_latlon(21.0326122, 105.8501435)
HO_HK = (423.0, -170.0)  # giữa phố Hồ Hoàn Kiếm (phố ngắn, nhà hai bên mang số của phố khác)
DS = [
    (None, 'via', 'Quán lấy hàng – đồ ăn', 'Nộm bò khô phố Hồ Hoàn Kiếm', {'23'}, HO_HK),
    ('Ấu Triệu', 'via', 'Quán lấy hàng – đồ ăn', 'Nem nướng Ấu Triệu (nem chua nướng, nem rán)', {'10'}, None),
    ('Ngõ Tạm Thương', 'via', 'Quán lấy hàng – đồ ăn', 'Nem chua rán Tạm Thương', {'36'}, None),
    ('Ngõ Gạch', 'via', 'Quán lấy hàng – đồ ăn', 'Chân gà nướng Ngõ Gạch', set(), None),
    (None, 'via', 'Quán lấy hàng – đồ ăn', 'Hoa quả dầm Tô Tịch', set(), TO_TICH),
    ('Cầu Gỗ', 'via', 'Quán lấy hàng – đồ ăn', 'Hàng bánh khúc Cầu Gỗ', set(), None),
    ('Lý Quốc Sư', 'vao', 'Quán lấy hàng – đồ ăn', 'Bánh gối Lý Quốc Sư', {'52'}, None),
    ('Lê Thái Tổ', 'vao', 'Quán lấy hàng – đồ ăn', 'Kem que Cốm Xanh (quầy bờ hồ, kem chanh bạc hà)', {'1'}, None),
    ('Hàng Cân', 'vao', 'Quán lấy hàng – đồ ăn', 'Chè Hàng Cân', {'4'}, None),
    ('Cầu Gỗ', 'vao', 'Quán lấy hàng – đồ ăn', 'Bún thang Cầu Gỗ', set(), None),
    ('Mã Mây', 'vao', 'Quán lấy hàng – đồ ăn', 'Bò nướng Mã Mây', set(), None),
    ('Hàng Quạt', 'vao', 'Quán lấy hàng – đồ ăn', 'Quán bún chả Hàng Quạt', set(), None),
    ('Hàng Khay', 'vao', 'Quán lấy hàng – đồ ăn', 'Bún đậu – há cảo Hàng Khay', set(), None),
    ('Hàng Hòm', 'vao', 'Quán lấy hàng – đồ ăn', 'Phở gà trộn Hàng Hòm', set(), None),
    ('Hàng Bông', 'vao', 'Quán lấy hàng – tạp hóa', 'Chăn ga gối Hàng Bông', set(), None),
    ('Hàng Thiếc', 'vao', 'Quán lấy hàng – tạp hóa', 'Đồ gò thiếc Hàng Thiếc', set(), None),
    ('Hàng Đồng', 'vao', 'Quán lấy hàng – tạp hóa', 'Đồ đồng gia dụng Hàng Đồng', set(), None),
    ('Hàng Mã', 'vao', 'Quán lấy hàng – tạp hóa', 'Đèn lồng – đồ chơi Hàng Mã', set(), None),
    ('Hàng Bạc', 'vao', 'Quán lấy hàng – hàng giá trị', 'Đồ bạc thủ công Hàng Bạc', {'23'}, None),
    ('Hàng Gai', 'vao', 'Quán lấy hàng – hàng giá trị', 'Lụa – áo dài Hàng Gai', set(), None),
]
diem_cu = [tuple(map(float, m)) for m in re.findall(r'"(?:vao|via|khoa|baidat)", -?\d+, ([-\d.]+), ([-\d.]+),', src)]
chon, out = [], []
for pho, loai, nhom, tenD, tranh, goi_y in DS:
    ung = []
    for h in nha:
        if h['ma'] in da_dung or h['ma'] in bo or h['loai'] != 1 or not h['so'] or h['mat'] == 0: continue
        if h['so'] in tranh: continue
        tp = ten[h['pho'] - 1] if h['pho'] else ''
        if goi_y is None and tp != pho: continue
        (fx, fz), u, w = mat_tien(h)
        if goi_y is not None and math.dist((fx, fz), goi_y) > 120: continue
        if goi_y is HO_HK:
            # phải quay mặt ra đúng phố Hồ Hoàn Kiếm (phố chạy Bắc–Nam ở x ≈ 412–432, z ≈ -282 … -58)
            if abs(u[0]) < 0.7 or not (-282 <= fz <= -58): continue
            xt = 431.6 + (412.3 - 431.6) * (fz + 282.4) / (282.4 - 57.8)
            if abs(fx - xt) > 22 or u[0] * (xt - fx) <= 0: continue
        if not (9 <= w <= (70 if goi_y is HO_HK else 40)): continue
        if loai == 'via' and pho in ('Ngõ Gạch', 'Ngõ Tạm Thương') and w < 16: continue  # ngõ không có vỉa hè: cần mặt tiền rộng cho bàn ghế
        # cách các điểm cũ / mới ít nhất 30 studs để biển không chồng nhau
        if any(math.dist((fx, fz), p) < 30 for p in diem_cu + [(c[5], c[6]) for c in chon]): continue
        ung.append((h, fx, fz, u, w, tp))
    if not ung: print('KHONG CO', tenD); continue
    if goi_y is not None:
        ung.sort(key=lambda t: math.dist((t[1], t[2]), goi_y))
    else:
        # lấy nhà giữa phố (gần tâm các nhà cùng phố), ưu tiên mặt tiền 12–25
        cx = sum(t[1] for t in ung) / len(ung); cz = sum(t[2] for t in ung) / len(ung)
        ung.sort(key=lambda t: math.dist((t[1], t[2]), (cx, cz)) + (0 if 12 <= t[4] <= 25 else 60))
    h, fx, fz, u, w, tp = ung[0]
    if goi_y is HO_HK: so_dia = 'Vỉa hè phố Hồ Hoàn Kiếm'
    elif goi_y is TO_TICH: so_dia = 'Số %s Tô Tịch' % h['so']
    else: so_dia = 'Số %s %s' % (h['so'], pho)
    rec = [0, nhom, tenD, loai, h['ma'], fx, fz, u[0], u[1], w, 0.0, so_dia]
    chon.append(rec)
    print('%-48s %-6s %s  (%s, ma %d, rong %.1f)' % (tenD, loai, so_dia, tp, h['ma'], w))
# ghi vào DiemKhu1
n0 = len(re.findall(r'^\t\{\d+, "', src, re.M))
dong = []
for k, r in enumerate(chon, n0 + 1):
    dong.append('\t{%d, "%s", "%s", "%s", %d, %.1f, %.1f, %.3f, %.3f, %.1f, 0.0, "%s"},' % (k, r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9], r[11]))
src = src.replace('"Hàng kem Tràng Tiền"', '"Kem que Cốm Xanh (Tràng Tiền)"')
src = src.replace('(bước 1.6, bản nháp chờ duyệt)', '(bước 1.6 + 1.6b đặc sản phố #58)')
i = src.rindex('}\nreturn Diem')
src = src[:i] + '\t-- Bước 1.6b (#58): điểm lấy hàng đặc sản phố ("TÍNH NĂNG ĐẶC SẢN PHỐ.md")\n' + '\n'.join(dong) + '\n' + src[i:]
open('/mnt/user-data/outputs/DiemKhu1.luau', 'w', encoding='utf-8').write(src)
print('tong diem', n0 + len(chon))
