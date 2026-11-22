import sys; sys.path.insert(0,'/home/claude/map')
from load import *
from matplotlib.path import Path
# Ranh giới Khu 1 (mét, gốc 21.0315,105.8520), nới ~30 m ra ngoài để giữ đường biên
POLY=[(-545,975),(-480,1040),(-200,1085),(370,280),(925,-800),(830,-825),(120,-700),(-10,-700),(-60,-650),(-900,-395),(-880,-290),(-815,-280)]
poly=Path(POLY)
DRIVE={'primary','secondary','tertiary','residential','service','living_street','pedestrian','primary_link','secondary_link','unclassified'}
def inside(pts):
    if not pts: return False
    k=sum(poly.contains_point(p) for p in pts)
    return k/len(pts)>=0.5
sel=[]
for w in ways:
    t=w['tags']; h=t.get('highway')
    if h not in DRIVE: continue
    if not inside(w['pts']): continue
    nm=t.get('name')
    if h=='service' and not nm: continue   # bỏ lối vào bãi xe, sân trong
    if t.get('access') in ('private','no'): continue
    if 'Cầu' in (nm or '') and h=='residential' and 'Long Biên' in nm: continue
    sel.append(w)

# Cắt đường theo ranh giới: chia nhỏ 5 m, giữ đoạn nằm trong vùng
def clip(pts, step=5.0):
    segs=[]; cur=[]
    for i in range(len(pts)-1):
        a,b=pts[i],pts[i+1]; L=math.dist(a,b); n=max(1,int(L//step))
        for k in range(n):
            p=(a[0]+(b[0]-a[0])*k/n, a[1]+(b[1]-a[1])*k/n)
            if poly.contains_point(p): cur.append(p)
            elif cur:
                if len(cur)>1: segs.append(cur)
                cur=[]
    if pts and poly.contains_point(pts[-1]): cur.append(pts[-1])
    if len(cur)>1: segs.append(cur)
    return segs
sel=[]
for w in ways:
    t=w['tags']; h=t.get('highway')
    if h not in DRIVE: continue
    nm=t.get('name')
    if h=='service' and not nm: continue
    if t.get('access') in ('private','no'): continue
    if nm=='Cầu Long Biên' or (nm or '').startswith('Cầu Chương'): continue
    segs=clip(w['pts'])
    if not segs: continue
    L=sum(length(s) for s in segs)
    if L<8: continue
    w['segs']=segs; w['L']=L
    sel.append(w)
def la_ngo(nm): return bool(nm) and nm.startswith(('Ngõ','Ngách','Lối','Số ','Hàng Muối (Mặt'))
# Bậc nút (đếm số đường dùng chung 1 nút OSM) để tìm ngõ cụt
deg=collections.Counter()
for w in sel:
    for i,nd in enumerate(w['nds']):
        deg[nd]+= 2 if 0<i<len(w['nds'])-1 else 1
