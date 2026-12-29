-- For edition/DLC-dependent recipes read the active game's ingredient list first.
local list = require("smallling_guide/checklist")
local safe = require("smallling_guide/compat")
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
    papyrus = { "莎草纸", "Papyrus", 1, { { "cutreeds", 4 } } },
    hammer = { "锤子", "Hammer", 0, { { "twigs", 3 }, { "rocks", 3 }, { "cutgrass", 6 } } },
    shovel = { "铲子", "Shovel", 1, { { "twigs", 2 }, { "flint", 2 } } },
    razor = { "剃刀", "Razor", 1, { { "twigs", 2 }, { "flint", 2 } } },
    trap = { "陷阱", "Trap", 0, { { "twigs", 2 }, { "cutgrass", 6 } } },
    bugnet = { "捕虫网", "Bug net", 1, { { "twigs", 4 }, { "silk", 2 }, { "rope", 1 } } },
    fishingrod = { "钓竿", "Fishing rod", 1, { { "twigs", 2 }, { "silk", 2 } } },
    sewing_kit = { "针线包", "Sewing kit", 2, { { "log", 1 }, { "silk", 8 }, { "houndstooth", 2 } } },
    treasurechest = { "木箱", "Chest", 1, { { "boards", 3 } } },
    meatrack = { "晾肉架", "Drying rack", 1, { { "twigs", 3 }, { "charcoal", 2 }, { "rope", 3 } } },
    birdcage = { "鸟笼", "Birdcage", 2, { { "papyrus", 2 }, { "goldnugget", 6 }, { "seeds", 2 } } },
    beebox = { "蜂箱", "Bee box", 2, { { "boards", 2 }, { "honeycomb", 1 }, { "bee", 4 } } },
    tent = { "帐篷", "Tent", 2, { { "silk", 6 }, { "twigs", 4 }, { "rope", 3 } } },
    bedroll_straw = { "草席卷", "Straw roll", 1, { { "cutgrass", 6 }, { "rope", 1 } } },
    healingsalve = { "治疗药膏", "Healing salve", 1, { { "ash", 2 }, { "rocks", 1 }, { "spidergland", 1 } } },
    bandage = { "蜂蜜药膏", "Honey poultice", 2, { { "papyrus", 1 }, { "honey", 2 } } },
    hambat = { "火腿棒", "Ham bat", 2, { { "pigskin", 1 }, { "twigs", 2 }, { "meat", 2 } } },
    armorgrass = { "草甲", "Grass suit", 0, { { "cutgrass", 10 }, { "twigs", 2 } } },
    minerhat = { "矿工帽", "Miner hat", 2, { { "strawhat", 1 }, { "goldnugget", 1 }, { "fireflies", 1 } } },
    molehat = { "鼹鼠帽", "Moggles", 2, { { "mole", 2 }, { "transistor", 2 }, { "wormlight", 1 } } },
    raincoat = { "雨衣", "Rain coat", 1, { { "tentaclespots", 2 }, { "rope", 2 }, { "boneshard", 2 } } },
    rainhat = { "雨帽", "Rain hat", 2, { { "mole", 2 }, { "strawhat", 1 }, { "boneshard", 1 } } },
    eyebrellahat = { "眼球伞", "Eyebrella", 2, { { "deerclops_eyeball", 1 }, { "twigs", 15 }, { "boneshard", 4 } } },
    beefalohat = { "牛角帽", "Beefalo hat", 1, { { "beefalowool", 8 }, { "horn", 1 } } },
    earmuffshat = { "兔耳罩", "Earmuffs", 0, { { "rabbit", 2 }, { "twigs", 1 } } },
    coldfirepit = { "吸热火坑", "Endothermic pit", 2, { { "nitre", 2 }, { "cutstone", 4 }, { "transistor", 2 } } },
    icehat = { "冰帽", "Ice cube", 2, { { "transistor", 2 }, { "rope", 4 }, { "ice", 10 } } },
    -- Only list the DLC-specific pages when a live recipe is available.
    chiminea = { "石灰石火炉", "Chiminea", 0 }, sandbagsmall_item = { "沙袋", "Sandbag", 1 },
    boatrepairkit = { "修船工具", "Boat repair kit", 1 },
    armor_windbreaker = { "防风衣", "Windbreaker", 2 }, armor_lifejacket = { "救生衣", "Life jacket", 1 },
    pithhat = { "软木帽", "Pith hat", 2 }, gasmaskhat = { "防毒面具", "Gas mask", 2 },
}
local classic = {
    researchlab2 = { { "boards", 4 }, { "cutstone", 2 }, { "goldnugget", 6 } },
    icebox = { { "goldnugget", 2 }, { "gears", 1 }, { "boards", 1 } },
    lightning_rod = { { "goldnugget", 3 }, { "cutstone", 1 } },
}

