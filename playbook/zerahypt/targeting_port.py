import re, sys, hashlib, os

REPO = '/home/claude/garrysmod-files/Zerahypt'

# per vehicle: folder, net prefix, who gets the marker (the person with the weapons), what a mark must not be
V = {
 'bothunter':    dict(P='bh', R='driver',     EXCL='e ~= base and e ~= seat and e ~= driver'),
 'strifecruiser':dict(P='sc', R='driver',     EXCL='e ~= base and e ~= seat and e ~= driver'),
 'trntank1':     dict(P='tk', R='driver',     EXCL='e ~= base and e ~= seat and e ~= driver'),
 'rollship':     dict(P='rs', R='operator()', EXCL='e ~= base and e ~= seat and e ~= mate and e ~= driver and e ~= gunner'),
 'snositor':     dict(P='sn', R='operator()', EXCL='e ~= base and e ~= seat and e ~= mate and e ~= driver and e ~= gunner'),
 'striferoller': dict(P='rl', R='operator()', EXCL='e ~= base and e ~= seat and e ~= mate and e ~= driver and e ~= gunner'),
}

CLIENT_MARK = '''    local tgt
    local camO, camA   -- where the camera is and which way it looks, set every frame while driving

    -- middle click: what the crosshair is on, found on the client from the real camera, with a small box around the line so a small or moving prop is easier to catch
    local function markUnderCrosshair()
        if not camO then return end
        local b = entity(camBase)
        local me = player()
        local function hittable(e)
            if e == b or e == me then return false end
            if e:getClass() == "prop_vehicle_prisoner_pod" then return false end
            return true
        end
        local dir = camA:getForward()
        local to = camO + dir * AimDistance
        local ok, tr = pcall(trace.line, camO, to, hittable)
        local ent = ok and tr and tr.Hit and not tr.HitWorld and isValid(tr.Entity) and tr.Entity or nil
        local pt = ok and tr and tr.Hit and not tr.HitSky and tr.HitPos or nil
        if not ent and MarkAssist > 0 then
            local h = MarkAssist
            local ok2, tr2 = pcall(trace.hull, camO, to, Vector(-h, -h, -h), Vector(h, h, h), hittable)
            if ok2 and tr2 and tr2.Hit and not tr2.HitWorld and isValid(tr2.Entity) then ent = tr2.Entity end
        end
        net.start("@P@_mark")
        net.writeUInt(ent and ent:entIndex() or 0, 16)
        net.writeVector(ent and Vector() or pt or Vector())
        net.send()
    end
'''

CLIENT_DRAW = '''    net.receive("@P@_target", function()
        if not net.readBool() then tgt = nil return end
        tgt = {idx = net.readUInt(16), pos = net.readVector(), locked = net.readBool(), name = net.readString()}
    end)

    -- drawn from the marked prop itself every frame, so it sticks to something that moves, and shows through walls
    hook.add("drawhud", "@P@_target", function()
        if camBase == 0 or not tgt then return end
        local ent = tgt.idx > 0 and entity(tgt.idx) or nil
        if tgt.idx > 0 and not (ent and isValid(ent)) then return end
        local center = ent and ent:obbCenterW() or tgt.pos
        local p = center:toScreen()
        if not p.visible then return end
        local x, y = p.x, p.y
        render.setColor(tgt.locked and Color(255, 50, 40, 255) or Color(255, 200, 40, 255))
        if ent then
            pcall(function()
                local mn, mx, ep, ea = ent:obbMins(), ent:obbMaxs(), ent:getPos(), ent:getAngles()
                local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
                for i = 0, 7 do
                    local c = localToWorld(Vector(i % 2 == 0 and mn.x or mx.x, math.floor(i / 2) % 2 == 0 and mn.y or mx.y, i < 4 and mn.z or mx.z), Angle(), ep, ea)
                    local sc = c:toScreen()
                    if not sc.visible then return end
                    x0, y0, x1, y1 = math.min(x0, sc.x), math.min(y0, sc.y), math.max(x1, sc.x), math.max(y1, sc.y)
                end
                local m = 6
                render.drawLine(x0 - m, y0 - m, x1 + m, y0 - m)
                render.drawLine(x1 + m, y0 - m, x1 + m, y1 + m)
                render.drawLine(x1 + m, y1 + m, x0 - m, y1 + m)
                render.drawLine(x0 - m, y1 + m, x0 - m, y0 - m)
            end)
        end
        render.drawCircle(x, y, 18)
        render.drawLine(x - 30, y, x - 10, y)
        render.drawLine(x + 10, y, x + 30, y)
        render.drawLine(x, y - 30, x, y - 10)
        render.drawLine(x, y + 10, x, y + 30)
        local b = entity(camBase)
        local dist = isValid(b) and math.floor(b:getPos():getDistance(center) / Scale + 0.5) or 0
        render.setFont("Trebuchet18")
        render.drawSimpleText(x, y + 34, tgt.name .. "  " .. dist .. " m", 1)
        render.drawSimpleText(x, y - 50, tgt.locked and "LOCKED" or "MARKED", 1)
    end)
'''

