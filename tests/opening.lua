package.path = "src/shared/scripts/?.lua;" .. package.path
local new_guide = require("smallling_guide/guide")
local new_opening = require("smallling_guide/opening")
local inventory = require("smallling_guide/inventory")

local passed = 0
local function check_result(stock, phase, id, deficits, lang)
    local title, detail, actual = new_opening(lang)(stock, phase)
    assert(actual == id, ("expected %s, got %s"):format(id, tostring(actual)))
    assert(#detail > 0)
    if lang == "en" then
        assert(not (title .. detail):gsub("·", ""):find("[^ -~]"), "unexpected language")
    end
    if deficits then
        local need = #deficits > 0 and "还缺 " .. table.concat(deficits, "、") or "材料已齐"
        assert(title:sub(-#need) == need, title .. " / expected " .. need)
    end
    passed = passed + 1
    return title, detail
end

-- Check exact deficit text across understocked, sufficient and overstocked stacks.
local function want(list, amount, unit)
    if amount > 0 then list[#list + 1] = amount .. " " .. unit end
end
for twigs = 0, 5 do
    for other = 0, 5 do
        local tools = { twigs = twigs, flint = other }
        local axe, pick = {}, {}
        want(axe, 1 - twigs, "根树枝")
        want(axe, 1 - other, "块燧石")
        check_result(tools, "day", "axe", axe, "zh")
        tools.axe = true
        want(pick, 2 - twigs, "根树枝")
        want(pick, 2 - other, "块燧石")
        check_result(tools, "day", "pickaxe", pick, "zh")

        local supplies = { twigs = twigs, cutgrass = other, science = true }
        local pack, torch = {}, {}
        want(pack, 4 - other, "份草")
        want(pack, 4 - twigs, "根树枝")
        check_result(supplies, "day", "backpack", pack, "zh")
        want(torch, 2 - other, "份草")
        want(torch, 2 - twigs, "根树枝")
        check_result(supplies, "dusk", "torch", torch, "zh")
        check_result(supplies, "night", "torch", torch, "zh")
    end
end

for logs = 0, 5 do
    for gold = 0, 2 do
        for rocks = 0, 5 do
            local stock = { axe = true, pickaxe = true, log = logs, goldnugget = gold, rocks = rocks }
            local need = {}
            want(need, 4 - logs, "根木头")
            want(need, 1 - gold, "个金块")
            want(need, 4 - rocks, "块石头")
            check_result(stock, "day", "researchlab", need, "zh")
        end
    end
end

local examples = {
    { "day", {}, "axe" },
    { "day", { log = 4 }, "pickaxe" },
    { "day", { log = 4, goldnugget = 1, rocks = 4 }, "researchlab" },
    { "day", { lab_buffered = true }, "place_lab" },
    { "day", { knows_pack = true }, "backpack" },
    { "day", { backpack = true }, "complete" },
    { "dusk", { cutgrass = 3, log = 2 }, "campfire" },
    { "night", { fire_buffered = true }, "place_fire" },
    { "night", { twigs = 2, cutgrass = 2, log = 2 }, "torch" },
    { "night", { light = true, fire_buffered = true }, "light" },
}
for _, example in ipairs(examples) do
    local phase, stock, goal = unpack(example)
    local zh, zh_hint = check_result(stock, phase, goal, nil, "zh")
    local en, en_hint = check_result(stock, phase, goal, nil, "en")
    assert(zh ~= en and zh_hint ~= en_hint)
end

local guide = new_guide()
local state = { day = 1, phase = "day", stock = {} }
local function tick(time, expected, pinned)
    local _, _, id = guide(state, time, pinned)
    assert(id == expected, ("%ds expected %s, got %s"):format(time, tostring(expected), tostring(id)))
    passed = passed + 1
end
tick(0, "axe")
tick(8, nil)
state.stock.cutgrass = 7
tick(9, nil) -- Unrelated item changes must not reopen the guide.
state.stock.flint = 1
tick(10, "axe")
state.stock.flint = 2
tick(18, nil) -- Surplus flint doesn't change the displayed deficit.
state.stock.twigs = 1
tick(20, "axe")
state.health = 0.25
tick(21, "health")
tick(30, nil)
state.health = 1
tick(31, "axe")
state.stock = { axe = true }
tick(32, "pickaxe")
state.phase = "dusk"
tick(33, "torch")
state.phase, state.day = "day", 2
tick(34, "pickaxe")
state.stock.science = true
tick(35, "backpack")
state.stock = {}
tick(36, "backpack") -- Stepping away from a station must not reset the route.
state.day = 4
tick(37, nil)
tick(38, "backpack", true)
tick(99, "backpack", true)
tick(100, nil, false)
state.phase = nil
tick(101, nil, true) -- Caves never display surface tasks.
state.phase, state.day = "day", 1
guide = new_guide()
tick(102, "axe") -- New HUD, new progression.

local function bad_count(value)
    local inv = { Has = function() return false, value end }
    assert(inventory({ inventory = inv }, {}, "day") == nil)
    passed = passed + 1
end
bad_count(nil)
bad_count(-1)
bad_count(0/0)
bad_count(1.5)
bad_count(math.huge)

-- Another mod changes two recipes. Both the route and displayed deficits must change.
local overrides = {
    researchlab = { ingredients = { { type = "log", amount = 2 }, { type = "silk", amount = 1 } } },
    axe = { ingredients = { { type = "twigs", amount = 3 } } },
    torch = { ingredients = { { type = "twigs", amount = 6 } } },
    campfire = { ingredients = { { type = "cutgrass", amount = 1 } } },
}
local custom = { recipe = function(key) return overrides[key] end, twigs = 2, cutgrass = 1 }
check_result(custom, "day", "axe", { "1 根树枝" }, "zh")
custom.log = 2
check_result(custom, "day", "researchlab", { "1 蜘蛛丝" }, "zh")
custom.silk = 1
check_result(custom, "day", "researchlab", {}, "zh")
check_result(custom, "dusk", "campfire", {}, "zh")
overrides.researchlab.ingredients[1].amount = 0/0
local warning, why = check_result(custom, "day", "researchlab", nil, "zh")
assert(not warning:find("已齐") and why:find("特殊消耗"))
overrides.researchlab = nil
check_result(custom, "day", "researchlab", nil, "en")
print(("Opening: %d inventory, timing and language checks passed"):format(passed))
