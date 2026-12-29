-- All tasks share the same stock counts and labels. Only crafting uses cost discounts.
local safe = require("smallling_guide/compat")
local names = {
    twigs = { "树枝", "Twigs" }, cutgrass = { "草", "Grass" }, log = { "木头", "Logs" },
    flint = { "燧石", "Flint" }, rocks = { "石头", "Rocks" }, goldnugget = { "金块", "Gold" },
    charcoal = { "木炭", "Charcoal" }, cutstone = { "石砖", "Cut stone" },
    boards = { "木板", "Boards" }, transistor = { "电子元件", "Electrical parts" },
    gears = { "齿轮", "Gears" }, rope = { "绳子", "Rope" }, silk = { "蜘蛛丝", "Silk" },
    pigskin = { "猪皮", "Pig skin" }, beefalowool = { "牛毛", "Wool" },
    papyrus = { "莎草纸", "Papyrus" }, nitre = { "硝石", "Nitre" },
    cutreeds = { "芦苇", "Reeds" }, ice = { "冰", "Ice" }, petals = { "花瓣", "Petals" },
    lightbulb = { "荧光果", "Light bulbs" }, pickaxe = { "镐子", "Pickaxe" },
    honey = { "蜂蜜", "Honey" }, honeycomb = { "蜂巢", "Honeycomb" },
    ash = { "灰烬", "Ashes" }, spidergland = { "蜘蛛腺体", "Spider gland" },
    seeds = { "种子", "Seeds" }, bee = { "蜜蜂", "Bee" }, fireflies = { "萤火虫", "Fireflies" },
    houndstooth = { "犬牙", "Hound tooth" }, strawhat = { "草帽", "Straw hat" },
    mole = { "鼹鼠", "Moleworm" }, wormlight = { "发光浆果", "Glow berry" },
    boneshard = { "骨头碎片", "Bone shards" }, tentaclespots = { "触手皮", "Spots" },
    deerclops_eyeball = { "巨鹿眼球", "Eyeball" }, horn = { "牛角", "Horn" },
    rabbit = { "兔子", "Rabbit" }, sand = { "沙子", "Sand" }, limestone = { "石灰岩", "Limestone" },
    bamboo = { "竹子", "Bamboo" }, vine = { "藤蔓", "Vine" }, palmleaf = { "椰树叶", "Palm leaf" },
    fabric = { "布料", "Cloth" }, cork = { "软木", "Cork" }, peagawkfeather = { "孔雀羽毛", "Feather" },
    blubber = { "鲸脂", "Blubber" }, messagebottleempty = { "空瓶子", "Bottle" },
    snakeskin = { "蛇皮", "Snakeskin" }, stinger = { "蜂刺", "Stinger" },
    berries = { "浆果", "Berries" }, berries_cooked = { "烤浆果", "Roasted berries" },
    carrot = { "胡萝卜", "Carrots" }, carrot_cooked = { "烤胡萝卜", "Roast carrots" },
    monstermeat = { "怪物肉", "Monster meat" }, cookedmonstermeat = { "烤怪物肉", "Cooked monster" },
    meat = { "大肉", "Meat" }, cookedmeat = { "烤大肉", "Cooked meat" },
    smallmeat = { "小肉", "Morsels" }, cookedsmallmeat = { "烤小肉", "Cooked morsels" },
    bird_egg = { "鸟蛋", "Eggs" }, bird_egg_cooked = { "煎蛋", "Cooked eggs" },
    drumstick = { "鸡腿", "Drumsticks" }, drumstick_cooked = { "炸鸡腿", "Fried drumsticks" },
    pumpkin = { "南瓜", "Pumpkin" }, eggplant = { "茄子", "Eggplant" },
    corn = { "玉米", "Corn" }, corn_cooked = { "爆米花", "Popcorn" },
    dragonfruit = { "火龙果", "Dragon fruit" }, pomegranate = { "石榴", "Pomegranate" },
    froglegs = { "蛙腿", "Frog legs" }, butterflywings = { "蝴蝶翅膀", "Wings" },
    butter = { "黄油", "Butter" }, cave_banana = { "香蕉", "Banana" },
    eel = { "鳗鱼", "Eel" }, pondeel = { "活鳗鱼", "Live eel" },
    fish = { "鱼", "Fish" }, pondfish = { "淡水鱼", "Pond fish" }, cutlichen = { "苔藓", "Lichen" },
    berries_juicy = { "多汁浆果", "Juicy berries" }, kelp = { "海带", "Kelp" },
    kelp_dried = { "干海带", "Dried kelp" }, fishmeat_small = { "小鱼块", "Fish morsel" },
    fishmeat = { "鱼肉", "Fish meat" }, acorn = { "桦栗果", "Birchnut" },
    tomato = { "番茄", "Tomato" }, onion = { "洋葱", "Onion" }, garlic = { "大蒜", "Garlic" },
    potato = { "土豆", "Potato" }, pepper = { "辣椒", "Pepper" }, fig = { "无花果", "Fig" },
    asparagus = { "芦笋", "Asparagus" }, goatmilk = { "羊奶", "Goat milk" },
    watermelon = { "西瓜", "Melon" }, cactus_flower = { "仙人掌花", "Cactus flower" },
    forgetmelots = { "必忘我", "Forget-me-lots" }, tallbirdegg = { "高脚鸟蛋", "Tallbird egg" },
    royal_jelly = { "蜂王浆", "Royal jelly" },
}

