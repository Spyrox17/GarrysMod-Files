import struct,sys,os
d=open(sys.argv[1],'rb').read()
n=struct.unpack('<I',d[-4:])[0]
rs=len(d)-8-n*148
print(n,'files')
os.makedirs(sys.argv[2],exist_ok=True)
for i in range(n):
    r=d[rs+i*148:rs+(i+1)*148]
    off,sz=struct.unpack('<II',r[:8])
    name=r[8:72].split(b"\0")[0].decode("latin1").replace("\\","/").rstrip("/")
    pp=os.path.join(sys.argv[2],name);os.makedirs(os.path.dirname(pp) or ".",exist_ok=True);(sz and not os.path.isdir(pp)) and open(pp,"wb").write(d[off:off+sz])
    print(name,sz)
