# Sinh hình học mặt đường / vỉa hè / bó vỉa / nút giao / đèn tín hiệu cho Khu 1 (đơn vị studs, trục Roblox)
exec(open('/home/claude/map/graph.py',encoding='utf-8').read())
import math, collections
def RX(p): return (p[0]*S, -p[1]*S)          # mét (Đông, Bắc) -> studs (X, Z)
NODE=[RX(p) for p in NUT]                     # chỉ số 0-based = nút (i+1)
D=[]
for d in DOAN:
    P=[RX(p) for p in d['P']]
    D.append(dict(a=d['a']-1,b=d['b']-1,loai=d['loai'],mc=d['mc'],w=d['rong']*S/2,s=d['vh']*S,P=P))
def sub(a,b): return (a[0]-b[0],a[1]-b[1])
def add(a,b): return (a[0]+b[0],a[1]+b[1])
def mul(a,k): return (a[0]*k,a[1]*k)
def dot(a,b): return a[0]*b[0]+a[1]*b[1]
def crs(a,b): return a[0]*b[1]-a[1]*b[0]
def nrm(a):
    L=math.hypot(*a); return (a[0]/L,a[1]/L) if L>1e-9 else (1,0)
def left(u): return (-u[1],u[0])
# --- các nhánh tại mỗi nút ---
arms=collections.defaultdict(list)
def _diem_tren(P,t):
    acc=0.0
    for k in range(len(P)-1):
        l=math.dist(P[k],P[k+1])
        if acc+l>=t:
            f=(t-acc)/l if l>0 else 0; return (P[k][0]+(P[k+1][0]-P[k][0])*f,P[k][1]+(P[k+1][1]-P[k][1])*f)
        acc+=l
    return P[-1]
def huong_nhanh(P):
    # hướng nhánh = hướng dây cung từ nút tới điểm cách nút LA (≤ 40 stud) trên đường: bỏ qua các khúc gãy nhỏ sát nút
    L=sum(math.dist(P[k],P[k+1]) for k in range(len(P)-1))
    LA=min(40.0,0.45*L)
    Pc=_diem_tren(P,LA); Pd=_diem_tren(P[::-1],LA)
    return nrm(sub(Pc,P[0])),nrm(sub(Pd,P[-1])),LA,Pc,Pd
# gộp các đoạn nối tiếp nhau qua nút chỉ có 2 đầu đoạn (OSM hay cắt 1 phố thành nhiều đoạn ngắn) nếu cùng loại, cùng bề rộng, cùng chiều
def _dao(d):
    d=dict(d); d['P']=d['P'][::-1]; d['a'],d['b']=d['b'],d['a']; d['mc']=-d['mc']; return d
GOP=0
while True:
    dau=collections.defaultdict(list)
    for i,d in enumerate(D):
        if d is None: continue
        dau[d['a']].append((i,0)); dau[d['b']].append((i,1))
    xong=True
    for n_,lst in dau.items():
        if len(lst)!=2: continue
        (i,ei),(j,ej)=lst
        if i==j: continue
        di,dj=D[i],D[j]
        if di['loai']!=dj['loai'] or abs(di['w']-dj['w'])>0.01 or abs(di['s']-dj['s'])>0.01: continue
        A_=di if ei==1 else _dao(di); B_=dj if ej==0 else _dao(dj)
        if A_['mc']!=B_['mc'] or A_['a']==B_['b']: continue
        moi=dict(A_); moi['P']=A_['P']+B_['P'][1:]; moi['b']=B_['b']
        D[i]=moi; D[j]=None; GOP+=1; xong=False
        break
    if xong: break
