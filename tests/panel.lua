-- Exercise the actual installed entry point, widgets and interaction handlers.
local dst = arg[1] == "dst"
local ui = dofile(assert(arg[2]))
package.path, package.cpath = "./scripts/?.lua", ""
local function run(file, env) setfenv(assert(loadfile(file)), env)() end
local meta, settings = {}, {}
run("modinfo.lua", meta)
for _, option in ipairs(meta.configuration_options) do settings[option.name] = option.default end
assert(settings.nearby == "on" and meta.version == "0.5.0")
local function point(x, z)
    return { GetWorldPosition = function() return x, 0, z end }
end
local pass, scans, reads, time = 0, 0, 0, 0
local function check(value, message) assert(value, message); pass = pass + 1 end
local world = { state = { phase = "day", cycles = 0, season = "autumn", remainingdaysinseason = 3 } }
local clock, cave, dead, ghost, lit, temp = world.state, false, false, false, true, 20
local inventory, counts, hands = { classified = {} }, {}, nil
function inventory:Has(name, n, all)
    assert(not all and n == 1)
    reads = reads + 1
    return (counts[name] or 0) >= n, counts[name] or 0
end
function inventory:GetEquippedItem(slot) return slot == "hands" and hands or nil end
local health = { value = 1, IsDead = function() return dead end, GetPercent = function(self) return self.value end }
local meters = { inventory = inventory, health = health, temperature = { GetCurrent = function() return temp end } }
local player = { prefab = "wilson", Transform = point(0, 0), components = dst and {} or meters, replica = dst and meters or nil }
function player:IsValid() return true end
function player:HasTag(tag) return tag == "playerghost" and ghost end
function player:GetTemperature() return temp end
function player:IsInLight() return lit end
player.LightWatcher = { IsInLight = function() return lit end }
function world:IsCave() return cave end
function world:HasTag(tag) return tag == "cave" and cave end
function clock:IsNight() return self.phase == "night" end
function clock:IsDusk() return self.phase == "dusk" end
function clock:GetNumCycles() return self.cycles end
world.components = { seasonmanager = {
    GetSeasonString = function() return clock.season end,
    GetDaysLeftInSeason = function() return clock.remainingdaysinseason end,
    IsAutumn = function() return true end,
} }
local targets = {}
local function add(id, x, z)
    targets[#targets + 1] = { prefab = id, Transform = point(x, z),
        IsValid = function() return true end, HasTag = function() return false end }
end
local sim = {
    GetScreenPos = function(_, x, _, z) return ui.width / 2 + x, ui.height / 2 + z end,
    GetScreenSize = function() return ui.width, ui.height end,
    FindEntities = function() scans = scans + 1; return targets end,
}
local mouse, down, hotkeys = { x = 10, y = 10 }, false, {}
local screen = { name = "HUD" }
function screen:IsChatInputScreenOpen() return self.chat end
local G = {
    require = require, TheSim = sim, GetTime = function() return time end, CanEntitySeeTarget = function() return true end,
    KEY_F7 = 288, KEY_F8 = 289, BODYTEXTFONT = "font", CONTROL_ACCEPT = 29, MOUSEBUTTON_LEFT = 1000,
    EQUIPSLOTS = { HANDS = "hands", BODY = "body", HEAD = "head" },
    ANCHOR_TOP = "top", ANCHOR_MIDDLE = "middle", SCALEMODE_PROPORTIONAL = "proportional",
    TheFrontEnd = { GetActiveScreen = function() return screen end },
    TheInput = {
        AddKeyDownHandler = function(_, k, fn) hotkeys[k] = fn end,
        GetScreenPosition = function() return mouse end,
        IsMouseDown = function(_, k) return k == 1000 and down end,
    },
}
if dst then
    world.ismastersim = false
    G.TheNet = { IsDedicated = function() return false end }
    G.TheWorld, G.ThePlayer = world, player
else
    G.GetPlayer = function() return player end
    G.GetClock = function() return clock end
    G.GetWorld = function() return world end
end

