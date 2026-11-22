exec(open('/home/claude/map/graph.py',encoding='utf-8').read())
import xml.etree.ElementTree as ET
import numpy as np
from matplotlib.tri import Triangulation
from matplotlib.path import Path as MP
root=ET.parse('/home/claude/map/khu1.osm').getroot(); wid={w['id']:w for w in ways}
for rel in root.iter('relation'):
    tg={x.get('k'):x.get('v') for x in rel.findall('tag')}
    if tg.get('name')=='Hồ Hoàn Kiếm':
        outer=[wid[m.get('ref')]['pts'] for m in rel.findall('member') if m.get('role')=='outer' and m.get('ref') in wid]
        inner=[wid[m.get('ref')]['pts'] for m in rel.findall('member') if m.get('role')=='inner' and m.get('ref') in wid]
ring=list(outer[0]); rest=[list(o) for o in outer[1:]]
while rest:
    for o in rest:
        if math.dist(ring[-1],o[0])<1: ring+=o[1:]; rest.remove(o); break
        if math.dist(ring[-1],o[-1])<1: ring+=o[::-1][1:]; rest.remove(o); break
    else: ring+=rest.pop(0)
rings=[ring]+inner
def dens(r,step=3.0):
    out=[]
    for i in range(len(r)):
        a,b=r[i],r[(i+1)%len(r)]; n=max(1,int(math.dist(a,b)//step))
        for k in range(n): out.append((a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n))
    # bỏ điểm trùng
    res=[]
    for p in out:
        if not res or math.dist(res[-1],p)>0.3: res.append(p)
    return res
D=[dens(r) for r in rings]
pts=np.array([p for r in D for p in r])
tri=Triangulation(pts[:,0],pts[:,1])
paths=[MP(np.array(r)) for r in D]
def inlake(p):
    c=sum(pa.contains_point(p) for pa in paths)
    return c%2==1
T=[t for t in tri.triangles if inlake(pts[t].mean(axis=0))]
print('verts',len(pts),'tris',len(T),'rings',[len(r) for r in D])
HO_V=[(round(p[0]*S,1),round(-p[1]*S,1)) for p in pts]
HO_T=[tuple(int(i)+1 for i in t) for t in T]
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
fig,ax=plt.subplots(figsize=(6,9),dpi=90)
ax.triplot(pts[:,0],pts[:,1],np.array(T),lw=0.3,color='b')
for r in D: a=np.array(r+[r[0]]); ax.plot(a[:,0],a[:,1],'r',lw=0.8)
ax.set_aspect('equal'); plt.savefig('ho_check.png')
