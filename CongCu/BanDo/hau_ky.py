# Hậu kỳ mặt đường (chạy trong xuat_duong.py, sau khi nới mảnh, trước khi xuất):
# vẽ toàn bộ mảnh lên ảnh raster 0,25 stud theo thứ tự độ cao (lớp nào lộ lên trên cùng thì thấy),
#  1) bỏ mảnh vụn vỉa hè / bó vỉa / nền lót nằm lọt giữa lòng đường
#  2) chỗ vỉa hè / nền lót chạm thẳng lòng đường mà không có bó vỉa -> thêm bó vỉa dọc theo mép đó
import numpy as _np
from PIL import Image as _Img, ImageDraw as _Drw
from scipy.ndimage import label as _label, binary_dilation as _dil
_CAO={1:3.55,2:3.55,3:3.55,4:4.08,5:4.08,6:4.05,7:4.07,8:4.02,9:4.02,10:3.52}
_MA={1:1,2:1,3:1,4:2,5:2,6:3,7:4,8:5,9:5,10:6}
_RES=4; _T=128; _VIEN=4
_thap=set()
for _iz,_a,_b in RUNS:
    for _ix in range(_a,_b+1): _thap.add((_ix,_iz))
def _manh():
    ps=[]
    for i,h in enumerate(HCN): ps.append((_CAO[h[4]],_MA[h[4]],poly_hcn(h),('h',i)))
    for i,t in enumerate(TGV): ps.append((_CAO[t[3]]-0.01,_MA[t[3]],list(t[:3]),('v',i)))
    for i,t in enumerate(TG): ps.append((_CAO[t[3]]-0.02,_MA[t[3]],list(t[:3]),('g',i)))
    for a_,b_,wd in DOC:
        u=nrm(sub(b_,a_)); n=left(u)
        ps.append((3.8,7,[add(a_,mul(n,wd/2)),add(b_,mul(n,wd/2)),add(b_,mul(n,-wd/2)),add(a_,mul(n,-wd/2))],('d',0)))
    ps.sort(key=lambda p:p[0])
    return ps
def _o_luoi(ps):
    bb={}
    for k,(h,m,P,_) in enumerate(ps):
        xs=[q[0] for q in P]; zs=[q[1] for q in P]
        for gx in range(int(math.floor((min(xs)-_VIEN)/_T)),int(math.floor((max(xs)+_VIEN)/_T))+1):
            for gz in range(int(math.floor((min(zs)-_VIEN)/_T)),int(math.floor((max(zs)+_VIEN)/_T))+1):
                bb.setdefault((gx,gz),[]).append(k)
    return bb
