--@name ZerahyptLoader-Battledrone
--@author Zeke
--@shared
-- MevNav Battledrone from Zerahypt. Place the chip and it builds its own base and seat in front of you. No AI yet, you fly it.
-- Controls: press E on the seat in the middle of the drone. W/S forward and back, A/D strafe, Space up, Ctrl down, mouse aims, left click plasma gun, right click missile.
-- Number keys 1 to 3 play the detection and warning sounds.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. FLIGHT
--  3. GUN AND MISSILES
--  4. SOUND AND KEYS
--  5. CAMERA AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 60                        -- units per game meter. Changes the size of the drone, speeds and hover height together
ModelOffset = Vector(0, 0, 0)     -- moves the drone on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
DroneMass = 150
SeatVisible = true                -- the seat sits inside the drone where the driver would be

-- ============================================================
-- 2. FLIGHT
-- ============================================================
MaxSpeedKph = 150                 -- top speed going forward
ReverseFrac = 0.4                 -- top reverse speed as a share of top speed
StrafeSpeed = 20                  -- meters per second sideways
ClimbSpeed = 15                   -- meters per second up and down
Accel = 25                        -- meters per second squared
CoastDrag = 1.5                   -- how fast it slows with no keys held
MaxPitch = 70                     -- most the nose tips up or down, degrees
BankDegrees = 20                  -- lean into sideways movement
TurnGain = 3                      -- how hard it turns toward where you look
MaxTurnRate = 220                 -- degrees per second
TurnResponse = 8                  -- how quickly turning reacts
CrashSpeed = 25                   -- meters per second of sudden speed loss that counts as a crash
HoverOverWater = true
ParkHeight = 1                    -- height it settles to when nobody is in it, low enough to reach the seat
HoverStrength = 8
HoverDamp = 4
HoverReach = 10                   -- meters below it where the parked hover still finds ground

-- ============================================================
-- 3. GUN AND MISSILES
-- ============================================================
MuzzlePoint = Vector(0.75, 0, 0.067)  -- where the plasma gun fires from, meters from the middle of the body
ReloadTime = 0.2                  -- seconds between plasma shots (the game's gun)
ShellSpeed = 1200                 -- meters per second
ShellLife = 2                     -- seconds before a shot that hit nothing disappears
GunSpread = 0                     -- degrees
DirectDamage = 6                  -- to the thing the shot hits
BlastDamage = 0                   -- explosion around a plasma hit, 0 for none
BlastRadius = 1                   -- meters

MissileCount = 4                  -- missiles loaded, fired from the four racks in turn
MissileDelay = 0.5                -- seconds between missiles
MissileRegen = 30                 -- seconds for a used missile to come back
MissileStart = 5                  -- meters per second when it leaves the rack
MissileSpeed = 120                -- meters per second at full speed
MissileAccel = 60                 -- meters per second squared
MissileLife = 10                  -- seconds before a missile that hit nothing disappears
MissileDamage = 100
MissileBlast = 80
MissileRadius = 4                 -- meters

-- how it looks
TracerColor = Color(110, 255, 160)
TracerLength = 6                  -- meters
TracerWidth = 10                  -- units
FlashSize = 90                    -- units
ImpactSize = 200                  -- units
SmokeTime = 2.5                   -- seconds the smoke at a missile hit hangs around

-- ============================================================
-- 4. SOUND AND KEYS
-- ============================================================
EngineVolume = 0.7                -- the engine hum
EnginePitchMin = 0.8              -- pitch standing still
EnginePitchMax = 1.3              -- pitch at top speed
ShotVolume = 1.0
LaunchVolume = 1.0
HitVolume = 1.0
CrashSound = true                 -- the game's damaged sound plays on a hard crash
CrashVolume = 1.0
WarningVolume = 1.0               -- volume of the number key sounds
SoundRange = 3000                 -- units
AlarmKey1 = KEY.KEY1              -- Warning Spot, the target detected sound
AlarmKey2 = KEY.KEY2              -- Warning Engage, the attacking sound
AlarmKey3 = KEY.KEY3              -- Warning Dismiss, the not a threat sound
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
