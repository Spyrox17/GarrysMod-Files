--@name ZerahyptLoader-StrifeRollship
--@author Zeke
--@shared
-- 107 Carbondyle "Strife" Rollship C.100 from Zerahypt. Place the chip and it builds its own base and seats on top of itself.
-- Controls: the seats are hidden in the top, between the two upper guns. Fly up there and press E: front one drives, rear one guns.
-- W/S drive, A/D turn, Space brake, mouse aims, left click fires the three cannons, right click fires the side guns.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. SUSPENSION
--  3. DRIVING
--  4. CANNONS
--  5. SIDE GUNS
--  6. EFFECTS
--  7. CAMERA
--  8. SOUND
--  9. TARGETING AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 35                        -- units per game meter. Changes the size of the ship and speeds together
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
SeatPos = Vector(1.4, 0, 1.7)       -- the driver's seat, hidden in the top between the two upper guns. meters: forward, left, up
GunnerPos = Vector(0.2, 0, 1.7)     -- the gunner's seat, just behind it
ExitSide = 8                        -- meters left of the middle you are put down when you get out, negative is right

-- ============================================================
-- 2. SUSPENSION
-- ============================================================
RideHeight = 0                    -- meters to lift (+) or sink (-) the whole ship
SpringStrength = 10               -- how hard it springs back to the ground
SpringDamp = 5                    -- how much it resists bouncing, bigger is stiffer
SpringLift = 3                    -- the most extra push it can give, in gravities
SuspensionReach = 7               -- meters below the middle where it still finds ground
PodTravel = 1.2                   -- meters a track pod can ride up
PodDroop = 1.2                    -- meters a track pod can hang down
PodTip = 20                       -- degrees a track pod can tip to follow the ground
TreadGive = 1.4                   -- meters the underside of a track can be pushed in by what is under it
TreadSag = 0.35                   -- meters it can hang into a hollow
MaxTilt = 45                      -- degrees it follows slopes by
TiltFactor = 1                    -- exaggerates the lean the ground gives it, 1 matches the slope
LeanTurn = 2                      -- degrees it rolls outward in a hard turn
LeanDrive = 3                     -- degrees per gravity the nose lifts on throttle and dips on braking
TiltLimit = 40                    -- the furthest it will ever lean, so it can't tip over
Uprighting = 2.5                  -- how quickly it swings to its lean
StepHeight = 2.5                  -- meters tall a step it drives over, taller than this is a wall
LookAhead = 0.3                   -- seconds ahead the nose looks for something to rise over
MaxClimb = 50                     -- degrees, slopes steeper than this stop it like a wall
AirGravity = 1                    -- how heavy it is off the ground, lower floats longer
ClimbAssist = 5                   -- extra push when the ground is rising faster than it is
CrestHold = 1                     -- holds it down when it comes over a crest, 0 gives big jumps

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 45
ReverseFrac = 0.5                 -- top reverse speed as a share of top speed
Accel = 2                         -- meters per second squared
Brake = 6
CoastDrag = 0.4                   -- how fast it slows with no keys held
SideGrip = 10                     -- how strongly it resists sliding sideways
TurnRate = 30                     -- degrees per second it swings round
TurnAccel = 45                    -- how quickly the turn builds up, degrees per second squared
TurnSlowAtSpeed = 0.4             -- share of the turn rate lost at top speed
WallPush = 20                     -- how hard it shoves itself off a wall to make room to turn
WallGive = 1.5                    -- meters into a wall a corner may get before turning that way stops
TurnResponse = 8                  -- how quickly turning and tilting react

-- ============================================================
-- 4. CANNONS
-- ============================================================
TurretSpeed = 35                  -- degrees per second
GunUp = 45                        -- highest a cannon points, degrees
GunDown = 10                      -- lowest a cannon points, degrees
NoseArc = 100                     -- degrees either side the nose turret can swing
MiddleArc = 100                   -- degrees either side the middle turret can swing, the top one goes all the way round
AimDistance = 80000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK
NoseReload = 5                    -- seconds
DomeReload = 6
ShellSpeed = 150                  -- meters per second
ShellGravity = 9.81               -- meters per second squared a shell drops by
ShellLife = 15                    -- seconds before a shell that hit nothing disappears
ShellSpread = 0.3                 -- degrees of scatter
DirectDamage = 100                -- to the thing a shell hits, 100 is Starfall's default limit
BlastDamage = 100                 -- the explosion around the hit
BlastRadius = 8                   -- meters
Recoil = 8                        -- units per second the ship is pushed by each shot, 0 for none

-- ============================================================
-- 5. SIDE GUNS
-- ============================================================
SideKey = IN_KEY.ATTACK2
SideInterval = 0.09               -- seconds between rounds
SideSpeed = 220                   -- meters per second
SideDamage = 12
SideSpread = 1.2                  -- degrees of scatter
SideTurnSpeed = 100               -- degrees per second
SideArcFrom = 40                  -- a side gun works from this many degrees off the nose
SideArcTo = 140                   -- to this many
SideUp = 40
SideDown = 25

-- ============================================================
-- 6. EFFECTS
-- ============================================================
TracerColor = Color(255, 175, 90)
TracerLength = 4                  -- meters
TracerWidth = 30                  -- units
FlashSize = 220                   -- units
ImpactSize = 520                  -- units
SmokeTime = 2                     -- seconds the smoke hangs around
MaxEffects = 30                   -- most smoke and flashes at once, lower it if the chip runs out of processing

-- ============================================================
-- 7. CAMERA
-- ============================================================
SightEye = Vector(1, 0, 7)        -- where the gun sight looks from, meters: forward, left, up
SightFov = 75
CamHeight = 300                   -- units above the ship that the outside view looks past
CamDist = 1100                    -- units behind that point when you sit down
CamMin = 700                      -- closest outside, one more notch goes into the gun sight
CamMax = 1800                     -- furthest outside
CamStep = 100                     -- units per wheel notch

-- ============================================================
-- 8. SOUND
-- ============================================================
EngineVolume = 0.8                -- engine, startup and bump sounds
TrackVolume = 0.7                 -- the tracks
GroundVolume = 0.15               -- the rumble that rises with speed
ShotVolume = 1.2                  -- cannons
SideVolume = 0.7
HitVolume = 1.0
HornVolume = 1.0
SoundRange = 5000                 -- units

-- ============================================================
-- 9. TARGETING AND HUD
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
