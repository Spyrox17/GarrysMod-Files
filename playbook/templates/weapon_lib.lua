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
    local function lrm(n, cool, snd, flash, extra)
        local o = {salvo = n, cool = cool, fire = snd, flashSize = flash}
        for k, v in pairs(extra or {}) do o[k] = v end
        return {"lrm", o, 4}
    end
    -- short range rockets: flat and fast, they fly to the marked target or the aim point
    local function srm(n, cool, snd, homing, range)
        return {"lrm", {salvo = n, cool = cool, fire = snd, equip = "vox_wep_srm", homing = homing, range = range or 360, speed = 150,
            arc = 0, arcMin = 0, arcMax = 0, straight = 0.15, fuel = 1.6, turnRate = homing and 60 or 0, spreadAng = 2, launchPitch = 0,
            minFlight = 0.5, spread = 1.5, scatter = 1.5, trail = 8, flashSize = 150, missileRadius = 0.15, impactSize = 60, circleSize = 1.5}, 4}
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
        LB10XAC = {"ac10", {range = 30, burst = 10, scatter = 6, length = 4}, 3},
        LB20XAC = {"ac20", {range = 30, burst = 14, scatter = 7, length = 4}, 3},
        UltraAC2 = {"uac5", {cool = 0.5, range = 1200, burst = 2, length = 5, flashSize = 160}, 3},
        UltraAC5 = {"uac5", {}, 3},
        UltraAC10 = {"uac5", {cool = 1.2, range = 600, burst = 10, length = 9, scatter = 0.5, flashSize = 340}, 3},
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
        SRM6 = srm(6, 3.0, "wep_srm6", false),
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

