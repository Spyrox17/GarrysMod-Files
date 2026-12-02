import struct,sys,json
def parse(b):
    p=[0]
    def u():
        v=struct.unpack_from('<I',b,p[0])[0];p[0]+=4;return v
    def item():
        t=u()
        if t==1:
            v=struct.unpack_from('<i',b,p[0])[0];p[0]+=4;return v
        if t==2:
            v=struct.unpack_from('<f',b,p[0])[0];p[0]+=4;return round(v,5)
        if t==3:
            n=u();s=b[p[0]:p[0]+n].decode('latin1');p[0]+=n;return s
        if t==4:
            n=u();return [item() for _ in range(n-1)]
        raise Exception('bad type %d at %d'%(t,p[0]-4))
    r=item()
    return r,p[0]
def todict(x):
    if isinstance(x,list):
        if x and len(x)%2==0 and all(isinstance(x[i],str) and isinstance(x[i+1],list) for i in range(0,len(x),2)):
            return {x[i]:todict(x[i+1]) for i in range(0,len(x),2)}
        return [todict(i) for i in x]
    return x
if __name__=='__main__':
    b=open(sys.argv[1],'rb').read()
    r,e=parse(b)
    print('parsed',e,'of',len(b),file=sys.stderr)
    print(json.dumps(todict(r),indent=1))

def todict2(x):
    if isinstance(x,list):
        out={};i=0;ok=False
        while i<len(x):
            if isinstance(x[i],str) and i+1<len(x) and isinstance(x[i+1],list):
                out[x[i]]=todict2(x[i+1]);i+=2;ok=True
            else:i+=1
        if ok and out:return out
        return [todict2(i) for i in x]
    return x
