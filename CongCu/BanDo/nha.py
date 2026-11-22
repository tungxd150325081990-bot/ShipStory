exec(open('/home/claude/map/graph.py',encoding='utf-8').read())
import numpy as np, random
from matplotlib.path import Path as MP
B=[w for w in ways if 'building' in w['tags'] and len(w['pts'])>=4 and all(poly.contains_point(p) for p in w['pts'])]
def obb(P):
    P=np.array(P[:-1] if P[0]==P[-1] else P)
    best=None
    for i in range(len(P)):
        e=P[(i+1)%len(P)]-P[i]; L=np.hypot(*e)
        if L<1e-6: continue
        u=e/L; v=np.array([-u[1],u[0]])
        a=P@u; b=P@v
        A=(a.max()-a.min())*(b.max()-b.min())
        if best is None or A<best[0]: best=(A,u,v,a.min(),a.max(),b.min(),b.max())
    A,u,v,a0,a1,b0,b1=best
    c=u*(a0+a1)/2+v*(b0+b1)/2
    return c,(a1-a0),(b1-b0),math.atan2(u[1],u[0]),A
def area(P):
    return abs(sum(P[i][0]*P[(i+1)%len(P)][1]-P[(i+1)%len(P)][0]*P[i][1] for i in range(len(P))))/2
# điểm mẫu của lòng đường (tâm + 2 mép) mỗi 2 m
samp=[]
for d in DOAN:
    P=d['P']; r=d['rong']/2*0.9
    for i in range(len(P)-1):
        a,b=P[i],P[i+1]; L=math.dist(a,b); n=max(1,int(L/2))
        ux,uy=(b[0]-a[0])/L,(b[1]-a[1])/L; nx,ny=-uy,ux
        for k in range(n+1):
            x=a[0]+(b[0]-a[0])*k/n; y=a[1]+(b[1]-a[1])*k/n
            for o in (0,r,-r): samp.append((x+nx*o,y+ny*o))
samp=np.array(samp)
grid=collections.defaultdict(list)
for i,(x,y) in enumerate(samp): grid[(int(x//20),int(y//20))].append(i)
def corners(c,w,h,ang):
    u=np.array([math.cos(ang),math.sin(ang)]); v=np.array([-u[1],u[0]])
    return [c+u*sx*w/2+v*sy*h/2 for sx,sy in ((1,1),(-1,1),(-1,-1),(1,-1))]
NHA=[]; drop=0; shrink=0; poly_fallback=0
for w in B:
    P=w['pts']; c,W,H,ang,A=obb(P)
    if W<1 or H<1: continue
    ar=area(P[:-1] if P[0]==P[-1] else P)
    kind='nha'
    t=w['tags']; bt=t['building']
    if bt in('church','temple','monument') or t.get('historic') or t.get('amenity')=='place_of_worship': kind='ditich'
    elif bt in('apartments',) : kind='taptheo'
    elif bt in('hospital','school','government','office','hotel','commercial','retail'): kind='lon'
    # va chạm lòng đường?
    for it in range(4):
        cs=corners(c,W,H,ang); pa=MP(np.array(cs))
        xs=[p[0] for p in cs]; ys=[p[1] for p in cs]
        ids=[i for gx in range(int(min(xs)//20),int(max(xs)//20)+1) for gy in range(int(min(ys)//20),int(max(ys)//20)+1) for i in grid.get((gx,gy),[])]
        hit=[samp[i] for i in ids if pa.contains_point(samp[i],radius=-0.01)]
        if not hit: break
        W*=0.8; H*=0.8; shrink+=1
    else:
        drop+=1; continue
    lv=t.get('building:levels')
    rnd=random.Random(int(w['id']))
    if lv and lv.isdigit(): tang=min(int(lv),12)
    elif kind=='ditich': tang=2
    elif kind in('lon','taptheo'): tang=rnd.choice([4,5,5,6])
    else: tang=rnd.choice([2,3,3,3,4,4,5])
    cao=tang*3.4
    NHA.append(dict(c=c,W=W,H=H,ang=ang,cao=cao,kind=kind,so=t.get('addr:housenumber',''),pho=t.get('addr:street',''),id=w['id']))
print('nha',len(NHA),'drop',drop,'shrinkIters',shrink, collections.Counter(n['kind'] for n in NHA))
