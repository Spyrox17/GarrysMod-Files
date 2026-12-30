-- the build menu is a flat panel above the building, turned to face whoever is using it
function panelBasis(pos, eye)
    local c = pos + Vector(0, 0, PanelHeight * UnitScale)
    local dx, dy = eye.x - c.x, eye.y - c.y
    local d = math.max(math.sqrt(dx * dx + dy * dy), 0.001)
    local n = Vector(dx / d, dy / d, 0)
    return c, n, Vector(-n.y, n.x, 0)
end
function buttonRect(i, count)
    local k = PanelScale * UnitScale
    local w, h, gap = 60 * k, 48 * k, 6 * k
    -- rows of six, the first row on top. every row is as wide as a full one
    local across = math.min(count, 6)
    local row, col = math.floor((i - 1) / 6), (i - 1) % 6
    local rows = math.ceil(count / 6)
    local left = -(across * w + (across - 1) * gap) / 2 + col * (w + gap)
    return left, -h / 2 + (rows - 1 - row) * (h + gap), w, h
end

if SERVER then
    local CUBE = "models/holograms/cube.mdl"
    local SPHERE = "models/holograms/hq_sphere.mdl"
    local PYRAMID = "models/holograms/pyramid.mdl"
    local function shapeHolo(pos, model, scale)
        local good, h = pcall(hologram.create, pos, Angle(), model, scale)
        if good then return h end
        return hologram.create(pos, Angle(), CUBE, scale)
    end
    local anims = {} -- {entity index, code} waiting to be sent: 1 = fired, 8+ = nuke cannon deploy stage
    local units, queue = {}, {}
    local grid, size, sizeName = nil, Sizes.tank, "tank"
    local function speedOf(kind) return Sizes[kind].speed * GameSpeed * UnitScale end
    local area, corner, settingArea, mode = nil, nil, false, false
    local dragFrom, lastHit = nil, Vector()
    local dbgOn, dbgTypes, dbgLast = Debug, DebugType, {}
    local nextFx, cursor, nextBuckets, nextDbg = 0, 1, 0, 0

    local function want(k) return dbgOn and (dbgTypes:find("all", 1, true) or dbgTypes:find(k, 1, true)) end
    local function dbg(kind, msg, key, every)
        if not want(kind) then return end
        local t = timer.curtime()
        if key then
            if t < (dbgLast[key] or 0) then return end
            dbgLast[key] = t + (every or 1)
        end
        net.start("zh_log")
        net.writeString("RTS debug [" .. kind .. "]: " .. msg)
        net.send(owner())
    end

    local function holo(pos, size, col, parent)
        local h = hologram.create(pos, Angle(), CUBE, size / 12)
        h:setColor(col)
        if parent then h:setParent(parent) end
        return h
    end

    local areaBox, dragBox = {}, {}

    -- area and block lines. the server only keeps their numbers, every player's game draws them,
    -- so a stretched line can't go missing over the network and they cost no server holograms
    local lines, changed, lineNo = {}, {}, 0
    local Line = {}
    Line.__index = Line
    local function touch(l) changed[l.id] = l end
    function Line:setPos(p) if not self.pos or (self.pos - p):getLength() > 0.01 then self.pos = p touch(self) end end
    function Line:setAngles(a) if math.abs(self.yaw - a.y) > 0.01 then self.yaw = a.y touch(self) end end
    function Line:setScale(v)
        local size = v * 12
        if not self.size or (self.size - size):getLength() > 0.01 then self.size = size touch(self) end
    end
    function Line:setNoDraw(off) if self.off ~= off then self.off = off touch(self) end end
    function Line:remove() self.gone = true lines[self.id] = nil touch(self) end

    local function line(pos, ang, scale, col)
        repeat lineNo = lineNo % 65535 + 1 until not lines[lineNo]
        local l = setmetatable({id = lineNo, pos = pos, yaw = ang.y, size = scale * 12, col = col, off = false}, Line)
        lines[l.id] = l
        touch(l)
        return l
    end

    local function sendLines()
        if not next(changed) or net.getBytesLeft() < 3000 then return end
        local batch = {}
        for id, l in pairs(changed) do
            batch[#batch + 1] = l
            if #batch >= 40 then break end
        end
        net.start("zh_lines")
        net.writeUInt(#batch, 8)
        for _, l in ipairs(batch) do
            changed[l.id] = nil
            net.writeUInt(l.id, 16)
            local shown = not (l.gone or l.off)
            net.writeBool(shown)
            if shown then
                for _, v in ipairs({l.pos, l.size}) do
                    net.writeFloat(v.x) net.writeFloat(v.y) net.writeFloat(v.z)
                end
                net.writeFloat(l.yaw)
                net.writeUInt(l.col.r, 8) net.writeUInt(l.col.g, 8) net.writeUInt(l.col.b, 8) net.writeUInt(l.col.a, 8)
            end
        end
        net.send()
    end

    local function clampArea(p)
        if not area then return p end
        local m = math.min(size.len / 2 * UnitScale, (area.x2 - area.x1) / 2, (area.y2 - area.y1) / 2) -- keeps the model inside
        return Vector(math.clamp(p.x, area.x1 + m, area.x2 - m), math.clamp(p.y, area.y1 + m, area.y2 - m), p.z)
    end

    local function solid(e) return not (e and e:isValid() and e:isPlayer()) end

    local function ground(p)
        local tr = trace.line(p + Vector(0, 0, StepHeight + 8), p - Vector(0, 0, MaxDrop), solid)
        return tr.Hit and tr.HitPos.z or nil
    end

    -- the size being worked on. the path grid and every clearance below follow it
    local function setKind(name)
        sizeName, size = name, Sizes[name]
        if grid then grid.shut = grid.shuts[name] end
    end
    local function half() return size.hei / 2 * UnitScale end

    -- can a unit at pos drive toward dirx,diry? returns the ground height at the next spot, or nil
    local function terrain(pos, dirx, diry, travel)
        local bottom = pos.z - half()
        local lead = size.front * UnitScale
        local dir = Vector(dirx, diry, 0)
        local from = Vector(pos.x, pos.y, bottom + StepHeight)
        local wall = trace.line(from, from + dir * lead, solid)
        if wall.Hit and (wall.StartSolid or wall.HitNormal.z < MinSlope) then return nil end

        local front = from + dir * lead + Vector(0, 0, 16)
        local f = trace.line(front, front - Vector(0, 0, MaxDrop + StepHeight + 16), solid)
        if f.StartSolid or (f.Hit and f.HitNormal.z < MinSlope and f.HitPos.z > bottom + 2) then return nil end

        local nxt = Vector(pos.x, pos.y, bottom + StepHeight + 8) + dir * travel
        local g = trace.line(nxt, nxt - Vector(0, 0, MaxDrop + StepHeight + 8), solid)
        if not g.Hit or g.StartSolid then return nil end
        if g.HitPos.z - bottom > StepHeight then return nil end
        if g.HitNormal.z < MinSlope and g.HitPos.z > bottom + 1 then return nil end
        return g.HitPos.z
    end

    -- curtain hanging from the area lines down to the lowest ground under them
    local function curtain(set, x1, x2, y1, y2, z)
        local low = z - 40
        for i = 0, 8 do
            local x, y = x1 + (x2 - x1) * i / 8, y1 + (y2 - y1) * i / 8
            for _, p in ipairs({Vector(x, y1, z), Vector(x, y2, z), Vector(x1, y, z), Vector(x2, y, z)}) do
                local tr = trace.line(p, p - Vector(0, 0, 8000), solid)
                if tr.Hit and not tr.StartSolid then low = math.min(low, tr.HitPos.z) end
            end
        end
        local h, mid = z - low, (z + low) / 2
        local sides = {
            {Vector((x1 + x2) / 2, y1, mid), Vector(x2 - x1, 1, h)},
            {Vector((x1 + x2) / 2, y2, mid), Vector(x2 - x1, 1, h)},
            {Vector(x1, (y1 + y2) / 2, mid), Vector(1, y2 - y1, h)},
            {Vector(x2, (y1 + y2) / 2, mid), Vector(1, y2 - y1, h)},
        }
        for i = 1, 4 do
            local n = i + 4
            if not set[n] then set[n] = line(sides[i][1], Angle(), Vector(1, 1, 1) / 12, Color(255, 210, 60, WallAlpha)) end
            set[n]:setPos(sides[i][1])
            set[n]:setScale(sides[i][2] / 12)
            set[n]:setNoDraw(false)
        end
    end
    local function radius() return size.space * UnitScale end

    local function outline(set, a, b, col, walled)
        if not set[1] then
            for i = 1, 4 do set[i] = line(a, Angle(), Vector(1, 1, 1) / 12, col) end
        end
        local x1, x2 = math.min(a.x, b.x), math.max(a.x, b.x)
        local y1, y2 = math.min(a.y, b.y), math.max(a.y, b.y)
        local z = math.max(a.z, b.z) + 4
        local sides = {
            {Vector((x1 + x2) / 2, y1, z), Vector(x2 - x1, 3, 3)},
            {Vector((x1 + x2) / 2, y2, z), Vector(x2 - x1, 3, 3)},
            {Vector(x1, (y1 + y2) / 2, z), Vector(3, y2 - y1, 3)},
            {Vector(x2, (y1 + y2) / 2, z), Vector(3, y2 - y1, 3)},
        }
        for i = 1, 4 do
            set[i]:setPos(sides[i][1])
            set[i]:setScale(sides[i][2] / 12)
            set[i]:setNoDraw(false)
        end
        if walled and WallAlpha > 0 then curtain(set, x1, x2, y1, y2, z) end
    end

    ------------------------------------------------ obstacles and pathfinding grid
    local blocks = {}
    local blockMode, act = nil, nil -- act = the shape being placed or edited
    local fields = {}

    local function points(shape, a, b)
        local out = {}
        if shape == "square" then
            local x1, x2 = math.min(a.x, b.x), math.max(a.x, b.x)
            local y1, y2 = math.min(a.y, b.y), math.max(a.y, b.y)
            out = {{x1, y1}, {x2, y1}, {x2, y2}, {x1, y2}}
        else
            local r = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
            local n = shape == "circle" and 12 or 3
            local start = math.atan2(b.y - a.y, b.x - a.x)
            for i = 0, n - 1 do
                local t = start + i * 2 * math.pi / n
                out[#out + 1] = {a.x + math.cos(t) * r, a.y + math.sin(t) * r}
            end
        end
        return out
    end

    -- ground height under a wall point, so walls on slopes don't get buried
    local function floorAt(x, y, z)
        local tr = trace.line(Vector(x, y, z + 200), Vector(x, y, z - MaxDrop), solid)
        return tr.Hit and not tr.StartSolid and tr.HitPos.z or z
    end

    -- final = spawn each side fresh at its finished size, in case a resize never reached the client
    local function walls(set, pts, z, col, final)
        local top, bottom = z, z
        for i = 1, #pts do
            local p, q = pts[i], pts[i % #pts + 1]
            local dx, dy = q[1] - p[1], q[2] - p[2]
            local len = math.max(math.sqrt(dx * dx + dy * dy), 1)
            local mx, my = (p[1] + q[1]) / 2, (p[2] + q[2]) / 2
            local g1, g2, g3 = floorAt(p[1], p[2], z), floorAt(mx, my, z), floorAt(q[1], q[2], z)
            local lo, hi = math.min(g1, g2, g3, z), math.max(g1, g2, g3, z) + BlockHeight
            top, bottom = math.max(top, hi), math.min(bottom, lo)
            local pos, ang = Vector(mx, my, (lo + hi) / 2), Angle(0, math.deg(math.atan2(dy, dx)), 0)
            local scale = Vector(len, 4, hi - lo) / 12
            if set[i] then
                set[i]:setPos(pos)
                set[i]:setAngles(ang)
                set[i]:setScale(scale)
                set[i].col = col
                touch(set[i])
            else
                set[i] = line(pos, ang, scale, col)
            end
            set[i]:setNoDraw(false)
        end
        for i = #pts + 1, #set do set[i]:setNoDraw(true) end
        return bottom, top
    end


    local function segDist2(x, y, p, q)
        local dx, dy = q[1] - p[1], q[2] - p[2]
        local k = math.clamp(((x - p[1]) * dx + (y - p[2]) * dy) / math.max(dx * dx + dy * dy, 0.001), 0, 1)
        return (p[1] + dx * k - x) ^ 2 + (p[2] + dy * k - y) ^ 2
    end

    -- true if a point is inside a convex shape or within pad of its walls
    local function inShape(pts, x, y, pad)
        local inside = true
        for i = 1, #pts do
            local p, q = pts[i], pts[i % #pts + 1]
            if (x - p[1]) * (q[2] - p[2]) - (y - p[2]) * (q[1] - p[1]) > 0 then inside = false end
            if segDist2(x, y, p, q) < pad * pad then return true end
        end
        return inside
    end

    local function crosses(ax, ay, bx, by, p, q)
        local function side(x1, y1, x2, y2, x, y) return (x2 - x1) * (y - y1) - (y2 - y1) * (x - x1) end
        return side(ax, ay, bx, by, p[1], p[2]) * side(ax, ay, bx, by, q[1], q[2]) < 0
            and side(p[1], p[2], q[1], q[2], ax, ay) * side(p[1], p[2], q[1], q[2], bx, by) < 0
    end

    -- the two closest points between two shapes, taken from the middle when a whole stretch ties
    local function closest(a, b)
        local best, found = math.huge, {}
        local function scan(from, to, flip)
            for _, v in ipairs(from) do
                for i = 1, #to do
                    local p, q = to[i], to[i % #to + 1]
                    local dx, dy = q[1] - p[1], q[2] - p[2]
                    local k = math.clamp(((v[1] - p[1]) * dx + (v[2] - p[2]) * dy) / math.max(dx * dx + dy * dy, 0.001), 0, 1)
                    local ex, ey = p[1] + dx * k, p[2] + dy * k
                    local d = math.sqrt((ex - v[1]) ^ 2 + (ey - v[2]) ^ 2)
                    if d < best - 0.5 then best, found = d, {} end
                    if d < best + 0.5 then
                        best = math.min(best, d)
                        found[#found + 1] = flip and {ex, ey, v[1], v[2]} or {v[1], v[2], ex, ey}
                    end
                end
            end
        end
        scan(a, b, false)
        scan(b, a, true)
        local out = {0, 0, 0, 0}
        for _, f in ipairs(found) do
            for i = 1, 4 do out[i] = out[i] + f[i] / #found end
        end
        return best, out
    end

    -- hard rule for movement: never cross a block's side, and never get closer once inside its margin
    local function canMove(ax, ay, bx, by)
        local pad = size.path * UnitScale * 0.46
        for _, blk in ipairs(blocks) do
            local box = blk.box
            if math.max(ax, bx) >= box[1] - pad and math.min(ax, bx) <= box[3] + pad
                and math.max(ay, by) >= box[2] - pad and math.min(ay, by) <= box[4] + pad then
                local pts = blk.pts
                local startIn = inShape(pts, ax, ay, 0)
                local da, db = math.huge, math.huge
                for i = 1, #pts do
                    local p, q = pts[i], pts[i % #pts + 1]
                    if not startIn and crosses(ax, ay, bx, by, p, q) then return false end
                    da, db = math.min(da, segDist2(ax, ay, p, q)), math.min(db, segDist2(bx, by, p, q))
                end
                if startIn then
                    -- only allowed to head back out
                    if inShape(pts, bx, by, 0) and db > da + 0.01 then return false end
                elseif inShape(pts, bx, by, 0) or (db < pad * pad and db < da - 0.01) then
                    return false
                end
            end
        end
        return true
    end

    local function cellOf(x, y)
        local c = math.clamp(math.floor((x - area.x1) / grid.size), 0, grid.w - 1)
        local r = math.clamp(math.floor((y - area.y1) / grid.size), 0, grid.h - 1)
        return r * grid.w + c
    end

    local function center(i)
        return area.x1 + (i % grid.w + 0.5) * grid.size, area.y1 + (math.floor(i / grid.w) + 0.5) * grid.size
    end

    local function buildGrid()
        fields = {}
        for _, u in ipairs(units) do u.field, u.active, u.route, u.crowded = nil, nil, nil, nil end
        if not area then grid = nil return end
        local w, d = area.x2 - area.x1, area.y2 - area.y1
        local cell = math.max(GridCell, math.sqrt(w * d / 40000)) -- at most about 40000 cells
        grid = {size = cell, w = math.max(1, math.ceil(w / cell)), h = math.max(1, math.ceil(d / cell)), shuts = {}}
        local made = {}
        for name, kind in pairs(Sizes) do
        if made[kind.path] then
            grid.shuts[name] = made[kind.path]
        else
        local pad, shut = kind.path * UnitScale / 2, {}
        grid.shuts[name], made[kind.path] = shut, shut
        for _, b in ipairs(blocks) do
            local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
            for _, p in ipairs(b.pts) do
                x1, y1 = math.min(x1, p[1]), math.min(y1, p[2])
                x2, y2 = math.max(x2, p[1]), math.max(y2, p[2])
            end
            b.box = {x1, y1, x2, y2}
            local first, last = cellOf(x1 - pad, y1 - pad), cellOf(x2 + pad, y2 + pad)
            for r = math.floor(first / grid.w), math.floor(last / grid.w) do
                for c = first % grid.w, last % grid.w do
                    local i = r * grid.w + c
                    local x, y = center(i)
                    if inShape(b.pts, x, y, pad) then shut[i] = true end
                end
            end
        end
        -- the area edge is a wall too
        for i = 0, grid.w * grid.h - 1 do
            local x, y = center(i)
            if x < area.x1 + pad or x > area.x2 - pad or y < area.y1 + pad or y > area.y2 - pad then shut[i] = true end
        end
        end
        end
        grid.shut = grid.shuts[sizeName]
    end

    local function shutAt(x, y) return grid and grid.shut[cellOf(x, y)] end

    -- exact test for where a unit really is, independent of the grid
    local function hit(x, y)
        local pad = size.path * UnitScale * 0.46
        if #blocks > 0 and (x < area.x1 + pad or x > area.x2 - pad or y < area.y1 + pad or y > area.y2 - pad) then return true end
        for _, blk in ipairs(blocks) do
            local box = blk.box
            if x >= box[1] - pad and x <= box[3] + pad and y >= box[2] - pad and y <= box[4] + pad
                and inShape(blk.pts, x, y, pad) then return true end
        end
        return false
    end

    local function lineClear(ax, ay, bx, by)
        if not grid then return true end
        local pad = size.path * UnitScale * 0.46
        local a, b = {ax, ay}, {bx, by}
        for _, blk in ipairs(blocks) do
            local box = blk.box
            if math.max(ax, bx) >= box[1] - pad and math.min(ax, bx) <= box[3] + pad
                and math.max(ay, by) >= box[2] - pad and math.min(ay, by) <= box[4] + pad then
                if inShape(blk.pts, bx, by, pad) then return false end
                local pts = blk.pts
                for i = 1, #pts do
                    local p, q = pts[i], pts[i % #pts + 1]
                    if crosses(ax, ay, bx, by, p, q) or segDist2(p[1], p[2], a, b) < pad * pad then return false end
                end
            end
        end
        return true
    end

    local function nearestOpen(x, y)
        if not hit(x, y) then return x, y end
        local start = cellOf(x, y)
        local sc, sr = start % grid.w, math.floor(start / grid.w)
        for ring = 1, math.max(grid.w, grid.h) do
            local best, bx, by = math.huge, nil, nil
            for r = math.max(sr - ring, 0), math.min(sr + ring, grid.h - 1) do
                for c = math.max(sc - ring, 0), math.min(sc + ring, grid.w - 1) do
                    local i = r * grid.w + c
                    if not grid.shut[i] then
                        local cx, cy = center(i)
                        local d = (cx - x) ^ 2 + (cy - y) ^ 2
                        if d < best then best, bx, by = d, cx, cy end
                    end
                end
            end
            if bx then return bx, by end
        end
        return x, y
    end

    -- one flow field per order, shared by the whole group. cost = distance from every cell to the target
    local function push(h, cost, cell)
        h[#h + 1] = {cost, cell}
        local i = #h
        while i > 1 do
            local p = math.floor(i / 2)
            if h[p][1] <= h[i][1] then break end
            h[p], h[i] = h[i], h[p]
            i = p
        end
    end

    local function pop(h)
        local top, last = h[1], table.remove(h)
        if #h > 0 then
            h[1] = last
            local i = 1
            while true do
                local l, m = i * 2, i
                if h[l] and h[l][1] < h[m][1] then m = l end
                if h[l + 1] and h[l + 1][1] < h[m][1] then m = l + 1 end
                if m == i then break end
                h[m], h[i] = h[i], h[m]
                i = m
            end
        end
        return top[1], top[2]
    end

    local NEIGHBOURS = {{1, 0, 1}, {-1, 0, 1}, {0, 1, 1}, {0, -1, 1}, {1, 1, 1.414}, {1, -1, 1.414}, {-1, 1, 1.414}, {-1, -1, 1.414}}

    local function open(c, r)
        return c >= 0 and r >= 0 and c < grid.w and r < grid.h and not grid.shut[r * grid.w + c]
    end

    local function growField(f, limit)
        local n = 0
        setKind(f.kind)
        while f.heap[1] and n < limit do
            local cost, i = pop(f.heap)
            n = n + 1
            if cost <= f.cost[i] then
                local c, r = i % grid.w, math.floor(i / grid.w)
                for _, d in ipairs(NEIGHBOURS) do
                    local nc, nr = c + d[1], r + d[2]
                    if open(nc, nr) and (d[3] == 1 or (open(c, nr) and open(nc, r))) then
                        local j = nr * grid.w + nc
                        local v = cost + d[3] * (1 + (f.crowd and f.crowd[j] or 0))
                        if not f.cost[j] or v < f.cost[j] then
                            f.cost[j] = v
                            push(f.heap, v, j)
                        end
                    end
                end
            end
        end
        if not f.heap[1] then f.done = true end
    end

    local function newField(x, y)
        local i = cellOf(x, y)
        local f = {kind = sizeName, x = x, y = y, cost = {[i] = 0}, heap = {{0, i}}, done = false}
        fields[#fields + 1] = f
        return f
    end

    -- would a straight shortcut plough back through a queue? (the one it is already in doesn't count)
    local function throughCrowd(crowd, ax, ay, bx, by)
        local dx, dy = bx - ax, by - ay
        local len = math.sqrt(dx * dx + dy * dy)
        local at = radius() * 3
        while at < len do
            if crowd[cellOf(ax + dx * at / len, ay + dy * at / len)] then return true end
            at = at + grid.size
        end
        return false
    end

    -- where units are waiting or parked, as extra cost per cell
    local density, densityAt, densityGrid = {}, 0, nil
    local function crowdMap(t)
        if t < densityAt and densityGrid == grid then return density end
        density, densityAt, densityGrid = {}, t + 1, grid
        local count = {}
        for _, u in ipairs(units) do
            local parked = not u.goal
            if not AIR[u.kind] and (parked or (u.vspd or 0) < speedOf(u.kind) * 0.4) then
                local weight = (parked and ParkedWeight or 1) * (INFANTRY[u.kind] and 0.25 or 1)
                local p = u.body:getPos()
                local r = math.ceil(Sizes[u.kind].space * UnitScale * 1.2 / grid.size)
                local i = cellOf(p.x, p.y)
                local c, row = i % grid.w, math.floor(i / grid.w)
                for y = math.max(row - r, 0), math.min(row + r, grid.h - 1) do
                    for x = math.max(c - r, 0), math.min(c + r, grid.w - 1) do
                        local j = y * grid.w + x
                        count[j] = (count[j] or 0) + weight
                    end
                end
            end
        end
        for j, n in pairs(count) do if n >= 0.5 then density[j] = math.min(n, 5) * CrowdCost end end
        return density
    end

    -- crowd-aware routes, shared by units of one size heading to the same place
    local detours = {}
    local function detour(u, t)
        local x, y = u.field and u.field.x or u.goal.x, u.field and u.field.y or u.goal.y
        local key = u.kind .. math.floor(x / 200) .. "," .. math.floor(y / 200)
        local d = detours[key]
        if not d or d.grid ~= grid then d = {grid = grid, at = 0} detours[key] = d end
        if d.pending and d.pending.done then d.field, d.pending = d.pending, nil end
        if not d.pending and t >= d.at then
            d.at = t + 2
            d.pending = newField(x, y)
            d.pending.crowd = crowdMap(t)
        end
        return d.field or d.pending
    end

    -- furthest cell down the field that can be driven to in a straight line
    local function waypoint(f, x, y)
        local i = cellOf(x, y)
        if not f.cost[i] then
            -- standing in a cell too close to a wall: start from the best open one beside it
            local c, r, best = i % grid.w, math.floor(i / grid.w), math.huge
            for _, d in ipairs(NEIGHBOURS) do
                local j = (r + d[2]) * grid.w + c + d[1]
                if open(c + d[1], r + d[2]) and f.cost[j] and f.cost[j] < best then best, i = f.cost[j], j end
            end
            if not f.cost[i] then return nil end
        end
        local wx, wy = nil, nil
        for step = 1, 30 do
            local c, r = i % grid.w, math.floor(i / grid.w)
            local best, nextCell = f.cost[i], nil
            for _, d in ipairs(NEIGHBOURS) do
                local nc, nr = c + d[1], r + d[2]
                if open(nc, nr) then
                    local v = f.cost[nr * grid.w + nc]
                    if v and v < best then best, nextCell = v, nr * grid.w + nc end
                end
            end
            if not nextCell then break end
            i = nextCell
            if not wx or step % 2 == 0 then
                local cx, cy = center(i)
                if wx and (not lineClear(x, y, cx, cy) or (f.crowd and throughCrowd(f.crowd, x, y, cx, cy))) then break end
                wx, wy = cx, cy
            end
        end
        return wx, wy
    end

    ------------------------------------------------ neighbours
    local buckets, bucketSize = {}, 120
    local function rebuildBuckets()
        buckets, bucketSize = {}, 140 * UnitScale
        for _, u in ipairs(units) do
            local p = u.body:getPos()
            u.x, u.y = p.x, p.y
            if not AIR[u.kind] then
                local k = math.floor(p.x / bucketSize) * 100000 + math.floor(p.y / bucketSize)
                buckets[k] = buckets[k] or {}
                table.insert(buckets[k], u)
            end
        end
    end

    local function near(u, x, y)
        local out, cx, cy = {}, math.floor(x / bucketSize), math.floor(y / bucketSize)
        for i = cx - 1, cx + 1 do
            for j = cy - 1, cy + 1 do
                for _, o in ipairs(buckets[i * 100000 + j] or {}) do
                    if o ~= u then out[#out + 1] = o end
                end
            end
        end
        return out
    end

    local news = {} -- units the players haven't been told about yet
    local X = {} -- aircraft, add-ons and passengers, set further down

    -- how far a unit sticks out toward nx,ny (a unit vector), treating it as an oval
    local function extent(u, nx, ny)
        local k, y = Sizes[u.kind], math.rad(u.yaw)
        local c, d = (nx * math.cos(y) + ny * math.sin(y)) / k.len, (ny * math.cos(y) - nx * math.sin(y)) / k.wid
        return UnitScale / (2 * math.max(math.sqrt(c * c + d * d), 0.0001))
    end
    -- closest two units should be when one is at dx,dy from the other
    local function apartFor(u, o, dx, dy)
        local d = math.max(math.sqrt(dx * dx + dy * dy), 0.01)
        local gap = extent(u, dx / d, dy / d) + extent(o, dx / d, dy / d) + GroupGap * 0.5 * UnitScale
        if INFANTRY[u.kind] ~= INFANTRY[o.kind] then gap = gap * InfantryOverlap end
        return gap
    end

    local function tintOf(team) return team == 2 and Team2Tint or TeamColor end
    local function makeUnit(p, name, team)
        team = team or 1
        setKind(name)
        -- one hologram per moving part. each player's game swaps the cubes for models
        local body = holo(p + Vector(0, 0, half()), Vector(12, 12, 12), tintOf(team))
        local top, gun
        local mount, m = MOUNT[name], ModelScale * UnitScale
        if mount then
            local at = body:getPos() + Vector(mount.top[1] * m, mount.top[2] * m, mount.top[3] * m - half())
            top = holo(at, Vector(12, 12, 12), tintOf(team), body)
            if mount.gun then
                gun = holo(at + Vector(mount.gun[1], mount.gun[2], mount.gun[3]) * m, Vector(12, 12, 12), tintOf(team), body)
            end
            if name == "nuke" then top:setNoDraw(true) gun:setNoDraw(true) end
        end
        local u = {body = body, top = top, gun = gun, team = team, kind = name, yaw = 0, tyaw = 0, rel = 0, dep = 0, stage = 0, cool = 0, last = 0, next = 0, x = p.x, y = p.y,
            speed = 1 + (math.random() * 2 - 1) * SpeedJitter, bias = math.random() < 0.5 and 1 or -1}
        news[#news + 1] = u
        if AIR[name] then
            u.z = p.z + half() + FlyHeight * UnitScale
            u.body:setPos(Vector(p.x, p.y, u.z))
            u.home = Vector(p.x, p.y, u.z)
        end
        if X.make then X.make(u) end
        return u
    end

    local function spawnUnit(p, name, team)
        units[#units + 1] = makeUnit(p, name, team)
    end

    local KINDNO = {}
    for i, name in ipairs(KINDS) do KINDNO[name] = i end
    local function sendUnits(list, target)
        net.start("zh_units")
        net.writeUInt(#list, 8)
        for _, u in ipairs(list) do
            net.writeUInt(u.body:entIndex(), 16)
            net.writeUInt(u.top and u.top:entIndex() or 0, 16)
            net.writeUInt(u.gun and u.gun:entIndex() or 0, 16)
            net.writeUInt(KINDNO[u.kind], 5)
            net.writeUInt(u.team, 2)
        end
        net.send(target)
    end
    hook.add("think", "zh_news", function()
        if news[1] and net.getBytesLeft() > 500 then
            sendUnits(news)
            news = {}
        end
    end)

    local function paint(u)
        local c = u.sel and SelectColor or tintOf(u.team)
        u.body:setColor(c)
        if u.top then u.top:setColor(c) end
        if u.gun then u.gun:setColor(c) end
        if u.gun2 then u.gun2:setColor(c) end
    end

    local function stop(u)
        u.goal, u.steer, u.field, u.nudge, u.point, u.via = nil, nil, nil, nil, nil, nil
        u.crowded, u.waitFrom, u.roundAt, u.active, u.vspd = nil, nil, nil, nil, 0
        u.body:setVel(Vector())
    end

    local function clearWay(pos, yaw, len)
        local r = math.rad(yaw)
        local cx, cy = math.cos(r), math.sin(r)
        local eye = Vector(pos.x, pos.y, pos.z - half() + StepHeight)
        local to = eye + Vector(cx, cy, 0) * len
        if area and (to.x < area.x1 or to.x > area.x2 or to.y < area.y1 or to.y > area.y2) then return false end
        local tr = trace.line(eye, to, solid)
        if tr.Hit and (tr.StartSolid or tr.HitNormal.z < MinSlope) then return false end
        return terrain(pos, cx, cy, math.min(len, 16)) ~= nil
    end

    local function go(u, x, y, delay)
        u.goal = Vector(x, y, u.body:getPos().z)
        u.steer, u.field, u.nudge, u.via = nil, nil, nil, nil
        u.sx, u.sy, u.vx, u.vy = nil, nil, nil, nil
        u.crowded, u.waitFrom, u.roundAt, u.active, u.vspd = nil, nil, nil, nil, nil
        if (u.dep or 0) > 0 then delay = delay + WEAPON.nuke.deploy * u.dep + 0.3 end
        u.last, u.next = timer.curtime(), timer.curtime() + delay
        u.best, u.bestPath, u.bestAt, u.tries, u.terrainAt = math.huge, math.huge, timer.curtime() + delay, 0, nil
    end

    -- ask a parked unit to make room for one heading along fx,fy
    local function shift(o, u, fx, fy, t)
        if (o.dep or 0) > 0 then return false end
        local yields = INFANTRY[o.kind] and not INFANTRY[u.kind] -- foot soldiers get out of a vehicle's way no matter what
        setKind(o.kind)
        local R = radius()
        local side = (fx * (o.y - u.y) - fy * (o.x - u.x)) >= 0 and 1 or -1
        local sx, sy = -fy * side, fx * side
        local step = R * ShiftDistance
        if yields then step = math.max(step, (Sizes[u.kind].wid / 2 + 14) * 1.2 * UnitScale) end
        local done = false
        -- sideways first, then the other side, then forward out of the way
        for _, d in ipairs({{sx, sy}, {-sx, -sy}, {(fx + sx) * 0.7, (fy + sy) * 0.7}, {(fx - sx) * 0.7, (fy - sy) * 0.7}, {fx, fy}, {(sx - fx) * 0.7, (sy - fy) * 0.7}}) do
            local x, y = o.x + d[1] * step, o.y + d[2] * step
            local p = clampArea(Vector(x, y, 0))
            if math.abs(p.x - x) < 1 and math.abs(p.y - y) < 1 and not hit(x, y) and canMove(o.x, o.y, x, y) then
                local free = true
                for _, n in ipairs(near(o, x, y)) do
                    local gap = apartFor(o, n, n.x - x, n.y - y)
                    if n ~= u and not (yields and INFANTRY[n.kind]) and (n.x - x) ^ 2 + (n.y - y) ^ 2 < gap * gap then free = false break end
                end
                if free then
                    go(o, x, y, 0)
                    o.nudge = true
                    done = true
                    break
                end
            end
        end
        o.nudgeAt = t + (done and 1 or 0.4)
        setKind(u.kind)
        return done
    end

    local function think(u, t)
        local dt = math.min(t - u.last, 0.5)
        u.last, u.next = t, t + ThinkRate
        setKind(u.kind)
        local pos = u.body:getPos()
        u.x, u.y = pos.x, pos.y
        local dx, dy = u.goal.x - pos.x, u.goal.y - pos.y
        local dist = math.sqrt(dx * dx + dy * dy)
        local R = radius()
        local mine = R
        local function finish(why)
            stop(u)
            dbg("nav", "unit " .. u.id .. " " .. why, "arr" .. u.id)
        end
        if dist < math.min(8, size.len * 0.3 * UnitScale) then finish("arrived") return end

        -- where to head: straight at the slot if nothing is in the way, else down the group's flow field
        if u.via then
            local vx, vy = u.via.x - pos.x, u.via.y - pos.y
            if vx * vx + vy * vy < u.gather * u.gather then
                -- close to the clicked point, now head for its own place
                u.via, u.field, u.best, u.bestPath, u.bestAt = nil, nil, math.huge, math.huge, t
            end
        end
        local tx, ty = u.goal.x, u.goal.y
        if u.via then tx, ty = u.via.x, u.via.y end
        u.active = nil
        local wx2, wy2
        if u.crowded and grid and not hit(pos.x, pos.y) then
            local f = detour(u, t)
            wx2, wy2 = waypoint(f, pos.x, pos.y)
            if wx2 then u.active = f end
        end
        if wx2 then
            tx, ty = wx2, wy2
        elseif grid and hit(pos.x, pos.y) then
            tx, ty = nearestOpen(pos.x, pos.y)
        elseif not lineClear(pos.x, pos.y, tx, ty) then
            u.field = u.field or newField(tx, ty)
            u.active = u.field
            local wx, wy = waypoint(u.field, pos.x, pos.y)
            if not wx then
                u.body:setVel(Vector())
                if u.field.done then finish("has no route there") end
                u.bestAt = t
                return
            end
            tx, ty = wx, wy
        end
        u.point = Vector(tx, ty, pos.z)

        -- progress is distance to the spot, or distance along the route when going round blocks
        if dist < u.best - 10 then u.best, u.bestAt = dist, t end
        local path = u.field and u.field.cost[cellOf(pos.x, pos.y)]
        if path and path * grid.size < u.bestPath - 10 then u.bestPath, u.bestAt = path * grid.size, t end
        if t - u.bestAt > 2 and dist < math.max(size.len, 24) * 2 * UnitScale then finish("stopped near its spot") return end
        -- queueing behind other units gets much longer than pushing against a wall or slope
        local limit = t - (u.terrainAt or -10) < 3 and StuckTime or StuckTime * 10
        if t - u.bestAt > limit then finish("can't reach its spot, holding here") return end
        if t - u.bestAt > 2 and u.tries == 0 then
            u.bias, u.tries = -u.bias, 1
            dbg("nav", "unit " .. u.id .. " not getting closer, swerving the other way", "stk" .. u.id)
        elseif t - u.bestAt < 2 then
            u.tries = 0
        end

        local len = math.max(math.sqrt((tx - pos.x) ^ 2 + (ty - pos.y) ^ 2), 0.01)
        local fx, fy = (tx - pos.x) / len, (ty - pos.y) / len
        local ax, ay = fx, fy
        local others = near(u, pos.x, pos.y)
        -- two units jammed in a doorway would wait on each other forever, so let one slip past
        local squeeze = #blocks > 0 and t - u.bestAt > 4
        for _, o in ipairs(others) do
            local ox, oy = o.x - pos.x, o.y - pos.y
            local d = math.max(math.sqrt(ox * ox + oy * oy), 0.01)
            local R = apartFor(u, o, ox, oy) / 1.8
            local ahead0 = (ox * fx + oy * fy) / d
            if INFANTRY[o.kind] and not INFANTRY[u.kind] then
                -- a vehicle doesn't steer or wait for infantry, they move for it
                if not o.goal and ahead0 > 0 and d < R * 4 and t > (o.nudgeAt or 0) then shift(o, u, fx, fy, t) end
            elseif d < R * 3 then
                local ahead = (ox * fx + oy * fy) / d
                if d < R * 2.4 and not squeeze and o.goal and dist > R * 5 then
                    local k = AvoidStrength * (R * 2.4 - d) / (R * 2.4)
                    ax, ay = ax - ox / d * k, ay - oy / d * k
                end
                if INFANTRY[u.kind] and not INFANTRY[o.kind] and o.goal then
                    -- step sideways out of an oncoming vehicle's path
                    local hx, hy = math.cos(math.rad(o.yaw)), math.sin(math.rad(o.yaw))
                    if -(ox * hx + oy * hy) > 0 then
                        local side = (hx * -oy - hy * -ox) >= 0 and 1 or -1
                        ax, ay = ax - hy * side * 2, ay + hx * side * 2
                    end
                end
                if ahead > 0.5 and dist > R * 2 and not (o.goal and math.abs((o.yaw - u.yaw + 180) % 360 - 180) < 50) then
                    local cross = fx * oy - fy * ox
                    local side = math.abs(cross) < R * 0.3 and u.bias or (cross > 0 and -1 or 1)
                    ax, ay = ax - fy * side * SideStep, ay + fx * side * SideStep
                end
                -- parked units in the path make room
                if not o.goal and ahead > 0.2 and d < R * 2.8 and t > (o.nudgeAt or 0) and dist > R * 2 then
                    shift(o, u, fx, fy, t)
                elseif not o.goal and dist < R * 2.5 and (o.x - u.goal.x) ^ 2 + (o.y - u.goal.y) ^ 2 < (R * 1.5) ^ 2 then
                    finish("found its spot taken, stopping beside it")
                    return
                end
            end
        end

        if grid and #blocks > 0 then
            local n = math.max(math.sqrt(ax * ax + ay * ay), 0.01)
            if not lineClear(pos.x, pos.y, pos.x + ax / n * 40, pos.y + ay / n * 40) then ax, ay = fx, fy end
        end
        if not u.crowded and grid and CrowdCost > 0 and #blocks > 0 then
            local waiting = 0
            if (u.vspd or speedOf(u.kind)) < speedOf(u.kind) * 0.4 then
                for _, o in ipairs(others) do
                    local ox, oy = o.x - pos.x, o.y - pos.y
                    if not (INFANTRY[o.kind] and not INFANTRY[u.kind]) and ox * ox + oy * oy < (R * 4) ^ 2 and ox * fx + oy * fy > 0 and (not o.goal or (o.vspd or 0) < speedOf(o.kind) * 0.4) then
                        waiting = waiting + 1
                    end
                end
            end
            if waiting < 2 then
                u.waitFrom = nil
            else
                u.waitFrom = u.waitFrom or t
                if t - u.waitFrom > CrowdPatience and dist > R * 8 then
                    u.crowded, u.best, u.bestPath, u.bestAt = true, math.huge, math.huge, t
                    dbg("nav", "unit " .. u.id .. " stuck in a queue, looking for another way", "que" .. u.id)
                end
            end
        end
        -- driving freely along a longer way round is still progress
        if u.crowded and (u.vspd or 0) > speedOf(u.kind) * 0.6 and t - u.bestAt < StuckTime then u.roundAt = u.roundAt or t end
        if u.roundAt and t - u.roundAt < 12 and (u.vspd or 0) > speedOf(u.kind) * 0.6 then u.bestAt = t end

        -- ease into new directions instead of snapping to them
        local al = math.max(math.sqrt(ax * ax + ay * ay), 0.01)
        ax, ay = ax / al, ay / al
        if u.sx then ax, ay = u.sx + (ax - u.sx) * Smoothing, u.sy + (ay - u.sy) * Smoothing end
        u.sx, u.sy = ax, ay
        local heading = math.deg(math.atan2(ay, ax))
        local look = math.min(dist, 45 * UnitScale + speedOf(u.kind) * 0.3)
        if u.steer and t < u.steerUntil then
            heading = u.steer
        elseif not clearWay(pos, heading, look) then
            u.steer, u.terrainAt = nil, t
            for _, off in ipairs({45, -45, 90, -90, 135, -135}) do
                if clearWay(pos, heading + off, look) then
                    u.steer, u.steerUntil = heading + off, t + 0.6
                    break
                end
            end
            if not u.steer then
                u.body:setVel(Vector())
                dbg("nav", "unit " .. u.id .. " boxed in", "box" .. u.id)
                return
            end
            heading = u.steer
        end

        local diff = (heading - u.yaw + 180) % 360 - 180
        local reverse = u.nudge and math.abs(diff) > 100
        if reverse then diff = diff % 360 - 180 end
        u.yaw = u.yaw + math.clamp(diff, -size.turn * dt, size.turn * dt)
        local spd = math.clamp((110 - math.abs(diff)) / 70, 0, 1) * math.min(speedOf(u.kind) * u.speed, dist / math.max(ThinkRate, dt))
        local r = math.rad(u.yaw)
        if reverse then spd = -spd end
        local vx, vy = math.cos(r) * spd, math.sin(r) * spd
        -- turn on the spot rather than swinging into a block
        if math.abs(diff) > 15 and hit(pos.x + vx * 0.2, pos.y + vy * 0.2) and not hit(pos.x, pos.y) then vx, vy = 0, 0 end
        local bx, by = vx, vy

        -- never drive further into a neighbour or a block
        for _, o in ipairs(others) do
            local ox, oy = pos.x - o.x, pos.y - o.y
            local d = math.max(math.sqrt(ox * ox + oy * oy), 0.01)
            local R = apartFor(u, o, ox, oy) / 1.8
            if d < R * 1.8 and not squeeze and not (INFANTRY[o.kind] and not INFANTRY[u.kind]) then
                local into = (vx * ox + vy * oy) / d
                if into < 0 then vx, vy = vx - ox / d * into, vy - oy / d * into end
                local apart = R * 1.8 - d
                vx, vy = vx + ox / d * apart, vy + oy / d * apart
            end
        end
        if u.vx then
            -- blend from the last velocity so pushes from neighbours don't jolt it
            local k = math.min(Smoothing * 1.5, 1)
            vx, vy = u.vx + (vx - u.vx) * k, u.vy + (vy - u.vy) * k
        end
        local reach = ThinkRate * 1.5
        local function ok(mx, my) return canMove(pos.x, pos.y, pos.x + mx * reach, pos.y + my * reach) end
        if not ok(vx, vy) then
            -- neighbours shoved it at a wall: try its own line, then sliding along either axis
            if ok(bx, by) then vx, vy = bx, by
            elseif ok(vx, 0) then vy = 0
            elseif ok(0, vy) then vx = 0
            else vx, vy = 0, 0 end
        end
        u.stopAt = t + reach

        local vel = Vector(vx, vy, 0)
        local speed = math.sqrt(vx * vx + vy * vy)
        if speed > 1 then
            local g = terrain(pos, vx / speed, vy / speed, speed * ThinkRate)
            if g then
                vel.z = (g + half() - pos.z) / ThinkRate
            else
                vel, u.steer, u.terrainAt = Vector(), nil, t
                dbg("nav", "unit " .. u.id .. " blocked by terrain", "gnd" .. u.id)
            end
        end
        u.vspd = math.sqrt(vel.x * vel.x + vel.y * vel.y)
        u.vx, u.vy = vel.x, vel.y
        u.body:setVel(vel)
        u.body:setAngles(Angle(0, u.yaw, 0))

    end

    local function route(u)
        setKind(u.kind)
        local p = u.body:getPos()
        local out = {{p.x, p.y}}
        local field = u.active
        if field then
            local i, ax, ay, lx, ly = cellOf(p.x, p.y), p.x, p.y, nil, nil
            for step = 1, 1500 do
                local c, r = i % grid.w, math.floor(i / grid.w)
                local best, nxt = field.cost[i], nil
                if not best or best == 0 or #out >= PathPoints - 1 then break end
                for _, d in ipairs(NEIGHBOURS) do
                    local nc, nr = c + d[1], r + d[2]
                    if open(nc, nr) then
                        local v = field.cost[nr * grid.w + nc]
                        if v and v < best then best, nxt = v, nr * grid.w + nc end
                    end
                end
                if not nxt then break end
                i = nxt
                if step % 4 == 0 then
                    local x, y = center(i)
                    if lx and not lineClear(ax, ay, x, y) then
                        out[#out + 1] = {lx, ly}
                        ax, ay = lx, ly
                    end
                    lx, ly = x, y
                end
            end
        end
        if u.via and not field then out[#out + 1] = {u.via.x, u.via.y} end
        out[#out + 1] = {u.goal.x, u.goal.y}
        return out
    end

    local function selected()
        local out = {}
        for _, u in ipairs(units) do if u.sel then out[#out + 1] = u end end
        return out
    end

    local function select(a, b, add, still)
        local n = 0
        -- a click: the mouse barely moved. high in the sky the point under it jumps about, so the view counts too
        local single, best = still or (a - b):getLength() < 40, PickRadius * UnitScale
        local pick, flyer, near = nil, nil, 1
        local eye, dir = owner():getShootPos(), owner():getAimVector()
        for _, u in ipairs(units) do
            local p = u.body:getPos()
            if not add then u.sel = false end
            if X.unseen and X.unseen[u] then
                u.sel = false
            elseif single and AIR[u.kind] then
                -- either near it on the map at any height, or aimed close to it. 1 is the edge of both
                local flat = Vector(p.x - b.x, p.y - b.y, 0):getLength() / (AirPickRadius * UnitScale)
                local o = p - eye
                local along = (o.x * dir.x + o.y * dir.y + o.z * dir.z) / math.max(o:getLength(), 1)
                local off = math.deg(math.acos(math.clamp(along, -1, 1))) / AirPickAngle
                local score = math.min(flat, off)
                if score < near then near, flyer = score, u end
            elseif single then
                local d = Vector(p.x - b.x, p.y - b.y, 0):getLength()
                if d < best then best, pick = d, u end
            elseif p.x >= math.min(a.x, b.x) and p.x <= math.max(a.x, b.x) and p.y >= math.min(a.y, b.y) and p.y <= math.max(a.y, b.y) then
                u.sel = true
            end
        end
        pick = pick or flyer -- a ground unit clicked right on still wins
        if pick then pick.sel = true end
        for _, u in ipairs(units) do paint(u) if u.sel then n = n + 1 end end
        dbg("state", n .. " selected")
    end

    local faceAt = 0
    hook.add("think", "zh_face", function()
        local t = timer.curtime()
        if t < faceAt then return end
        local dt = ThinkRate
        faceAt = t + dt
        for _, u in ipairs(units) do
            local diff = u.face and not u.goal and (u.face - u.yaw + 180) % 360 - 180 or 0
            if math.abs(diff) > 0.5 then
                local turn = Sizes[u.kind].turn * dt
                u.yaw = u.yaw + math.clamp(diff, -turn, turn)
                u.body:setAngles(Angle(0, u.yaw, 0))
            end
        end
    end)

    -- like Zero Hour: the group drives at the clicked point, then each unit takes the free spot nearest to it
    local function order(p)
        local sel, flyers = {}, {}
        for _, u in ipairs(selected()) do
            X.backOff(u)
            u.board = nil
            if AIR[u.kind] then flyers[#flyers + 1] = u else sel[#sel + 1] = u end
        end
        if flyers[1] then X.fly(flyers, p) end
        if #sel == 0 then return end
        if not grid then buildGrid() end
        local ax, ay = 0, 0
        for _, u in ipairs(sel) do local q = u.body:getPos() ax, ay = ax + q.x, ay + q.y end
        ax, ay = p.x - ax / #sel, p.y - ay / #sel
        local len = math.sqrt(ax * ax + ay * ay)
        if len < 1 then ax, ay = 1, 0 else ax, ay = ax / len, ay / len end

        local taken, shared, reach = {}, {}, 0
        -- big vehicles claim room first, the small stuff fills in around them
        for _, u in ipairs(sel) do
            u.parting = u.atk or u.parting
            u.atk, u.chase = nil, nil
        end
        for _, name in ipairs({"overlord", "nuke", "dozer", "humvee", "outpost", "truck", "inferno", "ecm", "dragon", "tank", "gattling", "rocket", "hacker", "lotus", "infantry"}) do
            local group = {}
            for _, u in ipairs(sel) do
                if u.kind == name then
                    local q = u.body:getPos()
                    group[#group + 1] = {u = u, along = q.x * ax + q.y * ay, side = q.y * ax - q.x * ay}
                end
            end
            if #group > 0 then
                setKind(name)
                local goal = clampArea(p)
                local px, py = nearestOpen(goal.x, goal.y)
                local l, w, gap = size.len * UnitScale, size.wid * UnitScale, GroupGap * UnitScale
                -- possible places in rows facing the way of travel, nearest first
                local cand = {}
                for i = -8, 8 do
                    for j = -10, 10 do
                        local a, c = i * (l + gap), j * (w + gap)
                        cand[#cand + 1] = {a = a, c = c, d = a * a + c * c}
                    end
                end
                table.sort(cand, function(m, n) return m.d < n.d end)
                local spots, at = {}, 1
                while #spots < #group and at <= #cand do
                    local k = cand[at]
                    at = at + 1
                    local x, y = px + ax * k.a - ay * k.c, py + ay * k.a + ax * k.c
                    local c = clampArea(Vector(x, y, goal.z))
                    local free = math.abs(c.x - x) < 1 and math.abs(c.y - y) < 1 and not hit(x, y) and lineClear(px, py, x, y)
                    if free then
                        for _, t in ipairs(taken) do
                            local dx, dy = x - t.x, y - t.y
                            if math.abs(dx * ax + dy * ay) < (l + t.l) / 2 + gap * 0.5 and math.abs(dy * ax - dx * ay) < (w + t.w) / 2 + gap * 0.5 then
                                free = false
                                break
                            end
                        end
                    end
                    if free then
                        taken[#taken + 1] = {x = x, y = y, l = l, w = w}
                        spots[#spots + 1] = {x = x, y = y, along = k.a, side = k.c}
                        reach = math.max(reach, math.sqrt(k.d))
                    end
                end
                while #spots < #group do spots[#spots + 1] = {x = px, y = py, along = 0, side = 0} end
                -- units in front take the front places, left stays left, so paths don't cross
                table.sort(group, function(m, n) return m.along > n.along end)
                table.sort(spots, function(m, n) return m.along > n.along end)
                local i = 1
                while i <= #spots do
                    local j = i
                    while j < #spots and math.abs(spots[j + 1].along - spots[i].along) < 1 do j = j + 1 end
                    local row, men = {}, {}
                    for k = i, j do row[#row + 1], men[#men + 1] = spots[k], group[k] end
                    table.sort(row, function(m, n) return m.side < n.side end)
                    table.sort(men, function(m, n) return m.side < n.side end)
                    for k = 1, #row do men[k].spot = row[k] end
                    i = j + 1
                end
                shared[name] = newField(px, py)
                for _, g in ipairs(group) do
                    go(g.u, g.spot.x, g.spot.y, math.random() * ReactionDelay)
                    g.u.via, g.u.field = Vector(px, py, p.z), shared[name]
                    -- vehicles line up with the way the group travelled once parked
                    g.u.face = not INFANTRY[name] and math.deg(math.atan2(ay, ax)) or nil
                end
            end
        end
        for _, u in ipairs(sel) do u.gather = reach + 180 * UnitScale end
        dbg("nav", "move " .. #sel .. " to " .. tostring(p))
    end

    local function sendSize(w, d)
        net.start("zh_size")
        net.writeUInt(math.round(w), 17)
        net.writeUInt(math.round(d), 17)
        net.send(owner(), w > 0)
    end

    local function aim(ply)
        local eye = ply:getShootPos()
        lastHit = trace.line(eye, eye + ply:getAimVector() * 30000, solid).HitPos
        return lastHit
    end

    local function setMode(on)
        mode = on
        net.start("zh_mode")
        net.writeBool(on)
        net.send(owner())
        dbg("state", "command mode " .. (on and "on" or "off"))
    end

    ------------------------------------------------ shape editor (mouse only)
    local function shapePts(a)
        if a.shape ~= "square" then
            return points(a.shape, a.c, {x = a.c.x + math.cos(a.ang) * a.hl, y = a.c.y + math.sin(a.ang) * a.hl})
        end
        local cs, sn, out = math.cos(a.ang), math.sin(a.ang), {}
        for _, k in ipairs({{-1, -1}, {1, -1}, {1, 1}, {-1, 1}}) do
            local x, y = k[1] * a.hl, k[2] * a.hw
            out[#out + 1] = {a.c.x + x * cs - y * sn, a.c.y + x * sn + y * cs}
        end
        return out
    end

    local function updateAct(p)
        local dx, dy = p.x - act.c.x, p.y - act.c.y
        local d = math.sqrt(dx * dx + dy * dy)
        if act.stage == "size" then
            if d > 1 then act.ang = math.atan2(dy, dx) end
            act.hl = math.max(d, 10)
        elseif act.stage == "width" then
            act.hw = math.max(math.abs(dy * math.cos(act.ang) - dx * math.sin(act.ang)), 4)
        elseif act.stage == "move" then
            act.c, act.z = {x = p.x, y = p.y}, p.z
        elseif act.stage == "rotate" then
            act.ang = d > 20 and math.atan2(dy, dx) or act.base.ang
        elseif act.stage == "resize" then
            act.hl = d > 20 and d or act.base.hl
        elseif act.stage == "rewidth" then
            local w = math.abs(dy * math.cos(act.ang) - dx * math.sin(act.ang))
            act.hw = d > 20 and math.max(w, 4) or act.base.hw
        end
        act.pts = shapePts(act)
    end

    local function drawAct(col, final)
        local ok, lo, hi = pcall(walls, act.set, act.pts, act.z, col, final)
        local err = lo
        if ok then act.lo, act.hi = lo, hi end
        if not ok then dbg("state", "block draw failed, " .. hologram.hologramsLeft() .. " holograms left: " .. tostring(err), "draw") end
        return ok
    end

    -- remember the shape as it is now, so a mode can leave a value alone
    local function setStage(stage)
        act.stage = stage
        act.base = {ang = act.ang, hl = act.hl, hw = act.hw}
    end

    local function removeAct()
        for _, h in pairs(act.set) do h:remove() end
        act = nil
        sendSize(0, 0)
    end

    local function commit()
        if drawAct(Color(170, 120, 70), true) then
            blocks[#blocks + 1] = {shape = act.shape, c = act.c, z = act.z, ang = act.ang, hl = act.hl, hw = act.hw, pts = act.pts, set = act.set, lo = act.lo, hi = act.hi}
            dbg("state", act.shape .. " block set, " .. #act.set .. "/" .. #act.pts .. " sides, " .. hologram.hologramsLeft() .. " holograms left, " .. #blocks .. " total")
        else
            for _, h in pairs(act.set) do h:remove() end
        end
        act = nil
        buildGrid()
        sendSize(0, 0)
    end

    local function cancelAct()
        if not act then return end
        if act.orig then
            local o = act.orig
            act.c, act.z, act.ang, act.hl, act.hw, act.pts = o.c, o.z, o.ang, o.hl, o.hw, o.pts
            commit()
        else
            for _, h in pairs(act.set) do h:remove() end
            act = nil
            sendSize(0, 0)
        end
    end

    -- index of the block whose dot is under p
    local function dotAt(p)
        for i = #blocks, 1, -1 do
            local b = blocks[i]
            if not b.building and (b.c.x - p.x) ^ 2 + (b.c.y - p.y) ^ 2 < (30 * UnitScale) ^ 2 then return i end
        end
    end

    local function pickUp(i, stage)
        local b = table.remove(blocks, i)
        b.orig = {c = b.c, z = b.z, ang = b.ang, hl = b.hl, hw = b.hw, pts = b.pts}
        act = b
        setStage(stage)
        buildGrid()
    end

    local function blockClick(p)
        if act then
            updateAct(p)
            if act.stage == "size" and act.shape == "square" then
                act.stage = "width"
            else
                commit()
            end
            return
        end
        local i = dotAt(p)
        if i then pickUp(i, "move") return end
        act = {stage = "size", shape = blockMode, c = {x = p.x, y = p.y}, z = p.z, ang = 0, hl = 10, hw = 10, set = {}}
        act.pts = shapePts(act)
    end

    -- returns true if the right click was for a block
    local function blockRight(p)
        if act then
            -- right click deletes a block that is being placed or carried
            if not act.orig or act.stage == "move" then
                removeAct()
                dbg("state", "block removed, " .. #blocks .. " left")
                return true
            end
            updateAct(p)
            if act.stage == "rotate" then setStage("resize")
            elseif act.stage == "resize" and act.shape == "square" then setStage("rewidth")
            else setStage("rotate") end
            return true
        end
        local i = blockMode and dotAt(p)
        if i then pickUp(i, "rotate") return true end
        return false
    end

    local function tooltip()
        local stage = act and act.stage
        local shape = act and act.shape or blockMode
        if stage == "size" then
            if shape == "square" then return "LENGTH + ANGLE", "aim out from the middle, click to set" end
            return "SIZE + ANGLE", "aim out from the middle, click to place"
        elseif stage == "width" then return "WIDTH", "aim to one side, click to place"
        elseif stage == "move" then return "MOVE", "left drop, right delete"
        elseif stage == "rotate" then return "ROTATE", "left set, right resize"
        elseif stage == "resize" then return shape == "square" and "LENGTH" or "SIZE", "left set, right " .. (shape == "square" and "width" or "rotate")
        elseif stage == "rewidth" then return "WIDTH", "left set, right rotate"
        end
        return "PLACE " .. string.upper(shape), "click middle. on a dot: left move, right rotate"
    end

    ------------------------------------------------ buildings and production
    local pressDir = nil
    local buildings, open = {}, nil -- open = building whose menu is showing

    local function toWorld(b, x, y)
        local m = ModelScale * UnitScale
        return b.pos + (b.f * x + b.r * y) * m
    end

    local function sendPanel()
        net.start("zh_panel")
        net.writeBool(open ~= nil)
        if open then
            local b, f = open, FACTORY[open.kind]
            net.writeVector(b.pos)
            net.writeVector(b.exit)
            if b.kind == "in" then
                -- who is inside, one portrait each
                net.writeUInt(3, 2)
                net.writeString(b.title)
                net.writeUInt(#b.list, 5)
                for _, name in ipairs(b.list) do net.writeUInt(KINDNO[name], 5) end
                net.writeUInt(b.body:entIndex(), 16)
                net.writeUInt(math.round(b.drop * 10), 16)
                net.send(owner())
                return
            end
            net.writeUInt(b.unit and 2 or b.kind == "wf" and 1 or 0, 2)
            for _, name in ipairs(f.units) do
                local n = 0
                for _, q in ipairs(b.queue) do if q == name then n = n + 1 end end
                net.writeUInt(n, 6)
            end
            net.writeUInt(b.doneAt and math.clamp(math.round((b.doneAt - timer.curtime()) * 10), 0, 255) or 0, 8)
            if b.unit then
                net.writeUInt(b.body:entIndex(), 16)
                net.writeUInt(math.round(b.drop * 10), 16)
            end
        end
        net.send(owner())
    end

    local function openMenu(b)
        if open and open ~= b and not open.unit and open.body:isValid() then open.body:setColor(tintOf(open.team)) end
        open = b
        if b and not b.unit then
            b.body:setColor(SelectColor)
            dbg("state", FACTORY[b.kind].name .. " selected")
        end
        sendPanel()
    end

    local function sendBuildings(target)
        net.start("zh_blds")
        net.writeUInt(#buildings, 6)
        for _, b in ipairs(buildings) do
            for i, k in ipairs(BKINDS) do if k == b.kind then net.writeUInt(i, 3) end end
            net.writeUInt(b.body:entIndex(), 16)
            net.writeUInt(b.team, 2)
            local parts = b.sh and {b.sh.top, b.sh.gun, b.sh.gun2} or b.doors
            for i = 1, 3 do net.writeUInt(parts[i] and parts[i]:entIndex() or 0, 16) end
        end
        net.send(target)
    end

    net.receive("zh_hello", function(_, ply)
        X.retellBars()
        local all = {}
        for _, u in ipairs(units) do all[#all + 1] = u end
        for _, b in ipairs(buildings) do
            for _, e in ipairs(b.out) do all[#all + 1] = e.u end
        end
        for _, c in ipairs(all) do
            for _, o in ipairs(c.riders or {}) do all[#all + 1] = o end
        end
        for _, b in ipairs(buildings) do
            for _, o in ipairs(b.riders or {}) do all[#all + 1] = o end
        end
        sendUnits(all, ply)
        sendBuildings(ply)
        local ex = {}
        for _, c in ipairs(all) do
            for _, h in ipairs(c.extra or {}) do ex[h] = true end
        end
        X.hello(ex, ply)
        for _, l in pairs(lines) do touch(l) end
        for _, u in ipairs(all) do u.settles = 0 end
        for _, b in ipairs(buildings) do
            if b.sh then b.sh.settles = 0 end
        end
        for _, u in ipairs(all) do
            if u.kind == "nuke" then anims[#anims + 1] = {u.body:entIndex(), 8 + u.stage} end
        end
    end)

    local function waiting()
        local n = #units + #queue
        for _, u in ipairs(units) do n = n + #(u.riders or {}) end
        for _, b in ipairs(buildings) do
            n = n + #(b.riders or {})
            for _, name in ipairs(b.queue) do n = n + (PER[name] or 1) end
            n = n + #b.ready + #b.out
        end
        return n
    end

    local function placeBuilding(kind, p, team)
        if not area then dbg("state", "set an area first with !area") return end
        local f, m = FACTORY[kind], ModelScale * UnitScale
        local eye = owner():getShootPos()
        -- the exit side faces you, snapped to 90 degrees
        local yaw = math.round(math.deg(math.atan2(eye.y - p.y, eye.x - p.x)) / 90) * 90
        local c, s = math.round(math.cos(math.rad(yaw))), math.round(math.sin(math.rad(yaw)))
        local z = ground(p)
        if not z then return end
        local b = {team = team or 1, kind = kind, pos = Vector(p.x, p.y, z), yaw = yaw, f = Vector(c, s, 0), r = Vector(-s, c, 0),
            queue = {}, ready = {}, out = {}, doors = {}, frac = 0, from = 0, to = 0, t0 = 0, t1 = 0, nextOut = 0}
        local pts = {}
        for _, k in ipairs({{-1, -1}, {1, -1}, {1, 1}, {-1, 1}}) do
            local v = toWorld(b, k[1] * f.hx, k[2] * f.hy)
            pts[#pts + 1] = {v.x, v.y}
        end
        -- far enough out that the biggest unit from here is clear of the walls
        local widest = 0
        for _, name in ipairs(f.units) do widest = math.max(widest, Sizes[name].path * UnitScale) end
        local out = f.rally and math.max(f.rally[1] * m, f.hx * m + widest / 2 + GridCell) or 0
        local check = {}
        if not f.turret then
            b.exit = toWorld(b, out / m, f.rally[2])
            b.create = toWorld(b, f.create[1], f.create[2])
            check[1] = b.exit
        end
        for i = 0, 8 do
            for j = 0, 8 do check[#check + 1] = toWorld(b, f.hx * (i / 4 - 1), f.hy * (j / 4 - 1)) end
        end
        for _, q in ipairs(check) do
            if q.x < area.x1 or q.x > area.x2 or q.y < area.y1 or q.y > area.y2 then
                dbg("state", "no room: the building and its exit have to be inside the area")
                return
            end
            for _, blk in ipairs(blocks) do
                if inShape(blk.pts, q.x, q.y, 0) then dbg("state", "no room: something is already there") return end
            end
        end
        for _, blk in ipairs(blocks) do
            for _, q in ipairs(blk.pts) do
                if inShape(pts, q[1], q[2], 0) then dbg("state", "no room: something is already there") return end
            end
        end
        for _, u in ipairs(units) do
            local q = u.body:getPos()
            if not AIR[u.kind] and inShape(pts, q.x, q.y, Sizes[u.kind].path * UnitScale / 2) then dbg("state", "no room: move your units out first") return end
        end
        if hologram.hologramsLeft and hologram.hologramsLeft() < 1 + #(f.doors or {}) then dbg("state", "out of holograms") return end

        b.body = holo(b.pos, Vector(12, 12, 12), TeamColor)
        b.body:setAngles(Angle(0, yaw, 0))
        for i = 1, #(f.doors or {}) do
            b.doors[i] = holo(b.pos, Vector(12, 12, 12), TeamColor)
            b.doors[i]:setAngles(Angle(0, yaw, 0))
        end
        if f.turret and MOUNT[kind] then
            local mount = MOUNT[kind]
            local at = toWorld(b, mount.top[1], mount.top[2]) + Vector(0, 0, mount.top[3] * m)
            local sh = {kind = kind, building = b, body = b.body, yaw = yaw, tyaw = yaw, rel = 0, cool = 0, dep = 0}
            local function part(off, under)
                local h = holo(off, Vector(12, 12, 12), TeamColor)
                h:setAngles(Angle(0, yaw, 0))
                h:setParent(under)
                return h
            end
            sh.top = part(at, b.body)
            for _, key in ipairs({"gun", "gun2"}) do
                local g = mount[key]
                if g then sh[key] = part(at + (b.f * g[1] + b.r * g[2] + Vector(0, 0, g[3])) * m, b.body) end
            end
            b.sh = sh
            sh.team = b.team
        end
        for _, h in ipairs({b.body, b.doors[1], b.doors[2], b.sh and b.sh.top, b.sh and b.sh.gun, b.sh and b.sh.gun2}) do
            h:setColor(tintOf(b.team))
        end
        b.block = {building = b, shape = "building", c = {x = p.x, y = p.y}, z = z, pts = pts, set = {}}
        blocks[#blocks + 1] = b.block
        buildings[#buildings + 1] = b
        buildGrid()
        sendBuildings()
        dbg("state", f.name .. " placed, " .. #buildings .. " buildings, click it to build")
    end

    local function removeBuilding(b)
        if open == b then openMenu(nil) end
        for i = #blocks, 1, -1 do if blocks[i] == b.block then table.remove(blocks, i) end end
        for i = #buildings, 1, -1 do if buildings[i] == b then table.remove(buildings, i) end end
        for _, e in ipairs(b.out) do X.drop(e.u) end
        for _, o in ipairs(b.riders or {}) do X.drop(o) end
        b.riders, b.dead = nil, true
        b.body:remove()
        for _, d in pairs(b.doors) do d:remove() end
        if b.sh then
            for _, key in ipairs({"top", "gun", "gun2"}) do if b.sh[key] then b.sh[key]:remove() end end
        end
        buildGrid()
    end

    -- which building the crosshair is on, if any
    local function rayBuilding()
        local eye, dir = owner():getShootPos(), owner():getAimVector()
        local m = ModelScale * UnitScale
        local found, best = nil, math.huge
        for _, b in ipairs(buildings) do
            local f = FACTORY[b.kind]
            local rel = eye - b.pos
            local o = {rel.x * b.f.x + rel.y * b.f.y, rel.x * b.r.x + rel.y * b.r.y, rel.z}
            local d = {dir.x * b.f.x + dir.y * b.f.y, dir.x * b.r.x + dir.y * b.r.y, dir.z}
            local lo, hi = {-f.hx * m, -f.hy * m, -8}, {f.hx * m, f.hy * m, 46 * m}
            local near, far = 0, math.huge
            for i = 1, 3 do
                if math.abs(d[i]) < 0.00001 then
                    if o[i] < lo[i] or o[i] > hi[i] then far = -1 end
                else
                    local a, c = (lo[i] - o[i]) / d[i], (hi[i] - o[i]) / d[i]
                    near, far = math.max(near, math.min(a, c)), math.min(far, math.max(a, c))
                end
            end
            if near <= far and near < best and not (X.unseen and X.unseen[b]) then found, best = b, near end
        end
        return found
    end

    local function panelClick()
        if not open then return false end
        local f = FACTORY[open.kind]
        local eye, dir = owner():getShootPos(), owner():getAimVector()
        if open.unit then open.pos = X.under(open.unit) end
        local c, n, right = panelBasis(open.pos, eye)
        local facing = dir.x * n.x + dir.y * n.y
        if facing > -0.001 then return false end
        local k = ((c.x - eye.x) * n.x + (c.y - eye.y) * n.y) / facing
        if k < 0 then return false end
        local at = eye + dir * k
        local u, v = (at.x - c.x) * right.x + (at.y - c.y) * right.y, at.z - c.z
        local list = open.list or f.units
        for i, name in ipairs(list) do
            local x, y, w, h = buttonRect(i, #list)
            if u >= x and u <= x + w and v >= y and v <= y + h then
                if open.who then
                    X.eject(open.who[i])
                elseif open.unit then
                    X.pick(name)
                elseif waiting() + (PER[name] or 1) > MaxUnits then
                    dbg("state", "unit limit reached")
                elseif #open.queue >= 30 then
                    dbg("state", "queue is full")
                else
                    open.queue[#open.queue + 1] = name
                    open.doneAt = open.doneAt or timer.curtime() + BuildSeconds
                    dbg("state", UNITNAME[name] .. " queued, " .. #open.queue .. " in queue")
                    sendPanel()
                end
                return true
            end
        end
        return false
    end

    -- a free spot in front of the exit for a unit that just came out
    local function rallySpot(b, name)
        setKind(name)
        local l, gap = size.len * UnitScale, GroupGap * UnitScale
        local step = math.max(l, size.wid * UnitScale) + gap
        local sx, sy = b.exit.x + b.f.x * step, b.exit.y + b.f.y * step
        for row = 0, 8 do
            for j = 0, 12 do
                local side = (j % 2 == 0 and 1 or -1) * math.floor((j + 1) / 2)
                local x, y = sx + b.f.x * row * step + b.r.x * side * step, sy + b.f.y * row * step + b.r.y * side * step
                local free = area and x > area.x1 + l / 2 and x < area.x2 - l / 2 and y > area.y1 + l / 2 and y < area.y2 - l / 2
                    and not hit(x, y) and lineClear(b.exit.x, b.exit.y, x, y)
                if free then
                    for _, o in ipairs(units) do
                        local q = o.goal or o.body:getPos()
                        local need = (l + Sizes[o.kind].len * UnitScale) / 2
                        if (q.x - x) ^ 2 + (q.y - y) ^ 2 < need * need then free = false break end
                    end
                end
                if free then return x, y end
            end
        end
        return nearestOpen(sx, sy)
    end

    local function leave(b, name)
        setKind(name)
        local from = Vector(b.create.x, b.create.y, b.pos.z + half())
        local u = makeUnit(Vector(from.x, from.y, b.pos.z), name, b.team)
        u.yaw, u.tyaw = b.yaw, b.yaw
        u.body:setAngles(Angle(0, b.yaw, 0))
        if AIR[name] then
            units[#units + 1] = u
            u.id = #units
            dbg("state", UNITNAME[name] .. " took off")
            return
        end
        local to = Vector(b.exit.x, b.exit.y, from.z)
        local dur = math.max((to - from):getLength() / speedOf(name), 0.1)
        u.body:setVel((to - from) / dur)
        b.out[#b.out + 1] = {u = u, to = to, arrive = timer.curtime() + dur}
        dbg("nav", UNITNAME[name] .. " exit: faces " .. math.round(u.body:getAngles().y) .. ", drives " .. math.round(math.deg(math.atan2(to.y - from.y, to.x - from.x))))
        dbg("state", UNITNAME[name] .. " leaving the " .. FACTORY[b.kind].name)
    end

    local function doorAt(b, frac)
        local m, f = ModelScale * UnitScale, FACTORY[b.kind]
        return function(i) return b.pos + b.r * (f.doors[i][2] * frac * m) end
    end

    local function moveDoors(b, to, full)
        local t = timer.curtime()
        local dur = math.max(math.abs(to - b.frac) * full, 0.05)
        b.from, b.to, b.t0, b.t1, b.moving = b.frac, to, t, t + dur, true
        local here, there = doorAt(b, b.frac), doorAt(b, to)
        for i, d in ipairs(b.doors) do
            d:setPos(here(i))
            d:setVel((there(i) - here(i)) / dur)
        end
        dbg("state", "factory doors " .. (to == 1 and "opening" or "closing"))
    end

    local function factoryTick(t)
        for _, b in ipairs(buildings) do
            local f = FACTORY[b.kind]
            if b.queue[1] and b.doneAt and t >= b.doneAt then
                local name = table.remove(b.queue, 1)
                for _ = 1, PER[name] or 1 do b.ready[#b.ready + 1] = name end
                b.doneAt = b.queue[1] and t + BuildSeconds or nil
                if open == b then sendPanel() end
            end

            for i = #b.out, 1, -1 do
                local e = b.out[i]
                if t >= e.arrive then
                    table.remove(b.out, i)
                    local u = e.u
                    u.body:setVel(Vector())
                    u.body:setPos(e.to)
                    units[#units + 1] = u
                    u.id = #units
                    if not grid then buildGrid() end
                    local x, y = rallySpot(b, u.kind)
                    go(u, x, y, 0)
                    if not INFANTRY[u.kind] then u.face = b.yaw end
                end
            end

            local ready = true
            if f.doors then
                if b.moving then
                    b.frac = b.from + (b.to - b.from) * math.clamp((t - b.t0) / (b.t1 - b.t0), 0, 1)
                    if t >= b.t1 then
                        b.moving, b.frac = false, b.to
                        local there = doorAt(b, b.to)
                        for i, d in ipairs(b.doors) do
                            d:setVel(Vector())
                            d:setPos(there(i))
                        end
                    end
                end
                if b.ready[1] or b.out[1] then
                    b.idle = nil
                    if b.to ~= 1 then moveDoors(b, 1, DoorOpenSeconds) end
                elseif b.to == 1 and not b.moving then
                    b.idle = b.idle or t
                    if t - b.idle >= DoorWaitSeconds then moveDoors(b, 0, DoorCloseSeconds) end
                end
                ready = b.to == 1 and not b.moving and not b.out[1]
            end

            if ready and b.ready[1] and t >= b.nextOut and hologram.hologramsLeft() > 4 and cpuAverage() <= cpuMax() * CPULimit then
                b.nextOut = t + BarracksExitDelay
                leave(b, table.remove(b.ready, 1))
            end
        end
    end

    ------------------------------------------------ targets
    local targets = {}

    local function makeTarget(p, shape, auto)
        local z = ground(p)
        if not z or hologram.hologramsLeft() < 2 then return end
        local pos = Vector(p.x, p.y, z + 14 * UnitScale)
        local model = shape == "circle" and SPHERE or shape == "triangle" and PYRAMID or CUBE
        local h = shapeHolo(pos, model, Vector(20, 20, 20) * UnitScale / 12)
        h:setColor(auto and Color(255, 50, 50) or Color(255, 210, 40))
        targets[#targets + 1] = {h = h, pos = pos, auto = auto}
        dbg("state", (auto and "auto " or "") .. "target " .. #targets .. " placed")
    end

    -- which target the crosshair is on, if any
    local function targetAt()
        local eye, dir = owner():getShootPos(), owner():getAimVector()
        local found, best = nil, math.huge
        for _, tg in ipairs(targets) do
            local d = tg.pos - eye
            local along = d.x * dir.x + d.y * dir.y + d.z * dir.z
            if along > 0 and along < best then
                local off = d - dir * along
                if off:getLength() < 24 * UnitScale then found, best = tg, along end
            end
        end
        return found
    end

    local function removeTarget(tg)
        tg.gone = true
        tg.h:remove()
        for i = #targets, 1, -1 do if targets[i] == tg then table.remove(targets, i) end end
    end

--##TESTING##
;(function() -- its own function, the script is at Lua's limit of locals
    ------------------------------------------------ extra holograms: rotors, masts, overlord add-ons
    local extras, extraNews = {}, {}
    local function extra(u, h, name)
        local e = {h = h, name = name, body = u.body, team = u.team}
        u.extra = u.extra or {}
        u.extra[#u.extra + 1] = h
        extras[#extras + 1] = e
        extraNews[#extraNews + 1] = e
    end
    local function sendExtras(list, target)
        for first = 1, #list, 30 do
            local n = math.min(#list - first + 1, 30)
            net.start("zh_parts")
            net.writeUInt(n, 8)
            for i = first, first + n - 1 do
                local e = list[i]
                net.writeUInt(e.h:isValid() and e.h:entIndex() or 0, 16)
                net.writeString(e.name)
                net.writeUInt(e.team, 2)
                net.writeUInt(e.body:isValid() and e.body:entIndex() or 0, 16)
            end
            net.send(target)
        end
    end
    local function piece(under, x, y, z, team)
        local h = holo(under:getPos(), Vector(12, 12, 12), tintOf(team), under)
        h:setLocalPos(Vector(x, y, z))
        h:setLocalAngles(Angle(0, 0, 0))
        return h
    end

    -- things that only some units have, added as the unit is made
    local function fitOut(u)
        local m = ModelScale * UnitScale
        if u.kind == "helix" then
            local low = Sizes.helix.hei / 2 * UnitScale
            for i, z in ipairs({20.13, 23.92}) do
                local h = piece(u.body, -0.7 * m, 0, z * m - low, u.team)
                h:setLocalAngularVelocity(Angle(0, i == 1 and 700 or -700, 0))
                extra(u, h, "hlx_rot" .. i)
            end
        elseif u.kind == "outpost" then
            extra(u, piece(u.body, 0, 0, 0, u.team), "mast")
        end
    end

    function X.drop(u)
        for _, o in ipairs(u.riders or {}) do X.drop(o) end
        u.riders = nil
        u.dead = true
        for _, h in ipairs(u.extra or {}) do if h:isValid() then h:remove() end end
        for i = #extras, 1, -1 do if extras[i].body == u.body then table.remove(extras, i) end end
        for _, k in ipairs({"gun2", "gun", "top", "body"}) do if u[k] then u[k]:remove() end end
    end

    local function addAddon(u, what)
        if u.kind ~= "overlord" or u.addon then return false end
        local m = ModelScale * UnitScale
        u.addon = what
        -- on the back of the turret, so it turns with it
        local x, y, z = -15 * m, 0, 4.81 * m
        if what == "gat" then
            local base = piece(u.top, x, y, z, u.team)
            local top = piece(u.top, x + 3.59 * m, y, z + 1.02 * m, u.team)
            local g1 = piece(top, -3.13 * m, 3.13 * m, 6.76 * m, u.team)
            local g2 = piece(top, -3.13 * m, -3.2 * m, 6.76 * m, u.team)
            extra(u, base, "ovg_base")
            extra(u, top, "ovg_top")
            extra(u, g1, "ovg_gun")
            extra(u, g2, "ovg_gun2")
            u.gat = {kind = "ovgat", team = u.team, body = u.body, yaw = u.yaw, top = top, guns = {g1, g2}, cool = 0, phase = 0}
        else
            extra(u, piece(u.top, x, y, z, u.team), what == "speaker" and "ovs_base" or "ovb_base")
        end
        return true
    end

    ------------------------------------------------ shooting from a fixed spot: passengers and the add-on gun
    local function shoot(s, t, atk)
        local w = WEAPON[s.kind]
        if not w then return nil end
        local tg = nil
        if atk and not atk.gone and reaches(s, atk) then
            tg = atk
        else
            local best = math.huge
            for _, o in ipairs(X.enemies(s)) do
                if X.auto(s, w, o) then
                    local d = flatDist(s.body:getPos(), o.pos)
                    if d < best then best, tg = d, o end
                end
            end
        end
        if not tg or t < (s.cool or 0) then return tg end
        local p = s.body:getPos()
        s.yaw = math.deg(math.atan2(tg.pos.y - p.y, tg.pos.x - p.x))
        local delay = w.delay
        if w.spin then
            if t - (s.lastShot or -10) > w.spin[3] + delay then s.shots = 0 end
            delay = delay / ((s.shots or 0) >= w.spin[2] and 3 or (s.shots or 0) >= w.spin[1] and 2 or 1)
            s.shots = (s.shots or 0) + 1
        end
        s.cool, s.lastShot = t + delay, t
        fire(s, tg, t)
        return tg
    end

    X.make = fitOut
    X.hello = function(wanted, ply)
        local list = {}
        for _, e in ipairs(extras) do if wanted[e.h] then list[#list + 1] = e end end
        sendExtras(list, ply)
    end
    hook.add("think", "zh_extras", function()
        if extraNews[1] and not news[1] and net.getBytesLeft() > 1200 then
            sendExtras(extraNews)
            extraNews = {}
        end
    end)

    ------------------------------------------------ getting in and out
    local function holds(c)
        if c.kind == "overlord" then return c.addon == "bunker" and HOLD.overlord or 0 end
        return HOLD[c.kind] or 0
    end
    local function isBuilding(c) return FACTORY[c.kind] ~= nil end
    local function whereIs(c) return isBuilding(c) and c.pos or c.body:getPos() end
    local function reachOf(c)
        if isBuilding(c) then return FACTORY[c.kind].hx * ModelScale * UnitScale + 40 end
        return Sizes[c.kind].len * UnitScale / 2 + 30
    end
    local function carriers()
        local out = {}
        for _, u in ipairs(units) do if holds(u) > 0 then out[#out + 1] = u end end
        for _, b in ipairs(buildings) do if holds(b) > 0 then out[#out + 1] = b end end
        return out
    end

    local function walkTo(u, c)
        local at, from = whereIs(c), u.body:getPos()
        local d = math.max(flatDist(at, from), 1)
        local r = reachOf(c) - 16
        if not grid then buildGrid() end
        setKind(u.kind)
        local x, y = nearestOpen(at.x + (from.x - at.x) / d * r, at.y + (from.y - at.y) / d * r)
        go(u, x, y, math.random() * ReactionDelay)
        u.face, u.boardAt = nil, timer.curtime() + 1.5
    end

    local function board(c)
        local n = 0
        for _, u in ipairs(selected()) do
            if u ~= c and INFANTRY[u.kind] and u.team == c.team then
                u.board, u.atk, u.parting, u.chase, u.gather, u.boardTries = c, nil, nil, nil, nil, 0
                walkTo(u, c)
                n = n + 1
            end
        end
        if n > 0 then dbg("state", n .. " getting into the " .. UNITNAME[c.kind]) end
        return n > 0
    end
    UNITNAME.bunker, UNITNAME.fbs = "Bunker", "Fire Base"

    -- right click on something that can carry, with infantry picked
    local function boardClick()
        local any, picked = false, {}
        for _, u in ipairs(selected()) do if INFANTRY[u.kind] then any, picked[u.team] = true, true end end
        if not any then return false end
        local eye, dir = owner():getShootPos(), owner():getAimVector()
        local found, best = nil, math.huge
        for _, c in ipairs(units) do
            if holds(c) > 0 and picked[c.team] then
                local d = c.body:getPos() - eye
                local along = d.x * dir.x + d.y * dir.y + d.z * dir.z
                if along > 0 and along < best and (d - dir * along):getLength() < math.max(Sizes[c.kind].wid * 0.7, 28) * UnitScale then
                    found, best = c, along
                end
            end
        end
        if not found then
            local b = rayBuilding()
            if b and holds(b) > 0 and picked[b.team] then found = b end
        end
        return found ~= nil and board(found)
    end

    -- everyone, or just the one asked for
    local function unload(c, only)
        local list = c.riders
        if not list or not list[1] then return 0 end
        local out, stay = {}, {}
        for _, u in ipairs(list) do
            if not only or u == only then out[#out + 1] = u else stay[#stay + 1] = u end
        end
        if not out[1] then return 0 end
        c.riders = stay
        local at, r = whereIs(c), reachOf(c) + 6
        if not grid then buildGrid() end
        for _, u in ipairs(out) do
            setKind(u.kind)
            c.exits = (c.exits or 0) + 1
            local a = math.rad(c.exits * 67)
            local p = clampArea(at + Vector(math.cos(a) * r, math.sin(a) * r, 0))
            local x, y = nearestOpen(p.x, p.y)
            local low = isBuilding(c) and c.pos.z or at.z - (AIR[c.kind] and FlyHeight * UnitScale or 0)
            local g = ground(Vector(x, y, low)) or low
            u.body:setPos(Vector(x, y, g + half()))
            u.body:setNoDraw(false)
            u.x, u.y, u.atk, u.board, u.inside = x, y, nil, nil, nil
            units[#units + 1] = u
            u.id = #units
        end
        dbg("state", #out .. " got out of the " .. UNITNAME[c.kind])
        return #out
    end

    local boardAt = 0
    local function boardTick(t)
        if t < boardAt then return end
        boardAt = t + 0.1
        for i = #units, 1, -1 do
            local u = units[i]
            local c = u.board
            if c then
                if c.dead or not c.body:isValid() or holds(c) == 0 then
                    u.board = nil
                elseif c.riders and #c.riders >= holds(c) then
                    u.board = nil
                    stop(u)
                    dbg("state", "the " .. UNITNAME[c.kind] .. " is full", "full", 2)
                elseif flatDist(u.body:getPos(), whereIs(c)) <= reachOf(c) + 10 then
                    stop(u)
                    u.board, u.sel, u.inside = nil, false, c
                    paint(u)
                    u.body:setNoDraw(true)
                    c.riders = c.riders or {}
                    c.riders[#c.riders + 1] = u
                    table.remove(units, i)
                    dbg("state", UNITNAME[u.kind] .. " got into the " .. UNITNAME[c.kind])
                elseif not u.goal or t > u.boardAt then
                    u.boardTries = u.boardTries + 1
                    if u.boardTries > 20 then u.board = nil else walkTo(u, c) end
                end
            end
        end
        for _, c in ipairs(carriers()) do
            if FIRES[c.kind] and c.riders then
                local at = whereIs(c)
                if isBuilding(c) then at = at + Vector(0, 0, 40 * UnitScale) end
                for _, u in ipairs(c.riders) do
                    if (u.body:getPos() - at):getLength() > 4 then u.body:setPos(at) end
                    shoot(u, t, c.atk or (c.sh and c.sh.atk))
                end
            end
        end
    end

    ------------------------------------------------ menus for picked units: who is inside, or overlord add-ons
    local function topOf(c) return isBuilding(c) and 0 or Sizes[c.kind].hei / 2 * UnitScale end
    function X.under(c) return whereIs(c) - Vector(0, 0, topOf(c)) end

    local function insideMenu()
        local who, list, from, first = {}, {}, {}, nil
        for _, c in ipairs(carriers()) do
            local picked = c.sel or (c.sh and c.sh.sel)
            if picked and c.riders and c.riders[1] then
                first = first or c
                for _, u in ipairs(c.riders) do
                    if #who < 18 then
                        who[#who + 1], list[#list + 1] = u, u.kind
                        from[u] = c
                    end
                end
            end
        end
        if not first then return nil end
        local key = tostring(first.body:entIndex())
        for _, u in ipairs(who) do key = key .. " " .. u.body:entIndex() end
        return {kind = "in", unit = first, body = first.body, who = who, list = list, from = from, key = key, drop = topOf(first),
            title = "Inside the " .. UNITNAME[first.kind] .. " (click to get out)", pos = X.under(first), exit = X.under(first), queue = {}}
    end

    local function addonMenu()
        for _, u in ipairs(selected()) do
            if u.kind == "overlord" and not u.addon then
                return {kind = "ov", unit = u, body = u.body, key = "ov" .. u.body:entIndex(), drop = topOf(u),
                    pos = X.under(u), exit = X.under(u), queue = {}}
            end
        end
    end

    local menuAt = 0
    function X.menuTick(t)
        if t < menuAt or (open and not open.unit) then return end
        menuAt = t + 0.1
        local want = mode and (insideMenu() or addonMenu())
        if not want then
            if open then openMenu(nil) end
        elseif not open or open.key ~= want.key then
            openMenu(want)
        end
    end
    function X.pick(name)
        local what, n = name:sub(4), 0
        for _, u in ipairs(selected()) do if addAddon(u, what) then n = n + 1 end end
        dbg("state", UNITNAME[name] .. " added to " .. n)
        openMenu(nil)
    end
    function X.eject(u)
        local c = open.from[u]
        openMenu(nil)
        menuAt = 0
        if c and not c.dead then unload(c, u) end
    end

    ------------------------------------------------ the enemy under the crosshair, for whatever is picked
    function X.enemyAt()
        local picked = {}
        for _, u in ipairs(selected()) do picked[u.team] = true end
        for _, b in ipairs(buildings) do if b.sel or (b.sh and b.sh.sel) then picked[b.team] = true end end
        local function against(c) return picked[3 - c.team] and c.foe and not X.unseen[c] end
        local eye, dir = owner():getShootPos(), owner():getAimVector()
        local found, best = nil, math.huge
        for _, c in ipairs(units) do
            if against(c) then
                local d = c.body:getPos() - eye
                local along = d.x * dir.x + d.y * dir.y + d.z * dir.z
                local near = math.max(Sizes[c.kind].wid * 0.7, 28) * UnitScale
                if AIR[c.kind] then near = math.max(near, math.tan(math.rad(AirPickAngle)) * along) end
                if along > 0 and along < best and (d - dir * along):getLength() < near then found, best = c, along end
            end
        end
        if found then return found.foe end
        local b = rayBuilding()
        if b and against(b) then return b.foe end
    end

    ------------------------------------------------ damage, dying and wrecks
    local pending, fields, husks, deadNews = {}, {}, {}, {}
    local function nameOf(c) return isBuilding(c) and FACTORY[c.kind].name or UNITNAME[c.kind] end

    -- a wreck is the same holograms, burnt, settled into the ground, and gone after a while
    local function wreck(c, holos, air)
        local body = c.body
        local ids = {}
        for _, h in ipairs(holos) do
            if h:isValid() then
                h:setColor(Color(255, 255, 255))
                ids[#ids + 1] = h:entIndex()
            end
        end
        local husk = {holos = holos, body = body, ids = ids, gone = timer.curtime() + HuskSeconds}
        local p = body:getPos()
        if isBuilding(c) then
            local low = Vector(0, 0, 9 * ModelScale * UnitScale)
            body:setPos(p - low)
            for _, d in pairs(c.doors) do if d:isValid() then d:setPos(d:getPos() - low) end end
            husk.drop, husk.doors = 46 * ModelScale * UnitScale, c.doors
        else
            local tall = Sizes[c.kind].hei * UnitScale
            husk.drop = tall
            husk.yaw = c.yaw
            if INFANTRY[c.kind] then
                -- topple over
                body:setPos(p - Vector(0, 0, tall * 0.4))
                body:setAngles(Angle(math.random() < 0.5 and 86 or -86, c.yaw, 0))
            elseif air then
                husk.land = (ground(Vector(p.x, p.y, p.z - FlyHeight * UnitScale)) or p.z - FlyHeight * UnitScale) + tall * 0.2
                body:setVel(Vector(0, 0, -260))
            else
                body:setPos(p - Vector(0, 0, tall * 0.18))
                body:setAngles(Angle(math.random(-7, 7), c.yaw, math.random(-10, 10)))
            end
        end
        husks[#husks + 1] = husk
        deadNews[#deadNews + 1] = husk
        -- old wrecks make room, holograms are limited
        if #husks > 10 then husks[1].gone = 0 end
    end

    local function kill(c)
        if c.dead then return end
        dbg("state", nameOf(c) .. " destroyed (team " .. c.team .. ")")
        if c.foe then c.foe.gone = true end
        if not (INFANTRY[c.kind]) then
            boom("Explosion", {origin = c.body:getPos(), flags = 4})
            noise(c.body, "acf_base/fx/explosion/medium/" .. math.random(0, 4) .. ".mp3", SoundRange.hit)
        end
        for _, o in ipairs(c.riders or {}) do X.drop(o) end
        c.riders = nil
        local holos = {}
        local function add(h) if h then holos[#holos + 1] = h end end
        add(c.body)
        if isBuilding(c) then
            if open == c then openMenu(nil) end
            c.dead = true
            for i = #blocks, 1, -1 do if blocks[i] == c.block then table.remove(blocks, i) end end
            for i = #buildings, 1, -1 do if buildings[i] == c then table.remove(buildings, i) end end
            for _, e in ipairs(c.out) do X.drop(e.u) end
            c.out, c.queue = {}, {}
            for _, d in pairs(c.doors) do add(d) end
            if c.sh then for _, key in ipairs({"top", "gun", "gun2"}) do add(c.sh[key]) end end
            wreck(c, holos)
            buildGrid()
        else
            stop(c)
            c.dead, c.sel, c.atk, c.board = true, false, nil, nil
            for i = #units, 1, -1 do if units[i] == c then table.remove(units, i) end end
            add(c.top) add(c.gun) add(c.gun2)
            for _, h in ipairs(c.extra or {}) do
                add(h)
                if h:isValid() then h:setLocalAngularVelocity(Angle()) end
            end
            for i = #extras, 1, -1 do if extras[i].body == c.body then table.remove(extras, i) end end
            wreck(c, holos, AIR[c.kind])
        end
    end

    local function hurt(c, dmg, kind)
        if c.dead or not dmg then return end
        local armor = Armor[ArmorOf[c.kind] or "tank"]
        local amount = dmg * (armor[kind] or armor.all or 100) / 100
        c.hp = (c.hp or Health[c.kind]) - amount
        dbg("aim", nameOf(c) .. " (team " .. c.team .. ") " .. math.max(math.ceil(c.hp), 0) .. "/" .. Health[c.kind], "hp" .. c.body:entIndex(), 1)
        if c.hp <= 0 then kill(c) end
    end
    X.hurt = hurt

    -- everything on the other side within reach of a blast
    local function splash(team, at, r, dmg, kind, edge, edgeR, skip)
        local m = ModelScale * UnitScale
        local hit = {}
        local function check(c, size)
            if c == skip or c.team == team or AIR[c.kind] then return end
            local d = flatDist(whereIs(c), at) - size
            if d <= r * m then hit[#hit + 1] = {c, dmg}
            elseif edge and d <= edgeR * m then hit[#hit + 1] = {c, edge} end
        end
        for _, u in ipairs(units) do check(u, Sizes[u.kind].wid / 2 * UnitScale) end
        for _, b in ipairs(buildings) do check(b, FACTORY[b.kind].hx * m) end
        for _, h in ipairs(hit) do hurt(h[1], h[2], kind) end
    end

    function X.shot(s, w, tg, muzzle, aimAt)
        if not w.dmg then return end
        local wait = w.speed and flatDist(muzzle, aimAt) / (w.speed * ModelScale * UnitScale) or 0
        pending[#pending + 1] = {at = timer.curtime() + wait, w = w, tg = tg, pos = aimAt, team = s.team or 1}
    end

    local function land(p, t)
        local w = p.w
        if w.shot == "arc" then
            -- lobbed shells hit where they were aimed, so things can drive out from under them
            splash(p.team, p.pos, math.max(w.splash or 0, 8), w.dmg, w.type, w.edge, w.edgeSplash)
            if w.field then fields[#fields + 1] = {pos = p.pos, team = p.team, left = 10, next = t + 0.25} end
            return
        end
        local c = not p.tg.gone and p.tg.thing
        local at = c and whereIs(c) or p.pos
        if c then
            if AIR[c.kind] then hurt(c, w.airDmg or w.dmg, w.airType or w.type) else hurt(c, w.dmg, w.type) end
        end
        if w.edge then splash(p.team, at, 5, w.dmg, w.type, w.edge, w.edgeSplash, c or nil) end
    end

    function X.hitTick(t)
        for i = #pending, 1, -1 do
            local p = pending[i]
            if t >= p.at then
                table.remove(pending, i)
                land(p, t)
            end
        end
        -- inferno shells leave the ground burning
        for i = #fields, 1, -1 do
            local f = fields[i]
            if t >= f.next then
                f.next, f.left = t + 0.25, f.left - 1
                splash(f.team, f.pos, 30, 5, "flame")
                if f.left <= 0 then table.remove(fields, i) end
            end
        end
        for i = #husks, 1, -1 do
            local h = husks[i]
            if h.land and h.body:isValid() and h.body:getPos().z <= h.land then
                h.body:setVel(Vector())
                local p = h.body:getPos()
                h.body:setPos(Vector(p.x, p.y, h.land))
                h.body:setAngles(Angle(math.random(-15, 15), h.yaw, math.random(-20, 20)))
                boom("Explosion", {origin = h.body:getPos(), flags = 4})
                h.land = nil
            end
            if t >= h.gone - 2 and not h.sinking and h.body:isValid() then
                -- last two seconds: down into the ground
                h.sinking = true
                h.body:setVel(Vector(0, 0, -h.drop / 2))
                for _, d in pairs(h.doors or {}) do if d:isValid() then d:setVel(Vector(0, 0, -h.drop / 2)) end end
            end
            if t >= h.gone then
                for k = #h.holos, 1, -1 do if h.holos[k]:isValid() then h.holos[k]:remove() end end
                table.remove(husks, i)
            end
        end
        if deadNews[1] and net.getBytesLeft() > 500 then
            local husk = table.remove(deadNews, 1)
            net.start("zh_dead")
            net.writeUInt(#husk.ids, 6)
            for _, id in ipairs(husk.ids) do net.writeUInt(id, 16) end
            net.send()
        end
    end

    -- health bars: players are only told about the ones that changed
    local told, barAt = {}, 0
    local TALL = {wf = 46, bar = 34, bunker = 22, gtw = 34, pat = 24, fbs = 30} -- Zero Hour units above the ground
    function X.retellBars() told = {} end
    -- fog of war view. everything a team can't see is listed, and the owner's game stops drawing it
    local view, fogAt, sent, used = 3, 0, "", false
    X.unseen = {}
    function X.setView(n)
        n = tonumber(n)
        if n ~= 1 and n ~= 2 and n ~= 3 then return end
        view, fogAt, used = n, 0, true
        dbg("state", n == 3 and "showing everything" or "showing what team " .. n .. " sees")
    end
    function X.fogTick(t)
        if not used or t < fogAt or net.getBytesLeft() < 1800 then return end
        fogAt = t + 0.25
        local all = {}
        for _, u in ipairs(units) do all[#all + 1] = u end
        for _, b in ipairs(buildings) do
            all[#all + 1] = b
            for _, e in ipairs(b.out) do all[#all + 1] = e.u end
        end
        local eyes = {}
        for _, c in ipairs(all) do
            if c.team == view and c.body:isValid() then
                eyes[#eyes + 1] = {c.body:getPos(), Vision[c.kind] * VisionScale * ModelScale * UnitScale * RangeScale}
            end
        end
        local list = {}
        local function add(h)
            if h and h:isValid() and #list < 700 then list[#list + 1] = h:entIndex() end
        end
        local function addAll(c)
            add(c.body) add(c.top) add(c.gun)
            for _, h in ipairs(c.extra or {}) do add(h) end
            for _, h in pairs(c.doors or {}) do add(h) end
            if c.sh then add(c.sh.top) add(c.sh.gun) add(c.sh.gun2) end
        end
        X.unseen = {}
        for _, c in ipairs(all) do
            local seen = view == 3 or c.team == view
            if not seen and c.body:isValid() then
                local p = c.body:getPos()
                -- the near side of a building counts, not just its middle
                local f = FACTORY[c.kind]
                local edge = isBuilding(c) and math.min(f.hx, f.hy) * ModelScale * UnitScale or 0
                for _, e in ipairs(eyes) do
                    local dx, dy, far = p.x - e[1].x, p.y - e[1].y, e[2] + edge
                    if dx * dx + dy * dy <= far * far then seen = true break end
                end
            end
            if not seen then
                X.unseen[c] = true
                if c.sh then X.unseen[c.sh] = true end
                addAll(c)
                if c.sel then c.sel = false end
                if c.sh then c.sh.sel = false end
            end
            -- hidden no matter what: units riding inside, and the nuke cannon's unused turret blocks
            for _, o in ipairs(c.riders or {}) do add(o.body) end
            if c.kind == "nuke" then add(c.top) add(c.gun) end
        end
        local key = table.concat(list, ",")
        if key == sent then return end
        sent = key
        net.start("zh_fog")
        net.writeUInt(#list, 10)
        for _, id in ipairs(list) do net.writeUInt(id, 16) end
        net.send(owner())
    end

    function X.barTick(t)
        if t < barAt or not HealthBars or net.getBytesLeft() < 800 then return end
        barAt = t + 0.2
        local now, out = {}, {}
        local function add(c, high, big)
            if not c.body:isValid() then return end
            local id = c.body:entIndex()
            -- 1 to 200, so that 0 can mean take the bar away
            local left = math.clamp(math.ceil((c.hp or Health[c.kind]) / Health[c.kind] * 200), 1, 200)
            now[id] = left
            if told[id] ~= left then out[#out + 1] = {id, left, high, big, c.team} end
        end
        for _, u in ipairs(units) do add(u, Sizes[u.kind].hei / 2 * UnitScale + 8, false) end
        for _, b in ipairs(buildings) do add(b, TALL[b.kind] * ModelScale * UnitScale + 8, true) end
        for id in pairs(told) do
            if not now[id] then out[#out + 1] = {id, 0, 0, false, 1} end
        end
        -- what doesn't fit this time goes next time
        for i = 61, #out do
            local id = out[i][1]
            now[id] = told[id] or (out[i][2] == 0 and 0) or nil
        end
        told = now
        if not out[1] then return end
        local n = math.min(#out, 60)
        net.start("zh_hp")
        net.writeUInt(n, 6)
        for i = 1, n do
            local o = out[i]
            net.writeUInt(o[1], 16)
            net.writeUInt(o[2], 8)
            net.writeUInt(math.round(o[3]), 12)
            net.writeBool(o[4])
            net.writeUInt(o[5], 2)
        end
        net.send()
    end

    function X.clearWrecks()
        for _, h in ipairs(husks) do h.gone = 0 end
        pending, fields, deadNews = {}, {}, {}
    end

    ------------------------------------------------ overlord add-on gun
    local addonAt = 0
    local function addonTick(t)
        if t < addonAt then return end
        addonAt = t + 0.1
        for _, u in ipairs(units) do
            local g = u.gat
            if g then
                local tg = shoot(g, t, u.atk)
                local want = tg and (g.yaw - u.yaw - u.rel) or 0
                if math.abs((want - (g.rel or 0) + 180) % 360 - 180) > 2 then
                    g.rel = want
                    g.top:setLocalAngles(Angle(0, want, 0))
                end
                if tg then
                    g.phase = (g.phase + 25) % 360
                    for _, h in ipairs(g.guns) do h:setLocalAngles(Angle(0, 0, g.phase)) end
                end
            end
        end
    end

    ------------------------------------------------ aircraft: no walls or other units up there
    function X.fly(list, p)
        local cols = math.ceil(math.sqrt(#list))
        for i, u in ipairs(list) do
            local q = clampArea(p + Vector((i - 1) % cols - (cols - 1) / 2, math.floor((i - 1) / cols), 0) * 90 * UnitScale)
            u.goal = Vector(q.x, q.y, u.z)
            u.home, u.atk, u.parting = u.goal, nil, nil
        end
    end

    local flyAt = 0
    local function airTick(t)
        if t < flyAt then return end
        local dt = 0.1
        flyAt = t + dt
        for _, u in ipairs(units) do
            if AIR[u.kind] then
                local w = WEAPON[u.kind]
                local p = u.body:getPos()
                u.x, u.y = p.x, p.y
                if u.atk and u.atk.gone then u.atk = nil end
                X.hunt(u, w, t)
                local tg = u.atk
                if not tg then
                    local best = math.huge
                    for _, o in ipairs(X.enemies(u)) do
                        local d = flatDist(p, o.pos)
                        if X.fair(w, o) and d < best and d <= rangeOf(w) then best, tg = d, o end
                    end
                end
                local speed, turn = speedOf(u.kind), Sizes[u.kind].turn * dt
                local dx, dy, want, go_ = 0, 0, u.yaw, 0
                if u.kind == "helix" then
                    local dest = u.goal
                    if u.atk then
                        local d = flatDist(p, u.atk.pos)
                        dest = d > rangeOf(w) * 0.85 and u.atk.pos or nil
                        u.goal = nil
                    end
                    if dest then
                        dx, dy = dest.x - p.x, dest.y - p.y
                        local d = math.sqrt(dx * dx + dy * dy)
                        if d > 8 then
                            want, go_ = math.deg(math.atan2(dy, dx)), math.min(speed, d / dt)
                        elseif u.goal then
                            u.goal = nil
                        end
                    end
                    if tg and reaches(u, tg) then want = math.deg(math.atan2(tg.pos.y - p.y, tg.pos.x - p.x)) end
                else
                    -- a jet never stops: it circles, and makes passes at targets
                    local radius_ = speed / math.rad(Sizes[u.kind].turn) * 1.3
                    go_ = speed
                    local run = tg and t >= (u.reloadUntil or 0) and t >= (u.breakUntil or 0)
                    if run then
                        local d = flatDist(p, tg.pos)
                        if d < minOf(w) then
                            u.breakUntil = t + 1.5
                        else
                            want = math.deg(math.atan2(tg.pos.y - p.y, tg.pos.x - p.x))
                        end
                    elseif u.goal and flatDist(p, u.goal) > 150 then
                        want = math.deg(math.atan2(u.goal.y - p.y, u.goal.x - p.x))
                    elseif t >= (u.breakUntil or 0) then
                        u.goal = nil
                        local hx, hy = u.home.x - p.x, u.home.y - p.y
                        local d = math.sqrt(hx * hx + hy * hy)
                        -- head along the circle, leaning in or out to stay on it
                        want = math.deg(math.atan2(hy, hx)) - 90 + math.clamp((d - radius_) / radius_, -1, 1) * 70
                    end
                end
                local diff = (want - u.yaw + 180) % 360 - 180
                u.yaw = (u.yaw + math.clamp(diff, -turn, turn) + 180) % 360 - 180
                u.tyaw = u.yaw
                if u.kind == "mig" then
                    dx, dy = math.cos(math.rad(u.yaw)), math.sin(math.rad(u.yaw))
                else
                    local d = math.max(math.sqrt(dx * dx + dy * dy), 0.01)
                    dx, dy = dx / d, dy / d
                end
                u.body:setVel(Vector(dx * go_, dy * go_, (u.z - p.z) * 4))
                u.body:setAngles(Angle(0, u.yaw, 0))
                if tg and reaches(u, tg) and math.abs(diff) < 15 and t >= (u.cool or 0) and t >= (u.reloadUntil or 0) then
                    local delay = w.delay
                    if w.clip then
                        u.ammo = (u.ammo or w.clip) - 1
                        if u.ammo <= 0 then u.ammo, u.reloadUntil, u.breakUntil = w.clip, t + w.reload, t + 2 end
                    end
                    u.cool = t + delay
                    fire(u, tg, t)
                end
                u.shooting = tg
            end
        end
    end

    X.addAddon = addAddon
    X.carriers = carriers
    X.boardClick = boardClick
    X.unload = unload
    X.boardTick = boardTick
    X.addonTick = addonTick
    X.airTick = airTick
    end)()

    hook.add("KeyPress", "zh_press", function(ply, key)
        if ply ~= owner() or not mode then return end
        if key == IN_KEY.ATTACK then
            local p = aim(ply)
            if settingArea then
                if not corner then
                    corner = p
                else
                    area = {x1 = math.min(corner.x, p.x), x2 = math.max(corner.x, p.x), y1 = math.min(corner.y, p.y), y2 = math.max(corner.y, p.y)}
                    outline(areaBox, corner, p, Color(255, 210, 60), true)
                    settingArea, corner = false, nil
                    sendSize(0, 0)
                    buildGrid()
                    dbg("state", "map area " .. math.round(area.x2 - area.x1) .. " x " .. math.round(area.y2 - area.y1))
                end
            elseif blockMode then
                blockClick(p)
            elseif panelClick() then
                return
            else
                dragFrom, pressDir = p, ply:getAimVector()
            end
        elseif key == IN_KEY.ATTACK2 then
            local p = aim(ply)
            if not blockRight(p) then
                local tg = targetAt() or X.enemyAt()
                if not (tg and attack(tg)) and not X.boardClick() then order(p) end
                if tg then
                    for _, b in ipairs(buildings) do if b.sel and b.team ~= tg.team then b.atk = tg end end
                end
            end
        end
    end)

    hook.add("KeyRelease", "zh_release", function(ply, key)
        if ply ~= owner() or key ~= IN_KEY.ATTACK or not dragFrom then return end
        local to = aim(ply)
        local b = nil
        if (dragFrom - to):getLength() < 40 or (pressDir and (ply:getAimVector() - pressDir):getLength() < 0.015) then
            local onUnit = false
            for _, u in ipairs(units) do
                local q = u.body:getPos()
                if Vector(q.x - to.x, q.y - to.y, 0):getLength() < PickRadius * UnitScale then onUnit = true break end
            end
            if not onUnit then b = rayBuilding() end
        end
        local add = ply:keyDown(IN_KEY.SPEED)
        if not add then
            for _, sh in ipairs(turretList()) do sh.sel = false paint(sh) end
            for _, o in ipairs(buildings) do
                if o.sel then o.sel = false o.body:setColor(tintOf(o.team)) end
            end
        end
        if b then
            if not add then for _, u in ipairs(units) do u.sel = false paint(u) end end
            if b.kind == "bunker" then
                b.sel = true
                b.body:setColor(SelectColor)
                openMenu(nil)
                dbg("state", "Bunker selected, " .. #(b.riders or {}) .. " of " .. HOLD.bunker .. " inside")
            elseif b.sh then
                b.sh.sel = true
                paint(b.sh)
                openMenu(nil)
                dbg("state", FACTORY[b.kind].name .. " selected, turned " .. math.round(b.sh.rel))
                for _, key in ipairs({"top", "gun", "gun2"}) do
                    local part = b.sh[key]
                    if part then
                        local p, a = part:getLocalPos(), part:getLocalAngles()
                        dbg("state", key .. " at " .. math.round(p.x) .. " " .. math.round(p.y) .. " " .. math.round(p.z) .. ", yaw " .. math.round(a.y))
                    end
                end
            else
                openMenu(b)
            end
        else
            select(dragFrom, to, ply:keyDown(IN_KEY.SPEED), pressDir and (ply:getAimVector() - pressDir):getLength() < 0.015)
            if open then openMenu(nil) end
        end
        dragFrom = nil
        for i = 1, #dragBox do dragBox[i]:setNoDraw(true) end
    end)

    local commands = {
        rts = function()
            setMode(not mode)
            if not mode and open then openMenu(nil) end
        end,
        target = function(ply, a)
            local auto = a[2] == "r"
            local word = a[auto and 3 or 2] or "square"
            if word == "clear" then
                while targets[1] do removeTarget(targets[1]) end
                return
            elseif word == "del" then
                local tg = targetAt()
                if tg then removeTarget(tg) else dbg("state", "aim at the target to delete") end
                return
            end
            local shape = ({square = "square", box = "square", circle = "circle", triangle = "triangle", ["1"] = "square", ["2"] = "circle", ["3"] = "triangle"})[word]
            if not shape then dbg("state", "targets: !target [r] square|circle|triangle, !target del, !target clear") return end
            setMode(true)
            makeTarget(aim(ply), shape, auto)
        end,
        b = function(ply, a)
            local team = (a[2] == "1" or a[2] == "2") and tonumber(a[2]) or nil
            local w = a[team and 3 or 2] or ""
            if w == "clear" then
                while buildings[1] do removeBuilding(buildings[1]) end
            elseif w == "del" then
                local b = rayBuilding()
                if b then removeBuilding(b) else dbg("state", "aim at the building to delete") end
            else
                local kind = ({wf = "wf", war = "wf", factory = "wf", bar = "bar", br = "bar", barracks = "bar",
                    bunker = "bunker", bk = "bunker", gat = "gtw", gtw = "gtw", gattling = "gtw", pat = "pat", patriot = "pat", fb = "fbs", fire = "fbs", firebase = "fbs"})[w]
                if not kind then dbg("state", "buildings: !b wf, bar, bunker, gat, pat, fb, del, clear") return end
                setMode(true)
                placeBuilding(kind, aim(ply), team)
            end
        end,
        block = function(_, a)
            local arg = a[2]
            local shape = ({square = "square", circle = "circle", triangle = "triangle", ["1"] = "square", ["2"] = "circle", ["3"] = "triangle"})[arg or ""]
            if arg == "undo" or arg == "clear" then
                cancelAct()
                for i = #blocks, 1, -1 do
                    local b = blocks[i]
                    if not b.building then
                        table.remove(blocks, i)
                        for _, h in pairs(b.set) do h:remove() end
                        if arg == "undo" then break end
                    end
                end
                buildGrid()
                dbg("state", #blocks .. " blocks left")
                return
            end
            if not area then dbg("state", "set an area first with !area") return end
            if arg and not shape then dbg("state", "shapes: square, circle, triangle") return end
            if blockMode and (not shape or shape == blockMode) then shape = nil else shape = shape or "square" end
            cancelAct()
            blockMode, dragFrom = shape, nil
            sendSize(0, 0)
            net.start("zh_block")
            net.writeString(shape or "")
            net.send(owner())
            if shape then setMode(true) end
            dbg("state", shape and ("placing " .. shape .. " blocks, !block again to stop") or "block placing off")
        end,
        area = function()
            setMode(true)
            cancelAct()
            settingArea, corner = true, nil
            for i = 1, #areaBox do areaBox[i]:setNoDraw(true) end
            dbg("state", "click two opposite corners")
        end,
        spawn = function(ply, a)
            if not area then dbg("state", "set an area first with !area") return end
            local p = aim(ply)
            if p.x < area.x1 or p.x > area.x2 or p.y < area.y1 or p.y > area.y2 then
                dbg("state", "aim inside the map area to spawn")
                return
            end
            local team = (a[2] == "1" or a[2] == "2") and tonumber(a[2]) or nil
            local name, count = "tank", 1
            for i = team and 3 or 2, #a do
                if tonumber(a[i]) then count = tonumber(a[i])
                else
                    name = ({rg = "infantry", inf = "infantry", th = "rocket", rk = "rocket", tc = "humvee", apc = "humvee", bm = "tank", tank = "tank",
                        gt = "gattling", gat = "gattling", dt = "dragon", drg = "dragon", ic = "inferno", nc = "nuke", nuke = "nuke",
                        ov = "overlord", ecm = "ecm", lo = "outpost", dz = "dozer", st = "truck", hk = "hacker", bl = "lotus", mg = "mig", mig = "mig", hx = "helix", helix = "helix"})[a[i]]
                    if not name then dbg("state", "units: rg, th, hk, bl, bm, ov, gt, dt, ic, nc, tc, lo, ecm, dz, st, mg, hx") return end
                end
            end
            if waiting() >= MaxUnits then return end
            local n = math.clamp(math.floor(count), 1, MaxUnits - waiting())
            local cols = math.ceil(math.sqrt(n))
            if not grid then buildGrid() end
            setKind(name)
            for i = 0, n - 1 do
                local q = clampArea(p + Vector(i % cols, math.floor(i / cols), 0) * (size.len + 10) * UnitScale)
                local ox, oy = nearestOpen(q.x, q.y)
                q = Vector(ox, oy, q.z)
                local g = ground(q)
                if g then queue[#queue + 1] = {Vector(q.x, q.y, g), name, team or 1} end
            end
        end,
        addon = function(_, a)
            local what = ({gat = "gat", gattling = "gat", speaker = "speaker", tower = "speaker", bunker = "bunker", bk = "bunker"})[a[2] or ""]
            if not what then dbg("state", "add-ons: !addon gat, speaker, bunker (select an Overlord first)") return end
            local n = 0
            for _, u in ipairs(selected()) do if X.addAddon(u, what) then n = n + 1 end end
            dbg("state", n > 0 and (what .. " added to " .. n) or "select an Overlord that has no add-on yet")
        end,
        out = function()
            local n = 0
            for _, c in ipairs(X.carriers()) do if c.sel then n = n + X.unload(c) end end
            if n == 0 then dbg("state", "select something with infantry in it, then !out") end
        end,
        stop = function()
            for _, u in ipairs(selected()) do
                X.backOff(u)
                stop(u)
                u.atk, u.parting, u.chase, u.board = nil, nil, nil, nil
                if AIR[u.kind] then u.home = Vector(u.body:getPos().x, u.body:getPos().y, u.z) end
            end
            for _, b in ipairs(buildings) do if b.sel then b.atk = nil end end
            for _, sh in ipairs(turretList()) do if sh.sel then sh.atk = nil end end
        end,
        clear = function()
            X.clearWrecks()
            for _, u in ipairs(units) do X.drop(u) end
            units, queue, fields, news = {}, {}, {}, {}
            for _, b in ipairs(buildings) do
                for _, e in ipairs(b.out) do X.drop(e.u) end
                for _, o in ipairs(b.riders or {}) do X.drop(o) end
                b.riders = nil
                b.queue, b.ready, b.out, b.doneAt = {}, {}, {}, nil
            end
            sendPanel()
            net.start("zh_wipe")
            net.send(owner())
        end,
        debug = function(_, a)
            local k = a[2] or "all"
            if k == "off" then dbgOn = false return end
            if a[3] == "off" then
                if dbgTypes == "all" then dbgTypes = "nav aim state" end
                dbgTypes = string.replace(dbgTypes, k, "")
            else
                dbgOn = true
                if k == "all" then dbgTypes = "all" elseif not dbgTypes:find(k, 1, true) then dbgTypes = dbgTypes .. " " .. k end
            end
        end,
    }

    commands.s = commands.spawn
    commands.t = function(_, a) X.setView(a[2]) end
    commands.build = commands.b

    hook.add("PlayerSay", "zh_chat", function(ply, text)
        if ply ~= owner() or text:sub(1, 1) ~= "!" then return end
        local a = string.explode(" ", text:sub(2):lower())
        local f = commands[a[1]]
        if not f then return end
        f(ply, a)
        if HideCommands then return "" end
    end)


    local function busy() return cpuAverage() > cpuMax() * CPULimit end
    local ORDER = {"tank", "humvee", "infantry"} -- the two vehicles are the same width

    -- largest size that really gets through: checks the same grid cells the pathfinder uses
    local function fitsAt(gap, line, list)
        for code, name in ipairs(ORDER) do
            local kind = Sizes[name]
            local pad = kind.path * UnitScale / 2
            if gap >= kind.path * UnitScale then
                for k = 2, 18 do
                    local x, y = line[1] + (line[3] - line[1]) * k / 20, line[2] + (line[4] - line[2]) * k / 20
                    local cx, cy = center(cellOf(x, y))
                    local free = cx >= area.x1 + pad and cx <= area.x2 - pad and cy >= area.y1 + pad and cy <= area.y2 - pad
                    for _, blk in ipairs(list) do
                        local box = blk.box
                        if cx >= box[1] - pad and cx <= box[3] + pad and cy >= box[2] - pad and cy <= box[4] + pad
                            and inShape(blk.pts, cx, cy, pad) then free = false break end
                    end
                    if free then return 4 - code end
                end
            end
        end
        return 0
    end

    -- also checks one cell either side along the passage, so the open floor past a corner can't flatter the answer
    local function fits(gap, line, list)
        local dx, dy = line[3] - line[1], line[4] - line[2]
        local len = math.max(math.sqrt(dx * dx + dy * dy), 0.001)
        local ox, oy, best = -dy / len * grid.size, dx / len * grid.size, 3
        for k = -1, 1 do
            best = math.min(best, fitsAt(gap, {line[1] + ox * k, line[2] + oy * k, line[3] + ox * k, line[4] + oy * k}, list))
        end
        return best
    end

    local function bounds(pts)
        local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
        for _, p in ipairs(pts) do
            x1, y1 = math.min(x1, p[1]), math.min(y1, p[2])
            x2, y2 = math.max(x2, p[1]), math.max(y2, p[2])
        end
        return {x1, y1, x2, y2}
    end

    -- nearest point on a shape's walls to x,y
    local function nearestOn(pts, x, y)
        local best, bx, by = math.huge, x, y
        for i = 1, #pts do
            local p, q = pts[i], pts[i % #pts + 1]
            local dx, dy = q[1] - p[1], q[2] - p[2]
            local k = math.clamp(((x - p[1]) * dx + (y - p[2]) * dy) / math.max(dx * dx + dy * dy, 0.001), 0, 1)
            local d = (p[1] + dx * k - x) ^ 2 + (p[2] + dy * k - y) ^ 2
            if d < best then best, bx, by = d, p[1] + dx * k, p[2] + dy * k end
        end
        return math.sqrt(best), bx, by
    end

    -- the line must cross open floor, not run through any shape
    local function openLine(l, list)
        for k = 1, 9 do
            local x, y = l[1] + (l[3] - l[1]) * k / 10, l[2] + (l[4] - l[2]) * k / 10
            for _, c in ipairs(list) do
                local box = c.box
                if x >= box[1] and x <= box[3] and y >= box[2] and y <= box[4] and inShape(c.pts, x, y, 0) then return false end
            end
        end
        return true
    end

    -- every gap between two shapes: the closest spot, plus each corner to the other shape's wall
    local function pairGaps(a, b, list, range)
        local found = {}
        local z = math.min(a.z, b.z) + BlockHeight + 6
        local function add(d, line)
            if d > 2 and d < range and openLine(line, list) then found[#found + 1] = {line, z, fits(d, line, list), d} end
        end
        add(closest(a.pts, b.pts))
        for _, set in ipairs({{a, b}, {b, a}}) do
            if set[1].shape ~= "circle" then
                for _, v in ipairs(set[1].pts) do
                    local d, x, y = nearestOn(set[2].pts, v[1], v[2])
                    add(d, {v[1], v[2], x, y})
                end
            end
        end
        return found
    end

    -- every gap between a shape and the area edge
    local function edgeGaps(b, list, range)
        local found = {}
        local z = b.z + BlockHeight + 6
        local box = b.box
        for _, side in ipairs({{1, area.x1, box[1] - area.x1}, {1, area.x2, area.x2 - box[3]},
            {2, area.y1, box[2] - area.y1}, {2, area.y2, area.y2 - box[4]}}) do
            local axis, edge, nearest = side[1], side[2], side[3]
            if nearest < range then
                for _, p in ipairs(b.pts) do
                    local d = math.abs(p[axis] - edge)
                    -- circles only get their closest spot, other shapes get every corner
                    if d > 2 and d < range and (b.shape ~= "circle" or d < nearest + 0.5) then
                        local line = axis == 1 and {p[1], p[2], edge, p[2]} or {p[1], p[2], p[1], edge}
                        if openLine(line, list) then found[#found + 1] = {line, z, fits(d, line, list), d} end
                    end
                end
            end
        end
        return found
    end

    local function sameSpot(a, b)
        local function near(i, j) return (a[i] - b[j]) ^ 2 + (a[i + 1] - b[j + 1]) ^ 2 < 35 * 35 end
        return (near(1, 1) and near(3, 3)) or (near(1, 3) and near(3, 1))
    end

    local gapCache, gapGrid = {}, nil -- gaps between placed blocks only change when the blocks do
    local function findGaps(preview)
        if grid ~= gapGrid then gapCache, gapGrid = {}, grid end
        local list = {}
        for _, b in ipairs(blocks) do list[#list + 1] = b end
        if preview then preview.box = bounds(preview.pts) list[#list + 1] = preview end
        local out, range = {}, GuideRange * UnitScale

        -- shortest lines win when two would sit on top of each other
        local function keep(found)
            table.sort(found, function(x, y) return x[4] < y[4] end)
            for _, g in ipairs(found) do
                local dup = #out >= 40
                for _, o in ipairs(out) do
                    if dup or sameSpot(g[1], o[1]) then dup = true break end
                end
                if not dup then out[#out + 1] = g end
            end
        end
        local function cached(key, make)
            local found = key and gapCache[key]
            if not found then
                if key and busy() then return end -- work the rest out on a later update
                found = make()
                if key then gapCache[key] = found end
            end
            keep(found)
        end

        -- newest first, so the block being placed always gets its labels
        for i = #list, 1, -1 do
            local a = list[i]
            cached(a ~= preview and "e" .. i, function() return edgeGaps(a, list, range) end)
            for j = i - 1, 1, -1 do
                local b = list[j]
                if #out < 40 and a.box[1] - b.box[3] < range and b.box[1] - a.box[3] < range
                    and a.box[2] - b.box[4] < range and b.box[2] - a.box[4] < range then
                    cached(a ~= preview and i .. "," .. j, function() return pairGaps(a, b, list, range) end)
                end
            end
        end
        return out
    end

    local nextGap = 0
    hook.add("tick", "zh_tick", function()
        local t = timer.curtime()
        -- a few spawns per tick so hologram burst limits aren't hit
        if queue[1] and not busy() then
            local q = table.remove(queue, 1)
            local ok, err = pcall(spawnUnit, q[1], q[2], q[3])
            if ok then units[#units].id = #units else dbg("state", "spawn failed: " .. tostring(err), "spawn") queue = {} end
        end
        factoryTick(t)
        combatTick(t)
        X.airTick(t)
        X.boardTick(t)
X.addonTick(t)
        X.hitTick(t)
        X.barTick(t)
        X.fogTick(t)
        X.menuTick(t)
        sendLines()
        sendSounds()
        if grid then
            for _, f in ipairs(fields) do
                while not f.done and not busy() do growField(f, 100) end
            end
            for i = #fields, 1, -1 do
                if fields[i].done then table.remove(fields, i) end
            end
        end
        if t >= nextBuckets then
            nextBuckets = t + ThinkRate
            rebuildBuckets()
        end
        local n = #units
        for _, o in ipairs(units) do
            if o.goal and o.stopAt and t > o.stopAt then
                o.body:setVel(Vector())
                o.stopAt = nil
            end
        end
        for _ = 1, n do
            if busy() then
                dbg("state", "CPU limit reached, updates spread out", "cpu", 5)
                break
            end
            cursor = cursor % n + 1
            local u = units[cursor]
            if u.goal and not AIR[u.kind] and t >= u.next then think(u, t) end
        end
        if t < nextFx then return end
        nextFx = t + 0.1
        if settingArea and corner then
            local p = aim(owner())
            outline(areaBox, corner, p, Color(255, 210, 60), true)
            sendSize(math.abs(p.x - corner.x), math.abs(p.y - corner.y))
        end
        if dragFrom then outline(dragBox, dragFrom, aim(owner()), SelectColor) end
        if act then
            updateAct(aim(owner()))
            drawAct(Color(255, 210, 60))
            local w = act.hl * 2
            sendSize(w, act.shape == "square" and act.hw * 2 or w)
        end
        if blockMode and grid and t >= nextGap and not busy() and net.getBytesLeft() > 2000 then
            nextGap = t + 0.25
            local preview = act and {pts = act.pts, z = act.z, shape = act.shape}
            local title, hint = tooltip()
            net.start("zh_tip")
            net.writeString(title)
            net.writeString(hint)
            local mine = {}
            for _, b in ipairs(blocks) do
                if not b.building then mine[#mine + 1] = b end
            end
            net.writeUInt(math.min(#mine, 60), 8)
            for i = 1, math.min(#mine, 60) do
                local b = mine[i]
                net.writeInt(math.round(b.c.x), 16)
                net.writeInt(math.round(b.c.y), 16)
                net.writeInt(math.round(b.z + BlockHeight / 2), 16)
            end
            net.send(owner(), true)
            local gaps = findGaps(preview)
            net.start("zh_gaps")
            net.writeUInt(#gaps, 8)
            for _, g in ipairs(gaps) do
                for i = 1, 4 do net.writeInt(math.round(g[1][i]), 16) end
                net.writeInt(math.round(g[2]), 16)
                net.writeUInt(g[3], 2)
            end
            net.send(owner(), true)
        end
        if t >= nextDbg and (want("nav") or want("aim")) and net.getBytesLeft() > 2500 then
            nextDbg = t + 0.5 -- Starfall only allows about 5 kB of net traffic a second
            local lines = {}
            if want("nav") then
                for _, u in ipairs(units) do
                    if u.goal and not AIR[u.kind] and #lines < 50 then lines[#lines + 1] = u end
                end
            end
            net.start("zh_dbg")
            net.writeUInt(#lines, 8)
            for _, u in ipairs(lines) do
                if not u.route or u.routeFor ~= u.goal or (t > u.routeAt and not busy()) then
                    u.route, u.routeFor, u.routeAt = route(u), u.goal, t + 1.5
                end
                local pos = u.body:getPos()
                net.writeEntity(u.body)
                net.writeInt(math.round(pos.z), 16)
                local heading = u.steer and pos + Vector(math.cos(math.rad(u.steer)), math.sin(math.rad(u.steer)), 0) * 60 or u.point or u.goal
                net.writeInt(math.round(heading.x), 16)
                net.writeInt(math.round(heading.y), 16)
                net.writeUInt(#u.route, 4)
                for _, q in ipairs(u.route) do
                    net.writeInt(math.round(q[1]), 16)
                    net.writeInt(math.round(q[2]), 16)
                end
            end
            net.writeBool(mode and want("aim") and true or false)
            net.writeVector(aim(owner()))
            net.send(owner(), true)
        end
        dbg("state", #units .. " units, cpu " .. math.round(cpuAverage() / cpuMax() * 100) .. "%", "load", 5)
    end)

    pcall(enableHud, owner(), true)
else
    ------------------------------------------------ models, built by every player's game
    local meshes, lines, shown, texture = {}, nil, {}, nil
    local asked, busy, tries, at = false, false, 0, 0
    local texts, more, wanted = {}, {}, {} -- model data kept for building team 2's copies

    local function load(file, shader, cutout)
        local m
        local ok, err = pcall(function()
            local using = ModelShader or shader
            m = material.create(using)
            -- starfall's unlit material starts out ignoring depth, which draws the far side over the near one.
            -- 16 keeps only vertex colour. has to come before the cutout settings, which are flags too
            if using == "UnlitGeneric" then m:setInt("$flags", 16) end
            if cutout then
                pcall(function() m:setInt("$alphatest", 1) end)
                pcall(function() m:setFloat("$alphatestreference", 0.5) end)
            end
            m:setTextureURL("$basetexture", AssetBase .. file, function(_, _, _, _, layout)
                if layout then layout(0, 0, 1024, 1024) end
            end)
        end)
        if not ok then pcall(printConsole, "RTS debug [state]: texture error " .. tostring(err)) end
        return m
    end
    texture = load("china_atlas_v1.png", "VertexLitGeneric")
    local units2 = load("china_units2_v1.png", "VertexLitGeneric")
    local turrets = load("turrets_v1.png", "VertexLitGeneric")
    local units3 = load("china_units3_v1.png", "VertexLitGeneric")
    local units4 = load("china_units4_v1.png", "VertexLitGeneric")
    local rotor = load("china_units4_v1.png", "VertexLitGeneric", true) -- see-through between the blades
    local burnt, husk = load("husk_v1.png", "VertexLitGeneric"), {} -- husk: hologram index -> it is a wreck
    local skins = {mig = units4, hlx = units4, ovg = units4, ovs = units4, ovb = units4, bnk = units4, mst = units4, ovl = units3, ecm = units3, out = units3, dzr = units3, trk = units3, hak = units3, lot = units3,
        wf_ = load("china_wf_v1.png", "VertexLitGeneric", true), bar = load("china_bar_v1.png", "VertexLitGeneric", true),
        gat = units2, drg = units2, ifc = units2, nuk = units2, rkt = units2, rg_ = units2, gtw = turrets, pat = turrets, fbs = turrets}
    local BUILDING = {bnk = true, wf_ = true, bar = true, gtw = true, pat = true, fbs = true}
    local files, file = {"china_meshes_v1.txt", "china_buildings_v1.txt", "china_units2_v1.txt", "turrets_v1.txt", "china_units3_v1.txt", "china_units4_v1.txt"}, 1

    local function fetch()
        local url = AssetBase .. files[file]
        if busy or tries >= 5 or timer.curtime() < at then return end
        if not hasPermission("http.get", url) then
            if not asked then
                asked = true
                pcall(setupPermissionRequest, {"http.get"}, "ZH RTS downloads its unit models from GitHub.", true)
            end
            at = timer.curtime() + 1
            return
        end
        if not http.canRequest() then at = timer.curtime() + 0.5 return end
        busy, tries = true, tries + 1
        local function retry(why)
            busy, at = false, timer.curtime() + tries * 2
            pcall(printConsole, "RTS debug [state]: model download failed, " .. tostring(why))
        end
        http.get(url, function(body, _, _, code)
            if code ~= 200 then return retry("HTTP " .. tostring(code)) end
            local out, p = {}, 1
            while p <= #body do
                local e = body:find("\n", p, true) or #body + 1
                out[#out + 1] = body:sub(p, e - 1)
                p = e + 1
            end
            lines, busy, tries, file = out, false, 0, file + 1
        end, retry)
    end

    -- one model per frame, so it stays under the CPU limit
    local function build(text, second)
        local bar = text:find("|", 1, true)
        if not bar then return end
        local name = text:sub(1, bar - 1)
        texts[name] = text
        local blue = (TeamSide == "blue") ~= (second == true)
        local scale = ModelScale * UnitScale
        -- bodies sit half their height below the unit's hologram, everything else is built round its own pivot
        local prefix = name:sub(1, 3)
        local kind = ({inf = "infantry", rg_ = "infantry", rkt = "rocket", apc = "humvee", ecm = "ecm", out = "outpost", dzr = "dozer",
            trk = "truck", hak = "hacker", lot = "lotus", mig = "mig", mst = "outpost"})[prefix] or (name == "tank_hull" and "tank") or (name == "ovl_hull" and "overlord") or (name == "hlx_body" and "helix")
            or ((name:find("_base", 1, true) or name:find("_dep", 1, true)) and ({gat = "gattling", drg = "dragon", ifc = "inferno", nuk = "nuke"})[prefix])
        local drop = kind and Sizes[kind].hei / 2 * UnitScale or 0
        local verts, tri, p = {}, {}, bar + 1
        local cs, sn = math.cos(math.rad(ModelYaw)), math.sin(math.rad(ModelYaw))
        local function turn(x, y, z) return Vector(x * cs - y * sn, x * sn + y * cs, z) end
        local white = Color(255, 255, 255, 255)
        while p <= #text do
            local e = text:find(";", p, true) or #text + 1
            local n, q, item = {}, 1, text:sub(p, e - 1)
            for i = 1, 9 do
                local c = item:find(",", q, true) or #item + 1
                n[i] = tonumber(item:sub(q, c - 1))
                q = c + 1
            end
            local v = n[5]
            if n[9] == 1 and blue then v = v + 0.25 end
            -- unlit models get their shading painted on: tops brightest, then the sides
            local color = white
            if ModelShader == "UnlitGeneric" then
                local facing = math.max(n[8], 0) + math.abs(n[6]) * 0.25
                local k = math.clamp(255 * ModelBright * (1 - ModelShade * (1 - math.min(facing, 1))), 0, 255)
                color = Color(k, k, k, 255)
            end
            tri[#tri + 1] = {pos = turn(n[1] * scale, n[2] * scale, n[3] * scale - drop), normal = turn(n[6], n[7], n[8]), u = n[4], v = v, color = color}
            if #tri == 3 then
                -- both windings, the game's models have single sided parts
                for _, i in ipairs({1, 3, 2}) do
                    local t = tri[i]
                    verts[#verts + 1] = {pos = t.pos, normal = t.normal, u = t.u, v = t.v, color = t.color}
                end
                for _, i in ipairs({1, 2, 3}) do
                    local t = tri[i]
                    verts[#verts + 1] = {pos = t.pos, normal = -t.normal, u = t.u, v = t.v, color = t.color}
                end
                tri = {}
            end
            p = e + 1
            if quotaUsed() > quotaMax() * 0.35 then coroutine.yield() end
        end
        meshes[second and name .. "#2" or name] = mesh.createFromTable(verts)
        pcall(printConsole, "RTS debug [state]: model built " .. name .. ", " .. #verts / 6 .. " triangles")
    end

    local dressed, nextDress, moaned = {}, 0, {} -- hologram index -> its texture, and failures already reported

    local function wear(index, name, team)
        local key = team == 2 and name .. "#2" or name
        local m = meshes[key]
        if not m and team == 2 and texts[name] and not wanted[key] then
            wanted[key] = true
            more[#more + 1] = name
        end
        if not m or index == 0 then return false end
        local e = entity(index)
        if not (e and e:isValid() and e.setMesh) then return false end
        local good, why = pcall(function()
            e:setMesh(m)
            local prefix = name:sub(1, 3)
            dressed[index] = husk[index] and burnt or name:sub(1, 7) == "hlx_rot" and rotor or skins[prefix] or texture
            e:setMeshMaterial(dressed[index])
            local r = (BUILDING[prefix] and 100 or 60) * ModelScale * UnitScale
            e:setRenderBounds(Vector(-r, -r, -r), Vector(r, r, r))
        end)
        if not good and not moaned[name] then
            moaned[name] = true
            pcall(printConsole, "RTS debug [state]: can't put the model on " .. name .. ", " .. tostring(why))
        end
        return good -- anything that failed is tried again next frame
    end

    local boxes = {}
    local PIECE = 1000 -- longest single piece of a line
    local function dropBox(id)
        for _, h in ipairs(boxes[id] or {}) do h:remove() end
        boxes[id] = nil
    end
    net.receive("zh_lines", function()
        for _ = 1, net.readUInt(8) do
            local id = net.readUInt(16)
            if not net.readBool() then
                dropBox(id)
            else
                local pos = Vector(net.readFloat(), net.readFloat(), net.readFloat())
                local size = Vector(net.readFloat(), net.readFloat(), net.readFloat())
                local yaw = net.readFloat()
                local col = Color(net.readUInt(8), net.readUInt(8), net.readUInt(8), net.readUInt(8))
                -- cut long lines into pieces along their length
                local alongY = size.y > size.x
                local len = alongY and size.y or size.x
                local n = math.max(1, math.ceil(len / PIECE))
                local rad = math.rad(yaw + (alongY and 90 or 0))
                local step = Vector(math.cos(rad), math.sin(rad), 0) * (len / n)
                local part = alongY and Vector(size.x, len / n, size.z) or Vector(len / n, size.y, size.z)
                local set = boxes[id] or {}
                boxes[id] = set
                for i = 1, n do
                    local at = pos + step * (i - (n + 1) / 2)
                    local good, why = pcall(function()
                        if set[i] then
                            set[i]:setPos(at)
                            set[i]:setAngles(Angle(0, yaw, 0))
                            set[i]:setScale(part / 12)
                        else
                            set[i] = hologram.create(at, Angle(0, yaw, 0), "models/holograms/cube.mdl", part / 12)
                        end
                        set[i]:setColor(col)
                        set[i]:setRenderBounds(part * -0.5, part * 0.5)
                    end)
                    if not good then
                        pcall(printConsole, "RTS debug [state]: can't draw a line, " .. tostring(why))
                        break
                    end
                end
                for i = #set, n + 1, -1 do
                    set[i]:remove()
                    set[i] = nil
                end
            end
        end
    end)

    -- one mono 3d channel per sound file, moved to wherever the shot is, so left and right are right
    local voices, voiceCount = {}, 0
    local VOICES = 18 -- starfall allows 20 at once

    local function play(v, range, pos)
        pcall(function()
            v.ch:setVolume(SoundVolume)
            v.ch:setPos(pos)
            v.ch:setFade(50, math.max(range, 200), true) -- rechecked every frame while it plays, silent past range
            v.ch:setPitch(0.94 + math.random() * 0.12)
            v.ch:setTime(0)
            v.ch:play()
        end)
    end

    local function voice(path, range, pos)
        local t, v = timer.curtime(), voices[path]
        if v then
            if v.ch and t - v.used > 0.06 then v.used = t play(v, range, pos) end
            return true
        end
        if not hasPermission("bass.loadFile") then return false end
        if voiceCount >= VOICES then
            -- drop whichever sound has been quiet longest
            local old
            for p, q in pairs(voices) do if q.ch and (not old or q.used < voices[old].used) then old = p end end
            if not old then return true end
            pcall(function() voices[old].ch:stop() end)
            voices[old], voiceCount = nil, voiceCount - 1
        end
        v = {used = t}
        voices[path], voiceCount = v, voiceCount + 1
        local good = pcall(bass.loadFile, "sound/" .. path, "3d mono noplay", function(ch, err, why)
            if not ch then
                pcall(printConsole, "RTS debug [state]: sound " .. path .. " failed, " .. tostring(why))
                return
            end
            v.ch = ch
            play(v, range, pos)
        end)
        if not good then
            voices[path], voiceCount = nil, voiceCount - 1
            return false
        end
        return true
    end

    -- what the fog view hides. it is put back on all the time, the game can switch drawing back on by itself
    local hidden = {}
    net.receive("zh_fog", function()
        local now = {}
        for _ = 1, net.readUInt(10) do now[net.readUInt(16)] = true end
        for index in pairs(hidden) do
            local e = not now[index] and entity(index)
            if e and e:isValid() then pcall(function() e:setNoDraw(false) end) end
        end
        hidden = now
    end)
    local nextHide = 0
    hook.add("think", "zh_hide", function()
        if timer.curtime() < nextHide then return end
        nextHide = timer.curtime() + 0.05
        for index in pairs(hidden) do
            local e = entity(index)
            if e and e:isValid() then pcall(function() e:setNoDraw(true) end) end
        end
    end)

    net.receive("zh_snd", function()
        for _ = 1, net.readUInt(8) do
            local e, path, range = entity(net.readUInt(16)), net.readString(), net.readUInt(16)
            if e and e:isValid() and not hidden[e:entIndex()] then
                local away = e:getPos() - eyePos()
                local d = away:getLength()
                if d < range then
                    local loud = SoundVolume * (1 - d / range) ^ 1.5
                    if not voice(path, range, e:getPos()) then
                        -- no permission for that, the game's own sound will have to do
                        pcall(function() e:emitSound(path, 90, 100, loud) end)
                    end
                end
            end
        end
    end)

    net.receive("zh_units", function()
        for _ = 1, net.readUInt(8) do
            local body, top, gun, kind = net.readUInt(16), net.readUInt(16), net.readUInt(16), KINDS[net.readUInt(5)]
            local team = net.readUInt(2)
            local parts = {}
            if top ~= 0 then parts[#parts + 1] = {top, PARTS[kind][2]} end
            if gun ~= 0 then parts[#parts + 1] = {gun, PARTS[kind][3]} end
            husk[body], husk[top], husk[gun] = nil, nil, nil
            shown[body] = {kind = kind, team = team, parts = parts, walked = 0, stage = 0}
        end
    end)
    net.receive("zh_anim", function()
        for _ = 1, net.readUInt(8) do
            local s, code = shown[net.readUInt(16)], net.readUInt(4)
            if s then
                if code == 1 then s.fireUntil = timer.curtime() + 0.35 else s.stage = code - 8 end
            end
        end
    end)

    local bars = {} -- hologram index -> health left
    net.receive("zh_hp", function()
        for _ = 1, net.readUInt(6) do
            local index, left, high = net.readUInt(16), net.readUInt(8), net.readUInt(12)
            local big, team = net.readBool(), net.readUInt(2)
            bars[index] = left > 0 and {left = left / 200, high = high, big = big, team = team} or nil
        end
    end)

    net.receive("zh_dead", function()
        for _ = 1, net.readUInt(6) do
            local index = net.readUInt(16)
            husk[index] = true
            if shown[index] then shown[index].dead = true end
            if dressed[index] then
                dressed[index] = burnt
                local e = entity(index)
                if e and e:isValid() then pcall(function() e:setMeshMaterial(burnt) end) end
            end
        end
    end)

    net.receive("zh_parts", function()
        for _ = 1, net.readUInt(8) do
            local index, name, team, body = net.readUInt(16), net.readString(), net.readUInt(2), net.readUInt(16)
            if index ~= 0 then
                husk[index] = nil
                if name == "mast" then
                    shown[index] = {kind = "mast", team = team, body = body, parts = {}, up = 0}
                else
                    shown[index] = {kind = "building", team = team, mesh = name, parts = {}, walked = 0}
                end
            end
        end
    end)

    local nextAnim, job = 0, nil
    hook.add("think", "zh_models", function()
        -- some models have come up without their texture, so put them all back on every second
        if timer.curtime() >= nextDress then
            nextDress = timer.curtime() + 1
            for index, skin in pairs(dressed) do
                local e = entity(index)
                if e and e:isValid() then
                    local good, why = pcall(function() e:setMeshMaterial(skin) end)
                    if not good and not moaned[index] then
                        moaned[index] = true
                        pcall(printConsole, "RTS debug [state]: texture won't go on, " .. tostring(why))
                    end
                else
                    dressed[index] = nil
                end
            end
        end
        if job then
            if coroutine.status(job) == "dead" then
                job = nil
            else
                local good, why = coroutine.resume(job)
                if good == false then
                    pcall(printConsole, "RTS debug [state]: model error " .. tostring(why))
                    job = nil
                end
            end
        elseif lines then
            local text = table.remove(lines, 1)
            if text then job = coroutine.create(function() build(text) end) else lines = nil end
        elseif more[1] then
            local name = table.remove(more, 1)
            job = coroutine.create(function() build(texts[name], true) end)
        elseif files[file] then
            fetch()
        end
        local t = timer.curtime()
        if t < nextAnim then return end
        nextAnim = t + 0.05
        for index, s in pairs(shown) do
            local e = entity(index)
            if not (e and e:isValid()) then
                s.gone = s.gone or t
                if t > s.gone + 5 then shown[index] = nil end
            else
                s.gone = nil
                local pos, want = e:getPos(), s.mesh or (PARTS[s.kind] or {})[1]
                if s.kind == "mast" then
                    -- folds away while the truck drives, unfolds and turns its dish once it has stopped
                    local body = entity(s.body)
                    local at = body and body:isValid() and body:getPos()
                    if at then
                        if s.pos and (at - s.pos):getLength() > 0.3 then s.stopped = t + 0.4 end
                        s.pos = at
                    end
                    local driving = s.stopped and t < s.stopped
                    s.up = math.clamp(s.up + (driving and -0.05 or 0.05) / 1.3, 0, 1)
                    want = s.up < 1 and "mst_up" .. math.min(math.floor(s.up * 4), 3) or "mst_on" .. math.floor(t * 3) % 16
                elseif s.kind == "nuke" then
                    want = s.stage >= 4 and "nuk_base" or "nuk_dep" .. s.stage
                elseif INFANTRY[s.kind] then
                    -- the walk cycle follows the distance covered
                    local moved = s.pos and (pos - s.pos):getLength() or 0
                    if moved > 0.3 then
                        s.walked, s.moving = s.walked + moved, t + 0.3
                    end
                    if s.moving and t < s.moving then want = ({rocket = "rkt_run", hacker = "hak_run", lotus = "lot_run", infantry = "inf_run"})[s.kind] .. (math.floor(s.walked / (7 * UnitScale)) % 6 + 1) end
                    if s.fireUntil and t < s.fireUntil then want = s.kind == "rocket" and "rkt_fire" or "rg_fire" end
                    s.pos = pos
                end
                if (not s.dead or not s.on) and s.on ~= want and wear(index, want, s.team) then s.on = want end
                for _, part in ipairs(s.parts) do
                    if not part.on then part.on = wear(part[1], part[2], s.team) end
                end
            end
        end
    end)
    net.receive("zh_blds", function()
        for _ = 1, net.readUInt(6) do
            local kind = BKINDS[net.readUInt(3)]
            local f = FACTORY[kind]
            local body, team = net.readUInt(16), net.readUInt(2)
            local ids = {net.readUInt(16), net.readUInt(16), net.readUInt(16)}
            husk[body] = nil
            shown[body] = {kind = "building", team = team, mesh = f.mesh, parts = {}, walked = 0}
            for i, d in ipairs(ids) do
                if d ~= 0 then
                    local name = f.turret and PARTS[kind][i + 1] or f.doors[i][1]
                    husk[d] = nil
                    shown[d] = {kind = "building", team = team, mesh = name, parts = {}, walked = 0}
                end
            end
        end
    end)
    net.start("zh_hello")
    net.send()

    if player() ~= owner() then return end
    local mode, lines, cur, curOn, seen = false, {}, Vector(), false, 0
    local blockShape = ""
    net.receive("zh_block", function() blockShape = net.readString() end)
    net.receive("zh_wipe", function() lines = {} end)
    net.receive("zh_dbg", function()
        lines = {}
        for i = 1, net.readUInt(8) do
            local ent, z = net.readEntity(), net.readInt(16)
            local l = {ent = ent, head = Vector(net.readInt(16), net.readInt(16), z), pts = {}}
            for j = 1, net.readUInt(4) do l.pts[j] = Vector(net.readInt(16), net.readInt(16), z) end
            lines[i] = l
        end
        curOn = net.readBool()
        cur = net.readVector()
        seen = timer.curtime()
    end)
    local shots, shotsSeen = {}, 0
    net.receive("zh_shots", function()
        shots = {}
        for i = 1, net.readUInt(8) do
            shots[i] = {Vector(net.readInt(16), net.readInt(16), net.readInt(16)), Vector(net.readInt(16), net.readInt(16), net.readInt(16))}
        end
        shotsSeen = timer.curtime()
    end)
    hook.add("postdrawopaquerenderables", "zh_dbgdraw", function()
        if timer.curtime() < shotsSeen + 1 then
            render.setMaterial()
            render.setColor(Color(255, 140, 40))
            for _, l in ipairs(shots) do render.draw3DLine(l[1], l[2]) end
        end
        if timer.curtime() > seen + 1 then return end
        render.setMaterial() -- no argument = flat colour
        if AIDebugThroughWalls then render.depthRange(0, 0.01) end -- squash depth so it draws over walls
        for _, l in ipairs(lines) do
            -- the path starts on the unit itself, then runs through each bend to where it will stop
            local from = l.ent and l.ent:isValid() and l.ent:getPos() or l.pts[1]
            render.setColor(Color(60, 230, 90))
            render.draw3DLine(from, l.head)
            render.setColor(Color(50, 110, 255))
            for i = 2, #l.pts do
                render.draw3DLine(from, l.pts[i])
                from = l.pts[i]
            end
            render.draw3DSphere(from, 6, 6, 6)
        end
        if curOn then
            render.setColor(Color(255, 50, 50))
            render.draw3DSphere(cur, 4, 8, 8)
        end
        render.depthRange(0, 1)
    end)
    local sizeW, sizeD = 0, 0
    net.receive("zh_size", function() sizeW, sizeD = net.readUInt(17), net.readUInt(17) end)
    local gaps, gapSeen = {}, 0
    local GAP = {[0] = {"too tight", Color(255, 70, 60)}, {"red guard", Color(255, 150, 40)}, {"vehicles", Color(255, 225, 60)}, {"vehicles", Color(80, 235, 90)}}
    net.receive("zh_gaps", function()
        gaps = {}
        for i = 1, net.readUInt(8) do
            local a = {net.readInt(16), net.readInt(16), net.readInt(16), net.readInt(16)}
            local z = net.readInt(16)
            gaps[i] = {Vector(a[1], a[2], z), Vector(a[3], a[4], z), net.readUInt(2)}
        end
        gapSeen = timer.curtime()
    end)
    local function drawGaps()
        if blockShape == "" or timer.curtime() > gapSeen + 1 then return end
        for _, g in ipairs(gaps) do
            local a, b, info = g[1]:toScreen(), g[2]:toScreen(), GAP[g[3]]
            local m = ((g[1] + g[2]) / 2 + Vector(0, 0, 14)):toScreen()
            render.setColor(info[2])
            if a.visible and b.visible then
                render.drawLine(a.x, a.y, b.x, b.y)
                render.drawRect(a.x - 3, a.y - 3, 6, 6)
                render.drawRect(b.x - 3, b.y - 3, 6, 6)
            end
            if m.visible then
                local w = #info[1] * 8 + 10
                render.setColor(Color(0, 0, 0, 190))
                render.drawRect(m.x - w / 2, m.y - 18, w, 18)
                render.setColor(info[2])
                render.drawSimpleText(m.x, m.y - 17, info[1], 1)
            end
        end
    end
    local tip, hint, dots, tipSeen = "", "", {}, 0
    net.receive("zh_tip", function()
        tip, hint = net.readString(), net.readString()
        dots = {}
        for i = 1, net.readUInt(8) do dots[i] = Vector(net.readInt(16), net.readInt(16), net.readInt(16)) end
        tipSeen = timer.curtime()
    end)
    local function drawTip()
        if blockShape == "" or timer.curtime() > tipSeen + 1 then return end
        render.setColor(Color(255, 255, 255))
        for _, d in ipairs(dots) do
            local p = d:toScreen()
            if p.visible then render.drawRect(p.x - 4, p.y - 4, 8, 8) end
        end
        local sw, sh = render.getResolution()
        local x, y = sw / 2, sh / 2 + 24
        local w = math.max(#hint, #tip) * 8 + 16
        render.setColor(Color(0, 0, 0, 200))
        render.drawRect(x - w / 2, y, w, 40)
        render.setColor(Color(255, 210, 60))
        render.drawSimpleText(x, y + 3, tip, 1)
        render.setColor(Color(255, 255, 255))
        render.drawSimpleText(x, y + 21, hint, 1)
    end
    local panel = nil
    net.receive("zh_panel", function()
        if not net.readBool() then panel = nil return end
        local p = {pos = net.readVector(), exit = net.readVector(), count = {}}
        local k = net.readUInt(2)
        if k == 3 then
            p.title, p.list = net.readString(), {}
            for i = 1, net.readUInt(5) do p.list[i] = KINDS[net.readUInt(5)] p.count[i] = 0 end
            p.ent, p.drop = net.readUInt(16), net.readUInt(16) / 10
            panel = p
            return
        end
        p.kind = k == 2 and "ov" or k == 1 and "wf" or "bar"
        for i = 1, #FACTORY[p.kind].units do p.count[i] = net.readUInt(6) end
        local left = net.readUInt(8) / 10
        p.doneAt = left > 0 and timer.curtime() + left or nil
        if k == 2 then p.ent, p.drop = net.readUInt(16), net.readUInt(16) / 10 end
        panel = p
    end)

    -- the add-on menu rides along with its tank
    local function ride()
        local e = panel.ent and entity(panel.ent)
        -- buildings stay put, and are sent with no drop
        if e and e:isValid() and panel.drop > 0 then
            panel.pos = e:getPos() - Vector(0, 0, panel.drop)
            panel.exit = panel.pos
        end
    end

    local icons = {addgat = 17, addspeaker = 18, addbunker = 19,
        infantry = 0, tank = 1, humvee = 2, rocket = 3, gattling = 4, dragon = 5, inferno = 6, nuke = 7,
        overlord = 8, ecm = 9, outpost = 10, dozer = 11, truck = 12, hacker = 13, lotus = 14, mig = 15, helix = 16} -- position in the portraits, rows of eight
    local cameo = load("china_cameos_v5.png", "UnlitGeneric")

    local function quad(c, right, x, y, w, h, u1, u2, v1, v2)
        local function at(px, py, u, v)
            local p = c + right * px
            return {p.x, p.y, c.z + py, u, v}
        end
        render.draw3DQuadUV(at(x, y + h, u1, v1), at(x + w, y + h, u2, v1), at(x + w, y, u2, v2), at(x, y, u1, v2))
    end

    local function flat(c, right, x, y, w, h)
        local a, b = c + right * x, c + right * (x + w)
        local low, high = Vector(0, 0, y), Vector(0, 0, y + h)
        render.draw3DQuad(a + high, b + high, b + low, a + low)
    end

    local panelFail = false
    hook.add("postdrawopaquerenderables", "zh_panel", function()
        if not panel then return end
        local good, why = pcall(function()
            ride()
            local list = panel.list or FACTORY[panel.kind].units
            local c, n, right = panelBasis(panel.pos, eyePos())
            local k = PanelScale * UnitScale
            local x1 = buttonRect(1, #list)
            render.depthRange(0, 0.01)
            render.setMaterial()
            render.setColor(Color(10, 20, 35, 215))
            flat(c, right, x1 - 6 * k, -36 * k, -2 * x1 + 12 * k, 66 * k + (math.ceil(#list / 6) - 1) * 54 * k)
            for i, name in ipairs(list) do
                local x, y, w, h = buttonRect(i, #list)
                render.setMaterial()
                render.setColor(Color(90, 170, 255))
                flat(c, right, x - 1.5 * k, y - 1.5 * k, w + 3 * k, h + 3 * k)
                render.setColor(Color(255, 255, 255))
                if cameo then render.setMaterial(cameo) end
                local col, row = icons[name] % 8, math.floor(icons[name] / 8)
                quad(c, right, x, y, w, h, col / 8, (col + 1) / 8, row / 3, (row + 1) / 3)
            end
            render.setMaterial()
            if panel.doneAt then
                local done = math.clamp(1 - (panel.doneAt - timer.curtime()) / BuildSeconds, 0, 1)
                render.setColor(Color(40, 45, 55))
                flat(c, right, x1, -33 * k, -2 * x1, 5 * k)
                render.setColor(Color(90, 255, 120))
                flat(c, right, x1, -33 * k, -2 * x1 * done, 5 * k)
            end
            if AIDebugThroughWalls then
                render.setColor(Color(255, 210, 60))
                render.draw3DSphere(panel.exit, 5, 6, 6)
                render.draw3DLine(panel.pos, panel.exit)
            end
            render.depthRange(0, 1)
        end)
        if not good then
            render.depthRange(0, 1)
            if not panelFail then
                panelFail = true
                pcall(printConsole, "RTS debug [state]: build menu draw error " .. tostring(why))
            end
        end
    end)

    local function drawPanelText()
        if not panel then return end
        local f = FACTORY[panel.kind]
        local list = panel.list or f.units
        local c, n, right = panelBasis(panel.pos, eyePos())
        local k = PanelScale * UnitScale
        local top = (c + Vector(0, 0, (40 + (math.ceil(#list / 6) - 1) * 54) * k)):toScreen()
        if top.visible then
            render.setColor(Color(255, 210, 60))
            render.drawSimpleText(top.x, top.y - 16, panel.title or f.name, 1)
        end
        -- name the button being aimed at, and count what is queued under each
        local eye, dir = eyePos(), player():getAimVector()
        local facing = dir.x * n.x + dir.y * n.y
        local u, v = 1e9, 0
        if facing < -0.001 then
            local at = eye + dir * (((c.x - eye.x) * n.x + (c.y - eye.y) * n.y) / facing)
            u, v = (at.x - c.x) * right.x + (at.y - c.y) * right.y, at.z - c.z
        end
        for i, name in ipairs(list) do
            local x, y, w, h = buttonRect(i, #list)
            local under = (c + right * (x + w / 2) + Vector(0, 0, y + 4 * k)):toScreen()
            if under.visible then
                local over = u >= x and u <= x + w and v >= y and v <= y + h
                local text = over and UNITNAME[name] or ""
                if panel.count[i] > 0 then text = text .. (over and "  " or "") .. "x" .. panel.count[i] end
                if text ~= "" then
                    local tw = #text * 7 + 8
                    render.setColor(Color(0, 0, 0, 200))
                    render.drawRect(under.x - tw / 2, under.y + 8, tw, 17)
                    render.setColor(Color(255, 255, 255))
                    render.drawSimpleText(under.x, under.y + 8, text, 1)
                end
            end
        end
    end

    local help = {"!b wf|bar|bunker|gat|pat|fb", "right click carrier: get in", "!out  unload   !addon gat|speaker|bunker", "!target [r] square|circle|triangle", "!target del|clear", "right click a target: attack", "click building: build menu", "!b del|clear  remove buildings", "!rts  command mode on/off", "!area  click two map corners", "!s [1|2] rg|th|bm|ov|.. [n]", "!b [1|2] wf|bar|..  by team", "left click / drag  select (shift adds)", "right click  move", "!block square|circle|triangle", "!block again to stop, undo, clear", "block dot: L move, R rotate", "carrying a block: R deletes", "!stop   !clear   !debug", "!t 1|2|3  team view, 3 is all"}
    local function drawBars()
        for index, b in pairs(bars) do
            local e = entity(index)
            if e and e:isValid() and not (hidden and hidden[index]) then
                local at = (e:getPos() + Vector(0, 0, b.high)):toScreen()
                if at.visible then
                    local w, h = BarWidth * (b.big and 2 or 1), BarHeight
                    local x, y = math.floor(at.x - w / 2), math.floor(at.y - h)
                    render.setColor(Color(0, 0, 0, 230))
                    render.drawRect(x - 1, y - 1, w + 2, h + 2)
                    render.setColor(b.team == 2 and Color(235, 60, 50) or Color(70, 230, 80))
                    render.drawRect(x, y, math.max(1, math.floor(w * b.left)), h)
                end
            end
        end
    end

    hook.add("drawhud", "zh_hud", function()
        drawBars()
        drawGaps()
        drawTip()
        drawPanelText()
        render.setColor(Color(0, 0, 0, 225))
        render.drawRect(10, 10, 300, 30 + #help * 18)
        render.setColor(mode and Color(90, 255, 120) or Color(255, 255, 255))
        render.drawSimpleText(18, 16, blockShape ~= "" and ("PLACING " .. blockShape .. " BLOCKS") or mode and "COMMAND MODE" or "RTS (!rts to start)")
        render.setColor(Color(255, 255, 255))
        for i, s in ipairs(help) do render.drawSimpleText(18, 16 + i * 18, s) end
        if sizeW > 0 or sizeD > 0 then
            local y = 46 + #help * 18
            render.setColor(Color(0, 0, 0, 225))
            render.drawRect(10, y, 300, 28)
            render.setColor(Color(255, 210, 60))
            render.drawSimpleText(18, y + 6, "Size: " .. sizeW .. " x " .. sizeD .. " units")
        end
    end)
end
-- ZH RTS body rev42