D=[d for d in D if d is not None]
# làm thẳng khúc sát nút của mọi đường: đi theo dây cung tới điểm cách nút LA (≤ 40 stud), sau đó theo đúng hình đường
LAM_THANG=0
for d in D:
    P=d['P']
    if len(P)<3 or math.dist(P[0],P[-1])<1e-6: continue
    _,_,LA,Pc,Pd=huong_nhanh(P)
    acc=[0.0]
    for k in range(len(P)-1): acc.append(acc[-1]+math.dist(P[k],P[k+1]))
    Lt=acc[-1]
    giua=[P[k] for k in range(1,len(P)-1) if acc[k]>LA+0.5 and Lt-acc[k]>LA+0.5]
    P2=[P[0],Pc]+giua+[Pd,P[-1]]
    P3=[P2[0]]
    for q in P2[1:]:
        if math.dist(q,P3[-1])>0.3: P3.append(q)
    if len(P3)>=2 and P3!=P: d['P']=P3; LAM_THANG+=1
# bo cong các chỗ gãy khúc ≥ 10° trên thân đường (mép đường, vỉa hè, bó vỉa uốn mềm thay vì gãy góc)
BO_CONG=0
for d in D:
    P=d['P']
    if len(P)<3: continue
    ws=d['w']+d['s']
    out=[P[0]]
    for k in range(1,len(P)-1):
        A_,B_,C_=P[k-1],P[k],P[k+1]
        u1=nrm(sub(B_,A_)); u2=nrm(sub(C_,B_))
        th=math.acos(max(-1.0,min(1.0,dot(u1,u2))))
        if th<math.radians(10) or th>math.radians(100):
            out.append(B_); continue
        Rf=max(3*ws,40.0)
        lim=0.45*min(math.dist(A_,B_),math.dist(B_,C_))
        td=Rf*math.tan(th/2)
        if td>lim:
            Rf=lim/math.tan(th/2); td=lim
        if Rf<ws+2:
            out.append(B_); continue
        T1=sub(B_,mul(u1,td)); T2=add(B_,mul(u2,td))
        sg=1 if crs(u1,u2)>0 else -1
        O_=add(T1,mul(left(u1),sg*Rf))
        f0=math.atan2(T1[1]-O_[1],T1[0]-O_[0]); df=sg*th
        nseg=max(2,math.ceil(th*Rf/6.0))
        for j in range(nseg+1):
            f=f0+df*j/nseg
            out.append((O_[0]+Rf*math.cos(f),O_[1]+Rf*math.sin(f)))
        BO_CONG+=1
    out.append(P[-1])
    d['P']=out
for i,d in enumerate(D):
    P=d['P']
    if math.dist(P[0],P[-1])<1e-6 and len(P)<3: continue
    ua=nrm(sub(P[1],P[0])); ub=nrm(sub(P[-2],P[-1]))
    arms[d['a']].append(dict(doan=i,dau=0,u=ua,w=d['w'],s=d['s'],loai=d['loai']))
    arms[d['b']].append(dict(doan=i,dau=1,u=ub,w=d['w'],s=d['s'],loai=d['loai']))
def giao(p,u,q,v):
    # p + u*t = q + v*k  -> trả về (t,k) hoặc None
    den=crs(u,v)
    if abs(den)<0.17: return None   # gần song song (< ~10°)
    w=sub(q,p); return (crs(w,v)/den, crs(w,u)/den)
HCN=[]   # {x,z,dai,rong,goc,lop}: tấm chữ nhật, dai theo hướng goc
TGV=[]   # tam giác vuông: (A vuông, B, C, lop)  -> 1 khối nêm
TG=[]    # tam giác thường: (A,B,C,lop) -> 2 khối nêm
DOC=[]   # dốc đầu ngõ: (x1,z1,x2,z2,rong): thấp ở 1, cao ở 2
BOVIA=[] # bó vỉa: đoạn thẳng (x1,z1,x2,z2) dọc mép lòng đường, nằm phía vỉa hè, kèm hướng pháp tuyến
LOP_DUONG=lambda loai: loai           # 1..5
LOP_VH=6
def tri(a,b,c,lop):
    if abs(crs(sub(b,a),sub(c,a)))<0.05: return
    TG.append((a,b,c,lop))
