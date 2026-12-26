# 5 xe đạp ShipStory (bước 5.4). Chạy: python3 xe_dap.py [mã xe…] [chup]. x = phải, y = ĐẦU XE, z = lên, đơn vị stud.
# Khối: Than (sơn: khung, chắn bùn), Khung (yên, tay lái, ba ga…), BanhTruoc, BanhSau, DuiDia (đĩa + 2 đùi + bàn đạp, quay quanh trục giữa), ChanChong, DenPha, DenHau
import sys, os, math, json
TM = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, TM)
import bpy, xe_lib
from xe_lib import *
from xe_dap_vung import SON, SON_DAI
from mathutils import Matrix
xe_lib.VUNG.update(SON); xe_lib.DAI |= SON_DAI
L = lat_cat

def banh(ten, y, z, R, rong, vl, n=18, cam=10, duc=False, dum=.11, to=.17, moay=None):
    k = Khoi(ten); w = rong/2; T = (0,y,z); r1 = R-rong*.72; r2 = r1-(.11 if not duc else .15); vw = w*.72
    xoay(k, T, [(-vw,r1),(-w,R-rong*.36),(0,R),(w,R-rong*.36),(vw,r1)], 'lop', n, lap=4 if rong < .25 else 3)
    xoay(k, T, [(-vw,r1),(0,r2),(vw,r1)], 'vanh' if not duc else 'nhua', n, lap=4)
    xoay(k, T, [(-to,0),(-to,dum),(to,dum),(to,0)], 'nhom', 6, lap=1)
    if moay:   # động cơ trong đùm sau
        for g in (1,-1): xoay(k, (g*.10,y,z), [(0,moay),(.04*g,moay*.8),(.04*g,0)], 'napmay', 12, dia=moay)
        xoay(k, T, [(-.10,moay),(.10,moay)], 'nhom', 12, lap=1)
    for i in range(cam):
        a = 2*math.pi*i/cam
        if duc:
            c, s = math.cos(a), math.sin(a); r0 = (moay or dum)*.9
            loft(k, [[(x*q, y+c*r-s*t*q, z+s*r+c*t*q) for x,t in ((-.05,-.09),(.05,-.09),(.05,.09),(-.05,.09))] for r,q in ((r0,1.25),(r2+.02,.8))], 'nhua', bit=False)
        else:
            b = a+(.5 if i % 2 else -.5); s = to*.75*(1 if i % 4 < 2 else -1)
            ong(k, [(s, y+math.cos(b)*dum, z+math.sin(b)*dum), (0, y+math.cos(a)*(r2+.01), z+math.sin(a)*(r2+.01))], .012, 'crom', 3)
    return k.tao(vl, 35)

def chan_bun(k, y, z, r, w, c0, c1, vung, n=7): xoay(k, (0,y,z), [(-w,r-.05),(-w*.7,r+.03),(w*.7,r+.03),(w,r-.05),(0,r+.01)], vung, n, cung=(c0,c1), kin=True, lap=1)
def dui_dia(vl, tam, r, dia=.27, kieu='dum'):
    k = Khoi('DuiDia'); x, y, z = 0, tam[0], tam[1]
    xoay(k, (.15,y,z), [(-.02,0),(0,dia),(.02,0)], kieu, 10, dia=dia)
    ong(k, [(-.20,y,z),(.20,y,z)], .05, 'nhom', 6, bit=True, nap='nhom')
    for g in (1,-1):
        ong(k, [(.20*g,y,z),(.24*g,y+r*g,z)], .035, 'crom', 4, bit=True, nap='nhom'); hop(k, (.45*g,y+r*g,z), (.36,.24,.09), 'caosu', mat={0:'xinhan',1:'xinhan',2:'xinhan',3:'xinhan'} if False else None)
    return k.tao(vl, 35)
def chong(vl, y, z): k = Khoi('ChanChong'); ong(k, [(-.16,y,z),(-.50,y-.12,.06)], .032, 'crom', 5, bit=(False,True), nap='nhua'); return k.tao(vl, 40)
def den_tron(k, y, z, r, dai=.16):   # chụp crom + mặt đèn riêng
    d = Khoi('DenPha')
    xoay(k, (0,y,z), [(-dai,0),(-dai*.7,r*.6),(.01,r),(.02,r*.86)], 'crom', 10, truc=(0,1,0), lap=2); xoay(d, (0,y+.02,z), [(0,r*.88),(.035,0)], 'den', 10, truc=(0,1,0), dia=r); return d
