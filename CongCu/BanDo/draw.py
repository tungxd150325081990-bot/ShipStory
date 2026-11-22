import sys; sys.path.insert(0,'/home/claude/map')
from sel import *
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib import font_manager as fm
from matplotlib.patches import Polygon as MPoly, FancyArrow
import xml.etree.ElementTree as ET
plt.rcParams['font.family']='DejaVu Sans'
OUT={'Đường Hồng Hà','Đường Yên Phụ','Phố Quán Thánh','Phố Phan Đình Phùng'}
CUT5=['Ngõ Phủ Doãn','Ngõ Hài Tượng','Ngõ Hàng Khoai 1','Ngõ 22 Phố Hàng Vôi','Ngõ 14 Lê Phụng Hiểu']
NOITHONG={'Ngõ Huyện','Ngõ Tạm Thương'}
RANK={'primary':4,'primary_link':4,'secondary':3,'secondary_link':3,'tertiary':2}
# gom độ dài theo tên
tong=collections.defaultdict(float); hang=collections.defaultdict(int)
for w in sel:
    nm=w['tags'].get('name')
    if nm: tong[nm]+=w['L']; hang[nm]=max(hang[nm],RANK.get(w['tags']['highway'],1))
ngo_ok=collections.defaultdict(lambda:[0,False])
for w in sel:
    nm=w['tags'].get('name')
    if la_ngo(nm):
        ngo_ok[nm][0]+=w['L']
        if deg[w['nds'][0]]==1 or deg[w['nds'][-1]]==1: ngo_ok[nm][1]=True
def loai(w):
    nm=w['tags'].get('name')
    if nm in OUT: return None
    if nm is None: return 'khongten'
    if la_ngo(nm):
        if 'Hồng Hà' in nm: return None
        L,cut=ngo_ok[nm]
        if nm in CUT5: return 'cut'
        if nm in NOITHONG: return 'ngo'
        if cut or L<40: return None
        return 'ngo'
    if tong[nm]<60: return None
    return 'lon' if hang[nm]>=2 else 'nho'
STYLE={'lon':dict(c='#f2a33a',lw=7,z=5),'nho':dict(c='#ffffff',lw=4,z=4),'ngo':dict(c='#5aa9e6',lw=2.6,z=3),'cut':dict(c='#e5484d',lw=4.5,z=6),'khongten':dict(c='#c9c9c9',lw=1.4,z=2)}
fig,ax=plt.subplots(figsize=(20,21),dpi=150)
ax.set_facecolor('#ece7dc')
# hồ
root=ET.parse('/home/claude/map/khu1.osm').getroot()
wid={w['id']:w for w in ways}
for rel in root.iter('relation'):
    tg={x.get('k'):x.get('v') for x in rel.findall('tag')}
    if tg.get('name')=='Hồ Hoàn Kiếm':
        outer=[wid[m.get('ref')]['pts'] for m in rel.findall('member') if m.get('role')=='outer' and m.get('ref') in wid]
        inner=[wid[m.get('ref')]['pts'] for m in rel.findall('member') if m.get('role')=='inner' and m.get('ref') in wid]
        # nối các đoạn viền ngoài
        ring=list(outer[0]); rest=[list(o) for o in outer[1:]]
        while rest:
            for o in rest:
                if math.dist(ring[-1],o[0])<1: ring+=o[1:]; rest.remove(o); break
                if math.dist(ring[-1],o[-1])<1: ring+=o[::-1][1:]; rest.remove(o); break
            else: ring+=rest.pop(0)
        ax.add_patch(MPoly(ring,closed=True,fc='#9cc7e8',ec='#6fa7d1',lw=1.5,zorder=1))
        for i in inner: ax.add_patch(MPoly(i,closed=True,fc='#b7d7a8',ec='#6fa7d1',lw=1,zorder=1))
ax.text(70,-70,'Hồ Hoàn Kiếm',fontsize=17,color='#2f6f9f',ha='center',style='italic',zorder=9)
# đường sắt trên cao
for w in ways:
    if w['tags'].get('railway')=='rail':
        for s in clip(w['pts']): ax.plot(*zip(*s),color='#6b6b6b',lw=2,ls=(0,(6,3)),zorder=2)
# ranh giới
ax.add_patch(MPoly(POLY,closed=True,fill=False,ec='#7a3cc4',lw=2.5,ls='--',zorder=1))
# vẽ đường
nhan=collections.defaultdict(list); motchieu=[]
for w in sel:
    k=loai(w)
    if not k: continue
    st=STYLE[k]
    for s in w['segs']:
        xs,ys=zip(*s)
        if k in ('lon','nho'): ax.plot(xs,ys,color='#8a8a8a',lw=st['lw']+1.6,zorder=st['z']-0.5,solid_capstyle='round')
        ax.plot(xs,ys,color=st['c'],lw=st['lw'],zorder=st['z'],solid_capstyle='round')
        nm=w['tags'].get('name')
        if nm: nhan[(nm,k)].append(s)
        if w['tags'].get('oneway')=='yes' and k in ('lon','nho') and length(s)>40: motchieu.append(s)
