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
MaxSpeedKph = 15            -- top speed as the speedometer shows it. The game lists 32.4, scaled the way the Thor's 86.4 became 40
AccelFrac = 0.4             -- game accel_rate: share of top speed gained per second when speeding up
DecelFrac = 0.8             -- game decel_rate: share of top speed lost per second when slowing down
ReverseFrac = 0.5           -- top reverse speed as a share of top speed
TurnRate = 28               -- most degrees per second the legs can turn (the game lists 1.8, the Thor's 2.91 = 45)
TurnRadiusMin = 5            -- meters, tightest circle at a crawl
TurnRadiusPerKph = 0.3       -- meters of turn radius added for every kph it is going right now, up to the knee speed (not tied to top speed, so a slow mech stays tight)
TurnKneeKph = 20             -- above this speed the radius grows faster
TurnRadiusPerKphFast = 1.9   -- meters added per kph above the knee speed
TurnTier1Kph = 30            -- from this speed the radius is multiplied by the next value (the base curve above stops growing here)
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
StepHeight = 3.0            -- meters of ledge the mech walks up, anything taller blocks it
KnockMeters = 3                  -- how far it stumbles back after hitting a wall or a slope it can not climb, about one step
KnockSpeedFrac = 0.35            -- how fast that stumble is, as a share of top speed
SlopeSlow = 0.5                 -- top speed lost on the steepest ground it can still climb, it eases back to full speed as the ground levels out
WaterStages = {0.3, 2.6, 5.2, 8, 11}   -- water depth in meters where each slowdown stage starts, the last one is fully underwater
WaterSlow = 0.15                -- top speed lost per stage

-- ============================================================
-- 4. TORSO AND ARMS
-- how fast and how far the torso and the arms can turn
-- ============================================================
TorsoRate = 100             -- degrees per second the torso twists, from the game's torso_limits
TorsoLimit = 18             -- how far the torso can twist away from the legs, degrees each way, from the game's torso_limits
ArmRate = 40                  -- degrees per second the arms swing to the aim
ArmYawLimit = 60              -- how far each arm can swing outward off the torso, degrees
ArmYawInLimit = 35            -- how far each arm can swing inward, toward the middle of the mech, degrees
ArmPitchUp = 30               -- how far the arms can raise
ArmPitchDown = 45             -- how far the arms can lower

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
CockpitEye = Vector(2.0, 0, 3.9)   -- where the pilot's eyes are in the torso, meters: forward, left, up (the game's head spot)
CockpitFov = 0              -- field of view inside the cockpit, 0 keeps your own
GlassGrime = true           -- the game's dirty patches on the window glass
GlassTint = Color(150, 190, 215, 26)   -- faint tint across the windscreen, the last number is the strength (0 turns it off)

