-- Dazis Purger Class Cruiser from Zerahypt, by Zeke. Run by ZerahyptLoader, the settings live in the loader.
ShotURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/shot_1ff02082.wav"
SmallURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/small_ee5e40fc.wav"
HitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/bothunter/hit_d7bc81b5.wav"
LaunchURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/launch_28f171f8.wav"
ShowGuides = false

-- links to the model, textures and sounds
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/mesh_1e780638.txt"
TexURL = {
    hull = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/hull_078f6e10.png",
    misc = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/misc_2609fb31.png",
}
HumURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/hum_c6198044.wav"
Hum2URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/daziscruiser/hum2_f57e3740.wav"

-- the three kinds of shot. Server and client both read this table
local KIND = {
    [0] = {life = ShellLife, grav = true, dmg = DirectDamage, blast = BlastDamage, radius = BlastRadius, voice = "shot", vol = ShotVolume, col = TracerColor, width = 1, len = 1},
    [1] = {life = MissileLife, grav = false, dmg = MissileDamage, blast = MissileBlast, radius = MissileRadius, voice = "launch", vol = LaunchVolume, col = MissileColor, width = 1.6, len = 0.7},
    [2] = {life = SmallLife, grav = false, dmg = SmallDamage, blast = 0, radius = 0, voice = "small", vol = SmallVolume, col = SmallColor, width = 0.5, len = 0.4, small = true},
}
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
    local shells, fx, mats, voices = {}, {}, {}, {shot = {}, hit = {}, launch = {}, small = {}}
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
    timer.create("dc_sounds", 1, 0, function()
        if not hasPermission("bass.loadURL", ShotURL) then return end
        timer.remove("dc_sounds")
        loadVoices("shot", ShotURL, 2)
        loadVoices("hit", HitURL, 3)
        loadVoices("launch", LaunchURL, 2)
        loadVoices("small", SmallURL, 3)
    end)

    local tgt, tgtShown

    hook.add("inputpressed", "dc_keys", function(button)
        if camBase == 0 then return end
        local code = (button == AlarmKey and 1) or (button == DropKey and 2) or (button == SelectKey and 3)
            or (button == CycleKey and 4) or (button == LockKey and 5)
        if not code then return end
        net.start("dc_key")
        net.writeUInt(code, 3)
        net.send()
    end)

    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "dc_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

    net.receive("dc_target", function()
        if not net.readBool() then tgt, tgtShown = nil, nil return end
        tgt = {pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn on the screen, so it shows through walls
    hook.add("drawhud", "dc_target", function()
        if camBase == 0 or not tgt then return end
        tgtShown = tgtShown and tgtShown + (tgt.pos - tgtShown) * math.min(1, timer.frametime() * 15) or tgt.pos
        local p = tgtShown:toScreen()
        if not p.visible then return end
        local x, y = p.x, p.y
        render.setColor(tgt.locked and Color(255, 50, 40, 255) or Color(255, 200, 40, 255))
        render.drawCircle(x, y, 18)
        render.drawLine(x - 30, y, x - 10, y)
        render.drawLine(x + 10, y, x + 30, y)
        render.drawLine(x, y - 30, x, y - 10)
        render.drawLine(x, y + 10, x, y + 30)
        local b = entity(camBase)
        local dist = isValid(b) and math.floor(b:getPos():getDistance(tgt.pos) / Scale + 0.5) or 0
        render.setFont("Trebuchet18")
        render.drawSimpleText(x, y + 34, tgt.name .. "  " .. dist .. " m", 1)
        if tgt.locked then render.drawSimpleText(x, y - 50, "LOCKED", 1) end
    end)

    local KEYS_HELP = {
        {"W / S", "drive"}, {"A / D", "turn"}, {"Mouse", "aim"}, {"Left click", "cannon"},
        {"Right click", "missiles"}, {"R", "wing guns"}, {"Scroll", "zoom"}, {"Middle click", "pick target"},
        {"C", "next player"}, {"V", "lock gun on target"}, {"E", "get out"},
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

    -- the camera looks straight along your aim through a point above the vehicle, so the crosshair is where the gun goes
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
        -- the gun aims with the camera's own angles, the same way the mechs do
        local t = timer.curtime()
        if t - aimSent >= 0.05 then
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
end

-- hover, driving, turret, gun and targeting
if SERVER then
    local base, seat, driver
    local engaged = false
    local aimYaw, aimPitch, barrelHit = 0, 0, Vector()
    local speedFrac, lastShot, nextShot = 0, -100, 0
    local seen, nextScan = {}, 0
    local shells, shellId = {}, 0
    local missiles, nextMissile, missileTimer = MissileStart, 0, 0
    local sy, sp, nextSmall, smallAlt, barrelAlt, aimHitPt = {0, 0}, {0, 0}, 0, 0, 1, nil
    local SPIV = {SmallPivotL, SmallPivotR}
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

    local function sendTarget(unreliable)
        if not driver then return end
        local at = pickPoint()
        net.start("dc_target")
        net.writeBool(at ~= nil)
        if at then
            net.writeVector(at)
            net.writeBool(locked)
            net.writeString(pick.name)
        end
        net.send(driver, unreliable)
    end

    local function nameOf(e)
        if e:isPlayer() then return e:getName() end
        return e:getClass()
    end

    local function selectAim()
        if not aimDir then return end
        local eye = base:getPos() + Vector(0, 0, CamHeight)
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
        pick = {ent = nextOne, name = nameOf(nextOne)}
    end

    net.receive("dc_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if ply ~= driver or not isValid(base) then return end
        if code <= 2 then
            if t - keyAt < 0.4 then return end
            keyAt = t
            if code == 1 then
                lastSpot = t
                net.start("dc_warn")
                net.send()
            else
                net.start("dc_clunk")
                net.writeVector(base:getPos())
                net.send()
            end
            return
        end
        if code == 3 then selectAim()
        elseif code == 4 then cyclePlayers()
        elseif code == 5 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

    net.receive("dc_aim", function(_, ply)
        if ply ~= driver then return end
        aimDir = Angle(net.readFloat(), net.readFloat(), 0):getForward()
    end)

    local function say(key, msg)
        if said[key] then return end
        said[key] = true
        print("Dazis Cruiser: " .. msg)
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
        local at = chip():getPos()
        local gz = ground(at + Vector(0, 0, 40), 2000)
        if gz then at = Vector(at.x, at.y, gz + (ParkHeight - ModelOffset.z) * Scale) end
        local ang = Angle(0, yaw - FrontYaw, 0)
        base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
        seat = prop.createSeat(at + Vector(0, 0, 6), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        base:setMass(1000)
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        seat:setMaterial("models/effects/vol_light001")
        say("built", "built. Press E on the seat in the middle of the body.")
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
        if driver then
            if driver:keyDown(IN_KEY.FORWARD) then thr = thr + 1 end
            if driver:keyDown(IN_KEY.BACK) then thr = thr - 1 end
            if driver:keyDown(IN_KEY.MOVELEFT) then turn = turn + 1 end
            if driver:keyDown(IN_KEY.MOVERIGHT) then turn = turn - 1 end
        end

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
        if not gz then af, as = af * 0.3, as * 0.3 end
        speedFrac = math.min(1, math.abs(vf) / top)
        base:applyForceCenter((fwd * af + left * as + up * lift) * (base:getMass() * dt))

        local slope = 0
        if GroundTilt and gF and gA then
            slope = math.clamp(math.deg(math.atan((gF - gA) / (2 * HoverSpan * Scale))), -MaxTilt, MaxTilt)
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
        aimHitPt = nil
        local lockAt = locked and pickPoint()
        if driver and (aimDir or lockAt) then
            local eye = base:getPos() + Vector(0, 0, CamHeight)
            local hit = lockAt or trace.line(eye, eye + aimDir * AimDistance, target).HitPos
            aimHitPt = hit
            local l = yawRot(base:worldToLocal(base:getPos() + (hit - pivot):getNormalized()), -FrontYaw)
            wantYaw = math.deg(math.atan2(l.y, l.x))
            wantPitch = math.clamp(-math.deg(math.asin(math.clamp(l.z, -1, 1))), -GunUp, GunDown)
        end
        local step = TurretSpeed * dt
        aimYaw = (aimYaw + math.clamp((wantYaw - aimYaw + 180) % 360 - 180, -step, step) + 180) % 360 - 180
        aimPitch = aimPitch + math.clamp(wantPitch - aimPitch, -step, step)
        for i = 1, 2 do
            local wy, wp = 0, 0
            if driver and aimHitPt then
                local pv = base:localToWorld(modelPoint(SPIV[i] + SmallHinge))
                local l = yawRot(base:worldToLocal(base:getPos() + (aimHitPt - pv):getNormalized()), -FrontYaw)
                wy = math.deg(math.atan2(l.y, l.x))
                wp = math.clamp(-math.deg(math.asin(math.clamp(l.z, -1, 1))), -SmallUp, SmallDown)
            end
            local st = SmallSpeed * dt
            sy[i] = (sy[i] + math.clamp((wy - sy[i] + 180) % 360 - 180, -st, st) + 180) % 360 - 180
            sp[i] = sp[i] + math.clamp(wp - sp[i], -st, st)
        end
        if not driver then return end

        local d = yawRot(Angle(aimPitch, aimYaw, 0):getForward(), FrontYaw)
        local dir = base:localToWorld(d) - base:getPos()
        local muzzle = pivot + dir * (MuzzleLength * Scale)
        barrelHit = trace.line(muzzle, muzzle + dir * AimDistance, target).HitPos

        local t = timer.curtime()
        if driver:keyDown(SmallKey) and t >= nextSmall and aimHitPt then
            nextSmall = t + SmallReload
            smallAlt = smallAlt % 2 + 1
            local i = smallAlt
            local sd = yawRot(Angle(sp[i], sy[i], 0):getForward(), FrontYaw)
            local sdir = base:localToWorld(sd) - base:getPos()
            local from = base:localToWorld(modelPoint(SPIV[i] + SmallHinge)) + sdir * (SmallMuzzle * Scale)
            shellId = (shellId + 1) % 65536
            shells[shellId] = {pos = from, vel = sdir * (SmallSpeed2 * Scale), born = t, by = driver, kind = 2}
            net.start("dc_fire")
            net.writeUInt(shellId, 16)
            net.writeUInt(2, 2)
            net.writeVector(from)
            net.writeVector(sdir * (SmallSpeed2 * Scale))
            net.send()
        end
        if driver:keyDown(IN_KEY.ATTACK2) and t >= nextMissile and missiles >= #MissilePoints and (aimDir or lockAt) then
            nextMissile = t + MissileReload
            missiles = missiles - #MissilePoints
            local eye = base:getPos() + Vector(0, 0, CamHeight)
            local hitp = lockAt or trace.line(eye, eye + aimDir * AimDistance, target).HitPos
            local function launch(at)
                if not isValid(base) or not driver then return end
                local from = base:localToWorld(modelPoint(at))
                local vel = (hitp - from):getNormalized() * (MissileSpeed * Scale)
                shellId = (shellId + 1) % 65536
                shells[shellId] = {pos = from, vel = vel, born = timer.curtime(), by = driver, kind = 1}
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
        if not driver:keyDown(FireKey) or t < nextShot then return end
        nextShot = t + ReloadTime
        lastShot = t

        if GunSpread > 0 then
            local a = dir:getAngle()
            dir = Angle(a.p + (math.random() * 2 - 1) * GunSpread, a.y + (math.random() * 2 - 1) * GunSpread, 0):getForward()
        end
        local vel = dir * (ShellSpeed * Scale)
        shellId = (shellId + 1) % 65536
        barrelAlt = -barrelAlt
        local rt = base:localToWorld(yawRot(Angle(aimPitch, aimYaw, 0):getRight(), FrontYaw)) - base:getPos()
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
        local BlastDamage, BlastRadius = KIND[sh.kind].blast, KIND[sh.kind].radius
        local ok, err = pcall(game.bulletDamage, tr.HitPos - dir * 8, dir, KIND[sh.kind].dmg, 1, 20, 32, Vector(), 0, base)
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
            if t - sh.born > KIND[sh.kind].life then
                shells[id] = nil
            else
                local gs = KIND[sh.kind].grav and g or V0
                local to = sh.pos + sh.vel * dt + gs * (0.5 * dt * dt)
                local tr = trace.line(sh.pos, to, function(e) return e ~= base and e ~= seat and e ~= sh.by end, MASK.SHOT)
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
            net.start("dc_warn")
            net.send()
        end
    end

    local nextSend = 0
    hook.add("tick", "dc_server", function()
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
                net.start("dc_cam")
                net.writeUInt(0, 16)
                net.send(driver)
                pcall(enableHud, driver, false)
                pcall(function()
                    driver:setColor(Color(255, 255, 255, 255))
                    driver:setRenderMode(RENDERMODE.NORMAL)
                end)
            end
            driver = d
            aimDir = nil
            pick, locked = nil, false
            if d then
                engaged = true
                if base:isFrozen() then base:enableMotion(true) end
                pcall(enableHud, d, true)
                pcall(function()
                    d:setColor(Color(255, 255, 255, 0))
                    d:setRenderMode(RENDERMODE.TRANSALPHA)
                end)
                net.start("dc_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(d)
            end
        end
        if engaged and not base:isFrozen() then physics(dt) end
        if missiles >= MissileMax then missileTimer = t + MissileRegen
        elseif t >= missileTimer then missiles = missiles + 1; missileTimer = t + MissileRegen end
        aim(dt)
        fly(dt)
        scan(t)
        if pick and t >= nextTarget then
            nextTarget = t + 0.1
            if pick.ent and not isValid(pick.ent) then
                pick, locked = nil, false
                sendTarget()
            else
                sendTarget(true)
            end
        end

        if t >= nextSend then
            nextSend = t + 0.066
            net.start("dc_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(engaged)
            net.writeFloat(aimYaw)
            net.writeFloat(aimPitch)
            net.writeFloat(speedFrac)
            net.writeUInt(missiles, 8)
            net.writeFloat(sy[1])
            net.writeFloat(sp[1])
            net.writeFloat(sy[2])
            net.writeFloat(sp[2])
            net.writeBool(t - lastShot < 5 or t - lastSpot < 5)
            net.writeBool(true)
            net.writeBool(true)
            net.writeBool(true)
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
    local ys, ps = {0, 0}, {0, 0}
    local guides = {}
    local PARTS = {"hull", "turret", "gunbase", "barrel", "dbaseL", "dturretL", "dgunL", "dbarrelL", "dbaseR", "dturretR", "dgunR", "dbarrelR"}
    local function meshOf(name) return (string.gsub(name, "[LR]$", "")) end

    net.receive("dc_state", function()
        S.base = net.readUInt(16)
        DCBase = S.base
        S.powered = net.readBool()
        S.yaw = net.readFloat()
        S.pitch = net.readFloat()
        S.speed = net.readFloat()
        S.missiles = net.readUInt(8)
        S.sy1, S.sp1, S.sy2, S.sp2 = net.readFloat(), net.readFloat(), net.readFloat(), net.readFloat()
        S.attack = net.readBool()
        S.ring = net.readBool()
        S.vert = net.readBool()
        S.gun = net.readBool()
        if net.readBool() then
            S.driver = net.readUInt(16)
            S.aim = net.readVector()
            S.ready = net.readBool()
        else
            S.driver = nil
        end
    end)

    local function loadMaterials()
        for _, name in ipairs({"hull", "misc"}) do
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
            if ok then mats[name] = m else print("Dazis Cruiser: texture error " .. tostring(err)) end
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
        local PARENT = {barrel = "gunbase", dgunL = "dturretL", dbarrelL = "dgunL", dgunR = "dturretR", dbarrelR = "dgunR"}
        local AT = {turret = TurretPivot, gunbase = TurretPivot + GunPivot,
            dbaseL = SmallPivotL, dturretL = SmallPivotL, dbaseR = SmallPivotR, dturretR = SmallPivotR}
        for _, name in ipairs(PARTS) do
            local h = hologram.create(base:getPos(), base:getAngles(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
            h:setNoDraw(true)
            local up = PARENT[name] and holo[PARENT[name]]
            if up then
                h:setParent(up)
                h:setLocalPos((name == "dgunL" or name == "dgunR") and SmallHinge * Scale or V0)
                h:setLocalAngles(Angle(0, 0, 0))
            else
                h:setParent(base)
                h:setLocalPos(modelPoint(AT[name] or V0))
                h:setLocalAngles(Angle(0, FrontYaw, 0))
            end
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
            local m = meshes[meshOf(name)]
            local mat = m and mats[m.mat]
            if m and mat and applied[h] ~= m then
                applied[h] = m
                if name == "hull" then print("Dazis Cruiser: model showing.") end
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                h:setRenderBounds(Vector(-60, -60, -30) * Scale, Vector(60, 60, 40) * Scale)
                h:setNoDraw(false)
            end
        end
    end

    loadMaterials()
    loadSound("hum", HumURL, "3d mono noblock noplay", function(s) s:setLooping(true) end)
    loadSound("hum2", Hum2URL, "3d mono noblock noplay", function(s) s:setLooping(true) end)

    net.receive("dc_warn", function()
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
            applied = {}
            base = e
            if base then makeHolos() end
        end
        if not base then
            if humOn then humOn = false; pcall(snd.hum.pause, snd.hum); if snd.hum2 then pcall(snd.hum2.pause, snd.hum2) end end
            return
        end

        local t = timer.curtime()
        applyMeshes()

        local k = math.min(1, timer.frametime() * 14)
        yaw = yaw + ((S.yaw - yaw + 180) % 360 - 180) * k
        pitch = pitch + (S.pitch - pitch) * k
        if holo.turret then holo.turret:setLocalAngles(Angle(0, FrontYaw + yaw, 0)) end
        if holo.gunbase then holo.gunbase:setLocalAngles(Angle(pitch, FrontYaw + yaw, 0)) end
        for i, side in ipairs({"L", "R"}) do
            ys[i] = ys[i] + (((S["sy" .. i] or 0) - ys[i] + 180) % 360 - 180) * k
            ps[i] = ps[i] + ((S["sp" .. i] or 0) - ps[i]) * k
            if holo["dturret" .. side] then holo["dturret" .. side]:setLocalAngles(Angle(0, FrontYaw + ys[i], 0)) end
            if holo["dgun" .. side] then holo["dgun" .. side]:setLocalAngles(Angle(ps[i], 0, 0)) end
        end

        for key, h in pairs(guides) do
            h:setNoDraw(S[key] or S.driver ~= nil)
        end

        local hum, hum2 = snd.hum, snd.hum2
        if hum then
            if S.powered ~= humOn then
                humOn = S.powered
                if humOn then
                    pcall(hum.play, hum)
                    if hum2 then pcall(hum2.play, hum2) end
                else
                    pcall(hum.pause, hum)
                    if hum2 then pcall(hum2.pause, hum2) end
                end
            end
            if humOn then
                pcall(function()
                    hum:setPos(base:getPos())
                    hum:setVolume(EngineVolume)
                    hum:setPitch(EnginePitchMin + (EnginePitchMax - EnginePitchMin) * S.speed)
                    if hum2 then
                        hum2:setPos(base:getPos())
                        hum2:setVolume(Hum2Volume)
                        hum2:setPitch(0.7 + 0.3 * S.speed)
                    end
                end)
            end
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
        render.drawSimpleText(cx, h - 110, "Dazis Cruiser", 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph", 1)
        render.drawSimpleText(cx, h - 58, (S.ready and "READY" or "LOADING") .. "   MISSILES " .. (S.missiles or 0), 1)
    end)
end
