-- A pattern describes one safe, concrete four-slot combination, not every
-- possible recipe in the game. Groups are disjoint or consumed in order.
local M = {}
local groups = {
    morsel = { "smallmeat", "cookedsmallmeat", "drumstick", "drumstick_cooked" },
    big = { "meat", "cookedmeat" },
    full = { "monstermeat", "cookedmonstermeat", "meat", "cookedmeat" },
    anymeat = { "smallmeat", "cookedsmallmeat", "monstermeat", "cookedmonstermeat",
        "drumstick", "drumstick_cooked", "meat", "cookedmeat" },
    fruit = { "berries", "berries_cooked" },
    veg = { "carrot", "carrot_cooked" },
    produce = { "berries", "berries_cooked", "carrot", "carrot_cooked" },
    egg = { "bird_egg", "bird_egg_cooked" },
    catch = { "fish", "fish_cooked", "eel", "eel_cooked" },
    algae = { "cutlichen" },
}
local dst = {
    fruit = { "berries", "berries_cooked", "berries_juicy", "berries_juicy_cooked" },
    produce = { "berries", "berries_cooked", "berries_juicy", "berries_juicy_cooked", "carrot", "carrot_cooked" },
    catch = { "fishmeat_small", "fishmeat_small_cooked", "pondfish", "fishmeat", "fishmeat_cooked",
        "fish", "fish_cooked", "eel", "eel_cooked", "pondeel" },
    fillet = { "fishmeat", "fishmeat_cooked", "fish", "fish_cooked" },
    algae = { "kelp", "kelp_cooked", "kelp_dried", "cutlichen" },
    nut = { "acorn_cooked", "acorn" },
}
for _, name in ipairs({ "pumpkin", "eggplant", "dragonfruit", "pomegranate", "froglegs", "eel", "corn",
    "cave_banana", "potato", "tomato", "onion", "garlic", "asparagus", "pepper" }) do
    groups[name] = { name, name .. "_cooked" }
end
function M.options(key, multiplayer)
    if key == "filler" then
        if multiplayer then return dst.filler end
        return groups.produce
    end
    return (multiplayer and dst[key]) or groups[key] or { key }
