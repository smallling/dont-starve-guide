-- Goal pages are rebuilt from a fresh, read-only inventory sample every tick.
local book = require("smallling_guide/blueprints")
local production = require("smallling_guide/production")
local list = require("smallling_guide/checklist")
local craft = require("smallling_guide/craft")
local kitchen = require("smallling_guide/kitchen")
local cookbook = require("smallling_guide/cookbook")
local M = {}

function M.limit(goal)
    return (goal.kind == "food" or book.structure(goal.id)) and 1 or 99
end

local function done(lang, name, have, amount, building)
    local en = lang == "en"
    local result = { title = (en and "Ready · " or "已达成 · ") .. name, rows = {}, done = true,
        hint = en and "Target reached. Increase the amount, pick another goal or return to your route."
            or "目标已经达成。可以换个目标，或返回路线继续探索。" }
    if building then
        result.hint = en and "This building is in view. Leaving its range will clear the sighting."
            or "视野内已有这座建筑。离开后就无法继续确认它的位置。"
    end
    list.add(result, name, have, amount)
    return result
end

local function unavailable(lang, name)
    return { title = name, rows = {}, blocked = true, hint = lang == "en"
        and "Cannot verify this plan here. Check the recipe or pick another goal."
        or "当前无法核实完整配方。请查看游戏制作栏，或换个目标。" }
end

local function step_card(lang, node, number, balances)
    local en, name = lang == "en", book.label(node.key, lang)
    local step = en and "Step " .. number or "步骤 " .. number
    local card = { title = step .. " · " .. name .. " × " .. node.batches, rows = {} }
    for _, part in ipairs(node.parts) do
        local need = node.batches * part.cost
        local have = balances[part.key]
        list.add(card, book.label(part.key, lang), have, need, part.key)
        -- Never count future products as real inventory, or allocate the same
        -- cut stone to both the doodad and the final engine on different pages.
        balances[part.key] = math.max(0, have - need)
    end
    if node.station then
        local label = book.label(node.station, lang)
        card.note = en and ("Prototype at " .. label) or ("首次制作需靠近" .. label)
    elseif number > 1 then
        card.note = en and "Stock after reserving earlier steps." or "已扣除前面步骤预留的材料。"
    end
    local amount = node.output * node.batches
    if card.target then
        local part = book.label(card.target, lang)
        card.hint = en and ("Prepare " .. part .. " first. This step makes " .. amount .. " in total.")
            or ("先备齐" .. part .. "。这一步一共能做出 " .. amount .. " 件。")
    elseif node.station then
        local station = book.label(node.station, lang)
        card.hint = en and ("Materials ready. Visit the " .. station .. " to prototype " .. name .. ".")
            or ("材料已齐。先靠近" .. station .. "，解锁并制作" .. name .. "。")
        card.note = en and ("Total output · " .. amount) or ("这一步共得到 " .. amount .. " 件。")
    else
        card.hint = en and ("Materials ready. Craft " .. node.batches .. (node.batches == 1 and " time" or " times")
            .. " for " .. amount .. " in total.")
            or ("材料已齐，制作 " .. node.batches .. " 次，共得到 " .. amount .. " 件。")
    end
    return card
end

local function raw_pages(pages, plan, lang, name)
    local en = lang == "en"
    local first = plan.steps[1]
    local step = book.label(first.key, lang)
    local ordered = {}
    for _, missing in ipairs({ true, false }) do
        for _, item in ipairs(plan.raw) do
            if (item.need > item.have) == missing then ordered[#ordered + 1] = item end
        end
    end
    for offset = 1, #ordered, 4 do
        local card = { title = (en and "Supplies · " or "原料 · ") .. name, rows = {} }
        for i = offset, math.min(offset + 3, #ordered) do
            local row = ordered[i]
            list.add(card, book.label(row.key, lang), row.have, row.need, row.key)
        end
        if card.target then
            card.hint = craft.source(card.target, lang) or (en and "Look up the missing item in Search."
                or "在搜索页查找缺少的材料，查看获取方法。")
        elseif plan.missing > 0 then
            card.hint = en and "These supplies are ready. Return to the first page for remaining items."
                or "本页材料已齐，返回第一页查看仍需补充的材料。"
        elseif first.station then
            local station = book.label(first.station, lang)
            card.hint = en and ("Materials ready. Approach " .. station .. " to prototype " .. step .. ".")
                or ("原料已齐。靠近" .. station .. "，解锁并制作" .. step .. "。")
        else
            card.hint = en and ("Raw materials ready. Make " .. step .. " first.") or ("原料已齐。先做" .. step .. "。")
        end
        if first.possible > 0 and not first.station then
            card.note = en and ("Can make " .. step .. " x" .. first.possible .. " now · Turn for steps")
                or ("现在可做" .. step .. " x" .. first.possible .. "，翻页看制作顺序。")
        elseif book.structure(plan.id) and not plan.buffered then
            card.note = en and ("If needed · " .. step .. " x" .. first.batches .. " first. Turn for steps.")
                or ("若需新建，先做" .. step .. " x" .. first.batches .. "。翻页看步骤。")
        else
            card.note = en and ("Next · " .. step .. " x" .. first.batches .. " · Turn for steps")
                or ("先做" .. step .. " x" .. first.batches .. "，翻页看制作顺序。")
        end
        pages[#pages + 1] = card
    end
end

function M.cards(state, lang, goal)
    local stock, en = state.stock, lang == "en"
    local id, amount = goal.id, goal.amount
    local name = book.label(id, lang)
    if goal.kind == "food" then
        for i, entry in ipairs(cookbook.menu(state)) do
            if entry.id == id then
                local have = production.carried(stock, id)
                if have > 0 then return { done(lang, entry[lang], have, 1) } end
                local card = kitchen(state, lang, i + 1)
                return { card }
            end
        end
        return { unavailable(lang, name) }
    elseif goal.kind == "material" then
        local have = production.carried(stock, id)
        if have >= amount then return { done(lang, name, have, amount) } end
        local card = { title = (en and "Collect · " or "收集 · ") .. name, rows = {},
            hint = craft.source(id, lang) or (en and "Check the source in your world." or "请在当前世界确认来源。") }
        list.add(card, name, have, amount, id)
        return { card }
    end
    local plan = production.calculate(state, id, amount)
    if not plan then return { unavailable(lang, name) } end
    if plan.complete then return { done(lang, name, plan.have, amount, book.structure(id)) } end
    if plan.buffered then return { craft.card(state, lang, id) } end
    local pages, balances = {}, {}
    for key, node in pairs(plan.nodes) do balances[key] = node.have end
    if #plan.steps > 1 then raw_pages(pages, plan, lang, name) end
    for i, node in ipairs(plan.steps) do
        local card = step_card(lang, node, i, balances)
        if #plan.steps == 1 and card.target then card.hint = craft.source(card.target, lang) or card.hint end
        if #plan.steps == 1 and book.structure(id) and not card.note then
            card.note = en and "Build only if needed at this site." or "仅在需要时补建，视野外的建筑无法统计。"
        end
        pages[#pages + 1] = card
    end
    return pages
end

return M
