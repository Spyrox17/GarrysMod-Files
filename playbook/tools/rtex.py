import struct
from PIL import Image
def load(path):
    D=open(path,'rb').read()
    n=struct.unpack('<I',D[12:16])[0]
    ENT={}
    for i in range(n):
        r=D[24+i*40:24+i*40+40]; ENT[r[:32].split(b'\0')[0].decode('latin1')]=struct.unpack('<i',r[32:36])[0]
    return D,ENT
def dec(D,ENT,nm):
    o=ENT[nm]; flag=struct.unpack('<I',D[o:o+4])[0]; w,h=struct.unpack('<HH',D[o+4:o+8]); pc=struct.unpack('<I',D[o+12:o+16])[0]
    idx=D[o+16:o+16+w*h]; pal=D[o+16+w*h:o+16+w*h+pc*2]
    P=[]
    for i in range(pc):
        v=struct.unpack_from('<H',pal,i*2)[0]
        r=(v>>11)&31; g=(v>>5)&63; b=v&31
        P.append(((r*255+15)//31,(g*255+31)//63,(b*255+15)//31))
    im=Image.new('RGB',(w,h)); px=im.load()
    for y in range(h):
        for x in range(w):
            k=idx[y*w+x]; px[x,y]=P[k] if k<pc else (255,0,255)
    return im,flag,pc
