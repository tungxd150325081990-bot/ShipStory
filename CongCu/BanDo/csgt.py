# Bước 1.7 — dữ liệu CSGT Khu 1: tuyến tuần tra, điểm được lập chốt tạm (+ chỗ bắn tốc độ), vùng an toàn.
# Đọc mạng lưới đường (cùng thứ tự đoạn với Shared/BanDoKhu1), xuất Shared/CSGTKhu1.luau + sơ đồ PNG để duyệt.
import io, contextlib, math, heapq, collections, json, re
G = {}
with contextlib.redirect_stdout(io.StringIO()):
    exec(open('/home/claude/map/graph.py', encoding='utf-8').read(), G)
DOAN, NUT, S = G['DOAN'], G['NUT'], G['S']
TEN = G['names']
def RX(p): return (p[0] * S, -p[1] * S)
nut = [RX(p) for p in NUT]
dd = []
for i, d in enumerate(DOAN):
    P = [RX(p) for p in d['P']]
    L = sum(math.dist(P[k], P[k + 1]) for k in range(len(P) - 1))
    dd.append(dict(i=i, a=d['a'] - 1, b=d['b'] - 1, loai=d['loai'], mc=d['mc'], rong=d['rong'] * S, vh=d['vh'] * S, P=P, L=L, ten=d['ten']))

# ---------- 1) tuyến tuần tra: phố (loại 1–3), không đi ngõ ----------
TRONG_SO = {1: 3, 2: 2, 3: 1}
ke = collections.defaultdict(list)
for d in dd:
    if d['loai'] in TRONG_SO:
        ke[d['a']].append(d['i']); ke[d['b']].append(d['i'])
# giữ thành phần liên thông lớn nhất (đội tuần tra không bị kẹt)
seen = set(); comps = []
for n0 in ke:
    if n0 in seen: continue
    st = [n0]; comp = set([n0]); seen.add(n0)
    while st:
        n = st.pop()
        for i in ke[n]:
            d = dd[i]
            for m in (d['a'], d['b']):
                if m not in seen: seen.add(m); comp.add(m); st.append(m)
    comps.append(comp)
lon = max(comps, key=len)
tuyen = {d['i']: TRONG_SO[d['loai']] for d in dd if d['loai'] in TRONG_SO and d['a'] in lon}

# ---------- 2) đường vòng: mọi đường đi được (kể cả ngõ, trừ ngõ cụt) ----------
ke_all = collections.defaultdict(list)
for d in dd:
    if d['loai'] == 5: continue
    ke_all[d['a']].append((d['b'], d['L'], d['i'])); ke_all[d['b']].append((d['a'], d['L'], d['i']))
def duong_ngan(s, t, cam):
    dist = {s: 0.0}; pq = [(0.0, s)]
    while pq:
        c, n = heapq.heappop(pq)
        if n == t: return c
        if c > dist.get(n, 1e18): continue
        for m, l, i in ke_all[n]:
            if i == cam: continue
            nc = c + l
            if nc < dist.get(m, 1e18): dist[m] = nc; heapq.heappush(pq, (nc, m))
    return None

# ---------- 3) vùng an toàn (bán kính 30 m ≈ 107 studs) ----------
diem = {}
for line in open('/mnt/user-data/outputs/DiemKhu1.luau', encoding='utf-8'):
    m = re.match(r'\s*\{(\d+), "[^"]*", "([^"]*)", "[a-z]+", -?\d+, (-?[\d.]+), (-?[\d.]+)', line)
    if m: diem[int(m.group(1))] = (m.group(2), float(m.group(3)), float(m.group(4)))
R_AT = 107.0
vung = [("Điểm hồi sinh", 686.7, 753.5)]
for so in (35, 27, 29, 28):
    ten, x, z = diem[so]
    vung.append((ten.split(' (')[0], x, z))
def trong_vung(p, them=0.0):
    return any(math.dist(p, (x, z)) < R_AT + them for _, x, z in vung)

