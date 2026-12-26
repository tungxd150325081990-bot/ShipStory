# anh.py — sinh ảnh bề mặt cho bộ chi tiết mặt tiền nhà phố cổ (ShipStory). Chạy: python3 anh.py
import numpy as np, math
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
R=np.random.default_rng(7)
def nhieu(h,w,o,seed,tile=True):
    """nhiễu mềm lặp được: o = số ô theo (dọc, ngang)"""
    r=np.random.default_rng(seed); g=r.random(o); 
    y=np.arange(h)/h*o[0]; x=np.arange(w)/w*o[1]
    return nd.map_coordinates(g,np.meshgrid(y,x,indexing='ij'),order=3,mode='grid-wrap').astype(np.float32)
def fbm(h,w,o,seed,n=4):
    s=0;a=1;t=0
    for i in range(n):
        s=s+a*nhieu(h,w,(min(o[0]*2**i,h),min(o[1]*2**i,w)),seed+i); t+=a; a*=.55
    s=s/t; return np.clip((s-.5)*1.6+.5,0,1)
def chay(h,w,seed,dai=.5,day=60):
    """vệt nước mưa chảy từ mép trên xuống"""
    r=np.random.default_rng(seed); a=np.zeros((h,w),np.float32)
    for _ in range(day):
        x=r.integers(0,w); l=int(h*dai*r.uniform(.25,1)); b=r.uniform(.6,2.6)*w/512+.6; d=r.uniform(.25,1)
        xs=np.arange(-9,10); g=np.exp(-(xs/b)**2/2)
        v=d*(1-np.linspace(0,1,l))**1.3
        cot=(x+xs)%w; a[:l,cot]=np.maximum(a[:l,cot],np.outer(v,g))
    return nd.gaussian_filter(a,(3,.7),mode=('nearest','wrap'))
def phap_tuyen(H,m=2.,wrap=True):
    md='wrap' if wrap else 'nearest'
    gx=nd.sobel(H,1,mode=md)/8*m; gy=nd.sobel(H,0,mode=md)/8*m
    n=np.stack([-gx,gy,np.ones_like(H)],-1); n/=np.linalg.norm(n,axis=-1,keepdims=True)   # OpenGL (Y lên)
    return (n*127.5+127.5).astype(np.uint8)
def luu(a,p,mode=None): Image.fromarray(np.clip(a,0,255).astype(np.uint8),mode).save(p)

# ================= 1. TƯỜNG VÔI CŨ (MaterialVariant, lặp vô tận, nhân màu sơn của nhà) =================
def tuong():
    n=1024
    loang=fbm(n,n,(3,3),1,5); min_=fbm(n,n,(24,24),9,4); to=fbm(n,n,(6,6),21,5)
    c=np.ones((n,n),np.float32)*.93
    c-= .15*np.clip((loang-.5)*2.4,0,1)       # mảng xỉn
    c+= .05*np.clip((.45-loang)*2.4,0,1)
    c-= .05*(min_-.5)
    rgb=np.stack([c*1.0,c*.985,c*.95],-1)
    # mảng vữa bong: lộ lớp xi măng xám + viền tối
    b=to+.25*(min_-.5); m=np.clip((b-.86)*22,0,1); vien=np.clip((b-.825)*26,0,1)-m
    xm=np.stack([.70-.1*min_,.68-.1*min_,.64-.1*min_],-1)
    rgb=rgb*(1-m[...,None])+xm*m[...,None]; rgb*=(1-.16*vien)[...,None]
    # nứt chân chim
    r=np.random.default_rng(5); im=Image.new('L',(n,n),0); d=ImageDraw.Draw(im)
    for _ in range(9):
        x,y=r.random(2)*n; a=r.random()*6.28
        for _ in range(r.integers(14,40)):
            a+=r.normal()*.33; x2,y2=x+math.cos(a)*9,y+math.sin(a)*9
            for ox in(-n,0,n):
                for oy in(-n,0,n): d.line((x+ox,y+oy,x2+ox,y2+oy),fill=150,width=1)
            x,y=x2,y2
    nut=nd.gaussian_filter(np.asarray(im,np.float32)/255,.7,mode='wrap'); rgb*=(1-.55*nut)[...,None]
    # rêu ẩm nhẹ
    re=np.clip((fbm(n,n,(4,4),55,5)-.66)*4,0,1)*(.4+.6*min_); rgb=rgb*(1-.22*re[...,None])+np.array([.50,.55,.42])*.22*re[...,None]
    H=.35*min_+.5*loang-1.6*m-1.2*nut
    luu(rgb*255,'tuong_mau.png'); Image.fromarray(phap_tuyen(H*6,.9)).resize((512,512),1).save('tuong_phap.png')
    luu((.86+.1*m)*255+8*(min_-.5),'tuong_nham.png')
