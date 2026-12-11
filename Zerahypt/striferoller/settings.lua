--@name ZerahyptLoader-StrifeRoller
--@author Zeke
--@shared
-- 013 Carbondyle "Strife" Roller C.010 from Zerahypt. Place the chip and it builds its own base and seats on top of itself.
-- Controls: two seats on the deck. The front one drives, the one behind the gun guns. Alone, the driver has the gun too.
-- W/S drive, A/D turn, Space brake, mouse aims, left click fires.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. SUSPENSION
--  3. DRIVING
--  4. GUN
--  5. EFFECTS
--  6. CAMERA
--  7. SOUND
--  8. TARGETING AND HUD
--  9. CODE PATCHES
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 40                        -- units per game meter. Changes the size of the vehicle and its speeds together
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
SeatPos = Vector(0.4, 0, 1.25)      -- the driver's seat on the deck. meters: forward, left, up
GunnerPos = Vector(2.5, 0, 1.35)    -- the gunner's seat, on the pad behind the gun
ExitSide = 4.5                      -- meters left of the middle you are put down when you get out, negative is right

-- ============================================================
-- 2. SUSPENSION
-- ============================================================
RideHeight = 0                    -- meters to lift (+) or sink (-) the whole vehicle
SpringStrength = 10               -- how hard it springs back to the ground
SpringDamp = 5                    -- how much it resists bouncing, bigger is stiffer
SpringLift = 3                    -- the most extra push it can give, in gravities
SuspensionReach = 3.5             -- meters below the middle where it still finds ground
PodTravel = 0.5                   -- meters a track can ride up
PodDroop = 0.5                    -- meters a track can hang down
PodTip = 20                       -- degrees a track can tip to follow the ground
TreadGive = 0.6                   -- meters the underside of a track can be pushed in by what is under it
TreadSag = 0.2                    -- meters it can hang into a hollow
MaxTilt = 45                      -- degrees it follows slopes by
TiltFactor = 1                    -- exaggerates the lean the ground gives it, 1 matches the slope
LeanTurn = 2                      -- degrees it rolls outward in a hard turn
LeanDrive = 3                     -- degrees per gravity the nose lifts on throttle and dips on braking
TiltLimit = 40                    -- the furthest it will ever lean, so it can't tip over
Uprighting = 2.5                  -- how quickly it swings to its lean
StepHeight = 1                    -- meters tall a step it drives over, taller than this is a wall
LookAhead = 0.3                   -- seconds ahead the nose looks for something to rise over
MaxClimb = 50                     -- degrees, slopes steeper than this stop it like a wall
AirGravity = 1                    -- how heavy it is off the ground, lower floats longer
ClimbAssist = 5                   -- extra push when the ground is rising faster than it is
CrestHold = 1                     -- holds it down when it comes over a crest, 0 gives big jumps

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 30
ReverseFrac = 0.5                 -- top reverse speed as a share of top speed
Accel = 3                         -- meters per second squared
Brake = 6
CoastDrag = 0.4                   -- how fast it slows with no keys held
SideGrip = 10                     -- how strongly it resists sliding sideways
TurnRate = 40                     -- degrees per second it swings round
TurnAccel = 60                    -- how quickly the turn builds up, degrees per second squared
TurnSlowAtSpeed = 0.4             -- share of the turn rate lost at top speed
WallPush = 20                     -- how hard it shoves itself off a wall to make room to turn
WallGive = 1                      -- meters into a wall a corner may get before turning that way stops
TurnResponse = 8                  -- how quickly turning and tilting react

-- ============================================================
-- 4. GUN
-- ============================================================
TurretSpeed = 60                  -- degrees per second
GunUp = 60                        -- highest the gun points, degrees
GunDown = 10                      -- lowest the gun points, degrees
GunArc = 180                      -- degrees either side of the nose the gun can swing, 180 goes all the way round
AimDistance = 80000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK
GunReload = 0.8                   -- seconds between shots, hold the key to keep firing
ShellSpeed = 150                  -- meters per second
ShellGravity = 9.81               -- meters per second squared a shell drops by
ShellLife = 15                    -- seconds before a shell that hit nothing disappears
ShellSpread = 0.4                 -- degrees of scatter
DirectDamage = 60                 -- to the thing a shell hits, 100 is Starfall's default limit
BlastDamage = 40                  -- the explosion around the hit
BlastRadius = 4                   -- meters
Recoil = 4                        -- units per second the vehicle is pushed by each shot, 0 for none

-- ============================================================
-- 5. EFFECTS
-- ============================================================
TracerColor = Color(255, 175, 90)
TracerLength = 4                  -- meters
TracerWidth = 24                  -- units
FlashSize = 170                   -- units
ImpactSize = 380                  -- units
SmokeTime = 2                     -- seconds the smoke hangs around
MaxEffects = 30                   -- most smoke and flashes at once, lower it if the chip runs out of processing

-- ============================================================
-- 6. CAMERA
-- ============================================================
SightEye = Vector(2.8, 0, 3.8)    -- where the gun sight looks from, meters: forward, left, up. Up over the shield
SightFov = 75
CamHeight = 150                   -- units above the vehicle that the outside view looks past
CamDist = 650                     -- units behind that point when you sit down
CamMin = 350                      -- closest outside, one more notch goes into the gun sight
CamMax = 1300                     -- furthest outside
CamStep = 50                      -- units per wheel notch

-- ============================================================
-- 7. SOUND
-- ============================================================
EngineVolume = 0.8                -- engine, startup and bump sounds
TrackVolume = 0.7                 -- the tracks
GroundVolume = 0.15               -- the rumble that rises with speed
ShotVolume = 1.2                  -- the gun
HitVolume = 1.0
HornVolume = 1.0
SoundRange = 4000                 -- units

-- ============================================================
-- 8. TARGETING AND HUD
-- ============================================================
HornKey = KEY.KEY1
SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- turns the guns' following of the locked target off and on, the lock stays
MarkAssist = 30                   -- units, a box this size round the middle-click line, so a small or fast prop is easier to catch. 0 for a thin line
LeadTarget = true                 -- the guns aim ahead of a locked prop that moves. The shot drop is always allowed for
CycleNPCs = false                 -- true makes the cycle key include NPCs
ShowKeys = true                   -- the list of controls at the top left while seated
ShowHud = true
