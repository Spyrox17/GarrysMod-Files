-- TLF ER-BHc1 "Bothunter" from Zerahypt, by Zeke. Run by ZerahyptLoader, the settings live in the loader.
ShotURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/shot_e59ad652.wav"
HitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/hit_d7bc81b5.wav"
RushURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/speed_1401933e.wav"
DropURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/drop_303242ec.wav"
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
                pcall(s.setFade, s, 400, 20000)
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

    local clunk, clunkAsked

    hook.add("think", "bh_clunk", function()
        if clunkAsked or not hasPermission("bass.loadURL", DropURL) then return end
        clunkAsked = true
        pcall(bass.loadURL, DropURL, "3d mono noblock noplay", function(s)
            if not s then return end
            clunk = s
            pcall(s.pause, s)
            pcall(s.setFade, s, 200, 8000)
        end)
    end)

    net.receive("bh_clunk", function()
        local pos = net.readVector()
        if not clunk then return end
        pcall(function()
            clunk:setPos(pos)
            clunk:setVolume(DropVolume)
            clunk:setTime(0)
            clunk:play()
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
        net.start("bh_mark")
        net.writeUInt(ent and ent:entIndex() or 0, 16)
        net.writeVector(ent and Vector() or pt or Vector())
        net.send()
    end

    hook.add("inputpressed", "bh_keys", function(button)
        if camBase == 0 then return end
        if button == SelectKey then markUnderCrosshair() return end
        local code = (button == AlarmKey and 1) or (button == DropKey and 2) or (button == SelectKey and 3)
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
        {"V", "guns follow target"}, {"1", "alarm"}, {"2", "supply drop"}, {"E", "get out"},
    }

    hook.add("drawhud", "bh_help", function()
        if not ShowKeys or camBase == 0 then return end
        render.setColor(Color(0, 0, 0, 150))
        render.drawRect(20, 20, 230, 18 + #KEYS_HELP * 22)
        render.setFont("Trebuchet18")
        for i, k in ipairs(KEYS_HELP) do
            local y = 7 + i * 22
            render.setColor(Color(255, 150, 40, 255))
            render.drawSimpleText(32, y, k[1])
            render.setColor(Color(255, 255, 255, 230))
            render.drawSimpleText(135, y, k[2])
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
            if code == 1 then
                lastSpot = t
                net.start("bh_warn")
                net.send()
            else
                net.start("bh_clunk")
                net.writeVector(base:getPos())
                net.send()
            end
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
    end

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
            local height = driver and (lowOn and LowHeight or HoverHeight) or ParkHeight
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
            local want = thr > 0 and top or -top * ReverseFrac
            local rate = ((want * vf < 0 or math.abs(vf) > math.abs(want)) and Brake or Accel) * Scale
            af = math.clamp((want - vf) / dt, -rate, rate)
        else
            af = -vf * (driver and CoastDrag or 3)
        end
        local as = -vs * SideGrip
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
        if lockAt then lockAt = leadTo(pivot, lockAt, ShellSpeed, ShellGravity) end
        if driver and (aimDir or lockAt) then
            local eye = base:getPos() + Vector(0, 0, camH())
            local hit = lockAt or trace.line(eye, eye + aimDir * AimDistance, target).HitPos
            local l = yawRot(base:worldToLocal(base:getPos() + (hit - pivot):getNormalized()), -FrontYaw)
            wantYaw = math.deg(math.atan2(l.y, l.x))
            wantPitch = math.clamp(-math.deg(math.asin(math.clamp(l.z, -1, 1))), -GunUp, GunDown)
        end
        local step = TurretSpeed * dt
        aimYaw = (aimYaw + math.clamp((wantYaw - aimYaw + 180) % 360 - 180, -step, step) + 180) % 360 - 180
        aimPitch = aimPitch + math.clamp(wantPitch - aimPitch, -step, step)
        if not driver then return end

        local d = yawRot(Angle(aimPitch, aimYaw, 0):getForward(), FrontYaw)
        local dir = base:localToWorld(d) - base:getPos()
        local muzzle = pivot + dir * (MuzzleLength * Scale)
        barrelHit = trace.line(muzzle, muzzle + dir * AimDistance, target).HitPos

        local t = timer.curtime()
        if not driver:keyDown(FireKey) or t < nextShot then return end
        nextShot = t + ReloadTime
        lastShot = t

        if GunSpread > 0 then
            local a = dir:getAngle()
            dir = Angle(a.p + (math.random() * 2 - 1) * GunSpread, a.y + (math.random() * 2 - 1) * GunSpread, 0):getForward()
        end
        local vel = dir * (ShellSpeed * Scale)
        shellId = (shellId + 1) % 65536
        shells[shellId] = {pos = muzzle, vel = vel, born = t, by = driver}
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
                        hurt(tr, sh.vel:getNormalized())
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

    local nextSend = 0
    hook.add("tick", "bh_server", function()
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
                pcall(enableHud, driver, false)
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
            nextSend = math.max(nextSend + 1 / SendRate, t)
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

    local humOn = false
    hook.add("think", "bh_client", function()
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
        applyMeshes()

        local k = math.min(1, timer.frametime() * 14)
        yaw = yaw + ((S.yaw - yaw + 180) % 360 - 180) * k
        pitch = pitch + (S.pitch - pitch) * k
        if holo.turret then holo.turret:setLocalAngles(Angle(0, FrontYaw + yaw, 0)) end
        if holo.gun then holo.gun:setLocalAngles(Angle(pitch, FrontYaw + yaw, 0)) end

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
