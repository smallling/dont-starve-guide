local list = require("smallling_guide/checklist")
local craft = require("smallling_guide/craft")
local nearby = require("smallling_guide/nearby")
local M = {}

local hazards = {
    { "spiderden", "蜘蛛巢", "Spider den" }, { "houndmound", "猎犬丘", "Hound mound" },
    { "wasphive", "杀人蜂巢", "Killer bee hive" }, { "tallbirdnest", "高脚鸟巢", "Tallbird nest" },
    { "mermhouse", "鱼人房", "Merm house" }, { "walrus_camp", "海象营地", "MacTusk camp" },
}
local function site(state, lang)
    local en, map = lang == "en", state.nearby
    local card = { title = en and "Choose a site" or "营地选址", rows = {} }
    if state.cave then
        card.hint = en and "Mark the exit. Put a small supply cache on a safe route back to the surface."
            or "先记下出口，在返回地表的安全路线上留一处补给点。"
        return card
    end
    card.hint = en and "Look for open ground near a road and several biomes. Leave a firebreak around camp."
        or "找靠近道路、方便去不同地形的空地。建筑与树林之间留出防火带。"
    if not map then
        card.note = en and "Check the site for nests and hostile mobs." or "先绕营地一圈，检查巢穴和敌对生物。"
        return card
    end
    local risk, label
    for _, hazard in ipairs(hazards) do
        local hit = map[hazard[1]]
        if hit and (not risk or hit.distance < risk.distance) then
            risk, label = hit, hazard[en and 3 or 2]
        end
    end
    if risk then
        card.hint = en and "A hostile nest or camp is close. Move away before building."
            or "附近有危险巢穴或营地，先换一块远些的空地再建家。"
        card.footer, card.warning = nearby.label(risk, label, lang), true
    end
    local function building(key, name, alternate)
        list.add(card, name, (map[key] or map[alternate]) and 1 or 0, 1)
    end
    building("firepit", en and "Fire pit" or "石头营火")
    building("researchlab", en and "Science" or "科技设备", "researchlab2")
    building("cookpot", en and "Crock pot" or "烹饪锅")
    building("icebox", en and "Ice box" or "冰箱")
    if not risk then
        if map.firepit and not (map.researchlab or map.researchlab2) then
            card.hint = en and "Place a science machine near camp to unlock refined materials and a crock pot."
                or "接着放一台科学机器，解锁精炼材料和烹饪锅。"
        elseif (map.researchlab or map.researchlab2) and not map.firepit then
            card.hint = en and "Set up a permanent fire pit away from trees. Leave room for cooking."
                or "在远离树林的位置建石头营火，给烹饪区留出空地。"
        elseif map.firepit and not map.cookpot then
            card.hint = en and "Add a crock pot. Keep charcoal production away from buildings."
                or "建一口烹饪锅。烧木炭时远离营地和树林。"
        elseif map.firepit and not map.researchlab2 then
            card.hint = en and "Build an alchemy engine next to unlock advanced gear and an ice box."
                or "升级到炼金引擎，接着解锁进阶装备和冰箱。"
        elseif map.firepit and not map.icebox then
            card.hint = en and "Place an ice box next to the crock pot so ingredients are close at hand."
                or "紧挨烹饪锅放一台冰箱，方便取用食材。"
        elseif map.firepit then
            card.hint = en and "Core buildings are here. Check the season page for weather protection."
                or "基础设施已齐。切换季节页，检查防雨或防暑准备。"
        end
    end
    card.note = en and "Visible buildings only. Turn for recipes." or "只统计眼前的建筑。翻页查看建造用料。"
    return card
end

local base = { "site", "firepit", "researchlab", "cookpot", "researchlab2", "icebox", "lightning_rod", "firesuppressor",
    "treasurechest", "meatrack", "birdcage", "beebox", "tent", "chiminea", "sandbag_item" }
