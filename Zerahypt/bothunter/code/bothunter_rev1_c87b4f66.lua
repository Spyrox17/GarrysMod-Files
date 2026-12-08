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

if SERVER then
    local base, seat, driver
    local parts = {ring = nil, vert = nil, guns = {}}
    local own = {}
    local mass = 1000
    local engaged, powered = false, false
    local aimYaw, aimPitch, barrelHit, gunReady = 0, 0, V0, false
    local speedFrac = 0
    local lastShot = -100
    local firing = false
    local reloadWas = false
    local hidden = {}
    local said = {}

    local function say(key, msg, every)
        local t = timer.curtime()
        if said[key] and (not every or t - said[key] < every) then return end
        said[key] = t
        print("Bothunter: " .. msg)
    end

    local function mine(e)
        local o = e:getOwner()
        return not o or o == owner()
    end

    local function findBase()
        local e = chip()
        for _ = 1, 4 do
            e = e:getParent() or e:isWeldedTo()
            if not isValid(e) then break end
            if e:getClass() == "acf_baseplate" then return e end
        end
        local best, bd = nil, BaseSearch
        for _, b in ipairs(find.byClass("acf_baseplate")) do
            local d = b:getPos():getDistance(chip():getPos())
            if d < bd and mine(b) then best, bd = b, d end
        end
        return best
    end

    local function walk(e, underTurret, found, seen)
        if seen[e] then return end
        seen[e] = true
        found.all[#found.all + 1] = e
        local class = e:getClass()
        if class == "acf_turret" then
            if underTurret then found.vert = found.vert or e else found.ring = found.ring or e end
            underTurret = true
        elseif class == "acf_gun" or class == "acf_rack" then
            found.guns[#found.guns + 1] = e
        elseif class == "prop_vehicle_prisoner_pod" then
            found.seat = found.seat or e
        end
        for _, c in ipairs(e:getChildren()) do walk(c, underTurret, found, seen) end
    end

    local function scan()
        if not isValid(base) then
            base = findBase()
            if not base then say("nobase", "spawn an ACF baseplate (type Aircraft) and put this chip on it.") return end
            say("base" .. base:entIndex(), "using the baseplate.")
        end
        local found = {all = {}, guns = {}}
        local seen = {}
        walk(base, false, found, seen)
        local m = 0
        for _, e in ipairs(base:getAllConstrained()) do
            if isValid(e) then
                if not isValid(e:getParent()) and e:isValidPhys() then m = m + e:getMass() end
                walk(e, false, found, seen)
            end
        end
        mass = math.max(m, base:getMass())
        if not found.seat then
            for _, s in ipairs(find.byClass("prop_vehicle_prisoner_pod")) do
                if mine(s) and s:getPos():getDistance(base:getPos()) < 250 then found.seat = s break end
            end
        end
        parts, seat = found, found.seat
        own = seen
        if not seat then say("noseat", "no seat found on the baseplate.") end
    end

    local function setHidden(on)
        if on then
            for _, e in ipairs(parts.all or {}) do
                if isValid(e) and not hidden[e] and e ~= chip() then
                    local class = e:getClass()
                    if string.sub(class, 1, 4) == "acf_" or class == "prop_vehicle_prisoner_pod" then
                        local c = e:getColor()
                        hidden[e] = c
                        pcall(e.setColor, e, Color(c.r, c.g, c.b, 0))
                    end
                end
            end
        else
            for e, c in pairs(hidden) do
                if isValid(e) then pcall(e.setColor, e, c) end
            end
            hidden = {}
        end
    end

    local function guns(method, arg)
        for _, g in ipairs(parts.guns or {}) do
            if isValid(g) then pcall(g[method], g, arg) end
        end
    end

    local function enter(ply)
        driver, engaged = ply, true
        if base:isFrozen() then pcall(base.enableMotion, base, true) end
        pcall(enableHud, ply, true)
        for _, t in ipairs({parts.ring, parts.vert}) do
            if isValid(t) then pcall(t.acfSetActive, t, true) end
        end
    end

    local function leave()
        if isValid(driver) then pcall(enableHud, driver, false) end
        driver = nil
        if firing then firing = false; guns("acfFire", false) end
        setHidden(false)
    end

    local function noPlayersOrSelf(e)
        return not own[e] and not e:isPlayer()
    end

    local function ground(from)
        local mask = MASK.SOLID
        if HoverOverWater then mask = bit.bor(mask, MASK.WATER) end
        local top = from + Vector(0, 0, 20)
        local tr = trace.line(top, from - Vector(0, 0, HoverReach * Scale), noPlayersOrSelf, mask)
        if tr.Hit then return tr.HitPos.z end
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
        local gF, gA = ground(mid + fwd * (2 * Scale)), ground(mid - fwd * (2 * Scale))
        local gz = gF
        if gA and (not gz or gA > gz) then gz = gA end

        local lift = 0
        local maxFall = MaxFall * Scale
        if gz then
            local target = (HoverHeight + math.sin(t * 1.7) * HoverBob) * Scale
            lift = math.clamp(g + HoverStrength * (target - (mid.z - gz)) - HoverDamp * v.z, 0, g * (1 + HoverLift))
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
            af = -vf * CoastDrag
        end
        local as = -vs * SideGrip
        if not gz then af, as = af * 0.3, as * 0.3 end
        speedFrac = math.min(1, math.abs(vf) / top)

        base:applyForceCenter((fwd * af + left * as + up * lift) * (mass * dt))

        -- the wanted "up": the slope under the two hover points, plus a lean into turns
        local slope = 0
        if GroundTilt and gF and gA then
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

    local function aim()
        local gun = parts.guns and parts.guns[1]
        local src = isValid(gun) and gun or nil
        if not src then
            local drive = isValid(parts.vert) and parts.vert or (isValid(parts.ring) and parts.ring or nil)
            if drive then
                local ok, rot = pcall(drive.acfGetTurretRotator, drive)
                if ok and isValid(rot) then src = rot end
            end
        end
        if src then
            local d = src:getForward()
            local p = base:getPos()
            local l = yawRot(base:worldToLocal(p + d), -FrontYaw)
            aimYaw = math.deg(math.atan2(l.y, l.x))
            aimPitch = -math.deg(math.asin(math.clamp(l.z, -1, 1)))
        else
            aimYaw, aimPitch = 0, 0
        end

        if not driver then return end
        local eye = driver:getShootPos()
        local tr = trace.line(eye, eye + driver:getAimVector() * AimDistance, noPlayersOrSelf)
        for _, drive in ipairs({parts.ring, parts.vert}) do
            if isValid(drive) then pcall(drive.acfSetTurretTargetPosition, drive, tr.HitPos) end
        end

        if isValid(gun) then
            local from = gun:getPos()
            barrelHit = trace.line(from, from + gun:getForward() * AimDistance, noPlayersOrSelf).HitPos
            local ok, ready = pcall(gun.acfReady, gun)
            gunReady = ok and ready or false
        end

        local t = timer.curtime()
        local want = driver:keyDown(FireKey)
        if want and #(parts.guns or {}) > 0 then
            if WarningSound and t - lastShot > WarningQuiet then
                net.start("bh_warn"); net.send()
            end
            lastShot = t
        end
        if want ~= firing then
            firing = want
            guns("acfFire", want)
        end
        local rel = driver:keyDown(ReloadKey)
        if rel and not reloadWas then guns("acfReload") end
        reloadWas = rel
    end

    local nextScan, nextAim, nextSend = 0, 0, 0
    hook.add("tick", "bh_server", function()
        local t = timer.curtime()
        if t >= nextScan or (base and not isValid(base)) then
            nextScan = t + 1
            if base and not isValid(base) then
                leave()
                base, engaged = nil, false
            end
            scan()
            if driver and HideWhileDriven then setHidden(true) end
        end
        if not isValid(base) then return end

        local d = isValid(seat) and seat:getDriver() or nil
        if not isValid(d) then d = nil end
        if d ~= driver then
            if driver then leave() end
            if d then
                scan()
                enter(d)
                if HideWhileDriven then setHidden(true) end
                if #parts.guns == 0 then say("nogun", "no ACF gun found. Parent a vertical drive to the ring and a gun to the drive.", 20) end
                if not parts.ring then say("noring", "no ACF turret ring found on the baseplate.", 20) end
            end
        end

        local legal = not RequireAircraft or base:getCollisionGroup() == 20
        if engaged and not legal then say("legal", "set the baseplate type to Aircraft, then it will lift.", 15) end
        powered = legal and (driver ~= nil or (engaged and HoverWhenEmpty))
        if powered and not base:isFrozen() then
            physics(game.getTickInterval())
        end

        if t >= nextAim then
            nextAim = t + 0.03
            aim()
        end
        if t >= nextSend then
            nextSend = t + 0.066
            net.start("bh_state")
            net.writeUInt(base:entIndex(), 16)
            net.writeBool(powered)
            net.writeFloat(aimYaw)
            net.writeFloat(aimPitch)
            net.writeFloat(speedFrac)
            net.writeBool(t - lastShot < 5)
            net.writeBool(isValid(parts.ring))
            net.writeBool(isValid(parts.vert))
            net.writeBool(#(parts.guns or {}) > 0)
            net.writeBool(driver ~= nil)
            if driver then
                net.writeUInt(driver:entIndex(), 16)
                net.writeVector(barrelHit)
                net.writeBool(gunReady)
            end
            net.send(nil, true)
        end
    end)

    hook.add("Removed", "bh_restore", function() setHidden(false) end)
else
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
        S.powered = net.readBool()
        S.yaw = net.readFloat()
        S.pitch = net.readFloat()
        S.speed = net.readFloat()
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
            local h = hologram.create(base:getPos(), base:getAngles(), "models/holograms/cube.mdl", Vector(1, 1, 1))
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
                h:setMesh(m.mesh)
                h:setMeshMaterial(mat)
                h:setRenderBounds(Vector(-250, -250, -100) * (Scale / 39.37), Vector(250, 250, 300) * (Scale / 39.37))
                h:setNoDraw(false)
            end
        end
    end

    loadMaterials()
    loadSound("hum", HumURL, "3d mono noblock noplay", function(s) s:setLooping(true) end)
    loadSound("warn", WarnURL, "3d mono noplay")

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
                elseif done then builder = nil end
            end
        elseif not meshes.hull then
            fetchMesh()
        end

        local e = S.base > 0 and entity(S.base) or nil
        if not isValid(e) or e:getClass() ~= "acf_baseplate" then e = nil end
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
        render.drawSimpleText(cx, h - 110, "TLF ER-BHc1", 1)
        render.drawSimpleText(cx, h - 84, math.floor(kph + 0.5) .. " kph", 1)
        render.drawSimpleText(cx, h - 58, not S.gun and "NO GUN" or (S.ready and "READY" or "LOADING"), 1)
    end)
end