def quad(p0,p1,p2,p3,lop):
    tri(p0,p1,p2,lop); tri(p0,p2,p3,lop)
def la_cut(nn):
    # nút "cụt": chỉ 1 nhánh, hoặc mọi nhánh cùng một hướng (đầu khép của vòng xuyến / 2 làn tách đôi)
    A_=arms[nn]
    if len(A_)==1: return True
    u0=A_[0]['u']
    return all(dot(a_['u'],u0)>math.cos(math.radians(15)) for a_ in A_)
setback={}  # (nut, doan, dau) -> t
def _dodai(P): return sum(math.dist(P[i],P[i+1]) for i in range(len(P)-1))
DAI_DOAN=[_dodai(d['P']) for d in D]
CHORD_BO=2.5   # mỗi đoạn cung bo vỉa dài ≤ 2,5 stud
TRON_LAP=[]    # tam giác lấp lòng đường ở góc bo tròn (một phần nằm dưới vỉa hè)
def thu_bo_tron(c,a,b,ang):
    # Góc vỉa hè giữa 2 phố (đều có vỉa hè): bo tròn mép bó vỉa theo cung bán kính R ≈ 0,8 bề rộng vỉa hè.
    # Tâm cung O nằm phía vỉa hè, tiếp xúc 2 mép lòng đường tại Ta, Tb; góc ngoài (phía nhà) Co giữ vuông.
    if a['loai']>3 or b['loai']>3 or a['s']<=0 or b['s']<=0: return None
    if not (math.radians(25)<ang<math.radians(170)): return None
    na=left(a['u']); nb=left(b['u'])
    po=add(c,mul(na,a['w']+a['s'])); qo=add(c,mul(nb,-(b['w']+b['s'])))
    go=giao(po,a['u'],qo,b['u'])
    if not go or go[0]<-0.5 or go[1]<-0.5 or go[0]>CAP+20 or go[1]>CAP+20: return None
    Co=add(po,mul(a['u'],go[0]))
    if dot(sub(Co,c),a['u'])>CAP-1 or dot(sub(Co,c),b['u'])>CAP-1: return None   # góc quá nhọn: giữ kiểu cũ
    # giới hạn lùi: không quá góc ngoài vỉa hè (như góc vuông cũ) hoặc 45% chiều dài đoạn
    la=max(min(CAP,0.45*DAI_DOAN[a['doan']]),dot(sub(Co,c),a['u'])); lb=max(min(CAP,0.45*DAI_DOAN[b['doan']]),dot(sub(Co,c),b['u']))
    smin=min(a['s'],b['s']); R=0.8*smin
    while R>=1.5:
        pa_=add(c,mul(na,a['w']+R)); pb_=add(c,mul(nb,-(b['w']+R)))
        g=giao(pa_,a['u'],pb_,b['u'])
        if g:
            O=add(pa_,mul(a['u'],g[0]))
            Ta=sub(O,mul(na,R)); Tb=add(O,mul(nb,R))
            ta=dot(sub(Ta,c),a['u']); tb=dot(sub(Tb,c),b['u'])
            if 0.3<=ta<=min(la,CAP-1) and 0.3<=tb<=min(lb,CAP-1):
                f0=math.atan2(-na[1],-na[0]); f1=math.atan2(nb[1],nb[0])
                df=(f1-f0+math.pi)%(2*math.pi)-math.pi
                n_=max(2,math.ceil(abs(df)*R/CHORD_BO))
                pts=[add(O,(R*math.cos(f0+df*k/n_),R*math.sin(f0+df*k/n_))) for k in range(n_+1)]
                pts[0]=Ta; pts[-1]=Tb
                ben=lambda p_: crs(sub(Tb,Ta),sub(p_,Ta))
                if ben(Co)*ben(c)<0 and min(math.dist(Co,q) for q in pts)>=0.6*smin:
                    return ('tron',O,R,Ta,Tb,Co,pts)
        R*=0.75
    return None
