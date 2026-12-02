import sys,json
MECHNAME='thor'
sys.path.insert(0,'/tmp/mw3')
import gen_mech,gen_cp,gen_lab
URL=sys.argv[1]
CPURL=sys.argv[2]
MESHBASE=sys.argv[3] if len(sys.argv)>3 else ''
import hashlib,os
nodes,meshes,fps,tiles=gen_mech.build('thor')
A=gen_mech.ATLAS
def f(v):
    s=('%.2f'%v).rstrip('0').rstrip('.');return '0' if s in('-0','') else s
def g(v):
    s=('%.3f'%v).rstrip('0').rstrip('.');return '0' if s in('-0','') else s
out=[]
out.append('local TILES = {   -- where each texture sits in the atlas: x, y, width, height in pixels')
for t in tiles:
    r=A[t] if t in A else A['mech01']
    out.append('    {%d, %d, %d, %d},   -- %s'%(r[0],r[1],r[2],r[3],t))
out.append('}')
out.append('local TILENAMES = {'+', '.join('"%s"'%t for t in tiles)+'}')
out.append('-- skeleton: parent, then offset from the parent in meters (x forward, y left, z up)')
out.append('local NODES = {')
for k,(p,o) in nodes.items():
    out.append('    %s = {"%s", %s, %s, %s},'%(k,p or '',f(o[0]),f(o[1]),f(o[2])))
out.append('}')
out.append('-- where weapons will mount, same layout as NODES (not used yet)')
out.append('local FIREPOINTS = {')
for k,(p,o) in fps.items():
    out.append('    %s = {"%s", %s, %s, %s},'%(k,p or '',f(o[0]),f(o[1]),f(o[2])))
out.append('}')
dl=[]
for k,tr in meshes.items():
    nums=[]
    for q in tr:nums+= [f(q[0]),f(q[1]),f(q[2]),str(q[3]),g(q[4]),g(q[5])]
    dl.append('M %s|%s'%(k,','.join(nums)))
out.append('-- the mesh data is downloaded, see MeshURL')
out.append('MESHES = {}')
out.append('MESHNAMES = {'+', '.join('"%s"'%k for k in meshes)+'}')
cpm,cpt=gen_cp.build()
out.append('-- cockpit interior from the game (mech_thor_hud), in the torso frame, with its own texture sheet')
out.append('local CPSIZE = {%d, %d}'%tuple(gen_cp.AT['size']))
out.append('local CPTILES = {')
for t in cpt:
    r=gen_cp.AT['tiles'][t]
    out.append('    {%d, %d, %d, %d},   -- %s'%(r[0],r[1],r[2],r[3],t))
out.append('}')
for k,tr in cpm.items():
    nums=[]
    for q in tr:nums+= [f(q[0]),f(q[1]),f(q[2]),str(q[3]),g(q[4]),g(q[5])]
    dl.append('C %s|%s'%(k,','.join(nums)))
out.append('CPMESHES = {}')
blob='\n'.join(dl)+'\n'
h=hashlib.md5(blob.encode()).hexdigest()[:8]
fn='%s_meshes_%s.txt'%(MECHNAME,h)
os.makedirs('/home/claude/garrysmod-files/mw3/meshes',exist_ok=True)
open('/home/claude/garrysmod-files/mw3/meshes/'+fn,'w',newline='\n').write(blob)
MESHURL=MESHBASE+fn
out.append(gen_lab.emit())
t=open('/tmp/mw3/thor/template.lua').read().replace('@@DATA@@','\n'.join(out)).replace('@@TEXURL@@',URL).replace('@@CPURL@@',CPURL).replace('@@MESHURL@@',MESHURL)
import re
t=re.sub(r'(?m)^local ([A-Z][A-Za-z0-9_]+) = ', r'\1 = ', t)   # settings and data become globals, a function may only capture 60 locals
head,body=t.split('-- @@SPLIT@@\n')
urls=re.findall(r'(?m)^(?:TextureURL|CockpitURL|MeshURL|SfxURL|ExtraURL|EngineURL|ServoURL) = .*\n',head)
for u in urls: head=head.replace(u,'')
head=re.sub(r'\n-- =+\n-- 15\. LINKS[^\n]*\n(?:-- [^\n]*\n)*-- =+\n','\n',head)
body=''.join(urls)+body
REV=int(re.search(r'MW3 Thor revision (\d+)',t).group(1))
h=hashlib.md5(body.encode()).hexdigest()[:8]
stem='thor_rev%d_%s'%(REV,h)
cd='/home/claude/garrysmod-files/mw3/thor/code/'
os.makedirs(cd,exist_ok=True)
open(cd+stem+'.lua','w',newline='\n').write(body)
open(cd+'latest.txt','w',newline='\n').write(stem+'\n')
chip=head+open('/tmp/mw3/thor/loader.lua').read()
open('/tmp/mw3/thor/thor_rev%d_chip.lua'%REV,'w').write(chip);print(len(chip),len(body),stem)