SERVER_LEAD = '''    -- where to aim so a shot at this speed (in meters per second) meets a locked target that keeps moving. grav is the shot's drop in meters per second squared, 0 where the aiming already allows for it
    local function leadTo(from, at, speed, grav)
        if not (locked and pick and pick.ent and isValid(pick.ent)) then return at end
        local tv = Vector()
        if LeadTarget then pcall(function() tv = pick.ent:getVelocity() end) end
        local v = math.max(speed, 1) * Scale
        local p = at
        for _ = 1, 4 do
            local t = (p - from):getLength() / v
            p = at + tv * t
            if grav > 0 then p = p + Vector(0, 0, 0.5 * grav * Scale * t * t) end
        end
        return p
    end

'''

SERVER_SEND = '''    -- tells the person with the weapons what is marked. It is only sent when it changes, the client follows a marked prop by itself
    local function sendTarget()
        local who = @R@
        if not who then return end
        local at = pickPoint()
        net.start("@P@_target")
        net.writeBool(at ~= nil)
        if at then
            net.writeUInt(pick.ent and isValid(pick.ent) and pick.ent:entIndex() or 0, 16)
            net.writeVector(at)
            net.writeBool(locked)
            net.writeString(pick.name)
        end
        net.send(who)
    end
'''

SERVER_MARK = '''    -- the pilot's client found what the crosshair is on and sent it. Marking the same prop again lets go of it
    net.receive("@P@_mark", function(_, ply)
        local idx, pt = net.readUInt(16), net.readVector()
        if ply ~= @R@ or not isValid(base) then return end
        local e = idx > 0 and entity(idx) or nil
        local far = AimDistance * 1.5
        if e and isValid(e) and @EXCL@ and e:getPos():getDistance(base:getPos()) < far then
            if pick and pick.ent == e then pick, locked = nil, false
            else pick, locked = {ent = e, name = nameOf(e)}, true end
        elseif idx == 0 and pt:getLength() > 0 and pt:getDistance(base:getPos()) < far then
            if pick and not pick.ent and pick.pos:getDistance(pt) < 3 * Scale then pick, locked = nil, false
            else pick, locked = {pos = pt, name = "ground"}, true end
        else
            pick, locked = nil, false
        end
        sendTarget()
    end)

'''


def once(s, a, b, what=''):
    assert s.count(a) == 1, (what, a[:80], s.count(a))
    return s.replace(a, b)


