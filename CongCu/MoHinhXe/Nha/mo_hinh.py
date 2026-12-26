# mo_hinh.py — dựng bộ chi tiết mặt tiền dùng chung (ShipStory, làm thử Hàng Bạc). Chạy: python3 mo_hinh.py → ChiTietNha.glb + chi_tiet.json
# Toạ độ viết theo Roblox: x ngang, y lên, mặt tường ở z = 0, nhìn ra phố theo −z. Đơn vị studs.
import bpy, math, json, random
from anh import VUNG, VT
W5=[8,11,15,20,26]; TILE={'tuong','betong','ngoi','contien','sata','satb','satc','luoi'}
class K:
    ds=[]
    def __init__(s,ten,loai='dac'): s.ten,s.loai,s.v,s.f,s.u=ten,loai,[],[],[]; K.ds.append(s); s.R=VUNG if loai=='dac' else VT
    def uv(s,t,u,v):
        x,y,w,h=s.R[t]; m=1.2; px=u*1024 if t in TILE else x+m+(w-2*m)*u
        return (px/1024,1-(y+m+(h-2*m)*v)/1024)      # v: 0 = trên, 1 = dưới
    def mat(s,P,n,t,q=None,hai=False):
        """mặt phẳng nhiều cạnh, n = hướng ngoài; q = [(u,v)] theo vùng t"""
        if q is None: q=[(0,1),(1,1),(1,0),(0,0)]
        a,b,c=P[0],P[1],P[2]; e=[b[i]-a[i] for i in range(3)]; f=[c[i]-a[i] for i in range(3)]
        N=(e[1]*f[2]-e[2]*f[1],e[2]*f[0]-e[0]*f[2],e[0]*f[1]-e[1]*f[0])
        if sum(N[i]*n[i] for i in range(3))<0: P=P[::-1]; q=q[::-1]
        k=len(s.v); s.v+=P; s.f.append(tuple(range(k,k+len(P)))); s.u.append([s.uv(t,*z) for z in q])
        if hai: k=len(s.v); s.v+=P; s.f.append(tuple(range(k+len(P)-1,k-1,-1))); s.u.append([s.uv(t,*z) for z in q[::-1]])
    def hop(s,x0,x1,y0,y1,z0,z1,t,mat='tpdsn',tt=None,v=(0,1),lap=None,bat=0):
        """hộp; mat: t(rước −z) s(au +z) p(hải) i(trái) n(ắp trên) d(áy). tt = {mặt: vùng}; vùng dải thì u tính theo studs / 16"""
        tt=tt or {}
        def Q(m,P,n,L,H):
            r=tt.get(m,t); a,b=(bat,bat+(lap if lap and m in'tsnd' else L/16)) if r in TILE else (0,1); v0,v1=v if m in 'tsip' else (0,1)
            s.mat(P,n,r,[(a,v1),(b,v1),(b,v0),(a,v0)])
        w,h,d=x1-x0,y1-y0,z1-z0
        if 't' in mat: Q('t',[(x1,y0,z0),(x0,y0,z0),(x0,y1,z0),(x1,y1,z0)],(0,0,-1),w,h)
        if 's' in mat: Q('s',[(x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1)],(0,0,1),w,h)
        if 'p' in mat: Q('p',[(x1,y0,z1),(x1,y0,z0),(x1,y1,z0),(x1,y1,z1)],(1,0,0),d,h)
        if 'i' in mat: Q('i',[(x0,y0,z0),(x0,y0,z1),(x0,y1,z1),(x0,y1,z0)],(-1,0,0),d,h)
        if 'n' in mat: Q('n',[(x1,y1,z0),(x0,y1,z0),(x0,y1,z1),(x1,y1,z1)],(0,1,0),w,d)
        if 'd' in mat: Q('d',[(x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1)],(0,-1,0),w,d)
    def tru(s,x,y0,y1,z,r0,r1,t,n=6,nap=None):
        for i in range(n):
            a,b=2*math.pi*i/n,2*math.pi*(i+1)/n; c=(a+b)/2
            s.mat([(x+r0*math.cos(a),y0,z+r0*math.sin(a)),(x+r0*math.cos(b),y0,z+r0*math.sin(b)),(x+r1*math.cos(b),y1,z+r1*math.sin(b)),(x+r1*math.cos(a),y1,z+r1*math.sin(a))],(math.cos(c),0,math.sin(c)),t,[(i/n,1),((i+1)/n,1),((i+1)/n,0),(i/n,0)])
        if nap: s.mat([(x+r1*math.cos(2*math.pi*i/n),y1,z+r1*math.sin(2*math.pi*i/n)) for i in range(n)],(0,1,0),nap,[(.5+.4*math.cos(i),.5+.4*math.sin(i)) for i in range(n)])
    def thanh(s,a,b,r,t):   # thanh vuông nối 2 điểm trong mặt phẳng yz hoặc bất kỳ
        from mathutils import Vector as V
        a,b=V(a),V(b); d=(b-a).normalized(); u=d.cross(V((1,0,0)) if abs(d.x)<.9 else V((0,1,0))).normalized()*r; w=d.cross(u).normalized()*r
        for p,q in((u,w),(w,-u),(-u,-w),(-w,u)): s.mat([tuple(a+p+q*0+q),tuple(a+q-p),tuple(b+q-p),tuple(b+q+p)],tuple(q),t)
    def tam(s,x,y,z,w,h,t,yaw=0,ng=0,neo='giua'):
        """tấm 2 mặt (lá, quần áo): neo 'day' = y là mép dưới, 'dinh' = mép trên"""
        c,si=math.cos(yaw),math.sin(yaw); y0,y1={'giua':(-h/2,h/2),'day':(0,h),'dinh':(-h,0)}[neo]
        def P(a,b): zz=-b*math.sin(ng); return (x+a*c+zz*si*-1,y+b*math.cos(ng),z+a*si+zz*c)
        s.mat([P(w/2,y0),P(-w/2,y0),P(-w/2,y1),P(w/2,y1)],(si,0,-c),t,[(0,1),(1,1),(1,0),(0,0)],hai=True)
