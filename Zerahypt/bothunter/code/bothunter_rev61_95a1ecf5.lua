-- TLF ER-BHc1 "Bothunter" from Zerahypt, by Zeke. Run by ZerahyptLoader, the settings live in the loader.
ShotURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/shot_e59ad652.wav"
HitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/hit_d7bc81b5.wav"
RushURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/speed_1401933e.wav"
ShowGuides = false

-- links to the model, textures and sounds
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/mesh_fa1c9c2f.txt"
TexURL = {
    hull = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/hull_b414d2c7.png",
    gun = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/gun_194c6885.png",
    misc = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/misc_514740c6.png",
}
HumURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/hum_b2f72def.wav"
WarnURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/warning_a235cfba.wav"

local V0 = Vector()

local function yawRot(v, yaw)
    local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    return Vector(v.x * c - v.y * s, v.x * s + v.y * c, v.z)
end

-- a point given in vehicle meters, as a position local to the baseplate
local function modelPoint(p)
    return yawRot(ModelOffset + p, FrontYaw) * Scale
end

-- weapon effects, camera, controls and targeting
if CLIENT then
    local shells, fx, mats, voices = {}, {}, {}, {shot = {}, hit = {}}
    local camBase, camDist, camWant = 0, CamDist, CamDist   -- camBase is only set while you are driving
    local camR, camU = Vector(0, 1, 0), Vector(0, 0, 1)

    -- a few copies of each sound so a new shot does not cut off the last one
    local function loadVoices(key, url, count)
        local list = voices[key]
        local function one(n)
            if n > count then return end
            pcall(bass.loadURL, url, "3d mono noblock noplay", function(s)
                if s then
                    list[#list + 1] = s
                    pcall(s.pause, s)
                    pcall(s.setFade, s, 600, key == "hit" and HitRange or GunfireRange)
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
    timer.create("bh_sounds", 1, 0, function()
        if not hasPermission("bass.loadURL", ShotURL) then return end
        timer.remove("bh_sounds")
        loadVoices("shot", ShotURL, 2)
        loadVoices("hit", HitURL, 3)
    end)

    -- wind noise that follows how fast the body is moving
    local rush, rushAsked, rushOn, lastPos, speed = nil, false, false, nil, 0
    hook.add("think", "bh_rush", function()
        local b = BHBase and BHBase > 0 and entity(BHBase) or nil
        if not isValid(b) then
            if rushOn then rushOn = false; pcall(rush.pause, rush) end
            lastPos = nil
            return
        end
        if not rushAsked and hasPermission("bass.loadURL", RushURL) then
            rushAsked = true
            pcall(bass.loadURL, RushURL, "3d mono noblock noplay", function(s)
                if not s then return end
                rush = s
                pcall(s.pause, s)
                pcall(s.setLooping, s, true)
                pcall(s.setFade, s, 150, RushRange)
            end)
        end
        local pos, dt = b:getPos(), timer.frametime()
        if lastPos and dt > 0 then
            local v = (pos - lastPos):getLength() / dt / Scale
            speed = speed + (math.min(v, 200) - speed) * math.min(1, dt * 5)
        end
        lastPos = pos
        if not rush then return end
        local p = speed / RushFullSpeed
        if speed > 0.5 and RushVolume > 0 then
            if not rushOn then rushOn = true; pcall(rush.play, rush) end
            pcall(function()
                rush:setPos(pos)
                rush:setVolume(0.3 * math.min(1, p) * RushVolume)
                rush:setPitch(math.clamp(p, 0.5, 1))
            end)
        elseif rushOn then
            rushOn = false
            pcall(rush.pause, rush)
        end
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
        net.start("bh_mark")
        net.writeUInt(ent and ent:entIndex() or 0, 16)
        net.writeVector(ent and Vector() or pt or Vector())
        net.send()
    end

    hook.add("inputpressed", "bh_keys", function(button)
        if camBase == 0 then return end
        if button == SelectKey then markUnderCrosshair() return end
        for i, k in ipairs({InspectKey, PatrolKey, DismissKey, AttackKey, EscapeKey}) do
            if k and button == k then
                net.start("bh_vkey")
                net.writeUInt(i, 3)
                net.send()
                return
            end
        end
        local code = (button == AlarmKey and 1) or (button == SelectKey and 3)
            or (button == CycleKey and 4) or (button == LockKey and 5) or (button == FlightKey and 6) or (button == LowKey and 7)
        if not code then return end
        net.start("bh_key")
        net.writeUInt(code, 3)
        net.send()
    end)

    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "bh_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

    net.receive("bh_target", function()
        if not net.readBool() then tgt = nil return end
        tgt = {idx = net.readUInt(16), pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn from the marked prop itself every frame, so it sticks to something that moves, and shows through walls
    hook.add("drawhud", "bh_target", function()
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
        {"W / S", "drive"}, {"A / D", "turn"}, {"O", "hover / flight"}, {"I", "low / normal height"}, {"Shift / Ctrl", "up / down (flight)"}, {"Mouse", "aim"}, {"Left click", "fire"},
        {"Scroll", "zoom"}, {"Middle click", "lock / release target"}, {"C", "next player"},
        {"V", "guns follow target"}, {"1", "alarm (chase)"}, {"2", "voice: inspect"}, {"3", "voice: patrol"}, {"4", "voice: dismiss"}, {"5", "voice: attack"}, {"6", "voice: escape"}, {"E", "get out"},
    }

    local AI_HELP = {
        {"!Roam [N]", "roam N units, 0 = anywhere"}, {"!Invest [name]", "go to pointer or player"}, {"!InvestL [name]", "watch a player from far"},
        {"!Attack [name]", "attack pointer or player"}, {"!AttackF [name]", "attack, no damage"}, {"!Chase [name]", "follow for 30 s"}, {"!ChaseL [name]", "follow until told"}, {"!Low", "back off, stay low 60 s"},
        {"!Down", "give up"}, {"!Stop", "park"}, {"!Debug [topic]", "nav, aim, state, range, trail, all, off"},
    }
    hook.add("drawhud", "bh_help", function()
        if not ShowKeys then return end
        local driving = camBase ~= 0
        if not driving and (player() ~= owner() or not BHBase or BHBase == 0) then return end
        local list, w, col = KEYS_HELP, 230, 135
        if not driving then list, w, col = AI_HELP, 380, 175 end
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

    net.receive("bh_fire", function()
        local id, pos, vel = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = {p0 = pos, vel = vel, t0 = t}
        fx[#fx + 1] = {kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.12}
        play("shot", pos, ShotVolume)
    end)

    net.receive("bh_hit", function()
        local id, pos, normal = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = nil
        fx[#fx + 1] = {kind = "boom", pos = pos + normal * 12, normal = normal, t0 = t, dur = 0.5, seed = id}
        fx[#fx + 1] = {kind = "smoke", pos = pos + normal * 20, t0 = t, dur = SmokeTime, seed = id}
        play("hit", pos, HitVolume)
    end)

    local aimSent = 0

    net.receive("bh_cam", function() camBase = net.readUInt(16)
        tgt = nil end)

    hook.add("mousewheeled", "bh_zoom", function(delta)
        if camBase == 0 then return end
        camWant = math.clamp(camWant - delta * CamStep, CamMin, CamMax)
    end)

    -- the camera looks straight along your aim through a point above the vehicle, so the crosshair is where the gun goes
    local camH = CamHeight
    hook.add("calcview", "bh_cam", function(pos, ang)
        if camBase == 0 then return end
        local b = entity(camBase)
        if not isValid(b) then return end
        camDist = camDist + (camWant - camDist) * math.min(1, timer.frametime() * 10)
        camH = camH + ((BHLow and LowCamHeight or CamHeight) - camH) * math.min(1, timer.frametime() * 8)
        local pivot = b:getPos() + Vector(0, 0, camH)
        local fwd = ang:getForward()
        local eye = pivot - fwd * camDist
        local tr = trace.line(pivot, eye, function(e) return e ~= b and not e:isPlayer() and e:getClass() ~= "prop_vehicle_prisoner_pod" end)
        if tr.Hit then eye = tr.HitPos + fwd * 10 end
        -- the gun aims with the camera's own angles, the same way the mechs do
        local t = timer.curtime()
        if t - aimSent >= 1 / SendRate then
            aimSent = t
            net.start("bh_aim")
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

    local HOT, EMBER = Color(255, 220, 170), Color(255, 96, 49)

    hook.add("postdrawtranslucentrenderables", "bh_weapon", function(depth, sky)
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
            elseif f.kind == "boom" then
                local fade = 1 - age
                sprite(f.pos, ImpactSize * (0.6 + age), faded(HOT, fade * fade))
                sprite(f.pos, ImpactSize * (1.0 + age), faded(EMBER, fade))
                for j = 1, 10 do
                    local th, ph = noise(f.seed, j) * math.pi * 2, noise(f.seed, j + 20) * math.pi * 0.5
                    local d = (Vector(math.cos(th) * math.cos(ph), math.sin(th) * math.cos(ph), math.sin(ph) * 0.8) + f.normal):getNormalized()
                    beam(f.pos + d * ImpactSize * age * 0.8, f.pos + d * ImpactSize * (0.2 + age * 1.2), 8, faded(EMBER, fade))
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

-- hover, driving, turret, gun and targeting
if SERVER then
    local lowOn = false
    local function camH() return lowOn and LowCamHeight or CamHeight end
    local base, seat, driver
    local engaged = false
    local aimYaw, aimPitch, barrelHit = 0, 0, Vector()
    local speedFrac, lastShot, nextShot = 0, -100, 0
    local seen, nextScan = {}, 0
    local shells, shellId = {}, 0
    local said = {}
    local aimDir
    local keyAt = 0
    local lastSpot = -100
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
        net.start("bh_target")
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

    local function selectAim()
        if not aimDir then return end
        local eye = base:getPos() + Vector(0, 0, camH())
        local tr = trace.line(eye, eye + aimDir * AimDistance, function(e) return e ~= base and e ~= seat and e ~= driver end)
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

    -- the pilot's client found what the crosshair is on and sent it. Marking the same prop again lets go of it
    net.receive("bh_mark", function(_, ply)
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

    local flightOn = false

    net.receive("bh_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if ply ~= driver or not isValid(base) then return end
        if code <= 2 then
            if t - keyAt < 0.4 then return end
            keyAt = t
            lastSpot = t
            net.start("bh_warn")
            net.send()
            return
        end
        if code == 6 then
            flightOn = not flightOn
            return
        end
        if code == 7 then
            lowOn = not lowOn
            return
        end
        if code == 3 then selectAim()
        elseif code == 4 then cyclePlayers()
        elseif code == 5 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

    net.receive("bh_vkey", function(_, ply)
        local i = net.readUInt(3)
        if ply ~= driver or not isValid(base) or i < 1 or i > 5 then return end
        local t = timer.curtime()
        if t - keyAt < 0.4 then return end
        keyAt = t
        net.start("bh_ai")
        net.writeUInt(i, 4)
        net.send()
    end)

    net.receive("bh_aim", function(_, ply)
        if ply ~= driver then return end
        aimDir = Angle(net.readFloat(), net.readFloat(), 0):getForward()
    end)

    local function say(key, msg)
        if said[key] then return end
        said[key] = true
        print("Bothunter: " .. msg)
    end

    local function solid(e)
        return e ~= base and e ~= seat and not e:isPlayer()
    end
    local function target(e)
        return e ~= base and e ~= seat and e ~= driver
    end

    local function ground(from, reach)
        local mask = MASK.SOLID
        if HoverOverWater then mask = bit.bor(mask, MASK.WATER) end
        local tr = trace.line(from + Vector(0, 0, 20), from - Vector(0, 0, reach), solid, mask)
        if tr.Hit then return tr.HitPos.z end
    end

    local function build()
        local yaw = owner():getEyeAngles().y
        local at = chip():getPos() + Vector(math.cos(math.rad(yaw)), math.sin(math.rad(yaw)), 0) * 150
        local gz = ground(at + Vector(0, 0, 40), 2000)
        if gz then at = Vector(at.x, at.y, gz + (ParkHeight - ModelOffset.z) * Scale) end
        local ang = Angle(0, yaw - FrontYaw, 0)
        base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
        seat = prop.createSeat(at + Vector(0, 0, 6), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        base:setMass(1000)
        if not PlateCollision then
            -- the plate and seat pass through the world and props, the hover trace still finds the ground
            pcall(base.setCollisionGroup, base, COLLISION_GROUP.WORLD)
            pcall(seat.setCollisionGroup, seat, COLLISION_GROUP.WORLD)
        end
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        seat:setMaterial("models/effects/vol_light001")
        say("built", "built. Press E on the seat in the middle of the body.")
        local ok, err = pcall(enableHud, owner(), true)
        if not ok then say("hud", "could not switch the HUD on for the command list: " .. tostring(err)) end
    end

    local dbgOn = Debug == true or Debug == 1 or tostring(Debug):lower() == "yes" or tostring(Debug):lower() == "true"
    local dbgTypes = tostring(DebugType or "all"):lower()
    local function dbgWant(k) return dbgOn and (dbgTypes:find("all", 1, true) ~= nil or dbgTypes:find(k, 1, true) ~= nil) end
    local ai = {on = false, mode = "idle", move = Vector(), face = nil, fire = false, aimPt = nil, err = 999,
        range = 0, roaming = false, orbit = 1, orbitT = 0, chaseAt = 0, dbg = {nav = dbgWant("nav"), aim = dbgWant("aim"), state = dbgWant("state"), range = dbgWant("range"), trail = dbgWant("trail")}, dbgAt = {}}
    local holdZ
    local function physics(dt)
        local t = timer.curtime()
        local pos, v = base:getPos(), base:getVelocity()
        local nose = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local fwd = Vector(nose.x, nose.y, 0)
        if fwd:getLength() < 0.05 then fwd = Vector(1, 0, 0) end
        fwd = fwd:getNormalized()
        local up = Vector(0, 0, 1)
        local left = up:cross(fwd)

        local thr, turn, climb = 0, 0, 0
        local strafeIn = 0
        if not driver and ai.on then
            thr = math.clamp(ai.move:dot(fwd), -1, 1)
            strafeIn = math.clamp(ai.move:dot(left), -1, 1)
            local f = ai.face
            if f then
                turn = math.clamp(math.deg(math.atan2(fwd.x * f.y - fwd.y * f.x, fwd:dot(f))) / 25, -1, 1)
            end
        end
        if driver then
            if driver:keyDown(IN_KEY.FORWARD) then thr = thr + 1 end
            if driver:keyDown(IN_KEY.BACK) then thr = thr - 1 end
            if driver:keyDown(IN_KEY.MOVELEFT) then turn = turn + 1 end
            if driver:keyDown(IN_KEY.MOVERIGHT) then turn = turn - 1 end
            if flightOn then
                if driver:keyDown(ClimbKeyUp) then climb = climb + 1 end
                if driver:keyDown(ClimbKeyDown) then climb = climb - 1 end
                if LookClimb and thr > 0 and aimDir then
                    local p = (aimDir:getAngle().p + 180) % 360 - 180
                    local m = math.abs(p) - LookDeadzone
                    if m > 0 then climb = climb + math.clamp(m / math.max(LookClimbAngle - LookDeadzone, 1), 0, 1) * (p < 0 and 1 or -1) end
                end
                climb = math.clamp(climb, -1, 1)
            end
        end

        local g = -physenv.getGravity().z
        local mid = pos + up * (ModelOffset.z * Scale)
        local reach = HoverReach * Scale
        local gF, gA = ground(mid + fwd * (2 * Scale), reach), ground(mid - fwd * (2 * Scale), reach)
        local gz = gF
        if gA and (not gz or gA > gz) then gz = gA end

        local lift = 0
        local maxFall = MaxFall * Scale
        if flightOn and driver then
            -- flight: climb keys and looking set a vertical speed, otherwise the height it is at is held. The ground only sets the lowest height.
            local floorZ = gz and (gz + (lowOn and LowHeight or HoverHeight) * Scale)
            if not holdZ then holdZ = mid.z end
            if climb ~= 0 then
                local wantVz = climb * ClimbSpeed * Scale
                if floorZ and mid.z <= floorZ and wantVz < 0 then wantVz = 0 end
                local ra = Accel * Scale
                lift = math.clamp(g + math.clamp((wantVz - v.z) / dt, -ra, ra), 0, g * (1 + HoverLift))
                holdZ = mid.z
            else
                if floorZ and holdZ < floorZ then holdZ = floorZ end
                local wanted = holdZ + math.sin(t * 1.7) * HoverBob * Scale
                lift = math.clamp(g + HoverStrength * (wanted - mid.z) - HoverDamp * v.z, 0, g * (1 + HoverLift))
            end
        elseif gz then
            holdZ = nil
            local height = (driver or ai.on) and (lowOn and LowHeight or HoverHeight) or ParkHeight
            local wanted = (height + math.sin(t * 1.7) * HoverBob) * Scale
            lift = math.clamp(g + HoverStrength * (wanted - (mid.z - gz)) - HoverDamp * v.z, 0, g * (1 + HoverLift))
        else
            holdZ = nil
            if not driver then
                -- left in the air: it sinks gently until the ground is in reach
                lift = math.clamp(g + (-LandSpeed * Scale - v.z) * 4, 0, g * (1 + HoverLift))
            end
        end
        if v.z < -maxFall then lift = math.max(lift, g + (-maxFall - v.z) * 4) end

        local vf, vs = v:dot(fwd), v:dot(left)
        local top = MaxSpeedKph / 3.6 * Scale
        local af
        if thr ~= 0 then
            local want = thr > 0 and top * thr or top * ReverseFrac * thr
            local rate = ((want * vf < 0 or math.abs(vf) > math.abs(want)) and Brake or Accel) * Scale
            af = math.clamp((want - vf) / dt, -rate, rate)
        else
            af = -vf * (driver and CoastDrag or 3)
        end
        local as = -vs * SideGrip
        if strafeIn ~= 0 then as = math.clamp((strafeIn * top * AIStrafeFrac - vs) / dt, -Accel * Scale, Accel * Scale) end
        if not gz and not flightOn then af, as = af * 0.3, as * 0.3 end
        speedFrac = math.min(1, math.abs(vf) / top)
        base:applyForceCenter((fwd * af + left * as + up * lift) * (base:getMass() * dt))

        local slope = 0
        if GroundTilt and gF and gA and not (flightOn and driver) then
            slope = math.clamp(math.deg(math.atan((gF - gA) / (4 * Scale))), -MaxTilt, MaxTilt)
        end
        local bank = turn * BankDegrees * math.min(1, math.abs(vf) / (top * 0.5))
        local want = (up - fwd * math.tan(math.rad(slope)) + left * math.tan(math.rad(bank))):getNormalized()
        local bu, bf, bl = base:getUp(), base:getForward(), -base:getRight()
        local axis = bu:cross(want)
        local s = axis:getLength()
        local ang = math.deg(math.atan2(s, bu:dot(want)))
        local av = Vector()
        if s > 0.001 then
            axis = axis / s
            av = Vector(axis:dot(bf), axis:dot(bl), 0) * math.min(180, ang * Uprighting)
        elseif ang > 90 then
            av = Vector(180, 0, 0)
        end
        av.z = turn * TurnRate
        base:addAngleVelocity((av - base:getAngleVelocity()) * math.min(1, dt * TurnResponse))
    end

    local function aim(dt)
        local pivot = base:localToWorld(modelPoint(TurretPivot + GunPivot))
        local wantYaw, wantPitch = 0, 0
        local lockAt = locked and pickPoint()
        if not driver then lockAt = ai.on and ai.aimPt or nil end
        if lockAt then lockAt = leadTo(pivot, lockAt, ShellSpeed, ShellGravity) end
        if (driver and (aimDir or lockAt)) or (not driver and lockAt) then
            local eye = base:getPos() + Vector(0, 0, camH())
            local hit = lockAt or trace.line(eye, eye + aimDir * AimDistance, target).HitPos
            local l = yawRot(base:worldToLocal(base:getPos() + (hit - pivot):getNormalized()), -FrontYaw)
            wantYaw = math.deg(math.atan2(l.y, l.x))
            wantPitch = math.clamp(-math.deg(math.asin(math.clamp(l.z, -1, 1))), -GunUp, GunDown)
        end
        if wantYaw ~= wantYaw then wantYaw = 0 end
        if wantPitch ~= wantPitch then wantPitch = 0 end
        if aimYaw ~= aimYaw or aimPitch ~= aimPitch then aimYaw, aimPitch = 0, 0 say("nan", "the turret angle became invalid and was reset.") end
        ai.err = math.abs((wantYaw - aimYaw + 180) % 360 - 180) + math.abs(wantPitch - aimPitch)
        local step = TurretSpeed * dt
        aimYaw = (aimYaw + math.clamp((wantYaw - aimYaw + 180) % 360 - 180, -step, step) + 180) % 360 - 180
        aimPitch = aimPitch + math.clamp(wantPitch - aimPitch, -step, step)
        if not driver and not ai.fire then return end

        local d = yawRot(Angle(aimPitch, aimYaw, 0):getForward(), FrontYaw)
        local dir = base:localToWorld(d) - base:getPos()
        local muzzle = pivot + dir * (MuzzleLength * Scale)
        barrelHit = trace.line(muzzle, muzzle + dir * AimDistance, target).HitPos

        local t = timer.curtime()
        if not ((driver and driver:keyDown(FireKey)) or ai.fire) or t < nextShot then return end
        nextShot = t + ReloadTime
        lastShot = t

        if GunSpread > 0 then
            local a = dir:getAngle()
            dir = Angle(a.p + (math.random() * 2 - 1) * GunSpread, a.y + (math.random() * 2 - 1) * GunSpread, 0):getForward()
        end
        local vel = dir * (ShellSpeed * Scale)
        shellId = (shellId + 1) % 65536
        shells[shellId] = {pos = muzzle, vel = vel, born = t, by = driver, fake = (not driver) and ai.fake or nil}
        if Recoil > 0 then base:applyForceCenter(dir * (-Recoil * base:getMass())) end
        net.start("bh_fire")
        net.writeUInt(shellId, 16)
        net.writeVector(muzzle)
        net.writeVector(vel)
        net.send()
    end

    local function hurt(tr, dir)
        local ok, err = pcall(game.bulletDamage, tr.HitPos - dir * 8, dir, DirectDamage, 1, 20, 32, Vector(), 0, base)
        if not ok then say("bullet", "no permission to damage what the shell hits (game.bulletDamage).") end
        if BlastDamage > 0 then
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
                local tr = trace.line(sh.pos, to, function(e) return e ~= base and e ~= seat and e ~= sh.by end, MASK.SHOT)
                if tr.Hit then
                    shells[id] = nil
                    if not tr.HitSky then
                        if not sh.fake then hurt(tr, sh.vel:getNormalized()) end
                        net.start("bh_hit")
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

    -- looks around twice a second and sounds the alarm for anyone new in sight
    local function scan(t)
        if not WarningSound or t < nextScan then return end
        nextScan = t + 0.5
        if not driver and not SpotWhenEmpty then return end
        local list = {}
        pcall(function()
            for _, e in ipairs(find.allPlayers()) do list[#list + 1] = e end
            for _, e in ipairs(find.byClass("npc_*")) do list[#list + 1] = e end
        end)
        local from = base:localToWorld(modelPoint(TurretPivot + GunPivot))
        local fresh = false
        for _, e in ipairs(list) do
            if isValid(e) and e ~= driver and (SpotWhenEmpty and e ~= owner() or driver) and e:getHealth() > 0 then
                local to = e:getPos() + Vector(0, 0, 40)
                if from:getDistance(to) <= SpotRange * Scale then
                    local tr = trace.line(from, to, target, MASK.SHOT)
                    if not tr.Hit or tr.Entity == e then
                        if not seen[e] or t - seen[e] > SpotForget then fresh = true end
                        seen[e] = t
                    end
                end
            end
        end
        if fresh and t - lastSpot >= SpotCooldown then
            lastSpot = t
            net.start("bh_warn")
            net.send()
        end
    end

    -- ===== AI mode: runs whenever nobody is in the seat and a chat command has given it something to do =====
    local function flat(v) return Vector(v.x, v.y, 0) end
    -- its own random numbers. The game's math.random starts from the same state every spawn, which made roaming repeat the same route
    local rs = (os.time() * 7 + math.floor(timer.curtime() * 1000) * 31 + chip():entIndex() * 7919) % 2147483646 + 1
    local function rnd()
        rs = (rs * 16807) % 2147483647
        return rs / 2147483647
    end
    -- debug text goes to the owner's console only, not chat
    local logN, logT = 0, 0
    local function dlog(msg)
        local t = timer.curtime()
        if t < (ai.netCool or 0) then return end
        if t - logT >= 1 then logT, logN = t, 0 end
        logN = logN + 1
        if logN > 6 then return end
        local ok = pcall(function()
            net.start("bh_log")
            net.writeString(msg)
            net.send(owner())
        end)
        if not ok then ai.netCool = t + 2 end
    end
    local function vs(v) return string.format("%.0f,%.0f,%.0f", v.x, v.y, v.z) end
    -- console debug, switched on with !debug nav / aim / state. A key and a gap in seconds keep repeating lines from flooding the console
    local function dbg(kind, msg, key, every)
        if not ai.dbg[kind] then return end
        if key then
            local t = timer.curtime()
            if t - (ai.dbgAt[key] or -99) < every then return end
            ai.dbgAt[key] = t
        end
        dlog("Bothunter debug [" .. kind .. "]: " .. msg)
    end
    local SNAMES = {"inspect", "patrol", "dismiss", "attack", "escape", "chase"}
    local function aiSound(i)
        dbg("state", "sound: " .. SNAMES[i])
        net.start("bh_ai")
        net.writeUInt(i, 4)
        net.send()
    end
    local function eligible(e)
        if not isValid(e) or e == base or e == seat then return false end
        if e:isPlayer() or e:isNPC() then return e:getHealth() > 0 end
        local c = e:getClass()
        return c:sub(1, 5) == "prop_"
    end
    local function aiTargetPos()
        local e = ai.tent
        if e then
            if not eligible(e) then return nil end
            if e:isPlayer() or e:isNPC() then return e:getPos() + Vector(0, 0, 40) end
            return e:obbCenterW()
        end
        return ai.tpos
    end
    local function nearestThing(pos, radius)
        local best, bd
        pcall(function()
            for _, e in ipairs(find.inSphere(pos, radius)) do
                if eligible(e) then
                    local d = e:getPos():getDistance(pos)
                    if not bd or d < bd then best, bd = e, d end
                end
            end
        end)
        return best
    end
    local function hitMe(e) return target(e) and e ~= ai.tent end
    -- how much of a straight run is clear (0 to 1), checked at three heights. Gentle slopes don't count as walls
    local function dropAt(p, g0, along)
        local mask = MASK.SOLID
        if HoverOverWater then mask = bit.bor(mask, MASK.WATER) end
        local floorZ = g0 - AICliff * Scale - 0.9 * along
        local tr = trace.line(Vector(p.x, p.y, g0 + 30), Vector(p.x, p.y, floorZ), solid, mask)
        return not tr.Hit
    end
    local function runClear(from, to)
        local best = 1
        local d = flat(to - from)
        if AICliff > 0 then
            -- ground under the run: if it falls away faster than a slope could, the run ends there
            local mask = MASK.SOLID
            if HoverOverWater then mask = bit.bor(mask, MASK.WATER) end
            local t0 = trace.line(from + Vector(0, 0, 20), from - Vector(0, 0, 1500), solid, mask)
            local len0 = d:getLength()
            if t0.Hit and len0 > 1 then
                local g0 = t0.HitPos.z
                local n = math.min(5, math.ceil(len0 / (8 * Scale)))
                local w0 = Vector(-d.y, d.x, 0) / len0 * (AIHullHalf * Scale)
                for k = 1, n do
                    local f = k / n
                    if f - 1 / n >= best then break end
                    local p = from + d * f
                    local bad = dropAt(p, g0, len0 * f)
                    if not bad and len0 <= 40 * Scale then
                        bad = dropAt(p + w0, g0, len0 * f) or dropAt(p - w0, g0, len0 * f)
                    end
                    if bad then best = math.min(best, (f - 1 / n)) break end
                end
            end
        end
        local w = d:getLength() > 1 and Vector(-d.y, d.x, 0) / d:getLength() * (AIHullHalf * Scale) or Vector()
        for _, side in ipairs({0, 1, -1}) do
            for _, h in ipairs(AILowRay > 0 and {0, 1.5 * Scale, -AILowRay * HoverHeight * Scale} or {0, 1.5 * Scale}) do
                local o = Vector(0, 0, h) + w * side
                local tr = trace.line(from + o, to + o, hitMe, MASK.SOLID)
                if tr.Hit and tr.HitNormal.z < 0.7 and tr.Fraction < best then best = tr.Fraction end
            end
        end
        return best
    end
    -- room to move around a point: nothing within a few body-widths on any side
    local function roomAt(p)
        for _, a in ipairs({0, 90, 180, 270}) do
            local d = yawRot(Vector(1, 0, 0), a)
            local tr = trace.line(p, p + d * ((AIHullHalf + 2) * Scale), hitMe, MASK.SOLID)
            if tr.Hit and tr.HitNormal.z < 0.7 then return false end
        end
        return true
    end
    -- picks ground it can see a clear straight run to. If every pick is walled off it takes the longest clear stretch, stopping short of the wall
    local function newWaypoint()
        local me = base:getPos()
        local home = ai.range > 0 and (ai.home or me) or me
        local r = ai.range > 0 and ai.range or 6000
        local from = me + Vector(0, 0, ModelOffset.z * Scale)
        local bestP, bestLen = nil, 0
        -- a spot inside the roam range that may be out of direct sight, for route planning to reach. Used when it has ended up well outside its range, or nothing in view will do
        local function farSpot()
            for _ = 1, 16 do
                local a = rnd() * math.pi * 2
                local d = math.sqrt(rnd()) * r
                local c = home + Vector(math.cos(a), math.sin(a), 0) * d
                local gz = ground(Vector(c.x, c.y, me.z + 300), 4000)
                if gz and roomAt(Vector(c.x, c.y, from.z)) then return Vector(c.x, c.y, gz) end
            end
        end
        if ai.range > 0 and flat(me - home):getLength() > r * 1.2 then
            local p = farSpot()
            if p then return p end
        end
        for _ = 1, 24 do
            local a = rnd() * math.pi * 2
            local d = math.sqrt(rnd()) * r
            local c = home + Vector(math.cos(a), math.sin(a), 0) * d
            local gz = ground(Vector(c.x, c.y, me.z + 300), 4000)
            if gz then
                local at = Vector(c.x, c.y, from.z)
                local f = runClear(from, at)
                local len = f * 0.85 * flat(at - from):getLength()
                if f >= 0.98 and len > 8 * Scale and roomAt(at) then return Vector(c.x, c.y, gz) end
                if len > bestLen and roomAt(from + (at - from) * (f * 0.85)) then bestP, bestLen = from + (at - from) * (f * 0.85), len end
            end
        end
        if bestP and bestLen > 8 * Scale then
            local gz = ground(Vector(bestP.x, bestP.y, me.z + 300), 4000)
            if gz then return Vector(bestP.x, bestP.y, gz) end
        end
        return farSpot()
    end
    -- horizontal move vector toward a point. It looks ahead as far as it needs to stop, bends round what it sees, slows to stop where asked, and brakes if its momentum is carrying it into something
    local function aiGo(dest, cruise, stopAt)
        ai.bent = false
        local t = timer.curtime()
        local pos = base:getPos()
        local to = flat(dest - pos)
        local dist = to:getLength()
        if dist < 1 then return Vector(), 0, Vector(1, 0, 0) end
        local dir = to / dist
        local v = base:getVelocity()
        local sp = math.sqrt(v.x * v.x + v.y * v.y)
        local BU = Brake * Scale
        local hull = AIHullHalf * Scale
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local function run(d, len) return runClear(mid, mid + d * len) * len end

        -- momentum: something close in the direction it is actually travelling means brake now
        local slow = 1
        if sp > 0.5 * Scale then
            local vdir = Vector(v.x, v.y, 0) / sp
            local stop = sp * sp / (2 * BU)
            local lv = stop * 1.3 + hull + Scale
            local cdv = run(vdir, lv)
            if cdv < lv * 0.98 then
                ai.bent = true
                if cdv < stop * 1.15 + hull then return vdir * -1, dist, to / dist end
                slow = 0.15
            end
        end

        local L = math.min(math.max(dist, 2 * Scale), 2500)
        local fwdClear = run(dir, L) / L
        if ai.steerUntil and t < ai.steerUntil then
            -- keeps the heading it picked a moment ago so it doesn't flick between two ways round
            dir = ai.steerDir
            ai.bent = true
            fwdClear = run(dir, L) / L
        elseif fwdClear < 0.95 then
            local bestA, bestS, bestC = 0, -1, fwdClear
            for _, a in ipairs({25, -25, 50, -50, 80, -80, 115, -115}) do
                local c = run(yawRot(dir, a), L) / L
                local score = c * (0.6 + 0.4 * math.cos(math.rad(a)))
                if score > bestS then bestA, bestS, bestC = a, score, c end
            end
            dir = yawRot(dir, bestA)
            ai.steerDir, ai.steerUntil = dir, t + 0.7
            ai.bent = true
            fwdClear = bestC
        end
        -- the fastest it can go and still stop short of the wall ahead, or of where it is meant to stop
        local room = (fwdClear < 0.95 and fwdClear * L or 1e9) - hull * 1.15
        room = math.min(room, dist - (stopAt or 0))
        local vmax = math.sqrt(2 * BU * math.max(room, 0)) * 0.8
        local top = MaxSpeedKph / 3.6 * Scale
        slow = math.min(slow, math.clamp(vmax / top / math.max(cruise, 0.05), room > 0 and 0.12 or 0, 1))
        return dir * (cruise * slow), dist, to / dist
    end
    -- is b at a height a vehicle could really get to from a? Flat ground, or a slope of up to about 40 degrees. A tunnel under the surface is never "close" to the road above it
    local function zOK(a, b)
        return math.abs(a.z - b.z) <= 5 * Scale + 0.9 * flat(a - b):getLength()
    end
    -- ===== getting round walls: an A* search over a grid of ground points, a few steps a tick, so a target behind a wall gets a real route =====
    local function cpuOk()
        local ok1, a = pcall(cpuAverage)
        local ok2, m = pcall(cpuMax)
        if ok1 and ok2 and a and m then return a < m * 0.45 end
        return true
    end
    local function pfKey(ix, iy) return (ix + 2048) * 4096 + (iy + 2048) end
    local function pfGround(pf, ix, iy)
        local k = pfKey(ix, iy)
        local v = pf.gz[k]
        if v == nil then
            v = ground(Vector(pf.ox + ix * pf.cell, pf.oy + iy * pf.cell, pf.refz + 300), 4000) or false
            pf.gz[k] = v
        end
        return v
    end
    local function edgeOK(a, b)
        local d = flat(b - a)
        local len = d:getLength()
        if len < 1 then return true end
        local w = Vector(-d.y, d.x, 0) / len * (AIHullHalf * Scale * 0.8)
        for _, o in ipairs({Vector(), w, w * -1}) do
            local tr = trace.line(a + o, b + o, hitMe, MASK.SOLID)
            if tr.Hit and tr.HitNormal.z < 0.7 then return false end
        end
        return true
    end
    local function pfStart(dest, t)
        local pos = base:getPos()
        local g0 = ground(pos + Vector(0, 0, 50), 800) or (pos.z - HoverHeight * Scale)
        local cell = 3.5 * Scale
        local dist = flat(dest - pos):getLength()
        local pf = {dest = dest, cell = cell, ox = pos.x, oy = pos.y, refz = pos.z, lift = pos.z - g0 + ModelOffset.z * Scale,
            R = math.min(math.ceil(math.max(dist * 1.6, 2500) / cell), 40),
            gix = math.floor((dest.x - pos.x) / cell + 0.5), giy = math.floor((dest.y - pos.y) / cell + 0.5),
            g = {[pfKey(0, 0)] = 0}, parent = {}, closed = {}, gz = {[pfKey(0, 0)] = g0}, open = {{0, 0, 0}}, n = 0, bestH = 1e18}
        ai.pf, ai.pfT = pf, t
        return pf
    end
    -- one step. Returns "done", "fail", or nothing yet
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
        local cz = pfGround(pf, ix, iy)
        local cx, cy = pf.ox + ix * pf.cell, pf.oy + iy * pf.cell
        local here = Vector(cx, cy, cz + pf.lift)
        local h = math.sqrt((cx - pf.dest.x) ^ 2 + (cy - pf.dest.y) ^ 2)
        if h < pf.bestH then pf.bestH, pf.best = h, {ix, iy} end
        if h < pf.cell * 1.6 and edgeOK(here, Vector(pf.dest.x, pf.dest.y, here.z)) then
            pf.goal = {ix, iy}
            return "done"
        end
        if pf.n > 700 then return "fail" end
        for dx = -1, 1 do
            for dy = -1, 1 do
                local nx, ny = ix + dx, iy + dy
                local nk = pfKey(nx, ny)
                if (dx ~= 0 or dy ~= 0) and math.abs(nx) <= pf.R and math.abs(ny) <= pf.R and not pf.closed[nk] then
                    local nz = pfGround(pf, nx, ny)
                    if nz and math.abs(nz - cz) < 2.5 * Scale then
                        local g2 = pf.g[ck] + ((dx ~= 0 and dy ~= 0) and 1.414 or 1) * pf.cell
                        if not pf.g[nk] or g2 < pf.g[nk] then
                            local there = Vector(pf.ox + nx * pf.cell, pf.oy + ny * pf.cell, nz + pf.lift)
                            if edgeOK(here, there) then
                                local ex, ey = math.abs(nx - pf.gix), math.abs(ny - pf.giy)
                                pf.g[nk], pf.parent[nk] = g2, ck
                                pf.open[#pf.open + 1] = {nx, ny, g2 + 1.3 * (math.max(ex, ey) + 0.414 * math.min(ex, ey)) * pf.cell}
                            end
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
            pts[#pts + 1] = Vector(pf.ox + x * pf.cell, pf.oy + y * pf.cell, pf.gz[k] or pf.refz)
            k, guard = pf.parent[k], guard + 1
        end
        local out = {}
        for i = #pts - 1, 1, -1 do out[#out + 1] = pts[i] end
        return out
    end
    -- like aiGo, but plans a route round walls when the straight run to the point is blocked
    local function aiNavGo(dest, cruise, stopAt)
        local t = timer.curtime()
        local pos = base:getPos()
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local dist = flat(dest - pos):getLength()
        if t > (ai.directT or 0) then
            ai.directT = t + 0.25
            ai.direct = (dist < 3 * Scale and math.abs(dest.z - pos.z) < 5 * Scale) or (zOK(pos, dest) and runClear(mid, Vector(dest.x, dest.y, mid.z)) >= 0.95)
        end
        if ai.direct then
            ai.path, ai.pf, ai.pathRem, ai.partial = nil, nil, nil, false
            return aiGo(dest, cruise, stopAt)
        end
        local moved = not ai.pathDest or flat(dest - ai.pathDest):getLength() > 5 * Scale
        if not ai.pf and (not ai.path or (moved and t - (ai.pfT or -99) > 1.5)) and t > (ai.pathFailT or -99) + 5 then
            pfStart(dest, t)
            dbg("nav", string.format("straight run to (%s) is blocked, planning a route", vs(dest)))
        end
        if ai.pf then
            local n = 0
            while n < 4 and cpuOk() do
                n = n + 1
                local r = pfStep(ai.pf)
                if r == "done" then
                    local pf = ai.pf
                    local path = pfPath(pf, pf.goal[1], pf.goal[2])
                    path[#path + 1] = Vector(dest.x, dest.y, dest.z)
                    ai.path, ai.pathI, ai.pathDest, ai.partial, ai.pf = path, 1, dest, false, nil
                    dbg("nav", string.format("route found: %d points, searched %d cells", #path, pf.n))
                    break
                elseif r == "fail" then
                    local pf = ai.pf
                    ai.pf, ai.pathFailT = nil, t
                    if pf.best then
                        ai.path, ai.pathI, ai.pathDest, ai.partial = pfPath(pf, pf.best[1], pf.best[2]), 1, dest, true
                        ai.partialAt = nil
                        dbg("nav", string.format("no route to (%s) after %d cells, going to the closest reachable point instead", vs(dest), pf.n))
                    else
                        dbg("nav", "no route found")
                    end
                    break
                end
            end
        end
        local path = ai.path
        if not path or #path == 0 then return aiGo(dest, cruise, stopAt) end
        local i = ai.pathI
        if t > (ai.skipT or 0) then
            -- skip ahead when a later point on the route is already in clear view
            ai.skipT = t + 0.25
            for j = math.min(#path, i + 3), i + 1, -1 do
                if runClear(mid, Vector(path[j].x, path[j].y, mid.z)) >= 0.95 then ai.pathI, i = j, j break end
            end
        end
        if flat(path[i] - pos):getLength() < 3 * Scale and i < #path then
            i = i + 1
            ai.pathI = i
        end
        local rem = flat(path[i] - pos):getLength()
        for j = i, #path - 1 do rem = rem + flat(path[j + 1] - path[j]):getLength() end
        ai.pathRem = rem
        local last = i == #path
        if last and ai.partial and flat(path[i] - pos):getLength() < 3 * Scale then
            ai.partialAt = ai.partialAt or t
            if t - ai.partialAt > 10 then ai.unreachable = true end
        end
        ai.dest = path[i]
        local m, d, dir = aiGo(path[i], last and cruise or math.min(cruise, 0.7), last and (stopAt or 0) or -2 * Scale)
        return m, d, dir
    end
    -- ===== following a target that may drive off round corners: it keeps the route the target actually took (a trail of nodes) and drives that, rather than guessing with rays =====
    -- debug display of the nodes: 1 add (id, position), 2 state (id, state), 3 clear. States: 0 placed, 1 heading for it, 2 reached, 3 skipped, 4 bad
    local function trailSend(kind, id, a)
        if not ai.dbg.trail then return end
        local t = timer.curtime()
        if t < (ai.netCool or 0) then return end
        ai.nodesShown = true
        local ok = pcall(function()
            net.start("bh_node")
            net.writeUInt(kind, 2)
            if kind ~= 3 then net.writeUInt(id % 65536, 16) end
            if kind == 1 then net.writeVector(a) elseif kind == 2 then net.writeUInt(a, 3) end
            net.send(owner())
        end)
        if not ok then ai.netCool = t + 2 end
    end
    local function trailReset()
        if ai.nodesShown then
            ai.nodesShown = false
            trailSend(3)
        end
        ai.tm, ai.selfTrail, ai.retreat, ai.nodeMeta, ai.stuckNodes, ai.trailN = nil, nil, nil, nil, nil, nil
    end
    local function nodeState(meta, st)
        meta.state = st
        trailSend(2, meta.id, st)
    end
    local function followGo(tp, cruise, stopAt)
        local t = timer.curtime()
        local pos = base:getPos()
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local dist = flat(tp - pos):getLength()
        if t - (ai.followT or -9) > 1 then ai.nodeMeta, ai.retreat = nil, nil end
        ai.followT = t
        if t > (ai.fdT or 0) then
            ai.fdT = t + 0.2
            ai.fdirect = (dist < 3 * Scale and math.abs(tp.z - pos.z) < 5 * Scale) or (zOK(pos, tp) and runClear(mid, Vector(tp.x, tp.y, mid.z)) >= 0.95)
        end
        local tr, tm = ai.trail, ai.tm
        if ai.fdirect or not tr or not tm or #tr == 0 then
            if tr then ai.trailI = #tr end
            ai.nodeMeta, ai.retreat, ai.stuckNodes = nil, nil, nil
            ai.carrot = nil
            local m, d, dir = aiNavGo(tp, cruise, stopAt)
            if ai.path and ai.dest and ai.dest ~= tp then ai.carrot = ai.dest end
            ai.dest = tp
            return m, d, dir
        end
        -- going back along its own path after nodes it could not reach, to get back on the trail
        local rt = ai.retreat
        if rt then
            if t > rt.untilT or flat(rt.p - pos):getLength() < 3 * Scale then
                dbg("trail", "back on ground it knows, trying the trail again")
                ai.retreat = nil
            else
                ai.carrot = rt.p
                local m, d, dir = aiNavGo(rt.p, 0.7, -2 * Scale)
                ai.dest = tp
                return m, d, dir
            end
        end
        local I = math.min(math.max(ai.trailI or 1, 1), #tr)
        if t > (ai.ctT or 0) then
            ai.ctT = t + 0.2
            ai.ctClear = false
            for j = math.min(#tr, I + 10), I, -1 do
                if not tm[j].bad then
                    local c0 = tr[j]
                    if zOK(pos, c0) and runClear(mid, Vector(c0.x, c0.y, mid.z)) >= 0.95 then I, ai.ctClear = j, true break end
                end
            end
            if not ai.ctClear then
                -- nothing ahead in view: find where on the trail it actually is, on its own level, and carry on from the furthest node it can see from there
                local tried = 0
                for j = #tr, 1, -1 do
                    if not tm[j].bad then
                        local c0 = tr[j]
                        local fd = flat(c0 - pos):getLength()
                        if fd < 20 * Scale and zOK(pos, c0) then
                            tried = tried + 1
                            if runClear(mid, Vector(c0.x, c0.y, mid.z)) >= 0.95 then
                                I, ai.ctClear = j, true
                                dbg("trail", string.format("found its place on the trail again at node %d", tm[j].id), "reloc", 3)
                                break
                            end
                            if tried >= 12 then break end
                        end
                    end
                end
            end
            while tm[I].bad and I < #tr do I = I + 1 end
            ai.trailI = I
        end
        local meta, c = tm[I], tr[I]
        if ai.nodeMeta ~= meta then
            local old = ai.nodeMeta
            if old and not old.bad then
                nodeState(old, old.reached and 2 or 3)
                dbg("trail", string.format("node %d %s, closest approach %.0f units", old.id, old.reached and "reached" or "skipped, a later node was in clear view", old.best))
            end
            ai.nodeMeta, ai.nodeProgT, ai.nodeBest = meta, t, 1e9
            nodeState(meta, 1)
        end
        local d = flat(c - pos):getLength()
        if d < meta.best then meta.best = d end
        if d < ai.nodeBest - Scale then ai.nodeBest, ai.nodeProgT = d, t end
        if d < 3 * Scale and math.abs(c.z - pos.z) < 5 * Scale then
            meta.reached = true
            ai.stuckNodes = nil
            if I < #tr then
                I = I + 1
                ai.trailI = I
                meta, c = tm[I], tr[I]
            end
        end
        if t - ai.nodeProgT > AINodeStuckTime and not (I >= #tr and d < 6 * Scale) then
            meta.bad = true
            nodeState(meta, 4)
            ai.stuckNodes = (ai.stuckNodes or 0) + 1
            dbg("trail", string.format("node %d not reached for %d s, %.0f units away: marking it bad", meta.id, AINodeStuckTime, d))
            ai.nodeMeta = nil
            local st = ai.selfTrail
            if ai.stuckNodes >= 2 and st and #st > 2 then
                local back = math.min(#st - 1, 3 * (ai.stuckNodes - 1))
                local p = st[#st - back]
                ai.retreat = {p = p, untilT = t + 10}
                dbg("trail", string.format("still stuck, going back %d steps along its own path to (%s) to get back on the trail", back, vs(p)))
            end
            while I < #tr and tm[I].bad do I = I + 1 end
            ai.trailI, ai.ctT = I, 0
            return Vector(), d, Vector(1, 0, 0)
        end
        ai.carrot = c
        local last = I >= #tr
        local m, dd, dir
        if ai.ctClear then
            m, dd, dir = aiGo(c, last and cruise or math.min(cruise, 0.9), last and 0 or -2 * Scale)
        else
            m, dd, dir = aiNavGo(c, math.min(cruise, 0.9), -2 * Scale)
            if ai.path and ai.dest and ai.dest ~= c then ai.carrot = ai.dest end
        end
        ai.dest = tp
        return m, dd, dir
    end
    -- while watching it faces a little off the target, 15 to 30 degrees to one side, and picks a new angle now and then
    local function newFaceOff()
        return (rnd() < 0.5 and 1 or -1) * (AIWatchAngleMin + rnd() * (AIWatchAngleMax - AIWatchAngleMin))
    end
    -- what it does while watching something, like the game: stands still for a while, slides sideways, or shifts to a new spot, always facing the target and staying near it
    local function aiHold(tp, dist, dir, arrive, t)
        local side = Vector(-dir.y, dir.x, 0)
        local pos = base:getPos()
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local h = ai.hold
        if dist > arrive * 1.5 then
            ai.hold = nil
            ai.dest = tp
            return (aiGo(tp, 0.5, arrive))
        end
        if dist < arrive * 0.5 then
            ai.hold = nil
            if runClear(mid, mid - dir * (2.5 * Scale + AIHullHalf * Scale)) >= 0.95 then return dir * -0.35 end
            return Vector()
        end
        if not h or t > h.untilT then
            local prevKind = h and h.kind
            local r = rnd()
            if r < 0.3 then
                h = {kind = "pause", untilT = t + 1.5 + rnd() * 2.5}
            elseif r < 0.7 then
                h = {kind = "strafe", untilT = t + 1 + rnd() * 2, s = rnd() < 0.5 and 1 or -1}
            else
                local from = flat(pos - tp)
                if from:getLength() < 1 then from = dir * -1 end
                local p = flat(tp) + yawRot(from:getNormalized(), (rnd() * 2 - 1) * 70) * (arrive * (0.7 + rnd() * 0.6))
                h = {kind = "move", untilT = t + 5, p = Vector(p.x, p.y, pos.z)}
            end
            ai.hold = h
            if prevKind == "strafe" or prevKind == "move" then ai.faceOff = newFaceOff() end
            dbg("nav", "watching, now: " .. h.kind .. string.format(", facing %.0f deg off the target", ai.faceOff or 0))
        end
        if h.kind == "pause" then
            return Vector()
        elseif h.kind == "strafe" then
            local len = 2.5 * Scale + AIHullHalf * Scale
            if runClear(mid, mid + side * h.s * len) < 0.95 then h.s = -h.s end
            if runClear(mid, mid + side * h.s * len) < 0.95 then h.kind = "pause" return Vector() end
            return side * (0.35 * h.s)
        else
            ai.dest = h.p
            local m, d = aiGo(h.p, 0.3, 100)
            if d < 150 then h.untilT = t end
            return m
        end
    end
    -- a spot AILowBack units from the target on the side away from it, turning to the clearest way if a wall is there
    local function lowSpot(from)
        local pos = base:getPos()
        local away = flat(pos - from)
        if away:getLength() < 1 then away = Vector(1, 0, 0) end
        away = away:getNormalized()
        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
        local bestD, bestC = away, -1
        for _, a in ipairs({0, 40, -40, 80, -80, 120, -120, 180}) do
            local d = yawRot(away, a)
            local c = runClear(mid, mid + d * AILowBack)
            if c >= 0.95 then bestD, bestC = d, 1 break end
            if c > bestC then bestD, bestC = d, c end
        end
        return pos + bestD * (AILowBack * math.max(bestC, 0.3))
    end
    local function aiFinish(snd, park)
        if snd then aiSound(snd) end
        if ai.tent then
            local okP, isP = pcall(function() return isValid(ai.tent) and ai.tent:isPlayer() end)
            if okP and isP then
                ai.peekSeen = ai.peekSeen or {}
                ai.peekSeen[ai.tent] = timer.curtime() + AIInvestLargeCooldown
            end
        end
        ai.tent, ai.tpos, ai.phase, ai.search, ai.wp = nil, nil, nil, nil, nil
        ai.path, ai.pf, ai.hold = nil, nil, nil
        if not park and not ai.roaming then
            ai.roaming, ai.home = true, base:getPos()
            ai.range = ai.range or 0
        end
        ai.mode = ai.roaming and "roam" or "idle"
        ai.peek, ai.lowEnd, ai.losLostT, ai.peekSaw, ai.peekLostT, ai.fake = nil, nil, nil, nil, nil, nil
        ai.chase, ai.trail, ai.carrot, ai.trailI = nil, nil, nil, nil
        trailReset()
        lowOn = false
    end
    local function aiSearchNext() return true end
    local function leadPoint(p, e)
        local pivot = base:localToWorld(modelPoint(TurretPivot + GunPivot))
        local tv = Vector()
        pcall(function() tv = e:getVelocity() end)
        local v = math.max(ShellSpeed, 1) * Scale
        local q = p
        for _ = 1, 4 do
            local tt = (q - pivot):getLength() / v
            q = p + tv * tt + Vector(0, 0, 0.5 * ShellGravity * Scale * tt * tt)
        end
        return q, pivot
    end

    local function aiThink(t, dt)
        ai.fire, ai.aimPt, ai.dest, ai.los, ai.pathRem = false, nil, nil, nil, nil
        ai.carrot = nil
        if ai.tent and (ai.mode == "invest" or ai.mode == "attack") and t > (ai.trailT or 0) then
            ai.trailT = t + 0.25
            local ep = aiTargetPos()
            if ep then
                local tr = ai.trail
                if not tr then
                    tr = {}
                    ai.trail, ai.trailI, ai.tm, ai.trailN = tr, 1, {}, 0
                end
                local last = tr[#tr]
                if not last or flat(ep - last):getLength() > 1.5 * Scale then
                    local gz = ground(Vector(ep.x, ep.y, ep.z), 3000)
                    if gz and ep.z - gz > AINodeAirborne * Scale then
                        dbg("trail", "the target is in the air, no node placed here", "air", 2)
                    else
                        ai.trailN = ai.trailN + 1
                        tr[#tr + 1] = ep
                        ai.tm[#tr] = {id = ai.trailN, best = 1e9}
                        trailSend(1, ai.trailN, ep)
                        dbg("trail", string.format("node %d placed at (%s)", ai.trailN, vs(ep)))
                        if #tr > AITrailMax then
                            table.remove(tr, 1)
                            table.remove(ai.tm, 1)
                            ai.trailI = math.max(1, (ai.trailI or 1) - 1)
                        end
                    end
                end
            end
            if not ai.retreat then
                local me = base:getPos()
                local st = ai.selfTrail
                if not st then st = {} ai.selfTrail = st end
                local l = st[#st]
                if not l or flat(me - l):getLength() > 2 * Scale then
                    st[#st + 1] = me
                    if #st > 80 then table.remove(st, 1) end
                end
            end
        end
        if ai.mode ~= ai.lastMode then
            dbg("state", "mode " .. tostring(ai.lastMode) .. " -> " .. ai.mode)
            ai.lastMode = ai.mode
        end
        if driver or ai.mode == "idle" then
            ai.on, ai.move, ai.face = false, Vector(), nil
            return
        end
        ai.on = true
        engaged = true
        if base:isFrozen() then base:enableMotion(true) end

        local pos = base:getPos()
        local nose = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local fwd = flat(nose)
        if fwd:getLength() < 0.05 then fwd = Vector(1, 0, 0) end
        fwd = fwd:getNormalized()
        local left = Vector(-fwd.y, fwd.x, 0)

        local move, face = Vector(), ai.face
        local mode = ai.mode

        if mode == "roam" and AIInvestLarge and not driver and t > (ai.peekScanT or 0) then
            ai.peekScanT = t + 0.5
            ai.peekSeen = ai.peekSeen or {}
            local pivot = base:localToWorld(modelPoint(TurretPivot + GunPivot))
            for _, p in ipairs(find.allPlayers()) do
                if isValid(p) and p:getHealth() > 0 and not (ai.peekSeen[p] and t < ai.peekSeen[p]) then
                    local pp = p:getPos() + Vector(0, 0, 40)
                    if flat(pp - pos):getLength() <= AIInvestLargeSight then
                        local tr = trace.line(pivot, pp, hitMe, MASK.SHOT)
                        if not tr.Hit or tr.Entity == p then
                            ai.peekSeen[p] = t + AIInvestLargeCooldown
                            ai.tent, ai.tpos, ai.phase, ai.mode = p, nil, "go", "invest"
                            ai.peek, ai.peekEnd, ai.hold = true, t + 15, nil
                            ai.trail, ai.trailI = nil, nil
                            trailReset()
                            ai.path, ai.pf, ai.progBest, ai.stuckN = nil, nil, nil, 0
                            dbg("state", string.format("roaming, came across %s %.0f units away, starting an investlarge", p:getName(), flat(pp - pos):getLength()))
                            return
                        end
                    end
                end
            end
        end
        if mode == "roam" then
            if not ai.wp or t > ai.wpT or flat(ai.wp - pos):getLength() < 4 * Scale then
                local why = not ai.wp and "first" or (t > ai.wpT and "timed out" or "reached")
                ai.wp, ai.wpT = newWaypoint(), t + 30
                ai.wpN = (ai.wpN or 0) + 1
                if ai.wp then
                    dbg("nav", string.format("new waypoint %d at (%s), %.0f units away (old one %s, roam range %.0f)", ai.wpN, vs(ai.wp), flat(ai.wp - pos):getLength(), why, ai.range))
                else
                    dbg("nav", "no waypoint found, the ground trace failed 12 times")
                end
            end
            if ai.wp then
                ai.dest = ai.wp
                local m, _, dir = aiNavGo(ai.wp, AIRoamSpeed, 4 * Scale)
                move, face = m, m:getLength() > 0.01 and m:getNormalized() or face
            end

        elseif mode == "invest" then
            local tp = aiTargetPos()
            if not tp then return aiFinish(3) end
            if ai.chase and t > ai.chaseEnd then
                dbg("state", "chase time is up, giving up")
                return aiFinish(3)
            end
            local arrive = ai.peek and AIInvestLargeRange or (ai.tent and AIArriveRange or math.min(AIArriveRange, 250))
            ai.dest = tp
            local to = flat(tp - pos)
            local dist = to:getLength()
            local dir = dist > 1 and to / dist or Vector(1, 0, 0)
            if ai.peek and ai.tent then
                local pv = base:localToWorld(modelPoint(TurretPivot + GunPivot))
                local trp = trace.line(pv, tp, hitMe, MASK.SHOT)
                if (not trp.Hit or trp.Entity == ai.tent) and dist <= AISightRange then
                    ai.peekSaw, ai.peekLostT = true, nil
                elseif ai.peekSaw then
                    ai.peekLostT = ai.peekLostT or t
                    if t - ai.peekLostT > 0.5 then
                        dbg("state", "investlarge: the player went out of view, losing interest")
                        return aiFinish()
                    end
                end
            end
            if ai.phase == "go" then
                if ai.peek and t > ai.peekEnd then return aiFinish() end
                local m = followGo(tp, 1, arrive)
                move = m
                face = m:getLength() > 0.05 and m:getNormalized() or dir
                if dist <= arrive then
                    if not ai.tent and not nearestThing(tp, AISearchRadius) then return aiFinish(3) end
                    ai.phase, ai.watchEnd, ai.hold, ai.faceOff = "watch", (ai.chase and ai.chaseEnd or t + (ai.peek and AIInvestLargeTime or AIWatchTime)), nil, newFaceOff()
                    dbg("state", string.format("arrived %.0f units from the target, watching for %d s", dist, AIWatchTime))
                    local living = ai.tent and (ai.tent:isPlayer() or ai.tent:isNPC())
                    aiSound(living and 1 or 6)
                end
            else
                if t > ai.watchEnd then return aiFinish(2) end
                local losOk = true
                if ai.tent then
                    local pv = base:localToWorld(modelPoint(TurretPivot + GunPivot))
                    local trw = trace.line(pv, tp, hitMe, MASK.SHOT)
                    losOk = not trw.Hit or trw.Entity == ai.tent
                end
                if losOk and dist <= AISightRange then ai.losLostT = nil else ai.losLostT = ai.losLostT or t end
                if dist > arrive * 1.5 or (ai.losLostT and t - ai.losLostT > 1.5) then
                    ai.hold = nil
                    ai.dest = tp
                    local m = followGo(tp, 0.8, arrive)
                    move = m
                    face = m:getLength() > 0.05 and m:getNormalized() or dir
                else
                    move = aiHold(tp, dist, dir, arrive, t)
                    face = yawRot(dir, ai.faceOff or 0)
                end
            end

        elseif mode == "attack" then
            local tp = aiTargetPos()
            if not tp then return aiFinish(3) end
            local pivot = base:localToWorld(modelPoint(TurretPivot + GunPivot))
            local to = flat(tp - pos)
            local dist = to:getLength()
            local dir = dist > 1 and to / dist or Vector(1, 0, 0)
            local seen = false
            if dist <= AISightRange then
                local tr = trace.line(pivot, tp, hitMe, MASK.SHOT)
                seen = not tr.Hit or tr.Entity == ai.tent
            end
            ai.los = seen
            if seen then
                ai.seenSince = ai.seenSince or t
                if ai.search and t - ai.seenSince >= 1 then
                    dbg("state", "target back in sight, search timer reset")
                    ai.search, ai.path, ai.pf, ai.progBest = nil, nil, nil, nil
                end
                ai.lastSeen = tp
                local tv = Vector()
                pcall(function() tv = ai.tent:getVelocity() end)
                local sv = math.sqrt(tv.x * tv.x + tv.y * tv.y)
                if sv > 0.5 * Scale then ai.lastDir = Vector(tv.x / sv, tv.y / sv, 0) end
            end

            if not seen then
                ai.seenSince = nil
                if not ai.search then
                    ai.search = {untilT = t + AILoseMin + rnd() * math.max(AILoseMax - AILoseMin, 0)}
                    ai.path, ai.pf, ai.progBest = nil, nil, nil
                    dbg("state", string.format("lost sight of the target, still trying to reach it for %.1f s", ai.search.untilT - t))
                end
                if t > ai.search.untilT then
                    dbg("state", "could not reach the target in time, losing interest")
                    ai.lostT = t
                    return aiFinish(3)
                end
                ai.dest = tp
                local m = followGo(tp, 0.8, 100)
                move = m
                face = m:getLength() > 0.05 and m:getNormalized() or dir
            elseif ai.unreachable then
                dbg("state", "cannot get any closer to the target, giving up")
                ai.unreachable = false
                ai.lostT = t
                return aiFinish(3)
            else
                ai.dest = tp
                face = dir
                if dist > AIAttackRange then
                    move = (followGo(tp, 1, AIAttackRange * 0.6))
                    if ai.inRange and t - ai.chaseAt > 10 then
                        ai.chaseAt = t
                        aiSound(6)
                    end
                else
                    if not ai.inRange then
                        ai.inRange, ai.chaseAt = true, t
                        aiSound(4)
                    end
                    if t > ai.orbitT then ai.orbitT, ai.orbit = t + 1.5 + rnd() * 3, ({1, -1, 0})[math.floor(rnd() * 3) + 1] end
                    local radial = math.clamp((dist - 0.7 * AIAttackRange) / (0.3 * AIAttackRange), -1, 1)
                    local mv = dir * (radial * 0.4) + Vector(-dir.y, dir.x, 0) * (0.35 * ai.orbit)
                    local ml = mv:getLength()
                    if ml > 0.05 then
                        local mid = pos + Vector(0, 0, ModelOffset.z * Scale)
                        if runClear(mid, mid + mv / ml * (3 * Scale + AIHullHalf * Scale)) < 0.95 then
                            ai.orbit = -ai.orbit
                            mv = Vector()
                        end
                    end
                    move = mv
                    local aim = leadPoint(tp, ai.tent)
                    ai.aimPt = aim
                    if ai.err < 4 and dist < AIAttackRange * 1.1 then ai.fire = true end
                end
            end

        elseif mode == "low" then
            lowOn = true
            if ai.lowEnd and t > ai.lowEnd then
                dbg("state", "stayed low long enough, going back to roaming")
                return aiFinish()
            end
            local from = aiTargetPos() or ai.lowFrom
            if from then
                ai.lowFrom = from
                local away = flat(from - pos)
                if away:getLength() > 1 then ai.lowFace = away:getNormalized() end
                if t > (ai.lowCheckT or 0) then
                    ai.lowCheckT = t + 1
                    if away:getLength() < AILowBack * 0.7 then ai.lowAt = lowSpot(from) end
                end
            end
            ai.dest = ai.lowAt
            local m, dist, dir = aiGo(ai.lowAt, 0.6, 100)
            move = dist > 100 and m or Vector()
            face = ai.lowFace or face
        end

        -- stuck on something: back off and slide sideways for a moment, and pick a new waypoint if roaming
        -- no closer to where it is going after a while: drop the waypoint, or give up on the target
        if ai.dest and (mode == "roam" or (mode == "invest" and ai.phase == "go" and not ai.chase) or (mode == "attack" and ai.search)) then
            local dd = ai.pathRem or flat(ai.dest - pos):getLength()
            if not ai.progBest or dd < ai.progBest - Scale then ai.progBest, ai.progT = dd, t end
            if t - ai.progT > AIGiveUpTime then
                dbg("nav", string.format("no progress toward (%s) for %d s, %.0f units left", vs(ai.dest), AIGiveUpTime, dd))
                ai.progBest = nil
                if mode == "roam" then
                    ai.wp = nil
                elseif mode == "attack" then
                    ai.progBest = nil
                else
                    return aiFinish(3)
                end
            end
        else
            ai.progBest = nil
        end
        if ai.stuckAt and t - ai.stuckAt > 15 then ai.stuckN = 0 end
        local v = base:getVelocity()
        local sp = math.sqrt(v.x * v.x + v.y * v.y)
        if move:getLength() > 0.3 and sp < 0.5 * Scale then ai.stuck = ai.stuck or t else ai.stuck = nil end
        if ai.stuck and t - ai.stuck > AIStuckTime then
            ai.unstick, ai.unDir, ai.stuck = t + 1.2, rnd() < 0.5 and 1 or -1, nil
            dbg("nav", string.format("stuck at (%s) for %.1f s, backing up and sliding %s%s", vs(pos), AIStuckTime, ai.unDir == 1 and "left" or "right", mode == "roam" and ", dropping this waypoint" or ""))
            ai.stuckN, ai.stuckAt = (ai.stuckN or 0) + 1, t
            ai.path, ai.pathDest, ai.pf = nil, nil, nil
            if mode == "roam" then
                ai.wp = nil
            elseif ai.stuckN >= 3 then
                dbg("nav", "stuck three times on the way to this target, giving up on it")
                return aiFinish(3)
            end
        end
        if ai.unstick and t < ai.unstick then
            move = fwd * -0.6 + left * (0.8 * ai.unDir)
        end
        ai.move, ai.face = move, face
        if ai.dest then
            dbg("nav", string.format("%s: heading to (%s), %.0f units left, speed %.0f, move %.2f,%.2f%s", mode, vs(ai.dest), flat(ai.dest - pos):getLength(), sp, move.x, move.y, ai.bent and ", steering round something" or ""), "navp", 1)
        end
        if ai.tent or ai.tpos then
            local tp = aiTargetPos()
            if ai.tent then
                local who = ai.tent:isPlayer() and ai.tent:getName() or ai.tent:getClass()
                dbg("aim", string.format("%s: target %s at (%s), %.0f units away, aiming %s, turret error %.1f deg, line of sight %s, firing %s", mode, who, tp and vs(tp) or "gone", tp and flat(tp - pos):getLength() or 0, ai.aimPt and vs(ai.aimPt) or "nowhere (not attacking)", ai.err, ai.los == nil and "unchecked" or (ai.los and "clear" or "blocked"), ai.fire and "yes" or "no"), "aimp", 1)
            else
                dbg("aim", string.format("%s: target is a spot at (%s), no entity", mode, vs(ai.tpos)), "aimp", 1)
            end
        end
    end

    -- debug drawing: a sphere at the nav point with a line to it, and a red sphere and line for the aim point. The owner's client draws them
    -- the roam range as a faint sphere on the owner's screen
    local rangeShown, rangeAt = false, 0
    local function rangeDraw(t)
        local want = (ai.dbg.range and ai.roaming and ai.range > 0 and ai.home ~= nil and not driver) and true or false
        if want or rangeShown then
            if t - rangeAt >= 1 or want ~= rangeShown then
                rangeAt, rangeShown = t, want
                if t >= (ai.netCool or 0) then
                    local okR = pcall(function()
                        net.start("bh_range")
                        net.writeBool(want)
                        if want then
                            net.writeVector(ai.home)
                            net.writeFloat(ai.range)
                        end
                        net.send(owner())
                    end)
                    if not okR then ai.netCool = t + 2 end
                end
            end
        end
    end
    local dbgShown = false
    local function dbgDraw(t)
        local navOn = ai.dbg.nav and ai.on and ai.dest
        local aimOn = ai.dbg.aim and ai.on and ai.aimPt
        local carOn = ai.dbg.nav and ai.on and ai.carrot
        -- line colour: 0 blue normal, 1 green following without sight, 2 red last stage of the search, 3 black just lost it (a few seconds)
        local code = 0
        if ai.search then code = (t > ai.search.untilT - 2) and 2 or 1
        elseif ai.lostT and t < ai.lostT + 2.5 then code = 3 end
        local nav = navOn and ai.dest
        if navOn then
            ai.lastDrawDest = ai.dest
        elseif ai.dbg.nav and code == 3 and ai.lastDrawDest then
            nav = ai.lastDrawDest
            navOn = true
        end
        if not (navOn or aimOn or carOn) then
            if dbgShown then
                dbgShown = false
                pcall(function()
                    net.start("bh_dbg")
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
        net.start("bh_dbg")
        net.writeUInt((navOn and 1 or 0) + (aimOn and 2 or 0) + (ai.tent and 4 or 0) + (carOn and 8 or 0), 4)
        net.writeUInt(code, 3)
        net.writeVector(from)
        net.writeVector(navOn and nav or from)
        net.writeVector(base:localToWorld(modelPoint(TurretPivot + GunPivot)))
        net.writeVector(aimOn and ai.aimPt or from)
        net.writeVector(carOn and ai.carrot or from)
        net.send(owner())
        end)
        if not okNet then ai.netCool = t + 2 end
    end

    -- chat commands, from the owner
    local function aiSay(ply, text)
        if AIOwnerOnly and ply ~= owner() then return end
        -- plain string work, Starfall rejects longer patterns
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
        if not (cmd == "roam" or cmd == "invest" or cmd == "investl" or cmd == "investlarge" or cmd == "attackf" or cmd == "chase" or cmd == "chasel" or cmd == "attack" or cmd == "low" or cmd == "down" or cmd == "stop" or cmd == "debug") then return end
        ai.sayHandled = true
        if cmd == "debug" then
            local a = arg:lower()
            if a == "all" then
                ai.dbg.nav, ai.dbg.aim, ai.dbg.state, ai.dbg.range, ai.dbg.trail = true, true, true, true, true
            elseif a == "off" then
                ai.dbg.nav, ai.dbg.aim, ai.dbg.state, ai.dbg.range, ai.dbg.trail = false, false, false, false, false
            elseif ai.dbg[a] ~= nil then
                ai.dbg[a] = not ai.dbg[a]
            elseif a ~= "" then
                dlog("Bothunter: unknown debug topic '" .. a .. "'. Use nav, aim, state, range, trail, all or off.")
            end
            dlog(string.format("Bothunter debug: nav %s, aim %s, state %s, range %s, trail %s. (!debug nav / aim / state / range / trail toggles one, all, off)", ai.dbg.nav and "ON" or "off", ai.dbg.aim and "ON" or "off", ai.dbg.state and "ON" or "off", ai.dbg.range and "ON" or "off", ai.dbg.trail and "ON" or "off"))
            return
        end
        if not isValid(base) or driver then
            print("Bothunter: AI commands work while nobody is in the seat and the body is built.")
            return
        end
        local t = timer.curtime()
        dbg("state", "command: !" .. cmd .. (arg ~= "" and (" " .. arg) or ""))
        ai.stuckN, ai.progBest, ai.steerUntil = 0, nil, nil
        ai.trail, ai.trailI, ai.chase = nil, nil, nil
        trailReset()
        ai.path, ai.pf, ai.search, ai.unreachable, ai.partial, ai.pathFailT, ai.pathDest = nil, nil, nil, false, false, nil, nil
        rs = (rs + math.floor(t * 1000) + os.time()) % 2147483646 + 1

        -- what the command points at: a named player, or what the speaker's pointer is on
        local function aimed()
            if arg ~= "" then
                local want = arg:lower()
                for _, p in ipairs(find.allPlayers()) do
                    if p:getName():lower():find(want, 1, true) then return {ent = p} end
                end
                print("Bothunter: no player matching '" .. arg .. "'.")
                return nil, true
            end
            local eye = ply:getShootPos()
            local tr = trace.line(eye, eye + ply:getAimVector() * 30000, function(e) return e ~= base and e ~= seat and e ~= ply end)
            if not tr.Hit or tr.HitSky then dbg("aim", "pointer is on nothing (sky or out of range)") return nil end
            if isValid(tr.Entity) and eligible(tr.Entity) then
                dbg("aim", "pointer is on " .. (tr.Entity:isPlayer() and tr.Entity:getName() or tr.Entity:getClass()) .. " at (" .. vs(tr.Entity:getPos()) .. ")")
                return {ent = tr.Entity}
            end
            dbg("aim", "pointer is on the world at (" .. vs(tr.HitPos) .. ")")
            return {pos = tr.HitPos}
        end

        if cmd == "roam" then
            local n = tonumber(arg)
            ai.range = math.max(n or AIDefaultRoam, 0)
            ai.home, ai.roaming, ai.wp = base:getPos(), true, nil
            ai.tent, ai.tpos, ai.phase, ai.mode = nil, nil, nil, "roam"
            lowOn = false
        elseif cmd == "invest" then
            local a, bad = aimed()
            if not a then if not bad then print("Bothunter: point at something first.") end return end
            ai.tent, ai.tpos, ai.phase, ai.mode = a.ent, a.pos, "go", "invest"
            lowOn = false
        elseif cmd == "chase" or cmd == "chasel" then
            local a, bad = aimed()
            if not a then if not bad then print("Bothunter: point at a player or prop first, or give a player name.") end return end
            if not a.ent then print("Bothunter: !Chase needs a player or a prop, give a name or point at one.") return end
            ai.tent, ai.tpos, ai.phase, ai.mode = a.ent, nil, "go", "invest"
            ai.chase, ai.chaseEnd, ai.hold = true, (cmd == "chasel") and 1e12 or (t + AIChaseTime), nil
            lowOn = false
        elseif cmd == "investl" or cmd == "investlarge" then
            local a, bad = aimed()
            if not a then if not bad then print("Bothunter: point at a player or give a name.") end return end
            if not (a.ent and a.ent:isPlayer()) then print("Bothunter: !InvestL needs a player, give a name or point at one.") return end
            ai.tent, ai.tpos, ai.phase, ai.mode = a.ent, nil, "go", "invest"
            ai.peek, ai.peekEnd, ai.hold = true, t + 30, nil
            ai.peekSeen = ai.peekSeen or {}
            ai.peekSeen[a.ent] = t + AIInvestLargeCooldown
            lowOn = false
        elseif cmd == "attack" or cmd == "attackf" then
            ai.fake = cmd == "attackf"
            local a, bad = aimed()
            if not a then if not bad then print("Bothunter: point at something first.") end return end
            local e = a.ent or nearestThing(a.pos, AISearchRadius)
            if not a.ent then dbg("aim", e and ("found " .. e:getClass() .. " within " .. AISearchRadius .. " units of the pointer") or "nothing within " .. AISearchRadius .. " units of the pointer, investigating the spot instead") end
            if e then
                ai.tent, ai.tpos, ai.mode = e, nil, "attack"
                ai.inRange, ai.chaseAt, ai.orbitT, ai.orbit = false, t, 0, 1
            else
                ai.tent, ai.tpos, ai.phase, ai.mode = nil, a.pos, "go", "invest"
            end
            lowOn = false
        elseif cmd == "low" then
            local from = aiTargetPos() or ply:getPos()
            ai.lowFrom, ai.lowEnd = from, t + AILowTime
            ai.lowAt = lowSpot(from)
            ai.lowFace = flat(from - base:getPos()):getNormalized()
            ai.mode = "low"
            aiSound(5)
        elseif cmd == "down" then
            if ai.mode ~= "idle" then aiFinish(3) end
        elseif cmd == "stop" then
            ai.roaming = false
            aiFinish(nil, true)
            ai.mode = "idle"
        end
    end
    hook.add("PlayerSay", "bh_ai", function(ply, text)
        ai.sayHandled = false
        aiSay(ply, text)
        if ai.sayHandled and HideCommands then return "" end
    end)

    local nextSend = 0
    local function serverTick()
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
                net.start("bh_cam")
                net.writeUInt(0, 16)
                net.send(driver)
                if driver ~= owner() then pcall(enableHud, driver, false) end
            end
            driver = d
            flightOn = d ~= nil and StartFlying
            lowOn = false
            aimDir = nil
            pick, locked = nil, false
            if d then
                engaged = true
                if base:isFrozen() then base:enableMotion(true) end
                pcall(enableHud, d, true)
                net.start("bh_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(d)
            end
        end
        aiThink(t, dt)
        dbgDraw(t)
        rangeDraw(t)
        if engaged and not base:isFrozen() then physics(dt) end
        aim(dt)
        fly(dt)
        scan(t)
        if pick and t >= nextTarget then
            nextTarget = t + 0.1
            if pick.ent and not isValid(pick.ent) then
                pick, locked = nil, false
                sendTarget()
            end
        end

        if t >= nextSend then
            nextSend = math.max(nextSend + 1 / (driver and SendRate or math.min(SendRate, 15)), t)
            pcall(function()
            net.start("bh_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(engaged)
            net.writeFloat(aimYaw)
            net.writeFloat(aimPitch)
            net.writeFloat(speedFrac)
            net.writeBool(t - lastShot < 5 or t - lastSpot < 5)
            net.writeBool(true)
            net.writeBool(true)
            net.writeBool(true)
            net.writeBool(flightOn)
            net.writeBool(lowOn and driver ~= nil)
            net.writeBool(driver ~= nil)
            if driver then
                net.writeUInt(driver:entIndex(), 16)
                net.writeVector(barrelHit)
                net.writeBool(t >= nextShot)
            end
            net.send(nil, true)
            end)
        end
    end
    local srvErr = {}
    hook.add("tick", "bh_server", function()
        local ok, err = pcall(serverTick)
        if not ok then
            local msg = type(err) == "table" and tostring(err.message or err.msg or err[1] or "unknown error") or tostring(err)
            if not srvErr[msg] then
                srvErr[msg] = true
                print("Bothunter error (server): " .. msg)
            end
        end
    end)
end

-- the body
if CLIENT then
    local S = {base = 0, yaw = 0, pitch = 0, speed = 0}
    local base
    local holo, meshes = {}, {}
    local mats = {}
    local snd = {}
    local yaw, pitch = 0, 0
    local guides = {}
    local PARTS = {"hull", "supplies", "turret", "gun", "lf", "lr", "ll"}
    local LIGHT = {lf = true, lr = true, ll = true}

    net.receive("bh_state", function()
        S.base = net.readUInt(16)
        BHBase = S.base
        S.powered = net.readBool()
        S.yaw = net.readFloat()
        S.pitch = net.readFloat()
        S.speed = net.readFloat()
        S.attack = net.readBool()
        S.ring = net.readBool()
        S.vert = net.readBool()
        S.gun = net.readBool()
        S.flight = net.readBool()
        S.low = net.readBool()
        BHLow = S.low
        if net.readBool() then
            S.driver = net.readUInt(16)
            S.aim = net.readVector()
            S.ready = net.readBool()
        else
            S.driver = nil
        end
    end)

    local function loadMaterials()
        for _, name in ipairs({"hull", "gun", "misc", "glow"}) do
            local m
            local ok, err = pcall(function()
                if name == "glow" then
                    m = material.create("UnlitGeneric")
                    m:setInt("$flags", 128)   -- additive, so the black around each glow adds nothing
                    m:setVector("$color2", Vector(LightBrightness, LightBrightness, LightBrightness))
                else
                    m = material.create("VertexLitGeneric")
                end
                m:setTextureURL("$basetexture", TexURL[name == "glow" and "misc" or name], function(_, _, _, _, layout)
                    if layout then layout(0, 0, 1024, 1024) end
                end)
            end)
            if ok then mats[name] = m else print("Bothunter: texture error " .. tostring(err)) end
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
                pcall(setupPermissionRequest, {"http.get"}, "Bothunter downloads its model from GitHub.", true)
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

    local function guide(model, scale)
        local h = hologram.create(chip():getPos(), Angle(), model, scale)
        h:setColor(Color(60, 190, 255, 110))
        h:setMaterial("models/debug/debugwhite")
        h:setNoDraw(true)
        return h
    end

    local function removeAll()
        for _, h in pairs(holo) do if isValid(h) then h:remove() end end
        for _, h in pairs(guides) do if isValid(h) then h:remove() end end
        holo, guides = {}, {}
    end

    local function makeHolos()
        for _, name in ipairs(PARTS) do
            local h = hologram.create(base:getPos(), base:getAngles(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
            h:setNoDraw(true)
            h:setParent(base)
            local at = V0
            if name == "turret" then at = TurretPivot elseif name == "gun" then at = TurretPivot + GunPivot end
            h:setLocalPos(modelPoint(at))
            h:setLocalAngles(Angle(0, FrontYaw, 0))
            holo[name] = h
        end
        if ShowGuides and player() == owner() then
            pcall(function()
                guides.ring = guide("models/hunter/tubes/circle2x2.mdl", Vector(0.62, 0.62, 1))
                guides.vert = guide("models/holograms/cube.mdl", Vector(0.6, 2, 0.6))
                guides.gun = guide("models/holograms/cube.mdl", Vector(MuzzleLength * Scale / 12, 0.25, 0.25))
                local at = {ring = TurretPivot, vert = TurretPivot + GunPivot,
                    gun = TurretPivot + GunPivot + Vector(MuzzleLength / 2, 0, 0)}
                for k, h in pairs(guides) do
                    h:setParent(base)
                    h:setLocalPos(modelPoint(at[k]))
                    h:setLocalAngles(Angle(0, FrontYaw, 0))
                end
            end)
        end
    end

    local applied = {}
    local function applyMeshes()
        for name, h in pairs(holo) do
            local m = meshes[name]
            local mat = m and mats[m.mat]
            if m and mat and applied[h] ~= m then
                applied[h] = m
                if name == "hull" then print("Bothunter: model showing.") end
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                h:setRenderBounds(Vector(-250, -250, -100) * (Scale / 39.37), Vector(250, 250, 300) * (Scale / 39.37))
                h:setNoDraw(false)
            end
        end
    end

    loadMaterials()
    loadSound("hum", HumURL, "3d mono noblock noplay", function(s) s:setLooping(true) end)
    loadSound("warn", WarnURL, "3d mono noblock noplay")
    -- debug text to the console only, and the debug sphere and lines
    net.receive("bh_log", function()
        local msg = net.readString()
        if not pcall(printConsole, msg) then print(msg) end
    end)
    -- debug line and spheres. Drawn straight onto the screen in a flat colour, so world lighting can't darken them. AIDebugDraw = "hologram" switches to holograms instead
    local dbgH, dbgS = {}, nil
    local cols = {Color(50, 110, 255, 255), Color(60, 230, 90, 255), Color(255, 50, 50, 255), Color(8, 8, 8, 255)}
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
    hook.add("postdrawopaquerenderables", "bh_dbgdraw", function()
        local d = dbgS
        if not d or useHolo() or timer.curtime() > d.t + 1.0 then return end
        local okDraw, errDraw = pcall(function()
            if AIDebugThroughWalls then render.setColorMaterialIgnoreZ() else render.setColorMaterial() end
            if bit.band(d.f, 1) ~= 0 then
                dbgRenderLine(d.from, d.dest, d.col)
                render.setColor(d.col)
                render.draw3DSphere(d.dest, d.r, 12, 12)
            end
            if bit.band(d.f, 2) ~= 0 then
                dbgRenderLine(d.piv, d.aim, cols[3])
                render.setColor(cols[3])
                render.draw3DSphere(d.aim, 20, 12, 12)
            end
            if bit.band(d.f, 8) ~= 0 then
                local oc = Color(255, 150, 30, 255)
                dbgRenderLine(d.from, d.car, oc)
                render.setColor(oc)
                render.draw3DSphere(d.car, 14, 12, 12)
            end
        end)
        if okDraw then dbgRan = true elseif not dbgErrd then
            dbgErrd = true
            AIDebugDraw = "hologram"
            if not pcall(printConsole, "Bothunter: line drawing failed (" .. tostring(errDraw) .. "). Using holograms for the debug line instead.") then print("Bothunter: line drawing failed: " .. tostring(errDraw)) end
        end
    end)
    -- trail nodes: white placed, orange heading for it, green reached, blue-grey skipped, red bad
    local nodes, nodeN = {}, 0
    local NCOL = {[0] = Color(235, 235, 235, 255), [1] = Color(255, 150, 30, 255), [2] = Color(60, 230, 90, 255), [3] = Color(130, 150, 210, 255), [4] = Color(255, 50, 50, 255)}
    net.receive("bh_node", function()
        local kind = net.readUInt(2)
        if kind == 3 then nodes, nodeN = {}, 0 return end
        local id = net.readUInt(16)
        if kind == 1 then
            nodes[id] = {p = net.readVector(), st = 0}
            nodeN = nodeN + 1
            if nodeN > 150 then
                local lo
                for k in pairs(nodes) do if not lo or k < lo then lo = k end end
                if lo then nodes[lo] = nil nodeN = nodeN - 1 end
            end
        else
            local st = net.readUInt(3)
            if nodes[id] then nodes[id].st = st end
        end
    end)
    hook.add("postdrawopaquerenderables", "bh_nodedraw", function()
        if nodeN == 0 or AIDebugDraw == "hologram" then return end
        pcall(function()
            if AIDebugThroughWalls then render.setColorMaterialIgnoreZ() else render.setColorMaterial() end
            local eye = eyePos()
            for _, n in pairs(nodes) do
                if (n.p - eye):getLengthSqr() < 9000 * 9000 then
                    render.setColor(NCOL[n.st] or NCOL[0])
                    render.draw3DSphere(n.p, n.st == 1 and 14 or 7, 4, 4)
                end
            end
        end)
    end)
    timer.create("bh_nodeholo", 0.5, 0, function()
        if AIDebugDraw ~= "hologram" or (nodeN == 0 and not dbgH.nd1) then return end
        pcall(function()
            local ids = {}
            for id in pairs(nodes) do ids[#ids + 1] = id end
            table.sort(ids)
            for i = 1, 30 do
                local key = "nd" .. i
                local id = ids[#ids - i + 1]
                if not dbgH[key] then dbgHolo(key, "models/holograms/sphere.mdl") end
                local h = dbgH[key]
                if id then dbgSphere(h, nodes[id].p, nodes[id].st == 1 and 14 or 7, NCOL[nodes[id].st] or NCOL[0]) else h:setNoDraw(true) end
            end
        end)
    end)
    net.receive("bh_range", function()
        local on = net.readBool()
        local c, r
        if on then c, r = net.readVector(), net.readFloat() end
        pcall(function()
            if not dbgH.rngOut then
                dbgHolo("rngOut", "models/holograms/sphere.mdl")
                dbgHolo("rngIn", "models/holograms/sphere.mdl")
                for _, k in ipairs({"rngOut", "rngIn"}) do
                    pcall(dbgH[k].setRenderMode, dbgH[k], 4)
                    dbgH[k]:setColor(Color(120, 200, 255, 26))
                end
            end
            if not on then
                dbgH.rngOut:setNoDraw(true)
                dbgH.rngIn:setNoDraw(true)
                return
            end
            local k = r * 2 / 12
            dbgH.rngOut:setPos(c)
            dbgH.rngOut:setScale(Vector(k, k, k))
            dbgH.rngOut:setNoDraw(false)
            -- the second sphere is turned inside out so the faint wall can be seen from inside it
            dbgH.rngIn:setPos(c)
            dbgH.rngIn:setScale(Vector(-k, k, k))
            dbgH.rngIn:setNoDraw(false)
        end)
    end)
    net.receive("bh_dbg", function()
        local f = net.readUInt(4)
        if f == 0 then
            dbgS = nil
            for _, h in pairs(dbgH) do if isValid(h) then h:setNoDraw(true) end end
            return
        end
        local code = net.readUInt(3)
        local from, dest, piv, aim, car = net.readVector(), net.readVector(), net.readVector(), net.readVector(), net.readVector()
        if not dbgFirst then dbgFirst = timer.curtime() end
        if not dbgRan and not useHolo() and timer.curtime() - dbgFirst > 2.5 then
            AIDebugDraw = "hologram"
            if not pcall(printConsole, "Bothunter: the screen line never drew. Using holograms for the debug line instead.") then print("Bothunter: the screen line never drew. Using holograms instead.") end
        end
        dbgS = {f = f, col = cols[code + 1] or cols[1], from = from, dest = dest, piv = piv, aim = aim, car = car, r = bit.band(f, 4) ~= 0 and 20 or 40, t = timer.curtime()}
        if not useHolo() then return end
        pcall(function()
            if not dbgH.navS then
                dbgHolo("navS", "models/holograms/sphere.mdl")
                dbgHolo("navL", "models/holograms/cube.mdl")
                dbgHolo("aimS", "models/holograms/sphere.mdl")
                dbgHolo("aimL", "models/holograms/cube.mdl")
            end
            if not dbgH.carS then
                dbgHolo("carS", "models/holograms/sphere.mdl")
                dbgHolo("carL", "models/holograms/cube.mdl")
            end
            if bit.band(f, 1) ~= 0 then
                dbgSphere(dbgH.navS, dest, dbgS.r, dbgS.col)
                dbgLine(dbgH.navL, from, dest, dbgS.col)
            else
                dbgH.navS:setNoDraw(true) dbgH.navL:setNoDraw(true)
            end
            if bit.band(f, 2) ~= 0 then
                dbgSphere(dbgH.aimS, aim, 20, cols[3])
                dbgLine(dbgH.aimL, piv, aim, cols[3])
            else
                dbgH.aimS:setNoDraw(true) dbgH.aimL:setNoDraw(true)
            end
            if bit.band(f, 8) ~= 0 then
                dbgSphere(dbgH.carS, car, 14, Color(255, 150, 30, 255))
                dbgLine(dbgH.carL, from, car, Color(255, 150, 30, 255))
            else
                dbgH.carS:setNoDraw(true) dbgH.carL:setNoDraw(true)
            end
        end)
    end)
    if player() == owner() then
        local ok, err = pcall(enableHud, player(), true)
        if not ok then print("Bothunter: could not switch the HUD on for the command list: " .. tostring(err)) end
    end
    -- AI voices: 1 inspect, 2 patrol, 3 dismiss, 4 attack, 5 escape, 6 chase (the warning clip)
    for i, u in ipairs({"https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/inspect_622bb700.wav", "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/patrol_3e2c7aed.wav", "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/dismiss_bad73ed0.wav", "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/attack_603956e7.wav", "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/escape_4aa7745f.wav"}) do loadSound("ai" .. i, u, "3d mono noblock noplay") end
    net.receive("bh_ai", function()
        local i = net.readUInt(4)
        local s = i == 6 and snd.warn or snd["ai" .. i]
        if s and isValid(base) then
            pcall(function()
                s:setPos(base:getPos())
                s:setVolume(AIVolume)
                s:setTime(0)
                s:play()
            end)
        end
    end)

    net.receive("bh_warn", function()
        local s = snd.warn
        if s and isValid(base) then
            pcall(function()
                s:setPos(base:getPos())
                s:setVolume(WarningVolume)
                s:setTime(0)
                s:play()
            end)
        end
    end)

    local function clog(msg)
        if not pcall(printConsole, msg) then print(msg) end
    end
    local function makePart(name)
        local h = hologram.create(base:getPos(), base:getAngles(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        h:setNoDraw(true)
        h:setParent(base)
        local at = V0
        if name == "turret" then at = TurretPivot elseif name == "gun" then at = TurretPivot + GunPivot end
        h:setLocalPos(modelPoint(at))
        h:setLocalAngles(Angle(0, FrontYaw, 0))
        return h
    end
    local partWarnAt = 0
    local humOn = false
    local function clientThink()
        if builder then
            if cpuAverage() < cpuMax() * 0.3 then
                local ok, done = pcall(builder)
                if not ok then print("Bothunter: model error " .. tostring(done)); builder = nil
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

        local t = timer.curtime()
        for _, name in ipairs(PARTS) do
            if not isValid(holo[name]) then
                local ok, h = pcall(makePart, name)
                if ok and isValid(h) then
                    holo[name] = h
                    applied[h] = nil
                end
                if t - partWarnAt > 1 then
                    partWarnAt = t
                    clog("Bothunter: the " .. name .. " hologram was gone, rebuilding it" .. (ok and "." or (" (failed: " .. tostring(h) .. ")")))
                end
            end
        end
        applyMeshes()

        local k = math.min(1, timer.frametime() * 14)
        if yaw ~= yaw or math.abs(yaw) > 1e5 then yaw = 0 end
        if pitch ~= pitch or math.abs(pitch) > 1e5 then pitch = 0 end
        local sy, sp = S.yaw, S.pitch
        if sy ~= sy or math.abs(sy) > 1e5 then sy = 0 end
        if sp ~= sp or math.abs(sp) > 1e5 then sp = 0 end
        yaw = yaw + ((sy - yaw + 180) % 360 - 180) * k
        pitch = pitch + (sp - pitch) * k
        if holo.turret then holo.turret:setLocalAngles(Angle(0, FrontYaw + yaw, 0)) end
        if holo.gun then holo.gun:setLocalAngles(Angle(pitch, FrontYaw + yaw, 0)) end
        for _, name in ipairs({"turret", "gun"}) do
            local h = holo[name]
            if isValid(h) and applied[h] then
                h:setNoDraw(false)
                h:setLocalPos(modelPoint(name == "turret" and TurretPivot or (TurretPivot + GunPivot)))
            end
        end

        -- steady glow while powered, blinking while it is shooting
        local lit = Lights and S.powered
        if lit and S.attack then
            local c = t % 2
            lit = c < 0.25 or (c >= 0.5 and c < 0.75)
        end
        for name in pairs(LIGHT) do
            local h = holo[name]
            if h and applied[h] then h:setNoDraw(not lit) end
        end

        for key, h in pairs(guides) do
            h:setNoDraw(S[key] or S.driver ~= nil)
        end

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
    end
    local cliErr = {}
    hook.add("think", "bh_client", function()
        local ok, err = pcall(clientThink)
        if not ok then
            local msg = type(err) == "table" and tostring(err.message or err.msg or err[1] or "unknown error") or tostring(err)
            if not cliErr[msg] then
                cliErr[msg] = true
                print("Bothunter error (client): " .. msg)
            end
        end
    end)

    hook.add("drawhud", "bh_hud", function()
        if not ShowHud or S.driver ~= player():entIndex() or not isValid(base) then return end
        local w, h = render.getGameResolution()
        local cx, cy = w / 2, h / 2
        render.setColor(Color(255, 150, 40, 220))
        render.drawLine(cx - 14, cy, cx - 5, cy)
        render.drawLine(cx + 5, cy, cx + 14, cy)
        render.drawLine(cx, cy - 14, cx, cy - 5)
        render.drawLine(cx, cy + 5, cx, cy + 14)
        if S.gun and S.aim then
            local p = S.aim:toScreen()
            if p.visible then
                render.setColor(S.ready and Color(90, 255, 110, 230) or Color(255, 80, 60, 230))
                render.drawCircle(p.x, p.y, 10)
            end
        end
        render.setColor(Color(255, 150, 40, 230))
        render.setFont("Trebuchet24")
        local kph = base:getVelocity():getLength() / Scale * 3.6
        render.drawSimpleText(cx, h - 110, "TLF ER-BHc1    " .. (S.flight and "FLIGHT" or "HOVER") .. (S.low and "  LOW" or ""), 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph", 1)
        render.drawSimpleText(cx, h - 58, not S.gun and "NO GUN" or (S.ready and "READY" or "LOADING"), 1)
    end)
end