# ---------- 4) điểm được lập chốt tạm ----------
def diem_tren(P, t):
    acc = 0.0
    for k in range(len(P) - 1):
        l = math.dist(P[k], P[k + 1])
        if acc + l >= t:
            f = (t - acc) / l if l else 0
            return (P[k][0] + (P[k + 1][0] - P[k][0]) * f, P[k][1] + (P[k + 1][1] - P[k][1]) * f), ((P[k + 1][0] - P[k][0]) / l, (P[k + 1][1] - P[k][1]) / l)
        acc += l
    return P[-1], None
def thang(P, t0, t1):
    # đoạn [t0, t1] gần như thẳng (lệch hướng < 12°)
    _, u0 = diem_tren(P, t0); _, u1 = diem_tren(P, t1)
    if u0 is None or u1 is None: return False
    return u0[0] * u1[0] + u0[1] * u1[1] > math.cos(math.radians(12))
# raster vỉa hè / bó vỉa thật đã dựng (để chắc lề phải có vỉa hè: chỗ đứng biển + súng bắn tốc độ)
_X = {}
with contextlib.redirect_stdout(io.StringIO()):
    _src = open('/home/claude/map/xuat_duong.py', encoding='utf-8').read()
    exec(compile(_src[:_src.index("NEN=0; done2")], 'xd', 'exec'), _X)
_VIA, _NHA, _GX0, _GZ0 = _X['via'], _X['nha_px'], _X['GX0'], _X['GZ0']
def co_via_he(p, nr, d0, d1):
    # có ô vỉa hè (không bị nhà đè) trong khoảng d0..d1 stud tính từ p theo hướng nr
    t = d0
    while t <= d1:
        q = (p[0] + nr[0] * t, p[1] + nr[1] * t)
        i, j = int(q[0] - _GX0), int(q[1] - _GZ0)
        if 0 <= i < _VIA.shape[0] and 0 <= j < _VIA.shape[1] and _VIA[i, j] and not _NHA[i, j]:
            return True
        t += 0.5
    return False
CACH_NUT = 120.0   # chốt cách ngã tư ≈ 34 m
BAN = 180.0        # súng bắn tốc độ đứng trước chốt ≈ 50 m
ung = []
for d in dd:
    if d['i'] not in tuyen or d['loai'] > 2 or d['vh'] <= 0 or d['L'] < CACH_NUT + BAN + 40: continue
    vong = duong_ngan(d['a'], d['b'], d['i'])
    if vong is None or vong > max(3.0 * d['L'], d['L'] + 700): continue
    P = d['P']
    # xe tới chốt theo chiều được phép đi; đường 2 chiều thì thử cả 2 đầu
    huong = [1, -1] if d['mc'] == 0 else [d['mc']]
    for h in huong:
        Q = P if h == 1 else P[::-1]
        tc = d['L'] - CACH_NUT            # chốt nằm trước nút cuối 120 studs
        tb = tc - BAN
        if not thang(Q, tb, tc): continue
        pc, u = diem_tren(Q, tc); pb, _ = diem_tren(Q, tb)
        # chốt đứng sát lề phải theo chiều xe tới (lề đường rộng)
        nr = (-u[1], u[0])  # pháp tuyến bên phải trong hệ X Đông, Z Nam
        lech = d['rong'] / 2 - 4
        pc2 = (pc[0] + nr[0] * lech, pc[1] + nr[1] * lech)
        pb2 = (pb[0] + nr[0] * (d['rong'] / 2 + d['vh'] / 2), pb[1] + nr[1] * (d['rong'] / 2 + d['vh'] / 2))
        if trong_vung(pc, 60) or trong_vung(pb, 60): continue
        # lề phải phải có vỉa hè thật ở cả chỗ chốt và chỗ bắn tốc độ (đường đôi có dải giữa thì bỏ chiều đó)
        if not co_via_he(pc2, nr, 1, 14) or not co_via_he(pb, nr, d['rong'] / 2 - 2, d['rong'] / 2 + 14): continue
        ung.append(dict(doan=d['i'], loai=d['loai'], x=pc2[0], z=pc2[1], hx=u[0], hz=u[1], bx=pb2[0], bz=pb2[1],
                        ten=TEN[d['ten'] - 1] if TEN and d['ten'] else '', tile=vong / d['L'], vong=vong - d['L']))
