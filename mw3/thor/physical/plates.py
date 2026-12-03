import math,os,re,sys,json
UPM=32.0
MESH='/home/claude/garrysmod-files/mw3/meshes/thor_meshes_bd71bbd7.txt'
NODES={ # parent, offset meters (x fwd, y left, z up)
 'hip':('',0,0,6),'torso':('hip',-0.2,0,0.9),'head':('torso',0.68,-1.28,3.12),
 'rarm':('torso',-0.17,-2.02,2.32),'rhand':('rarm',0,-1.28,-0.86),
 'larm':('torso',-0.17,2.24,2.3),'lhand':('larm',-0.14,0.81,-1.15),
 'rthigh':('hip',-0.28,-1.19,0.6),'rcalf':('rthigh',0,-0.5,-3.51),'rfoot':('hip',-0.28,-1.69,-4.61),
 'lthigh':('hip',-0.28,1.19,0.6),'lcalf':('lthigh',0,0.5,-3.51),'lfoot':('hip',-0.28,1.69,-4.61)}
# the foot hangs off the calf in the physical build
PARENT={'torso':'hip','rarm':'torso','larm':'torso','rhand':'rarm','lhand':'larm','rthigh':'hip','lthigh':'hip','rcalf':'rthigh','lcalf':'lthigh','rfoot':'rcalf','lfoot':'lcalf','head':'torso'}
AXIS={'torso':(0,0,1)}   # everything else turns around the left-right axis
def pivot(p):
    x=y=z=0
    n=p
    while n:
        par,a,b,c=NODES[n]; x+=a;y+=b;z+=c; n=par
    return (x*UPM,y*UPM,z*UPM)
# ---------- SProps plate models (3 thick)
BASE='/tmp/spz/sprops-master/models/sprops/rectangles'
PAIRS={}
for d in os.listdir(BASE):
    for fn in os.listdir(BASE+'/'+d):
        m=re.match(r'rect_(\d+)x(\d+)x3\.mdl$',fn)
        if m:
            a,b=int(m.group(1)),int(m.group(2)); PAIRS[(min(a,b),max(a,b))]='models/sprops/rectangles/%s/%s'%(d,fn)
PL=sorted(PAIRS.items(),key=lambda kv:kv[0][0]*kv[0][1])
def fit(w,h):
    """smallest existing plate that covers w x h (either way round)"""
    a,b=min(w,h),max(w,h)
    for (pa,pb),mdl in PL:
        if pa>=a-0.01 and pb>=b-0.01: return pa,pb,mdl
    return None
def tile(w,h):
    """list of (cx,cy,pw,ph,mdl) with pw along the rect's width, covering w x h centred on 0"""
    f=fit(w,h)
    if f:
        pa,pb,mdl=f
        return [(0,0,pa if w<=h else pb,pb if w<=h else pa,mdl)] if True else []
    out=[]
    if w>=h:
        n=math.ceil(w/480); cw=w/n
        for i in range(n):
            for (cx,cy,pw,ph,mdl) in tile(cw,h): out.append((cx+(i+0.5)*cw-w/2,cy,pw,ph,mdl))
    else:
        n=math.ceil(h/480); ch=h/n
        for i in range(n):
            for (cx,cy,pw,ph,mdl) in tile(w,ch): out.append((cx,cy+(i+0.5)*ch-h/2,pw,ph,mdl))
    return out
# ---------- vector helpers
def sub(a,b):return (a[0]-b[0],a[1]-b[1],a[2]-b[2])
def add(a,b):return (a[0]+b[0],a[1]+b[1],a[2]+b[2])
def mul(a,s):return (a[0]*s,a[1]*s,a[2]*s)
def dot(a,b):return a[0]*b[0]+a[1]*b[1]+a[2]*b[2]
def cross(a,b):return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def norm(a):
    l=math.sqrt(dot(a,a)); return (a[0]/l,a[1]/l,a[2]/l) if l>1e-9 else (0,0,0)
def angles(f,r,u):
    """Source engine angle (pitch,yaw,roll) from forward,right,up"""
    xy=math.hypot(f[0],f[1])
    if xy>1e-4:
        pitch=math.degrees(math.atan2(-f[2],xy)); yaw=math.degrees(math.atan2(f[1],f[0])); roll=math.degrees(math.atan2(-r[2],u[2]))
    else:
        pitch=math.degrees(math.atan2(-f[2],xy)); yaw=math.degrees(math.atan2(-r[0],r[1])); roll=0
    return pitch,yaw,roll
