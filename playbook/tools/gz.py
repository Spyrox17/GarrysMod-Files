import struct
d=open('/mnt/user-data/uploads/Claude/mw3/zbd/c1/gamez.zbd','rb').read()
o=68504+12;N=2737
recs=[struct.unpack_from('<24I',d,o+96*k) for k in range(N)]
def mesh(k):
    r=recs[k];off=r[23];end=recs[k+1][23] if k+1<N else None
    vc,pc,nc=r[5],r[4],r[6]
    verts=[struct.unpack_from('<3f',d,off+12*i) for i in range(vc)]
    norms=[struct.unpack_from('<3f',d,off+12*vc+12*i) for i in range(nc)]
    p=off+12*vc+12*nc; q=p+36*pc; polys=[]
    for j in range(pc):
        w=struct.unpack_from('<9I',d,p+36*j); n=w[0]&0xFF; fl=w[0]>>8
        idx=struct.unpack_from('<%dI'%n,d,q); q+=4*n
        nidx=None
        if fl&2: nidx=struct.unpack_from('<%dI'%n,d,q); q+=4*n
        if w[4]: uv=struct.unpack_from('<%df'%(2*n),d,q); q+=8*n
        else: uv=(0.0,)*(2*n)
        col=struct.unpack_from('<%df'%(3*n),d,q); q+=12*n
        polys.append({'n':n,'fl':fl,'idx':idx,'uv':uv,'tex':w[7],'w':w})
    return verts,norms,polys,q,end
if __name__=='__main__':
    ok=ex=bad=0;extra={}
    for k in range(N-1):
        try:
            verts,norms,polys,q,end=mesh(k)
        except Exception as e:
            bad+=1;continue
        if all((not p['idx']) or max(p['idx'])<len(verts) for p in polys): ok+=1
        if q==end: ex+=1
        else: extra[end-q]=extra.get(end-q,0)+1
    print('idx ok',ok,'exact end',ex,'err',bad)
    print(sorted(extra.items(),key=lambda x:-x[1])[:8])
