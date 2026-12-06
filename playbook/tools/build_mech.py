import sys,json,os,re,hashlib
sys.path.insert(0,'/tmp/mw3')
MECH=sys.argv[1]          # thor or bushwacker
URL,CPURL,MESHBASE=sys.argv[2],sys.argv[3],sys.argv[4]
REPO='/home/claude/garrysmod-files'
RAW='https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/'
os.environ['MECH']={'thor':'thor','bushwacker':'bush','owens':'owens','annihilator':'annihilator','daishi':'daishi','vulture':'vulture'}[MECH]
import gen_mech,gen_cp,gen_lab
REV=json.load(open('/tmp/mw3/revs.json'))[MECH]
NAME={'thor':'Thor','bushwacker':'Bushwacker','owens':'Owens','annihilator':'Annihilator','daishi':'Daishi','vulture':'Vulture'}[MECH]
nodes,meshes,fps,tiles=gen_mech.build(MECH)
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
out.append('-- where weapons mount, same layout as NODES')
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
cpm,cpt=(gen_cp.build() if MECH=='thor' else gen_cp.build(MECH))
out.append('-- cockpit interior from the game, in the torso frame, with its own texture sheet')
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
fn='%s_meshes_%s.txt'%(MECH,h)
os.makedirs(REPO+'/mw3/meshes',exist_ok=True)
open(REPO+'/mw3/meshes/'+fn,'w',newline='\n').write(blob)
MESHURL=MESHBASE+fn
out.append(gen_lab.emit())
t=open('/tmp/mw3/thor/template.lua').read()
# ---- per-mech changes to the shared template
if MECH=='bushwacker':
    B=open('/tmp/mw3/bushwacker/template.lua').read()
    def bline(name):
        m=re.search(r'(?m)^(?:local )?'+re.escape(name)+r'\b[^\n]*$',B); assert m,name; return m.group(0)
    def setline(name,newline_text):
        global t
        m=re.search(r'(?m)^(?:local )?'+re.escape(name)+r'\b[^\n]*$',t); assert m,name
        t=t[:m.start()]+newline_text+t[m.end():]
    for n in ['MaxSpeedKph','AccelFrac','DecelFrac','TurnRate','TorsoLimit','BodyRadius','BodyHalfWidth','BodyHeight','CamBack','CamUp','TopEye','CockpitEye','VitalsCenter','LegTop','HeadBottom','ArmX','ArmY','PartList','StrideMax','StrideFastMax','StrideMin','TurnLift','StepLift','CrouchDrop','KneeBack','ShinLen','StandDrop','CrouchFrac, CrouchSpeed']:
        if n=='ArmY' and not re.search(r'(?m)^(?:local )?ArmY\b',t): raise SystemExit('ArmY missing in thor')
        setline(n,bline(n))
    # the Bushwacker's long bird legs: faster, longer strides and a run with both feet off the ground
    setline('RunCurve','RunCurve = 2                 -- the walk blends into the run smoothly over the whole speed range instead of switching at RunKph. 1 is an even blend, higher saves the run for high speed. false goes back to the switch at RunKph')
    setline('RunHop','RunHop = 1                   -- timing of the hip bounce in the run. 1 puts the highest point of each bounce in the middle of the moment both feet are in the air (like a sprinter) and the lowest over the planted foot. 0 is the walk timing, highest over the planted foot. It blends in with the run')
    setline('MaxSpeedKph','MaxSpeedKph = 75            -- top speed as the speedometer shows it')
    setline('AccelFrac','AccelFrac = 0.3             -- game accel_rate: share of top speed gained per second when speeding up')
    setline('DecelFrac','DecelFrac = 0.8             -- game decel_rate: share of top speed lost per second when slowing down')
    setline('TurnRate','TurnRate = 65               -- most degrees per second the legs can turn')
    setline('TurnKneeKph','TurnKneeKph = 35             -- above this speed the radius grows faster')
    setline('TurnTier1Kph','TurnTier1Kph = 35            -- from this speed the radius is multiplied by the next value (the base curve above stops growing here)')
    setline('SeatHeight','SeatHeight = 0.5            -- meters above the ground the seat sits, between the feet, so you can walk up and press E')
    setline('StrideFastMax','StrideFastMax = 4.4         -- longest reach of a stride, the long bird legs can stretch much further than the Thor\'s')
    setline('RunKph','RunKph = 42                -- above this speed (kph) the walk turns into a run: the feet stay planted for less of each step, so there is a moment with both in the air. 999 keeps it a walk')
    setline('StrideCurve','StrideCurve = 1.0           -- the stride grows smoothly with speed from StrideMin to StrideFastMax, 1 is a straight line, higher keeps strides short for longer')
    setline('LiftGain','LiftGain = 1.2                -- extra foot lift at top speed, as a multiple of StepLift. The lift grows with speed, so a run lifts the feet much higher than a walk and they land further out')
    setline('FootTilt','FootTilt = 25                -- degrees the foot tips at the end of a stride: toes up when it lands out in front (heel first), toes down as it leaves behind. 0 keeps the feet flat')
    setline('BobAmp','BobAmp = 0.35               -- up and down bounce of the hips, total height in meters from lowest to highest')
    setline('RunStance','RunStance = 0.34           -- share of each step a foot is planted at full run, under 0.5 means both feet are in the air for a moment, lower gives longer little leaps')
    setline('RunBob','RunBob = 1.5                -- how much more the hips bounce in the run, as a multiple of BobAmp')
    setline('ToeCurl','ToeCurl = 70                -- degrees the four toes bend down while a foot swings through the air, most in the middle of the swing. Stronger in the run. 0 keeps the toes straight')
    setline('RunLift','RunLift = 1.3               -- extra lift once the run starts, as a multiple')
    setline('RunLean','RunLean = 1.4               -- how much further the body leans forward in the run, as a multiple of LeanMax')
    # weapons: the four the Bushwacker has, with its own mounts
    T=open('/tmp/template_rev115.lua').read()
    i=T.index('\nWeapons = {\n')+len('\nWeapons = {\n'); j=T.index('        name = "Laser Large"'); j=T.rfind('    {\n',0,j)
    W=T[i:j]
    W=W.replace('mount = "firepoint01",    -- where it fires from, the right hand\n        zone = "gun100",          -- the internal or body part that carries it, if that is destroyed the weapon stops working','mount = "firepoint01",    -- where it fires from, the right hand\n        zone = "rarm",            -- the body part that carries it, if that is destroyed the weapon stops working')
    W=W.replace('mount = "firepoint03",    -- left hand, lower barrel','mount = "firepoint03",    -- left hand')
    W=W.replace('mount = "firepoint02",    -- left hand, upper barrel\n        zone = "mortar"','mount = "firepoint02",    -- right hand, second barrel\n        zone = "rarm"')
    W=W.replace('mount = "firepoint04",    -- top of the left torso\n        zone = "pod"','mount = "firepoint07",    -- top of the left torso\n        zone = "ltorso"')
    assert 'gun100' not in W and 'mortar' not in W and 'firepoint04' not in W, 'weapon zones'
    a=t.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b2=t.index('\n}\n',a)
    t=t[:a]+W.rstrip('\n')+t[b2:]
    t=t.replace("-- the weapons the Thor carries for now","-- the weapons the Bushwacker carries for now",1)
    # no test code in this mech
    a=t.index("\n-- ============================================================\n-- 14. TEST CODE"); b2=t.index("\n-- ============================================================\n-- 15. LINKS")
    t=t[:a]+t[b2:]
    t=t.replace("--  14. TEST CODE, weapons being tried out\n","",1)
    t=t.replace('local FPLOC = @@FPLOC@@','local FPLOC = {"rarm", "rarm", "larm", "larm", "rtorso", "ltorso", "ltorso", "torso", "torso", "head", "head"}')
    t=t.replace('ArmFirepoints = {rarm = "firepoint01", larm = "firepoint02"}','ArmFirepoints = {rarm = "firepoint01", larm = "firepoint03"}')
