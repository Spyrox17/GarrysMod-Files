-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. SUSPENSION
--  3. DRIVING
--  4. CAMERA
--  5. SOUND AND MUSIC
--  6. KEYS AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 28                        -- units per game meter. Changes the size of the body only, speed does not depend on it
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
SpawnYaw = 90                     -- the compass way the nose points when it spawns, whichever way the chip or you face. 90 is north, 0 east, 180 south, 270 west
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
SeatPos = Vector(-0.15, 0.65, 0.55) -- the driver's seat, meters: forward, left, up. Raise or lower it to fit your playermodel
GunnerPos = Vector(-0.15, -0.65, 0.55) -- the passenger seat beside the driver
SeatWait = 5                      -- seats appear once everyone has the model, or this many seconds after you do. Short for testing, others may not have the model yet
LoadSlice = 6                     -- milliseconds of work the model build does each tick, raise it to load faster. Capped at half the processing limit
LoadSpeed = 1.0                   -- share of the processing limit used to build the model, lower is slower and safer. The code never goes above 0.85 so the chip can't be killed by the limit
PartPause = 0                  -- seconds of rest after each model part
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
MaxSpeedKph = 115                 -- real kph, the same on any Scale (the speedometer shows the same number)
ReverseFrac = 0.3                 -- top reverse speed as a share of top speed
Accel = 4                         -- real meters per second squared, the same on any Scale
Brake = 8                         -- real meters per second squared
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
-- 4. CAMERA
-- ============================================================
CabEye = Vector(-0.15, 0.65, 1.75) -- where your eyes are in the cabin, meters: forward, left, up
CabFov = 90                       -- field of view in the cabin
CamHeight = 150                   -- units above the truck that the outside view looks past
CamDist = 550                     -- units behind that point when you sit down
CamMin = 300                      -- closest outside, one more notch goes into the cabin
CamMax = 500                     -- furthest outside, as far back as it goes
CamStep = 50                      -- units per wheel notch

-- ============================================================
-- 5. SOUND AND MUSIC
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
HornVolume = 1.0
SoundRange = 4000                 -- units

-- ============================================================
-- 6. KEYS AND HUD
-- ============================================================
HornKey = KEY.KEY1
ShowKeys = true                   -- the list of controls at the top left while driving
ShowHud = true