r=random.Random(5)
# ---------- BAN CÔNG ----------
def san(k,w):
    a=w/2; k.hop(-a,a,0,.5,-2.6,0,'betong','tpidn'); k.hop(-a+.25,a-.25,-.3,0,-2.35,0,'tuong','tpid',v=(.5,1))
    n=2 if w<14 else 3 if w<22 else 4
    for i in range(n):
        x=-a+.75+(w-1.5)*i/(n-1); q=[(0,-.3),(-2.1,-.3),(-2.1,-.52),(-1.2,-.66),(-.55,-.98),(0,-1.05)]
        for e in(-1,1): k.mat([(x+e*.22,y,z) for z,y in q],(e,0,0),'nhatuong',[(-z/2.2,-y) for z,y in q])
        for (z0,y0),(z1,y1) in zip(q[1:],q[2:]): k.mat([(x-.22,y0,z0),(x+.22,y0,z0),(x+.22,y1,z1),(x-.22,y1,z1)],(0,-1,-1),'nhatuong')
for w in W5:
    a=w/2; k=K(f'BanCong_{w}'); san(k,w)
    for x in(-a+.1,a-.1): k.hop(x-.09,x+.09,.5,3.75,-2.55,-2.37,'sat','tpisn')
    k.hop(-a,a,3.6,3.78,-2.6,-2.32,'sat','tpisnd')
    for x in(-a+.1,a-.1): k.hop(x-.08,x+.08,3.6,3.76,-2.4,0,'sat','pind')
    for ten,per in(('sata',1),('satb',2),('satc',1)):
        g=K(f'HoaSat{ten[-1].upper()}_{w}','trong'); n=max(1,round(w/per))*per/16; m=max(1,round(2.4/per))*per/16; z=-2.46
        g.mat([(a-.1,.5,z),(-a+.1,.5,z),(-a+.1,3.65,z),(a-.1,3.65,z)],(0,0,-1),ten,[(0,1),(n,1),(n,0),(0,0)],hai=True)
        for x in(-a+.1,a-.1): g.mat([(x,.5,z),(x,.5,0),(x,3.65,0),(x,3.65,z)],(x,0,0),ten,[(0,1),(m,1),(m,0),(0,0)],hai=True)
    k=K(f'BanCongXay_{w}'); san(k,w); n=round((w-.8)/.8)*.8/16
    k.hop(-a+.4,a-.4,.5,3.5,-2.5,-2.2,'contien','ts',lap=n)
    for x in(-a+.2,a-.2): k.hop(x-.2,x+.2,.5,3.85,-2.6,-2.1,'nhatuong','tpisn')
    if w>=15: k.hop(-.25,.25,.5,3.85,-2.6,-2.1,'nhatuong','tpisn')
    for x in(-a+.12,a-.12): k.hop(x-.1,x+.1,.5,3.5,-2.2,0,'contien','pi',v=(0,1))
    k.hop(-a,a,3.45,3.7,-2.68,-2.05,'betong','tpisnd'); 
    for x in(-a+.15,a-.15): k.hop(x-.2,x+.2,3.45,3.68,-2.1,0,'betong','pind')
