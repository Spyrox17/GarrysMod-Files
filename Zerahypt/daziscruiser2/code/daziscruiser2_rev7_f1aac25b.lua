-- Dazis Purger Class Cruiser from Zerahypt, by Zeke. Run by ZerahyptLoader-DazisCruiser, the settings live in the loader.
-- Server: base, seat, hover, driving, turrets, shells, missiles, damage, targeting. Client: model, sounds, effects, camera, HUD.
local RAW = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/"
MeshURL = RAW .. "mesh_1e780638.txt"
TexURL = {hull = RAW .. "hull_078f6e10.png", misc = RAW .. "misc_2609fb31.png"}
local SOUND = {
    hum = RAW .. "hum_c6198044.wav",
    hum2 = RAW .. "hum2_f57e3740.wav",
    shot = RAW .. "shot_bbc49638.wav",
    launch = RAW .. "launch_57580a72.wav",
    small = RAW .. "small_ee5e40fc.wav",
    hit = RAW .. "hit_93552314.wav",
}

-- the three kinds of shot, server and client both read this table
local KIND = {
    [0] = {life = ShellLife, grav = true, dmg = DirectDamage, blast = BlastDamage, radius = BlastRadius, voice = "shot", vol = ShotVolume, col = TracerColor, width = 1, len = 1},
    [1] = {life = MissileLife, grav = false, dmg = MissileDamage, blast = MissileBlast, radius = MissileRadius, voice = "launch", vol = LaunchVolume, col = MissileColor, width = 1.6, len = 0.7},
    [2] = {life = SmallLife, grav = false, dmg = SmallDamage, blast = 0, radius = 0, voice = "small", vol = SmallVolume, col = SmallColor, width = 0.5, len = 0.4, small = true},
}
local V0 = Vector()
local M_PER_UNIT = 0.01905   -- real metres in one Source unit, so kph and acceleration mean the same on any Scale
-- every part that moves has a carrier prop on the server. The server puts it at the part's exact pose and every client copies it onto the model
local CARRIER = {"hull", "turret", "gunbase", "dturretL", "dgunL", "dturretR", "dgunR"}

local function yawRot(v, yaw)
    local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    return Vector(v.x * c - v.y * s, v.x * s + v.y * c, v.z)
end

-- a point given in vehicle meters, as a position local to the base plate
local function modelPoint(p)
    return yawRot(ModelOffset + p, FrontYaw) * Scale
end

