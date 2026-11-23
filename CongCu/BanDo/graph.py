import sys; sys.path.insert(0,'/home/claude/map')
exec(open('/home/claude/map/draw.py',encoding='utf-8').read().split("fig,ax=")[0])
S=1/0.28  # studs/m
CONNECT={'primary','secondary','tertiary','primary_link','secondary_link','residential','living_street','pedestrian','unclassified'}
def keep(w):
    k=loai(w)
    if k=='khongten':
        return 'khongten' if w['tags']['highway'] in CONNECT else None
    return k
def loai_code(w,k):
    h=w['tags']['highway']
    if k=='cut': return 5
    if k=='ngo': return 4
    if h in('primary','secondary','primary_link','secondary_link'): return 1
    if k=='lon': return 2
    return 3
WIDTH={1:(12,3),2:(9,2.5),3:(6.5,2.0),4:(3.2,0),5:(3.2,0)}
LIMIT={1:60,2:50,3:30,4:30,5:30}
inside=lambda nid: nid in nodes and poly.contains_point(nodes[nid])
pieces=[]
for w in sel:
    k=keep(w)
    if not k: continue
    code=loai_code(w,k) if k!='khongten' else (1 if w['tags']['highway'] in('primary','secondary','primary_link','secondary_link') else (2 if w['tags']['highway']=='tertiary' else 3))
    cur=[]
    for nid in w['nds']:
        if inside(nid): cur.append(nid)
        else:
            if len(cur)>1: pieces.append((w,code,cur))
            cur=[]
    if len(cur)>1: pieces.append((w,code,cur))
use=collections.Counter()
for w,c,p in pieces:
    for i,n in enumerate(p): use[n]+= 1 if i in(0,len(p)-1) else 2
use2=collections.Counter()
for w,c,p in pieces:
    for n in p: use2[n]+=1
edges=[]
for w,c,p in pieces:
    start=0
    for i in range(1,len(p)):
        n=p[i]
        if i==len(p)-1 or use2[n]>=2:
            edges.append((w,c,p[start:i+1])); start=i
# cắt ngõ cụt còn tối đa 60 m tính từ đầu nối với phố
def cut60(pts_ids):
    # đầu có bậc>1 là đầu nối
    a,b=pts_ids[0],pts_ids[-1]
    if use2[a]<2 and use2[b]>=2: pts_ids=pts_ids[::-1]
    out=[pts_ids[0]]; L=0; P=[nodes[pts_ids[0]]]
    for n in pts_ids[1:]:
        d=math.dist(P[-1],nodes[n])
        if L+d>60:
            t=(60-L)/d; q=(P[-1][0]+(nodes[n][0]-P[-1][0])*t, P[-1][1]+(nodes[n][1]-P[-1][1])*t)
            P.append(q); return P,True
        L+=d; P.append(nodes[n])
    return P,False
def dp(P,eps=1.0):
    if len(P)<3: return P
    a,b=P[0],P[-1]; dx,dy=b[0]-a[0],b[1]-a[1]; L=math.hypot(dx,dy) or 1e-9
    dmax,idx=0,0
    for i in range(1,len(P)-1):
        d=abs(dy*(P[i][0]-a[0])-dx*(P[i][1]-a[1]))/L
        if d>dmax: dmax,idx=d,i
    if dmax>eps: return dp(P[:idx+1],eps)[:-1]+dp(P[idx:],eps)
    return [a,b]
# gộp nút
nid_index={}; NUT=[]
def node_idx(key,pt):
    if key not in nid_index: nid_index[key]=len(NUT)+1; NUT.append(pt)
    return nid_index[key]
SUA_TEN = {'Tố Tịch': 'Tô Tịch'}  # tên sai dấu trong dữ liệu OpenStreetMap (22/11)
def gon(nm):
    for p in ('Phố ','Đường '):
        if nm.startswith(p): return nm[len(p):]
    return nm
names=[]; name_idx={}
def nm_idx(nm):
    nm=gon(nm) if nm else ''
    nm=SUA_TEN.get(nm, nm)
    if nm not in name_idx: name_idx[nm]=len(names)+1; names.append(nm)
    return name_idx[nm]