local function available(state, ids)
    local pages = {}
    for _, id in ipairs(ids) do
        if id == "site" or id == "season" or craft.available(state, id) then pages[#pages + 1] = id end
    end
    return pages
end

function M.camp(state, lang, index)
    local pages = available(state, base)
    local id = pages[index] or pages[1]
    if id == "site" then return site(state, lang), #pages end
    local en = lang == "en"
    local found = state.nearby and state.nearby[id]
    local card = craft.card(state, lang, id)
    if found and not card.ready then
        card.footer = nearby.label(found, en and "Already here" or "附近已有", lang)
        card.hint = en and "You can use the existing one. These amounts are for building another."
            or "可以使用眼前的建筑。上方是再建一座所需的材料。"
    end
    return card, #pages
end

local seasons = {
    autumn = { "秋季", "Autumn", "趁天气温和备好木头和食物，入冬前准备暖石与冬帽。",
        "Stock logs and food. Prepare a thermal stone and a winter hat before winter.",
        { "heatrock", "winterhat", "firepit" } },
    winter = { "冬季", "Winter", "靠近火堆取暖。暖石变热后再出门，随身带好生火材料。",
        "Warm up by a fire. Heat a thermal stone and carry fire supplies before leaving.",
        { "heatrock", "winterhat", "firepit" } },
    spring = { "春季", "Spring", "下雨时撑伞，提前在营地放避雷针。远离发情的牛群。",
        "Carry an umbrella. Add a lightning rod at camp and avoid mating beefalo.",
        { "umbrella", "lightning_rod", "strawhat" } },
    summer = { "夏季", "Summer", "带降温用品出门。常回营地检查可燃建筑与灭火设备的燃料。",
        "Keep cool away from camp. Check fuel and watch for fires at your base.",
        { "coldfire", "strawhat", "firesuppressor", "heatrock" } },
    temperate = { "夏季", "Summer", "收集木头与食物，提前准备石头营火、暖石与冬帽。",
        "Gather logs and food. Build a fire pit and make winter gear.",
        { "firepit", "heatrock", "winterhat" } },
    other = { "季节准备", "Season kit", "按当前世界的天气准备保暖、降温或防雨用品，出门带好照明。",
        "Match your gear to the local weather. Pack a light before exploring.",
        { "umbrella", "heatrock", "strawhat" } },
}

function M.season(state, lang, index)
    local en, season, days = lang == "en", state.season, state.season_days
    if season == "summer" and state.two_seasons then season = "temperate" end
    local entry = seasons[season] or seasons.other
    local next_season = ({ autumn = "winter", winter = "spring", spring = "summer", summer = "autumn",
        temperate = "winter" })[season]
    if state.two_seasons and season == "winter" then next_season = "temperate" end
    local known = type(days) == "number" and days >= 0 and days < 1000 and next_season
    local soon = known and days <= 4
    local kit = soon and seasons[next_season] or entry
    local pages = available(state, { "season", unpack(kit[5]) })
    local id = pages[index] or pages[1]
    local name = entry[en and 2 or 1]
    if id == "season" then
        local card = { title = name, rows = {}, hint = kit[en and 4 or 3] }
        if known then
            local n = math.ceil(days)
            card.note = en and ("Days left this season ~" .. n) or ("本季约剩 " .. n .. " 天")
        end
        if soon then
            card.title = en and ("Prepare for " .. kit[2]) or ("提前准备 · " .. kit[1])
        end
        local buildings = { firepit = true, lightning_rod = true, firesuppressor = true, coldfire = true }
        for i = 2, #pages do
            local key = pages[i]
            local item = craft.card(state, lang, key)
            local ready = list.owns(state.stock, key) or item.ready or (state.nearby and state.nearby[key])
            if ready or state.nearby or not buildings[key] then
                list.add(card, item.title, ready and 1 or 0, 1)
            end
        end
        if #pages > 1 then
            if state.nearby then
                card.footer = en and "Gear and visible buildings. Turn for recipes." or "统计随身装备和附近建筑，翻页查看配方。"
            else
                card.footer = en and "Carried gear only. Turn for recipes." or "只统计随身装备，翻页查看配方。"
            end
        end
        return card, #pages
    end
    local card = craft.card(state, lang, id)
    if list.owns(state.stock, id) or (state.nearby and state.nearby[id]) then
        card.footer = en and "Already available · recipe for a spare" or "已备好，上方为再做一份的用料。"
    end
    return card, #pages
end

function M.cave(state, lang, index)
    local en, stock = lang == "en", state.stock
    if index == 2 then return craft.card(state, lang, "lantern"), 3 end
    if index == 3 then
        local card = { title = en and "Return route" or "洞穴返程", rows = {} }
        card.hint = en and "Mark the exit. Keep a light for the way back and dodge falling rocks during quakes."
            or "记下出口，预留一份返程照明。地震时保持移动，躲开落石的阴影。"
        card.note = en and "Turn back before the last light runs low." or "最后一件光源耗尽前就要返程。"
        return card, 3
    end
    local card = { title = en and "Cave supplies" or "下洞准备", rows = {} }
    list.add(card, en and "Light" or "随身光源", stock.light and 1 or 0, 1)
    list.add(card, en and "Spare twigs" or "备用树枝", list.have(stock, "twigs"), list.required(stock, 2), "twigs")
    list.add(card, en and "Spare grass" or "备用草", list.have(stock, "cutgrass"), list.required(stock, 2), "cutgrass")
    list.add(card, en and "Pickaxe" or "镐子", stock.pickaxe and 1 or 0, 1)
    if not stock.light then
        card.hint = en and "Make a torch first. Then pack supplies for a second one."
            or "先准备一件光源，再留做第二把火把的材料。"
    else
        card.hint = en and "Check fuel and pack food. Pick light flowers to refuel a lantern."
            or "检查燃料，带好食物。采摘荧光花，用荧光果给提灯补充燃料。"
    end
    card.note = en and "Keep a backup light even near the entrance." or "洞口附近也要留一份备用照明。"
    return card, 3
end

return M
