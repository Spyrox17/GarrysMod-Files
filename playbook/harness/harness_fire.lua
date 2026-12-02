dofile("/tmp/tmw/split/mocks.lua")
SERVER=true; CLIENT=false
local H={}
hook={add=function(ev,id,f) H[id]=f end}
net={start=function() end,send=function() NS=(NS or 0)+1 end,receive=function(n,f) RX=RX or {} RX[n]=f end,writeUInt=function() end,writeBool=function() end,readUInt=function() return 1 end,readVector=function() return Vector(0,0,0) end,readBool=function() return true end,readFloat=function() return 0 end,writeFloat=function() end,writeVector=function() end}
timer={frametime=function() return 0.015 end,curtime=function() return CT end,create=function() end}
trace={line=function(a,b) return {Hit=true,HitPos=Vector(a.x,a.y,0),HitNormal=Vector(0,0,1)} end, hull=function(a,b) return {Hit=true,HitPos=Vector(a.x,a.y,0),HitNormal=Vector(0,0,1)} end}
RENDERMODE={TRANSALPHA=1}
loadfile("/tmp/mw3/thor/thor_rev97.lua")()
KEYS[IN_KEY.FORWARD]=true
for i=1,300 do CT=CT+0.015 H.thorTick() end
print("sent",NS)
getmetatable(Vector()).__index.getDistance=function(a,b) return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2) end; NS=0
local ok,e=pcall(RX.thorfire, nil, DRIVER) print("thorfire",ok,e,"sent",NS)
NS=0 CT=CT+5
ok,e=pcall(RX.thorfire, nil, DRIVER) print("thorfire2",ok,e,"sent",NS)
do
  local function ent(idx,pos,hp)
    local e={idx=idx,pos=pos,hp=hp,valid=true}
    e.entIndex=function() return idx end; e.getPos=function() return e.pos end
    e.acfPropHealth=function() return e.hp end
    e.unparent=function() e.free=true end; e.setSolid=function() end
    e.getPhysicsObject=function() return {enableMotion=function() end,wake=function() end,getMass=function() return 10 end,applyForceCenter=function() end} end
    return e
  end
  local kids={ent(1,Vector(0,0,32*7),100),ent(2,Vector(32*3,32*2,32*7),100),ent(3,Vector(0,0,32*2),100)}
  local mount={getChildren=function() return kids end,worldToLocal=function(s,v) return v end,getPos=function() return Vector() end}
  net.writeString=function() end; Armor.dbg=function(m) print("[armor]",m) end; Armor.mount=mount
  isValid=function(e) return e and e.valid~=false end
  CT=CT+10; Armor.tick()
  kids[2].hp=20; CT=CT+1; Armor.tick()
  print("free", kids[2].free)
  kids[1].hp=10; CT=CT+1; Armor.tick()
  print("vitals hit")
  kids[3].valid=false; CT=CT+1; Armor.tick()
end
