# Lớp phủ sơn dùng chung cho 5 xe đạp (dap_512.png, tự vẽ, không logo, không chữ). Chỗ trong suốt lộ màu sơn của khối Than.
# Mỗi dải: u chạy dọc ống, v vòng quanh ống (v=0,25 là mặt trên).
import numpy as np, math
from PIL import Image, ImageDraw, ImageFilter
from xe_dap_vung import SON
S=3; N=512*S; rng=np.random.default_rng(7)
def nhieu(h,w,o):
    r=np.zeros((h,w)); b=1.
    for t in range(4):
        q=max(2,int(o)>>t); g=rng.random((max(2,h//q+2),max(2,w//q))); g=np.hstack([g,g[:,:1]])
        r+=np.array(Image.fromarray((g*255).astype('uint8')).resize((w,h),Image.BICUBIC))/255.*b; b*=.5
    return r/1.875
C=np.zeros((N,N,3)); A=np.zeros((N,N))
class O:
    def __init__(s,t):
        x,y,w,h=[q*S for q in SON[t]]; s.k=(slice(y,y+h),slice(x,x+w)); s.v,s.u=np.mgrid[0:h,0:w].astype(float); s.v/=h; s.u/=w; s.h,s.w=h,w; s.n=nhieu(h,w,60*S/2); s.m=nhieu(h,w,10*S)
    def p(s,c,al):
        al=np.clip(al*np.ones((s.h,s.w)),0,1); a0=A[s.k]; t=al+a0*(1-al); q=np.where(t>1e-6,t,1)[...,None]
        C[s.k]=(np.array(c,float)*al[...,None]+C[s.k]*(a0*(1-al))[...,None])/q; A[s.k]=t
    def sang(s,k=.16): s.p((255,255,255),k*np.exp(-((s.v-.25)/.09)**2)); s.p((0,0,0),k*1.1*np.exp(-((s.v-.75)/.18)**2))
    def bui(s,k=.45): s.p((92,72,50),k*np.clip(s.n*1.9-.75,0,1)*(.4+.6*np.exp(-((s.v-.75)/.22)**2)))
    def ri(s,k=.8): s.p((112,58,28),k*np.clip((s.m-.66)*7,0,1)*(s.n>.42)); s.p((60,36,24),k*.7*np.clip((s.m-.74)*8,0,1))
    def xuoc(s,k,c=(235,232,224)):
        i=Image.new('L',(s.w,s.h),0); d=ImageDraw.Draw(i)
        for _ in range(k):
            x,y=rng.random()*s.w,rng.random()*s.h; L=rng.uniform(4,16)*S; g=rng.normal(0,.3); d.line((x,y,x+L*math.cos(g),y+L*math.sin(g)),fill=int(rng.uniform(60,170)),width=1+int(rng.random()*1.6))
        s.p(c,np.array(i)/255.)
    def vach(s,v0,d,c,al=1): s.p(c,al*(np.abs(s.v-v0)<d/2))
    def dai(s,u0,u1,c,al=1): s.p(c,al*((s.u>u0)&(s.u<u1)))
# sơn cũ của bố: bạc màu, rỉ, xước, khoang kem 2 đầu ống
o=O('scu'); o.p((214,206,180),.22*np.clip(o.n*1.7-.5,0,1)); o.sang(.13)
for a in (.10,.60): o.dai(a,a+.075,(232,222,190),.95); o.dai(a-.008,a,(60,40,30),.8); o.dai(a+.075,a+.083,(60,40,30),.8)
o.ri(.9); o.xuoc(60); o.bui(.5)
# sơn mới bóng, chỉ trắng mảnh
o=O('smoi'); o.sang(.24); [o.vach(c,.05,(255,255,255),.9) for c in (.03,.47)]; [o.dai(a,a+.03,(255,255,255),.92) for a in (.14,.18,.64,.68)]; o.bui(.16)
# sơn cổ: 2 chỉ vàng + khoang vàng
o=O('sco'); o.sang(.15); [o.vach(c,.035,(206,168,84),.95) for c in (.02,.12,.38,.48)]
for a in (.08,.115,.58,.615): o.dai(a,a+.018,(206,168,84),.95)
o.ri(.45); o.xuoc(24,(190,184,168)); o.bui(.4)
# địa hình: mảng đen chéo + chỉ trắng, bùn
o=O('soff'); o.sang(.18); q=(o.u*2+o.v*.35)%1; o.p((30,30,33),.96*((q>.42)&(q<.72))); o.p((240,240,236),.95*((q>.735)&(q<.765))); o.p((30,30,33),.96*((q>.78)&(q<.81))); o.xuoc(30); o.p((96,72,46),.85*np.clip((o.m-.56)*5,0,1)*(o.n>.40)); o.bui(.5)
# xe điện: mặt trơn, dải trắng + vạch xanh nhạt, đường ghép nắp
o=O('spin'); o.sang(.26); [o.vach(c,.10,(244,247,250),.95) for c in (.03,.47)]; [o.vach(c,.018,(24,30,38),.7) for c in (.11,.39)]; [o.dai(a,a+.006,(24,30,38),.65) for a in (.30,.72)]; o.bui(.14)
# chắn bùn: v theo bề ngang hồ sơ
def bun(t,bui,vien=None):
    o=O(t); o.p((255,255,255),.20*np.exp(-((o.v-.25)/.07)**2)); 
    if vien: [o.vach(c,.05,vien,.95) for c in (.07,.43)]
    o.p((86,66,44),bui*np.clip((np.abs(o.u-.5)-.22)/.28,0,1)*np.clip(o.n*2-.4,0,1)); return o
o=bun('bcu',.85); o.p((214,206,180),.18*np.clip(o.n*1.7-.5,0,1)); o.ri(.9); o.xuoc(40)
o=bun('bmoi',.35,(255,255,255)); o=bun('bco',.6,(206,168,84)); o.ri(.4)
# giỏ mây (đục hoàn toàn)
o=O('gio'); a=(np.sin(o.u*math.pi*30)*np.sin(o.v*math.pi*14)); o.p((196,160,108),1); o.p((120,86,48),.75*(a>.15)); o.p((74,50,26),.85*((np.abs(np.sin(o.u*math.pi*30))<.16)|(np.abs(np.sin(o.v*math.pi*14))<.16))); o.p((228,200,150),.4*(a<-.6)); o.p((92,62,34),(o.v<.07)|(o.v>.93))
# hộp che xích
o=O('hxich'); o.p((255,255,255),.14*np.exp(-((o.v-.2)/.08)**2)); d=np.minimum(np.minimum(o.u*2.2,(1-o.u)*2.2),np.minimum(o.v,1-o.v)); o.p((206,168,84),.95*(np.abs(d-.13)<.022)); o.ri(.5); o.xuoc(20); o.p((86,66,44),.6*np.clip((o.v-.55)*2,0,1)*np.clip(o.n*2-.5,0,1))
o=O('pin'); o.p((34,36,40),1); o.p((62,66,72),.9*((np.abs(o.v-.5)<.36)&(np.abs(o.u-.5)<.42))); o.p((34,36,40),.9*((np.abs(o.v-.5)<.31)&(np.abs(o.u-.5)<.39))); o.p((90,220,150),(np.abs(o.v-.24)<.045)&(np.abs(o.u-.5)<.20)&((o.u*24%1)<.7)); o.p((206,208,212),(np.hypot((o.u-.5)*o.w,(o.v-.74)*o.h)<4.5*S))
im=np.dstack([C,A*255]); al=im[...,3:]/255; im[...,:3]*=al; g=im.reshape(512,S,512,S,4).mean((1,3)); al=g[...,3:]/255; g[...,:3]=np.where(al>1e-3,g[...,:3]/np.maximum(al,1e-3),(200,195,185))
Image.fromarray(np.clip(g,0,255).astype('uint8'),'RGBA').save('dap_512.png')
nen=Image.new('RGBA',(512,512),(60,140,90,255)); nen.alpha_composite(Image.open('dap_512.png')); nen.convert('RGB').save('xem_dap.png')