# ---------- CỬA ----------
def khung(k,w,h,day=.24,rong=.3,nguong=True):
    a=w/2
    for x0,x1 in((-a-rong,-a),(a,a+rong)): k.hop(x0,x1,0,h,-day,0,'nhatuong','tpi')
    k.hop(-a-rong,a+rong,h,h+rong,-day,0,'nhatuong','tpind')
    if nguong: k.hop(-a-rong-.15,a+rong+.15,-.28,0,-.5,0,'betong','tpind')
def canh(k,x,goc,phia,h,w=2.,y=0.,z=-.2):
    """cánh cửa chớp: bản lề ở x; goc 0 = đóng, 180 = áp tường ngoài; phia −1 trái, 1 phải"""
    t=math.radians(goc); dx,dz=-phia*math.cos(t),-math.sin(t); nx,nz=dz,-dx; b=.06
    A,B=(x,z),(x+dx*w,z+dz*w)
    for e in(-1,1): k.mat([(A[0]+nx*b*e,y,A[1]+nz*b*e),(B[0]+nx*b*e,y,B[1]+nz*b*e),(B[0]+nx*b*e,y+h,B[1]+nz*b*e),(A[0]+nx*b*e,y+h,A[1]+nz*b*e)],(nx*e,0,nz*e),'chop')
    k.mat([(B[0]-nx*b,y,B[1]-nz*b),(B[0]+nx*b,y,B[1]+nz*b),(B[0]+nx*b,y+h,B[1]+nz*b),(B[0]-nx*b,y+h,B[1]-nz*b)],(dx,0,dz),'nhatuong')
def kinhgo(k,h,w=4.,z=-.07):
    for x0,x1 in((-w/2,0),(0,w/2)): k.mat([(x1,0,z),(x0,0,z),(x0,h,z),(x1,h,z)],(0,0,-1),'kinhgo',[(0,1),(1,1),(1,0),(0,0)] if x0<0 else [(1,1),(0,1),(0,0),(1,0)])
for ten,g in(('Mo',(158,165)),('He',(98,150)),('Dong',(0,0))):
    k=K(f'CuaChop{ten}'); khung(k,4,8); k.hop(-2.7,2.7,8.42,8.66,-.95,0,'betong','tpind')
    if ten!='Dong': kinhgo(k,8)
    canh(k,-2,g[0],-1,8); canh(k,2,g[1],1,8)
k=K('CuaNhom'); a=3.25; k.mat([(a,0,-.12),(-a,0,-.12),(-a,8,-.12),(a,8,-.12)],(0,0,-1),'nhom'); khung(k,6.5,8,.3,.22); k.hop(-3.9,3.9,8.4,8.62,-1.1,0,'betong','tpind')
k=K('CuaVom'); kinhgo(k,7); canh(k,-2,160,-1,7); canh(k,2,152,1,7); k.hop(-2.45,2.45,-.28,0,-.5,0,'betong','tpind'); n=10
for e in(-1,1): k.hop(e*2 if e>0 else -2.4,2.4 if e>0 else -2,0,7,-.26,0,'nhatuong','tpi')
V=lambda R,i:(R*math.cos(math.pi*i/n),7+R*math.sin(math.pi*i/n))
for i in range(n):
    p,q=V(2,i),V(2,i+1); u=lambda P:(.5-P[0]/4,1-(P[1]-7)/2)
    k.mat([(0,7,-.1),(p[0],p[1],-.1),(q[0],q[1],-.1)],(0,0,-1),'vom',[(.5,1),u(p),u(q)])
    P,Q=V(2.4,i),V(2.4,i+1); k.mat([(p[0],p[1],-.28),(P[0],P[1],-.28),(Q[0],Q[1],-.28),(q[0],q[1],-.28)],(0,0,-1),'nhatuong'); k.mat([(P[0],P[1],-.28),(P[0],P[1],0),(Q[0],Q[1],0),(Q[0],Q[1],-.28)],(P[0]+Q[0],P[1]+Q[1]-14,0),'nhatuong')
    k.mat([(p[0],p[1],-.28),(p[0],p[1],-.1),(q[0],q[1],-.1),(q[0],q[1],-.28)],(-p[0]-q[0],14-p[1]-q[1],0),'nhatuong')
