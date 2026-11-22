import sys,math,json,io,contextlib
import numpy as np
from PIL import Image, ImageDraw
exec(open('/home/claude/map/kiemtra/kiemtra.py').read().split("RES=4")[0])
RES=6
MAU={0:(150,170,120),8:(40,20,20),1:(70,72,80),2:(160,150,135),3:(200,200,200),4:(255,255,255),5:(230,200,120),6:(40,60,140),7:(200,80,80)}
def ve(cx,cz,r,ten):
    ox,oz=cx-r,cz-r; N=int(2*r*RES)
    img=Image.new('L',(N,N),0); dr=ImageDraw.Draw(img)
    for ix in range(int(ox//4)-1,int((ox+2*r)//4)+1):
        for iz in range(int(oz//4)-1,int((oz+2*r)//4)+1):
            if (ix,iz) in thap:
                dr.rectangle([(ix*4-ox)*RES,(iz*4-oz)*RES,(ix*4+4-ox)*RES-1,(iz*4+4-oz)*RES-1],fill=8)
    for h,m,P in pieces:
        if min(q[0] for q in P)>ox+2*r or max(q[0] for q in P)<ox or min(q[1] for q in P)>oz+2*r or max(q[1] for q in P)<oz: continue
        dr.polygon([((q[0]-ox)*RES,(q[1]-oz)*RES) for q in P],fill=m)
    A=np.array(img); rgb=np.zeros(A.shape+(3,),np.uint8)
    for k,c in MAU.items(): rgb[A==k]=c
    Image.fromarray(rgb).resize((N*2,N*2),Image.NEAREST).save(ten)