elif MECH=='owens':
    def setline(name,newline_text):
        global t
        m=re.search(r'(?m)^(?:local )?'+re.escape(name)+r'\b[^\n]*$',t); assert m,name
        t=t[:m.start()]+newline_text+t[m.end():]
    OV=[
     "MaxSpeedKph = 105           -- top speed as the speedometer shows it. The Owens is a lot faster than the Bushwacker",
     "ReverseFrac = 0.5           -- top reverse speed as a share of top speed",
     "TurnRadiusMin = 2            -- meters, tightest circle at a crawl",
     "TurnRadiusPerKph = 0.15       -- meters of turn radius added for every kph it is going right now, up to the knee speed (not tied to top speed, so a slow mech stays tight)",
     "TurnKneeKph = 35             -- above this speed the radius grows faster",
     "TurnRadiusPerKphFast = 1.9   -- meters added per kph above the knee speed",
     "TurnTier1Kph = 35            -- from this speed the radius is multiplied by the next value (the base curve above stops growing here)",
     "TurnTier1Mult = 1.0",
     "TurnTier2Kph = 60            -- from this speed the radius is multiplied by the next value",
     "TurnTier2Mult = 1.25",
     "TurnInPlace = true         -- false: the legs can only turn while the mech is moving, true allows turning on the spot",
     "ShutdownLean = 12              -- degrees the whole body leans forward when shut down",
     "ShutdownHead = 8               -- extra degrees the head tips down on top of that",
     "ShutdownRate = 1.2",
     "TurnRadiusSq = 0.001         -- turn radius is one smooth curve of speed: TurnRadiusMin + TurnRadiusPerKph * kph + TurnRadiusSq * kph squared, meters. The knee and tier settings do nothing",
     "RunCurve = 1.5              -- the walk blends into the run smoothly over the whole speed range. 1 is even, higher saves the run for high speed. RunKph and RunBlend do nothing",
     "TurnFootMatch = 1            -- in a turn each foot covers its own ground: the inside foot takes shorter steps (or steps backward in a tight turn), the outside foot longer ones. 0 gives both feet the same straight strides",
     "CrouchMax = 1.5              -- most the hips are allowed to sink, in meters. Long fast strides need the hips lower so the legs can reach",
     "LegReach = 1.0               -- share of the full leg length the long strides are allowed to use",
     "AccelFrac = 0.75            -- game accel_rate: share of top speed gained per second when speeding up",
     "DecelFrac = 1.5             -- game decel_rate: share of top speed lost per second when slowing down",
     "TurnRate = 80               -- most degrees per second the legs can turn (the game lists 5.25, unit unclear, same scale as the Thor's 2.91 = 45)",
     "TorsoLimit = 10             -- how far the torso can twist away from the legs, degrees each way (the game lists 15, the arms swing further than the torso)",
     "BodyRadius = 2.6            -- meters, how far ahead of the middle the body reaches",
     "BodyHalfWidth = 3.7         -- meters from the middle to the tip of each arm, so the sides are checked too",
     "BodyHeight = 8.0           -- meters, the top of the torso. Anything lower than this in front of the mech blocks it",
     "CamBack = 620               -- units behind the torso pivot",
     "CamUp = 290                 -- units above the torso pivot",
     "TopEye = Vector(0.3, 0, 4.4)   -- the \"above\" view: just over the top of the torso, meters: forward, left, up. It looks where you aim",
     "CockpitEye = Vector(1.3, -0.2, 0.1)   -- where the pilot's eyes are in the torso, meters: forward, left, up",
     "VitalsCenter = Vector(0, 0, 7.4)  -- the middle of the vitals, props within VitalsRadius of it count as vitals",
     "LegTop = 4.9                    -- below this height a prop is a leg",
     "HeadBottom = 9.5                -- above this height it is the head",
     "ArmY = 1.8                      -- further out to the side than this it is an arm. 0 uses ArmX instead",
     "StrideMax = 2.6             -- how far each foot reaches forward and back at full speed (longer strides mean slower steps)",
     "StrideFastMax = 5.2          -- longest reach of a stride at top speed. The legs can only stretch as far as CrouchMax and LegReach let them",
     "StrideMin = 0.8             -- the same at a crawl",
     "TurnLift = 0.25            -- how high a foot lifts for those shuffle steps",
     "StepLift = 0.5              -- how high a foot lifts",
     "CrouchDrop = 0.45            -- how far the hips sink while walking so the knees can bend",
     "KneeBack = true                  -- reverse knees: the knee points backward and the lower leg slants forward, like a bird",
     "ShinLen = 4.12                   -- meters from the knee to the ankle, measured on the model (knee to ankle is 4.12 slanted, 4.04 straight down)",
     "CrouchFrac, CrouchSpeed = 0.4, 3   -- how far the hips sink when crouched (share of the leg length) and how quickly",
     "LeanMax = 15                -- degrees the body leans forward at top speed (half of that going backwards). The game lists 18",
     "ArmYawLimit = 40              -- how far each arm can swing outward off the torso, degrees (the game aims up to 60 out and 20 in)",
     "StepHeight = 2.8            -- meters of ledge the mech walks up, anything taller blocks it",
     "TorsoRate = 60             -- degrees per second the torso twists, from the game's torso_limits",
     "ArmRate = 20                  -- degrees per second the arms swing to the aim, the torso only manages TorsoRate so the weapons lead it",
     "ArmYawInLimit = 20            -- how far each arm can swing inward, toward the middle of the mech, degrees",
     "ArmPitchUp = 15               -- how far the arms can raise",
     "ArmPitchDown = 15             -- how far the arms can lower",
     "StrideCurve = 1.0           -- the stride grows smoothly with speed from StrideMin to StrideFastMax, 1 is a straight line, higher keeps strides short for longer",
     "RunKph = 60                -- only used when RunCurve is false: above this speed (kph) the walk turns into a run. 999 keeps it a walk",
     "RunStance = 0.34           -- share of each step a foot is planted at full run, under 0.5 means both feet are in the air for a moment, lower gives longer little leaps",
     "RunBob = 1.5                -- how much more the hips bounce in the run, as a multiple of BobAmp",
     "BobAmp = 0.35               -- up and down bounce of the hips, total height in meters from lowest to highest",
     "FootTilt = 25                -- degrees the foot tips at the end of a stride: toes up when it lands out in front (heel first), toes down as it leaves behind. 0 keeps the feet flat",
     "ToeCurl = 70                -- degrees the four toes bend down while a foot swings through the air, most in the middle of the swing. Stronger in the run. 0 keeps the toes straight",
     "LiftGain = 1.2                -- extra foot lift at top speed, as a multiple of StepLift",
    ]
    import re as _re
    for line in OV:
        nm=_re.match(r'([A-Za-z0-9]+)',line).group(1)
        setline(nm if nm!='CrouchFrac' else 'CrouchFrac, CrouchSpeed',line)
    pl=["hip","torso","head","rarm","larm","rthigh","rcalf","rfoot","rtoe01","rtoe02","rtoe03","rtoe04","lthigh","lcalf","lfoot","ltoe01","ltoe02","ltoe03","ltoe04"]
    setline('PartList','PartList = {'+', '.join('"%s"'%p for p in pl)+'}')
    # the weapons the Owens OW-1 carries: from the shared list, with its own mounts
    T=open('/tmp/template_rev123_pre_owens.lua').read()
    a0=T.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b0=T.index('\n}\n',a0)
    WB=T[a0:b0]
    ents=re.split(r'\n    \},?\n',WB+'\n')
    def ent(name):
        for e in ents:
            if ('name = "%s"'%name) in e: return e+'\n    },\n'
        raise SystemExit('no weapon '+name)
    def mk(name,mount,zone,label):
        e=ent(name)
        e=re.sub(r'mount = "firepoint\d+",[^\n]*','mount = "%s",    -- %s'%(mount,label),e)
        e=re.sub(r'zone = "[a-z]+",[^\n]*\n','zone = "%s",\n'%zone,e)
        return e
    W=mk('ER Small Laser','firepoint08','torso','torso, right')+mk('ER Small Laser','firepoint09','torso','torso, left')+mk('Laser Medium','firepoint05','head','head')+mk('LRM 5','firepoint04','larm','left arm')+mk('LRM 5','firepoint02','rarm','right arm')
    W=W.replace('{\n        name = "ER Small Laser", kind','{\n        name = "ER Small Laser", kind')
    a=t.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b2=t.index('\n}\n',a)
    t=t[:a]+'    {\n'+W.rstrip('\n')+t[b2:] if not W.lstrip().startswith('{') else t[:a]+W.rstrip('\n')+t[b2:]
    t=t.replace("-- the weapons the Thor carries for now","-- the weapons the Owens carries for now",1)
    t=t.replace('local FPLOC = @@FPLOC@@','local FPLOC = {"rarm", "rarm", "larm", "larm", "head", "rtorso", "ltorso", "torso", "torso"}')
    t=t.replace('ArmFirepoints = {rarm = "firepoint01", larm = "firepoint02"}','ArmFirepoints = {rarm = "firepoint01", larm = "firepoint03"}')
