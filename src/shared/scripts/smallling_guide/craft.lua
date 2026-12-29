-- For edition/DLC-dependent recipes read the active game's ingredient list first.
local list = require("smallling_guide/checklist")
local M = {}

local plans = {
    firepit = { "石头营火", "Fire pit", 0, { { "log", 2 }, { "rocks", 12 } } },
    researchlab = { "科学机器", "Science machine", 0, { { "log", 4 }, { "goldnugget", 1 }, { "rocks", 4 } } },
    researchlab2 = { "炼金引擎", "Alchemy engine", 1, { { "boards", 4 }, { "cutstone", 2 }, { "transistor", 2 } } },
    cookpot = { "烹饪锅", "Crock pot", 1, { { "cutstone", 3 }, { "charcoal", 6 }, { "twigs", 6 } } },
    icebox = { "冰箱", "Ice box", 2, { { "goldnugget", 2 }, { "gears", 1 }, { "cutstone", 1 } } },
    lightning_rod = { "避雷针", "Lightning rod", 1, { { "goldnugget", 4 }, { "cutstone", 1 } } },
    firesuppressor = { "雪球发射器", "Ice flingomatic", 2, { { "gears", 2 }, { "ice", 15 }, { "transistor", 2 } } },
    heatrock = { "暖石", "Thermal stone", 2, { { "rocks", 10 }, { "pickaxe", 1 }, { "flint", 3 } } },
    winterhat = { "冬帽", "Winter hat", 2, { { "beefalowool", 4 }, { "silk", 4 } } },
    umbrella = { "雨伞", "Umbrella", 1, { { "twigs", 6 }, { "pigskin", 1 }, { "silk", 2 } } },
    strawhat = { "草帽", "Straw hat", 0, { { "cutgrass", 12 } } },
    coldfire = { "吸热营火", "Endothermic fire", 1, { { "cutgrass", 3 }, { "nitre", 2 } } },
    lantern = { "提灯", "Lantern", 2, { { "twigs", 3 }, { "rope", 2 }, { "lightbulb", 2 } } },
    spear = { "长矛", "Spear", 1, { { "twigs", 2 }, { "rope", 1 }, { "flint", 1 } } },
    armorwood = { "木甲", "Log suit", 1, { { "log", 8 }, { "rope", 2 } } },
    footballhat = { "橄榄球头盔", "Football helmet", 2, { { "pigskin", 1 }, { "rope", 1 } } },
    rope = { "绳子", "Rope", 1, { { "cutgrass", 3 } } },
    boards = { "木板", "Boards", 1, { { "log", 4 } } },
    cutstone = { "石砖", "Cut stone", 1, { { "rocks", 3 } } },
    transistor = { "电子元件", "Electrical doodad", 1, { { "goldnugget", 2 }, { "cutstone", 1 } } },
}
local classic = {
    researchlab2 = { { "boards", 4 }, { "cutstone", 2 }, { "goldnugget", 6 } },
    icebox = { { "goldnugget", 2 }, { "gears", 1 }, { "boards", 1 } },
    lightning_rod = { { "goldnugget", 3 }, { "cutstone", 1 } },
}

local sources = {
    log = { "用斧头砍树，捡起木头。", "Chop a tree and collect logs." },
    goldnugget = { "用镐子开采带金色纹路的矿石。", "Mine a boulder with gold veins." },
    rocks = { "捡石头，或用镐子开采巨石。", "Pick up rocks or mine boulders." },
    twigs = { "采摘小树苗，收集树枝。", "Pick saplings for twigs." },
    cutgrass = { "采集黄色草丛，收集草。", "Pick yellow grass tufts." },
    flint = { "找地上的尖角燧石。", "Look for loose flint on the ground." },
    pickaxe = { "准备一把普通镐子，放入物品栏。", "Put a regular pickaxe in your inventory." },
    charcoal = { "在远离营地的空地烧单棵树，熄灭后砍伐。", "Burn an isolated tree away from camp. Chop it after the fire dies." },
    silk = { "白天引出一只普通蜘蛛，逐只解决。", "Lure out one spider at a time in daylight." },
    beefalowool = { "远离发情的牛群。可在夜间给睡着的牛剃毛。", "Avoid mating herds. Shave sleeping beefalo at night." },
    pigskin = { "用锤子拆除猪头木桩，捡起猪皮。", "Hammer a pig head stake for pig skin." },
    gears = { "搜寻发条生物。备好护甲再接战。", "Look for clockworks. Wear armor before fighting." },
    nitre = { "用镐子开采普通巨石，收集硝石。", "Mine ordinary boulders for nitre." },
    ice = { "趁天气寒冷开采小冰川，把冰存进冰箱。", "Mine mini glaciers in cold weather. Store ice in an ice box." },
    lightbulb = { "带备用火把进洞，采摘荧光花。", "Bring a spare torch underground and pick light flowers." },
}

