import json,re,os
MECH=os.environ.get('MECH','thor')
if MECH=='thor':
    D=json.load(open('/tmp/mw3/dfn_thor.json'))[0][70];TECH='clan';MAXMASS=70;MECHNAME='Thor'
    FPLOC={1:'rarm',2:'larm',3:'larm',4:'ltorso',5:'torso',6:'torso',7:'rtorso',8:'ltorso',9:'head'}
else:
    _b=json.load(open('/tmp/mw3/dfn_%s.json'%MECH))[0];D=_b['configurations'];TECH='clan' if (_b.get('clan') or ['false'])[0]=='true' else 'sphere';MAXMASS=_b['max_mass'][0];MECHNAME={'bush':'Bushwacker','owens':'Owens','annihilator':'Annihilator','daishi':'Daishi','vulture':'Vulture'}[MECH]
    FPLOC={int(k[-2:]):v['part'][0] for k,v in _b['firepoints'].items()}
W=json.load(open('/tmp/mw3/weapons.json'))[0]['BALLISTICS']
NICE={'Laser_Large':'Large Laser','Laser_Medium':'Medium Laser','ERLaser_Large':'ER Large Laser','ERLaser_Medium':'ER Medium Laser','ERLaser_Small':'ER Small Laser',
'PPC':'PPC','ERPPC':'ER PPC','Flamer':'Flamer','PulseLaser_Large':'Large Pulse Laser','PulseLaser_Medium':'Medium Pulse Laser','GaussRifle':'Gauss Rifle',
'LB10XAC':'LB 10-X AC','LB20XAC':'LB 20-X AC','UltraAC2':'Ultra AC/2','UltraAC5':'Ultra AC/5','UltraAC10':'Ultra AC/10','UltraAC20':'Ultra AC/20',
'AC10':'AC/10','AC20':'AC/20','MGUN':'Machine Gun','LRM5':'LRM 5','LRM10':'LRM 10','LRM15':'LRM 15','LRM20':'LRM 20','SRM4':'SRM 4','SRM6':'SRM 6',
'StreakSRM4':'Streak SRM 4','StreakSRM6':'Streak SRM 6','TAG':'TAG','SRM2':'SRM 2','StreakSRM2':'Streak SRM 2','LB2XAC':'LB 2-X AC','LB5XAC':'LB 5-X AC','AC2':'AC/2','AC5':'AC/5','NARC':'NARC','Laser_Small':'Small Laser','PulseLaser_Small':'Small Pulse Laser'}
MODNAME={}   # the mod re-uses some slots for other weapons, show the mod's own name too
def kind(k):
    kl=k.lower()
    if 'laser' in kl or 'ppc' in kl or kl in('flamer','tag'):return 'energy'
    if 'lrm' in kl or 'srm' in kl or kl=='narc':return 'missile'
    return 'ballistic'
def g(v,key,i=0):
    x=v.get(key)
    return x[i] if isinstance(x,list) and len(x)>i else None
lib=[]
for k,v in W.items():
    m=v.get('MASS')
    if not m or TECH not in m:continue
    desc=g(v,'DESC')
    mod=desc if desc and not str(desc).startswith('MSG_') else None
    name=mod if mod else NICE.get(k,k)
    cl=m[TECH]
    lib.append(dict(key=k,name=name,mod=mod,kind=kind(k),dmg=g(v,'DAMAGE') or 0,rng=g(v,'RANGE') or 0,heat=g(v,'HEAT') or 0,mass=cl[0],crit=cl[1],apt=(m.get('ammo') or [0])[0]*(int(re.search(r'(\d+)$',k).group(1)) if kind(k)=='missile' and re.search(r'(\d+)$',k) else 1)))
order={'energy':0,'ballistic':1,'missile':2}
lib.sort(key=lambda r:(order[r['kind']],r['name']))
def vname(k):
    k=k.replace('MSG_CONFIG_PRIMARY','Primary').replace('MSG_CONFIG_ALTERNATE_','Alternate ')
    return re.sub(r'-(NC|OP-NC)$','',k)