# ================= 2. TƯỜNG HỒI: vữa xi măng trần loang nước mưa (Texture dán 2 bên hông) =================
def hoi():
    n=512; a=fbm(n,n,(4,4),71,5); b=fbm(n,n,(20,20),77,4); v=nhieu(n,n,(2,22),83)*.6+nhieu(n,n,(3,60),84)*.4
    c=.60-.13*np.clip((a-.45)*2,0,1)-.05*(b-.5)-.13*np.clip((v-.5)*2.4,0,1)*a
    yy=np.arange(n)[:,None]
    c=c-.035*(np.abs((yy%128)-2)<1.6)          # vết ngăn các đợt trát
    rgb=np.stack([c*1.03,c*1.0,c*.94],-1); re=np.clip((fbm(n,n,(3,5),91,4)-.62)*3.5,0,1)[...,None]
    rgb=rgb*(1-.4*re)+np.array([.33,.36,.27])*.4*re
    luu(rgb*255,'hoi.png')
# ================= 3. VẾT BẨN PHỦ MẶT TIỀN (Decal trong suốt, 3 kiểu) =================
def vet(i,rong=1.0):
    n=512; s=100*i
    v=chay(n,n,s+1,.5,60)*.8; v=np.maximum(v,chay(n,n,s+2,.16,90)*.75)
    dinh=np.clip(1-np.arange(n)/70,0,1)[:,None]**1.4*(.45+.55*fbm(n,n,(4,10),s+3)); mep=np.clip(1-np.minimum(np.arange(n),n-1-np.arange(n))/26,0,1)[None,:]*.35*fbm(n,n,(10,3),s+5)
    chan=np.clip((np.arange(n)-n+60)/60,0,1)[:,None]*.45*fbm(n,n,(5,12),s+4)
    a=1-(1-v)*(1-dinh*.8)*(1-mep)*(1-chan); a*=.35+.65*fbm(n,n,(5,5),s+8); a=np.clip(a*1.0*rong,0,.85)
    mau=np.stack([np.full((n,n),.20),np.full((n,n),.20),np.full((n,n),.16)],-1)
    re=np.clip((fbm(n,n,(6,6),s+6)-.5)*3,0,1)[...,None]; mau=mau*(1-.5*re)+np.array([.20,.26,.14])*.5*re
    # vữa bong lộ gạch đỏ / xi măng
    b=fbm(n,n,(5,5),s+30,5); m=np.clip((b-(.875 if i!=2 else .82))*26,0,1); vi=np.clip((b-(.84 if i!=2 else .785))*26,0,1)
    yy,xx=np.mgrid[0:n,0:n]; h=yy//13; mach=((yy%13)<2)|(((xx+(h%2)*15)%30)<2)
    ga=np.where(mach[...,None],np.array([.62,.58,.52]),np.array([.66,.36,.26])*(.85+.3*nhieu(n,n,(40,17),s+40)[...,None]))
    xm=np.array([.60,.58,.54])*(.9+.2*fbm(n,n,(20,20),s+41)[...,None])
    if i==3: m=m*0; vi=vi*0   # kiểu 3: chỉ có vết mưa, không bong
    trong=np.clip((b-(.925 if i!=2 else .87))*30,0,1)[...,None]; vua=xm*(1-trong)+ga*trong
    A=np.maximum(a,vi*.95); mau=mau*(1-m[...,None])+vua*m[...,None]; bong=(vi-m)[...,None]; mau=mau*(1-bong)+np.array([.36,.33,.28])*bong
    luu(np.dstack([mau*255,A*255]),f'vet{i}.png','RGBA')

# ================= 4. ẢNH CHUNG KHỐI ĐẶC (alpha = lớp phủ, chỗ trong suốt lộ màu của khối) =================
N=1024
C=np.zeros((N,N,3),np.float32); A=np.ones((N,N),np.float32); H=np.zeros((N,N),np.float32); G=np.full((N,N),.8,np.float32) # G = độ nhám
VUNG={'tuong':(0,0,1024,64),'betong':(0,64,1024,64),'ngoi':(0,128,1024,192),'contien':(0,320,1024,160),
 'chop':(0,480,144,384),'kinhgo':(144,480,144,384),'nhom':(288,480,320,384),'cucnong':(608,480,160,128),'cnben':(768,480,80,128),'cntren':(848,480,80,128),
 'congto':(928,480,96,128),'ton':(608,608,256,128),'bat':(864,608,160,128),'go':(608,736,128,128),'sat':(736,736,64,64),'inox':(736,800,128,64),'ongnhua':(800,736,64,64),
 'hoi':(864,736,160,128),'vom':(768,864,256,160),'phao':(0,864,512,96),'toi':(512,864,128,96),'nhatuong':(0,960,512,64),'chao':(640,864,128,160)}
