exec(open('/home/claude/map/ho.py',encoding='utf-8').read().split('import matplotlib; matplotlib.use')[0])
import xml.etree.ElementTree as ET
from matplotlib.path import Path as MP
X=lambda p: round(p[0]*S,1); Z=lambda p: round(-p[1]*S,1)
# --- hồ: quét theo hàng (even-odd gồm cả đảo) ---
root=ET.parse('/home/claude/map/khu1.osm').getroot(); wid={w['id']:w for w in ways}
rings=[]
for rel in root.iter('relation'):
    tg={x.get('k'):x.get('v') for x in rel.findall('tag')}
    if tg.get('name')=='Hồ Hoàn Kiếm':
        outer=[wid[m.get('ref')]['pts'] for m in rel.findall('member') if m.get('role')=='outer' and m.get('ref') in wid]
        inner=[wid[m.get('ref')]['pts'] for m in rel.findall('member') if m.get('role')=='inner' and m.get('ref') in wid]
        ring=list(outer[0]); rest=[list(o) for o in outer[1:]]
        while rest:
            for o in rest:
                if math.dist(ring[-1],o[0])<1: ring+=o[1:]; rest.remove(o); break
                if math.dist(ring[-1],o[-1])<1: ring+=o[::-1][1:]; rest.remove(o); break
            else: ring+=rest.pop(0)
        rings=[ring]+inner
edges_r=[]
for r in rings:
    for i in range(len(r)): edges_r.append((r[i],r[(i+1)%len(r)]))
ys=[p[1] for p in rings[0]]; ho=[]; STEP=6.0  # m
y=min(ys)+STEP/2
while y<max(ys):
    xs=sorted(a[0]+(y-a[1])*(b[0]-a[0])/(b[1]-a[1]) for a,b in edges_r if (a[1]<=y)!=(b[1]<=y))
    for i in range(0,len(xs)-1,2):
        if xs[i+1]-xs[i]>0.5: ho.append((round(xs[i]*S,1),round(xs[i+1]*S,1),round(-y*S,1)))
    y+=STEP
print('ho strips',len(ho))
# --- điểm hồi sinh: giữa đoạn dài nhất của Đinh Tiên Hoàng ---
best=None
for d in DOAN:
    if names[d['ten']-1]=='Đinh Tiên Hoàng':
        for i in range(len(d['P'])-1):
            L=math.dist(d['P'][i],d['P'][i+1])
            if not best or L>best[0]: best=(L,d['P'][i],d['P'][i+1])
_,a,b=best; spawn=((a[0]+b[0])/2,(a[1]+b[1])/2)
L=[]
L.append('--!strict')
L.append('-- BanDoKhu1 (ModuleScript, ReplicatedStorage/Shared) — TỰ SINH, không sửa tay')
L.append('-- Mạng lưới đường Khu 1 (Hồ Gươm & Phố cổ), dựng từ dữ liệu OpenStreetMap (© OpenStreetMap contributors).')
L.append('-- Đơn vị: studs. Trục X = hướng Đông, trục Z = hướng Nam (Bắc là -Z). Gốc (0,0) = vĩ độ 21.0315, kinh độ 105.8520.')
L.append('-- nut[i] = {x, z}: nút giao / đầu đường.')
L.append('-- doan[i] = {a, b, ten, loai, motChieu, gioiHan, rong, viaHe, diem}:')
L.append('--   a, b: chỉ số nút đầu / cuối; ten: chỉ số trong bảng ten;')
L.append('--   loai: 1 đường lớn, 2 phố lớn, 3 phố nhỏ, 4 ngõ, 5 ngõ cụt;')
L.append('--   motChieu: 0 hai chiều, 1 chỉ đi a→b, -1 chỉ đi b→a; gioiHan: km/h;')
L.append('--   rong: bề rộng lòng đường (studs); viaHe: bề rộng vỉa hè mỗi bên (studs);')
L.append('--   diem: các điểm uốn ở giữa {x1, z1, x2, z2, ...} (không gồm a, b).')
L.append('-- hoVien: viền ngoài hồ (khép kín) để dựng lan can.')
L.append('-- hoDinh: các đỉnh viền hồ Hoàn Kiếm {x, z}; hoTamGiac: các tam giác {i, j, k} (chỉ số trong hoDinh) phủ kín mặt hồ, chừa 2 đảo.')
L.append('')
L.append('export type Doan = {number | {number}}')
L.append('local BanDo = {}')
L.append('BanDo.phienBan = 5')
L.append('BanDo.diemHoiSinh = {%s, %s}' % (X(spawn),Z(spawn)))
L.append('BanDo.ten = {' + ', '.join('"%s"'%n for n in names) + '}')
L.append('BanDo.nut = {')
for i in range(0,len(NUT),8):
    L.append('\t' + ' '.join('{%s,%s},'%(X(p),Z(p)) for p in NUT[i:i+8]))
L.append('}')
L.append('BanDo.doan = {')
for d in DOAN:
    mid=d['P'][1:-1]
    pts=','.join('%s,%s'%(X(p),Z(p)) for p in mid)
    L.append('\t{%d,%d,%d,%d,%d,%d,%s,%s,{%s}},'%(d['a'],d['b'],d['ten'],d['loai'],d['mc'],d['gh'],round(d['rong']*S,1),round(d['vh']*S,1),pts))
