# Bước 1.6c (#59) — trường học, bệnh viện (giao ở cổng), siêu thị mini, cửa hàng tiện lợi 24h. Tên tự đặt chung chung.
# Vị trí lấy theo chỗ thật trong OpenStreetMap (toạ độ studs), chọn khối nhà gần nhất làm mặt tiền.
import sys, math, re, io, contextlib
sys.path.insert(0, '/home/claude/map')
from nha_doc import doc
nha, ten = doc()
G = {}
with contextlib.redirect_stdout(io.StringIO()):
    exec(open('/home/claude/map/graph.py', encoding='utf-8').read(), G)
S = G['S']
# các điểm mẫu trên mặt đường (để tìm hướng ra phố gần nhất)
DUONG = []
for d in G['DOAN']:
    P = [(p[0] * S, -p[1] * S) for p in d['P']]
    for a, b in zip(P, P[1:]):
        n = max(1, int(math.dist(a, b) // 6))
        for k in range(n + 1):
            DUONG.append((a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n, d['ten']))

src = open('/mnt/user-data/outputs/DiemKhu1.luau', encoding='utf-8').read()
da_dung = set(int(m) for m in re.findall(r'"(?:vao|via|khoa|cong)", (-?\d+),', src))
diem_cu = [tuple(map(float, m)) for m in re.findall(r'"(?:vao|via|khoa|baidat|cong)", -?\d+, ([-\d.]+), ([-\d.]+),', src)]

# nhà đã thử trong Studio: trước mặt không có vỉa hè (vòng đứng rơi xuống lòng đường) nên bỏ qua
BO_QUA = {701882966, 1046122113, 1131208093}
def cac_mat(h):
    g = h['goc']; s, c = math.sin(g), math.cos(g)
    return [((s, c), h['rong'], h['sau'] / 2, 3), ((-s, -c), h['rong'], h['sau'] / 2, 4),
            ((c, -s), h['sau'], h['rong'] / 2, 1), ((-c, s), h['sau'], h['rong'] / 2, 2)]
def duong_gan(x, z, pho=None):
    # có tên phố (địa chỉ thật) thì quay mặt tiền / cổng ra đúng phố đó
    ds = [p for p in DUONG if pho and p[2] and ten[p[2] - 1] == pho] or DUONG
    return min(ds, key=lambda p: (p[0] - x) ** 2 + (p[1] - z) ** 2)

# (nhóm, tên, loại, x, z thật, bán kính tìm, ưu tiên nhà lớn, phố ghi địa chỉ)
DS = [
    ('Nơi giao – trường học', 'Trường Mầm non Chồi Xanh', 'cong', 34, -1943, 90, True, 'Hàng Buồm'),
    ('Nơi giao – trường học', 'Trường Tiểu học Phố Cổ', 'cong', -1146, -1723, 90, True, 'Lãn Ông'),
    ('Nơi giao – trường học', 'Trường Tiểu học Sông Hồng', 'cong', 1193, -775, 90, True, 'Hàng Tre'),
    ('Nơi giao – trường học', 'Trường Tiểu học Cửa Tây', 'cong', -2525, 265, 90, True, 'Ngõ Trạm'),
    ('Nơi giao – trường học', 'Trường Tiểu học Bờ Hồ', 'cong', 1264, 445, 90, True, 'Lý Thái Tổ'),
    ('Nơi giao – trường học', 'Trường THCS Chợ Phố', 'cong', -1679, -2492, 110, True, None),
    ('Nơi giao – trường học', 'Trường THCS Ánh Dương', 'cong', -1165, -617, 90, True, 'Hàng Quạt'),
    ('Nơi giao – trường học', 'Trường THCS Hồ Gươm', 'cong', -904, 1044, 120, True, 'Nhà Thờ'),  # khối trường thật nằm sâu trong ngõ, cổng ra phố Nhà Thờ
    ('Nơi giao – bệnh viện', 'Bệnh viện Trung tâm (giao ở cổng / căng tin)', 'cong', -1850, 1058, 160, True, 'Phủ Doãn'),
    ('Nơi giao – bệnh viện', 'Bệnh viện Nụ Cười (răng hàm mặt, giao ở cổng)', 'cong', -2055, 1475, 120, True, 'Tràng Thi'),
    ('Quán lấy hàng – tạp hóa', 'Siêu thị Phố – Hàng Bông', 'vao', -1379, 313, 60, False, 'Hàng Bông'),
    ('Quán lấy hàng – tạp hóa', 'Siêu thị Phố – Hàng Trống', 'vao', -752, 488, 60, False, 'Hàng Trống'),  # đầu phía bắc Hàng Trống (đầu phía nam đã có trà đá + trạm sạc)
    ('Quán lấy hàng – tạp hóa', 'Siêu thị Phố – Cầu Gỗ', 'vao', 147, -264, 60, False, 'Cầu Gỗ'),
    ('Quán lấy hàng – tạp hóa', 'Siêu thị Phố – Hàng Khoai', 'vao', -209, -2901, 80, False, None),
    ('Quán lấy hàng – tạp hóa', 'Siêu thị Phố – Hàng Bạc', 'vao', -289, -968, 60, False, 'Hàng Bạc'),
    ('Quán lấy hàng – tạp hóa', 'Tiện lợi 24h Phố Cổ – Hàng Điếu', 'cong', -1906, -197, 60, False, 'Hàng Điếu'),
    ('Quán lấy hàng – tạp hóa', 'Tiện lợi 24h Phố Cổ – Lò Sũ', 'cong', 846, 27, 60, False, 'Lò Sũ'),
    ('Quán lấy hàng – tạp hóa', 'Tiện lợi 24h Phố Cổ – Hàng Lược', 'cong', -1448, -2392, 60, False, 'Hàng Lược'),
    ('Quán lấy hàng – tạp hóa', 'Tiện lợi 24h Phố Cổ – Hàng Chiếu', 'cong', 35, -2298, 60, False, 'Hàng Chiếu'),
    ('Quán lấy hàng – tạp hóa', 'Tiện lợi 24h Phố Cổ – Tràng Thi', 'cong', -768, 1330, 60, False, None),
]
chon = []
def tim(x0, z0, R, lon, sat, cach, pho):
    ung = []
    for h in nha:
        if h['ma'] in da_dung or h['ma'] in BO_QUA or h['loai'] == 4: continue
        if math.dist((h['x'], h['z']), (x0, z0)) > R: continue
        dx, dz, tp = duong_gan(h['x'], h['z'], pho)
        # mặt quay về phía đường gần nhất
        u, w, d, mat = max(cac_mat(h), key=lambda m: m[0][0] * (dx - h['x']) + m[0][1] * (dz - h['z']))
        fx, fz = h['x'] + u[0] * d, h['z'] + u[1] * d
        if math.dist((fx, fz), (dx, dz)) > sat: continue           # mặt tiền phải sát đường
        if w < 9: continue
        if any(math.dist((fx, fz), p) < cach for p in diem_cu + [(c[5], c[6]) for c in chon]): continue
        dien_tich = h['rong'] * h['sau']
        diem = (-dien_tich if lon else math.dist((h['x'], h['z']), (x0, z0)))
        ung.append((diem, h, fx, fz, u, w, tp))
    return ung
for nhom, tenD, loai, x0, z0, R, lon, pho in DS:
    # thử chặt trước (mặt tiền sát đường ≤ 30, cách điểm khác ≥ 30), không có thì nới dần
    # cửa hàng nhỏ: mặt tiền phải sát lòng đường (≤ 20) để vòng đứng nằm trên vỉa hè, không rơi xuống đường
    ung = (tim(x0, z0, R * 1.6, lon, 20, 25, pho) if not lon else None) or tim(x0, z0, R, lon, 30, 30, pho) or tim(x0, z0, R * 1.6, lon, 45, 22, pho) or tim(x0, z0, R * 2.2, False, 60, 18, pho) or tim(x0, z0, R * 2.2, False, 90, 18, None)
    if not ung: print('KHONG CO', tenD); continue
    ung.sort(key=lambda t: t[0])
    _, h, fx, fz, u, w, tp = ung[0]
    tp_ten = ten[tp - 1] if tp else ''
    p = pho or tp_ten
    so = h['so'] if (h['so'] and h['pho'] and ten[h['pho'] - 1] == p) else ''
    dc = ('Số %s %s' % (so, p)) if so else ((p if p.startswith('Ngõ') else 'Phố %s' % p) if p else 'Khu 1')
    chon.append([0, nhom, tenD, loai, h['ma'], fx, fz, u[0], u[1], min(w, 60.0), 0.0, dc])
    print('%-46s %-5s %-22s ma %d w %.1f lech %.0f' % (tenD[:46], loai, dc, h['ma'], w, math.dist((h['x'], h['z']), (x0, z0))))
n0 = len(re.findall(r'^\t\{\d+, "', src, re.M))
dong = ['\t{%d, "%s", "%s", "%s", %d, %.1f, %.1f, %.3f, %.3f, %.1f, 0.0, "%s"},' % (k, r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9], r[11]) for k, r in enumerate(chon, n0 + 1)]
src = src.replace('"khoa" mặt bằng khóa', '"khoa" mặt bằng khóa · "cong" chỉ giao / mua ở cổng, quầy trước cửa (không vào trong, #59)')
src = src.replace('(bước 1.6 + 1.6b đặc sản phố #58)', '(bước 1.6 + 1.6b đặc sản phố #58 + 1.6c trường, bệnh viện, siêu thị #59)')
i = src.rindex('}\nreturn Diem')
src = src[:i] + '\t-- Bước 1.6c (#59): trường học, bệnh viện (giao ở cổng), siêu thị mini, cửa hàng tiện lợi 24h — tên tự đặt chung chung\n' + '\n'.join(dong) + '\n' + src[i:]
open('/mnt/user-data/outputs/DiemKhu1.luau', 'w', encoding='utf-8').write(src)
print('tong diem', n0 + len(chon))
