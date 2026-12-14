-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. HOVER AND FLIGHT
--  3. DRIVING
--  4. TURRET AND GUN
--  5. SOUND
--  6. LIGHTS AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 45                     -- units per game meter. Changes the size of the body, hover height and speeds together
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate

-- ============================================================
-- 2. HOVER AND FLIGHT
-- ============================================================
HoverHeight = 4                   -- meters from the ground to the middle of the body (the game rides at about 4)
PlateCollision = false            -- false: the invisible plate and seat do not collide with the world or props. true: they collide normally
LowKey = KEY.I                    -- switches between the normal hover height and the low one, for going under things
LowHeight = 1                     -- meters from the ground to the middle of the body in low mode
LowCamHeight = 60                 -- units above the vehicle that the camera sits in low mode, just above the turret
ParkHeight = 1                  -- height it settles to when nobody is in it, low enough to reach the seat
HoverStrength = 8                -- how hard it springs back to that height
HoverDamp = 4                     -- how much it resists bouncing, bigger is stiffer
HoverReach = 10                   -- meters below the body where the hover still finds ground. Higher than this it falls
HoverLift = 2                     -- the most extra lift it can give, in gravities
HoverBob = 0.1                   -- meters of gentle bobbing, 0 for none
MaxFall = 24                      -- meters per second it is allowed to fall at
HoverOverWater = true
GroundTilt = true                 -- the body follows slopes
MaxTilt = 25                      -- degrees
Uprighting = 3                    -- how quickly it levels itself

-- flight (press the flight key to switch between hover and flight while driving)
FlightKey = KEY.O                 -- switches between hover and flight. In flight it holds the height it is at, with or without ground under it, and the hover only keeps it from sinking into the ground
StartFlying = false               -- true: it starts in flight every time someone sits down
ClimbSpeed = 15                   -- meters per second straight up or down at full climb
ClimbKeyUp = IN_KEY.SPEED         -- hold to climb (Shift)
ClimbKeyDown = IN_KEY.DUCK        -- hold to sink (Ctrl)
LookClimb = true                  -- in flight, while you hold W, aiming up climbs and aiming down dives. false for the climb keys only
LookClimbAngle = 25               -- degrees of aiming up or down that give the full climb speed
LookDeadzone = 6                  -- degrees above or below level that do nothing, so aiming about does not move it
LandSpeed = 10                    -- meters per second it sinks at when nobody is in it and the ground is out of reach, until it is in hover range

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 130
ReverseFrac = 0.2                 -- top reverse speed as a share of top speed
Accel = 8                         -- meters per second squared (the game's drive force)
Brake = 8
CoastDrag = 0.2                   -- how fast it slows with no keys held
SideGrip = 1.5                      -- how strongly it resists sliding sideways (the game uses heavy side drag)
TurnRate = 80                     -- degrees per second
TurnResponse = 8                  -- how quickly turning and tilting react
BankDegrees = 8                   -- lean into turns

-- ============================================================
-- 4. TURRET AND GUN
-- ============================================================
TurretPivot = Vector(0, 0, 0.87)  -- where the turret sits, meters from the middle of the body
GunPivot = Vector(0, 0, 0.312)    -- where the gun hinges, meters above the turret
MuzzleLength = 2.5                -- meters from the hinge to the end of the barrel
TurretSpeed = 120                 -- degrees per second
GunUp = 45                        -- highest the gun points, degrees
GunDown = 10                      -- lowest the gun points, degrees
AimDistance = 40000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK

-- the shell (numbers from the game's Bothunter gun)
ReloadTime = 2.35                 -- seconds between shots
ShellSpeed = 675                  -- meters per second
ShellLife = 4                     -- seconds before a shell that hit nothing disappears
ShellGravity = 0                  -- meters per second squared, the game's shell flies flat
GunSpread = 0                     -- degrees
DirectDamage = 100                -- to the thing the shell hits, 100 is Starfall's default limit
BlastDamage = 60                  -- the explosion around the hit
BlastRadius = 2                   -- meters
Recoil = 80                       -- units per second the vehicle is pushed back by each shot, 0 for none

-- how it looks and sounds
TracerColor = Color(255, 155, 118)
TracerLength = 8                  -- meters
TracerWidth = 14                  -- units
FlashSize = 140                   -- units
ImpactSize = 260                  -- units
SmokeTime = 2.5                   -- seconds the smoke at a hit hangs around
ShotVolume = 1.0
HitVolume = 1.0

-- camera while driving, the scroll wheel zooms it
CamHeight = 200                   -- units above the vehicle that the middle of the screen looks past
CamDist = 300                     -- units behind that point when you sit down
CamMin = 200                      -- closest the wheel zooms in
CamMax = 500                     -- furthest the wheel zooms out
CamStep = 50                      -- units per wheel notch

-- ============================================================
-- 5. SOUND
-- ============================================================
EngineVolume = 0.7
EnginePitchMin = 0.5              -- pitch standing still (game value)
EnginePitchMax = 1.0              -- pitch at top speed (game value)
WarningSound = false              -- the game's alarm when it spots a player or NPC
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
SoundRange = 3000                 -- units

-- ============================================================
-- 6. LIGHTS AND HUD
-- ============================================================
Lights = true
LightBrightness = 1.0
ShowHud = true
