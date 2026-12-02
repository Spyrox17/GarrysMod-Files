import struct,sys
class R:
    def __init__(s,b):s.b=b;s.p=0
    def u8(s):v=s.b[s.p];s.p+=1;return v
    def i32(s):v=struct.unpack_from('<i',s.b,s.p)[0];s.p+=4;return v
    def f3(s):v=struct.unpack_from('<3f',s.b,s.p);s.p+=12;return v
    def f2(s):v=struct.unpack_from('<2f',s.b,s.p);s.p+=8;return v
    def skip(s,n):s.p+=n
    def cs(s,n):v=s.b[s.p:s.p+n].split(b'\0')[0].decode('latin1');s.p+=n;return v
def node(r):
    n={}
    n['name']=r.cs(36);r.skip(1);fl=r.u8();r.skip(54);nc=r.u8();r.skip(115);n['active']=r.u8();r.skip(23)
    n['rot']=r.f3();r.skip(48);n['pos']=r.f3();r.skip(48)
    n['polys']=[];n['v']=[]
    if fl in(3,7):
        r.skip(8);r.u8();r.skip(7)
        pc=r.i32();c1=r.i32();c2=r.i32();r.skip(64)
        v1=[r.f3() for _ in range(c1)];v2=[r.f3() for _ in range(c2)]
        n['v']=v1
        hs=[]
        for _ in range(pc):
            sc=r.u8();u=r.b[r.p:r.p+27];r.skip(27);tex=r.i32();r.skip(4);hs.append((sc,u,tex))
        for sc,u,tex in hs:
            i1=[r.i32() for _ in range(sc)]
            i2=[r.i32() for _ in range(sc)] if u[13] else []
            tc=[r.f2() for _ in range(sc)] if u[17] else []
            r.skip(12*sc)
            n['polys'].append((i1,tc,tex))
    n['kids']=[node(r) for _ in range(nc)]
    return n
def walk(n,d=0):
    yield n,d
    for k in n['kids']:
        yield from walk(k,d+1)
if __name__=='__main__':
    b=open(sys.argv[1],'rb').read()
    # find header: try offset search
    for off in range(0,200):
        try:
            r=R(b);r.p=off;n=node(r)
            if r.p<=len(b) and n['name']:
                print('off',off,'end',r.p,'of',len(b));break
        except Exception as e:pass
    for k,d in walk(n):
        print('  '*d,k['name'],len(k['polys']),'polys',[round(x,2) for x in k['pos']],[round(x,2) for x in k['rot']])