L.append('}')
L.append('BanDo.hoDinh = {')
for i in range(0,len(HO_V),10):
    L.append('\t' + ' '.join('{%s,%s},'%v for v in HO_V[i:i+10]))
L.append('}')

def chaikin(r,n=2):
    for _ in range(n):
        out=[]
        for i in range(len(r)):
            a,b=r[i],r[(i+1)%len(r)]
            out.append((0.75*a[0]+0.25*b[0],0.75*a[1]+0.25*b[1])); out.append((0.25*a[0]+0.75*b[0],0.25*a[1]+0.75*b[1]))
        r=out
    return r
def resample(r,step):
    per=[math.dist(r[i],r[(i+1)%len(r)]) for i in range(len(r))]; tot=sum(per); n=max(8,int(tot/step))
    out=[]; i=0; acc=0
    for k in range(n):
        t=k*tot/n
        while acc+per[i]<t: acc+=per[i]; i+=1
        f=(t-acc)/per[i] if per[i] else 0; a,b=r[i],r[(i+1)%len(r)]
        out.append((a[0]+(b[0]-a[0])*f,a[1]+(b[1]-a[1])*f))
    return out
def dpring(r,eps):
    h=len(r)//2
    return dp(r[:h+1],eps)[:-1]+dp(r[h:]+[r[0]],eps)
MEM=[resample(chaikin(r,3),1.2) for r in D]           # viền mềm, dày điểm
VIEN=dpring(MEM[0],0.25)                                # dùng để tính nước (đã khép kín)
DAO=[dpring(r,0.2) for r in MEM[1:]]
from matplotlib.path import Path as MP2
_pv=MP2(np.array(MEM[0])); _pd=[MP2(np.array(r)) for r in MEM[1:]]
def nuoc(p): return _pv.contains_point(p) and not any(q.contains_point(p) for q in _pd)
KE=[]
for r in MEM:
    rr=resample(r,3.0); ring=[]
    for i in range(len(rr)):
        a,b=rr[i-1],rr[(i+1)%len(rr)]; L_=math.dist(a,b); ux,uy=(b[0]-a[0])/L_,(b[1]-a[1])/L_
        nx,ny=-uy,ux
        p=rr[i]
        if nuoc((p[0]+nx*1.5,p[1]+ny*1.5)): nx,ny=-nx,-ny   # n chỉ về phía bờ (đất)
        w_in=3/S; w_mid=1.5/S; w_out=13/S
        ring.append(tuple(v for o in (-w_in,w_mid,w_out) for v in (round((p[0]+nx*o)*S,1),round(-(p[1]+ny*o)*S,1))))
    KE.append(ring)
L.append('BanDo.hoVien = {' + ' '.join('{%s,%s},'%(round(p[0]*S,1),round(-p[1]*S,1)) for p in VIEN+[VIEN[0]]) + '}')
L.append('-- hoKe: viền kè mềm theo hồ, mỗi vòng là dãy {xMepNuoc, zMepNuoc, xMepKe, zMepKe, xMepLat, zMepLat} (khép kín): mép nước → hết đá bó kè → hết dải đá lát sát kè.')
L.append('BanDo.hoKe = {' + ' '.join('{' + ' '.join('{%s,%s,%s,%s,%s,%s},'%q for q in r) + '},' for r in KE) + '}')
# Đảo (viền rút gọn) và 3 lối xuống bậc thang
BAC=[]
for tx,ty in [(100,-60),(-80,-300),(80,-615)]:
    i=min(range(len(D[0])),key=lambda k: math.dist(D[0][k],(tx,ty)))
    a,b=D[0][i-2],D[0][(i+2)%len(D[0])]; LL=math.dist(a,b); ux,uy=(b[0]-a[0])/LL,(b[1]-a[1])/LL
    nx,ny=-uy,ux
    p=D[0][i]
    if not inlake((p[0]+nx*3,p[1]+ny*3)): nx,ny=-nx,-ny
    BAC.append((p[0]*S,-p[1]*S,nx,-ny))
L.append('-- hoDao: viền 2 đảo (Ngọc Sơn, Tháp Rùa); hoBac: 3 lối xuống bậc thang {x, z, huongX, huongZ} (hướng chỉ ra mặt hồ).')
L.append('BanDo.hoDao = {' + ' '.join('{' + ' '.join('{%s,%s},'%(round(p[0]*S,1),round(-p[1]*S,1)) for p in r) + '},' for r in DAO) + '}')
L.append('BanDo.hoBac = {' + ' '.join('{%.1f,%.1f,%.3f,%.3f},'%b for b in BAC) + '}')
L.append('BanDo.hoTamGiac = {')
for i in range(0,len(HO_T),12):
    L.append('\t' + ' '.join('{%d,%d,%d},'%t for t in HO_T[i:i+12]))
L.append('}')
L.append('return BanDo')
txt='\n'.join(L)+'\n'
txt=txt.replace('--!strict\n','--!nonstrict\n',1).replace('export type Doan = {number | {number}}\n','')
open('/mnt/user-data/outputs/BanDoKhu1.luau','w',encoding='utf-8').write(txt)
import os; print(os.path.getsize('/mnt/user-data/outputs/BanDoKhu1.luau'))