local M = {}

function M.label(id, lang)
    local entry = names[id]
    if not entry then
        local raw = id:match("^(.+)_cooked$")
        if raw and names[raw] then
            return lang == "en" and "Cooked " .. names[raw][2]:lower() or "熟" .. names[raw][1]
        end
    end
    return entry and entry[lang == "en" and 2 or 1] or id
end

function M.have(stock, key)
    -- Use the exact prefab for ingredients such as the ordinary pickaxe in a thermal stone.
    if stock.count then return stock.count(key) end
    local n = stock[key]
    if type(n) == "number" then return n end
    return n and 1 or 0
end

function M.required(stock, amount)
    return stock.cost and stock.cost[amount] or amount
end

-- Never guess an ingredient list if the game has removed a recipe, uses a
-- non-material cost, or the full recipe would not fit in the four-row panel.
local function read_ingredients(recipe, tech)
    if type(recipe) ~= "table" or type(recipe.ingredients) ~= "table"
        or #recipe.ingredients < 1 or #recipe.ingredients > 4 then return end
    for i in pairs(recipe.ingredients) do
        if not safe.amount(i) or i < 1 or i > #recipe.ingredients then return end
    end
    for _, name in ipairs({ "character_ingredients", "tech_ingredients" }) do
        if recipe[name] and (type(recipe[name]) ~= "table" or next(recipe[name])) then return end
    end
    local needs, seen = {}, {}
    for i = 1, #recipe.ingredients do
        local part = recipe.ingredients[i]
        if type(part) ~= "table" or type(part.type) ~= "string" or part.type == "" or seen[part.type]
            or not safe.amount(part.amount) or part.amount < 1 then return end
        needs[#needs + 1] = { part.type, part.amount }
        seen[part.type] = true
    end
    local level = type(recipe.level) == "table" and recipe.level.SCIENCE
    return needs, safe.amount(level) and level or tech, recipe.numtogive
end

function M.ingredients(stock, id, standard, tech)
    if not stock.recipe then return standard, tech end
    -- Some mods wrap recipe objects in proxy tables with throwing accessors.
    return safe.call("recipe data", read_ingredients, stock.recipe(id), tech)
end

function M.owns(stock, key)
    if stock.owns then return stock.owns(key) end
    return M.have(stock, key) > 0
end

function M.gear(card, stock, label, items)
    for _, key in ipairs(items) do
        if M.owns(stock, key) then
            M.add(card, label, 1, 1)
            return
        end
    end
    M.add(card, label, 0, 1)
end

function M.add(card, label, have, need, key)
    card.rows[#card.rows + 1] = { label = label, have = have, need = need, key = key }
    if have < need then
        card.missing = (card.missing or 0) + need - have
        card.target = card.target or key
    end
end

function M.recipe(stock, lang, title, ingredients, crafting)
    local card = { title = title, rows = {} }
    for _, pair in ipairs(ingredients) do
        local key, amount = pair[1], pair[2]
        local need = crafting and M.required(stock, amount) or amount
        M.add(card, M.label(key, lang), M.have(stock, key), need, key)
    end
    return card
end

return M