local sources = {
    fabric = { "用竹子精炼布料，或在城镇商店寻找布料。", "Refine bamboo into cloth or look for cloth at a shop." },
    sand = { "在沙滩找沙堆，用铲子挖沙。", "Use a shovel on sand piles along the beach." },
    limestone = { "在珊瑚礁采集珊瑚，再加工成石灰岩。", "Collect coral at a reef and refine it into limestone." },
    cork = { "砍伐软木树，捡起软木。", "Chop cork trees and collect cork." },
    vine = { "带上砍刀，在丛林中收集藤蔓。", "Bring a machete and collect vines in the jungle." },
    peagawkfeather = { "接近孔雀，趁它藏起来时采集羽毛。", "Approach a peagawk and pluck feathers when it hides." },
    cutreeds = { "去沼泽边缘采芦苇，小心地上的触手。", "Pick reeds at the marsh edge. Watch for tentacles." },
    ash = { "在远离建筑的空地烧一小份草，熄灭后收集灰烬。", "Burn a tuft of cut grass away from camp. Collect the ashes." },
    spidergland = { "小心引出落单的蜘蛛，击败后寻找蜘蛛腺体。", "Lure out single spiders and check for glands after the fight." },
    honey = { "穿养蜂帽，在安全时收取蜂箱的蜂蜜。", "Wear a beekeeper hat and harvest a bee box when safe." },
    bee = { "用捕虫网捕捉普通蜜蜂，避开杀人蜂。", "Catch ordinary bees with a bug net. Avoid killer bees." },
    honeycomb = { "准备护甲，清理野蜂巢后捡起蜂巢材料。", "Wear protection and collect honeycomb after clearing a wild hive." },
    fireflies = { "夜间带上照明，用捕虫网捕捉萤火虫。", "Bring light and catch fireflies with a bug net at night." },
    seeds = { "留意鸟飞走后掉在地上的种子。", "Look for seeds on the ground after birds fly away." },
    houndstooth = { "猎犬袭击后，在安全时检查掉落物。", "Check for teeth once a hound attack is over." },
    meat = { "准备生大肉。小肉或怪物肉不能替代。", "Use raw meat. Morsels and monster meat cannot replace it here." },
    boneshard = { "用锤子敲碎地上的骸骨。", "Break a skeleton with a hammer." },
    rabbit = { "在兔洞附近放陷阱，留两只活兔。", "Set traps by rabbit holes and keep two live rabbits." },
    mole = { "用矿石引出鼹鼠，再用锤子击晕。", "Lure moleworms with minerals and stun them with a hammer." },
    wormlight = { "地下发光的诱饵可能引来洞穴蠕虫，先备好护甲。", "Prepare armor before taking glowing bait from a depth worm." },
    horn = { "牛角来自皮弗娄牛。先引开落单的牛，避开牛群。", "Horns can drop from beefalo. Draw one away from the herd." },
    tentaclespots = { "沼泽触手会掉落触手皮。可等其他生物交战后再靠近。", "Tentacles can drop spots. Wait for a fight to finish before collecting." },
    deerclops_eyeball = { "击败独眼巨鹿后保留眼球，用于制作眼球伞。", "Save the eye from Deerclops for an eyebrella." },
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

local advanced = { coldfire = true, coldfirepit = true, icehat = true, molehat = true, firesuppressor = true,
    rainhat = true, raincoat = true, eyebrellahat = true, transistor = true }
function M.available(state, id)
    if not plans[id] then return false end
    if state.stock.recipe then return state.stock.recipe(id) ~= nil end
    return plans[id][4] ~= nil and not (state.two_seasons and advanced[id])
end

local function ingredients(state, id)
    local plan = plans[id]
    local fallback = (state.two_seasons and classic[id]) or plan[4]
    local tech = plan[3]
    if state.edition == "ds" and id == "beebox" then tech = 1 end
    if state.two_seasons then
        if id == "hammer" then fallback = { { "twigs", 3 }, { "rocks", 3 }, { "rope", 2 } } end
        if id == "hammer" or id == "strawhat" or id == "earmuffshat" then tech = 1 end
    end
    return list.ingredients(state.stock, id, fallback, tech)
end

-- Spend each stack only once, including cut stone shared by an engine and its
-- electrical doodads. Only expand familiar, non-perishable refinements.
local refined = { boards = true, rope = true, cutstone = true, papyrus = true, transistor = true }
local function shopping(state, card, lang)
    local stock, left, path, amounts, order = state.stock, {}, {}, {}, {}
    local first
    local function spend(key, need)
        if path[key] then return false end
        local have = left[key] or list.have(stock, key)
        if have >= need then left[key] = have - need; return true end
        local short = need - have
        left[key] = 0
        if not refined[key] then
            if not amounts[key] then order[#order + 1] = key end
            amounts[key] = (amounts[key] or 0) + short
            return true
        end
        local parts, _, yield = ingredients(state, key)
        if yield == nil then yield = 1 end
        if not parts or not safe.amount(yield) or yield < 1 then return false end
        local times = math.ceil(short / yield)
        left[key] = times * yield - short
        path[key] = true
        for _, part in ipairs(parts) do
            local n = times * list.required(stock, part[2])
            if not safe.amount(n) or n > 9999 or not spend(part[1], n) then return false end
        end
        path[key] = nil
        first = first or key
        return true
    end
    for _, row in ipairs(card.rows) do
        if not spend(row.key, row.need) then return end
    end
    if not first or #order > 5 then return end
    local names, en = {}, lang == "en"
    card.gather, card.target = {}, order[1]
    for _, key in ipairs(order) do
        names[#names + 1] = list.label(key, lang) .. " x" .. amounts[key]
        card.gather[#card.gather + 1] = { key = key, need = amounts[key] }
    end
    local step = list.label(first, lang)
    if not card.target then
        return en and ("Raw materials ready. Refine " .. step .. " first.") or ("原料已齐，先精炼" .. step .. "。")
    end
    if en then return "Gather " .. table.concat(names, ", ") .. ". Refine " .. step .. " first." end
    return "算上精炼，还需" .. table.concat(names, "、") .. "。先精炼" .. step .. "。"
end

local function get_hint(state, key, lang)
    local index = lang == "en" and 2 or 1
    if sources[key] then return sources[key][index] end
    if refined[key] then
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
        card.hint = shopping(state, card, lang) or get_hint(state, card.target, lang)
    elseif locked then
        card.hint = en and "Materials ready. Go to the station to prototype it." or "材料已齐。靠近科技设备解锁制作。"
    else
        card.hint = en and "Materials ready. Open the crafting menu." or "材料已齐，打开制作栏制作。"
    end
    return card
end

return M
