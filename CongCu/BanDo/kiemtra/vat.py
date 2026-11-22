import math
exec(open('/home/claude/map/kiemtra/luoi.py').read())
pts=[]
for n,(A,corners) in G['coreinfo'].items():
    for i,cr in enumerate(corners):
        if cr[0]=='vat' and (A[i]['s']>0 or A[(i+1)%len(A)]['s']>0):
            pts.append(tuple(G['NODE'][n])); break
pts=sorted(set(pts))
print(len(pts),[tuple(round(v) for v in p) for p in pts])
import json; json.dump(pts,open('/tmp/vat.json','w'))
