-- Slavuic Snositor Physics (Slavoico SSImG-80) from Zerahypt, a test bed for wheel physics. Place the chip and it builds its own base and seat on top of itself.
-- Controls: press E on the driver's seat in the cab. W/S drive, A/D steer, Space brake. Scroll all the way in for the cabin, back out to follow the truck.

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. RIDE HEIGHT
--  3. DRIVING
--  4. CAMERA
--  5. SOUND AND MUSIC
--  6. KEYS AND HUD
--  7. WHEEL PHYSICS
--  8. SUSPENSION
--  9. ENGINE
-- 10. DOWNFORCE
-- 11. CORNERING GRIP
-- 12. LAUNCHER AND ROCKETS
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 28                        -- units per game meter. Changes the size of the body only, speed does not depend on it
SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
ModelOffset = Vector(0, 0, 0)     -- moves the body on the baseplate, in meters: forward, left, up
SpawnYaw = 90                     -- the compass way the nose points when it spawns, whichever way the chip or you face. 90 is north, 0 east, 180 south, 270 west
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
SeatPos = Vector(-0.15, 0.65, 0.55) -- the driver's seat, meters: forward, left, up. Raise or lower it to fit your playermodel
GunnerPos = Vector(-0.15, -0.65, 0.55) -- the passenger seat beside the driver
SeatWait = 5                      -- seats appear once everyone has the model, or this many seconds after you do. Short for testing, others may not have the model yet
LoadSlice = 6                     -- milliseconds of work the model build does each tick, raise it to load faster. Capped at half the processing limit
LoadSpeed = 1.0                   -- share of the processing limit used to build the model, lower is slower and safer. The code never goes above 0.85 so the chip can't be killed by the limit
PartPause = 0                  -- seconds of rest after each model part
GlassAlpha = 120                   -- how dark the windows are, 0 clear to 255 solid

-- ============================================================
-- 2. RIDE HEIGHT
-- ============================================================
RideHeight = 0                    -- meters to lift (+) or sink (-) the whole truck

-- ============================================================
-- 3. DRIVING
-- ============================================================
MaxSpeedKph = 115                 -- real kph, the same on any Scale (the speedometer shows the same number)
ReverseFrac = 0.3                 -- top reverse speed as a share of top speed
Accel = 4                         -- real meters per second squared, the same on any Scale
Brake = 25                        -- real meters per second squared the Space brake asks of the wheels. The tyres can only give about 10 on dry ground, so this just makes sure the wheels are braked as hard as they can be
BrakeSlipKph = 12                 -- the brake lets a wheel turn this many kph slower than the ground moves under it, so the tyres can work at their grip limit. Higher locks the wheels more
CoastBrake = 2                    -- real meters per second squared of engine braking when you let go of W and S, so the truck slows down by itself. 0 lets it roll freely
MaxSteer = 32                     -- degrees the front wheels turn
SteerSpeed = 70                   -- degrees per second the front wheels move
SteerWheelTurns = 6               -- how many times further the steering wheel turns than the road wheels

-- ============================================================
-- 4. CAMERA
-- ============================================================
CabEye = Vector(-0.15, 0.65, 1.75) -- where your eyes are in the cabin, meters: forward, left, up
CabFov = 90                       -- field of view in the cabin
CamHeight = 150                   -- units above the truck that the outside view looks past
CamDist = 550                     -- units behind that point when you sit down
CamMin = 300                      -- closest outside, one more notch goes into the cabin
CamMax = 500                     -- furthest outside, as far back as it goes
CamStep = 50                      -- units per wheel notch

-- ============================================================
-- 5. SOUND AND MUSIC
-- ============================================================
RadioVolume = 1.0                 -- radio version (key 2) heard in the cabin
RadioOutsideVolume = 1.5          -- radio version heard from outside
MusicVolume = 0.6                 -- remaster (key 3) heard in the cabin
MusicOutsideVolume = 1.5          -- remaster heard from outside
MusicRange = 2500                 -- units the song carries outside
RadioKey = KEY.KEY2               -- the radio version, plays when you first get in. Press again to turn it off
MusicKey = KEY.KEY3               -- the remaster, press again to turn it off
EngineVolume = 0.8                -- engine, wheel and bump sounds
GroundVolume = 0.15                -- the rumble that rises with speed
ShotVolume = 1.0
HitVolume = 1.0
HornVolume = 1.0
SoundRange = 4000                 -- units

-- ============================================================
-- 6. KEYS AND HUD
-- ============================================================
HornKey = KEY.KEY1
SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- turns the guns' following of the locked target off and on, the lock stays
MarkAssist = 30                   -- units, a box this size round the middle-click line, so a small or fast prop is easier to catch. 0 for a thin line
LeadTarget = true                 -- the guns aim ahead of a locked prop that moves. The shot drop is always allowed for
CycleNPCs = false                 -- true makes the cycle key include NPCs
CrawlKey = KEY.P                  -- toggles crawl mode (section 9) while driving. Change the P in the key list at the top left too if you change this
ShowKeys = true                   -- the list of controls at the top left while driving
ShowHud = true
Debug = false                      -- prints what the wheels are doing to the console so it can be pasted to Claude
DebugRate = 2                     -- seconds between the live lines while driving