elif MECH=='annihilator':
    def setline(name,newline_text):
        global t
        m=re.search(r'(?m)^(?:local )?'+re.escape(name)+r'\b[^\n]*$',t); assert m,name
        t=t[:m.start()]+newline_text+t[m.end():]
    OV=[
     "MaxSpeedKph = 15            -- top speed as the speedometer shows it. The game lists 32.4, scaled the way the Thor's 86.4 became 40",
     "AccelFrac = 0.4             -- game accel_rate: share of top speed gained per second when speeding up",
     "DecelFrac = 0.8             -- game decel_rate: share of top speed lost per second when slowing down",
     "TurnRate = 28               -- most degrees per second the legs can turn (the game lists 1.8, the Thor's 2.91 = 45)",
     "TurnRadiusMin = 5            -- meters, tightest circle at a crawl",
     "TorsoLimit = 18             -- how far the torso can twist away from the legs, degrees each way, from the game's torso_limits",
     "TorsoRate = 100             -- degrees per second the torso twists, from the game's torso_limits",
     "ArmRate = 40                  -- degrees per second the arms swing to the aim",
     "ArmYawLimit = 60              -- how far each arm can swing outward off the torso, degrees",
     "ArmYawInLimit = 35            -- how far each arm can swing inward, toward the middle of the mech, degrees",
     "ArmPitchUp = 30               -- how far the arms can raise",
     "ArmPitchDown = 45             -- how far the arms can lower",
     "StepHeight = 3.0            -- meters of ledge the mech walks up, anything taller blocks it",
     "BodyRadius = 4.6            -- meters, how far ahead of the middle the body reaches",
     "BodyHalfWidth = 3.7         -- meters from the middle to the tip of each arm, so the sides are checked too",
     "BodyHeight = 12.3           -- meters, the top of the torso. Anything lower than this in front of the mech blocks it",
     "CamBack = 900               -- units behind the torso pivot",
     "CamUp = 430                 -- units above the torso pivot",
     "TopEye = Vector(0.5, 0, 4.7)   -- the \"above\" view: just over the top of the torso, meters: forward, left, up. It looks where you aim",
     "CockpitEye = Vector(2.0, 0, 3.9)   -- where the pilot's eyes are in the torso, meters: forward, left, up (the game's head spot)",
     "VitalsCenter = Vector(0.3, 0, 9.2)  -- the middle of the vitals, props within VitalsRadius of it count as vitals",
     "LegTop = 6.5                    -- below this height a prop is a leg",
     "HeadBottom = 12.0               -- above this height it is the head",
     "ArmY = 2.4                      -- further out to the side than this it is an arm. 0 uses ArmX instead",
     "StrideMax = 2.6             -- how far each foot reaches forward and back at full speed (longer strides mean slower steps)",
     "StrideFastMax = 3.4          -- longest reach of a stride at top speed",
     "StrideMin = 0.7             -- the same at a crawl",
     "StepLift = 1.0              -- how high a foot lifts",
     "TurnLift = 0.4            -- how high a foot lifts for those shuffle steps",
     "CrouchDrop = 0.8            -- how far the hips sink while walking so the knees can bend",
     "CrouchMax = 1.2              -- most the hips are allowed to sink, in meters",
     "LeanMax = 6                -- degrees the body leans forward at top speed (half of that going backwards)",
     "BobAmp = 0.3               -- up and down bounce of the hips, total height in meters from lowest to highest",
     "FootTilt = 15                -- degrees the foot tips at the end of a stride: toes up when it lands out in front (heel first), toes down as it leaves behind. 0 keeps the feet flat",
     "ToeCurl = 40                -- degrees the three toes bend down while a foot swings through the air. 0 keeps the toes straight",
     "ToeYaw = {0, 0, 0, 0}       -- the Annihilator's toes all point forward in the model, so none are turned",
     "WeaponGroups = true         -- number keys pick a group of weapons and left mouse fires the whole group at once. false goes back to one weapon per key",
    ]
    for line in OV:
        nm=re.match(r'([A-Za-z0-9]+)',line).group(1)
        setline(nm,line)
    pl=["hip","torso","head","rarm","rhand","larm","lhand","rthigh","rcalf","rfoot","rtoe01","rtoe02","rtoe03","lthigh","lcalf","lfoot","ltoe01","ltoe02","ltoe03"]
    setline('PartList','PartList = {'+', '.join('"%s"'%p for p in pl)+'}')
    T1=open('/tmp/template_rev115.lua').read(); T2=open('/tmp/template_rev123_pre_owens.lua').read()
    def blocks(T):
        a0=T.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b0=T.index('\n}\n',a0)
        return re.split(r'\n    \},?\n',T[a0:b0]+'\n')
    E1,E2=blocks(T1),blocks(T2)
    def mk(name,mount,zone,label,grp):
        for e in E1+E2:
            if ('name = "%s"'%name) in e: break
        else: raise SystemExit('no weapon '+name)
        e=re.sub(r'mount = "firepoint\d+",[^\n]*','mount = "%s",    -- %s'%(mount,label),e)
        e=re.sub(r'zone = "[a-z0-9]+",[^\n]*\n','zone = "%s",\n'%zone,e)
        e=re.sub(r'(name = "[^"]+", kind = "[a-z]+",)',r'\1 group = %d,'%grp,e,count=1)
        return e.rstrip(',')+'\n    },\n'
    W=(mk('Laser Large','firepoint05','torso','torso, right',1)+mk('Laser Large','firepoint06','torso','torso, left',1)
      +mk('Laser Medium','firepoint02','rarm','right hand, lower barrel',1)+mk('Laser Medium','firepoint04','larm','left hand, lower barrel',1)
      +mk('ER PPC','firepoint01','rarm','right hand',2)+mk('ER PPC','firepoint03','larm','left hand',2)
      +mk('AC/10','firepoint07','rtorso','right torso',3)+mk('AC/10','firepoint08','ltorso','left torso',3))
    def pulse(nm,mount,zone,label,cool,rng,bt,bw,col,fcol,fs,hs,hc):
        return """    {
        name = "%s", kind = "pulse", group = 5,
        mount = "%s",    -- %s
        zone = "%s",
        cool = %s, range = %s, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = %s, heatCool = %s, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = %s, beamWidth = %s, beamColor = %s,
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = %s, flashSize = %s, flashTime = 0.1,
        impact = "spark", impactColor = %s, impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
"""%(nm,mount,label,zone,cool,rng,hs,hc,bt,bw,col,fcol,fs,col)
    def mgun(mount,zone,label):
        return """    {
        name = "Machine Gun", kind = "ac", group = 6,
        mount = "%s",    -- %s
        zone = "%s",
        cool = 0.15, range = 600, speed = 800, length = 3, hitRadius = 0.1,   -- fires constantly while held, no recharge bar (ammo comes later)
        noBar = true, burst = 3, burstGap = 0.05, scatter = 1.2, soundEvery = 2, flashEvery = 3,
        fire = "wep_mgun", hitSound = "ricochet1", equip = "vox_wep_mgun",
        flashColor = Color(255, 200, 90), flashSize = 40, flashTime = 0.05,
        impact = "flash", impactColor = Color(255, 200, 120), impactSize = 25, impactTime = 0.15, impactGap = 0.12, circleSize = 0
    },
"""%(mount,label,zone)
    W+=(pulse('Pulse Laser Large','firepoint05','torso','torso, right',0.05,800,0.15,16,'Color(70, 140, 255)','Color(120, 170, 255)',160,0.025,0.2)
       +pulse('Pulse Laser Large','firepoint06','torso','torso, left',0.05,800,0.15,16,'Color(70, 140, 255)','Color(120, 170, 255)',160,0.025,0.2)
       +pulse('Pulse Laser Medium','firepoint07','rtorso','right torso',0.05,500,0.15,12,'Color(80, 255, 110)','Color(120, 255, 150)',130,0.0225,0.25)
       +pulse('Pulse Laser Medium','firepoint08','ltorso','left torso',0.05,500,0.15,12,'Color(80, 255, 110)','Color(120, 255, 150)',130,0.0225,0.25)
       +pulse('Pulse Laser Small','firepoint02','rarm','right hand, lower barrel',0.05,340,0.15,8,'Color(255, 235, 110)','Color(255, 240, 150)',90,0.025,0.3)
       +pulse('Pulse Laser Small','firepoint04','larm','left hand, lower barrel',0.05,340,0.15,8,'Color(255, 235, 110)','Color(255, 240, 150)',90,0.025,0.3)
       +mgun('firepoint01','rarm','right hand')+mgun('firepoint03','larm','left hand'))
    L15=mk('LRM 20','firepoint09','head','head, test only',4)
    L15=L15.replace('name = "LRM 20"','name = "LRM 15"').replace('salvo = 20','salvo = 15').replace('wep_lrm20','wep_lrm15').replace('cool = 4.0','cool = 3.5')
    W+=L15
    a=t.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b2=t.index('\n}\n',a)
    t=t[:a]+W.rstrip('\n')+t[b2:]
    t=t.replace("-- the weapons the Thor carries for now","-- the weapons the Annihilator carries for now: lasers on key 1, PPCs on key 2, autocannons on key 3",1)
    t=t.replace('local FPLOC = @@FPLOC@@','local FPLOC = {"rarm", "rarm", "larm", "larm", "torso", "torso", "rtorso", "ltorso", "head"}')
    t=t.replace('ArmFirepoints = {rarm = "firepoint01", larm = "firepoint02"}','ArmFirepoints = {rarm = "firepoint01", larm = "firepoint03"}')
