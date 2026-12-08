-- Slavuic Snositor (Slavoico SSImG-80) from Zerahypt, by Zeke. Run by ZerahyptLoader-SlavuicSnositor, the settings live in the loader.
-- links to the model, textures and sounds
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/mesh_df71c4aa.txt"
TexURL = {
    hull = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/hull_3fd766b1.png",
    launcher = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/launcher_9ee62de2.png",
    misc = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/misc_a9308ba8.png",
}
ShotURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/shot_b7bcb8a6.wav"
HitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/hit_b327a5ac.wav"
HornURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/horn_aae36db5.wav"
BumpURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/bump_7b7e76f2.wav"
EngineURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/engine_702d2e8e.wav"
WheelURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/wheel_271d8b0e.wav"
GroundURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/ground_c532aa49.wav"
CabinMusicURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/cabin_20b13a69.ogg"
OutsideMusicURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/snositor/outside_f47919e6.ogg"
StartURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/start_0edd2eae.wav"

-- places on the vehicle, in game meters: forward, left, up
local TURRET = Vector(-3.5, 0, 0.48)      -- launcher turntable
local GUN = Vector(0, 0, 0.7)             -- launcher hinge, measured from the turntable and turning with it
local TUBE_END = 1.15                     -- hinge to the front of the tubes
local TUBES = {}
for i = 0, 11 do TUBES[i + 1] = Vector(0, -1 + math.floor(i / 2) * 0.4, i % 2 == 0 and 0.919 or 0.519) end
-- x forward, y left of each wheel
local WHEELS = {FL = {2.5, 1}, FR = {2.5, -1}, RL = {-2.5, 1}, RR = {-2.5, -1}}
local ORDER = {"FL", "FR", "RL", "RR"}
local TRACK, AXLE_Y, AXLE_Z = 1.697, 0.32, -0.6
local ARM_Y, ARM_Z = 1.377, -0.264        -- wheel middle from its axle hinge
local WHEEL_RADIUS, BOTTOM = 0.88, -1.744
local WHEELBASE = 5
local STEER_AT = Vector(0.72, 0.65, 1.02)
local MUSIC_LENGTH = 108.8
-- outline used to stop it driving through walls: point on the edge (forward, left) and where along the middle to look from
local PROBES = {
    {4.2, 0, 2}, {4, 2, 2}, {4, -2, 2}, {1, 2.1, 1}, {1, -2.1, 1},
    {-2.5, 2.1, -2.5}, {-2.5, -2.1, -2.5}, {-6, 2, -4}, {-6, -2, -4}, {-6.1, 0, -4},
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
    local view, overHigh, overAt, overYaw, aimNow = "chase", OverHeight, nil, 0, nil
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
    timer.create("sn_sounds", 1, 0, function()
        if not hasPermission("bass.loadURL", ShotURL) then return end
        timer.remove("sn_sounds")
        loadVoices("shot", ShotURL, 2, function() loadVoices("hit", HitURL, 2) end)
    end)

    local tgt, tgtShown

    hook.add("inputpressed", "sn_keys", function(button)
        if camBase == 0 then return end
        local code = (button == HornKey and 1) or (button == SelectKey and 3)
            or (button == CycleKey and 4) or (button == LockKey and 5) or (button == MusicKey and 2)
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
        if not net.readBool() then tgt, tgtShown = nil, nil return end
        tgt = {pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn on the screen, so it shows through walls
    hook.add("drawhud", "sn_target", function()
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
        {"W / S", "drive"}, {"A / D", "steer"}, {"Space", "brake"}, {"Mouse", "aim"}, {"Left click", "fire rockets"},
        {"Scroll", "cabin / outside / overhead"}, {"2", "music on / off"}, {"Middle click", "pick target"}, {"C", "next player"},
        {"V", "lock gun on target"}, {"1", "horn"}, {"E", "get out"},
    }

    hook.add("drawhud", "sn_help", function()
        if not ShowKeys or camBase == 0 then return end
        render.setColor(Color(0, 0, 0, 150))
        render.drawRect(20, 20, 330, 18 + #KEYS_HELP * 22)
        render.setFont("Trebuchet18")
        for i, k in ipairs(KEYS_HELP) do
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
        fx[#fx + 1] = {kind = "flash", pos = pos, dir = vel:getNormalized(), t0 = t, dur = 0.18}
        fx[#fx + 1] = {kind = "smoke", pos = pos, t0 = t, dur = SmokeTime, seed = id + 7, size = 0.5}
        SNShot = t
        play("shot", pos, ShotVolume)
    end)

    net.receive("sn_hit", function()
        local id, pos, normal = net.readUInt(16), net.readVector(), net.readVector()
        local t = timer.curtime()
        shells[id] = nil
        fx[#fx + 1] = {kind = "boom", pos = pos + normal * 20, normal = normal, t0 = t, dur = 0.7, seed = id}
        fx[#fx + 1] = {kind = "smoke", pos = pos + normal * 40, t0 = t, dur = SmokeTime, seed = id, size = 1}
        play("hit", pos, HitVolume)
    end)

    local aimSent = 0

    net.receive("sn_cam", function()
        camBase = net.readUInt(16)
        SNDriving = camBase ~= 0
        view, camWant, camDist, overHigh, SNView = "chase", CamDist, CamDist, OverHeight, "chase"
    end)

    local function seen(e) return not (isValid(e) and (e:entIndex() == camBase or e:isPlayer() or e:getClass() == "prop_vehicle_prisoner_pod")) end

    -- wheel all the way in puts you in the cabin, all the way out looks straight down
    hook.add("mousewheeled", "sn_zoom", function(delta)
        if camBase == 0 then return end
        if view == "cab" then
            if delta < 0 then view, camWant, camDist = "chase", CamMin, CamMin end
        elseif view == "chase" then
            if delta > 0 and camWant <= CamMin then view = "cab"
            elseif delta < 0 and camWant >= CamMax then
                view, overHigh = "over", OverHeight
                overAt = aimNow or entity(camBase):getPos()
                overYaw = render.getAngles().y
            else
                camWant = math.clamp(camWant - delta * CamStep, CamMin, CamMax)
            end
        else
            if delta > 0 and overHigh <= OverMin then view, camWant, camDist = "chase", CamMax, CamMax
            else overHigh = math.clamp(overHigh - delta * OverStep, OverMin, OverMax) end
        end
        SNView = view
    end)

    -- in the overhead view the mouse slides the aim point over the ground
    hook.add("mousemoved", "sn_over", function(x, y)
        if camBase == 0 or view ~= "over" or not overAt then return end
        local b = entity(camBase)
        if not isValid(b) then return end
        local a = Angle(0, overYaw, 0)
        local k = overHigh * OverSensitivity * 0.001
        local to = overAt + a:getRight() * (x * k) - a:getForward() * (y * k)
        local off = Vector(to.x - b:getPos().x, to.y - b:getPos().y, 0)
        local far = OverRange * Scale
        if off:getLength() > far then off = off:getNormalized() * far end
        overAt = Vector(b:getPos().x + off.x, b:getPos().y + off.y, overAt.z)
    end)

    local function sendAim(eye, point)
        aimNow = point
        local t = timer.curtime()
        if t - aimSent < 0.05 then return end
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
        if view == "over" and overAt then
            local base = b:getPos()
            local up = trace.line(Vector(overAt.x, overAt.y, base.z + 200), Vector(overAt.x, overAt.y, base.z + overHigh), seen, MASK.SOLID_BRUSHONLY)
            local top = up.Hit and not up.StartSolid and up.HitPos.z - 40 or base.z + overHigh
            local eye = Vector(overAt.x, overAt.y, top)
            local down = trace.line(eye, eye - Vector(0, 0, 100000), seen)
            if down.Hit then overAt = down.HitPos end
            sendAim(eye, overAt)
            return {origin = eye, angles = Angle(90, overYaw, 0), drawviewer = true, zfar = 200000}
        end
        local fwd = ang:getForward()
        if view == "cab" then
            local eye = b:localToWorld(modelPoint(CabEye))
            sendAim(eye, trace.line(eye + fwd * (8 * Scale), eye + fwd * AimDistance, seen).HitPos)
            return {origin = eye, angles = ang, drawviewer = false, znear = 1, fov = CabFov}
        end
        camDist = camDist + (camWant - camDist) * math.min(1, timer.frametime() * 10)
        local pivot = b:getPos() + Vector(0, 0, CamHeight)
        local eye = pivot - fwd * camDist
        local tr = trace.line(pivot, eye, seen)
        if tr.Hit then eye = tr.HitPos + fwd * 10 end
        sendAim(pivot, trace.line(pivot, pivot + fwd * AimDistance, seen).HitPos)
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
                if t >= (sh.puff or 0) and #fx < 220 then
                    sh.puff = t + 0.04
                    fx[#fx + 1] = {kind = "smoke", pos = head - dir * 60, t0 = t, dur = TrailTime, seed = id * 31 + #fx, size = 0.22}
                end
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
    local tube, music, musicStart, steerNow = 0, true, 0, 0
    local nextShot = 0
    local shells, shellId = {}, 0
    local said = {}
    local aimAt, aimEye
    local keyAt, bumpAt = 0, 0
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

    local function sendTarget(unreliable)
        if not driver then return end
        local at = pickPoint()
        net.start("sn_target")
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

    net.receive("sn_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if ply ~= driver or not isValid(base) then return end
        if code == 1 then
            if t - keyAt < 0.15 then return end
            keyAt = t
            sound("sn_horn")
            return
        end
        if code == 2 then
            music = not music
            if music then musicStart = t end
            return
        end
        if code == 3 then selectAim()
        elseif code == 4 then cyclePlayers()
        elseif code == 5 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

    net.receive("sn_aim", function(_, ply)
        if ply ~= driver then return end
        aimEye, aimAt = net.readVector(), net.readVector()
    end)

    local function solid(e)
        return e ~= base and e ~= seat and not e:isPlayer()
    end

    local function ground(from, down, above)
        local mask = MASK.SOLID
        local tr = trace.line(from + Vector(0, 0, above or (StepHeight + 0.5) * Scale), from - Vector(0, 0, down), solid, mask)
        if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
    end

    -- how high the middle of the truck sits and which way it leans, from the four wheels
    local function footing(pos, fwd)
        local function under(x, y)
            local from = base:localToWorld(modelPoint(Vector(x, y, 0)))
            -- look from just above the tallest step, so bridges and roofs overhead are never seen as ground
            local low = math.max(0.1, StepHeight - 1.5) * Scale
            local gz = ground(from, SuspensionReach * Scale, low)
            if gz then return gz end
            -- only look higher when a hillside is in the way
            local face = trace.line(Vector(pos.x, pos.y, from.z + low), from + Vector(0, 0, low), solid, MASK.SOLID)
            if face.Hit and not face.StartSolid and face.HitNormal.z >= math.cos(math.rad(MaxClimb)) then
                return ground(from, SuspensionReach * Scale, (StepHeight + 0.5 + math.max(0, x) * 0.6) * Scale)
            end
        end
        local hit, sum, n = {}, 0, 0
        for _, k in ipairs(ORDER) do
            local w = WHEELS[k]
            hit[k] = under(w[1], w[2] * TRACK)
            if hit[k] then sum, n = sum + hit[k], n + 1 end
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
        local height = (front + rear) / 2 - BOTTOM * Scale
        -- the bumper feels ahead of itself and lifts before the wheels reach a step
        local speed = base:getVelocity():dot(fwd) / Scale
        if speed > 0.5 then
            local x = 4.2 + speed * LookAhead
            local gz = under(x, 0)
            if gz then pitch = math.max(pitch, (gz - rear) / ((x + 2.5) * Scale)) end
        end
        local belly = under(0, 0)
        if belly then height = math.max(height, belly + 1.1 * Scale) end
        local lim = math.tan(math.rad(MaxTilt))
        return height, math.clamp(pitch, -lim, lim), math.clamp(roll, -lim, lim), n >= 2, math.clamp(slope, -lim, lim)
    end

    local function seatPlace(inside, was)
        pcall(function()
            seat:setParent(nil)
            seat:enableMotion(false)
            seat:setPos(base:localToWorld(modelPoint(inside and CockpitPos or SeatPos)))
            seat:setAngles(base:localToWorldAngles(Angle(0, FrontYaw - 90, 0)))
            seat:setParent(base)
            seat:setMaterial(inside and "models/effects/vol_light001" or "")
        end)
        -- whoever got out is set down beside the rail, not inside the hull
        if not inside and isValid(was) then
            pcall(function() was:setPos(base:localToWorld(modelPoint(SeatPos + Vector(0, 1.2, 0)))) end)
        end
    end

    local function build()
        local yaw = owner():getEyeAngles().y
        local at = chip():getPos() + Vector(math.cos(math.rad(yaw)), math.sin(math.rad(yaw)), 0) * SpawnDistance
        local gz = ground(at + Vector(0, 0, 60), 3000)
        if gz then at = Vector(at.x, at.y, gz + (RideHeight - BOTTOM - ModelOffset.z) * Scale) end
        local ang = Angle(0, yaw + 90 - FrontYaw, 0)
        base = prop.create(at, ang, "models/hunter/plates/plate2x2.mdl", true)
        seat = prop.createSeat(base:localToWorld(modelPoint(SeatPos)), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        base:setMass(1000)
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        pcall(function() base:enableDrag(false) end)
        pcall(function() base:setBuoyancyRatio(0) end)
        say("built", "built. Press E on the seat by the driver's door.")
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

        -- it steers like a truck: the front wheels turn and it only comes round while rolling
        steerNow = steerNow + math.clamp(turn * MaxSteer - steerNow, -SteerSpeed * dt, SteerSpeed * dt)
        local turnRate = math.clamp(math.deg(vf / Scale * math.tan(math.rad(steerNow)) / WHEELBASE), -TurnRate, TurnRate)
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
            sound("sn_bump")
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
        if driver and at then
            local dir = arc(pivot, at)
            local l = yawRot(base:worldToLocal(base:getPos() + dir), -FrontYaw)
            wantYaw = math.deg(math.atan2(l.y, l.x))
            wantPitch = math.clamp(-math.deg(math.asin(math.clamp(l.z, -1, 1))), -GunUp, GunDown)
        end
        local step = TurretSpeed * dt
        aimYaw = (aimYaw + math.clamp((wantYaw - aimYaw + 180) % 360 - 180, -step, step) + 180) % 360 - 180
        aimPitch = aimPitch + math.clamp(wantPitch - aimPitch, -step, step)
        if not driver then return end

        local t = timer.curtime()
        if tube >= 12 and t >= nextShot then tube = 0 end
        if not driver:keyDown(FireKey) or t < nextShot or tube >= 12 then return end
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
        shells[shellId] = {pos = muzzle, vel = vel, born = t, by = driver}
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
                local tr = trace.line(sh.pos, to, function(e) return e ~= base and e ~= seat and e ~= sh.by end, MASK.SHOT)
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
                net.start("sn_cam")
                net.writeUInt(0, 16)
                net.send(driver)
                pcall(enableHud, driver, false)
            end
            local was = driver
            driver = d
            seatPlace(d ~= nil, was)
            aimAt, aimEye = nil, nil
            steerNow = 0
            pick, locked = nil, false
            if d then
                engaged = true
                musicStart = t
                if base:isFrozen() then base:enableMotion(true) end
                pcall(enableHud, d, true)
                net.start("sn_cam")
                net.writeUInt(base:entIndex(), 16)
                net.send(d)
                sound("sn_start")
            end
        end
        if engaged and not base:isFrozen() then physics(dt) end
        if driver and t >= nextLand then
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
            else
                sendTarget(true)
            end
        end

        if t >= nextSend then
            nextSend = t + 0.066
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
            net.writeBool(music)
            net.writeFloat(musicStart)
            net.writeBool(driver ~= nil)
            if driver then
                net.writeUInt(driver:entIndex(), 16)
                net.writeVector(barrelHit)
                net.writeUInt(tube >= 12 and 0 or 12 - tube, 4)
                net.writeFloat(math.max(0, nextShot - t))
            end
            net.send(nil, true)
        end
    end)
end

-- the body, wheels and engine sounds
if CLIENT then
    local S = {base = 0, yaw = 0, pitch = 0, speed = 0, turn = 0, steer = 0, musicStart = 0}
    local base
    local holo, hubs, meshes = {}, {}, {}
    local mats = {}
    local snd = {}
    local yaw, pitch = 0, 0
    local roll, swing, lift = {}, {}, {}
    local steerShown = 0
    for _, k in ipairs(ORDER) do roll[k], swing[k], lift[k] = 0, 0, 0 end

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
        S.music = net.readBool()
        S.musicStart = net.readFloat()
        if net.readBool() then
            S.driver = net.readUInt(16)
            S.aim = net.readVector()
            S.rockets = net.readUInt(4)
            S.reload = net.readFloat()
        else
            S.driver = nil
        end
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
                pcall(setupPermissionRequest, {"http.get"}, "Snositor downloads its model from GitHub.", true)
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
        {"engine", EngineURL, "3d", true}, {"wheel", WheelURL, "3d", true}, {"ground", GroundURL, "3d", true},
        {"outside", OutsideMusicURL, "3d", true}, {"cabin", CabinMusicURL, "", true},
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
            if w[3] == "3d" then pcall(s.setFade, s, 500, w[1] == "outside" and MusicRange or SoundRange) end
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
    local playing, joined, checked = false, false, 0
    local function music()
        local a, b = snd.cabin, snd.outside
        if not b then return end
        local want = S.driver ~= nil and S.music
        if not want then
            if playing then
                playing, joined = false, false
                pcall(b.s.pause, b.s)
                if a then pcall(a.s.pause, a.s) end
            end
            return
        end
        local inside = a ~= nil and SNView == "cab" and S.driver == player():entIndex()
        local t = timer.curtime()
        if not playing or playing ~= S.musicStart then
            playing = S.musicStart
            local at = (t - S.musicStart) % MUSIC_LENGTH
            joined = false
            pcall(function() b.s:setTime(at); b.s:play() end)
        end
        if a and not joined then
            joined = true
            pcall(function() a.s:setTime(b.s:getTime()); a.s:play() end)
        end
        pcall(function()
            if a then a.s:setVolume(inside and MusicVolume or 0) end
            b.s:setPos(base:localToWorld(modelPoint(CabEye)))
            b.s:setVolume(inside and 0 or MusicOutsideVolume)
        end)
        -- keep the silent one lined up with the one being heard
        if a and t - checked > 0.5 then
            checked = t
            pcall(function()
                local lead, follow = inside and a.s or b.s, inside and b.s or a.s
                local at = lead:getTime()
                if math.abs(follow:getTime() - at) > 0.04 then follow:setTime(at) end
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
            hubs[k] = piece(base, modelPoint(Vector(w[1], w[2] * TRACK, AXLE_Z + ARM_Z)), face)
            holo["wheel" .. k] = piece(hubs[k], Vector(), Angle())
        end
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

    -- how far each wheel swings on its arm to sit on the ground under it
    local function suspend(k, dt)
        local w = WHEELS[k]
        local at = base:localToWorld(modelPoint(Vector(w[1], w[2] * TRACK, BOTTOM)))
        local tr = trace.line(at + Vector(0, 0, 1.5 * Scale), at - Vector(0, 0, 3 * Scale), function(e) return e ~= base and not e:isPlayer() end, MASK.SOLID)
        local off = -WheelDroop
        if tr.Hit then off = math.clamp((tr.HitPos.z - at.z) / Scale, -WheelDroop, WheelTravel) end
        lift[k] = lift[k] + (off - lift[k]) * math.min(1, dt * 12)
        -- the arm swings and carries the wheel up or down and slightly in
        local th = math.asin(math.clamp((lift[k] + ARM_Z) / math.sqrt(ARM_Y ^ 2 + ARM_Z ^ 2), -0.9, 0.9)) - math.atan2(ARM_Z, ARM_Y)
        local c, sn = math.cos(th), math.sin(th)
        local y, z = ARM_Y * c - ARM_Z * sn, ARM_Y * sn + ARM_Z * c
        holo["axle" .. k]:setLocalAngles(Angle(0, FrontYaw, math.deg(th) * w[2]))
        hubs[k]:setLocalPos(modelPoint(Vector(w[1], w[2] * (AXLE_Y + y), AXLE_Z + z)))
        hubs[k]:setLocalAngles(Angle(0, FrontYaw + (w[1] > 0 and steerShown or 0), 0))
    end

    loadMaterials()

    hook.add("think", "sn_client", function()
        if builder then
            if cpuAverage() < cpuMax() * 0.3 then
                local ok, done = pcall(builder)
                if not ok then print("Snositor: model error " .. tostring(done)); builder = nil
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
        steerShown = steerShown + (S.steer - steerShown) * k
        holo.turret:setLocalAngles(Angle(0, FrontYaw + yaw, 0))
        holo.gunbase:setLocalPos(modelPoint(TURRET + yawRot(GUN, yaw)))
        holo.gunbase:setLocalAngles(Angle(pitch, FrontYaw + yaw, 0))
        holo.steer:setLocalAngles(Angle(0, 0, steerShown * SteerWheelTurns))

        for _, id in ipairs(ORDER) do
            roll[id] = (roll[id] + math.deg(S.speed / WHEEL_RADIUS) * dt) % 360
            holo["wheel" .. id]:setLocalAngles(Angle(roll[id], 0, 0))
            suspend(id, dt)
        end

        engineSounds(base:getPos(), dt)
        music()
    end)

    hook.add("drawhud", "sn_hud", function()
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
                render.setColor((S.rockets or 0) > 0 and Color(90, 255, 110, 230) or Color(255, 80, 60, 230))
                render.drawCircle(p.x, p.y, 10)
            end
        end
        render.setColor(Color(255, 150, 40, 230))
        render.setFont("Trebuchet24")
        local kph = math.abs(S.speed) * 3.6
        render.drawSimpleText(cx, h - 110, "Slavuic Snositor", 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph", 1)
        render.drawSimpleText(cx, h - 58, (S.rockets or 0) > 0 and (S.rockets .. " / 12 rockets") or ("RELOADING " .. string.format("%.1f", S.reload or 0)), 1)
        if SNView == "over" and S.aim then
            local b = base:getPos()
            render.drawSimpleText(cx, cy + 28, math.floor(b:getDistance(S.aim) / Scale + 0.5) .. " m", 1)
        end
    end)
end
