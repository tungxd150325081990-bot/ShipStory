# Vẽ 2 ảnh màu 512 px (tự vẽ hoàn toàn, không logo, không chữ):
#   chung_512.png  — lốp, vành, crom, nhôm, yên, nhựa, máy… dùng chung cho mọi xe
#   than_512.png   — lớp phủ trong suốt lên phần sơn của Lì Đòn (đường ghép, sọc, bụi, xước); chỗ trong suốt lộ màu sơn của khối
import numpy as np, math, sys
from PIL import Image, ImageDraw, ImageFilter
from xe_vung import VUNG
S = 4; N = 512*S; rng = np.random.default_rng(54)
def on(h, w, o, lap=True):     # nhiễu mịn nhiều tầng, lặp được theo chiều ngang
    r = np.zeros((h,w)); bi = 1
    for t in range(4):
        gx, gy = max(2, w//(o>>t)), max(2, h//(o>>t)+2); g = rng.random((gy,gx))
        X = np.arange(w)/w*gx; Y = np.arange(h)/h*(gy-1); x0 = X.astype(int); y0 = np.minimum(Y.astype(int),gy-2); fx = X-x0; fy = (Y-y0)[:,None]; fx = fx*fx*(3-2*fx); fy = fy*fy*(3-2*fy)
        a = g[y0][:,x0%gx]*(1-fx)+g[y0][:,(x0+1)%gx]*fx; b = g[y0+1][:,x0%gx]*(1-fx)+g[y0+1][:,(x0+1)%gx]*fx; r += (a*(1-fy)+b*fy)*bi; bi *= .5
    return r/1.875
A = np.zeros((N,N,3))
def vung(t): x,y,w,h = [q*S for q in VUNG[t]]; return slice(y,y+h), slice(x,x+w), h, w
def dat(t, a): ys,xs,h,w = vung(t); A[ys,xs] = np.clip(a,0,255)
def luoi(t): _,_,h,w = vung(t); return np.mgrid[0:h,0:w][0]/h, np.mgrid[0:h,0:w][1]/w, h, w
def mau(c, k): return np.array(c)[None,None,:]*k[:,:,None]
# LỐP: 2 hông có vòng gờ, giữa là gai chữ V
v,u,h,w = luoi('lop'); n = on(h,w,64*S); k = 1+.25*(n-.5); a = mau((40,40,42),k)
gai = (np.abs(((u*24+np.abs(v-.5)*3)%1)-.5) < .17)&(np.abs(v-.5)<.27); a[gai] *= .45
a[np.abs(v-.5)<.016] *= .4
for c in (.10,.17,.84,.91): a[np.abs(v-c)<.012] *= 1.35
a += mau((70,58,42), .28*np.clip(n*1.6-.55,0,1)*(np.abs(v-.5)<.3)); dat('lop',a)
# VÀNH crom có chân căm
v,u,h,w = luoi('vanh'); k = .72+.35*np.cos((v-.5)*7)**2; a = mau((198,202,208),k); a[(np.abs(((u*9)%1)-.5)<.05)&(np.abs(v-.5)<.14)] *= .5; a *= (1-.14*on(h,w,32*S))[:,:,None]; dat('vanh',a)
# CROM: vệt trời - chân trời - đất quanh ống (v = 0,25 là mặt trên)
v,u,h,w = luoi('crom'); t = np.sin(2*math.pi*v); k = .60+.30*np.clip(t,0,1)+.12*np.clip(-t,0,1); k -= .30*np.exp(-((t+.12)/.16)**2); k += .22*np.exp(-((t-.75)/.12)**2)
n = on(h,w,40*S); a = mau((214,219,226),k*(1-.10*n)); a = a*(1-.25*np.clip(n-.62,0,1)[:,:,None]*3)+mau((130,88,52),.6*np.clip(n-.66,0,1)*3*.5); dat('crom',a)
# NHÔM đúc
v,u,h,w = luoi('nhom'); n = on(h,w,48*S); a = mau((158,160,163),.86+.16*np.sin(2*math.pi*v)+.12*(rng.random((h,w))-.5)-.25*np.clip(n-.5,0,1)); a += mau((40,24,8),np.clip(n-.55,0,1)); dat('nhom',a)
# YÊN: v 0..0,5 = mặt trên (0 = hông phải, 0,25 = giữa, 0,5 = hông trái), 0,5..1 = đáy
v,u,h,w = luoi('yen'); n = on(h,w,56*S); da = .92+.18*(rng.random((h,w))-.5); da = np.array(Image.fromarray((da*127).astype('uint8')).filter(ImageFilter.GaussianBlur(2)))/127.; a = mau((47,46,48),da*(1+.25*(n-.5)))
t = (u*18)%1; mat = (v>.075)&(v<.425); g = .62+.55*np.sin(math.pi*t)**.6; a[mat] *= g[mat][:,None]
for c in (.065,.435): a[np.abs(v-c)<.011] = (120,118,116)
for c in (.045,.455): z=(np.abs(v-c)<.005)&(((u*90)%1)<.6); a[z] = (150,146,140)
a[v>.52] *= .55; a[mat] *= (1+.20*np.exp(-((v[mat]-.25)/.10)**2))[:,None]; dat('yen',a)
# NHỰA ĐEN
v,u,h,w = luoi('nhua'); n = on(h,w,40*S); a = mau((40,40,43),.9+.22*np.sin(2*math.pi*v)+.16*(rng.random((h,w))-.5)); a += mau((38,30,20),np.clip(n-.5,0,1)*1.1); dat('nhua',a)
# LÁ TẢN NHIỆT
v,u,h,w = luoi('canh'); t = (u*36)%1; k = np.where(t<.45,.20,.95+.25*np.sin(math.pi*(t-.45)/.55)); a = mau((132,133,135),k*(1-.2*on(h,w,40*S))); dat('canh',a)
# --- các ô vẽ tay
im = Image.fromarray(A.astype('uint8')); D = ImageDraw.Draw(im)
def o(t): x,y,w,h = [q*S for q in VUNG[t]]; return x,y,w,h
def nen(t,c): x,y,w,h = o(t); D.rectangle((x,y,x+w-1,y+h-1),fill=c)
def tron(t,r,c,cx=.5,cy=.5,vien=None,day=0): x,y,w,h = o(t); X,Y,R = x+cx*w,y+cy*h,r*w; D.ellipse((X-R,Y-R,X+R,Y+R),fill=c,outline=vien,width=day)
def oc(t,cx,cy,r=.035): tron(t,r*1.45,(70,70,72),cx,cy); tron(t,r,(196,198,202),cx,cy); tron(t,r*.45,(92,92,95),cx,cy)
# hộp xích
x,y,w,h = o('xich'); nen('xich',(38,38,41)); D.rounded_rectangle((x+14*S,y+5*S,x+w-14*S,y+h-5*S),10*S,outline=(66,66,70),width=2*S); D.line((x+60*S,y+h/2,x+w-60*S,y+h/2),fill=(26,26,28),width=3*S)
for c in (.04,.35,.65,.96):
    X,Y=x+c*w,y+h*.5; D.ellipse((X-5*S,Y-5*S,X+5*S,Y+5*S),fill=(66,66,68)); D.ellipse((X-3*S,Y-3*S,X+3*S,Y+3*S),fill=(190,192,196))
# nắp máy tròn
nen('napmay',(140,142,146)); tron('napmay',.49,(120,122,126)); tron('napmay',.46,(172,174,178)); tron('napmay',.33,(150,152,156),vien=(108,110,114),day=2*S); tron('napmay',.20,(182,184,188),vien=(112,114,118),day=2*S); tron('napmay',.07,(96,98,102))
for i in range(6): oc('napmay',.5+.40*math.cos(i*math.pi/3+.3),.5+.40*math.sin(i*math.pi/3+.3))
# đùm bánh
nen('dum',(150,152,156)); tron('dum',.49,(112,114,118)); tron('dum',.45,(170,172,176))
for i in range(12): a_=i*math.pi/6; x,y,w,h=o('dum'); D.line((x+w*(.5+.24*math.cos(a_)),y+h*(.5+.24*math.sin(a_)),x+w*(.5+.42*math.cos(a_)),y+h*(.5+.42*math.sin(a_))),fill=(126,128,132),width=3*S)
tron('dum',.22,(140,142,146),vien=(96,98,102),day=2*S); tron('dum',.11,(206,208,212)); tron('dum',.05,(84,86,90))
# mặt đèn, đèn hậu, gương
nen('den',(222,222,214)); tron('den',.48,(236,236,226))
x,y,w,h=o('den')
for i in range(-5,6): D.line((x+w*(.5+i*.085),y+h*.06,x+w*(.5+i*.085),y+h*.94),fill=(198,200,196),width=S)
tron('den',.10,(250,248,236)); nen('hau',(176,24,26)); x,y,w,h=o('hau')
for i in range(8): D.line((x,y+h*i/8,x+w,y+h*i/8),fill=(134,14,16),width=2*S)
x,y,w,h=o('guong')
for i in range(h): c=i/h; q=(168-40*c,190-40*c,212-40*c) if c<.55 else (112,118,112); D.line((x,y+i,x+w,y+i),fill=tuple(int(z) for z in q))
D.rectangle((x,y,x+w-1,y+h-1),outline=(30,30,32),width=6*S); D.polygon([(x+w*.2,y+h*.1),(x+w*.42,y+h*.1),(x+w*.22,y+h*.9),(x+w*.1,y+h*.9)],fill=(200,214,228))
# đồng hồ (không chữ số)
nen('dongho',(30,30,33)); tron('dongho',.42,(228,226,216),vien=(150,152,156),day=3*S); x,y,w,h=o('dongho')
for i in range(11): a_=math.radians(150+i*24); r0=.30 if i%2 else .27; D.line((x+w*(.5+r0*math.cos(a_)),y+h*(.5+r0*math.sin(a_)),x+w*(.5+.37*math.cos(a_)),y+h*(.5+.37*math.sin(a_))),fill=(40,40,42),width=2*S)
a_=math.radians(205); D.line((x+w*.5,y+h*.5,x+w*(.5+.31*math.cos(a_)),y+h*(.5+.31*math.sin(a_))),fill=(208,40,32),width=3*S); tron('dongho',.05,(40,40,42))
nen('xinhan',(236,142,34)); x,y,w,h=o('xinhan')
for i in range(8): D.line((x+w*i/8,y,x+w*i/8,y+h),fill=(204,110,20),width=2*S)
# hông máy
nen('may',(150,152,155)); x,y,w,h=o('may')
for i in range(1,6): D.rectangle((x+w*.12,y+h*(i/6)-2*S,x+w*.88,y+h*(i/6)+S),fill=(116,118,121)); D.line((x+w*.12,y+h*(i/6)+2*S,x+w*.88,y+h*(i/6)+2*S),fill=(180,182,185),width=S)
for c in ((.08,.1),(.92,.1),(.08,.9),(.92,.9)): oc('may',*c)
# tấm che nóng ống xả
nen('nhiet',(176,178,182)); x,y,w,h=o('nhiet')
for i in range(6): D.rounded_rectangle((x+w*(.09+i*.145),y+h*.24,x+w*(.17+i*.145),y+h*.76),4*S,fill=(70,70,72))
nen('lungbien',(34,34,37)); nen('caosu',(34,34,36)); x,y,w,h=o('caosu')
for i in range(9): D.line((x,y+h*i/9,x+w,y+h*i/9),fill=(20,20,22),width=3*S)
A = np.array(im).astype(float)
# bụi + dầu nhẹ trên các ô vẽ tay
ys = slice(328*S,N); n = on(N-328*S,N,40*S); A[ys] = A[ys]*(1-.22*np.clip(n-.45,0,1)*2)[:,:,None]+mau((62,46,30),np.clip(n-.52,0,1)*1.1)
Image.fromarray(np.clip(A,0,255).astype('uint8')).resize((512,512),Image.LANCZOS).save('chung_512.png')

# ================= LỚP PHỦ SƠN LÌ ĐÒN =================
from xe_vung import P_HONG, P_YEM, P_BUN, P_DAU, P_MAT
C = np.zeros((N,N,3)); Al = np.zeros((N,N))
def phu(m, c, al):   # đè màu c với độ đậm al (mảng) lên vùng
    al = np.clip(al,0,1)*m; tong = al+Al*(1-al); q = np.where(tong>1e-6,tong,1)[:,:,None]
    C[:] = (np.array(c)[None,None]*al[:,:,None]+C*(Al*(1-al))[:,:,None])/q; Al[:] = tong
Y,X = np.mgrid[0:N,0:N]/S
def o_vung(P): return (X>=P['x']-2)&(X<P['x']+P['w']+2)&(Y>=P['y']-2)&(Y<P['y']+P['h']+2)
def ve_net(P, ds, day, mo=0):   # nét theo toạ độ thật (a,b) của vùng
    i = Image.new('L',(N,N),0); d = ImageDraw.Draw(i); q = [((P['x']+(a-P['a0'])*P['k'])*S,(P['y']+(P['b1']-b)*P['k'])*S) for a,b in ds]; d.line(q,fill=255,width=max(1,int(day*P['k']*S)),joint='curve')
    if mo: i = i.filter(ImageFilter.GaussianBlur(mo*S))
    return np.array(i)/255.
def ve_da(P, ds, mo=0):
    i = Image.new('L',(N,N),0); d = ImageDraw.Draw(i); d.polygon([((P['x']+(a-P['a0'])*P['k'])*S,(P['y']+(P['b1']-b)*P['k'])*S) for a,b in ds],fill=255)
    if mo: i = i.filter(ImageFilter.GaussianBlur(mo*S))
    return np.array(i)/255.
def cg(p,m=12):
    P=[np.array(q,float) for q in p]; P=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]]; r=[]
    for i in range(1,len(P)-2):
        a,b,c,d=P[i-1:i+3]
        for j in range(m): t=j/m; r.append(tuple(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)))
    return r+[tuple(P[-2])]
