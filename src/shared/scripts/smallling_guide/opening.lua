-- Basic survival recipes. Order determines which gathering instruction appears first.
local list = require("smallling_guide/checklist")
local materials = {
    twigs = {
        zh = "根树枝", en = "twig", plural = "twigs",
        hint = { zh = "采摘小树苗，收集树枝。", en = "Pick saplings for twigs." },
    },
    flint = {
        zh = "块燧石", en = "flint",
        hint = { zh = "在草地和岩石地上捡尖角状的燧石。", en = "Look for loose flint on the ground." },
    },
    cutgrass = {
        zh = "份草", en = "cut grass",
        hint = { zh = "采集黄色草丛，拿到草。", en = "Pick yellow grass tufts." },
    },
    log = {
        zh = "根木头", en = "log", plural = "logs",
        hint = { zh = "用斧头砍树，捡起掉落的木头。", en = "Chop trees and pick up the logs." },
    },
    goldnugget = {
        zh = "个金块", en = "gold nugget", plural = "gold nuggets",
        hint = { zh = "用镐子开采带金色纹路的矿石。", en = "Mine boulders with gold veins." },
    },
    rocks = {
        zh = "块石头", en = "rock", plural = "rocks",
        hint = { zh = "捡地上的石头，或用镐子开采巨石。", en = "Pick up rocks or mine boulders." },
    },
}

local recipes = {
    axe = {
        zh = "斧头", en = "Axe", needs = { { "twigs", 1 }, { "flint", 1 } },
        action = { zh = "打开制作栏做斧头，接着砍树取木头。", en = "Craft an axe, then chop trees for logs." },
    },
    pickaxe = {
        zh = "镐子", en = "Pickaxe", needs = { { "twigs", 2 }, { "flint", 2 } },
        action = { zh = "做一把镐子，找有金色纹路的矿石。", en = "Craft a pickaxe and look for gold veins." },
    },
    researchlab = {
        zh = "科学机器", en = "Science machine",
        needs = { { "log", 4 }, { "goldnugget", 1 }, { "rocks", 4 } },
        action = { zh = "制作科学机器，在营地找块空地放下。", en = "Build a science machine at your camp." },
    },
    backpack = {
        zh = "背包", en = "Backpack", needs = { { "cutgrass", 4 }, { "twigs", 4 } },
        action = { zh = "打开制作栏做背包，装备后能多带物资。", en = "Craft and equip a backpack for more space." },
    },
    torch = {
        zh = "火把", en = "Torch", needs = { { "cutgrass", 2 }, { "twigs", 2 } },
        action = { zh = "制作火把，天黑时装备，远离易燃物。", en = "Craft a torch and equip it after dark." },
    },
    campfire = {
        zh = "营火", en = "Campfire", needs = { { "log", 2 }, { "cutgrass", 3 } },
        action = { zh = "去远离树木的空地生火。", en = "Build a fire in a clearing away from trees." },
    },
}

local function requirements(stock, id)
    return list.ingredients(stock, id, recipes[id].needs, id == "backpack" and 1 or 0)
end

local function missing(stock, needs, name)
    for _, part in ipairs(needs or {}) do
        if part[1] == name then return list.required(stock, part[2]) > list.have(stock, name) end
    end
    return false
end

local function ready(stock, id)
    local needs = requirements(stock, id)
    if not needs then return false end
    for _, part in ipairs(needs) do
        if list.required(stock, part[2]) > list.have(stock, part[1]) then return false end
    end
    return true
end

