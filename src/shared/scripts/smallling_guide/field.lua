local list = require("smallling_guide/checklist")
local craft = require("smallling_guide/craft")
local nearby = require("smallling_guide/nearby")
local M = {}

local encounters = require("smallling_guide/encounters")
local equipment = {
    { "武器", "Weapon", { "spear", "spear_wathgrithr", "hambat", "nightsword", "tentaclespike", "ruins_bat", "glasscutter" } },
    { "护甲或头盔", "Armor or helm", { "armorwood", "armorgrass", "armormarble", "footballhat", "wathgrithrhat", "wathgrithr_improvedhat", "armorruins", "ruinshat", "armordragonfly", "armorsnurtleshell" } },
    { "治疗补给", "Healing", { "healingsalve", "bandage", "perogies", "dragonpie", "honeyham", "jellybean" } },
}
local function combat_kit(state, lang, boss)
    local en, stock = lang == "en", state.stock
    local card = { title = en and "Combat kit" or "战前准备", rows = {},
        hint = en and "Wear armor. Check durability, bring healing items and scout a clear escape route."
            or "穿好护甲，检查耐久，带上治疗物品。先看好退路再接战。" }
    for i, row in ipairs(equipment) do
        if i == 3 and state.character == "wanda" then
            list.gear(card, stock, en and "Ageless watch" or "返老还童表", { "pocketwatch_heal" })
        elseif i == 3 and state.character == "wormwood" then
            list.gear(card, stock, en and "Healing" or "治疗补给", { "healingsalve", "bandage", "poop", "compostwrap" })
        else
            list.gear(card, stock, row[en and 2 or 1], row[3])
        end
    end
    list.add(card, en and "Light" or "随身光源", stock.light and 1 or 0, 1)
    card.note = en and "Common items only. Check quantity and durability." or "只检查常见物品，数量、耐久需自行确认。"
    if boss then
        card.title = boss[en and 3 or 2]
        card.hint = boss[en and 5 or 4]
        local seen = state.nearby and state.nearby[boss[1]]
        if seen then
            card.warning = true
            card.footer = nearby.label(seen, card.title, lang)
        end
    end
    return card
end

function M.threat(state)
    local closest, target
    if state.nearby then
        for _, boss in ipairs(encounters.entries) do
            local hit = state.nearby[boss[1]]
            if hit and (not closest or hit.distance < closest) then
                closest, target = hit.distance, boss
            end
        end
    end
    return target
end

