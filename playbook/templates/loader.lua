
-- Everything below downloads the mech's code from GitHub and runs it, so this chip stays small and rarely needs re-pasting.
-- Only the settings above live here. New settings added in later versions are in the downloaded code with their own defaults.
CodeBase = "@@CODEBASE@@"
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
    ldrGet(CodeBase .. "latest.txt?t=" .. os.time(), function(body)
        local stem = CodePin ~= "" and CodePin or string.match(body, "^%s*([%w_%.%-]+)")
        if not stem then return ldrFail("the version list did not download right.") end
        ldrLoad(stem)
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