function M.available(state, id)
    if state.stock.recipe then return state.stock.recipe(id) ~= nil end
    return not (state.two_seasons and (id == "coldfire" or id == "firesuppressor" or id == "transistor"))
end

local function ingredients(state, id)
    local plan = plans[id]
    local get = state.stock.recipe
    if get then
        local recipe = get(id)
        if not recipe then return end
        local needs = {}
        if not recipe.ingredients or #recipe.ingredients < 1 or #recipe.ingredients > 4
            or (recipe.character_ingredients and #recipe.character_ingredients > 0)
            or (recipe.tech_ingredients and #recipe.tech_ingredients > 0) then return end
        for _, part in ipairs(recipe.ingredients) do
            if type(part.type) ~= "string" or type(part.amount) ~= "number" or part.amount <= 0 then return end
            needs[#needs + 1] = { part.type, part.amount }
        end
        return needs, (recipe.level and recipe.level.SCIENCE) or plan[3]
    end
    return (state.two_seasons and classic[id]) or plan[4], plan[3]
end

local function get_hint(state, key, lang)
    local index = lang == "en" and 2 or 1
    if sources[key] then return sources[key][index] end
    if plans[key] then
        local parts = ingredients(state, key)
        if parts then
            local amounts = {}
            for _, part in ipairs(parts) do
                amounts[#amounts + 1] = list.label(part[1], lang) .. " x" .. list.required(state.stock, part[2])
            end
            if lang == "en" then return "Refine " .. plans[key][2] .. " from " .. table.concat(amounts, " + ") .. "." end
            return "先精炼" .. plans[key][1] .. "，每次用 " .. table.concat(amounts, "、") .. "。"
        end
    end
    return lang == "en" and "Check the crafting menu for the missing ingredient." or "在制作栏查看缺少的材料。"
end

function M.card(state, lang, id)
    local stock, en = state.stock, lang == "en"
    local title = plans[id][en and 2 or 1]
    if stock.buffered and stock.buffered(id) then
        return { title = title, rows = {}, hint = en and "Already built. Select the blueprint and place it in a clearing."
            or "已预制。在制作栏选择它，找块空地放下。", ready = true }
    end
    local needs, level = ingredients(state, id)
    if not needs then
        return { title = title, rows = {}, hint = en and "Recipe unavailable or changed. Check the crafting menu."
            or "当前配方不可用或已变更，请查看游戏制作栏。" }
    end
    local card = list.recipe(stock, lang, title, needs, true)
    local locked = (stock.tech or 0) < level and not (stock.knows and stock.knows(id))
    if locked then
        if level >= 2 then
            card.note = en and "Prototype at an alchemy engine" or "首次制作需靠近炼金引擎"
        else
            card.note = en and "Prototype at a science machine" or "首次制作需靠近科学机器"
        end
    end
    if card.target then
        card.hint = get_hint(state, card.target, lang)
    elseif locked then
        card.hint = en and "Materials ready. Go to the station to prototype it." or "材料已齐。靠近科技设备解锁制作。"
    else
        card.hint = en and "Materials ready. Open the crafting menu." or "材料已齐，打开制作栏制作。"
    end
    return card
end

return M
