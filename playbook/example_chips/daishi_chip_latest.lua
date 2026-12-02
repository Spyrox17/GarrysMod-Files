--@name MW3 Daishi
--@author
-- Controls: sit in the seat. W/S walk, A/D turn the legs, the mouse turns the torso (the torso follows where you look).

-- ============================================================
-- SETTINGS INDEX (search for the number to jump to a section)
--  1. GENERAL
--  2. MOVEMENT: SPEED AND TURNING
--  3. MOVEMENT: TERRAIN, WATER AND COLLISIONS
--  4. TORSO AND ARMS
--  5. SEAT AND COCKPIT
--  6. CAMERA AND MARKERS
--  7. KEYS
--  8. SOUND
--  9. WEAPONS
--  10. DEATH AND FALLING
--  11. ARMOR, INTERNALS AND DAMAGE
--  12. DEBUG
--  13. ADVANCED, rarely changed
--  14. TEST CODE, weapons being tried out
-- ============================================================


-- ============================================================
-- 1. GENERAL
-- scale, time and how smoothly other players see the mech
-- ============================================================
TimeScale = 0.625           -- physics runs at this fraction of real time, lower is slower (speed, turning and gravity all scale)
MechSmooth = 5               -- how tightly the drawn mech follows the server, higher is snappier, lower is smoother

