# tao_loi_di_bo.py — bước 5.8 Phần 2 (#157): đổi kết quả ServerModules/DoLoiDiBo thành Shared/LoiDiBoKhu1.luau
# Dùng: python3 tao_loi_di_bo.py ketqua.txt LoiDiBoKhu1.luau   (bỏ các mẩu lối đi rời dưới 60 studs)
import sys, math
N, E = [], []
for l in open(sys.argv[1], encoding='utf8'):
    t = l.split()
    if not t: continue
    if t[0] == 'N': N.append((float(t[1]), float(t[2])))
    elif t[0] == 'E': E.append([int(t[1]) - 1, int(t[2]) - 1, int(t[3]), int(t[4]), int(t[5]), float(t[6]), [float(x) for x in t[7:]]])
def dai(e):
    p = [N[e[0]]] + list(zip(e[6][::2], e[6][1::2])) + [N[e[1]]]
    return sum(math.dist(a, b) for a, b in zip(p, p[1:]))
cha = list(range(len(N)))
def goc(i):
    while cha[i] != i: cha[i] = cha[cha[i]]; i = cha[i]
    return i
for e in E: cha[goc(e[0])] = goc(e[1])
tong = {}
for e in E: tong[goc(e[0])] = tong.get(goc(e[0]), 0) + dai(e)
E = [e for e in E if tong[goc(e[0])] >= 60]
so = {}
for e in E:
    for k in (0, 1): so.setdefault(e[k], len(so) + 1)
r = lambda x: str(round(x * 10))
o = ['--!strict', '-- LoiDiBoKhu1 (ModuleScript, ReplicatedStorage/Shared) — TỰ SINH từ ServerModules/DoLoiDiBo + CongCu/BanDo/tao_loi_di_bo.py, không sửa tay',
 '-- Lối đi bộ trên vỉa hè Khu 1 cho người đi đường (Client/NguoiDiDuong), bước 5.8 (#157). Tọa độ ghi theo 1/10 stud.',
 '-- nut = { x1, z1, x2, z2, ... } · canh[i] = { nút a, nút b, loại, y×100, nút đèn, đoạn phố, { điểm giữa x, z, ... } }',
 '-- loại: 0 vỉa hè, 1 góc phố, 2 qua miệng ngõ, 3 vạch qua đường có đèn', 'local M = {}', 'M.nut = {']
ds = [N[i] for i in so]
for i in range(0, len(ds), 12): o.append('\t' + ' '.join(r(x) + ', ' + r(z) + ',' for x, z in ds[i:i + 12]))
o += ['} :: { number }', 'M.canh = {']
for e in E: o.append('\t{ %d, %d, %d, %d, %d, %d, { %s } },' % (so[e[0]], so[e[1]], e[2], round(e[5] * 100), e[3], e[4], ', '.join(map(r, e[6]))))
o += ['} :: { any }', 'return M', '']
open(sys.argv[2], 'w', encoding='utf8').write('\n'.join(o))
print(len(so), 'nút', len(E), 'cạnh', [sum(e[2] == k for e in E) for k in range(4)], round(sum(map(dai, E))), 'studs')