-- ============================================================
-- 7. WHEEL PHYSICS
-- ============================================================
WheelModel = "models/sprops/trans/wheel_b/t_wheel45.mdl"
WheelMass = 150                   -- each wheel
BodyMass = 1500                   -- the baseplate the body rides on
WheelSphere = true                -- like the Make Spherical tool: each wheel's collision becomes a ball, so it rolls smoothly
WheelRadius = 0                   -- radius of that ball in game units, 0 uses the size of the wheel prop
-- Grip. The ground's friction and the wheel's friction are multiplied together, and the wheel's comes from its physics material, so the material is the real grip setting.
-- Names from the game's list: "rubber" (grippy), "rock", "concrete", "metal", "plastic", "wood", "gmod_ice" (slides), "gmod_silent". "" keeps the wheel prop's own.
FrontMaterial = "rubber"
RearMaterial = "rubber"
SurfaceDetect = true              -- look under each wheel for what it is driving on
SurfaceRate = 0.25                -- seconds between those looks
-- how much of its pulling and braking force a wheel keeps on each surface, 1 is full. The console line shows each wheel's surface name, use those names here. "default" is anything not listed.
SurfaceGrip = { concrete = 1, tile = 1, metal = 0.9, plastic = 0.8, wood = 0.8, dirt = 0.7, grass = 0.6, sand = 0.5, snow = 0.35, default = 0.8 }
-- optional: swap the wheel's physics material on a surface, for example { snow = "gmod_ice" }. The ground's own friction is already multiplied in, so this is only for extra effect.
SurfaceMaterial = {}
FrontGrip = 1                     -- extra friction multiplier on top of the material, 1 is none. The game only honors this on some entities, so check the "grip" line in the console
RearGrip = 1
DriveForce = 1                    -- multiplies how hard the wheels are turned, the same on any Scale
ShowWheelProps = false            -- true shows the real wheel props instead of hiding them under the body's wheels
KnuckleModel = "models/hunter/plates/plate05x05.mdl" -- the small hidden part each front wheel swivels on
KnuckleMass = 100                 -- near the wheel's weight, a part much lighter than what it joins lets the hinge stretch
SteerRecover = 400                -- degrees per second a swivel may be pulled back when terrain has forced it far off the steering angle, so stuck wheels straighten out quickly
SteerRecoverFrom = 12             -- how many degrees off the steering angle a swivel must be before the faster pull-back applies
SteerGain = 8                     -- how hard the front wheels chase the steering angle, bigger snaps to it faster
DiffSteer = 0                     -- also steer with the wheel speeds: share of speed taken from the inside wheels and given to the outside ones. 0 is off
SpinTurn = 0                      -- turning on the spot with the wheel speeds: share of top speed, one side forward and one back. 0 is off
-- ============================================================
-- 8. SUSPENSION
-- ============================================================
-- Each wheel hangs on a swing arm. The arm is hinged to the baseplate sideways, a bit toward the middle of the truck, so the wheel rises and falls on a short arc.
-- A spring and a damper, worked out in the code from the numbers below, push the arm back to its spawn height.
Suspension = true                 -- false bolts the wheels straight to the baseplate, as before
SuspFreq = 1.5                    -- how stiff the springs are, as a bounce speed in cycles per second. Higher is stiffer, 1 is floaty, 4 is firm
SuspDamping = 0.5                 -- how fast bounces die out. 0 bounces forever, 0.3 is soft, 0.7 is firm, 1 does not bounce at all
SuspArm = 40                      -- length of each swing arm in game units. Longer arms keep the wheel more upright as it moves
TravelUp = 10                     -- how far a wheel can rise into the body from its ride height, in game units. Ride height is where the truck settles under its own weight
TravelDown = 10                   -- how far it can drop below it
SuspHold = 0.6                    -- seconds the suspension, steering and drive stay off after a physgun lets go of any part. While held, and for this long after, the arms, swivels and wheels are put back in place on the baseplate every tick. 0 turns this off
SuspRecover = 0                   -- if an arm ever ends up this many game units from where it belongs (a broken hinge, a hard crash) it is put back and the wheels stop colliding for a moment. 0 turns this off, so a crash does nothing special. Picking the truck up with the physgun always does the recovery, whatever this is
SuspStop = 20                     -- how hard the end stops push back at either end of that travel, in spring strengths

