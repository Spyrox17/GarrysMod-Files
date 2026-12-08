-- Carbondyle Strife Cruiser C.020 from Zerahypt, by Zeke. Run by ZerahyptLoader-StrifeCruiser, the settings live in the loader.
-- links to the model, textures and sounds
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/mesh_978365da.txt"
TexURL = {
    hull = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/hull_4c400fb9.png",
    wheel = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/wheel_d09974c6.png",
    misc = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/misc_9f46ffc5.png",
}
ShotURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/shot_10bdb1c0.wav"
HitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/hit_2e9c56a3.wav"
HornURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/horn_ca14a629.wav"
StartURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/start_0edd2eae.wav"
BumpURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/bump_7b7e76f2.wav"
RunURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/run_e2411952.wav"
WheelURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/wheel_c2e28b33.wav"
AirURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/air_8448151f.wav"
WhistleURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/whistle_9963dd11.wav"
GeneratorURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/generator_a5b9bc2a.wav"
GroundURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/ground_32bee6c9.wav"

-- places on the vehicle, in game meters: forward, left, up
local TURRET = Vector(8.9, 0, 0.3)        -- turret ring
local GUN = Vector(0.2, 0, 0.9)           -- gun hinge, measured from the turret ring and turning with it
local MUZZLE = 2.0                        -- hinge to the end of the barrel
local AXLE = {L = Vector(-6.02, 1.797, 1.538), R = Vector(-6.02, -1.797, 1.538)}
local HUB = {L = Vector(0, 2.739, -0.997), R = Vector(0, -2.739, -0.997)}   -- wheel middle from its axle hinge
local CAMBER = {L = -20, R = 20}
local WHEEL_RADIUS, HALF_TRACK, HUB_OUT = 2.55, 4.3, 2.74
local REAR_X, FRONT_X = -6.02, 9.0        -- where it touches the ground
local REAR_Y = 4.3
local REAR_Z, FRONT_Z = -2.0, -1.64       -- bottom of the wheels and of the bow
-- outline used to stop it driving through walls
local PROBES = {
    {13.8, 0, 9}, {9.5, 2.8, 7}, {9.5, -2.8, 7}, {2, 2.8, 2}, {2, -2.8, 2},
    {-3.5, 5.3, -3.5}, {-3.5, -5.3, -3.5}, {-8.6, 5.3, -6}, {-8.6, -5.3, -6}, {-8.8, 0, -5},
}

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
    end

    -- sounds wait for the permission the downloaded code asks for
    timer.create("sc_sounds", 1, 0, function()
        if not hasPermission("bass.loadURL", ShotURL) then return end
        timer.remove("sc_sounds")
        loadVoices("shot", ShotURL, 2, function() loadVoices("hit", HitURL, 2) end)
    end)

    local tgt, tgtShown

    hook.add("inputpressed", "sc_keys", function(button)
        if camBase == 0 then return end
        local code = (button == HornKey and 1) or (button == SelectKey and 3)
            or (button == CycleKey and 4) or (button == LockKey and 5)
        if not code then return end
        net.start("sc_key")
        net.writeUInt(code, 3)
        net.send()
    end)

    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "sc_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

    net.receive("sc_target", function()
        if not net.readBool() then tgt, tgtShown = nil, nil return end
        tgt = {pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn on the screen, so it shows through walls
    hook.add("drawhud", "sc_target", function()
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
        {"W / S", "drive"}, {"A / D", "turn"}, {"Space", "brake"}, {"Mouse", "aim"}, {"Left click", "fire"},
        {"Scroll", "zoom"}, {"Middle click", "pick target"}, {"C", "next player"},
        {"V", "lock gun on target"}, {"1", "horn"}, {"E", "get out"},
    }

    hook.add("drawhud", "sc_help", function()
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

    net.receive("sc_fire", function()
        local id, pos, vel = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = {p0 = pos, vel = vel, t0 = t}
        fx[#fx + 1] = {kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.18}
        fx[#fx + 1] = {kind = "smoke", pos = pos, t0 = t, dur = SmokeTime, seed = id + 7, size = 0.5}
        SCShot = t
        play("shot", pos, ShotVolume)
    end)

    net.receive("sc_hit", function()
        local id, pos, normal = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = nil
        fx[#fx + 1] = {kind = "boom", pos = pos + normal * 20, normal = normal, t0 = t, dur = 0.7, seed = id}
        fx[#fx + 1] = {kind = "smoke", pos = pos + normal * 40, t0 = t, dur = SmokeTime, seed = id, size = 1}
        play("hit", pos, HitVolume)
    end)

    local aimSent = 0

    net.receive("sc_cam", function() camBase = net.readUInt(16) end)

    hook.add("mousewheeled", "sc_zoom", function(delta)
        if camBase == 0 then return end
        camWant = math.clamp(camWant - delta * CamStep, CamMin, CamMax)
    end)

    -- the camera looks straight along your aim through a point above the vehicle, so the crosshair is where the gun goes
    hook.add("calcview", "sc_cam", function(pos, ang)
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
        if t - aimSent >= 0.05 then
            aimSent = t
            net.start("sc_aim")
            net.writeFloat(ang.p)
            net.writeFloat(ang.y)
            net.send(nil, true)
        end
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

    hook.add("postdrawtranslucentrenderables", "sc_weapon", function(depth, sky)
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
                beam(f.pos, f.pos + f.dir * FlashSize * (0.9 + age), FlashSize * 0.4, faded(EMBER, fade), "sprites/light_glow02_add")
            elseif f.kind == "boom" then
                local fade = 1 - age
                sprite(f.pos, ImpactSize * (0.6 + age), faded(HOT, fade * fade))
                sprite(f.pos, ImpactSize * (1.0 + age), faded(EMBER, fade))
                for j = 1, 14 do
                    local th, ph = noise(f.seed, j) * math.pi * 2, noise(f.seed, j + 20) * math.pi * 0.5
                    local d = (Vector(math.cos(th) * math.cos(ph), math.sin(th) * math.cos(ph), math.sin(ph) * 0.8) + f.normal):getNormalized()
                    beam(f.pos + d * ImpactSize * age * 0.8, f.pos + d * ImpactSize * (0.2 + age * 1.2), 12, faded(EMBER, fade))
                end
            else
                local fade = (1 - age) * math.min(1, age * 8)
                local size = ImpactSize * f.size
                for j = 1, 4 do
                    local off = camR * ((noise(f.seed, j) - 0.5) * size * (0.4 + age)) + camU * ((noise(f.seed, j + 9) * 0.5 + age * 0.6) * size * 0.7)
                    sprite(f.pos + off, size * (0.4 + age * 0.7), Color(90, 85, 80, 255 * fade), "particle/particle_smokegrenade")
                end
            end
        end
    end)
end

-- driving, suspension, turret, gun and targeting
if SERVER then
    local base, seat, driver
    local engaged = false
    local aimYaw, aimPitch, barrelHit = 0, 0, Vector()
    local nextShot = 0
    local shells, shellId = {}, 0
    local said = {}
    local aimDir
    local keyAt, bumpAt = 0, 0
    local pick, locked, nextTarget = nil, false, 0
    local drive = {speed = 0, turn = 0, power = false, ground = false}

    local function say(key, msg)
        if said[key] then return end
        said[key] = true
        print("Strife Cruiser: " .. msg)
    end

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
        net.start("sc_target")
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

    local function target(e)
        return e ~= base and e ~= seat and e ~= driver
    end

    local function selectAim()
        if not aimDir then return end
        local eye = base:getPos() + Vector(0, 0, CamHeight)
        local tr = trace.line(eye, eye + aimDir * AimDistance, target)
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

    local function sound(msg)
        net.start(msg)
        net.writeVector(base:getPos())
        net.send()
    end

    net.receive("sc_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if ply ~= driver or not isValid(base) then return end
        if code == 1 then
            if t - keyAt < 0.15 then return end
            keyAt = t
            sound("sc_horn")
            return
        end
        if code == 3 then selectAim()
        elseif code == 4 then cyclePlayers()
        elseif code == 5 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

    net.receive("sc_aim", function(_, ply)
        if ply ~= driver then return end
        aimDir = Angle(net.readFloat(), net.readFloat(), 0):getForward()
    end)

    local function solid(e)
        return e ~= base and e ~= seat and not e:isPlayer()
    end

    local function ground(from, down)
        local mask = MASK.SOLID
        if FloatOnWater then mask = bit.bor(mask, MASK.WATER) end
        local tr = trace.line(from + Vector(0, 0, 2.5 * Scale), from - Vector(0, 0, down), solid, mask)
        if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
    end

    -- how high the middle of the model sits and which way it leans, from the three places it touches
    local function footing(pos, fwd, left)
        local function under(x, y)
            return ground(pos + (fwd * x + left * y) * Scale, SuspensionReach * Scale)
        end
        local gl, gr, gf = under(REAR_X, REAR_Y), under(REAR_X, -REAR_Y), under(FRONT_X, 0)
        local rear = gl and gr and (gl + gr) / 2 or gl or gr
        if not rear and not gf then return end
        local rearZ = rear and rear - REAR_Z * Scale
        local frontZ = gf and gf - FRONT_Z * Scale
        rearZ = rearZ or frontZ
        frontZ = frontZ or rearZ
        local pitch = (frontZ - rearZ) / ((FRONT_X - REAR_X) * Scale)
        local roll = (gl and gr) and (gl - gr) / (2 * REAR_Y * Scale) or 0
        local lim = math.tan(math.rad(MaxTilt))
        return rearZ - REAR_X * Scale * pitch, math.clamp(pitch, -lim, lim), math.clamp(roll, -lim, lim), rear ~= nil
    end

    local function build()
        local yaw = owner():getEyeAngles().y
        local at = chip():getPos() + Vector(math.cos(math.rad(yaw)), math.sin(math.rad(yaw)), 0) * SpawnDistance
        local gz = ground(at + Vector(0, 0, 60), 3000)
        if gz then at = Vector(at.x, at.y, gz + (1.86 + RideHeight - ModelOffset.z) * Scale) end
        local ang = Angle(0, yaw + 90 - FrontYaw, 0)
        base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
        seat = prop.createSeat(base:localToWorld(modelPoint(SeatPos)), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        base:setMass(1000)
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        seat:setMaterial("models/effects/vol_light001")
        say("built", "built. Press E on the seat by the near rail, amidships.")
    end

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
        local height, pitch, roll, wheelsDown = footing(pos, fwd, left)
        local lift, onGround = 0, false
        if height then
            local gap = height + (RideHeight - ModelOffset.z) * Scale - pos.z
            onGround = gap > -0.8 * Scale
            if onGround then
                lift = math.clamp(g + SpringStrength * gap - SpringDamp * v.z, 0, g * (1 + SpringLift))
            end
        end

        local vf, vs = v:dot(fwd), v:dot(left)
        local top = MaxSpeedKph / 3.6 * Scale
        local af
        if brake or not driver then
            af = math.clamp(-vf / dt, -Brake * Scale, Brake * Scale)
        elseif thr ~= 0 then
            local want = thr > 0 and top or -top * ReverseFrac
            local rate = ((want * vf < 0 or math.abs(vf) > math.abs(want)) and Brake or Accel) * Scale
            af = math.clamp((want - vf) / dt, -rate, rate)
        else
            af = -vf * CoastDrag
        end
        local as = -vs * SideGrip
        if not onGround then af, as = 0, 0
        elseif not wheelsDown then af = 0 end
        local push = fwd * af + left * as + up * lift

        local turnRate = turn * TurnRate
        -- walls: look from the keel out to the edge of the hull and cancel any movement into what is there
        local hitSpeed = 0
        for _, p in ipairs(PROBES) do
            local from = base:localToWorld(modelPoint(Vector(p[3], 0, 0)))
            local to = base:localToWorld(modelPoint(Vector(p[1], p[2], 0)))
            local tr = trace.line(from, to, solid, MASK.SOLID)
            if tr.Hit and not tr.StartSolid and math.abs(tr.HitNormal.z) < 0.6 then
                local n = Vector(tr.HitNormal.x, tr.HitNormal.y, 0):getNormalized()
                local into = -v:dot(n)
                if into > 0 then
                    push = push + n * (into / dt)
                    hitSpeed = math.max(hitSpeed, into)
                end
                local arm = to - pos
                local spin = up:cross(arm) * math.rad(turnRate)
                if spin:dot(n) < 0 then turnRate = 0 end
                push = push + n * math.min(8, (to - tr.HitPos):getLength() / Scale * 6) * Scale
            end
        end
        local t = timer.curtime()
        if hitSpeed > 3 * Scale and t - bumpAt > 0.6 then
            bumpAt = t
            sound("sc_bump")
        end
        base:applyForceCenter(push * (base:getMass() * dt))

        local want = up
        if onGround and height then
            want = (up - fwd * pitch - left * roll):getNormalized()
        end
        local bu, bf, bl = base:getUp(), base:getForward(), -base:getRight()
        local axis = bu:cross(want)
        local s = axis:getLength()
        local ang = math.deg(math.atan2(s, bu:dot(want)))
        local av = Vector()
        if s > 0.001 then
            axis = axis / s
            av = Vector(axis:dot(bf), axis:dot(bl), 0) * math.min(90, ang * Uprighting)
        elseif ang > 90 then
            av = Vector(90, 0, 0)
        end
        av.z = turnRate
        local cur = base:getAngleVelocity()
        base:addAngleVelocity((av - cur) * math.min(1, dt * TurnResponse))

        drive.speed = vf / Scale
        drive.turn = cur.z
        drive.power = driver ~= nil and (thr ~= 0 or turn ~= 0)
        drive.ground = onGround
    end

    -- vehicle-frame direction (forward, left, up) to a world direction
    local function worldDir(d)
        return base:localToWorld(yawRot(d, FrontYaw)) - base:getPos()
    end

    local function aim(dt)
        local pivot = base:localToWorld(modelPoint(TURRET + yawRot(GUN, aimYaw)))
        local wantYaw, wantPitch = 0, 0
        local lockAt = locked and pickPoint()
        if driver and (aimDir or lockAt) then
            local eye = base:getPos() + Vector(0, 0, CamHeight)
            local hit = lockAt or trace.line(eye, eye + aimDir * AimDistance, target).HitPos
            if DropCompensation then
                local fall = hit:getDistance(pivot) / (ShellSpeed * Scale)
                hit = hit + Vector(0, 0, 0.5 * ShellGravity * Scale * fall * fall)
            end
            local l = yawRot(base:worldToLocal(base:getPos() + (hit - pivot):getNormalized()), -FrontYaw)
            wantYaw = math.deg(math.atan2(l.y, l.x))
            wantPitch = math.clamp(-math.deg(math.asin(math.clamp(l.z, -1, 1))), -GunUp, GunDown)
        end
        local step = TurretSpeed * dt
        aimYaw = (aimYaw + math.clamp((wantYaw - aimYaw + 180) % 360 - 180, -step, step) + 180) % 360 - 180
        aimPitch = aimPitch + math.clamp(wantPitch - aimPitch, -step, step)
        if not driver then return end

        local dir = worldDir(Angle(aimPitch, aimYaw, 0):getForward())
        local muzzle = pivot + dir * (MUZZLE * Scale)
        local straight = trace.line(muzzle, muzzle + dir * AimDistance, target).HitPos
        local fall = straight:getDistance(muzzle) / (ShellSpeed * Scale)
        barrelHit = straight - Vector(0, 0, 0.5 * ShellGravity * Scale * fall * fall)

        local t = timer.curtime()
        if not driver:keyDown(FireKey) or t < nextShot then return end
        nextShot = t + ReloadTime

        if GunSpread > 0 then
            local a = dir:getAngle()
            dir = Angle(a.p + (math.random() * 2 - 1) * GunSpread, a.y + (math.random() * 2 - 1) * GunSpread, 0):getForward()
        end
        local vel = dir * (ShellSpeed * Scale)
        shellId = (shellId + 1) % 65536
        shells[shellId] = {pos = muzzle, vel = vel, born = t, by = driver}
        if Recoil > 0 and not base:isFrozen() then base:applyForceCenter(dir * (-Recoil * base:getMass())) end
        net.start("sc_fire")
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
                        net.start("sc_hit")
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

    local nextSend = 0
    hook.add("tick", "sc_server", function()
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
                net.start("sc_cam")
                net.writeUInt(0, 16)
                net.send(driver)
                pcall(enableHud, driver, false)
            end
            driver = d
            aimDir = nil
            pick, locked = nil, false
            if d then
                engaged = true
                if base:isFrozen() then base:enableMotion(true) end
                pcall(enableHud, d, true)
                net.start("sc_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(d)
                sound("sc_start")
            end
        end
        if engaged and not base:isFrozen() then physics(dt) end
        aim(dt)
        fly(dt)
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
            net.start("sc_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(engaged)
            net.writeFloat(aimYaw)
            net.writeFloat(aimPitch)
            net.writeFloat(drive.speed)
            net.writeFloat(drive.turn)
            net.writeBool(drive.power)
            net.writeBool(drive.ground)
            net.writeBool(driver ~= nil)
            if driver then
                net.writeUInt(driver:entIndex(), 16)
                net.writeVector(barrelHit)
                net.writeBool(t >= nextShot)
                net.writeFloat(math.max(0, nextShot - t))
            end
            net.send(nil, true)
        end
    end)
end

-- the body, wheels and engine sounds
if CLIENT then
    local S = {base = 0, yaw = 0, pitch = 0, speed = 0, turn = 0}
    local base
    local holo, hubs, meshes = {}, {}, {}
    local mats = {}
    local snd = {}
    local yaw, pitch = 0, 0
    local roll, swing = {L = 0, R = 0}, {L = 0, R = 0}
    local PARTS = {"hull", "axleL", "axleR", "wheelL", "wheelR", "turret", "gunbase", "barrel"}

    net.receive("sc_state", function()
        S.base = net.readUInt(16)
        S.powered = net.readBool()
        S.yaw = net.readFloat()
        S.pitch = net.readFloat()
        S.speed = net.readFloat()
        S.turn = net.readFloat()
        S.power = net.readBool()
        S.ground = net.readBool()
        if net.readBool() then
            S.driver = net.readUInt(16)
            S.aim = net.readVector()
            S.ready = net.readBool()
            S.reload = net.readFloat()
        else
            S.driver = nil
        end
    end)

    local function loadMaterials()
        for _, name in ipairs({"hull", "wheel", "misc"}) do
            local ok, err = pcall(function()
                local m = material.create("VertexLitGeneric")
                m:setTextureURL("$basetexture", TexURL[name], function(_, _, _, _, layout)
                    if layout then layout(0, 0, 1024, 1024) end
                end)
                mats[name] = m
            end)
            if not ok then print("Strife Cruiser: texture error " .. tostring(err)) end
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
                pcall(setupPermissionRequest, {"http.get"}, "Strife Cruiser downloads its model from GitHub.", true)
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
        {"horn", HornURL}, {"start", StartURL}, {"bump", BumpURL},
        {"run", RunURL, true}, {"wheel", WheelURL, true}, {"air", AirURL, true},
        {"whistle", WhistleURL, true}, {"generator", GeneratorURL, true}, {"ground", GroundURL, true},
    }
    local nextWant, loading = 1, false
    local function loadSounds()
        local w = WANT[nextWant]
        if not w or loading or not hasPermission("bass.loadURL", w[2]) then return end
        loading = true
        local ok = pcall(bass.loadURL, w[2], "3d mono noblock noplay", function(s)
            loading = false
            nextWant = nextWant + 1
            if not s then return end
            snd[w[1]] = {s = s, on = false, vol = 0}
            pcall(s.pause, s)
            pcall(s.setFade, s, 500, SoundRange)
            if w[3] then pcall(s.setLooping, s, true) end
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
    oneShot("sc_horn", "horn", function() return HornVolume end)
    oneShot("sc_start", "start", function() return EngineVolume end)
    oneShot("sc_bump", "bump", function() return EngineVolume end)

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

    -- volume curves from the game's three engine layers
    local function curve(points, x)
        if x <= points[1][1] then return points[1][2] end
        for i = 2, #points do
            local a, b = points[i - 1], points[i]
            if x <= b[1] then return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1]) end
        end
        return points[#points][2]
    end
    local AIR = {{0.146, 0}, {1, 0.3}}
    local WHISTLE = {{0.072, 0}, {1, 0.4}}
    local GENERATOR = {{0.19, 0}, {0.8, 0.2}, {4, 0}}

    local spool, runVol = 0, 0
    local function engineSounds(pos, dt)
        -- the engine spins up while you hold a drive key and runs down slowly after
        if S.power then spool = math.min(1, spool + dt / 4)
        else spool = math.max(0, spool - spool * dt * 0.3 - dt * 0.02) end
        local w = spool * 7
        local on = w > 0.6 and EngineVolume or 0
        loop("air", pos, curve(AIR, w / 10) * on, math.max(0.5, w / 10))
        loop("whistle", pos, curve(WHISTLE, w / 20) * on, w / 20)
        loop("generator", pos, curve(GENERATOR, w / 2) * 2 * on, w / 2)
        runVol = math.clamp(runVol + (S.power and dt or -dt) * 0.4, 0, 0.2)
        loop("run", pos, runVol * EngineVolume * 2, 1)
        local wheelW = math.abs(S.speed) / WHEEL_RADIUS + math.abs(math.rad(S.turn)) * HALF_TRACK / WHEEL_RADIUS
        loop("wheel", pos, 0.3 * math.clamp(wheelW - 0.3, 0, 1) * EngineVolume, wheelW / 10)
        local fast = S.ground and math.clamp(math.abs(S.speed) / 20, 0, 1) or 0
        loop("ground", pos, fast * GroundVolume, 0.8 + fast * 0.3)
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
        holo.turret = piece(base, modelPoint(TURRET), face)
        holo.gunbase = piece(base, modelPoint(TURRET + GUN), face)
        holo.barrel = piece(holo.gunbase, Vector(), Angle())
        for _, side in ipairs({"L", "R"}) do
            holo["axle" .. side] = piece(base, modelPoint(AXLE[side]), face)
            -- an unseen hub carries the wheel's lean, so the wheel itself only has to spin
            hubs[side] = piece(holo["axle" .. side], HUB[side] * Scale, Angle(0, 0, CAMBER[side]))
            holo["wheel" .. side] = piece(hubs[side], Vector(), Angle())
        end
    end

    local applied = {}
    local function applyMeshes()
        for name, h in pairs(holo) do
            local m = meshes[name]
            local mat = m and mats[m.mat]
            if m and mat and applied[h] ~= m then
                applied[h] = m
                if name == "hull" then print("Strife Cruiser: model showing.") end
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                h:setRenderBounds(Vector(-16, -8, -4) * Scale, Vector(16, 8, 14) * Scale)
                h:setNoDraw(false)
            end
        end
    end

    -- how far each wheel swings on its axle to sit on the ground under it
    local function suspend(side, dt)
        local out = side == "L" and 1 or -1
        local at = base:localToWorld(modelPoint(Vector(REAR_X, REAR_Y * out, REAR_Z)))
        local tr = trace.line(at + Vector(0, 0, 2.5 * Scale), at - Vector(0, 0, 3 * Scale), function(e) return e ~= base and not e:isPlayer() end, MASK.SOLID)
        local off = -WheelDroop
        if tr.Hit then off = math.clamp((tr.HitPos.z - at.z) / Scale, -WheelDroop, WheelTravel) end
        local want = math.deg(math.asin(math.clamp(off / HUB_OUT, -0.9, 0.9))) * out
        swing[side] = swing[side] + (want - swing[side]) * math.min(1, dt * 12)
        holo["axle" .. side]:setLocalAngles(Angle(0, FrontYaw, swing[side]))
    end

    loadMaterials()

    hook.add("think", "sc_client", function()
        if builder then
            if cpuAverage() < cpuMax() * 0.3 then
                local ok, done = pcall(builder)
                if not ok then print("Strife Cruiser: model error " .. tostring(done)); builder = nil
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
        yaw = yaw + ((S.yaw - yaw + 180) % 360 - 180) * k
        pitch = pitch + (S.pitch - pitch) * k
        holo.turret:setLocalAngles(Angle(0, FrontYaw + yaw, 0))
        holo.gunbase:setLocalPos(modelPoint(TURRET + yawRot(GUN, yaw)))
        holo.gunbase:setLocalAngles(Angle(pitch, FrontYaw + yaw, 0))
        -- the barrel kicks back and slides home again
        local since = timer.curtime() - (SCShot or -100)
        local kick = since < 0.08 and since / 0.08 or math.max(0, 1 - (since - 0.08) / 0.7)
        holo.barrel:setLocalPos(Vector(-kick * BarrelKick * Scale, 0, 0))

        for _, side in ipairs({"L", "R"}) do
            local ground = S.speed - math.rad(S.turn) * HALF_TRACK * (side == "L" and 1 or -1)
            roll[side] = (roll[side] + math.deg(ground / WHEEL_RADIUS) * dt) % 360
            holo["wheel" .. side]:setLocalAngles(Angle(roll[side], 0, 0))
            suspend(side, dt)
        end

        engineSounds(base:getPos(), dt)
    end)

    hook.add("drawhud", "sc_hud", function()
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
        local kph = math.abs(S.speed) * 3.6
        render.drawSimpleText(cx, h - 110, "Strife Cruiser C.020", 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph", 1)
        render.drawSimpleText(cx, h - 58, S.ready and "READY" or ("LOADING " .. string.format("%.1f", S.reload or 0)), 1)
    end)
end