elif MECH=='daishi':
    def setline(name,newline_text):
        global t
        m=re.search(r'(?m)^(?:local )?'+re.escape(name)+r'\b[^\n]*$',t); assert m,name
        t=t[:m.start()]+newline_text+t[m.end():]
    OV=[
     "MaxSpeedKph = 20            -- top speed as the speedometer shows it. The game lists 54.3 to 55, scaled the way the Thor's 86.4 became 40",
     "AccelFrac = 0.2             -- game accel_rate: share of top speed gained per second when speeding up",
     "DecelFrac = 0.3             -- game decel_rate: share of top speed lost per second when slowing down",
     "TurnRate = 35               -- most degrees per second the legs can turn (the game lists 1.95, the Thor's 2.91 = 45)",
     "TurnRadiusMin = 5            -- meters, tightest circle at a crawl",
     "TorsoLimit = 20             -- how far the torso can twist away from the legs, degrees each way, from the game's torso_limits",
     "TorsoRate = 80             -- degrees per second the torso twists, from the game's torso_limits",
     "ArmRate = 50                  -- degrees per second the arms swing to the aim",
     "ArmYawLimit = 80              -- how far each arm can swing outward off the torso, degrees",
     "ArmYawInLimit = 25            -- how far each arm can swing inward, toward the middle of the mech, degrees",
     "ArmPitchUp = 35               -- how far the arms can raise",
     "ArmPitchDown = 35             -- how far the arms can lower",
     "TurnKneeKph = 25             -- above this speed the radius grows faster",
     "TurnTier1Kph = 32            -- from this speed the radius is multiplied by the next value (the base curve above stops growing here)",
     "WaterSlow = 0.25                -- top speed lost per stage",
     "AnimSpeed = 0.95             -- leg cycle rate, 1 plants the feet exactly (no sliding), other values make them slide",
     "StepHeight = 2.5            -- meters of ledge the mech walks up, anything taller blocks it",
     "BodyRadius = 4.2            -- meters, how far ahead of the middle the body reaches",
     "BodyHalfWidth = 4.6         -- meters from the middle to the tip of each arm, so the sides are checked too",
     "BodyHeight = 11.2           -- meters, the top of the torso. Anything lower than this in front of the mech blocks it",
     "CamBack = 850               -- units behind the torso pivot",
     "CamUp = 400                 -- units above the torso pivot",
     "TopEye = Vector(1.0, 0, 4.3)   -- the \"above\" view: just over the top of the torso, meters: forward, left, up. It looks where you aim",
     "CockpitEye = Vector(1.3, 0, 1.9)   -- where the pilot's eyes are in the torso, meters: forward, left, up (the game's head spot)",
     "VitalsCenter = Vector(-0.65, 0, 9.0)  -- the middle of the vitals, props within VitalsRadius of it count as vitals",
     "LegTop = 5.8                    -- below this height a prop is a leg",
     "HeadBottom = 10.8               -- above this height it is the head",
     "ArmY = 3.5                      -- further out to the side than this it is an arm. 0 uses ArmX instead",
     "StrideMax = 1.3             -- how far each foot reaches forward and back at full speed (longer strides mean slower steps)",
     "StrideFastMax = 2.0          -- longest reach of a stride at top speed",
     "StrideMin = 0.6             -- the same at a crawl",
     "StepLift = 0.9              -- how high a foot lifts",
     "TurnLift = 0.4            -- how high a foot lifts for those shuffle steps",
     "CrouchDrop = 0.7            -- how far the hips sink while walking so the knees can bend",
     "CrouchMax = 1.0              -- most the hips are allowed to sink, in meters",
     "LeanMax = 6                -- degrees the body leans forward at top speed (half of that going backwards)",
     "BobAmp = 0.3               -- up and down bounce of the hips, total height in meters from lowest to highest",
     "FootTilt = 15                -- degrees the foot tips at the end of a stride: toes up when it lands out in front (heel first), toes down as it leaves behind. 0 keeps the feet flat",
     "ToeCurl = 40                -- degrees the three toes bend down while a foot swings through the air. 0 keeps the toes straight",
     "ToeYaw = {0, 0, 0, 0}       -- the Daishi's toes all point forward in the model, so none are turned",
     "WeaponGroups = true         -- number keys pick a group of weapons and left mouse fires the whole group at once. false goes back to one weapon per key",
    ]
    for line in OV:
        nm=re.match(r'([A-Za-z0-9]+)',line).group(1)
        setline(nm,line)
    pl=["hip","torso","head","rarm","rhand","larm","lhand","rthigh","rcalf","rfoot","rtoe01","rtoe02","rtoe03","lthigh","lcalf","lfoot","ltoe01","ltoe02","ltoe03"]
    # the Daishi's cockpit shell has its own size: close its back, floor, roof and sides in the torso frame (chip x forward, y left, z up)
    _i=t.index('    local function buildFill()'); _j=t.index('    -- returns a function that does a slice of the work each call')
    t=t[:_i]+"""    local function buildFill()
        local function M(x, y, z) return Vector(x * UPM, y * UPM * MY, z * UPM) end
        local x0, x1, y0, y1, z0, z1 = -0.25, 2.15, -2.2, 2.2, 0.05, 2.95
        local quads = {
            {M(x0, y0, z0), M(x1, y0, z0), M(x1, y1, z0), M(x0, y1, z0)},     -- floor
            {M(x0, y0, z1), M(x1, y0, z1), M(x1, y1, z1), M(x0, y1, z1)},     -- roof
            {M(x0, y0, z0), M(x0, y1, z0), M(x0, y1, z1), M(x0, y0, z1)},     -- back
            {M(x0, y0, z0), M(x1, y0, z0), M(x1, y0, z1), M(x0, y0, z1)},     -- side
            {M(x0, y1, z0), M(x1, y1, z0), M(x1, y1, z1), M(x0, y1, z1)},     -- side
        }
        local col = Color(0, 0, 0, 255)
        local verts = {}
        for _, q in ipairs(quads) do
            for _, t in ipairs({{1, 2, 3}, {1, 3, 4}, {1, 3, 2}, {1, 4, 3}}) do
                for _, k in ipairs(t) do verts[#verts + 1] = {pos = q[k], normal = Vector(0, 0, 1), u = 0, v = 0, color = col} end
            end
        end
        return mesh.createFromTable(verts)
    end

"""+t[_j:]
    setline('PartList','PartList = {'+', '.join('"%s"'%p for p in pl)+'}')
    T1=open('/tmp/template_rev115.lua').read(); T2=open('/tmp/template_rev123_pre_owens.lua').read()
    def blocks(T):
        a0=T.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b0=T.index('\n}\n',a0)
        return re.split(r'\n    \},?\n',T[a0:b0]+'\n')
    E1,E2=blocks(T1),blocks(T2)
    def mk(name,mount,zone,label,grp):
        for e in E1+E2:
            if ('name = "%s"'%name) in e: break
        else: raise SystemExit('no weapon '+name)
        e=re.sub(r'mount = "firepoint\d+",[^\n]*','mount = "%s",    -- %s'%(mount,label),e)
        e=re.sub(r'zone = "[a-z0-9]+",[^\n]*\n','zone = "%s",\n'%zone,e)
        e=re.sub(r'(name = "[^"]+", kind = "[a-z]+",)',r'\1 group = %d,'%grp,e,count=1)
        return e.rstrip(',')+'\n    },\n'
    def erl(mount,zone,label,grp):
        e=mk('Laser Large',mount,zone,label,grp)
        return e.replace('name = "Laser Large"','name = "ER Large Laser"').replace('range = 600','range = 800').replace('cool = 3.0','cool = 3.0')
    def uac(mount,zone,label,grp):
        e=mk('AC/10',mount,zone,label,grp)
        e=e.replace('name = "AC/10"','name = "Ultra AC/5"').replace('cool = 1.5','cool = 1.0').replace('burst = 10,','burst = 6,')
        return e
    def lrm10(mount,zone,label,grp):
        e=mk('LRM 20',mount,zone,label,grp)
        return e.replace('name = "LRM 20"','name = "LRM 10"').replace('salvo = 20','salvo = 10').replace('wep_lrm20','wep_lrm15').replace('cool = 4.0','cool = 3.0')
    W=(erl('firepoint03','larm','left hand, upper barrel',1)+erl('firepoint04','larm','left hand, lower barrel',1)+lrm10('firepoint07','ltorso','left torso',1)
      +erl('firepoint01','rarm','right hand, upper barrel',2)+erl('firepoint02','rarm','right hand, lower barrel',2)
      +uac('firepoint05','rtorso','right torso',3)+uac('firepoint06','ltorso','left torso',3))
    def pulse(nm,mount,zone,label,cool,rng,bt,bw,col,fcol,fs,hs,hc):
        return """    {
        name = "%s", kind = "pulse", group = 4,
        mount = "%s",    -- %s
        zone = "%s",
        cool = %s, range = %s, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = %s, heatCool = %s, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = %s, beamWidth = %s, beamColor = %s,
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = %s, flashSize = %s, flashTime = 0.1,
        impact = "spark", impactColor = %s, impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
"""%(nm,mount,label,zone,cool,rng,hs,hc,bt,bw,col,fcol,fs,col)
    def mgun(mount,zone,label):
        return """    {
        name = "Machine Gun", kind = "ac", group = 6,
        mount = "%s",    -- %s
        zone = "%s",
        cool = 0.15, range = 600, speed = 800, length = 3, hitRadius = 0.1,   -- fires constantly while held, no recharge bar (ammo comes later)
        noBar = true, burst = 3, burstGap = 0.05, scatter = 1.2, soundEvery = 2, flashEvery = 3,
        fire = "wep_mgun", hitSound = "ricochet1", equip = "vox_wep_mgun",
        flashColor = Color(255, 200, 90), flashSize = 40, flashTime = 0.05,
        impact = "flash", impactColor = Color(255, 200, 120), impactSize = 25, impactTime = 0.15, impactGap = 0.12, circleSize = 0
    },
"""%(mount,label,zone)
    W+=(pulse('Pulse Laser Medium','firepoint08','torso','torso',0.05,500,0.15,12,'Color(80, 255, 110)','Color(120, 255, 150)',130,0.0225,0.25)
       +pulse('Pulse Laser Medium','firepoint09','head','head',0.05,500,0.15,12,'Color(80, 255, 110)','Color(120, 255, 150)',130,0.0225,0.25)
       +pulse('Pulse Laser Medium','firepoint05','rtorso','right torso',0.05,500,0.15,12,'Color(80, 255, 110)','Color(120, 255, 150)',130,0.0225,0.25)
       +pulse('Pulse Laser Medium','firepoint06','ltorso','left torso',0.05,500,0.15,12,'Color(80, 255, 110)','Color(120, 255, 150)',130,0.0225,0.25))
    a=t.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b2=t.index('\n}\n',a)
    t=t[:a]+W.rstrip('\n')+t[b2:]
    t=t.replace("-- the weapons the Thor carries for now","-- the weapons the Daishi carries for now: left arm lasers and LRMs on key 1, right arm lasers on key 2, autocannons on key 3, pulse lasers on key 4",1)
    t=t.replace('local FPLOC = @@FPLOC@@','local FPLOC = {"rarm", "rarm", "larm", "larm", "rtorso", "ltorso", "ltorso", "torso", "head"}')
    t=t.replace('ArmFirepoints = {rarm = "firepoint01", larm = "firepoint02"}','ArmFirepoints = {rarm = "firepoint01", larm = "firepoint03"}')