def port(name, body):
    v = V[name]
    P, R, EXCL = v['P'], v['R'], v['EXCL']
    s = body
    # ---- client
    s = once(s, '    local tgt, tgtShown\n', CLIENT_MARK.replace('@P@', P), 'tgt decl')
    # key hook
    m = re.search(r'    hook\.add\("inputpressed", "%s_keys", function\(button\)\n        if camBase == 0 then return end\n' % P, s)
    assert m, 'keys hook'
    s = s[:m.end()] + '        if button == SelectKey then markUnderCrosshair() return end\n' + s[m.end():]
    # replace target receive + draw
    a = s.index('    net.receive("%s_target", function()' % P)
    d = s.index('    hook.add("drawhud", "%s_target"' % P)
    e = s.index('\n    end)\n', d) + len('\n    end)\n')
    s = s[:a] + CLIENT_DRAW.replace('@P@', P) + s[e:]
    # camera
    s, n = re.subn(r'^(\s*)return \{origin = eye, angles = ang', r'\1camO, camA = eye, ang\n\1return {origin = eye, angles = ang', s, flags=re.M)
    assert n >= 1, 'calcview'
    # a new seat means a clean marker
    s, n = re.subn(r'camBase = net\.readUInt\(16\)', 'camBase = net.readUInt(16)\n        tgt = nil', s)
    assert n == 1
    # help text
    s = s.replace('{"Middle click", "pick target"}', '{"Middle click", "lock / release target"}')
    s = s.replace('"lock gun on target"', '"guns follow target"').replace('"lock guns on target"', '"guns follow target"')
    # ---- server
    a = s.index('    local function sendTarget(unreliable)')
    e = s.index('\n    end\n', a) + len('\n    end\n')
    s = s[:a] + SERVER_LEAD + SERVER_SEND.replace('@P@', P).replace('@R@', R) + s[e:]
    s = once(s, '        pick = {ent = nextOne, name = nameOf(nextOne)}\n', '        pick, locked = {ent = nextOne, name = nameOf(nextOne)}, true\n', 'cycle')
    a = '    net.receive("%s_key", function(_, ply)' % P
    s = once(s, a, SERVER_MARK.replace('@P@', P).replace('@R@', R).replace('@EXCL@', EXCL) + a, 'mark')
    # the periodic position send is not needed any more
    s = once(s, '\n            else\n                sendTarget(true)\n            end', '\n            end', 'periodic')
    # ---- update rate
    s = s.replace('nextSend = t + 0.066', 'nextSend = math.max(nextSend + 1 / SendRate, t)')
    s, n = re.subn(r'if t - aimSent >= 0\.05 then', 'if t - aimSent >= 1 / SendRate then', s)
    s, n2 = re.subn(r'if t - aimSent < 0\.05 then return end', 'if t - aimSent < 1 / SendRate then return end', s)
    assert n + n2 == 1, ('aimSent', n, n2)
    # ---- lead
    if name == 'bothunter':
        s = once(s, '        local lockAt = locked and pickPoint()\n        if driver and (aimDir or lockAt) then',
                 '        local lockAt = locked and pickPoint()\n        if lockAt then lockAt = leadTo(pivot, lockAt, ShellSpeed, ShellGravity) end\n        if driver and (aimDir or lockAt) then', 'lead bh')
    elif name == 'strifecruiser':
        s = once(s, '        local lockAt = locked and pickPoint()\n        if driver and (aimDir or lockAt) then',
                 '        local lockAt = locked and pickPoint()\n        if lockAt then lockAt = leadTo(pivot, lockAt, ShellSpeed, 0) end\n        if driver and (aimDir or lockAt) then', 'lead sc')
    elif name == 'trntank1':
        s = once(s, '        local lockAt = locked and pickPoint()\n        if driver and (aimDir or lockAt) then',
                 '        local rawLock = locked and pickPoint()\n        local lockAt = rawLock and leadTo(pivot, rawLock, ShellSpeed, ShellGravity)\n        if driver and (aimDir or lockAt) then', 'lead tk')
        s = once(s, '                local vel = (hitp - from):getNormalized() * (MissileSpeed * Scale)',
                 '                local mp = rawLock and leadTo(from, rawLock, MissileSpeed, 0) or hitp\n                local vel = (mp - from):getNormalized() * (MissileSpeed * Scale)', 'lead tk missile')
    elif name in ('rollship', 'striferoller'):
        s = once(s, 'local y, p = angles(base:localToWorld(modelPoint(TUR[i].at + yawRot(TUR[i].gun, u.yaw))), at, ShellSpeed)',
                 'local from = base:localToWorld(modelPoint(TUR[i].at + yawRot(TUR[i].gun, u.yaw)))\n                local y, p = angles(from, leadTo(from, at, ShellSpeed, 0), ShellSpeed)', 'lead guns')
        if name == 'rollship':
            s = once(s, 'local y, p = angles(base:localToWorld(modelPoint(SEC[i].at)), at, SideSpeed)',
                     'local from = base:localToWorld(modelPoint(SEC[i].at))\n                local y, p = angles(from, leadTo(from, at, SideSpeed, 0), SideSpeed)', 'lead side')
    elif name == 'snositor':
        s = once(s, '            local dir = arc(pivot, at)', '            local dir = arc(pivot, leadTo(pivot, at, RocketSpeed, 0))', 'lead sn')
    return s


