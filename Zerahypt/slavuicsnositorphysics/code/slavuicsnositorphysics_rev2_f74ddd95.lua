-- Slavuic Snositor Physics (Slavoico SSImG-80 from Zerahypt), by Zeke. Run by ZerahyptLoader-SlavuicSnositorPhysics, the settings live in the loader.
-- links to the model, textures and sounds
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/mesh_62c99e55.txt"
TexURL = {
    hull = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/hull_3fd766b1.png",
    misc = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/misc_a9308ba8.png",
}
HornURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/horn_aae36db5.wav"
BumpURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/bump_7b7e76f2.wav"
EngineURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/engine_702d2e8e.wav"
WheelURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/wheel_271d8b0e.wav"
GroundURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/ground_c532aa49.wav"
InsideMusic1URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/inside1_cb6a3183.ogg"
InsideMusic2URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/inside2_c38ba093.ogg"
OutsideMusic1URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/outside1_241a0adb.ogg"
OutsideMusic2URL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/slavuicsnositorphysics/outside2_10ff6c3d.ogg"
StartURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/Zerahypt/strifecruiser/start_0edd2eae.wav"

-- places on the vehicle, in game meters: forward, left, up
-- x forward, y left of each wheel
local WHEELS = {FL = {2.5, 1}, FR = {2.5, -1}, RL = {-2.5, 1}, RR = {-2.5, -1}}
local ORDER = {"FL", "FR", "RL", "RR"}
local TRACK, AXLE_Y, AXLE_Z = 1.697, 0.32, -0.6
local ARM_Y, ARM_Z = 1.377, -0.264        -- wheel middle from its axle hinge
local WHEEL_RADIUS, BOTTOM = 0.88, -1.744
local WHEELBASE = 5
local STEER_AT = Vector(0.72, 0.65, 1.02)
local MUSIC_LENGTH = 171.598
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