elif MECH=='vulture':
    def setline(name,newline_text):
        global t
        m=re.search(r'(?m)^(?:local )?'+re.escape(name)+r'\b[^\n]*$',t); assert m,name
        t=t[:m.start()]+newline_text+t[m.end():]
    OV=[
     "MaxSpeedKph = 40            -- top speed as the speedometer shows it. The game lists 86.4, the same as the Thor, which became 40",
     "AccelFrac = 0.3             -- game accel_rate: share of top speed gained per second when speeding up",
     "DecelFrac = 0.5             -- game decel_rate: share of top speed lost per second when slowing down",
     "TurnRate = 50               -- most degrees per second the legs can turn (the game lists 3.21, the Thor's 2.91 = 45)",
     "TurnRadiusMin = 4            -- meters, tightest circle at a crawl",
     "ArmRate = 50                  -- degrees per second the arms swing to the aim",
     "ArmYawLimit = 80              -- how far each arm can swing outward off the torso, degrees",
     "ArmYawInLimit = 25            -- how far each arm can swing inward, toward the middle of the mech, degrees",
     "ArmPitchUp = 35               -- how far the arms can raise",
     "ArmPitchDown = 35             -- how far the arms can lower",
     "TurnKneeKph = 20             -- above this speed the radius grows faster",
     "TurnTier1Kph = 30            -- from this speed the radius is multiplied by the next value (the base curve above stops growing here)",
     "WaterSlow = 0.15                -- top speed lost per stage",
     "StepHeight = 2.6            -- meters of ledge the mech walks up, anything taller blocks it",
     "BodyRadius = 3.3            -- meters, how far ahead of the middle the body reaches",
     "BodyHalfWidth = 3.9         -- meters from the middle to the tip of each arm, so the sides are checked too",
     "BodyHeight = 10.5           -- meters, the top of the torso. Anything lower than this in front of the mech blocks it",
     "CamBack = 800               -- units behind the torso pivot",
     "CamUp = 380                 -- units above the torso pivot",
     "TopEye = Vector(0.3, 0, 4.4)   -- the \"above\" view: just over the top of the torso, meters: forward, left, up. It looks where you aim",
     "CockpitEye = Vector(-1.4, 0, 3.4)   -- where the pilot's eyes are in the torso, meters: forward, left, up (the game's head spot, behind the middle of the torso)",
     "VitalsCenter = Vector(-0.4, 0, 8.5)  -- the middle of the vitals, props within VitalsRadius of it count as vitals",
     "LegTop = 6.1                    -- below this height a prop is a leg",
     "HeadBottom = 10.1               -- above this height it is the head",
     "ArmY = 2.55                      -- further out to the side than this it is an arm. 0 uses ArmX instead",
     "StrideMax = 2.2             -- how far each foot reaches forward and back at full speed (longer strides mean slower steps)",
     "StrideFastMax = 4.0          -- longest reach of a stride at top speed",
     "StrideMin = 0.6             -- the same at a crawl",
     "StepLift = 0.8              -- how high a foot lifts",
     "TurnLift = 0.35            -- how high a foot lifts for those shuffle steps",
     "CrouchDrop = 0.75            -- how far the hips sink while walking so the knees can bend",
     "CrouchMax = 1.0              -- most the hips are allowed to sink, in meters",
     "LeanMax = 8                -- degrees the body leans forward at top speed (half of that going backwards)",
     "BobAmp = 0.3               -- up and down bounce of the hips, total height in meters from lowest to highest",
     "FootTilt = 15                -- degrees the foot tips at the end of a stride: toes up when it lands out in front (heel first), toes down as it leaves behind. 0 keeps the feet flat",
     "ToeCurl = 40                -- degrees the three toes bend down while a foot swings through the air. 0 keeps the toes straight",
     "ToeYaw = {0, 0, 0, 0}       -- the Vulture's toes all point forward in the model, so none are turned",
     "WeaponGroups = true         -- number keys pick a group of weapons and left mouse fires the whole group at once. false goes back to one weapon per key",
     "GroupNames = {\"LRM 20s\", \"Large Pulse Lasers\", \"Medium Pulse Lasers\", \"Missiles\", \"Pulse Lasers\", \"Machine Guns\", \"Group 7\", \"Group 8\", \"Group 9\"}   -- what each group is called on the weapon list",
    ]
    for line in OV:
        nm=re.match(r'([A-Za-z0-9]+)',line).group(1)
        setline(nm,line)
    pl=["hip","torso","head","rarm","rhand","larm","lhand","rthigh","rcalf","rfoot","rtoe01","rtoe02","rtoe03","lthigh","lcalf","lfoot","ltoe01","ltoe02","ltoe03"]
    # the Daishi's cockpit shell has its own size: close its back, floor, roof and sides in the torso frame (chip x forward, y left, z up)
    _i=t.index('    local function buildFill()'); _j=t.index('    -- returns a function that does a slice of the work each call')
    t=t[:_i]+"""    local function buildFill()
        local function M(x, y, z) return Vector(x * UPM, y * UPM * MY, z * UPM) end
        local x0, x1, y0, y1, z0, z1 = -2.35, -0.5, -0.62, 0.62, 1.7, 4.15
        local quads = {
            {M(x0, y0, z0), M(x1, y0, z0), M(x1, y1, z0), M(x0, y1, z0)},     -- floor
            {M(x0, y0, z1), M(x1, y0, z1), M(x1, y1, z1), M(x0, y1, z1)},     -- roof
            {M(x0, y0, z0), M(x0, y1, z0), M(x0, y1, z1), M(x0, y0, z1)},     -- back
            {M(x0, y0, z0), M(x1, y0, z0), M(x1, y0, z1), M(x0, y0, z1)},     -- side
            {M(x0, y1, z0), M(x1, y1, z0), M(x1, y1, z1), M(x0, y1, z1)},     -- side
        }
        local col = Color(0, 0, 0, 255)
        local verts = {}
        for _, q in ipairs(quads) do
            for _, t in ipairs({{1, 2, 3}, {1, 3, 4}, {1, 3, 2}, {1, 4, 3}}) do
                for _, k in ipairs(t) do verts[#verts + 1] = {pos = q[k], normal = Vector(0, 0, 1), u = 0, v = 0, color = col} end
            end
        end
        return mesh.createFromTable(verts)
    end

"""+t[_j:]
    setline('PartList','PartList = {'+', '.join('"%s"'%p for p in pl)+'}')
    T1=open('/tmp/template_rev115.lua').read(); T2=open('/tmp/template_rev123_pre_owens.lua').read()
    def blocks(T):
        a0=T.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b0=T.index('\n}\n',a0)
        return re.split(r'\n    \},?\n',T[a0:b0]+'\n')
    E1,E2=blocks(T1),blocks(T2)
    def mk(name,mount,zone,label,grp):
        for e in E1+E2:
            if ('name = "%s"'%name) in e: break
        else: raise SystemExit('no weapon '+name)
        e=re.sub(r'mount = "firepoint\d+",[^\n]*','mount = "%s",    -- %s'%(mount,label),e)
        e=re.sub(r'zone = "[a-z0-9]+",[^\n]*\n','zone = "%s",\n'%zone,e)
        e=re.sub(r'(name = "[^"]+", kind = "[a-z]+",)',r'\1 group = %d,'%grp,e,count=1)
        return e.rstrip(',')+'\n    },\n'
    def erl(mount,zone,label,grp):
        e=mk('Laser Large',mount,zone,label,grp)
        return e.replace('name = "Laser Large"','name = "ER Large Laser"').replace('range = 600','range = 800').replace('cool = 3.0','cool = 3.0')
    def uac(mount,zone,label,grp):
        e=mk('AC/10',mount,zone,label,grp)
        e=e.replace('name = "AC/10"','name = "Ultra AC/5"').replace('cool = 1.5','cool = 1.0').replace('burst = 10,','burst = 6,')
        return e
    def lrm20(mount,zone,label,grp):
        return mk('LRM 20',mount,zone,label,grp)
    def lrm10(mount,zone,label,grp):
        e=mk('LRM 20',mount,zone,label,grp)
        return e.replace('name = "LRM 20"','name = "LRM 10"').replace('salvo = 20','salvo = 10').replace('wep_lrm20','wep_lrm15').replace('cool = 4.0','cool = 3.0')
    W=''
    def pulse(nm,mount,zone,label,cool,rng,bt,bw,col,fcol,fs,hs,hc):
        return """    {
        name = "%s", kind = "pulse", group = 4,
        mount = "%s",    -- %s
        zone = "%s",
        cool = %s, range = %s, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = %s, heatCool = %s, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = %s, beamWidth = %s, beamColor = %s,
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = %s, flashSize = %s, flashTime = 0.1,
        impact = "spark", impactColor = %s, impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
"""%(nm,mount,label,zone,cool,rng,hs,hc,bt,bw,col,fcol,fs,col)
    def mgun(mount,zone,label):
        return """    {
        name = "Machine Gun", kind = "ac", group = 6,
        mount = "%s",    -- %s
        zone = "%s",
        cool = 0.15, range = 600, speed = 800, length = 3, hitRadius = 0.1,   -- fires constantly while held, no recharge bar (ammo comes later)
        noBar = true, burst = 3, burstGap = 0.05, scatter = 1.2, soundEvery = 2, flashEvery = 3,
        fire = "wep_mgun", hitSound = "ricochet1", equip = "vox_wep_mgun",
        flashColor = Color(255, 200, 90), flashSize = 40, flashTime = 0.05,
        impact = "flash", impactColor = Color(255, 200, 120), impactSize = 25, impactTime = 0.15, impactGap = 0.12, circleSize = 0
    },
"""%(mount,label,zone)
    PM=lambda mount,zone,label,grp: pulse('Pulse Laser Medium',mount,zone,label,0.05,500,0.15,12,'Color(80, 255, 110)','Color(120, 255, 150)',130,0.0225,0.25).replace('group = 4','group = %d'%grp)
    PL=lambda mount,zone,label,grp: pulse('Pulse Laser Large',mount,zone,label,0.05,800,0.15,16,'Color(70, 140, 255)','Color(120, 170, 255)',160,0.025,0.2).replace('group = 4','group = %d'%grp)
    W=(lrm20('firepoint05','rtorso','right torso',1)+lrm20('firepoint06','ltorso','left torso',1)
      +PL('firepoint04','larm','left hand, lower barrel',2)+PL('firepoint02','rarm','right hand, lower barrel',2)
      +PM('firepoint03','larm','left hand, upper barrel',3)+PM('firepoint01','rarm','right hand, upper barrel',3))
    a=t.index('\nWeapons = {\n')+len('\nWeapons = {\n'); b2=t.index('\n}\n',a)
    t=t[:a]+W.rstrip('\n')+t[b2:]
    t=t.replace("-- the weapons the Thor carries for now","-- the weapons the Vulture carries, the game's primary load-out: LRM 20s on key 1, large pulse lasers on key 2, medium pulse lasers on key 3",1)
    t=t.replace('local FPLOC = @@FPLOC@@','local FPLOC = {"rarm", "rarm", "larm", "larm", "rtorso", "ltorso", "torso", "torso", "head"}')
    t=t.replace('ArmFirepoints = {rarm = "firepoint01", larm = "firepoint02"}','ArmFirepoints = {rarm = "firepoint01", larm = "firepoint03"}')