-- ============================================================
-- 9. ENGINE
-- ============================================================
-- How hard the engine pulls. All in real units, the same on any Scale. The pull is worked out each tick as the smaller of two limits:
-- launch pull (Accel x EngineTorque, plus the hill help) and what the power allows at the current speed, EnginePower divided by weight and speed.
-- The truck weighs BodyMass plus four wheels, taken as kilograms.
EngineTorque = 1.5                -- multiplies Accel (section 3). 2 pulls twice as hard from a standstill
EnginePower = 250                 -- kilowatts. Pull stops growing with speed here, so this mostly sets how fast it gets to top speed. 0 turns the limit off
CrawlTorque = 4                   -- crawl mode multiplies the pull by this. Higher grinds over rocks and up steeper slopes
CrawlMaterial = "jeeptire"        -- wheel material while crawling, like softer low pressure tyres. Normal driving uses FrontMaterial and RearMaterial (section 7). Try "rubbertire" or "rubber" if it does not grip better
SlipLimitKph = 4                  -- traction control: a wheel may turn at most this many kph faster or slower than the ground moves under it. Stops wheelspin and brake lock-up, which leave the tyre no grip for cornering. 0 turns it off
CrawlSlipKph = 12                 -- the same limit while in crawl mode, higher so the wheels can dig in
CrawlSpeedKph = 12                -- top speed in crawl mode, in real kph
HillClimb = 1.0                   -- extra pull on a slope, as a share of what gravity takes back. 1 holds the flat-ground pull on any hill, 0 gives no help

-- ============================================================
-- 10. DOWNFORCE
-- ============================================================
Downforce = 0.6                   -- how hard the air presses the body down at DownforceKph, as a share of the truck's weight. It grows with the square of speed, like a real wing, and always acts straight down through the body, never along the way it is heading. 0 turns it off
DownforceKph = 100                -- the speed that Downforce is measured at

-- ============================================================
-- 11. CORNERING GRIP
-- ============================================================
-- A tyre model on top of the wheel material. Each wheel on the ground gets a sideways force that fights the wheel sliding across its own heading. The size comes from a Pacejka curve of the slip angle, times the weight on that wheel, times the surface grip (SurfaceGrip, section 7). It only ever acts across the wheel, never along it, so drive and braking stay pure wheel spin. Idea taken from the tyre sim by [C17] Red Fox.
CornerGrip = 1.0                  -- peak sideways grip as a share of the weight on the wheel, added to what the wheel material already gives. 0 turns it off
TireB = 10                        -- stiffness: how fast sideways grip builds as the wheel starts to slide. Higher bites sooner
TireC = 1.35                      -- shape: higher gives a sharper peak, lower a flatter plateau
TireE = 0.1                       -- curvature after the peak: how suddenly grip drops when the wheel is sliding hard
CornerRelax = 0.5                 -- the most of the sideways speed one tick may remove. Lower is gentler, 1 stops the slide in one tick
CornerLowSpeedKph = 3             -- below about this speed the slip angle is softened, so a parked or crawling truck does not shake
CornerLoadMax = 3                 -- the weight on one wheel counts at most this many times its parked weight
CornerRollCenter = 1.0            -- the height the cornering force pushes the truck at, as a share of the way from the wheel centre up to the truck's centre of mass. 1 is level with the centre of mass, so the tyres cannot roll it over. Lower lets it lean outward more, over 1 leans it inward
CornerReach = 6                   -- how far below the wheel, in game units, the ground can be and still give grip

-- ============================================================
-- 12. LAUNCHER AND ROCKETS
-- ============================================================
TurretSpeed = 45                  -- degrees per second
GunUp = 55                        -- highest the launcher points, degrees
GunDown = 8                       -- lowest the launcher points, degrees
AimDistance = 80000               -- units the aim trace reaches
FireKey = IN_KEY.ATTACK
FireInterval = 0.25               -- seconds between rockets while the button is held
ReloadTime = 10                   -- seconds to reload all 12 tubes
RocketSpeed = 120                 -- meters per second
RocketGravity = 9.81              -- meters per second squared the rocket drops by
RocketLife = 20                   -- seconds before a rocket that hit nothing disappears
RocketSpread = 0.8                -- degrees of scatter
DirectDamage = 100                -- to the thing the rocket hits, 100 is Starfall's default limit
BlastDamage = 100                 -- the explosion around the hit
BlastRadius = 7                   -- meters
Recoil = 0                        -- kickback on the truck from each rocket. Left at 0 so nothing but the wheels pushes the truck along. Above 0 pushes it back along the shot
CabBlock = true                   -- false lets it fire through the cab
CabBlockSide = 35                 -- degrees either side of straight ahead that are blocked
CabBlockHeight = 22               -- degrees up the launcher has to tilt to fire over the cab
TracerColor = Color(255, 175, 90)
TracerLength = 4                  -- meters of flame behind a rocket
TracerWidth = 30                  -- units
TrailTime = 1.6                   -- seconds the smoke trail hangs
FlashSize = 200                   -- units
ImpactSize = 520                  -- units
SmokeTime = 2                     -- seconds the smoke hangs around
MaxEffects = 30                   -- most smoke and flashes at once, lower it if the chip runs out of processing
