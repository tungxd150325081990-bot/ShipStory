exec(open('/home/claude/map/duong.py',encoding='utf-8').read())
_nsho={}
exec(open('/home/claude/map/ho.py',encoding='utf-8').read().split('import matplotlib; matplotlib.use')[0],_nsho)
HO_VIEN=_nsho['D'][0]
# bó vỉa -> tấm chữ nhật lớp 7 rộng 0,9 stud nằm phía vỉa hè
def chu(kind,idx):
    for nn,(st,en) in NODE_RANGE.items():
        if st[kind]<=idx<en[kind]: return nn
    return -1
OWN_H=[chu(0,i) for i in range(len(HCN))]
OWN_TGV=[chu(1,i) for i in range(len(TGV))]
OWN_TG=[chu(2,i) for i in range(len(TG))]
RONG_BV=0.9
for bi,item in enumerate(BOVIA):
    a,b,side=item
    L=math.dist(a,b)
    if L<0.3: continue
    u=nrm(sub(b,a))
    n=left(u)
    if dot(n,side)<0: n=mul(n,-1)   # luôn vuông góc với bó vỉa, quay về phía vỉa hè
    m=add(mul(add(a,b),0.5),mul(n,RONG_BV/2))
    HCN.append((m,L+0.2,RONG_BV,math.atan2(u[1],u[0]),7)); OWN_H.append(chu(3,bi))

# ===== Cắt bỏ phần vỉa hè / bó vỉa đè lên lòng đường phố (2 nút giao quá gần nhau, nhánh xiên...) =====
def poly_hcn(h):
    (m,L_,W,g,lop)=h; u=(math.cos(g),math.sin(g)); n=left(u)
    return [add(add(m,mul(u,sx*L_/2)),mul(n,sy*W/2)) for sx,sy in ((1,1),(-1,1),(-1,-1),(1,-1))]
def area2(P): return sum(crs(P[i],P[(i+1)%len(P)]) for i in range(len(P)))/2
def ccw(P): return P if area2(P)>0 else P[::-1]
def clip_half(P,a,b,keep_left=True):
    # giữ phần đa giác nằm bên trái (hoặc phải) đường thẳng a->b
    out=[]
    def side(p): v=crs(sub(b,a),sub(p,a)); return v if keep_left else -v
    for i in range(len(P)):
        p,q=P[i],P[(i+1)%len(P)]; sp,sq=side(p),side(q)
        if sp>=0: out.append(p)
        if (sp>=0)!=(sq>=0):
            t=sp/(sp-sq); out.append(add(p,mul(sub(q,p),t)))
    return out
def subtract(A_,B_):
    # A, B lồi (ngược chiều kim đồng hồ). Trả về các mảnh lồi của A \ B
    pieces=[]; cur=A_
    for i in range(len(B_)):
        a,b=B_[i],B_[(i+1)%len(B_)]
        outside=clip_half(cur,a,b,keep_left=False)
        if len(outside)>=3 and abs(area2(outside))>0.05: pieces.append(outside)
        cur=clip_half(cur,a,b,keep_left=True)
        if len(cur)<3 or abs(area2(cur))<0.05: cur=None; break
    if cur is None: return [A_], False   # không chồng lên nhau
    return pieces, abs(area2(cur))>0.3   # có phần giao đáng kể thì mới coi là bị cắt
ROAD=[]; ROAD_OWN=[]
for h,o in zip(HCN,OWN_H):
    if h[4]<=3: ROAD.append(ccw(poly_hcn(h))); ROAD_OWN.append(o)
for t,o in list(zip(TGV,OWN_TGV))+list(zip(TG,OWN_TG)):
    if t[3]<=3: ROAD.append(ccw(list(t[:3]))); ROAD_OWN.append(o)
# Lòng đường "lý tưởng" của mọi phố (tim đường ± nửa bề rộng, lùi vào 0,3): vỉa hè / bó vỉa không bao giờ được nằm trong này
for d in D:
    if d['loai']>3: continue
    w=d['w']-0.3; P=d['P']
    for k in range(len(P)-1):
        if math.dist(P[k],P[k+1])<0.05: continue
        u=nrm(sub(P[k+1],P[k])); n=left(u)
        ROAD.append(ccw([add(P[k],mul(n,w)),add(P[k+1],mul(n,w)),add(P[k+1],mul(n,-w)),add(P[k],mul(n,-w))])); ROAD_OWN.append(-2)
    for kq,q in enumerate(P):
        if kq==0 or kq==len(P)-1: continue   # đầu đoạn (nút): lõi nút đã lo, không lấn tròn sang phố khác   # đầu cụt: không lấn tròn
        ROAD.append(ccw([add(q,(math.cos(a_)*w,math.sin(a_)*w)) for a_ in [i*math.pi/8 for i in range(16)]])); ROAD_OWN.append(-2)