def den_hau(y, z, a=.20, b=.13): d = Khoi('DenHau'); hop(d, (0,y,z), (a,.07,b), 'hau', bo=.2); return d
def yen(k, y, z, rong=.52, dai=.82, day=.17, nhun=False):   # yên xe đạp: sau bè, mũi nhọn
    s = dai/2; loft(k, [L(y+s,z-.05,.10,.09,8,2.2), L(y+s*.55,z-.02,.17,.13,8,2.4), L(y+.02,z,.27,.15,8,2.6), L(y-s*.5,z+.02,rong,day,8,2.8), L(y-s*.95,z+.05,rong*.86,day*.8,8,2.6)], 'yen', lap=3.4)
    if nhun:
        for g in (1,-1): ong(k, [(.15,y-s*.6,z-.07),(.15,y-s*.62,z-.24)], .055, 'canh', 5, g, lap=2)
def baga(k, y0, y1, z, B, rong=.23, vung='nhom', cot=True, thanh=3):
    for g in (1,-1):
        ong(k, [(rong,y0,z),(rong,y1,z)], .028, vung, 4, g)
        ong(k, [(.15,B[0],B[1]),(rong,(y0+y1)/2-.18,z)], .022, vung, 4, g)
    for i in range(thanh): t = i/(thanh-1); hop(k, (0,y0+(y1-y0)*t,z), (rong*2+.04,.07,.045), vung)
def tay_nam(k, a, b, g): ong(k, [a,b], .058, 'caosu', 6, g, (True,True), nap='lungbien')
def phanh(k, a, b, g): ong(k, [a,b], .018, 'crom', 3, g)
def xich(k, C, r, B, rs=.10):
    for s in (1,-1): ong(k, [(.15,C[0],C[1]+s*r),(.15,B[0],B[1]+s*rs)], .022, 'nhua', 3)

def chien_ma(vc, vs_):
    F, B, C = (2.06,1.04), (-1.55,1.04), (.56,.60); t = Khoi('Than'); s = 'scu'
    ong(t, [(0,1.33,2.62),(0,1.50,2.12)], .085, s, 6, bit=True); ong(t, [(0,-.06,2.02),(0,1.37,2.42)], .062, s, 6, lap=2.4); ong(t, [(0,1.46,2.20),(0,*C)], .068, s, 6, lap=2.6)
    ong(t, [(0,-.10,2.14),(0,*C)], .062, s, 6, lap=1.7); ong(t, [(-.13,*C),(.13,*C)], .10, s, 6, bit=True)
    for g in (1,-1):
        ong(t, [(.10,C[0]-.06,C[1]),(.14,B[0],B[1])], .036, s, 4, g, lap=5); ong(t, [(.06,-.06,1.98),(.14,B[0],B[1])], .032, s, 4, g, lap=5); ong(t, [(.02,1.49,2.14),(.13,1.55,1.95),(.14,1.84,1.40),(.13,F[0],F[1])], .042, s, 5, g, lap=2)
    chan_bun(t, *F, 1.10, .15, 42, 168, 'bcu'); chan_bun(t, *B, 1.10, .15, 20, 150, 'bcu')
    k = Khoi('Khung'); yen(k, -.12, 2.25, .54, .84, nhun=True); ong(k, [(0,-.09,2.12),(0,-.13,2.22)], .045, 'crom', 5)
    ong(k, [(0,1.34,2.60),(0,1.28,2.84)], .045, 'crom', 6)
    for g in (1,-1):
        ong(k, [(0,1.28,2.84),(.35,1.38,2.98),(.72,1.38,3.02),(.98,1.18,3.0)], .038, 'crom', 5, g); tay_nam(k, (.70,1.40,3.02), (1.04,1.12,2.99), g); phanh(k, (.55,1.52,2.98), (.96,1.32,2.93), g)
    xoay(k, (-.42,1.36,3.05), [(0,.09),(.05,.08),(.08,0)], 'crom', 6, truc=(0,0,1), lap=1)   # chuông tròn
    baga(k, -.62, -2.0, 2.20, B); xich(k, C, .24, B)
    d = den_tron(k, 1.72, 2.38, .16); hop(k, (0,1.56,2.36), (.05,.2,.05), 'nhom'); h = den_hau(-2.06, 2.10)
    return dict(F=F, B=B, C=C, r=.24, t=t, k=k, d=d, h=h, bt=dict(R=1.04, rong=.17), chong=(-1.25,1.0), son=(60,140,90))

