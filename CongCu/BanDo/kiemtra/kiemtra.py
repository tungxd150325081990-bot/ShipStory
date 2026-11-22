# Kiểm tra mặt đường toàn bản đồ bằng ảnh raster 0,25 stud: lớp nào lộ lên trên cùng ở mỗi điểm
import sys, math, io, contextlib, collections, json
import numpy as np
_np_nz=np.nonzero
from PIL import Image, ImageDraw
from scipy.ndimage import label, binary_dilation
G={}
with contextlib.redirect_stdout(io.StringIO()):
    exec(open('/home/claude/map/xuat_duong.py',encoding='utf-8').read(),G)
HCN,TGV,TG,DOC,RUNS=G['HCN'],G['TGV'],G['TG'],G['DOC'],G['RUNS']
poly_hcn=G['poly_hcn']; left=G['left']; nrm=G['nrm']; sub=G['sub']; add=G['add']; mul=G['mul']
CAO={1:3.55,2:3.55,3:3.55,4:4.08,5:4.08,6:4.05,7:4.07,8:4.02,9:4.02,10:3.52}
# mã lớp hiển thị
MA={1:1,2:1,3:1,4:2,5:2,6:3,7:4,8:5,9:5,10:6}   # 1 đường,2 ngõ,3 vỉa hè,4 bó vỉa,5 nền lót,6 nhựa thấp, 7 dốc
pieces=[]
for h in HCN: pieces.append((CAO[h[4]],MA[h[4]],poly_hcn(h)))
for t in TGV: pieces.append((CAO[t[3]]-0.01,MA[t[3]],list(t[:3])))
for t in TG: pieces.append((CAO[t[3]]-0.02,MA[t[3]],list(t[:3])))
for a_,b_,wd in DOC:
    u=nrm(sub(b_,a_)); n=left(u)
    pieces.append((3.8,7,[add(a_,mul(n,wd/2)),add(b_,mul(n,wd/2)),add(b_,mul(n,-wd/2)),add(a_,mul(n,-wd/2))]))
pieces.sort(key=lambda p:p[0])
thap=set()
for iz,a,b in RUNS:
    for ix in range(a,b+1): thap.add((ix,iz))
RES=4  # px / stud
T=128  # stud / ô
bb=collections.defaultdict(list)
for k,(h,m,P) in enumerate(pieces):
    xs=[q[0] for q in P]; zs=[q[1] for q in P]
    for gx in range(int(math.floor(min(xs)/T)),int(math.floor(max(xs)/T))+1):
        for gz in range(int(math.floor(min(zs)/T)),int(math.floor(max(zs)/T))+1):
            bb[(gx,gz)].append(k)
TEN={0:'dat',8:'datthap',1:'duong',2:'ngo',3:'viahe',4:'bovia',5:'nenlot',6:'nhua',7:'doc'}
loi=collections.defaultdict(list)
def ghi(kieu,mask,ox,oz,minpx=1):
    lab,n=label(mask,structure=np.ones((3,3)))
    if n==0: return
    idx=np.arange(1,n+1)
    cnt=np.bincount(lab.ravel(),minlength=n+1)
    ys,xs=np.nonzero(lab)
    sx=np.bincount(lab[ys,xs],weights=xs,minlength=n+1); sy=np.bincount(lab[ys,xs],weights=ys,minlength=n+1)
    for i in idx:
        if cnt[i]>=minpx:
            loi[kieu].append((round(ox+sx[i]/cnt[i]/RES,1),round(oz+sy[i]/cnt[i]/RES,1),int(cnt[i])))
for (gx,gz),ks in bb.items():
    ox,oz=gx*T,gz*T; N=T*RES
    img=Image.new('L',(N,N),0)
    # đất: ô hạ = 8
    dr=ImageDraw.Draw(img)
    for ix in range(ox//4,(ox+T)//4):
        for iz in range(oz//4,(oz+T)//4):
            if (ix,iz) in thap:
                x0=(ix*4-ox)*RES; z0=(iz*4-oz)*RES
                dr.rectangle([x0,z0,x0+4*RES-1,z0+4*RES-1],fill=8)
    for k in ks:
        h,m,P=pieces[k]
        dr.polygon([((q[0]-ox)*RES,(q[1]-oz)*RES) for q in P],fill=m)
    A=np.array(img)
    D=(A==1); V=(A==3); B=(A==4); Nl=(A==5); Nh=(A==6); Dt=(A==0); Dth=(A==8)
    duongLike=D|Nh
    k4=np.array([[0,1,0],[1,1,1],[0,1,0]],bool)
    gan=binary_dilation(duongLike,structure=k4)
    ghi('viahe_sat_duong',V&gan,ox,oz,2)        # vỉa hè chạm thẳng lòng đường (thiếu bó vỉa)
    ghi('nenlot_sat_duong',Nl&gan,ox,oz,2)      # nền lót chạm lòng đường
    ghi('dat_sat_duong',Dt&binary_dilation(D,structure=k4),ox,oz,2)   # đất cao chạm lòng đường
    ghi('ho_dat',Dth,ox,oz,1)                   # đất hạ lộ ra
    # mảnh vụn: cụm vỉa hè/bó vỉa/nền lót nhỏ nằm lọt trong lòng đường
    cao=V|B|Nl
    lab,n=label(cao,structure=np.ones((3,3)))
    if n:
        cnt=np.bincount(lab.ravel())
        vien=binary_dilation(cao,structure=np.ones((3,3)))&~cao
        for i in range(1,n+1):
            if cnt[i]<=16*RES*RES:   # ≤ 16 stud²
                m_=lab==i
                yy,xx=_np_nz(m_)
                if yy.min()==0 or xx.min()==0 or yy.max()==N-1 or xx.max()==N-1: continue
                rim=binary_dilation(m_,structure=np.ones((3,3)))&~m_
                if rim.sum()>0 and (duongLike[rim].mean()>0.7):
                    ys,xs=np.nonzero(m_)
                    loi['manh_vun'].append((round(ox+xs.mean()/RES,1),round(oz+ys.mean()/RES,1),int(cnt[i])))
out={k:v for k,v in loi.items()}
json.dump(out,open('/home/claude/map/kiemtra/loi.json','w'))
for k,v in out.items():
    tot=sum(c for *_,c in v)
    print(k,len(v),'cum',round(tot/RES/RES,1),'stud2')