nh = on(N,N,90*S); nm = on(N,N,24*S); moi = np.ones((N,N))
H = P_HONG; m = o_vung(H); a = H['a0']+(X-H['x'])/H['k']; b = H['b1']-(Y-H['y'])/H['k']
phu(m,(255,255,255),.13*np.exp(-((b-(2.12-.11*(a+.6)))/.09)**2)*(a<.3))          # vệt sáng dọc hông
tren = 2.30-.10*np.clip(a+1,-2,2); phu(m,(20,10,8),.5*np.clip((b-(tren-.10))/.16,0,1)*(a<.35))   # tối sát yên
# sọc kem 2 nét vuốt theo hông
s1 = cg([(-2.45,2.27),(-1.7,2.17),(-.9,2.05),(-.15,1.95),(.22,1.86)]); s2=[(p,q-.105) for p,q in s1[:-10]]
phu(moi,(30,16,14),ve_net(H,s1,.105)*.75); phu(moi,(240,226,192),ve_net(H,s1,.075)); phu(moi,(240,226,192),ve_net(H,s2,.022))
# đường ghép ốp hông, nắp bình điện, ổ khoá, ốc
for ds in (cg([(.30,2.10),(.12,1.86),(.06,1.62)]), cg([(-1.62,2.38),(-1.68,2.1),(-1.60,1.86)]), cg([(-.10,1.74),(-.55,1.75),(-1.0,1.80),(-1.02,1.70),(-.95,1.66)])):
    phu(moi,(24,10,9),ve_net(H,ds,.026)*.85); phu(moi,(255,235,225),ve_net(H,[(p+.02,q-.016) for p,q in ds],.012)*.35)
