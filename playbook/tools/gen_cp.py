import sys,json,math
sys.path.insert(0,'/tmp/mw3')
import flt, gen_mech
L=json.load(open('/tmp/mw3/mat_names.json'))
import os
_p='/tmp/mw3/atlas_cp_%s.json'%os.environ.get('MECH','')
AT=json.load(open(_p if os.path.exists(_p) else '/tmp/mw3/atlas_cp.json'))
SKIP={'crack01','crack02','crack03','hcrack01','hcrack02','hcrack03','ding01','ding02','ding03'}
def build(mech='thor'):
    b=open('/tmp/mw3/out/mech_%s_hud.flt'%mech+'','rb').read();root=flt.node(flt.R(b))
    tiles=[];tidx={}
    def tile(nm):
        if nm not in tidx:tidx[nm]=len(tiles);tiles.append(nm)
        return tidx[nm]
    meshes={'cockpit':[],'glass':[]}
    def go(n):
        if n['name'] in SKIP:return
        for i1,tc,t in n['polys']:
            nm=L[t]
            if nm not in AT['tiles']:continue
            tris=meshes['glass' if nm=='cpit_window' else 'cockpit']
            ti=tile(nm)
            pts=[]
            for j,i in enumerate(i1):
                p=gen_mech.sf(n['v'][i]);u,v=tc[j] if tc else (0.0,0.0)
                pts.append((p[0],p[1],p[2],u,v))
            us=[q[3] for q in pts];vs=[q[4] for q in pts]
            u0,u1=math.floor(min(us)+1e-6),math.ceil(max(us)-1e-6)
            v0,v1=math.floor(min(vs)+1e-6),math.ceil(max(vs)-1e-6)
            for iu in range(u0,max(u1,u0+1)):
                for iv in range(v0,max(v1,v0+1)):
                    pc=gen_mech.clip(pts,3,iu,iu+1)
                    if pc:pc=gen_mech.clip(pc,4,iv,iv+1)
                    if len(pc)<3:continue
                    pc=[(q[0],q[1],q[2],q[3]-iu,q[4]-iv) for q in pc]
                    for k in range(1,len(pc)-1):
                        for q in (pc[0],pc[k],pc[k+1]):tris.append((q[0],q[1],q[2],ti,q[3],q[4]))
        for k in n['kids']:go(k)
    go(root)
    return meshes,tiles
if __name__=='__main__':
    m,t=build();print({k:len(v)//3 for k,v in m.items()},t)
