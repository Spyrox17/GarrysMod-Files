-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. ROTOR AND LEGS
--  3. FLIGHT
--  4. EYE AND GUN
--  5. AI
--  6. SOUND AND KEYS
--  7. CAMERA AND HUD
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- ============================================================
Scale = 20                        -- units per game meter. Changes the size of the whole vehicle, its speeds and its heights together. The model is about 22 meters tall with its legs down
ModelOffset = Vector(0, 0, 2.9)   -- moves the model on the baseplate, in meters: forward, left, up. 2.9 up puts the bottom of the rotor on the baseplate, so it rests on the ground when landed
FrontYaw = 0                      -- turn this by 90 or 180 if the nose points the wrong way on your baseplate
ArmShift = 1.2                     -- meters the arms are moved in towards the body. The arms start 1.19 m off the side of the body, so 1.2 makes them touch. Raise it to push them in further, 0 for the original gap
SpawnYaw = 90                     -- the compass way the nose points when it spawns, whichever way the chip or you face. 90 is north, 0 east, 180 south, 270 west
SpawnInAir = true                 -- true: it spawns already hovering at FlyMinHeight above the chip, rotor at hover speed. It stays up until you tell it !Down
VehicleMass = 3000                -- kg of the whole vehicle. The rotor's lift is worked out from this, so it always holds this weight up at HoverRPM
SendRate = 30                     -- times per second the server tells the clients how the rotor and eye are and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server
SeatPoint = Vector(0, 0, 0.1)     -- where the seat sits inside the hull, meters from the middle of the body: forward, left, up
SeatVisible = true                -- the empty seat shows faintly inside the hull so it can be found. It is invisible while someone sits in it
SeatAlpha = 64                    -- how visible the empty seat is, 0 to 255 (64 is about 25 percent)