function M.combat(state, lang, index)
    local gear = {}
    for _, id in ipairs({ "spear", "armorwood", "footballhat", "armorgrass", "hambat", "healingsalve", "bandage" }) do
        if craft.available(state, id) then gear[#gear + 1] = id end
    end
    local pages = {}
    for _, boss in ipairs(encounters.entries) do
        if encounters.available(state, boss) then pages[#pages + 1] = boss end
    end
    local total = 1 + #gear + #pages
    if gear[index - 1] then return craft.card(state, lang, gear[index - 1]), total end
    local selected = pages[index - #gear - 1] or M.threat(state)
    return combat_kit(state, lang, selected), total
end

local survivors = {
    wilson = { "威尔逊", "Wilson", "入冬前留好胡子保暖。天气转热时再考虑刮掉。",
        "Grow a beard before winter for insulation. Shave when warm weather returns." },
    willow = { "薇洛", "Willow", "随身带好打火机。照明和取暖时远离干草、树林和营地。",
        "Carry your lighter. Keep flames away from dry grass, trees and camp." },
    wolfgang = { "沃尔夫冈", "Wolfgang", "出门前补足食物，别在饥饿时勉强接战。",
        "Stock up on food. Avoid taking on a fight when hungry." },
    wendy = { "温蒂", "Wendy", "让阿比盖尔对付成群的小型敌人。遇到重击型敌人及时撤离。",
        "Let Abigail handle swarms. Retreat from heavy hitters before she takes too much damage." },
    wx78 = { "WX-78", "WX-78", "提前做好防雨装备，注意潮湿带来的伤害。",
        "Prepare rain protection early. Watch out for damage from getting wet." },
    wickerbottom = { "薇克巴顿", "Wickerbottom", "采芦苇做莎草纸，读书前预留理智恢复手段。无法靠睡觉恢复。",
        "Collect reeds for papyrus. Bring sanity food before reading. Sleep cannot help you." },
    woodie = { "伍迪", "Woodie", "用露西砍树，留意变身和满月。变身前把物资放在安全位置。",
        "Chop with Lucy. Watch for transformations and full moons. Leave supplies somewhere safe." },
    wes = { "韦斯", "Wes", "优先储备食物。用陷阱或盟友减少正面战斗，留好撤退路线。",
        "Stock food first. Use traps or allies to reduce direct fights and keep a clear escape route." },
    waxwell = { "麦斯威尔", "Maxwell", "利用暗影帮手收集资源。生命上限偏低，接战前先穿护甲。",
        "Use shadows to gather supplies. Protect your low health with armor before fighting." },
    wathgrithr = { "薇格弗德", "Wigfrid", "优先收集肉类。检查战盔耐久，利用可控的小型战斗维持状态。",
        "Prioritize meat. Check helmet durability and take manageable fights to sustain yourself." },
    webber = { "韦伯", "Webber", "用肉招募蜘蛛。靠近猪人村之前先绕开敌对猪人。",
        "Recruit spiders with meat. Avoid hostile pigs when approaching their villages." },
    warly = { "沃利", "Warly", "携带便携烹饪锅和多种食材，轮流做不同料理。",
        "Carry the portable crock pot and varied ingredients. Alternate dishes." },
    winona = { "薇诺娜", "Winona", "连续制作前备好食物。部署投石机时预留供电空间。",
        "Eat before a long crafting session. Leave room for a generator near catapults." },
    wortox = { "沃拓克斯", "Wortox", "保留灵魂用于跳跃和治疗，靠近队友后释放灵魂。",
        "Keep souls for hops and healing. Release them near teammates." },
    wormwood = { "沃姆伍德", "Wormwood", "种植作物和树木维持理智。用肥料等方式恢复生命。",
        "Plant crops and trees for sanity. Use fertilizer to heal." },
    wurt = { "沃特", "Wurt", "以蔬果为主，提前储备素食。烹饪页会只推荐无肉料理。",
        "Store fruit and vegetables early. The cooking page only recommends meatless meals." },
    walter = { "沃尔特", "Walter", "用弹弓保持距离，穿好护甲。受伤还会影响理智。",
        "Keep a distance with the slingshot. Wear armor to avoid losing health and sanity together." },
    wanda = { "旺达", "Wanda", "留意年龄，用返老还童表回溯。不要依靠普通食物恢复年龄。",
        "Watch your age. Use an Ageless Watch to reverse aging. Food cannot turn back time." },
    walani = { "瓦拉尼", "Walani", "用冲浪板探路，出海前检查耐久和回程照明。",
        "Scout on the surfboard. Check durability and bring light for the return trip." },
    wilbur = { "威尔伯", "Wilbur", "善用持续移动后的奔跑速度，提前准备香蕉和远行口粮。",
        "Use your running speed on long routes. Pack bananas and travel food." },
    woodlegs = { "木腿船长", "Woodlegs", "长期停留陆地时注意理智。出航前备好修船材料和照明。",
        "Watch sanity on land. Carry boat repair supplies and a light before sailing." },
    wagstaff = { "瓦格斯塔夫", "Wagstaff", "先准备护目镜改善视野。把食材烹熟再吃。",
        "Craft goggles to improve vision. Cook food before eating it." },
    wilba = { "薇尔芭", "Wilba", "留意月相和诅咒。提前备好食物，在安全地点处理变身。",
        "Check the moon and the curse. Prepare food and find a safe place before transforming." },
    wheeler = { "薇勒", "Wheeler", "保持背包轻便，预留闪避空间，出发前用寻宝仪规划路线。",
        "Travel light and leave room to dodge. Use the Navigadget to plan your route." },
    wonkey = { "芜猴", "Wonkey", "想解除诅咒时，带香蕉去月亮码头找猴女王。留意背包中剩余的诅咒饰品。",
        "Bring bananas to the Moon Quay queen to lift the curse. Check for remaining trinkets." },
}

-- This last row is an optional supply suggestion, never a progression gate.
local supplies = {
    wilson = { "备用剃刀", "Razor", { "razor" } },
    willow = { "打火机", "Lighter", { "lighter" } },
    wolfgang = { "肉食补给", "Meat dish", { "meatballs", "bonestew", "perogies", "honeyham" } },
    wendy = { "阿比盖尔花", "Flower", { "abigail_flower" } },
    wx78 = { "防雨用具", "Rain gear", { "umbrella", "eyebrellahat", "raincoat", "rainhat" } },
    wickerbottom = { "莎草纸", "Papyrus", { "papyrus" } },
    woodie = { "露西斧", "Lucy", { "lucy" } },
    wes = { "陷阱", "Trap", { "trap" } },
    waxwell = { "暗影秘典", "Codex", { "waxwelljournal" } },
    wathgrithr = { "战盔", "Battle helm", { "wathgrithrhat", "wathgrithr_improvedhat" } },
    webber = { "招募用肉", "Meat", { "monstermeat", "cookedmonstermeat", "smallmeat", "meat" } },
    warly = { "便携锅", "Portable pot", { "portablecookpot_item" } },
    winona = { "胶带", "Trusty tape", { "sewing_tape" } },
    wortox = { "灵魂", "Soul", { "wortox_soul" } },
    wormwood = { "肥料", "Fertilizer", { "poop", "compostwrap", "fertilizer", "compost" } },
    wurt = { "素食补给", "Plant food", { "berries", "carrot", "dragonpie", "jammypreserves", "ratatouille", "kelp_dried" } },
    walter = { "弹弓", "Slingshot", { "slingshot" } },
    wanda = { "返老还童表", "Heal watch", { "pocketwatch_heal" } },
    walani = { "冲浪板", "Surfboard", { "surfboard_item" } },
    wilbur = { "香蕉", "Banana", { "banana", "banana_cooked", "cave_banana" } },
    woodlegs = { "修船工具", "Boat repair", { "boatrepairkit" } },
    wagstaff = { "护目镜", "Goggles", { "gogglesnormalhat", "gogglesheathat", "gogglesarmorhat", "gogglesnightvisionhat" } },
    wilba = { "银项链", "Necklace", { "silvernecklace" } },
    wheeler = { "寻宝仪", "Navigadget", { "wheeler_tracker" } },
    wonkey = { "香蕉", "Banana", { "cave_banana" } },
}

function M.character(state, lang)
    local en = lang == "en"
    local who = survivors[state.character]
    local extra = supplies[state.character]
    local title = who and who[en and 2 or 1] or (en and "Survivor" or "生存准备")
    local hint = who and who[en and 4 or 3] or (en and "Check food restrictions. Pack a light and armor before exploring."
        or "先确认角色的饮食限制，出门前准备光源与护甲。")
    if state.character == "wolfgang" and state.edition == "dst" then
        extra = { "哑铃", "Dumbbell", { "dumbbell", "dumbbell_golden", "dumbbell_marble",
            "dumbbell_gem", "dumbbell_heat", "dumbbell_redgem", "dumbbell_bluegem" } }
        hint = en and "Train with a dumbbell. Check mightiness and hunger before fighting."
            or "用哑铃锻炼。作战前检查力量值和饥饿值。"
    end
    local card = { title = title, hint = hint, rows = {} }
    local stock = state.stock
    list.add(card, en and "Light" or "光源", stock.light and 1 or 0, 1)
    list.add(card, en and "Backpack" or "背包", stock.backpack and 1 or 0, 1)
    list.gear(card, stock, en and "Armor or helm" or "护甲或头盔", equipment[2][3])
    if extra then
        list.gear(card, stock, extra[en and 2 or 1], extra[3])
        card.note = en and "Last row · optional carried supplies." or "末行是该角色的可选随身用品。"
    end
    return card, 1
end

return M
