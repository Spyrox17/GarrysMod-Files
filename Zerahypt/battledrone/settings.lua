--@name ZerahyptLoader-Battledrone
--@author Zeke
--@shared
-- MevNav Battledrone from Zerahypt. Place the chip and it builds its own base and seat in front of you. No AI yet, you fly it.
-- Controls: press E on the seat in the middle of the drone. W/S forward and back, A/D strafe, mouse aims, left click plasma gun, right click missile.
-- Number keys 1 to 3 play the detection and warning sounds.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. HOVER AND DRIVING
--  3. GUN AND MISSILES
--  4. SOUND AND KEYS
--  5. CAMERA AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 80                        -- units per game meter. Changes the size of the drone, speeds and hover height together
ModelOffset = Vector(0, 0, 0)     -- moves the drone on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
DroneMass = 150
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
SeatVisible = true                -- the seat sits inside the drone where the driver would be
-- ============================================================
-- 2. HOVER AND DRIVING
-- ============================================================
HoverHeight = 2                   -- meters from the ground to the middle of the drone while driving
ParkHeight = 0.5                    -- height it settles to when nobody is in it, low enough to reach the seat
HoverStrength = 8                 -- how hard it springs back to that height
HoverDamp = 4                     -- how much it resists bouncing, bigger is stiffer
HoverReach = 10                   -- meters below it where the hover still finds ground. Higher than this it falls
HoverLift = 2                     -- the most extra lift it can give, in gravities
HoverBob = 0.5                    -- meters of gentle bobbing, 0 for none
MaxFall = 24                      -- meters per second it is allowed to fall at
HoverOverWater = true
GroundTilt = true                 -- when parked it follows slopes
MaxTilt = 25                      -- degrees
MaxSpeedKph = 65
ReverseFrac = 0.4                 -- top reverse speed as a share of top speed
StrafeSpeed = 20                  -- meters per second sideways
Accel = 10                        -- meters per second squared
Brake = 12
CoastDrag = 0.5                   -- how fast it slows with no keys held
SideGrip = 1.5                    -- how strongly it resists sliding sideways
AimDistance = 40000               -- units the aim trace reaches
MaxPitch = 35                     -- most the model tips up or down toward where you aim, degrees
PitchSpeed = 8                    -- how quickly it tips
BankDegrees = 16                   -- lean into sideways movement
PitchSign = 1                     -- flips the nose up and down direction if it pitches the wrong way
TurnGain = 3                      -- how hard it turns toward where you look
MaxTurnRate = 220                 -- degrees per second
TurnResponse = 10                  -- how quickly turning reacts
CrashSpeed = 25                   -- meters per second of sudden speed loss that counts as a crash