def lach_khe(vc, vs_):
    F, B, C = (1.72,.80), (-1.38,.80), (.52,.60); t = Khoi('Than'); s = 'smoi'
    ong(t, [(0,1.28,2.45),(0,1.40,1.95)], .085, s, 6, bit=True)
    ong(t, cong([(0,1.37,2.08),(0,1.14,1.42),(0,.66,.92),(0,.06,.92)],2), .088, s, 6, lap=2.6)    # khung võng thấp
    ong(t, [(0,-.08,2.05),(0,*C)], .066, s, 6, lap=1.7); ong(t, [(-.13,*C),(.13,*C)], .10, s, 6, bit=True)
    for g in (1,-1):
        ong(t, [(.10,C[0]-.05,C[1]),(.14,*B)], .036, s, 4, g, lap=2); ong(t, [(.06,.02,1.72),(.14,*B)], .034, s, 4, g, lap=2); ong(t, [(.02,1.39,1.97),(.13,1.45,1.78),(.13,1.55,1.3),(.13,*F)], .042, s, 5, g, lap=2)
    chan_bun(t, *F, .87, .15, 40, 165, 'bmoi'); chan_bun(t, *B, .87, .15, 15, 150, 'bmoi')
    # giỏ mây trước
    def vanh(z, a, b, dy=0): return [(a*x, 1.98+dy+b*yy, z) for x,yy in ((-1,-1),(1,-1),(1,1),(-1,1))]
    v0, v1 = vanh(2.12,.36,.24,-.03), vanh(2.66,.50,.34)
    for i in range(4):
        j = (i+1)%4; f = [v0[i],v0[j],v1[j],v1[i]]; w = 'gio'; t.them(f, [(0,1,2,3)], [[(0,1),(1,1),(1,0),(0,0)]], w); 
        q = [(p[0]*.93, 1.98+(p[1]-1.98)*.91, p[2]) for p in f]; t.them(q, [(3,2,1,0)], [[(0,0),(1,0),(1,1),(0,1)]], w)
    t.them(v0, [(0,1,2,3)], [[(0,.1),(1,.1),(1,.9),(0,.9)]], 'gio'); t.them([(p[0]*.95,p[1],p[2]+.03) for p in v0], [(3,2,1,0)], [[(0,.1),(1,.1),(1,.9),(0,.9)]], 'gio')
    k = Khoi('Khung'); yen(k, -.12, 2.24, .56, .78, .19); ong(k, [(0,-.07,2.02),(0,-.13,2.2)], .045, 'crom', 5); ong(k, [(0,1.28,2.43),(0,1.22,2.80)], .045, 'crom', 6)
    for i in range(4): j = (i+1)%4; ong(k, [v1[i],v1[j]], .026, 'crom', 4)
    for g in (1,-1):
        ong(k, [(0,1.22,2.80),(.30,1.36,2.96),(.66,1.36,3.03),(.95,1.16,3.01)], .036, 'crom', 5, g); tay_nam(k, (.68,1.37,3.03), (1.02,1.10,3.0), g); phanh(k, (.52,1.50,2.98), (.94,1.30,2.94), g); ong(k, [(.15,*F),(.30,1.90,2.12)], .02, 'crom', 3, g)
    baga(k, -.62, -1.92, 2.14, B); xich(k, C, .22, B)
    d = den_tron(k, 2.02, 1.86, .13, .13); hop(k, (0,1.93,1.75), (.05,.05,.16), 'nhom'); h = den_hau(-1.98, 2.04)
    return dict(F=F, B=B, C=C, r=.24, t=t, k=k, d=d, h=h, bt=dict(R=.80, rong=.18, n=16), chong=(-1.05,.78), son=(240,120,160))