-- ============================================================
-- 2. MOVEMENT: SPEED AND TURNING
-- top speed, acceleration and how tightly the legs turn
-- ============================================================
-- Speeds. Accel, decel and torso rate come from the game's Thor file (dfn_thor), the rest are feel settings.
MaxSpeedKph = 20            -- top speed as the speedometer shows it. The game lists 54.3 to 55, scaled the way the Thor's 86.4 became 40
AccelFrac = 0.2             -- game accel_rate: share of top speed gained per second when speeding up
DecelFrac = 0.3             -- game decel_rate: share of top speed lost per second when slowing down
ReverseFrac = 0.5           -- top reverse speed as a share of top speed
TurnRate = 35               -- most degrees per second the legs can turn (the game lists 1.95, the Thor's 2.91 = 45)
TurnRadiusMin = 5            -- meters, tightest circle at a crawl
TurnRadiusPerKph = 0.3       -- meters of turn radius added for every kph it is going right now, up to the knee speed (not tied to top speed, so a slow mech stays tight)
TurnKneeKph = 25             -- above this speed the radius grows faster
TurnRadiusPerKphFast = 1.9   -- meters added per kph above the knee speed
TurnTier1Kph = 32            -- from this speed the radius is multiplied by the next value (the base curve above stops growing here)
TurnTier1Mult = 1.0 
TurnTier2Kph = 50            -- from this speed the radius is multiplied by the next value
TurnTier2Mult = 1.25
TurnInPlace = true         -- false: the legs can only turn while the mech is moving, true allows turning on the spot
CrouchFrac, CrouchSpeed = 0.4, 3   -- how far the hips sink when crouched (share of the leg length) and how quickly
ShutdownLean = 12              -- degrees the whole body leans forward when shut down
ShutdownHead = 8               -- extra degrees the head tips down on top of that
ShutdownRate = 1.2             -- how fast it settles into the lean, bigger is quicker

-- ============================================================
-- 3. MOVEMENT: TERRAIN, WATER AND COLLISIONS
-- body size for wall checks, steps, slopes, water, stumbling
-- ============================================================
StepHeight = 2.5            -- meters of ledge the mech walks up, anything taller blocks it
KnockMeters = 3                  -- how far it stumbles back after hitting a wall or a slope it can not climb, about one step
KnockSpeedFrac = 0.35            -- how fast that stumble is, as a share of top speed
SlopeSlow = 0.5                 -- top speed lost on the steepest ground it can still climb, it eases back to full speed as the ground levels out
WaterStages = {0.3, 2.6, 5.2, 8, 11}   -- water depth in meters where each slowdown stage starts, the last one is fully underwater
WaterSlow = 0.25                -- top speed lost per stage

-- ============================================================
-- 4. TORSO AND ARMS
-- how fast and how far the torso and the arms can turn
-- ============================================================
TorsoRate = 80             -- degrees per second the torso twists, from the game's torso_limits
TorsoLimit = 20             -- how far the torso can twist away from the legs, degrees each way, from the game's torso_limits
ArmRate = 50                  -- degrees per second the arms swing to the aim
ArmYawLimit = 80              -- how far each arm can swing outward off the torso, degrees
ArmYawInLimit = 25            -- how far each arm can swing inward, toward the middle of the mech, degrees
ArmPitchUp = 35               -- how far the arms can raise
ArmPitchDown = 35             -- how far the arms can lower

-- ============================================================
-- 4b. WALKING ANIMATION
-- stride length, foot lift and body sway (meters and degrees)
-- ============================================================
StrideMax = 1.3             -- how far each foot reaches forward and back at full speed (longer strides mean slower steps)
StrideFastMax = 2.0          -- longest reach of a stride at top speed
StrideMin = 0.6             -- the same at a crawl
StepLift = 0.9              -- how high a foot lifts
CrouchDrop = 0.7            -- how far the hips sink while walking so the knees can bend
CrouchMax = 1.0              -- most the hips are allowed to sink, in meters
LeanMax = 6                -- degrees the body leans forward at top speed (half of that going backwards)
LeanRock = 1.2              -- degrees of rocking with each step
BobAmp = 0.3               -- up and down bounce of the hips, total height in meters from lowest to highest
TurnLift = 0.4            -- how high a foot lifts for those shuffle steps
TurnStepAngle = 25         -- turning on the spot: the feet shuffle, one small step per this many degrees of turn
StanceFrac = 0.6            -- how much of each step the foot is planted. Above 0.5 means both feet touch down together for a moment
AnimSpeed = 0.95             -- leg cycle rate, 1 plants the feet exactly (no sliding), other values make them slide
FootTilt = 15                -- degrees the foot tips at the end of a stride: toes up when it lands out in front (heel first), toes down as it leaves behind. 0 keeps the feet flat
ToeCurl = 40                -- degrees the three toes bend down while a foot swings through the air. 0 keeps the toes straight
SwayShift = 0.08            -- meters the upper body shifts sideways over the planted foot
SwayRoll = 1                -- degrees the upper body tilts sideways with each step
LegReach = 0.97              -- share of the full leg length the long strides are allowed to use, the hips sink to make up the rest

-- ============================================================
-- 5. SEAT AND COCKPIT
-- the seat, the cockpit view and the windscreen
-- ============================================================
SeatHeight = 0.6            -- meters above the ground the seat sits, between the feet, so you can walk up and press E
SeatInCockpit = true             -- while someone is driving, the seat moves up to the cockpit so water only covers the screen when it reaches there
CockpitSeatDrop = 1.2            -- meters the seat sits below the eye point
SeatAlwaysCockpit = true        -- the seat stays up in the cockpit, empty or not. You fly up to get in
SeatColor = Color(255, 190, 40, 255)   -- colour of the empty seat. The last number is how solid it is, 255 is fully solid
SeatMarker = true               -- a marker and label on your screen at the seat while it is empty, so you can find it inside the cockpit
SeatMarkerRange = 150           -- meters you can see the marker from
CockpitEye = Vector(1.3, 0, 1.9)   -- where the pilot's eyes are in the torso, meters: forward, left, up (the game's head spot)
CockpitFov = 0              -- field of view inside the cockpit, 0 keeps your own
GlassGrime = true           -- the game's dirty patches on the window glass
GlassTint = Color(150, 190, 215, 26)   -- faint tint across the windscreen, the last number is the strength (0 turns it off)

-- ============================================================
-- 6. CAMERA AND MARKERS
-- the other views, the load-out camera and the finder markers
-- ============================================================
StartView = 1
CamBack = 850               -- units behind the torso pivot
CamUp = 400                 -- units above the torso pivot
TopEye = Vector(1.0, 0, 4.3)   -- the "above" view: just over the top of the torso, meters: forward, left, up. It looks where you aim
LabDist, LabYaw, LabPitch, LabFov = 3.4, 35, 12, 50   -- load-out camera: distance in torso heights, side angle, pitch, fov
MarkerSize = 30   -- size of the camera marker other players see
ChipMarker = true               -- a glowing ball above the chip so it is easy to find
ChipMarkerHeight = 4           -- meters above the chip

-- ============================================================
-- 7. KEYS
-- ============================================================
ViewKey = KEY_G or 17       -- key that changes the view (17 is G)
PowerKey = KEY_P or 26        -- shuts the mech down, press again to power it back up (26 is P)
CrouchKey = KEY_C or 13       -- toggles crouching (13 is C). The mech can not move while crouched
DeathKey = KEY_L or 22        -- blows the mech up and drops it (22 is L), for testing. Real destruction does the same thing

