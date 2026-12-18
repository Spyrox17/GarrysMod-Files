-- Agrian Helirotor from Zerahypt, by Zeke. Run by ZerahyptLoader, the settings live in the loader.
-- settings the loader does not have yet get their default here
if Scale == nil then Scale = 20 end
if ModelOffset == nil then ModelOffset = Vector(0, 0, 2.9) end
if FrontYaw == nil then FrontYaw = 0 end
if ArmShift == nil then ArmShift = 1.6 end
if SpawnYaw == nil then SpawnYaw = 90 end
if SpawnInAir == nil then SpawnInAir = true end
if VehicleMass == nil then VehicleMass = 3000 end
if SendRate == nil then SendRate = 30 end
if SeatPoint == nil then SeatPoint = Vector(0, 0, 0.1) end
if SeatVisible == nil then SeatVisible = true end
if SeatAlpha == nil then SeatAlpha = 64 end
if HoverRPM == nil then HoverRPM = 35 end
if MaxRPMFrac == nil then MaxRPMFrac = 1.5 end
if LegMid == nil then LegMid = 5 end
if LegRoot == nil then LegRoot = 2.629 end
if LegMidLen == nil then LegMidLen = 2.312 end
if LegTip == nil then LegTip = 2.289 end
if LegMass == nil then LegMass = 300 end
if HubRadius == nil then HubRadius = 1.0 end
if HubDrop == nil then HubDrop = -1.0 end
if RotorPoint == nil then RotorPoint = Vector(0, 0, -1.536) end
if LegStance == nil then LegStance = 35.6 end
if LegMaxUpDeg == nil then LegMaxUpDeg = 5 end
if LegDrag == nil then LegDrag = 0.009 end
if LegMaxTrailDeg == nil then LegMaxTrailDeg = 70 end
if LegRootElev == nil then LegRootElev = -80 end
if LegTipElev == nil then LegTipElev = -5 end
if LegRootTrail == nil then LegRootTrail = 15 end
if LegTipTrail == nil then LegTipTrail = 100 end
if LegCurvePow == nil then LegCurvePow = 1.4 end
if LegSag == nil then LegSag = 1.8 end
if LegLiftFrac == nil then LegLiftFrac = 0.5 end
if LegWave == nil then LegWave = 6 end
if LegWaveSpeed == nil then LegWaveSpeed = 2.5 end
if LegDrawMid == nil then LegDrawMid = 5 end
if LegOverlap == nil then LegOverlap = 1.1 end
if LegSpring == nil then LegSpring = 8 end
if LegLock == nil then LegLock = 120 end
if LegLockRPM == nil then LegLockRPM = 0.35 end
if LegStiff == nil then LegStiff = 0.025 end
if LegDamp == nil then LegDamp = 3 end
if LegGroundDrag == nil then LegGroundDrag = 4 end
if LiftToDrag == nil then LiftToDrag = 6 end
if HubInertiaFrac == nil then HubInertiaFrac = 0.15 end
if EnginePower == nil then EnginePower = 3 end
if RotorBrake == nil then RotorBrake = 1.5 end
if RotorGovernor == nil then RotorGovernor = 6 end
if RotorFriction == nil then RotorFriction = 0.05 end
if StrikeDrag == nil then StrikeDrag = 0.2 end
if RotorFeedback == nil then RotorFeedback = 0.6 end
if BladeHit == nil then BladeHit = true end
if BladeDamage == nil then BladeDamage = 60 end
if BladeHitDelay == nil then BladeHitDelay = 0.4 end
if JamLoss == nil then JamLoss = 0.5 end
if FlyMinHeight == nil then FlyMinHeight = 15.5 end
if ClimbSpeed == nil then ClimbSpeed = 12 end
if ClimbKeyUp == nil then ClimbKeyUp = IN_KEY.SPEED end
if ClimbKeyDown == nil then ClimbKeyDown = IN_KEY.DUCK end
if LookClimb == nil then LookClimb = false end
if LookClimbAngle == nil then LookClimbAngle = 25 end
if LookDeadzone == nil then LookDeadzone = 6 end
if HoverStrength == nil then HoverStrength = 1.2 end
if HoverI == nil then HoverI = 0.8 end
if VertGain == nil then VertGain = 3 end
if VertAccelUp == nil then VertAccelUp = 0.5 end
if VertAccelDown == nil then VertAccelDown = 0.4 end
if LandSpeed == nil then LandSpeed = 4 end
if MaxFall == nil then MaxFall = 30 end
if MaxSpeedKph == nil then MaxSpeedKph = 100 end
if ReverseFrac == nil then ReverseFrac = 0.5 end
if StrafeSpeed == nil then StrafeSpeed = 18 end
if Accel == nil then Accel = 7 end
if Brake == nil then Brake = 9 end
if AirDrag == nil then AirDrag = 0.2 end
if MaxTiltDeg == nil then MaxTiltDeg = 28 end
if TiltResponse == nil then TiltResponse = 5 end
if PitchSign == nil then PitchSign = 1 end
if TurnGain == nil then TurnGain = 2.5 end
if MaxTurnRate == nil then MaxTurnRate = 90 end
if TurnResponse == nil then TurnResponse = 6 end
if AimDistance == nil then AimDistance = 40000 end
if CrashSpeed == nil then CrashSpeed = 25 end
if HoverOverWater == nil then HoverOverWater = true end
if EyePoint == nil then EyePoint = Vector(0, 0, 2.6) end
if EyeBob == nil then EyeBob = 0.12 end
if EyeMuzzle == nil then EyeMuzzle = 1.2 end
if EyeTurnRate == nil then EyeTurnRate = 150 end
if EyeUp == nil then EyeUp = 80 end
if EyeDown == nil then EyeDown = 60 end
if EyeFireTol == nil then EyeFireTol = 5 end
if ReloadTime == nil then ReloadTime = 0.5 end
if ShellSpeed == nil then ShellSpeed = 900 end
if ShellLife == nil then ShellLife = 3 end
if GunSpread == nil then GunSpread = 0 end
if DirectDamage == nil then DirectDamage = 30 end
if BlastDamage == nil then BlastDamage = 0 end
if BlastRadius == nil then BlastRadius = 2 end
if TracerColor == nil then TracerColor = Color(255, 150, 50) end
if TracerLength == nil then TracerLength = 8 end
if TracerWidth == nil then TracerWidth = 14 end
if FlashSize == nil then FlashSize = 120 end
if ImpactSize == nil then ImpactSize = 300 end
if AIOwnerOnly == nil then AIOwnerOnly = true end
if HideCommands == nil then HideCommands = true end
if AIDefaultRoam == nil then AIDefaultRoam = 6000 end
if AICruiseHeight == nil then AICruiseHeight = 15.5 end
if AIPathfind == nil then AIPathfind = true end
if AIHullHalf == nil then AIHullHalf = 7 end
if AIGiveUpTime == nil then AIGiveUpTime = 8 end
if AICruiseKph == nil then AICruiseKph = 70 end
if AIChaseTime == nil then AIChaseTime = 30 end
if AIChaseDist == nil then AIChaseDist = 25 end
if AIInvestDist == nil then AIInvestDist = 25 end
if AIWatchDist == nil then AIWatchDist = 75 end
if AIAttackDist == nil then AIAttackDist = 66 end
if AIFireRange == nil then AIFireRange = 94 end
if AILowTime == nil then AILowTime = 60 end
if AILowHeight == nil then AILowHeight = 15.5 end
if AISounds == nil then AISounds = true end
if AISearchRadius == nil then AISearchRadius = 600 end
if AIAutoInvest == nil then AIAutoInvest = true end
if AIScanRange == nil then AIScanRange = 125 end
if AIIgnoreProps == nil then AIIgnoreProps = true end
if EngineVolume == nil then EngineVolume = 0.9 end
if EnginePitchMin == nil then EnginePitchMin = 0.5 end
if EnginePitchMax == nil then EnginePitchMax = 1.5 end
if ShotVolume == nil then ShotVolume = 1.0 end
if HitVolume == nil then HitVolume = 1.0 end
if SwingVolume == nil then SwingVolume = 1.0 end
if CrashSound == nil then CrashSound = true end
if CrashVolume == nil then CrashVolume = 1.0 end
if JamVolume == nil then JamVolume = 1.0 end
if WarningVolume == nil then WarningVolume = 2.0 end
if SoundRange == nil then SoundRange = 6000 end
if AlarmKey1 == nil then AlarmKey1 = KEY.KEY1 end
if AlarmKey2 == nil then AlarmKey2 = KEY.KEY2 end
if AlarmKey3 == nil then AlarmKey3 = KEY.KEY3 end
if AlarmKey4 == nil then AlarmKey4 = KEY.KEY4 end
if SelectKey == nil then SelectKey = MOUSE.MIDDLE end
if CycleKey == nil then CycleKey = KEY.C end
if LockKey == nil then LockKey = KEY.V end
if CycleNPCs == nil then CycleNPCs = false end
if AimAssist == nil then AimAssist = 3 end
if MarkAssist == nil then MarkAssist = 30 end
if LeadTarget == nil then LeadTarget = true end
if ShowKeys == nil then ShowKeys = true end
if CamHeight == nil then CamHeight = 6 end
if CamDist == nil then CamDist = 30 end
if CamMin == nil then CamMin = 10 end
if CamMax == nil then CamMax = 70 end
if CamStep == nil then CamStep = 3 end
if ShowHud == nil then ShowHud = true end
if Debug == nil then Debug = true end
if DebugType == nil then DebugType = "all" end
if AIDebugDraw == nil then AIDebugDraw = "screen" end
if AIDebugThroughWalls == nil then AIDebugThroughWalls = true end
local RAW = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/agrianhelirotor/"
local FILE = {mesh = "mesh_041c942b.txt", tex_body = "body_81c35f79.png", tex_eye = "eye_95c8d7d6.png", tex_arm = "arm_d40c3842.png", tex_rotor = "rotor_9f82cfd5.png", tex_leg1 = "leg1_7259b6ec.png", tex_leg2 = "leg2_b243a186.png", tex_leg3 = "leg3_b8453227.png", shot = "shot_a4e45d0b.wav", hit = "hit_2e7564a8.wav", hit2 = "hit2_c6a26eea.wav", engine = "engine_96ca7f9c.wav", swing = "swing_0d2c7cb2.wav", jammed = "jammed_ec47ace6.wav", damaged = "damaged_45b3f0cc.wav", threat = "threat_d0b3e01b.wav", inspect = "inspect_8dd38e4a.wav", patrol = "patrol_ec0a8877.wav", dismiss = "dismiss_047ce6f1.wav"}
local function URL(k) return RAW .. FILE[k] end
local MeshURL = URL("mesh")
local TEXSIZE = {body = 1024, eye = 512, arm = 512, rotor = 512, leg1 = 256, leg2 = 256, leg3 = 256}

local V0 = Vector()
local GRAV = 600

local function say(m) print("Helirotor: " .. m) end

