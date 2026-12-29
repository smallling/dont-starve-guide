-- All tasks share the same stock counts and labels. Only crafting uses cost discounts.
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
    honey = { "蜂蜜", "Honey" },
    berries = { "浆果", "Berries" }, berries_cooked = { "烤浆果", "Roasted berries" },
    carrot = { "胡萝卜", "Carrots" }, carrot_cooked = { "烤胡萝卜", "Roast carrots" },
    monstermeat = { "怪物肉", "Monster meat" }, cookedmonstermeat = { "烤怪物肉", "Cooked monster" },
    meat = { "大肉", "Meat" }, cookedmeat = { "烤大肉", "Cooked meat" },
    smallmeat = { "小肉", "Morsels" }, cookedsmallmeat = { "烤小肉", "Cooked morsels" },
    bird_egg = { "鸟蛋", "Eggs" }, bird_egg_cooked = { "煎蛋", "Cooked eggs" },
    drumstick = { "鸡腿", "Drumsticks" }, drumstick_cooked = { "炸鸡腿", "Fried drumsticks" },
}

local M = {}

function M.label(id, lang)
    local entry = names[id]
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
