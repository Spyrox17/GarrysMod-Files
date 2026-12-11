--@name ZerahyptLoader-TRNTank1
--@author Zeke
--@shared
-- TRN RD-1 hover tank from Zerahypt. Place the chip and it builds its own base and seat in front of you.
-- Controls: press E on the seat in the middle of the tank. W/S drive, A/D turn, mouse aims, left click fires the cannon, right click fires two missiles.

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
Scale = 8                     -- units per game meter. Changes the size of the body, hover height and speeds together
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
ModelOffset = Vector(2.3, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate

-- ============================================================
-- 2. HOVER
-- ============================================================
HoverHeight = 7                   -- meters from the ground to the middle of the body (the game rides at about 4)
ParkHeight = 3                  -- height it settles to when nobody is in it, low enough to reach the seat
HoverStrength = 8                -- how hard it springs back to that height
HoverDamp = 4                     -- how much it resists bouncing, bigger is stiffer
HoverReach = 20                   -- meters below the body where the hover still finds ground. Higher than this it falls
HoverLift = 2                     -- the most extra lift it can give, in gravities
HoverBob = 0.1                   -- meters of gentle bobbing, 0 for none
MaxFall = 24                      -- meters per second it is allowed to fall at
HoverOverWater = true
GroundTilt = true                 -- the body follows slopes
MaxTilt = 20                      -- degrees
Uprighting = 3                    -- how quickly it levels itself

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 150
ReverseFrac = 0.2                 -- top reverse speed as a share of top speed
Accel = 15                         -- meters per second squared (the game's drive force)
Brake = 15
CoastDrag = 0.2                   -- how fast it slows with no keys held
SideGrip = 1.5                      -- how strongly it resists sliding sideways (the game uses heavy side drag)
TurnRate = 50                     -- degrees per second
TurnResponse = 8                  -- how quickly turning and tilting react
BankDegrees = 5                   -- lean into turns

-- ============================================================
-- 4. TURRET AND GUN
-- ============================================================
TurretPivot = Vector(2, 0, 3)  -- where the turret sits, meters from the middle of the body
GunPivot = Vector(0, 0, 0)    -- where the gun hinges, meters above the turret
MuzzleLength = 13.6              -- meters from the hinge to the end of the barrel
TurretSpeed = 90                 -- degrees per second
GunUp = 30                        -- highest the gun points, degrees
GunDown = 8                      -- lowest the gun points, degrees
AimDistance = 40000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK

-- the cannon shell (numbers from the game's TRN RD-1 gun)
ReloadTime = 0.8                 -- seconds between shots
ShellSpeed = 2000                  -- meters per second
ShellLife = 4                     -- seconds before a shell that hit nothing disappears
ShellGravity = 9.8                  -- meters per second squared, the game's shell flies flat
GunSpread = 0                     -- degrees
DirectDamage = 100                -- to the thing the shell hits, 100 is Starfall's default limit
BlastDamage = 80                  -- the explosion around the hit
BlastRadius = 4                   -- meters
Recoil = 120                       -- units per second the vehicle is pushed back by each shot, 0 for none


-- the small gun on the back of the turret is only a model for now
SmallPivot = Vector(-5.9, 0, 1.75)  -- meters from the gun hinge

-- missiles, fired in pairs with right click
MissileStart = 32                 -- pairs it carries at the start (the game's AI carries 32)
MissileMax = 32
MissileRegen = 4                  -- seconds to get one pair back, 0 for never
MissileReload = 1.0               -- seconds between pairs
MissileSpeed = 120                -- meters per second
MissileLife = 6                   -- seconds before one that hit nothing disappears
MissileDamage = 100
MissileBlast = 100
MissileRadius = 6                 -- meters
MissileColor = Color(255, 235, 190)
MissileA = Vector(-6.8, -1.6, 1.6)  -- where the pair leaves the hull, in meters
MissileB = Vector(-6.8, 1.6, 1.6)
LaunchVolume = 1.0
Hum2Volume = 0.5

-- how it looks and sounds
TracerColor = Color(255, 145, 75)
TracerLength = 5                  -- meters
TracerWidth = 20                  -- units
FlashSize = 220                   -- units
ImpactSize = 380                  -- units
SmokeTime = 2.5                   -- seconds the smoke at a hit hangs around
ShotVolume = 1.0
HitVolume = 1.0

-- camera while driving, the scroll wheel zooms it
CamHeight = 220                   -- units above the vehicle that the middle of the screen looks past
CamDist = 520                     -- units behind that point when you sit down
CamMin = 250                      -- closest the wheel zooms in
CamMax = 1100                     -- furthest the wheel zooms out
CamStep = 80                      -- units per wheel notch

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
SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- turns the guns' following of the locked target off and on, the lock stays
MarkAssist = 30                   -- units, a box this size round the middle-click line, so a small or fast prop is easier to catch. 0 for a thin line
LeadTarget = true                 -- the guns aim ahead of a locked prop that moves. The shot drop is always allowed for
CycleNPCs = false                 -- true makes the cycle key include NPCs
ShowKeys = true                   -- the list of controls at the top left while driving
SoundRange = 6000                 -- units

-- ============================================================
-- 6. LIGHTS AND HUD
-- ============================================================
Lights = true
LightBrightness = 1.0
ShowHud = true