k.hop(-.28,.28,8.85,9.75,-.42,0,'nhatuong','tpind'); k.hop(-2,2,6.88,7.08,-.2,0,'nhatuong','tnd')
# ---------- CHUỒNG CỌP ----------
k=K('ChuongCop'); a=4; k.hop(-a-.1,a+.1,-.25,0,-1.8,0,'betong','tpind')
for x in(-a,a): k.hop(x-.07,x+.07,0,6.2,-1.78,-1.64,'sat','tpis')
P=[(a+.35,6.2,-2.15),(-a-.35,6.2,-2.15),(-a-.35,6.75,0),(a+.35,6.75,0)]; k.mat(P,(0,1,-.2),'ton',hai=True); k.hop(-a-.35,a+.35,6.05,6.22,-2.15,-2.1,'sat','tsd')
g=K('ChuongCopLuoi','trong'); z=-1.72; g.mat([(a,0,z),(-a,0,z),(-a,6.2,z),(a,6.2,z)],(0,0,-1),'luoi',[(0,1),(.5,1),(.5,0),(0,0)],hai=True)
for x in(-a,a): g.mat([(x,0,z),(x,0,0),(x,6.2,0),(x,6.2,z)],(x,0,0),'luoi',[(0,1),(3/32,1),(3/32,0),(0,0)],hai=True)
g.tru(2.7,0,.75,-1.1,.38,.5,'dat',6,'dats'); g.tam(2.7,.6,-1.1,2.1,1.9,'la',.2,0,'day'); g.tam(2.7,.6,-1.1,2.,1.8,'la',1.5,0,'day'); g.tam(1.1,.1,-1.2,1.9,1.7,'luoiho',-.3,0,'day')
for i,(x,t) in enumerate([(-2.9,'ao4'),(-1.5,'ao1'),(-.2,'ao0')]): g.tam(x,5.5,-1.0-.1*i,1.3,2.3,t,.15-.2*i,0,'dinh')
g.mat([(3.6,5.45,-1.1),(-3.7,5.45,-1.1),(-3.7,5.55,-1.1),(3.6,5.55,-1.1)],(0,0,-1),'men',[(0,.1),(1,.1),(1,.02),(0,.02)],hai=True)
# ---------- MÁI HẮT TÔN, BẠT, MÁI NGÓI ----------
k=K('MaiHatTon'); a=3.2; P=[(a,-.75,-2.3),(-a,-.75,-2.3),(-a,0,0),(a,0,0)]; k.mat(P,(0,1,-.3),'ton',hai=True); k.hop(-a,a,-.9,-.74,-2.32,-2.24,'sat','tsd')
for x in(-a+.2,a-.2): k.thanh((x,-.8,-2.25),(x,-1.7,0),.05,'sat')
for w in W5:
    k=K(f'BatChe_{w}'); a=w/2; n=max(1,round(w/8)); 
    for i in range(n):
        x0,x1=-a+w*i/n,-a+w*(i+1)/n; k.mat([(x1,-1.25,-1.5),(x0,-1.25,-1.5),(x0,0,0),(x1,0,0)],(0,1,-1),'bat',[(0,.8),(1,.8),(1,0),(0,0)],hai=True)
        m=5
        for j in range(m):
            u0,u1=j/m,(j+1)/m; q=[x0+(x1-x0)*u for u in(u0,u0+.08/1,(u0+u1)/2,u1-.08,u1)]; ys=[-1.55,-1.72,-1.8,-1.72,-1.55]
            k.mat([(x0+(x1-x0)*u0,-1.25,-1.5)]+[(q[c],ys[c],-1.53) for c in range(5)]+[(x0+(x1-x0)*u1,-1.25,-1.5)],(0,0,-1),'bat',[(1-u0,.8)]+[(1-(q[c]-x0)/(x1-x0),1) for c in range(5)]+[(1-u1,.8)],hai=True)
    for x in(-a+.1,a-.1): k.thanh((x,-1.2,-1.45),(x,-1.3,2.62),.05,'sat')
    # mái ngói lớn: sâu 24, cao 8.5 (nhà cổ)
    k=K(f'MaiNgoi_{w}'); n=6; D,Hh=24.,8.5; L=w/22; pr=[(-1.1+(D+1.1)*i/n, -.25+(Hh+.25)*i/n-.2*math.sin(math.pi*i/n)) for i in range(n+1)]
    for i in range(n):
        (z0,y0),(z1,y1)=pr[i],pr[i+1]; k.mat([(a,y0,z0),(-a,y0,z0),(-a,y1,z1),(a,y1,z1)],(0,1,-.4),'ngoi',[(0,1),(L,1),(L,0),(0,0)])
        for e in(-1,1):   # bờ chảy 2 bên trát vữa
            xo,xi=e*(a+.18),e*(a-.32); u=lambda z:(z%8)/8
            k.mat([(xo,-.9,z0),(xo,-.9,z1),(xo,y1+.42,z1),(xo,y0+.42,z0)],(e,0,0),'hoi',[(i/n,1),((i+1)/n,1),((i+1)/n,.9-(y1+.42)/10.5),(i/n,.9-(y0+.42)/10.5)]); k.mat([(xi,y0-.1,z0),(xi,y1-.1,z1),(xi,y1+.42,z1),(xi,y0+.42,z0)],(-e,0,0),'hoi',[(0,.4),(1,.4),(1,0),(0,0)])
            k.mat([(xo,y0+.42,z0),(xi,y0+.42,z0),(xi,y1+.42,z1),(xo,y1+.42,z1)],(0,1,-.3),'hoi',[(0,1),(.2,1),(.2,0),(0,0)])
    y0,z0=pr[0][1],pr[0][0]; k.hop(-a,a,y0-.34,y0-.02,z0,z0+.12,'go','tds'); k.mat([(-a,y0-.1,z0),(a,y0-.1,z0),(a,y0-.1,0),(-a,y0-.1,0)],(0,-1,0),'go')
    for e in(-1,1): k.mat([(e*(a+.18),y0-.9,z0),(e*(a-.32),y0-.9,z0),(e*(a-.32),y0+.42,z0),(e*(a+.18),y0+.42,z0)],(0,0,-1),'hoi',[(0,1),(.3,1),(.3,0),(0,0)])
    k.hop(-a,a,Hh-.3,Hh+.55,D-.45,D+.45,'hoi','tsn')
    for e in(-1,1): k.hop(e*a-.55,e*a+.55,Hh-.4,Hh+1.25,D-.65,D+.65,'hoi','tpisn')
    k.mat([(-a,-.9,D),(a,-.9,D),(a,Hh,D),(-a,Hh,D)],(0,0,1),'hoi')
    # mái hiên ngói nhỏ
    k=K(f'MaiHien_{w}'); y1,y0,d=1.35,.12,2.7
    k.mat([(a,y0,-d),(-a,y0,-d),(-a,y1,0),(a,y1,0)],(0,1,-.4),'ngoi',[(0,.875),(L,.875),(L,.125),(0,.125)]); k.hop(-a,a,y0-.2,y0,-d,-d+.1,'go','tsd'); k.mat([(-a,y0-.06,-d),(a,y0-.06,-d),(a,y1-.1,0),(-a,y1-.1,0)],(0,-1,.2),'go')
    for e in(-1,1): k.mat([(e*a,y0-.06,-d),(e*a,y1,0),(e*a,-.0,0)],(e,0,0),'hoi',[(0,.6),(1,0),(1,.6)])
    for e in(-1,1): x=e*(a-.35); k.thanh((x,.05,-2.35),(x,-.95,-.05),.1,'go')
    k.hop(-a,a,y1-.05,y1+.3,-.35,0,'hoi','tpin',v=(0,.4))
    # tường chắn mái: A tường gờ phào · B con tiện + mũ vòm giữa
    for ten in 'AB':
        k=K(f'ChanMai{ten}_{w}'); 
        q=[(0,-1.25),(-.18,-1.2),(-.22,-.75),(-.5,-.6),(-.55,-.25),(-.85,-.1),(-.85,.12),(.45,.12)]; ds=[0,.12,.42,.55,.74,.88,1]
        for i,((z0,y0),(z1,y1)) in enumerate(zip(q,q[1:])):
            v1,v0=1-ds[min(i,6)],1-ds[min(i+1,6)]
            k.mat([(a+.05,y0,z0),(-a-.05,y0,z0),(-a-.05,y1,z1),(a+.05,y1,z1)],(0,(1 if i==6 else -.3 if y1-y0<.2 else 0),-1 if i<6 else 0),'phao',[(0,v1),(w/8,v1),(w/8,v0),(0,v0)] if False else [(0,v1),(1,v1),(1,v0),(0,v0)])
        for e in(-1,1): k.mat([(e*(a+.05),y,z) for z,y in q],(e,0,0),'nhatuong',[(z+.85,.5-y*.3) for z,y in q])
        cao=1.7 if ten=='A' else 2.4
        if ten=='A': k.hop(-a,a,.1,cao,0,.35,'tuong','tpis',v=(0,1))
        else: k.hop(-a+.4,a-.4,.1,cao,0,.35,'contien','ts',lap=round((w-.8)/.8)*.8/16)
        k.hop(-a-.05,a+.05,cao,cao+.25,-.15,.5,'betong','tpisnd')
        for x in([-a+.3,a-.3]+([0] if ten=='A' and w>=15 else [])): k.hop(x-.35,x+.35,.1,cao+.55,-.15,.5,'nhatuong','tpisn'); k.hop(x-.45,x+.45,cao+.55,cao+.75,-.25,.6,'betong','tpisnd')
        if ten=='B':
            b=min(w*.2,3.2); m=8; q=[(b*math.cos(math.pi*i/m),cao+.2+b*.72*math.sin(math.pi*i/m)) for i in range(m+1)]
            q=[(b,.1)]+q+[(-b,.1)]
            for z,nz in((-.12,-1),(.47,1)): k.mat([(x,y,z) for x,y in q],(0,0,nz),'nhatuong',[((x/b+1)/2,1-(y/(cao+b))) for x,y in q])
            for (x0,y0),(x1,y1) in zip(q[1:-1],q[2:-1]): k.mat([(x0*1.05,y0+.04,-.25),(x0*1.05,y0+.04,.55),(x1*1.05,y1+.04,.55),(x1*1.05,y1+.04,-.25)],((x0+x1)/2,b*.5,0),'betong',[(0,1),(0,0),(.06,0),(.06,1)]); k.mat([(x0*1.05,y0+.04,-.25),(x1*1.05,y1+.04,-.25),(x1*.86,y1-.14*b,-.25),(x0*.86,y0-.06,-.25)],(0,0,-1),'nhatuong')