coreinfo={}
CAP=60.0
for n,A in arms.items():
    c=NODE[n]
    A.sort(key=lambda a: math.atan2(a['u'][1],a['u'][0]))
    for a in A: a['t']=0.0
    m=len(A)
    if m==1:
        continue
    corners=[]
    for i in range(m):
        a=A[i]; b=A[(i+1)%m]
        na=left(a['u']); nb=left(b['u'])
        ang=(math.atan2(b['u'][1],b['u'][0])-math.atan2(a['u'][1],a['u'][0]))%(2*math.pi)
        if m==2 and i==1: pass
        res=None
        if ang<math.radians(170):
            pa=add(c,mul(na,a['w'])); pb=add(c,mul(nb,-b['w']))
            g=giao(pa,a['u'],pb,b['u'])
            if g and g[0]>-0.5 and g[1]>-0.5 and g[0]<CAP and g[1]<CAP:
                Cr=add(pa,mul(a['u'],g[0]))
                po=add(c,mul(na,a['w']+a['s'])); qo=add(c,mul(nb,-(b['w']+b['s'])))
                go=giao(po,a['u'],qo,b['u'])
                Co=add(po,mul(a['u'],go[0])) if go and go[0]>-0.5 and go[1]>-0.5 and go[0]<CAP+20 and go[1]<CAP+20 else None
                res=('loi',Cr,Co)
            else:
                res=('vat',)
        elif ang<=math.radians(190):
            res=('thang',)
        else:
            pa=add(c,mul(na,a['w'])); pb=add(c,mul(nb,-b['w']))
            g=giao(pa,a['u'],pb,b['u'])
            po=add(c,mul(na,a['w']+a['s'])); qo=add(c,mul(nb,-(b['w']+b['s'])))
            go=giao(po,a['u'],qo,b['u'])
            if g and go and g[0]<=0.01 and g[1]<=0.01 and g[0]>-CAP and g[1]>-CAP and go[0]<=0.01 and go[0]>-CAP-20:
                res=('lom',add(pa,mul(a['u'],g[0])),add(po,mul(a['u'],go[0])))
            else:
                res=('thang',)
        if res[0] in ('loi','vat'):
            tr=thu_bo_tron(c,a,b,ang)
            if tr: res=tr
        corners.append(res)
        if res[0]=='tron':
            _,O_,R_,Ta_,Tb_,Co_,_p=res
            a['t']=max(a['t'],dot(sub(Ta_,c),a['u']),dot(sub(Co_,c),a['u']))
            b['t']=max(b['t'],dot(sub(Tb_,c),b['u']),dot(sub(Co_,c),b['u']))
        if res[0]=='loi':
            _,Cr,Co=res
            for arm in (a,b):
                arm['t']=max(arm['t'],dot(sub(Cr,c),arm['u']))
            if Co:
                for arm in (a,b):
                    if arm['loai']<=3: arm['t']=max(arm['t'],dot(sub(Co,c),arm['u']))
    # ngõ ở nút có phố: lùi tới mép bó vỉa (đã có); dốc sẽ đi qua bề rộng vỉa hè của phố
    for a in A: a['t']=min(max(a['t'],0.0),CAP)
    coreinfo[n]=(A,corners)
    for a in A: setback[(n,a['doan'],a['dau'])]=a['t']
# --- dựng nút giao (lõi) + góc vỉa hè ---
def ptarm(c,a,t,off): return add(add(c,mul(a['u'],t)),mul(left(a['u']),off))
# --- dựng thân từng đoạn đường ---
def cut(P,t0,t1):
    seg=[math.dist(P[i],P[i+1]) for i in range(len(P)-1)]; L=sum(seg)
    if L-t0-t1<0.3: return None
    def at(t):
        acc=0
        for i,l in enumerate(seg):
            if acc+l>=t-1e-9:
                f=(t-acc)/l if l>0 else 0; return i,(P[i][0]+(P[i+1][0]-P[i][0])*f,P[i][1]+(P[i+1][1]-P[i][1])*f)
            acc+=l
        return len(seg)-1,P[-1]
    i0,p0=at(t0); i1,p1=at(L-t1)
    Q=[p0]+[P[k] for k in range(i0+1,i1+1)]+[p1]
    out=[Q[0]]
    for q in Q[1:]:
        if math.dist(q,out[-1])>0.05: out.append(q)
    return out if len(out)>=2 else None
