-- 107 Carbondyle "Strife" Rollship C.100 from Zerahypt, by Zeke. Run by ZerahyptLoader-StrifeRollship, the settings live in the loader.
-- links to the model, textures and sounds
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/mesh_65c18211.txt"
TexURL = {
    hull = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/hull_50ad8792.png",
    pods = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/pods_2df8f3ed.png",
    turrets = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/turrets_dc72ab83.png",
    misc = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/misc_36e8aa1e.png",
}
CannonURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/cannon_b8769e94.wav"
TurretURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/turret_7d3c45b9.wav"
MGURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/mg_0586c072.wav"
HitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/hit_2e9c56a3.wav"
HornURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/horn_140280a8.wav"
BumpURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/bump_5410730c.wav"
EngineURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/engine_7cfe05b5.wav"
TracksURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/tracks_18d8daa6.wav"
GroundURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/ground_043a16b7.wav"
StartURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/rollship/start_6ba227e9.wav"

-- places on the vehicle, in game meters: forward, left, up
-- turrets: 1 nose, 2 front dome, 3 rear dome. gun is the hinge, measured from the turret and turning with it
local TUR = {
    {at = Vector(13.4, 0, -0.05), gun = Vector(0.2, 0, 0.9), len = 2.0},
    {at = Vector(4.4, 0, 2), gun = Vector(0, 0, 0.5), len = 2.4},
    {at = Vector(-2.7, 0, 4), gun = Vector(0, 0, 0.5), len = 2.4},
}
-- side guns: front left, front right, rear left, rear right
local SEC = {
    {at = Vector(2.4, 2.4, 2.1), side = 1}, {at = Vector(2.4, -2.4, 2.1), side = -1},
    {at = Vector(-2.4, 2.4, 2.1), side = 1}, {at = Vector(-2.4, -2.4, 2.1), side = -1},
}
local POD_Y, POD_Z, AXLE_DROP = 4.54, 1, 2.5
local WHEEL_X = {4, 0, -4}
local WHEEL_RADIUS, BOTTOM = 1.92, -3.96
-- where the fourteen track links sit around a pod: forward of its middle, and how far round
local LINKS = {{-4, 0}, {-1.9, 0}, {0.21, 0}, {2.34, 0}, {4, 12}, {4, 68}, {4, 124}, {4, 180}, {1.89, 180}, {-0.23, 180}, {-2.35, 180}, {-4, 192}, {-4, 248}, {-4, 304}}
local LINK_STEP = 2.12
-- the ends of the two tracks, which the truck stands on
local WHEELS = {FL = {4, 1}, FR = {4, -1}, RL = {-4, 1}, RR = {-4, -1}}
local ORDER = {"FL", "FR", "RL", "RR"}
local TRACK, WHEELBASE = POD_Y, 8
-- outline used to stop it driving through walls: point on the edge (forward, left) and where along the middle to look from
local PROBES = {
    {15.5, 0, 10}, {13, 2.8, 10}, {13, -2.8, 10}, {5.5, 6.1, 5}, {5.5, -6.1, 5}, {0, 6.1, 0}, {0, -6.1, 0},
    {-5.5, 6.1, -5}, {-5.5, -6.1, -5}, {-13, 3.4, -10}, {-13, -3.4, -10}, {-15.4, 0, -10},
}

local function yawRot(v, yaw)
    local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    return Vector(v.x * c - v.y * s, v.x * s + v.y * c, v.z)
end

-- true while a dome's gun points where the rest of the ship is
local function inWay(i, yaw, pitch)
    if not HullBlock then return false end
    local fromBack = 180 - math.abs((yaw + 180) % 360 - 180)
    if i == 2 then return fromBack < FrontDomeBlockBack and -pitch < FrontDomeBlockHeight end
    if i == 3 then
        if fromBack < RearDomeBlockBack and -pitch < RearDomeBlockHeight then return true end
        return 180 - fromBack < RearDomeBlockFront and pitch > 9
    end
    return false
end

local function modelPoint(p)
    return yawRot(ModelOffset + p, FrontYaw) * Scale
end