# chọn rải đều: ưu tiên đường lớn, đường vòng ngắn; 2 chốt cách nhau ≥ 450 studs (≈ 125 m)
ung.sort(key=lambda c: (c['loai'], c['vong']))
chot = []
for c in ung:
    if all(math.dist((c['x'], c['z']), (k['x'], k['z'])) >= 450 for k in chot):
        chot.append(c)
# anh chốt 22/11: chỉ giữ khoảng 15 chốt trên phố → chọn rải đều nhất (lần lượt lấy chốt xa các chốt đã chọn nhất)
SO_CHOT_PHO = 15
if len(chot) > SO_CHOT_PHO:
    con = chot[:]; chon = [con.pop(0)]
    while len(chon) < SO_CHOT_PHO and con:
        k = max(range(len(con)), key=lambda i: min(math.dist((con[i]['x'], con[i]['z']), (q['x'], q['z'])) for q in chon) - 60 * (con[i]['loai'] - 1))
        chon.append(con.pop(k))
    chot = sorted(chon, key=lambda c: (c['loai'], c['vong']))
# ---------- 4b) chốt đầu ngõ (anh chốt phương án A, 22/11) ----------
# Chỉ ngõ thông (loại 4), chốt lùi vào trong ngõ ≈ 7 m tính từ miệng ngõ ở phía phố; vẫn phải có đường khác khi bỏ ngõ đó.
nhanh_pho = collections.defaultdict(int)
mep_pho = collections.defaultdict(float)   # khoảng từ nút tới mép ngoài vỉa hè của phố rộng nhất ở nút
for d in dd:
    if d['loai'] <= 3:
        nhanh_pho[d['a']] += 1; nhanh_pho[d['b']] += 1
        for n_ in (d['a'], d['b']): mep_pho[n_] = max(mep_pho[n_], d['rong'] / 2 + d['vh'])
LUI_NGO = 25.0  # ≈ 7 m
NGO_TRANH = {'Ngõ Gạch', 'Ngõ Tạm Thương'}  # ngõ đặc sản ăn uống (chân gà nướng, nem chua rán) + nhà trọ người chơi
ung_ngo = []
for d in dd:
    if d['loai'] != 4 or d['L'] < LUI_NGO + 40: continue
    if duong_ngan(d['a'], d['b'], d['i']) is None: continue
    for dau, n0 in ((0, d['a']), (1, d['b'])):
        if nhanh_pho[n0] == 0: continue          # miệng ngõ phải mở ra phố
        if d['ten'] and TEN[d['ten'] - 1] in NGO_TRANH: continue   # ngõ có quán đặc sản: không lập chốt (#58)
        Q = d['P'] if dau == 0 else d['P'][::-1]
        lui = mep_pho[n0] + LUI_NGO          # qua hết vỉa hè + dốc đầu ngõ rồi lùi thêm ≈ 7 m
        if d['L'] < lui + 40: continue
        pc, u = diem_tren(Q, lui)
        if u is None or trong_vung(pc, 60): continue
        ung_ngo.append(dict(doan=d['i'], x=pc[0], z=pc[1], hx=u[0], hz=u[1], rong=d['rong'], ten=TEN[d['ten'] - 1] if d['ten'] else '', L=d['L']))
# chọn 5 chốt rải đều, cách các chốt phố ≥ 300 studs
ung_ngo = [c for c in ung_ngo if all(math.dist((c['x'], c['z']), (k['x'], k['z'])) >= 300 for k in chot)]
ung_ngo.sort(key=lambda c: -c['L'])
chot_ngo = []
if ung_ngo:
    con = ung_ngo[:]; chot_ngo = [con.pop(0)]
    while len(chot_ngo) < 5 and con:
        k = max(range(len(con)), key=lambda i: min(math.dist((con[i]['x'], con[i]['z']), (q['x'], q['z'])) for q in chot_ngo))
        chot_ngo.append(con.pop(k))
