package.path = "src/shared/scripts/?.lua;" .. package.path
local planner = require("smallling_guide/planner")
local inventory = require("smallling_guide/inventory")
local guide = require("smallling_guide/guide")
local craft = require("smallling_guide/craft")
local safe = require("smallling_guide/compat")
local pass = 0
local function check(ok) assert(ok); pass = pass + 1 end

local function view(state, page, index, lang)
    local title, urgent, id, hint, card = guide("pinned", lang)(state, 1, true)
    local result = planner.view(state, lang or "zh", page, index or 1,
        { title = title, urgent = urgent, id = id, hint = hint, card = card })
    assert(result.page == page and result.index >= 1 and result.index <= result.total)
    assert(type(result.title) == "string" and type(result.hint) == "string" and #result.rows <= 4)
    assert(#result.title > 0 and #result.hint > 0)
    for _, row in ipairs(result.rows) do assert(row.have >= 0 and row.need > 0 and #row.label > 0) end
    return result
end

-- An intro recipe, survival pages, optional nearby data and locale switching across editions.
for _, game in ipairs({ "ds", "dst" }) do
    for _, phase in ipairs({ "day", "night", "cave" }) do
        local state = { edition = game, two_seasons = game == "ds", day = 12, stock = {}, character = "wilson",
            phase = phase, season = "summer", season_days = 2, lit = false }
        if phase == "cave" then state.phase, state.cave = nil, true end
        for page = 1, #planner.pages do
            for index = 1, view(state, page).total do
                local zh, en = view(state, page, index, "zh"), view(state, page, index, "en")
                check(zh.title ~= en.title and zh.hint ~= en.hint and #zh.rows == #en.rows)
                if phase ~= "day" then assert(zh.warning and zh.footer:find("黑暗")) end
                assert(not (en.title .. en.hint .. (en.note or "") .. (en.footer or "")):gsub("·", ""):find("[^ -~]"))
            end
        end
    end
end

local s = { edition = "ds", day = 8, phase = "day", stock = {}, two_seasons = true }
local card = craft.card(s, "zh", "researchlab2")
check(card.rows[3].key == "goldnugget" and card.rows[3].need == 6)
check(craft.card(s, "zh", "icebox").rows[3].key == "boards")
check(craft.card(s, "zh", "lightning_rod").rows[1].need == 3)
s.two_seasons, s.edition = false, "dst"
card = craft.card(s, "zh", "researchlab2")
check(card.rows[3].key == "transistor" and card.rows[3].need == 2)
check(craft.card(s, "zh", "icebox").rows[3].key == "cutstone")
check(craft.card(s, "zh", "lightning_rod").rows[1].need == 4)
s.stock.buffered = function(id) return id == "cookpot" end
check(craft.card(s, "zh", "cookpot").hint:find("预制"))
s.stock.lab_buffered, s.stock.fire_buffered = true, true
check(view(s, 2, 3).title:find("预制"))
check(view(s, 2, 6).title:find("预制"))
s.stock, s.season, s.season_days = {}, "autumn", 5
check(view(s, 4).title == "秋季")
s.season_days = 4
check(view(s, 4).title == "提前准备 · 冬季")
s.season_days = 10000
check(not view(s, 4).note)
s.season = "custom"
check(view(s, 4).title == "季节准备")
s.season, s.two_seasons = "summer", true
check(view(s, 4).hint:find("冬帽"))
s.character = "unknown_mod"
check(view(s, 7).title == "生存准备")
s.character = "wathgrithr"
s.hunger = 0.1
check(view(s, 1).hint:find("肉类"))
s.character, s.hunger, s.health = "wanda", nil, 0.2
check(view(s, 1).hint:find("回溯"))
s.health, s.character = 1, "wilson"

local hit = { distance = 4, dir = 1 }
s.nearby = { flint = hit }
check(view(s, 1).footer:find("燧石"))
s.stock.flint = 1
check(not view(s, 1).footer)
s.stock.flint = 0
s.nearby = { firepit = hit }
check(view(s, 3).hint:find("科学机器"))
s.nearby.researchlab = hit
check(view(s, 3).hint:find("烹饪锅"))
s.nearby.cookpot = hit
check(view(s, 3).hint:find("炼金引擎"))
s.nearby.researchlab2 = hit
check(view(s, 3).hint:find("冰箱"))
s.nearby.icebox = hit
check(view(s, 3).hint:find("已齐"))
s.nearby.houndmound = hit
check(view(s, 3).warning)
s.nearby.deerclops, s.nearby.bearger = hit, { distance = 5, dir = 3 }
check(view(s, 1).title == "独眼巨鹿")
check(view(s, 2).footer:find("独眼巨鹿"))
s.nearby = nil
check(not view(s, 3).warning)
check(not view(s, 1).footer)
s.stock = nil
check(view(s, 1).title:find("同步"))
s.health = 0.2
check(view(s, 5).urgent)

-- Simulate game-provided recipes, a discount and worn gear. Inventory counts
-- must be cached per sample, never across samples, and use no nearby chest.
local calls, worn = {}, { prefab = "footballhat" }
local inv = {}
function inv:Has(key, amount, all)
    assert(amount == 1 and not all)
    calls[key] = (calls[key] or 0) + 1
    if key == "boards" then return true, 2 end
    return false, 0
end
function inv:GetEquippedItem(slot) if slot == "head" then return worn end end
local function get_recipe(id)
    if id == "researchlab2" then
        return { level = { SCIENCE = 2 }, ingredients = {
            { type = "boards", amount = 4 }, { type = "gears", amount = 3 } } }
    elseif id == "icebox" then return { ingredients = { { type = "twigs", amount = -1 } } }
    elseif id == "cookpot" then return { ingredients = {}, character_ingredients = { { type = "health" } } } end
end
local source = { inventory = inv, builder = { ingredientmod = 0.5 } }
local G = { EQUIPSLOTS = { HEAD = "head" }, RoundUp = math.ceil, GetValidRecipe = get_recipe }
s.stock, s.health = assert(inventory(source, G, "night", true)), 1
local own = assert(s.stock.owns)
check(own("footballhat") and not own("armorwood"))
card = craft.card(s, "zh", "researchlab2")
check(card.rows[1].need == 2 and card.rows[1].have == 2 and card.rows[2].need == 2 and card.target == "gears")
check(card.note:find("炼金引擎"))
check(#craft.card(s, "zh", "icebox").rows == 0)
check(#craft.card(s, "zh", "cookpot").rows == 0)
check(not craft.available(s, "strawhat"))
craft.card(s, "en", "researchlab2")
check(calls.boards == 1 and calls.gears == 1)
worn = nil
s.stock = assert(inventory(source, G, "night", true))
craft.card(s, "en", "researchlab2")
check(not s.stock.owns("footballhat") and calls.boards == 2 and calls.gears == 2)
-- Climate cycles use the edition's own season names. Never guess a date
-- for the Aporkalypse or show an unavailable expansion-only recipe.
local cycles = {
    { "classic", { "summer", "夏季" }, { "winter", "冬季" } },
    { "rog", { "autumn", "秋季" }, { "winter", "冬季" }, { "spring", "春季" }, { "summer", "夏季" } },
    { "sw", { "mild", "温和季" }, { "wet", "飓风季" }, { "green", "雨季" }, { "dry", "旱季" } },
    { "ham", { "temperate", "温和季" }, { "humid", "潮湿季" }, { "lush", "繁茂季" } },
}
for _, cycle in ipairs(cycles) do
    for i = 2, #cycle do
        local weather = { edition = "ds", season = cycle[i][1], two_seasons = cycle[1] == "classic",
            stock = {}, day = 8, phase = "day", nearby = {} }
        local next_name = cycle[i == #cycle and 2 or i + 1][2]
        check(safe.region(weather) == cycle[1])
        check(view(weather, 4).title == cycle[i][2])
        for _, days in ipairs({ 0, 1, 3.5, 4, 4.5, 5, 999, -1, math.huge }) do
            weather.season_days = days
            local wanted = days >= 0 and days <= 4 and ("提前准备 · " .. next_name) or cycle[i][2]
            check(view(weather, 4).title == wanted)
        end
        weather.stock.recipe = function(id)
            if id == "gasmaskhat" or id == "boatrepairkit" or id == "pithhat" or id == "sandbagsmall_item"
                or id == "chiminea" or id == "armor_lifejacket" or id == "armor_windbreaker" then
                return { ingredients = { { type = "fabric", amount = 2 } } }
            end
        end
        for page = 2, view(weather, 4).total do
            local plan = view(weather, 4, page)
            check(plan.rows[1].label == "布料" and plan.rows[1].need == 2)
        end
    end
end
check(safe.season({ IsHumidSeason = function() return true end }) == "humid")
check(safe.season({ GetSeasonString = function() return "MILD" end }) == "mild")
local done = { edition = "ds", season = "aporkalypse", season_days = 1, day = 70,
    stock = { backpack = true }, phase = "day" }
check(view(done, 4).title == "毁灭季" and not view(done, 4).note)
check(view(done, 1).title:find("提灯"))
done.edition, done.season = "dst", "autumn"
done.temperature = 2
check(view(done, 1).title == "优先保暖")
done.temperature = 68
check(view(done, 1).title == "优先降温")
done.temperature = 22
check(view(done, 1).title:find("暖石"))
done.nearby = { houndmound = hit, firepit = hit }
check(view(done, 1).warning and view(done, 1).footer:find("猎犬丘"))
done.season_days, done.nearby = 7, { firepit = hit, researchlab = hit }
check(view(done, 1).title == "烹饪锅")
done.nearby.cookpot = hit
check(view(done, 1).title == "炼金引擎")
done.nearby.researchlab2 = hit
check(view(done, 1).title == "冰箱")
done.nearby.icebox = hit
check(view(done, 1).title == "秋季")
done.nearby = nil
check(view(done, 1).title:find("寻找营地") and #view(done, 1).rows == 0)
done.phase = "night"
check(view(done, 1).title:find("火把"))
done.cave, done.lit, done.phase, done.nightmare = true, false, nil, "wild"
check(view(done, 1).footer:find("黑暗"))
done.lit = true
check(view(done, 8, 4).note:find("暴动") and view(done, 1).footer:find("梦魇"))
local gear = {
    wilson = "razor", willow = "lighter", wolfgang = "dumbbell_marble", wendy = "abigail_flower",
    wx78 = "rainhat", wickerbottom = "papyrus", woodie = "lucy", wes = "trap", waxwell = "waxwelljournal",
    wathgrithr = "wathgrithrhat", webber = "monstermeat", warly = "portablecookpot_item", winona = "sewing_tape",
    wortox = "wortox_soul", wormwood = "compostwrap", wurt = "carrot", walter = "slingshot",
    wanda = "pocketwatch_heal", walani = "surfboard_item", wilbur = "banana", woodlegs = "boatrepairkit",
    wagstaff = "gogglesnormalhat", wilba = "silvernecklace", wheeler = "wheeler_tracker", wonkey = "cave_banana",
}
for actor, item in pairs(gear) do
    local survivor = { edition = "dst", character = actor, stock = {} }
    local profile = view(survivor, 7)
    check(#profile.rows == 4 and profile.rows[4].have == 0 and profile.note:find("可选"))
    survivor.stock[item] = 1
    local ready = view(survivor, 7, 1, "en")
    check(ready.rows[4].have == 1 and ready.note:find("optional") and ready.title ~= "Survivor")
    if actor == "wolfgang" then
        survivor.edition = "ds"
        check(view(survivor, 7).rows[4].have == 0 and not view(survivor, 7).hint:find("哑铃"))
    end
end
for _, region in ipairs({
    { "ds", "summer", true, "树精守卫", "龙蝇", 4 },
    { "ds", "spring", false, "龙蝇", "蜂王", 8 },
    { "ds", "mild", false, "虎鲨", "独眼巨鹿", 4 },
    { "ds", "temperate", false, "蚁后", "虎鲨", 4 },
    { "dst", "winter", false, "蜂王", "蚁后", 22 },
}) do
    local world = { edition = region[1], season = region[2], two_seasons = region[3], stock = {} }
    local titles = {}
    local first = view(world, 6)
    check(first.total == 8 + region[6])
    for i = 1, first.total do
        local name = view(world, 6, i).title
        check(not titles[name])
        titles[name] = true
    end
    check(titles[region[4]] and not titles[region[5]])
end
print(("Planner: %d page, recipe, safety and language checks passed"):format(pass))
