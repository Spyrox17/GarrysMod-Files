-- slavuicsnositorphysics_rev3_97172365
-- Slavuic Snositor Physics (Slavoico SSImG-80 from Zerahypt), by Zeke. Run by ZerahyptLoader-SlavuicSnositorPhysics, the settings live in the loader.
-- links to the model, textures and sounds
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/mesh_0f12702c.txt"
TexURL = {
    hull = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/hull_3fd766b1.png",
    launcher = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/launcher_9ee62de2.png",
    misc = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/misc_a9308ba8.png",
}
ShotURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/shot_16436fc2.wav"
HitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/hit_b327a5ac.wav"
HornURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/horn_aae36db5.wav"
BumpURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/bump_7b7e76f2.wav"
EngineURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/engine_702d2e8e.wav"
WheelURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/wheel_271d8b0e.wav"
GroundURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/ground_c532aa49.wav"
InsideMusic1URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/inside1_cb6a3183.ogg"
InsideMusic2URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/inside2_c38ba093.ogg"
OutsideMusic1URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/outside1_241a0adb.ogg"
OutsideMusic2URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/outside2_10ff6c3d.ogg"
StartURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/start_0edd2eae.wav"

-- places on the vehicle, in game meters: forward, left, up
-- x forward, y left of each wheel
local WHEELS = {FL = {2.5, 1}, FR = {2.5, -1}, RL = {-2.5, 1}, RR = {-2.5, -1}}
local ORDER = {"FL", "FR", "RL", "RR"}
local TRACK, AXLE_Y, AXLE_Z = 1.697, 0.32, -0.6
local WHEEL_RADIUS, BOTTOM = 0.88, -1.744
local STEER_AT = Vector(0.72, 0.65, 1.02)
local MUSIC_LENGTH = 171.598
-- places on the vehicle, in game meters: forward, left, up
local TURRET = Vector(-3.5, 0, 0.48)      -- launcher turntable
local GUN = Vector(0, 0, 0.7)             -- launcher hinge, measured from the turntable and turning with it
local TUBE_END = 1.15                     -- hinge to the front of the tubes
local TUBES = {}
for i = 0, 11 do TUBES[i + 1] = Vector(0, -1 + math.floor(i / 2) * 0.4, i % 2 == 0 and 0.919 or 0.519) end
local function yawRot(v, yaw)
    local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    return Vector(v.x * c - v.y * s, v.x * s + v.y * c, v.z)
end

-- holds fire while the launcher points within CabBlockSide of the nose and lower than CabBlockHeight
local function cabInWay(yaw, pitch)
    return CabBlock and math.abs((yaw + 180) % 360 - 180) < CabBlockSide and -pitch < CabBlockHeight
end

-- a point given in vehicle meters, as a position local to the baseplate
local function modelPoint(p)
    return yawRot(ModelOffset + p, FrontYaw) * Scale
end

