import sys,json,math
sys.path.insert(0,'/tmp/mw3')
import flt
L=json.load(open('/tmp/mw3/mat_names.json'))   # the game's own material list, in order, None = untextured
import os
ATLAS=json.load(open({'annihilator':'/tmp/mw3/atlas_v4.json','daishi':'/tmp/mw3/atlas_daishi.json','vulture':'/tmp/mw3/atlas_vulture.json'}.get(os.environ.get('MECH'),'/tmp/mw3/atlas_v3.json')))
AW,AH=512,1024
def sf(p):return (-p[2],-p[0],p[1])
def clip(poly,ax,lo,hi):
    # poly: list of tuples (x,y,z,u,v); keep lo<=attr<=hi on axis index ax (3 or 4)
    for bound,keep in ((lo,lambda a:a>=lo),(hi,lambda a:a<=hi)):
        out=[]
        n=len(poly)
        for i in range(n):
            a=poly[i];b=poly[(i+1)%n]
            ina,inb=keep(a[ax]),keep(b[ax])
            if ina:out.append(a)
            if ina!=inb:
                t=(bound-a[ax])/(b[ax]-a[ax])
                out.append(tuple(a[k]+(b[k]-a[k])*t for k in range(5)))
        poly=out
        if len(poly)<3:return []
    return poly
def build(mech):
    b=open('/tmp/mw3/out/mech_%s.flt'%mech,'rb').read();root=flt.node(flt.R(b))
    tiles=[];tidx={}
    def tile(nm):
        if nm not in ATLAS:nm='footpad'
        if nm not in tidx:tidx[nm]=len(tiles);tiles.append(nm)
        return tidx[nm]
    nodes={};meshes={};fps={}
    def go(n,parent):
        nm=n['name']
        if nm in('mech_%s.flt'%mech,mech):
            for k in n['kids']:go(k,None)
            return
        if nm.startswith('firepoint'):
            fps[nm]=(parent,sf(n['pos']))
        elif nm.endswith('_polys'):
            pass
        else:
            nodes[nm]=(parent,sf(n['pos']))
        frame=parent if nm.endswith('_polys') else nm
        if nm.endswith('_polys'):frame=parent
        if n['polys']:
            tris=meshes.setdefault(frame,[])
            for i1,tc,t in n['polys']:
                ti=tile(L[t])
                pts=[]
                for j,i in enumerate(i1):
                    p=sf(n['v'][i]);u,v=tc[j] if tc else (0.0,0.0)
                    pts.append((p[0],p[1],p[2],u,v))
                us=[q[3] for q in pts];vs=[q[4] for q in pts]
                u0,u1=math.floor(min(us)+1e-6),math.ceil(max(us)-1e-6)
                v0,v1=math.floor(min(vs)+1e-6),math.ceil(max(vs)-1e-6)
                for iu in range(u0,max(u1,u0+1)):
                    for iv in range(v0,max(v1,v0+1)):
                        pc=clip(pts,3,iu,iu+1)
                        if pc:pc=clip(pc,4,iv,iv+1)
                        if len(pc)<3:continue
                        pc=[(q[0],q[1],q[2],q[3]-iu,q[4]-iv) for q in pc]
                        for k in range(1,len(pc)-1):
                            for q in (pc[0],pc[k],pc[k+1]):tris.append((q[0],q[1],q[2],ti,q[3],q[4]))
        for k in n['kids']:go(k,frame if nm.endswith('_polys') else nm) if False else go(k,nm if not nm.endswith('_polys') else parent)
    go(root,None)
    if mech=='daishi':
        # the shin runs below the ankle in the model; flatten it at the sole so it doesn't sink into the ground
        for k in ('rcalf','lcalf'):
            meshes[k]=[(q[0],q[1],max(q[2],-3.05))+tuple(q[3:]) for q in meshes[k]]
    if mech=='vulture':
        # the lower leg runs below the ankle in the model, flatten it just above the sole so it doesn't sink into the ground
        for k in ('rcalf','lcalf'):
            meshes[k]=[(q[0],q[1],max(q[2],-2.69))+tuple(q[3:]) for q in meshes[k]]
    return nodes,meshes,fps,tiles
if __name__=='__main__':
    nodes,meshes,fps,tiles=build(sys.argv[1])
    print({k:len(v)//3 for k,v in meshes.items()},sum(len(v) for v in meshes.values())//3,'tris');print(tiles)
