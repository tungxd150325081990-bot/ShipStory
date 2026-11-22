import io,contextlib,math,sys
ns={}
with contextlib.redirect_stdout(io.StringIO()):
    exec(open('/home/claude/map/duong.py',encoding='utf-8').read(),ns)
X,Z,RAD=float(sys.argv[1]),float(sys.argv[2]),float(sys.argv[3])
for n,(A,corners) in ns['coreinfo'].items():
    c=ns['NODE'][n]
    if math.dist(c,(X,Z))<RAD:
        print('node',n,[round(v,1) for v in c])
        for i,a in enumerate(A):
            print('  arm doan',a['doan'],'u',[round(v,2) for v in a['u']],'w',round(a['w'],1),'s',round(a['s'],1),'loai',a['loai'],'t',round(a['t'],1),'L',round(ns['DAI_DOAN'][a['doan']],1),'corner',corners[i][0], (round(corners[i][2],1) if corners[i][0]=='tron' else ''))