-- camera, keys and the key list
if CLIENT then
    local shells, fx, mats, voices = {}, {}, {}, {shot = {}, hit = {}}
    local function busy() return cpuAverage() > cpuMax() * 0.55 end
    local function addFx(f)
        if #fx >= MaxEffects then table.remove(fx, 1) end
        fx[#fx + 1] = f
    end
    local camBase, camDist, camWant = 0, CamDist, CamDist
    local view, aimNow = "chase", nil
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
    timer.create("sn_sounds", 1, 0, function()
        if not hasPermission("bass.loadURL", ShotURL) then return end
        timer.remove("sn_sounds")
        loadVoices("shot", ShotURL, 4, function() loadVoices("hit", HitURL, 2) end)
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
        net.start("sn_mark")
        net.writeUInt(ent and ent:entIndex() or 0, 16)
        net.writeVector(ent and Vector() or pt or Vector())
        net.send()
    end


    hook.add("inputpressed", "sn_keys", function(button)
        if camBase == 0 then return end
        if button == SelectKey then markUnderCrosshair() return end
        local code = (button == HornKey and 1) or (button == CrawlKey and 3)
            or (button == CycleKey and 4) or (button == LockKey and 5) or (button == MusicKey and 2) or (button == RadioKey and 6)
        if not code then return end
        net.start("sn_key")
        net.writeUInt(code, 3)
        net.send()
    end)

    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "sn_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

    net.receive("sn_target", function()
        if not net.readBool() then tgt = nil return end
        tgt = {idx = net.readUInt(16), pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn from the marked prop itself every frame, so it sticks to something that moves, and shows through walls
    hook.add("drawhud", "sn_target", function()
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
        {"W / S", "drive"}, {"A / D", "steer"}, {"Space", "brake"}, {"Mouse", "aim"}, {"Left click", "fire rockets"},
        {"Scroll", "cabin / outside"}, {"P", "crawl mode"}, {"2", "radio"}, {"3", "remaster"}, {"Middle click", "lock / release target"},
        {"C", "next player"}, {"V", "guns follow target"}, {"1", "horn"}, {"E", "get out"},
    }
    local GUN_HELP = {
        {"Mouse", "aim"}, {"Left click", "fire rockets"}, {"Scroll", "cabin / outside"}, {"Middle click", "lock / release target"},
        {"C", "next player"}, {"V", "guns follow target"}, {"2", "radio"}, {"3", "remaster"}, {"E", "get out"},
    }
    local DRIVE_HELP = {
        {"W / S", "drive"}, {"A / D", "steer"}, {"Space", "brake"}, {"Scroll", "cabin / outside"},
        {"P", "crawl mode"}, {"2", "radio"}, {"3", "remaster"}, {"1", "horn"}, {"E", "get out"},
    }

    hook.add("drawhud", "sn_help", function()
        if not ShowKeys or camBase == 0 then return end
        local list = SNGunner and GUN_HELP or (SNArmed and KEYS_HELP or DRIVE_HELP)
        -- a passenger on their own has the horn too
        if SNAlone then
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

    net.receive("sn_fire", function()
        local id, pos, vel = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = {p0 = pos, vel = vel, t0 = t}
        addFx({kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.18})
        addFx({kind = "smoke", pos = pos, t0 = t, dur = SmokeTime, seed = id + 7, size = 0.5})
        SNShot = t
        local voice = play("shot", pos, ShotVolume)
        for _, other in pairs(shells) do
            if other.voice == voice then other.voice = nil end
        end
        shells[id].voice = voice
    end)

    net.receive("sn_hit", function()
        local id, pos, normal = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        local sh = shells[id]
        if sh and sh.voice then pcall(sh.voice.pause, sh.voice) end
        shells[id] = nil
        addFx({kind = "boom", pos = pos + normal * 20, normal = normal, t0 = t, dur = 0.7, seed = id})
        addFx({kind = "smoke", pos = pos + normal * 40, t0 = t, dur = SmokeTime, seed = id, size = 1})
        play("hit", pos, HitVolume)
    end)

    local aimSent = 0

    net.receive("sn_cam", function()
        camBase = net.readUInt(16)
        tgt = nil
        SNDriving = camBase ~= 0
        view, camWant, camDist, SNView = "chase", math.clamp(CamDist, CamMin, CamMax), math.clamp(CamDist, CamMin, CamMax), "chase"
    end)

    local function seen(e) return not (isValid(e) and (e:entIndex() == camBase or e:isPlayer() or e:getClass() == "prop_vehicle_prisoner_pod")) end

    -- wheel all the way in puts you in the cabin, back out follows the truck
    hook.add("mousewheeled", "sn_zoom", function(delta)
        if camBase == 0 then return end
        if view == "cab" then
            if delta < 0 then view, camWant, camDist = "chase", CamMin, CamMin end
        elseif delta > 0 and camWant <= CamMin then
            view = "cab"
        else
            camWant = math.clamp(camWant - delta * CamStep, CamMin, CamMax)
        end
        SNView = view
    end)

    local function sendAim(eye, point)
        aimNow = point
        local t = timer.curtime()
        if t - aimSent < 1 / SendRate then return end
        aimSent = t
        net.start("sn_aim")
        net.writeVector(eye)
        net.writeVector(point)
        net.send(nil, true)
    end

    hook.add("calcview", "sn_cam", function(pos, ang)
        if camBase == 0 then return end
        local b = entity(camBase)
        if not isValid(b) then return end
        local fwd = ang:getForward()
        if view == "cab" then
            local eye = b:localToWorld(modelPoint(SNGunner and Vector(CabEye.x, CabEye.y - SeatPos.y + GunnerPos.y, CabEye.z) or CabEye))
            sendAim(eye, trace.line(eye + fwd * (8 * Scale), eye + fwd * AimDistance, seen).HitPos)
            camO, camA = eye, ang
            return {origin = eye, angles = ang, drawviewer = false, znear = 1, fov = CabFov}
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

    hook.add("postdrawtranslucentrenderables", "sn_weapon", function(depth, sky)
        if sky then return end
        camR = render.getAngles():getRight()
        camU = render.getAngles():getUp()
        local t = timer.curtime()
        local g = Vector(0, 0, -RocketGravity * Scale)
        for id, sh in pairs(shells) do
            local age = t - sh.t0
            if age > RocketLife then
                shells[id] = nil
            else
                local head = sh.p0 + sh.vel * age + g * (0.5 * age * age)
                local dir = (sh.vel + g * age):getNormalized()
                local len = math.min(TracerLength * Scale, (head - sh.p0):getLength())
                if t >= (sh.puff or 0) and not busy() then
                    sh.puff = t + 0.12
                    addFx({kind = "puff", pos = head - dir * 60, t0 = t, dur = TrailTime})
                end
                if sh.voice then pcall(sh.voice.setPos, sh.voice, head) end
                beam(head - dir * len, head, TracerWidth, TracerColor)
                sprite(head, TracerWidth * 3, TracerColor)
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
                sprite(f.pos, FlashSize * (0.7 + age), faded(HOT, fade))
                beam(f.pos, f.pos + f.dir * FlashSize * (0.9 + age), FlashSize * 0.4, faded(EMBER, fade), "sprites/light_glow02_add")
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

-- driving and suspension
if SERVER then
    local base, seat, driver, mate, gunner     -- mate is the seat beside the driver
    -- whoever has the weapons: the gunner if there is one, otherwise the driver
    local function operator() return gunner or driver end
    local wheels = {}                         -- the wheel, arm and swivel props, filled in below
    local engaged = false
    local aimYaw, aimPitch, barrelHit = 0, 0, Vector()
    local tube, music, musicStart, steerNow = 0, 2, 0, 0
    local nextShot = 0
    local shells, shellId = {}, 0
    local said = {}
    local aimAt, aimEye
    local keyAt = 0
    local pick, locked, nextTarget = nil, false, 0
    local drive = {speed = 0, turn = 0, power = false, ground = false}

    local function say(key, msg)
        if said[key] then return end
        said[key] = true
        print("Snositor: " .. msg)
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
        net.start("sn_target")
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

    -- the truck's own parts are not targets and do not stop a shot
    local function target(e)
        if e == base or e == seat or e == mate or e == driver or e == gunner then return false end
        for _, w in pairs(wheels) do
            if e == w.e or e == w.arm or e == w.K then return false end
        end
        return true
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
    net.receive("sn_mark", function(_, ply)
        local idx, pt = net.readUInt(16), net.readVector()
        if ply ~= operator() or not isValid(base) then return end
        local e = idx > 0 and entity(idx) or nil
        local far = AimDistance * 1.5
        if e and isValid(e) and target(e) and e:getPos():getDistance(base:getPos()) < far then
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

    local crawl = false
    local crawlMaterials
    local function setCrawl(on)
        crawl = on
        if crawlMaterials then crawlMaterials(on) end
        net.start("sn_crawl")
        net.writeBool(on)
        net.send()
        print("Snositor: crawl mode " .. (on and "on" or "off"))
    end

    net.receive("sn_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if not isValid(base) then return end
        if code == 3 then
            if ply ~= driver then return end
            if t - keyAt < 0.3 then return end
            keyAt = t
            setCrawl(not crawl)
            return
        end
        -- targeting belongs to whoever has the weapons
        if code == 4 or code == 5 then
            if ply ~= operator() then return end
            if code == 4 then cyclePlayers() else locked = not locked and pickPoint() ~= nil end
            sendTarget()
            return
        end
        -- the horn belongs to the driver, music to either seat
        if code == 1 then
            if ply ~= (driver or gunner) then return end
        elseif ply ~= driver and ply ~= gunner then
            return
        end
        if code == 1 then
            if t - keyAt < 0.15 then return end
            keyAt = t
            sound("sn_horn")
            return
        end
        -- changing between the two carries straight on; turning it on from silence starts it over
        if code == 2 or code == 6 then
            local set = code == 2 and 1 or 2
            if music == 0 then musicStart = t end
            music = music ~= set and set or 0
        end
    end)

    net.receive("sn_aim", function(_, ply)
        if ply ~= operator() then return end
        aimEye, aimAt = net.readVector(), net.readVector()
    end)

    -- the seat stays in the cab; whoever gets out is set down beside the door, not inside the hull
    -- the seats stay in the cab; whoever gets out is set down beside their door, not inside the hull
    local function setDown(who, side)
        if isValid(who) then
            pcall(function() who:setPos(base:localToWorld(modelPoint(Vector(0.3, 3.4 * side, -0.4)))) end)
        end
    end

    local builtAt = 0
    LoadedBy, OwnerLoadedAt = {}, nil

    local function build()
        local yaw = owner():getEyeAngles().y
        local at = chip():getPos() + Vector(0, 0, (RideHeight - BOTTOM - ModelOffset.z) * Scale + 5)
        local ang = Angle(0, SpawnYaw - FrontYaw, 0)
        base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
        builtAt = timer.curtime()
        base:setMass(BodyMass)
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        pcall(function() base:enableDrag(false) end)
        pcall(function() base:setBuoyancyRatio(0) end)
        -- the plate, wheels and swivels pass through each other and only meet the world
        local okc, errc = pcall(base.setCollisionGroup, base, COLLISION_GROUP.DEBRIS)
        if Debug then print("Snositor: collision group " .. (okc and "set" or "FAILED " .. tostring(errc))) end
    end

    -- real wheels: four physical props hinged to the baseplate and turned to push the truck along
    local nWheels, wheelAt = 0, 0
    local function dbg(m) if Debug then print("Snositor: " .. m) end end
    local function makeWheel(k)
        local face = base:localToWorldAngles(Angle(0, FrontYaw, 0))
        local left = base:localToWorldVector(yawRot(Vector(0, 1, 0), FrontYaw))
        do
            local w = WHEELS[k]
            local e = prop.create(base:localToWorld(modelPoint(Vector(w[1], w[2] * TRACK, BOTTOM + 0.9))), face, WheelModel, true)
            -- the thin side of the wheel is its axle
            local size = e:obbSize()
            local axis, thin = 2, size.y
            if size.x < thin then axis, thin = 1, size.x end
            if size.z < thin then axis, thin = 3, size.z end
            local R = (size.x + size.y + size.z - thin) / 4
            local fix = axis == 1 and Angle(0, FrontYaw + 90, 0) or axis == 3 and Angle(0, FrontYaw, 90) or Angle(0, FrontYaw, 0)
            pcall(function() e:setAngles(base:localToWorldAngles(fix)) end)
            -- after this the prop has no thin side any more, so the axle was worked out first
            if WheelSphere then
                if WheelRadius > 0 then R = WheelRadius end
                local okS, errS = pcall(e.enableSphere, e, true, R)
                dbg("wheel " .. k .. " ball collision " .. (okS and string.format("on, radius %.1f", R) or "FAILED " .. tostring(errS)))
            end
            local cen = base:localToWorld(modelPoint(Vector(w[1], w[2] * TRACK, BOTTOM + R / Scale)))
            pcall(function() e:setPos(cen - (e:localToWorld(e:obbCenter()) - e:getPos())) end)
            e:setMass(WheelMass)
            pcall(e.setCollisionGroup, e, COLLISION_GROUP.DEBRIS)
            if not ShowWheelProps then e:setMaterial("models/effects/vol_light001") end
            local mat, grip = w[1] > 0 and FrontMaterial or RearMaterial, w[1] > 0 and FrontGrip or RearGrip
            if mat ~= "" then
                local okM, errM = pcall(function() e:setPhysMaterial(mat) end)
                dbg("wheel " .. k .. " material " .. mat .. (okM and " set" or " FAILED " .. tostring(errM)))
            end
            local okF, errF = pcall(function() e:setFriction(grip) end)
            local okG, got = pcall(function() return e:getFriction() end)
            local okP, gotM = pcall(function() return e:getPhysMaterial() end)
            dbg("wheel " .. k .. " grip " .. grip .. (okF and " set" or " FAILED " .. tostring(errF)) .. ", reads back " .. (okG and tostring(got) or "n/a") .. ", material reads " .. (okP and tostring(gotM) or "n/a"))
            pcall(e.enableDrag, e, false)
            -- a front wheel hinges to its swivel part, which is added next; a rear wheel hinges straight to the baseplate
            if w[1] <= 0 and not Suspension then
                local ok, err = pcall(constraint.axis, base, e, 0, 0, base:worldToLocal(cen), e:worldToLocal(cen + left * 40), 0, 0, 0, 0)
                if not ok then print("Snositor: wheel hinge failed: " .. tostring(err)) end
                pcall(constraint.nocollide, base, e, 0, 0)
                dbg("wheel " .. k .. " built, hinge " .. (ok and "ok" or "FAILED"))
            else
                dbg("wheel " .. k .. " built, waiting for its swivel")
            end
            wheels[k] = {
                e = e, R = R, w = 0, off = e:worldToLocalAngles(face), cen = cen, lat = left,
                A = axis == 1 and Vector(1, 0, 0) or axis == 3 and Vector(0, 0, 1) or Vector(0, 1, 0),
                P = axis == 2 and Vector(1, 0, 0) or axis == 1 and Vector(0, 1, 0) or Vector(1, 0, 0),
            }
            if k == "FL" then
                print(string.format("Snositor: wheel prop is %.1f x %.1f x %.1f, axle on %s, radius %.1f", size.x, size.y, size.z, axis == 1 and "X" or axis == 2 and "Y" or "Z", R))
            end
        end
    end

    -- the swing arm: hinged sideways to the baseplate, a little toward the middle of the truck. A rear wheel hinges straight onto it, a front wheel gets its swivel next
    local function makeArm(k)
        local d = wheels[k]
        local nose = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - base:getPos()
        local dir = nose:getNormalized() * (WHEELS[k][1] > 0 and -1 or 1)
        local pivot = d.cen + dir * SuspArm
        local arm = prop.create(d.cen, base:localToWorldAngles(Angle(0, FrontYaw, 0)), KnuckleModel, true)
        arm:setMass(KnuckleMass)
        pcall(arm.setCollisionGroup, arm, COLLISION_GROUP.DEBRIS)
        arm:setMaterial("models/effects/vol_light001")
        pcall(arm.enableDrag, arm, false)
        pcall(constraint.nocollide, base, arm, 0, 0)
        pcall(constraint.nocollide, arm, d.e, 0, 0)
        local ok, err = pcall(constraint.axis, base, arm, 0, 0, base:worldToLocal(pivot), arm:worldToLocal(pivot + d.lat * 40), 0, 0, 0, 0)
        if not ok then print("Snositor: swing arm hinge failed: " .. tostring(err)) end
        local ok2 = true
        if WHEELS[k][1] <= 0 then
            local err2
            ok2, err2 = pcall(constraint.axis, arm, d.e, 0, 0, arm:worldToLocal(d.cen), d.e:worldToLocal(d.cen + d.lat * 40), 0, 0, 0, 0)
            if not ok2 then print("Snositor: wheel hinge failed: " .. tostring(err2)) end
        end
        d.arm = arm
        d.z0 = base:worldToLocal(arm:getPos()).z
        dbg("arm " .. k .. " built, length " .. SuspArm .. ", arm hinge " .. (ok and "ok" or "FAILED") .. (WHEELS[k][1] <= 0 and (", wheel hinge " .. (ok2 and "ok" or "FAILED")) or ""))
    end

    -- the swivel under a front wheel: hinged upright to the baseplate, with the wheel hinged sideways on it
    local function makeKnuckle(k)
        local d = wheels[k]
        local kn = prop.create(d.cen, base:localToWorldAngles(Angle(0, FrontYaw, 0)), KnuckleModel, true)
        kn:setMass(KnuckleMass)
        pcall(kn.setCollisionGroup, kn, COLLISION_GROUP.DEBRIS)
        kn:setMaterial("models/effects/vol_light001")
        pcall(kn.enableDrag, kn, false)
        pcall(constraint.nocollide, base, kn, 0, 0)
        local mount = d.arm or base
        if d.arm then pcall(constraint.nocollide, d.arm, kn, 0, 0) end
        pcall(constraint.nocollide, kn, d.e, 0, 0)
        local ok, err = pcall(constraint.axis, mount, kn, 0, 0, mount:worldToLocal(d.cen), kn:worldToLocal(d.cen + base:getUp() * 40), 0, 0, 0, 0)
        if not ok then print("Snositor: steering hinge failed: " .. tostring(err)) end
        local upright = ok
        ok, err = pcall(constraint.axis, kn, d.e, 0, 0, kn:worldToLocal(d.cen), d.e:worldToLocal(d.cen + d.lat * 40), 0, 0, 0, 0)
        if not ok then print("Snositor: front wheel hinge failed: " .. tostring(err)) end
        d.K = kn
        dbg("swivel " .. k .. " built, upright hinge " .. (upright and "ok" or "FAILED") .. ", wheel hinge " .. (ok and "ok" or "FAILED"))
    end

    local STAGES = {}
    for _, k in ipairs(ORDER) do
        STAGES[#STAGES + 1] = {k, "wheel"}
        if Suspension then STAGES[#STAGES + 1] = {k, "arm"} end
        if WHEELS[k][1] > 0 then STAGES[#STAGES + 1] = {k, "knuckle"} end
    end

    local rememberPose
    local function summary()
        rememberPose()
        dbg(string.format("all parts built. base mass %.0f, scale %s", base:getMass(), tostring(Scale)))
        for _, k in ipairs(ORDER) do
            local w = wheels[k]
            if w and isValid(w.e) then
                dbg(string.format("%s wheel: mass %.0f, radius %.1f, centre %s from the baseplate, %s", k, w.e:getMass(), w.R, tostring(base:worldToLocal(w.cen)), w.K and isValid(w.K) and string.format("swivel mass %.0f", w.K:getMass()) or "no swivel"))
            else
                dbg(k .. " wheel MISSING")
            end
        end
    end

    local function makeSeats()
        summary()
        local ang = base:getAngles() + Angle(0, FrontYaw - 90, 0)
        seat = prop.createSeat(base:localToWorld(modelPoint(SeatPos)), ang, "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        mate = prop.createSeat(base:localToWorld(modelPoint(GunnerPos)), ang, "models/nova/airboat_seat.mdl", true)
        mate:setParent(base)
        say("built", "built. Press E on the driver's seat in the cab.")
    end

    net.receive("sn_loaded", function(_, ply)
        LoadedBy[ply:entIndex()] = true
        if ply == owner() then OwnerLoadedAt = OwnerLoadedAt or timer.curtime() end
    end)

    -- everyone has the model, or the wait for stragglers has run out
    local function everyoneLoaded()
        local t = timer.curtime()
        if t - builtAt > 240 or (OwnerLoadedAt and t - OwnerLoadedAt > SeatWait) then return true end
        for _, p in ipairs(find.allPlayers()) do
            if not p:isBot() and not LoadedBy[p:entIndex()] then return false end
        end
        return true
    end

    -- change the wheel material while driving: /grip rubber, /grip front gmod_ice, /grip rear metal
    local function setMaterial(k, name)
        local w = wheels[k]
        if not (w and isValid(w.e)) then return end
        local ok, err = pcall(function() w.e:setPhysMaterial(name) end)
        local okP, got = pcall(function() return w.e:getPhysMaterial() end)
        print("Snositor: wheel " .. k .. " material " .. name .. (ok and " set" or " FAILED " .. tostring(err)) .. ", reads " .. (okP and tostring(got) or "n/a"))
    end
    crawlMaterials = function(on)
        for _, k in ipairs(ORDER) do
            setMaterial(k, on and CrawlMaterial or (WHEELS[k][1] > 0 and FrontMaterial or RearMaterial))
        end
    end
    -- parts of the running gear, remembered once everything is built, so they can be put back where they belong
    local safeUntil, wasSafe = 0, false
    rememberPose = function()
        for _, k in ipairs(ORDER) do
            local w = wheels[k]
            if w then
                w.rest = {}
                for _, key in ipairs({"e", "arm", "K"}) do
                    local p = w[key]
                    if p and isValid(p) then w.rest[key] = {base:worldToLocal(p:getPos()), base:worldToLocalAngles(p:getAngles())} end
                end
            end
        end
    end
    local function anyHeld()
        local function held(p)
            if not (p and isValid(p)) then return false end
            local ok, r = pcall(p.isPlayerHolding, p)
            return ok and r == true
        end
        if held(base) then return true end
        for _, k in ipairs(ORDER) do
            local w = wheels[k]
            if w and (held(w.e) or held(w.arm) or held(w.K)) then return true end
        end
        return false
    end
    -- every part goes back to its place on the baseplate with no leftover speed, and the measuring starts over
    local function reseat()
        local bv = base:getVelocity()
        for _, k in ipairs(ORDER) do
            local w = wheels[k]
            if w and w.rest then
                for key, r in pairs(w.rest) do
                    local p = w[key]
                    if p and isValid(p) then
                        pcall(function()
                            p:setPos(base:localToWorld(r[1]))
                            p:setAngles(base:localToWorldAngles(r[2]))
                        end)
                        pcall(function() p:setVelocity(bv) end)
                        pcall(function() p:addAngleVelocity(-p:getAngleVelocity()) end)
                    end
                end
                w.prev, w.dprev, w.zprev, w.w = nil, nil, nil, 0
            end
        end
    end
    -- while held, or just after a crash put it back together, the running gear stops colliding with the world, so it can't be crushed or pushed under the map. It turns solid again only when there is clear space around every wheel
    local gearSolid, blockedSince = true, nil
    local function gearParts()
        local list = {}
        for _, k in ipairs(ORDER) do
            local w = wheels[k]
            if w then
                for _, key in ipairs({"e", "arm", "K"}) do
                    if w[key] and isValid(w[key]) then list[#list + 1] = w[key] end
                end
            end
        end
        return list
    end
    local reassert, reassertAt = 0, nil
    local function applySolid(on)
        local bad
        for _, p in ipairs(gearParts()) do
            local ok, err = pcall(p.setSolid, p, on)
            if not ok then bad = err end
            if on then
                -- switching solid back on can drop the collision group and leave the prop asleep, so both are set again
                pcall(p.setCollisionGroup, p, COLLISION_GROUP.DEBRIS)
                pcall(function() p:getPhysicsObject():wake() end)
            end
        end
        return bad
    end
    local function setGearSolid(on)
        if on == gearSolid then return end
        gearSolid = on
        local bad = applySolid(on)
        reassert = on and (timer.curtime() + 3) or 0
        if Debug then print("Snositor: wheels and arms " .. (on and "solid again" or "pass through the world while it is held or recovering") .. (bad and (", setSolid FAILED: " .. tostring(bad)) or "")) end
    end
    local function gearClear()
        local parts = gearParts()
        parts[#parts + 1] = base
        local mask = MASK.SOLID_BRUSHONLY or MASK.SOLID
        for _, k in ipairs(ORDER) do
            local w = wheels[k]
            if w and isValid(w.e) then
                local c = w.e:localToWorld(w.e:obbCenter())
                local r = w.R * 0.6
                local ok, tr = pcall(trace.hull, c, c, Vector(-r, -r, -r), Vector(r, r, r), parts, mask)
                if ok and tr and (tr.StartSolid or tr.Hit) then return false end
            end
        end
        return true
    end
    local SURF = {}
    pcall(function() for n, id in pairs(MAT) do SURF[id] = tostring(n):lower():gsub("^mat_", "") end end)
    local wheelPhysics
    local dbgAt = 0
    -- the wheels are turned toward the speed the keys ask for; the grip of the ground pushes the truck
    wheelPhysics = function(dt)
        local pos, v = base:getPos(), base:getVelocity()
        local nose = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local bf, bu = nose:getNormalized(), base:getUp()
        local fwd = Vector(nose.x, nose.y, 0)
        if fwd:getLength() < 0.05 then fwd = Vector(1, 0, 0) end
        fwd = fwd:getNormalized()
        local left = Vector(0, 0, 1):cross(fwd)

        local thr, turn, brake = 0, 0, false
        if driver then
            if driver:keyDown(IN_KEY.FORWARD) then thr = thr + 1 end
            if driver:keyDown(IN_KEY.BACK) then thr = thr - 1 end
            if driver:keyDown(IN_KEY.MOVELEFT) then turn = turn + 1 end
            if driver:keyDown(IN_KEY.MOVERIGHT) then turn = turn - 1 end
            brake = driver:keyDown(IN_KEY.JUMP)
        end
        if not SNCap then
            local ok, ps = pcall(physenv.getPerformanceSettings)
            SNCap = ok and type(ps) == "table" and tonumber(ps.MaxVelocity) or 4000
        end
        local top = math.min(MaxSpeedKph / 3.6 / 0.01905, SNCap * 0.97)
        local braking = brake or not driver
        local coast = not braking and thr == 0 and not (SpinTurn > 0 and turn ~= 0)
        local mass = base:getMass() + WheelMass * 4
        -- engine pull this tick, in meters per second squared
        local vms = math.abs(v:dot(fwd)) * 0.01905
        local hill = 0
        if thr ~= 0 then hill = HillClimb * 9.81 * math.max(0, (thr > 0 and 1 or -1) * bf.z) end
        local pw = EnginePower > 0 and EnginePower * 1000 / (mass * math.max(vms, 1)) or 999
        local ct = crawl and CrawlTorque or 1
        if crawl then top = math.min(top, CrawlSpeedKph / 3.6 / 0.01905) end
        local acc = math.min((Accel * EngineTorque + hill) * ct, pw * ct)
        local now = timer.curtime()
        local safe = false
        if SuspHold > 0 then
            if anyHeld() then safeUntil = now + SuspHold end
            safe = now < safeUntil
            if safe then reseat() end
            if safe ~= wasSafe then
                wasSafe = safe
                if Debug then print("Snositor: running gear " .. (safe and "put back in place and switched off while it is held or recovering" or "switched back on")) end
            end
        end
        if gearSolid and reassert > now and not safe then
            -- for 3 seconds after the wheels turn solid again, set it again every half second in case the first time did not take
            reassertAt = reassertAt or now
            if now >= reassertAt then reassertAt = now + 0.5 applySolid(true) end
        end
        if safe then
            blockedSince = nil
            setGearSolid(false)
        elseif not gearSolid then
            if gearClear() then
                setGearSolid(true)
            else
                blockedSince = blockedSince or now
                -- upright but never clear, so don't leave the truck sitting on its baseplate
                if now - blockedSince > 2.5 then setGearSolid(true) end
            end
        end
        local comW = base:getPos()
        pcall(function() comW = base:getMassCenterW() end)
        local live = Debug and now >= dbgAt
        local parts = {}
        if live then dbgAt = now + DebugRate end
        steerNow = steerNow + math.clamp(turn * MaxSteer - steerNow, -SteerSpeed * dt, SteerSpeed * dt)

        -- springs: each arm is pushed back to its spawn height, and the baseplate gets the same push the other way
        if Suspension and not safe then
            local ms = base:getMass() / 4
            local kS = ms * (6.2832 * SuspFreq) ^ 2
            local cS = 2 * SuspDamping * math.sqrt(kS * ms)
            if not SGRAV then
                local okg, g = pcall(physenv.getGravity)
                SGRAV = okg and g and g:getLength() or 600
                if SGRAV < 1 then SGRAV = 600 end
            end
            -- the truck sags this far on its springs when it settles. The travel limits are measured from there, not from the spawn height
            local zeq = ms * SGRAV / kS
            for _, k in ipairs(ORDER) do
                local w = wheels[k]
                if w and w.arm and w.z0 and isValid(w.arm) then
                    local lp = base:worldToLocal(w.arm:getPos())
                    if SuspRecover > 0 and w.rest and w.rest.arm and (lp - w.rest.arm[1]):getLength() > SuspRecover then
                        if Debug and now >= safeUntil then print(string.format("Snositor: arm %s is %.0f units out of place, putting the running gear back", k, (lp - w.rest.arm[1]):getLength())) end
                        safeUntil = now + 0.3
                    end
                    local z = lp.z - w.z0
                    local v = w.zprev and (z - w.zprev) / dt or 0
                    w.zprev = z
                    local f = -(kS * z + cS * v)
                    local zr = z - zeq
                    if zr > TravelUp then f = f - SuspStop * kS * (zr - TravelUp)
                    elseif zr < -TravelDown then f = f - SuspStop * kS * (zr + TravelDown) end
                    local lim = kS * (TravelUp + TravelDown) * 6
                    f = math.clamp(f, -lim, lim)
                    w.z, w.f = zr, f
                    -- the game applies these as a push for one tick, so the force is multiplied by the tick time
                    w.arm:applyForceCenter(bu * f * dt)
                    base:applyForceOffset(bu * -f * dt, w.arm:getPos())
                end
            end
        end

        -- downforce: the body is pressed straight down through itself, so it only loads the tyres and never pushes along the heading
        local downShare = 0
        if Downforce > 0 and not safe then
            local spd = v:getLength() * 0.01905 * 3.6
            downShare = Downforce * (spd / DownforceKph) ^ 2
            base:applyForceCenter(-bu * (downShare * mass * (SGRAV or 600)) * dt)
        end

        -- each front swivel is turned to the steering angle, measured against the baseplate
        local bl = bu:cross(bf)
        for _, k in ipairs(ORDER) do
            local w = wheels[k]
            if w and w.K and isValid(w.K) and not safe then
                local kf = w.K:localToWorldVector(Vector(1, 0, 0))
                local delta = math.deg(math.atan2(kf:dot(bl), kf:dot(bf)))
                local rel = w.dprev and ((delta - w.dprev + 180) % 360 - 180) / dt or 0
                w.dprev, w.delta = delta, delta
                local err = steerNow - delta
                local cap = math.abs(err) > SteerRecoverFrom and SteerRecover or SteerSpeed
                local want = math.clamp(err * SteerGain, -cap, cap)
                local dw = want - rel
                w.K:addAngleVelocity(w.K:worldToLocalVector(bu) * dw)
                -- the wheel is far heavier than the swivel, so it is turned along with it, otherwise it just drags the swivel back
                if isValid(w.e) then w.e:addAngleVelocity(w.e:worldToLocalVector(bu) * dw) end
                w.dw = dw
            end
        end

        for _, k in ipairs(ORDER) do
            local w = wheels[k]
            if w and isValid(w.e) then
                w.tgt = nil
                if SurfaceDetect and now >= (w.surfAt or 0) then
                    w.surfAt = now + SurfaceRate
                    local c0 = w.e:localToWorld(w.e:obbCenter())
                    local okT, tr = pcall(trace.line, c0, c0 - bu * (w.R + 15), {base, w.e, w.K})
                    if okT and tr and tr.Hit then
                        local nm = SURF[tr.MatType] or ("mat" .. tostring(tr.MatType))
                        if nm ~= w.surf then
                            w.surf = nm
                            local sm = SurfaceMaterial[nm]
                            if sm and sm ~= "" and not crawl then setMaterial(k, sm) end
                        end
                        w.tex = tr.HitTexture
                        if not w.told then w.told = true print("Snositor: wheel " .. k .. " surface reads MatType " .. tostring(tr.MatType) .. ", HitTexture " .. tostring(tr.HitTexture) .. ", SurfaceProps " .. tostring(tr.SurfaceProps)) end
                    elseif not w.tried then
                        w.tried = true
                        if Debug then print("Snositor: surface trace " .. (okT and ("hit nothing, result " .. type(tr) .. (" Hit=" .. tostring(tr and tr.Hit) .. " HitWorld=" .. tostring(tr and tr.HitWorld) .. " MatType=" .. tostring(tr and tr.MatType) .. " HitTexture=" .. tostring(tr and tr.HitTexture) .. " Fraction=" .. tostring(tr and tr.Fraction))) or ("FAILED " .. tostring(tr)))) end
                    end
                end
                w.grip = SurfaceGrip[w.surf] or SurfaceGrip.default or 1
                -- how fast the wheel turns, measured against the body so steering and slopes don't count
                local d = w.e:localToWorldVector(w.P)
                local rf = bf
                if w.K and isValid(w.K) then rf = w.K:localToWorldVector(Vector(1, 0, 0)) end
                local th = math.deg(math.atan2(d:dot(rf), d:dot(bu)))
                if w.prev then w.w = w.w + (((th - w.prev + 180) % 360 - 180) / dt - w.w) * 0.5 end
                w.prev = th
                if not safe and (not coast or CoastBrake > 0) then
                    local side, vt = WHEELS[k][2], 0
                    if braking or coast then
                        vt = 0
                    elseif thr ~= 0 then
                        vt = (thr > 0 and top or -top * ReverseFrac) * (1 - turn * side * DiffSteer)
                    else
                        vt = -turn * side * top * SpinTurn
                    end
                    local lim = braking and BrakeSlipKph or (crawl and CrawlSlipKph or SlipLimitKph)
                    if lim > 0 then
                        local gs = w.e:getVelocity():dot(rf)
                        local lu = lim / 3.6 / 0.01905
                        vt = math.clamp(vt, gs - lu, gs + lu)
                    end
                    local rate = (braking and Brake or (coast and CoastBrake or acc)) / 0.01905
                    -- a wheel is light next to the truck, so its spin-up is scaled by the weight it has to pull
                    local most = DriveForce * (w.grip or 1) * rate / w.R * (mass / (2 * WheelMass)) * dt * 57.2958
                    w.tgt = vt / w.R * 57.2958
                    local dw = math.clamp(w.tgt - w.w, -most, most)
                    local flip = w.e:localToWorldVector(w.A):dot(left) >= 0 and 1 or -1
                    w.e:addAngleVelocity(w.A * (dw * flip))
                end
                -- cornering grip: a sideways force on the truck at this wheel, against the wheel sliding across its own heading
                w.cf, w.sa = 0, 0
                if CornerGrip > 0 and not safe and gearSolid then
                    local c = w.e:localToWorld(w.e:obbCenter())
                    local ft = {base, w.e}
                    if w.K then ft[#ft + 1] = w.K end
                    if w.arm then ft[#ft + 1] = w.arm end
                    local okG, gt = pcall(trace.line, c, c - bu * (w.R + CornerReach), ft)
                    if okG and gt and gt.Hit then
                        local n = gt.HitNormal
                        local f = w.e:localToWorldVector(w.A):cross(n)
                        if f:getLength() > 0.01 then
                            f = f:getNormalized()
                            local lat = n:cross(f)
                            local vw = w.e:getVelocity()
                            local lv, fv = vw:dot(lat), vw:dot(f)
                            local alpha = math.atan2(math.abs(lv), math.abs(fv) + CornerLowSpeedKph / 3.6 / 0.01905)
                            local x = TireB * alpha
                            local shape = math.sin(TireC * math.atan(x - TireE * (x - math.atan(x))))
                            local grav = SGRAV or 600
                            local stat = (base:getMass() / 4 + WheelMass) * grav
                            -- the weight on the wheel is what its spring carries, so weight transfer and downforce count
                            local load = stat
                            if Suspension and w.f then load = math.clamp(-w.f + WheelMass * grav, 0, CornerLoadMax * stat) end
                            local peak = CornerGrip * (w.grip or 1) * load
                            local J = math.min(peak * shape * dt, CornerRelax * (mass / 4) * math.abs(lv))
                            if J > 0 then
                                base:applyForceOffset(lat * (lv > 0 and -J or J), c + bu * ((comW - c):dot(bu) * CornerRollCenter))
                                w.cf, w.sa = J / dt, math.deg(alpha)
                            end
                        end
                    end
                end
            end
        end
        if live then
            for _, k in ipairs(ORDER) do
                local w = wheels[k]
                if not (w and isValid(w.e)) then
                    parts[#parts + 1] = k .. " MISSING"
                else
                    local c = w.e:localToWorld(w.e:obbCenter())
                    if not w.rel then w.rel = base:worldToLocal(c) end
                    local aw = w.e:localToWorldVector(w.A)
                    if aw:dot(bl) < 0 then aw = -aw end
                    local toe = math.deg(math.atan2(aw:dot(bf), aw:dot(bl)))
                    local camber = math.deg(math.asin(math.clamp(aw:dot(bu), -1, 1)))
                    local txt = string.format("%s on %s spin %.0f want %s slip %+.1f drift %.1f toe %.1f camber %.1f", k, tostring(w.surf or "?"), w.w, w.tgt and string.format("%.0f", w.tgt) or "-", (w.w / 57.2958 * w.R - v:dot(fwd)) * 0.01905 * 3.6, (c - base:localToWorld(w.rel)):getLength(), toe, camber)
                    if w.K then txt = txt .. (isValid(w.K) and string.format(" swivel %.1f kick %.0f", w.delta or 0, w.dw or 0) or " swivel MISSING") end
                    txt = txt .. string.format(" slipangle %.1f corner %.0fk", w.sa or 0, (w.cf or 0) / 1000)
                    if Suspension and w.z then txt = txt .. string.format(" travel %.1f force %.0fk", w.z, (w.f or 0) / 1000) end
                    parts[#parts + 1] = txt
                end
            end
            print(string.format("[dbg %.1f] %.1f kph, throttle %+d turn %+d %s%s, steer target %.1f, pull %.1f (power limit %.1f, hill +%.1f), slope %+.0f, lateral %+.2fg, downforce x%.2f | %s", now, v:dot(fwd) * 0.01905 * 3.6, thr, turn, braking and "BRAKE" or coast and "COAST" or "DRIVE", (crawl and " CRAWL x" .. CrawlTorque or "") .. (safe and " SAFE" or "") .. (gearSolid and "" or " NOCOLLIDE"), steerNow, acc, math.min(pw, 99), hill, math.deg(math.asin(math.clamp(bf.z, -1, 1))), math.rad(base:getAngleVelocity().z) * v:dot(fwd) * 0.01905 / 9.81, downShare, table.concat(parts, " | ")))
        end
        drive.speed = v:dot(fwd) / Scale
        drive.turn = base:getAngleVelocity().z
        drive.power = driver ~= nil and (thr ~= 0 or turn ~= 0)
        drive.ground = true
    end

    hook.add("PlayerSay", "sn_grip", function(ply, text)
        if ply ~= owner() then return end
        local t = text:lower()
        if t:sub(1, 6) ~= "/grip " then return end
        local rest = t:sub(7)
        local sp = rest:find(" ", 1, true)
        local a, b = rest, ""
        if sp then a, b = rest:sub(1, sp - 1), rest:sub(sp + 1) end
        local axle, name = "both", a
        if a == "front" or a == "rear" then axle, name = a, b end
        if name == "" then print("Snositor: use /grip rubber, /grip front gmod_ice, /grip rear metal") return end
        for _, k in ipairs(ORDER) do
            local front = WHEELS[k][1] > 0
            if axle == "both" or (axle == "front") == front then setMaterial(k, name) end
        end
    end)

    -- vehicle-frame direction (forward, left, up) to a world direction
    local function worldDir(d)
        return base:localToWorld(yawRot(d, FrontYaw)) - base:getPos()
    end

    -- the angle that drops a rocket on a point, the flatter of the two ways of getting there
    local function arc(from, to)
        local v, g = RocketSpeed * Scale, RocketGravity * Scale
        local flat = Vector(to.x - from.x, to.y - from.y, 0)
        local x, y = flat:getLength(), to.z - from.z
        if x < 1 then return (to - from):getNormalized() end
        local root = v ^ 4 - g * (g * x * x + 2 * y * v * v)
        local el = root >= 0 and math.atan2(v * v - math.sqrt(root), g * x) or math.rad(45)
        return flat:getNormalized() * math.cos(el) + Vector(0, 0, math.sin(el))
    end

    -- where a rocket fired right now would come down
    local function landing(from, dir)
        local p, v, g = from, dir * (RocketSpeed * Scale), Vector(0, 0, -RocketGravity * Scale)
        for i = 1, 60 do
            local to = p + v * 0.25 + g * 0.03125
            local tr = trace.line(p, to, target)
            if tr.Hit then return tr.HitPos end
            p, v = to, v + g * 0.25
        end
        return p
    end

    local function aim(dt)
        local pivot = base:localToWorld(modelPoint(TURRET + yawRot(GUN, aimYaw)))
        local wantYaw, wantPitch = 0, 0
        local at = (locked and pickPoint()) or aimAt
        if operator() and at then
            local dir = arc(pivot, leadTo(pivot, at, RocketSpeed, 0))
            local l = yawRot(base:worldToLocal(base:getPos() + dir), -FrontYaw)
            wantYaw = math.deg(math.atan2(l.y, l.x))
            wantPitch = math.clamp(-math.deg(math.asin(math.clamp(l.z, -1, 1))), -GunUp, GunDown)
        end
        local step = TurretSpeed * dt
        aimYaw = (aimYaw + math.clamp((wantYaw - aimYaw + 180) % 360 - 180, -step, step) + 180) % 360 - 180
        aimPitch = aimPitch + math.clamp(wantPitch - aimPitch, -step, step)
        local who = operator()
        if not who then return end

        local t = timer.curtime()
        if tube >= 12 and t >= nextShot then tube = 0 end
        if not who:keyDown(FireKey) or t < nextShot or tube >= 12 then return end
        if cabInWay(aimYaw, aimPitch, tube + 1) then return end
        tube = tube + 1
        nextShot = t + (tube >= 12 and ReloadTime or FireInterval)

        local aimRad = Angle(aimPitch, aimYaw, 0)
        local o = TUBES[tube]
        local p = math.rad(aimPitch)
        local along = Vector(math.cos(p) * TUBE_END + math.sin(p) * o.z, 0, -math.sin(p) * TUBE_END + math.cos(p) * o.z)
        local muzzle = base:localToWorld(modelPoint(TURRET + yawRot(GUN, aimYaw) + yawRot(Vector(along.x, o.y, along.z), aimYaw)))
        local dir = worldDir(aimRad:getForward())
        if RocketSpread > 0 then
            local a = dir:getAngle()
            dir = Angle(a.p + (math.random() * 2 - 1) * RocketSpread, a.y + (math.random() * 2 - 1) * RocketSpread, 0):getForward()
        end
        local vel = dir * (RocketSpeed * Scale)
        shellId = (shellId + 1) % 65536
        shells[shellId] = {pos = muzzle, vel = vel, born = t, by = who}
        if Recoil > 0 and not base:isFrozen() then base:applyForceCenter(dir * (-Recoil * base:getMass())) end
        net.start("sn_fire")
        net.writeUInt(shellId, 16)
        net.writeVector(muzzle)
        net.writeVector(vel)
        net.send()
    end

    local function hurt(tr, dir)
        local ok = pcall(game.bulletDamage, tr.HitPos - dir * 8, dir, DirectDamage, 1, 60, 32, Vector(), 0, base)
        if not ok then say("bullet", "no permission to damage what the shell hits (game.bulletDamage).") end
        if BlastDamage > 0 then
            ok = pcall(game.blastDamage, tr.HitPos + tr.HitNormal * 8, BlastRadius * Scale, BlastDamage)
            if not ok then say("blast", "no permission for explosion damage (game.blastDamage).") end
        end
    end

    -- every shell flies a little further each tick and is traced along the way, so it can't skip through things
    local function fly(dt)
        local t = timer.curtime()
        local g = Vector(0, 0, -RocketGravity * Scale)
        for id, sh in pairs(shells) do
            if t - sh.born > RocketLife then
                shells[id] = nil
            else
                local to = sh.pos + sh.vel * dt + g * (0.5 * dt * dt)
                local tr = trace.line(sh.pos, to, function(e) return e ~= sh.by and target(e) end, MASK.SHOT)
                if tr.Hit then
                    shells[id] = nil
                    if not tr.HitSky then
                        hurt(tr, sh.vel:getNormalized())
                        net.start("sn_hit")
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

    local nextSend, nextLand = 0, 0
    hook.add("tick", "sn_server", function()
        if not isValid(base) or (seat and (not isValid(seat) or not isValid(mate))) then
            if base or seat then
                say("gone", "the base was removed, respawn the chip to rebuild it.")
                return
            end
            build()
            return
        end
        -- props are limited to a few a second, so the wheels come one at a time
        if nWheels < #STAGES then
            if timer.curtime() >= wheelAt then
                nWheels = nWheels + 1
                wheelAt = timer.curtime() + 0.4
                local st = STAGES[nWheels]
                if st[2] == "wheel" then makeWheel(st[1]) elseif st[2] == "arm" then makeArm(st[1]) else makeKnuckle(st[1]) end
            end
            return
        end
        if not seat then
            if everyoneLoaded() then makeSeats() end
            return
        end
        local t, dt = timer.curtime(), game.getTickInterval()

        local d, g = seat:getDriver(), mate:getDriver()
        if not isValid(d) then d = nil end
        if not isValid(g) then g = nil end
        if d ~= driver or g ~= gunner then
            local oldDriver, oldGunner, had = driver, gunner, operator()
            driver, gunner = d, g
            local function leave(who, side)
                if not who or who == d or who == g or not isValid(who) then return end
                net.start("sn_cam")
                net.writeUInt(0, 16)
                net.send(who)
                pcall(enableHud, who, false)
                setDown(who, side)
            end
            local function enter(who)
                if not who or who == oldDriver or who == oldGunner then return end
                -- the song starts the first time anyone gets in, then carries on whether or not the seats are filled
                if not engaged then musicStart = t end
                engaged = true
                if base:isFrozen() then
                    dbg(who:getName() .. " sat down, unfreezing the base and wheels")
                    base:enableMotion(true)
                    for _, w in pairs(wheels) do
                        if isValid(w.e) then w.e:enableMotion(true) end
                        if w.K and isValid(w.K) then w.K:enableMotion(true) end
                        if w.arm and isValid(w.arm) then w.arm:enableMotion(true) end
                    end
                end
                pcall(enableHud, who, true)
                net.start("sn_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(who)
            end
            leave(oldDriver, 1)
            leave(oldGunner, -1)
            enter(d)
            enter(g)
            if d ~= oldDriver then
                steerNow = 0
                if crawl then setCrawl(false) end
                if d then sound("sn_start") end
            end
            -- the weapons changed hands, so the old aim and target are dropped
            if operator() ~= had then
                aimAt, aimEye = nil, nil
                pick, locked = nil, false
                if isValid(had) then
                    net.start("sn_target")
                    net.writeBool(false)
                    net.send(had)
                end
            end
        end
        if engaged and not base:isFrozen() then wheelPhysics(dt) end
        if operator() and t >= nextLand then
            nextLand = t + 0.1
            local l = Angle(aimPitch, aimYaw, 0):getForward()
            barrelHit = landing(base:localToWorld(modelPoint(TURRET + yawRot(GUN, aimYaw) + Vector(0, 0, 0.72))), worldDir(l))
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
            net.start("sn_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(engaged)
            net.writeFloat(aimYaw)
            net.writeFloat(aimPitch)
            net.writeFloat(drive.speed)
            net.writeFloat(drive.turn)
            net.writeBool(drive.power)
            net.writeBool(drive.ground)
            net.writeFloat(steerNow)
            net.writeUInt(music, 2)
            net.writeFloat(musicStart)
            net.writeUInt(driver and driver:entIndex() or 0, 16)
            net.writeUInt(gunner and gunner:entIndex() or 0, 16)
            if driver or gunner then
                net.writeVector(barrelHit)
                net.writeUInt(tube >= 12 and 0 or 12 - tube, 4)
                net.writeFloat(math.max(0, nextShot - t))
                net.writeBool(cabInWay(aimYaw, aimPitch, tube % 12 + 1))
            end
            for _, k in ipairs(ORDER) do
                local w = wheels[k]
                local ok = w and isValid(w.e)
                net.writeUInt(ok and w.e:entIndex() or 0, 16)
                net.writeFloat(ok and w.off.p or 0)
                net.writeFloat(ok and w.off.y or 0)
                net.writeFloat(ok and w.off.r or 0)
            end
            net.send(nil, true)
        end
    end)
end

-- the body, wheels and engine sounds
if CLIENT then
    local S = {base = 0, speed = 0, turn = 0, steer = 0, musicStart = 0}
    local base
    local holo, hubs, meshes = {}, {}, {}
    local mats = {}
    local snd = {}
    local steerShown = 0
    local yaw, pitch = 0, 0

    net.receive("sn_crawl", function() S.crawl = net.readBool() end)

    net.receive("sn_state", function()
        S.base = net.readUInt(16)
        S.powered = net.readBool()
        S.yaw = net.readFloat()
        S.pitch = net.readFloat()
        S.speed = net.readFloat()
        S.turn = net.readFloat()
        S.power = net.readBool()
        S.ground = net.readBool()
        S.steer = net.readFloat()
        S.music = net.readUInt(2)
        S.musicStart = net.readFloat()
        local d, g = net.readUInt(16), net.readUInt(16)
        S.driver, S.gunner = d ~= 0 and d or nil, g ~= 0 and g or nil
        if d ~= 0 or g ~= 0 then
            S.aim = net.readVector()
            S.rockets = net.readUInt(4)
            S.reload = net.readFloat()
            S.blocked = net.readBool()
        end
        S.wh = S.wh or {}
        for _, k in ipairs(ORDER) do
            S.wh[k] = {idx = net.readUInt(16), p = net.readFloat(), y = net.readFloat(), r = net.readFloat()}
        end
        local me = player():entIndex()
        SNGunner = S.gunner == me
        SNAlone = SNGunner and S.driver == nil
        SNArmed = SNGunner or (not S.gunner and S.driver == me)
    end)

    local function loadMaterials()
        for _, name in ipairs({"hull", "launcher", "misc"}) do
            local ok, err = pcall(function()
                local m = material.create("VertexLitGeneric")
                m:setTextureURL("$basetexture", TexURL[name], function(_, _, _, _, layout)
                    if layout then layout(0, 0, 1024, 1024) end
                end)
                mats[name] = m
            end)
            if not ok then print("Snositor: texture error " .. tostring(err)) end
        end
        pcall(function()
            local m = material.create("VertexLitGeneric")
            m:setTexture("$basetexture", "vgui/white")
            m:setInt("$flags", 2097152)   -- see-through
            mats.glass = m
        end)
    end

    -- the mesh file has one part per line: name|material|x,y,z,nx,ny,nz,u,v for every vertex
    SNSlice = 0
    local function buildAll(body)
        local function breathe()
            if timer.systime() > SNSlice or cpuAverage() > cpuMax() * math.min(LoadSpeed, 0.85) then coroutine.yield() end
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
                local c, x, y, z, nx, ny, nz, u, v
                while at <= len do
                    c = string.find(line, ",", at, true) or len + 1; x = tonumber(string.sub(line, at, c - 1)); at = c + 1
                    c = string.find(line, ",", at, true) or len + 1; y = tonumber(string.sub(line, at, c - 1)); at = c + 1
                    c = string.find(line, ",", at, true) or len + 1; z = tonumber(string.sub(line, at, c - 1)); at = c + 1
                    c = string.find(line, ",", at, true) or len + 1; nx = tonumber(string.sub(line, at, c - 1)); at = c + 1
                    c = string.find(line, ",", at, true) or len + 1; ny = tonumber(string.sub(line, at, c - 1)); at = c + 1
                    c = string.find(line, ",", at, true) or len + 1; nz = tonumber(string.sub(line, at, c - 1)); at = c + 1
                    c = string.find(line, ",", at, true) or len + 1; u = tonumber(string.sub(line, at, c - 1)); at = c + 1
                    c = string.find(line, ",", at, true) or len + 1; v = tonumber(string.sub(line, at, c - 1)); at = c + 1
                    nv = nv + 1
                    verts[nv] = {pos = Vector(x * Scale, y * Scale, z * Scale), normal = Vector(nx, ny, nz), u = u, v = v}
                    if nv % 250 == 0 then breathe() end
                end
                breathe()
                meshes[name] = {mesh = mesh.createFromTable(verts, true), mat = mat}
                print(string.format("Snositor: part %s done, %d verts, %.1fs after download", name, nv, timer.systime() - (SNDl or 0)))
                local rest = timer.curtime() + PartPause
                while timer.curtime() < rest do coroutine.yield() end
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
                pcall(setupPermissionRequest, {"http.get"}, "Snositor downloads its model from GitHub.", true)
            end
            return
        end
        if not http.canRequest() then return end
        meshBusy = true
        SNDl = timer.systime()
        print("Snositor: downloading model")
        http.get(MeshURL, function(body, _, _, code)
            print(string.format("Snositor: download code %s, %d bytes, %.1fs", tostring(code), #(body or ""), timer.systime() - SNDl))
            if code ~= 200 then meshBusy = false return end
            builder = coroutine.wrap(function() buildAll(body) return true end)
        end, function() meshBusy = false end)
    end

    -- one at a time, so none of them get dropped by the load limit
    local WANT = {
        {"horn", HornURL, "3d"}, {"start", StartURL, "3d"}, {"bump", BumpURL, "3d"},
        {"engine", EngineURL, "3d", true}, {"wheel", WheelURL, "3d", true}, {"ground", GroundURL, "3d", true},
        {"outside1", OutsideMusic1URL, "3d", true}, {"outside2", OutsideMusic2URL, "3d", true},
        {"inside1", InsideMusic1URL, "", true}, {"inside2", InsideMusic2URL, "", true},
    }
    local nextWant, loading = 1, false
    local function loadSounds()
        local w = WANT[nextWant]
        if not w or loading or not hasPermission("bass.loadURL", w[2]) then return end
        -- a stereo sound can only be made while you are in the seat
        if w[3] == "" and not SNDriving then return end
        loading = true
        local flags = w[3] == "3d" and "3d mono noblock noplay" or "noblock noplay"
        local ok = pcall(bass.loadURL, w[2], flags, function(s)
            loading = false
            nextWant = nextWant + 1
            if not s then return end
            snd[w[1]] = {s = s, on = false, vol = 0}
            pcall(s.pause, s)
            if w[3] == "3d" then pcall(s.setFade, s, 500, string.sub(w[1], 1, 7) == "outside" and MusicRange or SoundRange) end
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
    oneShot("sn_horn", "horn", function() return HornVolume end)
    oneShot("sn_start", "start", function() return EngineVolume end)
    oneShot("sn_bump", "bump", function() return EngineVolume end)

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
            local want = 0.25 + math.min(1, math.abs(S.speed) / 22) * 0.6 + (S.power and 0.15 or 0)
            spool = spool + (want - spool) * math.min(1, dt * 1.5)
        else
            spool = math.max(0, spool - dt * 0.4)
        end
        loop("engine", pos, math.min(1, spool * 2) * EngineVolume * 0.5, 0.6 + spool)
        local wheelW = math.abs(S.speed) / WHEEL_RADIUS
        loop("wheel", pos, 0.3 * math.clamp(wheelW - 0.3, 0, 1) * EngineVolume, wheelW / 14)
        local fast = S.ground and math.clamp(math.abs(S.speed) / 20, 0, 1) or 0
        loop("ground", pos, fast * GroundVolume, 0.8 + fast * 0.3)
    end

    -- both versions of the song run together: the clear one is heard in the cabin, the muffled one everywhere else
    local playing, going, checked = false, {}, 0
    local TRACKS = {"inside1", "inside2", "outside1", "outside2"}
    local function music()
        if not (snd.outside1 or snd.outside2) then return end
        local set = S.music or 0
        if set == 0 or S.musicStart <= 0 then
            if playing then
                playing = false
                for _, k in ipairs(TRACKS) do
                    if snd[k] then pcall(snd[k].s.pause, snd[k].s) end
                end
            end
            return
        end
        local t = timer.curtime()
        if playing ~= S.musicStart then playing, going = S.musicStart, {} end
        local inside = SNView == "cab" and (S.driver == player():entIndex() or S.gunner == player():entIndex()) and snd["inside" .. set] ~= nil
        local heard = (inside and "inside" or "outside") .. set
        local loud
        if set == 2 then loud = inside and RadioVolume or RadioOutsideVolume
        else loud = inside and MusicVolume or MusicOutsideVolume end
        local lead = going[heard] and snd[heard].s
        for _, k in ipairs(TRACKS) do
            if not lead and going[k] then lead = snd[k].s end
        end
        -- all four run together and only one has any volume, so switching never skips
        for _, k in ipairs(TRACKS) do
            local e = snd[k]
            if e then
                pcall(function()
                    if not going[k] then
                        e.s:setTime(lead and lead:getTime() or (t - S.musicStart) % MUSIC_LENGTH)
                        e.s:play()
                        going[k] = true
                        lead = lead or e.s
                    end
                    if string.sub(k, 1, 7) == "outside" then e.s:setPos(base:localToWorld(modelPoint(CabEye))) end
                    e.s:setVolume(k == heard and loud or 0)
                end)
            end
        end
        if lead and t - checked > 0.5 then
            checked = t
            pcall(function()
                local at = lead:getTime()
                for _, k in ipairs(TRACKS) do
                    if going[k] and snd[k].s ~= lead and math.abs(snd[k].s:getTime() - at) > 0.04 then snd[k].s:setTime(at) end
                end
            end)
        end
    end

    local function removeAll()
        for _, h in pairs(holo) do if isValid(h) then h:remove() end end
        for _, h in pairs(hubs) do if isValid(h) then h:remove() end end
        holo, hubs = {}, {}
    end

    local function piece(parent, pos, ang)
        local h = hologram.create(parent:getPos(), parent:getAngles(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        h:setNoDraw(true)
        h:setParent(parent)
        h:setLocalPos(pos)
        h:setLocalAngles(ang)
        return h
    end

    local function makeHolos()
        local face = Angle(0, FrontYaw, 0)
        holo.hull = piece(base, modelPoint(Vector()), face)
        holo.cab = piece(base, modelPoint(Vector()), face)
        holo.glass = piece(base, modelPoint(Vector()), face)
        holo.turret = piece(base, modelPoint(TURRET), face)
        holo.gunbase = piece(base, modelPoint(TURRET + GUN), face)
        hubs.steer = piece(base, modelPoint(STEER_AT), Angle(-35, FrontYaw + 180, 0))
        holo.steer = piece(hubs.steer, Vector(), Angle())
        for _, k in ipairs(ORDER) do
            local w = WHEELS[k]
            holo["axle" .. k] = piece(base, modelPoint(Vector(w[1], w[2] * AXLE_Y, AXLE_Z)), face)
            -- an unseen hub carries the steering, so the wheel itself only has to spin
        end
    end

    -- with real wheels the body's wheel rides on the wheel prop and turns with it
    local function ensureWheel(k)
        local h = holo["wheel" .. k]
        if h and isValid(h) then return end
        local info = S.wh and S.wh[k]
        local pe = info and info.idx ~= 0 and entity(info.idx)
        if not pe or not isValid(pe) then return end
        holo["wheel" .. k] = piece(pe, Vector(), Angle(info.p, info.y, info.r))
    end

    local applied = {}
    local function applyMeshes()
        for name, h in pairs(holo) do
            local m = meshes[name]
            local mat = m and mats[m.mat]
            if m and mat and applied[h] ~= m then
                applied[h] = m
                if name == "hull" then print("Snositor: model showing.") end
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                if name == "glass" then h:setColor(Color(70, 45, 45, GlassAlpha)) end
                h:setRenderBounds(Vector(-10, -6, -4) * Scale, Vector(10, 6, 6) * Scale)
                h:setNoDraw(false)
            end
        end
    end

    loadMaterials()

    hook.add("think", "sn_client", function()
        if builder then
            if cpuAverage() < cpuMax() * math.min(LoadSpeed, 0.85) then
                SNSlice = timer.systime() + math.min(LoadSlice / 1000, cpuMax() * 0.5)
                local ok, done = pcall(builder)
                if not ok then print("Snositor: model error " .. (type(done) == "table" and tostring(done.message or done.msg or "unknown") or tostring(done))); builder = nil
                elseif done == true then
                    builder = nil
                    print(string.format("Snositor: model built, %.1fs after download", timer.systime() - SNDl))
                    net.start("sn_loaded")
                    net.send()
                end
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
        yaw = yaw + ((S.yaw - yaw + 180) % 360 - 180) * k
        pitch = pitch + (S.pitch - pitch) * k
        steerShown = steerShown + (S.steer - steerShown) * k
        holo.turret:setLocalAngles(Angle(0, FrontYaw + yaw, 0))
        holo.gunbase:setLocalPos(modelPoint(TURRET + yawRot(GUN, yaw)))
        holo.gunbase:setLocalAngles(Angle(pitch, FrontYaw + yaw, 0))
        holo.steer:setLocalAngles(Angle(0, 0, steerShown * SteerWheelTurns))

        for _, id in ipairs(ORDER) do
            ensureWheel(id)
        end

        engineSounds(base:getPos(), dt)
        music()
    end)

    hook.add("drawhud", "sn_hud", function()
        local me = player():entIndex()
        if not ShowHud or (S.driver ~= me and S.gunner ~= me) or not isValid(base) then return end
        local w, h = render.getGameResolution()
        local cx, cy = w / 2, h / 2
        if SNArmed then
            render.setColor(Color(255, 150, 40, 220))
            render.drawLine(cx - 14, cy, cx - 5, cy)
            render.drawLine(cx + 5, cy, cx + 14, cy)
            render.drawLine(cx, cy - 14, cx, cy - 5)
            render.drawLine(cx, cy + 5, cx, cy + 14)
            if S.aim then
                local p = S.aim:toScreen()
                if p.visible then
                    render.setColor((S.rockets or 0) > 0 and not S.blocked and Color(90, 255, 110, 230) or Color(255, 80, 60, 230))
                    render.drawCircle(p.x, p.y, 10)
                end
            end
        end
        render.setColor(Color(255, 150, 40, 230))
        render.setFont("Trebuchet24")
        local kph = math.abs(S.speed) * Scale * 0.01905 * 3.6
        render.drawSimpleText(cx, h - 110, "Slavuic Snositor", 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph" .. (S.crawl and "   CRAWL" or ""), 1)
        render.drawSimpleText(cx, h - 58, not SNArmed and "GUNNER HAS THE WEAPONS" or S.blocked and "CAB IN THE WAY" or (S.rockets or 0) > 0 and (S.rockets .. " / 12 rockets") or ("RELOADING " .. string.format("%.1f", S.reload or 0)), 1)
    end)
end