-- ============================================================
-- 8. SOUND
-- volumes, how far others can hear it and the announcer
-- ============================================================
SoundVolume = 1.0         -- overall sound level, 0 to 1
SoundRadius = 1500        -- units. The pilot always hears everything, other players only within this distance of the mech
ShowSoundRadius = true    -- a see-through sphere showing SoundRadius while you are out of the seat
EngineVolume = 0.3        -- engine loop level
ServoVolume = 0.6         -- torso servo loop level
StepVolume = 1.2          -- footsteps
VoiceVolume = 0.8         -- announcer (only the pilot hears it)
BumpVolume = 0.7          -- level of the crash when it runs into something
WeaponVolume = 1.0             -- volume of weapon fire and impact sounds
StepSounds = true         -- footsteps when a foot plants
ServoSound = true         -- servo loop while the torso turns
SndPowerUp = "vox_powerup"          -- announcer line when you sit down
SndPowerDown = "vox_shutdown_init"  -- announcer line when you leave the seat
ShutdownVoices = {"vox_shutdown_init", "vox_shutdown"}   -- announcer lines played in order when you shut down
ShutdownGap = 1.0           -- pause in seconds between the shutdown announcer lines
VoxGap = 0.5              -- pause in seconds between the phrases of the power up announcement

-- ============================================================
-- 9. WEAPONS
-- flight speed, missile timing, effects and the weapon list
-- ============================================================
WeaponTime = 1.0               -- weapon flight speed on top of the mech's time scale, 1 keeps shots in step with the slowed down mech, bigger is faster
-- seconds after the volley starts that each LRM missile leaves the rack, i is 1 to 20. Change this to space the missiles out or bunch them up
function LrmDelay(i)
    return (i - 1) * 0.1