k=K('GoChi'); q=[(0,-.4),(-.3,-.3),(-.34,.05),(-.52,.15),(-.52,.36),(0,.42)]; vs=[1,.75,.45,.3,.1,0]
for i,((z0,y0),(z1,y1)) in enumerate(zip(q,q[1:])): k.mat([(8,y0,z0),(-8,y0,z0),(-8,y1,z1),(8,y1,z1)],(0,1 if i==4 else -.2,-1),'phao',[(0,vs[i]),(1,vs[i]),(1,vs[i+1]),(0,vs[i+1])])
for e in(-1,1): k.mat([(e*8,y,z) for z,y in q],(e,0,0),'nhatuong',[(z+.6,.5-y) for z,y in q])
# ---------- ĐỒ TREO TƯỜNG ----------
k=K('CucNong'); k.hop(-1.3,1.3,0,1.95,-1.35,-.35,'cucnong','tspind',{'s':'cnben','p':'cnben','i':'cnben','n':'cntren','d':'cntren'})
for x in(-.95,.95): k.hop(x-.06,x+.06,-.12,0,-1.4,0,'sat','tpid'); k.thanh((x,-.08,-1.25),(x,-.8,-.02),.045,'sat')
k.thanh((1.3,.35,-.6),(1.75,.1,-.12),.07,'ongnhua'); k.thanh((1.75,.1,-.1),(1.75,-2.4,-.1),.08,'ongnhua'); k.thanh((1.75,-2.4,-.1),(1.75,-2.4,.1),.08,'ongnhua')
k=K('CongTo'); k.hop(-.8,.8,0,2.1,-.42,0,'congto','tpind',{'p':'cntren','i':'cntren','n':'cntren','d':'toi'}); k.thanh((-.3,0,-.15),(-.3,-3.2,-.12),.07,'ongnhua'); k.thanh((.35,2.1,-.15),(.35,3.6,-.1),.05,'toi')
k=K('OngNuoc')
for i in range(5):
    A,B=math.pi+math.pi*i/5,math.pi+math.pi*(i+1)/5; f=lambda t,y:(.2*math.cos(t),y,-.22+.2*math.sin(t)); k.mat([f(A,0),f(B,0),f(B,12),f(A,12)],(math.cos((A+B)/2),0,math.sin((A+B)/2)),'ongnhua',[(i/5,1),((i+1)/5,1),((i+1)/5,0),(i/5,0)])
