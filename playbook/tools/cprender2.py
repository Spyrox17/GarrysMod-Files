import flt,json,collections,math,sys
import numpy as np
from PIL import Image
sys.path.insert(0,'/tmp/mw3')
b=open('/tmp/mw3/out/mech_thor_hud.flt','rb').read()
r=flt.R(b);root=flt.node(r)
mats=json.load(open('/tmp/mw3/mat_names.json'))
def texim(nm):
    try: return np.array(Image.open(f'/tmp/mw3/cp/{nm}.png').convert('RGBA'))
    except: return None
TX={}
tris=[]
SKIP=set(sys.argv[5].split(',')) if len(sys.argv)>5 else set()
def collect(n,parentoff=(0,0,0)):
    if n['name'] not in SKIP:
        for i1,tc,t in n['polys']:
            nm=mats[t]
            if nm not in TX: TX[nm]=texim(nm)
            pts=[n['v'][i] for i in i1]
            for q in range(1,len(i1)-1):
                idx=[0,q,q+1]
                tris.append(([pts[k] for k in idx],[tc[k] if tc else (0,0) for k in idx],nm))
    for k in n['kids']: collect(k)
collect(root)
def render(eye,yaw,pitch,fov,W=640,H=400,out='/tmp/mw3/cp_r.png'):
    img=np.zeros((H,W,3),np.uint8)+np.array([255,0,255],np.uint8); zb=np.full((H,W),1e9)
    cy,sy=math.cos(yaw),math.sin(yaw);cp,sp=math.cos(pitch),math.sin(pitch)
    f=(W/2)/math.tan(math.radians(fov)/2)
    def cam(p):
        x,y,z=p[0]-eye[0],p[1]-eye[1],p[2]-eye[2]
        # view: looking along -z; yaw about y
        x2=cy*x+sy*z; z2=-sy*x+cy*z
        y2=cp*y-sp*z2; z3=sp*y+cp*z2
        return (x2,y2,z3)
    for (P,T,nm) in tris:
        C=[cam(p) for p in P]
        if any(c[2]>-0.02 for c in C): continue
        S=[(W/2+f*c[0]/-c[2],H/2-f*c[1]/-c[2],-c[2]) for c in C]
        xs=[s[0] for s in S];ys=[s[1] for s in S]
        x0=max(0,int(min(xs)));x1=min(W-1,int(max(xs))+1);y0=max(0,int(min(ys)));y1=min(H-1,int(max(ys))+1)
        if x0>=x1 or y0>=y1: continue
        (ax,ay,az),(bx,by,bz),(cx,cy_,cz)=S
        den=(by-cy_)*(ax-cx)+(cx-bx)*(ay-cy_)
        if abs(den)<1e-9: continue
        X,Y=np.meshgrid(np.arange(x0,x1+1)+0.5,np.arange(y0,y1+1)+0.5)
        l1=((by-cy_)*(X-cx)+(cx-bx)*(Y-cy_))/den; l2=((cy_-ay)*(X-cx)+(ax-cx)*(Y-cy_))/den; l3=1-l1-l2
        m=(l1>=0)&(l2>=0)&(l3>=0)
        if not m.any(): continue
        iz=l1/az+l2/bz+l3/cz; z=1/iz
        u=(l1*T[0][0]/az+l2*T[1][0]/bz+l3*T[2][0]/cz)*z; v=(l1*T[0][1]/az+l2*T[1][1]/bz+l3*T[2][1]/cz)*z
        tex=TX[nm]
        if tex is None: col=np.zeros(X.shape+(3,),np.uint8)+128
        else:
            h,w=tex.shape[:2]
            tu=(np.floor(u*w)%w).astype(int); tv=(np.floor((1-v)*h)%h).astype(int)
            col=tex[tv,tu,:3]; al=tex[tv,tu,3]>0
        if tex is None: al=np.ones(X.shape,bool)
        sub=zb[y0:y1+1,x0:x1+1]; mm=m&(z<sub)&al
        sub[mm]=z[mm]; img[y0:y1+1,x0:x1+1][mm]=col[mm]
    Image.fromarray(img).save(out)
eye=[float(x) for x in sys.argv[1:4]]
import math
for nm,yaw,pit in (('down',0,-70),('back',180,0),('left',90,-10),('right',-90,-10),('downback',180,-60),('front',0,0)):
    render(eye,math.radians(yaw),math.radians(pit),float(sys.argv[4]),W=400,H=300,out=f'/tmp/mw3/cp_v_{nm}.png')
