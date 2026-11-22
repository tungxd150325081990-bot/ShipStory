exec(open('/home/claude/map/ho.py',encoding='utf-8').read().split('import matplotlib; matplotlib.use')[0])
exec(open('/home/claude/map/nha.py',encoding='utf-8').read().split("exec(open('/home/claude/map/graph.py'")[1].split("\n",1)[1])
NHA=[n for n in NHA if not any(inlake(p) for p in corners(n['c'],n['W'],n['H'],n['ang'])+[n['c']])]
print('nha sau khi bo cho de len ho',len(NHA))
# Biển tên phố: ở mỗi ngã ba/ngã tư, mỗi phố có tên đi ra từ nút đặt 1 biển ở góc bên phải
inc=collections.defaultdict(list)
for i,d in enumerate(DOAN):
    inc[d['a']].append((i,0)); inc[d['b']].append((i,1))
BIEN=[]; seen=set()
for n,lst in inc.items():
    if len(lst)<3: continue
    rmax=max(DOAN[i]['rong']/2+DOAN[i]['vh'] for i,_ in lst)
    for i,end in lst:
        d=DOAN[i]
        if d['loai']>3: continue
        ten=names[d['ten']-1]
        if not ten or (n,ten) in seen: continue
        seen.add((n,ten))
        P=d['P'] if end==0 else d['P'][::-1]
        a,b=P[0],P[1]; L=math.dist(a,b)
        if L<12: continue
        ux,uy=(b[0]-a[0])/L,(b[1]-a[1])/L; rx,ry=uy,-ux   # bên phải theo hướng đi ra
        off=min(rmax+3, L*0.4); side=d['rong']/2+d['vh']*0.7+0.3
        x=a[0]+ux*off+rx*side; y=a[1]+uy*off+ry*side
        BIEN.append((x,y,math.atan2(uy,ux),ten,d['loai']))
print('bien',len(BIEN))
# ===== Số nhà: mỗi nhà lấy mặt tiền quay ra phố gần nhất; số lẻ bên trái, số chẵn bên phải tính từ đầu phố =====
# đầu phố = đầu gần Hồ Gươm hơn (phố cổ Hà Nội đánh số từ phía hồ ra)
HO_TAM=(sum(p[0] for p in D[0])/len(D[0]), sum(p[1] for p in D[0])/len(D[0]))
byname=collections.defaultdict(list)
for i,d in enumerate(DOAN):
    nm=names[d['ten']-1]
    if nm: byname[nm].append(i)
import heapq
# vị trí dọc phố của từng nút (khoảng cách đi dọc phố từ đầu phố)
VT={}
for nm,ids in byname.items():
    adj=collections.defaultdict(list)
    for i in ids:
        d=DOAN[i]; L_=sum(math.dist(d['P'][k],d['P'][k+1]) for k in range(len(d['P'])-1))
        adj[d['a']].append((d['b'],L_)); adj[d['b']].append((d['a'],L_))
    ends=[n for n in adj if len(adj[n])==1] or list(adj)
    start=min(ends,key=lambda n: math.dist(NUT[n-1],HO_TAM))
    dist={start:0.0}; pq=[(0.0,start)]
    while pq:
        dd,u=heapq.heappop(pq)
        if dd>dist.get(u,1e18): continue
        for v,w in adj[u]:
            if dd+w<dist.get(v,1e18): dist[v]=dd+w; heapq.heappush(pq,(dd+w,v))
    for n in adj:
        if n not in dist: dist[n]=0.0
    VT[nm]=dist
# lưới tìm đoạn đường gần
segs=[]
for i,d in enumerate(DOAN):
    nm=names[d['ten']-1]
    if not nm: continue
    acc=0.0
    for k in range(len(d['P'])-1):
        a,b=d['P'][k],d['P'][k+1]; l=math.dist(a,b)
        segs.append((a,b,i,acc,l)); acc+=l