for y in(2,6,10): k.hop(-.26,.26,y,y+.18,-.46,0,'sat','tpind')
k=K('ChaoAngTen'); m=10; cz=-.35
for i in range(m):
    A,B=2*math.pi*i/m,2*math.pi*(i+1)/m; f=lambda t:(1.15*math.cos(t),1.9+1.15*math.sin(t),cz-.35-.25*math.sin(t)); k.mat([(0,1.9,cz),f(A),f(B)],(0,.25,-1),'chao',[(.5,.5),(.5+.5*math.cos(A),.5-.5*math.sin(A)),(.5+.5*math.cos(B),.5-.5*math.sin(B))],hai=True)
k.thanh((0,0,0),(0,1.9,-.2),.07,'sat'); k.thanh((0,1.1,-.45),(0,1.7,-1.35),.04,'sat')
k=K('BonNuoc'); m=10; R=1.3
for i in range(m):
    A,B=2*math.pi*i/m,2*math.pi*(i+1)/m; f=lambda x,rr,t:(x,2.3+rr*math.cos(t),rr*math.sin(t)); n=(0,math.cos((A+B)/2),math.sin((A+B)/2)); v0,v1=(1-math.cos(A))/2,(1-math.cos(B))/2
    k.mat([f(2,R,A),f(-2,R,A),f(-2,R,B),f(2,R,B)],n,'inox',[(0,v0),(1,v0),(1,v1),(0,v1)])
    for e in(-1,1): k.mat([f(e*2,R,A),f(e*2,R,B),f(e*2.35,R*.6,B),f(e*2.35,R*.6,A)],(e,n[1],n[2]),'inox',[(.1,v0),(.1,v1),(.2,v1),(.2,v0)]); k.mat([f(e*2.35,R*.6,A),f(e*2.35,R*.6,B),(e*2.42,2.3,0)],(e,0,0),'inox',[(.1,v0),(.1,v1),(.15,.5)])