def ong_ngoai(vc, vs_):
    F, B, C = (2.14,1.10), (-1.62,1.10), (.56,.62); t = Khoi('Than'); s = 'sco'
    ong(t, [(0,1.33,2.70),(0,1.53,2.12)], .10, s, 6, bit=True); ong(t, [(0,-.06,2.06),(0,1.36,2.50)], .076, s, 6, lap=1.7); ong(t, [(0,1.50,2.22),(0,*C)], .082, s, 6, lap=1.9)
    ong(t, [(0,-.10,2.14),(0,*C)], .074, s, 6, lap=1.7); ong(t, [(-.14,*C),(.14,*C)], .11, s, 6, bit=True)
    for g in (1,-1):
        ong(t, [(.10,C[0]-.06,C[1]),(.15,*B)], .044, s, 4, g, lap=2); ong(t, [(.06,-.06,2.0),(.15,*B)], .038, s, 4, g, lap=2); ong(t, [(.02,1.52,2.16),(.14,1.58,1.98),(.15,1.90,1.45),(.14,*F)], .050, s, 5, g, lap=2)
    chan_bun(t, *F, 1.18, .19, 25, 175, 'bco', 8); chan_bun(t, *B, 1.18, .19, 5, 155, 'bco', 8)
    # hộp che xích (sơn, 2 chỉ vàng)
    pr = [(.93,.62),(.82,.88),(.56,.98),(-1.55,1.27),(-1.74,1.10),(-1.55,.93),(.50,.25),(.80,.34)]; n = len(pr)
    u = lambda p: ((.95-p[0])/2.7, (1.28-p[1])/1.04)
    for x, f in ((.27, tuple(range(n))), (.15, tuple(range(n))[::-1])): t.them([(x,*p) for p in pr], [f], [[u(pr[i]) for i in f]], 'hxich')
    t.them([(x,*p) for x in (.15,.27) for p in pr], [(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)], [[(.3,.5)]*4]*n, 'hxich')
    k = Khoi('Khung'); yen(k, -.12, 2.27, .60, .90, .18, nhun=True); ong(k, [(0,-.09,2.12),(0,-.13,2.22)], .05, 'crom', 5); ong(k, [(0,1.33,2.68),(0,1.28,2.86)], .05, 'crom', 6)
    for g in (1,-1):   # tay lái cong về sau
        ong(k, cong([(0,1.28,2.86),(.32,1.50,2.98),(.74,1.52,3.05),(.98,1.10,3.0)],2), .042, 'crom', 5, g); tay_nam(k, (.86,1.38,3.04), (1.02,1.00,2.98), g); phanh(k, (.60,1.60,2.95), (.98,1.24,2.90), g)
        ong(k, [(.17,*F),(.17,1.62,1.62+.55)], .018, 'crom', 3, g)
    xoay(k, (-.45,1.50,3.07), [(0,.10),(.05,.09),(.09,0)], 'crom', 6, truc=(0,0,1), lap=1)
    baga(k, -.62, -2.05, 2.30, B, .25, 'crom'); d = den_tron(k, 1.86, 2.52, .23, .26); hop(k, (0,1.55,2.45), (.06,.22,.06), 'crom'); h = den_hau(-2.12, 2.18, .22, .15)
    return dict(F=F, B=B, C=C, r=.24, t=t, k=k, d=d, h=h, bt=dict(R=1.10, rong=.19, n=16), chong=(-1.3,1.05), son=(40,60,50))

