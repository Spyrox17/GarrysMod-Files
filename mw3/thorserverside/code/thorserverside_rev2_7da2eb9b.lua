TextureURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/textures/mw3_mech_atlas.png"
CockpitURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/textures/mw3_cockpit_atlas.png"
MeshURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/meshes/thor_meshes_bd71bbd7.txt"   -- the mesh data file, rebuilt with every build that changes the meshes    -- the cockpit texture sheet
SfxURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/sounds/mw3_mech_sfx_core_gap.wav"   -- startup, shutdown, crouch, steps, menu sounds
ExtraURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/sounds/mw3_mech_sfx_extra_gap.wav"   -- weapons, the rest of the announcer, everything else. Only loaded when one of its sounds is needed
EngineURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/sounds/mech_engine_loop.wav"
ServoURL = "https://raw.githubusercontent.com/Spyrox17/GarrysMod-Files/main/mw3/sounds/mech_servo_loop.wav"
MechSoundSprite = {
    engine_up = {0.600, 4.950},
    vox_powerup = {6.150, 8.106},
    engine_down = {14.856, 2.322},
    vox_shutdown_init = {17.778, 1.889},
    crouch = {20.267, 1.637},
    ui_rollover = {22.503, 0.009},
    ui_select = {23.113, 0.191},
    ui_icon_select = {23.904, 0.871},
    ui_icon_rollover = {25.375, 0.224},
    ui_error = {26.199, 0.686},
    ui_move = {27.485, 0.181},
    step_default = {28.266, 1.406},
    step_concrete = {30.272, 1.406},
    step_dirt = {32.278, 1.408},
    step_grass = {34.285, 1.406},
    step_mud = {36.291, 1.315},
    step_water = {38.206, 1.406},
    step_deepwater = {40.212, 1.404},
    step_snow = {42.217, 1.408},
    step_metal = {44.224, 1.408},
    vox_name_thor = {46.232, 1.216},
    landing = {48.048, 1.541},
    falling = {50.189, 2.360},
    fall = {53.149, 1.802},
    warning_beep = {55.551, 1.205},
    engine_water = {0.600, 1.631, true},
    zoom = {2.831, 0.546, true},
    crunch = {3.977, 1.750, true},
    jumpjet = {6.326, 0.836, true},
    flush_coolant = {7.762, 2.502, true},
    collide1 = {10.864, 0.978, true},
    collide2 = {12.442, 0.978, true},
    collide3 = {14.020, 0.978, true},
    collide4 = {15.598, 1.052, true},
    collide5 = {17.250, 0.978, true},
    nuke = {18.828, 3.638, true},
    cockpit_crack = {23.066, 0.479, true},
    crushed = {24.145, 3.483, true},
    losslimb = {28.228, 2.314, true},
    limp = {31.142, 0.909, true},
    eject_effect = {32.651, 3.610, true},
    radar = {36.861, 0.293, true},
    heat_warning = {37.754, 0.513, true},
    heat_warning1 = {38.867, 0.192, true},
    missilelock = {39.659, 0.193, true},
    missilelockloop = {40.452, 0.065, true},
    vox_shutdown_warning = {41.117, 1.373, true},
    vox_shutdown = {43.089, 0.801, true},
    vox_shutdown_off = {44.490, 1.581, true},
    vox_warning = {46.671, 1.251, true},
    vox_heat_critical = {48.522, 1.052, true},
    vox_destroyed = {50.174, 0.841, true},
    vox_damaged = {51.615, 0.661, true},
    vox_gyro_overload = {52.877, 1.172, true},
    vox_gyro_ok = {54.649, 1.285, true},
    vox_coolant_depleted = {56.534, 1.332, true},
    vox_ammo_explosion = {58.466, 1.956, true},
    vox_ecm_engaged = {61.022, 1.358, true},
    vox_ammo_jettison = {62.980, 1.300, true},
    vox_masc_engaged = {64.880, 1.094, true},
    vox_tc_online = {66.574, 1.547, true},
    vox_single_fire = {68.720, 1.416, true},
    vox_group_fire = {70.737, 1.332, true},
    vox_linked_fire = {72.668, 1.259, true},
    vox_target_destroyed = {74.528, 0.984, true},
    vox_self_destruct = {76.111, 1.883, true},
    vox_low_ammo = {78.595, 1.024, true},
    vox_no_ammo = {80.219, 0.923, true},
    vox_equip_gyro = {81.742, 0.661, true},
    vox_equip_engine = {83.003, 0.418, true},
    vox_equip_sensor = {84.021, 0.751, true},
    vox_equip_ams = {85.372, 1.216, true},
    vox_equip_fcs = {87.188, 1.178, true},
    vox_equip_bap = {88.966, 1.140, true},
    vox_equip_c3 = {90.706, 1.047, true},
    vox_equip_ecm = {92.354, 1.016, true},
    vox_equip_sink = {93.969, 0.606, true},
    vox_equip_tc = {95.175, 0.955, true},
    vox_equip_jjets = {96.730, 0.746, true},
    vox_equip_tag = {98.075, 0.508, true},
    vox_equip_masc = {99.183, 0.731, true},
    vox_wep_pulselaser = {100.514, 0.795, true},
    vox_wep_erlaser = {101.909, 0.847, true},
    vox_wep_ppc = {103.356, 0.850, true},
    vox_wep_erppc = {104.806, 1.204, true},
    vox_wep_flamer = {106.610, 0.490, true},
    vox_wep_gauss = {107.701, 0.865, true},
    vox_wep_ac = {109.165, 0.801, true},
    vox_wep_mgun = {110.566, 0.772, true},
    vox_wep_lrm = {111.938, 0.746, true},
    vox_wep_srm = {113.283, 0.807, true},
    vox_wep_narc = {114.690, 1.108, true},
    vox_wep_streak = {116.398, 0.717, true},
    wep_laser_large = {117.715, 1.149, true},
    wep_laser_medium = {119.463, 1.184, true},
    wep_laser_small = {121.247, 1.184, true},
    wep_laser_on = {123.031, 0.281, true},
    wep_pulse = {123.912, 0.875, true},
    wep_erppc = {125.387, 1.904, true},
    wep_ppc_hit = {127.891, 1.823, true},
    wep_ppcfly = {130.314, 2.372, true},
    wep_laser_hit = {133.286, 0.322, true},
    wep_erlaser_hit = {134.208, 0.378, true},
    wep_pulselaser_hit = {135.186, 0.673, true},
    wep_flame_beg = {136.460, 1.195, true},
    wep_flame_loop = {138.255, 0.932, true},
    wep_mgun = {139.787, 0.113, true},
    wep_mortar = {140.501, 1.411, true},
    wep_gauss = {142.511, 2.020, true},
    wep_ac10 = {145.131, 1.029, true},
    wep_uac10 = {146.760, 0.871, true},
    wep_ac_hit = {148.232, 0.949, true},
    wep_ams_fire = {149.780, 0.113, true},
    wep_ams_hit = {150.493, 1.300, true},
    wep_lrm5 = {152.394, 2.450, true},
    wep_lrm10 = {155.443, 2.781, true},
    wep_lrm15 = {158.824, 3.053, true},
    wep_lrm20 = {162.477, 3.703, true},
    wep_lrm_hit = {166.780, 1.423, true},
    wep_srm2 = {168.803, 2.316, true},
    wep_srm4 = {171.719, 2.533, true},
    wep_srm6 = {174.852, 2.655, true},
    wep_narc_hit = {178.107, 0.427, true},
    ammo_reload = {179.133, 1.042, true},
    energy_recharge = {180.775, 0.789, true},
    part_impact = {182.165, 1.003, true},
    exp_hit1 = {183.768, 1.991, true},
    exp_hit_big = {186.359, 3.698, true},
    ricochet1 = {190.657, 0.668, true},
    ricochet2 = {191.924, 1.001, true},
}
MechSoundOrder = {"step_default", "step_concrete", "step_dirt", "step_grass", "step_mud", "step_water", "step_deepwater", "step_snow", "step_metal", "engine_up", "engine_down", "engine_water", "crouch", "zoom", "crunch", "landing", "jumpjet", "flush_coolant", "falling", "fall", "collide1", "collide2", "collide3", "collide4", "collide5", "nuke", "cockpit_crack", "crushed", "losslimb", "limp", "eject_effect", "radar", "warning_beep", "heat_warning", "heat_warning1", "missilelock", "missilelockloop", "vox_powerup", "vox_shutdown_init", "vox_shutdown_warning", "vox_shutdown", "vox_shutdown_off", "vox_warning", "vox_heat_critical", "vox_destroyed", "vox_damaged", "vox_gyro_overload", "vox_gyro_ok", "vox_coolant_depleted", "vox_ammo_explosion", "vox_ecm_engaged", "vox_ammo_jettison", "vox_masc_engaged", "vox_tc_online", "vox_single_fire", "vox_group_fire", "vox_linked_fire", "vox_target_destroyed", "vox_self_destruct", "vox_low_ammo", "vox_no_ammo", "vox_name_thor", "vox_equip_gyro", "vox_equip_engine", "vox_equip_sensor", "vox_equip_ams", "vox_equip_fcs", "vox_equip_bap", "vox_equip_c3", "vox_equip_ecm", "vox_equip_sink", "vox_equip_tc", "vox_equip_jjets", "vox_equip_tag", "vox_equip_masc", "vox_wep_pulselaser", "vox_wep_erlaser", "vox_wep_ppc", "vox_wep_erppc", "vox_wep_flamer", "vox_wep_gauss", "vox_wep_ac", "vox_wep_mgun", "vox_wep_lrm", "vox_wep_srm", "vox_wep_narc", "vox_wep_streak", "wep_laser_large", "wep_laser_medium", "wep_laser_small", "wep_laser_on", "wep_pulse", "wep_erppc", "wep_ppc_hit", "wep_ppcfly", "wep_laser_hit", "wep_erlaser_hit", "wep_pulselaser_hit", "wep_flame_beg", "wep_flame_loop", "wep_mgun", "wep_mortar", "wep_gauss", "wep_ac10", "wep_uac10", "wep_ac_hit", "wep_ams_fire", "wep_ams_hit", "wep_lrm5", "wep_lrm10", "wep_lrm15", "wep_lrm20", "wep_lrm_hit", "wep_srm2", "wep_srm4", "wep_srm6", "wep_narc_hit", "ammo_reload", "energy_recharge", "part_impact", "exp_hit1", "exp_hit_big", "ricochet1", "ricochet2", "ui_rollover", "ui_select", "ui_icon_select", "ui_icon_rollover", "ui_error", "ui_move"}
-- the power up announcement is several phrases run together. These are where each one starts and ends inside the clip (seconds), so
-- a pause can be put between them
VoxSplit = {
    vox_powerup = {{0.06, 1.96}, {2.07, 3.06}, {3.21, 6.85}, {7.0, 7.99}},
}
for name, parts in pairs(VoxSplit) do
    for i, p in ipairs(parts) do MechSoundSprite[name .. "_" .. i] = {MechSoundSprite[name][1] + p[1], p[2] - p[1]} end
