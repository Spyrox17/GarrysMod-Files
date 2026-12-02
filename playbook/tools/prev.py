import sys,json,math;sys.path.insert(0,'/tmp/mw3')
import numpy as np
from PIL import Image
import gen_mech
nodes,meshes,fps,tiles=gen_mech.build('thor')
atlas=np.array(Image.open('/mnt/user-data/outputs/mw3_mech_atlas.png').convert('RGB'))
A=gen_mech.ATLAS
def world(name):
    p=np.zeros(3)
    while name:
        par,off=nodes[name];p=p+np.array(off);name=par
    return p
def render(flipv,yaw,fn):
    W=H=700;img=np.zeros((H,W,3),np.uint8);zb=np.full((H,W),1e9)
    c,s=math.cos(yaw),math.sin(yaw)
    def proj(p):
        x,y,z=p;xr=x*c-y*s;yr=x*s+y*c   # rotate about z, then view from +x side? screen: right=y(left axis flipped), up=z
        return (350-yr*38,640-z*38,xr)
    for fr,tris in meshes.items():
        o=world(fr)
        for i in range(0,len(tris),3):
            P=[];T=[]
            for q in tris[i:i+3]:
                P.append(proj(np.array(q[:3])+o));
                nm=tiles[q[3]];x0,y0,w,h=A[nm];uu,vv=q[4],q[5]
                if flipv:vv=1-vv
                T.append((x0+0.5+uu*(w-1),y0+0.5+vv*(h-1)))
            xs=[p[0] for p in P];ys=[p[1] for p in P]
            for yy in range(max(0,int(min(ys))),min(H,int(max(ys))+2)):
                for xx in range(max(0,int(min(xs))),min(W,int(max(xs))+2)):
                    (x1,y1,d1),(x2,y2,d2),(x3,y3,d3)=P
                    den=(y2-y3)*(x1-x3)+(x3-x2)*(y1-y3)
                    if abs(den)<1e-9:continue
                    a=((y2-y3)*(xx-x3)+(x3-x2)*(yy-y3))/den;b=((y3-y1)*(xx-x3)+(x1-x3)*(yy-y3))/den;g=1-a-b
                    if a<0 or b<0 or g<0:continue
                    d=a*d1+b*d2+g*d3
                    if d<zb[yy,xx]:
                        zb[yy,xx]=d
                        tu=a*T[0][0]+b*T[1][0]+g*T[2][0];tv=a*T[0][1]+b*T[1][1]+g*T[2][1]
                        img[yy,xx]=atlas[min(1023,int(tv)),min(511,int(tu))]
    Image.fromarray(img).save(fn)
render(True,0,'thor/front4.png')