-- ============================================================
-- 3. GUN AND MISSILES
-- ============================================================
MuzzlePoint = Vector(0.75, 0, 0.067)  -- where the plasma gun fires from, meters from the middle of the body
ReloadTime = 0.2                  -- seconds between plasma shots (the game's gun)
ShellSpeed = 1200                 -- meters per second
ShellLife = 2                     -- seconds before a shot that hit nothing disappears
GunSpread = 0                     -- degrees
DirectDamage = 6                  -- to the thing the shot hits
BlastDamage = 0                   -- explosion around a plasma hit, 0 for none
BlastRadius = 1                   -- meters

MissileCount = 4                  -- missiles loaded, fired from the four racks in turn
MissileDelay = 0.5                -- seconds between missiles
MissileRegen = 5                 -- seconds for a used missile to come back
MissileStart = 10                  -- meters per second when it leaves the rack
MissileSpeed = 120                -- meters per second at full speed
MissileAccel = 60                 -- meters per second squared
MissileLife = 10                  -- seconds before a missile that hit nothing disappears
MissileDamage = 100
MissileBlast = 80
MissileRadius = 4                 -- meters

-- how it looks
TracerColor = Color(110, 255, 160)
TracerLength = 6                  -- meters
TracerWidth = 10                  -- units
FlashSize = 90                    -- units
ImpactSize = 200                  -- units
SmokeTime = 2.5                   -- seconds the smoke at a missile hit hangs around

-- ============================================================
-- 4. SOUND AND KEYS
-- ============================================================
EngineVolume = 0.7                -- the engine hum
EnginePitchMin = 0.8              -- pitch standing still
EnginePitchMax = 1.3              -- pitch at top speed
ShotVolume = 1.0
LaunchVolume = 1.0
HitVolume = 1.0
CrashSound = true                 -- the game's damaged sound plays on a hard crash
CrashVolume = 1.0
WarningVolume = 2.0               -- volume of the number key sounds
SoundRange = 3000                 -- units
AlarmKey1 = KEY.KEY1              -- Warning Spot, the target detected sound
AlarmKey2 = KEY.KEY2              -- Warning Engage, the attacking sound
AlarmKey3 = KEY.KEY3              -- Warning Dismiss, the not a threat sound
SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- turns the drone's following of the locked target off and on, the lock stays
CycleNPCs = false                 -- true makes the cycle key include NPCs
MarkAssist = 30                   -- units, a box this size round the middle-click line, so a small or fast prop is easier to catch. 0 for a thin line
LeadTarget = true                 -- the guns aim ahead of a locked prop that moves. The shot drop is always allowed for
ShowKeys = true                   -- the list of controls at the top left while driving

-- ============================================================
-- 5. CAMERA AND HUD
-- ============================================================
CamHeight = 60                    -- units above the drone that the middle of the screen looks past
CamDist = 250                     -- units behind that point when you sit down
CamMin = 120                      -- closest the wheel zooms in
CamMax = 500                      -- furthest the wheel zooms out
CamStep = 40                      -- units per wheel notch
ShowHud = true
ShowDebug = false                 -- prints the view and body angles once a second while driving, for finding the look-up wobble


-- Hover changes, applied to the downloaded code (the downloaded code keeps the old hover)
CodePatches = {
    {[==[    local function physics(dt)
        local t = timer.curtime()
        local pos, v = base:getPos(), base:getVelocity()
        local bf = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local bl = base:localToWorld(yawRot(Vector(0, 1, 0), FrontYaw)) - pos
        local bu = base:getUp()
        local up = Vector(0, 0, 1)
        local g = -physenv.getGravity().z

        local thr, str, vert = 0, 0, 0
        if driver then
            if driver:keyDown(IN_KEY.FORWARD) then thr = thr + 1 end
            if driver:keyDown(IN_KEY.BACK) then thr = thr - 1 end
            if driver:keyDown(IN_KEY.MOVELEFT) then str = str + 1 end
            if driver:keyDown(IN_KEY.MOVERIGHT) then str = str - 1 end
            if driver:keyDown(IN_KEY.JUMP) then vert = vert + 1 end
            if driver:keyDown(IN_KEY.DUCK) then vert = vert - 1 end
        end

        -- turning: the nose goes to where you look, leaning into sideways movement
        local nt
        if driver and aimDir then
            local a = aimDir:getAngle()
            nt = Angle(math.clamp(a.p, -MaxPitch, MaxPitch), a.y, 0):getForward()
        else
            nt = Vector(bf.x, bf.y, 0)
            if nt:getLength() < 0.05 then nt = Vector(1, 0, 0) end
            nt = nt:getNormalized()
        end
        local lt = up:cross(nt)
        if lt:getLength() < 0.01 then lt = bl end
        lt = lt:getNormalized()
        local bank = str * BankDegrees
        local ut = up + lt * math.tan(math.rad(bank))
        ut = (ut - nt * ut:dot(nt)):getNormalized()
        local rv = bf:cross(nt) + bu:cross(ut)
        local px, py, pz = base:getForward(), -base:getRight(), base:getUp()
        local av = Vector(rv:dot(px), rv:dot(py), rv:dot(pz)) * (180 / math.pi) * TurnGain
        local l = av:getLength()
        if l > MaxTurnRate then av = av * (MaxTurnRate / l) end
        base:addAngleVelocity((av - base:getAngleVelocity()) * math.min(1, dt * TurnResponse))

        -- flying: thrust along the nose, strafe sideways, climb and sink, gravity is cancelled out
        local top = MaxSpeedKph / 3.6 * Scale
        local accel
        if driver then
            local want = bf * (thr > 0 and thr * top or thr * top * ReverseFrac) + bl * (str * StrafeSpeed * Scale) + up * (vert * ClimbSpeed * Scale)
            if thr ~= 0 or str ~= 0 or vert ~= 0 then
                local dv = want - v
                local len = dv:getLength()
                accel = len > 0.001 and dv * (math.min(len / dt, Accel * Scale) / len) or Vector()
            else
                accel = v * -CoastDrag
            end
            accel = accel + Vector(0, 0, g)
        else
            -- parked: it settles low enough to reach the seat
            local gz = ground(pos, HoverReach * Scale)
            local lift = g
            if gz then
                local wanted = ParkHeight * Scale
                lift = math.clamp(g + HoverStrength * (wanted - (pos.z - gz)) - HoverDamp * v.z, 0, g * 3)
            end
            accel = Vector(-v.x * 3, -v.y * 3, lift)
        end
        speedFrac = math.min(1, v:getLength() / top)
        base:applyForceCenter(accel * (base:getMass() * dt))

        -- a hard stop is a crash
        if (v - lastV):getLength() / Scale > CrashSpeed and t - lastCrash > 2 then
            lastCrash = t
            net.start("bd_crash")
            net.writeVector(pos)
            net.send()
        end
        lastV = v
    end

]==],
     [==[    local function physics(dt)
        local t = timer.curtime()
        local pos, v = base:getPos(), base:getVelocity()
        local bf = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local bl = base:localToWorld(yawRot(Vector(0, 1, 0), FrontYaw)) - pos
        local bu = base:getUp()
        local up = Vector(0, 0, 1)
        local g = -physenv.getGravity().z

        local thr, str = 0, 0
        if driver then
            if driver:keyDown(IN_KEY.FORWARD) then thr = thr + 1 end
            if driver:keyDown(IN_KEY.BACK) then thr = thr - 1 end
            if driver:keyDown(IN_KEY.MOVELEFT) then str = str + 1 end
            if driver:keyDown(IN_KEY.MOVERIGHT) then str = str - 1 end
        end

        local fwd = Vector(bf.x, bf.y, 0)
        if fwd:getLength() < 0.05 then fwd = Vector(1, 0, 0) end
        fwd = fwd:getNormalized()
        local left = up:cross(fwd)

        -- hover: a spring to the wanted height above the ground under the nose and tail
        local mid = pos + up * (ModelOffset.z * Scale)
        local reach = HoverReach * Scale
        local gF, gA = ground(mid + fwd * (1.5 * Scale), reach), ground(mid - fwd * (1.5 * Scale), reach)
        local gz = gF
        if gA and (not gz or gA > gz) then gz = gA end
        local lift = 0
        if gz then
            local height = driver and HoverHeight or ParkHeight
            local wanted = (height + math.sin(t * 1.7) * HoverBob) * Scale
            lift = math.clamp(g + HoverStrength * (wanted - (mid.z - gz)) - HoverDamp * v.z, 0, g * (1 + HoverLift))
        end
        local maxFall = MaxFall * Scale
        if v.z < -maxFall then lift = math.max(lift, g + (-maxFall - v.z) * 4) end

        -- turning: the nose goes to where you look, leaning into sideways movement and following slopes
        local nt
        if driver and aimDir then
            local a = aimDir:getAngle()
            nt = Angle(math.clamp(a.p, -MaxPitch, MaxPitch), a.y, 0):getForward()
        else
            nt = fwd
        end
        local slope = 0
        if GroundTilt and gF and gA and not driver then
            slope = math.clamp(math.deg(math.atan((gF - gA) / (3 * Scale))), -MaxTilt, MaxTilt)
        end
        local lt = up:cross(nt)
        if lt:getLength() < 0.01 then lt = bl end
        lt = lt:getNormalized()
        local ut = up + lt * math.tan(math.rad(str * BankDegrees))
        ut = (ut - nt * ut:dot(nt)):getNormalized()
        local rv = bf:cross(nt) + bu:cross(ut)
        local px, py, pz = base:getForward(), -base:getRight(), base:getUp()
        local av = Vector(rv:dot(px), rv:dot(py), rv:dot(pz)) * (180 / math.pi) * TurnGain
        local l = av:getLength()
        if l > MaxTurnRate then av = av * (MaxTurnRate / l) end
        base:addAngleVelocity((av - base:getAngleVelocity()) * math.min(1, dt * TurnResponse))

        -- driving along the ground plane
        local vf, vs = v:dot(fwd), v:dot(left)
        local top = MaxSpeedKph / 3.6 * Scale
        local af
        if thr ~= 0 then
            local want = thr > 0 and top or -top * ReverseFrac
            local rate = ((want * vf < 0 or math.abs(vf) > math.abs(want)) and Brake or Accel) * Scale
            af = math.clamp((want - vf) / dt, -rate, rate)
        else
            af = -vf * (driver and CoastDrag or 3)
        end
        local as
        if str ~= 0 then
            local want = str * StrafeSpeed * Scale
            as = math.clamp((want - vs) / dt, -Accel * Scale, Accel * Scale)
        else
            as = -vs * SideGrip
        end
        if not gz then af, as = af * 0.3, as * 0.3 end
        speedFrac = math.min(1, math.abs(vf) / top)
        base:applyForceCenter((fwd * af + left * as + up * lift) * (base:getMass() * dt))

        -- a hard stop is a crash
        if (v - lastV):getLength() / Scale > CrashSpeed and t - lastCrash > 2 then
            lastCrash = t
            net.start("bd_crash")
            net.writeVector(pos)
            net.send()
        end
        lastV = v
    end

]==]},
    {[==[{"W / S", "forward / back"}, {"A / D", "strafe"}, {"Space / Ctrl", "up / down"},]==],
     [==[{"W / S", "forward / back"}, {"A / D", "strafe"},]==]},
    {[==[    timer.create("bd_loadsounds", 1, 0, function()
        if not hasPermission("bass.loadURL", HumURL) then return end
        timer.remove("bd_loadsounds")
        loadSound("hum", HumURL, "3d mono noblock noplay", function(s) s:setLooping(true) end)
        loadSound("spot", SpotURL, "3d mono noblock noplay")
        loadSound("engage", EngageURL, "3d mono noblock noplay")
        loadSound("dismiss", DismissURL, "3d mono noblock noplay")
        loadSound("damaged", DamagedURL, "3d mono noblock noplay")
    end)

]==],
     [==[    loadSound("hum", HumURL, "3d mono noblock noplay", function(s) s:setLooping(true) end)
    loadSound("spot", SpotURL, "3d mono noblock noplay")
    loadSound("engage", EngageURL, "3d mono noblock noplay")
    loadSound("dismiss", DismissURL, "3d mono noblock noplay")
    loadSound("damaged", DamagedURL, "3d mono noblock noplay")

]==]},
    {[==[        local s = snd[WARNKEY[net.readUInt(3)]]
        if s and isValid(base) then]==],
     [==[        local nm = WARNKEY[net.readUInt(3)]
        local s = snd[nm]
        if not s then print("Battledrone: the " .. nm .. " sound has not loaded (no bass.loadURL permission yet?)") end
        if s and isValid(base) then]==]},
    {[==[        pcall(bass.loadURL, url, flags, function(s)
            if not s then return end]==],
     [==[        bdLoad(url, flags, function(s)
            if not s then return end]==]},
    {[==[            pcall(bass.loadURL, url, "3d mono noblock noplay", function(s)]==],
     [==[            bdLoad(url, "3d mono noblock noplay", function(s)]==]},
    {[==[local V0 = Vector()
]==],
     [==[local V0 = Vector()

-- sounds load one at a time, a few at once are refused
local bdQ, bdBusy, bdSince, bdAsked = {}, false, 0, false
local function bdLoad(url, flags, cb)
    bdQ[#bdQ + 1] = {url, flags, cb}
end
if CLIENT then
    timer.create("bd_loadq", 0.3, 0, function()
        local now = timer.curtime()
        if bdBusy and now - bdSince > 8 then bdBusy = false end
        if bdBusy or #bdQ == 0 then return end
        if not hasPermission("bass.loadURL", bdQ[1][1]) then
            if not bdAsked then
                bdAsked = true
                pcall(setupPermissionRequest, {"bass.loadURL"}, "Battledrone plays its sounds from GitHub.", true)
                print("Battledrone: accept the bass.loadURL permission request so the sounds can play.")
            end
            return
        end
        local q = table.remove(bdQ, 1)
        bdBusy, bdSince = true, now
        local done = false
        local ok, e = pcall(bass.loadURL, q[1], q[2], function(s, err, name)
            if done then return end
            done, bdBusy = true, false
            if not s then print("Battledrone: a sound failed to load: " .. tostring(name or err)) end
            q[3](s, err, name)
        end)
        if not ok then
            done, bdBusy = true, false
            print("Battledrone: sound load error: " .. tostring(e))
            q[3](nil)
        end
    end)
end
]==]},
    {"spot_332d0d7d.wav", "spot_3c79d3aa.wav"},
    {"engage_f90a831f.wav", "engage_f387653f.wav"},
    {"dismiss_d2e056d6.wav", "dismiss_9187ef8c.wav"},
    {[==[        local t = timer.curtime()
        if t - aimSent >= 1 / SendRate then]==],
     [==[        local t = timer.curtime()
        if ShowDebug and t - dbgAt >= 1 then
            dbgAt = t
            local e, ba = player():getEyeAngles(), b:getAngles()
            print(string.format("Battledrone view %.0f %.0f | eye %.0f %.0f | base %.0f %.0f %.0f", ang.p, ang.y, e.p, e.y, ba.p, ba.y, ba.r))
        end
        if t - aimSent >= 1 / SendRate then]==]},
    {[==[    local camR, camU = Vector(0, 1, 0), Vector(0, 0, 1)]==],
     [==[    local camR, camU = Vector(0, 1, 0), Vector(0, 0, 1)
    local dbgAt = 0]==]},
    {"Vector(rv:dot(px), rv:dot(py), rv:dot(pz))", "Vector(rv:dot(px), PitchSign * rv:dot(py), rv:dot(pz))"},
    {[==[nt = Angle(math.clamp(a.p, -MaxPitch, MaxPitch), a.y, 0):getForward()]==], [==[nt = Angle(0, a.y, 0):getForward()]==]},
    {[==[        local nose = (base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos):getNormalized()
]==],
     [==[        BDTilt = aimDir and math.clamp(aimDir:getAngle().p, -MaxPitch, MaxPitch) or 0
        local nose0 = (base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos):getNormalized()
        local nose = nose0
        -- the drone stays level and turns to face your aim, and the guns fire at whatever your crosshair is on
        if aimDir then
            local from = pos + Vector(0, 0, CamHeight)
            local far = from + aimDir * AimDistance
            local tr = trace.line(from, far, function(e) return e ~= base and e ~= seat and e ~= driver end, MASK.SHOT)
            local target = tr.Hit and tr.HitPos or far
            local aimed = (target - base:localToWorld(modelPoint(MuzzlePoint))):getNormalized()
            if aimed:dot(nose0) > 0.3 then nose = aimed end
        end
]==]},
    {[==[local function modelPoint(p)
    return yawRot(ModelOffset + p, FrontYaw) * Scale
end]==],
     [==[local function modelPoint(p)
    if BDTilt and BDTilt ~= 0 then
        local s, k = math.sin(math.rad(BDTilt)), math.cos(math.rad(BDTilt))
        p = Vector(p.x * k + p.z * s, p.y, -p.x * s + p.z * k)
    end
    return yawRot(ModelOffset + p, FrontYaw) * Scale
end]==]},
    {[==[        if t - aimSent >= 1 / SendRate then]==],
     [==[        BDPitch = ang.p
        if t - aimSent >= 1 / SendRate then]==]},
    {[==[        applyMeshes()

        local hum = snd.hum]==],
     [==[        applyMeshes()

        -- the body tips up and down toward your aim. Only the model tips, the base underneath stays level
        local hh = holo.hull
        if isValid(hh) then
            local want = S.driver and math.clamp(BDPitch or 0, -MaxPitch, MaxPitch) or 0
            bdTip = (bdTip or 0) + (want - (bdTip or 0)) * math.min(1, timer.frametime() * PitchSpeed)
            hh:setLocalAngles(Angle(bdTip, FrontYaw, 0))
        end

        local hum = snd.hum]==]},
    {[==[pcall(enableHud, driver, false)]==],
     [==[pcall(enableHud, driver, false)
                pcall(function()
                    driver:setColor(Color(255, 255, 255, 255))
                    driver:setRenderMode(RENDERMODE.NORMAL)
                end)
                if isValid(seat) then seat:setMaterial(SeatVisible and "" or "models/effects/vol_light001") end]==]},
    {[==[pcall(enableHud, d, true)]==],
     [==[pcall(enableHud, d, true)
                pcall(function()
                    d:setColor(Color(255, 255, 255, 0))
                    d:setRenderMode(RENDERMODE.TRANSALPHA)
                end)
                seat:setMaterial("models/effects/vol_light001")]==]},
    {[==[return {origin = eye, angles = ang, drawviewer = true}]==],
     [==[return {origin = eye, angles = ang, drawviewer = false}]==]},
}
