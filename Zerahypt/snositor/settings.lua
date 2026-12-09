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
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
SeatPos = Vector(-0.15, 0.65, 0.55) -- the driver's seat, meters: forward, left, up. Raise or lower it to fit your playermodel
GunnerPos = Vector(-0.15, -0.65, 0.55) -- the seat beside the driver. Whoever sits there takes over the weapons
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
SelectKey = MOUSE.MIDDLE          -- picks the prop, person or spot under the crosshair
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- the gun holds on the picked target, press again to let go
CycleNPCs = false                 -- true makes the cycle key include NPCs
ShowKeys = true                   -- the list of controls at the top left while driving
ShowHud = true

