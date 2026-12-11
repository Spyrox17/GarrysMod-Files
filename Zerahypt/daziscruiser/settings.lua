--@name ZerahyptLoader-DazisCruiser
--@author Zeke
--@shared
-- Dazis Purger Class Cruiser from Zerahypt. Place the chip and it builds its own base and seat where the chip is.
-- Controls: press E on the seat in the middle of the ship. W/S drive, A/D turn, mouse aims, left click fires the twin cannon, right click launches four missiles, R fires the wing guns.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. HOVER
--  3. DRIVING
--  4. TURRET AND GUN
--  5. SOUND
--  6. LIGHTS AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 4                     -- units per game meter. Changes the size of the body, hover height and speeds together
ModelOffset = Vector(0, 0, 5.5)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate

-- ============================================================
-- 2. HOVER
-- ============================================================
HoverHeight = 9                   -- meters from the ground to the middle of the body (the game rides at about 4)
ParkHeight = 6.5                  -- height it settles to when nobody is in it, low enough to reach the seat
HoverStrength = 8                -- how hard it springs back to that height
HoverDamp = 4                     -- how much it resists bouncing, bigger is stiffer
HoverReach = 40                   -- meters below the body where the hover still finds ground. Higher than this it falls
HoverLift = 3                     -- the most extra lift it can give, in gravities
HoverBob = 0.15                   -- meters of gentle bobbing, 0 for none
MaxFall = 24                      -- meters per second it is allowed to fall at
HoverOverWater = true
GroundTilt = true                 -- the body follows slopes
MaxTilt = 20                      -- degrees
Uprighting = 3                    -- how quickly it levels itself

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 120
ReverseFrac = 0.2                 -- top reverse speed as a share of top speed
Accel = 10                         -- meters per second squared (the game's drive force)
Brake = 10
CoastDrag = 0.2                   -- how fast it slows with no keys held
SideGrip = 1.5                      -- how strongly it resists sliding sideways (the game uses heavy side drag)
TurnRate = 35                     -- degrees per second
TurnResponse = 8                  -- how quickly turning and tilting react
BankDegrees = 4                   -- lean into turns

-- ============================================================
-- 4. TURRET AND GUN
-- ============================================================
TurretPivot = Vector(-10.85, 0, 8.4)  -- where the turret sits, meters from the middle of the body
GunPivot = Vector(0, 0, 1.5)    -- where the gun hinges, meters above the turret
MuzzleLength = 10              -- meters from the hinge to the end of the barrel
TurretSpeed = 60                 -- degrees per second
GunUp = 12                        -- highest the gun points, degrees
GunDown = 6                      -- lowest the gun points, degrees
AimDistance = 40000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK

-- the main cannon shell (numbers from the game's 400mm gun)
ReloadTime = 1.4                 -- seconds between shots
ShellSpeed = 1500                  -- meters per second
ShellLife = 6                     -- seconds before a shell that hit nothing disappears
ShellGravity = 9.8                  -- meters per second squared, the game's shell flies flat
GunSpread = 0                     -- degrees
DirectDamage = 64                -- to the thing the shell hits, 100 is Starfall's default limit
BlastDamage = 60                  -- the explosion around the hit
BlastRadius = 4                   -- meters
Recoil = 150                       -- units per second the vehicle is pushed back by each shot, 0 for none


HoverSpan = 30                    -- meters from the middle to each hover point, the game's FHover and RHover
BarrelOffset = 2.8                -- meters either side of the gun hinge, the two barrels fire in turn

-- the two wing guns (hold R). They track the crosshair on their own
SmallPivotL = Vector(-22.7, 24.3, -1.92)   -- where each wing turret turns, meters from the middle of the body
SmallPivotR = Vector(-22.7, -24.3, -1.92)
SmallHinge = Vector(0.56, 0, 0.024)        -- where the gun hinges, from the wing turret
SmallMuzzle = 2                   -- meters from the hinge to the end of the barrel
SmallKey = IN_KEY.RELOAD
SmallReload = 0.12                -- seconds between shots, the two guns take turns
SmallSpeed2 = 1500                -- meters per second
SmallLife = 4
SmallDamage = 40
SmallSpeed = 120                  -- degrees per second the wing guns turn
SmallUp = 45
SmallDown = 10
SmallColor = Color(255, 240, 160)
SmallVolume = 0.7

-- missiles, four per volley with right click. They fly straight, they don't steer
MissileGap = 0.25                 -- seconds between the four
MissileStart = 32                 -- missiles it carries at the start
MissileMax = 32
MissileRegen = 1.5                -- seconds to get one missile back, 0 for never
MissileReload = 2.5               -- seconds between volleys
MissileSpeed = 250                -- meters per second
MissileLife = 9.5                 -- seconds before one that hit nothing disappears
MissileDamage = 100
MissileBlast = 100
MissileRadius = 6                 -- meters
MissileColor = Color(255, 235, 190)
MissilePoints = {Vector(-22, -7, 7), Vector(-22, 7, 7), Vector(-24, -7, 6.5), Vector(-24, 7, 6.5)}   -- where each leaves the hull, meters
LaunchVolume = 1.0
Hum2Volume = 0.6

-- how it looks and sounds
TracerColor = Color(255, 190, 90)
TracerLength = 8                  -- meters
TracerWidth = 24                  -- units
FlashSize = 220                   -- units
ImpactSize = 380                  -- units
SmokeTime = 2.5                   -- seconds the smoke at a hit hangs around
ShotVolume = 1.0
HitVolume = 1.0

-- camera while driving, the scroll wheel zooms it
CamHeight = 260                   -- units above the vehicle that the middle of the screen looks past
CamDist = 900                     -- units behind that point when you sit down
CamMin = 400                      -- closest the wheel zooms in
CamMax = 2200                     -- furthest the wheel zooms out
CamStep = 120                      -- units per wheel notch

-- ============================================================
-- 5. SOUND
-- ============================================================
EngineVolume = 0.5
EnginePitchMin = 0.5              -- pitch standing still (game value)
EnginePitchMax = 1.0              -- pitch at top speed (game value)
WarningSound = false               -- the game's alarm when it spots a player or NPC
WarningVolume = 1.0
SpotRange = 80                    -- meters it can spot from, it needs a clear line of sight
SpotForget = 20                   -- seconds out of sight before the same one sets it off again
SpotCooldown = 10                 -- shortest time between alarms
SpotWhenEmpty = false             -- true makes it watch while nobody is driving
RushVolume = 1.0                  -- the game's wind noise that rises with speed, 0 turns it off
RushFullSpeed = 30                -- meters per second where it is at full pitch and volume

-- number keys while driving
AlarmKey = KEY.KEY1               -- plays the spotting alarm
DropKey = KEY.KEY2                -- plays the supply drop clunk
DropVolume = 1.0
-- targeting
SelectKey = MOUSE.MIDDLE          -- picks the prop, person or spot under the crosshair
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- the gun holds on the picked target, press again to let go
CycleNPCs = false                 -- true makes the cycle key include NPCs
ShowKeys = true                   -- the list of controls at the top left while driving
SoundRange = 9000                 -- units

-- ============================================================
-- 6. LIGHTS AND HUD
-- ============================================================
Lights = true
LightBrightness = 1.0
ShowHud = true
