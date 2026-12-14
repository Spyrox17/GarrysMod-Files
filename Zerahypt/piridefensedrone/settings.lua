-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. HOVER AND DRIVING
--  3. GUNS
--  4. SOUND AND KEYS
--  5. CAMERA AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 80                        -- units per game meter. Changes the size of the drone, speeds and hover height together
ModelOffset = Vector(0, 0, 0)     -- moves the drone on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
SpawnYaw = 90                     -- the compass way the nose points when it spawns, whichever way the chip or you face. 90 is north, 0 east, 180 south, 270 west
DroneMass = 150
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
SeatVisible = true                -- the empty seat shows faintly inside the drone so it can be found. It is invisible while someone sits in it
SeatAlpha = 64                    -- how visible the empty seat is, 0 to 255 (64 is about 25 percent)

-- ============================================================
-- 2. HOVER AND DRIVING
-- ============================================================
HoverHeight = 2                   -- meters from the ground to the middle of the drone while driving
ParkHeight = 0.5                  -- height it settles to when nobody is in it, low enough to reach the seat
HoverStrength = 8                 -- how hard it springs back to that height
HoverDamp = 4                     -- how much it resists bouncing, bigger is stiffer
HoverReach = 10                   -- meters below it where the hover still finds ground. Higher than this it falls
HoverLift = 2                     -- the most extra lift it can give, in gravities
HoverBob = 0.5                    -- meters of gentle bobbing while flying, 0 for none
ParkBob = 0.03                    -- meters of bobbing while parked, 0 for none
FlightMode = true                 -- true: it flies. It holds the height it is at, with or without ground under it, and the hover only keeps it from sinking into the ground. false: the old hover that falls once the ground is out of reach
ClimbSpeed = 15                   -- meters per second straight up or down at full climb
ClimbKeyUp = IN_KEY.SPEED         -- hold to climb (Shift)
ClimbKeyDown = IN_KEY.DUCK        -- hold to sink (Ctrl)
LookClimb = true                  -- while you hold W, looking up climbs and looking down dives, so you fly where you look
LookClimbAngle = 25               -- degrees of looking up or down that give the full climb speed
LookDeadzone = 6                  -- degrees above or below level that do nothing, so looking about does not move it
LandSpeed = 10                    -- meters per second it sinks at when nobody is in it and the ground is out of reach, until it settles to the park height
MaxFall = 24                      -- meters per second it is allowed to fall at
HoverOverWater = true
GroundTilt = true                 -- when parked it follows slopes
MaxTilt = 25                      -- degrees
MaxSpeedKph = 80
ReverseFrac = 0.4                 -- top reverse speed as a share of top speed
StrafeSpeed = 20                  -- meters per second sideways
Accel = 10                        -- meters per second squared
Brake = 12
CoastDrag = 0.5                   -- how fast it slows with no keys held
SideGrip = 1.5                    -- how strongly it resists sliding sideways
AimDistance = 40000               -- units the aim trace reaches
MaxPitch = 35                     -- most the model tips up or down toward where you aim, degrees
PitchSpeed = 8                    -- how quickly it tips
BankDegrees = 16                  -- lean into sideways movement
PitchSign = 1                     -- flips the nose up and down direction if it pitches the wrong way
TurnGain = 3                      -- how hard it turns toward where you look
MaxTurnRate = 220                 -- degrees per second
TurnResponse = 10                 -- how quickly turning reacts
CrashSpeed = 25                   -- meters per second of sudden speed loss that counts as a crash

-- ============================================================
-- 3. GUNS
-- ============================================================
-- the game's drone has two guns that take turns, the right one first. It has no missiles
MuzzlePoint = Vector(0.5, 0, -0.123)  -- the middle between the two guns, meters from the middle of the body: forward, left, up
MuzzleSide = 0.355                -- meters each gun sits to the left and right of that point
ReloadTime = 0.16                 -- seconds between shots, each from the other gun (the game's drone fires a pair every 0.32 seconds)
ShellSpeed = 1500                 -- meters per second (the game's shot)
ShellLife = 2                     -- seconds before a shot that hit nothing disappears
GunSpread = 0                     -- degrees
DirectDamage = 8                  -- to the thing the shot hits (the game's shot)
BlastDamage = 0                   -- explosion around a hit, 0 for none
BlastRadius = 1                   -- meters

-- how it looks
TracerColor = Color(120, 230, 255)
TracerLength = 6                  -- meters
TracerWidth = 10                  -- units
FlashSize = 70                    -- units
ImpactSize = 200                  -- units

-- ============================================================
-- 4. SOUND AND KEYS
-- ============================================================
EngineVolume = 0.7                -- the engine hum
EnginePitchMin = 0.8              -- pitch standing still
EnginePitchMax = 1.3              -- pitch at top speed
ShotVolume = 1.0
HitVolume = 1.0
CrashSound = true                 -- the game's damaged sound plays on a hard crash
CrashVolume = 1.0
WarningVolume = 2.0               -- volume of the number key sounds
SoundRange = 3000                 -- units
AlarmKey1 = KEY.KEY1              -- the target detected sound
AlarmKey2 = KEY.KEY2              -- the attacking sound
AlarmKey3 = KEY.KEY3              -- the zap sound
SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- turns the drone's following of the locked target off and on, the lock stays
CycleNPCs = false                 -- true makes the cycle key include NPCs
AimAssist = 3                     -- degrees: clicking within this angle of a player (or an NPC if CycleNPCs is on) locks onto them, so you do not have to hit them exactly. It is an angle, so the click area stays the same size on screen however far away they are. 0 turns it off
MarkAssist = 30                   -- units, a box this size round the middle-click line, so a small or fast prop is easier to catch. 0 for a thin line
LeadTarget = true                 -- the guns aim ahead of a locked prop that moves. The shot drop is always allowed for
ShowKeys = true                   -- the list of controls at the top left while driving

-- ============================================================
-- 5. CAMERA AND HUD
-- ============================================================
CamHeight = 60                    -- units above the drone that the middle of the screen looks past
CamDist = 250                     -- units behind that point when you sit down
CamMin = 120                      -- closest the wheel zooms in
CamMax = 500                      -- furthest the wheel zooms out
CamStep = 40                      -- units per wheel notch
ShowHud = true
ShowDebug = false                 -- prints the view and body angles once a second while driving