for x in(-1.4,1.4):
    for z in(-.9,.9): k.thanh((x,0,z),(x,1.35,z*.75),.07,'sat')
    k.hop(x-.07,x+.07,1.0,1.14,-.95,.95,'sat','tspind')
for z in(-.9,.9): k.hop(-1.5,1.5,.95,1.09,z-.06,z+.06,'sat','tspind')
k=K('MaiTon'); 
for i in range(2): x0,x1=-6+6*i,6*i; k.mat([(x1,0,-6),(x0,0,-6),(x0,.8,6),(x1,.8,6)],(0,1,0),'ton',hai=True)
# ---------- CÂY, QUẦN ÁO (ảnh trong suốt) ----------
def chau(g,x,z,t,r0,h,la,w,c,neo='day',y=0):
    g.tru(x,y,y+h,z,r0*.75,r0,t,6,'dats'); a=r.random()*1.5
    for i in range(2): g.tam(x,y+h*.85,z,w,c,la,a+i*1.57,0,neo)
g=K('CayA','trong'); chau(g,-1.8,0,'dat',.45,.8,'la',2.1,2.0); chau(g,-.4,.05,'men',.5,.95,'luoiho',2.2,2.3); chau(g,1.1,-.05,'xop',.55,.7,'giay',2.5,2.3)
for (i) in range(1): g.tam(1.1,1.7,-.5,2.3,1.9,'giay',.2,.5)
g=K('CayB','trong'); chau(g,-.8,0,'xop',.6,.8,'la',2.6,3.1); g.tam(-.8,2.6,0,2.4,2.2,'la',.7,0); chau(g,.9,.1,'dat',.4,.7,'luoiho',1.6,1.6)
g=K('CayTreo','trong')   # chậu móc ngoài lan can
for i,(x,t,l) in enumerate([(-2,'dat','giay'),(-.65,'men','la'),(.7,'dat','ru'),(2.05,'xop','giay')]):
    g.tru(x,-.75,0,-.32,.24,.34,t,6,'dats'); g.tam(x,.35,-.35,1.5,1.3,l if l!='ru' else 'la',.15,-.2); g.tam(x,-.55,-.62,1.4,1.5,l,-.1,.15)