-- sounds load one at a time, a few at once are refused
local hrQ, hrBusy, hrSince, hrAsked = {}, false, 0, false
local function hrLoad(url, flags, cb)
    hrQ[#hrQ + 1] = {url, flags, cb}
end
if CLIENT then
    timer.create("hr_loadq", 0.3, 0, function()
        local now = timer.curtime()
        if hrBusy and now - hrSince > 8 then hrBusy = false end
        if hrBusy or #hrQ == 0 then return end
        if not hasPermission("bass.loadURL", hrQ[1][1]) then
            if not hrAsked then
                hrAsked = true
                pcall(setupPermissionRequest, {"bass.loadURL"}, "Helirotor plays its sounds from GitHub.", true)
                print("Helirotor: accept the bass.loadURL permission request so the sounds can play.")
            end
            return
        end
        local q = table.remove(hrQ, 1)
        hrBusy, hrSince = true, now
        local done = false
        local ok, e = pcall(bass.loadURL, q[1], q[2], function(s, err, name)
            if done then return end
            done, hrBusy = true, false
            if not s then print("Helirotor: a sound failed to load: " .. tostring(name or err)) end
            q[3](s, err, name)
        end)
        if not ok then
            done, hrBusy = true, false
            print("Helirotor: sound load error: " .. tostring(e))
            q[3](nil)
        end
    end)
end

local function yawRot(v, yaw)
    local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    return Vector(v.x * c - v.y * s, v.x * s + v.y * c, v.z)
end

-- a point given in vehicle meters, as a position local to the baseplate
local function modelPoint(p)
    return yawRot(ModelOffset + p, FrontYaw) * Scale
end

-- the angle that points a part's forward along d with its up along ut, worked out with the engine's own angle maths so no roll sign can go wrong
local function angOf(d, ut)
    local l = math.sqrt(d.x * d.x + d.y * d.y + d.z * d.z)
    if l < 1e-6 then return Angle(0, 0, 0) end
    local dx, dy, dz = d.x / l, d.y / l, d.z / l
    local pitch = -math.deg(math.asin(math.max(-1, math.min(1, dz))))
    local yaw = math.deg(math.atan2(dy, dx))
    local sp, cp = math.sin(math.rad(pitch)), math.cos(math.rad(pitch))
    local sy, cy = math.sin(math.rad(yaw)), math.cos(math.rad(yaw))
    local roll = math.deg(math.atan2(ut.x * sy - ut.y * cy, ut.x * sp * cy + ut.y * sp * sy + ut.z * cp))
    return Angle(pitch, yaw, roll)
end

-- ===== rotor and legs model (plain numbers, the server and every client run the same code) =====
-- Each leg is a chain of segments hinged on the rotor. It is simulated flat in the rotating frame: r is the distance out from the rotor axis,
-- h is the height along the body's up. Centrifugal force flings the legs out, gravity and the stance spring pull them down, and the legs' own
-- air lift is what lifts the vehicle.
local HR = {}
local PI = math.pi
local VMAX = 6000

function HR.new()
    local R = {n = 0, len = {}, m = {}, leg = {}, th = 0, w = 0, strike = 0, thrust = 0, inertia = 1, torque = 0, reach = 0}
    R.len[1] = LegRoot * Scale
    for _ = 1, LegMid do R.len[#R.len + 1] = LegMidLen * Scale end
    R.len[#R.len + 1] = LegTip * Scale
    R.n = #R.len
    local tot = 0
    for _, l in ipairs(R.len) do tot = tot + l end
    for j = 1, R.n do R.m[j] = LegMass * R.len[j] / tot end   -- kg of one leg is spread along its length
    -- what is drawn: the root piece, then LegDrawMid pieces shared out along the middle, then the tip. The physics only needs the few joints above
    R.pieces = {{seg = 1, len = R.len[1]}}
    local mids = R.n - 2
    local drawn = 0
    for j = 2, R.n - 1 do
        local upTo = math.floor((j - 1) * LegDrawMid / math.max(mids, 1) + 0.5)
        local cnt = upTo - drawn
        drawn = upTo
        for _ = 1, cnt do R.pieces[#R.pieces + 1] = {seg = j, len = R.len[j] / cnt} end
    end
    R.pieces[#R.pieces + 1] = {seg = R.n, len = R.len[R.n]}
    for i, pc in ipairs(R.pieces) do pc.c = ((i - 1) / math.max(#R.pieces - 1, 1)) ^ LegCurvePow end
    R.r0, R.h0 = HubRadius * Scale, HubDrop * Scale
    for k = 1, 2 do
        local L = {r = {[0] = R.r0}, s = {[0] = 0}, h = {[0] = R.h0}, vr = {}, vs = {}, vh = {}}
        local a = math.rad(LegStance)
        for j = 1, R.n do
            L.r[j] = L.r[j - 1] + math.sin(a) * R.len[j]
            L.h[j] = L.h[j - 1] - math.cos(a) * R.len[j]
            L.s[j] = 0
            L.vr[j], L.vs[j], L.vh[j] = 0, 0, 0
        end
        R.leg[k] = L
    end
    -- calibrate the air lift so the rotor holds the whole vehicle up at hover speed with the legs flared flat
    local W = VehicleMass * (GRAV or 600)
    local iref = 0
    local r = R.r0
    for j = 1, R.n do
        r = r + R.len[j]
        iref = iref + R.m[j] * 2 * (r - R.len[j] / 2) ^ 2
    end
    R.wHover = HoverRPM * 2 * PI / 60
    R.wMax = R.wHover * MaxRPMFrac
    R.KL = W / (R.wHover ^ 2 * iref)
    R.KD = R.KL / LiftToDrag
    R.W = W
    R.Ihub = HubInertiaFrac * iref
    -- engine torque is sized from what the rotor needs to hold hover speed
    local td = 0
    r = R.r0
    for j = 1, R.n do
        r = r + R.len[j]
        local rm = r - R.len[j] / 2
        td = td + R.m[j] * 2 * R.KD * (R.wHover * rm) ^ 2 * rm
    end
    R.tqHover = td
    R.tqMax = td * EnginePower
    R.tqBrake = td * RotorBrake
    R.calIt, R.calStep = 0, 0
    return R
end

-- The legs droop at hover speed, so the lift that really holds the vehicle up is found by letting a spare set of legs settle at hover speed.
-- It is done a few steps at a time (call this every tick until it returns true) so it never costs more than a little each frame.
function HR.calibrate(R, maxSteps)
    if R.calDone then return true end
    local env = {gx = 0, gy = 0, gz = -(GRAV or 600), uz = 1, fz = 0, lz = 0}
    for _ = 1, maxSteps do
        if not R.calT then
            R.calT = HR.new2(R)
            R.calT.w = R.wHover
            R.calStep = 0
        end
        HR.step(R.calT, 1 / 60, env, nil, R.wHover)
        R.calStep = R.calStep + 1
        if R.calStep >= 200 then
            local T = R.calT
            if T.thrust > 1 then
                R.KL = R.KL * R.W / T.thrust
                R.KD = R.KL / LiftToDrag
            end
            R.calIt = R.calIt + 1
            R.calT = nil
            if R.calIt >= 6 then
                -- engine torque from the drag the settled legs really have
                local L, TD = T.leg[1], 0
                for j = 1, R.n do
                    local rm = (L.r[j] + L.r[j - 1]) / 2
                    TD = TD + R.m[j] * 2 * R.KD * (R.wHover * rm) ^ 2 * rm
                end
                R.tqHover = TD
                R.tqMax = TD * EnginePower
                R.tqBrake = TD * RotorBrake
                R.settled = {}
                for k = 1, 2 do
                    R.settled[k] = {r = {}, s = {}, h = {}}
                    for j = 0, R.n do R.settled[k].r[j], R.settled[k].s[j], R.settled[k].h[j] = T.leg[k].r[j], T.leg[k].s[j], T.leg[k].h[j] end
                end
                R.calDone = true
                return true
            end
        end
    end
    return false
end

-- puts the rotor straight at hover speed with the legs already hanging the way they settle there (used when the vehicle spawns in the air)
function HR.preset(R)
    if not R.settled then return end
    for k = 1, 2 do
        local L = R.leg[k]
        for j = 0, R.n do
            L.r[j], L.s[j], L.h[j] = R.settled[k].r[j], R.settled[k].s[j], R.settled[k].h[j]
            L.vr[j], L.vs[j], L.vh[j] = 0, 0, 0
        end
    end
    R.placed = true
    R.w = R.wHover
end

-- a copy of the rotor with fresh legs, used to settle the lift at hover speed
function HR.new2(src)
    local R = {n = src.n, len = src.len, m = src.m, leg = {}, th = 0, w = 0, strike = 0, thrust = 0, inertia = 1, torque = 0, reach = 0, calibrating = true,
        r0 = src.r0, h0 = src.h0, KL = src.KL, KD = src.KD, W = src.W, Ihub = src.Ihub, wHover = src.wHover, wMax = src.wMax, tqHover = 0, tqMax = 0, tqBrake = 0}
    local a = math.rad(LegStance)
    for k = 1, 2 do
        local L = {r = {[0] = R.r0}, s = {[0] = 0}, h = {[0] = R.h0}, vr = {}, vs = {}, vh = {}}
        for j = 1, R.n do
            L.r[j] = L.r[j - 1] + math.sin(a) * R.len[j]
            L.s[j] = 0
            L.h[j] = L.h[j - 1] - math.cos(a) * R.len[j]
            L.vr[j], L.vs[j], L.vh[j] = 0, 0, 0
        end
        R.leg[k] = L
    end
    return R
end

-- one step. env: gx, gy, gz = gravity plus the hub's own acceleration, along the body's forward, left and up. floor = lowest h the legs can reach (or nil)
-- target = the rotor speed the engine is trying for. drive = a speed to copy instead of running the engine (clients)
-- Every joint has three coordinates in the turning frame: r out from the axis, s sideways along the direction of rotation, h up. The air is still, so it
-- drags every joint backwards against the spin, and the legs trail behind like a streamer taped to a ceiling fan.
function HR.step(R, dt, env, target, drive)
    local w = R.w
    local floor = env.floor
    local sqrt = math.sqrt
    if not R.placed then
        -- the first time, the legs are laid in their stance, or along the ground where the stance would go through it
        R.placed = true
        local a = math.rad(LegStance)
        for k = 1, 2 do
            local L = R.leg[k]
            for j = 1, R.n do
                local dr, dh = math.sin(a) * R.len[j], -math.cos(a) * R.len[j]
                local nh = L.h[j - 1] + dh
                if floor and nh < floor then
                    nh = math.max(floor, L.h[j - 1])
                    dh = nh - L.h[j - 1]
                    dr = sqrt(math.max(R.len[j] ^ 2 - dh * dh, 0))
                end
                L.r[j], L.s[j], L.h[j] = L.r[j - 1] + dr, 0, L.h[j - 1] + dh
                L.vr[j], L.vs[j], L.vh[j] = 0, 0, 0
            end
        end
    end
    local lift, tqd, inertia, reach = 0, 0, R.Ihub, 0
    local KL, KD = R.KL, R.KD
    local n = R.n
    local drag = LegDrag
    R.strike = 0
    local sub = 2
    local h = dt / sub
    local upTan = math.tan(math.rad(LegMaxUpDeg))
    local trTan = math.tan(math.rad(LegMaxTrailDeg))
    local g0 = GRAV or 600
    -- the hub's own jolts are limited so one bump cannot whip the legs
    local gzE = math.max(-2.2 * g0, math.min(env.gz, -0.1 * g0))
    local gxE, gyE = math.max(-1.5 * g0, math.min(1.5 * g0, env.gx)), math.max(-1.5 * g0, math.min(1.5 * g0, env.gy))
    -- the heavy droop only builds as the rotor reaches hover speed, so the legs can still lift off the ground while spinning up
    local mix = math.max(0, math.min(1, (w / R.wHover - 0.6) / 0.4))
    local sagE, liftE = 1 + (LegSag - 1) * mix, 1 + (LegLiftFrac - 1) * mix
    for _ = 1, sub do
        for k = 1, 2 do
            local L = R.leg[k]
            local az = R.th + PI / 2 + (k - 1) * PI
            local ca, sa = math.cos(az), math.sin(az)
            local gr = gxE * ca + gyE * sa
            local gs = -gxE * sa + gyE * ca
            -- the ground as the leg sees it: a tilted body sees a sloping floor
            local uz = math.max(env.uz or 1, 0.3)
            local slope = ca * (env.fz or 0) + sa * (env.lz or 0)
            local rr, ss, hh, vr, vs, vh = L.r, L.s, L.h, L.vr, L.vs, L.vh
            local pr, ps, ph = {[0] = rr[0]}, {[0] = ss[0]}, {[0] = hh[0]}
            for j = 1, n do
                local r, s = rr[j], ss[j]
                -- the air is still, so in the turning frame it streams past at the speed of the spin
                local ar_, as_, ah_ = w * s - vr[j], -w * r - vs[j], -vh[j]
                local sp = sqrt(ar_ * ar_ + as_ * as_ + ah_ * ah_)
                local u = w * r
                local fr = w * w * r + 2 * w * vs[j] + gr + drag * sp * ar_
                local fs = w * w * s - 2 * w * vr[j] + gs + drag * sp * as_
                local fh = gzE * sagE + KL * liftE * u * u + drag * sp * ah_
                vr[j] = vr[j] + fr * h
                vs[j] = vs[j] + fs * h
                vh[j] = vh[j] + fh * h
                pr[j], ps[j], ph[j] = r + vr[j] * h, s + vs[j] * h, hh[j] + vh[j] * h
            end
            for _ = 1, 4 do
                -- the legs keep their length
                for j = 1, n do
                    local dr, ds, dh = pr[j] - pr[j - 1], ps[j] - ps[j - 1], ph[j] - ph[j - 1]
                    local d = sqrt(dr * dr + ds * ds + dh * dh)
                    if d > 1e-6 then
                        local e = (d - R.len[j]) / d
                        if j == 1 then
                            pr[j], ps[j], ph[j] = pr[j] - dr * e, ps[j] - ds * e, ph[j] - dh * e
                        else
                            local f = e * 0.5
                            pr[j], ps[j], ph[j] = pr[j] - dr * f, ps[j] - ds * f, ph[j] - dh * f
                            pr[j - 1], ps[j - 1], ph[j - 1] = pr[j - 1] + dr * f, ps[j - 1] + ds * f, ph[j - 1] + dh * f
                        end
                    end
                end
                -- each joint wants to stay straight
                for j = 2, n do
                    local dr, ds, dh = pr[j - 1] - pr[j - 2], ps[j - 1] - ps[j - 2], ph[j - 1] - ph[j - 2]
                    local d = sqrt(dr * dr + ds * ds + dh * dh)
                    if d > 1e-6 then
                        local q = R.len[j] / d
                        local s = LegStiff
                        pr[j] = pr[j] + (pr[j - 1] + dr * q - pr[j]) * s
                        ps[j] = ps[j] + (ps[j - 1] + ds * q - ps[j]) * s
                        ph[j] = ph[j] + (ph[j - 1] + dh * q - ph[j]) * s
                    end
                end
                -- the root hinge has a spring that holds the stance (it lets go as the rotor speeds up)
                local a = math.rad(LegStance)
                local tr, th = pr[0] + math.sin(a) * R.len[1], ph[0] - math.cos(a) * R.len[1]
                local sk = math.min(1, (LegSpring + LegLock * math.max(0, 1 - w / (LegLockRPM * R.wHover))) * h * h / 4)
                pr[1], ps[1], ph[1] = pr[1] + (tr - pr[1]) * sk, ps[1] * (1 - sk), ph[1] + (th - ph[1]) * sk
                -- a leg can lift a little above level but never fold up over the hub, and it never crosses inside the hub
                for j = 1, n do
                    if pr[j] < R.r0 * 0.5 then pr[j] = R.r0 * 0.5 end   -- a leg never swings back across the axis
                    local rad = sqrt(pr[j] * pr[j] + ps[j] * ps[j])
                    if rad < R.r0 then
                        if rad < 1e-6 then pr[j], ps[j] = R.r0, 0 else pr[j], ps[j] = pr[j] * R.r0 / rad, ps[j] * R.r0 / rad end
                        rad = R.r0
                    end
                    -- a leg can only trail so far behind the spin, so it never wraps round the hub
                    local sl = trTan * math.max(pr[j], R.r0)
                    if ps[j] > sl then ps[j] = sl elseif ps[j] < -sl then ps[j] = -sl end
                    local hmax = ph[0] + upTan * (rad - R.r0)
                    if ph[j] > hmax then ph[j] = hmax end
                end
                if floor then
                    for j = 1, n do
                        local fl = (floor - pr[j] * slope) / uz
                        if ph[j] < fl then
                            if w > 1 and j > 1 then R.strike = math.max(R.strike, w * math.abs(pr[j])) end
                            ph[j] = fl
                        end
                    end
                end
            end
            local damp = math.exp(-LegDamp * h)
            for j = 1, n do
                vr[j] = math.max(-VMAX, math.min(VMAX, (pr[j] - rr[j]) / h * damp))
                vs[j] = math.max(-VMAX, math.min(VMAX, (ps[j] - ss[j]) / h * damp))
                vh[j] = math.max(-VMAX, math.min(VMAX, (ph[j] - hh[j]) / h * damp))
                if floor and ph[j] <= (floor - pr[j] * slope) / uz + 0.01 then
                    local gdrag = 1 - LegGroundDrag * h
                    vr[j], vs[j] = vr[j] * gdrag, vs[j] * gdrag
                end
                rr[j], ss[j], hh[j] = pr[j], ps[j], ph[j]
            end
        end
    end
    for k = 1, 2 do
        local L = R.leg[k]
        for j = 1, n do
            local f = 0.5 * R.len[j] / R.len[j]
            local r = L.r[j] - f * (L.r[j] - L.r[j - 1])
            local s = L.s[j] - f * (L.s[j] - L.s[j - 1])
            local u = w * r
            lift = lift + R.m[j] * KL * u * u
            tqd = tqd + R.m[j] * KD * u * u * math.abs(r)
            inertia = inertia + R.m[j] * (r * r + s * s)
            local rad = sqrt(r * r + s * s)
            if rad > reach then reach = rad end
        end
    end
    R.thrust, R.inertia, R.reach = lift, inertia, reach
    if drive then
        R.w = drive
    else
        local fric = RotorFriction * inertia * w
        local grip = R.strike > 0 and StrikeDrag * inertia * w or 0
        -- the engine makes up for the drag it knows about, and the governor works on the rest
        local tqe = math.max(-R.tqBrake, math.min(R.tqMax, tqd + fric + RotorGovernor * R.tqHover * (target - w) / R.wHover))
        if target <= 0 then tqe = -R.tqBrake end
        R.torque = tqe - tqd
        w = w + (tqe - tqd - fric - grip) / inertia * dt
        if w < 0 then w = 0 end
        if w > R.wMax * 1.15 then w = R.wMax * 1.15 end
        R.w = w
    end
    R.th = (R.th + R.w * dt) % (2 * PI)
    return lift
end

-- where leg k's joints are, in meters-free units in the body's frame (x forward, y left, z up): index 0 is the root
-- What the legs are drawn as. It is animated straight from the rotor speed, not simulated: each leg hangs almost straight down from the hub, curves out
-- until its tip trails nearly level behind the spin (the way the game's do), and a slow wave runs down it so it keeps moving like a streamer.
-- It is only a look (the lengths stay the same), so the lift and the physics never depend on it. t is the time in seconds.
function HR.visual(R, k, t)
    local function smooth(x) x = math.max(0, math.min(1, x)) return x * x * (3 - 2 * x) end
    local mix = smooth(R.w / (0.3 * R.wHover))
    local tf = smooth(R.w / (0.9 * R.wHover))
    local stanceEl = -math.rad(90 - LegStance)
    local lo, hi = math.rad(-89), math.rad(20)
    local wave = math.rad(LegWave) * mix
    local vr, vs, vh = {[0] = R.r0}, {[0] = 0}, {[0] = R.h0}
    for i, pc in ipairs(R.pieces) do
        local c = pc.c
        local shapeEl = math.rad(LegRootElev + (LegTipElev - LegRootElev) * c)
        local shapeTr = -math.rad(LegRootTrail + (LegTipTrail - LegRootTrail) * c)
        local a = (t or 0) * LegWaveSpeed - i * 0.8 + (k - 1) * PI
        local el = math.max(lo, math.min(hi, stanceEl * (1 - mix) + shapeEl * mix + wave * c * 0.5 * math.sin(a)))
        local ph = shapeTr * tf + wave * c * math.sin(a + 1.3)
        local ce = math.cos(el)
        vr[i], vs[i], vh[i] = vr[i - 1] + ce * math.cos(ph) * pc.len, vs[i - 1] + ce * math.sin(ph) * pc.len, vh[i - 1] + math.sin(el) * pc.len
    end
    return vr, vs, vh
end

function HR.joint(R, k, j)
    local L = R.leg[k]
    local az = R.th + PI / 2 + (k - 1) * PI
    return math.cos(az) * L.r[j] - math.sin(az) * L.s[j], math.sin(az) * L.r[j] + math.cos(az) * L.s[j], L.h[j], az
end

-- weapon effects, camera, controls and sounds
if CLIENT then
    local shells, fx, mats, voices = {}, {}, {}, {shot = {}, hit = {}, hit2 = {}, swing = {}}
    HRSounds = HRSounds or {}
    local allSounds = HRSounds
    local camBase, camDist, camWant = 0, CamDist * Scale, CamDist * Scale   -- camBase is only set while you are driving
    local camR, camU = Vector(0, 1, 0), Vector(0, 0, 1)
    local dbgAt = 0
    local called, calledAt = "", -100

    local tgt
    local camO, camA   -- where the camera is and which way it looks, set every frame while driving

    -- middle click: what the crosshair is on, found on the client from the real camera, with a small box around the line so a small or moving prop is easier to catch
    local function markUnderCrosshair()
        if not camO then return end
        local b = entity(camBase)
        local me = player()
        local function hittable(e)
            if e == b or e == me then return false end
            if e:getClass() == "prop_vehicle_prisoner_pod" then return false end
            return true
        end
        local dir = camA:getForward()
        local to = camO + dir * AimDistance
        local ok, tr = pcall(trace.line, camO, to, hittable)
        local ent = ok and tr and tr.Hit and not tr.HitWorld and isValid(tr.Entity) and tr.Entity or nil
        local pt = ok and tr and tr.Hit and not tr.HitSky and tr.HitPos or nil
        if AimAssist > 0 and not (ent and (ent:isPlayer() or ent:isNPC())) then
            local list = {}
            pcall(function()
                for _, e in ipairs(find.allPlayers()) do list[#list + 1] = e end
                if CycleNPCs then
                    for _, e in ipairs(find.byClass("npc_*")) do list[#list + 1] = e end
                end
            end)
            local best, bestAng = nil, 1e9
            local lim = math.rad(AimAssist)
            for _, e in ipairs(list) do
                if isValid(e) and hittable(e) and e:getHealth() > 0 then
                    local v = e:obbCenterW() - camO
                    local d = v:dot(dir)
                    if d > 1 and d < AimDistance * 1.5 then
                        local ang = math.atan((v - dir * d):getLength() / d)
                        if ang < math.max(lim, math.atan(MarkAssist / d)) and ang < bestAng then best, bestAng = e, ang end
                    end
                end
            end
            if best then ent = best end
        end
        if not ent and MarkAssist > 0 then
            local h = MarkAssist
            local ok2, tr2 = pcall(trace.hull, camO, to, Vector(-h, -h, -h), Vector(h, h, h), hittable)
            if ok2 and tr2 and tr2.Hit and not tr2.HitWorld and isValid(tr2.Entity) then ent = tr2.Entity end
        end
        net.start("hr_mark")
        net.writeUInt(ent and ent:entIndex() or 0, 16)
        net.writeVector(ent and Vector() or pt or Vector())
        net.send()
    end

    -- a few copies of each sound so a new shot does not cut off the last one
    local function loadVoices(key, url, count)
        local list = voices[key]
        local function one(n)
            if n > count then return end
            hrLoad(url, "3d mono noblock noplay", function(s)
                if s then
                    list[#list + 1] = s
                    allSounds[#allSounds + 1] = s
                    pcall(s.pause, s)
                    pcall(s.setFade, s, 600, SoundRange)
                end
                one(n + 1)
            end)
        end
        one(1)
    end

    local function play(key, pos, vol)
        local list = voices[key]
        if #list == 0 then return end
        list.at = (list.at or 0) % #list + 1
        local s = list[list.at]
        pcall(function()
            s:setPos(pos)
            s:setVolume(vol)
            s:setTime(0)
            s:play()
        end)
    end

    -- sounds wait for the permission the downloaded code asks for
    timer.create("hr_sounds", 1, 0, function()
        if not hasPermission("bass.loadURL", URL("shot")) then return end
        timer.remove("hr_sounds")
        loadVoices("shot", URL("shot"), 3)
        loadVoices("hit", URL("hit"), 2)
        loadVoices("hit2", URL("hit2"), 2)
        loadVoices("swing", URL("swing"), 2)
    end)

    -- the voice lines on the number keys
    local WARN = {
        {key = "AlarmKey1", label = "THREAT", name = "1  threat"},
        {key = "AlarmKey2", label = "INSPECTING", name = "2  inspecting"},
        {key = "AlarmKey3", label = "PATROLLING", name = "3  patrolling"},
        {key = "AlarmKey4", label = "DISMISS", name = "4  dismiss"},
    }
    local warnKeys = {AlarmKey1, AlarmKey2, AlarmKey3, AlarmKey4}

    hook.add("inputpressed", "hr_keys", function(button)
        if camBase == 0 then return end
        if button == SelectKey then markUnderCrosshair() return end
        if button == CycleKey or button == LockKey then
            net.start("hr_tkey")
            net.writeUInt(button == CycleKey and 2 or 3, 2)
            net.send()
        end
        for i, k in ipairs(warnKeys) do
            if button == k then
                called, calledAt = WARN[i].label, timer.curtime()
                net.start("hr_key")
                net.writeUInt(i, 3)
                net.send()
            end
        end
    end)

    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "hr_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

    net.receive("hr_target", function()
        if not net.readBool() then tgt = nil return end
        tgt = {idx = net.readUInt(16), pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn from the marked prop itself every frame, so it sticks to something that moves, and shows through walls
    hook.add("drawhud", "hr_target", function()
        if camBase == 0 or not tgt then return end
        local ent = tgt.idx > 0 and entity(tgt.idx) or nil
        if tgt.idx > 0 and not (ent and isValid(ent)) then return end
        local center = ent and ent:obbCenterW() or tgt.pos
        local p = center:toScreen()
        if not p.visible then return end
        local x, y = p.x, p.y
        render.setColor(tgt.locked and Color(255, 50, 40, 255) or Color(255, 200, 40, 255))
        if ent then
            pcall(function()
                local mn, mx, ep, ea = ent:obbMins(), ent:obbMaxs(), ent:getPos(), ent:getAngles()
                local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
                for i = 0, 7 do
                    local c = localToWorld(Vector(i % 2 == 0 and mn.x or mx.x, math.floor(i / 2) % 2 == 0 and mn.y or mx.y, i < 4 and mn.z or mx.z), Angle(), ep, ea)
                    local sc = c:toScreen()
                    if not sc.visible then return end
                    x0, y0, x1, y1 = math.min(x0, sc.x), math.min(y0, sc.y), math.max(x1, sc.x), math.max(y1, sc.y)
                end
                local m = 6
                render.drawLine(x0 - m, y0 - m, x1 + m, y0 - m)
                render.drawLine(x1 + m, y0 - m, x1 + m, y1 + m)
                render.drawLine(x1 + m, y1 + m, x0 - m, y1 + m)
                render.drawLine(x0 - m, y1 + m, x0 - m, y0 - m)
            end)
        end
        render.drawCircle(x, y, 18)
        render.drawLine(x - 30, y, x - 10, y)
        render.drawLine(x + 10, y, x + 30, y)
        render.drawLine(x, y - 30, x, y - 10)
        render.drawLine(x, y + 10, x, y + 30)
        local b = entity(camBase)
        local dist = isValid(b) and math.floor(b:getPos():getDistance(center) / Scale + 0.5) or 0
        render.setFont("Trebuchet18")
        render.drawSimpleText(x, y + 34, tgt.name .. "  " .. dist .. " m", 1)
        render.drawSimpleText(x, y - 50, tgt.locked and "LOCKED" or "MARKED", 1)
    end)

    local KEYS_HELP = {
        {"W / S", "forward / back"}, {"A / D", "strafe"}, {"Shift / Ctrl", "climb / sink"}, {"W + look up/down", "climb / dive"},
        {"Mouse", "aim the eye and turn"}, {"Left click", "fire the eye"},
        {"Scroll", "zoom"}, {"Middle click", "lock / release target"}, {"C", "next player"}, {"V", "eye follows target"},
        {"1", "threat"}, {"2", "inspecting"}, {"3", "patrolling"}, {"4", "dismiss"},
        {"E", "get out"},
    }
    local AI_HELP = {
        {"!Roam [N]", "roam N units, 0 = anywhere"}, {"!Invest [name]", "fly to pointer or player"}, {"!InvestL [name]", "watch a player from far"},
        {"!Attack [name]", "attack pointer or player"}, {"!AttackF [name]", "attack, no damage"}, {"!Chase [name]", "follow for 30 s"}, {"!ChaseL [name]", "follow until told"},
        {"!Low", "back off, stay low 60 s"}, {"!Down", "give up, hover"}, {"!Stop", "land"}, {"!Ignore [name]", "ignore a player"}, {"!Debug [topic]", "state, rotor, nav, all, off"},
    }
    hook.add("drawhud", "hr_help", function()
        if not ShowKeys then return end
        local driving = camBase ~= 0
        if not driving and (player() ~= owner() or not HRBase or HRBase == 0) then return end
        local list, w, col = KEYS_HELP, 250, 140
        if not driving then list, w, col = AI_HELP, 380, 175 end
        render.setColor(Color(0, 0, 0, 150))
        render.drawRect(20, 20, w, 18 + #list * 22)
        render.setFont("Trebuchet18")
        for i, k in ipairs(list) do
            local y = 7 + i * 22
            render.setColor(Color(255, 170, 60, 255))
            render.drawSimpleText(32, y, k[1])
            render.setColor(Color(255, 255, 255, 230))
            render.drawSimpleText(col, y, k[2])
        end
    end)

    -- the name of the warning you just sounded, shown for a moment at the top
    hook.add("drawhud", "hr_called", function()
        if camBase == 0 then return end
        local age = timer.curtime() - calledAt
        if age > 2 then return end
        local w = render.getGameResolution()
        render.setColor(Color(255, 170, 60, 255 * math.min(1, (2 - age) * 2)))
        render.setFont("Trebuchet24")
        render.drawSimpleText(w / 2, 60, called, 1)
    end)

    net.receive("hr_log", function()
        local msg = net.readString()
        if not pcall(printConsole, msg) then print(msg) end
    end)

    net.receive("hr_fire", function()
        local id, pos, vel = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = {p0 = pos, vel = vel, t0 = t}
        fx[#fx + 1] = {kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.15}
        play("shot", pos, ShotVolume)
    end)

    net.receive("hr_hit", function()
        local id, pos, normal = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = nil
        fx[#fx + 1] = {kind = "boom", pos = pos + normal * 12, normal = normal, t0 = t, dur = 0.5, seed = id}
        play(math.random() < 0.5 and "hit" or "hit2", pos, HitVolume)
    end)

    net.receive("hr_swing", function()
        play("swing", net.readVector(), SwingVolume)
    end)

    local aimSent = 0

    net.receive("hr_cam", function() camBase = net.readUInt(16) tgt = nil end)

    hook.add("mousewheeled", "hr_zoom", function(delta)
        if camBase == 0 then return end
        camWant = math.clamp(camWant - delta * CamStep * Scale, CamMin * Scale, CamMax * Scale)
    end)

    -- the camera looks along your aim through a point above the vehicle, and the vehicle turns to where you look
    hook.add("calcview", "hr_cam", function(pos, ang)
        if camBase == 0 then return end
        local b = entity(camBase)
        if not isValid(b) then return end
        camDist = camDist + (camWant - camDist) * math.min(1, timer.frametime() * 10)
        local pivot = b:getPos() + Vector(0, 0, (CamHeight + ModelOffset.z) * Scale)
        local fwd = ang:getForward()
        local eye = pivot - fwd * camDist
        local tr = trace.line(pivot, eye, function(e) return e ~= b and not e:isPlayer() and e:getClass() ~= "prop_vehicle_prisoner_pod" end)
        if tr.Hit then eye = tr.HitPos + fwd * 10 end
        local t = timer.curtime()
        if t - aimSent >= 1 / SendRate then
            aimSent = t
            net.start("hr_aim")
            net.writeFloat(ang.p)
            net.writeFloat(ang.y)
            net.send(nil, true)
        end
        HRPitch = ang.p
        camO, camA = eye, ang
        return {origin = eye, angles = ang, drawviewer = false}
    end)

    local function mat(name)
        if mats[name] == nil then
            local ok, m = pcall(material.load, name)
            mats[name] = (ok and m) or false
        end
        return mats[name]
    end

    local function faded(c, f) return Color(c.r * f, c.g * f, c.b * f, 255) end

    local function beam(a, b, width, col, name)
        local m = mat(name or "effects/laser1")
        if not m then return end
        render.setMaterial(m)
        render.setColor(col)
        render.draw3DBeam(a, b, width, 0, 1)
    end

    local function sprite(pos, size, col, name)
        local r = camR * (size / 2)
        beam(pos - r, pos + r, size, col, name or "sprites/light_glow02_add")
    end

    local function noise(seed, k) return (math.sin(seed * 12.9898 + k * 78.233) * 43758.5453) % 1 end

    local HOT, EMBER = Color(255, 235, 200), Color(255, 140, 50)

    hook.add("postdrawtranslucentrenderables", "hr_weapon", function(depth, sky)
        if sky then return end
        camR = render.getAngles():getRight()
        camU = render.getAngles():getUp()
        local t = timer.curtime()
        for id, sh in pairs(shells) do
            local age = t - sh.t0
            if age > ShellLife then
                shells[id] = nil
            else
                local head = sh.p0 + sh.vel * age
                local dir = sh.vel:getNormalized()
                local len = math.min(TracerLength * Scale, (head - sh.p0):getLength())
                beam(head - dir * len, head, TracerWidth, TracerColor)
                sprite(head, TracerWidth * 3, TracerColor)
            end
        end
        for i = #fx, 1, -1 do
            local f = fx[i]
            local age = (t - f.t0) / f.dur
            if age >= 1 then
                table.remove(fx, i)
            elseif f.kind == "flash" then
                local fade = 1 - age
                sprite(f.pos, FlashSize * (0.7 + age), faded(HOT, fade))
                beam(f.pos, f.pos + f.dir * FlashSize * (0.8 + age), FlashSize * 0.3, faded(EMBER, fade), "sprites/light_glow02_add")
            else
                local fade = 1 - age
                local sz = ImpactSize * 0.6
                sprite(f.pos, sz * (0.6 + age), faded(HOT, fade * fade))
                sprite(f.pos, sz * (1.0 + age), faded(EMBER, fade))
                for j = 1, 10 do
                    local th, ph = noise(f.seed, j) * math.pi * 2, noise(f.seed, j + 20) * math.pi * 0.5
                    local d = (Vector(math.cos(th) * math.cos(ph), math.sin(th) * math.cos(ph), math.sin(ph) * 0.8) + f.normal):getNormalized()
                    beam(f.pos + d * sz * age * 0.8, f.pos + d * sz * (0.2 + age * 1.2), 8, faded(EMBER, fade))
                end
            end
        end
    end)

    HRPlay = play
    HRWarnLabel = function(i) called, calledAt = WARN[i].label, timer.curtime() end
end

-- flight, rotor, eye and AI
if SERVER then
    local base, seat, driver
    local engaged = false
    local aimDir, aimFrom
    local R
    local nextShot, lastCrash, lastJam = 0, -100, -100
    local shells, shellId = {}, 0
    local said = {}
    local keyAt = 0
    local eyeYaw, eyePitch, eyeErr, eyeInArc = 0, 0, 0, true
    local holdZ, integ
    local autoHover = SpawnInAir == true
    local lastV, accF = Vector(), Vector()
    local speedFrac, groundZ = 0, nil
    local bladeAt = {}
    local lastBlade = 0

    -- AI and debug state
    local dbgSetting = Debug
    if dbgSetting == nil then dbgSetting = ShowDebug end
    local dbgOn = dbgSetting == true or dbgSetting == 1 or tostring(dbgSetting):lower() == "yes" or tostring(dbgSetting):lower() == "true"
    local dbgTypes = tostring(DebugType or "all"):lower()
    local function dbgWant(k) return dbgOn and (dbgTypes:find("all", 1, true) ~= nil or dbgTypes:find(k, 1, true) ~= nil) end
    local ai = {on = false, mode = "idle", ignored = {}, dbg = {nav = dbgWant("nav"), aim = dbgWant("aim"), state = dbgWant("state"), range = dbgWant("range"), rotor = dbgWant("rotor")}, dbgAt = {}, vWant = Vector(), wantZ = nil, faceDir = nil, fire = false, fake = false}
    local logT, logN = 0, 0

    local function dlog(msg)
        local t = timer.curtime()
        if t < (ai.netCool or 0) then return end
        if t - logT >= 1 then logT, logN = t, 0 end
        logN = logN + 1
        if logN > 8 then return end
        local ok = pcall(function()
            net.start("hr_log")
            net.writeString(msg)
            net.send(owner())
        end)
        if not ok then ai.netCool = t + 2 end
    end
    local dbgSeen = {}
    -- console debug, switched on with !debug state / rotor / nav. A key and a gap in seconds keep repeating lines from flooding the console
    local function dbg(kind, msg, key, every)
        if not ai.dbg[kind] then return end
        if key then
            local t = timer.curtime()
            if t - (dbgSeen[key] or -100) < (every or 1) then return end
            dbgSeen[key] = t
        end
        dlog("Helirotor debug [" .. kind .. "]: " .. msg)
    end
    local function vs(v) return string.format("%.0f,%.0f,%.0f", v.x, v.y, v.z) end

    local function flat(v) return Vector(v.x, v.y, 0) end

    local function sayOnce(key, msg)
        if said[key] then return end
        said[key] = true
        print("Helirotor: " .. msg)
    end

    net.receive("hr_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if ply ~= driver or not isValid(base) or code < 1 or code > 4 then return end
        if t - keyAt < 0.3 then return end
        keyAt = t
        net.start("hr_warn")
        net.writeUInt(code, 3)
        net.send()
    end)

    local pick, locked, nextTarget = nil, false, 0

    local function pickPoint()
        if not pick then return end
        if pick.ent then
            if not isValid(pick.ent) then return end
            return pick.ent:obbCenterW()
        end
        return pick.pos
    end

    -- where to aim so a shot at this speed (in meters per second) meets a target that keeps moving. grav is the shot's drop in meters per second squared, 0 where the aiming already allows for it
    local function leadAt(from, at, ent, speed)
        local tv = Vector()
        if LeadTarget and ent and isValid(ent) then pcall(function() tv = ent:getVelocity() end) end
        local v = math.max(speed, 1) * Scale
        local p = at
        for _ = 1, 4 do
            p = at + tv * ((p - from):getLength() / v)
        end
        return p
    end

    -- tells the person with the weapons what is marked. It is only sent when it changes, the client follows a marked prop by itself
    local function sendTarget()
        local who = driver
        if not who then return end
        local at = pickPoint()
        net.start("hr_target")
        net.writeBool(at ~= nil)
        if at then
            net.writeUInt(pick.ent and isValid(pick.ent) and pick.ent:entIndex() or 0, 16)
            net.writeVector(at)
            net.writeBool(locked)
            net.writeString(pick.name)
        end
        net.send(who)
    end

    local function nameOf(e)
        if e:isPlayer() then return e:getName() end
        return e:getClass()
    end

    local function cyclePlayers()
        local list = {}
        pcall(function()
            for _, e in ipairs(find.allPlayers()) do
                if e ~= driver and e:getHealth() > 0 then list[#list + 1] = e end
            end
            if CycleNPCs then
                for _, e in ipairs(find.byClass("npc_*")) do
                    if e:getHealth() > 0 then list[#list + 1] = e end
                end
            end
        end)
        if #list == 0 then sayOnce("nobody" .. math.floor(timer.curtime()), "nobody else to select.") return end
        table.sort(list, function(a, b) return a:entIndex() < b:entIndex() end)
        local after = pick and isValid(pick.ent) and pick.ent:entIndex() or -1
        local nextOne = list[1]
        for _, e in ipairs(list) do
            if e:entIndex() > after then nextOne = e break end
        end
        pick, locked = {ent = nextOne, name = nameOf(nextOne)}, true
    end

    net.receive("hr_tkey", function(_, ply)
        local code = net.readUInt(2)
        if ply ~= driver or not isValid(base) then return end
        if code == 2 then cyclePlayers()
        elseif code == 3 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

    -- the pilot's client found what the crosshair is on and sent it. Marking the same prop again lets go of it
    net.receive("hr_mark", function(_, ply)
        local idx, pt = net.readUInt(16), net.readVector()
        if ply ~= driver or not isValid(base) then return end
        local e = idx > 0 and entity(idx) or nil
        local far = AimDistance * 1.5
        if e and isValid(e) and e ~= base and e ~= seat and e ~= driver and e:getPos():getDistance(base:getPos()) < far then
            if pick and pick.ent == e then pick, locked = nil, false
            else pick, locked = {ent = e, name = nameOf(e)}, true end
        elseif idx == 0 and pt:getLength() > 0 and pt:getDistance(base:getPos()) < far then
            if pick and not pick.ent and pick.pos:getDistance(pt) < 3 * Scale then pick, locked = nil, false
            else pick, locked = {pos = pt, name = "ground"}, true end
        else
            pick, locked = nil, false
        end
        sendTarget()
    end)

    net.receive("hr_aim", function(_, ply)
        if ply ~= driver then return end
        aimDir = Angle(net.readFloat(), net.readFloat(), 0):getForward()
        local o = net.readVector()
        if isValid(base) and o:getDistance(base:getPos()) < 120 * Scale then aimFrom = o end
    end)

    local function solid(e)
        return e ~= base and e ~= seat and not e:isPlayer()
    end

    local function groundAt(p, from, reach)
        local mask = MASK.SOLID
        if HoverOverWater then mask = bit.bor(mask, MASK.WATER) end
        local tr = trace.line(Vector(p.x, p.y, from), Vector(p.x, p.y, from - reach), solid, mask)
        if tr.Hit then return tr.HitPos.z end
    end

    local function build()
        GRAV = -physenv.getGravity().z
        -- on top of the chip, always facing the same way
        local at = chip():getPos() + Vector(0, 0, 5 + (autoHover and (FlyMinHeight - ModelOffset.z) * Scale or 0))
        local ang = Angle(0, SpawnYaw - FrontYaw, 0)
        base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
        seat = prop.createSeat(at + modelPoint(SeatPoint), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        base:setMass(VehicleMass)
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        -- empty, the seat shows faintly so it can be found. It goes fully invisible while someone sits in it
        pcall(function()
            seat:setRenderMode(RENDERMODE.TRANSALPHA)
            seat:setColor(Color(255, 255, 255, SeatVisible and SeatAlpha or 0))
        end)
        R = HR.new()
        sayOnce("built", string.format("built. Press E on the seat in the middle of the hull. Rotor hovers the %d kg vehicle at %d rpm.", VehicleMass, HoverRPM))
    end

    local function hurt(tr, dir, direct, blast, radius)
        local ok = pcall(game.bulletDamage, tr.HitPos - dir * 8, dir, direct, 1, 20, 32, Vector(), 0, base)
        if not ok then sayOnce("bullet", "no permission to damage what the shot hits (game.bulletDamage).") end
        if blast > 0 then
            ok = pcall(game.blastDamage, tr.HitPos + tr.HitNormal * 8, radius * Scale, blast)
            if not ok then sayOnce("blast", "no permission for explosion damage (game.blastDamage).") end
        end
    end

    -- the world position of leg k's joint j
    local function jointWorld(k, j)
        local x, y, z = HR.joint(R, k, j)
        return base:localToWorld(modelPoint(RotorPoint) + yawRot(Vector(x, y, z), FrontYaw))
    end

    local function eyeWorld()
        return base:localToWorld(modelPoint(EyePoint))
    end

    local function angDiff(a, b) return (a - b + 180) % 360 - 180 end

    local physicsDbgAt = 0
    local function physics(dt)
        local t = timer.curtime()
        local pos, v = base:getPos(), base:getVelocity()
        local bf = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local bl = base:localToWorld(yawRot(Vector(0, 1, 0), FrontYaw)) - pos
        local bu = base:getUp()
        local up = Vector(0, 0, 1)
        local g = GRAV
        local M = base:getMass()
        local mid = pos + up * (ModelOffset.z * Scale)
        local fwd = flat(bf)
        if fwd:getLength() < 0.05 then fwd = Vector(1, 0, 0) end
        fwd = fwd:getNormalized()
        local left = up:cross(fwd)

        -- the ground under the body and under the hub
        local reach = 60 * Scale
        local gA, gB = groundAt(mid, mid.z + 20, reach), groundAt(mid + fwd * (6 * Scale), mid.z + 20, reach)
        local gC = groundAt(mid - fwd * (6 * Scale), mid.z + 20, reach)
        local gz = gA
        for _, x in ipairs({gB, gC}) do if x and (not gz or x > gz) then gz = x end end
        groundZ = gz
        local restZ = gz and (gz + ModelOffset.z * Scale) or nil   -- where the middle of the body is while it rests on its plate
        local grounded = restZ ~= nil and mid.z - restZ < 0.6 * Scale
        local powered = driver ~= nil or ai.on or autoHover

        -- what the pilot or the AI wants
        local thr, str, climb = 0, 0, 0
        local want = Vector()
        local faceDir
        local top = MaxSpeedKph / 3.6 * Scale
        if driver then
            if driver:keyDown(IN_KEY.FORWARD) then thr = thr + 1 end
            if driver:keyDown(IN_KEY.BACK) then thr = thr - 1 end
            if driver:keyDown(IN_KEY.MOVELEFT) then str = str + 1 end
            if driver:keyDown(IN_KEY.MOVERIGHT) then str = str - 1 end
            if driver:keyDown(ClimbKeyUp) then climb = climb + 1 end
            if driver:keyDown(ClimbKeyDown) then climb = climb - 1 end
            if LookClimb and thr > 0 and aimDir then
                local p = (aimDir:getAngle().p + 180) % 360 - 180
                local m = math.abs(p) - LookDeadzone
                if m > 0 then climb = climb + math.clamp(m / math.max(LookClimbAngle - LookDeadzone, 1), 0, 1) * (p < 0 and 1 or -1) end
            end
            climb = math.clamp(climb, -1, 1)
            want = fwd * (thr > 0 and top * thr or top * ReverseFrac * thr) + left * (str * StrafeSpeed * Scale)
            if aimDir then faceDir = flat(aimDir) end
        elseif ai.on then
            want = ai.vWant
            faceDir = ai.faceDir
        end
        if not faceDir or faceDir:getLength() < 0.05 then faceDir = fwd end
        faceDir = faceDir:getNormalized()

        -- height: climb keys set a climb speed, otherwise the height it is at is held. The ground only sets the lowest height
        local floorZ = gz and (gz + FlyMinHeight * Scale)
        local landing = not powered and not grounded
        local wantVz = 0
        if powered then
            if not holdZ then holdZ = mid.z end
            if driver then
                if climb ~= 0 then
                    wantVz = climb * ClimbSpeed * Scale
                    if floorZ and mid.z <= floorZ and wantVz < 0 then wantVz = 0 end
                    holdZ, integ = mid.z, 0
                else
                    if floorZ and holdZ < floorZ then holdZ = floorZ end
                    wantVz = math.clamp(HoverStrength * (holdZ - mid.z), -ClimbSpeed * Scale, ClimbSpeed * Scale)
                end
            else
                holdZ = ai.wantZ or holdZ
                if floorZ and holdZ < floorZ and not ai.low then holdZ = floorZ end
                wantVz = math.clamp(HoverStrength * (holdZ - mid.z), -ClimbSpeed * Scale, ClimbSpeed * Scale)
            end
        elseif landing then
            holdZ = nil
            wantVz = -LandSpeed * Scale
        else
            holdZ, integ = nil, 0
        end
        local acmd = 0
        local az = g
        if powered or landing then
            local herr = (holdZ and not (driver and climb ~= 0)) and (holdZ - mid.z) or 0
            -- it only builds up a correction once it is close to the height, so a long climb does not wind it up
            if math.abs(herr) > 3 * Scale then herr = 0 end
            integ = math.clamp((integ or 0) + herr * dt * HoverI, -0.4 * g, 0.4 * g)
            acmd = math.clamp((wantVz - v.z) * VertGain + (landing and 0 or integ), -g * VertAccelDown, g * VertAccelUp)
            az = g + acmd
        end

        -- sideways: the wanted speed becomes an acceleration, the lift leans to make it
        local aH = Vector()
        if powered then
            local vflat = flat(v)
            local dv = want - vflat
            local slowing = want:getLength() < vflat:getLength()
            local lim = (slowing and Brake or Accel) * Scale
            aH = dv * 2
            local l = aH:getLength()
            if l > lim then aH = aH * (lim / l) end
            aH = aH + vflat * AirDrag
            local maxH = az * math.tan(math.rad(MaxTiltDeg))
            local lh = aH:getLength()
            if lh > maxH then aH = aH * (maxH / lh) end
        end
        local A = Vector(aH.x, aH.y, az)
        local udes = A:getNormalized()
        local needT = (powered or landing) and (M * A:getLength()) or 0

        -- the engine is asked for the rotor speed that gives that lift
        local tgt = 0
        if needT > 0 then
            tgt = math.clamp(R.wHover * math.sqrt(needT / R.W) + RotorFeedback * R.wHover * (needT - R.thrust) / R.W, 0, R.wMax)
        end

        -- the legs feel gravity plus how the hub is accelerating, and the ground
        local prevV = lastV
        local aW = (v - lastV) / dt
        accF = accF + (aW - accF) * math.min(1, dt * 3)
        lastV = v
        local ge = Vector(0, 0, -g) - accF
        local hubZ = (base:localToWorld(modelPoint(RotorPoint))).z
        local fl0 = gz and (gz + 8 - hubZ) or nil
        if fl0 and fl0 > -3 then fl0 = nil end
        local env = {gx = ge:dot(bf), gy = ge:dot(bl), gz = ge:dot(bu), floor = fl0, uz = bu.z, fz = bf.z, lz = bl.z}
        local wBefore = R.w
        HR.step(R, dt, env, tgt)

        -- the lift pushes along the body's own up, so leaning it is what moves the vehicle
        base:applyForceCenter(bu * (R.thrust * dt))
        base:applyForceCenter(Vector(-v.x, -v.y, 0) * (AirDrag * M * dt))
        speedFrac = math.min(1, math.abs(v:dot(fwd)) / top)

        -- attitude: the nose turns to where you look, the body's up leans to where the lift has to point
        local ut = udes
        if not powered then ut = up end
        local fl = flat(bf)
        if fl:getLength() < 0.05 then fl = fwd end
        fl = fl:getNormalized()
        local ey = math.deg(math.atan2(fl:cross(faceDir).z, fl:dot(faceDir)))
        local yawRate = math.clamp(ey * TurnGain, -MaxTurnRate, MaxTurnRate)
        local rt = bu:cross(ut)
        local w = Vector(0, 0, math.rad(yawRate)) + rt * TiltResponse
        local px, py, pz = base:getForward(), -base:getRight(), base:getUp()
        local av = Vector(w:dot(px), PitchSign * w:dot(py), w:dot(pz)) * (180 / math.pi)
        base:addAngleVelocity((av - base:getAngleVelocity()) * math.min(1, dt * TurnResponse))

        -- a leg scraping the ground makes noise
        if R.strike > 600 and t - lastJam > 2.5 then
            lastJam = t
            net.start("hr_jam")
            net.writeVector(base:getPos())
            net.send()
        end

        -- a hard stop is a crash
        if (v - prevV):getLength() / Scale > CrashSpeed and t - lastCrash > 2 then
            lastCrash = t
            net.start("hr_crash")
            net.writeVector(pos)
            net.send()
        end

        if ai.dbg.rotor and t - physicsDbgAt >= (powered and 0.5 or 3) then
            physicsDbgAt = t
            local L = R.leg[1]
            local tipElev = math.deg(math.atan2(L.h[R.n] - L.h[0], math.sqrt(L.r[R.n] ^ 2 + L.s[R.n] ^ 2) - L.r[0]))
            local s1 = math.deg(math.atan2(L.r[1] - L.r[0], -(L.h[1] - L.h[0])))
            dlog(string.format("Helirotor debug [rotor]: %s | rotor %.0f rpm (want %.0f) | thrust %.2f of weight (wanted %.2f) | legs: tip %+.0f deg from level, trailing %.0f deg behind the spin, root %.0f deg from down, reach %.1f m | height above ground %.1f m, climb %.1f m/s, hold %.1f | lean %.1f deg | strike %.0f",
                grounded and "landed" or (landing and "landing" or (powered and "flying" or "parked")), R.w * 60 / (2 * math.pi), tgt * 60 / (2 * math.pi), R.thrust / R.W, needT / R.W,
                tipElev, math.deg(math.atan2(-L.s[R.n], L.r[R.n])), s1, R.reach / Scale, gz and (mid.z - gz) / Scale or -1, v.z / Scale, holdZ and gz and (holdZ - gz) / Scale or -1,
                math.deg(math.acos(math.clamp(bu.z, -1, 1))), R.strike))
        end
    end

    -- the spinning legs hit what they sweep through
    local function bladeScan(t)
        if not BladeHit or R.w < 0.4 * R.wHover then return end
        for k = 1, 2 do
            local prev = jointWorld(k, 1)
            for j = 2, R.n do
                local cur = jointWorld(k, j)
                local tr = trace.line(prev, cur, function(e) return e ~= base and e ~= seat end, MASK.SOLID)
                if tr.Hit then
                    local e = tr.Entity
                    local speed = R.w / R.wHover
                    if tr.HitWorld or not (e and isValid(e)) then
                        if tr.HitNormal.z < 0.6 and R.w > 0.6 * R.wHover and t - lastJam > 1.5 then
                            lastJam = t
                            R.w = R.w * (1 - JamLoss)
                            net.start("hr_jam")
                            net.writeVector(tr.HitPos)
                            net.send()
                            dbg("state", "a leg hit the world and the rotor jammed, now " .. string.format("%.0f rpm", R.w * 60 / (2 * math.pi)))
                        end
                    elseif t - (bladeAt[e] or -100) >= BladeHitDelay then
                        bladeAt[e] = t
                        hurt(tr, (cur - prev):getNormalized(), BladeDamage * speed * speed, 0, 1)
                        net.start("hr_swing")
                        net.writeVector(tr.HitPos)
                        net.send()
                        dbg("state", "a leg hit " .. nameOf(e) .. " for " .. string.format("%.0f", BladeDamage * speed * speed), "blade", 0.5)
                    end
                end
                prev = cur
            end
        end
    end

    -- the eye turns toward the aim, and fires once it is on it
    local function eyeStep(dt)
        local pos = base:getPos()
        local bf = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local bl = base:localToWorld(yawRot(Vector(0, 1, 0), FrontYaw)) - pos
        local bu = base:getUp()
        local yawT, pitchT = 0, 0
        eyeInArc = true
        if aimDir then
            local dl = Vector(aimDir:dot(bf), aimDir:dot(bl), aimDir:dot(bu))
            yawT = math.deg(math.atan2(dl.y, dl.x))
            pitchT = math.deg(math.asin(math.clamp(dl.z, -1, 1)))
            if pitchT > EyeUp or pitchT < -EyeDown then eyeInArc = false end
            pitchT = math.clamp(pitchT, -EyeDown, EyeUp)
        end
        local step = EyeTurnRate * dt
        eyeYaw = eyeYaw + math.clamp(angDiff(yawT, eyeYaw), -step, step)
        eyePitch = eyePitch + math.clamp(pitchT - eyePitch, -step, step)
        eyeErr = math.sqrt(angDiff(yawT, eyeYaw) ^ 2 + (pitchT - eyePitch) ^ 2)
        local cp, sp = math.cos(math.rad(eyePitch)), math.sin(math.rad(eyePitch))
        local cy, sy = math.cos(math.rad(eyeYaw)), math.sin(math.rad(eyeYaw))
        return bf * (cp * cy) + bl * (cp * sy) + bu * sp
    end

    local function fire(t, eyeDir)
        local wants = (driver and driver:keyDown(IN_KEY.ATTACK)) or (ai.on and not driver and ai.fire)
        if not wants or t < nextShot or not aimDir then return end
        if not eyeInArc or eyeErr > EyeFireTol then return end
        nextShot = t + ReloadTime
        local muzzle = eyeWorld() + eyeDir * (EyeMuzzle * Scale)
        local dir = eyeDir
        if GunSpread > 0 then
            local a = dir:getAngle()
            dir = Angle(a.p + (math.random() * 2 - 1) * GunSpread, a.y + (math.random() * 2 - 1) * GunSpread, 0):getForward()
        end
        local vel = dir * (ShellSpeed * Scale)
        shellId = (shellId + 1) % 65536
        shells[shellId] = {pos = muzzle, vel = vel, born = t, by = driver}
        net.start("hr_fire")
        net.writeUInt(shellId, 16)
        net.writeVector(muzzle)
        net.writeVector(vel)
        net.send()
    end

    -- every shot flies a little further each tick and is traced along the way, so it can't skip through things
    local function fly(dt)
        local t = timer.curtime()
        for id, sh in pairs(shells) do
            if t - sh.born > ShellLife then
                shells[id] = nil
            else
                local from, to = sh.pos, sh.pos + sh.vel * dt
                local tr = trace.line(from, to, function(e) return e ~= base and e ~= seat and e ~= sh.by end, MASK.SHOT)
                if tr.Hit then
                    shells[id] = nil
                    if not tr.HitSky then
                        if not ai.fake or driver then hurt(tr, (to - from):getNormalized(), DirectDamage, BlastDamage, BlastRadius) end
                        net.start("hr_hit")
                        net.writeUInt(id, 16)
                        net.writeVector(tr.HitPos)
                        net.writeVector(tr.HitNormal)
                        net.send()
                    end
                else
                    sh.pos = to
                end
            end
        end
    end

    -- ===== the AI =====
    local function aiSound(i)
        if not AISounds then return end
        net.start("hr_warn")
        net.writeUInt(i, 3)
        net.send()
    end

    local function pickPlayer(part)
        local want = part:lower()
        local all = find.allPlayers()
        for _, p in ipairs(all) do
            if p:getName():lower() == want then return p end
        end
        local hits = {}
        for _, p in ipairs(all) do
            if p:getName():lower():find(want, 1, true) then hits[#hits + 1] = p end
        end
        if #hits == 1 then return hits[1] end
        if #hits == 0 then print("Helirotor: no player matching '" .. part .. "'.") return nil end
        local names = {}
        for _, p in ipairs(hits) do names[#names + 1] = p:getName() end
        print("Helirotor: '" .. part .. "' fits " .. #hits .. " players (" .. table.concat(names, ", ") .. "), give more of the name.")
    end

    local function eligible(e)
        if not (e and isValid(e)) or e == base or e == seat then return false end
        if e:isPlayer() and ai.ignored[e] then return false end
        return true
    end

    local function aiTargetPos()
        if ai.tent then
            if not isValid(ai.tent) then return nil end
            return ai.tent:obbCenterW()
        end
        return ai.tpos
    end

    local function aiFinish(snd)
        if snd then aiSound(snd) end
        dbg("state", "finished, back to " .. (ai.roaming and "roaming" or "idle"))
        ai.tent, ai.tpos, ai.chase, ai.peek, ai.phase = nil, nil, nil, nil, nil
        ai.fire, ai.fake = false, false
        ai.dest, ai.aimPt, ai.los = nil, nil, nil
        ai.mode = ai.roaming and "roam" or "idle"
        ai.wp, ai.wait = nil, nil
        ai.path, ai.pf, ai.partial, ai.progBest, ai.stuckN, ai.investT = nil, nil, false, nil, 0, nil
        ai.vWant = Vector()
        aimDir = nil
    end

    local function aiLos(from, to, ent)
        local tr = trace.line(from, to, function(e) return e ~= base and e ~= seat and e ~= ent end, MASK.SOLID)
        return not tr.Hit
    end

    -- flies toward dest at a height above the ground, slowing as it arrives; height is always the hover height above the ground under it
    local function aiFlyRaw(dest, stopAt, agl, kph, minZ, t)
        local pos = base:getPos()
        local to = flat(dest - pos)
        local dist = to:getLength()
        local cruise = (kph or AICruiseKph) / 3.6 * Scale
        local sp = math.clamp((dist - stopAt) * 0.6, 0, cruise)
        local dir = dist > 1 and to / dist or Vector()
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local look = pos + dir * math.min(dist, 25 * Scale)
        ai.dest = dest
        local gHere = groundAt(mid, mid.z + 20, 60 * Scale)
        local gm = gHere
        local z = (gm or mid.z) + agl * Scale
        local blocked = false
        if sp > 0.2 * Scale then
            for _, dz in ipairs({-6 * Scale, 0, 6 * Scale}) do
                local a = mid + Vector(0, 0, dz)
                local tr = trace.line(a, a + dir * (18 * Scale), function(e) return e ~= base and e ~= seat and not e:isPlayer() end, MASK.SOLID)
                if tr.Hit then blocked = true end
            end
        end
        if blocked then ai.avoidUntil = t + 1.2 end
        if (ai.avoidUntil or 0) > t then
            sp = sp * 0.3
            dbg("nav", "something ahead, slowing (it never climbs)", "avoid", 1)
        end
        ai.vWant = dir * sp
        ai.wantZ = z
        if sp > 0.15 * Scale then ai.faceDir = dir end
        dbg("nav", string.format("to (%s), %.0f m away, wants %.0f kph at %.0f m up", vs(dest), dist / Scale, sp / Scale * 3.6, (z - (gm or z)) / Scale), "fly", 1)
        return dist
    end

    -- ===== getting round walls: a straight run at flight height is checked, and if it is blocked an A* search over a flat grid at that height (a few cells a tick) gives a route round =====
    local function cpuOk()
        local ok1, a = pcall(cpuAverage)
        local ok2, m = pcall(cpuMax)
        if ok1 and ok2 and a and m then return a < m * 0.8 end
        return true
    end
    local function hitMe(e) return e ~= base and e ~= seat and not e:isPlayer() end
    local pfLevels = {-9 * Scale, 0}
    -- true when a run from a to b at flight height is free, for the body and the legs below it, with a margin either side
    local function runFree(a, b)
        local d = flat(b - a)
        local len = d:getLength()
        if len < 1 then return true end
        local w = Vector(-d.y, d.x, 0) / len * (AIHullHalf * Scale)
        for li, dz in ipairs(pfLevels) do
            for _, o in ipairs(li == 1 and {Vector()} or {Vector(), w, w * -1}) do
                local q = Vector(0, 0, dz) + o
                local tr = trace.line(a + q, b + q, hitMe, MASK.SOLID)
                if tr.Hit and tr.HitNormal.z < 0.7 then ai.blockedBy = tr.Entity and isValid(tr.Entity) and tr.Entity:getClass() or (tr.HitWorld and "the map" or "something") ai.blockedAt = tr.HitPos return false end
            end
        end
        return true
    end
    local function pfKey(ix, iy) return (ix + 2048) * 4096 + (iy + 2048) end
    local function pfStart(dest, t)
        local pos = base:getPos()
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local cell = 6 * Scale
        local dist = flat(dest - pos):getLength()
        local pf = {dest = dest, cell = cell, ox = pos.x, oy = pos.y, z = mid.z,
            R = math.min(math.ceil(math.max(dist * 1.6, 2500) / cell), 40),
            gix = math.floor((dest.x - pos.x) / cell + 0.5), giy = math.floor((dest.y - pos.y) / cell + 0.5),
            g = {[pfKey(0, 0)] = 0}, parent = {}, closed = {}, open = {{0, 0, 0}}, n = 0, bestH = 1e18}
        ai.pf, ai.pfT = pf, t
        return pf
    end
    local function pfStep(pf)
        local bi, bf = nil, 1e18
        for i, o in ipairs(pf.open) do
            if o[3] < bf then bi, bf = i, o[3] end
        end
        if not bi then return "fail" end
        local cur = table.remove(pf.open, bi)
        local ix, iy = cur[1], cur[2]
        local ck = pfKey(ix, iy)
        if pf.closed[ck] then return end
        pf.closed[ck] = true
        pf.n = pf.n + 1
        local cx, cy = pf.ox + ix * pf.cell, pf.oy + iy * pf.cell
        local here = Vector(cx, cy, pf.z)
        local h = math.sqrt((cx - pf.dest.x) ^ 2 + (cy - pf.dest.y) ^ 2)
        if h < pf.bestH then pf.bestH, pf.best = h, {ix, iy} end
        if h < pf.cell * 1.6 and runFree(here, Vector(pf.dest.x, pf.dest.y, pf.z)) then
            pf.goal = {ix, iy}
            return "done"
        end
        if pf.n > 500 then return "fail" end
        for dx = -1, 1 do
            for dy = -1, 1 do
                local nx, ny = ix + dx, iy + dy
                local nk = pfKey(nx, ny)
                if (dx ~= 0 or dy ~= 0) and math.abs(nx) <= pf.R and math.abs(ny) <= pf.R and not pf.closed[nk] then
                    local g2 = pf.g[ck] + ((dx ~= 0 and dy ~= 0) and 1.414 or 1) * pf.cell
                    if not pf.g[nk] or g2 < pf.g[nk] then
                        local there = Vector(pf.ox + nx * pf.cell, pf.oy + ny * pf.cell, pf.z)
                        if runFree(here, there) then
                            local ex, ey = math.abs(nx - pf.gix), math.abs(ny - pf.giy)
                            pf.g[nk], pf.parent[nk] = g2, ck
                            pf.open[#pf.open + 1] = {nx, ny, g2 + 1.3 * (math.max(ex, ey) + 0.414 * math.min(ex, ey)) * pf.cell}
                        end
                    end
                end
            end
        end
    end
    local function pfPath(pf, ix, iy)
        local pts = {}
        local k, guard = pfKey(ix, iy), 0
        while k and guard < 300 do
            local x = math.floor(k / 4096) - 2048
            local y = k % 4096 - 2048
            pts[#pts + 1] = Vector(pf.ox + x * pf.cell, pf.oy + y * pf.cell, pf.z)
            k, guard = pf.parent[k], guard + 1
        end
        local out = {}
        for i = #pts - 1, 1, -1 do out[#out + 1] = pts[i] end
        return out
    end

    -- like aiFlyRaw, but plans a route round walls when the straight run is blocked. Returns the distance left (along the route if there is one)
    local function aiFly(dest, stopAt, agl, kph, minZ, t)
        if not AIPathfind then return aiFlyRaw(dest, stopAt, agl, kph, minZ, t) end
        local pos = base:getPos()
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local dist = flat(dest - pos):getLength()
        if t > (ai.directT or 0) then
            ai.directT = t + 0.25
            ai.direct = dist < 6 * Scale or runFree(mid, Vector(dest.x, dest.y, mid.z))
        end
        local left = dist
        if ai.direct then
            ai.path, ai.pf, ai.partial = nil, nil, false
            aiFlyRaw(dest, stopAt, agl, kph, minZ, t)
        else
            local moved = not ai.pathDest or flat(dest - ai.pathDest):getLength() > 5 * Scale
            if not ai.pf and (not ai.path or (moved and t - (ai.pfT or -99) > 1.5)) and t > (ai.pathFailT or -99) + 5 then
                pfStart(dest, t)
                dbg("nav", string.format("straight run to (%s) is blocked by %s at (%s), planning a route", vs(dest), tostring(ai.blockedBy), ai.blockedAt and vs(ai.blockedAt) or "?"), "plan", 1)
            end
            if ai.pf then
                local n = 0
                while n < 1 or (n < 6 and cpuOk()) do
                    n = n + 1
                    local r = pfStep(ai.pf)
                    if r == "done" then
                        local pf = ai.pf
                        local path = pfPath(pf, pf.goal[1], pf.goal[2])
                        path[#path + 1] = Vector(dest.x, dest.y, dest.z)
                        ai.path, ai.pathI, ai.pathDest, ai.partial, ai.pf = path, 1, dest, false, nil
                        ai.progBest, ai.progT = nil, nil
                        dbg("nav", string.format("route found: %d points, searched %d cells", #path, pf.n))
                        break
                    elseif r == "fail" then
                        local pf = ai.pf
                        ai.pf, ai.pathFailT = nil, t
                        if pf.best then
                            ai.path, ai.pathI, ai.pathDest, ai.partial = pfPath(pf, pf.best[1], pf.best[2]), 1, dest, true
                            ai.progBest, ai.progT = nil, nil
                            dbg("nav", string.format("no route to (%s) after %d cells, going to the closest reachable point instead", vs(dest), pf.n))
                        else
                            dbg("nav", "no route found")
                        end
                        break
                    end
                end
            end
            if ai.pf and t - (ai.pfT or t) > 5 then
                ai.pf, ai.pathFailT = nil, t
                dbg("nav", "route search took too long, flying straight for now")
            end
            local path = ai.path
            if not path or #path == 0 then
                if ai.pf then
                    -- still planning: hold position for a moment rather than push into the wall
                    ai.vWant = Vector()
                    ai.wantZ = ai.wantZ or mid.z
                else
                    aiFlyRaw(dest, stopAt, agl, kph, minZ, t)
                end
            else
                local i = ai.pathI
                if t > (ai.skipT or 0) then
                    ai.skipT = t + 0.25
                    for j = math.min(#path, i + 3), i + 1, -1 do
                        if runFree(mid, Vector(path[j].x, path[j].y, mid.z)) then ai.pathI, i = j, j break end
                    end
                end
                if flat(path[i] - pos):getLength() < 5 * Scale and i < #path then
                    i = i + 1
                    ai.pathI = i
                end
                local rem = flat(path[i] - pos):getLength()
                for j = i, #path - 1 do rem = rem + flat(path[j + 1] - path[j]):getLength() end
                left = rem
                local last = i == #path
                aiFlyRaw(path[i], last and stopAt or -2 * Scale, agl, last and kph or (kph or AICruiseKph) * 0.7, minZ, t)
                if last and ai.partial and flat(path[i] - pos):getLength() < 5 * Scale then
                    ai.partialAt = ai.partialAt or t
                    if t - ai.partialAt > 6 then left = dist + 1e6 end
                end
            end
        end
        if left > stopAt + 6 * Scale and ai.vWant:getLength() < 0.15 * Scale then
            ai.idleSince = ai.idleSince or t
            if t - ai.idleSince > 2 then
                dbg("nav", string.format("not moving: %.0f units from (%s), direct %s, planning %s, route points %d, partial %s", left, vs(dest), tostring(ai.direct), tostring(ai.pf ~= nil), ai.path and #ai.path or 0, tostring(ai.partial)), "idle", 3)
            end
        else
            ai.idleSince = nil
        end
        -- no closer for a while: replan, drop the waypoint, or give up on the target
        if left <= stopAt + 6 * Scale then
            ai.progBest, ai.progT = nil, nil
        elseif not ai.progBest or left < ai.progBest - 2 * Scale then
            ai.progBest, ai.progT = left, t
        elseif t - ai.progT > AIGiveUpTime then
            ai.stuckN = (ai.stuckN or 0) + 1
            dbg("nav", string.format("no closer to (%s) for %d s, %.0f units left (try %d)", vs(dest), AIGiveUpTime, left, ai.stuckN))
            ai.path, ai.pf, ai.pathDest, ai.partial, ai.partialAt, ai.pathFailT = nil, nil, nil, false, nil, nil
            ai.progBest, ai.progT = nil, nil
            if ai.mode == "roam" then
                ai.wp, ai.wait = nil, t + 1
            elseif ai.stuckN >= 3 then
                dbg("state", "could not get there three times, giving up on the target")
                ai.stuckN = 0
                aiFinish(4)
            end
        end
        return left
    end

    local function lookAt(p)
        local d = flat(p - base:getPos())
        if d:getLength() > 1 then ai.faceDir = d:getNormalized() end
    end

    local function aimAt(p, ent)
        local from = eyeWorld()
        local at = leadAt(from, p, ent, ShellSpeed)
        ai.aimPt = at
        aimDir = (at - from):getNormalized()
    end

    local function aiThink(t, dt)
        if driver then
            if ai.on then
                ai.on, ai.mode, ai.fire = false, "idle", false
                ai.vWant = Vector()
                ai.tent, ai.tpos, ai.roaming = nil, nil, false
                dbg("state", "someone sat down, the AI is off")
            end
            return
        end
        if not ai.on then return end
        local pos = base:getPos()
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local mode = ai.mode
        ai.fire = false
        if ai.tent and not isValid(ai.tent) then aiFinish(4) mode = ai.mode end
        local tp = aiTargetPos()
        if tp and ai.tent and ai.tent:isPlayer() and ai.tent:getHealth() <= 0 then aiFinish(4) mode = ai.mode tp = nil end

        if mode == "idle" then
            ai.vWant = Vector()
        elseif mode == "roam" then
            if ai.scanAt == nil or t >= ai.scanAt then
                ai.scanAt = t + 0.6
                if AIAutoInvest then
                    for _, p in ipairs(find.allPlayers()) do
                        if eligible(p) and p:getHealth() > 0 and (ai.peekSeen or {})[p] ~= nil and t < ai.peekSeen[p] then
                        elseif eligible(p) and p:getHealth() > 0 and p:getPos():getDistance(pos) < AIScanRange * Scale and aiLos(eyeWorld(), p:obbCenterW(), p) then
                            ai.peekSeen = ai.peekSeen or {}
                            ai.peekSeen[p] = t + 90
                            ai.tent, ai.tpos, ai.phase, ai.mode = p, nil, "go", "invest"
                            ai.peek, ai.peekEnd = false, nil
                            dbg("state", "spotted " .. p:getName() .. ", going to look")
                            aiSound(2)
                            return
                        end
                    end
                end
            end
            if ai.wait and t < ai.wait then
                ai.vWant = Vector()
            else
                ai.wait = nil
                if not ai.wp then
                    local range = (ai.range and ai.range > 0) and ai.range or 20000
                    local a, d = math.random() * 2 * math.pi, range * (0.3 + 0.7 * math.random())
                    local c = (ai.range and ai.range > 0 and ai.home) or pos
                    ai.wp = c + Vector(math.cos(a) * d, math.sin(a) * d, 0)
                    ai.wpEnd = t + 40
                    dbg("state", "new waypoint at (" .. vs(ai.wp) .. ")")
                    dbg("range", string.format("roam range %s units around (%s), the waypoint is %.0f units from there", (ai.range and ai.range > 0) and string.format("%.0f", ai.range) or "unlimited", vs(c), flat(ai.wp - c):getLength()))
                end
                local dist = aiFly(ai.wp, 4 * Scale, AICruiseHeight, nil, nil, t)
                if dist < 8 * Scale or t > ai.wpEnd then ai.wp, ai.wait = nil, t + 2 + math.random() * 3 end
            end
        elseif mode == "invest" then
            if not tp then aiFinish(4) return end
            local stop = (ai.peek and AIWatchDist or AIInvestDist) * Scale
            if ai.phase == "go" then
                local dist = aiFly(tp, stop, AICruiseHeight, nil, nil, t)
                lookAt(tp)
                if dist < stop + 4 * Scale then
                    ai.phase, ai.phaseEnd = "look", t + (ai.peek and (ai.peekEnd - t) or 6)
                    ai.investT = ai.investT or t
                end
            else
                ai.vWant = Vector()
                lookAt(tp)
                aimAt(tp, ai.tent)
                -- the target walked off: go after it again (for up to a minute) instead of watching it leave
                if flat(tp - pos):getLength() > stop * 1.3 + 8 * Scale and t - (ai.investT or t) < 60 then
                    ai.phase = "go"
                    dbg("state", "target moved away, following it again", "follow", 2)
                elseif t >= ai.phaseEnd then aiFinish(4) end
            end
        elseif mode == "chase" then
            if not tp then aiFinish(4) return end
            if t > ai.chaseEnd then aiFinish(4) return end
            aiFly(tp, AIChaseDist * Scale, AICruiseHeight, nil, nil, t)
            lookAt(tp)
            aimAt(tp, ai.tent)
        elseif mode == "attack" then
            if not tp then aiFinish(4) return end
            ai.orbit = (ai.orbit or 0) + dt * 0.35
            local r = AIAttackDist * Scale
            local dest = tp + Vector(math.cos(ai.orbit) * r, math.sin(ai.orbit) * r, 0)
            aiFly(dest, 2 * Scale, AICruiseHeight, AICruiseKph * 0.8, nil, t)
            lookAt(tp)
            aimAt(tp, ai.tent)
            local from = eyeWorld()
            if from:getDistance(tp) < AIFireRange * Scale and aiLos(from, tp, ai.tent) then ai.fire = true end
        elseif mode == "low" then
            if t >= ai.lowEnd then aiFinish(4) return end
            local dist = aiFly(ai.lowAt, 3 * Scale, AILowHeight, nil, nil, t)
            ai.low = true
            lookAt(ai.lowFrom)
        end
        if mode ~= "low" then ai.low = false end
        dbg("state", string.format("mode %s, target %s", ai.mode, ai.tent and nameOf(ai.tent) or (ai.tpos and "a spot" or "none")), "mode", 2)
        if mode == "idle" then ai.dest = nil end
        if not ai.aimPt or not (mode == "invest" or mode == "chase" or mode == "attack") then ai.aimPt = nil end
        if tp and ai.dbg.aim then
            if t >= (ai.losAt or 0) then
                ai.losAt = t + 0.2
                ai.los = aiLos(eyeWorld(), tp, ai.tent)
            end
            local who = ai.tent and (ai.tent:isPlayer() and ai.tent:getName() or ai.tent:getClass()) or "a spot"
            dbg("aim", string.format("%s: target %s at (%s), %.0f units away, aiming %s, eye error %.1f deg, line of sight %s, firing %s", mode, who, vs(tp), flat(tp - pos):getLength(),
                ai.aimPt and vs(ai.aimPt) or "nowhere (not aiming)", eyeErr or 0, ai.los == nil and "unchecked" or (ai.los and "clear" or "blocked"), ai.fire and "yes" or "no"), "aimp", 1)
        end
    end

    -- debug drawing: a sphere at the nav point with a line to it, and a red sphere and line for the aim point. The owner's client draws them
    local dbgShown = false
    local function dbgDraw(t)
        local navOn = ai.dbg.nav and ai.on and ai.dest
        local aimOn = ai.dbg.aim and ai.on and ai.aimPt
        if not (navOn or aimOn) then
            if dbgShown then
                dbgShown = false
                pcall(function()
                    net.start("hr_dbg")
                    net.writeUInt(0, 4)
                    net.send(owner())
                end)
            end
            return
        end
        if t - (ai.dbgSendAt or 0) < 0.25 or t < (ai.netCool or 0) then return end
        ai.dbgSendAt, dbgShown = t, true
        local from = base:getPos() + Vector(0, 0, ModelOffset.z * Scale)
        local okNet = pcall(function()
            net.start("hr_dbg")
            net.writeUInt((navOn and 1 or 0) + (aimOn and 2 or 0) + (ai.los == false and 4 or 0), 4)
            net.writeVector(from)
            net.writeVector(navOn and ai.dest or from)
            net.writeVector(eyeWorld())
            net.writeVector(aimOn and ai.aimPt or from)
            net.send(owner())
        end)
        if not okNet then ai.netCool = t + 2 end
    end

    local function aiSay(ply, text)
        if AIOwnerOnly and ply ~= owner() then return end
        local i = 1
        while text:sub(i, i) == " " do i = i + 1 end
        if text:sub(i, i) ~= "!" then return end
        local rest = text:sub(i + 1)
        local sp = rest:find(" ", 1, true)
        local cmd, arg = rest, ""
        if sp then cmd, arg = rest:sub(1, sp - 1), rest:sub(sp + 1) end
        while arg:sub(1, 1) == " " do arg = arg:sub(2) end
        while arg:sub(-1) == " " do arg = arg:sub(1, -2) end
        cmd = cmd:lower()
        if not (cmd == "roam" or cmd == "invest" or cmd == "investl" or cmd == "attackf" or cmd == "chase" or cmd == "chasel" or cmd == "attack" or cmd == "low" or cmd == "down" or cmd == "stop" or cmd == "debug" or cmd == "ignore") then return end
        ai.sayHandled = true
        if cmd == "debug" then
            -- !debug all / nav / aim / state / range / rotor turn that debug ON (they never toggle it off), !debug off or "<topic> off" turns it off,
            -- debug only ever goes to the console, never to chat. A stray p is ignored
            local last
            local words = {}
            for w in arg:lower():gmatch("%S+") do words[#words + 1] = w end
            for _, w in ipairs(words) do
                if w == "off" then
                    if last == "p" then
                    elseif last and last ~= "all" then ai.dbg[last] = false
                    else ai.dbg.nav, ai.dbg.aim, ai.dbg.state, ai.dbg.range, ai.dbg.rotor = false, false, false, false, false end
                elseif w == "on" then
                    if last and last ~= "all" and last ~= "p" then ai.dbg[last] = true end
                elseif w == "all" then
                    ai.dbg.nav, ai.dbg.aim, ai.dbg.state, ai.dbg.range, ai.dbg.rotor = true, true, true, true, true
                    last = "all"
                elseif w == "p" then
                    last = "p"
                elseif ai.dbg[w] ~= nil then
                    ai.dbg[w] = true
                    last = w
                else
                    dlog("Helirotor: unknown debug word '" .. w .. "'. Use nav, aim, state, range, rotor, all or off.")
                end
            end
            pcall(function() net.start("hr_dbgc") net.writeBool(ai.dbg.rotor) net.send(owner()) end)
            dlog(string.format("Helirotor debug (console only): nav %s, aim %s, state %s, range %s, rotor %s. (!debug nav / aim / state / range / rotor / all turn one on, \"<topic> off\" or off turns it off)", ai.dbg.nav and "ON" or "off", ai.dbg.aim and "ON" or "off", ai.dbg.state and "ON" or "off", ai.dbg.range and "ON" or "off", ai.dbg.rotor and "ON" or "off"))
            return
        end
        if cmd == "ignore" then
            local target
            if arg ~= "" then
                target = pickPlayer(arg)
                if not target then return end
            else
                local eye = ply:getShootPos()
                local tr = trace.line(eye, eye + ply:getAimVector() * 30000, function(e) return e ~= base and e ~= seat and e ~= ply end)
                if tr.Hit and isValid(tr.Entity) and tr.Entity:isPlayer() then target = tr.Entity end
                if not target then print("Helirotor: point at a player or give a name.") return end
            end
            ai.ignored[target] = not ai.ignored[target] or nil
            print("Helirotor: " .. (ai.ignored[target] and "now ignoring " or "no longer ignoring ") .. target:getName() .. ".")
            if ai.ignored[target] and ai.tent == target then aiFinish(4) end
            return
        end
        if not isValid(base) or driver then
            print("Helirotor: AI commands work while nobody is in the seat and the body is built.")
            return
        end
        local t = timer.curtime()
        dbg("state", "command: !" .. cmd .. (arg ~= "" and (" " .. arg) or ""))
        ai.tent, ai.tpos, ai.chase, ai.peek, ai.phase, ai.wp, ai.wait = nil, nil, nil, nil, nil, nil, nil
        ai.fire, ai.fake, ai.low = false, false, false
        local mid = base:getPos() + Vector(0, 0, ModelOffset.z * Scale)

        -- what the command points at: a named player, or what the speaker's pointer is on
        local function aimed()
            if arg ~= "" then
                local p = pickPlayer(arg)
                if p then return {ent = p} end
                return nil, true
            end
            local eye = ply:getShootPos()
            local tr = trace.line(eye, eye + ply:getAimVector() * 30000, function(e) return e ~= base and e ~= seat and e ~= ply end)
            if not tr.Hit or tr.HitSky then return nil end
            if isValid(tr.Entity) and eligible(tr.Entity) then return {ent = tr.Entity} end
            return {pos = tr.HitPos}
        end
        local function start()
            ai.path, ai.pf, ai.partial, ai.pathFailT, ai.progBest, ai.stuckN, ai.directT, ai.idleSince, ai.investT = nil, nil, false, nil, nil, 0, 0, nil, nil
            if not ai.on then
                ai.on = true
                engaged = true
                if base:isFrozen() then base:enableMotion(true) end
                ai.wantZ = mid.z
            end
        end

        if cmd == "roam" then
            local n = tonumber(arg)
            ai.range = math.max(n or AIDefaultRoam, 0)
            ai.home, ai.roaming = base:getPos(), true
            ai.mode = "roam"
            start()
            aiSound(3)
        elseif cmd == "invest" then
            local a, bad = aimed()
            if not a then if not bad then print("Helirotor: point at something first.") end return end
            ai.tent, ai.tpos, ai.phase, ai.mode = a.ent, a.pos, "go", "invest"
            start()
            aiSound(2)
        elseif cmd == "investl" then
            local a, bad = aimed()
            if not a then if not bad then print("Helirotor: point at a player or give a name.") end return end
            if not (a.ent and a.ent:isPlayer()) then print("Helirotor: !InvestL needs a player, give a name or point at one.") return end
            ai.tent, ai.tpos, ai.phase, ai.mode = a.ent, nil, "go", "invest"
            ai.peek, ai.peekEnd = true, t + 30
            start()
            aiSound(2)
        elseif cmd == "chase" or cmd == "chasel" then
            local a, bad = aimed()
            if not a then if not bad then print("Helirotor: point at a player or prop first, or give a player name.") end return end
            if not a.ent then print("Helirotor: !Chase needs a player or a prop, give a name or point at one.") return end
            ai.tent, ai.mode = a.ent, "chase"
            ai.chaseEnd = (cmd == "chasel") and 1e12 or (t + AIChaseTime)
            start()
            aiSound(2)
        elseif cmd == "attack" or cmd == "attackf" then
            ai.fake = cmd == "attackf"
            local a, bad = aimed()
            if not a then if not bad then print("Helirotor: point at something first.") end return end
            local e = a.ent
            if not e then
                local best, bd = nil, AISearchRadius
                pcall(function()
                    for _, c in ipairs(find.inSphere(a.pos, AISearchRadius)) do
                        if eligible(c) and (c:isPlayer() or c:isNPC()) and c:getPos():getDistance(a.pos) < bd then best, bd = c, c:getPos():getDistance(a.pos) end
                    end
                end)
                e = best
            end
            if e and AIIgnoreProps and not (e:isPlayer() or e:isNPC()) then
                ai.tent, ai.tpos, ai.phase, ai.mode = e, nil, "go", "invest"
            elseif e then
                ai.tent, ai.mode, ai.orbit = e, "attack", 0
                aiSound(1)
            else
                ai.tent, ai.tpos, ai.phase, ai.mode = nil, a.pos, "go", "invest"
            end
            start()
        elseif cmd == "low" then
            local from = aiTargetPos() or ply:getPos()
            ai.lowFrom, ai.lowEnd = from, t + AILowTime
            local away = flat(base:getPos() - from)
            if away:getLength() < 1 then away = Vector(1, 0, 0) end
            ai.lowAt = base:getPos() + away:getNormalized() * (60 * Scale)
            ai.mode = "low"
            start()
            aiSound(3)
        elseif cmd == "down" then
            autoHover = false
            if ai.on then
                ai.roaming = false
                ai.mode, ai.vWant = "idle", Vector()
                ai.wantZ = mid.z
                aimDir = nil
                aiSound(4)
            end
        elseif cmd == "stop" then
            ai.roaming = false
            ai.on, ai.mode = false, "idle"
            ai.vWant = Vector()
            aimDir = nil
            aiSound(4)
        end
    end
    hook.add("PlayerSay", "hr_ai", function(ply, text)
        ai.sayHandled = false
        aiSay(ply, text)
        if ai.sayHandled and HideCommands then return "" end
    end)

    hook.add("removed", "hr_server_off", function()
        if isValid(driver) then
            net.start("hr_cam")
            net.writeUInt(0, 16)
            net.send(driver)
            if driver ~= owner() then pcall(enableHud, driver, false) end
            pcall(function()
                driver:setColor(Color(255, 255, 255, 255))
                driver:setRenderMode(RENDERMODE.NORMAL)
            end)
        end
        if isValid(base) then base:remove() end
        if isValid(seat) then seat:remove() end
    end)

    local nextSend, nextBlade = 0, 0
    hook.add("tick", "hr_server", function()
        if R and not R.calDone and cpuAverage() < cpuMax() * 0.5 then HR.calibrate(R, 12) end
        if not isValid(base) or not isValid(seat) then
            if base or seat then
                sayOnce("gone", "the base was removed, respawn the chip to rebuild it.")
                return
            end
            build()
            return
        end
        local t, dt = timer.curtime(), game.getTickInterval()
        if autoHover and not engaged and R.calDone then
            HR.preset(R)
            engaged = true
            if base:isFrozen() then base:enableMotion(true) end
            dbg("state", "spawned in the air, lift calibrated, rotor at hover speed, released")
        end

        local d = seat:getDriver()
        if not isValid(d) then d = nil end
        if d ~= driver then
            if isValid(driver) then
                net.start("hr_cam")
                net.writeUInt(0, 16)
                net.send(driver)
                if driver ~= owner() then pcall(enableHud, driver, false) end
                pcall(function()
                    driver:setColor(Color(255, 255, 255, 255))
                    driver:setRenderMode(RENDERMODE.NORMAL)
                end)
                if isValid(seat) then pcall(seat.setColor, seat, Color(255, 255, 255, SeatVisible and SeatAlpha or 0)) end
            end
            driver = d
            aimDir, aimFrom = nil, nil
            pick, locked = nil, false
            holdZ, integ = nil, 0
            sendTarget()
            if d then
                engaged = true
                if base:isFrozen() then base:enableMotion(true) end
                pcall(enableHud, d, true)
                pcall(function()
                    d:setColor(Color(255, 255, 255, 0))
                    d:setRenderMode(RENDERMODE.TRANSALPHA)
                end)
                pcall(seat.setColor, seat, Color(255, 255, 255, 0))
                net.start("hr_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(d)
            end
        end
        aiThink(t, dt)
        dbgDraw(t)
        -- locked on a target: the eye goes to where a shot has to be aimed to meet it
        local lockAt = driver and locked and pickPoint()
        if lockAt then
            local from = eyeWorld()
            aimDir = (leadAt(from, lockAt, pick.ent, ShellSpeed) - from):getNormalized()
        elseif driver and aimDir and aimFrom then
            -- no lock: aim at what the crosshair is on, as seen from the camera
            local far = aimFrom + aimDir * AimDistance
            local tr = trace.line(aimFrom, far, function(e) return e ~= base and e ~= seat and e ~= driver end, MASK.SHOT)
            local target = tr.Hit and tr.HitPos or far
            local from = eyeWorld()
            local dd = (target - from):getNormalized()
            ai.crossDir = dd
        end
        if pick and pick.ent and not isValid(pick.ent) and t >= nextTarget then
            nextTarget = t + 0.1
            pick, locked = nil, false
            sendTarget()
        end
        if engaged and not base:isFrozen() then physics(dt) end
        local saveAim = aimDir
        if driver and not lockAt and ai.crossDir then aimDir = ai.crossDir end
        local eyeDir = eyeStep(dt)
        fire(t, eyeDir)
        aimDir = saveAim
        fly(dt)
        if t >= nextBlade then
            nextBlade = t + 1 / 15
            if engaged and not base:isFrozen() then bladeScan(t) end
        end

        if t >= nextSend then
            nextSend = math.max(nextSend + 1 / (driver and SendRate or math.min(SendRate, 15)), t)
            pcall(function()
                net.start("hr_state")
                net.writeUInt(base:entIndex(), 16)
                net.writeBool(engaged)
                net.writeFloat(R.w)
                net.writeFloat(eyeYaw)
                net.writeFloat(eyePitch)
                net.writeFloat(speedFrac)
                net.writeBool(groundZ ~= nil)
                if groundZ then net.writeFloat(groundZ) end
                net.writeBool(driver ~= nil)
                if driver then
                    net.writeUInt(driver:entIndex(), 16)
                    net.writeBool(t >= nextShot)
                end
                net.send(nil, true)
            end)
        end
    end)
end

-- the body
if CLIENT then
    local S = {base = 0, w = 0, eyeYaw = 0, eyePitch = 0, speed = 0}
    local base
    local holo, meshes = {}, {}
    local mats = {}
    local snd = {}
    HRSounds = HRSounds or {}
    local allSounds = HRSounds
    local Rc = HR.new()
    local wS, eyeYawS, eyePitchS = 0, 0, 0
    local lastVel, accE = Vector(), Vector()
    local nLegs = #Rc.pieces
    local function angDiffC(a, b) return (a - b + 180) % 360 - 180 end

    local function cprint(msg)
        if not pcall(printConsole, msg) then print(msg) end
    end
    local dbgSetting = Debug
    if dbgSetting == nil then dbgSetting = ShowDebug end
    local cdbg = (dbgSetting == true or dbgSetting == 1 or tostring(dbgSetting):lower() == "yes" or tostring(dbgSetting):lower() == "true")
        and (tostring(DebugType or "all"):lower():find("all", 1, true) ~= nil or tostring(DebugType):lower():find("rotor", 1, true) ~= nil)
    net.receive("hr_dbgc", function() cdbg = net.readBool() end)

    -- debug line and spheres (the same as the Bothunter's). Drawn straight onto the screen in a flat colour so world lighting can't darken them.
    -- AIDebugDraw = "hologram" switches to holograms instead. Blue: where it is flying to. Red: where the eye is aiming. Dark red line: no line of sight.
    local dbgH, dbgS = {}, nil
    local cols = {Color(50, 110, 255, 255), Color(255, 50, 50, 255), Color(120, 10, 10, 255)}
    local function dbgHolo(key, model)
        local h = hologram.create(chip():getPos(), Angle(), model, Vector(1, 1, 1))
        h:setMaterial("models/debug/debugwhite")
        pcall(h.suppressEngineLighting, h, true)
        h:setNoDraw(true)
        dbgH[key] = h
    end
    local function dbgSphere(h, p, r, c)
        h:setPos(p)
        h:setColor(c)
        h:setScale(Vector(r * 2 / 12, r * 2 / 12, r * 2 / 12))
        h:setNoDraw(false)
    end
    local function dbgLine(h, a, b, c)
        local d = b - a
        local len = d:getLength()
        if len < 1 then h:setNoDraw(true) return end
        h:setPos((a + b) / 2)
        h:setAngles(d:getAngle())
        h:setColor(c)
        h:setScale(Vector(len / 12, 0.3, 0.3))
        h:setNoDraw(false)
    end
    local function dbgRenderLine(a, b, c)
        local d = b - a
        local len = d:getLength()
        if len < 1 then return end
        render.setColor(c)
        render.draw3DBox((a + b) / 2, d:getAngle(), Vector(-len / 2, -1.5, -1.5), Vector(len / 2, 1.5, 1.5))
    end
    local dbgRan, dbgFirst, dbgErrd = false, nil, false
    local function useHolo() return AIDebugDraw == "hologram" end
    hook.add("postdrawopaquerenderables", "hr_dbgdraw", function()
        local d = dbgS
        if not d or useHolo() or timer.curtime() > d.t + 1.0 then return end
        local okDraw, errDraw = pcall(function()
            if AIDebugThroughWalls then render.setColorMaterialIgnoreZ() else render.setColorMaterial() end
            if bit.band(d.f, 1) ~= 0 then
                dbgRenderLine(d.from, d.dest, cols[1])
                render.setColor(cols[1])
                render.draw3DSphere(d.dest, 20, 12, 12)
            end
            if bit.band(d.f, 2) ~= 0 then
                local c = bit.band(d.f, 4) ~= 0 and cols[3] or cols[2]
                dbgRenderLine(d.piv, d.aim, c)
                render.setColor(c)
                render.draw3DSphere(d.aim, 10, 12, 12)
            end
        end)
        if okDraw then dbgRan = true elseif not dbgErrd then
            dbgErrd = true
            AIDebugDraw = "hologram"
            cprint("Helirotor: line drawing failed (" .. tostring(errDraw) .. "). Using holograms for the debug line instead.")
        end
    end)
    net.receive("hr_dbg", function()
        local f = net.readUInt(4)
        if f == 0 then
            dbgS = nil
            for _, h in pairs(dbgH) do if isValid(h) then h:setNoDraw(true) end end
            return
        end
        local from, dest, piv, aim = net.readVector(), net.readVector(), net.readVector(), net.readVector()
        if not dbgFirst then dbgFirst = timer.curtime() end
        if not dbgRan and not useHolo() and timer.curtime() - dbgFirst > 2.5 then
            AIDebugDraw = "hologram"
            cprint("Helirotor: the screen line never drew. Using holograms for the debug line instead.")
        end
        dbgS = {f = f, from = from, dest = dest, piv = piv, aim = aim, t = timer.curtime()}
        if not useHolo() then return end
        pcall(function()
            if not dbgH.navS then
                dbgHolo("navS", "models/holograms/sphere.mdl")
                dbgHolo("navL", "models/holograms/cube.mdl")
                dbgHolo("aimS", "models/holograms/sphere.mdl")
                dbgHolo("aimL", "models/holograms/cube.mdl")
            end
            if bit.band(f, 1) ~= 0 then
                dbgSphere(dbgH.navS, dest, 20, cols[1])
                dbgLine(dbgH.navL, from, dest, cols[1])
            else
                dbgH.navS:setNoDraw(true) dbgH.navL:setNoDraw(true)
            end
            if bit.band(f, 2) ~= 0 then
                local c = bit.band(f, 4) ~= 0 and cols[3] or cols[2]
                dbgSphere(dbgH.aimS, aim, 10, c)
                dbgLine(dbgH.aimL, piv, aim, c)
            else
                dbgH.aimS:setNoDraw(true) dbgH.aimL:setNoDraw(true)
            end
        end)
    end)
    pcall(function() GRAV = -physenv.getGravity().z end)
    if not GRAV or GRAV < 1 then GRAV = 600 end

    net.receive("hr_state", function()
        S.base = net.readUInt(16)
        HRBase = S.base
        S.powered = net.readBool()
        S.w = net.readFloat()
        S.eyeYaw, S.eyePitch = net.readFloat(), net.readFloat()
        S.speed = net.readFloat()
        S.gz = net.readBool() and net.readFloat() or nil
        if net.readBool() then
            S.driver = net.readUInt(16)
            S.ready = net.readBool()
        else
            S.driver = nil
        end
    end)

    local function loadMaterials()
        for key, size in pairs(TEXSIZE) do
            local ok, err = pcall(function()
                local m = material.create("VertexLitGeneric")
                m:setTextureURL("$basetexture", URL("tex_" .. key), function(_, _, _, _, layout)
                    if layout then layout(0, 0, 1024, 1024) end
                end)
                mats[key] = m
            end)
            if not ok then print("Helirotor: texture error " .. tostring(err)) end
        end
    end

    -- the mesh file has one part per line: name|material|x,y,z,nx,ny,nz,u,v for every vertex
    local function buildAll(body)
        local function breathe()
            while cpuAverage() > cpuMax() * 0.3 do coroutine.yield() end
        end
        local p, n = 1, #body
        while p <= n do
            local e = string.find(body, "\n", p, true) or n + 1
            local line = string.sub(body, p, e - 1)
            p = e + 1
            local a = string.find(line, "|", 1, true)
            local b = a and string.find(line, "|", a + 1, true)
            if b then
                local name, mat = string.sub(line, 1, a - 1), string.sub(line, a + 1, b - 1)
                local verts, nv, at, len = {}, 0, b + 1, #line
                local function num()
                    local c = string.find(line, ",", at, true) or len + 1
                    local x = tonumber(string.sub(line, at, c - 1))
                    at = c + 1
                    return x
                end
                while at <= len do
                    local x, y, z, nx, ny, nz, u, v = num(), num(), num(), num(), num(), num(), num(), num()
                    nv = nv + 1
                    verts[nv] = {pos = Vector(x * Scale, y * Scale, z * Scale), normal = Vector(nx, ny, nz), u = u, v = v}
                    if nv % 60 == 0 then breathe() end
                end
                breathe()
                meshes[name] = {mesh = mesh.createFromTable(verts, true), mat = mat}
            end
        end
    end

    local asked, meshBusy, meshTry, builder = false, false, 0, nil
    local function fetchMesh()
        if meshBusy or timer.curtime() < meshTry then return end
        meshTry = timer.curtime() + 3
        if not hasPermission("http.get", MeshURL) then
            if not asked then
                asked = true
                pcall(setupPermissionRequest, {"http.get"}, "Helirotor downloads its model from GitHub.", true)
            end
            return
        end
        if not http.canRequest() then return end
        meshBusy = true
        http.get(MeshURL, function(body, _, _, code)
            if code ~= 200 then meshBusy = false return end
            builder = coroutine.wrap(function() buildAll(body) return true end)
        end, function() meshBusy = false end)
    end

    local function loadSound(key, url, flags, setup)
        hrLoad(url, flags, function(s)
            if not s then return end
            snd[key] = s
            allSounds[#allSounds + 1] = s
            pcall(s.pause, s)
            pcall(s.setFade, s, 200, SoundRange)
            if setup then setup(s) end
        end)
    end

    local function removeAll()
        for _, h in pairs(holo) do if isValid(h) then h:remove() end end
        holo = {}
    end

    local function mk(name, lp, la, mn, mx)
        local h = hologram.create(base:getPos(), base:getAngles(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        h:setNoDraw(true)
        h:setParent(base)
        h:setLocalPos(lp)
        h:setLocalAngles(la)
        h:setRenderBounds(mn * Scale, mx * Scale)
        holo[name] = h
    end

    local MESHEND = {leg1 = 2.460, leg2 = 2.184, leg3 = 2.294}
    local sxCache = {}

    local function makeHolos()
        local o, a = modelPoint(V0), Angle(0, FrontYaw, 0)
        mk("body", o, a, Vector(-5, -5, -4), Vector(5, 5, 4))
        -- the arm meshes sit ArmShift meters further out than the body is wide, so they are moved in along the mesh's sideways axis until they touch it
        local sh = Vector(0, ArmShift * Scale, 0)
        sh:rotate(a)
        mk("armR", o + sh, a, Vector(-8, -8, -6), Vector(8, 8, 8))
        mk("armL", o - sh, a, Vector(-8, -8, -6), Vector(8, 8, 8))
        mk("eye", modelPoint(EyePoint), a, Vector(-3, -3, -3), Vector(3, 3, 3))
        mk("rotor", modelPoint(RotorPoint), a, Vector(-3, -3, -3), Vector(3, 3, 3))
        for k = 1, 2 do
            for j = 1, nLegs do
                mk("L" .. k .. "_" .. j, modelPoint(RotorPoint), a, Vector(-1, -2, -2), Vector(4, 2, 2))
            end
        end
    end

    local function meshOf(name)
        if name:sub(1, 1) == "L" then
            local j = tonumber(name:match("_(%d+)"))
            return j == 1 and "leg1" or (j == nLegs and "leg3" or "leg2")
        end
        return name
    end

    local applied = {}
    local function applyMeshes()
        for name, h in pairs(holo) do
            local m = meshes[meshOf(name)]
            local mat = m and mats[m.mat]
            if m and mat and applied[h] ~= m then
                applied[h] = m
                if name == "body" then print("Helirotor: model showing.") end
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                h:setNoDraw(false)
            end
        end
    end

    loadMaterials()
    -- until the textures are ready the model is not shown
    loadSound("engine", URL("engine"), "3d mono noblock noplay", function(s) s:setLooping(true) end)
    loadSound("threat", URL("threat"), "3d mono noblock noplay")
    loadSound("inspect", URL("inspect"), "3d mono noblock noplay")
    loadSound("patrol", URL("patrol"), "3d mono noblock noplay")
    loadSound("dismiss", URL("dismiss"), "3d mono noblock noplay")
    loadSound("damaged", URL("damaged"), "3d mono noblock noplay")
    loadSound("jammed", URL("jammed"), "3d mono noblock noplay")

    local function playAt(key, pos, vol)
        local s = snd[key]
        if not s then return end
        pcall(function()
            s:setPos(pos)
            s:setVolume(vol)
            s:setTime(0)
            s:play()
        end)
    end

    local WARNKEY = {"threat", "inspect", "patrol", "dismiss"}
    net.receive("hr_warn", function()
        local i = net.readUInt(3)
        local nm = WARNKEY[i]
        if not nm then return end
        if not snd[nm] then print("Helirotor: the " .. nm .. " sound has not loaded (no bass.loadURL permission yet?)") end
        if isValid(base) then playAt(nm, base:getPos(), WarningVolume) end
        if HRWarnLabel and S.driver == player():entIndex() then HRWarnLabel(i) end
    end)

    net.receive("hr_crash", function()
        local pos = net.readVector()
        if CrashSound then playAt("damaged", pos, CrashVolume) end
    end)

    net.receive("hr_jam", function()
        playAt("jammed", net.readVector(), JamVolume)
    end)

    hook.add("removed", "hr_sounds_off", function()
        for _, x in ipairs(allSounds) do
            pcall(x.pause, x)
            pcall(x.stop, x)
            pcall(x.destroy, x)
        end
        removeAll()
    end)

    local humOn = false
    local legAt = 0
    local function clientThink()
        if builder then
            if cpuAverage() < cpuMax() * 0.3 then
                local ok, done = pcall(builder)
                if not ok then print("Helirotor: model error " .. tostring(done)); builder = nil
                elseif done == true then builder = nil end
            end
        elseif not meshes.body then
            fetchMesh()
        end

        local e = S.base > 0 and entity(S.base) or nil
        if not isValid(e) then e = nil end
        if e ~= base then
            removeAll()
            applied = {}
            base = e
            if base then makeHolos() end
        end
        if not base then
            if humOn then humOn = false; pcall(snd.engine.pause, snd.engine) end
            return
        end

        applyMeshes()
        local dt = math.max(math.min(timer.frametime(), 1 / 20), 1 / 240)
        local t = timer.curtime()

        -- the rotor and the eye follow what the server says, smoothed
        wS = wS + (S.w - wS) * math.min(1, dt * 12)
        eyeYawS = eyeYawS + angDiffC(S.eyeYaw, eyeYawS) * math.min(1, dt * 14)
        eyePitchS = eyePitchS + (S.eyePitch - eyePitchS) * math.min(1, dt * 14)

        -- how the hub is accelerating, so the legs swing when the vehicle does
        local v = base:getVelocity()
        accE = accE + ((v - lastVel) / math.max(dt, 1e-3) - accE) * math.min(1, dt * 3)
        lastVel = v
        local pos = base:getPos()
        local bf = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local bl = base:localToWorld(yawRot(Vector(0, 1, 0), FrontYaw)) - pos
        local bu = base:getUp()
        local ge = Vector(0, 0, -GRAV) - accE
        local hubZ = base:localToWorld(modelPoint(RotorPoint)).z
        local fl0 = S.gz and (S.gz + 8 - hubZ) or nil
        if fl0 and fl0 > -3 then fl0 = nil end
        local env = {gx = ge:dot(bf), gy = ge:dot(bl), gz = ge:dot(bu), floor = fl0, uz = bu.z, fz = bf.z, lz = bl.z}
        S.floor, S.hubZ, S.gzE, S.buz = fl0, hubZ, env.gz, bu.z
        HR.step(Rc, dt, env, nil, wS)
        do
            local L1 = Rc.leg[1]
            if L1.r[1] ~= L1.r[1] or L1.h[1] ~= L1.h[1] or Rc.th ~= Rc.th then
                cprint("Helirotor client: the leg simulation went to NaN, restarting it")
                Rc = HR.new()
            end
        end

        local a = Angle(0, FrontYaw, 0)
        local hubP = modelPoint(RotorPoint)
        local hr = holo.rotor
        if isValid(hr) then
            hr:setLocalAngles(Angle(0, FrontYaw + math.deg(Rc.th), 0))
        end
        for k = 1, 2 do
            local vr, vs, vh = HR.visual(Rc, k, t)
            local az = Rc.th + math.pi / 2 + (k - 1) * math.pi
            local ca, sa = math.cos(az), math.sin(az)
            for j = 1, nLegs do
                local h = holo["L" .. k .. "_" .. j]
                if isValid(h) then
                    local xa, ya, za = ca * vr[j - 1] - sa * vs[j - 1], sa * vr[j - 1] + ca * vs[j - 1], vh[j - 1]
                    local xb, yb, zb = ca * vr[j] - sa * vs[j], sa * vr[j] + ca * vs[j], vh[j]
                    local d = yawRot(Vector(xb - xa, yb - ya, zb - za), FrontYaw)
                    local tv = yawRot(Vector(-math.sin(az), math.cos(az), 0), FrontYaw)
                    local ut = d:cross(tv)
                    local ul = ut:getLength()
                    if ul > 1e-6 then ut = ut / ul end
                    h:setLocalPos(hubP + yawRot(Vector(xa, ya, za), FrontYaw))
                    local ang = angOf(d, ut)
                    if k == 1 and j == 1 then S.a1 = ang elseif k == 1 and j == nLegs then S.an = ang end
                    h:setLocalAngles(ang)
                    -- every piece is stretched to span its joint exactly (a little over, so the corners of a bend still meet)
                    local sx = Rc.pieces[j].len / (MESHEND[meshOf("L1_" .. j)] * Scale) * LegOverlap
                    if sxCache[h] ~= sx then
                        sxCache[h] = sx
                        pcall(h.setScale, h, Vector(sx, 1, 1))
                    end
                end
            end
        end
        local he = holo.eye
        if isValid(he) then
            he:setLocalPos(modelPoint(EyePoint) + Vector(0, 0, math.sin(t * 1.4) * EyeBob * Scale))
            he:setLocalAngles(Angle(-eyePitchS, FrontYaw + eyeYawS, 0))
        end

        local eng = snd.engine
        if eng then
            local on = wS > 0.03 * Rc.wHover
            if on ~= humOn then
                humOn = on
                if on then pcall(eng.play, eng) else pcall(eng.pause, eng) end
            end
            if humOn then
                pcall(function()
                    eng:setPos(pos)
                    eng:setVolume(EngineVolume * math.min(1, wS / (0.6 * Rc.wHover)))
                    eng:setPitch(EnginePitchMin + (EnginePitchMax - EnginePitchMin) * math.min(1, wS / Rc.wMax))
                end)
            end
        end
    end

    local errAt = 0
    local dbgAt = 0
    hook.add("think", "hr_client", function()
        local ok, err = pcall(clientThink)
        if not ok and timer.curtime() > errAt then
            errAt = timer.curtime() + 5
            cprint("Helirotor client error: " .. tostring(err))
        end
        if cdbg and ok and isValid(base) and timer.curtime() > dbgAt then
            dbgAt = timer.curtime() + 2
            local L = Rc.leg[1]
            local pts = {}
            for j = 0, Rc.n do pts[#pts + 1] = string.format("(%.0f,%.0f,%.0f)", L.r[j], L.s[j], L.h[j]) end
            cprint(string.format("Helirotor client: rotor %.1f rpm | GRAV %.0f | ground %s | hub z %.0f | floor %s | body up z %.2f | effective gravity along up %.0f | leg1 joints (r,s,h) %s | leg holo angles root %s, tip %s | base angles %s | meshes %s",
                wS * 60 / (2 * math.pi), GRAV or -1, tostring(S.gz), S.hubZ or 0, tostring(S.floor), S.buz or 0, S.gzE or 0, table.concat(pts, " "),
                S.a1 and string.format("%.0f,%.0f,%.0f", S.a1.p, S.a1.y, S.a1.r) or "?", S.an and string.format("%.0f,%.0f,%.0f", S.an.p, S.an.y, S.an.r) or "?",
                string.format("%.0f,%.0f,%.0f", base:getAngles().p, base:getAngles().y, base:getAngles().r), meshes.leg1 and "loaded" or "missing"))
        end
    end)

    hook.add("drawhud", "hr_hud", function()
        if not ShowHud or S.driver ~= player():entIndex() or not isValid(base) then return end
        local w, h = render.getGameResolution()
        local cx, cy = w / 2, h / 2
        render.setColor(Color(255, 170, 60, 220))
        render.drawLine(cx - 14, cy, cx - 5, cy)
        render.drawLine(cx + 5, cy, cx + 14, cy)
        render.drawLine(cx, cy - 14, cx, cy - 5)
        render.drawLine(cx, cy + 5, cx, cy + 14)
        render.setColor(Color(255, 170, 60, 230))
        render.setFont("Trebuchet24")
        local kph = base:getVelocity():getLength() / Scale * 3.6
        local agl = S.gz and (base:getPos().z - S.gz) / Scale or 0
        render.drawSimpleText(cx, h - 136, "AGRIAN HELIROTOR", 1)
        render.drawSimpleText(cx, h - 110, math.floor(kph + 0.5) .. " kph   " .. math.floor(agl + 0.5) .. " m", 1)
        render.drawSimpleText(cx, h - 84, string.format("ROTOR %d rpm (%d%%)", wS * 60 / (2 * math.pi) + 0.5, 100 * wS / Rc.wHover), 1)
        render.drawSimpleText(cx, h - 58, (S.ready and "EYE READY" or "EYE LOADING"), 1)
    end)

    if player() == owner() then
        local ok, err = pcall(enableHud, player(), true)
        if not ok then print("Helirotor: could not switch the HUD on for the command list: " .. tostring(err)) end
    end
    local KEYS_HELP = {
        {"W / S", "forward / back"}, {"A / D", "sideways"}, {"Shift / Ctrl", "climb / sink"}, {"Mouse", "aim and turn"}, {"Left click", "fire"},
        {"Scroll", "zoom"}, {"Middle click", "lock / release target"}, {"C", "next player"}, {"V", "eye follows target"},
        {"1", "voice: threat"}, {"2", "voice: inspect"}, {"3", "voice: patrol"}, {"4", "voice: dismiss"}, {"E", "get out"},
    }
    local AI_HELP = {
        {"!Roam [N]", "roam N units, 0 = anywhere"}, {"!Invest [name]", "go to pointer or player"}, {"!InvestL [name]", "watch a player from a distance"},
        {"!Attack [name]", "attack pointer or player"}, {"!AttackF [name]", "attack, no damage"}, {"!Chase [name]", "follow for a while"}, {"!ChaseL [name]", "follow until told"},
        {"!Low", "back off, stay low"}, {"!Down", "give up"}, {"!Stop", "park"}, {"!Ignore [name]", "stop reacting to a player"}, {"!Debug [topic]", "nav, aim, state, range, rotor, all, off"},
    }
    hook.add("drawhud", "hr_help", function()
        if not ShowKeys or not isValid(base) then return end
        local driving = S.driver == player():entIndex()
        if not driving and (player() ~= owner() or not HRBase or HRBase == 0) then return end
        local list, w, col = KEYS_HELP, 250, 135
        if not driving then list, w, col = AI_HELP, 390, 175 end
        render.setColor(Color(0, 0, 0, 150))
        render.drawRect(20, 20, w, 18 + #list * 22)
        render.setFont("Trebuchet18")
        for i, k in ipairs(list) do
            local y = 7 + i * 22
            render.setColor(Color(255, 150, 40, 255))
            render.drawSimpleText(32, y, k[1])
            render.setColor(Color(255, 255, 255, 230))
            render.drawSimpleText(col, y, k[2])
        end
    end)
end
-- Agrian Helirotor code rev30
