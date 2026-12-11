--@name ZerahyptLoader-StrifeCruiser
--@author Zeke
--@shared
-- 014 Carbondyle "Strife" Cruiser C.020 from Zerahypt. Place the chip and it builds its own base and seat in front of you.
-- Controls: press E on the seat by the near rail, amidships. W/S drive, A/D turn, Space brake, mouse aims, left click fires.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. SUSPENSION
--  3. DRIVING
--  4. TURRET AND GUN
--  5. CAMERA
--  6. SOUND
--  7. TARGETING AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 35                        -- units per game meter. Changes the size of the body and speeds together
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the bow points the wrong way on your baseplate
SeatPos = Vector(0, 2.5, -0.26)   -- where the empty seat waits on deck, meters: forward, left, up
CockpitPos = Vector(3, 0, 0.9)    -- where the seat goes, unseen, while you drive
SpawnDistance = 150               -- units ahead of the chip it appears

-- ============================================================
-- 2. SUSPENSION
-- ============================================================
RideHeight = 0                    -- meters to lift (+) or sink (-) the whole vehicle
PlateLift = 2                     -- meters the hidden baseplate rides above the body, keeps it out of the water
SpringStrength = 10               -- how hard it springs back to the ground
SpringDamp = 4                    -- how much it resists bouncing, bigger is stiffer
SpringLift = 3                    -- the most extra push it can give, in gravities
SuspensionReach = 5               -- meters below the middle where it still finds ground
WheelTravel = 0.9                 -- meters a rear wheel can swing up
WheelDroop = 0.9                  -- meters a rear wheel can hang down
MaxTilt = 60                      -- degrees it follows slopes by
TiltFactor = 1.4                  -- exaggerates the lean the ground gives it, 1 matches the slope
LeanTurn = 18                     -- degrees it rolls outward in a hard turn
LeanDrive = 22                    -- degrees per gravity the nose lifts on throttle and dips on braking
TiltLimit = 45                    -- the furthest it will ever lean, so it can't tip over
Uprighting = 3.5                  -- how quickly it swings to its lean
StepHeight = 3                    -- meters tall a step or ledge it rides over, taller than this is a wall
LookAhead = 0.4                   -- seconds ahead the bow looks for something to rise over
MaxClimb = 65                     -- degrees, slopes steeper than this stop it like a wall
AirGravity = 0.7                  -- how heavy it is off the ground, 1 is normal, lower floats longer
ClimbAssist = 5                   -- extra push when the ground is rising faster than it is
CrestHold = 1.5                   -- holds it down when it comes over a crest, 0 gives big jumps
FloatOnWater = true               -- false lets it sink
WaterRide = 0.9                   -- meters the middle of the hull floats above the water
WaterWheelAngle = 10              -- degrees the wheel arms angle down on water
WaterWheelMove = 0.5              -- share of their usual swing the wheels have on water
WaterTurn = 0.65                  -- share of the turn rate it has on water
WaterAccel = 0.5                  -- share of the acceleration it has on water
WaterGlide = 1.5                  -- how many times longer it takes to slow on water, S still brakes normally
WaterGrip = 0.7                   -- sideways grip on water, lower drifts more
WaterDrag = 0.05                  -- how fast it slows with no keys held on water
WaterTurnResponse = 1.2           -- how fast it starts and stops swinging round, lower keeps spinning longer
WaterSpring = 6                   -- how hard it floats back up, lower is looser
WaterDamp = 1.5                   -- how quickly bouncing dies down, lower bobs longer
BobHeight = 0.15                  -- meters of swell
BobPeriod = 3                     -- seconds per swell
BobTilt = 2.5                     -- degrees it rocks

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 100
ReverseFrac = 0.3                 -- top reverse speed as a share of top speed
Accel = 4                         -- meters per second squared
Brake = 8
CoastDrag = 0.15                  -- how fast it slows with no keys held
SideGrip = 4                      -- how strongly it resists sliding sideways
TurnRate = 35                     -- degrees per second, it can turn on the spot like the game
WallPush = 20                     -- how hard it shoves itself off a wall to make room to turn
WallGive = 1.5                    -- meters into a wall a corner may get before turning that way stops
SlowTurnKph = 20                  -- at this speed and under it turns slowly
SlowTurnFrac = 0.25               -- share of TurnRate it has down there
FullTurnKph = 100                 -- speed where the full TurnRate is back, it eases up to it
TurnResponse = 8                  -- how quickly turning and tilting react

-- ============================================================
-- 4. TURRET AND GUN
-- ============================================================
TurretSpeed = 60                  -- degrees per second
GunUp = 40                        -- highest the gun points, degrees
GunDown = 8                       -- lowest the gun points, degrees
AimDistance = 40000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK

ReloadTime = 6                    -- seconds between shots (game value)
ShellSpeed = 675                  -- meters per second (game value)
ShellGravity = 9.81               -- meters per second squared the shell drops by
DropCompensation = true           -- the gun raises itself so the shell lands on the crosshair
ShellLife = 6                     -- seconds before a shell that hit nothing disappears
GunSpread = 0                     -- degrees
DirectDamage = 100                -- to the thing the shell hits, 100 is Starfall's default limit
BlastDamage = 100                 -- the explosion around the hit
BlastRadius = 5                   -- meters
Recoil = 40                       -- units per second the vehicle is pushed back by each shot, 0 for none
BarrelKick = 0.4                  -- meters the barrel slides back

TracerColor = Color(255, 175, 90)
TracerLength = 10                 -- meters
TracerWidth = 22                  -- units
FlashSize = 220                   -- units
ImpactSize = 420                  -- units
SmokeTime = 3.5                   -- seconds the smoke hangs around

-- ============================================================
-- 5. CAMERA
-- ============================================================
CamHeight = 230                   -- units above the vehicle that the middle of the screen looks past
CamDist = 800                     -- units behind that point when you sit down
CamMin = 300                      -- closest the wheel zooms in
CamMax = 2000                     -- furthest the wheel zooms out
CamStep = 80                      -- units per wheel notch

-- ============================================================
-- 6. SOUND
-- ============================================================
EngineVolume = 0.8                -- all the engine, wheel and bump sounds
GroundVolume = 0.5                -- the sand rumble that rises with speed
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