local controls, root, label, panel, bar
local function mount()
    local attach
    run("modmain.lua", {
        GLOBAL = G,
        GetModConfigData = function(key) return assert(settings[key]) end,
        AddClassPostConstruct = function(name, fn) assert(name == "widgets/controls"); attach = fn end,
    })
    controls = ui.widget("controls")
    if dst then controls.top_root = controls:AddChild(ui.widget("top_root")) end
    controls.owner, screen.controls = player, controls
    attach(controls)
    local size = #controls.children
    attach(controls)
    assert(size == #controls.children)
    label, root = controls.smallling_guide, controls:find("SurvivalGuide")
    panel, bar = controls:find("GuidePanel"), controls:find("Guide_drag")
end
local function tick()
    time = time + 1
    label.inst.tick()
    if root then root:layout() end
end
local function expect(str)
    local value = root:content()
    check(value:find(str, 1, true), "missing " .. str .. " in " .. value)
end
local function click(id)
    local b = assert(root:find("Guide_" .. id))
    check(b:visible(), id .. " not visible")
    b:OnGainFocus()
    b.click()
    b:OnLoseFocus()
    root:layout()
end

mount()
tick()
expect("指南 F7")
check(scans == 0 and label:visible() and not panel:visible())
add("flint", 4, 0)
counts.twigs = 1
hotkeys[288]()
check(panel:visible() and not label:visible() and scans == 1)
expect("斧头")
expect("燧石 · 右方约 1 格地皮")
expect("1 / 1")
expect("0 / 1")
local first = panel:find("GuideRow1")
check(first.children[4].width == 100)
expect("已齐")
expect("缺 1")
check(not panel:find("GuideRow2").children[4]:visible())
counts.axe, hands = 1, { prefab = "pickaxe" }
counts.log, counts.rocks = 4, 2
add("rock2", -8, 0)
tick()
expect("科学机器")
expect("4 / 4")
expect("金矿石 · 左方约 2 格地皮")
check(panel:find("GuideRow3").children[4].width == 50)
expect("缺 2")
counts.goldnugget, counts.rocks = 1, 9
tick()
expect("制作科学机器")
check(panel:find("GuideRow3").children[4].width == 100)
expect("9 / 4")
click("craft")
expect("斧头")
click("next")
expect("镐子")
click("prev")
expect("斧头")
click("prev")
expect("电子元件")
click("next")
expect("斧头")
click("camp")
expect("营地选址")
add("spiderden", 3, 4)
tick()
expect("蜘蛛巢")
click("next")
expect("石头营火")
expect("9 / 12")
click("season")
expect("提前准备 · 冬季")
click("next")
expect("暖石")
click("kitchen")
counts.monstermeat, counts.berries = 3, 4
tick()
expect("肉丸")
expect("只放一份怪物肉")
click("index")
expect("烹饪目录")
click("next")
click("choice_5")
expect("南瓜饼干")
click("index")
expect("烹饪目录")
click("index")
expect("南瓜饼干")
click("kitchen")
health.value = 0.15
tick()
expect("生命偏低")
expect("肉丸")
click("auto")
expect("生存预警")
time = time + 10
tick()
expect("生存预警")
health.value = 1
add("deerclops", 8, -8)
tick()
expect("独眼巨鹿")
targets = {}
clock.phase, lit = "night", false
tick()
expect("身处黑暗")
expect("火把")
clock.phase, lit = "day", true
temp = 2
tick()
expect("体温过低")
temp = 20
click("combat")
expect("战前准备")
click("character")
expect("威尔逊")
player.prefab = "wurt"
tick()
expect("沃特")
click("kitchen")
expect("果酱")
click("auto")
cave, lit = true, false
tick()
expect("身处黑暗")
expect("下洞准备")
click("cave")
click("next")
expect("提灯")
click("next")
expect("洞穴返程")
lit, clock.nightmarephase = true, "warn"
click("next")
expect("遗迹探索")
if dst then
    expect("梦魇周期 · 预警")
    expect("遗迹梦魇警戒")
    clock.nightmarephase = "calm"
    tick()
    expect("梦魇周期 · 平静")
    check(not root:content():find("遗迹梦魇警戒"))
else
    check(not root:content():find("梦魇周期 ·"))
end
clock.nightmarephase = nil
cave, lit = false, true
click("auto")
counts.backpack = 1
tick()
expect("提前准备 · 冬季 · 暖石")
clock.remainingdaysinseason = 5
tick()
expect("寻找营地")
add("researchlab", 2, 0)
tick()
expect("石头营火")
add("firepit", 3, 0)
tick()
expect("烹饪锅")
expect("木炭 x6")
check(not panel:content():find("石头 x"))
counts.rocks = 8
tick()
expect("石头 x1")
counts.rocks = 9
targets, counts.backpack, clock.remainingdaysinseason = {}, nil, 3
tick()

-- Inspect the route, search via a native TextEdit and follow the recipe graph.
click("route")
expect("生存路线")
expect("探索遗迹")
click("choice_2")
expect("营地选址")
click("next")
expect("暖石")
click("route")
click("choice_6")
expect("重查营地")
click("choice_6")
expect("已建好营地")
click("search")
expect("输入名称")
local input = assert(panel:find("Guide_query"))
check(input:visible() and input.limit == 24)
input:SetEditing(true)
input:SetString("二本")
hotkeys[288]()
tick()
check(panel:visible() and input.editing and input:GetString() == "二本")
input:OnProcess()
expect("搜索 · 1")
expect("炼金引擎")
click("filter_food")
expect("没找到")
click("filter_all")
click("choice_1")
expect("追踪")
click("next")
expect("查材料来源")
click("choice_1")
expect("木板")
click("search")
expect("查材料来源")
click("search")
check(input:visible() and input:GetString() == "二本")
click("choice_1")
counts.rocks = 12 -- Enough for all four cut stones, only one of four boards.
click("track")
expect("原料 · 炼金引擎")
expect("炼金引擎 × 1")
check(not panel:find("Guide_plus"):visible())
click("ingredient_1")
expect("随身持有")
click("search")
expect("原料 · 炼金引擎")
click("next")
expect("石砖")
counts.rocks = 9
click("auto")
expect("目标 *")
click("goal")
expect("原料 · 炼金引擎")
click("track")
check(input:visible() and input:GetString() == "")
input:SetEditing(true)
input:SetString("spear")
click("submit")
check(not input.editing)
click("choice_1")
expect("长矛")
click("track")
click("plus")
expect("长矛 × 2")
expect("0 / 6")
counts.rope = 1
tick()
expect("0 / 3")
counts.spear = 2
tick()
expect("已达成")
click("minus")
expect("长矛 × 1")
click("fold")
click("open")
expect("已达成")
click("cancel")
check(not panel:content():find("目标 *", 1, true))
counts.spear, counts.rope = nil, nil
click("search")
input:SetEditing(true)
input:SetString("temporary")
click("clear")
check(not input.editing and input:GetString() == "")
input:SetEditing(true)
input:SetString("回血")
click("filter_food")
expect("火龙果派")
check(not panel:content():find("饺子")) -- Wurt is still the selected survivor.
click("clear")
input:SetEditing(true)
input:SetString("冬帽")
screen.chat = true
tick()
check(not input.editing)
input:SetEditing(true)
check(not input.editing)
screen.chat = false
input:SetEditing(true)
click("fold")
check(not input.editing and not input:visible())
click("open")
click("auto")
expect("科学机器")

-- The drag must stop even if the mouse is released outside the handle.
check(not bar:OnMouseButton(1001, true))
check(not bar.running)
local before = root:GetWorldPosition()
down = true
bar:OnMouseButton(1000, true)
check(bar.running and bar:OnControl(29))
mouse.x, mouse.y = 10000, -10000
bar:OnUpdate()
local moved = root:GetWorldPosition()
check(moved.x > before.x and moved.y < before.y)
root:layout()
down = false
bar:OnUpdate()
check(not bar.running)
for _, size in ipairs({ { 1920, 1080, 1.7 }, { 800, 600, 1.4 }, { 640, 360, 1.2 }, { 1280, 720, 0.75 } }) do
    ui.width, ui.height, ui.scale = unpack(size)
    tick()
    check(bar:visible())
end
down = true
bar:OnMouseButton(1000, true)
mouse.x, mouse.y = -10000, 10000
bar:OnUpdate()
root:layout()
screen.chat = true
bar:OnUpdate()
check(not bar.running)
hotkeys[288]()
check(panel:visible())
screen.chat, down = false, false
click("fold")
check(not panel:visible())
local before_scans = scans
clock.cycles = 5
tick()
check(scans == before_scans)
click("open")
expect("科学机器")
expect("第 6 天")
if dst then
    inventory.classified = nil
    tick()
    expect("正在同步物品栏")
    inventory.classified = {}
end
dead = true
tick()
check(not root:visible())
dead, ghost = false, true
tick()
check(not root:visible())
ghost = false
tick()
check(root:visible())

settings.mode, settings.language, settings.nearby, settings.pin_key = "pinned", "en", "off", "off"
before_scans = scans
mount()
tick()
expect("Science machine")
for _, id in ipairs({ "auto", "craft", "camp", "season", "kitchen", "combat", "character", "cave" }) do
    click(id)
    local next_button = panel:find("Guide_next")
    if next_button:visible() then
        local initial = root:content()
        for _ = 1, 64 do
            click("next")
            if root:content() == initial then break end
        end
        check(root:content() == initial, "no loop on " .. id)
    end
end
check(scans == before_scans and not root:content():find("F7"))
click("fold")
click("open")
expect("Cave supplies")
-- A HUD without TextEdit can still page through every category.
local normal_require = G.require
G.require = function(id)
    if id == "widgets/textedit" then error("no input widget") end
    return normal_require(id)
end
mount()
tick()
click("search")
expect("Browse by category")
click("filter_boss")
click("choice_1")
expect("Back")
click("search")
click("filter_craft")
click("choice_1")
click("track")
expect("Untrack")
G.require = normal_require
settings.mode = "alerts"
local before_reads = reads
mount()
tick()
check(not root and scans == before_scans and reads == before_reads)

-- Introduce failures that can occur during world changes and with third-party HUDs.
-- Keep this block at the end so unexpected integration failures above remain visible.
local log, messages = print, {}
local function capture(str)
    assert(str:match("^%[smallling_guide%]") and not str:find("PRIVATE"))
    messages[str] = (messages[str] or 0) + 1
end
local function broken() error("PRIVATE upstream data must not appear in logs") end
_G.print = capture
settings.mode, settings.language, settings.nearby, settings.pin_key = "pinned", "zh", "on", "F7"
clock.phase, cave, health.value, player.prefab = "day", false, 1, "wilson"
counts, targets, hands = { twigs = 1 }, {}, nil
add("flint", 0, 4)
mount()
controls.other_mod = { visible = true }
tick()
expect("缺 1")
expect("燧石 · 上方")
local scans_at_refresh = scans
click("craft")
click("auto")
check(scans == scans_at_refresh, "button clicks must share a scan")
local has = inventory.Has
inventory.Has = broken
tick()
tick()
expect("正在同步物品栏")
health.value = 0.1
tick()
expect("生存预警")
health.value, inventory.Has = 1, has
tick()
expect("燧石 · 上方")
-- Only one secondary ingredient is unreadable. Do not silently claim zero
-- charcoal or lose the user's position in the handbook while it recovers.
click("camp")
click("index")
click("choice_4")
expect("烹饪锅")
counts.charcoal = 5
local function partial_inventory(self, name, ...)
    if name == "charcoal" then return false, 0 / 0 end
    return has(self, name, ...)
end
inventory.Has = partial_inventory
tick()
expect("正在同步物品栏")
check(not panel:content():find("缺 6"))
health.value = 0.1
tick()
expect("生存预警")
health.value, inventory.Has = 1, has
tick()
expect("烹饪锅")
expect("5 / 6")
click("auto")
local query = sim.FindEntities
sim.FindEntities = broken
tick()
expect("缺 1")
check(not panel:content():find("上方"))
sim.FindEntities = query
targets[#targets + 1] = { prefab = "flint", Transform = point(1, 0), IsValid = broken }
tick()
expect("燧石 · 上方")
local get_percent = health.GetPercent
health.GetPercent, meters.hunger = broken, { GetPercent = function() return 0.1 end }
tick()
expect("饥饿")
health.GetPercent, meters.hunger = get_percent, nil
if not dst then
    local sm = world.components.seasonmanager
    local season = sm.GetSeasonString
    sm.GetSeasonString = broken
    click("season")
    expect("提前准备 · 冬季")
    local autumn = sm.IsAutumn
    sm.IsAutumn = nil
    tick()
    expect("季节准备")
    sm.GetSeasonString, sm.IsAutumn = season, autumn
    tick()
    expect("提前准备")
    click("auto")
end
local method = dst and "GetValidRecipe" or "GetRecipe"
G[method] = broken
tick()
expect("配方不可用")
G[method] = function() return setmetatable({}, { __index = broken }) end
tick()
expect("配方不可用")
G[method] = nil
tick()
expect("斧头")
screen.HasInputFocus = broken
hotkeys[288]()
check(panel:visible())
screen.HasInputFocus = nil
root.SetScale = broken
tick()
check(not root:visible() and label:visible() and label.message:find("斧头"))
check(controls.other_mod.visible)
local original = package.loaded["widgets/button"]
package.loaded["widgets/button"] = broken
mount()
tick()
check(not root:visible() and label:visible())
package.loaded["widgets/button"] = original
G.TheInput.AddKeyDownHandler = broken
mount()
tick()
check(not panel:content():find("F7"))
click("fold")
click("open")
check(panel:visible())
_G.print = log
local areas = 0
for _, times in pairs(messages) do assert(times == 1); areas = areas + 1 end
check(areas >= 8, "the fault injection did not exercise all expected boundaries")
print(("%s ZIP: %d panel interaction checks passed"):format(arg[1]:upper(), pass))
