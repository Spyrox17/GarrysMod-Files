-- MevNav Battledrone from Zerahypt, by Zeke. Run by ZerahyptLoader, the settings live in the loader.
ShotURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/shot_18105609.wav"
LaunchURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/launch_eb4b342b.wav"
DamagedURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/damaged_f7063bba.wav"
HumURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/hum_1d1b7ba1.wav"
SpotURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/spot_332d0d7d.wav"
EngageURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/engage_f90a831f.wav"
DismissURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/dismiss_d2e056d6.wav"
HitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/damaged_f7063bba.wav"
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/mesh_c90bbe20.txt"
TexURL = {hull = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/battledrone/hull_b6a01be5.png"}

ShowGuides = false

local V0 = Vector()

local function yawRot(v, yaw)
    local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    return Vector(v.x * c - v.y * s, v.x * s + v.y * c, v.z)
end

-- a point given in vehicle meters, as a position local to the baseplate
local function modelPoint(p)
    return yawRot(ModelOffset + p, FrontYaw) * Scale
end

-- the game's missile racks, in the order they fire: right, left, right, left (meters from the middle of the body)
local RACKS = {Vector(0.5, -0.522, -0.11), Vector(0.5, 0.522, -0.11), Vector(0.5, -0.683, -0.148), Vector(0.5, 0.683, -0.148)}

-- where a missile is after some time in the air: it leaves slowly and speeds up
local function missilePos(m, age)
    local a = math.min(age, m.rampT)
    local d = m.v0 * a + 0.5 * m.acc * a * a
    if age > m.rampT then d = d + m.vmax * (age - m.rampT) end
    return m.p0 + m.dir * d
end

-- weapon effects, camera, controls and sounds
if CLIENT then
    local shells, fx, mats, voices = {}, {}, {}, {shot = {}, hit = {}, launch = {}}
    local camBase, camDist, camWant = 0, CamDist, CamDist   -- camBase is only set while you are driving
    local camR, camU = Vector(0, 1, 0), Vector(0, 0, 1)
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
        if not ent and MarkAssist > 0 then
            local h = MarkAssist
            local ok2, tr2 = pcall(trace.hull, camO, to, Vector(-h, -h, -h), Vector(h, h, h), hittable)
            if ok2 and tr2 and tr2.Hit and not tr2.HitWorld and isValid(tr2.Entity) then ent = tr2.Entity end
        end
        net.start("bd_mark")
        net.writeUInt(ent and ent:entIndex() or 0, 16)
        net.writeVector(ent and Vector() or pt or Vector())
        net.send()
    end

    -- a few copies of each sound so a new shot does not cut off the last one
    local function loadVoices(key, url, count)
        local list = voices[key]
        local function one(n)
            if n > count then return end
            pcall(bass.loadURL, url, "3d mono noblock noplay", function(s)
                if s then
                    list[#list + 1] = s
                    pcall(s.pause, s)
                    pcall(s.setFade, s, 600, 20000)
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
    timer.create("bd_sounds", 1, 0, function()
        if not hasPermission("bass.loadURL", ShotURL) then return end
        timer.remove("bd_sounds")
        loadVoices("shot", ShotURL, 3)
        loadVoices("launch", LaunchURL, 2)
        loadVoices("hit", HitURL, 3)
    end)

    -- the warning and detection sounds on the number keys
    local WARN = {
        {key = "AlarmKey1", url = "SpotURL", label = "SPOT: target detected", name = "1  spot"},
        {key = "AlarmKey2", url = "EngageURL", label = "ENGAGE: attacking", name = "2  engage"},
        {key = "AlarmKey3", url = "DismissURL", label = "DISMISS: not a threat", name = "3  dismiss"},
    }
    local warnKeys = {AlarmKey1, AlarmKey2, AlarmKey3}

    hook.add("inputpressed", "bd_keys", function(button)
        if camBase == 0 then return end
        if button == SelectKey then markUnderCrosshair() return end
        if button == CycleKey or button == LockKey then
            net.start("bd_tkey")
            net.writeUInt(button == CycleKey and 2 or 3, 2)
            net.send()
        end
        for i, k in ipairs(warnKeys) do
            if button == k then
                called, calledAt = WARN[i].label, timer.curtime()
                net.start("bd_key")
                net.writeUInt(i, 3)
                net.send()
            end
        end
    end)

    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "bd_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

    net.receive("bd_target", function()
        if not net.readBool() then tgt = nil return end
        tgt = {idx = net.readUInt(16), pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn from the marked prop itself every frame, so it sticks to something that moves, and shows through walls
    hook.add("drawhud", "bd_target", function()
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
        {"W / S", "forward / back"}, {"A / D", "strafe"}, {"Space / Ctrl", "up / down"},
        {"Mouse", "aim the drone"}, {"Left click", "plasma gun"}, {"Right click", "fire missile"},
        {"Scroll", "zoom"}, {"Middle click", "lock / release target"}, {"C", "next player"}, {"V", "guns follow target"},
        {"1", "spot warning"}, {"2", "engage warning"}, {"3", "dismiss warning"},
        {"E", "get out"},
    }

    hook.add("drawhud", "bd_help", function()
        if not ShowKeys or camBase == 0 then return end
        render.setColor(Color(0, 0, 0, 150))
        render.drawRect(20, 20, 270, 18 + #KEYS_HELP * 22)
        render.setFont("Trebuchet18")
        for i, k in ipairs(KEYS_HELP) do
            local y = 7 + i * 22
            render.setColor(Color(110, 255, 160, 255))
            render.drawSimpleText(32, y, k[1])
            render.setColor(Color(255, 255, 255, 230))
            render.drawSimpleText(135, y, k[2])
        end
    end)

    -- the name of the warning you just sounded, shown for a moment at the top
    hook.add("drawhud", "bd_called", function()
        if camBase == 0 then return end
        local age = timer.curtime() - calledAt
        if age > 2 then return end
        local w = render.getGameResolution()
        render.setColor(Color(110, 255, 160, 255 * math.min(1, (2 - age) * 2)))
        render.setFont("Trebuchet24")
        render.drawSimpleText(w / 2, 60, called, 1)
    end)

    net.receive("bd_fire", function()
        local id, kind, pos, vel = net.readUInt(16), net.readUInt(2), net.readVector(), net.readVector()
        local t = timer.curtime()
        if kind == 0 then
            shells[id] = {kind = 0, p0 = pos, vel = vel, t0 = t}
            fx[#fx + 1] = {kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.1}
            play("shot", pos, ShotVolume)
        else
            local m = {kind = 1, p0 = pos, dir = vel:getNormalized(), v0 = MissileStart * Scale, vmax = MissileSpeed * Scale,
                acc = MissileAccel * Scale, t0 = t}
            m.rampT = (m.vmax - m.v0) / m.acc
            shells[id] = m
            fx[#fx + 1] = {kind = "flash", pos = pos, dir = m.dir, t0 = t, dur = 0.3, big = true}
            play("launch", pos, LaunchVolume)
        end
    end)

    net.receive("bd_hit", function()
        local id, kind, pos, normal = net.readUInt(16), net.readUInt(2), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = nil
        local big = kind == 1
        fx[#fx + 1] = {kind = "boom", pos = pos + normal * 12, normal = normal, t0 = t, dur = big and 0.8 or 0.35, seed = id, big = big}
        if big then fx[#fx + 1] = {kind = "smoke", pos = pos + normal * 20, t0 = t, dur = SmokeTime, seed = id} end
        play("hit", pos, big and HitVolume or HitVolume * 0.5)
    end)

    local aimSent = 0

    net.receive("bd_cam", function() camBase = net.readUInt(16) tgt = nil end)

    hook.add("mousewheeled", "bd_zoom", function(delta)
        if camBase == 0 then return end
        camWant = math.clamp(camWant - delta * CamStep, CamMin, CamMax)
    end)

    -- the camera looks along your aim through a point above the drone, and the drone turns to where you look
    hook.add("calcview", "bd_cam", function(pos, ang)
        if camBase == 0 then return end
        local b = entity(camBase)
        if not isValid(b) then return end
        camDist = camDist + (camWant - camDist) * math.min(1, timer.frametime() * 10)
        local pivot = b:getPos() + Vector(0, 0, CamHeight)
        local fwd = ang:getForward()
        local eye = pivot - fwd * camDist
        local tr = trace.line(pivot, eye, function(e) return e ~= b and not e:isPlayer() and e:getClass() ~= "prop_vehicle_prisoner_pod" end)
        if tr.Hit then eye = tr.HitPos + fwd * 10 end
        local t = timer.curtime()
        if t - aimSent >= 1 / SendRate then
            aimSent = t
            net.start("bd_aim")
            net.writeFloat(ang.p)
            net.writeFloat(ang.y)
            net.send(nil, true)
        end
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

    local HOT, EMBER = Color(220, 255, 230), Color(70, 230, 130)
    local FIRE = Color(255, 220, 170)

    hook.add("postdrawtranslucentrenderables", "bd_weapon", function(depth, sky)
        if sky then return end
        camR = render.getAngles():getRight()
        camU = render.getAngles():getUp()
        local t = timer.curtime()
        for id, sh in pairs(shells) do
            local age = t - sh.t0
            if sh.kind == 0 then
                if age > ShellLife then
                    shells[id] = nil
                else
                    local head = sh.p0 + sh.vel * age
                    local dir = sh.vel:getNormalized()
                    local len = math.min(TracerLength * Scale, (head - sh.p0):getLength())
                    beam(head - dir * len, head, TracerWidth, TracerColor)
                    sprite(head, TracerWidth * 3, TracerColor)
                end
            elseif age > MissileLife then
                shells[id] = nil
            else
                local head = missilePos(sh, age)
                local tail = missilePos(sh, math.max(0, age - 0.12))
                beam(tail, head, 7, Color(230, 235, 255))
                sprite(head, 40, Color(255, 190, 100))
                for j = 1, 5 do
                    local back = missilePos(sh, math.max(0, age - j * 0.09))
                    sprite(back + camU * (noise(id, j) * 4), 16 + j * 7, Color(120, 120, 125, 160 / j), "particle/particle_smokegrenade")
                end
            end
        end
        for i = #fx, 1, -1 do
            local f = fx[i]
            local age = (t - f.t0) / f.dur
            if age >= 1 then
                table.remove(fx, i)
            elseif f.kind == "flash" then
                local fade = 1 - age
                local sz = f.big and FlashSize * 2 or FlashSize
                sprite(f.pos, sz * (0.7 + age), faded(f.big and FIRE or HOT, fade))
                beam(f.pos, f.pos + f.dir * sz * (0.8 + age), sz * 0.3, faded(f.big and FIRE or EMBER, fade), "sprites/light_glow02_add")
            elseif f.kind == "boom" then
                local fade = 1 - age
                local sz = f.big and ImpactSize * 2.2 or ImpactSize * 0.6
                local col = f.big and Color(255, 120, 50) or EMBER
                sprite(f.pos, sz * (0.6 + age), faded(f.big and FIRE or HOT, fade * fade))
                sprite(f.pos, sz * (1.0 + age), faded(col, fade))
                for j = 1, 10 do
                    local th, ph = noise(f.seed, j) * math.pi * 2, noise(f.seed, j + 20) * math.pi * 0.5
                    local d = (Vector(math.cos(th) * math.cos(ph), math.sin(th) * math.cos(ph), math.sin(ph) * 0.8) + f.normal):getNormalized()
                    beam(f.pos + d * sz * age * 0.8, f.pos + d * sz * (0.2 + age * 1.2), 8, faded(col, fade))
                end
            else
                local fade = (1 - age) * math.min(1, age * 8)
                for j = 1, 4 do
                    local off = camR * ((noise(f.seed, j) - 0.5) * ImpactSize * (0.4 + age)) + camU * ((noise(f.seed, j + 9) * 0.5 + age * 0.6) * ImpactSize * 0.7)
                    sprite(f.pos + off, ImpactSize * (0.4 + age * 0.7), Color(90, 85, 80, 255 * fade), "particle/particle_smokegrenade")
                end
            end
        end
    end)
end

-- flight, guns and missiles
if SERVER then
    local base, seat, driver
    local engaged = false
    local aimDir
    local speedFrac, lastV = 0, Vector()
    local nextShot, nextMissile, lastCrash = 0, 0, -100
    local missiles, regen, rack = 4, {}, 1
    local shells, shellId = {}, 0
    local said = {}
    local keyAt = 0

    local function say(key, msg)
        if said[key] then return end
        said[key] = true
        print("Battledrone: " .. msg)
    end

    net.receive("bd_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if ply ~= driver or not isValid(base) or code < 1 or code > 3 then return end
        if t - keyAt < 0.3 then return end
        keyAt = t
        net.start("bd_warn")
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
        local who = driver
        if not who then return end
        local at = pickPoint()
        net.start("bd_target")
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
        if #list == 0 then say("nobody" .. math.floor(timer.curtime()), "nobody else to select.") return end
        table.sort(list, function(a, b) return a:entIndex() < b:entIndex() end)
        local after = pick and isValid(pick.ent) and pick.ent:entIndex() or -1
        local nextOne = list[1]
        for _, e in ipairs(list) do
            if e:entIndex() > after then nextOne = e break end
        end
        pick, locked = {ent = nextOne, name = nameOf(nextOne)}, true
    end

    net.receive("bd_tkey", function(_, ply)
        local code = net.readUInt(2)
        if ply ~= driver or not isValid(base) then return end
        if code == 2 then cyclePlayers()
        elseif code == 3 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

    -- the pilot's client found what the crosshair is on and sent it. Marking the same prop again lets go of it
    net.receive("bd_mark", function(_, ply)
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

    net.receive("bd_aim", function(_, ply)
        if ply ~= driver then return end
        aimDir = Angle(net.readFloat(), net.readFloat(), 0):getForward()
    end)

    local function solid(e)
        return e ~= base and e ~= seat and not e:isPlayer()
    end

    local function ground(from, reach)
        local mask = MASK.SOLID
        if HoverOverWater then mask = bit.bor(mask, MASK.WATER) end
        local tr = trace.line(from + Vector(0, 0, 20), from - Vector(0, 0, reach), solid, mask)
        if tr.Hit then return tr.HitPos.z end
    end

    local function build()
        local yaw = owner():getEyeAngles().y
        -- on top of the chip
        local at = chip():getPos() + Vector(0, 0, (0.45 - ModelOffset.z) * Scale + 5)
        local ang = Angle(0, yaw - FrontYaw, 0)
        base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
        seat = prop.createSeat(at + Vector(0, 0, 6), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        base:setMass(DroneMass)
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        if not SeatVisible then seat:setMaterial("models/effects/vol_light001") end
        say("built", "built. Press E on the seat in the middle of the drone.")
    end

    local function physics(dt)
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

    local function hurt(tr, dir, direct, blast, radius)
        local ok = pcall(game.bulletDamage, tr.HitPos - dir * 8, dir, direct, 1, 20, 32, Vector(), 0, base)
        if not ok then say("bullet", "no permission to damage what the shot hits (game.bulletDamage).") end
        if blast > 0 then
            ok = pcall(game.blastDamage, tr.HitPos + tr.HitNormal * 8, radius * Scale, blast)
            if not ok then say("blast", "no permission for explosion damage (game.blastDamage).") end
        end
    end

    local function fire(t)
        if not driver then return end
        local pos = base:getPos()
        local nose = (base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos):getNormalized()

        if driver:keyDown(IN_KEY.ATTACK) and t >= nextShot then
            nextShot = t + ReloadTime
            local muzzle = base:localToWorld(modelPoint(MuzzlePoint))
            local dir = nose
            if GunSpread > 0 then
                local a = dir:getAngle()
                dir = Angle(a.p + (math.random() * 2 - 1) * GunSpread, a.y + (math.random() * 2 - 1) * GunSpread, 0):getForward()
            end
            local vel = dir * (ShellSpeed * Scale)
            shellId = (shellId + 1) % 65536
            shells[shellId] = {kind = 0, pos = muzzle, vel = vel, born = t, by = driver}
            net.start("bd_fire")
            net.writeUInt(shellId, 16)
            net.writeUInt(0, 2)
            net.writeVector(muzzle)
            net.writeVector(vel)
            net.send()
        end

        if driver:keyDown(IN_KEY.ATTACK2) and t >= nextMissile and missiles > 0 then
            nextMissile = t + MissileDelay
            missiles = missiles - 1
            regen[#regen + 1] = t + MissileRegen
            local muzzle = base:localToWorld(modelPoint(RACKS[rack]))
            rack = rack % #RACKS + 1
            local m = {kind = 1, p0 = muzzle, dir = nose, v0 = MissileStart * Scale, vmax = MissileSpeed * Scale, acc = MissileAccel * Scale, born = t, by = driver}
            m.rampT = (m.vmax - m.v0) / m.acc
            shellId = (shellId + 1) % 65536
            shells[shellId] = m
            net.start("bd_fire")
            net.writeUInt(shellId, 16)
            net.writeUInt(1, 2)
            net.writeVector(muzzle)
            net.writeVector(nose * m.v0)
            net.send()
        end
        for i = #regen, 1, -1 do
            if t >= regen[i] then
                table.remove(regen, i)
                missiles = math.min(MissileCount, missiles + 1)
            end
        end
    end

    -- every shot flies a little further each tick and is traced along the way, so it can't skip through things
    local function fly(dt)
        local t = timer.curtime()
        for id, sh in pairs(shells) do
            local life = sh.kind == 0 and ShellLife or MissileLife
            if t - sh.born > life then
                shells[id] = nil
            else
                local from, to, vel
                if sh.kind == 0 then
                    from, to = sh.pos, sh.pos + sh.vel * dt
                else
                    from, to = missilePos(sh, t - sh.born - dt), missilePos(sh, t - sh.born)
                    if t - sh.born < dt then from = sh.p0 end
                end
                local tr = trace.line(from, to, function(e) return e ~= base and e ~= seat and e ~= sh.by end, MASK.SHOT)
                if tr.Hit then
                    shells[id] = nil
                    if not tr.HitSky then
                        local dir = (to - from):getNormalized()
                        if sh.kind == 0 then hurt(tr, dir, DirectDamage, BlastDamage, BlastRadius)
                        else hurt(tr, dir, MissileDamage, MissileBlast, MissileRadius) end
                        net.start("bd_hit")
                        net.writeUInt(id, 16)
                        net.writeUInt(sh.kind, 2)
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

    local nextSend = 0
    hook.add("tick", "bd_server", function()
        if not isValid(base) or not isValid(seat) then
            if base or seat then
                say("gone", "the base was removed, respawn the chip to rebuild it.")
                return
            end
            build()
            return
        end
        local t, dt = timer.curtime(), game.getTickInterval()

        local d = seat:getDriver()
        if not isValid(d) then d = nil end
        if d ~= driver then
            if isValid(driver) then
                net.start("bd_cam")
                net.writeUInt(0, 16)
                net.send(driver)
                pcall(enableHud, driver, false)
            end
            driver = d
            aimDir = nil
            pick, locked = nil, false
            sendTarget()
            if d then
                engaged = true
                if base:isFrozen() then base:enableMotion(true) end
                pcall(enableHud, d, true)
                net.start("bd_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(d)
            end
        end
        -- locked on a target: the nose goes to where a shot has to be aimed to meet it
        local lockAt = locked and pickPoint()
        if lockAt and driver then
            local muzzle = base:localToWorld(modelPoint(MuzzlePoint))
            aimDir = (leadTo(muzzle, lockAt, ShellSpeed, 0) - muzzle):getNormalized()
        end
        if pick and pick.ent and not isValid(pick.ent) and t >= nextTarget then
            nextTarget = t + 0.1
            pick, locked = nil, false
            sendTarget()
        end
        if engaged and not base:isFrozen() then physics(dt) end
        fire(t)
        fly(dt)

        if t >= nextSend then
            nextSend = math.max(nextSend + 1 / SendRate, t)
            net.start("bd_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(engaged)
            net.writeFloat(speedFrac)
            net.writeUInt(missiles, 4)
            net.writeBool(driver ~= nil)
            if driver then
                net.writeUInt(driver:entIndex(), 16)
                net.writeBool(t >= nextShot)
            end
            net.send(nil, true)
        end
    end)
end

-- the body
if CLIENT then
    local S = {base = 0, speed = 0, missiles = 4}
    local base
    local holo, meshes = {}, {}
    local mats = {}
    local snd = {}

    net.receive("bd_state", function()
        S.base = net.readUInt(16)
        BDBase = S.base
        S.powered = net.readBool()
        S.speed = net.readFloat()
        S.missiles = net.readUInt(4)
        if net.readBool() then
            S.driver = net.readUInt(16)
            S.ready = net.readBool()
        else
            S.driver = nil
        end
    end)

    local function loadMaterials()
        local ok, err = pcall(function()
            local m = material.create("VertexLitGeneric")
            m:setTextureURL("$basetexture", TexURL.hull, function(_, _, _, _, layout)
                if layout then layout(0, 0, 1024, 1024) end
            end)
            mats.hull = m
        end)
        if not ok then print("Battledrone: texture error " .. tostring(err)) end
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
                pcall(setupPermissionRequest, {"http.get"}, "Battledrone downloads its model from GitHub.", true)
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
        pcall(bass.loadURL, url, flags, function(s)
            if not s then return end
            snd[key] = s
            pcall(s.pause, s)
            pcall(s.setFade, s, 200, SoundRange)
            if setup then setup(s) end
        end)
    end

    local function removeAll()
        for _, h in pairs(holo) do if isValid(h) then h:remove() end end
        holo = {}
    end

    local function makeHolos()
        local h = hologram.create(base:getPos(), base:getAngles(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        h:setNoDraw(true)
        h:setParent(base)
        h:setLocalPos(modelPoint(V0))
        h:setLocalAngles(Angle(0, FrontYaw, 0))
        holo.hull = h
    end

    local applied = {}
    local function applyMeshes()
        for name, h in pairs(holo) do
            local m = meshes[name]
            local mat = m and mats[m.mat]
            if m and mat and applied[h] ~= m then
                applied[h] = m
                if name == "hull" then print("Battledrone: model showing.") end
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                h:setRenderBounds(Vector(-250, -250, -100) * (Scale / 39.37), Vector(250, 250, 300) * (Scale / 39.37))
                h:setNoDraw(false)
            end
        end
    end

    loadMaterials()
    -- until the textures are ready the model is not shown
    timer.create("bd_loadsounds", 1, 0, function()
        if not hasPermission("bass.loadURL", HumURL) then return end
        timer.remove("bd_loadsounds")
        loadSound("hum", HumURL, "3d mono noblock noplay", function(s) s:setLooping(true) end)
        loadSound("spot", SpotURL, "3d mono noblock noplay")
        loadSound("engage", EngageURL, "3d mono noblock noplay")
        loadSound("dismiss", DismissURL, "3d mono noblock noplay")
        loadSound("damaged", DamagedURL, "3d mono noblock noplay")
    end)

    local WARNKEY = {"spot", "engage", "dismiss"}
    net.receive("bd_warn", function()
        local s = snd[WARNKEY[net.readUInt(3)]]
        if s and isValid(base) then
            pcall(function()
                s:setPos(base:getPos())
                s:setVolume(WarningVolume)
                s:setTime(0)
                s:play()
            end)
        end
    end)

    net.receive("bd_crash", function()
        local pos = net.readVector()
        local s = snd.damaged
        if s and CrashSound then
            pcall(function()
                s:setPos(pos)
                s:setVolume(CrashVolume)
                s:setTime(0)
                s:play()
            end)
        end
    end)

    local humOn = false
    hook.add("think", "bd_client", function()
        if builder then
            if cpuAverage() < cpuMax() * 0.3 then
                local ok, done = pcall(builder)
                if not ok then print("Battledrone: model error " .. tostring(done)); builder = nil
                elseif done == true then builder = nil end
            end
        elseif not meshes.hull then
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
            if humOn then humOn = false; pcall(snd.hum.pause, snd.hum) end
            return
        end

        applyMeshes()

        local hum = snd.hum
        if hum then
            if S.powered ~= humOn then
                humOn = S.powered
                if humOn then pcall(hum.play, hum) else pcall(hum.pause, hum) end
            end
            if humOn then
                pcall(function()
                    hum:setPos(base:getPos())
                    hum:setVolume(EngineVolume)
                    hum:setPitch(EnginePitchMin + (EnginePitchMax - EnginePitchMin) * S.speed)
                end)
            end
        end
    end)

    hook.add("drawhud", "bd_hud", function()
        if not ShowHud or S.driver ~= player():entIndex() or not isValid(base) then return end
        local w, h = render.getGameResolution()
        local cx, cy = w / 2, h / 2
        render.setColor(Color(110, 255, 160, 220))
        render.drawLine(cx - 14, cy, cx - 5, cy)
        render.drawLine(cx + 5, cy, cx + 14, cy)
        render.drawLine(cx, cy - 14, cx, cy - 5)
        render.drawLine(cx, cy + 5, cx, cy + 14)
        render.setColor(Color(110, 255, 160, 230))
        render.setFont("Trebuchet24")
        local kph = base:getVelocity():getLength() / Scale * 3.6
        render.drawSimpleText(cx, h - 110, "MEVNAV BATTLEDRONE", 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph", 1)
        render.drawSimpleText(cx, h - 58, (S.ready and "GUN READY" or "GUN LOADING") .. "    MISSILES " .. S.missiles .. "/" .. MissileCount, 1)
    end)
end