EQ={'dsink':('Double Heat Sink',1,2),'sink':('Heat Sink',1,1),'fcs':('Fire Control',1,1),'ecm':('ECM',1,1),'bap':('Beagle Probe',1,1),'case':('CASE',0,0),'jjets':('Jump Jet',1,1),'ams':('Anti-Missile',0.5,1),'tc':('Targeting Computer',1,1),'masc':('MASC',1,1),'c3slave':('C3 Slave Unit',1,1),'tag':('TAG',1,1)}
vars_=[]
for k,v in D.items():
    wl=[];al=[]
    for w in v.get('weapons',[]):
        name,fp=w[0],int(w[1].replace('firepoint',''))
        wl.append((name,fp))
        if 'ammo' in w:
            a=w[w.index('ammo')+1]
            if a and isinstance(a[0],(int,float)) and a[0]>0:
                loc=FPLOC[fp]
                if 'part' in a and a[a.index('part')+1]: loc=a[a.index('part')+1][0]
                al.append((name,loc,int(a[0])))
    eq=[(e[0],e[1]) for e in v.get('equipment',[])]
    ar=v['armor']
    vars_.append(dict(name=vname(k),weapons=wl,ammo=al,equip=eq,armorTons=ar['mass'][0],engine=v['engine']['rating'][0],
        pts=dict(head=ar['head'][0],ct=ar['torso'][0],ctr=ar['torso'][1],side=ar['torsolr'][0],sider=ar['torsolr'][1],arm=ar['arms'][0],leg=ar['legs'][0])))
def q(s):return '"'+str(s).replace('\\','\\\\').replace('"','\\"')+'"'
def num(x):
    s=('%.4f'%x).rstrip('0').rstrip('.');return s or '0'
def vtons(v):
    t=0
    for k,fp in v['weapons']:t+=lib_by[k]['mass']
    for k,loc,r in v['ammo']:t+=r/lib_by[k]['apt']
    for e,loc in v['equip']:t+=EQ[e][1]
    return t+v['armorTons']
lib_by={r['key']:r for r in lib}
def emit():
    o=[]
    o.append("-- mech lab data from the game: weapon library (%s weights) and"%TECH+" the "+MECHNAME+"'s stock loadouts")
    o.append('LAB_WEAPONS = {   -- key, name, kind, damage, range, heat, tons, slots, rounds per ton, mod name')
    for r in lib:
        o.append('    {%s, %s, %s, %s, %s, %s, %s, %s, %s, %s},'%(q(r['key']),q(r['name']),q(r['kind']),num(r['dmg']),num(r['rng']),num(r['heat']),num(r['mass']),r['crit'],r['apt'],q(r['mod']) if r['mod'] else 'false'))
    o.append('}')
    o.append('LAB_EQUIP = {   -- name, tons, slots')
    for k,(n,t,c) in EQ.items():o.append('    %s = {%s, %s, %s},'%(k,q(n),num(t),c))
    o.append('}')
    o.append('LAB_VARIANTS = {')
    for v in vars_:
        o.append('    {name = %s, engine = %d, armorTons = %s,'%(q(v['name']),v['engine'],num(v['armorTons'])))
        o.append('     armor = {head = %d, ct = %d, ctr = %d, side = %d, sider = %d, arm = %d, leg = %d},'%tuple(v['pts'][x] for x in('head','ct','ctr','side','sider','arm','leg')))
        o.append('     weapons = {%s},'%', '.join('{%s, %d}'%(q(a),b) for a,b in v['weapons']))
        o.append('     ammo = {%s},'%', '.join('{%s, %s, %d}'%(q(a),q(b),c) for a,b,c in v['ammo']))
        o.append('     equip = {%s}},'%', '.join('{%s, %s}'%(q(a),q(b)) for a,b in v['equip']))
    o.append('}')
    prim=vars_[0]
    chassis=MAXMASS-vtons(prim)
    o.append('LAB_INFO = {maxMass = %d, chassisTons = %s}   -- chassis weight is worked out so the Primary loadout comes to exactly the mech weight, the variants add their own armor, weapons, ammo and equipment on top'%(MAXMASS,num(chassis)))
    return '\n'.join(o)
if __name__=='__main__':
    print(emit()[:300]);print(len(lib),len(vars_))
    print({v['name']:round(vtons(v),1) for v in vars_})