def _ve(ps,ks,ox,oz):
    # ảnh phủ vùng [ox-VIEN, ox+T+VIEN)
    N=(_T+2*_VIEN)*_RES; x0=ox-_VIEN; z0=oz-_VIEN
    img=_Img.new('L',(N,N),0); dr=_Drw.Draw(img)
    for ix in range(int(x0//4),int((x0+_T+2*_VIEN)//4)+1):
        for iz in range(int(z0//4),int((z0+_T+2*_VIEN)//4)+1):
            if (ix,iz) in _thap:
                dr.rectangle([(ix*4-x0)*_RES,(iz*4-z0)*_RES,(ix*4+4-x0)*_RES-1,(iz*4+4-z0)*_RES-1],fill=8)
    for k in ks:
        h,m,P,_=ps[k]
        dr.polygon([((q[0]-x0)*_RES,(q[1]-z0)*_RES) for q in P],fill=m)
    return _np.array(img),x0,z0
_K4=_np.array([[0,1,0],[1,1,1],[0,1,0]],bool)
_K8=_np.ones((3,3),bool)

# ---------- 0) lấp khe hở cạnh dốc ngõ / dải đảo giữa đường bằng vỉa hè ----------
# Vùng lộ nền lót / nhựa thấp / đất hạ (không phải đất thường) nhỏ, nằm kẹp giữa vỉa hè – bó vỉa – dốc ngõ:
# phủ bằng vỉa hè theo bao lồi của vùng (không cho lấn lòng đường)
from scipy.spatial import ConvexHull as _Hull
_ps=_manh(); _bb=_o_luoi(_ps)
_lap=[]
for (gx,gz),ks in _bb.items():
    ox,oz=gx*_T,gz*_T
    A,x0,z0=_ve(_ps,ks,ox,oz)
    N=A.shape[0]
    khe=(A==5)|(A==6)|(A==8)
    lab,n=_label(khe,structure=_K4)
    if not n: continue
    cnt=_np.bincount(lab.ravel())
    canh=_dil((A==4)|(A==7),structure=_K4)
    for i in range(1,n+1):
        if cnt[i]<6 or cnt[i]>150*_RES*_RES: continue
        ys,xs=_np.nonzero(lab==i)
        if xs.min()==0 or ys.min()==0 or xs.max()==N-1 or ys.max()==N-1: continue
        cx=x0+xs.mean()/_RES; cz=z0+ys.mean()/_RES
        if not (ox<=cx<ox+_T and oz<=cz<oz+_T): continue
        m_=_np.zeros(A.shape,bool); m_[ys,xs]=True
        gan_doc=(_dil(A==7,structure=_K4)&m_).any()
        gan_bv=(canh&m_).any()
        if not gan_bv: continue
        if not gan_doc:
            # dải nền lót lộ cạnh bó vỉa (đảo giữa đường...): chỉ xét cụm ≥ 2 stud² chủ yếu là nền lót
            if cnt[i]<2*_RES*_RES or (A[ys,xs]==5).mean()<0.5: continue
        # điểm góc các ô ảnh -> bao lồi
        P=_np.concatenate([_np.stack([xs+a,ys+b],1) for a in (0,1) for b in (0,1)]).astype(float)
        try: H=_Hull(P)
        except Exception: continue
        V=P[H.vertices]
        img=_Img.new('L',(N,N),0); _Drw.Draw(img).polygon([tuple(v) for v in V],fill=1)
        hm=_np.array(img).astype(bool)
        # bao lồi không được đè lên lòng đường / nhà... (chỉ cho phép đè khe, vỉa hè, bó vỉa, dốc, đất)
        de_duong=(hm&(A==1)).sum()
        if de_duong>0.03*hm.sum()+2: continue
        Vw=[(x0+v[0]/_RES, z0+v[1]/_RES) for v in V]
        gon=True
        while gon and len(Vw)>3:
            gon=False
            for k in range(len(Vw)):
                a_,b_,c_=Vw[k-1],Vw[k],Vw[(k+1)%len(Vw)]
                if abs(crs(sub(b_,a_),sub(c_,a_)))<0.15*math.dist(a_,c_):   # đỉnh lệch < 0,075 stud
                    Vw.pop(k); gon=True; break
        for k in range(1,len(Vw)-1):
            _lap.append((Vw[0],Vw[k],Vw[k+1],6))
TG+=_lap
print('hau ky: lap khe bang via he',len(_lap),'tam giac')

# ---------- 1) mảnh vụn ----------
_ps=_manh(); _bb=_o_luoi(_ps)
_bo=set()
for (gx,gz),ks in _bb.items():
    ox,oz=gx*_T,gz*_T
    A,x0,z0=_ve(_ps,ks,ox,oz)
    duongL=(A==1)|(A==6)
    cao=(A==3)|(A==4)|(A==5)
    lab,n=_label(cao,structure=_K8)
    if not n: continue
    cnt=_np.bincount(lab.ravel())
    N=A.shape[0]
    for i in range(1,n+1):
        if cnt[i]>4*_RES*_RES: continue          # chỉ xét cụm ≤ 4 stud²
        ys,xs=_np.nonzero(lab==i)
        if xs.min()==0 or ys.min()==0 or xs.max()==N-1 or ys.max()==N-1: continue
        cx=x0+xs.mean()/_RES; cz=z0+ys.mean()/_RES
        if not (ox<=cx<ox+_T and oz<=cz<oz+_T): continue
        m_=_np.zeros_like(cao); m_[ys,xs]=True
        rim=_dil(m_,structure=_K8)&~m_
        if duongL[rim].mean()<0.85: continue
        bx0,bx1=x0+xs.min()/_RES-0.3,x0+(xs.max()+1)/_RES+0.3
        bz0,bz1=z0+ys.min()/_RES-0.3,z0+(ys.max()+1)/_RES+0.3
        # bỏ mọi mảnh cao (lớp ≥ 6, trừ nền lót nhựa) có tâm nằm trong cụm
        for k in ks:
            h,m,P,ref=_ps[k]
            if m not in (3,4,5): continue
            px=sum(q[0] for q in P)/len(P); pz=sum(q[1] for q in P)/len(P)
            if bx0<=px<=bx1 and bz0<=pz<=bz1:
                ix=int((px-x0)*_RES); iz=int((pz-z0)*_RES)
                if 0<=ix<N and 0<=iz<N and (lab[iz,ix]==i or max(abs(q[0]-px)+abs(q[1]-pz) for q in P)<3):
                    _bo.add(ref)
_tr=len(HCN)+len(TGV)+len(TG)
HCN=[h for i,h in enumerate(HCN) if ('h',i) not in _bo]
TGV=[t for i,t in enumerate(TGV) if ('v',i) not in _bo]
TG=[t for i,t in enumerate(TG) if ('g',i) not in _bo]
print('hau ky: bo manh vun',_tr-len(HCN)-len(TGV)-len(TG))

# ---------- 2) bó vỉa bổ sung ----------
def _thang(pts,nr):
    # tách cụm điểm biên thành các đoạn thẳng (sai lệch ≤ 0,3 stud)
    out=[]
    st=[pts]
    while st:
        P=st.pop()
        if len(P)<4: continue
        c=P.mean(0); U,S_,Vt=_np.linalg.svd(P-c,full_matrices=False); d=Vt[0]
        pr=(P-c)@d; res=(P-c)@_np.array([-d[1],d[0]])
        if _np.abs(res).max()>0.3 and pr.max()-pr.min()>1.5:
            med=_np.median(pr); st.append(P[pr<=med]); st.append(P[pr>med]); continue
        out.append((c,d,pr.min(),pr.max()))
    return out
_ps=_manh(); _bb=_o_luoi(_ps)
_moi=[]
for (gx,gz),ks in _bb.items():
    ox,oz=gx*_T,gz*_T
    A,x0,z0=_ve(_ps,ks,ox,oz)
    duongL=(A==1)|(A==6)
    bien=((A==3)|(A==5)) & _dil(duongL,structure=_K4)
    lab,n=_label(bien,structure=_K8)
    if not n: continue
    cnt=_np.bincount(lab.ravel())
    for i in range(1,n+1):
        if cnt[i]<8: continue      # cụm 1–7 điểm ảnh: răng cưa do vẽ raster cạnh xiên, bỏ qua
        ys,xs=_np.nonzero(lab==i)
        P=_np.stack([x0+(xs+0.5)/_RES, z0+(ys+0.5)/_RES],1)
        # hướng về phía lòng đường: cộng dồn các ô đường kề bên
        vx=vz=0.0
        for dx,dz in ((1,0),(-1,0),(0,1),(0,-1)):
            yy=_np.clip(ys+dz,0,A.shape[0]-1); xx=_np.clip(xs+dx,0,A.shape[1]-1)
            k_=duongL[yy,xx]; vx+=dx*k_.sum(); vz+=dz*k_.sum()
        for c,d,a,b in _thang(P,None):
            if b-a<1.0: continue
            nrm_=_np.array([-d[1],d[0]])
            if nrm_[0]*vx+nrm_[1]*vz<0: nrm_=-nrm_          # nrm_ chỉ về phía lòng đường
            mid=c+d*(a+b)/2
            if not (ox<=mid[0]<ox+_T and oz<=mid[1]<oz+_T): continue
            mep=mid+nrm_*(0.5/_RES)                          # mép thật giữa ô vỉa hè và ô đường
            tam=mep-nrm_*0.45
            _moi.append(((float(tam[0]),float(tam[1])),float(b-a)+2.0/_RES+0.3,0.94,math.atan2(d[1],d[0]),7))
HCN+= _moi
print('hau ky: bo via bo sung',len(_moi))