HEAD_ADD_TARGET = ('MarkAssist = 30                   -- units, a box this size round the middle-click line, so a small or fast prop is easier to catch. 0 for a thin line\n'
                   'LeadTarget = true                 -- the guns aim ahead of a locked prop that moves. The shot drop is always allowed for\n')
HEAD_SENDRATE = 'SendRate = 30                     -- times per second the server tells the clients where the vehicle is and the pilot tells the server where they aim. Higher is smoother, lower is lighter on the server\n'


def head(chip):
    s = chip
    m = re.search(r'^LockKey = .*\n', s, flags=re.M)
    assert m, 'LockKey'
    line = m.group(0)
    newline = 'LockKey = KEY.V                   -- turns the guns\' following of the locked target off and on, the lock stays\n'
    s = s.replace(line, newline + HEAD_ADD_TARGET)
    m = re.search(r'^SelectKey = .*\n', s, flags=re.M)
    s = s.replace(m.group(0), 'SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go\n')
    m = re.search(r'^Scale = .*\n', s, flags=re.M)
    assert m, 'Scale'
    s = s.replace(m.group(0), m.group(0) + HEAD_SENDRATE)
    return s


if __name__ == '__main__':
    name = sys.argv[1]
    old = open(f'{REPO}/{name}/code/' + open(f'{REPO}/{name}/code/latest.txt').read().strip() + '.lua').read()
    open(f'/tmp/vp/work/{name}.body.lua', 'w').write(port(name, old))
    print('ported', name)


BD_SERVER = '''    local pick, locked, nextTarget = nil, false, 0

    local function pickPoint()
        if not pick then return end
        if pick.ent then
            if not isValid(pick.ent) then return end
            return pick.ent:obbCenterW()
        end
        return pick.pos
    end

''' + SERVER_LEAD + SERVER_SEND.replace('@R@', 'driver').replace('@P@', 'bd') + '''
    local function nameOf(e)
        if e:isPlayer() then return e:getName() end
        return e:getClass()
    end

    local function cyclePlayers()
        local list = {}
        pcall(function()
            for _, e in ipairs(find.allPlayers()) do
                if e ~= driver and e:getHealth() > 0 then list[#list + 1] = e end
            end
            if CycleNPCs then
                for _, e in ipairs(find.byClass("npc_*")) do
                    if e:getHealth() > 0 then list[#list + 1] = e end
                end
            end
        end)
        if #list == 0 then say("nobody" .. math.floor(timer.curtime()), "nobody else to select.") return end
        table.sort(list, function(a, b) return a:entIndex() < b:entIndex() end)
        local after = pick and isValid(pick.ent) and pick.ent:entIndex() or -1
        local nextOne = list[1]
        for _, e in ipairs(list) do
            if e:entIndex() > after then nextOne = e break end
        end
        pick, locked = {ent = nextOne, name = nameOf(nextOne)}, true
    end

    net.receive("bd_tkey", function(_, ply)
        local code = net.readUInt(2)
        if ply ~= driver or not isValid(base) then return end
        if code == 2 then cyclePlayers()
        elseif code == 3 then locked = not locked and pickPoint() ~= nil end
        sendTarget()
    end)

''' + SERVER_MARK.replace('@P@', 'bd').replace('@R@', 'driver').replace('@EXCL@', 'e ~= base and e ~= seat and e ~= driver')