def cham(P,p,q,r,c,al=1): phu(((X-(P['x']+(p-P['a0'])*P['k']))**2+(Y-(P['y']+(P['b1']-q)*P['k']))**2)<(r*P['k'])**2,c,al*moi)
for p,q in ((-1.35,1.90),(-.22,1.70),(.95,1.72)): cham(H,p,q,.045,(40,24,22)); cham(H,p,q,.034,(200,202,206)); cham(H,p,q,.014,(90,90,92))
cham(H,-1.95,2.06,.055,(36,20,18)); cham(H,-1.95,2.06,.042,(206,208,212)); phu(moi,(40,40,42),ve_net(H,[(-1.95,2.035),(-1.95,2.085)],.014))
phu(m,(74,52,36),.55*np.clip((1.80+.16*np.clip(-a-.4,0,3)-b)/.42,0,1)*np.clip(nh*1.9-.45,0,1))      # bụi đường bám dưới
# YẾM: gân, viền, bụi
E_ = P_YEM; m = o_vung(E_); b = E_['b1']-(Y-E_['y'])/E_['k']; a = E_['a0']+(X-E_['x'])/E_['k']
phu(moi,(24,10,9),ve_net(E_,cg([(.24,2.36),(.40,2.0),(.46,1.6),(.40,1.2)]),.022)*.7); phu(moi,(255,235,225),ve_net(E_,cg([(.262,2.36),(.422,2.0),(.482,1.6),(.422,1.2)]),.012)*.35)
phu(m,(255,255,255),.12*np.exp(-((a-.60)/.05)**2)); phu(m,(74,52,36),.65*np.clip((1.75-b)/.8,0,1)*np.clip(nh*1.9-.4,0,1))
phu(m,(240,226,192),((np.abs(b-(1.02+.25*(a-.15)))<.022)&(a>.2)&(a<.52))*1.)
# CHẮN BÙN: viền + bụi 2 đầu
U = (X-P_BUN['x'])/P_BUN['w']; W = (Y-P_BUN['y'])/P_BUN['h']; m = o_vung(P_BUN)
phu(m,(24,10,9),.55*((np.abs(W-.13)<.02)|(np.abs(W-.87)<.02))); phu(m,(255,255,255),.16*np.exp(-((W-.5)/.10)**2)*np.clip(1-np.abs(U-.45)*2,0,1)); phu(m,(74,52,36),.75*np.clip((np.maximum(.22-U,U-.72))/.26,0,1)*np.clip(nh*1.9-.35,0,1))
# CHỤP ĐÈN + MẶT NẠ
Q = P_DAU; m = o_vung(Q); b = Q['b1']-(Y-Q['y'])/Q['k']
phu(moi,(24,10,9),ve_net(Q,cg([(1.38,2.80),(1.75,2.74),(2.10,2.60)]),.018)*.8); phu(m,(255,255,255),.13*np.exp(-((b-2.98)/.05)**2)); cham(Q,1.62,2.72,.028,(200,202,206))
Q = P_MAT; m = o_vung(Q); a = Q['a0']+(X-Q['x'])/Q['k']; b = Q['b1']-(Y-Q['y'])/Q['k']
phu(m,(24,10,9),.7*((np.abs(np.abs(a)-.125)<.012)&(b<2.45)))
phu(m,(74,52,36),.5*np.clip((1.8-b)/.5,0,1)*np.clip(nh*1.9-.4,0,1))
# xước sáng + mẻ sơn rải rác
i = Image.new('L',(N,N),0); d = ImageDraw.Draw(i)
for _ in range(70):
    x,y = rng.random(2)*[N,480*S]; g = rng.normal(0,.35); L = rng.uniform(4,22)*S; d.line((x,y,x+L*math.cos(g),y+L*math.sin(g)),fill=int(rng.uniform(60,150)),width=int(rng.uniform(1,2.4)))
phu(moi,(255,240,232),np.array(i)/255.*.6); phu(moi,(64,58,56),np.clip(nm-.80,0,1)*7*(nh>.5)*.6)
kq = np.dstack([C,Al*255]); im = Image.fromarray(np.clip(kq,0,255).astype('uint8'),'RGBA')
# màu ở vùng trong suốt = màu gần nhất để không viền đen khi thu nhỏ
pm = np.array(im).astype(float); al = pm[:,:,3:]/255; pm[:,:,:3] *= al; g = pm.reshape(512,S,512,S,4).mean((1,3)); al = g[:,:,3:]/255; g[:,:,:3] = np.where(al>1e-3,g[:,:,:3]/np.maximum(al,1e-3),(200,190,180))
Image.fromarray(np.clip(g,0,255).astype('uint8'),'RGBA').save('than_512.png')
