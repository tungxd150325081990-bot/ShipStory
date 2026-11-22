exec(open('/home/claude/map/xuat_duong.py',encoding='utf-8').read())
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
col={1:'#37393e',2:'#46484e',3:'#5c5e64',4:'#968a76',5:'#aa5f5a',6:'#c9b48a',7:'#ffffff'}
def draw(ax,box):
    x0,z0,x1,z1=box
    inb=lambda p: x0-400<p[0]<x1+400 and z0-400<p[1]<z1+400
    for (m,L,W,g,lop) in HCN:
        if not inb(m): continue
        u=(math.cos(g),math.sin(g)); n=left(u)
        pts=[add(add(m,mul(u,sx*L/2)),mul(n,sy*W/2)) for sx,sy in ((1,1),(-1,1),(-1,-1),(1,-1))]
        ax.add_patch(Polygon(pts,closed=True,fc=col[lop],ec='none',alpha=0.9 if lop<6 else 0.85,zorder=2 if lop<6 else 3))
    for t in TGV+TG:
        if not inb(t[0]): continue
        ax.add_patch(Polygon(t[:3],closed=True,fc=col[t[3]],ec='none',zorder=2 if t[3]<6 else 3))
    for a,b,w in DOC:
        if inb(a): ax.plot([a[0],b[0]],[a[1],b[1]],color='orange',lw=3,zorder=5)
    for a,b,_s in []:
        if inb(a): ax.plot([a[0],b[0]],[a[1],b[1]],color='white',lw=0.6,zorder=4)
    ax.set_xlim(x0,x1); ax.set_ylim(z1,z0); ax.set_aspect('equal'); ax.set_facecolor('#d8d0bd')
fig,axs=plt.subplots(1,2,figsize=(16,8))
draw(axs[0],(440,-1000,620,-860)); draw(axs[1],(1100,-1050,1350,-850))
plt.tight_layout(); plt.savefig('/home/claude/map/duong_check.png',dpi=90)