def off_road(vc, vs_):
    F, B, C = (2.12,1.06), (-1.58,1.06), (.56,.62); t = Khoi('Than'); s = 'soff'
    ong(t, [(0,1.26,2.58),(0,1.40,2.12)], .105, s, 7, bit=True); ong(t, [(0,-.02,1.86),(0,.6,2.12),(0,1.32,2.44)], [.075,.085,.10], s, 7, lap=1.8); ong(t, [(0,1.40,2.24),(0,C[0],C[1]+.04)], .105, s, 7, lap=2.1)
    ong(t, [(0,-.06,2.02),(0,*C)], .075, s, 6, lap=1.8); ong(t, [(-.15,*C),(.15,*C)], .115, s, 6, bit=True)
    for g in (1,-1): ong(t, [(.10,C[0]-.06,C[1]),(.19,-.9,1.0),(.19,*B)], .052, s, 5, g, lap=2); ong(t, [(.06,-.02,1.80),(.19,-1.0,1.42),(.19,*B)], .042, s, 5, g, lap=2)
    # chắn bùn nhựa ngắn kiểu địa hình (sơn)
    chan_bun(t, *F, 1.20, .17, 60, 128, 'bmoi', 5)
    k = Khoi('Khung'); yen(k, -.12, 2.25, .46, .86, .15); ong(k, [(0,-.04,1.98),(0,-.13,2.22)], .05, 'nhua', 6); ong(k, [(0,1.27,2.56),(0,1.33,2.90)], .07, 'nhua', 6)
    hop(k, (0,1.44,2.10), (.50,.17,.12), 'nhom', (17,0,0))   # ngàm phuộc
    for g in (1,-1):   # phuộc nhún: ống bạc trên, ống to dưới, cao su che bụi
        ong(k, [(.20,1.43,2.12),(.20,1.70,1.62)], .055, 'crom', 6, g); ong(k, [(.20,1.66,1.70),(.20,F[0]-.02,F[1]-.04)], .080, 'nhua', 6, g, True); ong(k, [(.20,1.60,1.80),(.20,1.67,1.67)], .092, 'canh', 6, g, lap=1)
        ong(k, [(0,1.33,2.92),(.45,1.40,3.0),(1.0,1.34,3.01)], .042, 'nhua', 5, g); tay_nam(k, (.68,1.38,3.01), (1.06,1.33,3.01), g); phanh(k, (.52,1.50,2.96), (.94,1.48,2.92), g)
        ong(k, [(.20,B[0],B[1]),(.21,-.62,2.16)], .022, 'nhua', 4, g)
    baga(k, -.55, -1.95, 2.22, B, .23, 'nhua'); xich(k, C, .22, B, .16)
    xoay(k, (.13,*B), [(-.02,0),(-.02,.20),(.05,.12),(.05,0)], 'nhom', 10, lap=1)   # líp nhiều tầng
    d = Khoi('DenPha'); hop(k, (0,1.52,2.78), (.24,.16,.16), 'nhua'); hop(d, (0,1.61,2.78), (.19,.03,.11), 'den'); h = den_hau(-2.02, 2.16, .26, .10)
    return dict(F=F, B=B, C=C, r=.24, t=t, k=k, d=d, h=h, bt=dict(R=1.06, rong=.32), chong=(-1.2,1.0), son=(230,160,30), dia=.24)

def khoi_dap(vc, vs_):
    F, B, C = (1.80,.92), (-1.45,.92), (.54,.60); t = Khoi('Than'); s = 'spin'
    ong(t, [(0,1.24,2.52),(0,1.42,1.95)], .11, s, 7, bit=True)
    loft(t, [L(1.40,2.08,.18,.30,8,2.6,30), L(1.12,1.60,.24,.32,8,2.8,42), L(.72,1.02,.27,.34,8,2.8,30), L(.18,.80,.27,.32,8,2.8,8), L(-.25,.86,.22,.26,8,2.8,-6)], s, lap=2.8)   # khung liền
    ong(t, [(0,-.06,2.02),(0,.18,.86)], .075, s, 6, lap=1.6)
    for g in (1,-1): ong(t, [(.13,-.05,.84),(.17,*B)], .055, s, 5, g, lap=2); ong(t, [(.13,1.44,1.90),(.15,1.55,1.45),(.15,*F)], .055, s, 5, g, lap=2)
    hop(t, (0,1.42,1.93), (.36,.18,.12), s, (17,0,0)); chan_bun(t, *F, 1.0, .16, 35, 165, 'bmoi'); chan_bun(t, *B, 1.0, .16, 10, 150, 'bmoi')
    ong(t, [(-.13,*C),(.13,*C)], .10, s, 6, bit=True)
    # hộp pin dưới yên
    hop(t, (0,-.36,1.44), (.27,.34,.90), 'pin', (-12,0,0))
    k = Khoi('Khung'); yen(k, -.14, 2.25, .58, .88, .20); ong(k, [(0,-.05,2.0),(0,-.12,2.2)], .055, 'nhua', 6); ong(k, [(0,1.25,2.50),(0,1.20,2.86)], .06, 'nhua', 6)
    hop(k, (0,1.24,2.98), (.26,.16,.05), 'lungbien', (-25,0,0), mat={5:'dongho'})
    for g in (1,-1):
        ong(k, [(0,1.20,2.86),(.38,1.34,2.98),(.72,1.34,3.02),(1.0,1.22,3.0)], .042, 'nhua', 5, g); tay_nam(k, (.68,1.36,3.02), (1.05,1.19,3.0), g); phanh(k, (.52,1.48,2.98), (.95,1.38,2.93), g)
    baga(k, -.62, -1.98, 2.16, B, .24, 'nhua'); xich(k, C, .18, B, .12)
    d = Khoi('DenPha'); hop(k, (0,1.50,2.36), (.30,.22,.20), 'nhua', (0,0,0)); hop(d, (0,1.62,2.36), (.25,.03,.14), 'den'); h = den_hau(-2.05, 2.10, .34, .10)
    return dict(F=F, B=B, C=C, r=.24, t=t, k=k, d=d, h=h, bt=dict(R=.92, rong=.24, cam=5, duc=True), bs=dict(moay=.26), chong=(-1.05,.88), son=(50,150,220), dia=.20)

