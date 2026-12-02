dofile("/tmp/tmw/split/mocks.lua")
SERVER=false; CLIENT=true
local H={}; HOOKS=H
hook={add=function(ev,id,f) H[ev..":"..id]=f end, remove=function(ev,id) H[ev..":"..id]=nil end}
local R={}
net={start=function() end,send=function() end,writeString=function() end,receive=function(n,f) R[n]=f end,
 writeFloat=function() end,writeVector=function() end}
NETR=R
timer={frametime=function() return 0.015 end,curtime=function() return CT end,create=function() end,simple=function() end}
mesh={createFromTable=function(v) return {n=#v} end}
local mt={__index=function(t,k) return function(self,...) return self end end}
material={load=function() return setmetatable({},mt) end,create=function() return setmetatable({},{__index=function(t,k) return function(self,...) return self end end}) end}
render={getResolution=function() return 1920,1080 end,setColor=function() end,drawLine=function() end,drawSimpleText=function() end}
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
