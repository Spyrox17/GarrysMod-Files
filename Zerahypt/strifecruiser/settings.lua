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
Scale = 45                        -- units per game meter. Changes the size of the body and speeds together
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the bow points the wrong way on your baseplate
SeatPos = Vector(0, 2.5, 0)       -- driver seat, meters from the middle: forward, left, up
SpawnDistance = 500               -- units ahead of the chip it appears

-- ============================================================
-- 2. SUSPENSION
-- ============================================================
RideHeight = 0                    -- meters to lift (+) or sink (-) the whole vehicle
SpringStrength = 20               -- how hard it springs back to the ground
SpringDamp = 8                    -- how much it resists bouncing, bigger is stiffer
SpringLift = 2                    -- the most extra push it can give, in gravities
SuspensionReach = 4               -- meters below the middle where it still finds ground
WheelTravel = 0.9                 -- meters a rear wheel can swing up
WheelDroop = 0.9                  -- meters a rear wheel can hang down
MaxTilt = 30                      -- degrees it follows slopes by
Uprighting = 3                    -- how quickly it levels itself
FloatOnWater = false              -- true lets it drive on water

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 100
ReverseFrac = 0.3                 -- top reverse speed as a share of top speed
Accel = 4                         -- meters per second squared
Brake = 8
CoastDrag = 0.15                  -- how fast it slows with no keys held
SideGrip = 2                      -- how strongly it resists sliding sideways
TurnRate = 35                     -- degrees per second, it can turn on the spot like the game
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
CamHeight = 300                   -- units above the vehicle that the middle of the screen looks past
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
SelectKey = MOUSE.MIDDLE          -- picks the prop, person or spot under the crosshair
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- the gun holds on the picked target, press again to let go
CycleNPCs = false                 -- true makes the cycle key include NPCs
ShowKeys = true                   -- the list of controls at the top left while driving
ShowHud = true