-- ============================================================
-- 2. ROTOR AND LEGS
-- ============================================================
-- The two legs hang off the rotor underneath. Each is a chain of segments (the game's three leg parts: a root piece, middle pieces and a tip).
-- They are simulated for real: the spinning flings them outward, gravity and the stance spring pull them down, and the air lift on them is what lifts the vehicle.
HoverRPM = 35                     -- rotor speed in revolutions per minute at which the lift equals the weight with the legs flared out
MaxRPMFrac = 1.5                  -- top rotor speed as a share of HoverRPM
LegMid = 5                        -- number of middle leg pieces between the root piece and the tip. More pieces bend smoother but cost more. Keep the total length (root + pieces + tip) the same by shrinking LegMidLen
LegRoot = 2.629                   -- meters from the root hinge to the next hinge
LegMidLen = 2.312                -- meters of each middle piece
LegTip = 2.289                    -- meters of the tip piece
LegMass = 300                     -- kg of ONE leg, spread along its length. Heavier legs droop more at low speed and need more engine to spin up
HubRadius = 1.0                   -- meters out from the rotor axis to the root hinges
HubDrop = -1.0                    -- meters of the root hinges below the rotor's middle
RotorPoint = Vector(0, 0, -1.536) -- where the rotor's middle is, meters from the middle of the body (the rotor is where the model's rotor sits)
LegStance = 35.6                  -- degrees from straight down that the legs are held at while the rotor is still (the game's standing pose)
LegMaxUpDeg = 5                  -- the most a leg can lift above level, so it can never fold up over the hub
LegDrag = 0.009                   -- how hard the still air drags on every joint. More makes the legs trail further behind the spin, like a streamer on a fan
LegMaxTrailDeg = 70               -- the most a leg can trail behind the spin, so it never wraps round the hub
LegRootElev = -80                 -- how the first leg piece is drawn, in degrees from level. -90 is straight down. The game's legs hang almost straight down from the hub
LegTipElev = -5                   -- how the last leg piece is drawn. 0 is level, so the tips trail out nearly flat
LegRootTrail = 15                 -- degrees the first piece is drawn behind the spin
LegTipTrail = 100                 -- degrees the last piece is drawn behind the spin. More makes the tips lag further behind
LegCurvePow = 1.4                 -- how the curve spreads along the leg. Higher keeps the legs straighter near the hub and curls the ends harder
LegSag = 1.8                      -- how much harder gravity pulls on the legs than on the body. More makes them hang lower while spinning
LegLiftFrac = 0.5                 -- how much of the rotor's lift acts on the legs themselves (the rest carries the vehicle). Less pushes the legs further down
LegWave = 6                       -- degrees of slow swaying that runs down each leg while it spins. 0 holds them perfectly still
LegWaveSpeed = 2.5                -- how fast that sway runs, in radians per second
LegDrawMid = 5                    -- how many leg pieces are drawn between the root piece and the tip. Only a look: the physics keeps LegMid joints
LegOverlap = 1.1                  -- how much longer than its joint each leg piece is drawn. A little over keeps the pieces touching on a bend
LegSpring = 8                     -- how strongly the root hinge holds the legs near the stance while spinning. Lower flares them out sooner
LegLock = 120                     -- extra hold at standstill that lets go as the rotor speeds up (a centrifugal latch)
LegLockRPM = 0.35                 -- share of HoverRPM at which the latch is fully open
LegStiff = 0.025                 -- how stiff each leg joint is, 0 floppy to 1 rigid
LegDamp = 3                       -- how much the air and the joints slow the legs' movement, per second
LegGroundDrag = 4                 -- how much a leg lying on the ground resists sliding, per second
LiftToDrag = 6                    -- how much of the legs' lift is lost as drag on the rotor. Lower makes the rotor harder to spin
HubInertiaFrac = 0.15             -- weight of the hub and rotor body against the legs' spinning weight
EnginePower = 3                   -- the most engine torque, as a multiple of what holding HoverRPM needs. Higher spins up faster
RotorBrake = 1.5                  -- the most braking torque, same units, used to slow the rotor
RotorGovernor = 6                 -- how hard the engine pushes toward the wanted speed
RotorFriction = 0.05              -- how fast the rotor loses speed on its own, per second
StrikeDrag = 0.2                  -- how hard a leg scraping the ground slows the rotor, per second
RotorFeedback = 0.6               -- how much extra the engine is asked for while the lift is short of what is wanted
BladeHit = true                   -- the spinning legs hit props and players they sweep through
BladeDamage = 60                  -- damage of a leg hit at hover speed, more when faster
BladeHitDelay = 0.4               -- seconds before the same leg can hurt the same thing again
JamLoss = 0.5                     -- share of the rotor speed lost when a leg slams into something solid

-- ============================================================
-- 3. FLIGHT
-- ============================================================
FlyMinHeight = 15.5                -- meters the middle of the body stays above the ground while flying. Keep it above the legs so they do not scrape
ClimbSpeed = 12                   -- meters per second straight up or down at full climb
ClimbKeyUp = IN_KEY.SPEED         -- hold to climb (Shift)
ClimbKeyDown = IN_KEY.DUCK        -- hold to sink (Ctrl)
LookClimb = false                 -- while you hold W, looking up climbs and looking down dives, so you fly where you look
LookClimbAngle = 25               -- degrees of looking up or down that give the full climb speed
LookDeadzone = 6                  -- degrees above or below level that do nothing, so looking about does not move it
HoverStrength = 1.2               -- how hard it works back to the height it is holding
HoverI = 0.8                      -- how it makes up a small steady height error
VertGain = 3                      -- how quickly it matches the wanted climb speed
VertAccelUp = 0.5                 -- the most upward acceleration it asks for, in gravities
VertAccelDown = 0.4               -- the most downward acceleration it asks for, in gravities
LandSpeed = 4                     -- meters per second it sinks at when landing
MaxFall = 30                      -- meters per second it is allowed to fall at
MaxSpeedKph = 100
ReverseFrac = 0.5                 -- top reverse speed as a share of top speed
StrafeSpeed = 18                  -- meters per second sideways
Accel = 7                         -- meters per second squared it asks for when speeding up
Brake = 9                         -- meters per second squared it asks for when slowing
AirDrag = 0.2                     -- how much the air slows the vehicle on its own, per second
MaxTiltDeg = 28                   -- the most the vehicle leans to move sideways or forward. The rotor's lift leans with it
TiltResponse = 5                  -- how quickly it leans to where the lift has to point
PitchSign = 1                     -- flips the lean direction if the vehicle leans the wrong way
TurnGain = 2.5                    -- how hard it turns toward where you look
MaxTurnRate = 90                  -- degrees per second
TurnResponse = 6                  -- how quickly turning reacts
AimDistance = 40000               -- units the aim trace reaches
CrashSpeed = 25                   -- meters per second of sudden speed loss that counts as a crash
HoverOverWater = true

-- ============================================================
-- 4. EYE AND GUN
-- ============================================================
-- the eye on top is the turret. It turns freely around and up and down within limits, and fires only once it has turned onto the aim
EyePoint = Vector(0, 0, 2.6)      -- the eye's middle, meters from the middle of the body
EyeBob = 0.12                     -- meters the eye floats up and down
EyeMuzzle = 1.2                   -- meters from the eye's middle to the front of its lens, where shots start
EyeTurnRate = 150                 -- degrees per second the eye turns
EyeUp = 80                        -- how far up the eye can look, degrees
EyeDown = 60                      -- how far down the eye can look, degrees
EyeFireTol = 5                    -- degrees the eye may be off the aim and still fire
ReloadTime = 0.5                  -- seconds between shots
ShellSpeed = 900                  -- meters per second
ShellLife = 3                     -- seconds before a shot that hit nothing disappears
GunSpread = 0                     -- degrees
DirectDamage = 30                 -- to the thing the shot hits
BlastDamage = 0                   -- explosion around a hit, 0 for none
BlastRadius = 2                   -- meters
TracerColor = Color(255, 150, 50)
TracerLength = 8                  -- meters
TracerWidth = 14                  -- units
FlashSize = 120                   -- units
ImpactSize = 300                  -- units

-- ============================================================
-- 5. AI
-- ============================================================
-- Chat commands: !Roam [N], !Invest [name], !InvestL [name], !Attack [name], !AttackF [name], !Chase [name], !ChaseL [name], !Low, !Down, !Stop, !Ignore [name], !Debug [topic]
-- The AI only works while nobody is in the seat. Sitting down switches it off, getting out leaves it idle.
AIOwnerOnly = true                -- only you can give it commands. false lets anyone
HideCommands = true               -- the chat line of a command is not shown to everyone
AIDefaultRoam = 6000              -- units from where it was told to roam that !Roam goes, when no number is given
AICruiseHeight = 15.5            -- meters above the ground it flies at when it moves on its own. The same as FlyMinHeight, so a command never makes it climb
AIPathfind = true                -- plans a route round walls and buildings at flight height instead of pushing into them. It never climbs over them
AIHullHalf = 7                    -- meters of clearance either side of the body and legs when checking a route is free
AIGiveUpTime = 8                  -- seconds without getting closer before it replans, drops a roam waypoint, or after three tries gives up on a target
AICruiseKph = 70
AIChaseTime = 30                  -- seconds !Chase follows for
AIChaseDist = 25                  -- meters behind the target it follows at
AIInvestDist = 25                 -- meters from the target it hovers at when investigating
AIWatchDist = 75                  -- meters from the target it hovers at for !InvestL
AIAttackDist = 66                 -- meters from the target it circles at while attacking
AIFireRange = 94                 -- meters the eye fires from
AILowTime = 60                    -- seconds !Low stays low and away
AILowHeight = 15.5                 -- meters above the ground that !Low hovers at
AISounds = true                   -- it plays its voice lines when it changes what it is doing
AISearchRadius = 600              -- units around the pointer that !Attack looks for something to attack
AIAutoInvest = true               -- while roaming it flies over to look at a player it sees
AIScanRange = 125                 -- meters it can spot a player from while roaming
AIIgnoreProps = true              -- !Attack on a prop only attacks players and NPCs, a prop is flown to instead

-- ============================================================
-- 6. SOUND AND KEYS
-- ============================================================
EngineVolume = 0.9                -- the rotor sound
EnginePitchMin = 0.5              -- pitch standing still
EnginePitchMax = 1.5              -- pitch at top rotor speed
ShotVolume = 1.0
HitVolume = 1.0
SwingVolume = 1.0                 -- a leg hitting something
CrashSound = true                 -- the damaged sound plays on a hard crash
CrashVolume = 1.0
JamVolume = 1.0                   -- the rotor jammed sound when a leg slams into solid ground
WarningVolume = 2.0               -- volume of the number key sounds and the AI's voice lines
SoundRange = 6000                 -- units
AlarmKey1 = KEY.KEY1              -- the threat sound
AlarmKey2 = KEY.KEY2              -- the inspecting sound
AlarmKey3 = KEY.KEY3              -- the patrolling sound
AlarmKey4 = KEY.KEY4              -- the dismiss sound
SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go
CycleKey = KEY.C                  -- steps through the players on the map
LockKey = KEY.V                   -- turns the eye following the locked target off and on, the lock stays
CycleNPCs = false                 -- true makes the cycle key include NPCs
AimAssist = 3                     -- degrees: clicking within this angle of a player (or an NPC if CycleNPCs is on) locks onto them, so you do not have to hit them exactly. 0 turns it off
MarkAssist = 30                   -- units, a box this size round the middle-click line, so a small or fast prop is easier to catch. 0 for a thin line
LeadTarget = true                 -- the eye aims ahead of a locked prop that moves
ShowKeys = true                   -- the list of controls at the top left while driving, and the chat command list there for you when you are not in the seat

-- ============================================================
-- 7. CAMERA AND HUD
-- ============================================================
CamHeight = 6                     -- meters above the body that the middle of the screen looks past
CamDist = 30                      -- meters behind that point when you sit down
CamMin = 10                       -- closest the wheel zooms in, meters
CamMax = 70                       -- furthest the wheel zooms out, meters
CamStep = 3                       -- meters per wheel notch
ShowHud = true
Debug = true                      -- console debug, the same system as the Bothunter. It only ever goes to the owner's console, never the chat. Turn it off in game with !Debug off
DebugType = "all"                 -- which debug to start with: nav, aim, state, range, rotor or all. Several can be listed, like "nav aim"
AIDebugDraw = "screen"            -- "screen" draws the debug spheres and lines straight onto the screen, "hologram" draws them as holograms instead
AIDebugThroughWalls = true        -- the debug lines and spheres show through walls