SG=collections.defaultdict(list)
for si,(a,b,i,acc,l) in enumerate(segs):
    for gx in range(int(min(a[0],b[0])//20)-1,int(max(a[0],b[0])//20)+2):
        for gy in range(int(min(a[1],b[1])//20)-1,int(max(a[1],b[1])//20)+2): SG[(gx,gy)].append(si)
def face_list(n):
    u=(math.cos(n['ang']),math.sin(n['ang'])); v=(-u[1],u[0]); c=n['c']
    # (mã mặt, tâm mặt, pháp tuyến, bề rộng mặt). Mã: 1 = +X cục bộ, 2 = -X, 3 = +Z, 4 = -Z (Roblox)
    return [(1,(c[0]+u[0]*n['W']/2,c[1]+u[1]*n['W']/2),u,n['H']),
            (2,(c[0]-u[0]*n['W']/2,c[1]-u[1]*n['W']/2),(-u[0],-u[1]),n['H']),
            (4,(c[0]+v[0]*n['H']/2,c[1]+v[1]*n['H']/2),v,n['W']),
            (3,(c[0]-v[0]*n['H']/2,c[1]-v[1]*n['H']/2),(-v[0],-v[1]),n['W'])]
gan=[]
for hi,n in enumerate(NHA):
    if n['kind']=='ditich': gan.append(None); continue
    best=None
    for mat,fc,nr,fw in face_list(n):
        if fw<2.0: continue
        for si in SG.get((int(fc[0]//20),int(fc[1]//20)),[]):
            a,b,i,acc,l=segs[si]; d=DOAN[i]
            dx,dy=b[0]-a[0],b[1]-a[1]; L2=dx*dx+dy*dy
            t=max(0,min(1,((fc[0]-a[0])*dx+(fc[1]-a[1])*dy)/L2)) if L2 else 0
            q=(a[0]+dx*t,a[1]+dy*t); dd=math.dist(fc,q)
            gap=dd-d['rong']/2
            if gap>d['vh']+5: continue
            if dd>0.01 and (nr[0]*(q[0]-fc[0])+nr[1]*(q[1]-fc[1]))/dd<0.6: continue
            if best is None or gap<best[0]: best=(gap,mat,i,acc+t*l,fc,(dx,dy))
    gan.append(best)
nhom=collections.defaultdict(list)
for hi,g in enumerate(gan):
    if not g: continue
    gap,mat,i,s_,fc,(dx,dy)=g; d=DOAN[i]; nm=names[d['ten']-1]
    va,vb=VT[nm].get(d['a'],0),VT[nm].get(d['b'],0)
    Ld=sum(math.dist(d['P'][k],d['P'][k+1]) for k in range(len(d['P'])-1))
    if va<=vb: pos=va+s_; huong=(dx,dy)
    else: pos=vb+(Ld-s_); huong=(-dx,-dy)
    # bên trái theo hướng tăng số -> số lẻ
    c=NHA[hi]['c']; qx,qy=fc
    trai=(huong[0]*(c[1]-qy)-huong[1]*(c[0]-qx))>0
    nhom[(nm,trai)].append((pos,hi,mat))
SO={}
for (nm,trai),lst in nhom.items():
    lst.sort()
    for k,(pos,hi,mat) in enumerate(lst):
        SO[hi]=(2*k+1 if trai else 2*k+2, name_idx[nm], mat)
print('nha co so',len(SO),'/',len(NHA),'pho',len(set(v[1] for v in SO.values())))
# số nhà đã chốt giữ nguyên theo mã nhà (đọc lại từ NhaKhu1 cũ nếu có mã)
import re as _re, os as _os
_cu={}
if _os.path.exists('/mnt/user-data/outputs/NhaKhu1.luau'):
    for m_ in _re.finditer(r'\{[^{}]*?,"([^"]*)",(\d+),(\d+),(\d+)\}',open('/mnt/user-data/outputs/NhaKhu1.luau',encoding='utf-8').read()):
        if m_.group(1): _cu[m_.group(4)]=m_.group(1)
giu=0
for hi,n in enumerate(NHA):
    if str(n['id']) in _cu and hi in SO:
        SO[hi]=(_cu[str(n['id'])],SO[hi][1],SO[hi][2]); giu+=1
print('giu so cu',giu)
KIND={'nha':1,'taptheo':2,'lon':3,'ditich':4}
L=['--!nonstrict',
'-- NhaKhu1 (ModuleScript, ReplicatedStorage/Shared) — TỰ SINH, không sửa tay',
'-- Khối nhà thô và biển tên phố Khu 1, dựng từ dữ liệu OpenStreetMap (© OpenStreetMap contributors).',
'-- Đơn vị studs, trục như BanDoKhu1 (X = Đông, Z = Nam).',
'-- nha[i] = {x, z, rong, sau, goc, cao, loai, soNha, pho, mat, ma}:',
'--   x, z: tâm khối; rong: cạnh theo hướng "goc"; sau: cạnh vuông góc; goc: radian quanh trục Y;',
'--   cao: chiều cao (studs); loai: 1 nhà ống, 2 nhà tập thể, 3 công trình lớn, 4 di tích (chỉ làm cảnh);',
'--   soNha: số nhà (tự đánh theo quy ước Hà Nội: tính từ đầu phố phía Hồ Gươm, lẻ bên trái, chẵn bên phải; "" = không có);',
'--   pho: chỉ số tên phố trong BanDoKhu1.ten (0 = không có); mat: mặt tiền 1 = +X, 2 = -X, 3 = +Z, 4 = -Z (trục của khối nhà);',
'--   ma: mã nhà cố định (mã OpenStreetMap), dùng cho file sửa tay SuaNhaKhu1 và công cụ thay mẫu nhà.',
'-- bien[i] = {x, z, huongX, huongZ, ten, loai}: biển tên phố ở góc ngã tư; huong = hướng đi ra khỏi ngã tư;',
'--   ten: chỉ số trong BanDoKhu1.ten.',
'',
'local Nha = {}',
'Nha.phienBan = 3',
'Nha.nha = {']
row=[]
for hi,n in enumerate(NHA):
    c=n['c']; so,pho,mat=SO.get(hi,('',0,0))
    row.append('{%.1f,%.1f,%.1f,%.1f,%.3f,%.1f,%d,"%s",%d,%d,%s},'%(c[0]*S,-c[1]*S,n['W']*S,n['H']*S,n['ang'],n['cao']*S,KIND[n['kind']],so,pho,mat,n['id']))
    if len(row)==6: L.append('\t'+' '.join(row)); row=[]
if row: L.append('\t'+' '.join(row))
L.append('}')
L.append('Nha.bien = {')
for (x,y,a,ten,lo) in BIEN:
    L.append('\t{%.1f,%.1f,%.3f,%.3f,%d,%d},'%(x*S,-y*S,math.cos(a),-math.sin(a),name_idx[ten],lo))
L.append('}')
L.append('return Nha')
open('/mnt/user-data/outputs/NhaKhu1.luau','w',encoding='utf-8').write('\n'.join(L)+'\n')
import os; print('bytes',os.path.getsize('/mnt/user-data/outputs/NhaKhu1.luau'))
