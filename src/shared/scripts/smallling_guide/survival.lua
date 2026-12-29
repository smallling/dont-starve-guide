local list = require("smallling_guide/checklist")
local book = require("smallling_guide/blueprints")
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
            card.next_build = "researchlab"
            card.hint = en and "Place a science machine near camp to unlock refined materials and a crock pot."
                or "接着放一台科学机器，解锁精炼材料和烹饪锅。"
        elseif (map.researchlab or map.researchlab2) and not map.firepit then
            card.next_build = "firepit"
            card.hint = en and "Set up a permanent fire pit away from trees. Leave room for cooking."
                or "在远离树林的位置建石头营火，给烹饪区留出空地。"
        elseif map.firepit and not map.cookpot then
            card.next_build = "cookpot"
            card.hint = en and "Add a crock pot. Keep charcoal production away from buildings."
                or "建一口烹饪锅。烧木炭时远离营地和树林。"
        elseif map.firepit and not map.researchlab2 then
            card.next_build = "researchlab2"
            card.hint = en and "Build an alchemy engine next to unlock advanced gear and an ice box."
                or "升级到炼金引擎，接着解锁进阶装备和冰箱。"
        elseif map.firepit and not map.icebox then
            card.next_build = "icebox"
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
    "treasurechest", "meatrack", "birdcage", "beebox", "tent", "chiminea", "sandbagsmall_item" }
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
        { "heatrock", "winterhat", "firepit" }, { "earmuffshat", "beefalohat" } },
    winter = { "冬季", "Winter", "靠近火堆取暖。暖石变热后再出门，随身带好生火材料。",
        "Warm up by a fire. Heat a thermal stone and carry fire supplies before leaving.",
        { "heatrock", "winterhat", "firepit" }, { "earmuffshat", "beefalohat" } },
    spring = { "春季", "Spring", "下雨时撑伞，提前在营地放避雷针。远离发情的牛群。",
        "Carry an umbrella. Add a lightning rod at camp and avoid mating beefalo.",
        { "umbrella", "lightning_rod", "strawhat" }, { "raincoat", "rainhat", "eyebrellahat" } },
    summer = { "夏季", "Summer", "带降温用品出门。常回营地检查可燃建筑与灭火设备的燃料。",
        "Keep cool away from camp. Check fuel and watch for fires at your base.",
        { "coldfire", "strawhat", "firesuppressor", "heatrock" }, { "coldfirepit", "icehat", "eyebrellahat" } },
    mild = { "温和季", "Mild season", "沿海岸探路。出海前备好修船工具，趁风暴来临前建防风火炉。",
        "Scout the coast. Carry a repair kit and build a chiminea before the storms.",
        { "boatrepairkit", "chiminea", "armor_lifejacket", "lightning_rod" } },
    wet = { "飓风季", "Hurricane season", "大风会吹走物品，先把散落的物资装箱。用防风火炉，远离大浪。",
        "Store loose items in a chest. Use a chiminea and stay clear of large waves.",
        { "chiminea", "lightning_rod", "armor_windbreaker", "boatrepairkit" }, { "raincoat" } },
    green = { "雨季", "Monsoon season", "趁水洼还小，用沙袋压住积水源头。留好干燥的烹饪和照明区。",
        "Place sandbags over new puddles early. Keep cooking and lighting areas dry.",
        { "sandbagsmall_item", "raincoat", "lightning_rod", "boatrepairkit" } },
    dry = { "旱季", "Dry season", "听见火山警告就离开营地，保持移动躲避落石。提前准备降温路线。",
        "Leave camp on volcano warnings. Keep moving to dodge debris and plan cooling stops.",
        { "strawhat", "coldfire", "boatrepairkit", "heatrock" } },
    temperate = { "温和季", "Temperate season", "先找到城镇和安全的补给点。囤软木和布料，提前做应对浓雾的帽子。",
        "Find a town and safe supplies. Gather cork and cloth for a pith hat before the fog.",
        { "pithhat", "lightning_rod", "treasurechest" } },
    humid = { "潮湿季", "Humid season", "浓雾中佩戴软木帽，雷雨前放好避雷针。趁潮湿时储备荨麻。",
        "Wear a pith hat in fog. Protect camp from lightning. Gather nettles while it is wet.",
        { "pithhat", "lightning_rod", "umbrella" }, { "gasmaskhat" } },
    lush = { "繁茂季", "Lush season", "备好荨麻缓解花粉症，戴防毒面具出门。打喷嚏后检查掉落的物品。",
        "Carry nettles for hay fever. Wear a gas mask and check for dropped items after sneezing.",
        { "gasmaskhat", "treasurechest", "healingsalve" } },
    aporkalypse = { "毁灭季", "Aporkalypse", "准备照明、食物和护甲，避开敌群。寻找遗迹中的日历，调整圆盘结束灾变。",
        "Pack lights, food and armor. Avoid swarms and adjust the calendar in the ruins.",
        { "lantern", "armorwood", "footballhat", "healingsalve" } },
    classic_summer = { "夏季", "Summer", "收集木头与食物，提前准备石头营火、暖石与冬帽。",
        "Gather logs and food. Build a fire pit and make winter gear.",
        { "firepit", "heatrock", "winterhat" } },
    other = { "季节准备", "Season kit", "按当前世界的天气准备保暖、降温或防雨用品，出门带好照明。",
        "Match your gear to the local weather. Pack a light before exploring.",
        { "umbrella", "heatrock", "strawhat" } },
}

