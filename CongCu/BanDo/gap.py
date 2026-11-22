exec(open('/home/claude/map/nha.py',encoding='utf-8').read())
hg=collections.defaultdict(list)
for i,n in enumerate(NHA):
    cs=corners(n['c'],n['W'],n['H'],n['ang'])
    for gx in range(int(min(p[0] for p in cs)//20),int(max(p[0] for p in cs)//20)+1):
        for gy in range(int(min(p[1] for p in cs)//20),int(max(p[1] for p in cs)//20)+1):
            hg[(gx,gy)].append(i)
paths=[MP(np.array(corners(n['c'],n['W'],n['H'],n['ang']))) for n in NHA]
def inhouse(x,y):
    return any(paths[i].contains_point((x,y)) for i in hg.get((int(x//20),int(y//20)),[]))
for loai in (1,2,3):
    res={}
    for dl in (0,0.5,1,1.5,2,3,4,6):
        tot=hit=0
        for d in DOAN:
            if d['loai']!=loai: continue
            P=d['P']; off=d['rong']/2+d['vh']+dl
            for i in range(len(P)-1):
                a,b=P[i],P[i+1]; L=math.dist(a,b)
                if L<1e-6: continue
                ux,uy=(b[0]-a[0])/L,(b[1]-a[1])/L; nx,ny=-uy,ux
                for k in range(int(L//4)):
                    x=a[0]+ux*(k*4+2); y=a[1]+uy*(k*4+2)
                    for s in (1,-1):
                        tot+=1; hit+=inhouse(x+nx*off*s,y+ny*off*s)
        res[dl]=round(hit/max(tot,1),2)
    print(loai,res)
