import xml.etree.ElementTree as ET, math, collections, json
r=ET.parse('/home/claude/map/khu1.osm').getroot()
LAT0,LON0=21.0315,105.8520
KX=math.cos(math.radians(LAT0))*111320; KY=110574
nodes={}
for n in r.iter('node'):
    nodes[n.get('id')]=((float(n.get('lon'))-LON0)*KX,(float(n.get('lat'))-LAT0)*KY)
ways=[]
for w in r.iter('way'):
    tg={x.get('k'):x.get('v') for x in w.findall('tag')}
    nds=[x.get('ref') for x in w.findall('nd')]
    pts=[nodes[i] for i in nds if i in nodes]
    ways.append(dict(id=w.get('id'),tags=tg,nds=nds,pts=pts))
def length(p): return sum(math.dist(p[i],p[i+1]) for i in range(len(p)-1))