end
dst.filler = { unpack(dst.produce) }
dst.filler[#dst.filler + 1] = "ice"

-- ID, Chinese and English titles, diet, main use, then one or more patterns.
-- The ordinary pot can make different dishes from a morsel and from full meat.
local recipes = {}
local function dish(id, zh, en, meat, use, ...)
    local rec = { id = id, zh = zh, en = en, meat = meat, use = use, patterns = { ... } }
    recipes[#recipes + 1] = rec
    return rec
end

dish("meatballs", "肉丸", "Meatballs", true, "food",
    { "anymeat", "produce", "produce", "filler" }, { "full", "filler", "filler", "filler" })
dish("perogies", "饺子", "Pierogi", true, "heal", { "egg", "anymeat", "veg", "filler" })
dish("bonestew", "炖肉汤", "Meaty stew", true, "feast", { "big", "big", "full", "filler" })
dish("honeyham", "蜜汁火腿", "Honey ham", true, "food", { "big", "full", "honey", "filler" })
dish("jammypreserves", "果酱", "Jam", false, "food", { "fruit", "fruit", "fruit", "fruit" })
dish("ratatouille", "蔬菜杂烩", "Ratatouille", false, "food", { "veg", "produce", "produce", "produce" })
dish("fishsticks", "炸鱼排", "Fish sticks", true, "heal", { "catch", "twigs", "filler", "filler" })
dish("dragonpie", "火龙果派", "Dragonpie", false, "heal", { "dragonfruit", "twigs", "twigs", "twigs" })
dish("baconeggs", "培根煎蛋", "Bacon and eggs", true, "food", { "egg", "egg", "full", "morsel" },
    { "egg", "egg", "big", "full" })
dish("honeynuggets", "蜜汁卤肉", "Honey nuggets", true, "food", { "anymeat", "honey", "filler", "filler" })
dish("frogglebunwich", "蛙腿三明治", "Froggle bunwich", true, "food", { "froglegs", "veg", "produce", "produce" })
dish("butterflymuffin", "蝴蝶松饼", "Butter muffin", false, "heal", { "butterflywings", "veg", "twigs", "twigs" })
dish("taffy", "太妃糖", "Taffy", false, "taffy", { "honey", "honey", "honey", "twigs" })
dish("pumpkincookie", "南瓜饼干", "Pumpkin cookies", false, "mind", { "pumpkin", "honey", "honey", "twigs" })
dish("stuffedeggplant", "酿茄子", "Stuffed eggplant", false, "food", { "eggplant", "veg", "twigs", "twigs" })
dish("kabobs", "肉串", "Kabobs", true, "food", { "anymeat", "twigs", "produce", "produce" })
dish("turkeydinner", "火鸡正餐", "Turkey dinner", true, "food", { "drumstick", "drumstick", "full", "produce" })
dish("fishtacos", "鱼肉玉米卷", "Fish tacos", true, "food", { "catch", "corn", "produce", "produce" })
dish("fruitmedley", "水果圣代", "Fruit medley", false, "heal", { "pomegranate", "pomegranate", "pomegranate", "twigs" })
dish("waffles", "华夫饼", "Waffles", false, "heal", { "butter", "fruit", "egg", "twigs" })
dish("unagi", "鳗鱼料理", "Unagi", true, "food", { "eel", "algae", "twigs", "twigs" })

local common = #recipes
dish("bunnystew", "炖兔子", "Bunny stew", true, "warm", { "morsel", "ice", "ice", "filler" })
dish("trailmix", "什锦干果", "Trail mix", false, "heal", { "nut", "fruit", "fruit", "twigs" })
dish("hotchili", "辣椒炖肉", "Spicy chili", true, "warm", { "full", "morsel", "veg", "veg" },
    { "big", "full", "veg", "veg" })
dish("surfnturf", "海鲜牛排", "Surf and turf", true, "heal", { "fillet", "fillet", "big", "produce" })
dish("icecream", "冰淇淋", "Ice cream", false, "mind", { "ice", "honey", "goatmilk", "fruit" },
    { "ice", "honey", "butter", "fruit" })
dish("pepperpopper", "酿辣椒", "Stuffed peppers", true, "warm", { "pepper", "anymeat", "produce", "produce" })
dish("asparagussoup", "芦笋汤", "Asparagus soup", false, "food", { "asparagus", "veg", "veg", "filler" })
dish("potatotornado", "旋风土豆", "Potato tornado", false, "mind", { "potato", "twigs", "twigs", "produce" })
dish("salsa", "莎莎酱", "Salsa", false, "mind", { "tomato", "onion", "produce", "produce" })
dish("mashedpotatoes", "奶油土豆泥", "Potato puree", false, "mind", { "potato", "potato", "garlic", "filler" })
dish("justeggs", "普通煎蛋", "Plain omelette", true, "food", { "egg", "egg", "egg", "egg" })
dish("veggieomlet", "早餐锅", "Breakfast skillet", true, "food", { "egg", "veg", "fruit", "fruit" })
dish("watermelonicle", "西瓜冰棍", "Melonsicle", false, "cool", { "watermelon", "ice", "twigs", "twigs" })
dish("flowersalad", "花沙拉", "Flower salad", false, "heal", { "cactus_flower", "veg", "veg", "ice" })
dish("jellybean", "彩虹糖豆", "Jellybeans", false, "heal", { "royal_jelly", "fruit", "fruit", "fruit" })
dish("sweettea", "舒缓茶", "Soothing tea", false, "mind", { "forgetmelots", "honey", "ice", "fruit" })
dish("bananapop", "香蕉冻", "Banana pop", false, "cool", { "cave_banana", "ice", "twigs", "twigs" })
dish("talleggs", "高脚鸟蛋饭", "Tall Scotch eggs", true, "feast", { "tallbirdegg", "veg", "fruit", "fruit" })
dish("ceviche", "酸橘汁腌鱼", "Ceviche", true, "cool", { "fillet", "fillet", "ice", "ice" })
dish("figatoni", "无花果意面", "Figatoni", false, "food", { "fig", "veg", "veg", "filler" })
dish("bananajuice", "香蕉奶昔", "Banana shake", false, "mind", { "cave_banana", "cave_banana", "ice", "ice" })

function M.menu(state)
    local menu = {}
    for i, entry in ipairs(recipes) do
        if (i <= common or state.edition == "dst")
            and not (state.character == "wurt" and entry.meat)
            and not (state.character == "wathgrithr" and not entry.meat) then
            menu[#menu + 1] = entry
        end
    end
    return menu
end

return M