-- weapon effects, camera, controls and targeting
if CLIENT then
    local shells, fx, mats, voices = {}, {}, {}, {cannon = {}, turret = {}, mg = {}, hit = {}}
    local KINDS = {"cannon", "turret", "mg"}
    local function busy() return cpuAverage() > cpuMax() * 0.55 end
    local function addFx(f)
        if #fx >= MaxEffects then table.remove(fx, 1) end
        fx[#fx + 1] = f
    end
    local camBase, camDist, camWant = 0, CamDist, CamDist   -- camBase is only set while you are driving
    local view = "chase"
    local camR, camU = Vector(0, 1, 0), Vector(0, 0, 1)

    -- a few copies of each sound so a new shot does not cut off the last one
    local function loadVoices(key, url, count, after)
        local list = voices[key]
        local function one(n)
            if n > count then if after then after() end return end
            pcall(bass.loadURL, url, "3d mono noblock noplay", function(s)
                if s then
                    list[#list + 1] = s
                    pcall(s.pause, s)
                    pcall(s.setFade, s, 900, 30000)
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
        return s
    end

    -- sounds wait for the permission the downloaded code asks for
    timer.create("rs_sounds", 1, 0, function()
        if not hasPermission("bass.loadURL", CannonURL) then return end
        timer.remove("rs_sounds")
        loadVoices("cannon", CannonURL, 2, function()
            loadVoices("turret", TurretURL, 2, function()
                loadVoices("mg", MGURL, 3, function() loadVoices("hit", HitURL, 2) end)
            end)
        end)
    end)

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
        if not ent and MarkAssist > 0 then
            local h = MarkAssist
            local ok2, tr2 = pcall(trace.hull, camO, to, Vector(-h, -h, -h), Vector(h, h, h), hittable)
            if ok2 and tr2 and tr2.Hit and not tr2.HitWorld and isValid(tr2.Entity) then ent = tr2.Entity end
        end
        net.start("rs_mark")
        net.writeUInt(ent and ent:entIndex() or 0, 16)
        net.writeVector(ent and Vector() or pt or Vector())
        net.send()
    end

    hook.add("inputpressed", "rs_keys", function(button)
        if camBase == 0 then return end
        if button == SelectKey then markUnderCrosshair() return end
        local code = (button == HornKey and 1) or (button == SelectKey and 3)
            or (button == CycleKey and 4) or (button == LockKey and 5)
        if not code then return end
        net.start("rs_key")
        net.writeUInt(code, 3)
        net.send()
    end)

    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "rs_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

    net.receive("rs_target", function()
        if not net.readBool() then tgt = nil return end
        tgt = {idx = net.readUInt(16), pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn from the marked prop itself every frame, so it sticks to something that moves, and shows through walls
    hook.add("drawhud", "rs_target", function()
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
        {"W / S", "drive"}, {"A / D", "turn"}, {"Space", "brake"}, {"Mouse", "aim"}, {"Left click", "fire cannons"}, {"Right click", "side guns"},
        {"Scroll", "gun sight / outside"}, {"Middle click", "lock / release target"}, {"C", "next player"},
        {"V", "guns follow target"}, {"1", "horn"}, {"E", "get out"},
    }

    local DRIVE_HELP = {
        {"W / S", "drive"}, {"A / D", "turn"}, {"Space", "brake"}, {"Scroll", "gun sight / outside"}, {"1", "horn"}, {"E", "get out"},
    }
    local GUN_HELP = {
        {"Mouse", "aim"}, {"Left click", "fire cannons"}, {"Right click", "side guns"}, {"Scroll", "gun sight / outside"},
        {"Middle click", "lock / release target"}, {"C", "next player"}, {"V", "guns follow target"}, {"E", "get out"},
    }

    hook.add("drawhud", "rs_help", function()
        if not ShowKeys or camBase == 0 then return end
        local list = RSGunner and GUN_HELP or (RSArmed and KEYS_HELP or DRIVE_HELP)
        -- a passenger on their own has the horn too
        if RSAlone then
            list = {{"1", "horn"}}
            for i, k in ipairs(GUN_HELP) do table.insert(list, i, k) end
        end
        render.setColor(Color(0, 0, 0, 150))
        render.drawRect(20, 20, 330, 18 + #list * 22)
        render.setFont("Trebuchet18")
        for i, k in ipairs(list) do
            local y = 7 + i * 22
            render.setColor(Color(255, 150, 40, 255))
            render.drawSimpleText(32, y, k[1])
            render.setColor(Color(255, 255, 255, 230))
            render.drawSimpleText(135, y, k[2])
        end
    end)

    net.receive("rs_fire", function()
        local kind, id, gun, pos, vel = net.readUInt(2), net.readUInt(16), net.readUInt(3), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = {p0 = pos, vel = vel, t0 = t, kind = kind}
        if kind == 3 then
            addFx({kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.07, size = 0.3})
        else
            RSRecoil = RSRecoil or {}
            RSRecoil[gun] = t
            addFx({kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.2, size = 1.3})
            addFx({kind = "smoke", pos = pos, t0 = t, dur = SmokeTime, seed = id + 7, size = 0.6})
        end
        play(KINDS[kind], pos, kind == 3 and SideVolume or ShotVolume)
    end)

    net.receive("rs_hit", function()
        local kind, id, pos, normal = net.readUInt(2), net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = nil
        if kind == 3 then
            addFx({kind = "flash", pos = pos + normal * 6, dir = normal, t0 = t, dur = 0.15, size = 0.25})
            return
        end
        addFx({kind = "boom", pos = pos + normal * 20, normal = normal, t0 = t, dur = 0.7, seed = id})
        addFx({kind = "smoke", pos = pos + normal * 40, t0 = t, dur = SmokeTime, seed = id, size = 1})
        play("hit", pos, HitVolume)
    end)

    local aimSent = 0

    net.receive("rs_cam", function()
        camBase = net.readUInt(16)
        tgt = nil
        RSDriving = camBase ~= 0
        view, camWant, camDist, RSView = "chase", math.clamp(CamDist, CamMin, CamMax), math.clamp(CamDist, CamMin, CamMax), "chase"
    end)

    local function seen(e) return not (isValid(e) and (e:entIndex() == camBase or e:isPlayer() or e:getClass() == "prop_vehicle_prisoner_pod")) end

    -- wheel all the way in puts you in the gun sight, back out follows the ship
    hook.add("mousewheeled", "rs_zoom", function(delta)
        if camBase == 0 then return end
        if view == "cab" then
            if delta < 0 then view, camWant, camDist = "chase", CamMin, CamMin end
        elseif delta > 0 and camWant <= CamMin then
            view = "cab"
        else
            camWant = math.clamp(camWant - delta * CamStep, CamMin, CamMax)
        end
        RSView = view
    end)

    local function sendAim(eye, point)
        local t = timer.curtime()
        if t - aimSent < 1 / SendRate then return end
        aimSent = t
        net.start("rs_aim")
        net.writeVector(eye)
        net.writeVector(point)
        net.send(nil, true)
    end

    hook.add("calcview", "rs_cam", function(pos, ang)
        if camBase == 0 then return end
        local b = entity(camBase)
        if not isValid(b) then return end
        local fwd = ang:getForward()
        if view == "cab" then
            local eye = b:localToWorld(modelPoint(SightEye))
            sendAim(eye, trace.line(eye + fwd * (8 * Scale), eye + fwd * AimDistance, seen).HitPos)
            camO, camA = eye, ang
            return {origin = eye, angles = ang, drawviewer = false, znear = 1, fov = SightFov}
        end
        camDist = camDist + (camWant - camDist) * math.min(1, timer.frametime() * 10)
        local pivot = b:getPos() + Vector(0, 0, CamHeight)
        local eye = pivot - fwd * camDist
        local tr = trace.line(pivot, eye, seen)
        if tr.Hit then eye = tr.HitPos + fwd * 10 end
        sendAim(pivot, trace.line(pivot, pivot + fwd * AimDistance, seen).HitPos)
        camO, camA = eye, ang
        return {origin = eye, angles = ang, drawviewer = true}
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

    local HOT, EMBER = Color(255, 220, 170), Color(255, 110, 40)

    hook.add("postdrawtranslucentrenderables", "rs_weapon", function(depth, sky)
        if sky then return end
        camR = render.getAngles():getRight()
        camU = render.getAngles():getUp()
        local t = timer.curtime()
        local g = Vector(0, 0, -ShellGravity * Scale)
        for id, sh in pairs(shells) do
            local age = t - sh.t0
            if age > ShellLife then
                shells[id] = nil
            else
                local head = sh.p0 + sh.vel * age + g * (0.5 * age * age)
                local dir = (sh.vel + g * age):getNormalized()
                local small = sh.kind == 3
                local len = math.min(TracerLength * Scale * (small and 0.6 or 1), (head - sh.p0):getLength())
                local wide = TracerWidth * (small and 0.4 or 1)
                beam(head - dir * len, head, wide, TracerColor)
                if not small then sprite(head, wide * 3, TracerColor) end
            end
        end
        for i = #fx, 1, -1 do
            local f = fx[i]
            local age = (t - f.t0) / f.dur
            if age >= 1 then
                table.remove(fx, i)
            elseif busy() then
                -- over the processing budget, left out this frame
            elseif f.kind == "puff" then
                sprite(f.pos + Vector(0, 0, age * 40), 70 + age * 130, Color(150, 145, 140, 200 * (1 - age)), "particle/particle_smokegrenade")
            elseif f.kind == "flash" then
                local fade = 1 - age
                local fs = FlashSize * (f.size or 1)
                sprite(f.pos, fs * (0.7 + age), faded(HOT, fade))
                beam(f.pos, f.pos + f.dir * fs * (0.9 + age), fs * 0.4, faded(EMBER, fade), "sprites/light_glow02_add")
            elseif f.kind == "boom" then
                local fade = 1 - age
                sprite(f.pos, ImpactSize * (0.6 + age), faded(HOT, fade * fade))
                sprite(f.pos, ImpactSize * (1.0 + age), faded(EMBER, fade))
                for j = 1, 8 do
                    local th, ph = noise(f.seed, j) * math.pi * 2, noise(f.seed, j + 20) * math.pi * 0.5
                    local d = (Vector(math.cos(th) * math.cos(ph), math.sin(th) * math.cos(ph), math.sin(ph) * 0.8) + f.normal):getNormalized()
                    beam(f.pos + d * ImpactSize * age * 0.8, f.pos + d * ImpactSize * (0.2 + age * 1.2), 12, faded(EMBER, fade))
                end
            else
                local fade = (1 - age) * math.min(1, age * 8)
                local size = ImpactSize * f.size
                for j = 1, 3 do
                    local off = camR * ((noise(f.seed, j) - 0.5) * size * (0.4 + age)) + camU * ((noise(f.seed, j + 9) * 0.5 + age * 0.6) * size * 0.7)
                    sprite(f.pos + off, size * (0.4 + age * 0.7), Color(90, 85, 80, 255 * fade), "particle/particle_smokegrenade")
                end
            end
        end
    end)
end

-- driving, suspension, turret, gun and targeting
if SERVER then
    local base, seat, driver, mate, gunner     -- mate is the seat beside the driver
    -- whoever has the weapons: the gunner if there is one, otherwise the driver
    local function operator() return gunner or driver end
    local engaged = false
    local tur, sec = {}, {}
    for i = 1, 3 do tur[i] = {yaw = 0, pitch = 0, ready = 0, on = false, mark = Vector()} end
    for i = 1, 4 do sec[i] = {yaw = 90 * SEC[i].side, pitch = 0, on = false} end
    local sideAt, sideNext, sideTurn = 0, 0, 0
    local steerNow = 0
    local shells, shellId = {}, 0
    local said = {}
    local aimAt, aimEye
    local keyAt, bumpAt = 0, 0
    local pick, locked, nextTarget = nil, false, 0
    local drive = {speed = 0, turn = 0, power = false, ground = false}

    local function say(key, msg)
        if said[key] then return end
        said[key] = true
        print("Strife Rollship: " .. msg)
    end

    local function pickPoint()
        if not pick then return end
        if pick.ent then
            if not isValid(pick.ent) then return end
            return pick.ent:obbCenterW()
        end
        return pick.pos
    end

    -- where to aim so a shot at this speed (in meters per second) meets a locked target that keeps moving. grav is the shot's drop in meters per second squared, 0 where the aiming already allows for it
    local function leadTo(from, at, speed, grav)
        if not (locked and pick and pick.ent and isValid(pick.ent)) then return at end
        local tv = Vector()
        if LeadTarget then pcall(function() tv = pick.ent:getVelocity() end) end
        local v = math.max(speed, 1) * Scale
        local p = at
        for _ = 1, 4 do
            local t = (p - from):getLength() / v
            p = at + tv * t
            if grav > 0 then p = p + Vector(0, 0, 0.5 * grav * Scale * t * t) end
        end
        return p
    end

    -- tells the person with the weapons what is marked. It is only sent when it changes, the client follows a marked prop by itself
    local function sendTarget()
        local who = operator()
        if not who then return end
        local at = pickPoint()
        net.start("rs_target")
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

    local function target(e)
        return e ~= base and e ~= seat and e ~= mate and e ~= driver and e ~= gunner
    end

    local function selectAim()
        if not aimAt then return end
        local tr = trace.line(aimEye, aimEye + (aimAt - aimEye) * 1.05, target)
        if not tr.Hit or tr.HitSky then
            pick, locked = nil, false
        elseif isValid(tr.Entity) then
            pick = {ent = tr.Entity, name = nameOf(tr.Entity)}
        else
            pick = {pos = tr.HitPos, name = "ground"}
        end
    end

    local function cyclePlayers()
        local list = {}
        pcall(function()
            for _, e in ipairs(find.allPlayers()) do
                if e ~= driver and e ~= gunner and e:getHealth() > 0 then list[#list + 1] = e end
            end
            if CycleNPCs then
                for _, e in ipairs(find.byClass("npc_*")) do
                    if e:getHealth() > 0 then list[#list + 1] = e end
                end
            end
        end)
        if #list == 0 then say("nobody" .. math.floor(timer.curtime()), "nobody else to select.") return end
        table.sort(list, function(a, b) return a:entIndex() < b:entIndex() end)
        local after = pick and isValid(pick.ent) and pick.ent:entIndex() or -1
        local nextOne = list[1]
        for _, e in ipairs(list) do
            if e:entIndex() > after then nextOne = e break end
        end
        pick, locked = {ent = nextOne, name = nameOf(nextOne)}, true
    end

    local function sound(msg)
        net.start(msg)
        net.writeVector(base:getPos())
        net.send()
    end

    -- the pilot's client found what the crosshair is on and sent it. Marking the same prop again lets go of it
    net.receive("rs_mark", function(_, ply)
        local idx, pt = net.readUInt(16), net.readVector()
        if ply ~= operator() or not isValid(base) then return end
        local e = idx > 0 and entity(idx) or nil
        local far = AimDistance * 1.5
        if e and isValid(e) and e ~= base and e ~= seat and e ~= mate and e ~= driver and e ~= gunner and e:getPos():getDistance(base:getPos()) < far then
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

    net.receive("rs_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if not isValid(base) then return end
        -- targeting belongs to whoever has the weapons, the horn to the driver
        if code == 3 or code == 4 or code == 5 then
            if ply ~= operator() then return end
        elseif ply ~= (driver or gunner) then
            return
        end
        if code == 1 then
            if t - keyAt < 0.15 then return end
            keyAt = t
            sound("rs_horn")
            return
        end
        if code == 3 then selectAim()
        elseif code == 4 then cyclePlayers()
        elseif code == 5 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

    net.receive("rs_aim", function(_, ply)
        if ply ~= operator() then return end
        aimEye, aimAt = net.readVector(), net.readVector()
    end)

    local function solid(e)
        return e ~= base and e ~= seat and e ~= mate and not e:isPlayer()
    end

    local function ground(from, down, above)
        local mask = MASK.SOLID
        local tr = trace.line(from + Vector(0, 0, above or (StepHeight + 0.5) * Scale), from - Vector(0, 0, down), solid, mask)
        if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
    end

    -- how high the middle of the truck sits and which way it leans, from the four wheels
    local function footing(pos, fwd)
        local low = math.max(0.1, StepHeight - 1.5) * Scale
        -- ground below a point of the truck, and how high the middle must be for that point to clear it
        local function under(x, y, z)
            local at = base:localToWorld(modelPoint(Vector(x, y, z or BOTTOM)))
            -- look from just above the tallest step, so bridges and roofs overhead are never seen as ground
            local from = Vector(at.x, at.y, base:localToWorld(modelPoint(Vector(x, y, 0))).z)
            local gz = ground(from, SuspensionReach * Scale, low)
            if not gz then
                -- only look higher when a hillside is in the way
                local face = trace.line(Vector(pos.x, pos.y, from.z + low), from + Vector(0, 0, low), solid, MASK.SOLID)
                if face.Hit and not face.StartSolid and face.HitNormal.z >= math.cos(math.rad(MaxClimb)) then
                    gz = ground(from, SuspensionReach * Scale, (StepHeight + 0.5 + math.abs(x) * 0.8) * Scale)
                end
            end
            if gz then return gz, gz - (at.z - pos.z) end
        end
        local hit, sum, n, need, top = {}, 0, 0, 0, -1000000
        for _, k in ipairs(ORDER) do
            local w = WHEELS[k]
            local gz, high = under(w[1], w[2] * TRACK)
            hit[k] = gz
            if gz then
                sum, n, need, top = sum + gz, n + 1, need + high, math.max(top, high)
                -- the outer edge of the tyre meets a rising slope first
                local _, edge = under(w[1] + (w[1] > 0 and 1.8 or -1.8), w[2] * TRACK, BOTTOM + 0.9)
                if edge then top = math.max(top, edge) end
            end
        end
        if n == 0 then return end
        local mean = sum / n
        local function pair(a, b)
            local x, y = hit[a], hit[b]
            if x and y then return (x + y) / 2 end
            return x or y or mean
        end
        local front, rear = pair("FL", "FR"), pair("RL", "RR")
        local left, right = pair("FL", "RL"), pair("FR", "RR")
        local slope = (front - rear) / (WHEELBASE * Scale)
        local pitch, roll = slope, (left - right) / (2 * TRACK * Scale)
        -- sit on the average of the wheels, but never let one sink further than it can fold up
        local height = math.max(need / n, top - 0.25 * Scale)
        -- the bumper feels ahead of itself and lifts before the wheels reach a step
        local speed = base:getVelocity():dot(fwd) / Scale
        if speed > 0.5 then
            local x = 7 + speed * LookAhead
            local gz = under(x, 0)
            if gz then pitch = math.max(pitch, (gz - rear) / ((x + 4) * Scale)) end
        end
        for _, x in ipairs({-9, -4, 0, 4, 9}) do
            local _, high = under(x, 0, -2.1)
            if high then height = math.max(height, high) end
        end
        local lim = math.tan(math.rad(MaxTilt))
        return height, math.clamp(pitch, -lim, lim), math.clamp(roll, -lim, lim), n >= 2, math.clamp(slope, -lim, lim)
    end

    -- the seats stay hidden in the top; getting out puts you on the ground beside the ship
    local function setDown(who, wait)
        if isValid(who) then
            pcall(function() local at = base:localToWorld(modelPoint(Vector(wait.x, ExitSide, 0)))
                who:setPos(trace.line(at, at - Vector(0, 0, 12 * Scale), solid, MASK.SOLID).HitPos + Vector(0, 0, 5)) end)
        end
    end

    local function build()
        local yaw = owner():getEyeAngles().y
        local at = chip():getPos() + Vector(0, 0, (RideHeight - BOTTOM - ModelOffset.z) * Scale + 5)
        local ang = Angle(0, yaw + 90 - FrontYaw, 0)
        base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
        seat = prop.createSeat(base:localToWorld(modelPoint(SeatPos)), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        mate = prop.createSeat(base:localToWorld(modelPoint(GunnerPos)), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        mate:setParent(base)
        base:setMass(1000)
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        pcall(function() base:enableDrag(false) end)
        pcall(function() base:setBuoyancyRatio(0) end)
        say("built", "built. The seats are in the top between the two upper guns, press E there. Front one drives, rear one guns.")
    end

    local leanP, leanR = 0, 0
    local function physics(dt)
        local pos, v = base:getPos(), base:getVelocity()
        local nose = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local fwd = Vector(nose.x, nose.y, 0)
        if fwd:getLength() < 0.05 then fwd = Vector(1, 0, 0) end
        fwd = fwd:getNormalized()
        local up = Vector(0, 0, 1)
        local left = up:cross(fwd)

        local thr, turn, brake = 0, 0, false
        if driver then
            if driver:keyDown(IN_KEY.FORWARD) then thr = thr + 1 end
            if driver:keyDown(IN_KEY.BACK) then thr = thr - 1 end
            if driver:keyDown(IN_KEY.MOVELEFT) then turn = turn + 1 end
            if driver:keyDown(IN_KEY.MOVERIGHT) then turn = turn - 1 end
            brake = driver:keyDown(IN_KEY.JUMP)
        end

        local g = -physenv.getGravity().z
        local height, pitch, roll, wheelsDown, slope = footing(pos, fwd)
        local hang = g * (1 - AirGravity)
        local lift, onGround = hang, false
        if height then
            local gap = height + (RideHeight - ModelOffset.z) * Scale - pos.z
            onGround = gap > -1.5 * Scale
            if onGround then
                -- damping is measured against how fast the ground is rising, so hills don't drag the hull into them
                local rise = v:dot(fwd) * slope + v:dot(left) * roll
                lift = math.clamp(g + SpringStrength * gap - SpringDamp * (v.z - rise), hang, g * (1 + SpringLift))
                if rise > v.z then
                    lift = lift + (rise - v.z) * ClimbAssist
                elseif gap < 0 then
                    lift = math.max(-0.5 * g, lift - (v.z - rise) * CrestHold)
                end
                local sunk = gap - 0.2 * Scale
                if sunk > 0 then lift = math.max(lift, math.min(g * 8, g + (rise + sunk * 6 - v.z) * 15)) end
            end
        end

        local vf, vs = v:dot(fwd), v:dot(left)
        local top = MaxSpeedKph / 3.6 * Scale / math.sqrt(1 + (slope or 0) ^ 2)
        local af
        if brake or not driver then
            af = math.clamp(-vf / dt, -Brake * Scale, Brake * Scale)
        elseif thr ~= 0 then
            local want = thr > 0 and top or -top * ReverseFrac
            local rate = Accel
            if want * vf < 0 or math.abs(vf) > math.abs(want) then rate = Brake end
            rate = rate * Scale
            af = math.clamp((want - vf) / dt, -rate, rate)
        else
            af = -vf * CoastDrag
        end
        local as = -vs * SideGrip
        if not onGround then af, as = 0, 0
        elseif not wheelsDown then af = 0 end
        local push = fwd * af + left * as + up * lift

        -- tracks: it turns on the spot, a bit slower at speed
        local ease = 1 - TurnSlowAtSpeed * math.min(1, math.abs(vf) / math.max(1, top))
        steerNow = steerNow + math.clamp(turn * TurnRate * ease - steerNow, -TurnAccel * dt, TurnAccel * dt)
        local turnRate = steerNow
        if not onGround then turnRate = base:getAngleVelocity().z end
        -- walls: look from the keel out to the edge of the hull and cancel any movement into what is there
        local hitSpeed, keep = 0, v
        for _, p in ipairs(PROBES) do
            local from = base:localToWorld(modelPoint(Vector(p[3], 0, StepHeight + BOTTOM)))
            local to = base:localToWorld(modelPoint(Vector(p[1], p[2], StepHeight + BOTTOM)))
            local tr = trace.line(from, to, solid, MASK.SOLID)
            if tr.Hit and not tr.StartSolid and math.abs(tr.HitNormal.z) < math.cos(math.rad(MaxClimb)) then
                local n = Vector(tr.HitNormal.x, tr.HitNormal.y, 0):getNormalized()
                local deep = (to - tr.HitPos):getLength() / Scale
                local swing = -(up:cross(to - pos) * math.rad(turnRate)):dot(n)
                local into = -keep:dot(n)
                if into > 0 then
                    push = push + n * (into / dt)
                    keep = keep + n * into
                    hitSpeed = math.max(hitSpeed, into)
                end
                local need = swing - keep:dot(n)
                if swing > 0 and need > 0 then
                    local add = math.min(need, WallPush * Scale * dt)
                    push = push + n * (add / dt)
                    keep = keep + n * add
                end
                if swing > 0 and deep > WallGive then turnRate = 0 end
                push = push + n * math.min(8, deep * 6) * Scale
            end
        end
        local t = timer.curtime()
        if hitSpeed > 3 * Scale and t - bumpAt > 0.6 then
            bumpAt = t
            sound("rs_bump")
        end
        base:applyForceCenter(push * (base:getMass() * dt))

        local want = up
        -- in the air it keeps its attitude and only slowly levels
        if not onGround and base:getUp().z > math.cos(math.rad(TiltLimit)) then want = (base:getUp() + up * 0.35):getNormalized() end
        if onGround and height then
            local side = vf * math.rad(base:getAngleVelocity().z) / math.max(g, 1)
            leanP = leanP + (math.clamp(af / math.max(g, 1), -1, 1) * LeanDrive - leanP) * math.min(1, dt * 4)
            leanR = leanR + (math.clamp(side, -1, 1) * LeanTurn - leanR) * math.min(1, dt * 3)
            pitch = pitch * TiltFactor + math.tan(math.rad(leanP))
            roll = roll * TiltFactor + math.tan(math.rad(leanR))
            local size, cap = math.sqrt(pitch * pitch + roll * roll), math.tan(math.rad(TiltLimit))
            if size > cap then pitch, roll = pitch * cap / size, roll * cap / size end
            want = (up - fwd * pitch - left * roll):getNormalized()
        end
        local bu, bf, bl = base:getUp(), base:getForward(), -base:getRight()
        local axis = bu:cross(want)
        local s = axis:getLength()
        local ang = math.deg(math.atan2(s, bu:dot(want)))
        local av = Vector()
        if s > 0.001 then
            axis = axis / s
            av = Vector(axis:dot(bf), axis:dot(bl), 0) * math.min(90, ang * Uprighting * (bu.z < math.cos(math.rad(TiltLimit + 8)) and 3 or 1))
        elseif ang > 90 then
            av = Vector(90, 0, 0)
        end
        av.z = turnRate
        local cur = base:getAngleVelocity()
        local change = (av - cur) * math.min(1, dt * TurnResponse)
        base:addAngleVelocity(change)

        drive.speed = vf / Scale
        drive.turn = cur.z
        drive.power = driver ~= nil and (thr ~= 0 or turn ~= 0)
        drive.ground = onGround
    end

    -- vehicle-frame direction (forward, left, up) to a world direction
    local function worldDir(d)
        return base:localToWorld(yawRot(d, FrontYaw)) - base:getPos()
    end

    -- the angle that drops a shell on a point, the flatter of the two ways of getting there
    local function arc(from, to, speed)
        local v, g = speed * Scale, ShellGravity * Scale
        local flat = Vector(to.x - from.x, to.y - from.y, 0)
        local x, y = flat:getLength(), to.z - from.z
        if x < 1 then return (to - from):getNormalized() end
        local root = v ^ 4 - g * (g * x * x + 2 * y * v * v)
        local el = root >= 0 and math.atan2(v * v - math.sqrt(root), g * x) or math.rad(45)
        return flat:getNormalized() * math.cos(el) + Vector(0, 0, math.sin(el))
    end

    -- where a cannon shell fired right now would come down
    local function landing(from, dir)
        local p, v, g = from, dir * (ShellSpeed * Scale), Vector(0, 0, -ShellGravity * Scale)
        for i = 1, 30 do
            local to = p + v * 0.2 + g * 0.02
            local tr = trace.line(p, to, target)
            if tr.Hit then return tr.HitPos end
            p, v = to, v + g * 0.2
        end
        return p
    end

    -- yaw and pitch that point from a world position at another, in the ship's own frame
    local function angles(from, at, speed)
        local dir = arc(from, at, speed)
        local l = yawRot(base:worldToLocal(base:getPos() + dir), -FrontYaw)
        return math.deg(math.atan2(l.y, l.x)), -math.deg(math.asin(math.clamp(l.z, -1, 1)))
    end

    local function turn(from, to, step) return (from + math.clamp((to - from + 180) % 360 - 180, -step, step) + 180) % 360 - 180 end

    local function muzzleOf(i, extra)
        local u, d = tur[i], TUR[i]
        local p = math.rad(u.pitch)
        local len = d.len + (extra or 0)
        return base:localToWorld(modelPoint(d.at + yawRot(d.gun + Vector(math.cos(p) * len, 0, -math.sin(p) * len), u.yaw)))
    end

    local function shoot(kind, gun, muzzle, dir, speed, who)
        local vel = dir * (speed * Scale)
        shellId = (shellId + 1) % 65536
        shells[shellId] = {pos = muzzle, vel = vel, born = timer.curtime(), by = who, kind = kind}
        net.start("rs_fire")
        net.writeUInt(kind, 2)
        net.writeUInt(shellId, 16)
        net.writeUInt(gun, 3)
        net.writeVector(muzzle)
        net.writeVector(vel)
        net.send()
    end

    local function scatter(dir, deg)
        if deg <= 0 then return dir end
        local a = dir:getAngle()
        return Angle(a.p + (math.random() * 2 - 1) * deg, a.y + (math.random() * 2 - 1) * deg, 0):getForward()
    end

    local function aim(dt)
        local who = operator()
        local at = who and ((locked and pickPoint()) or aimAt)
        local t = timer.curtime()
        local fire = who and who:keyDown(FireKey)
        for i, u in ipairs(tur) do
            local wantYaw, wantPitch, reach = 0, 0, false
            if at then
                local from = base:localToWorld(modelPoint(TUR[i].at + yawRot(TUR[i].gun, u.yaw)))
                local y, p = angles(from, leadTo(from, at, ShellSpeed, 0), ShellSpeed)
                local most = (i == 1 and NoseArc) or (i == 2 and MiddleArc) or 180
                local cy = math.clamp(y, -most, most)
                local cp = math.clamp(p, -GunUp, GunDown)
                wantYaw, wantPitch = cy, cp
                reach = math.abs(cy - y) < 1 and math.abs(cp - p) < 1
            end
            local step = TurretSpeed * dt
            -- the nose turret never swings round through its blind side
            u.yaw = i < 3 and (u.yaw + math.clamp(wantYaw - u.yaw, -step, step)) or turn(u.yaw, wantYaw, step)
            u.pitch = u.pitch + math.clamp(wantPitch - u.pitch, -step, step)
            u.blocked = inWay(i, u.yaw, u.pitch)
            u.on = reach and not u.blocked and math.abs((wantYaw - u.yaw + 180) % 360 - 180) < 4 and math.abs(wantPitch - u.pitch) < 4
            if fire and u.on and t >= u.ready then
                u.ready = t + (i == 1 and NoseReload or DomeReload)
                local muzzle = muzzleOf(i)
                local dir = scatter(worldDir(Angle(u.pitch, u.yaw, 0):getForward()), ShellSpread)
                shoot(i == 1 and 1 or 2, i, muzzle, dir, ShellSpeed, who)
                if Recoil > 0 and not base:isFrozen() then base:applyForceCenter(dir * (-Recoil * base:getMass())) end
            end
        end

        -- side guns follow the aim while it is on their side
        sideAt = 0
        local live = {}
        for i, s in ipairs(sec) do
            local rest, wantYaw, wantPitch = 90 * SEC[i].side, 90 * SEC[i].side, 0
            s.on = false
            if at then
                local from = base:localToWorld(modelPoint(SEC[i].at))
                local y, p = angles(from, leadTo(from, at, SideSpeed, 0), SideSpeed)
                local off = y * SEC[i].side
                if off > SideArcFrom and off < SideArcTo and p > -SideUp and p < SideDown then
                    wantYaw, wantPitch = y, p
                    sideAt = SEC[i].side
                end
            end
            local step = SideTurnSpeed * dt
            s.yaw = turn(s.yaw, wantYaw, step)
            s.pitch = s.pitch + math.clamp(wantPitch - s.pitch, -step, step)
            if wantYaw ~= rest and math.abs((wantYaw - s.yaw + 180) % 360 - 180) < 4 then live[#live + 1] = i end
        end
        if #live > 0 and who:keyDown(SideKey) and t >= sideNext then
            sideNext = t + SideInterval
            sideTurn = sideTurn % #live + 1
            local i = live[sideTurn]
            local s = sec[i]
            local f = Angle(s.pitch, s.yaw, 0):getForward()
            local muzzle = base:localToWorld(modelPoint(SEC[i].at + f * 0.6))
            shoot(3, i, muzzle, scatter(worldDir(f), SideSpread), SideSpeed, who)
        end
    end

    local function hurt(tr, dir, kind)
        local damage = kind == 3 and SideDamage or DirectDamage
        local ok = pcall(game.bulletDamage, tr.HitPos - dir * 8, dir, damage, 1, 60, 32, Vector(), 0, base)
        if not ok then say("bullet", "no permission to damage what the shell hits (game.bulletDamage).") end
        if kind ~= 3 and BlastDamage > 0 then
            ok = pcall(game.blastDamage, tr.HitPos + tr.HitNormal * 8, BlastRadius * Scale, BlastDamage)
            if not ok then say("blast", "no permission for explosion damage (game.blastDamage).") end
        end
    end

    -- every shell flies a little further each tick and is traced along the way, so it can't skip through things
    local function fly(dt)
        local t = timer.curtime()
        local g = Vector(0, 0, -ShellGravity * Scale)
        for id, sh in pairs(shells) do
            if t - sh.born > ShellLife then
                shells[id] = nil
            else
                local to = sh.pos + sh.vel * dt + g * (0.5 * dt * dt)
                local tr = trace.line(sh.pos, to, function(e) return e ~= base and e ~= seat and e ~= mate and e ~= sh.by and e ~= driver and e ~= gunner end, MASK.SHOT)
                if tr.Hit then
                    shells[id] = nil
                    if not tr.HitSky then
                        hurt(tr, sh.vel:getNormalized(), sh.kind)
                        net.start("rs_hit")
                        net.writeUInt(sh.kind, 2)
                        net.writeUInt(id, 16)
                        net.writeVector(tr.HitPos)
                        net.writeVector(tr.HitNormal)
                        net.send()
                    end
                else
                    sh.pos = to
                    sh.vel = sh.vel + g * dt
                end
            end
        end
    end

    local nextSend, nextLand, landAt = 0, 0, 0
    hook.add("tick", "rs_server", function()
        if not isValid(base) or not isValid(seat) or not isValid(mate) then
            if base or seat then
                say("gone", "the base was removed, respawn the chip to rebuild it.")
                return
            end
            build()
            return
        end
        local t, dt = timer.curtime(), game.getTickInterval()

        local d, g = seat:getDriver(), mate:getDriver()
        if not isValid(d) then d = nil end
        if not isValid(g) then g = nil end
        if d ~= driver or g ~= gunner then
            local oldDriver, oldGunner, had = driver, gunner, operator()
            driver, gunner = d, g
            local function leave(who, wait)
                if not who or who == d or who == g or not isValid(who) then return end
                net.start("rs_cam")
                net.writeUInt(0, 16)
                net.send(who)
                pcall(enableHud, who, false)
                timer.simple(0.1, function() if isValid(base) then setDown(who, wait) end end)
            end
            local function enter(who)
                if not who or who == oldDriver or who == oldGunner then return end
                engaged = true
                if base:isFrozen() then base:enableMotion(true) end
                pcall(enableHud, who, true)
                net.start("rs_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(who)
            end
            leave(oldDriver, SeatPos)
            leave(oldGunner, GunnerPos)
            
            
            enter(d)
            enter(g)
            if d ~= oldDriver then
                steerNow = 0
                if d then sound("rs_start") end
            end
            -- the weapons changed hands, so the old aim and target are dropped
            if operator() ~= had then
                aimAt, aimEye = nil, nil
                pick, locked = nil, false
                if isValid(had) then
                    net.start("rs_target")
                    net.writeBool(false)
                    net.send(had)
                end
            end
        end
        if engaged and not base:isFrozen() then physics(dt) end
        -- one turret's landing marker at a time, so the traces are spread out
        if operator() and t >= nextLand then
            nextLand = t + 0.07
            landAt = landAt % 3 + 1
            local u = tur[landAt]
            u.mark = landing(muzzleOf(landAt), worldDir(Angle(u.pitch, u.yaw, 0):getForward()))
        end
        aim(dt)
        fly(dt)
        if pick and t >= nextTarget then
            nextTarget = t + 0.1
            if pick.ent and not isValid(pick.ent) then
                pick, locked = nil, false
                sendTarget()
            end
        end

        if t >= nextSend then
            nextSend = math.max(nextSend + 1 / SendRate, t)
            net.start("rs_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(engaged)
            for i = 1, 3 do
                net.writeFloat(tur[i].yaw)
                net.writeFloat(tur[i].pitch)
            end
            for i = 1, 4 do
                net.writeFloat(sec[i].yaw)
                net.writeFloat(sec[i].pitch)
            end
            net.writeFloat(drive.speed)
            net.writeFloat(drive.turn)
            net.writeBool(drive.power)
            net.writeBool(drive.ground)
            net.writeUInt(driver and driver:entIndex() or 0, 16)
            net.writeUInt(gunner and gunner:entIndex() or 0, 16)
            if driver or gunner then
                for i = 1, 3 do
                    net.writeVector(tur[i].mark)
                    net.writeFloat(math.max(0, tur[i].ready - t))
                    net.writeBool(tur[i].on)
                    net.writeBool(tur[i].blocked or false)
                end
                net.writeUInt(sideAt + 1, 2)
            end
            net.send(nil, true)
        end
    end)
end

-- the body, tracks and engine sounds
if CLIENT then
    local S = {base = 0, speed = 0, turn = 0, tur = {}, sec = {}, guns = {}}
    for i = 1, 3 do S.tur[i], S.guns[i] = {0, 0}, {} end
    for i = 1, 4 do S.sec[i] = {90 * SEC[i].side, 0} end
    local base
    local holo, meshes = {}, {}
    local mats = {}
    local snd = {}
    local shownTur, shownSec = {{0, 0}, {0, 0}, {0, 0}}, {}
    for i = 1, 4 do shownSec[i] = {90 * SEC[i].side, 0} end
    local spin, phase, podLift, podTilt, trackSpeed = {0, 0}, {0, 0}, {0, 0}, {0, 0}, {0, 0}

    net.receive("rs_state", function()
        S.base = net.readUInt(16)
        S.powered = net.readBool()
        for i = 1, 3 do S.tur[i] = {net.readFloat(), net.readFloat()} end
        for i = 1, 4 do S.sec[i] = {net.readFloat(), net.readFloat()} end
        S.speed = net.readFloat()
        S.turn = net.readFloat()
        S.power = net.readBool()
        S.ground = net.readBool()
        local d, g = net.readUInt(16), net.readUInt(16)
        S.driver, S.gunner = d ~= 0 and d or nil, g ~= 0 and g or nil
        if d ~= 0 or g ~= 0 then
            for i = 1, 3 do
                local u = S.guns[i]
                u.mark, u.reload, u.on, u.blocked = net.readVector(), net.readFloat(), net.readBool(), net.readBool()
            end
            S.side = net.readUInt(2) - 1
        end
        local me = player():entIndex()
        RSGunner = S.gunner == me
        RSAlone = RSGunner and S.driver == nil
        RSArmed = RSGunner or (not S.gunner and S.driver == me)
    end)

    local function loadMaterials()
        for _, name in ipairs({"hull", "pods", "turrets", "misc"}) do
            local ok, err = pcall(function()
                local m = material.create("VertexLitGeneric")
                m:setTextureURL("$basetexture", TexURL[name], function(_, _, _, _, layout)
                    if layout then layout(0, 0, 1024, 1024) end
                end)
                mats[name] = m
            end)
            if not ok then print("Strife Rollship: texture error " .. tostring(err)) end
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
                pcall(setupPermissionRequest, {"http.get"}, "Strife Rollship downloads its model from GitHub.", true)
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

    -- one at a time, so none of them get dropped by the load limit
    local WANT = {
        {"horn", HornURL, "3d"}, {"start", StartURL, "3d"}, {"bump", BumpURL, "3d"},
        {"engine", EngineURL, "3d", true}, {"tracks", TracksURL, "3d", true}, {"ground", GroundURL, "3d", true},
    }
    local nextWant, loading = 1, false
    local function loadSounds()
        local w = WANT[nextWant]
        if not w or loading or not hasPermission("bass.loadURL", w[2]) then return end
        loading = true
        local flags = "3d mono noblock noplay"
        local ok = pcall(bass.loadURL, w[2], flags, function(s)
            loading = false
            nextWant = nextWant + 1
            if not s then return end
            snd[w[1]] = {s = s, on = false, vol = 0}
            pcall(s.pause, s)
            pcall(s.setFade, s, 700, SoundRange)
            if w[4] then pcall(s.setLooping, s, true) end
        end)
        if not ok then loading = false end
    end

    local function oneShot(msg, key, volume)
        net.receive(msg, function()
            local pos = net.readVector()
            local e = snd[key]
            if not e then return end
            pcall(function()
                e.s:setPos(pos)
                e.s:setVolume(volume())
                e.s:setTime(0)
                e.s:play()
            end)
        end)
    end
    oneShot("rs_horn", "horn", function() return HornVolume end)
    oneShot("rs_start", "start", function() return EngineVolume end)
    oneShot("rs_bump", "bump", function() return EngineVolume end)

    local function loop(key, pos, vol, rate)
        local e = snd[key]
        if not e then return end
        if vol > 0.005 then
            if not e.on then e.on = true; pcall(e.s.play, e.s) end
            pcall(function()
                e.s:setPos(pos)
                e.s:setVolume(vol)
                e.s:setPitch(math.clamp(rate, 0.1, 3))
            end)
        elseif e.on then
            e.on = false
            pcall(e.s.pause, e.s)
        end
    end

    local spool = 0
    local function engineSounds(pos, dt)
        if S.driver then
            local want = 0.3 + math.min(1, math.abs(S.speed) / 12) * 0.5 + (S.power and 0.2 or 0)
            spool = spool + (want - spool) * math.min(1, dt)
        else
            spool = math.max(0, spool - dt * 0.4)
        end
        loop("engine", pos, math.min(1, spool * 2) * EngineVolume, 0.55 + spool * 0.6)
        local run = math.max(math.abs(trackSpeed[1]), math.abs(trackSpeed[2]))
        loop("tracks", pos, math.clamp(run / 3, 0, 1) * TrackVolume, 0.7 + math.min(1, run / 14) * 0.5)
        local fast = S.ground and math.clamp(math.abs(S.speed) / 12, 0, 1) or 0
        loop("ground", pos, fast * GroundVolume, 0.8 + fast * 0.3)
    end

    local function removeAll()
        for _, h in pairs(holo) do if isValid(h) then h:remove() end end
        holo = {}
    end

    local function piece(parent, pos, ang)
        local h = hologram.create(parent:getPos(), parent:getAngles(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        h:setNoDraw(true)
        h:setParent(parent)
        h:setLocalPos(pos)
        h:setLocalAngles(ang)
        return h
    end

    -- every hologram, with the mesh it wears
    local wears = {}
    local function part(key, meshName, parent, pos, ang)
        holo[key] = piece(parent, pos, ang or Angle())
        wears[key] = meshName
    end

    local function makeHolos()
        wears = {}
        local face = Angle(0, FrontYaw, 0)
        part("hull", "hull", base, modelPoint(Vector()), face)
        part("mounts", "mounts", base, modelPoint(Vector()), face)
        for i = 1, 3 do
            local d = TUR[i]
            part("turret" .. i, i == 1 and "nturret" or "dturret", base, modelPoint(d.at), face)
            part("mantlet" .. i, "mantlet", base, modelPoint(d.at + d.gun), face)
            part("barrel" .. i, i == 1 and "nbarrel" or "dbarrel", base, modelPoint(d.at + d.gun), face)
        end
        for i = 1, 4 do part("mg" .. i, "mg", base, modelPoint(SEC[i].at), Angle(0, FrontYaw + 90 * SEC[i].side, 0)) end
        -- each pod carries its own wheels and links, so tipping the pod moves them all
        for n, side in ipairs({1, -1}) do
            part("pod" .. n, n == 1 and "pod" or "podr", base, modelPoint(Vector(0, POD_Y * side, POD_Z)), face)
            local pod = holo["pod" .. n]
            for i, x in ipairs(WHEEL_X) do part("wheel" .. n .. i, "wheel", pod, Vector(x, 0, -AXLE_DROP) * Scale, Angle(0, side == 1 and 0 or 180, 0)) end
            for i, l in ipairs(LINKS) do part("link" .. n .. "_" .. i, "link", pod, Vector(l[1], 0, -AXLE_DROP) * Scale, Angle(l[2], 0, 0)) end
        end
    end

    local applied = {}
    local function applyMeshes()
        for key, h in pairs(holo) do
            local m = meshes[wears[key]]
            local mat = m and mats[m.mat]
            if m and mat and applied[h] ~= m then
                applied[h] = m
                if key == "hull" then print("Strife Rollship: model showing.") end
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                h:setRenderBounds(Vector(-18, -8, -6) * Scale, Vector(18, 8, 7) * Scale)
                h:setNoDraw(false)
            end
        end
    end

    local function notSelf(e) return e ~= base and not e:isPlayer() end

    -- the ground under each track is felt in nine places, so a hump shorter than the pod pushes that stretch of tread in
    local SAMPLES, FIRST, GAP = 9, -5, 1.25
    local dent, moved, drawn = {{}, {}}, {true, true}, {}
    for n = 1, 2 do for i = 1, SAMPLES do dent[n][i] = 0 end end

    local function suspend(n, side, dt)
        local upright = math.max(0.5, base:getUp().z)
        local rise = {}
        for i = 1, SAMPLES do
            local at = base:localToWorld(modelPoint(Vector(FIRST + (i - 1) * GAP, POD_Y * side, BOTTOM)))
            local tr = trace.line(at + Vector(0, 0, 3 * Scale), at - Vector(0, 0, 3 * Scale), notSelf, MASK.SOLID)
            rise[i] = tr.Hit and (tr.HitPos.z - at.z) / Scale / upright or -3
        end
        local front, rear = math.clamp(rise[8], -PodDroop, PodTravel), math.clamp(rise[2], -PodDroop, PodTravel)
        local k = math.min(1, dt * 12)
        podLift[n] = podLift[n] + ((front + rear) / 2 - podLift[n]) * k
        podTilt[n] = podTilt[n] + (math.clamp(-math.deg(math.atan2(front - rear, 7.5)), -PodTip, PodTip) - podTilt[n]) * k
        holo["pod" .. n]:setLocalPos(modelPoint(Vector(0, POD_Y * side, POD_Z + podLift[n])))
        holo["pod" .. n]:setLocalAngles(Angle(podTilt[n], FrontYaw, 0))
        local slope = math.tan(math.rad(podTilt[n]))
        for i = 1, SAMPLES do
            local want = math.clamp(rise[i] - (podLift[n] - (FIRST + (i - 1) * GAP) * slope), -TreadSag, TreadGive)
            local step = (want - dent[n][i]) * math.min(1, dt * 15)
            if math.abs(step) > 0.003 then moved[n] = true end
            dent[n][i] = dent[n][i] + step
        end
    end

    -- how far the tread is pushed in at a place along the pod, and how steeply that changes there
    local function dentAt(n, x)
        local f = math.clamp((x - FIRST) / GAP, 0, SAMPLES - 1.001)
        local i = math.floor(f)
        local a, b = dent[n][i + 1], dent[n][i + 2]
        return a + (b - a) * (f - i), (b - a) / GAP
    end

    local count = #LINKS
    local function roll(n, side, dt)
        local v = S.speed - math.rad(S.turn) * POD_Y * side
        trackSpeed[n] = v
        local first = holo["link" .. n .. "_1"]
        local going = math.abs(v) >= 0.02
        if not (going or moved[n] or drawn[n] ~= first) then return end
        if going then
            spin[n] = (spin[n] + math.deg(v / WHEEL_RADIUS) * dt) % 360
            phase[n] = (phase[n] + v / LINK_STEP * dt) % count
        end
        if cpuAverage() > cpuMax() * 0.6 then return end
        moved[n], drawn[n] = false, first
        for i, x in ipairs(WHEEL_X) do
            local h = holo["wheel" .. n .. i]
            h:setLocalPos(Vector(x, 0, dentAt(n, x) - AXLE_DROP) * Scale)
            h:setLocalAngles(Angle(spin[n] * side, side == 1 and 0 or 180, 0))
        end
        local whole = math.floor(phase[n])
        local frac = phase[n] - whole
        for i = 1, count do
            local a = LINKS[(i - 1 + whole) % count + 1]
            local b = LINKS[(i + whole) % count + 1]
            local ang = a[2] + ((b[2] - a[2]) % 360) * frac
            local x = a[1] + (b[1] - a[1]) * frac
            local r = math.rad(ang)
            -- only the underside gives way, and its links tip to lie along the hump
            local under = math.max(0, -math.cos(r))
            local d, s = dentAt(n, x)
            local tip = ang - math.deg(math.atan(s)) * under
            local t = math.rad(tip)
            local h = holo["link" .. n .. "_" .. i]
            h:setLocalPos(Vector(x + 2 * (math.sin(r) - math.sin(t)), 0, 2 * (math.cos(r) - math.cos(t)) + d * under - AXLE_DROP) * Scale)
            h:setLocalAngles(Angle(tip, 0, 0))
        end
    end

    loadMaterials()

    hook.add("think", "rs_client", function()
        if builder then
            if cpuAverage() < cpuMax() * 0.3 then
                local ok, done = pcall(builder)
                if not ok then print("Strife Rollship: model error " .. tostring(done)); builder = nil
                elseif done == true then builder = nil end
            end
        elseif not meshes.hull then
            fetchMesh()
        end
        loadSounds()

        local e = S.base > 0 and entity(S.base) or nil
        if not isValid(e) then e = nil end
        if e ~= base then
            removeAll()
            applied = {}
            base = e
            if base then makeHolos() end
        end
        local dt = timer.frametime()
        if not base then
            for _, s in pairs(snd) do if s.on then s.on = false; pcall(s.s.pause, s.s) end end
            return
        end

        applyMeshes()

        local k = math.min(1, dt * 14)
        local t = timer.curtime()
        for i = 1, 3 do
            local d, s, c = TUR[i], shownTur[i], S.tur[i]
            s[1] = s[1] + ((c[1] - s[1] + 180) % 360 - 180) * k
            s[2] = s[2] + (c[2] - s[2]) * k
            local at = d.at + yawRot(d.gun, s[1])
            holo["turret" .. i]:setLocalAngles(Angle(0, FrontYaw + s[1], 0))
            holo["mantlet" .. i]:setLocalPos(modelPoint(at))
            holo["mantlet" .. i]:setLocalAngles(Angle(s[2], FrontYaw + s[1], 0))
            -- the barrel jumps back when it fires and creeps forward again
            local since = t - ((RSRecoil and RSRecoil[i]) or -10)
            local back = since < 1.2 and 0.45 * math.min(1, since * 20) * (1 - since / 1.2) or 0
            holo["barrel" .. i]:setLocalPos(modelPoint(at - Angle(s[2], s[1], 0):getForward() * back))
            holo["barrel" .. i]:setLocalAngles(Angle(s[2], FrontYaw + s[1], 0))
        end
        for i = 1, 4 do
            local s, c = shownSec[i], S.sec[i]
            s[1] = s[1] + ((c[1] - s[1] + 180) % 360 - 180) * k
            s[2] = s[2] + (c[2] - s[2]) * k
            holo["mg" .. i]:setLocalAngles(Angle(s[2], FrontYaw + s[1], 0))
        end
        for n, side in ipairs({1, -1}) do
            roll(n, side, dt)
            suspend(n, side, dt)
        end

        engineSounds(base:getPos(), dt)
    end)

    hook.add("drawhud", "rs_hud", function()
        local me = player():entIndex()
        if not ShowHud or (S.driver ~= me and S.gunner ~= me) or not isValid(base) then return end
        local w, h = render.getGameResolution()
        local cx, cy = w / 2, h / 2
        if RSArmed then
            render.setColor(Color(255, 150, 40, 220))
            render.drawLine(cx - 14, cy, cx - 5, cy)
            render.drawLine(cx + 5, cy, cx + 14, cy)
            render.drawLine(cx, cy - 14, cx, cy - 5)
            render.drawLine(cx, cy + 5, cx, cy + 14)
            render.setFont("Trebuchet18")
            for i = 1, 3 do
                local u = S.guns[i]
                local p = u.mark and u.mark:toScreen()
                if p and p.visible then
                    render.setColor(u.on and (u.reload or 0) <= 0 and Color(90, 255, 110, 230) or Color(255, 80, 60, 200))
                    render.drawCircle(p.x, p.y, 7 + i * 2)
                end
            end
        end
        render.setColor(Color(255, 150, 40, 230))
        render.setFont("Trebuchet24")
        local kph = math.abs(S.speed) * 3.6
        render.drawSimpleText(cx, h - 136, "Strife Rollship", 1)
        render.drawSimpleText(cx, h - 110, math.floor(kph + 0.5) .. " kph", 1)
        if not RSArmed then
            render.drawSimpleText(cx, h - 84, "GUNNER HAS THE WEAPONS", 1)
            return
        end
        local line = ""
        for i, name in ipairs({"NOSE", "FRONT", "REAR"}) do
            local u = S.guns[i]
            local state = (u.reload or 0) > 0 and string.format("%.1f", u.reload) or u.blocked and "BLOCKED" or u.on and "READY" or "no shot"
            line = line .. name .. " " .. state .. "     "
        end
        render.drawSimpleText(cx, h - 84, line, 1)
        render.drawSimpleText(cx, h - 58, "SIDE GUNS " .. (S.side == 1 and "LEFT" or S.side == -1 and "RIGHT" or "aim to either side"), 1)
    end)
end
