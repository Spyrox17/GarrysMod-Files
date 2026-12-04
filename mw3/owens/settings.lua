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
MaxSpeedKph = 105           -- top speed as the speedometer shows it. The Owens is a lot faster than the Bushwacker
AccelFrac = 0.75            -- game accel_rate: share of top speed gained per second when speeding up
DecelFrac = 1.5             -- game decel_rate: share of top speed lost per second when slowing down
ReverseFrac = 0.5           -- top reverse speed as a share of top speed
TurnRate = 80               -- most degrees per second the legs can turn (the game lists 5.25, unit unclear, same scale as the Thor's 2.91 = 45)
TurnRadiusMin = 2            -- meters, tightest circle at a crawl
TurnRadiusPerKph = 0.15       -- meters of turn radius added for every kph it is going right now, up to the knee speed (not tied to top speed, so a slow mech stays tight)
TurnKneeKph = 35             -- above this speed the radius grows faster
TurnRadiusPerKphFast = 1.9   -- meters added per kph above the knee speed
TurnTier1Kph = 35            -- from this speed the radius is multiplied by the next value (the base curve above stops growing here)
TurnTier1Mult = 1.0
TurnTier2Kph = 60            -- from this speed the radius is multiplied by the next value
TurnTier2Mult = 1.25
TurnInPlace = true         -- false: the legs can only turn while the mech is moving, true allows turning on the spot
CrouchFrac, CrouchSpeed = 0.4, 3   -- how far the hips sink when crouched (share of the leg length) and how quickly
ShutdownLean = 12              -- degrees the whole body leans forward when shut down
ShutdownHead = 8               -- extra degrees the head tips down on top of that
ShutdownRate = 1.2

-- ============================================================
-- 3. MOVEMENT: TERRAIN, WATER AND COLLISIONS
-- body size for wall checks, steps, slopes, water, stumbling
-- ============================================================
StepHeight = 2.8            -- meters of ledge the mech walks up, anything taller blocks it
KnockMeters = 3                  -- how far it stumbles back after hitting a wall or a slope it can not climb, about one step
KnockSpeedFrac = 0.35            -- how fast that stumble is, as a share of top speed
SlopeSlow = 0.5                 -- top speed lost on the steepest ground it can still climb, it eases back to full speed as the ground levels out
WaterStages = {0.3, 2.6, 5.2, 8, 11}   -- water depth in meters where each slowdown stage starts, the last one is fully underwater
WaterSlow = 0.15                -- top speed lost per stage

-- ============================================================
-- 4. TORSO AND ARMS
-- how fast and how far the torso and the arms can turn
-- ============================================================
TorsoRate = 60             -- degrees per second the torso twists, from the game's torso_limits
TorsoLimit = 10             -- how far the torso can twist away from the legs, degrees each way (the game lists 15, the arms swing further than the torso)
ArmRate = 20                  -- degrees per second the arms swing to the aim, the torso only manages TorsoRate so the weapons lead it
ArmYawLimit = 40              -- how far each arm can swing outward off the torso, degrees (the game aims up to 60 out and 20 in)
ArmYawInLimit = 20            -- how far each arm can swing inward, toward the middle of the mech, degrees
ArmPitchUp = 15               -- how far the arms can raise
ArmPitchDown = 15             -- how far the arms can lower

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
CockpitEye = Vector(1.3, -0.2, 0.1)   -- where the pilot's eyes are in the torso, meters: forward, left, up
CockpitFov = 0              -- field of view inside the cockpit, 0 keeps your own
GlassGrime = true           -- the game's dirty patches on the window glass
GlassTint = Color(150, 190, 215, 26)   -- faint tint across the windscreen, the last number is the strength (0 turns it off)

-- ============================================================
-- 6. CAMERA AND MARKERS
-- the other views, the load-out camera and the finder markers
-- ============================================================
StartView = 1
CamBack = 620               -- units behind the torso pivot
CamUp = 290                 -- units above the torso pivot
TopEye = Vector(0.3, 0, 4.4)   -- the "above" view: just over the top of the torso, meters: forward, left, up. It looks where you aim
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
-- the weapons the Owens carries for now, number keys pick one, left mouse fires. Ranges are the ones from the load-out screen.
Weapons = {
    {
        name = "ER Small Laser", kind = "laser",
        mount = "firepoint08",    -- torso, right
        zone = "torso",
        cool = 2.0, range = 240, speed = 0, hitRadius = 0,
        beamTime = 0.125, beamWidth = 9, beamColor = Color(255, 60, 50),
        fire = "wep_laser_small", hitSound = "wep_erlaser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(255, 110, 90), flashSize = 100, flashTime = 0.15,
        impact = "spark", impactColor = Color(255, 90, 70), impactSize = 55, impactTime = 0.4, circleSize = 1,
    },
    {
        name = "ER Small Laser", kind = "laser",
        mount = "firepoint09",    -- torso, left
        zone = "torso",
        cool = 2.0, range = 240, speed = 0, hitRadius = 0,
        beamTime = 0.125, beamWidth = 9, beamColor = Color(255, 60, 50),
        fire = "wep_laser_small", hitSound = "wep_erlaser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(255, 110, 90), flashSize = 100, flashTime = 0.15,
        impact = "spark", impactColor = Color(255, 90, 70), impactSize = 55, impactTime = 0.4, circleSize = 1,
    },
    {
        name = "Laser Medium", kind = "laser",
        mount = "firepoint05",    -- head
        zone = "head",
        cool = 2.5, range = 360, speed = 0, hitRadius = 0,
        beamTime = 0.175, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_medium", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.2,
        impact = "spark", impactColor = Color(120, 255, 140), impactSize = 70, impactTime = 0.5, circleSize = 1.2,
    },
    {
        name = "LRM 5", kind = "lrm", homing = true,
        mount = "firepoint04",    -- left arm
        zone = "larm",
        cool = 2.0, range = 3000, speed = 60, hitRadius = 1,
        salvo = 5, missileLength = 1, missileRadius = 0.25,
        arc = 0.1, arcMin = 15, arcMax = 30, straight = 0.5, fuel = 1.2, turnRate = 20, spreadAng = 4, launchPitch = 10,
        minFlight = 1.8, spread = 5, scatter = 1, trail = 12,
        fire = "wep_lrm5", hitSound = "wep_lrm_hit", equip = "vox_wep_lrm",
        flashColor = Color(255, 200, 120), flashSize = 200, flashTime = 0.3,
        impact = "boom", impactColor = Color(255, 150, 50), impactSize = 80, impactTime = 0.8, circleSize = 2,
    },
    {
        name = "LRM 5", kind = "lrm", homing = true,
        mount = "firepoint02",    -- right arm
        zone = "rarm",
        cool = 2.0, range = 3000, speed = 60, hitRadius = 1,
        salvo = 5, missileLength = 1, missileRadius = 0.25,
        arc = 0.1, arcMin = 15, arcMax = 30, straight = 0.5, fuel = 1.2, turnRate = 20, spreadAng = 4, launchPitch = 10,
        minFlight = 1.8, spread = 5, scatter = 1, trail = 12,
        fire = "wep_lrm5", hitSound = "wep_lrm_hit", equip = "vox_wep_lrm",
        flashColor = Color(255, 200, 120), flashSize = 200, flashTime = 0.3,
        impact = "boom", impactColor = Color(255, 150, 50), impactSize = 80, impactTime = 0.8, circleSize = 2,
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
VitalsCenter = Vector(0, 0, 7.4)  -- the middle of the vitals, props within VitalsRadius of it count as vitals
VitalsRadius = 1.5
VitalsNeeded = 1                -- vitals props that have to be lost to destroy the mech
LegTop = 4.9                    -- below this height a prop is a leg
HeadBottom = 9.5                -- above this height it is the head
ArmX = 2.5                      -- further forward than this it is an arm, left or right by its side (used when ArmY is 0)
ArmY = 1.8                      -- further out to the side than this it is an arm. 0 uses ArmX instead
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
BodyRadius = 2.6            -- meters, how far ahead of the middle the body reaches
BodyHalfWidth = 3.7         -- meters from the middle to the tip of each arm, so the sides are checked too
BodyHeight = 8.0           -- meters, the top of the torso. Anything lower than this in front of the mech blocks it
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
-- Link to mw3_mech_atlas.png (one image holding the Thor, Bushwacker and Owens textures, discord link for now)
-- Camera views. The view key cycles: 1 behind and above, 2 just above the torso looking forward, 3 inside the cockpit
-- sounds: the short sounds are in two files (core and extra), and the two loops that run all the time are their own files