def bbox(P): xs=[p[0] for p in P]; zs=[p[1] for p in P]; return min(xs),min(zs),max(xs),max(zs)
RG=collections.defaultdict(list); CELL=40
for k,P in enumerate(ROAD):
    x0,z0,x1,z1=bbox(P)
    for gx in range(int(x0//CELL),int(x1//CELL)+1):
        for gz in range(int(z0//CELL),int(z1//CELL)+1): RG[(gx,gz)].append(k)
def cat(P,own=-1):
    x0,z0,x1,z1=bbox(P); cand=set()
    for gx in range(int(x0//CELL),int(x1//CELL)+1):
        for gz in range(int(z0//CELL),int(z1//CELL)+1): cand.update(RG.get((gx,gz),[]))
    parts=[ccw(P)]; changed=False
    for k in cand:
        if own>=0 and ROAD_OWN[k]==own: continue   # lõi nút của chính góc này nằm dưới là đúng
        B_=ROAD[k]; bx0,bz0,bx1,bz1=bbox(B_)
        nxt=[]
        for Q in parts:
            qx0,qz0,qx1,qz1=bbox(Q)
            if qx1<bx0 or bx1<qx0 or qz1<bz0 or bz1<qz0: nxt.append(Q); continue
            pcs,hit=subtract(Q,B_)
            if hit: nxt.extend(pcs); changed=True
            else: nxt.append(Q)
        parts=nxt
    return changed,parts
H2=[];T2=list(TGV);G2=list(TG); bicat=0
newH=[]
for h,o in zip(HCN,OWN_H):
    if h[4]>=6:
        ch,parts=cat(poly_hcn(h),o)
        if ch:
            bicat+=1
            for Q in parts:
                for k in range(1,len(Q)-1):
                    if abs(crs(sub(Q[k],Q[0]),sub(Q[k+1],Q[0])))>0.1: G2.append((Q[0],Q[k],Q[k+1],h[4]))
            continue
    newH.append(h)
newT=[]
for t,o in zip(TGV,OWN_TGV):
    if t[3]>=6:
        ch,parts=cat(list(t[:3]),o)
        if ch:
            bicat+=1
            for Q in parts:
                for k in range(1,len(Q)-1):
                    if abs(crs(sub(Q[k],Q[0]),sub(Q[k+1],Q[0])))>0.1: G2.append((Q[0],Q[k],Q[k+1],t[3]))
            continue
    newT.append(t)
newG=[]
for t,o in zip(TG,OWN_TG):
    if t[3]>=6:
        ch,parts=cat(list(t[:3]),o)
        if ch:
            bicat+=1
            for Q in parts:
                for k in range(1,len(Q)-1):
                    if abs(crs(sub(Q[k],Q[0]),sub(Q[k+1],Q[0])))>0.1: newG.append((Q[0],Q[k],Q[k+1],t[3]))
            continue
    newG.append(t)
# G2 chứa TG gốc + mảnh cắt từ HCN/TGV: ghép lại
extra=G2[len(TG):]
HCN=newH; TGV=newT; TG=newG+extra
print('bi cat',bicat)

def r_noi(a,b,c):
    A=abs(crs(sub(b,a),sub(c,a)))/2; per=math.dist(a,b)+math.dist(b,c)+math.dist(c,a)
    return 0 if per==0 else 2*A/per
truoc=len(TG)+len(TGV)
TGV=[t for t in TGV if r_noi(*t[:3])>=0.12]
TG=[t for t in TG if r_noi(*t[:3])>=0.12]
print('bo tam giac qua manh',truoc-len(TG)-len(TGV))
# ===== Ô Terrain được hạ thấp (y = 2) dưới lòng đường phố =====
# Chỉ hạ ô 4×4 khi: gần tâm ô (≤ 1,2 stud) có lòng đường phố, VÀ mọi điểm quanh tâm trong bán kính 5,7 stud
# đều có mặt đường / vỉa hè / bó vỉa / dốc che phía trên → không bao giờ lộ hố đất thấp.
import numpy as np
from matplotlib.path import Path as MPp
allp=[]
for h in HCN: allp.append((poly_hcn(h),h[4]))
for t in TGV+TG: allp.append((list(t[:3]),t[3]))
for a_,b_,wd in DOC:
    u=nrm(sub(b_,a_)); n=left(u)
    allp.append(([add(a_,mul(n,wd/2)),add(b_,mul(n,wd/2)),add(b_,mul(n,-wd/2)),add(a_,mul(n,-wd/2))],1))
xs_=[p[0] for P,_ in allp for p in P]; zs_=[p[1] for P,_ in allp for p in P]
GX0=math.floor(min(xs_)/4)*4-24; GZ0=math.floor(min(zs_)/4)*4-24
NX=int((max(xs_)-GX0)//1)+28; NZ=int((max(zs_)-GZ0)//1)+28
phu=np.zeros((NX,NZ),dtype=bool); duong=np.zeros((NX,NZ),dtype=bool); via=np.zeros((NX,NZ),dtype=bool)
for P,lop in allp:
    xs=[p[0] for p in P]; zs=[p[1] for p in P]
    i0=max(0,int(min(xs)-GX0)-1); i1=min(NX-1,int(max(xs)-GX0)+1)
    j0=max(0,int(min(zs)-GZ0)-1); j1=min(NZ-1,int(max(zs)-GZ0)+1)
    if i1<i0 or j1<j0: continue
    gi,gj=np.meshgrid(np.arange(i0,i1+1),np.arange(j0,j1+1),indexing='ij')
    pts=np.stack([gi.ravel()+GX0+0.5,gj.ravel()+GZ0+0.5],1)
    m=MPp(P).contains_points(pts,radius=0.3).reshape(gi.shape)
    if lop<=6 or lop==7: phu[i0:i1+1,j0:j1+1]|=m
    if lop<=3: duong[i0:i1+1,j0:j1+1]|=m
    if lop in (6,7): via[i0:i1+1,j0:j1+1]|=m
# ---- vá các khe hở trong lòng đường phố (ở nút giao phức tạp) ----
ly=np.full((NX,NZ),9,dtype=np.int8)   # loại đường "lý tưởng" (theo tim đường ± nửa bề rộng)
def ve_poly(P,val):
    xs=[p[0] for p in P]; zs=[p[1] for p in P]
    i0=max(0,int(min(xs)-GX0)-1); i1=min(NX-1,int(max(xs)-GX0)+1)
    j0=max(0,int(min(zs)-GZ0)-1); j1=min(NZ-1,int(max(zs)-GZ0)+1)
    if i1<i0 or j1<j0: return
    gi,gj=np.meshgrid(np.arange(i0,i1+1),np.arange(j0,j1+1),indexing='ij')
    pts=np.stack([gi.ravel()+GX0+0.5,gj.ravel()+GZ0+0.5],1)
    m=MPp(P).contains_points(pts).reshape(gi.shape)
    sub_=ly[i0:i1+1,j0:j1+1]; sub_[m]=np.minimum(sub_[m],val)
for d in D:
    if d['loai']>3: continue
    w=d['w']-0.5; P=d['P']
    for k in range(len(P)-1):
        u=nrm(sub(P[k+1],P[k])); n=left(u)
        ve_poly([add(P[k],mul(n,w)),add(P[k+1],mul(n,w)),add(P[k+1],mul(n,-w)),add(P[k],mul(n,-w))],d['loai'])
    for kq,q in enumerate(P):
        if kq==0 or kq==len(P)-1: continue   # đầu đoạn (nút): lõi nút đã lo, không lấn tròn sang phố khác
        ve_poly([add(q,mul((math.cos(a_),math.sin(a_)),w)) for a_ in np.linspace(0,2*math.pi,16,endpoint=False)],d['loai'])
khe=(ly<=3)&(~phu)
# gom khe thành hình chữ nhật (quét theo cột x, gộp các cột giống nhau)
VA=0
done=np.zeros_like(khe)
for i in range(NX):
    col=khe[i]
    if not col.any(): continue
    js=np.nonzero(col & ~done[i])[0]
    k=0
    while k<len(js):
        j0=js[k]; j1=j0
        while k+1<len(js) and js[k+1]==j1+1: k+=1; j1=js[k]
        k+=1
        lv=int(ly[i,j0:j1+1].min())
        i1=i
        while i1+1<NX and khe[i1+1,j0:j1+1].all() and not done[i1+1,j0:j1+1].any(): i1+=1
        done[i:i1+1,j0:j1+1]=True
        cx=GX0+(i+i1+1)/2; cz=GZ0+(j0+j1+1)/2
        HCN.append(((cx,cz),(i1-i+1)+0.2,(j1-j0+1)+0.2,0.0,lv)); VA+=1
        phu[i:i1+1,j0:j1+1]=True; duong[i:i1+1,j0:j1+1]=True
print('va khe',VA,'pixel',int(khe.sum()))
# lưới 1 stud: phu = có mặt gì đó che; duong = lòng đường phố
from scipy.ndimage import binary_erosion, binary_dilation
def disk(r):
    y,x=np.ogrid[-r:r+1,-r:r+1]; return x*x+y*y<=r*r
# Bỏ mảnh vỉa hè / bó vỉa vụn còn sót nằm hẳn giữa lòng đường (tâm mảnh cách mép đường > 2 stud)
# (dùng lòng đường lý tưởng: tim đường ± nửa bề rộng − 0,5, không tính phần lấp góc bo tròn nằm dưới vỉa hè)
_tron_px=np.zeros_like(duong)
for P_ in TRON_LAP:
    xs=[q[0] for q in P_]; zs=[q[1] for q in P_]
    i0=max(0,int(min(xs)-GX0)); i1=min(NX-1,int(max(xs)-GX0)+1); j0=max(0,int(min(zs)-GZ0)); j1=min(NZ-1,int(max(zs)-GZ0)+1)
    gi,gj=np.meshgrid(np.arange(i0,i1+1),np.arange(j0,j1+1),indexing='ij')
    _tron_px[i0:i1+1,j0:j1+1]|=MPp(list(P_)).contains_points(np.stack([gi.ravel()+GX0+0.5,gj.ravel()+GZ0+0.5],1)).reshape(gi.shape)
_trong=(binary_erosion(ly<=3,structure=disk(1),border_value=0) | binary_erosion(duong,structure=disk(2),border_value=0)) & ~binary_dilation(_tron_px,structure=disk(2))
def _giua_duong(pts_):
    cx_=sum(q[0] for q in pts_)/len(pts_); cz_=sum(q[1] for q in pts_)/len(pts_)
    i_=int(cx_-GX0); j_=int(cz_-GZ0)
    return 0<=i_<NX and 0<=j_<NZ and _trong[i_,j_]
_t0=len(HCN)+len(TGV)+len(TG)
HCN=[h for h in HCN if h[4]<6 or not _giua_duong(poly_hcn(h))]
TGV=[t for t in TGV if t[3]<6 or not _giua_duong(t[:3])]
TG=[t for t in TG if t[3]<6 or not _giua_duong(t[:3])]
print('bo manh via he giua duong',_t0-len(HCN)-len(TGV)-len(TG))
# Hạ mọi ô 4×4 có tâm cách lòng đường phố ≤ 2 stud: lòng đường không bao giờ bị đất nhô lên
duong_gan=binary_dilation(duong,structure=disk(2))
ok=duong_gan
THAP=[]
thap_px=np.zeros_like(phu)
for cx in range(GX0,GX0+NX-4,4):
    for cz in range(GZ0,GZ0+NZ-4,4):
        ci=cx-GX0+2; cj=cz-GZ0+2   # tâm ô 4×4
        if ok[ci,cj]:
            THAP.append((cx//4,cz//4)); thap_px[cx-GX0:cx-GX0+4, cz-GZ0:cz-GZ0+4]=True
# Dốc đất quanh ô bị hạ (rộng ≤ 6 stud) chỗ nào không có vỉa hè / đường che thì lót "tấm nền" ngang mặt đất
vung_doc=binary_dilation(thap_px,structure=disk(3))
# nhà che kín đất bên dưới: không cần lót
_nsn={}
exec(open('/home/claude/map/nha.py',encoding='utf-8').read().split("exec(open('/home/claude/map/graph.py'")[0],_nsn) if False else None
_nsb={}
import io as _io, contextlib as _cl
with _cl.redirect_stdout(_io.StringIO()):
    exec(open('/home/claude/map/bien.py',encoding='utf-8').read(),_nsb)
nha_px=np.zeros_like(phu)
for n_ in _nsb['NHA']:
    cs=[(q[0]*S,-q[1]*S) for q in _nsb['corners'](n_['c'],n_['W'],n_['H'],n_['ang'])]
    xs=[q[0] for q in cs]; zs=[q[1] for q in cs]
    i0=max(0,int(min(xs)-GX0)); i1=min(NX-1,int(max(xs)-GX0)+1); j0=max(0,int(min(zs)-GZ0)); j1=min(NZ-1,int(max(zs)-GZ0)+1)
    if i1<=i0 or j1<=j0: continue
    gi,gj=np.meshgrid(np.arange(i0,i1+1),np.arange(j0,j1+1),indexing='ij')
    m_=MPp(cs).contains_points(np.stack([gi.ravel()+GX0+0.5,gj.ravel()+GZ0+0.5],1)).reshape(gi.shape)
    nha_px[i0:i1+1,j0:j1+1]|=m_
from matplotlib.path import Path as MPh, Path as MP3
ho_path=MPh([(p_[0]*S,-p_[1]*S) for p_ in HO_VIEN])
_hv=[(p_[0]*S,-p_[1]*S) for p_ in HO_VIEN]
def khoang_ho(q):
    best=1e9
    for k_ in range(len(_hv)):
        a_,b_=_hv[k_],_hv[(k_+1)%len(_hv)]
        dx,dz=b_[0]-a_[0],b_[1]-a_[1]; L2=dx*dx+dz*dz
        t_=max(0,min(1,((q[0]-a_[0])*dx+(q[1]-a_[1])*dz)/L2)) if L2 else 0
        best=min(best,math.dist(q,(a_[0]+dx*t_,a_[1]+dz*t_)))
    return best
# coi mép ngoài 1 stud của vỉa hè như chưa che (lót chồng dưới mép vỉa hè), nhưng không lót đè lên lòng đường
# tấm nền cao (4,02): không lót sát mép đường không có vỉa hè (≤ 2 stud), chỗ đó dùng tấm lót nhựa thấp
_gan_duong=binary_dilation(duong,structure=disk(2)) & ~binary_dilation(via,structure=disk(2))
_duong2=binary_dilation(duong,structure=disk(2))   # tấm nền cao luôn cách lòng đường ≥ 2 stud (khe để tấm lót nhựa thấp lấp)
lot=vung_doc & ~binary_erosion(phu,structure=disk(1),border_value=0) & ~nha_px & ~_duong2 & ~_gan_duong
# Điểm đất bị lún (đo trực tiếp trong Studio, ô kề ô hạ): lót thêm cả các ô đó (nới 1 stud), trừ chỗ nhà / sát đường
import json as _js, os as _os
if _os.path.exists('/home/claude/map/ho_vong.json'):
    _hv_px=np.zeros_like(lot)
    for (x_,z_) in _js.load(open('/home/claude/map/ho_vong.json')):
        i_=x_-GX0; j_=z_-GZ0
        if 0<=i_<NX and 0<=j_<NZ: _hv_px[i_,j_]=True
    _hv_px=binary_dilation(_hv_px,structure=np.ones((3,3),dtype=bool))
    _hv_px&=binary_dilation(thap_px,structure=np.ones((11,11),dtype=bool))   # chỉ giữ điểm còn sát ô đất hạ (bỏ điểm cũ đã lỗi thời)
    lot|=_hv_px & ~nha_px & ~_duong2 & ~_gan_duong & ~binary_erosion(phu,structure=disk(1),border_value=0)
# tấm lót nhựa thấp (3,52, nằm dưới lòng đường): dải 3 stud quanh mép lòng đường
lot_nhua=vung_doc & binary_dilation(duong,structure=disk(3)) & ~binary_erosion(duong,structure=disk(1),border_value=0) & ~nha_px & ~binary_erosion(via,structure=disk(1),border_value=0) & ~lot
ii,jj=np.nonzero(lot)
if len(ii):
    pts=np.stack([ii+GX0+0.5,jj+GZ0+0.5],1)
    trong_ho=ho_path.contains_points(pts,radius=-8)   # không lót tấm nền lên mặt hồ / bờ kè
    lot[ii[trong_ho],jj[trong_ho]]=False
ii,jj=np.nonzero(lot_nhua)
if len(ii):
    pts=np.stack([ii+GX0+0.5,jj+GZ0+0.5],1)
    trong_ho=ho_path.contains_points(pts,radius=-8)
    lot_nhua[ii[trong_ho],jj[trong_ho]]=False
def gom_hcn(mask,chon_lop):
    n_=0; dn=np.zeros_like(mask)
    for i in range(NX):
        col=mask[i]
        if not col.any(): continue
        js=np.nonzero(col & ~dn[i])[0]; k=0
        while k<len(js):
            j0=js[k]; j1=j0
            while k+1<len(js) and js[k+1]==j1+1: k+=1; j1=js[k]
            k+=1
            i1=i
            while i1+1<NX and mask[i1+1,j0:j1+1].all() and not dn[i1+1,j0:j1+1].any(): i1+=1
            dn[i:i1+1,j0:j1+1]=True
            _c=(GX0+(i+i1+1)/2, GZ0+(j0+j1+1)/2)
            HCN.append((_c,(i1-i+1)+0.1,(j1-j0+1)+0.1,0.0,chon_lop(_c))); n_+=1
    return n_
# Lót nhựa theo từng đoạn tim đường: tấm dài theo đoạn, rộng hơn lòng đường 2 stud mỗi bên, thấp hơn mặt đường 0,03
# (nằm dưới lòng đường / vỉa hè / nền đất nên chỉ lộ đúng chỗ khe hở). Gần hồ thì bỏ, chỗ đó lót theo lưới ô.
nhua_phu=np.zeros_like(lot_nhua); SO_NHUA=0
for d in D:
    if d['loai']>3: continue
    w=d['w']+2.0; P=d['P']
    for k in range(len(P)-1):
      A_,B_=P[k],P[k+1]; LL=math.dist(A_,B_)
      if LL<0.5: continue
      ns_=max(1,math.ceil(LL/40)); u=nrm(sub(B_,A_)); g=math.atan2(u[1],u[0])
      for t_ in range(ns_):
        a_=add(A_,mul(u,LL*t_/ns_)); b_=add(A_,mul(u,LL*(t_+1)/ns_)); L_=LL/ns_
        m_=mul(add(a_,b_),0.5)
        if khoang_ho(m_)<L_/2+w+10: continue
        h_=(m_,L_+(4.0 if ns_==1 or t_ in (0,ns_-1) else 0.6),2*w,g,10)
        if ns_>1 and t_ not in (0,ns_-1): pass
        elif ns_>1:   # đoạn đầu / cuối: chỉ kéo dài ở phía đầu mút
            ext=2.0; m_=add(m_,mul(u,-ext/2 if t_==0 else ext/2)); h_=(m_,L_+ext+0.3,2*w,g,10)
        HCN.append(h_); SO_NHUA+=1
        Q=poly_hcn(h_); xs=[q[0] for q in Q]; zs=[q[1] for q in Q]
        i0=max(0,int(min(xs)-GX0)); i1=min(NX-1,int(max(xs)-GX0)+1); j0=max(0,int(min(zs)-GZ0)); j1=min(NZ-1,int(max(zs)-GZ0)+1)
        gi,gj=np.meshgrid(np.arange(i0,i1+1),np.arange(j0,j1+1),indexing='ij')
        mm=MPp(Q).contains_points(np.stack([gi.ravel()+GX0+0.5,gj.ravel()+GZ0+0.5],1),radius=-0.75).reshape(gi.shape)
        nhua_phu[i0:i1+1,j0:j1+1]|=mm
con_lai=lot_nhua & ~nhua_phu & ~via & ~duong   # ô có tâm nằm dưới vỉa hè / lòng đường thì đã được che
# Lỗ lẻ đo trong Studio (khe vỉa hè, đầu bó vỉa...): xa đường thì lót tấm nền dưới vỉa hè, sát đường thì lót nhựa thấp
if _os.path.exists('/home/claude/map/ho_le.json'):
    _le=np.zeros_like(lot)
    for (x_,z_) in _js.load(open('/home/claude/map/ho_le.json')):
        i_=x_-GX0; j_=z_-GZ0
        if 0<=i_<NX and 0<=j_<NZ: _le[i_,j_]=True
    _le=binary_dilation(_le,structure=np.ones((3,3),dtype=bool))   # kể cả sát chân nhà: tấm lót lẫn vào khối nhà thì không lộ
    _le&=binary_dilation(thap_px,structure=np.ones((11,11),dtype=bool))
    _cao=_le & ~_duong2 & ~(_gan_duong & ~phu)
    lot|=_cao
    con_lai|=_le & ~_cao & ~lot
print('tam lot nhua theo doan',SO_NHUA,'| theo o',gom_hcn(con_lai,lambda c:10),'pixel',int(con_lai.sum()))
NEN=0; done2=np.zeros_like(lot)
for i in range(NX):
    col=lot[i]
    if not col.any(): continue
    js=np.nonzero(col & ~done2[i])[0]; k=0
    while k<len(js):
        j0=js[k]; j1=j0
        while k+1<len(js) and js[k+1]==j1+1: k+=1; j1=js[k]
        k+=1
        i1=i
        while i1+1<NX and lot[i1+1,j0:j1+1].all() and not done2[i1+1,j0:j1+1].any(): i1+=1
        done2[i:i1+1,j0:j1+1]=True
        _c=(GX0+(i+i1+1)/2, GZ0+(j0+j1+1)/2)
        # trong dải đá lát quanh hồ (≤ 107 stud tính từ mép nước) thì lót đá granite, ngoài ra lót nền bê tông
        _lop=9 if khoang_ho(_c)<=107 else 8
        HCN.append((_c,(i1-i+1)+0.1,(j1-j0+1)+0.1,0.0,_lop)); NEN+=1
print('tam nen lot',NEN,'pixel',int(lot.sum()))
# nén theo hàng: mỗi hàng iz: các đoạn liên tiếp ix
rows=collections.defaultdict(list)
for ix,iz in THAP: rows[iz].append(ix)
RUNS=[]
for iz in sorted(rows):
    xs=sorted(rows[iz]); st=xs[0]; pv=xs[0]
    for x in xs[1:]+[None]:
        if x is None or x!=pv+1:
            RUNS.append((iz,st,pv)); 
            if x is not None: st=x
        if x is not None: pv=x
print('o thap',len(THAP),'runs',len(RUNS))
r1=lambda v: ('%.2f'%v).rstrip('0').rstrip('.') if abs(v)>=0.005 else '0'
r3=lambda v: ('%.3f'%v).rstrip('0').rstrip('.') if abs(v)>=0.0005 else '0'
# ===== Nới mỗi mảnh ra một chút cho các mảnh chồng mép lên nhau, không còn khe hở (vệt tối) giữa các mảnh =====
NOI=0.3
def noi_tg(t):
    # nới mỗi cạnh ra ngoài đúng NOI: với tam giác = phóng to quanh tâm nội tiếp (giữ nguyên góc)
    a,b,c=t[0],t[1],t[2]
    la,lb,lc=math.dist(b,c),math.dist(c,a),math.dist(a,b); per=la+lb+lc
    I=((la*a[0]+lb*b[0]+lc*c[0])/per,(la*a[1]+lb*b[1]+lc*c[1])/per)
    r=r_noi(a,b,c)
    # chỉ nới mảnh mặt đường (vỉa hè, bó vỉa đã cao hơn nên không cần); đỉnh xa nhất dịch ra tối đa 0,3 stud
    if t[3]>5: return t
    xa=max(math.dist(p,I) for p in (a,b,c))
    k=1+min(NOI/r, 0.4/xa)
    ra=lambda p: add(I,mul(sub(p,I),k))
    return (ra(a),ra(b),ra(c),t[3])
HCN=[(m,L_+2*NOI,W+(2*NOI if lop<=5 else 0.04),g,lop) for (m,L_,W,g,lop) in HCN]
TGV=[noi_tg(t) for t in TGV]
TG=[noi_tg(t) for t in TG]
exec(open('/home/claude/map/hau_ky.py',encoding='utf-8').read())

# --- ĐÈN TÍN HIỆU (#66, 23/11): đặt lại cho gọn như ngã tư Hà Nội ---
# Mỗi ngã tư 2 cột ở 2 góc chéo, mỗi cột 2 mặt đèn: 1 mặt cho xe tới gần (cột ở góc phải, trước vạch dừng),
# 1 mặt cho xe phía bên kia nhìn qua ngã tư (cột ở góc phải, bên kia ngã tư). Ngã ba: đủ cột để mọi hướng xe vào đều thấy đèn.
# Cột đứng sát mép bó vỉa trên vỉa hè; kiểm tra trên mặt đường ĐÃ DỰNG XONG, rơi vào lòng đường thì dời, không có chỗ thì bỏ.
_CAO_DEN={1:3.55,2:3.55,3:3.55,4:4.08,5:4.08,6:4.05,7:4.07,8:4.02,9:4.02,10:3.52}
_PS=[]
for h in HCN: _PS.append((_CAO_DEN[h[4]],h[4],poly_hcn(h)))
for t in TGV: _PS.append((_CAO_DEN[t[3]]-0.01,t[3],list(t[:3])))
for t in TG: _PS.append((_CAO_DEN[t[3]]-0.02,t[3],list(t[:3])))
_OD=32.0; _LD=collections.defaultdict(list)
for k,(_,_,P) in enumerate(_PS):
    xs=[q[0] for q in P]; zs=[q[1] for q in P]
    for gx in range(int(math.floor(min(xs)/_OD)),int(math.floor(max(xs)/_OD))+1):
        for gz in range(int(math.floor(min(zs)/_OD)),int(math.floor(max(zs)/_OD))+1):
            _LD[(gx,gz)].append(k)
def _trong(p,P):
    kq=False; j=len(P)-1
    for i in range(len(P)):
        xi,zi=P[i]; xj,zj=P[j]
        if (zi>p[1])!=(zj>p[1]) and p[0]<(xj-xi)*(p[1]-zi)/(zj-zi+1e-12)+xi: kq=not kq
        j=i
    return kq
def lop_tai(p):
    tot=None
    for k in _LD.get((int(math.floor(p[0]/_OD)),int(math.floor(p[1]/_OD))),()):
        c,l,P=_PS[k]
        if (tot is None or c>tot[0]) and _trong(p,P): tot=(c,l)
    return tot[1] if tot else 0
def cho_dung_cot(p):
    # tâm cột và 4 điểm quanh (bán kính 0,6 stud) đều phải là vỉa hè / nền lót, không phải lòng đường, ngõ hay bó vỉa
    for dx,dz in ((0,0),(0.6,0),(-0.6,0),(0,0.6),(0,-0.6)):
        if lop_tai((p[0]+dx,p[1]+dz)) not in (6,8,9): return False
    return True
# BỔ SUNG đèn ở ngã tư lớn mà dữ liệu OSM thiếu (#68, 23/11): như ngoài đời
#  • đường lớn (loại 1) gặp một phố lớn khác (loại ≤ 2), hoặc
#  • 2 phố lớn cắt nhau thành ngã tư đủ (≥ 4 nhánh phố lớn);
#  • ngã ba / ngã tư phố cổ nhỏ không đặt đèn; 2 ngã tư có đèn cách nhau ≥ 120 studs (≈ 34 m), giữ nút đường to hơn.
def _bo_ten(nm): return (not nm) or nm.startswith('Hướng đi') or nm.startswith('Vòng xoay')
# hạng của CẢ con phố: phố có đoạn nào là đường lớn thì cả phố tính là đường lớn (dữ liệu hay ghi lẫn hạng giữa các đoạn)
_HANG_PHO={}
for d in DOAN:
    nm=names[d['ten']-1] if d['ten'] else ''
    if not _bo_ten(nm): _HANG_PHO[nm]=min(_HANG_PHO.get(nm,9),d['loai'])
def _pho_nut(n):
    r={}
    for d in DOAN:
        if n in (d['a']-1,d['b']-1):
            nm=names[d['ten']-1] if d['ten'] else ''
            if _bo_ten(nm) or d['loai']>3: continue
            r[nm]=_HANG_PHO[nm]
    return r
# bỏ đèn OSM ở nút chỉ có nhánh lên / xuống vòng xoay (không vỉa hè, không cần đèn riêng — #66)
coNut=set(n for n in coNut if _pho_nut(n))
_OSM=set(coNut)   # ngã tư có đèn trong dữ liệu OSM gốc
_ung=[]
for n,(A,_) in coreinfo.items():
    if n in coNut: continue
    if sum(1 for a in A if a['loai']<=3)<3: continue
    p_=_pho_nut(n)
    lon=[k for k,v in p_.items() if v<=2]
    co1=any(v==1 for v in p_.values())
    nhanh_lon=sum(1 for a in A if a['loai']<=2)
    if (co1 and len(lon)>=2) or (len(lon)>=2 and nhanh_lon>=4):
        _ung.append((min(p_.values()),-nhanh_lon,n))
_ung.sort()
THEM_DEN=[]
for _,_,n in _ung:
    if all(math.dist(NODE[n],NODE[m])>=120 for m in list(coNut)+THEM_DEN):
        THEM_DEN.append(n)
coNut=set(coNut)|set(THEM_DEN)
print('den bo sung', len(THEM_DEN), sorted(x+1 for x in THEM_DEN))
# LƯỢC BỚT (#69, 23/11): 2 ngã tư có đèn cách nhau ít nhất 150 m (đỡ dày, mỗi chuyến giao ~1–2 đèn).
# Gặp 2 ngã tư sát nhau: giữ ngã tư có đường to hơn (xét 2 phố lớn nhất), cùng cỡ thì giữ ngã tư có trong dữ liệu gốc.
# Vòng quanh Hồ Gươm (#70): chỉ đặt đèn ở chỗ gặp một ĐƯỜNG LỚN khác (Hàng Khay, Tràng Tiền, Tràng Thi, Trần Nguyên Hãn…),
# các phố nhỏ đổ ra hồ thì không có đèn — bờ hồ đỡ dày đèn.
VONG_HO={'Đinh Tiên Hoàng','Lê Thái Tổ'}
def _nut_vong_ho_bo(n):
    p_=_pho_nut(n)
    if not (set(p_)&VONG_HO): return False
    return not any(h==1 for nm,h in p_.items() if nm not in VONG_HO)
coNut=set(n for n in coNut if not _nut_vong_ho_bo(n))
_CACH_DEN=150/0.28
def _uu_tien(n):
    hs=sorted(_pho_nut(n).values())+[9,9]
    return (hs[1],hs[0],0 if n in _OSM else 1,n)
_giu=[]
for n in sorted(coNut,key=_uu_tien):
    if all(math.dist(NODE[n],NODE[m])>=_CACH_DEN for m in _giu): _giu.append(n)
coNut=set(_giu)
print('luoc bot con', len(coNut), 'nga tu (OSM', len(coNut&_OSM), ', bo sung', len(coNut-_OSM), ')')
DEN=[]; _BO_DEN=0
CHUKY=[]   # (nut, xanh pha 1, xanh pha 2, lệch nhịp) — chu kỳ đèn từng ngã tư (#67)
VANG_DEN, DO_CHUNG = 3, 2   # giây vàng, giây cả 2 pha cùng đỏ (cho xe kịp qua ngã tư)
for n in sorted(coNut):
    A,_=coreinfo[n]; c=NODE[n]
    vao=[]   # các nhánh xe được chạy VÀO nút (phố, không tính ngõ)
    for a in A:
        if a['loai']>3: continue
        d=D[a['doan']]
        if d['mc']==1 and a['dau']==0: continue
        if d['mc']==-1 and a['dau']==1: continue
        vao.append(a)
    if not vao: continue
    # PHA ĐÈN (#67): pha 1 = trục đường chính (nhánh to nhất + nhánh gần thẳng hàng với nó), pha 2 = các nhánh cắt ngang.
    # Hai hướng cắt nhau không bao giờ cùng xanh.
    chinh=min(vao,key=lambda a:(a['loai'],-a['w']))
    g0=math.atan2(chinh['u'][1],chinh['u'][0])
    def _pha(a):
        dg=(math.atan2(a['u'][1],a['u'][0])-g0)%math.pi
        return 1 if min(dg,math.pi-dg)<math.pi/4 else 2
    PHA=[_pha(a) for a in vao]
    l1=min(a['loai'] for a,ph in zip(vao,PHA) if ph==1)
    l2=min([a['loai'] for a,ph in zip(vao,PHA) if ph==2] or [9])
    xanh1=25 if l1<=1 else 20
    xanh2=18 if l2<=2 else (14 if l2<=3 else 10)   # 10 giây: không có nhánh pha 2 đi vào (nhường dòng xe nhập / người đi bộ)
    ck=xanh1+xanh2+2*(VANG_DEN+DO_CHUNG)
    lech=(n*17+7)%ck   # mỗi ngã tư lệch nhịp khác nhau, không đổi màu cùng lúc
    CHUKY.append((n,xanh1,xanh2,lech))
    # ứng viên: góc phải trước vạch dừng của từng nhánh vào (dời dần nếu rơi vào lòng đường)
    ung=[]
    for a in vao:
        chon=None
        # góc phải trước vạch dừng; không có vỉa hè thì thử góc trái (đường một chiều / dải phân cách)
        for R in (mul(left(a['u']),-1),left(a['u'])):
            for doc_ in (2,4,6,9,12):
                for ngang in (1.0,1.6,2.4,3.4,4.6):
                    q=add(add(c,mul(a['u'],a['t']+doc_)),mul(R,a['w']+ngang))
                    if cho_dung_cot(q): chon=q; break
                if chon: break
            if chon: break
        if chon: ung.append((a,chon))
        else: _BO_DEN+=1
    def phu(a,p):
        # cột ở p có nằm bên phải, phía trước (gần hoặc bên kia ngã tư) của xe chạy vào theo nhánh a không
        d_=mul(a['u'],-1); R=left(d_); rel=sub(p,c)
        doc_=dot(rel,d_); ngang=dot(rel,R)
        return -(a['t']+14)<=doc_<=70 and a['w']*0.6<=ngang<=70
    con=list(range(len(vao)))
    da=[]
    while con:
        tot=None
        for a0,p in ung:
            if any(math.dist(p,q)<20 for q,_ in da): continue   # không cắm 2 cột sát nhau
            ds=[i for i in con if vao[i] is a0 or phu(vao[i],p)][:2]
            # ưu tiên mặt đèn cho chính nhánh của góc đó
            if any(vao[i] is a0 for i in con) and not any(vao[i] is a0 for i in ds):
                ds=[i for i in con if vao[i] is a0]+ds[:1]
            if ds and (tot is None or len(ds)>len(tot[1])): tot=(p,ds)
        if not tot:
            # còn hướng chưa có đèn: gắn thêm mặt đèn vào cột sẵn có ở phía trước (còn chỗ), hoặc dựng cột riêng
            for i in con:
                a=vao[i]; d_=mul(a['u'],-1); xong=False
                for q,hs in da:
                    rel=sub(q,c)
                    if len(hs)<2 and -(a['t']+14)<=dot(rel,d_)<=70 and abs(dot(rel,left(d_)))<=70:
                        hs.append((a['u'],PHA[i])); xong=True; break
                if not xong:
                    p_=next((p for a0,p in ung if a0 is a and all(math.dist(p,q)>=10 for q,_ in da)),None)
                    if p_: da.append((p_,[(a['u'],PHA[i])])); xong=True
                if not xong: _BO_DEN+=1
            break
        p,ds=tot
        da.append((p,[(vao[i]['u'],PHA[i]) for i in ds]))
        con=[i for i in con if i not in ds]
    for p,hs in da:
        DEN.append((p,hs,n))
print('den tin hieu: nut',len(coNut),'cot',len(DEN),'mat den',sum(len(h) for _,h,_ in DEN),'nhanh khong dat duoc',_BO_DEN)
# --- VẠCH QUA ĐƯỜNG (ngựa vằn) + VẠCH DỪNG ở mọi nhánh phố của ngã tư có đèn (#71) ---
# Lối qua đường ngay sau chỗ bo góc (≈ 3 m bề ngang), sọc trắng ≈ 0,5 m xen khoảng trống ≈ 0,5 m, chừa sát bó vỉa;
# vạch dừng ≈ 0,25 m nằm sau lối qua đường 1,5 stud, chỉ ở phần đường xe chạy VÀO ngã tư (bên phải hướng xe tới).
VACH=[]   # (tâm, dài theo hướng góc, rộng, góc, loại) — loại 1 = sọc ngựa vằn, 2 = vạch dừng
RONG_VACH=10.5; SOC=1.8
CACH_VACH_DUNG=1.2/0.28   # #72: vạch dừng cách mép vạch qua đường 1,2 m
DAI_VACH_VANG=15/0.28     # #72: vạch vàng liền giữa đường 2 chiều (phố lớn) dài 15 m tính từ vạch qua đường trở ra
RONG_VACH_VANG=0.6        # ≈ 17 cm
def _tren_duong(p): return lop_tai(p) in (1,2,3)
# #73: kẻ theo ĐÚNG HƯỚNG CON ĐƯỜNG tại chỗ kẻ (lấy theo đường gấp khúc của đoạn phố), không theo hướng ở tâm ngã tư;
# 2 nhánh mà ở chỗ kẻ vạch gần song song (< 25°) và sát cạnh nhau (đường đôi bị tách thành 2 nhánh một chiều) = 1 con đường: 1 dải vạch liền suốt;
# sọc đè lên sọc của nhánh khác ở cùng ngã tư thì bỏ.
def _theo_duong(P,s_):
    # điểm và hướng (đơn vị) tại khoảng cách s_ dọc đường gấp khúc P (đi từ ngã tư ra)
    for i in range(len(P)-1):
        L=math.dist(P[i],P[i+1])
        if s_<=L or i==len(P)-2:
            t_=min(max(s_/L,0),1) if L>0 else 0
            u_=nrm(sub(P[i+1],P[i]))
            return add(P[i],mul(sub(P[i+1],P[i]),t_)),u_
        s_-=L
def _hcn_dinh(c_,dai,rong,g):
    ux,uz=math.cos(g),math.sin(g); nx,nz=-uz,ux
    return [(c_[0]+ux*dai/2+nx*rong/2,c_[1]+uz*dai/2+nz*rong/2),(c_[0]-ux*dai/2+nx*rong/2,c_[1]-uz*dai/2+nz*rong/2),
            (c_[0]-ux*dai/2-nx*rong/2,c_[1]-uz*dai/2-nz*rong/2),(c_[0]+ux*dai/2-nx*rong/2,c_[1]+uz*dai/2-nz*rong/2)]
def _de_nhau(A_,B_):
    # 2 hình chữ nhật (4 đỉnh) có chồng lên nhau không (định lý trục tách)
    for Q in (A_,B_):
        for i in range(4):
            e=sub(Q[(i+1)%4],Q[i]); ax_=(-e[1],e[0])
            pa=[dot(v,ax_) for v in A_]; pb=[dot(v,ax_) for v in B_]
            if max(pa)<min(pb)-0.05 or max(pb)<min(pa)-0.05: return False
    return True
for n in sorted(coNut):
    A,_=coreinfo[n]; c=NODE[n]
    nhanh=[]
    for a in A:
        if a['loai']>3: continue
        d=D[a['doan']]
        P=d['P'] if a['dau']==0 else d['P'][::-1]
        nhanh.append((a,d,P))
    # gom nhánh gần cùng hướng VÀ chạy sát cạnh nhau (đường đôi) thành 1 nhóm
    def _doi(x,y):
        # 2 làn của đường đôi: ở chỗ kẻ vạch, 2 đường gần song song (lệch < 25°) và nằm sát cạnh nhau
        if dot(x[0]['u'],y[0]['u'])<math.cos(math.radians(50)): return False
        s_=max(x[0]['t'],y[0]['t'])+8
        (px,tx),(py,ty)=_theo_duong(x[2],s_),_theo_duong(y[2],s_)
        if dot(tx,ty)<math.cos(math.radians(25)): return False
        return abs(dot(sub(px,py),left(nrm(add(tx,ty)))))<x[0]['w']+y[0]['w']+15
    nhom=[]
    for x in nhanh:
        for g_ in nhom:
            if any(_doi(x,y) for y in g_): g_.append(x); break
        else: nhom.append([x])
    soc_nut=[]   # (đỉnh, nhóm) các sọc đã kẻ ở ngã tư này
    for g_ in nhom:
        d0=max(x[0]['t'] for x in g_)+1.5; tam_doc=d0+RONG_VACH/2
        diem=[_theo_duong(P,tam_doc) for _,_,P in g_]
        um=nrm((sum(t_[1][0] for t_ in diem),sum(t_[1][1] for t_ in diem)))
        Rm=mul(left(um),-1); gm=math.atan2(um[1],um[0])
        cr=(sum(t_[0][0] for t_ in diem)/len(diem),sum(t_[0][1] for t_ in diem)/len(diem))
        ngang=[dot(sub(t_[0],cr),Rm) for t_ in diem]
        lo=min(ng-x[0]['w'] for ng,x in zip(ngang,g_))+0.6; hi=max(ng+x[0]['w'] for ng,x in zip(ngang,g_))-0.6
        k=lo+SOC/2
        while k<=hi-SOC/2+1e-6:
            p_=add(cr,mul(Rm,k))
            if _tren_duong(p_) and _tren_duong(add(p_,mul(um,RONG_VACH/2-0.3))) and _tren_duong(add(p_,mul(um,-RONG_VACH/2+0.3))):
                Q=_hcn_dinh(p_,RONG_VACH,SOC,gm)
                if not any(gg is not g_ and _de_nhau(Q,QQ) for QQ,gg in soc_nut):
                    VACH.append((p_,RONG_VACH,SOC,gm,1)); soc_nut.append((Q,g_))
            k+=2*SOC
        for (a,d,P),(pt,tg),ng in zip(g_,diem,ngang):
            # vạch vàng liền giữa đường (phố lớn 2 chiều), uốn theo đường gấp khúc
            if d['mc']==0 and a['loai']<=2:
                L_doan=sum(math.dist(P[i],P[i+1]) for i in range(len(P)-1))
                bat=d0+RONG_VACH; het=min(bat+DAI_VACH_VANG, L_doan/2)
                x_=bat
                while x_+2<=het and _tren_duong(_theo_duong(P,x_+2)[0]): x_+=2
                s_=bat
                while s_<x_-0.5:
                    s2=min(s_+6,x_)
                    p1,_=_theo_duong(P,s_); p2,_=_theo_duong(P,s2)
                    if math.dist(p1,p2)>0.5:
                        uu=nrm(sub(p2,p1))
                        VACH.append((((p1[0]+p2[0])/2,(p1[1]+p2[1])/2),math.dist(p1,p2)+0.3,RONG_VACH_VANG,math.atan2(uu[1],uu[0]),3))
                    s_=s2
            if (d['mc']==1 and a['dau']==0) or (d['mc']==-1 and a['dau']==1): continue   # nhánh chỉ có xe đi RA
            k0,k1=(ng+0.6,ng+a['w']-0.6) if d['mc']==0 else (ng-a['w']+0.6,ng+a['w']-0.6)
            p_=add(add(cr,mul(um,RONG_VACH/2+CACH_VACH_DUNG+0.45)),mul(Rm,(k0+k1)/2))
            if _tren_duong(p_) and _tren_duong(add(p_,mul(Rm,(k1-k0)/2-0.3))) and _tren_duong(add(p_,mul(Rm,-(k1-k0)/2+0.3))):
                VACH.append((p_,0.9,k1-k0,gm,2))
print('vach ke duong: soc',sum(1 for v in VACH if v[4]==1),'vach dung',sum(1 for v in VACH if v[4]==2),'vach vang',sum(1 for v in VACH if v[4]==3),'dai TB %.0f studs'%(sum(v[1] for v in VACH if v[4]==3)/max(1,sum(1 for v in VACH if v[4]==3))))
L=['--!nonstrict',
'-- HinhDuongKhu1 (ModuleScript, ServerStorage/ServerModules) — TỰ SINH từ OpenStreetMap, không sửa tay.',
'-- Hình mặt đường / vỉa hè / bó vỉa / dốc đầu ngõ / đèn tín hiệu đã tính sẵn cho công cụ DungKhu1 (chỉ dùng lúc dựng map trong Studio).',
'-- Đơn vị studs, trục X = Đông, Z = Nam. lop: 1–3 lòng đường phố, 4–5 ngõ, 6 vỉa hè, 7 bó vỉa.',
'-- hcn = {x, z, dai, rong, goc(rad, hướng của "dai"), lop}',
'-- tgv = tam giác vuông {xA, zA, xB, zB, xC, zC, lop} (A là góc vuông) → 1 khối nêm',
'-- tg  = tam giác thường {xA, zA, xB, zB, xC, zC, lop} → 2 khối nêm',
'-- doc = dốc đầu ngõ {xThap, zThap, xCao, zCao, rong}',
'-- den = cột đèn tín hiệu {x, z, huongX, huongZ, nut, huongX2, huongZ2, pha1, pha2}: mặt đèn nhìn theo hướng (huongX, huongZ) về phía xe đang tới; mặt thứ 2 (0,0 = không có); pha 1 = trục chính, 2 = đường cắt ngang',
'local H = {}']
def dump(name,rows,fmt,per=6):
    L.append('H.%s = {'%name)
    for i in range(0,len(rows),per):
        L.append('\t'+' '.join('{'+fmt(r)+'},' for r in rows[i:i+per]))
    L.append('}')
dump('hcn',HCN,lambda h: ','.join([r1(h[0][0]),r1(h[0][1]),r1(h[1]),r1(h[2]),r3(h[3]),str(h[4])]))
dump('tgv',TGV,lambda t: ','.join([r1(t[0][0]),r1(t[0][1]),r1(t[1][0]),r1(t[1][1]),r1(t[2][0]),r1(t[2][1]),str(t[3])]))
dump('tg',TG,lambda t: ','.join([r1(t[0][0]),r1(t[0][1]),r1(t[1][0]),r1(t[1][1]),r1(t[2][0]),r1(t[2][1]),str(t[3])]))
dump('doc',DOC,lambda d: ','.join([r1(d[0][0]),r1(d[0][1]),r1(d[1][0]),r1(d[1][1]),r1(d[2])]))
def _den(d):
    (u1,p1)=d[1][0]; (u2,p2)=d[1][1] if len(d[1])>1 else ((0,0),0)
    return ','.join([r1(d[0][0]),r1(d[0][1]),r3(u1[0]),r3(u1[1]),str(d[2]+1),r3(u2[0]),r3(u2[1]),str(p1),str(p2)])
dump('den',DEN,_den)
L.append('-- chuKy = chu kỳ đèn từng ngã tư {nut, xanhPha1, xanhPha2, lechNhip} (giây); vàng %d giây, cả 2 pha cùng đỏ %d giây'%(VANG_DEN,DO_CHUNG))
dump('chuKy',CHUKY,lambda c: '%d,%d,%d,%d'%(c[0]+1,c[1],c[2],c[3]))
L.append('-- vach = vạch sơn trên mặt đường ở ngã tư có đèn {x, z, dai, rong, goc, loai}: loai 1 = sọc vạch qua đường (ngựa vằn), 2 = vạch dừng, 3 = vạch vàng liền giữa đường 2 chiều')
dump('vach',VACH,lambda v: ','.join([r1(v[0][0]),r1(v[0][1]),r1(v[1]),r1(v[2]),r3(v[3]),str(v[4])]))
L.append('-- thap = các dãy ô Terrain 4×4 được hạ xuống y = 2: {iz, ixDau, ixCuoi} (ô ix phủ x từ ix*4 tới ix*4+4)')
dump('thap',RUNS,lambda r: '%d,%d,%d'%r,per=12)
L.append('return H')
txt='\n'.join(L)+'\n'
open('/mnt/user-data/outputs/HinhDuongKhu1.luau','w',encoding='utf-8').write(txt)
import os; print('HCN',len(HCN),'TGV',len(TGV),'TG',len(TG),'DOC',len(DOC),'DEN',len(DEN),'bytes',os.path.getsize('/mnt/user-data/outputs/HinhDuongKhu1.luau'))