end
-- how long the announcement takes with the pauses in, used to work out how long the mech stays frozen
function VoxLength(name)
    local parts = VoxSplit[name]
    if not parts then return MechSoundSprite[name] and MechSoundSprite[name][2] or 0 end
    local t = 0
    for i, p in ipairs(parts) do t = t + (p[2] - p[1]) end
    return t + VoxGap * (#parts - 1)
end
TestKey = KEY_O or 25       -- opens the sound test menu (25 is O)
MenuKey = KEY_I or 19         -- key that opens the mech lab menu while you are seated (19 is I)
ShowDirection = true        -- compass dial on the screen: white mark = where the torso faces, orange arrow = where the legs point
local DirX, DirY, DirSize = 0.5, 0.80, 48   -- dial position as a share of the screen width and height, and its radius in pixels
CenterCross = true          -- small cross in the middle of the screen, that is where you are aiming
CrossColor = Color(255, 255, 255, 230)
-- Part viewer, for checking one body part at a time. Put a part name from the list below here to show only that part, with a cross
-- and a label on its pivot (the point it turns around). "" shows everything.
ShowOnly = ""
PartList = {"hip", "torso", "head", "rarm", "rhand", "larm", "lhand", "rthigh", "rcalf", "rfoot", "lthigh", "lcalf", "lfoot"}
-- Walking animation (meters)
StrideMax = 2.2             -- how far each foot reaches forward and back at full speed (longer strides mean slower steps)
StrideFastKph = 30          -- above this speed (kph on the speedometer) the stride keeps getting longer
StrideFastPerKph = 0.05    -- meters of extra reach per kph above that
CrouchMax = 1.0               -- most the hips are allowed to sink, in meters. Longer strides are cut short rather than squatting deeper
LegReach = 0.97              -- share of the full leg length the long strides are allowed to use, the hips sink to make up the rest
StrideFastMax = 4.0         -- longest reach, the legs can't stretch much further than this
StrideMin = 0.6             -- the same at a crawl
GaitFade = 2.5              -- how fast the walk fades out after stopping, per second, lower is a longer glide into the stand pose
StanceFrac = 0.6            -- how much of each step the foot is planted. Above 0.5 means both feet touch down together for a moment
AnimSpeed = 1.0             -- leg cycle rate, 1 plants the feet exactly (no sliding), other values make them slide
FootGround = true           -- feet are placed on the ground height under them, so hills and ledges raise and lower each foot
FootSmooth = 20             -- how fast a foot follows changes in ground height
WeaponGroups = false           -- false: each number key picks one weapon. true: each number key picks a group of weapons, set by the group field in the Weapons list (group = 1 for key 1 and so on), and left mouse fires the whole group at once
GroupNames = {"Lasers", "PPCs", "Autocannons", "Missiles", "Pulse Lasers", "Machine Guns", "Group 7", "Group 8", "Group 9"}   -- what each group is called on the weapon list
TurnRadiusSq = false           -- false keeps the knee and tier turn radius above. A number makes the radius one smooth curve of speed: TurnRadiusMin + TurnRadiusPerKph * kph + TurnRadiusSq * kph squared, in meters, and the knee and tier settings do nothing
RunCurve = false              -- false switches to the run at RunKph. A number blends the walk into the run smoothly over the whole speed range: 1 is even, higher saves the run for high speed. RunKph and RunBlend do nothing then
TurnFootMatch = 0             -- in a turn each foot covers its own ground: the inside foot takes shorter steps (or steps backward in a tight turn), the outside foot longer ones. 0 gives both feet the same straight strides, which slide in tight turns
TurnBank = 6                  -- degrees the body leans into a turn at speed, scaled by how hard it is turning. 0 turns it off, a negative number leans the other way
BankRef = 6                   -- the sideways pull (speed times turn rate) that counts as a full lean. Lower leans more easily
ToeCurl = 0                -- degrees the four toes bend down while a foot swings through the air, most in the middle of the swing where it passes closest to the body. Stronger in the run. 0 keeps the toes straight
FootTilt = 0               -- degrees the foot tips at the end of a stride: toes up when it lands out in front (heel first), toes down as it leaves behind. 0 keeps the feet flat
FootTwistMax = 50          -- most a planted foot can stay turned relative to the legs, degrees
TurnStepAngle = 25         -- turning on the spot: the feet shuffle, one small step per this many degrees of turn
TurnLift = 0.35            -- how high a foot lifts for those shuffle steps
LeanMax = 9                -- degrees the body leans forward at top speed (half of that going backwards)
LeanRock = 1.2              -- degrees of rocking with each step
TorsoLevel = 0.5            -- how much the torso stays level while the pelvis leans, 0 leans with it, 1 stays level
StepLift = 0.8              -- how high a foot lifts
CrouchDrop = 0.75           -- how far the hips sink while walking so the knees can bend
ArmFirepoints = {rarm = "firepoint01", larm = "firepoint02"}   -- the firepoint of each arm that the arm aims, the barrel the arm points at the cursor
KneeBack = false                 -- true for reverse knees (chicken walkers like the Bushwacker): the knee points backward and the lower leg slants forward
ShinLen = false                  -- meters from the knee to the ankle, for legs whose model pose is not straight. false works it out from the skeleton
StandDrop = 0                    -- meters the hips stand lower than in the model's own pose, for legs that are bent standing
ToeYaw = {180, 90, 0, -90}       -- degrees each toe (toe01 to toe04) is turned from the model's pose, only used by mechs with toes
BobAmp = 0.3                -- up and down bounce of the hips, total height in meters from lowest to highest
SwayShift = 0.08            -- meters the upper body shifts sideways over the planted foot
SwayRoll = 1                -- degrees the upper body tilts sideways with each step
RunKph = 999                -- above this speed (kph) the walk turns into a run: the feet stay planted for less of each step, so there is a moment with both in the air. 999 keeps it a walk
RunBlend = 15               -- kph over which the walk eases into the run
RunStance = 0.4             -- share of each step a foot is planted at full run, under 0.5 means both feet are in the air for a moment
RunLift = 1.6               -- how much higher the feet lift in the run, as a multiple of StepLift
RunBob = 2.0                -- how much more the hips bounce in the run, as a multiple of BobAmp
RunHop = 0                   -- timing of the hip bounce in the run. 1 puts the highest point of each bounce in the middle of the moment both feet are in the air (like a sprinter) and the lowest over the planted foot. 0 is the walk timing, highest over the planted foot. It blends in with the run
TurnToeCurl = 12             -- degrees the toes bend down while a foot lifts for a turn on the spot. Walking and running use ToeCurl, and it fades from this to ToeCurl as the mech picks up speed
TorsoWeaponYaw = 15           -- how far to each side of the torso heading a torso or head weapon can swing toward the cursor, degrees. Past that it stays on this limit and keeps following as far as it can
TorsoAimTol = 0.9994         -- how closely a torso weapon has to point at the cursor spot before its shot goes to that exact spot (1 is exact, 0.9994 is about 2 degrees)
ArmAimTol = 0.9976          -- how closely an arm has to point at the cursor spot before its shots go to that exact spot (1 is exact, 0.9976 is about 4 degrees). Further off than that the shot just follows the barrel, so the arm limits still count
RunLean = 1.3               -- how much further the body leans forward in the run, as a multiple of LeanMax
-- how far into the run the gait is at this speed: returns the planted share of a step and a 0 to 1 blend
function RunAt(kph)
    local k = RunCurve and math.min(1, math.max(0, kph / MaxSpeedKph)) ^ RunCurve or math.max(0, math.min(1, (kph - RunKph) / math.max(RunBlend, 0.1)))
    k = k * k * (3 - 2 * k)
    return StanceFrac + (RunStance - StanceFrac) * k, k
end
StrideCurve = 0             -- 0 uses the stride settings above. Above 0 the stride grows smoothly with speed from StrideMin to StrideFastMax, 1 is a straight line, higher keeps strides short for longer
LiftGain = 0                -- extra foot lift at top speed, as a multiple of StepLift. The lift grows with speed, so a run lifts the feet much higher than a walk and they land further out
LiftCurve = 1.5             -- how the extra lift builds up: 1 is a straight line, higher keeps a jog low and saves most of it for full speed
-- stride length (meters) and foot lift multiplier at a speed in meters per second
function StrideAt(v)
    if StrideCurve > 0 then
        return StrideMin + (StrideFastMax - StrideMin) * math.min(1, v / (MaxSpeedKph / 3.6)) ^ StrideCurve
    end
    local A = math.max(StrideMin, math.min(StrideMax, StrideMin + v * 0.25))
    return math.min(A + StrideFastPerKph * math.max(0, v * 3.6 - StrideFastKph), StrideFastMax)
end
function LiftMul(v)
    return 1 + LiftGain * math.min(1, v / (MaxSpeedKph / 3.6)) ^ LiftCurve
end

-- Debug switches. Set one to true to see its lines. Errors and failures always print.
DebugFlags = {
    startup = false,   -- client start, mesh and texture loading
    status  = false,   -- the once a second position and speed line
}
local quietPatterns = {
    {"^pos ", "status"}, {"mesh built", "startup"}, {"texture loaded", "startup"}, {"client started", "startup"}, {"^seat created", "startup"},
}
local function routine(msg)
    msg = tostring(msg):gsub("^CLIENT: ", "")
    for _, p in ipairs(quietPatterns) do
        if msg:find(p[1]) then return not DebugFlags[p[2]] end
    end
    return false
end
local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end
local function angDiff(target, current)
    return ((target - current + 180) % 360) - 180
end

-- death: how far the mech has toppled backwards, in degrees, t seconds after it was destroyed. Both the server (the seat) and the clients (the body) use it
Death = {}
function DeathFall(t)
    if t <= 0 then return 0 end
    local u = t / DeathFallTime
    if u < 1 then return 90 * u * u end
    local a = t - DeathFallTime
    return 90 - DeathBounce * math.exp(-5 * a) * math.abs(math.sin(9 * a))
end
-- falling over forward after a hard landing: down on its face, rests, then gets back up. Returns degrees, 0 once it is standing again
TumbleTotal = TumbleFallTime + TumbleStay + TumbleRiseTime
-- the whole fall and getting up as one set of numbers for a time t after the landing: fall is the body angle in degrees, tw twists the torso,
-- sh and el are the shoulder and elbow pitch of the arms, tuck is how far the right leg is drawn up under it to push
function TumblePose(t)
    local P = {fall = 0, tw = 0, sh = 0, el = 0, tuck = 0}
    if t <= 0 or t >= TumbleTotal then return P end
    local function sm(x) x = clamp(x, 0, 1) return x * x * (3 - 2 * x) end
    if t < TumbleFallTime then
        local u = t / TumbleFallTime
        P.fall = 90 * u * u
        P.sh = -60 * sm(u)                       -- arms go out to catch it
    else
        local a = t - TumbleFallTime
        if a < TumbleStay then
            P.fall = 90 - DeathBounce * math.exp(-5 * a) * math.abs(math.sin(9 * a))
            P.sh = -60
        else
            local u = (a - TumbleStay) / TumbleRiseTime
            if u < 0.25 then                      -- plant the hands, draw the right leg up, twist the shoulders
                local k = sm(u / 0.25)
                P.fall, P.sh, P.tuck, P.tw = 90, -60 - 25 * k, k, 25 * k
            elseif u < 0.65 then                  -- push the chest up off the ground
                local k = sm((u - 0.25) / 0.4)
                P.fall, P.sh, P.tuck, P.tw = 90 - 55 * k, -85 + 25 * k, 1, 25 - 35 * k
            else                                  -- the leg drives it upright and everything unwinds
                local k = sm((u - 0.65) / 0.35)
                P.fall, P.sh, P.tuck, P.tw = 35 * (1 - k), -60 * (1 - k), 1 - k, -10 * (1 - k)
            end
        end
    end
    P.el = 0.25 * P.sh
    return P
end
function TumbleAngle(t) return TumblePose(t).fall end
-- dir is -1 for falling backwards (destroyed), 1 for forwards (a hard landing)
function Death.setup(pos, yaw, fall, dir)
    Death.fall = fall
    Death.dir = dir
    Death.ang = Angle(0, yaw, 0)
    if dir > 0 then Death.piv = pos + Death.ang:getForward() * TumblePivotFront * UnitsPerMeter
    else Death.piv = pos - Death.ang:getForward() * DeathPivotBack * UnitsPerMeter end
end
function Death.xf(p, a)
    if (Death.fall or 0) <= 0 then return p, a end
    local lp, la = worldToLocal(p, a, Death.piv, Death.ang)
    local np, na = localToWorld(lp, la, Death.piv, Angle(Death.dir * Death.fall, Death.ang.y, 0))
    return np - Vector(0, 0, DeathSink * UnitsPerMeter * Death.fall / 90), na
end
-- sounds on the way down: seconds after the blast, sprite name, true if it is a voice line
TumbleSounds = {
    {TumbleFallTime, "landing"}, {TumbleFallTime + 0.05, "collide3"},
    {TumbleFallTime + TumbleStay, "crouch"},
}
DeathSounds = {
    {0, "exp_hit_big"}, {0.15, "vox_destroyed", true}, {0.3, "wep_flame_beg"}, {0.5, "losslimb"},
    {0.6, "falling"}, {DeathFallTime, "landing"}, {DeathFallTime + 0.05, "crushed"}, {DeathFallTime + 0.1, "collide3"},
}
-- ============================================================
-- WEAPON LIBRARY: turns what is mounted in the mech lab into the weapons that actually fire. Every mech uses it, so any weapon from the
-- lab works on any mech. Each lab weapon is a ready-made look (art) plus a few changes (range, recharge, number of missiles and so on)
-- ============================================================
WeaponLib = {art = {}, map = {}}
do
    local L = WeaponLib
    L.art.laserL = {
        kind = "laser",
            cool = 3.0, range = 600, speed = 0, hitRadius = 0,
            beamTime = 0.2,           -- seconds the beam stays on
            beamWidth = 16,           -- units
            beamColor = Color(70, 140, 255),
            fire = "wep_laser_large", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
            flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.2,
            impact = "spark", impactColor = Color(255, 120, 90), impactSize = 90, impactTime = 0.5, circleSize = 1.5
    }
    L.art.laserM = {
        kind = "laser",
            cool = 2.5, range = 360, speed = 0, hitRadius = 0,
            beamTime = 0.175, beamWidth = 12, beamColor = Color(80, 255, 110),
            fire = "wep_laser_medium", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
            flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.2,
            impact = "spark", impactColor = Color(120, 255, 140), impactSize = 70, impactTime = 0.5, circleSize = 1.2,
    }
    L.art.laserS = {
        kind = "laser",
            cool = 2.0, range = 240, speed = 0, hitRadius = 0,
            beamTime = 0.125, beamWidth = 9, beamColor = Color(255, 60, 50),
            fire = "wep_laser_small", hitSound = "wep_erlaser_hit", equip = "vox_wep_erlaser",
            flashColor = Color(255, 110, 90), flashSize = 100, flashTime = 0.15,
            impact = "spark", impactColor = Color(255, 90, 70), impactSize = 55, impactTime = 0.4, circleSize = 1,
    }
    L.art.erL = {
        kind = "laser",
            cool = 3.0, range = 800, speed = 0, hitRadius = 0,
            beamTime = 0.2,           -- seconds the beam stays on
            beamWidth = 16,           -- units
            beamColor = Color(70, 140, 255),
            fire = "wep_laser_large", hitSound = "wep_laser_hit", equip = "vox_wep_erlaser",
            flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.2,
            impact = "spark", impactColor = Color(255, 120, 90), impactSize = 90, impactTime = 0.5, circleSize = 1.5
    }
    L.art.ppc = {
        kind = "ppc",
            cool = 2.5,               -- seconds between shots
            range = 2000,             -- meters
            speed = 650,              -- bolt speed in meters per second, slowed by the mech's time scale
            hitRadius = 3,            -- meters, the bolt is big and counts as hitting anything this close to its path
            length = 9,               -- meters of glowing bolt behind the head
            fire = "wep_erppc", hitSound = "wep_ppc_hit", equip = "vox_wep_erppc",
            flashColor = Color(130, 180, 255), flashSize = 300, flashTime = 0.25,
            impact = "spark", impactColor = Color(120, 170, 255), impactSize = 200, impactTime = 1.0,
            circleSize = 6,           -- meters, the circle left at the hit point, it grows and fades over 1 second
    }
    L.art.gauss = {
        kind = "gauss",
            cool = 3.0, range = 880, speed = 1000, length = 14, hitRadius = 0.5,
            fire = "wep_gauss", hitSound = "wep_ac_hit", equip = "vox_wep_gauss",
            flashColor = Color(190, 230, 255), flashSize = 360, flashTime = 0.2,
            impact = "spark", impactColor = Color(190, 230, 255), impactSize = 140, impactTime = 0.6, circleSize = 3,
    }
    L.art.ac10 = {
        kind = "ac",
            cool = 1.5, range = 650, speed = 800, length = 8, hitRadius = 0.3,
            burst = 10,               -- shells fired in a row
            burstGap = 0.05,          -- seconds between shells
            scatter = 0.4,            -- degrees each shell can wander off the aim line
            soundEvery = 3,           -- play the cannon sound on every Nth shell
            fire = "wep_ac10", hitSound = "wep_ac_hit", equip = "vox_wep_ac",
            flashColor = Color(255, 170, 60), flashSize = 300, flashTime = 0.15,
            impact = "boom", impactColor = Color(255, 160, 60), impactSize = 110, impactTime = 0.7, circleSize = 2.5,
    }
    L.art.ac20 = {
        kind = "ac",
            cool = 2.0, range = 400, speed = 800, length = 10, hitRadius = 0.4,
            burst = 20, burstGap = 0.03, scatter = 0.5, soundEvery = 5,
            flashEvery = 5,           -- muzzle flash on every Nth shell only
            impactEvery = 4,          -- hit effect and circle on every Nth shell only, this is what made it lag
            firePitch = 0.85,         -- the cannon sound is the AC/10's, played deeper
            fire = "wep_ac10", hitSound = "wep_ac_hit", equip = "vox_wep_ac",
            flashColor = Color(255, 160, 50), flashSize = 380, flashTime = 0.2,
            impact = "boom", impactColor = Color(255, 150, 50), impactSize = 150, impactTime = 0.8, circleSize = 3.5,
    }
    L.art.uac5 = {
        kind = "ac",
            cool = 1.0, range = 650, speed = 800, length = 8, hitRadius = 0.3,
            burst = 6,               -- shells fired in a row
            burstGap = 0.05,          -- seconds between shells
            scatter = 0.4,            -- degrees each shell can wander off the aim line
            soundEvery = 3,           -- play the cannon sound on every Nth shell
            fire = "wep_ac10", hitSound = "wep_ac_hit", equip = "vox_wep_ac",
            flashColor = Color(255, 170, 60), flashSize = 300, flashTime = 0.15,
            impact = "boom", impactColor = Color(255, 160, 60), impactSize = 110, impactTime = 0.7, circleSize = 2.5
    }
    L.art.mg = {
        kind = "ac",
            cool = 0.15, range = 600, speed = 800, length = 3, hitRadius = 0.1,   -- fires constantly while held, no recharge bar (ammo comes later)
            noBar = true, burst = 3, burstGap = 0.05, scatter = 1.2, soundEvery = 2, flashEvery = 3,
            fire = "wep_mgun", hitSound = "ricochet1", equip = "vox_wep_mgun",
            flashColor = Color(255, 200, 90), flashSize = 40, flashTime = 0.05,
            impact = "flash", impactColor = Color(255, 200, 120), impactSize = 25, impactTime = 0.15, impactGap = 0.12, circleSize = 0
    }
    L.art.lrm = {
        kind = "lrm", homing = true,    -- homing: flies to the marked target (middle mouse), or the aim point with none
            cool = 4.0, range = 3000, speed = 60, hitRadius = 1,
            salvo = 20,               -- missiles per launch, when each one leaves is LrmDelay above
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
            inheritTime = 5,          -- seconds the missiles carry the mech's speed from the moment they launch, fading out evenly, then they fly at their own speed
            spread = 5,               -- meters the missiles fan out sideways
            scatter = 1,              -- degrees, seen from the launcher, that each missile can end off the target point so they don't all hit one spot
            trail = 12,               -- trail segments behind each missile
            fire = "wep_lrm20", hitSound = "wep_lrm_hit", equip = "vox_wep_lrm",
            flashColor = Color(255, 200, 120), flashSize = 260, flashTime = 0.3,
            impact = "boom", impactColor = Color(255, 150, 50), impactSize = 100, impactTime = 0.8, circleSize = 3,
    }
    L.art.pulseL = {
        kind = "pulse",
            cool = 0.05, range = 800, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
            heatShot = 0.025, heatCool = 0.2, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
            beamTime = 0.15, beamWidth = 16, beamColor = Color(70, 140, 255),
            fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
            flashColor = Color(120, 170, 255), flashSize = 160, flashTime = 0.1,
            impact = "spark", impactColor = Color(70, 140, 255), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    }
    L.art.pulseM = {
        kind = "pulse",
            cool = 0.05, range = 500, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
            heatShot = 0.0225, heatCool = 0.25, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
            beamTime = 0.15, beamWidth = 12, beamColor = Color(80, 255, 110),
            fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
            flashColor = Color(120, 255, 150), flashSize = 130, flashTime = 0.1,
            impact = "spark", impactColor = Color(80, 255, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    }
    L.art.pulseS = {
        kind = "pulse",
            cool = 0.05, range = 340, speed = 0, hitRadius = 0,   -- cool here is the time between pulses while the button is held
            heatShot = 0.025, heatCool = 0.3, heatResume = 0,    -- heat added per pulse, heat lost per second, heat it has to drop to before it fires again after an overheat (0 is fully cold)
            beamTime = 0.15, beamWidth = 8, beamColor = Color(255, 235, 110),
            fire = "wep_laser_on", soundGap = 0.26, soundKey = "pulse", hitSound = "wep_pulselaser_hit", equip = "vox_wep_pulselaser",
            flashColor = Color(255, 240, 150), flashSize = 90, flashTime = 0.1,
            impact = "spark", impactColor = Color(255, 235, 110), impactSize = 60, impactTime = 0.3, impactGap = 0.3, circleSize = 0.8
    }
    -- the weapons that are in the game and show up in the mech lab list. The rest are listed below but stay hidden until they are made
    L.ready = {Laser_Large = true, Laser_Medium = true, ERLaser_Small = true, ERLaser_Large = true, ERPPC = true, AC10 = true, AC20 = true, GaussRifle = true, UltraAC5 = true, MGUN = true, LRM5 = true, LRM10 = true, LRM15 = true, LRM20 = true, PulseLaser_Large = true, PulseLaser_Medium = true, ERLaser_Medium = true, AC5 = true, UltraAC20 = true, SRM4 = true, NARC = true}
    for _, k in ipairs(TestWeapons or {}) do L.ready[k] = true end
    for _, e in ipairs(TestLoadout or {}) do L.ready[e[1]] = true end   -- extra lab weapons a chip turns on for testing (TestWeapons in the chip settings)
    local function lrm(n, cool, snd, flash, extra)
        local o = {salvo = n, cool = cool, fire = snd, flashSize = flash}
        for k, v in pairs(extra or {}) do o[k] = v end
        return {"lrm", o, 4}
    end
    -- short range rockets: flat and fast, they fly to the marked target or the aim point
    local function srm(n, cool, snd, homing, range, extra)
        local o = {salvo = n, cool = cool, fire = snd, equip = "vox_wep_srm", homing = homing, range = range or 360, speed = homing and 110 or 150,   -- the streaks are slower and turn hard
            arc = 0, arcMin = 0, arcMax = 0, straight = 0.15, fuel = 1.6, turnRate = homing and 140 or 0, spreadAng = 2, launchPitch = 0,
            minFlight = 0.5, spread = 1.5, scatter = 1.5, trail = 8, flashSize = 150, missileRadius = 0.15, impactSize = 60, circleSize = 1.5}
        for k, v in pairs(extra or {}) do o[k] = v end
        return {"lrm", o, 4}
    end
    local orange = Color(255, 150, 40)
    L.map = {
        ERLaser_Large = {"erL", {range = 1000}, 1},
        ERLaser_Medium = {"laserM", {range = 600, cool = 2.5}, 1},
        ERLaser_Small = {"laserS", {}, 1},
        Laser_Large = {"laserL", {}, 1},
        Laser_Medium = {"laserM", {}, 1},
        Flamer = {"laserS", {cool = 0.4, range = 120, beamTime = 0.35, beamWidth = 14, beamColor = orange, fire = "wep_flame_beg", equip = "vox_wep_flamer",
            flashColor = orange, impactColor = orange, impactSize = 40}, 1},
        TAG = {"laserS", {cool = 1.0, range = 700, beamTime = 0.3, beamWidth = 3, beamColor = Color(255, 70, 70), flashSize = 40, impactSize = 20, circleSize = 0.5}, 1},
        ERPPC = {"ppc", {}, 2},
        PPC = {"ppc", {cool = 3.0, range = 720, hitRadius = 2.5, speed = 600, equip = "vox_wep_ppc"}, 2},
        Laser_Small = {"ppc", {cool = 2.0, range = 520, hitRadius = 2, speed = 800, length = 5, flashSize = 200, circleSize = 4}, 2},
        PulseLaser_Small = {"ppc", {cool = 3.5, range = 850, hitRadius = 3.5, length = 11, flashSize = 360, circleSize = 7}, 2},
        PulseLaser_Large = {"pulseL", {}, 5},
        PulseLaser_Medium = {"pulseM", {}, 5},
        AC10 = {"ac10", {}, 3},
        AC20 = {"ac20", {}, 3},
        AC5 = {"gauss", {cool = 2.0, range = 680, length = 10}, 3},
        AC2 = {"gauss", {cool = 2.5, range = 740, speed = 900, length = 10}, 3},
        GaussRifle = {"gauss", {}, 3},
        LB2XAC = {"gauss", {cool = 2.0, range = 980, length = 10}, 3},
        LB5XAC = {"uac5", {cool = 0.6, range = 720, burst = 3, length = 5, flashSize = 160}, 3},
        LB10XAC = {"ac10", {cool = 2.0, range = 450, burst = 10, burstGap = 0.01, scatter = 2.5, length = 4, soundEvery = 10, flashEvery = 10, impactEvery = 3}, 3},
        LB20XAC = {"ac20", {range = 30, burst = 14, scatter = 7, length = 4}, 3},
        UltraAC2 = {"uac5", {cool = 0.5, range = 1200, burst = 2, length = 5, flashSize = 160}, 3},
        UltraAC5 = {"uac5", {fire = "wep_uac10", firePitch = 1.3}, 3},
        UltraAC10 = {"uac5", {cool = 1.2, range = 600, burst = 10, length = 9, scatter = 0.5, flashSize = 340, fire = "wep_uac10", impactEvery = 2}, 3},
        UltraAC20 = {"ac20", {cool = 1.8, range = 360}, 3},
        MGUN = {"mg", {}, 6},
        NARC = {"mg", {cool = 0.3, range = 625, burst = 5, length = 6, flashSize = 70, soundEvery = 3}, 6},
        LRM5 = lrm(5, 2.0, "wep_lrm5", 200),
        LRM10 = lrm(10, 3.0, "wep_lrm10", 260),
        LRM15 = lrm(15, 3.5, "wep_lrm15", 260),
        LRM20 = lrm(20, 4.0, "wep_lrm20", 260),
        SRM2 = lrm(12, 3.0, "wep_lrm10", 220, {range = 650}),
        StreakSRM2 = lrm(5, 5.0, "wep_lrm5", 220, {range = 1200, speed = 90}),
        SRM4 = srm(4, 2.5, "wep_srm4", false),
        SRM6 = srm(6, 3.0, "wep_srm6", false, nil, {spreadAng = 0.4, spread = 0.4, scatter = 0.3, turnRate = 7}),   -- nearly straight, a third of the LRM turn rate
        StreakSRM4 = srm(4, 2.5, "wep_srm4", true, 480),
        StreakSRM6 = srm(6, 3.0, "wep_srm6", true, 480),
    }
    -- names as the mech lab shows them (the server does not have the lab data)
    L.names = {
        ERLaser_Large = "ER Large Laser",
        ERLaser_Medium = "ER Medium Laser",
        ERPPC = "ER PPC",
        ERLaser_Small = "ER Small Laser",
        Flamer = "Flamer",
        PulseLaser_Small = "Heavy PPCwCAP",
        Laser_Large = "Large Laser",
        PulseLaser_Large = "Large Pulse Laser",
        Laser_Medium = "Medium Laser",
        PulseLaser_Medium = "Medium Pulse Laser",
        PPC = "PPC",
        Laser_Small = "Snub-Nose PPC",
        TAG = "TAG",
        AC10 = "AC/10",
        AC20 = "AC/20",
        GaussRifle = "Gauss Rifle",
        LB2XAC = "H.A.G. 30",
        AC5 = "Heavy Gauss",
        LB10XAC = "LB 10-X AC",
        LB20XAC = "LB 20-X AC",
        LB5XAC = "Light AC2",
        MGUN = "Machine Gun",
        AC2 = "Sniper Cannon",
        UltraAC10 = "Ultra AC/10",
        UltraAC2 = "Ultra AC/2",
        UltraAC20 = "Ultra AC/20",
        UltraAC5 = "Ultra AC/5",
        SRM2 = "ATM 12",
        StreakSRM2 = "Arrow IV Cluster",
        LRM10 = "LRM 10",
        LRM15 = "LRM 15",
        LRM20 = "LRM 20",
        LRM5 = "LRM 5",
        NARC = "RAC 5",
        SRM4 = "SRM 4",
        SRM6 = "SRM 6",
        StreakSRM4 = "Streak SRM 4",
        StreakSRM6 = "Streak SRM 6",
    }
    -- one weapon for a lab entry: key from the lab library, mount number, body part
    function L.make(key, fp, loc)
        local m, name = L.map[key], L.names[key]
        if not (m and name and fp and fp > 0) then return end
        local d = {}
        for k, v in pairs(L.art[m[1]]) do d[k] = v end
        for k, v in pairs(m[2]) do d[k] = v end
        d.name, d.mount, d.zone, d.group = name, string.format("firepoint%02d", fp), loc or "torso", m[3]
        return d
    end
    -- list: entries of {lab key, mount number, body part}. Returns the weapons, nothing if none of them can be made
    function L.fromList(list)
        local out = {}
        for _, e in ipairs(list) do
            local d = L.make(e[1], e[2], e[3])
            if d then out[#out + 1] = d end
        end
        if #out > 0 then return out end
    end
    -- swaps the contents of the Weapons table in place, so everything that holds on to it sees the new weapons
    function L.apply(defs)
        for i = #Weapons, 1, -1 do Weapons[i] = nil end
        for i, d in ipairs(defs) do Weapons[i] = d end
    end
    function L.sig(list)
        local t = {}
        for i, e in ipairs(list) do t[i] = e[1] .. ":" .. e[2] .. ":" .. e[3] end
        return table.concat(t, ",")
    end
    function L.hash(s)
        local h = 7
        for i = 1, #s do h = (h * 31 + s:byte(i)) % 1000000007 end
        return tostring(h)
    end
end

UPM = UnitsPerMeter
MY = MirrorX and -1 or 1
-- skeleton and firepoints, shared so the server solver can use them
NODES = {
    hip = {"", 0, 0, 6},
    lfoot = {"hip", -0.28, 1.69, -4.61},
    rfoot = {"hip", -0.28, -1.69, -4.61},
    rthigh = {"hip", -0.28, -1.19, 0.6},
    rcalf = {"rthigh", 0, -0.5, -3.51},
    lthigh = {"hip", -0.28, 1.19, 0.6},
    lcalf = {"lthigh", 0, 0.5, -3.51},
    torso = {"hip", -0.2, 0, 0.9},
    head = {"torso", 0.68, -1.28, 3.12},
    rarm = {"torso", -0.17, -2.02, 2.32},
    rhand = {"rarm", 0, -1.28, -0.86},
    larm = {"torso", -0.17, 2.24, 2.3},
    lhand = {"larm", -0.14, 0.81, -1.15},
    butt = {"hip", -1.09, 0, -0.69},
}
-- where weapons mount, same layout as NODES
FIREPOINTS = {
    firepoint04 = {"torso", 1.59, 0.91, 3.73},
    firepoint01 = {"rhand", 3.35, -0.2, -0.55},
    firepoint02 = {"lhand", 3.14, 0.52, -0.42},
    firepoint03 = {"lhand", 3.14, 0.52, -0.94},
    firepoint05 = {"torso", 1.13, -0.65, 0.33},
    firepoint06 = {"torso", 1.13, 0.67, 0.33},
    firepoint07 = {"torso", 0.9, -1.53, 1.6},
    firepoint08 = {"torso", 0.9, 1.55, 1.6},
    firepoint09 = {"hip", 0.8, -1.54, 2.48},
}

if SERVER then

MaxSpeed = MaxSpeedKph / 3.6 * UnitsPerMeter / TimeScale   -- units per second of simulated time, the speedometer shows this times TimeScale
local S = {pos = Vector(), yaw = 0, torso = 0, speed = 0, vz = 0, aimYaw = 0, aimPitch = 0, sendAcc = 0, lastLog = 0}

local logq = {}
local function log(msg)
    if routine(msg) then return end
    logq[#logq + 1] = msg
    if #logq > 200 then table.remove(logq, 1) end
end
timer.create("logflush", 0.12, 0, function()
    local line = table.remove(logq, 1)
    if line then print(line) end
end)

-- ground height under the feet: small boxes dropped at the middle and under each foot, highest one wins, so thin strips and narrow
-- ridges are still found when the middle of the mech is over a gap
local function groundAt(x, y, zTop)
    local rt = Angle(0, S.yaw, 0):getRight()
    local h = GroundBox * UnitsPerMeter
    local best
    for _, o in ipairs({0, -1, 1}) do
        local px, py = x + rt.x * o * FootSpan * UnitsPerMeter, y + rt.y * o * FootSpan * UnitsPerMeter
        local ok, tr = pcall(function() return trace.hull(Vector(px, py, zTop), Vector(px, py, zTop - 1500), Vector(-h, -h, 0), Vector(h, h, 1), S.filter) end)
        if not ok then tr = trace.line(Vector(px, py, zTop), Vector(px, py, zTop - 1500), S.filter) end
        if tr.Hit and (not best or tr.HitPos.z > best) then best = tr.HitPos.z end
    end
    return best
end

-- ===== armor =====
Armor = {parts = {}, zoneParts = {}, lastPoll = 0, lastSend = 0}
function Armor.dbg(msg) if ArmorDebug then log("armor: " .. msg) end end
function Armor.zoneOf(lp)
    if (lp - VitalsCenter):getLength() <= VitalsRadius then return "vitals" end
    if lp.z < LegTop then return "legs" end
    if lp.z > HeadBottom then return "head" end
    if (ArmY > 0 and math.abs(lp.y) > ArmY) or (ArmY <= 0 and lp.x > ArmX) then return lp.y > 0 and "larm" or "rarm" end
    if lp.y > TorsoSide then return "ltorso" end
    if lp.y < -TorsoSide then return "rtorso" end
    return "torso"
end
function Armor.health(e)
    local h
    pcall(function() h = e:acfPropHealth() end)
    return type(h) == "number" and h or nil
end
function Armor.init()
    S.zoneDead = {}
    Armor.initCarriers()
    if not ArmorSystem then return end
    if not ArmorMount then return end
    local ok, m = pcall(function() return prop.create(S.pos, Angle(0, S.yaw, 0), "models/hunter/blocks/cube025x025x025.mdl", true) end)
    if not (ok and m and isValid(m)) then Armor.dbg("could not make the mount: " .. tostring(m)); return end
    pcall(function() m:setNoDraw(true) end)
    pcall(function() m:setSolid(false) end)
    pcall(function() m:setMass(1) end)
    Armor.mount = m
    S.filter[#S.filter + 1] = m
    Armor.dbg("mount made, parent your armor and vitals props to it")
end
-- carriers: small frozen balls the chip moves to follow each body part. Everything that has to move with a part is parented to its carrier
function Armor.initCarriers()
    Armor.carriers = {}
    -- Starfall only lets a chip spawn a few props per burst, so the carriers are made a few at a time until every part has one
    local function make()
        local missing = false
        for _, n in ipairs(PartList) do
            local have = Armor.carriers[n]
            if not (have and isValid(have)) then
                local can = true
                pcall(function() if prop.canSpawn then can = prop.canSpawn() end end)
                if not can then missing = true; break end
                local ok, c = pcall(function() return prop.create(S.pos + Vector(0, 0, 200), Angle(), "models/hunter/misc/sphere025x025.mdl", true) end)
                if ok and c and isValid(c) then
                    pcall(function() c:setColor(Color(255, 40, 40)) end)
                    pcall(function() c:setSolid(false) end)
                    if not ShowCarriers then pcall(function() c:setNoDraw(true) end) end
                    Armor.carriers[n] = c
                    S.filter[#S.filter + 1] = c
                else
                    Armor.dbg("could not make the " .. n .. " carrier yet: " .. tostring(c))
                    missing = true
                    break
                end
            end
        end
        if missing then timer.simple(0.3, make) else Armor.dbg("all carriers made") end
    end
    make()
end
-- the props can't see the client animation, so this repeats the walk bob, sway and lean on the server using the same smoothing
function Armor.mirror(dt)
    if not ArmorSystem then return {pos = S.pos, y = S.yaw, ty = S.torso, lean = 0, sway = 0, bob = 0} end
    local M = Armor.m
    if not M or M.pos:getDistance(S.pos) > 600 then
        M = {pos = S.pos, y = S.yaw, ty = S.torso, v = 0, phase = 0, lean = 0, stride = StrideMin}
        Armor.m = M
    end
    local function cd(a, b) return (a - b + 180) % 360 - 180 end
    local k = 1 - math.exp(-MechSmooth * dt)
    M.pos = M.pos + (S.pos - M.pos) * k
    M.y = M.y + cd(S.yaw, M.y) * k
    M.ty = M.ty + cd(S.torso, M.ty) * k
    local sp = S.speed * TimeScale / UnitsPerMeter
    M.v = M.v + (sp - M.v) * k
    local v = math.abs(M.v)
    local SF, rk = RunAt(v * 3.6)
    local gw = clamp(v / 0.8, 0, 1)
    local At = StrideAt(v)
    M.stride = M.stride + clamp(At - M.stride, -dt * 2.5, dt * 2.5)
    local rate = v > 0.05 and gw * AnimSpeed * math.pi * v * SF / M.stride or 0
    M.phase = (M.phase + rate * dt) % (math.pi * 2)
    local leanT = clamp(M.v / (MaxSpeedKph / 3.6), -1, 1) * (M.v >= 0 and LeanMax or LeanMax * 0.5) * (1 + (RunLean - 1) * rk) + LeanRock * gw * math.sin(M.phase * 2)
    M.lean = M.lean + (leanT - M.lean) * clamp(dt * 6, 0, 1)
    M.sway = math.cos(M.phase - math.pi * (1 + SF)) * gw
    M.bob = BobAmp * (1 + (RunBob - 1) * rk) * gw * 0.5 * math.cos(2 * (M.phase - math.pi * SF) - math.pi * rk * RunHop)
    return M
end
function Armor.moveCarriers(poses)
    for n, pa in pairs(poses) do
        local c = Armor.carriers and Armor.carriers[n]
        if c and isValid(c) then c:setPos(pa[1]); c:setAngles(pa[2]) end
    end
    if not ParentInternals then
        for _, it in ipairs(Internals) do
            local pa = poses[it.at]
            if pa and it.ent and isValid(it.ent) then
                local wp, wa = localToWorld(it.pos * UnitsPerMeter, it.ang, pa[1], pa[2])
                it.ent:setPos(wp)
                it.ent:setAngles(wa)
            end
        end
    end
end
-- looks for the props you spawned for each internal, and takes them over
function Armor.claim(poses)
    local now = timer.curtime()
    if now - (Armor.lastClaim or 0) < ClaimEvery then return end
    Armor.lastClaim = now
    Armor.taken = Armor.taken or {}
    for _, it in ipairs(Internals) do
        if not it.ent and not it.done then
            local carrier = Armor.carriers and Armor.carriers[it.at]
            local pa = poses[it.at]
            if carrier and isValid(carrier) and pa then
                local ok, list = pcall(function()
                    return find.byModel(it.model, function(e)
                        if not isValid(e) or e:getOwner() ~= owner() or Armor.taken[e] then return false end
                        local par = e:getParent()
                        if par and isValid(par) then return false end
                        return e:getPos():getDistance(S.pos) < ClaimRadius * UnitsPerMeter
                    end)
                end)
                local e = ok and list and list[1]
                if e and isValid(e) then
                    Armor.taken[e] = true
                    pcall(function() e:getPhysicsObject():enableMotion(false) end)
                    local wp, wa = localToWorld(it.pos * UnitsPerMeter, it.ang, pa[1], pa[2])
                    e:setPos(wp)
                    e:setAngles(wa)
                    if ParentInternals then pcall(function() e:setParent(carrier) end) end
                    S.filter[#S.filter + 1] = e
                    it.ent = e
                    it.max = Armor.health(e)
                    Armor.dbg("took over " .. it.name .. " (" .. it.model .. ")" .. (it.max and "" or ", no health reading here, it will only count as destroyed when it is gone"))
                end
            end
        end
    end
end
function Armor.checkInternals()
    for _, it in ipairs(Internals) do
        if it.ent and not it.done then
            local dead = not isValid(it.ent)
            if not dead then
                local h = Armor.health(it.ent)
                if h and it.max and it.max > 0 and h <= it.max * InternalDeadFrac then dead = true end
            end
            if dead then
                it.done = true
                S.zoneDead[it.name] = true
                Armor.dbg(it.name .. " destroyed")
                Armor.send(it.name)
                if it.kills then Armor.kill() end
            end
        end
    end
end
-- chat commands for placing the internals, only you can use them. Type them in chat while looking at the mech:
--   !int                           lists every internal as a line you can paste into the Internals table
--   !int gun100                    shows one
--   !int gun100 0.4 -2.3 2.6       moves it to x y z (meters in the torso frame: x forward, y left, z up). Add pitch yaw roll after to turn it
--   !int gun100 + 0 0 0.2          moves it by that much instead (a + after the name). Add three more numbers to turn it by that much
function Armor.fmt(it)
    local function f(v) return ("%.2f"):format(v) end
    return ('{name = "%s", model = "%s", at = "%s", pos = Vector(%s, %s, %s), ang = Angle(%s, %s, %s)%s},'):format(it.name, it.model, it.at,
        f(it.pos.x), f(it.pos.y), f(it.pos.z), f(it.ang.p), f(it.ang.y), f(it.ang.r), it.kills and ", kills = true" or "")
end
function Armor.cmd(text)
    local a = {}
    for w in text:gmatch("%S+") do a[#a + 1] = w end
    if a[1] ~= "!int" then return false end
    if not a[2] or a[2] == "list" then
        for _, it in ipairs(Internals) do log(Armor.fmt(it) .. (it.ent and "" or "   -- not found yet")) end
        return true
    end
    local it
    for _, q in ipairs(Internals) do if q.name == a[2] then it = q end end
    if not it then log("no internal called " .. a[2]); return true end
    local rel = a[3] == "+"
    local n = {}
    for i = rel and 4 or 3, #a do n[#n + 1] = tonumber(a[i]) end
    if #n >= 3 then
        local p, r = it.pos, it.ang
        if rel then
            it.pos = Vector(p.x + n[1], p.y + n[2], p.z + n[3])
            if #n >= 6 then it.ang = Angle(r.p + n[4], r.y + n[5], r.r + n[6]) end
        else
            it.pos = Vector(n[1], n[2], n[3])
            if #n >= 6 then it.ang = Angle(n[4], n[5], n[6]) end
        end
    end
    log(Armor.fmt(it))
    return true
end
function Armor.kill()
    S.dead = true; S.off = true; S.crouch = false
    S.zoneDead.vitals = true
    Armor.send("vitals")
end
function Armor.scan()
    local m = Armor.mount
    if not (m and isValid(m)) then return end
    local ok, kids = pcall(function() return m:getChildren() end)
    if not (ok and kids) then
        if not Armor.noKids then Armor.noKids = true; Armor.dbg("can not list the mount's children here: " .. tostring(kids)) end
        return
    end
    local added = false
    for _, e in ipairs(kids) do
        if isValid(e) and not Armor.parts[e:entIndex()] then
            local lp = m:worldToLocal(e:getPos()) / UnitsPerMeter
            local z = Armor.zoneOf(lp)
            local part = {ent = e, zone = z, max = Armor.health(e)}
            Armor.parts[e:entIndex()] = part
            Armor.zoneParts[z] = Armor.zoneParts[z] or {}
            table.insert(Armor.zoneParts[z], part)
            S.filter[#S.filter + 1] = e
            added = true
            if not part.max and not Armor.noHealth then
                Armor.noHealth = true
                Armor.dbg("no health reading on this prop, parts will only be noticed when they are destroyed")
            end
        end
    end
    if added then
        local line = {}
        for z, list in pairs(Armor.zoneParts) do line[#line + 1] = z .. " " .. #list end
        table.sort(line)
        Armor.dbg("tracking " .. table.concat(line, ", "))
    end
end
function Armor.detach(part, why)
    part.done = why
    local e = part.ent
    if why == "detached" and isValid(e) then
        pcall(function() e:unparent() end)
        pcall(function() e:setSolid(true) end)
        pcall(function()
            local po = e:getPhysicsObject()
            po:enableMotion(true)
            po:wake()
            local out = (e:getPos() - Armor.mount:getPos()):getNormalized() + Vector(0, 0, 0.5)
            po:applyForceCenter(out * po:getMass() * DetachKick * UnitsPerMeter)
        end)
    end
    Armor.dbg(string.format("a %s part %s", part.zone, why))
end
function Armor.tick()
    local now = timer.curtime()
    if now - Armor.lastPoll < ArmorPoll then return end
    Armor.lastPoll = now
    Armor.checkInternals()
    Armor.scan()
    for z, list in pairs(Armor.zoneParts) do
        local lost = 0
        for _, part in ipairs(list) do
            if not part.done then
                if not isValid(part.ent) then
                    Armor.detach(part, "destroyed")
                else
                    local h = Armor.health(part.ent)
                    if h and part.max and part.max > 0 and h <= part.max * DetachFrac then Armor.detach(part, "detached") end
                end
            end
            if part.done then lost = lost + 1 end
        end
        local dead
        if z == "vitals" then dead = lost >= math.min(VitalsNeeded, #list) else dead = lost >= #list end
        if dead and not S.zoneDead[z] then
            S.zoneDead[z] = true
            Armor.dbg(z .. " destroyed")
            if z == "vitals" then S.dead = true; S.off = true; S.crouch = false end
            Armor.send(z)
        end
    end
    -- late joiners and anyone who missed it hear about destroyed zones again now and then
    if now - Armor.lastSend > 5 then
        Armor.lastSend = now
        for z in pairs(S.zoneDead) do Armor.send(z) end
    end
end
function Armor.send(z)
    net.start("thorzone")
    net.writeString(z)
    net.writeBool(S.zoneDead[z] == true)
    net.send()
end

-- ===== pose solver, server side =====
-- The walk cycle, legs, torso and arms are worked out here every tick, and every body part has a carrier prop that is moved to its pose.
-- The clients only copy the carriers onto the meshes, so anything parented to a carrier (ACF parts) sits exactly where the mesh is.
SA = {A = {phase = 0, gaitDir = 1, footYaw = {0, 0}, lean = 0, footGz = {}, bank = 0, crouch = 0, shut = 0, prev = {}, mat = {}, wet = {}, arm = {}, raw = {}, tick = 0}, steps = {}}
local function saOff(name) local n = NODES[name]; return Vector(n[2], n[3] * MY, n[4]) end
local function cDiff(a, b) return (a - b + 180) % 360 - 180 end
function SA.step(dt, occupied)
    local A = SA.A
    dt = clamp(dt, 0.001, 0.1)
    local nowT = timer.curtime()
    A.tick = A.tick + 1
    local P = {}
    local function place(name, pos, ang) P[name] = {pos, ang} end
    local MS = {}   -- footsteps are collected and sent to the clients
    local vis = {}
    for n, pa in pairs(A.raw) do vis[n] = {getPos = function() return pa[1] end, getAngles = function() return pa[2] end} end
    local function isValid() return true end
    local speed = S.speed * TimeScale / UPM   -- real meters per second, the same number the clients used to get
    A.crouch = A.crouch + ((S.crouch and 1 or 0) - A.crouch) * clamp(dt * CrouchSpeed, 0, 1)
    A.shut = A.shut + ((S.off and 1 or 0) - A.shut) * clamp(dt * ShutdownRate, 0, 1)
    local drawn = {pos = S.pos, y = S.yaw, ty = S.torso, speed = speed, crouch = A.crouch, shut = A.shut, bank = A.bank, arm = A.arm}
    local st = {occ = occupied and 1 or 0, off = S.off and 1 or 0, dead = S.dead and 1 or 0}
    -- destroyed or fallen over: the same numbers the clients used
    Death.sh, Death.el, Death.tw, Death.tuck = 0, 0, 0, 0
    if S.dead and S.deadT then
        Death.setup(S.pos, S.yaw, DeathFall(nowT - S.deadT), -1)
    elseif S.tumbleT then
        local TP = TumblePose(nowT - S.tumbleT)
        Death.setup(S.pos, S.yaw, TP.fall, 1)
        Death.sh, Death.el, Death.tw, Death.tuck = TP.sh, TP.el, TP.tw, TP.tuck
    else
        Death.fall = 0
    end
    -- where the arms are told to point: the spot under the pilot's cursor, sent by the pilot's client
    A.ay = A.ay or S.aimYaw
    A.ap = A.ap or S.aimPitch
    local k = 1 - math.exp(-MechSmooth * dt)
    A.ay = A.ay + cDiff(S.aimYaw, A.ay) * k
    A.ap = A.ap + (S.aimPitch - A.ap) * k
    drawn.ay, drawn.ap = A.ay, A.ap
    if S.aimE and nowT - (S.aimET or 0) < 0.4 and not S.zoneDead.radar then drawn.aimE = S.aimE end
    local W = {zoneDead = S.zoneDead}
    local function trace_line(a, b, f, m) return trace.line(a, b, f, m) end

    local prevDY = A.prevDY or drawn.y
    local w = math.rad(cDiff(drawn.y, prevDY)) / math.max(dt, 0.001)
    local wDeg = math.deg(w)
    A.prevDY = drawn.y
    local v = math.abs(drawn.speed)
    local SF, rk = RunAt(v * 3.6)
    local gwT = clamp(v / 0.8, 0, 1)
    local gaitW = A.gaitW or gwT
    gaitW = gaitW + (gwT - gaitW) * clamp(dt * (gwT > gaitW and 12 or GaitFade), 0, 1)
    A.gaitW = gaitW
    local gaitDir = A.gaitDir
    if math.abs(drawn.speed) > 0.05 then gaitDir = drawn.speed > 0 and 1 or -1 end
    A.gaitDir = gaitDir
    local gw = gaitW
    local gt = clamp(math.abs(wDeg) / 8, 0, 1)
    local g = math.max(gw, gt * 0.6)
    local Atgt = StrideAt(v)
    do
        local Tn, Cn, Fn = saOff("rthigh"), saOff("rcalf"), saOff("rfoot")
        local legLen0 = math.abs(Cn.z) + (ShinLen or math.abs(Fn.z - (Tn.z + Cn.z)))
        local rd = legLen0 * LegReach
        local dzMin = legLen0 - CrouchMax
        if StandDrop > 0 then dzMin = -StandDrop - Fn.z - CrouchMax end
        Atgt = math.min(Atgt, math.sqrt(math.max(0, rd * rd - dzMin * dzMin)))
    end
    local stride = A.stride or Atgt
    stride = stride + clamp(Atgt - stride, -dt * 2.5, dt * 2.5)
    A.stride = stride
    local Astr = stride
    local rWalk = gw > 0.01 and AnimSpeed * math.pi * math.max(v, gw * 0.8) * SF / Astr or 0
    local rTurn = 2 * math.pi * SF * math.abs(wDeg) / TurnStepAngle
    local rate = gw * rWalk + (1 - gw) * math.max(rWalk, rTurn)
    local phase = (A.phase + rate * dt) % (math.pi * 2)
    A.phase = phase
    local hip0 = NODES.hip[4]
    local hipAng = Angle(0, drawn.y, 0)
    local flat = Vector(drawn.pos.x, drawn.pos.y, 0)
    local footYaw = A.footYaw
    local footGz = A.footGz

    local legs = {}
    for li, leg in ipairs({{"r", 0}, {"l", math.pi}}) do
        local s2 = leg[1]
        local u = ((phase + leg[2]) / (math.pi * 2)) % 1
        local L = {s = s2, thighN = s2 .. "thigh", calfN = s2 .. "calf", footN = s2 .. "foot"}
        L.T, L.C, L.F = saOff(L.thighN), saOff(L.calfN), saOff(L.footN)
        local Ai = (v > 0.05) and clamp(Astr * (drawn.speed - TurnFootMatch * w * L.F.y) / (TurnFootMatch > 0 and math.max(v, 0.8) or v), -StrideFastMax, StrideFastMax) or Astr * (gaitDir or 1)
        local fy = footYaw[li]
        local stance = u < SF
        if stance and A.prev[li] == false and g > 0.08 then
            local fp = localToWorld(Vector((L.F.x + (Ai * (1 - 2 * u / SF)) * gw) * UPM, L.F.y * UPM, 0), Angle(), flat, hipAng)
            SA.steps[#SA.steps + 1] = {li, Vector(fp.x, fp.y, drawn.pos.z), g, A.mat[li] or 0, A.wet[li] and true or false}
        end
        A.prev[li] = stance
        if u < SF then
            L.fx = Ai * (1 - 2 * u / SF)
            L.lift = 0
            fy = clamp(fy - wDeg * dt, -FootTwistMax, FootTwistMax)
        else
            local sw = (u - SF) / (1 - SF)
            local e = sw * sw * (3 - 2 * sw)
            L.sw = sw
            L.fx = Ai * (-1 + 2 * e)
            L.lift = (StepLift * LiftMul(v) * (1 + (RunLift - 1) * rk) * gw + TurnLift * (1 - gw) * gt) * math.sin(math.pi * sw)
            local ahead = (wDeg > 0 and 1 or -1) * 0.5 * TurnStepAngle * gt
            fy = fy + (ahead - fy) * clamp(dt * 14, 0, 1)
        end
        footYaw[li] = fy
        L.fyaw = fy
        L.fx = L.fx * gw
        if li == 1 and (Death.tuck or 0) > 0 then
            local kk = Death.tuck
            L.fx = L.fx * (1 - kk) + 1.0 * kk
            L.lift = L.lift * (1 - kk) + 1.4 * kk
        end
        local gz = drawn.pos.z
        if FootGround then
            local wp = localToWorld(Vector((L.F.x + L.fx) * UPM, L.F.y * UPM, 0), Angle(), flat, hipAng)
            local ok, tr = pcall(function() return trace.line(Vector(wp.x, wp.y, drawn.pos.z + 4 * UPM), Vector(wp.x, wp.y, drawn.pos.z - 8 * UPM), S.filter) end)
            if ok and tr and tr.Hit then
                gz = tr.HitPos.z; A.mat[li] = tr.MatType
                if (A.tick + li) % 3 == 0 then   -- the water check is only needed now and then
                    local top = Vector(wp.x, wp.y, drawn.pos.z + 4 * UPM)
                    local wok, wt = pcall(function() return trace.line(top, Vector(wp.x, wp.y, gz), nil, MASK_WATER or 16432) end)
                    local depth = 0
                    if wok and wt and wt.Hit and not wt.StartSolid then
                        depth = (wt.HitPos.z - gz) / UPM
                    elseif wok and wt and wt.StartSolid then
                        depth = 99
                    end
                    A.wet[li] = depth > WaterMinDepth
                end
            end
        end
        footGz[li] = footGz[li] or gz
        footGz[li] = footGz[li] + (gz - footGz[li]) * clamp(dt * FootSmooth, 0, 1)
        L.gz = footGz[li]
        legs[li] = L
    end
    local base = (legs[1].gz + legs[2].gz) / 2
    local hipBase = A.hipBase and (A.hipBase + (base - A.hipBase) * clamp(dt * 8, 0, 1)) or base
    A.hipBase = hipBase
    local legLen = math.abs(legs[1].C.z) + (ShinLen or math.abs(legs[1].F.z - (legs[1].T.z + legs[1].C.z)))
    local reachD = legLen * LegReach
    local needDrop = legLen - math.sqrt(math.max(0, reachD * reachD - Astr * Astr * gw * gw))
    if StandDrop > 0 then
        local hs = -StandDrop - legs[1].F.z
        local dxm = math.abs(legs[1].F.x - legs[1].T.x) + Astr * gw
        needDrop = math.max(0, hs - math.sqrt(math.max(0, reachD * reachD - dxm * dxm)))
    end
    local hipH = hip0 - StandDrop - math.max(CrouchDrop * g, needDrop) - 0.1 - CrouchFrac * legLen * (drawn.crouch or 0) + BobAmp * (1 + (RunBob - 1) * rk) * g * 0.5 * math.cos(2 * (phase - math.pi * SF) - math.pi * rk * RunHop)
    local hipPos = Vector(drawn.pos.x, drawn.pos.y, hipBase + hipH * UPM)
    local leanTgt = clamp(drawn.speed / (MaxSpeedKph / 3.6), -1, 1) * (drawn.speed >= 0 and LeanMax or LeanMax * 0.5) * (1 + (RunLean - 1) * rk)
    leanTgt = leanTgt + LeanRock * g * math.sin(phase * 2)
    local lean = A.lean + (leanTgt - A.lean) * clamp(dt * 6, 0, 1)
    A.lean = lean
    local sway = math.cos(phase - math.pi * (1 + SF)) * g
    drawn.bank = (drawn.bank or 0) + (clamp(w * drawn.speed / BankRef, -1, 1) - (drawn.bank or 0)) * clamp(dt * 6, 0, 1)
    A.bank = drawn.bank
    local roll = -SwayRoll * sway - TurnBank * drawn.bank
    local sl = ShutdownLean * (drawn.shut or 0)
    local hipLean = Angle(lean + sl, drawn.y, roll)
    local bodyPos = localToWorld(Vector(0, SwayShift * sway * UPM, 0), Angle(), hipPos, hipAng)
    place("hip", bodyPos, hipLean)

    for _, L in ipairs(legs) do
        local T, C, F = L.T, L.C, L.F
        local L1 = math.abs(C.z)
        local L2 = ShinLen or math.abs(F.z - (T.z + C.z))
        local footZ = L.gz + (hip0 + F.z + L.lift) * UPM
        local dx = (F.x + L.fx) - T.x
        local dz = (footZ - hipPos.z) / UPM - T.z
        local D = clamp(math.sqrt(dx * dx + dz * dz), math.abs(L1 - L2) + 0.01, L1 + L2 - 0.001)
        local phi = math.atan2(dx, -dz)
        local beta = math.acos(clamp((L1 * L1 + D * D - L2 * L2) / (2 * L1 * D), -1, 1))
        local gam = math.acos(clamp((L2 * L2 + D * D - L1 * L1) / (2 * L2 * D), -1, 1))
        local a, b = phi + beta, phi - gam
        if KneeBack then a, b = phi - beta, phi + gam end
        local tp, ta = localToWorld(T * UPM, Angle(-math.deg(a), 0, 0), hipPos, hipAng)
        local cp, ca = localToWorld(C * UPM, Angle(math.deg(a - b), 0, 0), tp, ta)
        local fp = localToWorld(Vector(0, 0, -L2) * UPM, Angle(), cp, ca)
        place(L.thighN, tp, ta)
        place(L.calfN, cp, ca)
        local fa = Angle(-FootTilt * clamp(L.fx / math.max(Astr, 0.3), -1, 1) * g, drawn.y + L.fyaw, 0)
        place(L.footN, fp, fa)
        for ti = 1, 4 do
            local tn = L.s .. "toe0" .. ti
            if NODES[tn] then
                local top, toa = localToWorld(saOff(tn) * UPM, Angle(L.sw and (TurnToeCurl + (ToeCurl * (0.4 + 0.6 * rk) - TurnToeCurl) * gw) * math.sin(math.pi * L.sw) or 0, ToeYaw[ti], 0), fp, fa)
                place(tn, top, toa)
            end
        end
    end

    local tp = localToWorld(saOff("torso") * UPM, Angle(), bodyPos, hipLean)
    local ta = Angle(lean * (1 - TorsoLevel) + sl, drawn.ty + (Death.tw or 0), roll * (1 - TorsoLevel))
    place("torso", tp, ta)
    for _, n in ipairs({"head", "rarm", "larm"}) do
        local p2, a2 = localToWorld(saOff(n) * UPM, Angle(), tp, ta)
        if n == "head" then a2 = Angle(a2.p + ShutdownHead * (drawn.shut or 0), a2.y, a2.r) end
        local armP = 0
        if n ~= "head" then
            local armS = drawn.arm
            local ar = armS[n]
            if not ar then ar = {y = 0, p = 0}; armS[n] = ar end
            local ty, tpp = 0, 0
            if (st.occ or 0) > 0.5 and (st.off or 0) < 0.5 and (st.dead or 0) < 0.5 then
                if drawn.aimE then
                    local hn = n == "rarm" and "rhand" or "lhand"
                    local fpn = FIREPOINTS[n == "rarm" and ArmFirepoints.rarm or ArmFirepoints.larm]
                    local hv = vis[hn] or vis[n]
                    local src = p2
                    if hv and fpn then src = localToWorld(Vector(fpn[2], fpn[3] * MY, fpn[4]) * UPM, Angle(), hv:getPos(), hv:getAngles()) end
                    local da = (drawn.aimE - src):getAngle()
                    local lo, hi = -ArmYawLimit, ArmYawInLimit
                    if saOff(n).y > 0 then lo, hi = -ArmYawInLimit, ArmYawLimit end
                    ty = clamp(cDiff(da.y, ta.y), lo, hi)
                    tpp = clamp(cDiff(da.p, ta.p), -ArmPitchUp, ArmPitchDown)
                elseif not W.zoneDead.radar then
                    local lo, hi = -ArmYawLimit, ArmYawInLimit
                    if saOff(n).y > 0 then lo, hi = -ArmYawInLimit, ArmYawLimit end
                    ty = clamp(cDiff(drawn.ay, ta.y), lo, hi)
                    tpp = clamp(drawn.ap, -ArmPitchUp, ArmPitchDown)
                end
            end
            local step = ArmRate * dt
            ar.y = ar.y + clamp(ty - ar.y, -step, step)
            ar.p = ar.p + clamp(tpp - ar.p, -step, step)
            armP = ar.p * 0.5
            local _, a3 = localToWorld(Vector(), Angle(armP + (n == "larm" and Death.sh * 0.85 or Death.sh), ar.y, 0), p2, a2)
            a2 = a3
        end
        place(n, p2, a2)
        if n == "rarm" and NODES.rhand then
            local hp, ha = localToWorld(saOff("rhand") * UPM, Angle(armP + (Death.el or 0), 0, 0), p2, a2)
            place("rhand", hp, ha)
        elseif n == "larm" and NODES.lhand then
            local hp, ha = localToWorld(saOff("lhand") * UPM, Angle(armP + (Death.el or 0), 0, 0), p2, a2)
            place("lhand", hp, ha)
        end
    end
    -- the same poses, not yet toppled over, for the seat (which is toppled separately) and for the arm aim next tick
    local raw = {}
    for n, pa in pairs(P) do raw[n] = pa end
    A.raw = raw
    local out = {}
    for n, pa in pairs(P) do
        if (Death.fall or 0) > 0 then
            local p3, a3 = Death.xf(pa[1], pa[2])
            out[n] = {p3, a3}
        else
            out[n] = pa
        end
    end
    return out, raw
end
-- footsteps go to the clients, which play the sound where the foot came down
function SA.sendSteps()
    local n = #SA.steps
    if n == 0 then return end
    for i = 1, n do
        local s = SA.steps[i]
        net.start("thorstep")
        net.writeUInt(s[1], 2)
        net.writeVector(s[2])
        net.writeFloat(s[3])
        net.writeUInt(s[4] % 256, 8)
        net.writeBool(s[5])
        net.send()
    end
    SA.steps = {}
end
-- tells every client which prop carries which part
function SA.sendCarriers()
    if not Armor.carriers then return end
    local list = {}
    for n, c in pairs(Armor.carriers) do
        if c and isValid(c) then list[#list + 1] = {n, c:entIndex()} end
    end
    net.start("thorcarriers")
    net.writeUInt(#list, 8)
    for _, e in ipairs(list) do
        net.writeString(e[1])
        net.writeUInt(e[2], 16)
    end
    net.send()
end

local function driveTick()
    local dt = timer.frametime()
    if dt <= 0 or dt > 0.2 then return end
    dt = dt * TimeScale
    local driver = S.seat:getDriver()
    local occupied = driver ~= nil and isValid(driver)
    -- whoever sits down gets the hud, whoever gets out loses it. The chip owner already has it from the client side
    if driver ~= S.hudDriver then
        if S.hudDriver and isValid(S.hudDriver) and S.hudDriver ~= owner() then pcall(enableHud, S.hudDriver, false) end
        if occupied then
            local okh, errh = pcall(enableHud, driver, true)
            log("hud for " .. driver:getName() .. ": " .. (okh and "enabled" or tostring(errh)))
        end
        S.hudDriver = driver
    end
    if occupied then S.lastDriver = driver; S.lastDriverT = timer.curtime() end
    if S.seatShown ~= not occupied then
        S.seatShown = not occupied
        pcall(function()
            if occupied then
                S.seat:setNoDraw(true)
            else
                S.seat:setNoDraw(false)
                pcall(function() S.seat:setRenderMode(RENDERMODE.TRANSALPHA) end)
                S.seat:setColor(SeatColor)
            end
        end)
    end
    local fwd, back, left, right = false, false, false, false
    if not occupied then S.crouch = false; S.off = false end
    -- nothing moves until the power up announcement is finished
    if occupied and not S.wasOcc then S.sitT = timer.curtime() end
    S.wasOcc = occupied
    S.locked = occupied and timer.curtime() - (S.sitT or 0) < (StartupLock > 0 and StartupLock or VoxLength(SndPowerUp) + 0.6)
    if S.tumbleT and timer.curtime() - S.tumbleT > TumbleTotal then S.tumbleT = nil; S.tumble = nil end
    if occupied and not S.menu and not S.crouch and not S.locked and not S.knock and not S.off and not S.tumble then
        fwd = driver:keyDown(IN_KEY.FORWARD)
        back = driver:keyDown(IN_KEY.BACK)
        left = driver:keyDown(IN_KEY.MOVELEFT)
        right = driver:keyDown(IN_KEY.MOVERIGHT)
    end

    -- wading: the deeper the water around the legs and body, the slower the top speed
    local wstage = 0
    do
        local ok, wt = pcall(function() return trace.line(S.pos + Vector(0, 0, (BodyHeight + 2) * UnitsPerMeter), S.pos, nil, MASK_WATER or 16432) end)
        if ok and wt then
            local depth = wt.StartSolid and 99 or (wt.Hit and (wt.HitPos.z - S.pos.z) / UnitsPerMeter or 0)
            for i, d in ipairs(WaterStages) do if depth >= d then wstage = i end end
        end
    end
    S.wstage = wstage
    -- climbing: ground that rises ahead slows the mech down, more the steeper it gets, until it levels out
    local slopeMul = 1
    if SlopeSlow > 0 then
        local tdir = fwd and 1 or (back and -1 or (S.speed < 0 and -1 or 1))
        local fv = Angle(0, S.yaw, 0):getForward() * tdir * ClimbDist * UnitsPerMeter
        local ag = groundAt(S.pos.x + fv.x, S.pos.y + fv.y, S.pos.z + 4 * UnitsPerMeter)
        local rise = ag and (ag - S.pos.z) / UnitsPerMeter or 0
        slopeMul = 1 - SlopeSlow * clamp((rise - SlopeStartRise) / (StepHeight - SlopeStartRise), 0, 1)
    end
    S.slopeMul = (S.slopeMul or 1) + (slopeMul - (S.slopeMul or 1)) * clamp(dt * 4, 0, 1)
    local maxSp = MaxSpeed * math.max(0, 1 - WaterSlow * wstage) * S.slopeMul
    if math.abs(S.speed) > maxSp then S.speed = clamp(S.speed, -maxSp, maxSp) end

    -- speed: throttle sets a target, the game's accel and decel rates move toward it
    local target = (fwd and maxSp or 0) - (back and maxSp * ReverseFrac or 0)
    local speeding = target ~= 0 and (S.speed == 0 or (target > 0) == (S.speed > 0)) and math.abs(target) > math.abs(S.speed)
    local rate = (speeding and AccelFrac * (maxSp / MaxSpeed) or DecelFrac) * MaxSpeed * dt
    local d = target - S.speed
    if math.abs(d) <= rate then S.speed = target else S.speed = S.speed + (d > 0 and rate or -rate) end
    if S.knock then S.speed = S.knock.dir * KnockSpeedFrac * MaxSpeed end
    if S.tumble then S.speed = 0 end

    -- legs turn
    local steer = (left and 1 or 0) - (right and 1 or 0)
    -- like a car: the tightest circle it can make depends on its actual speed, small when slow and wide when fast
    local kph = math.abs(S.speed) * TimeScale / UnitsPerMeter * 3.6   -- same number the speedometer shows
    local radius
    if TurnRadiusSq then
        radius = (TurnRadiusMin + TurnRadiusPerKph * kph + TurnRadiusSq * kph * kph) * UnitsPerMeter
    else
        local bk = math.min(kph, TurnTier1Kph)   -- the base curve stops growing at the first tier, the multipliers take over from there
        local base = TurnRadiusMin + TurnRadiusPerKph * math.min(bk, TurnKneeKph) + TurnRadiusPerKphFast * math.max(0, bk - TurnKneeKph)
        local function blend(at) local x = clamp((kph - at) / TurnTierBlend + 0.5, 0, 1); return x * x * (3 - 2 * x) end
        local mult = 1 + (TurnTier1Mult - 1) * blend(TurnTier1Kph) + (TurnTier2Mult - TurnTier1Mult) * blend(TurnTier2Kph)
        radius = base * mult * UnitsPerMeter
    end
    local turn = math.deg(math.abs(S.speed) / radius)   -- degrees per second
    if TurnInPlace then turn = math.max(turn, TurnRate * (1 - clamp(math.abs(S.speed) / (MaxSpeed * TurnMoveFrac), 0, 1))) end
    turn = math.min(turn, TurnRate)
    local oldYaw = S.yaw
    local p0 = S.pos
    -- wedged in: after being pinned a while with keys held, wall checks are switched off briefly so it can turn and back out
    local freed = S.unstick and timer.curtime() < S.unstick
    S.yaw = (S.yaw + steer * turn * dt + 180) % 360 - 180
    -- the arms sweep sideways when it turns, so a wall beside it stops the turn
    if steer ~= 0 and not freed then
        local rt = Angle(0, S.yaw, 0):getRight()
        for _, h in ipairs({3, 7}) do
            local from = S.pos + Vector(0, 0, h * UnitsPerMeter)
            local tr = trace.line(from, from + rt * (-steer) * BodyHalfWidth * UnitsPerMeter, S.filter)
            if tr.Hit and not tr.StartSolid and tr.HitNormal.z < 0.7 then S.yaw = oldYaw break end
        end
    end

    -- torso follows the view, limited by how far it can twist from the legs, and swings back to face forward when nobody is in the seat
    do
        -- the torso angle is kept relative to the legs and moved without wrapping, so it can never swing round the back
        local rel = clamp(angDiff(S.torso, S.yaw), -TorsoLimit, TorsoLimit)
        local goal = 0
        if occupied then goal = (S.locked or S.off or S.tumble or S.zoneDead.radar) and rel or clamp(angDiff(S.aimYaw, S.yaw), -TorsoLimit, TorsoLimit) end
        local step = TorsoRate * dt
        rel = clamp(rel + clamp(goal - rel, -step, step), -TorsoLimit, TorsoLimit)
        S.torso = (S.yaw + rel + 180) % 360 - 180
    end

    -- move, stopping at walls
    if S.knockEnd and timer.curtime() > S.knockEnd then S.knockEnd = nil end
    if S.speed ~= 0 then
        local dir = Angle(0, S.yaw, 0):getForward()
        local rt = Angle(0, S.yaw, 0):getRight()
        local sgn = S.speed > 0 and 1 or -1
        local reach = BodyRadius * UnitsPerMeter + math.abs(S.speed) * dt
        local blocked = false
        -- a grid of lines across the width and up the height of the body, so nothing low, high or off to the side gets through
        for _, h in ipairs({StepHeight + 0.2, 4, 7, BodyHeight - 0.3}) do
            for _, side in ipairs({-1, 0, 1}) do
                local from = S.pos + Vector(0, 0, h * UnitsPerMeter) + rt * side * BodyHalfWidth * UnitsPerMeter
                local tr = trace.line(from, from + dir * sgn * reach, S.filter)
                if tr.Hit and not tr.StartSolid and tr.HitNormal.z < 0.7 then blocked = true break end
            end
            if blocked then break end
        end
        -- ground that climbs too steeply ahead
        if freed then blocked = false end
        if not blocked and not freed then
            local ax, ay = S.pos.x + dir.x * sgn * ClimbDist * UnitsPerMeter, S.pos.y + dir.y * sgn * ClimbDist * UnitsPerMeter
            local ag = groundAt(ax, ay, S.pos.z + 4 * UnitsPerMeter)
            if ag and ag - S.pos.z > StepHeight * UnitsPerMeter then blocked = true end
        end
        if blocked then
            if S.knock then
                S.knock = nil
                S.knockEnd = timer.curtime() + KnockPause
            elseif not S.knockEnd and math.abs(S.speed) > KnockMinFrac * MaxSpeed then
                -- hit it: stop, then stumble back one step the way it came
                S.knock = {dir = -sgn, left = KnockMeters * UnitsPerMeter}
                net.start("thorbump")
                net.writeVector(S.pos)
                net.send()
            end
            S.speed = S.knock and S.knock.dir * KnockSpeedFrac * MaxSpeed or 0
        else
            S.pos = S.pos + dir * S.speed * dt
            if S.knock then
                S.knock.left = S.knock.left - math.abs(S.speed) * dt
                if S.knock.left <= 0 then
                    S.knock = nil
                    S.knockEnd = timer.curtime() + KnockPause
                    S.speed = 0
                end
            end
        end
    end

    -- pinned: keys held but nothing moved or turned for a second
    if (fwd or back or left or right) and not freed
        and (S.pos.x - p0.x) ^ 2 + (S.pos.y - p0.y) ^ 2 < 1 and math.abs(angDiff(S.yaw, oldYaw)) < 0.01 then
        S.stuckT = (S.stuckT or 0) + timer.frametime()
        if S.stuckT > StuckTime then
            S.stuckT = 0
            S.unstick = timer.curtime() + StuckFreeTime
            if WeaponDebug then log("stuck, wall checks off for " .. StuckFreeTime .. " s") end
        end
    else
        S.stuckT = 0
    end

    -- stay on the ground, fall when there is none
    local gz = groundAt(S.pos.x, S.pos.y, S.pos.z + StepHeight * UnitsPerMeter)
    if gz and S.pos.z <= gz + 1 and S.vz <= 0 then
        if -S.vz > TumbleSpeed * UnitsPerMeter and FallOver and not S.tumble and not S.dead then S.tumble = true; S.tumbleT = timer.curtime(); S.speed = 0 end
        S.vz = 0
        S.pos = Vector(S.pos.x, S.pos.y, S.pos.z + (gz - S.pos.z) * math.min(1, dt * 15))
    else
        S.vz = S.vz - TMGravity * UnitsPerMeter * dt
        local nz = S.pos.z + S.vz * dt
        if gz and nz <= gz then
            if -S.vz > TumbleSpeed * UnitsPerMeter and FallOver and not S.tumble and not S.dead then S.tumble = true; S.tumbleT = timer.curtime(); S.speed = 0 end
            nz = gz; S.vz = 0
        end
        S.pos = Vector(S.pos.x, S.pos.y, nz)
    end

    -- the seat sits in the cockpit whether anyone is in it or not (SeatAlwaysCockpit), otherwise it sits low between the feet until someone sits down
    local seatAng
    local seatP = S.pos + Vector(0, 0, SeatHeight * UnitsPerMeter)
    S.cro = (S.cro or 0) + ((S.crouch and 1 or 0) - (S.cro or 0)) * clamp(dt * CrouchSpeed, 0, 1)
    S.shut = (S.shut or 0) + ((S.off and 1 or 0) - (S.shut or 0)) * clamp(dt / TimeScale * ShutdownRate, 0, 1)
    if occupied then S.exiting = driver:keyDown(IN_KEY.USE) else S.exiting = false end
    local poses, rawPoses = SA.step(timer.frametime(), occupied)
    local piv, torsoA = rawPoses.torso[1], rawPoses.torso[2]
    if SeatInCockpit and (occupied or SeatAlwaysCockpit) and not S.exiting then
        local sgn = MirrorX and -1 or 1
        seatP = localToWorld(Vector(CockpitEye.x, CockpitEye.y * sgn, CockpitEye.z - CockpitSeatDrop) * UnitsPerMeter, Angle(), piv, torsoA)
    end
    Armor.moveCarriers(poses)
    if ArmorSystem then Armor.claim(poses) end
    SA.sendSteps()
    if ArmorDebug and timer.curtime() - (SA.dbgT or 0) > 3 then SA.dbgT = timer.curtime(); local nc = 0; for _ in pairs(Armor.carriers or {}) do nc = nc + 1 end; local tq = poses.torso[1]; Armor.dbg("carriers " .. nc .. "/" .. #PartList .. ", torso " .. math.floor(tq.x) .. " " .. math.floor(tq.y) .. " " .. math.floor(tq.z) .. ", feet z " .. math.floor(S.pos.z)) end
    if S.dead and not S.deadT then S.deadT = timer.curtime() end
    seatAng = Angle(0, S.seatYaw, 0)
    if S.deadT then
        Death.setup(S.pos, S.yaw, DeathFall(timer.curtime() - S.deadT), -1)
        seatP, seatAng = Death.xf(seatP, seatAng)
    elseif S.tumbleT then
        Death.setup(S.pos, S.yaw, TumbleAngle(timer.curtime() - S.tumbleT), 1)
        seatP, seatAng = Death.xf(seatP, seatAng)
    end
    S.seat:setPos(seatP)
    if Armor.mount and isValid(Armor.mount) then
        Armor.mount:setPos(S.pos)
        Armor.mount:setAngles(Angle(0, S.yaw, 0))
    end
    if ArmorSystem then Armor.tick() end
    if S.dead then S.off = true end
    S.seat:setAngles(seatAng)

    S.sendAcc = S.sendAcc + timer.frametime()
    if S.sendAcc >= 1 / SendRate then
        S.sendAcc = 0
        net.start("thorstate")
        net.writeVector(S.pos)
        net.writeFloat(S.yaw)
        net.writeFloat(S.torso)
        net.writeFloat(S.speed * TimeScale / UnitsPerMeter)   -- real ground speed in meters per second
        net.writeFloat(occupied and 1 or 0)
        net.writeFloat(S.crouch and 1 or 0)
        net.writeFloat(S.wstage or 0)
        net.writeFloat(S.off and 1 or 0)
        net.writeFloat(S.dead and 1 or 0)
        net.writeFloat(S.tumble and 1 or 0)
        net.writeFloat(S.aimYaw)
        net.writeFloat(S.aimPitch)
        net.send()
    end

    S.lastLog = S.lastLog + timer.frametime()
    if S.lastLog >= 1 then
        S.lastLog = 0
        log("pos " .. math.round(S.pos.x) .. "," .. math.round(S.pos.y) .. "," .. math.round(S.pos.z) .. " yaw " .. math.round(S.yaw)
            .. " torso " .. math.round(S.torso) .. " speed " .. math.round(S.speed * TimeScale / UnitsPerMeter * 3.6) .. " kph")
    end
end

local function start()
    S.pos = chip():getPos() + Vector(0, 0, 20)
    S.yaw = chip():getAngles().y
    S.torso = S.yaw
    S.aimYaw = S.yaw
    S.seatYaw = S.yaw - 90
    S.seat = prop.createSeat(S.pos + Vector(0, 0, SeatHeight * UnitsPerMeter), Angle(0, S.seatYaw, 0), SeatModel, true)
    S.seat:setMass(50)
    S.filter = {S.seat, owner()}
    log("seat created")
    Armor.init()
    SA.sendCarriers()
    timer.create("thorcarriers", 3, 0, SA.sendCarriers)
    net.receive("thoraim", function(_, ply)
        local y, p = net.readFloat(), net.readFloat()
        local hasE, e = net.readBool(), net.readVector()
        if S.seat and ply == S.seat:getDriver() then
            S.aimYaw, S.aimPitch = y, p
            if hasE then S.aimE, S.aimET = e, timer.curtime() else S.aimE = nil end
        end
    end)
    pcall(function()
        hook.add("playerleavevehicle", "thorleave", function(ply, veh)
            if S.seat and veh == S.seat then
                S.exiting = true
                S.seat:setPos(S.pos + Vector(0, 0, SeatHeight * UnitsPerMeter))
            end
        end)
    end)
    net.receive("thorpower", function(_, ply)
        if S.seat and ply == S.seat:getDriver() and not S.menu and not S.locked and not S.dead then
            S.off = not S.off
            if not S.off then S.sitT = timer.curtime() end
            S.crouch = false
        end
    end)
    -- middle click target: an entity (idx > 0) or a point in the world, kept here for the weapons to use later
    -- a shot from the pilot: check the recharge, then tell every client so they can draw and play it
    S.wcool = {}
    net.receive("thordie", function(_, ply)
        if S.seat and ply == S.seat:getDriver() and not S.dead then Armor.kill() end
    end)
    net.receive("thorfire", function(_, ply)
        local wi, p0, p1, tidx, hit = net.readUInt(8), net.readVector(), net.readVector(), net.readUInt(16), net.readBool()
        local ldir = net.readVector()
        local def = Weapons[wi]
        if not (def and S.seat and ply == S.seat:getDriver()) then return end
        if S.menu or S.locked or S.off or S.tumble then return end
        if S.zoneDead[def.zone or ""] or S.dead then return end
        local t = timer.curtime()
        if t < (S.wcool[wi] or 0) - 0.15 then return end
        if p0:getDistance(S.pos) > 25 * UnitsPerMeter then return end
        S.wcool[wi] = t + def.cool
        net.start("thorshot")
        net.writeUInt(wi, 8)
        net.writeVector(p0)
        net.writeVector(p1)
        net.writeUInt(tidx, 16)
        net.writeBool(hit)
        net.writeUInt(math.random(0, 65535), 16)
        net.writeVector(ldir)
        net.send()
    end)
    net.receive("thortarget", function(_, ply)
        local idx, pt = net.readUInt(16), net.readVector()
        if not (S.seat and ply == S.seat:getDriver()) then return end
        local e = idx > 0 and entity(idx) or nil
        S.targetEnt, S.targetPos = nil, nil
        if e and isValid(e) then S.targetEnt = e
        elseif idx == 0 and pt:getLength() > 0 then S.targetPos = pt end
    end)
    net.receive("thorcrouch", function(_, ply)
        if S.seat and ply == S.seat:getDriver() and not S.menu and not S.locked and not S.off then S.crouch = not S.crouch end
    end)
    net.receive("thormenu", function(_, ply)
        local on, yaw, loc = net.readBool(), net.readFloat(), net.readString()
        if S.seat and ply == S.seat:getDriver() then
            S.menu = on
            net.start("thorlabview")   -- tell every client where the load-out camera is and which body part is picked, so they can draw markers
            net.writeBool(on)
            net.writeFloat(yaw)
            net.writeString(loc)
            net.send()
        end
    end)
    -- the loadout picked in the mech lab, kept here for the weapons to use later
    net.receive("thorlab", function(_, ply)
        local n = net.readUInt(8)
        local list = {}
        for i = 1, n do
            local e = {weapon = net.readString()}
            e.isAmmo = net.readUInt(4) == 1
            e.mount = net.readUInt(8)
            e.loc = net.readString()
            e.rounds = net.readUInt(16)
            list[i] = e
        end
        if S.seat and ply == S.seat:getDriver() then
            S.loadout = list
            log("loadout set: " .. n .. " entries")
            local wl = {}
            for _, e in ipairs(list) do
                if not e.isAmmo then wl[#wl + 1] = {e.weapon, e.mount, e.loc} end
            end
            local defs = WeaponLib.fromList(wl)
            if defs then
                WeaponLib.apply(defs)
                S.wcool = {}
                S.wlist, S.wsent = wl, 0
            end
        end
    end)
    net.receive("thordbg", function() log("CLIENT: " .. net.readString()) end)
    print("MW3 Thor revision 162")
    print("Sit in the seat with E. W/S walk, A/D turn the legs, the mouse twists the torso.")
    hook.add("tick", "thorTick", driveTick)
    -- the weapons from the mech lab go out to every player when they change and again every few seconds, for late joiners
    hook.add("think", "thorwsend", function()
        local now = timer.curtime()
        if not S.wlist or now - (S.wsent or 0) < 4 then return end
        S.wsent = now
        net.start("thorloadout")
        net.writeUInt(#S.wlist, 8)
        for _, e in ipairs(S.wlist) do
            net.writeString(e[1]); net.writeUInt(e[2], 8); net.writeString(e[3])
        end
        net.send()
    end)
    pcall(function()
        hook.add("playersay", "thorint", function(ply, text)
            if ply ~= owner() then return end
            if ArmorSystem and Armor.cmd(text) then return "" end
        end)
    end)
    -- the pilot is the player, so if they die the mech is destroyed
    pcall(function()
        hook.add("playerdeath", "thordeath", function(ply)
            if S.lastDriver and ply == S.lastDriver and timer.curtime() - (S.lastDriverT or 0) < 1.5 and not S.dead then
                Armor.dbg("the pilot died")
                Armor.kill()
            end
        end)
    end)
end

start()

else

UPM = UnitsPerMeter
MY = MirrorX and -1 or 1   -- left/right sign
local AW, AH = 512, 1024   -- atlas size in pixels
HideInCockpit = {torso = true, head = true}   -- parts that are hidden from the pilot in the cockpit view, the arms stay so the weapons can be seen

TILES = {   -- where each texture sits in the atlas: x, y, width, height in pixels
    {256, 576, 32, 64},   -- thor23
    {0, 736, 64, 32},   -- thor24
    {384, 672, 32, 32},   -- footpad
    {128, 256, 64, 128},   -- thor10
    {256, 256, 32, 128},   -- thor17
    {0, 256, 128, 128},   -- thor09
    {128, 384, 64, 128},   -- thor_d06
    {192, 256, 64, 128},   -- thor14
    {64, 384, 64, 128},   -- thor_d05
    {384, 704, 64, 32},   -- thor15
    {256, 704, 128, 32},   -- thor13
    {288, 256, 32, 128},   -- thor22
    {64, 736, 32, 32},   -- thor25
    {480, 704, 32, 32},   -- thor20
    {96, 736, 32, 16},   -- thor18
    {128, 736, 32, 16},   -- thor19
    {128, 704, 128, 32},   -- thor12
    {192, 576, 64, 64},   -- thor21
    {64, 704, 64, 32},   -- thor11
    {320, 256, 128, 128},   -- thor_d01
    {448, 256, 64, 128},   -- thor_d02
    {0, 384, 32, 128},   -- thor_d03
    {32, 384, 32, 128},   -- thor_d04
    {448, 704, 32, 32},   -- thor16
}
TILENAMES = {"thor23", "thor24", "footpad", "thor10", "thor17", "thor09", "thor_d06", "thor14", "thor_d05", "thor15", "thor13", "thor22", "thor25", "thor20", "thor18", "thor19", "thor12", "thor21", "thor11", "thor_d01", "thor_d02", "thor_d03", "thor_d04", "thor16"}
-- skeleton: parent, then offset from the parent in meters (x forward, y left, z up)
NODES = {
    hip = {"", 0, 0, 6},
    lfoot = {"hip", -0.28, 1.69, -4.61},
    rfoot = {"hip", -0.28, -1.69, -4.61},
    rthigh = {"hip", -0.28, -1.19, 0.6},
    rcalf = {"rthigh", 0, -0.5, -3.51},
    lthigh = {"hip", -0.28, 1.19, 0.6},
    lcalf = {"lthigh", 0, 0.5, -3.51},
    torso = {"hip", -0.2, 0, 0.9},
    head = {"torso", 0.68, -1.28, 3.12},
    rarm = {"torso", -0.17, -2.02, 2.32},
    rhand = {"rarm", 0, -1.28, -0.86},
    larm = {"torso", -0.17, 2.24, 2.3},
    lhand = {"larm", -0.14, 0.81, -1.15},
    butt = {"hip", -1.09, 0, -0.69},
}
-- where weapons mount, same layout as NODES
FIREPOINTS = {
    firepoint04 = {"torso", 1.59, 0.91, 3.73},
    firepoint01 = {"rhand", 3.35, -0.2, -0.55},
    firepoint02 = {"lhand", 3.14, 0.52, -0.42},
    firepoint03 = {"lhand", 3.14, 0.52, -0.94},
    firepoint05 = {"torso", 1.13, -0.65, 0.33},
    firepoint06 = {"torso", 1.13, 0.67, 0.33},
    firepoint07 = {"torso", 0.9, -1.53, 1.6},
    firepoint08 = {"torso", 0.9, 1.55, 1.6},
    firepoint09 = {"hip", 0.8, -1.54, 2.48},
}
-- the mesh data is downloaded, see MeshURL
MESHES = {}
MESHNAMES = {"lfoot", "rfoot", "rthigh", "rcalf", "lthigh", "lcalf", "head", "rarm", "rhand", "larm", "lhand", "torso", "hip"}
-- cockpit interior from the game, in the torso frame, with its own texture sheet
CPSIZE = {512, 512}
CPTILES = {
    {0, 0, 256, 128},   -- cpit06
    {320, 128, 64, 128},   -- madcat_cpit02
    {256, 128, 64, 128},   -- cpit01
    {320, 256, 64, 64},   -- madcat_cpit01
    {128, 128, 128, 128},   -- madcat_cpit03
    {0, 256, 256, 64},   -- cpit03
    {256, 256, 64, 64},   -- cpit04
    {384, 256, 64, 16},   -- cpit_ani_b03
    {0, 128, 128, 128},   -- cpit05
    {256, 0, 256, 128},   -- madcat_cpit04
    {384, 128, 64, 64},   -- cpit_window
}
CPMESHES = {}
-- mech lab data from the game: weapon library (clan weights) and the Thor's stock loadouts
LAB_WEAPONS = {   -- key, name, kind, damage, range, heat, tons, slots, rounds per ton, mod name
    {"ERLaser_Large", "ER Large Laser", "energy", 9, 1000, 0.35, 4, 1, 0, false},
    {"ERLaser_Medium", "ER Medium Laser", "energy", 4.75, 600, 0.15, 1, 1, 0, false},
    {"ERPPC", "ER PPC", "energy", 14.45, 980, 0.408, 6, 2, 0, false},
    {"ERLaser_Small", "ER Small Laser", "energy", 2.75, 240, 0.1, 0.5, 1, 0, false},
    {"Flamer", "Flamer", "energy", 0.4, 120, 0.04, 0.5, 1, 0, false},
    {"PulseLaser_Small", "Heavy PPCwCAP", "energy", 6.8, 850, 0.2, 11, 5, 0, "Heavy PPCwCAP"},
    {"Laser_Large", "Large Laser", "energy", 7, 600, 0.25, 4, 1, 0, false},
    {"PulseLaser_Large", "Large Pulse Laser", "energy", 13, 800, 0.15, 6, 2, 0, false},
    {"Laser_Medium", "Medium Laser", "energy", 4, 360, 0.125, 1, 1, 0, false},
    {"PulseLaser_Medium", "Medium Pulse Laser", "energy", 5, 500, 0.07, 2, 1, 0, false},
    {"PPC", "PPC", "energy", 8.5, 720, 0.408, 6, 2, 0, false},
    {"Laser_Small", "Snub-Nose PPC", "energy", 10.5, 520, 0.2789, 6, 2, 0, "Snub-Nose PPC"},
    {"TAG", "TAG", "energy", 0.1, 700, 0, 5, 2, 0, false},
    {"AC10", "AC/10", "ballistic", 8.5, 650, 0.02, 10, 6, 10, false},
    {"AC20", "AC/20", "ballistic", 17, 400, 0.04, 13, 10, 5, false},
    {"GaussRifle", "Gauss Rifle", "ballistic", 15.3, 880, 0.034, 12, 6, 8, false},
    {"LB2XAC", "H.A.G. 30", "ballistic", 2.55, 980, 0.014, 13, 8, 4, "H.A.G. 30"},
    {"AC5", "Heavy Gauss", "ballistic", 5.4, 680, 0.05, 17, 12, 4, "Heavy Gauss"},
    {"LB10XAC", "LB 10-X AC", "ballistic", 0, 30, 0.0136, 10, 5, 10, false},
    {"LB20XAC", "LB 20-X AC", "ballistic", 0, 30, 0.0408, 12, 9, 5, false},
    {"LB5XAC", "Light AC2", "ballistic", 1.7, 720, 0.02, 4, 1, 45, "Light AC2"},
    {"MGUN", "Machine Gun", "ballistic", 0.047, 600, 0, 0.25, 1, 200, false},
    {"AC2", "Sniper Cannon", "ballistic", 10, 740, 0.15, 14, 10, 10, "Sniper Cannon"},
    {"UltraAC10", "Ultra AC/10", "ballistic", 8.5, 600, 0.075, 10, 4, 10, false},
    {"UltraAC2", "Ultra AC/2", "ballistic", 1.7, 1200, 0.0312, 5, 2, 45, false},
    {"UltraAC20", "Ultra AC/20", "ballistic", 17, 360, 0.15, 12, 8, 5, false},
    {"UltraAC5", "Ultra AC/5", "ballistic", 4.25, 720, 0.0625, 7, 3, 20, false},
    {"SRM2", "ATM 12", "missile", 2.65, 650, 0.03, 7, 5, 10, "ATM 12"},
    {"StreakSRM2", "Arrow IV Cluster", "missile", 6.8, 1200, 0.09, 14, 5, 30, "Arrow IV Cluster"},
    {"LRM10", "LRM 10", "missile", 2.2, 800, 0.04, 2.5, 1, 240, false},
    {"LRM15", "LRM 15", "missile", 3.98, 800, 0.06, 3.5, 2, 120, false},
    {"LRM20", "LRM 20", "missile", 4.5, 800, 0.06, 5, 4, 120, false},
    {"LRM5", "LRM 5", "missile", 1.07, 800, 0.03, 1, 1, 240, false},
    {"NARC", "RAC 5", "missile", 0.88, 625, 0.02, 10, 8, 20, "RAC 5"},
    {"SRM4", "SRM 4", "missile", 1.275, 360, 0.03, 1, 1, 100, false},
    {"SRM6", "SRM 6", "missile", 2.55, 360, 0.053, 1.5, 1, 90, false},
    {"StreakSRM4", "Streak SRM 4", "missile", 1.275, 480, 0.03, 2, 1, 100, false},
    {"StreakSRM6", "Streak SRM 6", "missile", 2.55, 480, 0.053, 3, 2, 90, false},
}
LAB_EQUIP = {   -- name, tons, slots
    dsink = {"Double Heat Sink", 1, 2},
    sink = {"Heat Sink", 1, 1},
    fcs = {"Fire Control", 1, 1},
    ecm = {"ECM", 1, 1},
    bap = {"Beagle Probe", 1, 1},
    case = {"CASE", 0, 0},
    jjets = {"Jump Jet", 1, 1},
    ams = {"Anti-Missile", 0.5, 1},
    tc = {"Targeting Computer", 1, 1},
    masc = {"MASC", 1, 1},
    c3slave = {"C3 Slave Unit", 1, 1},
    tag = {"TAG", 1, 1},
}
LAB_VARIANTS = {
    {name = "Primary", engine = 355, armorTons = 9.5,
     armor = {head = 9, ct = 27, ctr = 8, side = 22, sider = 7, arm = 17, leg = 23},
     weapons = {{"LB10XAC", 3}, {"LRM15", 4}, {"ERPPC", 1}},
     ammo = {{"LB10XAC", "larm", 20}, {"LRM15", "ltorso", 120}},
     equip = {{"dsink", "ltorso"}, {"dsink", "ltorso"}, {"dsink", "rtorso"}, {"dsink", "rtorso"}, {"dsink", "rarm"}, {"jjets", "rleg"}, {"jjets", "rleg"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"case", "larm"}, {"case", "ltorso"}}},
    {name = "Alternate A", engine = 360, armorTons = 10,
     armor = {head = 9, ct = 30, ctr = 9, side = 24, sider = 7, arm = 18, leg = 23},
     weapons = {{"GaussRifle", 3}, {"SRM6", 4}, {"PulseLaser_Large", 1}},
     ammo = {{"GaussRifle", "larm", 16}, {"SRM6", "ltorso", 90}},
     equip = {{"dsink", "ltorso"}, {"dsink", "ltorso"}, {"dsink", "rtorso"}, {"dsink", "rtorso"}, {"jjets", "rleg"}, {"jjets", "rleg"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"case", "larm"}, {"case", "ltorso"}}},
    {name = "Alternate B", engine = 375, armorTons = 11.5,
     armor = {head = 9, ct = 39, ctr = 6, side = 25, sider = 6, arm = 22, leg = 30},
     weapons = {{"SRM4", 4}, {"SRM4", 5}, {"LRM20", 3}, {"LRM20", 1}},
     ammo = {{"SRM4", "larm", 100}, {"SRM4", "rarm", 100}, {"LRM20", "larm", 120}, {"LRM20", "rarm", 120}},
     equip = {{"dsink", "ltorso"}, {"dsink", "ltorso"}, {"dsink", "rtorso"}, {"dsink", "rtorso"}, {"jjets", "rleg"}, {"jjets", "rleg"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"ams", "ltorso"}, {"ams", "rtorso"}, {"case", "ltorso"}, {"case", "rarm"}}},
    {name = "Alternate C", engine = 355, armorTons = 10.5,
     armor = {head = 9, ct = 30, ctr = 8, side = 26, sider = 7, arm = 19, leg = 25},
     weapons = {{"UltraAC20", 3}, {"StreakSRM6", 4}, {"ERLaser_Small", 7}, {"ERLaser_Large", 1}},
     ammo = {{"UltraAC20", "ltorso", 10}, {"StreakSRM6", "ltorso", 90}},
     equip = {{"dsink", "ltorso"}, {"dsink", "ltorso"}, {"dsink", "rtorso"}, {"dsink", "rtorso"}, {"jjets", "rleg"}, {"jjets", "rleg"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"case", "ltorso"}}},
    {name = "Alternate D", engine = 375, armorTons = 9.5,
     armor = {head = 9, ct = 27, ctr = 8, side = 22, sider = 7, arm = 17, leg = 23},
     weapons = {{"ERLaser_Medium", 2}, {"ERLaser_Medium", 1}, {"ERLaser_Large", 3}, {"ERLaser_Large", 1}, {"MGUN", 5}, {"MGUN", 6}, {"MGUN", 7}, {"MGUN", 8}},
     ammo = {{"MGUN", "ltorso", 2000}},
     equip = {{"dsink", "ltorso"}, {"dsink", "ltorso"}, {"dsink", "rtorso"}, {"dsink", "rtorso"}, {"jjets", "rleg"}, {"jjets", "rleg"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"dsink", "larm"}, {"dsink", "larm"}, {"dsink", "larm"}, {"ams", "ltorso"}, {"ams", "ltorso"}, {"case", "ltorso"}, {"dsink", "rarm"}, {"dsink", "rarm"}, {"dsink", "rarm"}, {"tc", "rtorso"}}},
    {name = "Alternate Ex", engine = 375, armorTons = 10.5,
     armor = {head = 9, ct = 30, ctr = 8, side = 26, sider = 7, arm = 19, leg = 25},
     weapons = {{"ERPPC", 1}, {"SRM2", 4}, {"StreakSRM6", 2}},
     ammo = {{"SRM2", "ltorso", 240}, {"StreakSRM6", "ltorso", 90}},
     equip = {{"dsink", "rtorso"}, {"dsink", "rtorso"}, {"dsink", "rarm"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"jjets", "rleg"}, {"jjets", "rleg"}}},
    {name = "Alternate F", engine = 375, armorTons = 10.5,
     armor = {head = 9, ct = 30, ctr = 8, side = 26, sider = 7, arm = 19, leg = 25},
     weapons = {{"UltraAC5", 1}, {"UltraAC5", 2}, {"ERLaser_Medium", 1}, {"ERLaser_Medium", 3}, {"ERLaser_Medium", 7}, {"LRM10", 4}},
     ammo = {{"UltraAC5", "rarm", 40}, {"UltraAC5", "larm", 40}, {"LRM10", "rtorso", 240}},
     equip = {{"dsink", "torso"}, {"dsink", "rtorso"}, {"dsink", "ltorso"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"jjets", "rleg"}, {"jjets", "rleg"}}},
    {name = "Alternate G", engine = 375, armorTons = 9.5,
     armor = {head = 9, ct = 27, ctr = 8, side = 22, sider = 7, arm = 17, leg = 23},
     weapons = {{"ERPPC", 1}, {"ERLaser_Large", 2}, {"SRM4", 4}, {"SRM4", 5}, {"SRM4", 6}, {"SRM4", 7}, {"SRM4", 8}, {"SRM4", 9}, {"Laser_Medium", 3}},
     ammo = {{"SRM4", "ltorso", 300}},
     equip = {{"dsink", "rtorso"}, {"dsink", "rtorso"}, {"dsink", "rtorso"}, {"dsink", "larm"}, {"dsink", "rarm"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"jjets", "rleg"}, {"jjets", "rleg"}}},
    {name = "Solaris Favorite", engine = 280, armorTons = 9.5,
     armor = {head = 9, ct = 27, ctr = 8, side = 22, sider = 7, arm = 17, leg = 23},
     weapons = {{"ERPPC", 1}, {"ERPPC", 2}, {"LB10XAC", 7}, {"LB10XAC", 8}, {"ERLaser_Small", 7}, {"ERLaser_Small", 7}, {"ERLaser_Small", 7}},
     ammo = {{"LB10XAC", "rtorso", 20}, {"LB10XAC", "ltorso", 20}},
     equip = {{"ams", "head"}, {"dsink", "torso"}, {"dsink", "larm"}, {"dsink", "rarm"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"jjets", "rleg"}, {"jjets", "rleg"}}},
    {name = "DawgPack", engine = 350, armorTons = 6.5,
     armor = {head = 9, ct = 45, ctr = 0, side = 5, sider = 0, arm = 0, leg = 30},
     weapons = {{"UltraAC20", 7}, {"UltraAC20", 8}},
     ammo = {{"UltraAC20", "rtorso", 30}, {"UltraAC20", "ltorso", 25}},
     equip = {{"dsink", "torso"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"jjets", "rleg"}, {"jjets", "rleg"}}},
    {name = "Herby's Thor", engine = 350, armorTons = 11.5,
     armor = {head = 9, ct = 39, ctr = 6, side = 25, sider = 6, arm = 22, leg = 30},
     weapons = {{"UltraAC10", 3}, {"ERLaser_Large", 7}, {"ERLaser_Large", 7}},
     ammo = {{"UltraAC10", "larm", 40}},
     equip = {{"dsink", "ltorso"}, {"dsink", "rtorso"}, {"dsink", "rtorso"}, {"dsink", "rtorso"}, {"dsink", "torso"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"jjets", "rleg"}, {"jjets", "rleg"}, {"ams", "larm"}, {"ams", "larm"}, {"ams", "rarm"}, {"ams", "rarm"}, {"tc", "head"}, {"ecm", "ltorso"}}},
    {name = "The Cap", engine = 360, armorTons = 11.5,
     armor = {head = 9, ct = 39, ctr = 6, side = 25, sider = 6, arm = 22, leg = 30},
     weapons = {{"LRM20", 4}, {"LRM20", 4}, {"StreakSRM4", 1}, {"StreakSRM4", 2}, {"StreakSRM4", 1}, {"StreakSRM4", 2}},
     ammo = {{"LRM20", "rtorso", 480}, {"StreakSRM4", "rtorso", 200}},
     equip = {{"dsink", "torso"}, {"dsink", "ltorso"}, {"fcs", "ltorso"}, {"fcs", "larm"}, {"fcs", "rarm"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"jjets", "rleg"}, {"jjets", "rleg"}, {"ams", "head"}}},
    {name = "Prowler", engine = 355, armorTons = 11.5,
     armor = {head = 9, ct = 39, ctr = 6, side = 25, sider = 6, arm = 22, leg = 30},
     weapons = {{"LRM5", 4}, {"LRM5", 4}, {"LRM5", 4}, {"LRM5", 1}, {"LRM5", 1}, {"LRM5", 1}, {"LRM5", 7}, {"LRM5", 7}, {"LRM5", 7}, {"LRM5", 2}, {"LRM5", 2}, {"LRM5", 2}, {"PulseLaser_Medium", 7}, {"PulseLaser_Medium", 8}, {"PulseLaser_Medium", 5}},
     ammo = {{"LRM5", "larm", 480}, {"LRM5", "rarm", 480}},
     equip = {{"dsink", "torso"}, {"dsink", "ltorso"}, {"dsink", "rtorso"}, {"ams", "ltorso"}, {"ams", "rtorso"}, {"jjets", "lleg"}, {"jjets", "lleg"}, {"jjets", "rleg"}, {"jjets", "rleg"}, {"fcs", "ltorso"}, {"fcs", "rtorso"}, {"fcs", "larm"}, {"fcs", "rarm"}}},
}
LAB_INFO = {maxMass = 70, chassisTons = 29}   -- chassis weight is worked out so the Primary loadout comes to exactly the mech weight, the variants add their own armor, weapons, ammo and equipment on top

local function dbg(msg)
    if routine(msg) then return end
    print(msg)
    pcall(function()
        net.start("thordbg")
        net.writeString(tostring(msg))
        net.send()
    end)
end

MESHSET = {}
for _, n in ipairs(MESHNAMES) do MESHSET[n] = true end

local function clientStart()
    dbg("thor client started")
    local mat = material.load("models/debug/debugwhite")
    local texMat = nil
    local vis, ready, shown = {}, {}, {}
    local function setMat(m)
        for name, e in pairs(vis) do
            if e and isValid(e) and MESHSET[name] then pcall(function() e:setMeshMaterial(m) end) end
        end
    end
    if TextureURL ~= "" and TextureURL ~= "PASTE_LINK_HERE" then
        local ok, err = pcall(function()
            texMat = material.create("VertexLitGeneric")
            texMat:setTextureURL("$basetexture", TextureURL, function(m, url, w, h, layout)
                -- the texture is 1024x1024 and the image is drawn at its own size in the corner, so stretch it to fill
                if layout then layout(0, 0, 1024, 1024) end
                dbg("thor texture loaded " .. tostring(w) .. "x" .. tostring(h))
                setMat(texMat)
                mat = texMat
            end, function() end)
        end)
        if not ok then dbg("thor texture error: " .. tostring(err)) end
    end

    -- cockpit materials: the opaque interior, the glass grime (parts of the picture are see-through) and the plain tint
    local cpMat, glassMat, tintMat = nil, nil, nil
    local cpOK = CockpitURL ~= "" and CockpitURL ~= "PASTE_LINK_HERE"
    local shader = CockpitLit and "VertexLitGeneric" or "UnlitGeneric"
    local function loadCp(m, key)
        m:setTextureURL("$basetexture", CockpitURL, function(mm, url, w, h, layout)
            if layout then layout(0, 0, 1024, 1024) end
            dbg("thor cockpit texture " .. key .. " loaded " .. tostring(w) .. "x" .. tostring(h))
        end, function() end)
    end
    if cpOK then
        local ok, err = pcall(function()
            cpMat = material.create(shader)
            loadCp(cpMat, "interior")
            glassMat = material.create(shader)
            pcall(function() glassMat:setInt("$alphatest", 1) end)
            pcall(function() glassMat:setFloat("$alphatestreference", 0.5) end)
            pcall(function() glassMat:setInt("$translucent", 1) end)
            loadCp(glassMat, "glass")
        end)
        if not ok then dbg("thor cockpit material error: " .. tostring(err)) end
    end
    pcall(function()
        tintMat = material.create("UnlitGeneric")
        tintMat:setTexture("$basetexture", "vgui/white")
        tintMat:setInt("$translucent", 1)
        tintMat:setInt("$vertexalpha", 1)
        tintMat:setInt("$vertexcolor", 1)
    end)
    local cpMatFor = {cockpit = cpMat, glass = glassMat}

    local queue = {}
    for _, name in ipairs(MESHNAMES) do queue[#queue + 1] = name end
    table.sort(queue)
    for _, name in ipairs(queue) do
        vis[name] = hologram.create(Vector(), Angle(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        pcall(function() vis[name]:setNoDraw(true) end)
    end
    -- the cockpit interior, window grime and windscreen tint are built after the body, only if wanted
    local cpNames = {}
    if cpOK then
        cpNames[#cpNames + 1] = "cockpit"
        if GlassGrime then cpNames[#cpNames + 1] = "glass" end
    end
    for _, name in ipairs(cpNames) do
        queue[#queue + 1] = name
        vis[name] = hologram.create(Vector(), Angle(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        pcall(function() vis[name]:setNoDraw(true) end)
    end
    if tintMat and GlassTint.a > 0 then
        queue[#queue + 1] = "tint"
        vis.tint = hologram.create(Vector(), Angle(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        pcall(function() vis.tint:setNoDraw(true) end)
    end
    if tintMat and cpOK then
        queue[#queue + 1] = "cpfill"
        vis.cpfill = hologram.create(Vector(), Angle(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
        pcall(function() vis.cpfill:setNoDraw(true) end)
    end

    local function buildTint()
        -- a flat pane across the front of the cockpit, in front of the windscreen. Corners in the torso frame, meters
        local c = GlassTint
        local col = Color(c.r, c.g, c.b, c.a)
        local function P(fx, fy, fz) return Vector(fx * UPM, fy * UPM * MY, fz * UPM) end
        local a, b, cc, d = P(0.9, 0.2, 3.15), P(0.9, -2.2, 3.15), P(0.9, -2.2, 3.7), P(0.9, 0.2, 3.7)
        local verts = {}
        for _, q in ipairs({{a, b, cc}, {a, cc, d}, {a, cc, b}, {a, d, cc}}) do
            for _, p in ipairs(q) do verts[#verts + 1] = {pos = p, normal = Vector(1, 0, 0), u = 0, v = 0, color = col} end
        end
        return mesh.createFromTable(verts)
    end

    local function buildFill()
        -- plain black panels closing the open floor, back, roof and sides of the game's cockpit shell (the game never shows them)
        local function M(x, y, z) return Vector(-z * UPM, -x * UPM * MY, y * UPM) end
        local x0, x1, y0, y1, z0, z1 = -0.16, 2.15, 2.35, 3.49, -0.85, 1.28
        local quads = {
            {M(x0, y0, z0), M(x1, y0, z0), M(x1, y0, z1), M(x0, y0, z1)},     -- floor
            {M(x0, y0, z1), M(x1, y0, z1), M(x1, y1, z1), M(x0, y1, z1)},     -- back
            {M(x0, y1, -0.2), M(x1, y1, -0.2), M(x1, y1, z1), M(x0, y1, z1)}, -- roof behind the windscreen
            {M(x0, y0, z0), M(x0, y1, z0), M(x0, y1, z1), M(x0, y0, z1)},     -- side
            {M(x1, y0, z0), M(x1, y1, z0), M(x1, y1, z1), M(x1, y0, z1)},     -- side
        }
        local col = Color(0, 0, 0, 255)
        local verts = {}
        for _, q in ipairs(quads) do
            for _, t in ipairs({{1, 2, 3}, {1, 3, 4}, {1, 3, 2}, {1, 4, 3}}) do
                for _, k in ipairs(t) do verts[#verts + 1] = {pos = q[k], normal = Vector(0, 0, 1), u = 0, v = 0, color = col} end
            end
        end
        return mesh.createFromTable(verts)
    end

    -- returns a function that does a slice of the work each call and gives back the mesh once it is finished
    local function buildMesh(name)
        if name == "tint" then return buildTint end
        if name == "cpfill" then return buildFill end
        local isCp = CPMESHES[name] ~= nil
        local D = isCp and CPMESHES[name] or MESHES[name]
        local TT = isCp and CPTILES or TILES
        local sw, sh = AW, AH
        if isCp then sw, sh = CPSIZE[1], CPSIZE[2] end
        local verts = {}
        local function vert(i)
            local r = TT[D[i + 3] + 1]
            local u = (r[1] + 0.5 + D[i + 4] * (r[3] - 1)) / sw
            local vv = D[i + 5]
            if FlipV then vv = 1 - vv end
            local v = (r[2] + 0.5 + vv * (r[4] - 1)) / sh
            return Vector(D[i] * UPM, D[i + 1] * UPM * MY, D[i + 2] * UPM), u, v
        end
        local col = Color(255, 255, 255, 255)
        local pos = 1
        return function()
        local qf = (type(quotaUsed) == "function" and type(quotaMax) == "function") and quotaUsed or nil
        local budget = qf and quotaMax() * 0.35 or 0
        local last = math.min(#D, pos + 18 * (qf and 3000 or 40) - 1)   -- adaptive: stops early when this client nears its CPU limit
        for i = pos, last, 18 do
            if qf and i > pos and qf() > budget then last = i - 1 break end
            local a, ua, va = vert(i)
            local b, ub, vb = vert(i + 6)
            local c, uc, vc = vert(i + 12)
            local n = (b - a):cross(c - a)
            if n:getLength() > 0.0001 then
                n = n:getNormalized()
                verts[#verts + 1] = {pos = a, normal = -n, u = ua, v = va, color = col}
                verts[#verts + 1] = {pos = b, normal = -n, u = ub, v = vb, color = col}
                verts[#verts + 1] = {pos = c, normal = -n, u = uc, v = vc, color = col}
                verts[#verts + 1] = {pos = a, normal = n, u = ua, v = va, color = col}
                verts[#verts + 1] = {pos = c, normal = n, u = uc, v = vc, color = col}
                verts[#verts + 1] = {pos = b, normal = n, u = ub, v = vb, color = col}
            end
        end
        pos = last + 1
        if pos > #D then return mesh.createFromTable(verts) end
        end
    end

    -- meshes are built a few hundred triangles at a time, so a slow computer (or a late joiner) stays under the cpu limit
    local buildStep, buildName
    -- the mesh data lives in a text file on GitHub: one line per part, "M" or "C" (cockpit), a space, the name, "|", then the numbers
    local MD = {ready = false, tries = 0, at = 0, asked = false, lines = nil, i = 0}
    local function meshGet()
        if MD.busy or timer.curtime() < MD.at then return end
        if not hasPermission("http.get", MeshURL) then
            if not MD.asked then
                MD.asked = true
                pcall(setupPermissionRequest, {"http.get"}, "MW3 Thor downloads its mesh data from GitHub.", true)
                dbg("thor needs the http.get permission to download its mesh data, accept the chip's permission request")
            end
            MD.at = timer.curtime() + 1
            return
        end
        if not http.canRequest() then MD.at = timer.curtime() + 0.5 return end
        MD.busy = true
        local function retry(why)
            MD.busy = false
            MD.tries = MD.tries + 1
            MD.at = timer.curtime() + math.min(2 * MD.tries, 15)
            if MD.tries == 5 then dbg("thor mesh data download keeps failing (" .. tostring(why) .. ")") end
        end
        local ok = pcall(http.get, MeshURL, function(body, _, _, code)
            if code ~= 200 or #body < 100 then return retry("HTTP " .. tostring(code)) end
            -- Starfall refuses patterns on strings this long, so the text is cut up with plain finds
            local lines, p, nb = {}, 1, #body
            while p <= nb do
                local e = body:find("\n", p, true) or nb + 1
                if e > p then lines[#lines + 1] = body:sub(p, e - 1) end
                p = e + 1
            end
            MD.lines, MD.i, MD.busy = lines, 0, false
            dbg("thor mesh data downloaded, " .. #lines .. " parts")
        end, retry)
        if not ok then MD.busy = false; MD.at = timer.curtime() + 1 end
    end
    -- one part is read per frame
    local function meshParse()
        MD.i = MD.i + 1
        local ln = MD.lines[MD.i]
        if not ln then MD.ready, MD.lines = true, nil return end
        local bar = ln:find("|", 1, true)
        if not bar then return end
        local kind, name = ln:sub(1, 1), ln:sub(3, bar - 1)
        local D, n, p, nl = {}, 0, bar + 1, #ln
        while p <= nl do
            local e = ln:find(",", p, true) or nl + 1
            n = n + 1; D[n] = tonumber(ln:sub(p, e - 1))
            p = e + 1
        end
        if kind == "C" then CPMESHES[name] = D else MESHES[name] = D end
    end
    hook.add("think", "thorbuild", function()
        if not MD.ready then
            if MD.lines then meshParse() else meshGet() end
            return
        end
        if not buildStep then
            buildName = table.remove(queue, 1)
            if not buildName then hook.remove("think", "thorbuild") return end
            local okb, fn = pcall(buildMesh, buildName)
            if not okb then dbg("thor mesh error (" .. buildName .. "): " .. tostring(fn)) return end
            buildStep = fn
        end
        local ok, res = pcall(buildStep)
        if ok and not res then return end
        buildStep = nil
        local name = buildName
        if ok then
            ready[name] = res
            local e = vis[name]
            pcall(e.setMesh, e, res)
            pcall(e.setRenderBounds, e, Vector(-1500, -1500, -1500), Vector(1500, 1500, 1500))
            if name == "tint" or name == "cpfill" then e:setMeshMaterial(tintMat)
            elseif CPMESHES[name] then e:setMeshMaterial(cpMatFor[name] or mat)
            else e:setMeshMaterial(mat) end
            shown[name] = nil
            dbg("thor mesh built: " .. name)
        else
            dbg("thor mesh error (" .. name .. "): " .. tostring(res))
        end
    end)

    local focus = 0
    for i, n in ipairs(PartList) do if n == ShowOnly then focus = i end end
    local focusInfo = ""
    local function setFocus(i)
        focus = i
        if i == 0 then focusInfo = "all parts" return end
        local n = PartList[i]
        local D = MESHES[n]
        if not D then focusInfo = n .. "   (mesh data still loading)" return end
        local seen, names = {}, {}
        for q = 1, #D, 6 do
            local t = D[q + 3] + 1
            if not seen[t] then seen[t] = true; names[#names + 1] = TILENAMES[t] end
        end
        focusInfo = string.format("%s   %d triangles   textures: %s", n, #D / 18, table.concat(names, ", "))
    end
    setFocus(focus)
    local st, drawn = nil, nil
    local phase, stride, prevDY, gaitW, gaitDir = 0, nil, nil, nil, 1
    local footYaw = {0, 0}
    local lean = 0
    local footGz, hipBase = {}, nil
    net.receive("thorstate", function()
        local pos = net.readVector()
        local y, ty, speed, occ, cro = net.readFloat(), net.readFloat(), net.readFloat(), net.readFloat(), net.readFloat()
        local ws, off, dead, tumble = net.readFloat(), net.readFloat(), net.readFloat(), net.readFloat()
        local ay, ap = net.readFloat(), net.readFloat()
        st = {pos = pos, y = y, ty = ty, speed = speed, occ = occ, crouch = cro, wstage = ws, off = off, dead = dead, tumble = tumble, ay = ay, ap = ap, t = timer.curtime()}
    end)
    local function cDiff(a, b) return (a - b + 180) % 360 - 180 end
    local function off(name) local n = NODES[name]; return Vector(n[2], n[3] * MY, n[4]) end
    local function place(name, pos, ang)
        local e = vis[name]
        if e and isValid(e) then
            e:setPos(pos); e:setAngles(ang)
        end
    end
    local torsoPivot = Vector()
    local torsoAng = Angle()
    local view = clamp(math.floor(StartView), 1, 3)
    local VIEWNAMES = {"behind", "above", "cockpit"}
    local Lab = {yaw = LabYaw, open = false, variant = 1, mount = 1, scroll = 0, hits = {}, loadout = {}, modified = false, msg = ""}
    pcall(function()
        hook.add("inputpressed", "thorview", function(key)
            if key == ViewKey and not Lab.open then view = view % 3 + 1 end
            if key == FireModeKey and Lab.canOpen and not Lab.open and not MS.test.open then W.toggleMode() end
            if Lab.canOpen and not Lab.open and not MS.test.open and not (st and (st.off or 0) > 0.5) then
                if key >= 2 and key <= 10 then W.select(key - 1) elseif key == 1 then W.select(10) end
                if key == (MOUSE_LEFT or 107) then W.held = true; W.cur = nil; W.fresh = true; W.fire() end
            end
            if key == (MOUSE_MIDDLE or 109) and Lab.canOpen and not Lab.open and not MS.test.open then TG.doMark() end
            if key == PowerKey and Lab.canOpen and not Lab.open and not MS.test.open then pcall(function() MS.ensureExtra(); net.start("thorpower"); net.send() end) end
            if key == DeathKey and Lab.canOpen and not Lab.open then pcall(function() net.start("thordie"); net.send() end) end
            if key == CrouchKey and Lab.canOpen and not Lab.open then pcall(function() net.start("thorcrouch"); net.send() end) end
        end)
    end)

    hook.add("think", "thoranim", function()
        if not st then return end
        local dt = 0.015
        pcall(function() dt = timer.frametime() end)
        local age = math.min(timer.curtime() - st.t, 0.1)
        local fwdv = Angle(0, st.y, 0):getForward()
        local tgtPos = st.pos + fwdv * (st.speed * UPM * age)
        if not drawn then drawn = {pos = tgtPos, y = st.y, ty = st.ty, speed = st.speed} end
        local k = 1 - math.exp(-MechSmooth * dt)
        drawn.pos = drawn.pos + (tgtPos - drawn.pos) * k
        drawn.y = drawn.y + cDiff(st.y, drawn.y) * k
        drawn.ty = drawn.ty + cDiff(st.ty, drawn.ty) * k
        drawn.speed = drawn.speed + (st.speed - drawn.speed) * k
        drawn.crouch = (drawn.crouch or 0) + (st.crouch - (drawn.crouch or 0)) * clamp(dt * CrouchSpeed, 0, 1)
        drawn.shut = (drawn.shut or 0) + ((st.off or 0) - (drawn.shut or 0)) * clamp(dt * ShutdownRate, 0, 1)
        -- destroyed: topple backwards, burn, make noise
        local nowT = timer.curtime()
        Death.sh, Death.el, Death.tw, Death.tuck = 0, 0, 0, 0
        -- where the arms are told to point. The pilot's own screen aims at the spot under the mouse cursor; everyone else gets the aim
        -- direction in steps from the server, smoothed like the rest of the mech
        do
            drawn.ay = drawn.ay or st.ay
            drawn.ap = drawn.ap or st.ap
            drawn.ay = drawn.ay + cDiff(st.ay, drawn.ay) * k
            drawn.ap = drawn.ap + (st.ap - drawn.ap) * k
            drawn.aimE = nil
            if Lab.canOpen and TG.o and TG.a and not W.zoneDead.radar then
                local okv, v = pcall(function() return player():getVehicle() end)
                local dirv = TG.a:getForward()
                local far = TG.o + dirv * 30000
                local ok, tr = pcall(trace.line, TG.o, far, {v, player()})
                drawn.aimE = (ok and tr and tr.Hit) and tr.HitPos or far
            end
        end
        if (st.dead or 0) > 0.5 then
            if not Death.t then
                Death.t = nowT
                Death.done = {}
                Death.nextLoop = 1.2
                pcall(function() MS.ensureExtra() end)
            end
            local age = nowT - Death.t
            Death.setup(drawn.pos, drawn.y, DeathFall(age), -1)
            local sp = drawn.pos + Vector(0, 0, 160)
            for i, d in ipairs(DeathSounds) do
                if age >= d[1] and not Death.done[i] then
                    Death.done[i] = true
                    if d[3] then MS.voice(d[2]) else MS.play(d[2], sp, 1, 1) end
                end
            end
            if age >= Death.nextLoop and age < DeathBurnTime then
                Death.nextLoop = age + 0.9
                MS.play("wep_flame_loop", sp, 0.7, 1)
            end
        elseif (st.tumble or 0) > 0.5 then
            Death.t = nil
            if not Death.tt then
                Death.tt = nowT
                Death.tdone = {}
                pcall(function() MS.ensureExtra() end)
            end
            local age = nowT - Death.tt
            local P = TumblePose(age)
            Death.setup(drawn.pos, drawn.y, P.fall, 1)
            Death.sh, Death.el, Death.tw, Death.tuck = P.sh, P.el, P.tw, P.tuck
            local sp = drawn.pos + Vector(0, 0, 160)
            for i, d in ipairs(TumbleSounds) do
                if age >= d[1] and not Death.tdone[i] then
                    Death.tdone[i] = true
                    MS.play(d[2], sp, 1, 1)
                end
            end
        else
            Death.t, Death.tt = nil, nil
            Death.fall = 0
        end

        -- poses come from the server: every part has a carrier prop holding its final pose, the meshes copy it
        local tp, ta = torsoPivot, torsoAng
        if CR then
            for _, n in ipairs(PartList) do
                local c, e = CR[n], vis[n]
                if c and e and isValid(c) and isValid(e) then
                    local cp, ca = c:getPos(), c:getAngles()
                    e:setPos(cp); e:setAngles(ca)
                    if n == "torso" then tp, ta = cp, ca; torsoPivot, torsoAng = cp, ca end
                end
            end
        end
        local inCp = view == 3 and not Lab.open and Lab.canOpen == true   -- only the pilot sitting in this mech sees the cockpit view, everyone else (and you, once you get out) sees the whole mech
        for i, n in ipairs(PartList) do
            local e = vis[n]
            local want = ((focus == 0) or (focus == i)) and not (inCp and HideInCockpit[n])
            if e and isValid(e) and ready[n] and shown[n] ~= want then
                shown[n] = want
                e:setNoDraw(not want)
            end
        end
        -- cockpit interior, grime and tint ride on the torso and only show from inside
        for _, n in ipairs({"cockpit", "glass", "tint", "cpfill"}) do
            local e = vis[n]
            if e and isValid(e) and ready[n] then
                if inCp then place(n, tp, ta) end
                if shown[n] ~= inCp then
                    shown[n] = inCp
                    e:setNoDraw(not inCp)
                end
            end
        end
    end)

    net.receive("thorstep", function()
        local li, pos, g, mat, wet = net.readUInt(2), net.readVector(), net.readFloat(), net.readUInt(8), net.readBool()
        MS.mat[li] = mat
        MS.wet[li] = wet and "step_water" or nil
        MS.step(li, pos, g)
    end)
    -- CR holds the carrier prop of each part. Kept as a global so the animation hook stays under the upvalue limit
    CR, CRW = {}, nil
    net.receive("thorcarriers", function()
        local n = net.readUInt(8)
        local w = {}
        for i = 1, n do
            local name = net.readString()
            w[name] = net.readUInt(16)
        end
        CRW = w
    end)
    timer.create("thorcr", 0.5, 0, function()
        if not CRW then return end
        for name, idx in pairs(CRW) do
            local e = entity(idx)
            if e and isValid(e) then CR[name] = e elseif CR[name] then CR[name] = nil end
        end
    end)

    if ChipMarker then
        pcall(function()
            local mk = hologram.create(chip():getPos() + Vector(0, 0, ChipMarkerHeight * UPM), Angle(), "models/hunter/misc/sphere025x025.mdl", Vector(4, 4, 4))
            if mk then mk:setColor(Color(80, 220, 255, 255)) end
        end)
    end
    -- other players ask for the hud again whenever they sit in this mech, the first call at start only worked for the owner
    local hudNext, hudOn, hudWarned = 0, false, false
    hook.add("think", "thorhudask", function()
        local t = timer.curtime()
        if t < hudNext then return end
        hudNext = t + 0.5
        local okv, v = pcall(function() return player():getVehicle() end)
        local near = okv and v and isValid(v) and drawn and v:getPos():getDistance(drawn.pos) < (SeatHeight * UPM + 400 + 12 * UPM)
        if near and not hudOn then
            local okh, errh = pcall(function() enableHud(player(), true) end)
            hudOn = okh
            if okh then dbg("thor enableHud on sitting: ok")
            else
                hudNext = t + 10   -- no permission yet, so ask again in a while instead of every half second
                if not hudWarned then hudWarned = true; dbg("thor enableHud on sitting: refused, trying again now and then") end
            end
        elseif not near then
            hudOn = false
        end
    end)
    local okHud, errHud = pcall(function() enableHud(player(), true) end)
    dbg("thor enableHud: " .. (okHud and "ok" or tostring(errHud)))
    local camOn = false
    local lastSend = 0

    -- ===== sounds =====
    -- one table so the functions stay under the 60 upvalue limit. Handles: engine and servo loops, three 3d handles on the sprite file so clips can
    -- overlap (steps, thuds, weapons later) and one 2d handle for the announcer and the menu
    MS = {snd = {}, ends = {}, queue = {}, loops = {}, prev = {}, mat = {}, wet = {}, pending = {}, seq = {}, fade = {}, patience = {collide1 = 0.3, collide2 = 0.3, collide3 = 0.3, collide4 = 0.3, collide5 = 0.3, ui_rollover = 0.2, ui_select = 0.5, ui_error = 0.5, ui_move = 0.5, vox_powerup = 6}}
    local SURF = {}
    SURF[MAT_CONCRETE or 67] = "step_concrete"; SURF[MAT_TILE or 84] = "step_concrete"
    SURF[MAT_DIRT or 68] = "step_dirt"; SURF[MAT_SAND or 78] = "step_dirt"
    SURF[MAT_GRASS or 85] = "step_grass"; SURF[MAT_FOLIAGE or 79] = "step_grass"
    SURF[MAT_SNOW or 74] = "step_snow"
    SURF[MAT_METAL or 77] = "step_metal"; SURF[MAT_GRATE or 71] = "step_metal"; SURF[MAT_VENT or 86] = "step_metal"
    SURF[MAT_SLOSH or 83] = "step_water"
    MS.surf = SURF
    function MS.load()
        local list = {}
        local function add(n, url, flags) if url and url ~= "" then list[#list + 1] = {n, url, flags} end end
        add("engine", EngineURL, "3d mono noblock noplay")
        add("engine2", EngineURL, "3d mono noblock noplay")
        add("sfx1", SfxURL, "3d mono noblock noplay")
        add("ui", SfxURL, "mono noblock noplay")
        add("sfx2", SfxURL, "3d mono noblock noplay")
        add("servo", ServoURL, "3d mono noblock noplay")
        add("sfx3", SfxURL, "3d mono noblock noplay")
        MS.queue = list
    end
    MS.load()
    hook.add("think", "thorsndload", function()
        local t = timer.curtime()
        if MS.retry then
            for i = #MS.retry, 1, -1 do
                if t >= MS.retry[i][1] then MS.queue[#MS.queue + 1] = MS.retry[i][2]; table.remove(MS.retry, i) end
            end
        end
        if #MS.queue == 0 or t - (MS.lastLoad or 0) < 0.3 then return end
        MS.lastLoad = t
        local item = table.remove(MS.queue, 1)
        local ok, err = pcall(function()
            bass.loadURL(item[2], item[3], function(snd, errNum, errName)
                if snd then
                    MS.snd[item[1]] = snd
                    -- a freshly loaded sound starts playing by itself, so stop it
                    pcall(function() snd:pause() end)
                    pcall(function() snd:setFade(250, SoundRadius) end)
                    if SoundDebug then dbg("thor sound loaded: " .. item[1]) end
                else
                    if (item.tries or 0) == 0 then dbg("thor sound failed, will keep trying: " .. item[1] .. " " .. tostring(errNum) .. " " .. tostring(errName)) end
                    -- a failed download (timeout on a busy connection) is tried again a few seconds later instead of leaving that sound silent for good
                    item.tries = (item.tries or 0) + 1
                    if item.tries <= 12 then
                        MS.retry = MS.retry or {}
                        MS.retry[#MS.retry + 1] = {timer.curtime() + math.min(3 * item.tries, 20), item}
                    end
                end
            end)
        end)
        if not ok then dbg("thor sound error (" .. item[1] .. "): " .. tostring(type(err) == "table" and (err.message or err.msg or err[1]) or err):sub(1, 140)) end
    end)
    -- the big file with the weapons and the rest is only downloaded when one of its sounds is wanted
    function MS.ensureExtra()
        if MS.extraQueued or ExtraURL == "" then return end
        MS.extraQueued = true
        MS.queue[#MS.queue + 1] = {"x3", ExtraURL, "3d mono noblock noplay"}
        MS.queue[#MS.queue + 1] = {"x2", ExtraURL, "mono noblock noplay"}
        -- two more 3d handles so impacts and explosions do not cut off a long firing sound
        MS.queue[#MS.queue + 1] = {"x4", ExtraURL, "3d mono noblock noplay"}
        MS.queue[#MS.queue + 1] = {"x5", ExtraURL, "3d mono noblock noplay"}
    end
    net.receive("thorbump", function()
        local p = net.readVector()
        MS.play("collide" .. math.random(1, 5), p + Vector(0, 0, 150), BumpVolume, 1)
    end)
    -- the pilot hears everything at full level wherever the camera is, other players hear it fade out by SoundRadius
    function MS.fadeFor(snd)
        pcall(function() snd:setFade(250, Lab.canOpen and 100000 or SoundRadius) end)
    end
    function MS.audible(pos)
        if Lab.canOpen then return true end
        local okp, d = pcall(function() return player():getPos():getDistance(pos) end)
        return okp and d <= SoundRadius
    end
    -- play one clip from the sprite file. pool is "ui" for the 2d handle, otherwise the earliest free 3d handle is used
    function MS.play(name, pos, vol, pitch, pool, retry)
        local def = MechSoundSprite[name]
        if not def then return end
        local ex = def[3]
        if ex then MS.ensureExtra() end
        local pick
        if pool == "ui" then
            -- the 2d handles play at the same level wherever you are, so only the pilot (and whoever just stepped out) gets them
            if Lab.canOpen then MS.pilotT = timer.curtime() end
            if not (Lab.canOpen or timer.curtime() - (MS.pilotT or -100) < 12) then return end
            pick = ex and MS.snd.x2 and "x2" or (not ex and MS.snd.ui and "ui") or nil
        else
            if not MS.audible(pos) then return end
            local best
            for _, k in ipairs(ex and {"x3", "x4", "x5"} or {"sfx1", "sfx2", "sfx3"}) do
                if MS.snd[k] then
                    local e = MS.ends[k] or 0
                    if not best or e < best then pick, best = k, e end
                end
            end
        end
        if not pick then return end
        local ok = false
        pcall(function()
            local snd = MS.snd[pick]
            if pool ~= "ui" then snd:setPos(pos); MS.fadeFor(snd) end
            snd:setVolume((vol or 1) * SoundVolume)
            snd:setPitch(pitch or 1)
            snd:setTime(def[1])
            -- the file is still downloading when it can not jump this far in yet, and it would play from the start (the footsteps), so wait
            local at = snd:getTime()
            if type(at) == "number" and math.abs(at - def[1]) > 0.4 then
                snd:pause()
                return
            end
            snd:play()
            local len = def[2]
            if name:find("^step_") then len = math.min(len, StepLength) end
            local endT = timer.curtime() + len / (pitch or 1)
            MS.ends[pick] = endT
            if len < def[2] then MS.fade[pick] = {t0 = endT - math.min(StepFade, len), t1 = endT, vol = (vol or 1) * SoundVolume} else MS.fade[pick] = nil end
            ok = true
        end)
        if not ok and not retry then
            MS.pending[#MS.pending + 1] = {name, pos, vol, pitch, pool, timer.curtime() + (MS.patience[name] or (ex and 10 or 2.5))}
        end
        return ok
    end
    function MS.ui(name, vol) MS.play(name, nil, vol, 1, "ui") end
    -- an announcement made of several phrases is played one after another with VoxGap between them
    function MS.voice(name)
        local parts = VoxSplit[name]
        if not parts then MS.play(name, nil, VoiceVolume, 1, "ui") return end
        local t = timer.curtime()
        for i, p in ipairs(parts) do
            MS.seq[#MS.seq + 1] = {t, name .. "_" .. i}
            t = t + (p[2] - p[1]) + VoxGap
        end
    end
    -- a foot has just come down
    function MS.step(li, pos, g)
        if not StepSounds then return end
        local name = MS.wet[li] or SURF[MS.mat[li] or 0] or "step_default"
        MS.play(name, pos, StepVolume * (0.55 + 0.45 * clamp(g, 0, 1)), 0.96 + math.random() * 0.08)
    end
    function MS.loop(name, on, pos, vol, pitch)
        local snd = MS.snd[name]
        if not snd then return end
        on = on and MS.audible(pos)
        pcall(function()
            if on then
                snd:setPos(pos)
                MS.fadeFor(snd)
                snd:setVolume(vol * SoundVolume)
                if pitch then snd:setPitch(pitch) end
                if not MS.loops[name] then
                    snd:setLooping(true)
                    snd:play()
                    MS.loops[name] = true
                end
            elseif MS.loops[name] then
                snd:pause()
                MS.loops[name] = false
            end
        end)
    end
    -- the engine loop is two copies of the same clip half a cycle apart, each fading in and out with a sine curve that sums to a constant,
    -- so the point where the clip wraps round is never heard
    function MS.engine(on, pos, vol, pitch)
        local a, b = MS.snd.engine, MS.snd.engine2
        if not (a and b) then return end
        on = on and MS.audible(pos)
        pcall(function()
            if on then
                if not MS.loops.engine then
                    local len = 2.44
                    pcall(function() len = a:getLength() end)
                    MS.engLen = len
                    a:setLooping(true); b:setLooping(true)
                    a:setTime(0); b:setTime(len / 2)
                    a:play(); b:play()
                    MS.loops.engine = true
                    MS.engT0 = timer.curtime()
                end
                local len = MS.engLen
                local ph = ((timer.curtime() - MS.engT0) * pitch % len) / len
                pcall(function() ph = (a:getTime() % len) / len end)
                local sa, sb = math.sin(math.pi * ph), math.cos(math.pi * ph)
                a:setPos(pos); b:setPos(pos)
                MS.fadeFor(a); MS.fadeFor(b)
                a:setPitch(pitch); b:setPitch(pitch)
                a:setVolume(vol * sa * sa * SoundVolume)
                b:setVolume(vol * sb * sb * SoundVolume)
            elseif MS.loops.engine then
                a:pause(); b:pause()
                MS.loops.engine = false
            end
        end)
    end
    -- see-through sphere showing how far other players can hear it, only while you are out of the seat
    local rangeHolo
    hook.add("think", "thorrange", function()
        local show = ShowSoundRadius and drawn and not Lab.canOpen
        if not show then
            if rangeHolo and isValid(rangeHolo) then pcall(function() rangeHolo:setNoDraw(true) end) end
            return
        end
        if not rangeHolo then
            local ok, res = pcall(function()
                local r, seg, rings = SoundRadius, 24, 14
                local function pt(i, j)
                    local th, ph = j / rings * math.pi, i / seg * 2 * math.pi
                    return Vector(r * math.sin(th) * math.cos(ph), r * math.sin(th) * math.sin(ph), r * math.cos(th))
                end
                local verts = {}
                local function tri(a, b, c)
                    local n = (b - a):cross(c - a)
                    n = n:getLength() > 0.0001 and n:getNormalized() or Vector(0, 0, 1)
                    for _, q in ipairs({{a, b, c, n}, {a, c, b, -n}}) do
                        for k = 1, 3 do verts[#verts + 1] = {pos = q[k], normal = q[4], u = 0, v = 0} end
                    end
                end
                for j = 0, rings - 1 do
                    for i = 0, seg - 1 do
                        local a, b, c, d = pt(i, j), pt(i + 1, j), pt(i + 1, j + 1), pt(i, j + 1)
                        tri(a, b, c); tri(a, c, d)
                    end
                end
                local e = hologram.create(drawn.pos, Angle(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
                pcall(e.setMesh, e, mesh.createFromTable(verts))
                pcall(e.setRenderBounds, e, Vector(-1500, -1500, -1500), Vector(1500, 1500, 1500))
                e:setMeshMaterial(material.load("models/debug/debugwhite"))
                pcall(function() e:setRenderMode(RENDERMODE.TRANSALPHA) end)
                e:setColor(Color(90, 200, 255, 45))
                return e
            end)
            if ok then rangeHolo = res else dbg("sound radius sphere error: " .. tostring(res)); ShowSoundRadius = false end
            return
        end
        if isValid(rangeHolo) then
            rangeHolo:setNoDraw(false)
            rangeHolo:setPos(drawn.pos + Vector(0, 0, 150))
        end
    end)
    hook.add("think", "thorsound", function()
        local t = timer.curtime()
        -- stop a clip when it is over so it does not run on into the next one in the file
        for k, f in pairs(MS.fade) do
            if t >= f.t1 then MS.fade[k] = nil
            elseif t >= f.t0 and MS.snd[k] then pcall(function() MS.snd[k]:setVolume(f.vol * ((f.t1 - t) / (f.t1 - f.t0)) ^ 2) end) end
        end
        for k, e in pairs(MS.ends) do
            if t >= e then
                MS.ends[k] = nil
                local snd = MS.snd[k]
                if snd then pcall(function() snd:pause() end) end
            end
        end
        while MS.seq[1] and t >= MS.seq[1][1] do
            local item = table.remove(MS.seq, 1)
            MS.play(item[2], nil, VoiceVolume, 1, "ui")
        end
        for i = #MS.pending, 1, -1 do
            local p = MS.pending[i]
            if t > p[6] or MS.play(p[1], p[2], p[3], p[4], p[5], true) then table.remove(MS.pending, i) end
        end
        if not (st and drawn) then return end
        local pos = drawn.pos + Vector(0, 0, 150)
        local occ = st.occ > 0.5
        local wreck = (st.dead or 0) > 0.5   -- once destroyed the power down and power up sounds stay quiet, the death has its own
        if MS.occ == nil then MS.occ = occ end
        if occ ~= MS.occ then
            MS.occ = occ
            MS.tOn = occ and t or nil
            if not wreck and not (not occ and MS.off) then MS.play(occ and "engine_up" or "engine_down", pos, 1, 1) end
            if not occ then MS.off = false end
        end
        -- shutdown and power back up from the P key
        local off = (st.off or 0) > 0.5
        if MS.off == nil then MS.off = off end
        if off ~= MS.off then
            MS.off = off
            if wreck then
            elseif off then
                MS.play("engine_down", pos, 1, 1)
                local at = t
                for _, v in ipairs(ShutdownVoices) do
                    MS.seq[#MS.seq + 1] = {at, v}
                    at = at + VoxLength(v) + ShutdownGap
                end
            else
                MS.tOn = t
                MS.play("engine_up", pos, 1, 1)
                MS.voice(SndPowerUp)
            end
        end
        -- the pilot's announcer
        local pilot = Lab.canOpen == true
        if pilot ~= MS.pilot then
            if MS.pilot ~= nil and not wreck and not (not pilot and MS.off) then MS.voice(pilot and SndPowerUp or SndPowerDown) end
            MS.pilot = pilot
        end
        -- crouch
        local cr = (st.crouch or 0) > 0.5
        if MS.cr == nil then MS.cr = cr end
        if cr ~= MS.cr then MS.cr = cr; MS.play("crouch", pos, 1, 1) end
        -- engine runs once the power up is over, pitch follows speed
        local spd = clamp(math.abs(drawn.speed) / (MaxSpeedKph / 3.6), 0, 1)
        MS.eng = (MS.eng or 0) + (((occ and not MS.off and MS.tOn and t - MS.tOn > 2.6) and 1 or 0) - (MS.eng or 0)) * clamp(timer.frametime() * 0.9, 0, 1)
        MS.engine(MS.eng > 0.02, pos, EngineVolume * MS.eng, 0.75 + 0.275 * spd)
        -- servo loop while the torso is turning
        local ty = drawn.ty
        MS.lastTy = MS.lastTy or ty
        local dt = math.max(timer.frametime(), 0.001)
        local rate = math.abs(cDiff(ty, MS.lastTy)) / dt
        MS.lastTy = ty
        MS.servo = (MS.servo or 0) + (clamp(rate / 50, 0, 1) - (MS.servo or 0)) * clamp(dt * 6, 0, 1)
        MS.loop("servo", ServoSound and occ and MS.servo > 0.03, pos, ServoVolume * MS.servo, 0.8 + 0.4 * MS.servo)
    end)

    -- ===== sound test menu (key O) =====
    MS.test = {open = false, tab = 1, scroll = 0, hits = {}}
    MS.tabs = {"Steps", "Body", "Voice", "Weapons", "Menu", "All"}
    function MS.group(n)
        if n:find("^step_") then return "Steps" end
        if n:find("^vox_") then return "Voice" end
        if n:find("^ui_") then return "Menu" end
        if n:find("^wep_") or n:find("^vox_wep_") or n:find("^ricochet") or n:find("^ammo_") or n:find("^energy_") or n:find("^part_") or n:find("^exp_") then return "Weapons" end
        return "Body"
    end
    function MS.testPlay(n)
        local g = MS.group(n)
        if g == "Voice" or g == "Menu" then MS.play(n, nil, 1, 1, "ui")
        elseif drawn then MS.play(n, drawn.pos + Vector(0, 0, 150), 1, 1) end
        MS.test.last = n
    end
    function MS.testOpen(on)
        MS.test.open = on
        pcall(function() input.enableCursor(on) end)
    end
    function MS.drawTest(w, h)
        local T = MS.test
        local s = clamp(h / 1080, 0.6, 1.6)
        if not T.font or T.fs ~= s then
            T.fs = s
            pcall(function()
                T.font = render.createFont("Roboto", math.floor(18 * s), 500, true)
                T.big = render.createFont("Roboto", math.floor(30 * s), 700, true)
            end)
        end
        local mx, my = 0, 0
        pcall(function() mx, my = input.getCursorPos() end)
        T.mx, T.my = mx, my
        T.hits = {}
        local pw, ph = 620 * s, 760 * s
        local x0, y0 = (w - pw) / 2, (h - ph) / 2
        render.setColor(Color(0, 12, 4, 225)); render.drawRect(x0, y0, pw, ph)
        render.setColor(Color(110, 255, 110, 255)); render.drawLine(x0, y0, x0 + pw, y0); render.drawLine(x0, y0 + ph, x0 + pw, y0 + ph)
        local function text(x, y, str, c, xa, f)
            render.setColor(c)
            if f then pcall(render.setFont, f) end
            render.drawSimpleText(x, y, tostring(str), xa or 0, 1)
        end
        local cGreen, cAmber, cText = Color(110, 255, 110, 255), Color(255, 190, 50, 255), Color(225, 235, 225, 255)
        text(x0 + 16 * s, y0 + 28 * s, "SOUND TEST", cAmber, 0, T.big)
        text(x0 + pw - 16 * s, y0 + 28 * s, "click a sound to play it, O closes", cGreen, 2, T.font)
        local tx = x0 + 16 * s
        for i, nm in ipairs(MS.tabs) do
            local tw = (#nm * 10 + 16) * s
            text(tx, y0 + 70 * s, nm, i == T.tab and cAmber or cGreen, 0, T.font)
            if i == T.tab then render.setColor(cAmber); render.drawRect(tx, y0 + 84 * s, #nm * 9 * s, 2 * s) end
            local ii = i
            T.hits[#T.hits + 1] = {x = tx - 4 * s, y = y0 + 54 * s, w = tw, h = 34 * s, fn = function() T.tab = ii; T.scroll = 0 end}
            tx = tx + tw + 8 * s
        end
        local list = {}
        for _, n in ipairs(MechSoundOrder) do
            if MS.tabs[T.tab] == "All" or MS.group(n) == MS.tabs[T.tab] then list[#list + 1] = n end
        end
        local rowH = 26 * s
        local ly0, lyEnd = y0 + 100 * s, y0 + ph - 60 * s
        local vis = math.max(1, math.floor((lyEnd - ly0) / rowH))
        T.scroll = clamp(T.scroll, 0, math.max(0, #list - vis))
        T.vis = vis
        local y = ly0
        for i = T.scroll + 1, math.min(#list, T.scroll + vis) do
            local n = list[i]
            local over = mx >= x0 + 12 * s and mx <= x0 + pw - 12 * s and my >= y and my <= y + rowH - 2 * s
            render.setColor(over and Color(30, 80, 36, 235) or (T.last == n and Color(60, 50, 10, 235) or Color(10, 22, 12, 215)))
            render.drawRect(x0 + 12 * s, y, pw - 24 * s, rowH - 2 * s)
            text(x0 + 20 * s, y + rowH / 2 - s, n, cText, 0, T.font)
            local def = MechSoundSprite[n]
            if def then text(x0 + pw - 20 * s, y + rowH / 2 - s, string.format("%.2fs", def[2]), cGreen, 2, T.font) end
            local nn = n
            T.hits[#T.hits + 1] = {x = x0 + 12 * s, y = y, w = pw - 24 * s, h = rowH - 2 * s, fn = function() MS.testPlay(nn) end}
            y = y + rowH
        end
        text(x0 + 16 * s, y0 + ph - 30 * s, T.last and ("last: " .. T.last) or "nothing played yet", cText, 0, T.font)
        local bx, by, bw, bh = x0 + pw - 140 * s, y0 + ph - 48 * s, 120 * s, 34 * s
        local over = mx >= bx and mx <= bx + bw and my >= by and my <= by + bh
        render.setColor(over and Color(30, 80, 36, 235) or Color(10, 22, 12, 215)); render.drawRect(bx, by, bw, bh)
        text(bx + bw / 2, by + bh / 2, "STOP", over and cAmber or cGreen, 1, T.font)
        T.hits[#T.hits + 1] = {x = bx, y = by, w = bw, h = bh, fn = function()
            for k, snd in pairs(MS.snd) do
                if k == "sfx1" or k == "sfx2" or k == "sfx3" or k == "ui" or k == "x2" or k == "x3" or k == "x4" or k == "x5" then pcall(function() snd:pause() end) end
            end
        end}
    end
    pcall(function()
        hook.add("inputpressed", "thortest", function(key)
            if key == TestKey and (MS.test.open or (Lab.canOpen and not Lab.open)) then MS.testOpen(not MS.test.open)
            elseif MS.test.open and key == (MOUSE_LEFT or 107) then
                local mx, my = MS.test.mx or 0, MS.test.my or 0
                pcall(function() mx, my = input.getCursorPos() end)
                for i = #MS.test.hits, 1, -1 do
                    local b = MS.test.hits[i]
                    if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then b.fn() break end
                end
            end
        end)
        hook.add("mousewheeled", "thortest", function(delta)
            if MS.test.open then MS.test.scroll = MS.test.scroll + (delta > 0 and -3 or 3) end
        end)
    end)
    -- the cursor has to go back when you leave the seat
    hook.add("think", "thortestclose", function()
        if MS.test.open and not Lab.canOpen then MS.testOpen(false) end
    end)

    -- ===== mech lab menu =====
    local LOCS = {   -- order on the screen, key, name, critical slots
        {"head", "Head", 6}, {"torso", "Center Torso", 12}, {"rtorso", "Right Torso", 12}, {"ltorso", "Left Torso", 12},
        {"rarm", "Right Arm", 12}, {"larm", "Left Arm", 12}, {"rleg", "Right Leg", 6}, {"lleg", "Left Leg", 6},
    }
    local LOCINFO = {}
    for _, l in ipairs(LOCS) do LOCINFO[l[1]] = l end
    local FIXED = {   -- the parts of the chassis that cannot be removed, name and slots
        head = {{"Life Support", 2}, {"Sensors", 2}, {"Cockpit", 1}},
        torso = {{"Engine", 6}, {"Gyro", 4}},
        rtorso = {{"Engine", 3}}, ltorso = {{"Engine", 3}},
        rarm = {{"Shoulder", 1}, {"Upper Arm Actuator", 1}}, larm = {{"Shoulder", 1}, {"Upper Arm Actuator", 1}},
        rleg = {{"Hip", 1}, {"Upper Leg Actuator", 1}, {"Lower Leg Actuator", 1}, {"Foot Actuator", 1}},
        lleg = {{"Hip", 1}, {"Upper Leg Actuator", 1}, {"Lower Leg Actuator", 1}, {"Foot Actuator", 1}},
    }
    local FPLOC = {"rarm", "larm", "larm", "ltorso", "torso", "torso", "rtorso", "ltorso", "head"}   -- body part of each weapon mount
    local LOCMOUNT = {}   -- first mount of each body part
    for i = #FPLOC, 1, -1 do LOCMOUNT[FPLOC[i]] = i end
    local TABS = {"Weapons", "Ammunition", "Equipment", "Armor", "Keys"}
    Lab.tab = 1
    Lab.loc = "rtorso"
    Lab.scrollL, Lab.scrollR = 0, 0
    Lab.status = "awaiting command..."
    local function labWeapon(key)
        for _, w in ipairs(LAB_WEAPONS) do if w[1] == key then return w end end
    end
    local function labSend()
        pcall(function()
            net.start("thorlab")
            net.writeUInt(#Lab.loadout, 8)
            for _, e in ipairs(Lab.loadout) do
                net.writeString(e.w)
                net.writeUInt(e.ammo and 1 or 0, 4)
                net.writeUInt(e.ammo and 0 or e.fp, 8)
                net.writeString(e.loc)
                net.writeUInt(math.max(0, math.min(65535, e.rounds or 0)), 16)
            end
            net.send()
        end)
    end
    local function labLoad(vi)
        Lab.variant = vi
        local v = LAB_VARIANTS[vi]
        Lab.loadout = {}
        for _, e in ipairs(#(TestLoadout or {}) > 0 and TestLoadout or v.weapons) do Lab.loadout[#Lab.loadout + 1] = {w = e[1], fp = e[2], loc = FPLOC[e[2]] or "torso"} end   -- TestLoadout (chip settings) replaces the stock weapons
        for _, e in ipairs(v.ammo) do Lab.loadout[#Lab.loadout + 1] = {w = e[1], ammo = true, loc = e[2], rounds = e[3]} end
        Lab.modified = false
        Lab.status = "loaded " .. v.name
        labSend()
    end
    labLoad(1)
    -- the server only takes a loadout from the person sitting in the seat, so it goes out again each time you sit down
    hook.add("think", "thorlabresend", function()
        local seated = Lab.canOpen and true or false
        if seated and not Lab.wasSeated then labSend() end
        Lab.wasSeated = seated
    end)
    local function labSetOpen(on)
        Lab.open = on
        if on then Lab.yaw = LabYaw; Lab.orbit = false end
        pcall(function() input.enableCursor(on) end)
        pcall(function() net.start("thormenu"); net.writeBool(on); net.writeFloat(Lab.yaw); net.writeString(Lab.loc or ""); net.send() end)
    end
    -- crits used in one body part: fixed chassis parts, equipment and what the player has put there
    local function critsIn(loc)
        local n = 0
        for _, f in ipairs(FIXED[loc] or {}) do n = n + f[2] end
        for _, e in ipairs(LAB_VARIANTS[Lab.variant].equip) do
            if e[2] == loc and LAB_EQUIP[e[1]] then n = n + LAB_EQUIP[e[1]][3] end
        end
        for _, e in ipairs(Lab.loadout) do
            if e.loc == loc then
                local w = labWeapon(e.w)
                if w then n = n + (e.ammo and math.ceil(e.rounds / math.max(1, w[9])) or w[8]) end
            end
        end
        return n
    end
    local function labTons()
        local v = LAB_VARIANTS[Lab.variant]
        local t = LAB_INFO.chassisTons + v.armorTons
        for _, e in ipairs(v.equip) do if LAB_EQUIP[e[1]] then t = t + LAB_EQUIP[e[1]][2] end end
        for _, e in ipairs(Lab.loadout) do
            local w = labWeapon(e.w)
            if w then t = t + (e.ammo and e.rounds / math.max(1, w[9]) or w[7]) end
        end
        return t
    end
    local function labDraw(w, h)
        local s = clamp(h / 1080, 0.6, 1.6)
        if not Lab.font or Lab.fs ~= s then
            Lab.fs = s
            pcall(function()
                Lab.font = render.createFont("Roboto", math.floor(18 * s), 500, true)
                Lab.fontBig = render.createFont("Roboto", math.floor(38 * s), 700, true)
                Lab.fontSm = render.createFont("Roboto", math.floor(15 * s), 400, true)
            end)
        end
        local mx, my = 0, 0
        pcall(function() mx, my = input.getCursorPos() end)
        Lab.mx, Lab.my = mx, my
        Lab.hits = {}
        local cGreen, cAmber = Color(110, 255, 110, 255), Color(255, 190, 50, 255)
        local cText, cDim = Color(225, 235, 225, 255), Color(120, 135, 120, 255)
        local cRow, cHot = Color(10, 22, 12, 215), Color(30, 80, 36, 235)
        local function rect(x, y, ww, hh, c) render.setColor(c); render.drawRect(x, y, ww, hh) end
        local function text(x, y, str, c, xa, f)
            render.setColor(c)
            if f then pcall(render.setFont, f) end
            render.drawSimpleText(x, y, tostring(str), xa or 0, 1)
        end
        local function hot(x, y, ww, hh) return mx >= x and mx <= x + ww and my >= y and my <= y + hh end
        local function hit(x, y, ww, hh, fn) Lab.hits[#Lab.hits + 1] = {x = x, y = y, w = ww, h = hh, fn = fn} end
        local pw = 560 * s
        local lx, rx = 20 * s, w - 20 * s - pw
        -- side panels, the middle stays clear so the mech shows
        rect(lx - 10 * s, 0, pw + 20 * s, h, Color(0, 12, 4, 200))
        rect(rx - 10 * s, 0, pw + 20 * s, h, Color(0, 12, 4, 200))

        -- ============ left: what is in each body part ============
        local v = LAB_VARIANTS[Lab.variant]
        text(lx, 40 * s, "MECH LOAD-OUT", cAmber, 0, Lab.fontBig)
        text(lx, 78 * s, "Thor: " .. v.name .. (Lab.modified and "   (edited)" or ""), cAmber, 0, Lab.fontSm)
        text(lx, 160 * s, "Item", cDim, 0, Lab.fontSm)
        text(lx + pw * 0.60, 160 * s, "Qty", cDim, 2, Lab.fontSm)
        text(lx + pw * 0.80, 160 * s, "Tons", cDim, 2, Lab.fontSm)
        text(lx + pw * 0.97, 160 * s, "Crit", cDim, 2, Lab.fontSm)
        local rows = {}
        for _, l in ipairs(LOCS) do
            rows[#rows + 1] = {head = l}
            for _, f in ipairs(FIXED[l[1]] or {}) do rows[#rows + 1] = {name = f[1], crit = f[2]} end
            for _, e in ipairs(v.equip) do
                local q = LAB_EQUIP[e[1]]
                if e[2] == l[1] and q then rows[#rows + 1] = {name = q[1], tons = q[2], crit = q[3]} end
            end
            for idx, e in ipairs(Lab.loadout) do
                if e.loc == l[1] then
                    local wp = labWeapon(e.w)
                    if wp then
                        if e.ammo then
                            rows[#rows + 1] = {name = wp[2] .. " Ammo", qty = e.rounds, tons = e.rounds / math.max(1, wp[9]), crit = math.ceil(e.rounds / math.max(1, wp[9])), idx = idx}
                        else
                            rows[#rows + 1] = {name = wp[2], qty = 1, tons = wp[7], crit = wp[8], idx = idx, wp = wp}
                        end
                    end
                end
            end
        end
        local rowH = 25 * s
        local ly0, lyEnd = 180 * s, h - 190 * s
        local visL = math.max(1, math.floor((lyEnd - ly0) / rowH))
        if Lab.jump then   -- bring a body part's header to the top when it was picked in the middle
            for i, r in ipairs(rows) do if r.head and r.head[1] == Lab.jump then Lab.scrollL = i - 1 end end
            Lab.jump = nil
        end
        Lab.scrollL = clamp(Lab.scrollL, 0, math.max(0, #rows - visL))
        local y = ly0
        for i = Lab.scrollL + 1, math.min(#rows, Lab.scrollL + visL) do
            local r = rows[i]
            if r.head then
                local l = r.head
                local used = critsIn(l[1])
                local sel = Lab.loc == l[1]
                text(lx, y + rowH / 2, l[2], sel and cAmber or cGreen, 0, Lab.font)
                render.setColor(sel and cAmber or cGreen)
                render.drawLine(lx + pw * 0.40, y + rowH / 2, lx + pw * 0.72, y + rowH / 2)
                text(lx + pw * 0.97, y + rowH / 2, string.format("%d/%d", used, l[3]), used > l[3] and Color(255, 80, 70, 255) or (sel and cAmber or cGreen), 2, Lab.font)
                hit(lx, y, pw, rowH, function() Lab.loc = l[1]; Lab.status = l[2] .. " selected" end)
            else
                local removable = r.idx ~= nil
                local over = removable and hot(lx, y, pw, rowH - 2 * s)
                rect(lx, y, pw, rowH - 2 * s, over and Color(90, 30, 24, 235) or cRow)
                local c = removable and cText or cDim
                text(lx + 6 * s, y + rowH / 2 - 1 * s, r.name, c, 0, Lab.fontSm)
                if r.qty then text(lx + pw * 0.60, y + rowH / 2, r.qty, c, 2, Lab.fontSm) end
                if r.tons then text(lx + pw * 0.80, y + rowH / 2, string.format("%.1f", r.tons), c, 2, Lab.fontSm) end
                text(lx + pw * 0.97, y + rowH / 2, string.format("%02d", r.crit), c, 2, Lab.fontSm)
                if removable then
                    local idx = r.idx
                    hit(lx, y, pw, rowH - 2 * s, function()
                        table.remove(Lab.loadout, idx)
                        Lab.modified = true
                        Lab.status = "removed " .. r.name
                        labSend()
                    end)
                end
            end
            y = y + rowH
        end
        text(lx, h - 175 * s, "click an item to remove it, grey items are part of the chassis", cDim, 0, Lab.fontSm)

        -- ============ right: available supplies ============
        text(rx, 40 * s, "AVAILABLE SUPPLIES", cAmber, 0, Lab.fontBig)
        local tx = rx
        for i, nm in ipairs(TABS) do
            local tw = (#nm * 10 + 18) * s
            text(tx, 160 * s, nm, i == Lab.tab and cAmber or cGreen, 0, Lab.font)
            if i == Lab.tab then rect(tx, 174 * s, #nm * 9 * s, 2 * s, cAmber) end
            local ii = i
            hit(tx - 4 * s, 144 * s, tw, 36 * s, function() Lab.tab = ii; Lab.scrollR = 0 end)
            tx = tx + tw + 10 * s
        end
        text(rx, 210 * s, "Item", cDim, 0, Lab.fontSm)
        if Lab.tab ~= 5 then
            text(rx + pw * 0.60, 210 * s, "Qty", cDim, 2, Lab.fontSm)
            text(rx + pw * 0.80, 210 * s, "Tons", cDim, 2, Lab.fontSm)
            text(rx + pw * 0.97, 210 * s, "Crit", cDim, 2, Lab.fontSm)
        else
            text(rx + pw * 0.44, 210 * s, "Number key it fires on", cDim, 0, Lab.fontSm)
        end
        local srows = {}
        local hovered
        if Lab.tab == 1 then
            for _, wp in ipairs(LAB_WEAPONS) do if WeaponLib.ready[wp[1]] then
                srows[#srows + 1] = {name = wp[2], qty = "-", tons = wp[7], crit = wp[8], wp = wp, add = function()
                    local loc = Lab.loc
                    if not LOCMOUNT[loc] then Lab.status = "weapons cannot be mounted in the legs" return end
                    if critsIn(loc) + wp[8] > LOCINFO[loc][3] then Lab.status = "not enough critical slots left in the " .. LOCINFO[loc][2] return end
                    Lab.loadout[#Lab.loadout + 1] = {w = wp[1], fp = LOCMOUNT[loc], loc = loc}
                    Lab.modified = true
                    Lab.status = wp[2] .. " added to the " .. LOCINFO[loc][2]
                    labSend()
                end}
            end end
        elseif Lab.tab == 2 then
            for _, wp in ipairs(LAB_WEAPONS) do
                if wp[9] > 0 and WeaponLib.ready[wp[1]] then
                    srows[#srows + 1] = {name = wp[2] .. " Ammo", qty = wp[9], tons = 1, crit = 1, wp = wp, add = function()
                        local loc = Lab.loc
                        if critsIn(loc) + 1 > LOCINFO[loc][3] then Lab.status = "not enough critical slots left in the " .. LOCINFO[loc][2] return end
                        Lab.loadout[#Lab.loadout + 1] = {w = wp[1], ammo = true, loc = loc, rounds = wp[9]}
                        Lab.modified = true
                        Lab.status = wp[2] .. " ammo added to the " .. LOCINFO[loc][2]
                        labSend()
                    end}
                end
            end
        elseif Lab.tab == 3 then
            for _, key in ipairs({"sink", "dsink", "jjets", "ams", "case", "fcs", "ecm", "bap", "tc", "masc"}) do
                local q = LAB_EQUIP[key]
                if q then srows[#srows + 1] = {name = q[1], qty = "-", tons = q[2], crit = q[3], fixed = true} end
            end
        elseif Lab.tab == 5 then
            for wi, d in ipairs(Weapons) do
                srows[#srows + 1] = {name = d.name .. "  (" .. (LOCINFO[d.zone or ""] and LOCINFO[d.zone][2] or tostring(d.zone)) .. ")", fk = wi, add = function() end}
            end
        else
            local a = v.armor
            for _, p in ipairs({{"Head", a.head}, {"Center Torso", a.ct}, {"Center Torso (rear)", a.ctr}, {"Side Torso", a.side}, {"Side Torso (rear)", a.sider}, {"Arm", a.arm}, {"Leg", a.leg}}) do
                srows[#srows + 1] = {name = p[1], qty = p[2], fixed = true}
            end
            srows[#srows + 1] = {name = "Armor weight", tons = v.armorTons, fixed = true}
        end
        local ry0, ryEnd = 230 * s, h - 190 * s
        local visR = math.max(1, math.floor((ryEnd - ry0) / rowH))
        Lab.scrollR = clamp(Lab.scrollR, 0, math.max(0, #srows - visR))
        y = ry0
        for i = Lab.scrollR + 1, math.min(#srows, Lab.scrollR + visR) do
            local r = srows[i]
            local live = r.add ~= nil
            local over = live and hot(rx, y, pw, rowH - 2 * s)
            rect(rx, y, pw, rowH - 2 * s, over and cHot or cRow)
            local c = live and cText or cDim
            text(rx + 6 * s, y + rowH / 2 - 1 * s, r.name, c, 0, Lab.fontSm)
            if r.qty then text(rx + pw * 0.60, y + rowH / 2, r.qty, c, 2, Lab.fontSm) end
            if r.tons then text(rx + pw * 0.80, y + rowH / 2, string.format("%.1f", r.tons), c, 2, Lab.fontSm) end
            if r.crit then text(rx + pw * 0.97, y + rowH / 2, string.format("%02d", r.crit), c, 2, Lab.fontSm) end
            if over then hovered = r.wp end
            if live then hit(rx, y, pw, rowH - 2 * s, r.add) end
            if r.fk then   -- a button for each number key, the one it is on is lit, clicking it again takes the weapon off the key
                local bw = 28 * s
                for k = 1, 9 do
                    local bx = rx + pw * 0.44 + (k - 1) * bw
                    local on = W.key[r.fk] == k
                    local ov = hot(bx, y, bw - 2 * s, rowH - 2 * s)
                    rect(bx, y, bw - 2 * s, rowH - 2 * s, on and Color(150, 60, 50, 240) or (ov and cHot or Color(20, 40, 24, 235)))
                    text(bx + bw / 2 - s, y + rowH / 2, k, on and cText or cDim, 1, Lab.fontSm)
                    local wi, kk, nm = r.fk, k, Weapons[r.fk].name
                    hit(bx, y, bw - 2 * s, rowH - 2 * s, function()
                        W.assign(wi, kk)
                        Lab.status = W.key[wi] and (nm .. " is on key " .. kk) or (nm .. " is not on any key")
                    end)
                end
            end
            y = y + rowH
        end
        if hovered then
            local o = hovered[10] and ("   (" .. hovered[10] .. ")") or ""
            text(rx, h - 175 * s, string.format("damage %s   range %s   heat %s%s", hovered[4], hovered[5], hovered[6], o), cGreen, 0, Lab.fontSm)
        elseif Lab.tab == 3 then
            text(rx, h - 175 * s, "equipment is fixed to the chassis and cannot be changed", cDim, 0, Lab.fontSm)
        elseif Lab.tab == 4 then
            text(rx, h - 175 * s, "armor cannot be changed yet", cDim, 0, Lab.fontSm)
        elseif Lab.tab == 5 then
            text(rx, h - 175 * s, "click a number to put that weapon on that key, click it again to take it off. Weapons on one key fire together", cDim, 0, Lab.fontSm)
        else
            text(rx, h - 175 * s, "click to add to the selected body part", cDim, 0, Lab.fontSm)
        end

        -- ============ middle: body part picker, mech data ============
        local cxm = w / 2
        local used, tot = critsIn(Lab.loc), LOCINFO[Lab.loc][3]
        text(cxm, 40 * s, string.format("%d Criticals Available", math.max(0, tot - used)), cText, 1, Lab.font)
        text(cxm, 66 * s, LOCINFO[Lab.loc][2] .. " selected", cAmber, 1, Lab.fontSm)
        local pickY = h - 330 * s
        local pickL = {"head", "torso", "rtorso", "ltorso"}
        local pickR = {"larm", "rarm", "lleg", "rleg"}
        for i = 1, 4 do
            for side = 1, 2 do
                local key = (side == 1 and pickL or pickR)[i]
                local px = side == 1 and (cxm - 230 * s) or (cxm + 40 * s)
                local sel = Lab.loc == key
                local over = hot(px, pickY + (i - 1) * 24 * s, 190 * s, 24 * s)
                text(px, pickY + (i - 1) * 24 * s + 12 * s, LOCINFO[key][2], sel and cAmber or (over and cText or cGreen), 0, Lab.font)
                hit(px, pickY + (i - 1) * 24 * s, 190 * s, 24 * s, function() Lab.loc = key; Lab.jump = key; Lab.status = LOCINFO[key][2] .. " selected" end)
            end
        end
        local dy = h - 215 * s
        text(cxm - 230 * s, dy, "MECH DATA", cAmber, 0, Lab.fontBig)
        local function line(n, label, val, c)
            local yy = dy + 34 * s + n * 24 * s
            text(cxm - 230 * s, yy, label, cGreen, 0, Lab.fontSm)
            text(cxm + 230 * s, yy, val, c or cText, 2, Lab.fontSm)
        end
        -- variant picker with arrows
        local vy = dy + 34 * s
        text(cxm - 230 * s, vy, "Variant", cGreen, 0, Lab.fontSm)
        text(cxm + 150 * s, vy, v.name, cAmber, 1, Lab.fontSm)
        text(cxm + 50 * s, vy, "<", cAmber, 1, Lab.font)
        text(cxm + 250 * s, vy, ">", cAmber, 1, Lab.font)
        hit(cxm + 30 * s, vy - 12 * s, 40 * s, 24 * s, function() labLoad((Lab.variant - 2) % #LAB_VARIANTS + 1) end)
        hit(cxm + 230 * s, vy - 12 * s, 40 * s, 24 * s, function() labLoad(Lab.variant % #LAB_VARIANTS + 1) end)
        local tons = labTons()
        line(1, "Max. Run Speed", string.format("%.1f", MaxSpeedKph))
        line(2, "Max. Walk Speed", string.format("%.1f", MaxSpeedKph * 2 / 3))
        line(3, "Current Tonnage", string.format("%.1f", tons), tons > LAB_INFO.maxMass and Color(255, 80, 70, 255) or cText)
        line(4, "Maximum Tonnage", string.format("%.1f", LAB_INFO.maxMass))

        -- ============ bottom: status and buttons ============
        text(cxm, h - 40 * s, Lab.status, cText, 1, Lab.font)
        -- rollover sound when the cursor moves onto a different button or row
        local hk
        for i = #Lab.hits, 1, -1 do
            local b = Lab.hits[i]
            if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then hk = i .. ":" .. math.floor(b.x) .. ":" .. math.floor(b.y) break end
        end
        if hk ~= Lab.hoverKey then
            Lab.hoverKey = hk
            if hk then MS.ui("ui_rollover") end
        end
        local function bigButton(x, y2, ww, label, fn)
            local over = hot(x, y2, ww, 40 * s)
            rect(x, y2, ww, 40 * s, over and cHot or cRow)
            text(x + ww / 2, y2 + 20 * s, label, over and cAmber or cGreen, 1, Lab.font)
            hit(x, y2, ww, 40 * s, fn)
        end
        bigButton(lx, h - 100 * s, 160 * s, "RESET", function() labLoad(Lab.variant) end)
        bigButton(lx + 170 * s, h - 100 * s, 160 * s, "CLEAR ALL", function() Lab.loadout = {}; Lab.modified = true; Lab.status = "cleared"; labSend() end)
        bigButton(rx + pw - 200 * s, h - 100 * s, 200 * s, "ACCEPT", function() labSetOpen(false) end)
    end
    pcall(function()
        hook.add("inputpressed", "thorlab", function(key)
            if key == MenuKey and (Lab.open or (Lab.canOpen and not MS.test.open)) then labSetOpen(not Lab.open); MS.ui("ui_move")
            elseif Lab.open and key == (MOUSE_RIGHT or 108) then
                Lab.orbit = true
                Lab.lastx = nil
            elseif Lab.open and key == (MOUSE_LEFT or 107) then
                local mx, my = 0, 0
                pcall(function() mx, my = input.getCursorPos() end)
                for i = #Lab.hits, 1, -1 do
                    local b = Lab.hits[i]
                    if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
                        local before = Lab.status
                        b.fn()
                        local sst = Lab.status or ""
                        if sst ~= before and (sst:find("not enough", 1, true) or sst:find("cannot be mounted", 1, true)) then MS.ui("ui_error") else MS.ui("ui_select") end
                        break
                    end
                end
            end
        end)
        hook.add("inputreleased", "thorlab", function(key)
            if key == (MOUSE_RIGHT or 108) then Lab.orbit = false end
        end)
        hook.add("mousewheeled", "thorlab", function(delta)
            if not Lab.open then return end
            local step = delta > 0 and -3 or 3
            local w2 = 1920
            pcall(function() w2 = render.getResolution() end)
            if (Lab.mx or 0) > w2 / 2 then Lab.scrollR = Lab.scrollR + step else Lab.scrollL = Lab.scrollL + step end
        end)
    end)
    -- where the load-out camera sits for a given side angle, and the angle that looks at the mech
    local function labCam(yawOff)
        local base = drawn.pos
        local hh = math.max(60, torsoPivot.z - base.z)
        local mid = base + Vector(0, 0, hh * 0.85)
        local dir = Angle(LabPitch, drawn.y + 180 + yawOff, 0):getForward()
        local o = mid - dir * (hh * LabDist)
        return o, (mid - o):getAngle()
    end
    -- the little pyramid other players see where the load-out camera is, pointing at the mech
    local Other = {on = false, yaw = 0, t = -10}
    net.receive("thorlabview", function()
        Other.on, Other.yaw, Other.t = net.readBool(), net.readFloat(), timer.curtime()
        Other.loc = net.readString()
    end)
    local marker
    hook.add("think", "thormarker", function()
        local show = Other.on and drawn and not Lab.open and timer.curtime() - Other.t < 1
        if not show then
            if marker and isValid(marker) then marker:setNoDraw(true) end
            Other.pos = nil
            return
        end
        if not (marker and isValid(marker)) then
            marker = hologram.create(Vector(), Angle(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
            local L, W = MarkerSize, MarkerSize * 0.45
            local apex, p1, p2, p3, p4 = Vector(L, 0, 0), Vector(-L * 0.4, -W, -W), Vector(-L * 0.4, W, -W), Vector(-L * 0.4, W, W), Vector(-L * 0.4, -W, W)
            local verts = {}
            local function tri(a, b, c)
                local n = (b - a):cross(c - a)
                if n:getLength() > 0.0001 then n = n:getNormalized() else n = Vector(0, 0, 1) end
                for _, q in ipairs({{a, b, c, n}, {a, c, b, -n}}) do
                    for k = 1, 3 do verts[#verts + 1] = {pos = q[k], normal = q[4], u = 0, v = 0} end
                end
            end
            tri(apex, p1, p2); tri(apex, p2, p3); tri(apex, p3, p4); tri(apex, p4, p1); tri(p1, p3, p2); tri(p1, p4, p3)
            pcall(function()
                pcall(marker.setMesh, marker, mesh.createFromTable(verts))
                marker:setMeshMaterial(material.load("models/debug/debugwhite"))
                marker:setColor(Color(255, 190, 50, 255))
            end)
        end
        local o, a = labCam(Other.yaw)
        marker:setPos(o); marker:setAngles(a)
        marker:setNoDraw(false)
        Other.pos = o
    end)
    -- the body part picked in the mech lab is marked on the mech for everyone: a box a little bigger than the part's mesh, and its name on the screen
    do
        local PARTS = {head = {"head"}, torso = {"torso"}, rtorso = {"torso"}, ltorso = {"torso"}, rarm = {"rarm", "rhand"}, larm = {"larm", "lhand"},
            rleg = {"rthigh", "rcalf", "rfoot"}, lleg = {"lthigh", "lcalf", "lfoot"}}
        local PAD = 0.12   -- meters the box is bigger than the mesh on every side
        local cache = {}
        -- the box of one mesh in its own part's frame, in world units. band: only the vertices with y in that range count (splits the torso)
        local function bounds(name, y0, y1)
            local D = MESHES[name]
            if not D then return end
            local mn, mx
            for i = 1, #D - 5, 6 do
                local y = D[i + 1] * UPM * MY
                if not y0 or (y >= y0 and y <= y1) then
                    local x, z = D[i] * UPM, D[i + 2] * UPM
                    if not mn then mn, mx = Vector(x, y, z), Vector(x, y, z)
                    else
                        if x < mn.x then mn.x = x elseif x > mx.x then mx.x = x end
                        if y < mn.y then mn.y = y elseif y > mx.y then mx.y = y end
                        if z < mn.z then mn.z = z elseif z > mx.z then mx.z = z end
                    end
                end
            end
            if not mn then return end
            local p = PAD * UPM
            return {part = name, mn = mn - Vector(p, p, p), mx = mx + Vector(p, p, p)}
        end
        local function boxesFor(loc)
            if cache[loc] then return cache[loc] end
            local list = {}
            for _, n in ipairs(PARTS[loc] or {}) do
                local b
                if n == "torso" and loc ~= "torso" then
                    local whole = bounds("torso")
                    if whole then
                        local y0, y1 = whole.mn.y, whole.mx.y
                        local third = (y1 - y0) / 3
                        local lo, hi = y0, y0 + third   -- the right side is the lower y
                        if loc == "ltorso" then lo, hi = y1 - third, y1 end
                        b = bounds("torso", lo, hi)
                    end
                else
                    b = bounds(n)
                end
                if b then list[#list + 1] = b end
            end
            if #list > 0 then cache[loc] = list end
            return list
        end
        LabMark = {}
        hook.add("think", "thorlocmark", function()
            local loc
            if Lab.open then loc = Lab.loc
            elseif Other.on and drawn and timer.curtime() - Other.t < 1 then loc = Other.loc end
            if not (loc and loc ~= "" and drawn) then LabMark.boxes = nil LabMark.pos = nil return end
            local boxes = boxesFor(loc)
            if #boxes == 0 then LabMark.boxes = nil LabMark.pos = nil return end
            LabMark.boxes = boxes
            LabMark.name = LOCINFO[loc] and LOCINFO[loc][2] or loc
            -- the name floats above the first box
            local b = boxes[1]
            local e = vis[b.part]
            if e and isValid(e) then
                LabMark.pos = (localToWorld((b.mn + b.mx) / 2, Angle(), e:getPos(), e:getAngles()))
            end
        end)
        local EDGES = {{1, 2}, {3, 4}, {5, 6}, {7, 8}, {1, 3}, {2, 4}, {5, 7}, {6, 8}, {1, 5}, {2, 6}, {3, 7}, {4, 8}}
        hook.add("postdrawtranslucentrenderables", "thorlocbox", function(depth, sky)
            local boxes = LabMark.boxes
            if not boxes or sky then return end
            local col = Color(255, 190, 50, 255)
            local w = 0.05 * UPM
            for _, b in ipairs(boxes) do
                local e = vis[b.part]
                if e and isValid(e) then
                    local pos, ang = e:getPos(), e:getAngles()
                    local c = {}
                    for i = 0, 7 do
                        c[i + 1] = (localToWorld(Vector(i % 2 == 0 and b.mn.x or b.mx.x, math.floor(i / 2) % 2 == 0 and b.mn.y or b.mx.y,
                            math.floor(i / 4) == 0 and b.mn.z or b.mx.z), Angle(), pos, ang))
                    end
                    for _, ed in ipairs(EDGES) do W.beam(c[ed[1]], c[ed[2]], w, col) end
                end
            end
        end)
        hook.add("drawhud", "thorlocmarkhud", function()
            if not (LabMark.boxes and LabMark.pos) then return end
            pcall(function()
                local ts = LabMark.pos:toScreen()
                if ts.visible then
                    render.setColor(Color(255, 190, 50, 255))
                    render.drawSimpleText(ts.x, ts.y, string.upper(LabMark.name or ""), 1, 1)
                end
            end)
        end)
    end
    hook.add("calcview", "thorcam", function(pos, ang, fov)
        local okv, v = pcall(function() return player():getVehicle() end)
        if not (okv and v and isValid(v) and drawn) then camOn = false; Lab.canOpen = false; if Lab.open then labSetOpen(false) end return end
        if v:getPos():getDistance(drawn.pos) > (SeatHeight * UPM + 400 + (SeatInCockpit and 12 * UPM or 0)) then camOn = false; Lab.canOpen = false; if Lab.open then labSetOpen(false) end return end
        camOn = true
        Lab.canOpen = true
        drawn.aimY, drawn.aimP = ang.y, ang.p
        local t = timer.curtime()
        if t - lastSend > 0.05 then
            lastSend = t
            net.start("thoraim")
            net.writeFloat(ang.y)
            net.writeFloat(ang.p)
            net.writeBool(drawn.aimE ~= nil)
            net.writeVector(drawn.aimE or Vector())
            net.send()
        end
        if Lab.open then
            -- load-out screen: fixed three quarter view of the mech, aimed at its middle
            local base = drawn.pos
            local mid = base + Vector(0, 0, math.max(60, (torsoPivot.z - base.z)) * 0.85)
            local dist = math.max(60, (torsoPivot.z - base.z)) * LabDist
            if Lab.orbit then
                local cx = 0
                pcall(function() cx = input.getCursorPos() end)
                Lab.yaw = Lab.yaw - (cx - (Lab.lastx or cx)) * 0.3
                Lab.lastx = cx
            end
            if t - (Lab.netT or 0) > 0.1 then
                Lab.netT = t
                pcall(function() net.start("thormenu"); net.writeBool(true); net.writeFloat(Lab.yaw); net.writeString(Lab.loc or ""); net.send() end)
            end
            local o, a = labCam(Lab.yaw)
            return {origin = o, angles = a, fov = LabFov}
        end
        if view == 3 then
            local eye = localToWorld(Vector(CockpitEye.x, CockpitEye.y * MY, CockpitEye.z) * UPM, Angle(), torsoPivot, torsoAng)
            TG.o, TG.a = eye, ang
            return {origin = eye, angles = ang, fov = CockpitFov > 0 and CockpitFov or fov}
        elseif view == 2 then
            local eye = localToWorld(Vector(TopEye.x, TopEye.y * MY, TopEye.z) * UPM, Angle(), torsoPivot, torsoAng)
            TG.o, TG.a = eye, ang
            return {origin = eye, angles = ang, fov = fov}
        end
        local fwd = Angle(0, ang.y, 0):getForward()
        TG.o, TG.a = torsoPivot - fwd * CamBack + Vector(0, 0, CamUp), ang
        return {origin = TG.o, angles = ang, fov = fov}
    end)

    -- ===== targeting: middle click marks what the crosshair is on (or the ground there), a red triangle follows it =====
    TG = {mark = nil}
    function TG.send(idx, pt)
        pcall(function() net.start("thortarget"); net.writeUInt(idx, 16); net.writeVector(pt); net.send() end)
    end
    function TG.doMark()
        local v
        pcall(function() v = player():getVehicle() end)
        if not (v and isValid(v) and TG.o) then return end
        if W.zoneDead.target then return end
        local ok, tr = pcall(trace.line, TG.o, TG.o + TG.a:getForward() * 30000, {v, player()})
        if not (ok and tr and tr.Hit) then return end
        local ent = (not tr.HitWorld and tr.Entity and isValid(tr.Entity)) and tr.Entity or nil
        local m = TG.mark
        if m and ((ent and m.ent == ent) or (not ent and not m.ent and m.pos:getDistance(tr.HitPos) < 3 * UPM)) then
            TG.mark = nil
            TG.send(0, Vector())
            return
        end
        TG.mark = {ent = ent, pos = tr.HitPos}
        TG.send(ent and ent:entIndex() or 0, tr.HitPos)
    end
    function TG.draw(w, h)
        local m = TG.mark
        if not (m and TG.o) then return end
        if m.ent and not isValid(m.ent) then TG.mark = nil return end
        local cx, cy, r, center = nil, nil, 16, m.pos
        local label = "point"
        if m.ent then
            pcall(function() label = m.ent:isPlayer() and m.ent:getName() or m.ent:getClass() end)
            local mn, mx, ep, ea = m.ent:obbMins(), m.ent:obbMaxs(), m.ent:getPos(), m.ent:getAngles()
            center = m.ent:obbCenterW()
            local x0, y0, x1, y1, all = 1e9, 1e9, -1e9, -1e9, true
            for i = 0, 7 do
                local c = localToWorld(Vector(i % 2 == 0 and mn.x or mx.x, math.floor(i / 2) % 2 == 0 and mn.y or mx.y, i < 4 and mn.z or mx.z), Angle(), ep, ea)
                local s = c:toScreen()
                if not s.visible then all = false break end
                x0, y0, x1, y1 = math.min(x0, s.x), math.min(y0, s.y), math.max(x1, s.x), math.max(y1, s.y)
            end
            if all then
                cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
                r = math.max(16, math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) / 2 + 6)
            end
        end
        if not cx then
            local s = center:toScreen()
            if not s.visible then return end
            cx, cy = s.x, s.y
        end
        local k = math.sqrt(3) * r
        local ax, ay, bx, by, dx, dy = cx, cy - 2 * r, cx - k, cy + r, cx + k, cy + r
        render.setColor(Color(255, 40, 40, 240))
        for o = 0, 1 do
            render.drawLine(ax, ay + o, bx, by + o); render.drawLine(bx, by + o, dx, dy + o); render.drawLine(dx, dy + o, ax, ay + o)
        end
        render.drawSimpleText(cx, cy + r + 4, string.format("%s  %d m", label, math.floor(TG.o:getDistance(center) / UPM + 0.5)), 1, 0)
    end

    -- ===== weapons: number keys pick, left mouse fires. The shot is worked out on the pilot's side, the server checks the recharge and
    -- tells every client, and each client draws and plays it =====
    WeaponKinds = WeaponKinds or {}
    -- beam weapon kinds, used when the chip does not carry its own
    -- laser: an instant beam from the muzzle to the hit point that stays on for beamTime
    WeaponKinds.laser = WeaponKinds.laser or {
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
    WeaponKinds.pulse = WeaponKinds.pulse or {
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
            local w = def.beamWidth * (0.7 + 0.3 * f)
            W.beam(a, b, w, W.scale(def.beamColor, f))
            W.beam(a, b, w * 0.35, Color(255 * f, 255 * f, 255 * f, 255))
            W.sprite(a, def.beamWidth * 3, W.scale(def.beamColor, f))
            if sh.hit then W.sprite(b, def.beamWidth * 5, W.scale(def.beamColor, f)) end
        end,
    }
    W = {sel = 1, ready = {}, shots = {}, fx = {}, held = false}
    if WeaponGroups then
        W.groups = {}
        for wi, d in ipairs(Weapons) do
            local gi = d.group or 1
            W.groups[gi] = W.groups[gi] or {name = GroupNames[gi] or ("Group " .. gi), list = {}}
            table.insert(W.groups[gi].list, wi)
        end
        for gi = 1, 9 do if not W.groups[gi] then W.groups[gi] = false end end
        while #W.groups > 0 and not W.groups[#W.groups] do W.groups[#W.groups] = nil end
    end
    function W.eye()
        return localToWorld(Vector(CockpitEye.x, CockpitEye.y * MY, CockpitEye.z) * UPM, Angle(), torsoPivot, torsoAng)
    end
    -- where the torso is pointing: from the pilot's eye along the torso's heading and the view's pitch
    function W.aim(range)
        local v
        pcall(function() v = player():getVehicle() end)
        if not (v and isValid(v) and drawn and TG.a) then return end
        -- the spot under the mouse cursor: a line from the camera along the view
        local eye = TG.o or W.eye()
        local dir = TG.a:getForward()
        local far = eye + dir * range * UPM
        local ok, tr = pcall(trace.line, eye, far, {v, player()})
        if ok and tr and tr.Hit then return eye, dir, tr.HitPos, true end
        return eye, dir, far, false
    end
    function W.muzzle(def)
        local fp = FIREPOINTS[def.mount]
        if not fp then return end
        local part = vis[fp[1]]
        if not (part and isValid(part)) then return end
        return localToWorld(Vector(fp[2], fp[3] * MY, fp[4]) * UPM, Angle(), part:getPos(), part:getAngles())
    end
    function W.select(i)
        if W.groups then
            if not W.groups[i] then return end
            W.sel = i
            pcall(function() MS.ensureExtra() end)
            MS.play(Weapons[W.groups[i].list[1]].equip, nil, VoiceVolume, 1, "ui")
            return
        end
        if not Weapons[i] then return end
        W.sel = i
        pcall(function() MS.ensureExtra() end)
        MS.play(Weapons[i].equip, nil, VoiceVolume, 1, "ui")
    end
    function W.fire()
        if W.groups then
            local g = W.groups[W.sel]
            if g then for _, wi in ipairs(g.list) do W.fireOne(wi) end end
            return
        end
        W.fireOne(W.sel)
    end
    -- heat for the pulse lasers: each pulse adds heatShot, it drains at heatCool a second, at 1 the weapon cuts out until it is back down to heatResume
    function W.heatGet(wi, t, def)
        W.hv = W.hv or {}; W.hot = W.hot or {}
        local h = W.hv[wi]
        if not h then return 0 end
        local v = math.max(0, h[1] - (def.heatCool or 0.2) * (t - h[2]))
        if W.hot[wi] and v <= (def.heatResume or 0.5) then W.hot[wi] = nil end
        return v
    end
    function W.heatAdd(wi, t, def)
        local v = W.heatGet(wi, t, def) + (def.heatShot or 0.05)
        if v >= 1 then v = 1; W.hot[wi] = true end
        W.hv[wi] = {v, t}
    end
    function W.fireOne(wi)
        local t = timer.curtime()
        if not (st and st.occ > 0.5) or (st.off or 0) > 0.5 or (st.tumble or 0) > 0.5 then return end
        local def = Weapons[wi]
        if not def or t < (W.ready[wi] or 0) then return end
        if W.zoneDead[def.zone or ""] or W.zoneDead.vitals then return end
        if def.heatShot then W.heatGet(wi, t, def); if W.hot[wi] then return end end
        local eye, dir, E, hit = W.aim(def.range)
        local mz = W.muzzle(def)
        if not (eye and mz) then return end
        -- weapons on the arms fire down their own barrel, wherever the arm has got to. Torso weapons fire at the crosshair
        local fpa = FIREPOINTS[def.mount]
        local part = fpa and vis[fpa[1]]
        local barrel
        if part and isValid(part) and (fpa[1] == "rhand" or fpa[1] == "lhand" or fpa[1] == "rarm" or fpa[1] == "larm") then
            barrel = part:getAngles():getForward()
            local cd = E - mz
            if not (cd:getLength() > 2 * UPM and cd:getNormalized():dot(barrel) > ArmAimTol) then
                E = mz + barrel * def.range * UPM
                hit = false
            end   -- otherwise the arm has reached the cursor, so the shot goes to the exact spot and not just down the barrel line
        end
        local tlim
        if not barrel and not def.homing and drawn and TG.a and (E - mz):getLength() > 2 * UPM then
            -- torso and head weapons are fixed to the torso: they follow the cursor only as far as TorsoWeaponYaw sideways and the arms' pitch range, past that they stay on that limit
            local want = (E - mz):getNormalized()
            local da = want:getAngle()
            local ty = clamp(cDiff(da.y, drawn.ty), -TorsoWeaponYaw, TorsoWeaponYaw)
            local tpch = clamp(cDiff(da.p, torsoAng.p), -ArmPitchUp, ArmPitchDown)
            local td = Angle(torsoAng.p + tpch, drawn.ty + ty, 0):getForward()
            if td:dot(want) < TorsoAimTol then E = mz + td * def.range * UPM; hit = false; tlim = true end
        end
        local launch = barrel or (E - mz):getNormalized()   -- where the launcher points, missiles leave this way whatever they are locked on to
        local tidx = 0
        if def.homing and TG.mark then
            local m = TG.mark
            if m.ent and isValid(m.ent) then
                tidx = m.ent:entIndex()
                E = m.ent:obbCenterW()
            else
                E = m.pos
            end
            hit = true
        end
        if (E - mz):getLength() < 2 * UPM or (not tlim and (E - mz):dot(dir) <= 0) then E = mz + dir * def.range * UPM; hit = false end
        if (E - mz):getLength() > def.range * UPM then E = mz + (E - mz):getNormalized() * def.range * UPM; hit = false end
        -- the shot's own path from the muzzle: a fat bolt like the PPC's stops at anything near its line, not only dead centre
        if tidx == 0 then
            local v
            pcall(function() v = player():getVehicle() end)
            local r = (def.hitRadius or 0) * UPM
            local ndir = (E - mz):getNormalized()
            local far = mz + ndir * def.range * UPM
            local ok, tr = pcall(function()
                local filt = {v, player()}
                local best = trace.line(mz, far, filt)
                if r > 0 then
                    -- the fat box only counts against things, not the ground, so a big bolt does not blow up on terrain it is not touching
                    local okh, hh = pcall(trace.hull, mz, far, Vector(-r, -r, -r), Vector(r, r, r), filt, nil, nil, true)
                    if okh and hh and hh.Hit and (not best.Hit or (hh.HitPos - mz):getLength() < (best.HitPos - mz):getLength()) then best = hh end
                end
                return best
            end)
            if ok and tr then
                if tr.Hit then E = tr.HitPos; hit = true else E = far; hit = false end
            end
        end
        W.ready[wi] = t + def.cool
        if def.heatShot then W.heatAdd(wi, t, def) end
        pcall(function()
            net.start("thorfire")
            net.writeUInt(wi, 8)
            net.writeVector(mz)
            net.writeVector(E)
            net.writeUInt(tidx, 16)
            net.writeBool(hit)
            net.writeVector(launch)
            net.send()
        end)
    end
    W.zoneDead = {}
    net.receive("thorzone", function()
        local z, dead = net.readString(), net.readBool()
        if (W.zoneDead[z] or false) == dead then return end
        W.zoneDead[z] = dead
        if dead and Lab.canOpen then
            pcall(function() MS.ensureExtra() end)
            MS.play(z == "vitals" and "vox_destroyed" or "vox_damaged", nil, VoiceVolume, 1, "ui")
        end
    end)
    net.receive("thorshot", function()
        local wi, p0, p1, tidx, hit, seed = net.readUInt(8), net.readVector(), net.readVector(), net.readUInt(16), net.readBool(), net.readUInt(16)
        local ldir = net.readVector()
        local def = Weapons[wi]
        if not def then return end
        local t = timer.curtime()
        W.ready[wi] = math.max(W.ready[wi] or 0, t + def.cool)
        if not def.heatShot then W.dbg(string.format("%s shot, distance %.0f m, target %s, flies at %.0f m/s", def.name, (p1 - p0):getLength() / UPM, tidx > 0 and "entity" or (hit and "point" or "none"), def.speed * TimeScale * WeaponTime)) end   -- held pulse weapons send twenty shots a second, they stay out of the log
        -- an unmarked shot goes where the torso points, so missiles leaving later follow the torso. Marked shots keep their target
        local aimed = tidx == 0 and (p1 - p0):getLength() > 1 and ldir:dot((p1 - p0):getNormalized()) > 0.9998
        local ty0, ap0 = drawn and drawn.ty or 0, TG.a and TG.a.p or 0
        for k = 1, def.burst or 1 do
            local e = p1
            if (def.scatter or 0) > 0 and k > 1 then
                local d = p1 - p0
                local off = math.tan(math.rad(def.scatter)) * d:getLength()
                local r = d:cross(Vector(0, 0, 1)):getNormalized()
                local u = r:cross(d:getNormalized())
                e = p1 + r * (math.random() * 2 - 1) * off + u * (math.random() * 2 - 1) * off
            end
            W.shots[#W.shots + 1] = {wi = wi, k = k, def = def, t0 = t + (k - 1) * (def.burstGap or 0), p0 = p0, p1 = e, tidx = tidx, hit = hit, seed = seed + k, done = false, dir = ldir, aimed = aimed, ty0 = ty0, ap0 = ap0, d0 = (p1 - p0):getLength(), follow = k > 1 and tidx == 0 and def.kind ~= "lrm" and BurstAimsLive ~= false and def.aimLive ~= false and Lab.canOpen == true, soff = e - p1}
        end
    end)
    function W.dbg(msg)
        if WeaponDebug then print("[weapon] " .. msg) end
    end
    function W.flash(pos, def, t)
        W.fx[#W.fx + 1] = {k = "flash", pos = pos, t0 = t, dur = def.flashTime, size = def.flashSize, col = def.flashColor}
    end
    function W.impact(shot, pos, t, pitchSeed)
        local def = shot.def
        -- a burst only shows an effect on every impactEvery-th shell, the rest still hit but do not draw anything
        if def.impactEvery and ((shot.k or 1) - 1) % def.impactEvery ~= 0 then return end
        if def.impactGap then   -- at most one effect per impactGap seconds from this weapon, so held fire does not pile up particles
            W.impT = W.impT or {}
            if t - (W.impT[shot.wi] or -9) < def.impactGap then return end
            W.impT[shot.wi] = t
        end
        W.fx[#W.fx + 1] = {k = def.impact, pos = pos, t0 = t, dur = def.impactTime, size = def.impactSize, col = def.impactColor, seed = pitchSeed or shot.seed}
        if (def.circleSize or 3) > 0 then W.fx[#W.fx + 1] = {k = "circle", pos = pos, t0 = t, dur = CircleTime, size = (def.circleSize or 3) * UPM, col = def.impactColor} end
        local last = W.lastHit and W.lastHit[def.kind] or 0
        if t - last > 0.12 then
            W.lastHit = W.lastHit or {}
            W.lastHit[def.kind] = t
            MS.play(def.hitSound, pos, WeaponVolume, 0.95 + math.random() * 0.1)
        end
    end
    -- missile path: up and over, then down onto the target. Everything that stays the same for a missile is worked out once when it
    -- leaves (W.lrmSetup), so drawing it and its trail each frame is only a few multiplications
    function W.targetPos(shot)
        local p3 = shot.p1
        if shot.tidx > 0 then
            local e = entity(shot.tidx)
            if e and isValid(e) then pcall(function() p3 = e:obbCenterW() end) end
        end
        return p3
    end
    function W.lrmSetup(shot, i)
        local def = shot.def
        local tp = shot.tpos or W.targetPos(shot)
        local s = shot.seed * 31 + i * 17
        local function rnd(k) return (math.sin(s * 12.9898 + k * 78.233) * 43758.5453) % 1 end
        local p0 = W.muzzle(def) or shot.p0   -- each missile leaves from where the launcher is now
        local d = tp - p0
        local D = d:getLength()
        local fwd = D > 0 and d / D or Vector(1, 0, 0)
        local sx = fwd:cross(Vector(0, 0, 1))
        if sx:getLength() < 0.001 then sx = Vector(1, 0, 0) end
        sx = sx:getNormalized()
        local sy = sx:cross(fwd)
        local mi = {D = D, p0 = p0}
        -- every missile aims a little off the target point, within a cone of def.scatter degrees seen from the launcher
        mi.off = Vector()
        if (def.scatter or 0) > 0 then
            local rr = math.tan(math.rad(def.scatter)) * D * math.sqrt(rnd(3))
            local an = rnd(4) * math.pi * 2
            mi.off = sx * (math.cos(an) * rr) + sy * (math.sin(an) * rr)
        end
        local H = clamp(D * def.arc, def.arcMin * UPM, def.arcMax * UPM) * (0.75 + 0.5 * rnd(1))
        local sp = (rnd(2) - 0.5) * def.spread * UPM
        mi.P1 = p0 + fwd * D * 0.15 + Vector(0, 0, H) + sx * sp
        mi.P2o = Vector(0, 0, H * 0.7) - fwd * D * 0.1 + sx * sp * 0.5
        return mi
    end
    function W.lrmEval(shot, mi, u)
        local p3 = (shot.tpos or shot.p1) + mi.off
        local p2 = p3 + mi.P2o
        local a = 1 - u
        return p3 * (u * u * u) + p2 * (3 * u * u * a) + mi.P1 * (3 * u * a * a) + (mi.p0 or shot.p0) * (a * a * a)
    end
    function W.lrmPos(shot, i, u)
        local mi = W.lrmSetup(shot, i)
        return W.lrmEval(shot, mi, u), mi.D
    end
    -- a material that fails to load is tried again a second later, it used to be given up on for the whole session (beams and bolts then never drew)
    function W.mat(name)
        W.mats = W.mats or {}
        local m = W.mats[name]
        if m then return m end
        W.matT = W.matT or {}
        local now = timer.curtime()
        if m == nil or now - (W.matT[name] or 0) > 1 then
            local ok, mm = pcall(material.load, name)
            W.matT[name] = now
            W.mats[name] = (ok and mm) or false
            return W.mats[name]
        end
        return false
    end
    function W.sprite(pos, size, col, mat)
        local m = W.mat(mat or "sprites/light_glow02_add")
        if not m then return end
        render.setMaterial(m)
        render.setColor(col)
        -- no sprite call in this build, so a square that always faces the camera is made from a short wide beam
        local r = W.camR * (size / 2)
        render.draw3DBeam(pos - r, pos + r, size, 0, 1)
    end
    function W.beam(a, b, width, col, mat)
        local m = W.mat(mat or "effects/laser1")
        if not m then return end
        render.setMaterial(m)
        render.setColor(col)
        render.draw3DBeam(a, b, width, 0, 1)
    end
    function W.scale(c, f) return Color(c.r * f, c.g * f, c.b * f, 255) end
    function W.drawFx(t)
        for i = #W.fx, 1, -1 do
            local f = W.fx[i]
            local age = (t - f.t0) / f.dur
            if age >= 1 then
                table.remove(W.fx, i)
            else
                local fade = 1 - age
                if f.k == "circle" then
                    -- a ring that opens out from the hit point and a faint ball inside it, both fading over the full time
                    local rad = f.size * (0.25 + 0.75 * (1 - (1 - age) * (1 - age)))
                    local gm = W.mat("sprites/light_glow02_add")
                    if gm then
                        render.setMaterial(gm)
                        render.setColor(W.scale(f.col, fade * 0.35))
                        render.draw3DSphere(f.pos, rad * 0.7, 6, 5)
                    end
                    local cr, cu = W.camR, W.camU
                    local prev
                    for j = 0, 12 do
                        local a = j / 12 * math.pi * 2
                        local pt = f.pos + cr * (math.cos(a) * rad) + cu * (math.sin(a) * rad)
                        if prev then W.beam(prev, pt, 5, W.scale(f.col, fade)) end
                        prev = pt
                    end
                elseif f.k == "flash" then
                    W.sprite(f.pos, f.size * (0.6 + 0.8 * age), W.scale(f.col, fade))
                else
                    -- impact: bright flash, a ball that swells and cools, sparks flying out, smoke for the explosive ones
                    W.sprite(f.pos, f.size * (1.2 + age), W.scale(f.col, fade * fade))
                    local m = W.mat("sprites/light_glow02_add")
                    if m then
                        render.setMaterial(m)
                        render.setColor(W.scale(f.col, fade * 0.6))
                        render.draw3DSphere(f.pos, f.size * 0.5 * (0.3 + age * 0.9), 6, 5)
                    end
                    local n = f.k == "spark" and 6 or 4
                    for j = 1, n do
                        local r1 = (math.sin((f.seed or 1) * 7.1 + j * 12.9) * 43758.5) % 1
                        local r2 = (math.sin((f.seed or 1) * 3.7 + j * 78.2) * 43758.5) % 1
                        local th, ph = r1 * math.pi * 2, r2 * math.pi * 0.5
                        local dir = Vector(math.cos(th) * math.cos(ph), math.sin(th) * math.cos(ph), math.sin(ph) + 0.2)
                        local a = f.pos + dir * f.size * (0.3 + age * 1.6)
                        local b = f.pos + dir * f.size * (0.1 + age * 1.1)
                        W.beam(b, a, 6, W.scale(f.col, fade))
                    end
                    if f.k == "boom" then
                        local sm = W.mat("particle/particle_smokegrenade")
                        if sm then
                            render.setMaterial(sm)
                            W.sprite(f.pos + Vector(0, 0, f.size * (0.6 + age * 1.2)), f.size * (0.8 + age * 1.4), Color(110 * fade, 110 * fade, 110 * fade, 255), "particle/particle_smokegrenade")
                        end
                    end
                end
            end
        end
    end
    -- where the pilot's cursor is pointing right now, with the same arm and torso limits as when firing. Worked out once per frame per weapon
    W.ftC = {}
    function W.followTarget(def, sh)
        local t = timer.curtime()
        local c = W.ftC[sh.wi]
        if not c or c.t ~= t then
            c = {t = t}
            W.ftC[sh.wi] = c
            local eye, dir, E, hit = W.aim(def.range)
            local mz = W.muzzle(def)
            if eye and mz then
                local fpa = FIREPOINTS[def.mount]
                local part = fpa and vis[fpa[1]]
                if part and isValid(part) and (fpa[1] == "rhand" or fpa[1] == "lhand" or fpa[1] == "rarm" or fpa[1] == "larm") then
                    local barrel = part:getAngles():getForward()
                    local cd = E - mz
                    if not (cd:getLength() > 2 * UPM and cd:getNormalized():dot(barrel) > ArmAimTol) then E = mz + barrel * def.range * UPM; hit = false end
                elseif drawn and TG.a and (E - mz):getLength() > 2 * UPM then
                    local want = (E - mz):getNormalized()
                    local da = want:getAngle()
                    local ty = clamp(cDiff(da.y, drawn.ty), -TorsoWeaponYaw, TorsoWeaponYaw)
                    local tpch = clamp(cDiff(da.p, torsoAng.p), -ArmPitchUp, ArmPitchDown)
                    local td = Angle(torsoAng.p + tpch, drawn.ty + ty, 0):getForward()
                    if td:dot(want) < TorsoAimTol then E = mz + td * def.range * UPM; hit = false end
                end
                if (E - mz):getLength() > def.range * UPM then E = mz + (E - mz):getNormalized() * def.range * UPM; hit = false end
                c.E, c.hit = E, hit
            end
        end
        return c.E, c.hit
    end
    function W.drawShot(sh, t)
        local def = sh.def
        local age = t - sh.t0
        if age < 0 then return end
        if not sh.started then
            sh.started = true
            sh.p0 = W.muzzle(def) or sh.p0   -- the shell leaves from where the gun is when its turn comes
            if sh.follow then
                -- a shell later in a burst goes where the cursor is when it leaves, shells already in the air keep their path
                local T, th = W.followTarget(def, sh)
                if T then
                    sh.p1 = T + (sh.soff or Vector()) * clamp((T - sh.p0):getLength() / math.max(sh.d0 or 1, 1), 0.2, 3)
                    sh.hit = th
                end
            end
            if ((sh.k or 1) - 1) % (def.flashEvery or 1) == 0 then W.flash(sh.p0, def, t) end
            local sOk = ((sh.k or 1) - 1) % (def.soundEvery or 1) == 0
            if sOk and def.soundGap then   -- held pulse weapons fire many shots a second, the sound only restarts every soundGap seconds
                W.snd = W.snd or {}
                local sk = def.soundKey or sh.wi
                if t - (W.snd[sk] or -9) < def.soundGap then sOk = false else W.snd[sk] = t end
            end
            if sOk and def.kind ~= "pulse" then MS.play(def.fire, sh.p0, WeaponVolume, def.firePitch or 1) end
            if def.kind == "pulse" and not W.pulseLoop and WeaponKinds.pulse and WeaponKinds.pulse.draw then
                -- held pulse beams run their own sound loop: the firing clip restarts on its own clock so there is no gap, and it runs out when the beam does
                W.pulseLoop = true
                local od = WeaponKinds.pulse.draw
                WeaponKinds.pulse.draw = function(sh, t, age, def)
                    od(sh, t, age, def)
                    if sh.done then return end
                    W.pls = W.pls or {}
                    local sk = def.soundKey or sh.wi
                    local pl = W.pls[sk]
                    local clip = MechSoundSprite[def.fire]
                    local len = clip and clip[2] or 0.281
                    if not pl or t > pl.nxt + 0.3 then pl = {nxt = t}; W.pls[sk] = pl end
                    if t >= pl.nxt - 0.016 then
                        MS.play(def.fire, W.muzzle(def) or sh.p0, WeaponVolume, def.firePitch or 1)
                        pl.nxt = pl.nxt + len - 0.015
                    end
                end
            end
        end
        -- weapon kinds registered in WeaponKinds (by the chip or by later code) draw themselves
        local K = WeaponKinds[def.kind]
        if K and K.draw then return K.draw(sh, t, age, def) end
        local spd = def.speed * UPM * TimeScale * WeaponTime
        if def.kind == "lrm" then
            sh.m = sh.m or {}
            sh.tpos = W.targetPos(sh)   -- the target is looked up once a frame for the whole volley
            local alive = false
            local inAir = 0
            for i = 1, def.salvo do
                local mi = sh.m[i]
                if mi and mi.started and not mi.done then inAir = inAir + 1 end
            end
            -- a big volley draws shorter trails so the frame rate holds
            -- every missile in the air, from all volleys together, shares one pool of trail segments so two big volleys do not cost double
            if W.airT ~= t then W.fr = (W.fr or 0) + 1; W.airPrev, W.airAcc, W.airT = W.airAcc or 0, 0, t end
            W.airAcc = (W.airAcc or 0) + inAir
            local segs = clamp(math.floor(160 / math.max(1, math.max(W.airPrev or 0, W.airAcc))), 2, def.trail)
            local heavy = math.max(W.airPrev or 0, W.airAcc) > 24   -- with many missiles up, hit checks are shared out between frames and every other missile goes without a trail
            -- real time since this volley was last drawn, not the engine's frame time: a slow frame or a second draw in the same frame no longer changes how fast they fly
            local dtf = clamp(age - (sh.lastAge or age), 0, 0.1)
            sh.lastAge = age
            if not sh.filter then
                sh.filter = {player()}
                pcall(function() sh.filter[2] = player():getVehicle() end)
            end
            for i = 1, def.salvo do
                local mi = sh.m[i]
                if not mi then mi = {}; sh.m[i] = mi end
                if not mi.done then
                    alive = true
                    local t1 = age - LrmDelay(i)
                    if t1 >= 0 then
                        local function finish(pos)
                            mi.done = true
                            if mi.holo and isValid(mi.holo) then mi.holo:setNoDraw(true) end
                            if mi.holo then W.free[#W.free + 1] = mi.holo end
                            if pos then W.impact(sh, pos, t, sh.seed + i) end
                        end
                        if not mi.started then
                            mi.started = true
                            mi.holo = table.remove(W.free)
                            mi.pos = W.muzzle(def) or sh.p0
                            mi.hist = {mi.pos}
                            -- the mech's own motion at launch, in world units a second
                            mi.inh = drawn and Angle(0, drawn.y, 0):getForward() * ((drawn.speed or 0) * TimeScale) or Vector()
                            -- the launch heading follows the torso: turned by however much it has turned since the trigger was pulled
                            local a0 = sh.dir:getAngle()
                            local pitch = a0.p
                            if Lab.canOpen and TG.a then pitch = a0.p + (TG.a.p - sh.ap0) end
                            local dirNow = Angle(pitch, a0.y + cDiff(drawn.ty, sh.ty0), 0):getForward()
                            local tp0 = sh.aimed and (mi.pos + dirNow * sh.d0) or sh.tpos
                            if sh.aimed then mi.fixed = tp0 end
                            local s2 = sh.seed * 31 + i * 17
                            local function rnd(k) return (math.sin(s2 * 12.9898 + k * 78.233) * 43758.5453) % 1 end
                            local a0 = dirNow:getAngle()
                            local rr = (def.spreadAng or 0) * math.sqrt(rnd(1))
                            local an = rnd(2) * math.pi * 2
                            mi.dir = Angle(a0.p - (def.launchPitch or 0) + math.cos(an) * rr, a0.y + math.sin(an) * rr, 0):getForward()
                            local dv = tp0 - mi.pos
                            local D = dv:getLength()
                            local fwd = D > 0 and dv / D or Vector(1, 0, 0)
                            local sx = fwd:cross(Vector(0, 0, 1))
                            if sx:getLength() < 0.001 then sx = Vector(1, 0, 0) end
                            sx = sx:getNormalized()
                            local sy = sx:cross(fwd)
                            mi.off = Vector()
                            if (def.scatter or 0) > 0 then
                                local r2 = math.tan(math.rad(def.scatter)) * D * math.sqrt(rnd(3))
                                local a2 = rnd(4) * math.pi * 2
                                mi.off = sx * (math.cos(a2) * r2) + sy * (math.sin(a2) * r2)
                            end
                            mi.maxLife = (D * (def.fuel or 1.4)) / spd + (def.straight or 1)   -- runs out of fuel if it has to swing round a long way
                            if i == 1 or i == 2 or i == def.salvo then
                                W.dbg(string.format("missile %d left at %.2fs, distance %.0f m, off the launch line by %.0f deg, model %s, free models %d", i, age, D / UPM, math.deg(math.acos(clamp(mi.dir:dot(fwd), -1, 1))), mi.holo and "yes" or "NONE", #W.free))
                            end
                            W.sprite(mi.pos, 140, Color(255, 200, 120, 255))
                        end
                        if t1 > mi.maxLife then
                            finish(nil)
                        else
                            local tp = (mi.fixed or sh.tpos) + mi.off
                            if t1 > (def.straight or 1) then
                                local dist = (tp - mi.pos):getLength()
                                local lift = clamp(dist * def.arc, def.arcMin * UPM, def.arcMax * UPM) * clamp(dist / (def.arcMax * UPM * 4), 0, 1)   -- aims above the target until close, then dives; it never checks for walls
                                local want = (tp + Vector(0, 0, lift) - mi.pos):getNormalized()
                                local ang = math.acos(clamp(mi.dir:dot(want), -1, 1))
                                local maxT = math.rad(def.turnRate) * TimeScale * WeaponTime * dtf
                                if ang <= maxT then
                                    mi.dir = want
                                else
                                    local f = maxT / ang
                                    local nd = mi.dir * (1 - f) + want * f
                                    if nd:getLength() < 0.01 then nd = mi.dir:cross(Vector(0, 0, 1)) end
                                    mi.dir = nd:getNormalized()
                                end
                            end
                            local prev = mi.pos
                            mi.pos = prev + mi.dir * (spd * dtf) + mi.inh * (clamp(1 - t1 / (def.inheritTime or 5), 0, 1) * dtf)
                            local hitP
                            if (tp - mi.pos):getLength() < math.max(def.hitRadius, 3) * UPM then hitP = mi.pos end
                            if not hitP and t1 > 0.1 and (not heavy or (i + W.fr) % 2 == 0) then
                                local ok, tr = pcall(trace.line, mi.trFrom or prev, mi.pos, sh.filter)
                                mi.trFrom = nil
                                if ok and tr and tr.Hit then hitP = tr.HitPos end
                            elseif not mi.trFrom then
                                mi.trFrom = prev
                            end
                            if hitP then
                                if i == 1 or i == 2 or i == def.salvo then W.dbg(string.format("missile %d hit at %.2fs", i, age)) end
                                finish(hitP)
                            else
                                local h = mi.hist
                                h[#h + 1] = mi.pos
                                if #h > 40 then table.remove(h, 1) end
                                if mi.holo and isValid(mi.holo) then
                                    mi.holo:setPos(mi.pos)
                                    mi.holo:setAngles(mi.dir:getAngle())
                                    mi.holo:setNoDraw(false)
                                end
                                local n = #h
                                if heavy and i % 2 == 0 then n = 0 end
                                local stepi = math.max(1, math.floor(n / segs))
                                local pv, k = mi.pos, 0
                                for j = n - stepi, 1, -stepi do
                                    k = k + 1
                                    local f = 1 - k / (segs + 1)
                                    if f <= 0 then break end
                                    W.beam(pv, h[j], 26 * f + 5, Color(255 * f, 190 * f + 40 * (1 - f), 120 * f + 60 * (1 - f) * f, 255))
                                    pv = h[j]
                                end
                                W.sprite(mi.pos, 130, Color(255, 150, 50, 255))
                            end
                        end
                    end
                end
            end
            if not alive then sh.done = true end
            return
        end
        local dist = (sh.p1 - sh.p0):getLength()
        local life = dist / spd
        local u = age / life
        if u >= 1 then
            if sh.hit then W.impact(sh, sh.p1, t) end
            sh.done = true
            return
        end
        local dirv = (sh.p1 - sh.p0):getNormalized()
        local head = sh.p0 + dirv * dist * u
        local tailLen = (def.length or 8) * UPM
        local tail = head - dirv * math.min(tailLen, dist * u)
        if def.kind == "ppc" then
            W.beam(tail, head, 70, Color(40, 90, 255, 255))
            W.beam(tail, head, 28, Color(190, 225, 255, 255))
            for j = 1, 3 do
                local jit = Vector(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 52   -- VectorRand does not exist in Starfall
                local mid = (head + tail) / 2 + jit
                W.beam(tail, mid, 9, Color(120, 180, 255, 255), "cable/blue_elec")
                W.beam(mid, head, 9, Color(120, 180, 255, 255), "cable/blue_elec")
            end
            W.sprite(head, 260, Color(120, 170, 255, 255))
        elseif def.kind == "gauss" then
            W.beam(tail, head, 30, Color(70, 160, 255, 255))
            W.beam(head - dirv * 90, head, 26, Color(255, 255, 255, 255))
            local gm = W.mat("sprites/light_glow02_add")
            if gm then
                render.setMaterial(gm)
                render.setColor(Color(200, 235, 255, 255))
                render.draw3DSphere(head, 22, 8, 6)
            end
            W.sprite(head, 260, Color(150, 210, 255, 255))
        else
            W.beam(tail, head, 14, Color(255, 150, 40, 255))
            W.beam(tail, head, 5, Color(255, 245, 190, 255))
            W.sprite(head, 70, Color(255, 190, 80, 255))
        end
    end
    -- flames and smoke over the wreck
    function Death.draw(t)
        if not Death.t then return end
        local age = t - Death.t
        local k = age < DeathBurnTime and math.min(1, age / 0.6) or math.max(0, 1 - (age - DeathBurnTime) / 5)
        if k <= 0 then return end
        for ni, n in ipairs({"torso", "head", "rarm", "larm", "hip", "rthigh", "lthigh"}) do
            local e = vis[n]
            if e and isValid(e) then
                local base = e:getPos()
                for j = 1, 4 do
                    local id = ni * 7 + j
                    local ph = (t * 0.8 + id * 0.37) % 1
                    local ox, oy = math.sin(id * 12.9) * 70, math.cos(id * 7.3) * 70
                    local pos = base + Vector(ox, oy, ph * 230)
                    local sz = (1 - ph) * (150 + 60 * math.sin(t * 9 + id)) * k
                    local f = (1 - ph)
                    W.sprite(pos, sz, Color(255 * f, (170 - 110 * ph) * f, 40 * f, 255))
                end
                for j = 1, 2 do
                    local id = ni * 11 + j
                    local ph = (t * 0.35 + id * 0.41) % 1
                    local pos = base + Vector(math.sin(id * 5.1) * 90 + ph * 60, math.cos(id * 3.7) * 90, 120 + ph * 520)
                    local fade = (1 - ph) * 0.5 * k
                    W.sprite(pos, 140 + ph * 260, Color(70 * fade, 70 * fade, 70 * fade, 255), "particle/particle_smokegrenade")
                end
            end
        end
    end
    hook.add("postdrawtranslucentrenderables", "thorweapons", function(depth, sky)
        if depth or sky then return end
        if #W.shots == 0 and #W.fx == 0 and not Death.t then return end
        local ok, err = pcall(function()
            local t = timer.curtime()
            W.camR = TG.a and TG.a:getRight() or Vector(0, 1, 0)
            W.camU = TG.a and TG.a:getUp() or Vector(0, 0, 1)
            while #W.fx > MaxEffects do table.remove(W.fx, 1) end
            for i = #W.shots, 1, -1 do
                local sh = W.shots[i]
                local ok2, err2 = pcall(W.drawShot, sh, t)
                if not ok2 then
                    sh.done = true   -- a shot that fails is dropped, it used to be retried every frame
                    if not W.errShown then W.errShown = true; print("weapon draw error (" .. tostring(sh.def and sh.def.name) .. ", " .. tostring(sh.def and sh.def.kind) .. "): " .. tostring(err2)) end
                end
                if sh.done then table.remove(W.shots, i) end
            end
            pcall(Death.draw, t)
            local ok3, err3 = pcall(W.drawFx, t)
            if not ok3 and not W.errShown then W.errShown = true; print("weapon effect error: " .. tostring(err3)) end
        end)
        if not ok and not W.errShown then W.errShown = true; print("weapon draw error: " .. tostring(err)) end
    end)
    -- LRM missile model: a little rocket with a pointed nose and four fins, one hologram per missile in flight, made up front and reused
    W.free = {}
    function W.missileMesh(def)
        local L, R = def.missileLength * UPM, def.missileRadius * UPM
        local bl = L * 0.8
        local verts = {}
        local function tri(a, b, c)
            local n = (b - a):cross(c - a)
            n = n:getLength() > 0.0001 and n:getNormalized() or Vector(0, 0, 1)
            for _, q in ipairs({{a, b, c, n}, {a, c, b, -n}}) do
                for k = 1, 3 do verts[#verts + 1] = {pos = q[k], normal = q[4], u = 0, v = 0} end
            end
        end
        local seg = 8
        local function ring(x, i) local a = i / seg * math.pi * 2; return Vector(x, math.cos(a) * R, math.sin(a) * R) end
        for i = 0, seg - 1 do
            tri(ring(0, i), ring(bl, i), ring(bl, i + 1)); tri(ring(0, i), ring(bl, i + 1), ring(0, i + 1))
            tri(ring(bl, i), Vector(L, 0, 0), ring(bl, i + 1))
            tri(ring(0, i), ring(0, i + 1), Vector(0, 0, 0))
        end
        local f = R * 2.2
        for _, d in ipairs({Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1)}) do
            tri(Vector(0, 0, 0) + d * R, Vector(bl * 0.3, 0, 0) + d * R, Vector(0, 0, 0) + d * f)
        end
        return mesh.createFromTable(verts)
    end
    W.missileThink = function()
        local def
        for _, d in ipairs(Weapons) do if d.kind == "lrm" then def = d end end
        if not def then hook.remove("think", "thormissiles") return end
        if #W.free >= LrmPoolSize then hook.remove("think", "thormissiles") return end
        local ok, err = pcall(function()
            W.mmesh = W.mmesh or W.missileMesh(def)
            for _ = 1, 4 do
                if #W.free >= LrmPoolSize then break end
                local e = hologram.create(Vector(), Angle(), "models/hunter/blocks/cube1x1x1.mdl", Vector(1, 1, 1))
                pcall(e.setMesh, e, W.mmesh)
                e:setMeshMaterial(material.load("models/debug/debugwhite"))
                e:setColor(Color(235, 225, 210, 255))
                e:setNoDraw(true)
                W.free[#W.free + 1] = e
            end
        end)
        if not ok and not W.poolErr then W.poolErr = true; print("missile model error: " .. tostring(err)) end
    end
    hook.add("think", "thormissiles", W.missileThink)
    -- hold the button to keep firing
    pcall(function()
        hook.add("inputreleased", "thorfirerel", function(key)
            if key == (MOUSE_LEFT or 107) then W.held = false; W.cur = nil end
        end)
    end)
    hook.add("think", "thorfirehold", function()
        if W.held and Lab.canOpen and not Lab.open and not MS.test.open then W.fire() end
    end)
    -- top right: the weapon list, the selected one is lit, each has a bar that fills while it recharges
    function W.hud(w, h)
        local t = timer.curtime()
        local x, y = w - 24 + (WeaponBoxX or 0), 24 + (WeaponBoxY or 0)
        local rows = W.groups and #W.groups or #Weapons
        render.setColor(Color(0, 0, 0, WeaponBoxAlpha or 110))
        render.drawRect(x - 190, y - 8, 198, 26 + rows * 30)
        render.setColor(CrossColor)
        render.drawSimpleText(x, y, "WEAPONS", 2, 3)
        for i = 1, rows do
            local def, label, left, gone = Weapons[i], nil, 0, false
            if W.groups then
                local g = W.groups[i]
                if g then
                    local alive = 0
                    def = Weapons[g.list[1]]
                    for _, wi in ipairs(g.list) do
                        local d = Weapons[wi]
                        left = math.max(left, (W.ready[wi] or 0) - t)
                        if not (W.zoneDead[d.zone or ""] or W.zoneDead.vitals) then alive = alive + 1 end
                    end
                    gone = alive == 0
                    label = g.name .. "  x" .. alive
                end
            else
                left = math.max(0, (W.ready[i] or 0) - t)
                gone = W.zoneDead[def.zone or ""] or W.zoneDead.vitals
                label = def.name
            end
            if not def then label = nil end
            local ry = y + 8 + i * 30
            local sel = i == W.sel
            if label then
            render.setColor(gone and Color(220, 60, 60, 220) or (sel and Color(255, 170, 50, 255) or Color(190, 190, 190, 200)))
            render.drawSimpleText(x, ry, (sel and "> " or "") .. i .. "  " .. label .. (gone and "  (destroyed)" or ""), 2, 3)
            local frac = 1 - clamp(left / def.cool, 0, 1)
            local hcol
            if def.heatShot then   -- pulse lasers: the bar is the heat, full is cold, empty is overheated and cut out
                local hv, hot = 0, false
                for _, wi in ipairs((W.groups and W.groups[i] and W.groups[i].list) or {i}) do
                    hv = math.max(hv, W.heatGet(wi, t, Weapons[wi])); hot = hot or W.hot[wi]
                end
                frac = 1 - hv
                left = 0
                local function mix(a, b, k) return Color(a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k, 255) end
                if hot then   -- locked out until the bar is full again: a slow pulse between red and dark red
                    hcol = mix({255, 60, 50}, {110, 15, 15}, 0.5 + 0.5 * math.sin(t * 2.2))
                else   -- the normal colour when cold, going to red as it heats up
                    hcol = mix({90, 220, 120}, {255, 60, 50}, hv)
                end
            end
            render.setColor(Color(60, 60, 60, 200))
            render.drawRect(x - 180, ry + 18, 180, 4)
            render.setColor(hcol or (left > 0 and Color(255, 90, 60, 255) or Color(90, 220, 120, 255)))
            render.drawRect(x - 180, ry + 18, 180 * frac, 4)
            end
        end
        local def = W.groups and (W.groups[W.sel] and Weapons[W.groups[W.sel].list[1]]) or Weapons[W.sel]
        if def and def.homing then
            render.setColor(CrossColor)
            render.drawSimpleText(x, y + 16 + rows * 30, TG.mark and "locked on target" or "no target, fires at aim point", 2, 3)
        end
    end

    -- ===== weapon keys and fire modes =====
    -- which key (1 to 9) each weapon is on. Weapons on the same key fire together or in turn, set in the mech lab under Keys
    FireModeKey = FireModeKey or (KEY_U or 31)   -- changes between single fire and group fire (31 is U)
    SingleFireGap = SingleFireGap or 0.3         -- single fire, holding the button: seconds between one weapon and the next in the key
    W.mode = W.mode or "group"
    function W.initKeys()
        W.key, W.ptr = {}, {}
        for wi, d in ipairs(Weapons) do
            if WeaponGroups then W.key[wi] = d.group or 1 elseif wi <= 9 then W.key[wi] = wi end
        end
        W.fkfile = "mw3_firekeys_" .. #Weapons .. "_" .. tostring(Weapons[1] and Weapons[1].name or "x"):gsub("%W", "") .. (W.sigH and ("_" .. W.sigH) or "") .. ".txt"
        pcall(function()
            if file.exists(W.fkfile) then
                local s = file.read(W.fkfile) or ""
                if s:find("^n" .. #Weapons .. ";") then
                    for a, b in s:gmatch("(%d+):(%d+);") do
                        local wi, k = tonumber(a), tonumber(b)
                        if Weapons[wi] then W.key[wi] = (k >= 1 and k <= 9) and k or nil end
                    end
                end
            end
        end)
    end
    W.initKeys()
    function W.saveKeys()
        pcall(function()
            local s = "n" .. #Weapons .. ";"
            for wi = 1, #Weapons do s = s .. wi .. ":" .. (W.key[wi] or 0) .. ";" end
            file.write(W.fkfile, s)
        end)
    end
    function W.rebuild()
        local gs = {}
        for wi = 1, #Weapons do
            local k = W.key[wi]
            if k then
                gs[k] = gs[k] or {name = Weapons[wi].name, list = {}}
                table.insert(gs[k].list, wi)
            end
        end
        for k = 1, 9 do gs[k] = gs[k] or false end
        W.groups = gs
        W.ptr = {}; W.cur = nil
        if not gs[W.sel] then
            for k = 1, 9 do if gs[k] then W.sel = k break end end
        end
    end
    function W.assign(wi, k)
        W.key[wi] = W.key[wi] ~= k and k or nil   -- clicking the key it is already on takes it off
        W.rebuild()
        W.saveKeys()
    end
    W.rebuild()
    -- the weapons changed in the mech lab: start from fresh recharge and heat, find the number keys again and make sure the missile models exist
    function W.reload()
        W.ready, W.hv, W.hot, W.cur, W.sgap = {}, {}, {}, nil, nil
        W.initKeys()
        W.rebuild()
        pcall(function() hook.add("think", "thormissiles", W.missileThink) end)
        pcall(function() MS.ui("ui_move") end)
    end
    net.receive("thorloadout", function()
        local n = net.readUInt(8)
        local list = {}
        for i = 1, n do list[i] = {net.readString(), net.readUInt(8), net.readString()} end
        local sig = WeaponLib.sig(list)
        if sig == W.sig then return end
        local defs = WeaponLib.fromList(list)
        if not defs then return end
        W.sig, W.sigH = sig, WeaponLib.hash(sig)
        WeaponLib.apply(defs)
        W.reload()
    end)
    function W.toggleMode()
        W.mode = W.mode == "single" and "group" or "single"
        W.cur = nil
        pcall(function() MS.ui("ui_move") end)
    end
    function W.select(i)
        local g = W.groups[i]
        if not g then return end
        W.sel = i; W.cur = nil
        pcall(function() MS.ensureExtra() end)
        MS.play(Weapons[g.list[1]].equip, nil, VoiceVolume, 1, "ui")
    end
    function W.avail(wi, t)
        local d = Weapons[wi]
        if not d or t < (W.ready[wi] or 0) then return false end
        if W.zoneDead[d.zone or ""] or W.zoneDead.vitals then return false end
        if d.heatShot then W.heatGet(wi, t, d); if W.hot[wi] then return false end end
        return true
    end
    -- group fire: every weapon on the key together. Single fire: one weapon at a time, in order, and a pulse laser stays on while the button is held
    function W.fire()
        local g = W.groups[W.sel]
        if not g then return end
        if W.mode ~= "single" or #g.list == 1 then
            for _, wi in ipairs(g.list) do W.fireOne(wi) end
            return
        end
        local t = timer.curtime()
        local fresh = W.fresh   -- a new click always fires the next weapon, holding the button waits SingleFireGap between them
        W.fresh = nil
        if W.cur and W.curKey == W.sel then
            if W.hot and W.hot[W.cur] then W.cur = nil   -- overheated, move on to the next one
            else W.fireOne(W.cur) return end
        end
        if not fresh and t < (W.sgap or 0) then return end
        local n, p = #g.list, W.ptr[W.sel] or 0
        for i = 1, n do
            local idx = (p + i - 1) % n + 1
            local wi = g.list[idx]
            if W.avail(wi, t) then
                W.ptr[W.sel] = idx
                W.fireOne(wi)
                if Weapons[wi].heatShot or Weapons[wi].noBar then W.cur, W.curKey = wi, W.sel else W.cur = nil end
                W.sgap = t + SingleFireGap
                return
            end
        end
    end
    -- top right: one row per weapon, grouped by key. The selected key's weapons are light red, each has its own recharge or heat bar
    function W.hud(w, h)
        local t = timer.curtime()
        local x, y = w - 24 + (WeaponBoxX or 0), 24 + (WeaponBoxY or 0)
        local n = 0
        for k = 1, 9 do if W.groups[k] then n = n + #W.groups[k].list end end
        render.setColor(Color(0, 0, 0, WeaponBoxAlpha or 110))
        render.drawRect(x - 210, y - 8, 218, 40 + n * 26)
        render.setColor(CrossColor)
        render.drawSimpleText(x, y, "WEAPONS   " .. (W.mode == "single" and "single fire" or "group fire"), 2, 3)
        local row = 0
        local function mix(a, b, k) return Color(a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k, 255) end
        for k = 1, 9 do
            local g = W.groups[k]
            if g then
                local sel = k == W.sel
                local nxt = (W.mode == "single" and sel and #g.list > 1) and ((W.ptr[k] or 0) > 0 and W.ptr[k] or 1) or nil   -- the weapon that is firing, the first one before any has fired
                for idx, wi in ipairs(g.list) do
                    row = row + 1
                    local def = Weapons[wi]
                    local ry = y + 8 + row * 26
                    local gone = W.zoneDead[def.zone or ""] or W.zoneDead.vitals
                    local c = gone and Color(200, 60, 60, 220) or (sel and Color(255, 140, 140, 255) or Color(190, 190, 190, 200))
                    render.setColor(c)
                    render.drawSimpleText(x, ry, (nxt == idx and "> " or "") .. (idx == 1 and (k .. "  ") or "    ") .. def.name .. (gone and "  (destroyed)" or ""), 2, 3)
                    local left = math.max(0, (W.ready[wi] or 0) - t)
                    local frac, bc = 1 - clamp(left / def.cool, 0, 1), left > 0 and Color(255, 90, 60, 255) or Color(90, 220, 120, 255)
                    if def.heatShot then   -- pulse lasers: the bar is the heat, full is cold, empty is overheated and locked out until it is full again
                        local hv = W.heatGet(wi, t, def)
                        frac = 1 - hv
                        if W.hot[wi] then bc = mix({255, 60, 50}, {110, 15, 15}, 0.5 + 0.5 * math.sin(t * 2.2))
                        else bc = mix({90, 220, 120}, {255, 60, 50}, hv) end
                    end
                    if not def.noBar then   -- machine guns just fire, no recharge or heat bar
                        render.setColor(Color(60, 60, 60, 200))
                        render.drawRect(x - 200, ry + 17, 200, 4)
                        render.setColor(bc)
                        render.drawRect(x - 200, ry + 17, 200 * frac, 4)
                    end
                end
            end
        end
        local g = W.groups[W.sel]
        local hom = false
        if g then for _, wi in ipairs(g.list) do if Weapons[wi].homing then hom = true end end end
        if hom then
            render.setColor(CrossColor)
            render.drawSimpleText(x, y + 40 + n * 26, TG.mark and "locked on target" or "no target, fires at aim point", 2, 3)
        end
    end

    -- compass dial (its own function so the hud function stays under the 60 upvalue limit)
    local function drawDial(w, h)
        if not (ShowDirection and drawn) then return end
            -- dial: up is where the torso (and the cockpit) faces. The orange arrow is the legs. The red ticks mark the torso twist limit,
            -- when the legs arrow touches one the torso can't twist any further
            local cx, cy, R = w * DirX, h * DirY, DirSize
            local function pt(a, r) local ra = math.rad(a); return cx - math.sin(ra) * r, cy - math.cos(ra) * r end
            local function dl(a, r0, r1)
                local x0, y0 = pt(a, r0); local x1, y1 = pt(a, r1)
                render.drawLine(x0, y0, x1, y1)
            end
            render.setColor(Color(255, 255, 255, 120))
            for i = 0, 47 do
                local xa, ya = pt(i * 7.5, R); local xb, yb = pt((i + 1) * 7.5, R)
                render.drawLine(xa, ya, xb, yb)
            end
            render.setColor(Color(255, 70, 60, 230))
            dl(TorsoLimit, R - 6, R + 6); dl(-TorsoLimit, R - 6, R + 6)
            render.setColor(CrossColor)   -- torso mark, pointing up
            local tx, ty = pt(0, R + 2)
            render.drawLine(tx, ty, tx - 6, ty - 10); render.drawLine(tx, ty, tx + 6, ty - 10); render.drawLine(tx - 6, ty - 10, tx + 6, ty - 10)
            local la = cDiff(drawn.y, drawn.ty)   -- legs relative to the torso, positive is to the left
            render.setColor(Color(255, 160, 40, 255))
            for o = -1, 1 do
                local x0, y0 = pt(la, 0); local x1, y1 = pt(la, R - 4)
                render.drawLine(x0 + o, y0, x1 + o, y1)
            end
            local hx, hy = pt(la, R - 4)
            for _, side in ipairs({150, -150}) do
                local ra = math.rad(la + side)
                render.drawLine(hx, hy, hx - math.sin(ra) * 10, hy - math.cos(ra) * 10)
            end
            render.setColor(CrossColor)
            render.drawSimpleText(cx, cy + R + 14, string.format("legs %+d", math.floor(la + (la >= 0 and 0.5 or -0.5))), 1, 1)
    end

    hook.add("drawhud", "thorhud", function()
        if Other.pos and not Lab.open then
            pcall(function()
                local ts = (Other.pos + Vector(0, 0, MarkerSize * 0.9)):toScreen()
                if ts.visible then
                    render.setColor(Color(255, 190, 50, 255))
                    render.drawSimpleText(ts.x, ts.y, "in mech loadout", 1, 1)
                end
            end)
        end
        if focus > 0 then
            pcall(function()
                local w, h = render.getResolution()
                render.setColor(CrossColor)
                render.drawSimpleText(w / 2, 40, "Part " .. focus .. " of " .. #PartList .. ":  " .. focusInfo, 1, 1)
                local e = vis[PartList[focus]]
                if e and isValid(e) then
                    local ts = e:getPos():toScreen()
                    if ts.visible then
                        render.setColor(Color(255, 60, 60, 255))
                        render.drawLine(ts.x - 12, ts.y, ts.x + 12, ts.y)
                        render.drawLine(ts.x, ts.y - 12, ts.x, ts.y + 12)
                        render.drawSimpleText(ts.x + 16, ts.y - 8, PartList[focus] .. " pivot", 0, 1)
                    end
                end
            end)
        end
        if ArmorSystem and SeatMarker and st and not camOn and (st.occ or 0) < 0.5 then
            pcall(function()
                local sgn = MirrorX and -1 or 1
                local sp = localToWorld(Vector(CockpitEye.x, CockpitEye.y * sgn, CockpitEye.z - CockpitSeatDrop) * UPM, Angle(), torsoPivot, torsoAng)
                if sp:getDistance(player():getPos()) > SeatMarkerRange * UPM then return end
                local ts = sp:toScreen()
                if ts.visible then
                    render.setColor(Color(255, 190, 40, 255))
                    render.drawLine(ts.x - 10, ts.y, ts.x, ts.y - 10)
                    render.drawLine(ts.x, ts.y - 10, ts.x + 10, ts.y)
                    render.drawLine(ts.x + 10, ts.y, ts.x, ts.y + 10)
                    render.drawLine(ts.x, ts.y + 10, ts.x - 10, ts.y)
                    render.drawSimpleText(ts.x, ts.y - 24, "seat", 1, 1)
                end
            end)
        end
        if not (camOn and st) then return end
        pcall(function()
            local w, h = render.getResolution()
            if MS.test.open then MS.drawTest(w, h) return end
            if Lab.open then labDraw(w, h) return end
            render.setColor(CrossColor)
            if CenterCross and not W.zoneDead.radar then
                render.drawLine(w / 2 - 6, h / 2, w / 2 + 6, h / 2)
                render.drawLine(w / 2, h / 2 - 6, w / 2, h / 2 + 6)
            end
            if not W.zoneDead.sensors then drawDial(w, h) end
            local slow = (st.wstage or 0) > 0 and string.format("   water -%d%%", math.floor(st.wstage * WaterSlow * 100 + 0.5)) or ""
            render.drawSimpleText(w / 2, h - 70, string.format("Thor   %d kph%s   view: %s", math.floor(math.abs(st.speed) * 3.6 + 0.5), slow, VIEWNAMES[view]), 1, 1)
            local function surf(li) return ((MS.wet[li] or (MS.surf or {})[MS.mat[li] or 0] or "step_default"):gsub("^step_", "")) end
            render.drawSimpleText(w / 2, h - 50, "L foot: " .. surf(2) .. "   R foot: " .. surf(1), 1, 1)
            if not W.zoneDead.sensors then TG.draw(w, h) end
            local lost = {}
            if W.zoneDead.radar then lost[#lost + 1] = "AIMER" end
            if W.zoneDead.target then lost[#lost + 1] = "TARGETING" end
            if W.zoneDead.sensors then lost[#lost + 1] = "SENSORS" end
            if #lost > 0 then
                render.setColor(Color(255, 90, 60, 255))
                render.drawSimpleText(w / 2, 90, table.concat(lost, " / ") .. " OFFLINE", 1, 1)
                render.setColor(CrossColor)
            end
            W.hud(w, h)
            local function kn(k) return (k >= 11 and k <= 36) and string.char(54 + k) or tostring(k) end
            local binds = {
                {"1 - " .. (W.groups and #W.groups or #Weapons), W.groups and "Pick weapon group" or "Pick weapon"}, {"Left mouse", "Fire"}, {"Mid mouse", "Mark target"}, {"W / S", "Walk"}, {"A / D", "Turn legs"}, {"Mouse", "Twist torso"},
                {kn(ViewKey), "View"}, {kn(CrouchKey), "Crouch"},
                {kn(PowerKey), st.off and st.off > 0.5 and "Power up" or "Shut down"},
                {kn(MenuKey), "Mech lab"}, {kn(TestKey), "Sound test"}, {kn(FireModeKey), "Fire mode"}, {"E", "Exit"},
            }
            for i, b in ipairs(binds) do
                render.drawSimpleText(w - 24 + (ControlsX or 0), h - 24 + (ControlsY or 0) - (#binds - i) * 18, b[1] .. "   " .. b[2], 2, 4)
            end
        end)
    end)
end

local ok, err = pcall(clientStart)
if not ok then dbg("thor client error: " .. tostring(err)) end

end
