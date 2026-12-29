-- Model only the game APIs the packaged mod is allowed to use.
local dst = arg[1] == "dst"
package.path = "./scripts/?.lua"
package.cpath = ""
local function run(file, env)
    setfenv(assert(loadfile(file)), env)()
end

local meta = {}
run("modinfo.lua", meta)
assert(meta.api_version == (dst and 10 or 6))
assert(meta.dst_compatible == dst)
assert(meta.name and meta.description and meta.version)
if dst then
    assert(meta.client_only_mod and meta.all_clients_require_mod == false)
else
    assert(meta.dont_starve_compatible and meta.reign_of_giants_compatible)
end
local settings = {}
for _, option in ipairs(meta.configuration_options) do
    settings[option.name] = option.default
    local found = false
    for _, choice in ipairs(option.options) do
        if choice.data == option.default then found = true end
    end
    assert(found, "default missing from " .. option.name)
end
assert(settings.mode == "guide" and settings.language == "zh")

local now, cave, dead, ghost, lunacy = 1, false, false, false, false
local clock = { cycles = 0, phase = "day" }
function clock:IsNight() return self.phase == "night" end
function clock:IsDusk() return self.phase == "dusk" end
function clock:GetNumCycles() return self.cycles end
local world = { state = clock }
function world:IsCave() return cave end
function world:HasTag(tag) return tag == "cave" and cave end

local function meter()
    return { value = 1, GetPercent = function(self) return self.value end }
end
local stats = { health = meter(), hunger = meter(), sanity = meter() }
function stats.health:IsDead() return dead end
function stats.sanity:IsLunacyMode() return lunacy end
local player = {
    valid = true,
    replica = dst and stats or nil,
    components = not dst and stats or nil,
}
function player:IsValid() return self.valid end
function player:HasTag(tag) return tag == "playerghost" and ghost end

local labels = 0
package.preload["widgets/text"] = function()
    return function(font, size)
        assert(font and size > 0)
        labels = labels + 1
        local label = { inst = {} }
        function label:SetHAnchor(x) assert(x == "middle") end
        function label:SetVAnchor(y) assert(y == "top") end
        function label:SetScaleMode(mode) assert(mode == "proportional") end
        function label:SetPosition(x, y) assert(x == 0 and y < 0) end
        function label:SetClickable(value) assert(not value) end
        function label:SetColour(r, g, b, a) assert(r and g and b and a) end
        function label:SetString(message) self.message = message end
        function label:Hide() self.visible = false end
        function label:Show() self.visible = true end
        function label.inst:DoPeriodicTask(interval, fn, delay)
            assert(interval == 1 and delay == 1 and not self.tick)
            self.tick = fn
        end
        return label
    end
end

local G = {
    require = require, GetTime = function() return now end, BODYTEXTFONT = "font",
    ANCHOR_TOP = "top", ANCHOR_MIDDLE = "middle", SCALEMODE_PROPORTIONAL = "proportional",
}
if dst then
    G.TheNet = { IsDedicated = function() return false end }
    G.TheWorld, G.ThePlayer = world, player
    -- The server must exit before loading any widget module.
    run("modmain.lua", { GLOBAL = { TheNet = { IsDedicated = function() return true end } } })
else
    G.GetClock = function() return clock end
    G.GetWorld = function() return world end
    G.GetPlayer = function() return player end
end

local function create_hud()
    local attach
    run("modmain.lua", {
        GLOBAL = G,
        GetModConfigData = function(key) return assert(settings[key]) end,
        AddClassPostConstruct = function(path, callback)
            assert(path == "widgets/controls" and not attach)
            attach = callback
        end,
    })
    local controls = {}
    local parent = { AddChild = function(_, child) return child end }
    if dst then
        controls.top_root, controls.owner = parent, player
    else
        controls.AddChild = parent.AddChild
    end
    local before = labels
    attach(controls)
    attach(controls)
    assert(labels == before + 1, "duplicate guide label")
    local label = assert(controls.smallling_guide)
    assert(not label.visible)
    return controls, label
end

local passed = 0
local controls, label = create_hud()
local function tick(expected)
    label.inst.tick()
    if expected then
        assert(label.visible and label.message:find(expected, 1, true),
            "missing " .. expected .. " at " .. now .. "s")
    else
        assert(not label.visible, "unexpected message at " .. now .. "s")
    end
    now = now + 1
    passed = passed + 1
end

tick("第一天")
clock.phase = "dusk"
tick("火把")
cave = true
clock.phase = "night"
tick(nil)
stats.hunger.value = 0.15
tick("饥饿")
ghost = true
tick(nil)
ghost, dead = false, true
tick(nil)
dead, stats.hunger.value = false, 0.8
stats.sanity.value, lunacy = 0.05, true
tick(nil)
lunacy = false
tick("理智")
stats.health.value = 0.2
tick("生命")
player.valid = false
tick(nil)
player.valid, cave = true, false
stats.health.value, stats.sanity.value = 1, 1
tick("光源")
if dst then
    G.ThePlayer = nil
    tick(nil)
    G.ThePlayer = player
    controls.owner = {}
    tick(nil)
    controls.owner = player
end

settings.mode, settings.language = "alerts", "en"
controls, label = create_hud()
clock.phase, clock.cycles = "day", 1
tick(nil)
local hunger = stats.hunger
stats.hunger = nil
tick(nil)
stats.hunger = hunger
stats.hunger.value = 0/0
tick(nil)
stats.hunger.value = 0
tick("Hungry")
now = now + 8
tick(nil)
assert(stats.hunger.value == 0 and stats.health.value == 1, "mod changed player stats")
print(("%s ZIP: metadata, isolated Lua load and %d HUD checks passed"):format(arg[1]:upper(), passed))
