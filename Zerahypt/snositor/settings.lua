--@name ZerahyptLoader-SlavuicSnositor
--@author Zeke
--@shared
-- Slavuic Snositor (Slavoico SSImG-80) from Zerahypt. Place the chip and it builds its own base and seat on top of itself.
-- Controls: press E on the driver's seat in the cab. W/S drive, A/D steer, Space brake, mouse aims, left click fires.
-- Scroll all the way in for the cabin, back out to follow the truck. The launcher holds fire if the cab is in the way.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. SUSPENSION
--  3. DRIVING
--  4. LAUNCHER AND ROCKETS
--  5. CAMERA
--  6. SOUND AND MUSIC
--  7. TARGETING AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 35                        -- units per game meter. Changes the size of the body and speeds together
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
SeatPos = Vector(-0.15, 0.65, 0.55) -- the driver's seat, meters: forward, left, up. Raise or lower it to fit your playermodel
GunnerPos = Vector(-0.15, -0.65, 0.55) -- the seat beside the driver. Whoever sits there takes over the weapons
SeatWait = 90                     -- seats appear once everyone has the model, or this many seconds after you do
LoadSpeed = 0.1                   -- share of the processing limit used to build the model, lower is slower and safer
PartPause = 0.5                   -- seconds of rest after each model part
GlassAlpha = 120                   -- how dark the windows are, 0 clear to 255 solid

-- ============================================================
-- 2. SUSPENSION
-- ============================================================
RideHeight = 0                    -- meters to lift (+) or sink (-) the whole truck
SpringStrength = 10               -- how hard it springs back to the ground
SpringDamp = 4                    -- how much it resists bouncing, bigger is stiffer
SpringLift = 3                    -- the most extra push it can give, in gravities
SuspensionReach = 4               -- meters below the middle where it still finds ground
WheelTravel = 0.6                 -- meters a wheel can swing up
WheelDroop = 0.6                  -- meters a wheel can hang down
MaxTilt = 55                      -- degrees it follows slopes by
TiltFactor = 1.15                 -- exaggerates the lean the ground gives it, 1 matches the slope
LeanTurn = 8                      -- degrees it rolls outward in a hard turn
LeanDrive = 8                     -- degrees per gravity the nose lifts on throttle and dips on braking
TiltLimit = 45                    -- the furthest it will ever lean, so it can't tip over
Uprighting = 3.5                  -- how quickly it swings to its lean
StepHeight = 1.5                  -- meters tall a step it drives over, taller than this is a wall
LookAhead = 0.3                   -- seconds ahead the bumper looks for something to rise over
MaxClimb = 55                     -- degrees, slopes steeper than this stop it like a wall
AirGravity = 1                    -- how heavy it is off the ground, lower floats longer
ClimbAssist = 5                   -- extra push when the ground is rising faster than it is
CrestHold = 1                     -- holds it down when it comes over a crest, 0 gives big jumps

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 115
ReverseFrac = 0.3                 -- top reverse speed as a share of top speed
Accel = 4                         -- meters per second squared
Brake = 8
CoastDrag = 0.15                  -- how fast it slows with no keys held
SideGrip = 5                      -- how strongly it resists sliding sideways
MaxSteer = 32                     -- degrees the front wheels turn
SteerSpeed = 70                   -- degrees per second the front wheels move
TurnRate = 45                     -- fastest it can swing round, degrees per second
SteerWheelTurns = 6               -- how many times further the steering wheel turns than the road wheels
WallPush = 20                     -- how hard it shoves itself off a wall to make room to turn
WallGive = 1                      -- meters into a wall a corner may get before turning that way stops
TurnResponse = 8                  -- how quickly turning and tilting react

-- ============================================================
-- 4. LAUNCHER AND ROCKETS
-- ============================================================
TurretSpeed = 45                  -- degrees per second
GunUp = 55                        -- highest the launcher points, degrees
GunDown = 8                       -- lowest the launcher points, degrees
AimDistance = 80000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK
FireInterval = 0.25               -- seconds between rockets while the button is held
ReloadTime = 10                   -- seconds to reload all 12 tubes
RocketSpeed = 120                 -- meters per second
RocketGravity = 9.81              -- meters per second squared the rocket drops by
RocketLife = 20                   -- seconds before a rocket that hit nothing disappears
RocketSpread = 0.8                -- degrees of scatter
DirectDamage = 100                -- to the thing the rocket hits, 100 is Starfall's default limit
BlastDamage = 100                 -- the explosion around the hit
BlastRadius = 7                   -- meters
Recoil = 4                        -- units per second the truck is pushed by each rocket, 0 for none

-- the launcher holds fire while it points over the cab
CabBlock = true                   -- false lets it fire through the cab
CabBlockSide = 35                 -- degrees either side of straight ahead that are blocked
CabBlockHeight = 22               -- degrees up the launcher has to tilt to fire over the cab

