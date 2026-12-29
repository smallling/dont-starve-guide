-- Check concrete combinations without calling CalculateRecipe or consuming game RNG.
local list = require("smallling_guide/checklist")
local cookbook = require("smallling_guide/cookbook")

local benefits = {
    food = { "补充饱食度", "For hunger" },
    feast = { "饱食度较高，别浪费在快饱时。", "Very filling. Save for an empty stomach." },
    heal = { "适合恢复生命", "For healing" },
    mind = { "适合恢复理智", "For sanity" },
    taffy = { "恢复理智，但会损失少量生命。", "Sanity boost at a small health cost." },
    warm = { "暂时升温，仍需准备保暖装备。", "Warms briefly. Keep winter gear handy." },
    cool = { "暂时降温，仍需准备避暑用品。", "Cools briefly. Keep summer gear handy." },
}

local function allocation(state, pattern)
    local used, order, missing = {}, {}, 0
    for _, key in ipairs(pattern) do
        local options = cookbook.options(key, state.edition == "dst")
        local selected
        for _, id in ipairs(options) do
            if list.have(state.stock, id) > (used[id] or 0) then selected = id; break end
        end
        if not selected then
            selected = options[1]
            missing = missing + 1
        end
        if not used[selected] then order[#order + 1] = selected end
        used[selected] = (used[selected] or 0) + 1
    end
    return { used = used, order = order, gap = missing }
end

local function plan(state, entry)
    local best
    for _, pattern in ipairs(entry.patterns) do
        local candidate = allocation(state, pattern)
        if not best or candidate.gap < best.gap then best = candidate end
        if best.gap == 0 then break end
    end
    return best
end

local function can_heal(state)
    return state.character ~= "wanda" and state.character ~= "wormwood"
end

-- First minimize the shopping list. Break ties between ready dishes according
-- to the survivor's current need. Stable book order avoids flickering on ties.
local function priority(state, entry)
    local use = entry.use
    if can_heal(state) and state.health and state.health < 0.7 and use == "heal" then return 5 end
    if state.hunger and state.hunger < 0.35 then
        if use == "feast" then return 4 end
        if use == "food" then return 3 end
    end
    if state.sanity and state.sanity < 0.45 then
        if use == "mind" then return 2 end
        if use == "taffy" and (state.health or 0) > 0.5 then return 1 end
    end
    if type(state.temperature) == "number" and ((state.temperature < 10 and use == "warm")
        or (state.temperature > 55 and use == "cool")) then return 1 end
    return 0
end

local function recipe(state, lang, entry, portions)
    local en = lang == "en"
    local needs, used = {}, portions.used
    for _, key in ipairs(portions.order) do needs[#needs + 1] = { key, used[key] } end
    local card = list.recipe(state.stock, lang, entry[lang], needs, false)
    card.id, card.dish = entry.id, entry[lang]
    if card.missing then
        card.hint = en and "Gather the missing food. Use the amount after each slash in the pot."
            or "先补齐缺少的食材。斜杠右边是入锅份数，共四份。"
    else
        card.hint = en and "Use the amount after each slash. Cook all four portions in one crock pot."
            or "按斜杠右边的份数取食材，四份一起放进烹饪锅。"
    end
    if used.monstermeat or used.cookedmonstermeat then
        card.note = en and "Use only one piece of monster meat." or "这锅只放一份怪物肉。"
    elseif entry.use == "heal" and not can_heal(state) then
        card.note = en and "This survivor cannot heal through food." or "当前角色不能靠食物恢复生命。"
    elseif state.character == "warly" and entry.use ~= "taffy" then
        card.note = en and "Alternate dishes to avoid repetition." or "轮换菜品，避免重复食用的惩罚。"
    else
        card.note = benefits[entry.use][en and 2 or 1]
    end
    return card
end

return function(state, lang, index)
    local menu = cookbook.menu(state)
    local chosen = menu[index - 1]
    local portions
    if chosen then
        portions = plan(state, chosen)
    else
        for _, dish in ipairs(menu) do
            local option = plan(state, dish)
            if not portions or option.gap < portions.gap or (option.gap == 0 and portions.gap == 0
                and priority(state, dish) > priority(state, chosen)) then
                chosen, portions = dish, option
            end
        end
    end
    if not chosen or not portions then
        return { title = lang == "en" and "Cooking" or "烹饪", rows = {},
            hint = lang == "en" and "No suitable recipe." or "暂时没有适合的配方。" }, 1
    end
    local card = recipe(state, lang, chosen, portions)
    if index == 1 or index > #menu + 1 then
        card.title = (lang == "en" and "Try" or "推荐") .. " · " .. card.title
    end
    return card, #menu + 1
end
