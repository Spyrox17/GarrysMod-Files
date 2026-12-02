import struct
from PIL import Image
D=open('/mnt/user-data/uploads/Claude/mw3/zbd/c1/texture.zbd','rb').read()
n=struct.unpack('<I',D[12:16])[0]
ENT={}
for i in range(n):
    r=D[24+i*40:24+i*40+40]; ENT[r[:32].split(b'\0')[0].decode('latin1')]=struct.unpack('<i',r[32:36])[0]
def dec(nm):
    o=ENT[nm]; flag=struct.unpack('<I',D[o:o+4])[0]; w,h=struct.unpack('<HH',D[o+4:o+8]); pc=struct.unpack('<I',D[o+12:o+16])[0]
    idx=D[o+16:o+16+w*h]; pal=D[o+16+w*h:o+16+w*h+pc*2]
    P=[]
    for i in range(pc):
        v=struct.unpack_from('<H',pal,i*2)[0]
        r=(v>>11)&31; g=(v>>5)&63; b=v&31
        P.append(((r*255+15)//31,(g*255+31)//63,(b*255+15)//31))
    im=Image.new('RGBA',(w,h))
    px=im.load()
    for y in range(h):
        for x in range(w):
            k=idx[y*w+x]
            c=P[k] if k<pc else (255,0,255)
            a=255
            if flag&0x0e==0x0a and k==0: a=0
            px[x,y]=c+(a,)
    return im,flag,pc
if __name__=='__main__':
    names=[k for k in ENT if 'cpit' in k.lower()]
    ims=[]
    for nm in names:
        im,fl,pc=dec(nm); im.save(f'/tmp/mw3/cp/{nm}.png'); ims.append((nm,im))
    W=1100;sheet=Image.new('RGBA',(W,900),(60,60,60,255));x=y=rowh=0
    for nm,im in ims:
        if x+im.width>W: x=0;y+=rowh+4;rowh=0
        sheet.paste(im,(x,y),im);x+=im.width+4;rowh=max(rowh,im.height)
    sheet.save('/tmp/mw3/cp_sheet.png');print(names)