DS = dict(ChienMaCuaBo=chien_ma, LachKheMini=lach_khe, XeDapOngNgoai=ong_ngoai, OffroadViaHe=off_road, KhoiDapPro=khoi_dap)
def lam(ma, chup_=False):
    bpy.ops.wm.read_factory_settings(use_empty=True); vc = vat_lieu_anh('ChungXe', TM+'/chung_512.png'); q = DS[ma](vc, None); vs_ = vat_lieu_anh('SonXe', TM+'/dap_512.png', lin(q['son']), .35)
    than = q['t'].tao(vs_, 50); khung = q['k'].tao(vc, 42); bt = banh('BanhTruoc', *q['F'], vl=vc, **q['bt']); bs = banh('BanhSau', *q['B'], vl=vc, **{**q['bt'], **q.get('bs', {})})
    dd = dui_dia(vc, q['C'], q['r'], q.get('dia',.27)); cc = chong(vc, *q['chong']); pha = q['d'].tao(vat_lieu_mau('Pha',(255,244,205),.5), 60); hau = q['h'].tao(vat_lieu_mau('Hau',(214,30,30),.25), 60)
    obs = [than, khung, bt, bs, dd, cc, pha, hau]
    if "dem" in sys.argv: print("TG",ma,sum(tam_giac(o) for o in obs),{o.name:tam_giac(o) for o in obs}); return
    dem = {o.name: tam_giac(o) for o in obs}; print('TG', ma, sum(dem.values()), dem)
    bong_goc(obs[:6], .7, .5)
    for o in obs[6:]:
        c = o.data.color_attributes.new('Col','BYTE_COLOR','CORNER')
        for p in c.data: p.color = (1,1,1,1)
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    quay = Matrix.Rotation(math.pi, 4, 'Z')   # Roblox xoay glTF 180° khi nhập
    for o in obs: o.data.transform(quay)
    bpy.ops.export_scene.gltf(filepath=f'{TM}/{ma}.glb', use_selection=True, export_yup=True, export_materials='NONE', export_vertex_color='ACTIVE', export_active_vertex_color_when_no_material=True, export_all_vertex_colors=False)
    for o in obs: o.data.transform(quay)
    if chup_:
        cam = canh_chup((900,640), 16)
        me = bpy.data.meshes.new('Hop'); hp = Khoi('Hop'); hop(hp, (0,-1.28,2.2+.57), (1.3,1.1,1.1), 'hau'); o = hp.tao(vat_lieu_mau('Hop',(232,96,32)), 30); o.hide_render = 'hop' not in sys.argv
        chup(cam,(8.4,8.2,3.9),(0,.05,1.5),f'{TM}/r_{ma}_a.png',62); chup(cam,(-7.6,-7.6,4.2),(0,.05,1.5),f'{TM}/r_{ma}_b.png',60); chup(cam,(12,.2,2.0),(0,.2,1.55),f'{TM}/r_{ma}_c.png',72)
if __name__ == '__main__':
    for ma in [a for a in sys.argv[1:] if a in DS] or DS: lam(ma, 'chup' in sys.argv)