def offsets(Q,d):
    out=[]
    for k in range(len(Q)):
        if k==0: u=nrm(sub(Q[1],Q[0])); n=left(u); out.append(add(Q[0],mul(n,d))); continue
        if k==len(Q)-1: u=nrm(sub(Q[-1],Q[-2])); n=left(u); out.append(add(Q[-1],mul(n,d))); continue
        u1=nrm(sub(Q[k],Q[k-1])); u2=nrm(sub(Q[k+1],Q[k]))
        n1=left(u1); n2=left(u2); nb=nrm(add(n1,n2)); cs=max(dot(nb,n1),0.35)
        out.append(add(Q[k],mul(nb,d/cs)))
    return out
def trap(base,u,d1,d2,a1,b1,a2,b2,lop):
    # hình thang giữa 2 đường song song (lệch d1, d2 so với trục u qua base); đoạn [a1,b1] trên d1, [a2,b2] trên d2
    n=left(u)
    P=lambda s_,d_: add(add(base,mul(u,s_)),mul(n,d_))
    if abs(d2-d1)<0.05: return
    lo,hi=max(a1,a2),min(b1,b2)
    if hi-lo<0.2:
        quad(P(a1,d1),P(b1,d1),P(b2,d2),P(a2,d2),lop); return
    mid=P((lo+hi)/2,(d1+d2)/2)
    HCN.append((mid,hi-lo,abs(d2-d1),math.atan2(u[1],u[0]),lop))
    if abs(a1-a2)>0.05:
        if a1<a2: TGV.append((P(a2,d1),P(a1,d1),P(a2,d2),lop))
        else: TGV.append((P(a1,d2),P(a2,d2),P(a1,d1),lop))
    if abs(b1-b2)>0.05:
        if b1>b2: TGV.append((P(b2,d1),P(b1,d1),P(b2,d2),lop))
        else: TGV.append((P(b1,d2),P(b2,d2),P(b1,d1),lop))
def strip(Q,d1,d2,lop):
    o1=offsets(Q,d1); o2=offsets(Q,d2)
    for k in range(len(Q)-1):
        u=nrm(sub(Q[k+1],Q[k])); n=left(u); base=Q[k]
        def fr(p): q=sub(p,base); return dot(q,u)
        trap(base,u,d1,d2,fr(o1[k]),fr(o1[k+1]),fr(o2[k]),fr(o2[k+1]),lop)
def polyline_segs(pts,phia):
    for k in range(len(pts)-1):
        u=nrm(sub(pts[k+1],pts[k])); BOVIA.append((pts[k],pts[k+1],mul(left(u),phia)))