end
LrmPoolSize = 40               -- missile models made up front, a missile in flight uses one, so this is how many can be in the air at once
MaxEffects = 30                 -- most flashes, hit effects and circles alive at once, the oldest go first, lower this if weapons make the game stutter
CircleTime = 1.0                -- seconds the circle at a hit point takes to fade out
-- the weapons the Daishi carries for now: left arm lasers and LRMs on key 1, right arm lasers on key 2, autocannons on key 3, pulse lasers on key 4, number keys pick one, left mouse fires. Ranges are the ones from the load-out screen.
Weapons = {
    {
        name = "ER Large Laser", kind = "laser", group = 1,
        mount = "firepoint03",    -- left hand, upper barrel
        zone = "larm",
        cool = 3.0, range = 800, speed = 0, hitRadius = 0,
        beamTime = 0.2,           -- seconds the beam stays on
        beamWidth = 16,           -- units
        beamColor = Color(70, 140, 255),
        fire = "wep_laser_large", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.2,
        impact = "spark", impactColor = Color(255, 120, 90), impactSize = 90, impactTime = 0.5, circleSize = 1.5
    },
    {
        name = "ER Large Laser", kind = "laser", group = 1,
        mount = "firepoint04",    -- left hand, lower barrel
        zone = "larm",
        cool = 3.0, range = 800, speed = 0, hitRadius = 0,
        beamTime = 0.2,           -- seconds the beam stays on
        beamWidth = 16,           -- units
        beamColor = Color(70, 140, 255),
        fire = "wep_laser_large", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.2,
        impact = "spark", impactColor = Color(255, 120, 90), impactSize = 90, impactTime = 0.5, circleSize = 1.5
    },
    {
        name = "LRM 10", kind = "lrm", group = 1, homing = true,    -- homing: flies to the marked target (middle mouse), or the aim point with none
        mount = "firepoint07",    -- left torso
        zone = "ltorso",
        cool = 3.0, range = 3000, speed = 60, hitRadius = 1,
        salvo = 10,               -- missiles per launch, when each one leaves is LrmDelay above
        missileLength = 1,        -- meters, the size of each missile model
        missileRadius = 0.25,     -- meters
        arc = 0.1,                -- how high they loft over the target as a share of the distance, a fixed climb that does not look at the terrain. 0 flies flat
        arcMin = 15, arcMax = 30,  -- least and most they loft, in meters
        straight = 0.5,           -- seconds the missiles fly straight out of the launcher before they start to steer
        fuel = 1.2,               -- flight length as a multiple of the launch distance before the missile gives up, lower makes wide turns miss sooner
        turnRate = 20,            -- degrees per second they can turn toward the target, a target too far off to the side is missed
        spreadAng = 4,            -- degrees the missiles fan out around the launch heading, they curve back onto the target after the straight part
        launchPitch = 10,         -- degrees the launcher throws them upward of the launch heading
        minFlight = 1.8,          -- seconds, the shortest a missile flies, so a close target still shows them in the air
        spread = 5,               -- meters the missiles fan out sideways
        scatter = 1,              -- degrees, seen from the launcher, that each missile can end off the target point so they don't all hit one spot
        trail = 12,               -- trail segments behind each missile
        fire = "wep_lrm15", hitSound = "wep_lrm_hit", equip = "vox_wep_lrm",
        flashColor = Color(255, 200, 120), flashSize = 260, flashTime = 0.3,
        impact = "boom", impactColor = Color(255, 150, 50), impactSize = 100, impactTime = 0.8, circleSize = 3
    },
    {
        name = "ER Large Laser", kind = "laser", group = 2,
        mount = "firepoint01",    -- right hand, upper barrel
        zone = "rarm",
        cool = 3.0, range = 800, speed = 0, hitRadius = 0,
        beamTime = 0.2,           -- seconds the beam stays on
        beamWidth = 16,           -- units
        beamColor = Color(70, 140, 255),
        fire = "wep_laser_large", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.2,
        impact = "spark", impactColor = Color(255, 120, 90), impactSize = 90, impactTime = 0.5, circleSize = 1.5
    },
    {
        name = "ER Large Laser", kind = "laser", group = 2,
        mount = "firepoint02",    -- right hand, lower barrel
        zone = "rarm",
        cool = 3.0, range = 800, speed = 0, hitRadius = 0,
        beamTime = 0.2,           -- seconds the beam stays on
        beamWidth = 16,           -- units
        beamColor = Color(70, 140, 255),
        fire = "wep_laser_large", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.2,
        impact = "spark", impactColor = Color(255, 120, 90), impactSize = 90, impactTime = 0.5, circleSize = 1.5
    },
    {
        name = "Ultra AC/5", kind = "ac", group = 3,
        mount = "firepoint05",    -- right torso
        zone = "rtorso",
        cool = 1.0, range = 650, speed = 800, length = 8, hitRadius = 0.3,
        burst = 6,               -- shells fired in a row
        burstGap = 0.05,          -- seconds between shells
        scatter = 0.4,            -- degrees each shell can wander off the aim line
        soundEvery = 3,           -- play the cannon sound on every Nth shell
        fire = "wep_ac10", hitSound = "wep_ac_hit", equip = "vox_wep_ac",
        flashColor = Color(255, 170, 60), flashSize = 300, flashTime = 0.15,
        impact = "boom", impactColor = Color(255, 160, 60), impactSize = 110, impactTime = 0.7, circleSize = 2.5
    },
    {
        name = "Ultra AC/5", kind = "ac", group = 3,
        mount = "firepoint06",    -- left torso
        zone = "ltorso",
        cool = 1.0, range = 650, speed = 800, length = 8, hitRadius = 0.3,
        burst = 6,               -- shells fired in a row
        burstGap = 0.05,          -- seconds between shells
        scatter = 0.4,            -- degrees each shell can wander off the aim line
        soundEvery = 3,           -- play the cannon sound on every Nth shell
        fire = "wep_ac10", hitSound = "wep_ac_hit", equip = "vox_wep_ac",
        flashColor = Color(255, 170, 60), flashSize = 300, flashTime = 0.15,
        impact = "boom", impactColor = Color(255, 160, 60), impactSize = 110, impactTime = 0.7, circleSize = 2.5
    },
    {
        name = "Pulse Laser Medium", kind = "pulse", group = 4,
        mount = "firepoint08",    -- torso
        zone = "torso",
        cool = 0.05, range = 500, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.0225, heatCool = 0.25, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.1,
        impact = "spark", impactColor = Color(80, 255, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Pulse Laser Medium", kind = "pulse", group = 4,
        mount = "firepoint09",    -- head
        zone = "head",
        cool = 0.05, range = 500, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.0225, heatCool = 0.25, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.1,
        impact = "spark", impactColor = Color(80, 255, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Pulse Laser Medium", kind = "pulse", group = 4,
        mount = "firepoint05",    -- right torso
        zone = "rtorso",
        cool = 0.05, range = 500, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.0225, heatCool = 0.25, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.1,
        impact = "spark", impactColor = Color(80, 255, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Pulse Laser Medium", kind = "pulse", group = 4,
        mount = "firepoint06",    -- left torso
        zone = "ltorso",
        cool = 0.05, range = 500, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.0225, heatCool = 0.25, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.1,
        impact = "spark", impactColor = Color(80, 255, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
}

-- ============================================================
-- 10. DEATH AND FALLING
-- the destruction animation and the (switched off) face plant
-- ============================================================
DeathFallTime = 2.4           -- seconds the mech takes to topple onto its back
DeathPivotBack = 2.0          -- meters behind the feet that it pivots, bigger keeps the back from sinking into the ground
DeathSink = 1.0              -- meters the wreck sinks as it lies down, raise it if it still floats
DeathBounce = 3               -- degrees it rebounds off the ground when it lands
DeathBurnTime = 40            -- seconds the wreck burns
FallOver = false              -- turns the hard landing face plant on or off. Off for now, the animation is parked until it is worked out
TumbleSpeed = 12              -- landing speed in meters per second above which the mech falls over (about a 7 m drop). A feathered jump jet landing stays under it
TumbleFallTime = 1.1          -- seconds it takes to go down on its face
TumbleStay = 2.0              -- seconds it lies there before getting up
TumbleRiseTime = 3.0          -- seconds it takes to get back on its feet
TumblePivotFront = 2.5        -- meters ahead of the feet that it pivots as it goes forward

-- ============================================================
-- 11. ARMOR, INTERNALS AND DAMAGE
-- only used when ArmorSystem is true
-- ============================================================
ArmorSystem = false            -- true turns on the carrier balls, claimed internals, zone damage and the !int command (the ACF style parts system). false is the plain standalone mech
-- ===== armor: real props parented to the mech's mount, the chip watches their ACF health =====
ArmorMount = true               -- the chip makes an invisible mount that follows the mech's feet. Parent your armor and vitals props to it
ArmorPoll = 0.25                -- seconds between health checks
DetachFrac = 0.25               -- a part falls off when its health drops to this share of what it started with (ACF removes it at 0, so it has to come off before that)
DetachKick = 6                  -- meters per second of push a part gets when it comes off
ShowCarriers = true             -- red balls at each moving body part (hip, torso) that your armor and internals are parented to. false hides them
ParentInternals = false          -- false: the chip carries the internals around by moving them every tick, so they stay in the world when you delete the chip. true: they are parented to the carriers, which is lighter, but they are deleted with the chip
-- zones come from where a prop sits around the mech, in meters: x forward, y left, z up from the feet
VitalsCenter = Vector(-0.65, 0, 9.0)  -- the middle of the vitals, props within VitalsRadius of it count as vitals
VitalsRadius = 1.5
VitalsNeeded = 1                -- vitals props that have to be lost to destroy the mech
LegTop = 5.8                    -- below this height a prop is a leg
HeadBottom = 10.8               -- above this height it is the head
ArmX = 2.5                      -- further forward than this it is an arm, left or right by its side (used when ArmY is 0)
ArmY = 3.5                      -- further out to the side than this it is an arm. 0 uses ArmX instead
TorsoSide = 1.0                 -- beyond this to the side it is the left or right torso, closer in it is the centre torso
ClaimRadius = 512                -- meters around the mech where it looks for the props you spawned for the internals below
ClaimEvery = 3                  -- seconds between looks for internals it has not found yet
InternalDeadFrac = 0.1          -- an internal counts as destroyed when its health falls to this share of what it started with (or when it is gone)
-- Internals: spawn one of each model yourself near the mech and the chip finds it by model, freezes it, parents it to the carrier and puts it at pos
-- pos is in meters in the torso frame: x forward, y left, z up from the torso pivot (the cockpit is on the right, negative y). ang is how it is turned.
-- kills = true: the mech is destroyed when it goes. Weapons use the name as their zone, so when that internal goes the weapon stops
Internals = {
    {name = "engine",  model = "models/engines/emotormed.mdl",  at = "torso", pos = Vector(-0.6, 0, 0.9),    ang = Angle(270, 0, 0), kills = true},   -- engine, mech dies
    {name = "gyro",    model = "models/engines/b6med.mdl",      at = "torso", pos = Vector(0, 0, -1),   ang = Angle(0, 0, 0), kills = true},   -- gyro, mech dies
    {name = "radar",   model = "models/radar/radar_big.mdl",    at = "torso", pos = Vector(0, -1.4, 2.2), ang = Angle(0, 0, 0)},                  -- under the cockpit, lose the crosshair and the torso aim
    {name = "target",  model = "models/props_lab/reciever01a.mdl", at = "torso", pos = Vector(0.35, -1.35, 2.95), ang = Angle(0, 0, 0)},              -- lose middle mouse target marking
    {name = "sensors", model = "models/props_lab/reciever01d.mdl", at = "torso", pos = Vector(0.25, -0.85, 3), ang = Angle(0, 0, 0)},              -- lose the target triangle and the speed dial
    {name = "gun100",  model = "models/tankgun/tankgun_short_100mm.mdl", at = "torso", pos = Vector(0.5, -3.5, 0.75), ang = Angle(0, 0, 0)},        -- right of the cockpit, carries the ER PPC
    {name = "mortar",  model = "models/mortar/mortar_120mm.mdl", at = "torso", pos = Vector(1, 3.5, 0.15),  ang = Angle(0, 0, 0)},                 -- left side, carries the AC/10
    {name = "pod",     model = "models/missiles/blackjellypod.mdl", at = "torso", pos = Vector(1, 0.9, 3.6), ang = Angle(0, 0, 0)},              -- on top, carries the LRM 20
}

-- ============================================================
-- 12. DEBUG
-- extra printing in the console
-- ============================================================
SoundDebug = false
WeaponDebug = true             -- prints what each shot is doing (distance, flight time, when missiles leave and land) to the chat
ArmorDebug = true               -- prints what the armor system finds and what it does


-- ============================================================
-- 13. ADVANCED
-- settings that should not need changing, mostly sizes, model choices and update rates
-- ============================================================
-- Set to true if the textures look upside down
FlipV = true
-- Set to true to swap left and right (moves the cockpit and arms to the other side, textures keep their direction)
MirrorX = false
UnitsPerMeter = 32          -- the game's models are in meters, this sets the size in Garry's Mod units
TMGravity = 10              -- meters per second squared, the game's default
SendRate = 20               -- times per second the server tells every client where the mech is (lower is lighter on the server)
SeatModel = "models/nova/airboat_seat.mdl"
GroundBox = 0.8                 -- half width in meters of the box used to find the ground under each foot
FootSpan = 2                  -- how far to each side of the middle the feet are checked for ground
BodyRadius = 4.2            -- meters, how far ahead of the middle the body reaches
BodyHalfWidth = 4.6         -- meters from the middle to the tip of each arm, so the sides are checked too
BodyHeight = 11.2           -- meters, the top of the torso. Anything lower than this in front of the mech blocks it
ClimbDist = 2.5                  -- meters ahead where the ground height is checked. Ground that rises more than StepHeight by then counts as a wall
SlopeStartRise = 0.4            -- meters of rise over ClimbDist before the slowdown starts
WaterMinDepth = 0.3             -- meters of water over the ground under a foot before it counts as wading
KnockMinFrac = 0.1               -- it only stumbles if it was going faster than this share of top speed
KnockPause = 0.4                 -- seconds after a stumble before it can stumble again
StuckTime = 1.0             -- seconds pinned with keys held before the wall checks switch off
StuckFreeTime = 1.2         -- how long the wall checks stay off so it can turn and back out
TurnTierBlend = 4            -- kph over which a multiplier eases in, so the turn doesn't jump
TurnMoveFrac = 0.15         -- share of top speed needed for the full turn rate, below that the turn fades out
StartupLock = 1            -- seconds the mech is frozen after you sit down. 0 works it out from the announcement (its length plus the pauses)
StepLength = 0.5          -- seconds of each footstep clip that is played. The rest of the file is the same long rumble on every surface
StepFade = 0.35           -- seconds the end of the step fades out over, ending at StepLength
CockpitLit = false          -- false draws the cockpit as the game's pictures are (flat), true lights it like a prop
-- ============================================================
-- 14. TEST CODE
-- weapon kinds being tried out. Once one is finished it moves into the downloaded code and leaves this section
-- ============================================================
WeaponKinds = WeaponKinds or {}
-- laser: an instant beam from the muzzle to the hit point that stays on for beamTime
WeaponKinds.laser = {
    draw = function(sh, t, age, def)
        local dur = def.beamTime or 0.2
        if age > dur then sh.done = true return end
        local a = W.muzzle(def) or sh.p0
        local b = sh.p1
        if not sh.hitDone then
            sh.hitDone = true
            if sh.hit then W.impact(sh, b, t) end
        end
        local f = def.heatShot and math.min(1, (dur - age) / 0.05) or 1 - (age / dur) ^ 2   -- held pulse beams stay at full strength and only fade after the last pulse
        local w = def.beamWidth * (0.6 + 0.4 * f)
        W.beam(a, b, w, W.scale(def.beamColor, f))
        W.beam(a, b, w * 0.35, Color(255 * f, 255 * f, 255 * f, 255))
        W.sprite(a, def.beamWidth * 3, W.scale(def.beamColor, f))
        if sh.hit then W.sprite(b, def.beamWidth * 5, W.scale(def.beamColor, f)) end
    end,
}

-- pulse: a beam that stays on the whole time the button is held. Each shot the weapon sends renews it, so it only goes out after the last one
WeaponKinds.pulse = {
    draw = function(sh, t, age, def)
        W.plast = W.plast or {}
        if not sh.own then sh.own = true; W.plast[sh.wi] = sh end
        local dur = def.beamTime or 0.3
        if age > dur or W.plast[sh.wi] ~= sh then sh.done = true return end   -- a newer shot has taken over the beam
        local a = W.muzzle(def) or sh.p0
        local b = sh.p1
        if not sh.hitDone then
            sh.hitDone = true
            if sh.hit then W.impact(sh, b, t) end
        end
        local f = math.min(1, (dur - age) / 0.06)
        local w = def.beamWidth * (0.9 + 0.1 * math.sin(t * 70)) * (0.7 + 0.3 * f)
        W.beam(a, b, w, W.scale(def.beamColor, f))
        W.beam(a, b, w * 0.35, Color(255 * f, 255 * f, 255 * f, 255))
        W.sprite(a, def.beamWidth * 3, W.scale(def.beamColor, f))
        if sh.hit then W.sprite(b, def.beamWidth * 5, W.scale(def.beamColor, f)) end
    end,
}

-- Link to mw3_mech_atlas.png (one image holding the Thor, Bushwacker and Owens textures, discord link for now)
-- Camera views. The view key cycles: 1 behind and above, 2 just above the torso looking forward, 3 inside the cockpit
-- sounds: the short sounds are in two files (core and extra), and the two loops that run all the time are their own files

-- ============================================================
-- CHANGES NOT IN THE REPO YET
-- Quick changes live here and are applied to the downloaded code as it loads. When they are final they move into the repo and leave this section.
-- ============================================================

-- HUD placement, in pixels. Positive X moves right, positive Y moves down.
WeaponBoxX = 0          -- weapon list, top right. Negative moves it left, away from the server text
WeaponBoxY = 150
WeaponBoxAlpha = 230       -- darkness behind the weapon list, 0 clear to 255 solid black
ControlsX = 0           -- controls list, bottom right
ControlsY = -100

-- Everything below downloads the mech's code from GitHub and runs it, so this chip stays small and rarely needs re-pasting.
-- Only the settings above live here. New settings added in later versions are in the downloaded code with their own defaults.
CodeBase = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/daishi/code/"
CodePin = ""   -- empty always runs the newest code. To keep one version, put its name here (the file name in the repo's mw3/thor/code folder, without .lua)

local ldrAsked, ldrRan, ldrFailed = false, false, false
local ldrQueue, ldrCode, ldrGo, ldrLoading
local function ldrSay(m) print("MW3 Thor: " .. m) end
local function ldrFail(m) ldrFailed = true; ldrSay(m) end

local function ldrGet(url, done) ldrQueue = {url = url, done = done, tries = 0, at = 0} end
local function ldrPump()
    local q = ldrQueue
    if not q or q.busy or timer.curtime() < q.at then return end
    if CLIENT and not hasPermission("http.get", q.url) then
        if not ldrAsked then
            ldrAsked = true
            pcall(setupPermissionRequest, {"http.get"}, "MW3 Thor downloads its code and mesh data from GitHub.", true)
            ldrSay("this chip needs the http.get permission, accept its permission request.")
        end
        q.at = timer.curtime() + 1
        return
    end
    if not http.canRequest() then q.at = timer.curtime() + 0.5 return end
    q.busy = true
    local function again(why)
        if ldrQueue ~= q then return end
        q.busy, q.tries = false, q.tries + 1
        if q.tries < 6 then q.at = timer.curtime() + 2 * q.tries return end
        ldrQueue = nil
        if CLIENT and ldrLoading and ldrLoading ~= ldrGo then ldrLoading = nil return end
        ldrFail("the code did not download (" .. tostring(why) .. ").")
    end
    local ok = pcall(http.get, q.url, function(body, _, _, code)
        if ldrQueue ~= q then return end
        if code ~= 200 then return again("HTTP " .. tostring(code)) end
        ldrQueue = nil
        q.done(body)
    end, again)
    if not ok then q.busy, q.at = false, timer.curtime() + 1 end
end

-- access list: while the chip loads, the owner and the server are checked against the list kept next to the code on GitHub. A match stops the chip before anything downloads.
local ldrS = string.char
local function ldrH(s, m, z)
    local h = z
    for i = 1, #s do h = bit.tobit(h * m + s:byte(i)) end
    return bit.tohex(h)
end
local function ldrK(t, s) return ldrH(t .. s, 33, 5381) .. ldrH(t .. s, 131, 7919) end
local function ldrBad(list)
    local set = {}
    for k in string.gmatch(list, "%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x") do set[k] = true end
    local function try(obj, name, t, fix, lib)
        local ok, v = pcall(function() if lib then return obj[name]() end return obj[name](obj) end)
        if ok and v ~= nil then
            v = fix and fix(tostring(v)) or tostring(v)
            if set[ldrK(t, v)] then return true end
        end
    end
    local o = owner()
    if try(o, ldrS(103,101,116,83,116,101,97,109,73,68), "p") or try(o, ldrS(103,101,116,83,116,101,97,109,73,68,54,52), "p") then return true end
    local g = game
    if try(g, ldrS(103,101,116,73,80,65,100,100,114,101,115,115), "s", function(x) return (string.gsub(x, ":%d+$", "")) end, true) then return true end
    if try(g, ldrS(103,101,116,72,111,115,116,110,97,109,101), "h", string.lower, true) then return true end
end
local ldrDenied = ldrS(121,111,117,39,114,101,32,98,108,97,99,107,108,105,115,116,101,100,32,102,114,111,109,32,97,99,99,101,115,115,105,110,103,32,116,104,105,115)

local function ldrLoad(stem)
    ldrLoading = stem
    ldrGet(CodeBase .. stem .. ".lua", function(body)
        if ldrLoading ~= stem then return end
        if #body < 1000 then return ldrFail("the code that downloaded looks wrong.") end
        ldrCode = {stem = stem, body = body}
    end)
end

if SERVER then
    -- the newest name is asked for with a changing ending so GitHub's cache does not hand back an old answer
    ldrGet("https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/blacklist.txt?t=" .. os.time(), function(list)
        if ldrBad(list) then return ldrFail(ldrDenied) end
        ldrGet(CodeBase .. "latest.txt?t=" .. os.time(), function(body)
            local stem = CodePin ~= "" and CodePin or string.match(body, "^%s*([%w_%.%-]+)")
            if not stem then return ldrFail("the version list did not download right.") end
            ldrLoad(stem)
        end)
    end)
    net.receive("thorldr_ready", function(_, ply) if ldrRan then net.start("thorldr_go"); net.writeString(ldrRan); net.send(ply) end end)
else
    net.receive("thorldr_go", function()
        local stem = net.readString()
        ldrGo = stem
        if not (ldrCode and ldrCode.stem == stem) and ldrLoading ~= stem then ldrCode = nil; ldrLoad(stem) end
    end)
    timer.create("thorldr_ping", 1, 0, function()
        if ldrGo or ldrRan or ldrFailed then timer.remove("thorldr_ping") return end
        net.start("thorldr_ready")
        net.send()
    end)
end

hook.add("think", "thorloader", function()
    if ldrRan or ldrFailed then hook.remove("think", "thorloader") return end
    ldrPump()
    if not ldrCode then return end
    if CLIENT then
        if not (ldrGo and ldrCode.stem == ldrGo) then return end
        local o = owner()
        if not (o and o:isValid()) then return end
    end
    local c = ldrCode
    ldrCode = nil
    local code = c.body
    local nApplied, nPatches = 0, #(CodePatches or {})
    for i, p in ipairs(CodePatches or {}) do
        local s, e = string.find(code, p[1], 1, true)
        if s then
            code = string.sub(code, 1, s - 1) .. p[2] .. string.sub(code, e + 1)
            nApplied = nApplied + 1
        else
            ldrSay("patch " .. i .. " of " .. nPatches .. " did not match the downloaded code")
        end
    end
    if nPatches > 0 then ldrSay("applied " .. nApplied .. " of " .. nPatches .. " chip patches") end
    local f, err = loadstring(code, "thor")
    if not f then return ldrFail(tostring(err)) end
    ldrRan = c.stem
    if SERVER then
        ldrSay("running " .. c.stem)
        net.start("thorldr_go"); net.writeString(c.stem); net.send()
    end
    f()
end)
