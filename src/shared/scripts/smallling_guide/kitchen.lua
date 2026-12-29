-- A small book of deterministic four-slot combinations, not a simulator of every
-- modded pot rule. Never call CalculateRecipe: that can consume gameplay RNG.
local list = require("smallling_guide/checklist")
local small = { "smallmeat", "cookedsmallmeat", "monstermeat", "cookedmonstermeat",
    "drumstick", "drumstick_cooked", "meat", "cookedmeat" }
local large = { "meat", "cookedmeat" }
local fruits = { "berries", "berries_cooked" }
local veg = { "carrot", "carrot_cooked" }
local eggs = { "bird_egg", "bird_egg_cooked" }

local dishes = {
    { "meatballs", "肉丸", "Meatballs", true, { { small, 1 }, { "filler", 3 } } },
    { "perogies", "饺子", "Pierogi", true, { { eggs, 1 }, { small, 1 }, { veg, 1 }, { "filler", 1 } } },
    { "bonestew", "炖肉汤", "Meaty stew", true, { { large, 3 }, { "filler", 1 } } },
    { "honeyham", "蜜汁火腿", "Honey ham", true, { { large, 2 }, { { "honey" }, 1 }, { "filler", 1 } } },
    { "jammypreserves", "果酱", "Jam", false, { { fruits, 4 } } },
    { "ratatouille", "蔬菜杂烩", "Ratatouille", false, { { veg, 1 }, { "vegfill", 3 } } },
}

local function recipe(state, lang, dish)
    local en, stock = lang == "en", state.stock
    local used, order = {}, {}
    local function take(id, n)
        if not used[id] then order[#order + 1] = id end
        used[id] = (used[id] or 0) + n
    end
    for _, group in ipairs(dish[5]) do
        local options, remaining = group[1], group[2]
        if type(options) == "string" then
            local allow_ice = options == "filler" and state.edition == "dst"
            options = { "berries", "berries_cooked", "carrot", "carrot_cooked" }
            if allow_ice then options[#options + 1] = "ice" end
        end
        for _, key in ipairs(options) do
            local n = math.min(remaining, list.have(stock, key) - (used[key] or 0))
            if n > 0 then take(key, n); remaining = remaining - n end
            if remaining == 0 then break end
        end
        if remaining > 0 then take(options[1], remaining) end
    end
    local needs = {}
    for _, key in ipairs(order) do needs[#needs + 1] = { key, used[key] } end
    local card = list.recipe(stock, lang, dish[en and 3 or 2], needs, false)
    card.id = dish[1]
    if card.missing then
        card.hint = en and "Gather the missing items. Use the number after each slash for this pot."
            or "先补齐缺少的食材。斜杠右边是入锅份数，共四份。"
    else
        card.hint = en and "Use the amount after each slash. Cook all four portions in one crock pot."
            or "按斜杠右边的份数取食材，四份一起放进烹饪锅。"
    end
    if used.monstermeat or used.cookedmonstermeat then
        card.note = en and "Use only one piece of monster meat." or "这锅只放一份怪物肉。"
    elseif state.character == "warly" then
        card.note = en and "Alternate dishes to avoid repetition." or "轮换菜品，避免重复食用的惩罚。"
    end
    return card
end

return function(state, lang, index)
    local cards, best = {}, nil
    for _, dish in ipairs(dishes) do
        if not (state.character == "wurt" and dish[4]) and not (state.character == "wathgrithr" and not dish[4]) then
            local card = recipe(state, lang, dish)
            cards[#cards + 1] = card
            if not best or (card.missing or 0) < (best.missing or 0)
                or (not card.missing and not best.missing and card.id == "perogies"
                    and state.health and state.health < 0.7) then best = card end
        end
    end
    local chosen = cards[index - 1] or best
    if not chosen then
        return { title = lang == "en" and "Cooking" or "烹饪", rows = {},
            hint = lang == "en" and "No suitable recipe." or "暂时没有适合的配方。" }, 1
    end
    if index == 1 then
        chosen.title = (lang == "en" and "Try" or "推荐") .. " · " .. chosen.title
    end
    return chosen, #cards + 1
end
