-- For edition/DLC-dependent recipes read the active game's ingredient list first.
local list = require("smallling_guide/checklist")
local book = require("smallling_guide/blueprints")
local production = require("smallling_guide/production")
local M = { available = book.available }

local sources = {
    smallmeat = { "捕捉兔子或猎取小型动物。", "Trap rabbits or hunt small animals." },
    monstermeat = { "击败落单的蜘蛛或猎犬。做菜时控制用量。", "Hunt spiders or hounds. Limit the amount used in a dish." },
    drumstick = { "在浆果丛附近寻找火鸡。", "Look for gobblers near berry bushes." },
    berries = { "采摘成熟的浆果丛。", "Pick ripe berry bushes." },
    berries_juicy = { "采摘多汁浆果丛并尽快捡起果实。", "Pick a juicy berry bush and collect the fallen berries." },
    carrot = { "捡野生胡萝卜，也可以种植。", "Pick wild carrots or grow your own." },
    bird_egg = { "给鸟笼里的鸟喂可接受的肉类。", "Feed suitable meat to a caged bird." },
    fishmeat_small = { "处理小型海鱼，或处理钓起的淡水鱼。", "Prepare small ocean fish or pond fish." },
    fishmeat = { "钓取并处理较大的海鱼。", "Catch and prepare larger ocean fish." },
    pondfish = { "用淡水钓竿在池塘钓鱼。", "Use a freshwater fishing rod at a pond." },
    fish = { "在池塘钓鱼，注意岸边的青蛙。", "Fish at a pond. Watch for frogs on the shore." },
    eel = { "在洞穴深处的池塘钓鳗鱼。", "Fish in ponds deep underground." },
    pondeel = { "在地下池塘钓到鳗鱼，保留活体。", "Catch an eel in a cave pond and keep it alive." },
    froglegs = { "在池塘边用陷阱捕捉青蛙。", "Trap frogs at the edge of a pond." },
    butterflywings = { "晴天在花丛边寻找蝴蝶。", "Hunt butterflies around flowers in daylight." },
    butter = { "猎取蝴蝶时有很小概率掉落黄油。", "Butter is a rare drop from butterflies." },
    kelp = { "沿海寻找海带并采收。", "Harvest kelp along the coast." },
    kelp_dried = { "把海带放上晾肉架晾干。", "Put kelp on a drying rack." },
    cutlichen = { "深入洞穴，在有苔藓的区域采摘。", "Harvest lichen in the depths of the caves." },
    acorn = { "秋天砍伐成熟的桦树。", "Chop mature birchnut trees in autumn." },
    goatmilk = { "击败带电的伏特羊时留意掉落的羊奶。", "Check for milk after fighting a charged volt goat." },
    cactus_flower = { "夏季穿好护甲再采仙人掌。", "Wear armor to pick desert cacti in summer." },
    royal_jelly = { "击败蜂王后收集蜂王浆。", "Collect royal jelly after defeating the Bee Queen." },
    forgetmelots = { "在农田中留意开花的必忘我。", "Look for flowering forget-me-lots in farm plots." },
    cave_banana = { "采摘洞穴香蕉树。", "Pick bananas from cave banana trees." },
    tallbirdegg = { "高脚鸟巢里可以找到，注意守巢的亲鸟。", "Look in tallbird nests. Watch for the guarding parent." },
    fig = { "出海寻找水中木，在树冠下采集无花果。", "Look for figs under giant water tree canopies." },
    stinger = { "驱离蜂群后，留意蜜蜂掉落的蜂刺。", "Look for bee stingers after the swarm disperses." },
    blubber = { "在海滩查找鲸鱼留下的鲸脂。", "Look for blubber from beached whales." },
    palmleaf = { "砍伐椰树，捡起椰树叶。", "Chop palm trees and gather the leaves." },
    bamboo = { "用砍刀采集竹丛。", "Cut bamboo patches with a machete." },
    messagebottleempty = { "读完漂流瓶里的信，保留空瓶。", "Read a message in a bottle and keep the empty bottle." },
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
    meat = { "从大型动物获取生大肉。制作火腿棒时不能用小肉替代。", "Hunt large animals for raw meat. Morsels cannot be used for ham bats." },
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

for _, id in ipairs({ "asparagus", "dragonfruit", "pumpkin", "eggplant", "corn", "pomegranate", "garlic",
    "pepper", "potato", "tomato", "onion", "watermelon" }) do
    sources[id] = { "在农田播种，作物成熟后采收。", "Plant seeds on a farm and harvest the mature crop." }
end

local cooked = { cookedsmallmeat = "smallmeat", cookedmeat = "meat", cookedmonstermeat = "monstermeat" }
function M.source(key, lang)
    if sources[key] then return sources[key][lang == "en" and 2 or 1] end
    local raw = cooked[key] or key:match("^(.+)_cooked$")
    if raw and sources[raw] then
        local name = book.label(raw, lang)
        return lang == "en" and ("Roast " .. name .. " over a fire.") or ("将" .. name .. "放在火上烤熟。")
    end
end

local function shopping(state, card, lang, id)
    local plan = production.calculate(state, id, 1, true)
    if not plan or #plan.steps < 2 then return end
    local names, gather, en = {}, {}, lang == "en"
    for _, raw in ipairs(plan.raw) do
        local gap = raw.need - raw.have
        if gap > 0 then
            names[#names + 1] = book.label(raw.key, lang) .. " x" .. gap
            gather[#gather + 1] = { key = raw.key, need = gap }
        end
    end
    if #names > 5 then return end
    card.gather, card.target = gather, plan.first
    local step = book.label(plan.steps[1].key, lang)
    if not card.target then
        return en and ("Raw materials ready. Make " .. step .. " first.") or ("原料已齐，先做" .. step .. "。")
    end
    if en then return "Gather " .. table.concat(names, ", ") .. ". Make " .. step .. " first." end
    return "算上前置，还需" .. table.concat(names, "、") .. "。先做" .. step .. "。"
end

local function get_hint(key, lang)
    return M.source(key, lang) or (lang == "en" and "Check the crafting menu for the missing ingredient."
        or "在制作栏查看缺少的材料。")
end

function M.card(state, lang, id)
    local stock, en = state.stock, lang == "en"
    local title = book.label(id, lang)
    if book.buffered(stock, id) then
        return { id = id, title = title, rows = {}, hint = en and "Already built. Select the blueprint and place it in a clearing."
            or "已预制。在制作栏选择它，找块空地放下。", ready = true }
    end
    local needs, level = book.ingredients(state, id)
    if not needs then
        return { id = id, title = title, rows = {}, hint = en and "Recipe unavailable or changed. Check the crafting menu."
            or "当前配方不可用或已变更，请查看游戏制作栏。" }
    end
    local card = list.recipe(stock, lang, title, needs, true)
    card.id = id
    local locked = book.station(stock, id, level)
    if locked then
        if level >= 2 then
            card.note = en and "Prototype at an alchemy engine" or "首次制作需靠近炼金引擎"
        else
            card.note = en and "Prototype at a science machine" or "首次制作需靠近科学机器"
        end
    end
    if card.target then
        card.hint = shopping(state, card, lang, id) or get_hint(card.target, lang)
    elseif locked then
        card.hint = en and "Materials ready. Go to the station to prototype it." or "材料已齐。靠近科技设备解锁制作。"
    else
        card.hint = en and "Materials ready. Open the crafting menu." or "材料已齐，打开制作栏制作。"
    end
    return card
end

return M
