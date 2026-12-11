-- Dazis Purger Class Cruiser from Zerahypt. Place the chip and it builds its own base and seat on top of itself.
-- Controls: press E on the seat on top of the ship, in front of the turret. W/S drive, A/D turn, mouse aims, left click fires the twin cannon, right click launches four missiles, hold R for the wing guns.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. HOVER
--  3. DRIVING
--  4. MAIN CANNON
--  5. WING GUNS
--  6. MISSILES
--  7. LOOKS AND SOUND
--  8. CAMERA, TARGETING AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 12                         -- units per game meter. Changes the size of the ship, hover height and speeds together
ModelOffset = Vector(0, 0, 5.5)   -- moves the model on the base plate, in meters: forward, left, up. 5.5 puts the hull's underside on the plate, so the plate sits on the chip
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way
BaseMass = 1000
SendRate = 30                     -- times per second the server tells the clients where the ship is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
CarrierLead = 1                   -- ticks the part carriers are moved ahead of the hull, to cancel the lag of the parts behind a moving ship. 0 for none
ShowCarriers = false              -- true shows the small red balls that carry each moving part, for checking they are in the right places
BaseSolid = false                 -- true makes the base plate under the ship solid again, so it bumps into things
SeatPos = Vector(8, 0, 7.6)       -- the driver's seat, meters: forward, left, up. It sits on the deck in front of the turret
SeatAlpha = 64                    -- how visible the empty seat is, 0 to 255. It goes fully invisible while someone sits in it

-- ============================================================
-- 2. HOVER
-- ============================================================
HoverHeight = 8                   -- meters from the ground to the middle of the body while driving
ParkHeight = 6                  -- height it settles to when nobody is in it, low enough to reach the seat
HoverSpan = 30                    -- meters from the middle to each hover point, the game's front and rear hover
HoverStrength = 8                 -- how hard it springs back to that height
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
MaxSpeedKph = 50                 -- real kph, the same on any Scale (the speedometer shows the same number)
ReverseFrac = 0.2                 -- top reverse speed as a share of top speed
Accel = 2                        -- real meters per second squared, 2 takes 50 kph in about 7 seconds
Brake = 4 
CoastDrag = 0.2                   -- how fast it slows with no keys held
SideGrip = 1.5                    -- how strongly it resists sliding sideways
TurnRate = 14                     -- degrees per second
TurnResponse = 3                  -- how quickly turning and tilting react
BankDegrees = 4                   -- lean into turns

-- ============================================================
-- 4. MAIN CANNON (left click)
-- ============================================================
TurretPivot = Vector(-10.85, 0, 8.4)  -- where the turret sits, meters from the middle of the body
GunPivot = Vector(0, 0, 1.5)      -- where the gun hinges, meters above the turret
MuzzleLength = 10                 -- meters from the hinge to the end of the barrel
BarrelOffset = 2.8                -- meters either side of the gun hinge, the two barrels fire in turn
TurretSpeed = 60                  -- degrees per second
GunUp = 12                        -- highest the gun points, degrees
GunDown = 6                       -- lowest the gun points, degrees
TurretArc = 150                   -- degrees either side of straight ahead the turret can aim, 180 is all the way round. The cannon only fires inside it
AimDistance = 40000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK
ReloadTime = 2                  -- seconds between shots
ShellSpeed = 1500                 -- meters per second
ShellLife = 6                     -- seconds before a shell that hit nothing disappears
ShellGravity = 9.8                -- meters per second squared the shell drops by
GunSpread = 0                     -- degrees
DirectDamage = 64                 -- to the thing the shell hits, 100 is Starfall's default limit
BlastDamage = 60                  -- the explosion around the hit
BlastRadius = 4                   -- meters
Recoil = 10                      -- units per second the ship is pushed back by each shot, 0 for none

-- ============================================================
-- 5. WING GUNS (hold R, they track the crosshair on their own)
-- ============================================================
SmallPivotL = Vector(-22.7, 24.3, -1.92)   -- where each wing turret turns, meters from the middle of the body
SmallPivotR = Vector(-22.7, -24.3, -1.92)
SmallHinge = Vector(0.56, 0, 0.024)        -- where the gun hinges, from the wing turret
SmallMuzzle = 2                   -- meters from the hinge to the end of the barrel
SmallKey = IN_KEY.RELOAD
SmallReload = 0.12                -- seconds between shots, the two guns take turns
SmallSpeed2 = 1500                -- meters per second
SmallLife = 4                     -- seconds before a shot that hit nothing disappears
SmallDamage = 40
SmallSpeed = 120                  -- degrees per second the wing guns turn
SmallUp = 45
SmallDown = 10
SmallArc = 110                    -- degrees either side of straight ahead the wing guns can aim. They only fire inside it
SmallColor = Color(255, 240, 160)
SmallVolume = 0.7

-- ============================================================
-- 6. MISSILES (right click, four per volley, they fly straight)
-- ============================================================
MissileArc = 90                   -- degrees either side of straight ahead a missile volley can be aimed. Outside this, right click does nothing
MissileUp = 70                    -- highest the missiles can be aimed, degrees above the ship
MissileDown = 30                  -- lowest, degrees below the ship
MissileGap = 0.25                 -- seconds between the four
MissileStart = 12                 -- missiles it carries at the start
MissileMax = 12 
MissileRegen = 1.5                -- seconds to get one missile back, 0 for never
MissileReload = 2.5               -- seconds between volleys
MissileSpeed = 250                -- meters per second
MissileLife = 9.5                 -- seconds before one that hit nothing disappears
MissileDamage = 100
MissileBlast = 100
MissileRadius = 6                 -- meters
MissileColor = Color(255, 235, 190)
MissilePoints = {Vector(-22, -7, 7), Vector(-22, 7, 7), Vector(-24, -7, 6.5), Vector(-24, 7, 6.5)}   -- where each leaves the hull, meters

-- ============================================================
-- 7. LOOKS AND SOUND
-- ============================================================
TracerColor = Color(255, 190, 90)
TracerLength = 8                  -- meters
TracerWidth = 24                  -- units
FlashSize = 220                   -- units
ImpactSize = 380                  -- units
SmokeTime = 2.5                   -- seconds the smoke at a hit hangs around
EngineVolume = 0.5
EnginePitchMin = 0.5              -- hum pitch standing still
EnginePitchMax = 1.0              -- hum pitch at top speed
Hum2Volume = 0.6                  -- the second, lower hum
ShotVolume = 1.0
LaunchVolume = 1.0
HitVolume = 1.0
SoundRange = 9000                 -- units

-- ============================================================
-- 8. CAMERA, TARGETING AND HUD
-- ============================================================
CamHeight = 260                   -- units above the ship that the middle of the screen looks past
CamDist = 900                     -- units behind that point when you sit down
CamMin = 400                      -- closest the wheel zooms in
CamMax = 2200                     -- furthest the wheel zooms out
CamStep = 120                     -- units per wheel notch
SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- turns the guns' following of the locked target off and on, the lock stays
CycleNPCs = false                 -- true makes the cycle key include NPCs
MarkAssist = 30                   -- units, the width of the box that catches a small or moving prop near the crosshair when you middle click, 0 for a thin line only
LeadTarget = true                 -- the guns aim ahead of a locked prop that moves, and above it to make up for the shell dropping
ShowKeys = true                   -- the list of controls at the top left while driving
ShowHud = true

-- ============================================================
-- TEST CODE (changes on top of the downloaded code, empty when everything is in the repo)
-- ============================================================
CodePatches = {
}