def port_battledrone(body):
    s = body
    s = once(s, '    local called, calledAt = "", -100\n', '    local called, calledAt = "", -100\n\n' + CLIENT_MARK.replace('@P@', 'bd'), 'bd client')
    m = re.search(r'    hook\.add\("inputpressed", "bd_keys", function\(button\)\n        if camBase == 0 then return end\n', s)
    assert m
    s = s[:m.end()] + ('        if button == SelectKey then markUnderCrosshair() return end\n'
                       '        if button == CycleKey or button == LockKey then\n'
                       '            net.start("bd_tkey")\n            net.writeUInt(button == CycleKey and 2 or 3, 2)\n            net.send()\n        end\n') + s[m.end():]
    s = once(s, '    local KEYS_HELP = {', '''    -- C is also the context menu, keep it shut while driving
    hook.add("inputbindpressed", "bd_binds", function(bind)
        if camBase ~= 0 and CycleKey == KEY.C and bind == "+menu_context" then return true end
    end)

''' + CLIENT_DRAW.replace('@P@', 'bd') + '\n    local KEYS_HELP = {', 'bd help')
    s = once(s, '        {"Scroll", "zoom"},\n', '        {"Scroll", "zoom"}, {"Middle click", "lock / release target"}, {"C", "next player"}, {"V", "guns follow target"},\n', 'bd keys help')
    s, n = re.subn(r'^(\s*)return \{origin = eye, angles = ang', r'\1camO, camA = eye, ang\n\1return {origin = eye, angles = ang', s, flags=re.M)
    assert n == 1
    s = once(s, 'net.receive("bd_cam", function() camBase = net.readUInt(16) end)', 'net.receive("bd_cam", function() camBase = net.readUInt(16) tgt = nil end)', 'bd cam')
    s = once(s, '    net.receive("bd_aim", function(_, ply)', BD_SERVER + '    net.receive("bd_aim", function(_, ply)', 'bd aim recv')
    s = once(s, '            driver = d\n            aimDir = nil\n', '            driver = d\n            aimDir = nil\n            pick, locked = nil, false\n            sendTarget()\n', 'bd driver')
    s = once(s, '        if engaged and not base:isFrozen() then physics(dt) end\n        fire(t)\n',
             '''        -- locked on a target: the nose goes to where a shot has to be aimed to meet it
        local lockAt = locked and pickPoint()
        if lockAt and driver then
            local muzzle = base:localToWorld(modelPoint(MuzzlePoint))
            aimDir = (leadTo(muzzle, lockAt, ShellSpeed, 0) - muzzle):getNormalized()
        end
        if pick and pick.ent and not isValid(pick.ent) and t >= nextTarget then
            nextTarget = t + 0.1
            pick, locked = nil, false
            sendTarget()
        end
        if engaged and not base:isFrozen() then physics(dt) end
        fire(t)
''', 'bd tick')
    s = s.replace('nextSend = t + 0.066', 'nextSend = math.max(nextSend + 1 / SendRate, t)')
    s = once(s, 'if t - aimSent >= 0.05 then', 'if t - aimSent >= 1 / SendRate then')
    return s


def head_battledrone(chip):
    s = chip
    m = re.search(r'^AlarmKey3 = .*\n', s, flags=re.M)
    s = s.replace(m.group(0), m.group(0) +
        'SelectKey = MOUSE.MIDDLE          -- locks onto the prop, person or spot under the crosshair. Press it on the same prop again to let go\n'
        'CycleKey = KEY.C                  -- steps through the players on the map\n'
        'LockKey = KEY.V                   -- turns the drone\'s following of the locked target off and on, the lock stays\n'
        'CycleNPCs = false                 -- true makes the cycle key include NPCs\n' + HEAD_ADD_TARGET)
    m = re.search(r'^DroneMass = .*\n', s, flags=re.M)
    s = s.replace(m.group(0), m.group(0) + HEAD_SENDRATE)
    return s