g=K('HoaGiay','trong')  # giàn hoa giấy đổ từ lan can / mái xuống
for i,(x,y,z,w,h,yw,ng) in enumerate([(-2.2,-1.1,-.35,3.4,3.2,.25,.25),(0,-1.5,-.6,3.8,3.9,-.05,.2),(2.1,-.9,-.35,3.2,3.,-.3,.25),(-1.1,.4,-.15,3.6,2.2,.1,-.5),(1.2,.45,-.1,3.4,2.1,-.15,-.5),(-.3,-.4,-.75,3.,2.6,.0,.0)]): g.tam(x,y,z,w,h,'giay',yw,ng)
g=K('DayLeo','trong')   # dây leo rủ
for x,z,w,h in((-1.8,-.12,3.2,3.4),(.9,-.18,3.6,4.2),(0,-.32,4.2,2.6),(2.3,-.1,2.2,2.9)): g.tam(x,0,z,w,h,'ru',r.uniform(-.1,.1),0,'dinh')
g=K('PhoiA','trong'); 
for i,(t,w,h) in enumerate([('ao0',1.7,2.4),('ao1',1.3,2.5),('ao2',1.6,2.3),('ao4',1.7,2.0)]): g.tam(-2.4+1.6*i,0,r.uniform(-.1,.1),w,h,t,r.uniform(-.35,.35),0,'dinh')
g.mat([(3.3,-.02,0),(-3.3,-.02,0),(-3.3,.09,0),(3.3,.09,0)],(0,0,-1),'men',[(0,.1),(1,.1),(1,.02),(0,.02)],hai=True)
g=K('PhoiB','trong')
for i,(t,w,h) in enumerate([('ao3',1.6,2.4),('ao5',1.6,2.3),('ao1',1.3,2.5)]): g.tam(-1.6+1.6*i,0,r.uniform(-.1,.1),w,h,t,r.uniform(-.35,.35),0,'dinh')
g.mat([(2.5,-.02,0),(-2.5,-.02,0),(-2.5,.09,0),(2.5,.09,0)],(0,0,-1),'men',[(0,.1),(1,.1),(1,.02),(0,.02)],hai=True)
# ---------- XUẤT ----------
bpy.ops.wm.read_factory_settings(use_empty=True); mt=bpy.data.materials.new('m'); kq={}; tong=0
for k in K.ds:
    lo=[min(p[i] for p in k.v) for i in range(3)]; hi=[max(p[i] for p in k.v) for i in range(3)]; c=[(a+b)/2 for a,b in zip(lo,hi)]
    me=bpy.data.meshes.new(k.ten); me.from_pydata([(-(p[0]),p[2],p[1]) for p in k.v],[],k.f); l=me.uv_layers.new(name='UVMap'); l.data.foreach_set('uv',[z for q in k.u for t in q for z in t]); me.materials.append(mt); me.validate()
    ob=bpy.data.objects.new(k.ten,me); bpy.context.scene.collection.objects.link(ob); tg=sum(len(f)-2 for f in k.f); tong+=tg
    kq[k.ten]=dict(loai=k.loai,kt=[round(b-a,3) for a,b in zip(lo,hi)],tam=[round(z,3) for z in c],tg=tg)
if __name__=='__main__':
    bpy.ops.export_scene.gltf(filepath='ChiTietNha.glb',export_format='GLB',export_yup=True,export_animations=False,export_materials='EXPORT')
    json.dump(kq,open('chi_tiet.json','w'),indent=0); print(len(kq),'mô hình',tong,'tam giác'); print({a:b['tg'] for a,b in kq.items()})