local function describe(stock, id, lang, night)
    local recipe = recipes[id]
    local zh = lang == "zh"
    local needs, level = requirements(stock, id)
    if not needs then
        return recipe[lang], zh and "配方不可用或含特殊消耗，请查看当前制作栏。"
            or "Check the crafting menu for recipe availability and special costs.", id
    end
    local card = list.recipe(stock, lang, recipe[lang], needs, true)
    local parts, first = {}, nil
    for _, row in ipairs(card.rows) do
        local name, n = row.key, row.need - row.have
        if n > 0 then
            local material = materials[name] or { zh = row.label, en = row.label,
                hint = { zh = "查看当前制作栏，按修改后的配方准备材料。", en = "Check the custom recipe in your crafting menu." } }
            local unit = zh and material.zh or (n > 1 and material.plural or material.en)
            parts[#parts + 1] = n .. " " .. unit
            first = first or material
        end
    end
    local title, hint = recipe[lang] .. "  ·  ", recipe.action[lang]
    if first then
        title = title .. (zh and "还缺 " or "Need ") .. table.concat(parts, zh and "、" or ", ")
        hint = first.hint[lang]
        if night then
            hint = zh and "先靠近现有光源，不要摸黑找材料。" or "Find light first. Avoid gathering in the dark."
        end
    else
        title = title .. (zh and "材料已齐" or "Materials ready")
        if level > (stock.tech or (stock.science and 1 or 0))
            and not (stock.knows and stock.knows(id)) and not (id == "backpack" and stock.knows_pack) then
            if level >= 2 then
                hint = zh and "靠近炼金引擎解锁配方。" or "Prototype this at an alchemy engine."
            elseif id ~= "backpack" then
                hint = zh and "靠近科学机器解锁配方。" or "Prototype this at a science machine."
            else
                hint = zh and "回到科学机器旁，解锁并制作背包。" or "Return to a science machine to prototype it."
            end
        elseif id == "torch" and night then
            hint = zh and "立即制作并装备火把，别停留在黑暗中。" or "Craft and equip a torch now."
        end
    end
    card.hint, card.id = hint, id
    return title, hint, id, card
end

local function lighting(stock, lang, night, lit)
    local zh = lang == "zh"
    if stock.light then
        return zh and "已有随身光源" or "Light source packed",
            zh and "确认光源已装备，留意燃料或剩余耐久。" or "Equip it at night and check its fuel or durability.", "light"
    end
    if night and lit then
        return zh and "当前有光" or "In a lit area",
            zh and "离开亮处前，先准备好随身光源。" or "Pack a light source before leaving.", "lit"
    end
    if stock.fire_buffered then
        return zh and "营火已预制" or "Campfire ready to place",
            zh and "在远离树木的空地放下营火。" or "Place your fire away from trees.", "place_fire"
    end
    if not ready(stock, "torch") and ready(stock, "campfire") then
        return describe(stock, "campfire", lang)
    end
    return describe(stock, "torch", lang, night)
end

-- Each HUD remembers access to science so leaving prototype range won't restart the route.
return function(lang)
    local seen_science = false
    local zh = lang == "zh"
    return function(stock, phase, lit, selected)
        seen_science = seen_science or stock.science or stock.knows_pack
        if recipes[selected] then
            if selected == "researchlab" and stock.lab_buffered then
                return zh and "科学机器已预制" or "Science machine ready",
                    zh and "找块空地放下机器，站在旁边解锁背包。" or "Place it, then stand nearby to prototype a backpack.", "place_lab"
            end
            if selected == "campfire" and stock.fire_buffered then
                return zh and "营火已预制" or "Campfire ready",
                    zh and "在远离树木的空地放下营火。" or "Place it in a clearing.", "place_fire"
            end
            return describe(stock, selected, lang, phase == "night" and not (lit or stock.light))
        end
        if phase ~= "day" then return lighting(stock, lang, phase == "night", lit) end
        if stock.backpack then
            return zh and "开局目标完成" or "Starter goal complete",
                zh and "背包已备好。出门前留好食物和照明。" or "Pack food and light before exploring.", "complete"
        elseif seen_science then
            return describe(stock, "backpack", lang)
        elseif stock.lab_buffered then
            return zh and "科学机器已预制" or "Science machine ready to place",
                zh and "选好营地，放下机器后靠近它解锁背包。" or "Place it and stand nearby to unlock the backpack.", "place_lab"
        end
        local lab = requirements(stock, "researchlab")
        if not stock.axe and missing(stock, lab, "log") then
            return describe(stock, "axe", lang)
        elseif not stock.pickaxe and (missing(stock, lab, "rocks") or missing(stock, lab, "goldnugget")) then
            return describe(stock, "pickaxe", lang)
        end
        return describe(stock, "researchlab", lang)
    end
end
