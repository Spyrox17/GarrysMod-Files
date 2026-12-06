import sys,json,struct
sys.path.insert(0,'/tmp/mw3')
import rtex,cpdec
from PIL import Image
Z='/mnt/user-data/uploads/Claude/mw3/zbd/rmechtex.zbd'
D,ENT=rtex.load(Z)
def raw(nm):
    o=ENT[nm];w,h=struct.unpack('<HH',D[o+4:o+8])
    im=Image.new('RGB',(w,h));px=im.load()
    for y in range(h):
        for x in range(w):
            v=struct.unpack_from('<H',D,o+16+(y*w+x)*2)[0]
            r=(v>>11)&31;g=(v>>5)&63;b=v&31
            px[x,y]=((r*255+15)//31,(g*255+31)//63,(b*255+15)//31)
    return im
def pack(ims,W,H):
    order=sorted(ims,key=lambda k:(-ims[k].size[1],-ims[k].size[0],k))
    x=y=rh=0;pos={}
    for k in order:
        w,h=ims[k].size
        if x+w>W:x=0;y+=rh;rh=0
        pos[k]=[x,y,w,h];x+=w;rh=max(rh,h)
    assert y+rh<=H,(y+rh,H)
    return pos
names=['vulture_305','vulture_310','vulture_307','footpad','vulture_302','mech01','vulture_301','vulture_311','vulture_308','weap_hole','vult09','vult06','vult05','vult07','vult10','vult11','vultur_d03','vultur_d01','vultur_d02','vult08','vulture_306','vulture_304','vulture_303','vultur_d04','vultur_d05','vulture_317']
ims={n:raw(n) for n in names}
pos=pack(ims,512,1024)
A=Image.new('RGB',(512,1024),(0,0,0))
for k,p in pos.items():A.paste(ims[k],(p[0],p[1]))
A.save('/tmp/mw3/mw3_vulture_atlas.png');json.dump(pos,open('/tmp/mw3/atlas_vulture.json','w'))
print('mech atlas used height',max(p[1]+p[3] for p in pos.values()))
cn=['cpit06','cpit01','madcat_cpit01','madcat_cpit02','madcat_cpit03','madcat_cpit04','cpit04','cpit05','cpit_window']
cims={n:cpdec.dec(n)[0] for n in cn}
cpos=pack(cims,512,512)
C=Image.new('RGBA',(512,512),(0,0,0,0))
for k,p in cpos.items():C.paste(cims[k],(p[0],p[1]))
C.save('/tmp/mw3/mw3_vulture_cockpit_atlas.png');json.dump({'size':[512,512],'tiles':cpos},open('/tmp/mw3/atlas_cp_vulture.json','w'))
print(cpos)