# mũi tên một chiều
for s in motchieu:
    L=length(s); acc=0
    for i in range(len(s)-1):
        d=math.dist(s[i],s[i+1])
        if acc+d>=L/2:
            a,b=s[i],s[i+1]; dx,dy=(b[0]-a[0])/d,(b[1]-a[1])/d
            mx,my=a[0]+dx*(L/2-acc),a[1]+dy*(L/2-acc)
            ax.annotate('',xy=(mx+dx*14,my+dy*14),xytext=(mx-dx*14,my-dy*14),arrowprops=dict(arrowstyle='-|>',color='#c0392b',lw=1.6,mutation_scale=14),zorder=8)
            break
        acc+=d
# nhãn tên phố: đặt ở đoạn dài nhất
def gon(nm):
    for p in ('Phố ','Đường '): 
        if nm.startswith(p): return nm[len(p):]
    return nm
FS={'lon':10.5,'nho':8,'ngo':7,'cut':8.5}
for (nm,k),segs in nhan.items():
    s=max(segs,key=length)
    if length(s)<35 and k!='cut': continue
    m=len(s)//2; a,b=s[max(0,m-1)],s[min(len(s)-1,m+1)]
    ang=math.degrees(math.atan2(b[1]-a[1],b[0]-a[0]))
    if ang>90: ang-=180
    if ang<-90: ang+=180
    txt=gon(nm)
    if k=='cut': txt='✖ '+txt+f' (C{CUT5.index(nm)+1})'
    col={'lon':'#3d2a00','nho':'#333333','ngo':'#1f5f8f','cut':'#b3141a'}[k]
    px,py=s[m]
    if k=='cut':
        nx,ny=-(b[1]-a[1]),(b[0]-a[0]); nl=math.hypot(nx,ny) or 1; px+=nx/nl*30; py+=ny/nl*30
    ax.text(px,py,txt,fontsize=FS[k],rotation=ang,rotation_mode='anchor',ha='center',va='center',color=col,zorder=10,
            fontweight='bold' if k in('lon','cut') else 'normal',style='italic' if k=='ngo' else 'normal',
            bbox=dict(boxstyle='round,pad=0.12',fc=(1,1,1,0.65),ec='none'))
# đánh dấu cuối ngõ cụt
for w in sel:
    if loai(w)=='cut':
        for idx in (0,-1):
            if deg[w['nds'][idx]]==1:
                p=w['pts'][idx]; ax.plot(*p,marker='o',ms=11,mfc='white',mec='#e5484d',mew=2.5,zorder=9)
# mốc
for (x,y,t) in [(-250,745,'Chợ Đồng Xuân'),(-300,-560,'Nhà thờ Lớn (cảnh)'),(560,-660,'Nhà hát Lớn (cảnh)')]:
    pass
# thước đo
ax.plot([-850,-350],[-780,-780],color='k',lw=3,zorder=11); ax.text(-600,-760,'500 m  (≈ 1.786 studs)',ha='center',fontsize=12,zorder=11)
ax.annotate('BẮC',xy=(-820,980),xytext=(-820,880),ha='center',fontsize=13,fontweight='bold',arrowprops=dict(arrowstyle='-|>',lw=2.5,color='k'),zorder=11)
from matplotlib.lines import Line2D
dem=collections.Counter(); seen=set()
for w in sel:
    k=loai(w); nm=w['tags'].get('name')
    if k and nm and (nm,k) not in seen: seen.add((nm,k)); dem[k]+=1
print(dict(dem))
leg=[Line2D([0],[0],color=STYLE['lon']['c'],lw=7,label=f"Phố lớn ({dem['lon']} phố)"),
     Line2D([0],[0],color='#9a9a9a',lw=4,label=f"Phố nhỏ ({dem['nho']} phố, viền xám)"),
     Line2D([0],[0],color=STYLE['ngo']['c'],lw=3,label=f"Ngõ thông ({dem['ngo']} ngõ)"),
     Line2D([0],[0],color=STYLE['cut']['c'],lw=3.5,marker='o',mfc='white',mec='#e5484d',label=f"Ngõ cụt ({dem['cut']} ngõ, C1–C5)"),
     Line2D([0],[0],color='#c0392b',lw=0,marker='>',ms=10,label='Mũi tên đỏ: phố một chiều'),
     Line2D([0],[0],color='#6b6b6b',lw=2,ls='--',label='Đường sắt trên cao'),
     Line2D([0],[0],color='#7a3cc4',lw=2.5,ls='--',label='Ranh giới Khu 1')]
ax.legend(handles=leg,loc='upper right',fontsize=13,framealpha=0.95,title='SƠ ĐỒ KHU 1 – HỒ GƯƠM & PHỐ CỔ (bản nháp để duyệt)',title_fontsize=13)
ax.text(-890,1070,'Dữ liệu bản đồ © OpenStreetMap contributors',fontsize=10,color='#555',zorder=11)
ax.set_xlim(-920,940); ax.set_ylim(-830,1100); ax.set_aspect('equal'); ax.axis('off')
plt.tight_layout(); plt.savefig('/home/claude/map/so_do_khu1.png',facecolor='#ece7dc'); print('ok')
