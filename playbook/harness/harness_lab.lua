dofile("/tmp/tmw/split/mocks.lua")
SERVER=false; CLIENT=true
local H={}; HOOKS=H
hook={add=function(ev,id,f) H[ev..":"..id]=f end, remove=function(ev,id) H[ev..":"..id]=nil end}
local R={}
bass={loadURL=function(u,f,cb) cb(setmetatable({},{__index=function(t,k) return function(self,...) SNDCALLS=(SNDCALLS or 0)+1 return self end end}),0,'') end}
net={start=function() end,send=function() end,writeString=function() end,receive=function(n,f) R[n]=f end,
 writeFloat=function() end,writeUInt=function() end,writeBool=function() end,writeVector=function() end}
NETR=R
timer={frametime=function() return 0.015 end,curtime=function() return CT end,create=function() end,simple=function() end}
mesh={createFromTable=function(v) return {n=#v} end}
local mt={__index=function(t,k) return function(self,...) return self end end}
material={load=function() return setmetatable({},mt) end,create=function() return setmetatable({},{__index=function(t,k) return function(self,...) return self end end}) end}
input={enableCursor=function(on) CURSOR=on end,getCursorPos=function() return CX or 100,CY or 200 end}
render={createFont=function() return {} end,setFont=function() end,drawRect=function() RECTS=(RECTS or 0)+1 end,getResolution=function() return 1920,1080 end,setColor=function() end,drawLine=function() end,drawSimpleText=function() end}
function enableHud() end
VEH={getPos=function() return {getDistance=function() return 0 end} end}
function isValid() return true end
function player() return {getVehicle=function() return VEH end} end
PLACED={}
hologram={create=function() local e={} ; setmetatable(e,{__index=function(t,k) if k=="setPos" then return function(s,p) s.p=p end elseif k=="setAngles" then return function(s,a) s.a=a end else return function(s) return s end end end}) PLACED[#PLACED+1]=e return e end}
local f=assert(loadfile(arg and arg[1] or "/tmp/mw3/thor/thor_rev97.lua"))
f()
-- drive the client
for i=1,40 do for k,fn in pairs(H) do if k:find("thorbuild") then fn() end end end
local cnt=0 for _ in pairs(H) do cnt=cnt+1 end
print("hooks",cnt)
local nr=0
local vals={Vector(0,0,100),90,90,10,1}
local idx=0
net.readVector=function() return Vector(0,0,100) end
local seq={90,90,10,1};net.readFloat=function() idx=idx+1 return seq[(idx-1)%4+1] end
NETR.thorstate()
for i=1,200 do CT=CT+0.015 NETR.thorstate() HOOKS["think:thoranim"]() end
local minz,maxz=1e9,-1e9
for _,e in ipairs(PLACED) do if type(e.p)=='table' then if e.p.z<minz then minz=e.p.z end if e.p.z>maxz then maxz=e.p.z end end end
print("placed",#PLACED,"z range",minz,maxz)
HOOKS["drawhud:thorhud"]()
print("ok")
HOOKS["drawhud:thorhud"]()

-- cockpit view
HOOKS["inputpressed:thorview"](17); HOOKS["inputpressed:thorview"](17)
for i=1,5 do CT=CT+0.015 NETR.thorstate() HOOKS["think:thoranim"]() end
local cp=0 for _,e in ipairs(PLACED) do if type(e.p)=='table' then cp=cp+1 end end
print("placed in cockpit view",cp)
local r=HOOKS["calcview:thorcam"] and "has calcview" or "no calcview"
print(r)
HOOKS["drawhud:thorhud"]()
print("cockpit ok")

local cv=HOOKS["calcview:thorcam"]
for v=1,3 do local r=cv(Vector(),Angle(0,45,0),90); print("view",v,r and r.origin and "ok" or "nil"); HOOKS["inputpressed:thorview"](17) end
local lines={} render.drawLine=function(...) lines[#lines+1]={...} end
HOOKS["drawhud:thorhud"]() print("hud lines",#lines)

-- lab
HOOKS["think:thorrange"](); HOOKS["think:thorrange"](); print("range ok")
local cv2=HOOKS["calcview:thorcam"]; cv2(Vector(),Angle(0,45,0),90)
HOOKS["inputpressed:thorlab"](19); print("cursor on",CURSOR)
local r=cv2(Vector(),Angle(0,45,0),90); print("lab cam", r and r.origin and "ok" or "nil")
HOOKS["drawhud:thorhud"](); print("rects",RECTS)
local n=0
for y=20,1060,12 do for x=20,1900,20 do CX,CY=x,y; HOOKS["inputpressed:thorlab"](107); n=n+1 end
  if y%60==0 then HOOKS["drawhud:thorhud"]() end end
for t=1,4 do CX,CY=1500,110; HOOKS["inputpressed:thorlab"](107); HOOKS["drawhud:thorhud"]() end
HOOKS["mousewheeled:thorlab"](-1); HOOKS["mousewheeled:thorlab"](1); HOOKS["drawhud:thorhud"]()
print("clicks",n,"open",Lab and Lab.open)
HOOKS["inputpressed:thorlab"](108); CX=500; cv2(Vector(),Angle(),90); CX=600; local r2=cv2(Vector(),Angle(),90); print("orbit", r2.origin.x, r2.origin.y); HOOKS["inputreleased:thorlab"](108)
NETR.thorlabview=NETR.thorlabview
HOOKS["inputpressed:thorlab"](19); print("cursor off",CURSOR)
net.readBool=function() return true end; net.readFloat=function() return 40 end
NETR.thorlabview(); HOOKS["think:thormarker"](); HOOKS["drawhud:thorhud"](); print("marker ok")
for i=1,8 do CT=CT+0.4 HOOKS["think:thorsndload"]() end
for i=1,400 do CT=CT+0.015 NETR.thorstate() HOOKS["think:thoranim"]() HOOKS["think:thorsound"]() end
HOOKS["calcview:thorcam"](Vector(),Angle(),90)
HOOKS["inputpressed:thortest"](25); print("test cursor",CURSOR)
HOOKS["drawhud:thorhud"]()
for y=100,800,10 do for x=700,1300,40 do CX,CY=x,y; HOOKS["inputpressed:thortest"](107) end HOOKS["mousewheeled:thortest"](-1) HOOKS["drawhud:thorhud"]() end
HOOKS["inputpressed:thortest"](25); print("test cursor off",CURSOR)
print("lab ok","snd calls",SNDCALLS)
do
  local ent = {isPlayer=function() return false end,getClass=function() return "prop" end,obbMins=function() return Vector(-20,-20,0) end,obbMaxs=function() return Vector(20,20,80) end,getPos=function() return Vector(500,0,0) end,getAngles=function() return Angle() end,obbCenterW=function() return Vector(500,0,40) end}
  isValid = function(e) return e ~= nil end
  getmetatable(Vector()).__index.getDistance=function(a,b) return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2) end; getmetatable(Vector()).__index.toScreen=function(v) return {x=960+v.y,y=540-v.z+20,visible=v.x>0} end
  TG.o, TG.a = Vector(), Angle()
  TG.mark = {ent = ent, pos = Vector(500,0,40)}
  local ok, err = pcall(TG.draw, 1920, 1080); print("tg draw", ok, err)
  TG.mark = {pos = Vector(500,0,40)}
  ok, err = pcall(TG.draw, 1920, 1080); print("tg point", ok, err)
  ok, err = pcall(TG.doMark); print("tg mark", ok, err)
end
do
  material=material or {load=function() return {} end}
  render.draw3DBeam=function() DRAWS=(DRAWS or 0)+1 end; render.draw3DSphere=function() DRAWS=(DRAWS or 0)+1 end; render.setMaterial=function() end; render.drawRect=function() end
  VectorRand=function() return Vector(1,0,0) end
  trace=trace or {}; trace.line=function(a,b) return {Hit=true,HitPos=b,HitNormal=Vector(0,0,1)} end
  entity=function() return nil end
  local vals={}
  for wi=1,4 do
    W.ready[wi]=0; W.sel=wi
    local okf,err=pcall(W.fire); print("fire",wi,okf,err)
    local seq={wi,Vector(0,0,300),Vector(20000,0,300),0,true,123}
    local idx=0
    net.readUInt=function() idx=idx+1 local v=({wi,0,123})[1] return idx==1 and wi or (idx==2 and 0 or 123) end
    net.readVector=function() idx=idx+1 return idx==2 and Vector(0,0,300) or Vector(20000,0,300) end
    net.readBool=function() return true end
    local rd={wi,Vector(0,0,300),Vector(20000,0,300),0,true,123}; local ri=0
    net.readUInt=function() ri=ri+1 if ri==1 then return wi elseif ri==2 then return 0 else return 123 end end
    net.readVector=function() ri=ri+1 return ri==2 and Vector(0,0,300) or Vector(20000,0,300) end
    ri=0
    local ok2,e2=pcall(NETR.thorshot); print("shot",wi,ok2,e2)
  end
  for i=1,200 do CT=CT+0.02; local ok3,e3=pcall(HOOKS["postdrawtranslucentrenderables:thorweapons"],false,false); if not ok3 then print("draw err",e3) break end end
  print("draws",DRAWS,"shots left",#W.shots,"fx",#W.fx)
  print("hud",pcall(HOOKS["drawhud:thorhud"]))
end
do W.shots={} ; local ri=0
 net.readUInt=function() ri=ri+1 if ri==1 then return 3 elseif ri==2 then return 0 else return 5 end end
 net.readVector=function() ri=ri+1 return ri==2 and Vector(0,0,300) or Vector(20000,0,300) end
 NETR.thorshot(); print("ac burst shots", #W.shots)
 W.shots={}; ri=0
 net.readUInt=function() ri=ri+1 if ri==1 then return 4 elseif ri==2 then return 0 else return 5 end end
 NETR.thorshot(); print("lrm records", #W.shots, "delay20", LrmDelay(20))
end
do
  hologram.create=hologram.create
  for i=1,30 do local f=HOOKS["think:thormissiles"]; if f then f() end end
  print("pool", #W.free)
  W.shots={}; ri=0
  net.readUInt=function() ri=ri+1 if ri==1 then return 4 elseif ri==2 then return 0 else return 5 end end
  net.readVector=function() ri=ri+1 return ri==2 and Vector(0,0,300) or Vector(9000,0,300) end
  NETR.thorshot()
  local maxlive=0
  for i=1,1200 do CT=CT+0.02; local ok,e=pcall(HOOKS["postdrawtranslucentrenderables:thorweapons"],false,false); if not ok then print("err",e) break end local live=40-#W.free if live>maxlive then maxlive=live end end
  print("max missiles in air", maxlive, "free after", #W.free, "shots", #W.shots)
end
do
  local sh={def=Weapons[4],p0=Vector(0,0,300),p1=Vector(9000,0,300),tidx=0,seed=777}
  for _,i in ipairs({1,2,5,20}) do
    local s=""
    for _,u in ipairs({0,0.05,0.2,0.5,0.8,1}) do local p,D=W.lrmPos(sh,i,u); s=s..string.format(" u%.2f(%.0f,%.0f,%.0f)",u,p.x,p.y,p.z) end
    print("missile",i,s)
  end
end