NODE_RANGE={}
for n,(A,corners) in coreinfo.items():
    _bd=(len(HCN),len(TGV),len(TG),len(BOVIA))
    c=NODE[n]; m=len(A)
    phoMax=min(a['loai'] for a in A)
    lopLoi=phoMax if phoMax<=3 else 4
    # lòng đường mỗi nhánh kéo từ tâm nút ra tới chỗ lùi
    for a in A:
        if a['t']>0.2:
            HCN.append((add(c,mul(a['u'],a['t']/2)),a['t'],2*a['w'],math.atan2(a['u'][1],a['u'][0]),lopLoi))
    for i in range(m):
        a=A[i]; b=A[(i+1)%m]; cr=corners[i]
        PaL=ptarm(c,a,a['t'],a['w']); PbR=ptarm(c,b,b['t'],-b['w'])
        A0=ptarm(c,a,0,a['w']); B0=ptarm(c,b,0,-b['w'])
        coVH=(a['s']>0 or b['s']>0) and not (lopLoi<=3 and a['loai']>3 and b['loai']>3)
        kieu=cr[0]
        if kieu=='tron':
            _,O,R,Ta,Tb,Co,pts=cr
            ta=dot(sub(Ta,c),a['u']); tb=dot(sub(Tb,c),b['u'])
            TRON_LAP.append((c,Ta,Tb)); tri(c,Ta,Tb,lopLoi)   # lòng đường lấp tới dây cung (phần lấn dưới vỉa hè bị vỉa hè che)
            trap(c,a['u'],a['w'],a['w']+a['s'],ta,a['t'],dot(sub(Co,c),a['u']),a['t'],LOP_VH)
            trap(c,b['u'],-b['w'],-(b['w']+b['s']),tb,b['t'],dot(sub(Co,c),b['u']),b['t'],LOP_VH)
            for k in range(len(pts)-1): tri(Co,pts[k],pts[k+1],LOP_VH)
            if a['t']-ta>0.2: BOVIA.append((Ta,PaL,left(a['u'])))
            for k in range(len(pts)-1):
                BOVIA.append((pts[k],pts[k+1],sub(O,mul(add(pts[k],pts[k+1]),0.5))))
            if b['t']-tb>0.2: BOVIA.append((Tb,PbR,mul(left(b['u']),-1)))
            continue
        if kieu=='loi':
            _,Cr,Co=cr
            ga=dot(sub(Cr,c),a['u']); gb=dot(sub(Cr,c),b['u'])
            if ga<0: tri(c,PaL,Cr,lopLoi)
            if gb<0: tri(c,Cr,PbR,lopLoi)
            if coVH:
                if Co:
                    # góc nhọn: góc ngoài Co có thể nằm xa hơn chỗ lùi t (bị chặn CAP) → cắt phẳng tại t, không để mảnh bị xoắn
                    oa=min(dot(sub(Co,c),a['u']),a['t']); ob=min(dot(sub(Co,c),b['u']),b['t'])
                    trap(c,a['u'],a['w'],a['w']+a['s'],ga,a['t'],oa,a['t'],LOP_VH)
                    trap(c,b['u'],-b['w'],-(b['w']+b['s']),gb,b['t'],ob,b['t'],LOP_VH)
                    if oa<dot(sub(Co,c),a['u'])-0.05 or ob<dot(sub(Co,c),b['u'])-0.05:
                        tri(Cr,ptarm(c,a,oa,a['w']+a['s']),ptarm(c,b,ob,-(b['w']+b['s'])),LOP_VH)
                BOVIA.append((PaL,Cr,left(a['u']))); BOVIA.append((Cr,PbR,mul(left(b['u']),-1)))
        elif kieu=='vat':
            tri(c,PaL,PbR,lopLoi)
            if coVH:
                A2=ptarm(c,a,a['t'],a['w']+a['s']); B2=ptarm(c,b,b['t'],-(b['w']+b['s']))
                quad(PaL,PbR,B2,A2,LOP_VH); BOVIA.append((PaL,PbR,sub(mul(add(PaL,PbR),0.5),c)))
        elif kieu=='thang':
            tri(c,A0,B0,lopLoi)
            if coVH:
                trap(c,a['u'],a['w'],a['w']+a['s'],0,a['t'],0,a['t'],LOP_VH)
                trap(c,b['u'],-b['w'],-(b['w']+b['s']),0,b['t'],0,b['t'],LOP_VH)
                quad(A0,B0,ptarm(c,b,0,-(b['w']+b['s'])),ptarm(c,a,0,a['w']+a['s']),LOP_VH)
                if a['t']>0.2: BOVIA.append((A0,PaL,left(a['u'])))
                if b['t']>0.2: BOVIA.append((B0,PbR,mul(left(b['u']),-1)))
                BOVIA.append((A0,B0,sub(mul(add(A0,B0),0.5),c)))
        else:  # 'lom': góc ngoài của chỗ rẽ, mép đường 2 nhánh gặp nhau ở X (phía sau tâm nút)
            _,X,Xo=cr
            quad(c,A0,X,B0,lopLoi)
            if coVH:
                trap(c,a['u'],a['w'],a['w']+a['s'],dot(sub(X,c),a['u']),a['t'],dot(sub(Xo,c),a['u']),a['t'],LOP_VH)
                trap(c,b['u'],-b['w'],-(b['w']+b['s']),dot(sub(X,c),b['u']),b['t'],dot(sub(Xo,c),b['u']),b['t'],LOP_VH)
                BOVIA.append((X,PaL,left(a['u']))); BOVIA.append((X,PbR,mul(left(b['u']),-1)))
    NODE_RANGE[n]=(_bd,(len(HCN),len(TGV),len(TG),len(BOVIA)))