# Phố được GIỮ MỘT CHIỀU trong game (#65, phương án B). Các phố khác dù OSM ghi oneway vẫn cho đi hai chiều.
GIU_MOT_CHIEU={
    'Đinh Tiên Hoàng','Lê Thái Tổ',                                   # vòng quanh Hồ Gươm
    'Trần Quang Khải','Tràng Tiền','Hướng đi Trần Quang Khải','Hướng đi cầu Chương Dương',
    'Vòng xoay Cầu Chương Dương','Vòng xoay Đường Thành - Hàng Da',   # đường đôi có dải phân cách, vòng xoay
    'Hàng Đường','Hàng Ngang','Hàng Đào',                              # trục phố cổ (phố đi bộ cuối tuần)
}
DOAN=[]; cutcount=0
for w,c,ids in edges:
    t=w['tags']
    if c==5:
        P,_=cut60(ids); cutcount+=1
        a=node_idx(ids[0] if use2[ids[0]]>=2 else ids[-1],P[0])
        b=node_idx(('cut',w['id'],len(DOAN)),P[-1])
    else:
        P=[nodes[n] for n in ids]; a=node_idx(ids[0],P[0]); b=node_idx(ids[-1],P[-1])
    P=dp(P)
    if a==b and len(P)<3: continue
    mc=1 if t.get('oneway') in('yes','1') else (-1 if t.get('oneway')=='-1' else 0)
    # #65 (phương án B, 23/11): chỉ giữ một chiều ở phố đặc trưng, còn lại cho hai chiều để người chơi đỡ lòng vòng.
    # Nhánh nối không tên của đường lớn (loại 1: Trần Quang Khải, Tràng Tiền, Đinh Tiên Hoàng) vẫn giữ một chiều.
    _ten=SUA_TEN.get(gon(t['name']),gon(t['name'])) if t.get('name') else ''
    if mc and not (_ten in GIU_MOT_CHIEU or (not _ten and c==1)): mc=0
    rong,vh=WIDTH[c]
    if t.get('lanes','').isdigit() and c<=2: rong=max(rong,min(4,int(t['lanes']))*3.2)
    DOAN.append(dict(a=a,b=b,ten=nm_idx(t.get('name')),loai=c,mc=mc,gh=LIMIT[c],rong=rong,vh=vh,P=P))
# nối đầu đường "lơ lửng" (bậc 1, không phải ngõ cụt) vào nút gần nhất trong 9 m: OSM đôi khi vẽ hở 1 khúc ở ngã ba
degc=collections.Counter()
for d in DOAN: degc[d['a']]+=1; degc[d['b']]+=1
noi=0
for d in DOAN:
    if d['loai']==5: continue
    for dau in ('a','b'):
        nn=d[dau]
        if degc[nn]!=1: continue
        p=NUT[nn-1]; other=d['b' if dau=='a' else 'a']
        best=None
        for j,q in enumerate(NUT):
            if j+1 in (nn,other) or degc[j+1]==0: continue
            dd=math.dist(p,q)
            if dd<9 and (best is None or dd<best[0]): best=(dd,j+1)
        if best:
            j=best[1]; degc[nn]-=1; degc[j]+=1; d[dau]=j
            if dau=='a': d['P']=[NUT[j-1]]+d['P'][1:]
            else: d['P']=d['P'][:-1]+[NUT[j-1]]
            noi+=1
print('noi dau lo lung',noi)
# giữ thành phần liên thông lớn nhất
adj=collections.defaultdict(set)
for d in DOAN: adj[d['a']].add(d['b']); adj[d['b']].add(d['a'])
seen=set(); comps=[]
for s in adj:
    if s in seen: continue
    st=[s]; comp=set()
    while st:
        u=st.pop()
        if u in comp: continue
        comp.add(u); st.extend(adj[u]-comp)
    seen|=comp; comps.append(comp)
comps.sort(key=len,reverse=True)
big=comps[0]
print('comps',[len(c) for c in comps[:8]], 'total',len(comps))
DOAN=[d for d in DOAN if d['a'] in big]
segs=sum(len(d['P'])-1 for d in DOAN); verts=sum(len(d['P'])-2 for d in DOAN)
print('nut',len(NUT),'doan',len(DOAN),'segs',segs,'verts',verts,'cut',sum(1 for d in DOAN if d['loai']==5),'ten',len(names))