function M.season(state, lang, index)
    local en, season, days = lang == "en", state.season, state.season_days
    if season == "summer" and state.two_seasons then season = "classic_summer" end
    local entry = seasons[season] or seasons.other
    local next_season = ({ autumn = "winter", winter = "spring", spring = "summer", summer = "autumn",
        classic_summer = "winter", mild = "wet", wet = "green", green = "dry", dry = "mild",
        temperate = "humid", humid = "lush", lush = "temperate" })[season]
    if state.two_seasons and season == "winter" then next_season = "classic_summer" end
    local known = type(days) == "number" and days >= 0 and days < 1000 and next_season
    local soon = known and days <= 4
    local kit = soon and seasons[next_season] or entry
    local pages = available(state, { "season", unpack(kit[5]) })
    local main = #pages
    for _, extra in ipairs(available(state, kit[6] or {})) do pages[#pages + 1] = extra end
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
        card.soon = soon
        local buildings = { firepit = true, lightning_rod = true, firesuppressor = true, coldfire = true,
            chiminea = true, treasurechest = true }
        for i = 2, main do
            local key = pages[i]
            local item = craft.card(state, lang, key)
            local ready = list.owns(state.stock, key) or item.ready or (state.nearby and state.nearby[key])
            if ready or state.nearby or not buildings[key] then
                list.add(card, item.title, ready and 1 or 0, 1)
                local map = state.nearby
                local at_camp = map and (map.firepit or map.chiminea or map.researchlab or map.researchlab2)
                if not ready and #item.rows > 0 and (at_camp or not buildings[key]) then
                    card.next_gear = card.next_gear or key
                end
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

-- Continue the expanded automatic page without claiming that an offscreen
-- structure is absent. The compact starter popup keeps its completion message.
function M.followup(state, lang)
    local en = lang == "en"
    local camp = site(state, lang)
    if camp.warning then return camp end
    local t = state.temperature
    if type(t) == "number" and t <= 8 then
        return { title = en and "Warm up" or "优先保暖", rows = {}, stage = 3,
            hint = en and "Warm up at a fire. Heat a thermal stone before leaving and wear winter gear."
                or "先在火堆旁取暖。暖石热起来再出门，并穿好保暖装备。" }
    elseif type(t) == "number" and t >= 62 then
        return { title = en and "Cool down" or "优先降温", rows = {}, stage = 3,
            hint = en and "Leave heat sources. Seek shade or an endothermic fire and use a chilled stone."
                or "远离热源，在阴凉处或吸热营火旁降温，使用提前冷藏的暖石。" }
    end
    local season = M.season(state, lang, 1)
    if season.next_gear and (season.soon or state.season == "aporkalypse") then
        local card = craft.card(state, lang, season.next_gear)
        card.stage = 3
        card.title = season.title .. " · " .. card.title
        return card
    end
    if state.established or (state.nearby and state.nearby.firepit and state.nearby.cookpot
        and state.nearby.researchlab2 and state.nearby.icebox) then
        season.stage, season.prepared = 3, not season.next_gear
        return season
    end
    if camp.next_build and craft.available(state, camp.next_build) then
        local card = craft.card(state, lang, camp.next_build)
        card.footer = en and "Build here if your camp needs one." or "若这里是营地，按需补建。"
        return card
    end
    if not state.nearby or not (state.nearby.firepit or state.nearby.researchlab or state.nearby.researchlab2) then
        camp.title = en and "Backpack ready · scout a site" or "背包已备好 · 寻找营地"
    end
    return camp
end

function M.cave(state, lang, index)
    local en, stock = lang == "en", state.stock
    local pages = available(state, { "minerhat", "molehat", "healingsalve", "footballhat" })
    local total = 4 + #pages
    if pages[index - 4] then return craft.card(state, lang, pages[index - 4]), total end
    if index == 2 then return craft.card(state, lang, "lantern"), total end
    if index == 4 then
        local card = { title = en and "Ruins expedition" or "遗迹探索", rows = {} }
        list.add(card, en and "Light" or "光源", stock.light and 1 or 0, 1)
        list.gear(card, stock, en and "Spare light" or "照明补给", { "lightbulb", "fireflies", "wormlight" })
        list.gear(card, stock, en and "Armor or helm" or "护甲或头盔", { "armorwood", "footballhat", "wathgrithrhat", "armorruins", "ruinshat" })
        list.gear(card, stock, en and "Healing" or "治疗补给", { "healingsalve", "bandage", "pocketwatch_heal", "compostwrap" })
        card.hint = en and "Mark a retreat route. Leave fissures and nightmare lights when the warning starts."
            or "沿途记下退路。发现梦魇预兆就远离裂隙和梦魇灯座，等周期平静再探索。"
        local phases = { calm = { "平静", "Calm" }, warn = { "预警", "Warning" },
            wild = { "暴动", "Wild" }, dawn = { "消退", "Dawn" } }
        local phase = state.cave and phases[state.nightmare]
        if phase then
            card.note = en and ("Nightmare cycle · " .. phase[2]) or ("梦魇周期 · " .. phase[1])
        end
        return card, total
    end
    if index == 3 then
        local card = { title = en and "Return route" or "洞穴返程", rows = {} }
        card.hint = en and "Mark the exit. Keep a light for the way back and dodge falling rocks during quakes."
            or "记下出口，预留一份返程照明。地震时保持移动，躲开落石的阴影。"
        card.note = en and "Turn back before the last light runs low." or "最后一件光源耗尽前就要返程。"
        return card, total
    end
    local card = { title = en and "Cave supplies" or "下洞准备", rows = {} }
    list.add(card, en and "Light" or "随身光源", stock.light and 1 or 0, 1)
    local torch = book.ingredients(state, "torch")
    if torch and #torch <= 2 then
        for _, part in ipairs(torch) do
            local label = book.label(part[1], lang)
            list.add(card, en and "Spare " .. label or "备用" .. label, list.have(stock, part[1]),
                list.required(stock, part[2]), part[1])
        end
    else
        card.unknown_spare = true
    end
    list.add(card, en and "Pickaxe" or "镐子", stock.pickaxe and 1 or 0, 1)
    if not stock.light then
        card.hint = en and "Make a torch first. Then pack supplies for a second one."
            or "先准备一件光源，再留做第二把火把的材料。"
    else
        card.hint = en and "Check fuel and pack food. Pick light flowers to refuel a lantern."
            or "检查燃料，带好食物。采摘荧光花，用荧光果给提灯补充燃料。"
    end
    card.note = en and "Keep a backup light even near the entrance." or "洞口附近也要留一份备用照明。"
    if card.unknown_spare then
        card.note = en and "Check the modified torch recipe for a spare." or "火把配方有变，请在制作栏核对备用照明。"
    end
    return card, total
end

return M