-- camera, keys and the key list
if CLIENT then
    local camBase, camDist, camWant = 0, CamDist, CamDist
    local view = "chase"

    hook.add("inputpressed", "sn_keys", function(button)
        if camBase == 0 then return end
        local code = (button == HornKey and 1) or (button == MusicKey and 2) or (button == RadioKey and 6)
        if not code then return end
        net.start("sn_key")
        net.writeUInt(code, 3)
        net.send()
    end)

    local DRIVE_HELP = {
        {"W / S", "drive"}, {"A / D", "steer"}, {"Space", "brake"}, {"Scroll", "cabin / outside"},
        {"2", "radio"}, {"3", "remaster"}, {"1", "horn"}, {"E", "get out"},
    }

    hook.add("drawhud", "sn_help", function()
        if not ShowKeys or camBase == 0 then return end
        local list = DRIVE_HELP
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

    net.receive("sn_cam", function()
        camBase = net.readUInt(16)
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

    hook.add("calcview", "sn_cam", function(pos, ang)
        if camBase == 0 then return end
        local b = entity(camBase)
        if not isValid(b) then return end
        local fwd = ang:getForward()
        if view == "cab" then
            local eye = b:localToWorld(modelPoint(SNGunner and Vector(CabEye.x, CabEye.y - SeatPos.y + GunnerPos.y, CabEye.z) or CabEye))
            return {origin = eye, angles = ang, drawviewer = false, znear = 1, fov = CabFov}
        end
        camDist = camDist + (camWant - camDist) * math.min(1, timer.frametime() * 10)
        local pivot = b:getPos() + Vector(0, 0, CamHeight)
        local eye = pivot - fwd * camDist
        local tr = trace.line(pivot, eye, seen)
        if tr.Hit then eye = tr.HitPos + fwd * 10 end
        return {origin = eye, angles = ang, drawviewer = true}
    end)
end

-- driving and suspension
if SERVER then
    local base, seat, driver, mate, gunner     -- mate is the seat beside the driver
    local engaged = false
    local music, musicStart, steerNow = 2, 0, 0
    local said = {}
    local keyAt, bumpAt = 0, 0
    local drive = {speed = 0, turn = 0, power = false, ground = false}

    local function say(key, msg)
        if said[key] then return end
        said[key] = true
        print("Snositor: " .. msg)
    end

    local function sound(msg)
        net.start(msg)
        net.writeVector(base:getPos())
        net.send()
    end

    net.receive("sn_key", function(_, ply)
        local code = net.readUInt(3)
        local t = timer.curtime()
        if not isValid(base) then return end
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
                local _, edge = under(w[1] + (w[1] > 0 and 0.53 or -0.53), w[2] * TRACK, BOTTOM + 0.18)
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
            local x = 4.2 + speed * LookAhead
            local gz = under(x, 0)
            if gz then pitch = math.max(pitch, (gz - rear) / ((x + 2.5) * Scale)) end
        end
        for _, x in ipairs({-1.25, 0, 1.25}) do
            local _, high = under(x, 0, -1.1)
            if high then height = math.max(height, high) end
        end
        local lim = math.tan(math.rad(MaxTilt))
        return height, math.clamp(pitch, -lim, lim), math.clamp(roll, -lim, lim), n >= 2, math.clamp(slope, -lim, lim)
    end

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
        base:setMass(1000)
        -- hidden with an invisible material. Zero alpha on the plate can hide the body parented to it
        base:setMaterial("models/effects/vol_light001")
        pcall(function() base:enableDrag(false) end)
        pcall(function() base:setBuoyancyRatio(0) end)
    end

    local function makeSeats()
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
        if not SNCap then
            local ok, ps = pcall(physenv.getPerformanceSettings)
            SNCap = ok and type(ps) == "table" and tonumber(ps.MaxVelocity) or 4000
        end
        local top = math.min(MaxSpeedKph / 3.6 / 0.01905, SNCap * 0.97) / math.sqrt(1 + (slope or 0) ^ 2)
        local af
        if brake or not driver then
            af = math.clamp(-vf / dt, -Brake / 0.01905, Brake / 0.01905)
        elseif thr ~= 0 then
            local want = thr > 0 and top or -top * ReverseFrac
            local rate = Accel
            if want * vf < 0 or math.abs(vf) > math.abs(want) then rate = Brake end
            rate = rate / 0.01905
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

    local nextSend = 0
    hook.add("tick", "sn_server", function()
        if not isValid(base) or (seat and (not isValid(seat) or not isValid(mate))) then
            if base or seat then
                say("gone", "the base was removed, respawn the chip to rebuild it.")
                return
            end
            build()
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
            local oldDriver, oldGunner = driver, gunner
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
                if base:isFrozen() then base:enableMotion(true) end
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
                if d then sound("sn_start") end
            end
        end
        if engaged and not base:isFrozen() then physics(dt) end
        do -- seat readout, printed to the chip owner whenever it changes
            local function read(p)
                if not p then return "empty" end
                local keys = ""
                if p:keyDown(IN_KEY.FORWARD) then keys = keys .. "W" end
                if p:keyDown(IN_KEY.MOVELEFT) then keys = keys .. "A" end
                if p:keyDown(IN_KEY.BACK) then keys = keys .. "S" end
                if p:keyDown(IN_KEY.MOVERIGHT) then keys = keys .. "D" end
                return p:getName() .. " [" .. keys .. "]"
            end
            local line = "driver seat: " .. read(driver) .. " | passenger seat: " .. read(gunner) .. (base:isFrozen() and " | FROZEN" or "")
            if line ~= SeatLine then
                SeatLine = line
                print(line)
            end
        end

        if t >= nextSend then
            nextSend = math.max(nextSend + 1 / SendRate, t)
            net.start("sn_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(engaged)
            net.writeFloat(drive.speed)
            net.writeFloat(drive.turn)
            net.writeBool(drive.power)
            net.writeBool(drive.ground)
            net.writeFloat(steerNow)
            net.writeUInt(music, 2)
            net.writeFloat(musicStart)
            net.writeUInt(driver and driver:entIndex() or 0, 16)
            net.writeUInt(gunner and gunner:entIndex() or 0, 16)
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
    local roll, swing, lift = {}, {}, {}
    local steerShown = 0
    for _, k in ipairs(ORDER) do roll[k], swing[k], lift[k] = 0, 0, 0 end

    net.receive("sn_state", function()
        S.base = net.readUInt(16)
        S.powered = net.readBool()
        S.speed = net.readFloat()
        S.turn = net.readFloat()
        S.power = net.readBool()
        S.ground = net.readBool()
        S.steer = net.readFloat()
        S.music = net.readUInt(2)
        S.musicStart = net.readFloat()
        local d, g = net.readUInt(16), net.readUInt(16)
        S.driver, S.gunner = d ~= 0 and d or nil, g ~= 0 and g or nil
        local me = player():entIndex()
        SNGunner = S.gunner == me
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
                local verts, nv = {}, 0
                local P = "([^,]+),([^,]+),([^,]+),([^,]+),([^,]+),([^,]+),([^,]+),([^,]+),?"
                for x, y, z, nx, ny, nz, u, v in string.gmatch(string.sub(line, b + 1), P) do
                    nv = nv + 1
                    verts[nv] = {pos = Vector(x * Scale, y * Scale, z * Scale), normal = Vector(nx, ny, nz), u = tonumber(u), v = tonumber(v)}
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
        local off = -WheelDroop
        local upright = math.max(0.5, base:getUp().z)
        for _, d in ipairs({0, 0.53, -0.53}) do
            local at = base:localToWorld(modelPoint(Vector(w[1] + d, w[2] * TRACK, BOTTOM + (d ~= 0 and 0.18 or 0))))
            local tr = trace.line(at + Vector(0, 0, 1.5 * Scale), at - Vector(0, 0, 3 * Scale), function(e) return e ~= base and not e:isPlayer() end, MASK.SOLID)
            if tr.Hit then off = math.max(off, math.min(WheelTravel, (tr.HitPos.z - at.z) / Scale / upright)) end
        end
        lift[k] = lift[k] + (off - lift[k]) * math.min(1, dt * (off > lift[k] and 30 or 12))
        -- the arm swings and carries the wheel up or down and slightly in
        local th = math.asin(math.clamp((lift[k] + ARM_Z) / math.sqrt(ARM_Y ^ 2 + ARM_Z ^ 2), -0.9, 0.9)) - math.atan2(ARM_Z, ARM_Y)
        local c, sn = math.cos(th), math.sin(th)
        local y, z = ARM_Y * c - ARM_Z * sn, ARM_Y * sn + ARM_Z * c
        holo["axle" .. k]:setLocalAngles(Angle(0, FrontYaw, math.deg(th) * w[2]))
        hubs[k]:setLocalPos(modelPoint(Vector(w[1], w[2] * (AXLE_Y + y), AXLE_Z + z)))
        hubs[k]:setLocalAngles(Angle(0, FrontYaw + (w[1] > 0 and steerShown or 0), -8 * w[2]))
    end

    loadMaterials()

    hook.add("think", "sn_client", function()
        if builder then
            if cpuAverage() < cpuMax() * math.min(LoadSpeed, 0.85) then
                SNSlice = timer.systime() + math.min(LoadSlice / 1000, cpuMax() * 0.5)
                local ok, done = pcall(builder)
                if not ok then print("Snositor: model error " .. tostring(done)); builder = nil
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
        steerShown = steerShown + (S.steer - steerShown) * k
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
        local me = player():entIndex()
        if not ShowHud or (S.driver ~= me and S.gunner ~= me) or not isValid(base) then return end
        local w, h = render.getGameResolution()
        local cx, cy = w / 2, h / 2
        render.setColor(Color(255, 150, 40, 230))
        render.setFont("Trebuchet24")
        local kph = math.abs(S.speed) * Scale * 0.01905 * 3.6
        render.drawSimpleText(cx, h - 110, "Slavuic Snositor", 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph", 1)
    end)
end