else:
    t=t.replace('local FPLOC = @@FPLOC@@','local FPLOC = {"rarm", "larm", "larm", "ltorso", "torso", "torso", "rtorso", "ltorso", "head"}')
t=t.replace('@@DATA@@','\n'.join(out)).replace('@@TEXURL@@',URL).replace('@@CPURL@@',CPURL).replace('@@MESHURL@@',MESHURL).replace('@@MECHNAME@@',NAME).replace('@@REV@@',str(REV))
t=re.sub(r'(?m)^local ([A-Z][A-Za-z0-9_]+) = ', r'\1 = ', t)
head,body=t.split('-- @@SPLIT@@\n')
urls=re.findall(r'(?m)^(?:TextureURL|CockpitURL|MeshURL|SfxURL|ExtraURL|EngineURL|ServoURL) = .*\n',head)
for u in urls: head=head.replace(u,'')
head=re.sub(r'\n-- =+\n-- 15\. LINKS[^\n]*\n(?:-- [^\n]*\n)*-- =+\n','\n',head)
body=''.join(urls)+body

if MECH not in ('thor','bushwacker','owens','annihilator'):
    _names=['StrideMax','StrideFastMax','StrideMin','StepLift','CrouchDrop','CrouchMax','LeanMax','LeanRock','BobAmp','TurnLift','TurnStepAngle','StanceFrac','AnimSpeed','FootTilt','ToeCurl','SwayShift','SwayRoll','LegReach']
    _lines=[]
    for _n in _names:
        _m=re.search(r'(?m)^'+_n+r' = [^\n]*\n',body)
        if _m: _lines.append(_m.group(0)); body=body[:_m.start()]+body[_m.end():]
    _sec="-- ============================================================\n-- 4b. WALKING ANIMATION\n-- stride length, foot lift and body sway (meters and degrees)\n-- ============================================================\n"+''.join(_lines)+"\n"
    _k=head.index('-- ============================================================\n-- 5. SEAT AND COCKPIT')
    head=head[:_k]+_sec+head[_k:]
