import sys,random
exec(open('/home/claude/map/kiemtra/ve.py').read())
from PIL import Image
def luoi(pts,ten,r=14,cot=4,px=300):
    ims=[]
    for i,(x,z) in enumerate(pts):
        ve(x,z,r,'/tmp/_l.png'); ims.append(Image.open('/tmp/_l.png').resize((px,px),Image.NEAREST))
    hang=(len(ims)+cot-1)//cot
    o=Image.new('RGB',(cot*(px+6),hang*(px+6)),(255,0,0))
    for i,im in enumerate(ims): o.paste(im,((i%cot)*(px+6),(i//cot)*(px+6)))
    o.save(ten)