-- ============================================================
-- 6. CAMERA AND MARKERS
-- the other views, the load-out camera and the finder markers
-- ============================================================
StartView = 1
CamBack = 900               -- units behind the torso pivot
CamUp = 430                 -- units above the torso pivot
TopEye = Vector(0.5, 0, 4.7)   -- the "above" view: just over the top of the torso, meters: forward, left, up. It looks where you aim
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
-- the weapons the Annihilator carries for now: lasers on key 1, PPCs on key 2, autocannons on key 3, number keys pick one, left mouse fires. Ranges are the ones from the load-out screen.
Weapons = {
    {
        name = "Laser Large", kind = "laser", group = 1,
        mount = "firepoint05",    -- torso, right
        zone = "torso",
        cool = 3.0, range = 600, speed = 0, hitRadius = 0,
        beamTime = 0.2,           -- seconds the beam stays on
        beamWidth = 16,           -- units
        beamColor = Color(70, 140, 255),
        fire = "wep_laser_large", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.2,
        impact = "spark", impactColor = Color(255, 120, 90), impactSize = 90, impactTime = 0.5, circleSize = 1.5
    },
    {
        name = "Laser Large", kind = "laser", group = 1,
        mount = "firepoint06",    -- torso, left
        zone = "torso",
        cool = 3.0, range = 600, speed = 0, hitRadius = 0,
        beamTime = 0.2,           -- seconds the beam stays on
        beamWidth = 16,           -- units
        beamColor = Color(70, 140, 255),
        fire = "wep_laser_large", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.2,
        impact = "spark", impactColor = Color(255, 120, 90), impactSize = 90, impactTime = 0.5, circleSize = 1.5
    },
    {
        name = "Laser Medium", kind = "laser", group = 1,
        mount = "firepoint02",    -- right hand, lower barrel
        zone = "rarm",
        cool = 2.5, range = 360, speed = 0, hitRadius = 0,
        beamTime = 0.175, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_medium", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.2,
        impact = "spark", impactColor = Color(120, 255, 140), impactSize = 70, impactTime = 0.5, circleSize = 1.2
    },
    {
        name = "Laser Medium", kind = "laser", group = 1,
        mount = "firepoint04",    -- left hand, lower barrel
        zone = "larm",
        cool = 2.5, range = 360, speed = 0, hitRadius = 0,
        beamTime = 0.175, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_medium", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.2,
        impact = "spark", impactColor = Color(120, 255, 140), impactSize = 70, impactTime = 0.5, circleSize = 1.2
    },
    {
        name = "ER PPC", kind = "ppc", group = 2,
        mount = "firepoint01",    -- right hand
        zone = "rarm",
        cool = 2.5,               -- seconds between shots
        range = 2000,             -- meters
        speed = 650,              -- bolt speed in meters per second, slowed by the mech's time scale
        hitRadius = 3,            -- meters, the bolt is big and counts as hitting anything this close to its path
        length = 9,               -- meters of glowing bolt behind the head
        fire = "wep_erppc", hitSound = "wep_ppc_hit", equip = "vox_wep_erppc",
        flashColor = Color(130, 180, 255), flashSize = 300, flashTime = 0.25,
        impact = "spark", impactColor = Color(120, 170, 255), impactSize = 200, impactTime = 1.0,
        circleSize = 6,           -- meters, the circle left at the hit point, it grows and fades over 1 second
    },
    {
        name = "ER PPC", kind = "ppc", group = 2,
        mount = "firepoint03",    -- left hand
        zone = "larm",
        cool = 2.5,               -- seconds between shots
        range = 2000,             -- meters
        speed = 650,              -- bolt speed in meters per second, slowed by the mech's time scale
        hitRadius = 3,            -- meters, the bolt is big and counts as hitting anything this close to its path
        length = 9,               -- meters of glowing bolt behind the head
        fire = "wep_erppc", hitSound = "wep_ppc_hit", equip = "vox_wep_erppc",
        flashColor = Color(130, 180, 255), flashSize = 300, flashTime = 0.25,
        impact = "spark", impactColor = Color(120, 170, 255), impactSize = 200, impactTime = 1.0,
        circleSize = 6,           -- meters, the circle left at the hit point, it grows and fades over 1 second
    },
    {
        name = "AC/10", kind = "ac", group = 3,
        mount = "firepoint07",    -- right torso
        zone = "rtorso",
        cool = 1.5, range = 650, speed = 800, length = 8, hitRadius = 0.3,
        burst = 10,               -- shells fired in a row
        burstGap = 0.05,          -- seconds between shells
        scatter = 0.4,            -- degrees each shell can wander off the aim line
        soundEvery = 3,           -- play the cannon sound on every Nth shell
        fire = "wep_ac10", hitSound = "wep_ac_hit", equip = "vox_wep_ac",
        flashColor = Color(255, 170, 60), flashSize = 300, flashTime = 0.15,
        impact = "boom", impactColor = Color(255, 160, 60), impactSize = 110, impactTime = 0.7, circleSize = 2.5
    },
    {
        name = "AC/10", kind = "ac", group = 3,
        mount = "firepoint08",    -- left torso
        zone = "ltorso",
        cool = 1.5, range = 650, speed = 800, length = 8, hitRadius = 0.3,
        burst = 10,               -- shells fired in a row
        burstGap = 0.05,          -- seconds between shells
        scatter = 0.4,            -- degrees each shell can wander off the aim line
        soundEvery = 3,           -- play the cannon sound on every Nth shell
        fire = "wep_ac10", hitSound = "wep_ac_hit", equip = "vox_wep_ac",
        flashColor = Color(255, 170, 60), flashSize = 300, flashTime = 0.15,
        impact = "boom", impactColor = Color(255, 160, 60), impactSize = 110, impactTime = 0.7, circleSize = 2.5
    },
    {
        name = "Pulse Laser Large", kind = "pulse", group = 5,
        mount = "firepoint05",    -- torso, right
        zone = "torso",
        cool = 0.05, range = 800, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.025, heatCool = 0.2, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 16, beamColor = Color(70, 140, 255),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.1,
        impact = "spark", impactColor = Color(70, 140, 255), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Pulse Laser Large", kind = "pulse", group = 5,
        mount = "firepoint06",    -- torso, left
        zone = "torso",
        cool = 0.05, range = 800, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.025, heatCool = 0.2, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 16, beamColor = Color(70, 140, 255),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.1,
        impact = "spark", impactColor = Color(70, 140, 255), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Pulse Laser Medium", kind = "pulse", group = 5,
        mount = "firepoint07",    -- right torso
        zone = "rtorso",
        cool = 0.05, range = 500, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.0225, heatCool = 0.25, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.1,
        impact = "spark", impactColor = Color(80, 255, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Pulse Laser Medium", kind = "pulse", group = 5,
        mount = "firepoint08",    -- left torso
        zone = "ltorso",
        cool = 0.05, range = 500, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.0225, heatCool = 0.25, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 12, beamColor = Color(80, 255, 110),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.1,
        impact = "spark", impactColor = Color(80, 255, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Pulse Laser Small", kind = "pulse", group = 5,
        mount = "firepoint02",    -- right hand, lower barrel
        zone = "rarm",
        cool = 0.05, range = 340, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.025, heatCool = 0.3, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 8, beamColor = Color(255, 235, 110),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(255, 240, 150), flashSize = 90, flashTime = 0.1,
        impact = "spark", impactColor = Color(255, 235, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Pulse Laser Small", kind = "pulse", group = 5,
        mount = "firepoint04",    -- left hand, lower barrel
        zone = "larm",
        cool = 0.05, range = 340, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
        heatShot = 0.025, heatCool = 0.3, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
        beamTime = 0.15, beamWidth = 8, beamColor = Color(255, 235, 110),
        fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
        flashColor = Color(255, 240, 150), flashSize = 90, flashTime = 0.1,
        impact = "spark", impactColor = Color(255, 235, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    },
    {
        name = "Machine Gun", kind = "ac", group = 6,
        mount = "firepoint01",    -- right hand
        zone = "rarm",
        cool = 0.15, range = 600, speed = 800, length = 3, hitRadius = 0.1,   -- fires constantly while held, no recharge bar (ammo comes later)
        noBar = true, burst = 3, burstGap = 0.05, scatter = 1.2, soundEvery = 2, flashEvery = 3,
        fire = "wep_mgun", hitSound = "ricochet1", equip = "vox_wep_mgun",
        flashColor = Color(255, 200, 90), flashSize = 40, flashTime = 0.05,
        impact = "flash", impactColor = Color(255, 200, 120), impactSize = 25, impactTime = 0.15, impactGap = 0.12, circleSize = 0
    },
    {
        name = "Machine Gun", kind = "ac", group = 6,
        mount = "firepoint03",    -- left hand
        zone = "larm",
        cool = 0.15, range = 600, speed = 800, length = 3, hitRadius = 0.1,   -- fires constantly while held, no recharge bar (ammo comes later)
        noBar = true, burst = 3, burstGap = 0.05, scatter = 1.2, soundEvery = 2, flashEvery = 3,
        fire = "wep_mgun", hitSound = "ricochet1", equip = "vox_wep_mgun",
        flashColor = Color(255, 200, 90), flashSize = 40, flashTime = 0.05,
        impact = "flash", impactColor = Color(255, 200, 120), impactSize = 25, impactTime = 0.15, impactGap = 0.12, circleSize = 0
    },
    {
        name = "LRM 15", kind = "lrm", group = 4, homing = true,    -- homing: flies to the marked target (middle mouse), or the aim point with none
        mount = "firepoint09",    -- head, test only
        zone = "head",
        cool = 3.5, range = 3000, speed = 60, hitRadius = 1,
        salvo = 15,               -- missiles per launch, when each one leaves is LrmDelay above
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
VitalsCenter = Vector(0.3, 0, 9.2)  -- the middle of the vitals, props within VitalsRadius of it count as vitals
VitalsRadius = 1.5
VitalsNeeded = 1                -- vitals props that have to be lost to destroy the mech
LegTop = 6.5                    -- below this height a prop is a leg
HeadBottom = 12.0               -- above this height it is the head
ArmX = 2.5                      -- further forward than this it is an arm, left or right by its side (used when ArmY is 0)
ArmY = 2.4                      -- further out to the side than this it is an arm. 0 uses ArmX instead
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
BodyRadius = 4.6            -- meters, how far ahead of the middle the body reaches
BodyHalfWidth = 3.7         -- meters from the middle to the tip of each arm, so the sides are checked too
BodyHeight = 12.3           -- meters, the top of the torso. Anything lower than this in front of the mech blocks it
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
