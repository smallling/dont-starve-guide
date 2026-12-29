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
assert(meta.icon == "modicon.tex" and meta.icon_atlas == "modicon.xml")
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
assert(settings.mode == "guide" and settings.language == "zh" and settings.pin_key == "F7")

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

local labels = {}
package.preload["widgets/text"] = function()
    return function(font, size)
        assert(font and size > 0)
        local label = { inst = {} }
        labels[#labels + 1] = label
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

local screen = { name = "HUD", chat = false, focus = false }
function screen:IsChatInputScreenOpen() return self.chat end
function screen:HasInputFocus() return self.focus end
local keys, registrations = {}, 0
local G = {
    EQUIPSLOTS = { HANDS = "hands", BODY = "body", HEAD = "head" },
    TheFrontEnd = { GetActiveScreen = function() return screen end },
    KEY_F7 = 288, KEY_F8 = 289,
    TheInput = { AddKeyDownHandler = function(_, code, fn)
        registrations = registrations + 1
        keys[code] = fn
    end },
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
    local before = #labels
    attach(controls)
    attach(controls)
    assert(#labels == before + 2, "must attach exactly one title and one detail")
    local label, detail = assert(controls.smallling_guide), labels[before + 2]
    assert(label == labels[before + 1] and not label.visible and not detail.visible)
    screen.controls = controls
    return controls, label, detail, attach
end

local passed = 0
local controls, label, detail, attach = create_hud()
local function tick(expected, instruction)
    label.inst.tick()
    if expected then
        assert(label.visible and label.message:find(expected, 1, true),
            "missing " .. expected .. " at " .. now .. "s")
    else
        assert(not label.visible, "unexpected message at " .. now .. "s")
    end
    if instruction then
        assert(detail.visible and detail.message:find(instruction, 1, true),
            "missing instruction " .. instruction .. " at " .. now .. "s")
    else
        assert(not detail.visible, "stale instruction at " .. now .. "s")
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

-- Use the same inventory contract as the game. Has includes backpack and cursor
-- stacks. Supplying checkallcontainers=true would accidentally count open chests.
local counts, overflow, equipped = {}, {}, {}
local scans = 0
local inventory = { classified = {} }
function inventory:Has(name, amount, all_containers)
    assert(not all_containers, "must not count other players' storage")
    scans = scans + 1
    local count = (counts[name] or 0) + (overflow[name] or 0)
    return count >= amount, count
end
function inventory:GetEquippedItem(slot) return equipped[slot] end
local tech, buffered, known, discount = { SCIENCE = 0 }, {}, false, 1
local builder = {}
function builder:IsBuildBuffered(name) return buffered[name] end
function builder:KnowsRecipe(name) return name == "backpack" and known end
local function round(n) return math.floor(n + 0.5) end
if dst then
    world.ismastersim = false
    function builder:GetTechTrees() return tech end
    function builder:IngredientMod() return discount end
    G.RoundBiasedUp = round
else
    builder.accessible_tech_trees, builder.ingredientmod = tech, discount
    G.RoundUp = round
end
stats.inventory, stats.builder = inventory, builder
clock.phase = "day"
tick("还缺 1 根树枝、1 块燧石", "小树苗")
assert(detail.message:find("F7 常驻", 1, true))
counts.twigs = 1
tick("还缺 1 块燧石", "地上")
counts.flint = 1
tick("斧头  ·  材料已齐", "做斧头")
equipped.hands = { prefab = "axe" }
counts.twigs, counts.flint = 0, 0
tick("镐子", "小树苗")
counts.twigs, overflow.twigs, counts.flint = 1, 1, 2
tick("镐子  ·  材料已齐", "矿石")
equipped.hands, counts.axe = { prefab = "goldenpickaxe" }, 1
counts.log, overflow.log, counts.rocks = 2, 1, 4
tick("还缺 1 根木头、1 个金块", "砍树")
overflow.log = 2
tick("还缺 1 个金块", "金色纹路")
counts.goldnugget = 1
tick("科学机器  ·  材料已齐", "营地")
buffered.researchlab = true
counts, overflow, equipped = {}, {}, {}
tick("科学机器已预制", "解锁背包")
buffered.researchlab, tech.SCIENCE = false, 1
tick("还缺 4 份草、4 根树枝", "草丛")
tech.SCIENCE, counts.cutgrass, counts.twigs = 0, 4, 4
tick("背包  ·  材料已齐", "回到科学机器")
known = true
tick("背包  ·  材料已齐", "装备")
equipped.body = { prefab = "backpack" }
tick("开局目标完成", "照明")
clock.phase = "dusk"
tick("火把  ·  材料已齐", "天黑")
equipped.hands = { prefab = "torch" }
tick("已有随身光源", "燃料")
equipped.hands, counts.twigs, counts.log = nil, 0, 2
tick("营火", "空地")
buffered.campfire = true
tick("营火已预制", "空地")
buffered.campfire, clock.phase, counts.log, counts.cutgrass = false, "night", 0, 0
tick("火把  ·  还缺", "不要摸黑")
local lit = true
if dst then
    function player:IsInLight() return lit end
else
    player.LightWatcher = { IsInLight = function() return lit end }
end
tick("当前有光", "离开亮处")
lit = false
tick("火把  ·  还缺", "不要摸黑")
equipped.head = { prefab = "minerhat" }
tick("已有随身光源", "耐久")
now = now + 9
tick(nil)

-- F7 only acts on the current game HUD. Re-creating controls must not leak handlers.
clock.phase, clock.cycles = "day", 15
local before = scans
tick(nil)
assert(scans == before and registrations == 1)
local toggle = assert(keys[G.KEY_F7])
screen.name = "PauseScreen"
toggle()
screen.name, screen.chat = "HUD", true
toggle()
screen.chat, screen.focus = false, true
toggle()
screen.focus, G.TheFrontEnd.textProcessorWidget = false, {}
toggle()
G.TheFrontEnd.textProcessorWidget = nil
assert(scans == before, "key acted on a menu or text field")
toggle()
tick("开局目标完成", "F7 自动")
now = now + 20
tick("开局目标完成", "F7 自动")
toggle()
tick(nil)

local old_label = label
controls = { owner = player, top_root = { AddChild = function(_, child) return child end } }
attach(controls)
screen.controls = controls
label, detail = controls.smallling_guide, labels[#labels]
assert(registrations == 1)
counts, overflow, equipped, known = {}, {}, {}, false
toggle()
tick("斧头", "F7 自动")
assert(not old_label.visible, "old HUD received the hotkey")
if dst then
    inventory.classified = nil
    tick(nil)
    inventory.classified = {}
    tick("斧头", "F7 自动")
    world.ismastersim = true
    inventory.classified = nil
    tick("斧头", "F7 自动")
end
cave = true
before = scans
tick(nil)
assert(scans == before)
cave = false
discount, builder.ingredientmod = 0.5, 0.5
counts.twigs, counts.flint, counts.axe = 1, 1, 1
tick("镐子  ·  材料已齐", "矿石")
stats.health.value = 0.10
tick("生命")
stats.health.value, discount, builder.ingredientmod = 1, 1, 1
tick("还缺 1 根树枝、1 块燧石", "小树苗")

settings.mode, settings.language, settings.pin_key = "pinned", "en", "off"
controls, label, detail = create_hud()
tick("Pickaxe", "saplings")
assert(not detail.message:find("F7") and registrations == 1)
now = now + 20
tick("Pickaxe", "saplings")
settings.mode, settings.pin_key = "guide", "F8"
controls, label, detail = create_hud()
tick(nil)
keys[G.KEY_F8]()
tick("Pickaxe", "F8 Auto")
before = scans
settings.mode, settings.language = "alerts", "en"
controls, label, detail = create_hud()
assert(registrations == 2)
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
assert(scans == before, "alerts-only mode should never read the inventory")
assert(stats.hunger.value == 0 and stats.health.value == 1, "mod changed player stats")
print(("%s ZIP: metadata, isolated Lua load and %d HUD checks passed"):format(arg[1]:upper(), passed))