def o(t): x,y,w,h=VUNG[t]; return (slice(y,y+h),slice(x,x+w)),h,w
def dat(t,c,a=1.,hh=None,g=None):
    s,h,w=o(t); c=np.asarray(c,np.float32); C[s]=c if c.ndim==3 else np.broadcast_to(c,(h,w,3)); A[s]=a
    if hh is not None: H[s]=hh
    if g is not None: G[s]=g
def bong(h,w,hh,k=2.2):
    """bóng đổ nướng sẵn từ độ cao: >0 sáng, <0 tối"""
    gy=nd.sobel(hh,0,mode='nearest')/8*k; ao=nd.gaussian_filter(hh,5,mode='nearest')-hh
    return np.clip(gy*1.1-np.clip(ao,0,1)*.9,-1,1)
def phu(s,ban=None):
    """bóng (sáng/tối) → lớp phủ đen/trắng bán trong suốt; ban = độ bẩn 0..1"""
    den=np.clip(-s,0,1); tr=np.clip(s,0,1)*.6
    if ban is not None: den=1-(1-den)*(1-ban)
    a=np.maximum(den,tr); c=np.where((den>=tr)[...,None],np.array([.10,.09,.07]),np.array([1.,.99,.95])); return c,np.clip(a,0,.93)
def atlas():
    # gờ tường (tô màu tường) + bẩn
    s,h,w=o('tuong'); b=.10+.40*chay(h,w,3,1.,150)+.25*np.clip(fbm(h,w,(2,20),4)-.4,0,1); c,a=phu(np.zeros((h,w)),b); dat('tuong',c,a,fbm(h,w,(6,90),5)*.2)
    s,h,w=o('nhatuong'); b=.05+.18*fbm(h,w,(3,16),14); c,a=phu(np.zeros((h,w)),b); dat('nhatuong',c,a)
    # bê tông mép sàn ban công
    s,h,w=o('betong'); f=fbm(h,w,(3,40),11); v=chay(h,w,12,1.,170); c=(.70-.10*f-.33*v)[...,None]*np.array([1,.985,.94]); re=np.clip(fbm(h,w,(2,14),19)-.55,0,1)[...,None]*1.3; c=c*(1-re)+np.array([.32,.35,.25])*re; dat('betong',c,1,f*.4)
    # ngói ta: hàng vảy so le
    s,h,w=o('ngoi'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); tw,th=32,24; hh=np.zeros((h,w),np.float32); cc=np.zeros((h,w,3),np.float32)
    r=np.random.default_rng(31)
    for k in range(-1,h//th+2):
        for i in range(-1,w//tw+1):
            cx=(i+.5+(k%2)*.5)*tw; y1=(k+1)*th   # đuôi ngói tròn ở y1
            u=(xx-cx+w/2)%w-w/2; inb=(np.abs(u)<tw/2-.6)&(yy<y1-np.maximum(0,(np.abs(u)/(tw/2))**2.4*9))&(yy>=y1-2*th)
            dd=np.clip((yy-(y1-2*th))/(2*th),0,1); z=k*.0+.35+.65*dd-.18*(u/(tw/2))**2
            m=inb&(True)
            if (k>=0): pass
            col=np.array([.56,.28,.19])*r.uniform(.70,1.12)*np.array([1,r.uniform(.93,1.10),r.uniform(.9,1.1)])
            hh[m]=z[m]; cc[m]=col
    # vẽ lại theo thứ tự từ dưới lên: hàng trên đè hàng dưới
    hh[:]=0
    for k in range(h//th+1,-2,-1):
        for i in range(-1,w//tw+1):
            cx=(i+.5+(k%2)*.5)*tw; y1=(k+1)*th; u=(xx-cx+w/2)%w-w/2
            m=(np.abs(u)<tw/2-.4)&(yy<y1-np.abs(u/(tw/2))**2.4*9)&(yy>=y1-2*th)
            dd=np.clip((yy-(y1-2*th))/(2*th),0,1); z=.35+.65*dd-.18*(u/(tw/2))**2
            rr=np.random.default_rng((k%(h//th))*100+i%(w//tw)); col=np.array([.52,.29,.215])*rr.uniform(.66,1.12)*np.array([1,rr.uniform(.93,1.12),rr.uniform(.9,1.15)])
            hh[m]=z[m]; cc[m]=col
    sh=np.clip(nd.maximum_filter(np.roll(hh,3,0),3)-hh,0,1); cc*=(1-.62*np.clip(sh*2.2,0,1))[...,None]; cc*=(.86+.22*hh)[...,None]
    f=fbm(h,w,(3,16),33,5); cc*=(1-.30*np.clip((f-.45)*2,0,1))[...,None]; re=np.clip((fbm(h,w,(4,20),39,4)-.56)*4,0,1)[...,None]*.55; cc=cc*(1-re)+np.array([.27,.30,.19])*re
    dat('ngoi',cc,1,hh*3,.85)
    # lan can con tiện (tô màu tường, khe tối)
    s,h,w=o('contien'); per=51.2; yy,xx=np.mgrid[0:h,0:w].astype(np.float32); u=((xx/per)%1-.5)*per; t=yy/h
    prof=np.interp(t,[0,.12,.16,.22,.30,.42,.60,.72,.80,.84,.90,1],[60,60,13,10,8,13,19,15,9,14,60,60]); tr=np.abs(u)<prof/1.0*.98
    dam=(t<.13)|(t>.88); hh=np.where(dam,1.,np.where(tr,.95*np.sqrt(np.clip(1-(u/np.maximum(prof,1))**2,0,1)),0))
    sh=np.where(dam|tr,-.55*np.clip(.62-hh,0,1),-.88)+.1*np.where(tr&~dam,-(u/np.maximum(prof,1))*.0,0); sh-=.35*((t>.13)&(t<.2)); ban=.10+.3*chay(h,w,43,1.,130); c,a=phu(sh,ban); dat('contien',c,a,hh*6)
    # cánh cửa chớp: khung + 3 ô lá sách (tô màu sơn cửa)
    s,h,w=o('chop'); hh=np.ones((h,w),np.float32); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); sh=np.zeros((h,w),np.float32)
    for y0,y1 in((16,122),(136,256),(270,366)):
        q=(yy>=y0)&(yy<y1)&(xx>=18)&(xx<w-18); p=((yy-y0)%11)/11; hh[q]=(.25+.6*p)[q]; sh[q]=np.where(p<.22,-.62,-.22+.34*p)[q]
        vien=((np.abs(yy-y0)<2)|(np.abs(yy-y1)<2))&(xx>=16)&(xx<w-16)|((np.abs(xx-17)<2)|(np.abs(xx-w+17)<2))&(yy>=y0)&(yy<y1); sh[vien]=-.45
    sh[(xx<3)|(xx>w-4)|(yy<3)|(yy>h-4)]=-.5
    f=fbm(h,w,(20,6),51,4); xo=np.clip((fbm(h,w,(14,8),57,5)-.74)*6,0,1); ban=.12*f+.22*np.clip((yy-300)/84,0,1)*f; c,a=phu(sh,ban)
    c=c*(1-xo[...,None])+np.array([.62,.55,.44])*xo[...,None]; a=np.maximum(a,.75*xo*(sh>-.5)); dat('chop',c,a,hh*4,.7)
    # cánh cửa kính gỗ: khung tô màu, kính tối có rèm
    def kinh(h,w,seed,rem=.5):
        yy,xx=np.mgrid[0:h,0:w].astype(np.float32); t=yy/h; b=np.stack([.13+.10*(1-t),.18+.13*(1-t),.21+.15*(1-t)],-1)
        ch=np.clip(1-np.abs(((xx+yy*.6)/w*1.1+seed*.37)%1.3-.45)/.13,0,1)*.11; b+=ch[...,None]*np.array([.8,.95,1])
        if rem>0:
            nep=.5+.5*np.sin(xx/w*math.pi*2*7+2*np.sin(xx/w*9)); m=(xx<w*rem*.55)|(xx>w*(1-rem*.35)); re=np.array([.62,.58,.48])*(.42+.4*nep)[...,None]; b=np.where(m[...,None],b*.30+re*.70,b)
        return b
    s,h,w=o('kinhgo'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); k=(xx>=16)&(xx<w-16)&(((yy>=14)&(yy<92))|((yy>=102)&(yy<180))|((yy>=190)&(yy<268)))
    sh=np.zeros((h,w)); pa=(xx>=22)&(xx<w-22)&(yy>=286)&(yy<364); sh[pa]=-.12; v=nd.binary_dilation(pa,iterations=3)&~pa; sh[v]=-.45; vk=nd.binary_dilation(k,iterations=2)&~k; sh[vk]=-.5; sh[(xx<3)|(xx>w-4)]=-.55
    c,a=phu(sh,.12*fbm(h,w,(20,6),61)); c=np.where(k[...,None],kinh(h,w,1,.8),c); a=np.where(k,1,a); dat('kinhgo',c,a,np.where(k,0,1.)*4,np.where(k,.18,.7))
    # cửa nhôm kính 4 cánh
    s,h,w=o('nhom'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); cw=w/4; ux=xx%cw; k=(ux>=6)&(ux<cw-6)&(((yy>=10)&(yy<84))|((yy>=96)&(yy<250))|((yy>=258)&(yy<h-10))); sh=np.zeros((h,w)); vk=nd.binary_dilation(k,iterations=2)&~k; sh[vk]=-.4; sh[(ux<1.5)]=-.6
    kk=np.concatenate([kinh(h,80,i,[.9,.0,.35,1.6][i]) for i in range(4)],1); c,a=phu(sh,.06*fbm(h,w,(20,16),63)); c=np.where(k[...,None],kk,c); a=np.where(k,1,a); dat('nhom',c,a,np.where(k,0,1.)*3,np.where(k,.15,.45))
    # cục nóng
    s,h,w=o('cucnong'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); c=np.ones((h,w,1))*np.array([.84,.84,.80]); r=np.hypot(xx-58,yy-64); q=r<48; vong=(np.abs((r%6)-3)<1.1)|(np.abs(np.sin(np.arctan2(yy-64,xx-58)*8))<.10); c[q]=np.where(vong[q][:,None],.70,.13)
    ang=np.arctan2(yy-64,xx-58); canh=q&(np.sin(ang*3+r*.05)>.2)&~vong; c[canh]=.27; c[(r>=48)&(r<51)]=.5; khe=(xx>120)&(xx<150)&(yy>16)&(yy<104)&((yy%8)<3); c[khe]=.35; c[(xx<2)|(yy<2)|(xx>w-3)|(yy>h-3)]=.55
    g=(chay(h,w,71,1.,14)*.5+.25*fbm(h,w,(5,6),72))[...,None]; c=c*(1-g)+np.array([.38,.27,.16])*g; dat('cucnong',c,1,None,.6)
    s,h,w=o('cnben'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); c=np.ones((h,w,1))*np.array([.80,.80,.76]); c[(yy%7<3)&(yy>20)&(yy<108)&(xx>14)&(xx<66)]=.42; g=.35*fbm(h,w,(5,4),74)[...,None]; c=c*(1-g)+np.array([.38,.28,.18])*g; dat('cnben',c)
    s,h,w=o('cntren'); g=.55*fbm(h,w,(6,4),75)[...,None]; dat('cntren',np.array([.80,.80,.75])*(1-g)+np.array([.30,.29,.24])*g)
    # hộp công tơ
    s,h,w=o('congto'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); c=np.ones((h,w,1))*np.array([.62,.64,.63]); 
    for a0 in(4,51):
        q=(xx>=a0)&(xx<a0+41)&(yy>=8)&(yy<86); c[q]=np.array([.30,.33,.35]); r=np.hypot(xx-a0-20,yy-34); c[r<15]=.82; q=(np.abs(xx-a0-20)<11)&(np.abs(yy-34)<4); c[q]=.12; c[(np.abs(xx-a0-20)<9)&(np.abs(yy-66)<6)]=np.array([.75,.18,.14])
    c[(yy>96)&(yy<104)]=.3; c[(yy>104)&(((xx//6)%3)==1)]=.1; g=.4*fbm(h,w,(5,5),76)[...,None]; c=c*(1-g)+np.array([.32,.25,.17])*g; dat('congto',c)
    # tôn sóng (tô màu) + gỉ
    s,h,w=o('ton'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); so=.5+.5*np.sin(xx/w*2*math.pi*16); sh=-.42*(1-so)+.10*so; gi=np.clip((fbm(h,w,(4,6),81,5)-.55)*4,0,1)*(.4+.6*yy/h); c,a=phu(sh,.12*fbm(h,w,(4,4),82)); c=c*(1-gi[...,None])+np.array([.42,.22,.12])*(.7+.4*so)[...,None]*gi[...,None]; a=np.maximum(a,gi*.92); dat('ton',c,a,so*4,.55)
    # bạt kẻ sọc: sọc trắng / sọc theo màu khối
    s,h,w=o('bat'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); tr=((xx//16)%2)==0; g=.10+.30*fbm(h,w,(4,4),85)*(yy/h)+.2*chay(h,w,86,1.,16); c=np.where(tr[...,None],np.array([.90,.88,.82])*(1-g)[...,None]+np.array([.25,.23,.18])*g[...,None],np.array([.10,.09,.07])); a=np.where(tr,1,g); dat('bat',c,a,None,.9)
    s,h,w=o('go'); f=fbm(h,w,(40,3),87,4); c=np.array([.36,.22,.13])*(.65+.6*f)[...,None]; dat('go',c,1,f)
    s,h,w=o('sat'); f=fbm(h,w,(8,8),88); gi=np.clip((f-.55)*3,0,1)[...,None]; dat('sat',np.array([.13,.14,.14])*(1-gi)+np.array([.33,.18,.10])*gi,1,None,.6)
    s,h,w=o('inox'); yy=np.arange(h)[:,None]/h; b=np.interp(yy,[0,.15,.3,.45,.62,.8,1],[.55,.92,.70,.80,.52,.36,.5])*np.ones((1,w)); xx=np.arange(w)[None,:]; b=b*np.where((xx%32)<3,.75,1); b=b-.12*fbm(h,w,(4,6),89); dat('inox',b[...,None]*np.array([.96,.98,1.]),1,None,.3)
    s,h,w=o('ongnhua'); b=np.interp(np.arange(w)/w,[0,.3,.6,1],[.50,.74,.66,.45])[None,:]*np.ones((h,1)); g=.35*fbm(h,w,(5,3),90); dat('ongnhua',((b*(1-g)+.25*g))[...,None]*np.array([1,.99,.94]))
    # tường hồi / bờ nóc trát vữa cũ
    s,h,w=o('hoi'); f=fbm(h,w,(4,5),92,5); v=chay(h,w,93,1.,26); c=(.66-.22*f-.25*v)[...,None]*np.array([1,.97,.89]); re=np.clip((fbm(h,w,(5,5),94)-.5)*3,0,1)[...,None]*.5; dat('hoi',c*(1-re)+np.array([.25,.28,.18])*re,1,f)
    # ô thoáng vòm hình quạt (khung tô màu)
    s,h,w=o('vom'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); r=np.hypot((xx-w/2)/(w/2),(h-yy)/h); an=np.arctan2((h-yy)/h,(xx-w/2)/(w/2)); k=(r<.90)&(r>.30)&(np.abs(((an/math.pi*5)%1)-.5)<.44)|(r<.22); sh=np.where(nd.binary_dilation(k,iterations=2)&~k,-.45,0.); c,a=phu(sh,.05*fbm(h,w,(8,8),95)); g=kinh(h,w,2,0); c=np.where(k[...,None],g*1.1,c); a=np.where(k,1,a); dat('vom',c,a,np.where(k,0,1.)*3,np.where(k,.2,.7))
    # phào chỉ: 3 nấc bóng đổ
    s,h,w=o('phao'); t=np.arange(h)/h; b=np.interp(t,[0,.06,.10,.34,.38,.46,.70,.74,.86,1],[.25,.2,-.05,-.05,-.45,-.1,-.1,-.5,-.15,-.3])[:,None]*np.ones((1,w)); ban=.08+.30*chay(h,w,96,1.,80)+.2*np.clip(fbm(h,w,(3,16),97)-.5,0,1); c,a=phu(b,ban); dat('phao',c,a)
    dat('toi',np.array([.07,.065,.06]),1)
    s,h,w=o('chao'); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); r=np.hypot((xx-w/2)/(w/2),(yy-h/2)/(h/2)); c=(.80-.18*r-.15*fbm(h,w,(5,4),98))[...,None]*np.array([1,1,.97]); dat('chao',c)
    im=np.dstack([C*255,A*255]); luu(im,'chung_mau.png','RGBA')
    # pháp tuyến tính riêng từng vùng để không lem
    Nn=np.zeros((N,N,3),np.uint8); Nn[...]=(128,128,255)
    for t in VUNG: s,h,w=o(t); Nn[s]=phap_tuyen(H[s],1.6,t in('tuong','betong','ngoi','contien','ton'))
    Image.fromarray(Nn).save('chung_phap.png'); Image.fromarray((G*255).astype(np.uint8)).resize((512,512),1).save('chung_nham.png')
    print('tỉ lệ',im.shape)

# ================= 5. ẢNH TRONG SUỐT: hoa sắt, cây lá, quần áo =================
VT={'sata':(0,0,1024,160),'satb':(0,160,1024,160),'satc':(0,320,1024,160),'luoi':(0,480,1024,160),
 'giay':(0,640,256,192),'la':(256,640,256,192),'ru':(512,640,256,192),'luoiho':(768,640,256,192),
 **{f'ao{i}':(i*128,832,128,192) for i in range(6)},'dat':(768,832,128,96),'men':(896,832,128,96),'xop':(768,928,128,96),'dats':(896,928,128,96)}
def trong():
    S=4; im=Image.new('RGBA',(N,N),(0,0,0,0))
    def ve(t,f):
        x,y,w,h=VT[t]; q=Image.new('RGBA',(w*S,h*S),(0,0,0,0)); f(ImageDraw.Draw(q),w*S,h*S); a=np.asarray(q,np.float32)/255; a=np.dstack([a[...,:3]*a[...,3:],a[...,3]]); a=a.reshape(h,S,w,S,4).mean((1,3)); rgb=a[...,:3]/np.maximum(a[...,3:],1e-4)
        # lan màu ra chỗ trong suốt để mép không bị viền trắng
        idx=nd.distance_transform_edt(a[...,3]<.35,return_distances=False,return_indices=True); rgb=rgb[idx[0],idx[1]]; out=np.dstack([rgb*255,a[...,3]*255]); im.paste(Image.fromarray(np.clip(out,0,255).astype(np.uint8),'RGBA'),(x,y))
    sat=(34,38,38,255); sang=(70,76,74,255)
    def thanh(d,x0,y0,x1,y1,b): d.rectangle((x0,y0,x1,y1),fill=sat); d.rectangle((x0,y0,x0+max(1,b),y1),fill=sang)
    def cung(d,cx,cy,r,a0,a1,b): d.arc((cx-r,cy-r,cx+r,cy+r),a0,a1,fill=sat,width=b)
    def xoan(d,cx,cy,r,chieu,b,doc=1):
        P=[]
        for i in range(60):
            t=i/59; a=t*4.2*math.pi/1.5; rr=r*(1-.78*t); P.append((cx+chieu*rr*math.cos(a-1.57)*1.,cy+doc*rr*math.sin(a-1.57)))
        d.line(P,fill=sat,width=b,joint='curve')
    def fa(d,w,h): # song đứng + chữ S uốn
        n=16; p=w/n; b=int(4.4*S)
        d.rectangle((0,h*.05,w,h*.05+b),fill=sat); d.rectangle((0,h*.92,w,h*.92+b),fill=sat); d.rectangle((0,h*.24,w,h*.24+b*.8),fill=sat)
        for i in range(n):
            x=i*p; d.rectangle((x-b*.45+p/2*0,h*.05,x+b*.45,h*.95),fill=sat); 
            if i==0: d.rectangle((w-b*.45,h*.05,w,h*.95),fill=sat)
            c=x+p/2; xoan(d,c,h*.42,p*.30,1,int(b*.7)); xoan(d,c,h*.76,p*.30,-1,int(b*.7),-1); d.line((c+p*.02,h*.30,c-p*.02,h*.88),fill=sat,width=int(b*.6)); r=p*.20; d.ellipse((c-r,h*.165-r,c+r,h*.165+r),outline=sat,width=int(b*.6))
    def fb(d,w,h): # song dày + vòng tròn, trám
        n=16; p=w/n; b=int(4*S)
        for y in(.05,.30,.70,.93): d.rectangle((0,h*y,w,h*y+b),fill=sat)
        for i in range(n*2+1):
            x=i*p/2; d.rectangle((x-b*.4,h*.05,x+b*.4,h*.30),fill=sat); d.rectangle((x-b*.4,h*.70,x+b*.4,h*.95),fill=sat)
        for i in range(n//2):
            c=(i*2+1)*p; r=h*.19; y=h*.51; d.ellipse((c-r,y-r,c+r,y+r),outline=sat,width=b); d.polygon([(c,y-r*.62),(c+r*.62,y),(c,y+r*.62),(c-r*.62,y)],outline=sat,width=int(b*.8))
            x=i*2*p
            for xx in(x,x+w if i==0 else x): d.line((xx-p*.42,h*.31,xx+p*.42,h*.71),fill=sat,width=int(b*.8)); d.line((xx+p*.42,h*.31,xx-p*.42,h*.71),fill=sat,width=int(b*.8))
    def fc(d,w,h): # song thẳng, mũi giáo, cung nối
        n=32; p=w/n; b=int(4*S)
        for y in(.16,.86): d.rectangle((0,h*y,w,h*y+b),fill=sat)
        for i in range(n+1):
            x=i*p; d.rectangle((x-b*.45,h*.10,x+b*.45,h*.97),fill=sat); d.polygon([(x,0),(x+b*1.2,h*.07),(x,h*.13),(x-b*1.2,h*.07)],fill=sat)
        for i in range(n//2): c=(i*2+1)*p; cung(d,c,h*.86,p,180,360,int(b*.75)); cung(d,c,h*.18,p,0,180,int(b*.75))
    def fd(d,w,h): # lưới chuồng cọp
        n=32; b=int(3.4*S)
        for i in range(n+1): x=i*w/n; d.rectangle((x-b*.5,0,x+b*.5,h),fill=sat)
        for j in range(4): y=h*(.02+j*.32); d.rectangle((0,y,w,y+b*1.2),fill=sat)
    ve('sata',fa); ve('satb',fb); ve('satc',fc); ve('luoi',fd)
    r=np.random.default_rng(3)
    def la1(d,x,y,l,a,c): 
        ux,uy=math.cos(a),math.sin(a); vx,vy=-uy,ux; w=l*.27; d.polygon([(x,y),(x+ux*l*.35+vx*w,y+uy*l*.35+vy*w),(x+ux*l,y+uy*l),(x+ux*l*.35-vx*w,y+uy*l*.35-vy*w)],fill=c); d.line((x,y,x+ux*l*.9,y+uy*l*.9),fill=tuple(int(q*.75) for q in c[:3])+(255,),width=S//2)
    def xanh(k=1.): b=r.uniform(.6,1.15)*k; return (int(72*b),int(118*b),int(48*b),255)
    def fg(d,w,h):
        for _ in range(420):
            x=r.uniform(.05,.95)*w; t=r.beta(1.3,2.0); y=(.03+t*.9)*h; 
            if abs(x/w-.5)>.48-.30*t*r.random(): continue
            la1(d,x,y,r.uniform(9,16)*S,r.uniform(0,6.28),xanh())
        for _ in range(230):
            x=r.uniform(.04,.96)*w; t=r.beta(1.4,1.7); y=(.04+t*.9)*h
            if abs(x/w-.5)>.48-.30*t: continue
            b=r.uniform(.78,1.12); c=(min(255,int(222*b)),int(52*b),min(255,int(128*b)),255)
            for q in range(3): a=q*2.09+r.random(); la1(d,x,y,r.uniform(6,10)*S,a,c)
    def fl(d,w,h):
        for _ in range(520):
            a=r.uniform(0,6.28); q=math.sqrt(r.random()); x=w*(.5+.42*q*math.cos(a)); y=h*(.5+.42*q*math.sin(a)); la1(d,x,y,r.uniform(10,20)*S,r.uniform(0,6.28),xanh(.75+.5*(1-y/h)))
    def fr(d,w,h):
        for i in range(26):
            x=w*(.03+.94*i/25)+r.normal()*S*3; l=h*r.uniform(.45,.97); y=0; 
            while y<l:
                x+=r.normal()*S*.9; la1(d,x,y,r.uniform(8,13)*S,1.57+r.normal()*.9,xanh(.95)); y+=S*5
    def fh(d,w,h):
        for i in range(34):
            x=w*(.12+.76*r.random()); a=-1.57+(x/w-.5)*1.5+r.normal()*.12; l=h*r.uniform(.55,.95); b=r.uniform(.75,1.1); c=(int(70*b),int(112*b),int(60*b),255); x0=w*.5+(x-w*.5)*.6; bx=S*r.uniform(5,8); tx,ty=x0+math.cos(a)*l,h+math.sin(a)*l; d.polygon([(x0-bx,h),(tx,ty),(x0+bx,h)],fill=c); d.line((x0-bx*.7,h,tx,ty),fill=(170,176,96,255),width=S)
    ve('giay',fg); ve('la',fl); ve('ru',fr); ve('luoiho',fh)
    def ao(m,kieu):
        def f(d,w,h):
            t=tuple(int(q*.80) for q in m)+(255,); c=m+(255,)
            if kieu=='ao': P=[(.34,.03),(.66,.03),(.97,.22),(.88,.40),(.76,.32),(.77,.92),(.23,.92),(.24,.32),(.12,.40),(.03,.22)]
            elif kieu=='quan': P=[(.22,.03),(.78,.03),(.88,.97),(.56,.97),(.50,.36),(.44,.97),(.12,.97)]
            elif kieu=='vay': P=[(.36,.03),(.64,.03),(.66,.34),(.93,.93),(.07,.93),(.34,.34)]
            else: P=[(.06,.03),(.94,.03),(.95,.95),(.05,.97)]
            P=[(x*w,y*h) for x,y in P]; d.polygon(P,fill=c)
            for i in range(5): x=w*(.28+.11*i); d.line((x,h*.30,x+r.normal()*S*4,h*.93),fill=t,width=int(2.2*S)) if kieu!='quan' else None
            if kieu=='ao': d.arc((w*.36,-h*.05,w*.64,h*.11),0,180,fill=t,width=2*S)
            if kieu=='khan':
                for i in range(6): d.rectangle((w*.05,h*(.12+i*.14),w*.95,h*(.16+i*.14)),fill=t)
        return f
    for i,(m,k) in enumerate([((226,230,234),'ao'),((52,70,112),'quan'),((196,62,56),'ao'),((232,190,70),'vay'),((96,152,170),'khan'),((92,138,84),'ao')]): ve(f'ao{i}',ao(m,k))
    def dac(m,vien): 
        def f(d,w,h):
            d.rectangle((0,0,w,h),fill=m+(255,)); d.rectangle((0,0,w,h*.2),fill=vien+(255,)); d.rectangle((0,h*.2,w,h*.26),fill=tuple(int(q*.6) for q in m)+(255,))
            for i in range(24): x=r.random()*w; d.line((x,h*.26,x,h*r.uniform(.4,1)),fill=tuple(int(q*r.uniform(.72,.98)) for q in m)+(255,),width=S*2)
        return f
    ve('dat',dac((168,92,62),(186,108,74))); ve('men',dac((64,98,140),(214,220,222))); ve('xop',dac((214,212,202),(226,224,216))); ve('dats',dac((66,50,38),(66,50,38)))
    im.save('trong_mau.png')
if __name__=='__main__':
    tuong(); hoi(); [vet(i) for i in (1,2,3)]; atlas(); trong()
    def nen(p,c=(214,190,130)): a=Image.open(p).convert('RGBA'); b=Image.new('RGBA',a.size,c+(255,)); b.alpha_composite(a); return b.convert('RGB')
    W=Image.new('RGB',(2048,1560)); W.paste(nen('chung_mau.png',(110,150,120)),(0,0)); W.paste(nen('trong_mau.png',(200,205,210)),(1024,0))
    for i,p in enumerate(['vet1.png','vet2.png','vet3.png','hoi.png']): W.paste(nen(p),(i*512,1040))
    W.save('xem.jpg',quality=88)