h2=hashlib.md5(body.encode()).hexdigest()[:8]
stem='%s_rev%d_%s'%(MECH,REV,h2)
if os.environ.get('NOPUSH'):
    blk=open('/tmp/mw3/patch_%s.lua'%MECH).read()
    loader=open('/tmp/mw3/thor/loader.lua').read().replace('@@CODEBASE@@',RAW+MECH+'/code/').replace('@@LISTURL@@',RAW+'blacklist.txt')
    chip=head+blk+loader
    open('/tmp/mw3/%s_rev%d_chip.lua'%(MECH,REV),'w').write(chip)
    print('nopush',len(chip))
    sys.exit(0)
if os.environ.get('INLINE'):
    open('/tmp/mw3/%s_rev%d_full.lua'%(MECH,REV),'w').write(head+body)
    print('inline',len(head+body))
    sys.exit(0)
cd=REPO+'/mw3/%s/code/'%MECH
os.makedirs(cd,exist_ok=True)
open(cd+stem+'.lua','w',newline='\n').write(body)
open(cd+'latest.txt','w',newline='\n').write(stem+'\n')
loader=open('/tmp/mw3/thor/loader.lua').read().replace('@@CODEBASE@@',RAW+MECH+'/code/').replace('@@LISTURL@@',RAW+'blacklist.txt')
chip=head+loader
open('/tmp/mw3/%s_rev%d_chip.lua'%(MECH,REV),'w').write(chip)
print(len(chip),len(body),stem,fn)