# ---------- load meshes
def load():
    M={}
    for ln in open(MESH).read().split('\n'):
        if not ln.startswith('M '): continue
        k,rest=ln[2:].split('|',1); v=[float(x) for x in rest.split(',') if x!='']
        pts=[(v[i*6]*UPM,v[i*6+1]*UPM,v[i*6+2]*UPM) for i in range(len(v)//6)]
        M[k]=[pts[i:i+3] for i in range(0,len(pts)-2,3)]
    return M
def tri_n(t):
    n=cross(sub(t[1],t[0]),sub(t[2],t[0])); l=math.sqrt(dot(n,n)); return (n[0]/l,n[1]/l,n[2]/l),l/2
def cluster(tris):
    info=[]
    for t in tris:
        l=math.sqrt(dot(cross(sub(t[1],t[0]),sub(t[2],t[0])),cross(sub(t[1],t[0]),sub(t[2],t[0]))))
        if l<1e-6: continue
        n,a=tri_n(t); c=mul(add(add(t[0],t[1]),t[2]),1/3.0); info.append((t,n,a,c))
    par=list(range(len(info)))
    def f(x):
        while par[x]!=x: par[x]=par[par[x]]; x=par[x]
        return x
    vm={}
    for i,(t,n,a,c) in enumerate(info):
        for p in t: vm.setdefault((round(p[0],2),round(p[1],2),round(p[2],2)),[]).append(i)
    cosl=math.cos(math.radians(14))
    for ids in vm.values():
        for j in ids[1:]:
            i=ids[0]
            if dot(info[i][1],info[j][1])>=cosl and abs(dot(info[i][1],sub(info[j][3],info[i][3])))<5: par[f(j)]=f(i)
    g={}
    for i in range(len(info)): g.setdefault(f(i),[]).append(info[i])
    return list(g.values())
def plates_for(part,tris,minarea):
    cl=cluster(tris)
    allc=[sum(a for _,_,a,_ in t) for t in [x for x in cl]]
    tot=sum(allc); kept=0
    allv=[c for t in tris for c in [mul(add(add(t[0],t[1]),t[2]),1/3.0)]]
    pc=mul(tuple(sum(c[i] for c in allv) for i in range(3)),1/len(allv))
    out=[]
    for items in cl:
        A=sum(a for _,_,a,_ in items)
        if A<minarea: continue
        kept+=A
        n=norm(tuple(sum(it[1][i]*it[2] for it in items) for i in range(3)))
        cc=mul(tuple(sum(it[3][i]*it[2] for it in items) for i in range(3)),1/A)
        if dot(n,sub(cc,pc))<0: n=mul(n,-1)
        d=dot(n,cc)
        if abs(n[2])>0.9:
            u=norm(sub((1,0,0),mul(n,n[0])))
        else:
            u=norm(cross((0,0,1),n)); 
        v=cross(n,u)
        # grid coverage in the plane, 12 unit cells
        g=12.0; cells=set(); allp=[]
        for t,_,_,_ in items:
            q=[(dot(p,u),dot(p,v)) for p in t]; allp+=q
            (x0,y0),(x1,y1),(x2,y2)=q
            ar=abs((x1-x0)*(y2-y0)-(x2-x0)*(y1-y0))/2
            if ar<1e-6: continue
            ns=max(2,int(math.sqrt(ar)/(g/3))+2)
            for i in range(ns+1):
                for j in range(ns+1-i):
                    a=i/ns;b=j/ns;c=1-a-b
                    cells.add((math.floor((a*x0+b*x1+c*x2)/g),math.floor((a*y0+b*y1+c*y2)/g)))
        umin=min(p[0] for p in allp);umax=max(p[0] for p in allp);vmin=min(p[1] for p in allp);vmax=max(p[1] for p in allp)
        bb=(umax-umin)*(vmax-vmin); fill=len(cells)*g*g/bb if bb>0 else 1
        rects=[]
        if fill>=0.55 or len(cells)<=2:
            rects.append((umin,umax,vmin,vmax))
        else:
            left=set(cells)
            for cell in sorted(cells,key=lambda c:(c[1],c[0])):
                if cell not in left: continue
                x,y=cell; xe=x
                while (xe+1,y) in left: xe+=1
                ye=y
                while all((xx,ye+1) in left for xx in range(x,xe+1)): ye+=1
                for xx in range(x,xe+1):
                    for yy in range(y,ye+1): left.discard((xx,yy))
                rects.append((x*g,(xe+1)*g,y*g,(ye+1)*g))
        for (a0,a1,b0,b1) in rects:
            w,h=a1-a0,b1-b0
            if w<5 or h<5: continue
            cu,cv=(a0+a1)/2,(b0+b1)/2
            for (cx,cy,pw,ph,mdl) in tile(w,h):
                # plate x axis is the long side
                uu,vv=cu+cx,cv+cy
                if pw>=ph: X,Y=u,v
                else: X,Y=v,mul(u,-1)
                pos=add(add(mul(n,d+1.5),mul(u,uu)),mul(v,vv))
                f=X; Z=n; r=mul(Y,-1)   # right = -left
                p_,y_,r_=angles(f,r,Z)
                out.append({'model':mdl,'pos':pos,'ang':(p_,y_,r_),'area':pw*ph,'n':n})
    return out,(kept/tot if tot else 0)
def main():
    M=load(); lines=[];stat=[]
    allplates={}
    for part in ['hip','torso','rarm','rhand','larm','lhand','rthigh','rcalf','rfoot','lthigh','lcalf','lfoot']:
        pl,cov=plates_for(part,M[part],60)
        piv=pivot(part)
        for p in pl: p['pos']=add(p['pos'],piv)
        # parent prop: the biggest plate (the foot: the biggest bottom plate)
        if part.endswith('foot'):
            bot=[p for p in pl if p['n'][2]<-0.8]
            cand=bot if bot else pl
            red=max(cand,key=lambda p:p['area']-100*p['pos'][2]) if bot else min(pl,key=lambda p:p['pos'][2])
        else:
            red=max(pl,key=lambda p:p['area'])
        red['red']=True
        allplates[part]=pl; stat.append((part,len(pl),round(cov,2),sum(p['area'] for p in pl)))
    for s in stat: print(s)
    print('total plates',sum(s[1] for s in stat))
    json.dump({'stat':stat},open('/tmp/mw3/phys/stat.json','w'))
    # joint plate: 12x12 plate lying across the hinge axis
    out=['# MW3 Thor plate layout. Units are Garry\'s Mod units in the mech frame (x forward, y left, z up) with the feet on z=0.',
         '# P part model x y z pitch yaw roll role   (role: 1 = parent plate (red), 0 = plate, 2 = joint plate)',
         '# J childpart parentpart x y z axisx axisy axisz']
    order=['hip','torso','rarm','rhand','larm','lhand','rthigh','rcalf','rfoot','lthigh','lcalf','lfoot']
    for part in order:
        for p in sorted(allplates[part],key=lambda p:not p.get('red')):
            out.append('P %s %s %.2f %.2f %.2f %.2f %.2f %.2f %d'%(part,p['model'],*p['pos'],*p['ang'],1 if p.get('red') else 0))
    jm=PAIRS[(12,12)] if (12,12) in PAIRS else fit(12,12)[2]
    for part in order[1:]:
        par=PARENT[part]; px,py,pz=pivot(part)
        if part.endswith('foot'): # foot pivots on the calf at the ankle
            px,py,pz=pivot(part)
        ax=AXIS.get(part,(0,1,0))
        # joint plate lies across the axis: its face normal is the axis
        Z=ax; X=(1,0,0) if abs(ax[0])<0.9 else (0,1,0); X=norm(sub(X,mul(Z,dot(X,Z)))); Y=cross(Z,X)
        pa=angles(X,mul(Y,-1),Z)
        out.append('P %s %s %.2f %.2f %.2f %.2f %.2f %.2f 2'%(part,jm,px,py,pz,*pa))
        out.append('J %s %s %.2f %.2f %.2f %g %g %g'%(part,par,px,py,pz,*ax))
    open('/tmp/mw3/phys/thor_plates.txt','w').write('\n'.join(out)+'\n')
    print(len(out),'lines')
main()
