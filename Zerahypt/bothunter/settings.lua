--@name Zerahypt Bothunter
--@author Zeke
--@shared
-- TLF ER-BHc1 "Bothunter" from Zerahypt, built on an ACF-3 baseplate (type: Aircraft).
-- Controls: sit in the baseplate seat. W/S drive, A/D turn, mouse aims the turret, left click fires, R reloads.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. HOVER
--  3. DRIVING
--  4. TURRET AND GUN
--  5. SOUND
--  6. LIGHTS AND HUD
--  7. SETUP HELP
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 39.37                     -- units per game meter. Changes the size of the body, hover height and speeds together
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
HideWhileDriven = true            -- the baseplate, seat and ACF parts turn invisible while someone is driving

-- ============================================================
-- 2. HOVER
-- ============================================================
HoverHeight = 4                   -- meters from the ground to the middle of the body (the game rides at about 4)
HoverStrength = 12                -- how hard it springs back to that height
HoverDamp = 6                     -- how much it resists bouncing, bigger is stiffer
HoverReach = 10                   -- meters below the body where the hover still finds ground. Higher than this it falls
HoverLift = 2                     -- the most extra lift it can give, in gravities
HoverBob = 0.05                   -- meters of gentle bobbing, 0 for none
MaxFall = 12                      -- meters per second it is allowed to fall at (the Aircraft baseplate blows up on hard hits)
HoverOverWater = true
HoverWhenEmpty = true             -- stays floating after you get out (it never lifts before someone has sat in it)
GroundTilt = true                 -- the body follows slopes
MaxTilt = 25                      -- degrees
Uprighting = 4                    -- how quickly it levels itself

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 70                  -- keep under about 90, the Aircraft baseplate explodes on hits over 1000 units per second
ReverseFrac = 0.5                 -- top reverse speed as a share of top speed
Accel = 6                         -- meters per second squared (the game's drive force)
Brake = 9
CoastDrag = 0.5                   -- how fast it slows with no keys held
SideGrip = 4                      -- how strongly it resists sliding sideways (the game uses heavy side drag)
TurnRate = 90                     -- degrees per second
TurnResponse = 8                  -- how quickly turning and tilting react
BankDegrees = 8                   -- lean into turns

-- ============================================================
-- 4. TURRET AND GUN
-- You place the ACF turret ring, vertical drive, gun, ammo and crew yourself. The chip finds and runs them.
-- ============================================================
TurretPivot = Vector(0, 0, 0.87)  -- where the turret ring sits, meters from the middle of the body
GunPivot = Vector(0, 0, 0.312)    -- where the gun hinges, meters above the ring
MuzzleLength = 2.5                -- meters from the hinge to the end of the barrel
AimDistance = 40000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK
ReloadKey = IN_KEY.RELOAD

-- ============================================================
-- 5. SOUND
-- ============================================================
EngineVolume = 0.7
EnginePitchMin = 0.5              -- pitch standing still (game value)
EnginePitchMax = 1.0              -- pitch at top speed (game value)
WarningSound = true               -- the attack warning plays when you open fire after a quiet spell
WarningVolume = 1.0
WarningQuiet = 15                 -- seconds without firing before it plays again
SoundRange = 3000                 -- units

-- ============================================================
-- 6. LIGHTS AND HUD
-- ============================================================
Lights = true
LightBrightness = 1.0
ShowHud = true

-- ============================================================
-- 7. SETUP HELP
-- ============================================================
ShowGuides = true                 -- blue markers (only you see them) where the ring, vertical drive and gun go
BaseSearch = 500                  -- units around the chip it looks for your baseplate if it is not welded to it
RequireAircraft = true            -- leave on. ACF disables a vehicle that a chip pushes unless the baseplate type is Aircraft

CodePatches = {}