CORE_H,CORE_TGV,CORE_TG=len(HCN),len(TGV),len(TG)
ngoDoc=0
LECH_DAU=[0]
for i,d in enumerate(D):
    P=d['P']
    if math.dist(P[0],P[-1])<1e-6 and len(P)<3: continue
    ta=setback.get((d['a'],i,0),0.0); tb=setback.get((d['b'],i,1),0.0)
    # ngõ nối vào phố: đoạn dốc ở đầu ngõ
    docA=docB=0.0
    if d['loai']>=4:
        for nn,dau in ((d['a'],0),(d['b'],1)):
            if nn in coreinfo and min(x['loai'] for x in coreinfo[nn][0])<=3:
                # dốc dài bằng bề rộng vỉa hè lớn nhất ở nút (tối thiểu 4 studs)
                sv=max([x['s'] for x in coreinfo[nn][0]]+[4.0])
                if dau==0: docA=sv
                else: docB=sv
    # thân đoạn: bắt đầu tại điểm lùi trên đường thẳng của nhánh (khớp với lõi nút), bỏ các điểm uốn nằm trong vùng lùi
    ua=nrm(sub(P[1],P[0])); ub=nrm(sub(P[-2],P[-1]))
    Sa=add(P[0],mul(ua,ta)); Sb=add(P[-1],mul(ub,tb))
    acc=[0.0]
    for k in range(len(P)-1): acc.append(acc[-1]+math.dist(P[k],P[k+1]))
    Ltot=acc[-1]
    mid=[P[k] for k in range(1,len(P)-1) if acc[k]>ta+0.5 and Ltot-acc[k]>tb+0.5]
    Q=[Sa]+mid+[Sb]
    if math.dist(Sa,Sb)<0.3 or Ltot-ta-tb<0.3 or (not mid and dot(sub(Sb,Sa),ua)<=0.3):
        Q=None
    if not Q: continue
    # thân đoạn luôn bắt đầu / kết thúc bằng một khúc ngắn đúng hướng nhánh ở nút → mép đường, bó vỉa nối khít với góc nút (không bị gãy bậc)
    if len(Q)>=2 and math.dist(Q[0],Q[1])>2.5 and dot(nrm(sub(Q[1],Q[0])),ua)<math.cos(math.radians(0.5)):
        Q.insert(1,add(Q[0],mul(ua,1.0))); LECH_DAU[0]+=1
    if len(Q)>=2 and math.dist(Q[-1],Q[-2])>2.5 and dot(nrm(sub(Q[-2],Q[-1])),ub)<math.cos(math.radians(0.5)):
        Q.insert(len(Q)-1,add(Q[-1],mul(ub,1.0))); LECH_DAU[0]+=1
    w,s=d['w'],d['s']
    if d['loai']>=4 and (docA or docB):
        # tách phần dốc
        L=sum(math.dist(Q[k],Q[k+1]) for k in range(len(Q)-1))
        if docA+docB>L-0.5: docA=docB=0
        if docA:
            u=nrm(sub(Q[1],Q[0])); p2=add(Q[0],mul(u,docA)); DOC.append((Q[0],p2,2*w)); ngoDoc+=1
        if docB:
            u=nrm(sub(Q[-2],Q[-1])); p2=add(Q[-1],mul(u,docB)); DOC.append((Q[-1],p2,2*w)); ngoDoc+=1
        Q2=cut(Q,docA,docB)
        if Q2: strip(Q2,-w,w,d['loai'])
    else:
        strip(Q,-w,w,d['loai'])
    if s>0:
        strip(Q,w,w+s,LOP_VH); strip(Q,-(w+s),-w,LOP_VH)
        # đầu cụt của phố (nút chỉ có 1 nhánh): vỉa hè chắn ngang cuối đường + bó vỉa
        for nn,dau in ((d['a'],0),(d['b'],1)):
            if not la_cut(nn) or d['loai']>3: continue
            if len(arms[nn])>1 and arms[nn][0]['doan']!=i: continue   # nút có nhiều nhánh: chỉ dựng 1 lần
            E=Q[0] if dau==0 else Q[-1]
            u=nrm(sub(Q[1],Q[0])) if dau==0 else nrm(sub(Q[-2],Q[-1]))   # hướng từ đầu cụt vào trong đường
            nl=left(u)
            HCN.append((add(E,mul(u,-s/2)),s,2*(w+s),math.atan2(u[1],u[0]),LOP_VH))
            BOVIA.append((add(add(E,mul(nl,w+0.9)),mul(u,0)),add(E,mul(nl,-(w+0.9))),mul(u,-1)))
        polyline_segs(offsets(Q,w),1); polyline_segs(offsets(Q,-w),-1)
