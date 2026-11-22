import io,contextlib,math,sys
ns={}
with contextlib.redirect_stdout(io.StringIO()):
    exec(open('/home/claude/map/duong.py',encoding='utf-8').read(),ns)
X,Z,R=map(float,sys.argv[1:4])
def dseg(p,a,b):
    dx,dz=b[0]-a[0],b[1]-a[1]; L2=dx*dx+dz*dz
    t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dz)/L2)) if L2 else 0
    return math.dist(p,(a[0]+dx*t,a[1]+dz*t))
for i,d in enumerate(ns['D']):
    P=d['P']; m=min(dseg((X,Z),P[k],P[k+1]) for k in range(len(P)-1))
    if m<R: print(i,'loai',d['loai'],'w',round(d['w'],1),'s',round(d['s'],1),'dist',round(m,1),'a',d['a'],'b',d['b'],'ten',d.get('ten'),'mc',d.get('mc'), [tuple(round(v) for v in P[0]),tuple(round(v) for v in P[-1])])