print('chot ngo', len(chot_ngo), [(c['ten'], round(c['x']), round(c['z'])) for c in chot_ngo])
print('tuyen', len(tuyen), 'doan | ung vien chot', len(ung), '| chon', len(chot), '| vung an toan', len(vung))
json.dump(dict(chot=chot, chot_ngo=chot_ngo, vung=vung, tuyen=tuyen), open('/home/claude/map/csgt.json', 'w'), ensure_ascii=False)

# ---------- 5) xuất Luau ----------
Lx = ['--!strict',
      '-- CSGTKhu1 (ModuleScript, ReplicatedStorage/Shared) — TỰ SINH từ CongCu/BanDo/csgt.py, không sửa tay',
      '-- Dữ liệu bước 1.7: tuyến tuần tra, điểm được lập chốt tạm, vùng an toàn (LỘ TRÌNH mục D4). Đơn vị studs.',
      '-- tuyen[maDoan] = trọng số chọn rẽ (3 đường lớn, 2 phố lớn, 1 phố nhỏ); maDoan là chỉ số đoạn trong Shared/BanDoKhu1.',
      '-- chot[i] = {so, maDoan, x, z, huongX, huongZ, banX, banZ, tenPho}: chỗ đứng chốt (lề phải), hướng xe tới chốt,',
      '--   chỗ đứng bắn tốc độ (trên vỉa hè, trước chốt ≈ 50 m). Mỗi chốt đều có đường vòng (bỏ đoạn đó vẫn đi được).',
      '-- vungAnToan[i] = {x, z, banKinh, ten}: không có CSGT trong bán kính này.',
      '', 'local CSGT = {}', 'CSGT.phienBan = 1', '']
Lx.append('CSGT.tuyen = {')
items = sorted(tuyen.items())
for k in range(0, len(items), 12):
    Lx.append('\t' + ' '.join('[%d] = %d,' % (i + 1, w) for i, w in items[k:k + 12]))
Lx.append('} :: { [number]: number }')
Lx.append('')
Lx.append('CSGT.chot = {')
for n, c in enumerate(chot, 1):
    Lx.append('\t{%d, %d, %.1f, %.1f, %.3f, %.3f, %.1f, %.1f, "%s"},' % (n, c['doan'] + 1, c['x'], c['z'], c['hx'], c['hz'], c['bx'], c['bz'], c['ten']))
Lx.append('} :: { { any } }')
Lx.append('')
Lx.append('-- chotNgo[i] = {so, maDoan, x, z, huongX, huongZ, rongNgo, tenNgo}: chốt ĐẦU NGÕ (phương án A, 22/11): lùi vào ngõ ≈ 7 m,')
Lx.append('--   huong chỉ từ phố vào ngõ; chỉ ngõ thông (bỏ ngõ vẫn có đường khác). Đội tuần tra dừng ở đầu ngõ, không chạy sâu trong ngõ.')
Lx.append('--   Chốt ngõ được lập ít hơn chốt phố: khoảng 1/3 số lần (tiLeChotNgo).')
Lx.append('CSGT.tiLeChotNgo = 1 / 3')
Lx.append('CSGT.chotNgo = {')
for n, c in enumerate(chot_ngo, 1):
    Lx.append('\t{%d, %d, %.1f, %.1f, %.3f, %.3f, %.1f, "%s"},' % (n, c['doan'] + 1, c['x'], c['z'], c['hx'], c['hz'], c['rong'], c['ten']))
Lx.append('} :: { { any } }')
Lx.append('')
Lx.append('CSGT.vungAnToan = {')
for ten, x, z in vung:
    Lx.append('\t{%.1f, %.1f, %.1f, "%s"},' % (x, z, R_AT, ten))
Lx.append('} :: { { any } }')
Lx.append('')
Lx.append('return CSGT')
open('/mnt/user-data/outputs/CSGTKhu1.luau', 'w', encoding='utf-8').write('\n'.join(Lx) + '\n')