pass
#print('HCN',len(HCN),'TGV',len(TGV),'TG',len(TG),'DOC',len(DOC),'BOVIA',len(BOVIA))
#print('parts ~', len(HCN)+len(TGV)+2*len(TG)+len(DOC)+len(BOVIA))
print('chen khuc dau dung huong',LECH_DAU[0],'lam thang',LAM_THANG,'bo cong',BO_CONG,'gop doan',GOP)
deg=collections.Counter(len(A) for A,_ in coreinfo.values())
print('deg',sorted(deg.items()))
print('TG lop',collections.Counter(t[3] for t in TG))
# --- đèn tín hiệu: gom nút OSM highway=traffic_signals về nút giao gần nhất ---
import xml.etree.ElementTree as ET
_r=ET.parse('/home/claude/map/khu1.osm').getroot()
sig=[]
for nd in _r.iter('node'):
    tg={x.get('k'):x.get('v') for x in nd.findall('tag')}
    if tg.get('highway')=='traffic_signals':
        sig.append(RX(((float(nd.get('lon'))-LON0)*KX,(float(nd.get('lat'))-LAT0)*KY)))
coNut=set()
for p in sig:
    best=None
    for n,(A,_) in coreinfo.items():
        if len(A)<3 or min(a['loai'] for a in A)>3: continue
        dd=math.dist(p,NODE[n])
        if dd<40*S and (best is None or dd<best[0]): best=(dd,n)
    if best: coNut.add(best[1])
DEN=[]  # (x,z,huongX,huongZ,nut): cột đèn đứng trên vỉa hè bên phải hướng xe tới, mặt đèn nhìn về phía xe tới
for n in sorted(coNut):
    A,_=coreinfo[n]; c=NODE[n]
    for a in A:
        if a['loai']>3: continue
        d=D[a['doan']]
        # xe có chạy VÀO nút theo nhánh này không (đường một chiều)
        if d['mc']==1 and a['dau']==0: continue
        if d['mc']==-1 and a['dau']==1: continue
        lech=a['w']+max(a['s'],4)*0.5
        p=add(add(c,mul(a['u'],a['t']+2)),mul(left(a['u']),-lech))
        DEN.append((p,a['u'],n))
print('tin hieu OSM',len(sig),'nut co den',len(coNut),'cot den',len(DEN))