TracerColor = Color(255, 175, 90)
TracerLength = 4                  -- meters of flame behind a rocket
TracerWidth = 30                  -- units
TrailTime = 1.6                   -- seconds the smoke trail hangs
FlashSize = 200                   -- units
ImpactSize = 520                  -- units
SmokeTime = 2                   -- seconds the smoke hangs around
MaxEffects = 30                   -- most smoke and flashes at once, lower it if the chip runs out of processing

-- ============================================================
-- 5. CAMERA
-- ============================================================
CabEye = Vector(-0.15, 0.65, 1.75) -- where your eyes are in the cabin, meters: forward, left, up
CabFov = 90                       -- field of view in the cabin
CamHeight = 150                   -- units above the truck that the outside view looks past
CamDist = 550                     -- units behind that point when you sit down
CamMin = 300                      -- closest outside, one more notch goes into the cabin
CamMax = 500                     -- furthest outside, as far back as it goes
CamStep = 50                      -- units per wheel notch

-- ============================================================
-- 6. SOUND AND MUSIC
-- ============================================================
RadioVolume = 1.0                 -- radio version (key 2) heard in the cabin
RadioOutsideVolume = 1.5          -- radio version heard from outside
MusicVolume = 0.6                 -- remaster (key 3) heard in the cabin
MusicOutsideVolume = 1.5          -- remaster heard from outside
MusicRange = 2500                 -- units the song carries outside
RadioKey = KEY.KEY2               -- the radio version, plays when you first get in. Press again to turn it off
MusicKey = KEY.KEY3               -- the remaster, press again to turn it off
EngineVolume = 0.8                -- engine, wheel and bump sounds
GroundVolume = 0.15                -- the rumble that rises with speed
ShotVolume = 1.0
HitVolume = 1.0
HornVolume = 1.0
SoundRange = 4000                 -- units

-- ============================================================
-- 7. TARGETING AND HUD
-- ============================================================
HornKey = KEY.KEY1
SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- turns the guns' following of the locked target off and on, the lock stays
MarkAssist = 30                   -- units, a box this size round the middle-click line, so a small or fast prop is easier to catch. 0 for a thin line
LeadTarget = true                 -- the guns aim ahead of a locked prop that moves. The shot drop is always allowed for
CycleNPCs = false                 -- true makes the cycle key include NPCs
ShowKeys = true                   -- the list of controls at the top left while driving
ShowHud = true

CodePatches = {{
[==[
        if engaged and not base:isFrozen() then physics(dt) end
]==],
[==[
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
]==]},
{
[==[
        seat = prop.createSeat(base:localToWorld(modelPoint(SeatPos)), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        seat:setParent(base)
        mate = prop.createSeat(base:localToWorld(modelPoint(GunnerPos)), ang + Angle(0, FrontYaw - 90, 0), "models/nova/airboat_seat.mdl", true)
        mate:setParent(base)
]==],
[==[
        builtAt = timer.curtime()
]==]},
{
[==[
        say("built", "built. Press E on the driver's seat in the cab.")
    end
]==],
[==[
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
]==]},
{
[==[
        if not isValid(base) or not isValid(seat) or not isValid(mate) then
            if base or seat then]==],
[==[
        if not isValid(base) or (seat and (not isValid(seat) or not isValid(mate))) then
            if base or seat then]==]},
{
[==[
        local t, dt = timer.curtime(), game.getTickInterval()

        local d, g = seat:getDriver()]==],
[==[
        if not seat then
            if everyoneLoaded() then makeSeats() end
            return
        end
        local t, dt = timer.curtime(), game.getTickInterval()

        local d, g = seat:getDriver()]==]},
{
[==[
                elseif done == true then builder = nil end
]==],
[==[
                elseif done == true then
                    builder = nil
                    net.start("sn_loaded")
                    net.send()
                end
]==]},
{
[==[
    local function build()
]==],
[==[
    local builtAt = 0
    LoadedBy, OwnerLoadedAt = {}, nil

    local function build()
]==]},
{
[==[
            while cpuAverage() > cpuMax() * 0.3 do coroutine.yield() end
]==],
[==[
            while cpuAverage() > cpuMax() * LoadSpeed do coroutine.yield() end
]==]},
{
[==[
                    if nv % 60 == 0 then breathe() end
]==],
[==[
                    if nv % 20 == 0 then breathe() end
]==]},
{
[==[
                meshes[name] = {mesh = mesh.createFromTable(verts, true), mat = mat}
]==],
[==[
                meshes[name] = {mesh = mesh.createFromTable(verts, true), mat = mat}
                local rest = timer.curtime() + PartPause
                while timer.curtime() < rest do coroutine.yield() end
]==]},
{
[==[
            if cpuAverage() < cpuMax() * 0.3 then
]==],
[==[
            if cpuAverage() < cpuMax() * LoadSpeed then
]==]}}