-- ============================================================
-- CLIENT: weapon effects, camera, controls, targeting marker
-- ============================================================
if CLIENT then
    local shells, fx, mats, voices = {}, {}, {}, {shot = {}, hit = {}, launch = {}, small = {}}
    local camBase, camDist, camWant = 0, CamDist, CamDist   -- camBase is only set while you are driving
    local camR, camU = Vector(0, 1, 0), Vector(0, 0, 1)
    local allSounds = {}
    DCAll = allSounds

    -- sounds load one at a time, a few at once are refused. Each wait for the bass.loadURL permission
    local sq, sqBusy, sqSince, sqAsked = {}, false, 0, false
    local function queueSound(url, flags, cb)
        sq[#sq + 1] = {url, flags, cb}
    end
    timer.create("dc_soundq", 0.3, 0, function()
        local now = timer.curtime()
        if sqBusy and now - sqSince > 8 then sqBusy = false end
        if sqBusy or #sq == 0 then return end
        if not hasPermission("bass.loadURL", sq[1][1]) then
            if not sqAsked then
                sqAsked = true
                pcall(setupPermissionRequest, {"bass.loadURL"}, "Dazis Cruiser plays its sounds from GitHub.", true)
                print("Dazis Cruiser: accept the bass.loadURL permission request so the sounds can play.")
            end
            return
        end
        local q = table.remove(sq, 1)
        sqBusy, sqSince = true, now
        local done = false
        local ok, e = pcall(bass.loadURL, q[1], q[2], function(s, err, name)
            if done then return end
            done, sqBusy = true, false
            if not s then print("Dazis Cruiser: a sound failed to load: " .. tostring(name or err)) end
            q[3](s)
        end)
        if not ok then
            done, sqBusy = true, false
            print("Dazis Cruiser: sound load error: " .. tostring(e))
            q[3](nil)
        end
    end)

    local function keepSound(s)
        allSounds[#allSounds + 1] = s
        pcall(s.pause, s)
        pcall(s.setFade, s, 200, SoundRange)
    end

    -- a few copies of each short sound so a new shot does not cut off the last one
    local function loadVoices(key, count)
        for _ = 1, count do
            queueSound(SOUND[key], "3d mono noblock noplay", function(s)
                if s then
                    keepSound(s)
                    local list = voices[key]
                    list[#list + 1] = s
                end
            end)
        end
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

    local tgt
    local camO, camA   -- where the camera is and which way it looks, set every frame while driving

    -- middle click: what the crosshair is on, with a small box around the line so a small or moving prop is easier to catch
    local function markUnderCrosshair()
        if not camO then return end
        local b = entity(camBase)
        local me = player()
        local function hittable(e)
            if e == b or e == me then return false end
            if e:getClass() == "prop_vehicle_prisoner_pod" then return false end
            for _, c in pairs(CR) do if c == e then return false end end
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
        net.start("dc_mark")
        net.writeUInt(ent and ent:entIndex() or 0, 16)
        net.writeVector(ent and V0 or pt or V0)
        net.send()
    end

    hook.add("inputpressed", "dc_keys", function(button)
        if camBase == 0 then return end
        if button == SelectKey then markUnderCrosshair() return end
        local code = (button == CycleKey and 2) or (button == LockKey and 3)
        if not code then return end
        net.start("dc_key")
        net.writeUInt(code, 2)
        net.send()
    end)

    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "dc_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

    net.receive("dc_target", function()
        if not net.readBool() then tgt = nil return end
        tgt = {idx = net.readUInt(16), pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn from the marked prop itself every frame, so it sticks to something that moves, and shows through walls
    hook.add("drawhud", "dc_target", function()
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
        {"W / S", "drive"}, {"A / D", "turn"}, {"Mouse", "aim"}, {"Left click", "cannon"},
        {"Right click", "missiles"}, {"R", "wing guns"}, {"Scroll", "zoom"}, {"Middle click", "lock on target"},
        {"C", "next player"}, {"V", "guns follow / free"}, {"E", "get out"},
    }

    hook.add("drawhud", "dc_help", function()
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

    net.receive("dc_fire", function()
        local id, kind, pos, vel = net.readUInt(16), net.readUInt(2), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = {p0 = pos, vel = vel, t0 = t, kind = kind}
        fx[#fx + 1] = {kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.12}
        play(KIND[kind].voice, pos, KIND[kind].vol)
    end)

    net.receive("dc_hit", function()
        local id, pos, normal = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        local small = shells[id] and KIND[shells[id].kind].small
        shells[id] = nil
        if small then
            fx[#fx + 1] = {kind = "flash", pos = pos + normal * 6, dir = normal, t0 = t, dur = 0.15}
            play("hit", pos, HitVolume * 0.35)
            return
        end
        fx[#fx + 1] = {kind = "boom", pos = pos + normal * 12, normal = normal, t0 = t, dur = 0.5, seed = id}
        fx[#fx + 1] = {kind = "smoke", pos = pos + normal * 20, t0 = t, dur = SmokeTime, seed = id}
        play("hit", pos, HitVolume)
    end)

    local aimSent = 0

    net.receive("dc_cam", function() camBase = net.readUInt(16) end)

    hook.add("mousewheeled", "dc_zoom", function(delta)
        if camBase == 0 then return end
        camWant = math.clamp(camWant - delta * CamStep, CamMin, CamMax)
    end)

    -- the camera looks straight along your aim through a point above the vehicle, so the crosshair is where the guns go
    hook.add("calcview", "dc_cam", function(pos, ang)
        if camBase == 0 then return end
        local b = entity(camBase)
        if not isValid(b) then return end
        camDist = camDist + (camWant - camDist) * math.min(1, timer.frametime() * 10)
        local pivot = b:getPos() + Vector(0, 0, CamHeight)
        local fwd = ang:getForward()
        local eye = pivot - fwd * camDist
        local tr = trace.line(pivot, eye, function(e) return e ~= b and not e:isPlayer() and e:getClass() ~= "prop_vehicle_prisoner_pod" end)
        if tr.Hit then eye = tr.HitPos + fwd * 10 end
        camO, camA = eye, ang
        local t = timer.curtime()
        if t - aimSent >= 1 / SendRate then
            aimSent = t
            net.start("dc_aim")
            net.writeFloat(ang.p)
            net.writeFloat(ang.y)
            net.send(nil, true)
        end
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

    local HOT, EMBER = Color(255, 220, 170), Color(255, 96, 49)

    hook.add("postdrawtranslucentrenderables", "dc_weapon", function(depth, sky)
        if sky then return end
        camR = render.getAngles():getRight()
        camU = render.getAngles():getUp()
        local t = timer.curtime()
        local g = Vector(0, 0, -ShellGravity * Scale)
        for id, sh in pairs(shells) do
            local age = t - sh.t0
            if age > KIND[sh.kind].life then
                shells[id] = nil
            else
                local gg = KIND[sh.kind].grav and g or V0
                local head = sh.p0 + sh.vel * age + gg * (0.5 * age * age)
                local dir = (sh.vel + gg * age):getNormalized()
                local col = KIND[sh.kind].col
                local w = TracerWidth * KIND[sh.kind].width
                local len = math.min(TracerLength * KIND[sh.kind].len * Scale, (head - sh.p0):getLength())
                beam(head - dir * len, head, w, col)
                sprite(head, w * 3, col)
                if sh.kind == 1 then sprite(head - dir * 6, w * 5, faded(EMBER, 0.5)) end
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

    -- the sounds load in this order: the hum first, then the guns
    queueSound(SOUND.hum, "3d mono noblock noplay", function(s) if s then keepSound(s); s:setLooping(true); DCHum = s end end)
    queueSound(SOUND.hum2, "3d mono noblock noplay", function(s) if s then keepSound(s); s:setLooping(true); DCHum2 = s end end)
    loadVoices("shot", 2)
    loadVoices("launch", 3)
    loadVoices("small", 3)
    loadVoices("hit", 2)

    -- nothing keeps playing once the chip is gone
    hook.add("removed", "dc_sounds_off", function()
        for _, s in ipairs(allSounds) do
            pcall(s.pause, s)
            pcall(s.stop, s)
            pcall(s.destroy, s)
        end
    end)
end

-- ============================================================
-- SERVER: base, seat, hover, driving, turrets, shells, missiles, targeting
-- ============================================================
if SERVER then
    local base, seat, driver
    local engaged, built, gone = false, false, false
    local aimYaw, aimPitch, barrelHit = 0, 0, Vector()
    local speedFrac, lastShot, nextShot = 0, -100, 0
    local shells, shellId = {}, 0
    local missiles, nextMissile, missileTimer = MissileStart, 0, 0
    local sy, sp, nextSmall, smallAlt, barrelAlt, aimHitPt = {0, 0}, {0, 0}, 0, 0, 1, nil
    local sOn, cOn = {false, false}, false   -- whether the wing guns and the cannon are on the aim and inside their limits
    local SPIV = {SmallPivotL, SmallPivotR}
    local said = {}
    local aimDir
    local pick, locked, nextTarget = nil, false, 0
    local carriers, PS = {}, {}
    local makeCarriers

    local function say(key, msg)
        if said[key] then return end
        said[key] = true
        print("Dazis Cruiser: " .. msg)
    end

    local function solid(e)
        return e ~= base and e ~= seat and not carriers[e] and not e:isPlayer()
    end
    local function target(e)
        return e ~= base and e ~= seat and not carriers[e] and e ~= driver
    end

    -- the empty seat shows faintly so it can be found, and vanishes while someone sits in it
    local function seatShow(empty)
        if not isValid(seat) then return end
        pcall(function()
            if empty then
                seat:setMaterial("")
                seat:setColor(Color(255, 255, 255, SeatAlpha))
                seat:setRenderMode(RENDERMODE.TRANSALPHA)
            else
                seat:setColor(Color(255, 255, 255, 0))
                seat:setRenderMode(RENDERMODE.TRANSALPHA)
                seat:setMaterial("models/effects/vol_light001")
            end
        end)
    end

    local function driverShow(p, visible)
        if not isValid(p) then return end
        pcall(function()
            p:setColor(Color(255, 255, 255, visible and 255 or 0))
            p:setRenderMode(visible and RENDERMODE.NORMAL or RENDERMODE.TRANSALPHA)
        end)
    end

    local function pickPoint()
        if not pick then return end
        if pick.ent then
            if not isValid(pick.ent) then return end
            return pick.ent:obbCenterW()
        end
        return pick.pos
    end

    -- where to aim so a shot at this speed meets a target that keeps moving. grav is how far the shot drops per second squared
    local function lead(from, tp, tv, speed, grav)
        if not LeadTarget then tv = V0 end
        local p = tp
        for _ = 1, 4 do
            local t = (p - from):getLength() / speed
            p = tp + tv * t
            if grav > 0 then p = p + Vector(0, 0, 0.5 * grav * t * t) end
        end
        return p
    end

    -- tells the driver what is marked. It is only sent when it changes, the client follows a marked prop by itself
    local function sendTarget()
        if not isValid(driver) then return end
        net.start("dc_target")
        net.writeBool(pick ~= nil)
        if pick then
            net.writeUInt(pick.ent and isValid(pick.ent) and pick.ent:entIndex() or 0, 16)
            net.writeVector(pickPoint() or V0)
            net.writeBool(locked)
            net.writeString(pick.name)
        end
        net.send(driver)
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

    net.receive("dc_key", function(_, ply)
        local code = net.readUInt(2)
        if ply ~= driver or not isValid(base) then return end
        if code == 2 then cyclePlayers()
        elseif code == 3 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

    -- the pilot's client found what the crosshair is on and sent it. Marking the same prop again lets go of it
    net.receive("dc_mark", function(_, ply)
        local idx, pt = net.readUInt(16), net.readVector()
        if ply ~= driver or not isValid(base) then return end
        local e = idx > 0 and entity(idx) or nil
        local far = AimDistance * 1.5
        if e and isValid(e) and e ~= base and e ~= seat and not carriers[e] and e ~= driver and e:getPos():getDistance(base:getPos()) < far then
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

    net.receive("dc_aim", function(_, ply)
        local p, y = net.readFloat(), net.readFloat()
        if ply ~= driver then return end
        aimDir = Angle(p, y, 0):getForward()
    end)

    local function ground(from, reach)
        local mask = MASK.SOLID
        if HoverOverWater then mask = bit.bor(mask, MASK.WATER) end
        local tr = trace.line(from + Vector(0, 0, 20), from - Vector(0, 0, reach), solid, mask)
        if tr.Hit then return tr.HitPos.z end
    end

    -- the base plate goes on top of the chip, the model hangs from it (ModelOffset lifts the hull's underside to the plate)
    local function build()
        if prop.canSpawn and not prop.canSpawn() then return end
        local ok, err = pcall(function()
            local ang = Angle(0, owner():getEyeAngles().y - FrontYaw, 0)
            local at = chip():getPos() + Vector(0, 0, 6)
            base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
            base:setMass(BaseMass)
            -- the plate only carries the ship, so by default nothing can bump into it
            if not BaseSolid then pcall(function() base:setSolid(false) end) end
            -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
            base:setMaterial("models/effects/vol_light001")
        end)
        if not ok or not isValid(base) then
            base = nil
            say("spawnwait", "could not make the base yet, trying again (" .. tostring(err) .. ")")
            return
        end
        ok, err = pcall(function()
            seat = prop.createSeat(base:localToWorld(modelPoint(SeatPos)), base:getAngles() + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
            seat:setParent(base)
        end)
        if not ok or not isValid(seat) then
            seat = nil
            if isValid(base) then base:remove() end
            base = nil
            say("seatwait", "could not make the seat yet, trying again (" .. tostring(err) .. ")")
            return
        end
        built = true
        seatShow(true)
        makeCarriers()
        say("built", "built. Press E on the seat on top of the ship.")
    end

    local function physics(dt)
        local t = timer.curtime()
        local pos, v = base:getPos(), base:getVelocity()
        local nose = base:localToWorld(yawRot(Vector(1, 0, 0), FrontYaw)) - pos
        local fwd = Vector(nose.x, nose.y, 0)
        if fwd:getLength() < 0.05 then fwd = Vector(1, 0, 0) end
        fwd = fwd:getNormalized()
        local up = Vector(0, 0, 1)
        local left = up:cross(fwd)

        local thr, turn = 0, 0
        if isValid(driver) then
            if driver:keyDown(IN_KEY.FORWARD) then thr = thr + 1 end
            if driver:keyDown(IN_KEY.BACK) then thr = thr - 1 end
            if driver:keyDown(IN_KEY.MOVELEFT) then turn = turn + 1 end
            if driver:keyDown(IN_KEY.MOVERIGHT) then turn = turn - 1 end
        end

        -- hover: a spring to the wanted height above the highest ground under the front or rear hover point
        local g = -physenv.getGravity().z
        local mid = pos + up * (ModelOffset.z * Scale)
        local reach = HoverReach * Scale
        local gF, gA = ground(mid + fwd * (HoverSpan * Scale), reach), ground(mid - fwd * (HoverSpan * Scale), reach)
        local gz = gF
        if gA and (not gz or gA > gz) then gz = gA end

        local lift = 0
        local maxFall = MaxFall * Scale
        if gz then
            local height = driver and HoverHeight or ParkHeight
            local wanted = (height + math.sin(t * 1.7) * HoverBob) * Scale
            lift = math.clamp(g + HoverStrength * (wanted - (mid.z - gz)) - HoverDamp * v.z, 0, g * (1 + HoverLift))
        end
        if v.z < -maxFall then lift = math.max(lift, g + (-maxFall - v.z) * 4) end

        local vf, vs = v:dot(fwd), v:dot(left)
        local top = MaxSpeedKph / 3.6 / M_PER_UNIT
        local af
        if thr ~= 0 then
            local want = thr > 0 and top or -top * ReverseFrac
            local rate = ((want * vf < 0 or math.abs(vf) > math.abs(want)) and Brake or Accel) / M_PER_UNIT
            af = math.clamp((want - vf) / dt, -rate, rate)
        else
            af = -vf * (driver and CoastDrag or 3)
        end
        local as = -vs * SideGrip
        if not gz then af, as = af * 0.3, as * 0.3 end
        speedFrac = math.min(1, math.abs(vf) / top)
        base:applyForceCenter((fwd * af + left * as + up * lift) * (base:getMass() * dt))

        -- it follows slopes, leans into turns and levels itself, turning is a spin around the up axis
        local slope = 0
        if GroundTilt and gF and gA then
            slope = math.clamp(math.deg(math.atan((gF - gA) / (2 * HoverSpan * Scale))), -MaxTilt, MaxTilt)
        end
        local bank = turn * BankDegrees * math.min(1, math.abs(vf) / (top * 0.5))
        local want = (up - fwd * math.tan(math.rad(slope)) + left * math.tan(math.rad(bank))):getNormalized()
        local bu, bf = base:getUp(), base:getForward()
        local bl = -base:getRight()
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

    -- the turrets and guns turn toward your crosshair, or the picked target
    local function aimStep(dt)
        local pivot = base:localToWorld(modelPoint(TurretPivot + GunPivot))
        local wantYaw, wantPitch = 0, 0
        aimHitPt = nil
        local lockAt = locked and pickPoint()
        local tv = lockAt and pick.ent and isValid(pick.ent) and pick.ent:getVelocity() or V0
        local live = isValid(driver)
        if live and (aimDir or lockAt) then
            local eye = base:getPos() + Vector(0, 0, CamHeight)
            -- locked on a prop: the cannon aims ahead of it and above it, so the shell arrives where it will be
            local hit = lockAt and lead(pivot, lockAt, tv, ShellSpeed * Scale, ShellGravity * Scale) or trace.line(eye, eye + aimDir * AimDistance, target).HitPos
            aimHitPt = hit
            local l = yawRot(base:worldToLocal(base:getPos() + (hit - pivot):getNormalized()), -FrontYaw)
            local ry = math.deg(math.atan2(l.y, l.x))
            local rp = -math.deg(math.asin(math.clamp(l.z, -1, 1)))
            wantYaw = math.clamp(ry, -TurretArc, TurretArc)
            wantPitch = math.clamp(rp, -GunUp, GunDown)
            cOn = math.abs(wantYaw - ry) < 1 and math.abs(wantPitch - rp) < 1
        else
            cOn = false
        end
        local step = TurretSpeed * dt
        aimYaw = (aimYaw + math.clamp((wantYaw - aimYaw + 180) % 360 - 180, -step, step) + 180) % 360 - 180
        aimPitch = aimPitch + math.clamp(wantPitch - aimPitch, -step, step)
        cOn = cOn and math.abs(wantYaw - aimYaw) < 4 and math.abs(wantPitch - aimPitch) < 4
        for i = 1, 2 do
            local wy, wp = 0, 0
            local reach = false
            if live and aimHitPt then
                local pv = base:localToWorld(modelPoint(SPIV[i] + SmallHinge))
                local at = lockAt and lead(pv, lockAt, tv, SmallSpeed2 * Scale, 0) or aimHitPt
                local l = yawRot(base:worldToLocal(base:getPos() + (at - pv):getNormalized()), -FrontYaw)
                local ry = math.deg(math.atan2(l.y, l.x))
                local rp = -math.deg(math.asin(math.clamp(l.z, -1, 1)))
                wy = math.clamp(ry, -SmallArc, SmallArc)
                wp = math.clamp(rp, -SmallUp, SmallDown)
                reach = math.abs(wy - ry) < 1 and math.abs(wp - rp) < 1
            end
            local st = SmallSpeed * dt
            sy[i] = (sy[i] + math.clamp((wy - sy[i] + 180) % 360 - 180, -st, st) + 180) % 360 - 180
            sp[i] = sp[i] + math.clamp(wp - sp[i], -st, st)
            sOn[i] = reach and math.abs(wy - sy[i]) < 4 and math.abs(wp - sp[i]) < 4
        end
    end

    -- the exact world pose of every moving part, from the base and the turret angles above
    local function poseParts(dt)
        -- the carriers are set before the physics step moves the ship, so they are moved ahead by the same amount
        local bp, ba = base:getPos() + base:getVelocity() * (dt * CarrierLead), base:getAngles()
        local function put(name, lp, la, op, oa)
            local wp, wa = localToWorld(lp, la, op or bp, oa or ba)
            PS[name] = {pos = wp, ang = wa}
            return wp, wa
        end
        put("hull", modelPoint(V0), Angle(0, FrontYaw, 0))
        put("turret", modelPoint(TurretPivot), Angle(0, FrontYaw + aimYaw, 0))
        put("gunbase", modelPoint(TurretPivot + GunPivot), Angle(aimPitch, FrontYaw + aimYaw, 0))
        for i, side in ipairs({"L", "R"}) do
            local tp, ta = put("dturret" .. side, modelPoint(SPIV[i]), Angle(0, FrontYaw + sy[i], 0))
            put("dgun" .. side, SmallHinge * Scale, Angle(sp[i], 0, 0), tp, ta)
        end
    end

    local function moveCarriers()
        for _, n in ipairs(CARRIER) do
            local c, p = carriers[n], PS[n]
            if c and p and isValid(c) then
                c:setPos(p.pos)
                c:setAngles(p.ang)
            end
        end
    end

    -- carriers: small frozen balls with no collision. Starfall only lets a chip spawn a few props per burst, so they are made a few at a time
    local function sendCarriers()
        net.start("dc_carriers")
        for _, n in ipairs(CARRIER) do
            local c = carriers[n]
            net.writeUInt(c and isValid(c) and c:entIndex() or 0, 16)
        end
        net.send()
    end

    makeCarriers = function()
        local missing = false
        for _, n in ipairs(CARRIER) do
            local have = carriers[n]
            if not (have and isValid(have)) then
                local can = true
                pcall(function() if prop.canSpawn then can = prop.canSpawn() end end)
                if not can then missing = true break end
                local ok, c = pcall(function()
                    return prop.create(base:getPos() + Vector(0, 0, 100), Angle(), "models/hunter/misc/sphere025x025.mdl", true)
                end)
                if ok and c and isValid(c) then
                    pcall(function() c:setSolid(false) end)
                    if ShowCarriers then
                        pcall(function() c:setColor(Color(255, 40, 40)) end)
                    else
                        pcall(function() c:setMaterial("models/effects/vol_light001") end)
                    end
                    carriers[n] = c
                else
                    say("carrier" .. n, "could not make the " .. n .. " carrier yet: " .. tostring(c))
                    missing = true
                    break
                end
            end
        end
        if missing then
            timer.simple(0.3, function() if isValid(base) then makeCarriers() end end)
        else
            say("carriers", "all " .. #CARRIER .. " part carriers made.")
            sendCarriers()
        end
    end

    -- the guns fire from the carriers' own poses, so a shot leaves exactly where the model's barrel is
    local function fireStep()
        if not isValid(driver) then return end
        local lockAt = locked and pickPoint()
        local gp = PS.gunbase
        local fwd, rt = gp.ang:getForward(), gp.ang:getRight()
        local muzzle = gp.pos + fwd * (MuzzleLength * Scale)
        barrelHit = trace.line(muzzle, muzzle + fwd * AimDistance, target).HitPos

        local t = timer.curtime()
        -- wing guns, the two take turns
        if driver:keyDown(SmallKey) and t >= nextSmall and aimHitPt and (sOn[1] or sOn[2]) then
            nextSmall = t + SmallReload
            smallAlt = smallAlt % 2 + 1
            if not sOn[smallAlt] then smallAlt = smallAlt % 2 + 1 end
            local pg = PS[smallAlt == 1 and "dgunL" or "dgunR"]
            local sdir = pg.ang:getForward()
            local from = pg.pos + sdir * (SmallMuzzle * Scale)
            shellId = (shellId + 1) % 65536
            shells[shellId] = {pos = from, vel = sdir * (SmallSpeed2 * Scale), born = t, by = driver, kind = 2}
            net.start("dc_fire")
            net.writeUInt(shellId, 16)
            net.writeUInt(2, 2)
            net.writeVector(from)
            net.writeVector(sdir * (SmallSpeed2 * Scale))
            net.send()
        end
        -- missiles, a volley of four from the four launchers
        local eye = base:getPos() + Vector(0, 0, CamHeight)
        local hitp = lockAt or (aimDir and trace.line(eye, eye + aimDir * AimDistance, target).HitPos) or nil
        local missileOk = false
        if hitp then
            -- missiles only leave when the aim is inside their limits, measured from the middle of the ship
            local l = yawRot(base:worldToLocal(hitp), -FrontYaw)
            local len = math.max(l:getLength(), 1)
            local yw = math.deg(math.atan2(l.y, l.x))
            local pt = math.deg(math.asin(math.clamp(l.z / len, -1, 1)))
            missileOk = math.abs(yw) <= MissileArc and pt <= MissileUp and pt >= -MissileDown
        end
        if driver:keyDown(IN_KEY.ATTACK2) and t >= nextMissile and missiles >= #MissilePoints and missileOk then
            nextMissile = t + MissileReload
            missiles = missiles - #MissilePoints
            local by = driver
            local function launch(at)
                if not isValid(base) or not isValid(by) then return end
                local from = base:localToWorld(modelPoint(at))
                -- each missile is aimed when it leaves, ahead of a locked prop that keeps moving
                local aimAt = hitp
                local lp = locked and pickPoint()
                if lp then
                    local mv = pick.ent and isValid(pick.ent) and pick.ent:getVelocity() or V0
                    aimAt = lead(from, lp, mv, MissileSpeed * Scale, 0)
                end
                local vel = (aimAt - from):getNormalized() * (MissileSpeed * Scale)
                shellId = (shellId + 1) % 65536
                shells[shellId] = {pos = from, vel = vel, born = timer.curtime(), by = by, kind = 1}
                net.start("dc_fire")
                net.writeUInt(shellId, 16)
                net.writeUInt(1, 2)
                net.writeVector(from)
                net.writeVector(vel)
                net.send()
            end
            for i, pt in ipairs(MissilePoints) do
                timer.simple((i - 1) * MissileGap, function() launch(pt) end)
            end
        end
        -- main cannon, the two barrels fire in turn
        if not driver:keyDown(FireKey) or t < nextShot or not cOn then return end
        nextShot = t + ReloadTime
        lastShot = t

        local dir = fwd
        if GunSpread > 0 then
            local a = dir:getAngle()
            dir = Angle(a.p + (math.random() * 2 - 1) * GunSpread, a.y + (math.random() * 2 - 1) * GunSpread, 0):getForward()
        end
        local vel = dir * (ShellSpeed * Scale)
        shellId = (shellId + 1) % 65536
        barrelAlt = -barrelAlt
        local mz = muzzle + rt * (BarrelOffset * Scale * barrelAlt)
        shells[shellId] = {pos = mz, vel = vel, born = t, by = driver, kind = 0}
        if Recoil > 0 then base:applyForceCenter(dir * (-Recoil * base:getMass())) end
        net.start("dc_fire")
        net.writeUInt(shellId, 16)
        net.writeUInt(0, 2)
        net.writeVector(mz)
        net.writeVector(vel)
        net.send()
    end

    local function hurt(tr, dir, sh)
        local k = KIND[sh.kind]
        local ok = pcall(game.bulletDamage, tr.HitPos - dir * 8, dir, k.dmg, 1, 20, 32, Vector(), 0, base)
        if not ok then say("bullet", "no permission to damage what the shot hits (game.bulletDamage).") end
        if k.blast > 0 then
            ok = pcall(game.blastDamage, tr.HitPos + tr.HitNormal * 8, k.radius * Scale, k.blast)
            if not ok then say("blast", "no permission for explosion damage (game.blastDamage).") end
        end
    end

    -- every shot flies a little further each tick and is traced along the way, so it can't skip through things
    local function fly(dt)
        local t = timer.curtime()
        local g = Vector(0, 0, -ShellGravity * Scale)
        for id, sh in pairs(shells) do
            if t - sh.born > KIND[sh.kind].life then
                shells[id] = nil
            else
                local gs = KIND[sh.kind].grav and g or V0
                local to = sh.pos + sh.vel * dt + gs * (0.5 * dt * dt)
                local tr = trace.line(sh.pos, to, function(e) return e ~= base and e ~= seat and not carriers[e] and e ~= sh.by end, MASK.SHOT)
                if tr.Hit then
                    shells[id] = nil
                    if not tr.HitSky then
                        hurt(tr, sh.vel:getNormalized(), sh)
                        net.start("dc_hit")
                        net.writeUInt(id, 16)
                        net.writeVector(tr.HitPos)
                        net.writeVector(tr.HitNormal)
                        net.send()
                    end
                else
                    sh.pos = to
                    sh.vel = sh.vel + gs * dt
                end
            end
        end
    end

    -- the driver leaves, or the chip is removed while someone is sitting in it
    local function release(p)
        if not isValid(p) then return end
        net.start("dc_cam")
        net.writeUInt(0, 16)
        net.send(p)
        pcall(enableHud, p, false)
        driverShow(p, true)
    end

    hook.add("removed", "dc_server_off", function()
        release(driver)
        if isValid(base) then base:remove() end
        if isValid(seat) then seat:remove() end
        for _, c in pairs(carriers) do if isValid(c) then c:remove() end end
    end)

    timer.create("dc_carriers", 3, 0, function()
        if isValid(base) then makeCarriers() sendCarriers() end
    end)
    local nextSend, nextBuild = 0, 0
    hook.add("tick", "dc_server", function()
        local t, dt = timer.curtime(), game.getTickInterval()
        if not isValid(base) or not isValid(seat) then
            if built then
                if not gone then
                    gone = true
                    release(driver)
                    driver = nil
                    say("gone", "the base was removed, respawn the chip to rebuild it.")
                end
                return
            end
            if t >= nextBuild then
                nextBuild = t + 0.5
                build()
            end
            return
        end

        local d = seat:getDriver()
        if not isValid(d) then d = nil end
        if d ~= driver then
            if isValid(driver) then
                release(driver)
                seatShow(true)
            end
            driver = d
            aimDir = nil
            pick, locked = nil, false
            sendTarget()
            if d then
                engaged = true
                if base:isFrozen() then base:enableMotion(true) end
                pcall(enableHud, d, true)
                driverShow(d, false)
                seatShow(false)
                net.start("dc_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(d)
            end
        end
        if engaged and not base:isFrozen() then physics(dt) end
        if MissileRegen > 0 then
            if missiles >= MissileMax then missileTimer = t + MissileRegen
            elseif t >= missileTimer then missiles = missiles + 1; missileTimer = t + MissileRegen end
        end
        aimStep(dt)
        poseParts(dt)
        moveCarriers()
        fireStep()
        fly(dt)
        if pick and pick.ent and not isValid(pick.ent) and t >= nextTarget then
            nextTarget = t + 0.1
            pick, locked = nil, false
            sendTarget()
        end

        if t >= nextSend then
            nextSend = math.max(nextSend + 1 / SendRate, t)
            net.start("dc_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(engaged)
            net.writeFloat(speedFrac)
            net.writeUInt(missiles, 8)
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

-- ============================================================
-- CLIENT: the model, turret and wing gun movement, hum, HUD
-- ============================================================
if CLIENT then
    local S = {base = 0, speed = 0}
    local base
    local holo, meshes = {}, {}
    local mats = {}
    -- CR holds the carrier prop of each moving part, a global so the hooks stay under the upvalue limit
    CR, CRW = {}, nil
    local PARTS = {"hull", "turret", "gunbase", "barrel", "dbaseL", "dturretL", "dgunL", "dbarrelL", "dbaseR", "dturretR", "dgunR", "dbarrelR"}
    local function meshOf(name) return (string.gsub(name, "[LR]$", "")) end

    net.receive("dc_state", function()
        S.base = net.readUInt(16)
        S.powered = net.readBool()
        S.speed = net.readFloat()
        S.missiles = net.readUInt(8)
        if net.readBool() then
            S.driver = net.readUInt(16)
            S.aim = net.readVector()
            S.ready = net.readBool()
        else
            S.driver, S.aim = nil, nil
        end
    end)

    net.receive("dc_carriers", function()
        local w = {}
        for _, n in ipairs(CARRIER) do w[n] = net.readUInt(16) end
        CRW = w
    end)
    timer.create("dc_cr", 0.5, 0, function()
        if not CRW then return end
        for name, idx in pairs(CRW) do
            local e = idx > 0 and entity(idx) or nil
            if e and isValid(e) then CR[name] = e elseif CR[name] then CR[name] = nil end
        end
    end)

    local function loadMaterials()
        for _, name in ipairs({"hull", "misc"}) do
            local ok, err = pcall(function()
                local m = material.create("VertexLitGeneric")
                m:setTextureURL("$basetexture", TexURL[name], function(_, _, _, _, layout)
                    if layout then layout(0, 0, 1024, 1024) end
                end)
                mats[name] = m
            end)
            if not ok then print("Dazis Cruiser: texture error " .. tostring(err)) end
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
                pcall(setupPermissionRequest, {"http.get"}, "Dazis Cruiser downloads its model from GitHub.", true)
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

    local function removeAll()
        for _, h in pairs(holo) do if isValid(h) then h:remove() end end
        holo = {}
    end

    -- parts with a carrier copy its pose. Barrels and wing bases ride on the part they are fixed to
    local PARENT = {barrel = "gunbase", dbarrelL = "dgunL", dbarrelR = "dgunR", dbaseL = "hull", dbaseR = "hull"}
    local function makeHolos()
        for _, name in ipairs(PARTS) do
            local h = hologram.create(base:getPos(), base:getAngles(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
            h:setNoDraw(true)
            local up = PARENT[name] and holo[PARENT[name]]
            if up then
                h:setParent(up)
                h:setLocalPos(name == "dbaseL" and SmallPivotL * Scale or name == "dbaseR" and SmallPivotR * Scale or V0)
                h:setLocalAngles(Angle(0, 0, 0))
            end
            holo[name] = h
        end
    end

    local applied, shown = {}, {}
    local function applyMeshes()
        for name, h in pairs(holo) do
            local m = meshes[meshOf(name)]
            local mat = m and mats[m.mat]
            if m and mat and applied[h] ~= m then
                applied[h] = m
                if name == "hull" then print("Dazis Cruiser: model showing.") end
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                h:setRenderBounds(Vector(-60, -60, -30) * Scale, Vector(60, 60, 40) * Scale)
            end
        end
    end

    loadMaterials()

    local humOn = false
    local function humSet(on)
        humOn = on
        for _, s in ipairs({DCHum, DCHum2}) do
            if s then pcall(on and s.play or s.pause, s) end
        end
    end

    hook.add("think", "dc_client", function()
        if builder then
            if cpuAverage() < cpuMax() * 0.3 then
                local ok, done = pcall(builder)
                if not ok then print("Dazis Cruiser: model error " .. tostring(done)); builder = nil
                elseif done == true then builder = nil end
            end
        elseif not meshes.hull then
            fetchMesh()
        end

        local e = S.base > 0 and entity(S.base) or nil
        if not isValid(e) then e = nil end
        if e ~= base then
            removeAll()
            applied, shown = {}, {}
            base = e
            if base then makeHolos() end
        end
        if not base then
            if humOn then humSet(false) end
            return
        end

        applyMeshes()

        if applied[holo.hull] and not CR.hull then
            CRwait = (CRwait or timer.curtime())
            if timer.curtime() - CRwait > 6 and not CRsaid then
                CRsaid = true
                local n, v = 0, 0
                for _, idx in pairs(CRW or {}) do
                    if idx > 0 then n = n + 1 end
                    local e = idx > 0 and entity(idx) or nil
                    if e and isValid(e) then v = v + 1 end
                end
                print("Dazis Cruiser: the model is ready but the hull carrier is missing here. Server sent " .. (CRW and "a list" or "no list") .. ", " .. n .. " carriers named, " .. v .. " found by this client.")
            end
        end
        -- every moving part copies the pose of its carrier prop, which the server moved. A part stays hidden until its model and carrier are both there
        for _, name in ipairs(PARTS) do
            local h = holo[name]
            local root = PARENT[name] or name
            local c = CR[root]
            local show = applied[h] ~= nil and c ~= nil and isValid(c) and isValid(holo[root])
            if show and root == name then
                h:setPos(c:getPos())
                h:setAngles(c:getAngles())
            end
            if shown[h] ~= show then
                shown[h] = show
                h:setNoDraw(not show)
            end
        end

        local want = S.powered and true or false
        if want ~= humOn then humSet(want) end
        if humOn then
            pcall(function()
                if DCHum then
                    DCHum:setPos(base:getPos())
                    DCHum:setVolume(EngineVolume)
                    DCHum:setPitch(EnginePitchMin + (EnginePitchMax - EnginePitchMin) * S.speed)
                end
                if DCHum2 then
                    DCHum2:setPos(base:getPos())
                    DCHum2:setVolume(Hum2Volume)
                    DCHum2:setPitch(0.7 + 0.3 * S.speed)
                end
            end)
        end
    end)

    hook.add("drawhud", "dc_hud", function()
        if not ShowHud or S.driver ~= player():entIndex() or not isValid(base) then return end
        local w, h = render.getGameResolution()
        local cx, cy = w / 2, h / 2
        render.setColor(Color(255, 150, 40, 220))
        render.drawLine(cx - 14, cy, cx - 5, cy)
        render.drawLine(cx + 5, cy, cx + 14, cy)
        render.drawLine(cx, cy - 14, cx, cy - 5)
        render.drawLine(cx, cy + 5, cx, cy + 14)
        if S.aim then
            local p = S.aim:toScreen()
            if p.visible then
                render.setColor(S.ready and Color(90, 255, 110, 230) or Color(255, 80, 60, 230))
                render.drawCircle(p.x, p.y, 10)
            end
        end
        render.setColor(Color(255, 150, 40, 230))
        render.setFont("Trebuchet24")
        local kph = base:getVelocity():getLength() * M_PER_UNIT * 3.6
        render.drawSimpleText(cx, h - 110, "Dazis Cruiser", 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph", 1)
        render.drawSimpleText(cx, h - 58, (S.ready and "READY" or "LOADING") .. "   MISSILES " .. (S.missiles or 0), 1)
    end)
end
