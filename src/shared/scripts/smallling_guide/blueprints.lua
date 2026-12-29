-- Edition-aware manufacturing data shared by starter advice, search and targets.
local list = require("smallling_guide/checklist")
local M = {}

local plans = {
    axe = { "斧头", "Axe", 0, { { "twigs", 1 }, { "flint", 1 } } },
    pickaxe = { "镐子", "Pickaxe", 0, { { "twigs", 2 }, { "flint", 2 } } },
    backpack = { "背包", "Backpack", 1, { { "cutgrass", 4 }, { "twigs", 4 } } },
    torch = { "火把", "Torch", 0, { { "cutgrass", 2 }, { "twigs", 2 } } },
    campfire = { "营火", "Campfire", 0, { { "log", 2 }, { "cutgrass", 3 } } },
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
    fabric = { "布料", "Cloth", 1 }, limestone = { "石灰岩", "Limestone", 1 },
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

local advanced = { coldfire = true, coldfirepit = true, icehat = true, molehat = true, firesuppressor = true,
    rainhat = true, raincoat = true, eyebrellahat = true, transistor = true }
function M.available(state, id)
    if not plans[id] then return false end
    if state.stock.recipe then return state.stock.recipe(id) ~= nil end
    return plans[id][4] ~= nil and not (state.two_seasons and advanced[id])
end

function M.ingredients(state, id)
    local plan = plans[id]
    if not plan then return end
    local fallback = (state.two_seasons and classic[id]) or plan[4]
    local tech = plan[3]
    if state.edition == "ds" and id == "beebox" then tech = 1 end
    if state.two_seasons then
        if id == "hammer" then fallback = { { "twigs", 3 }, { "rocks", 3 }, { "rope", 2 } } end
        if id == "hammer" or id == "strawhat" or id == "earmuffshat" then tech = 1 end
    end
    return list.ingredients(state.stock, id, fallback, tech)
end

local structures = { firepit = true, campfire = true, researchlab = true, researchlab2 = true, cookpot = true,
    icebox = true, lightning_rod = true, firesuppressor = true, coldfire = true, coldfirepit = true,
    treasurechest = true, meatrack = true, birdcage = true, beebox = true, tent = true, chiminea = true }

function M.structure(key) return structures[key] == true end
function M.known(key) return plans[key] ~= nil end

function M.label(key, lang)
    return plans[key] and plans[key][lang == "en" and 2 or 1] or list.label(key, lang)
end

function M.buffered(stock, id)
    return (stock.buffered and stock.buffered(id)) or (id == "researchlab" and stock.lab_buffered)
        or (id == "campfire" and stock.fire_buffered) or false
end

function M.station(stock, id, level)
    if (stock.tech or (stock.science and 1 or 0)) >= level or (stock.knows and stock.knows(id))
        or (id == "backpack" and stock.knows_pack) then return end
    return level >= 2 and "researchlab2" or "researchlab"
end

M.ids = {}
for key in pairs(plans) do M.ids[#M.ids + 1] = key end
table.sort(M.ids)
return M
