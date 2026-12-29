-- Stateless page routing. The HUD owns selection, timers and the current inventory sample.
local new_opening = require("smallling_guide/opening")
local craft = require("smallling_guide/craft")
local survival = require("smallling_guide/survival")
local kitchen = require("smallling_guide/kitchen")
local cookbook = require("smallling_guide/cookbook")
local field = require("smallling_guide/field")
local nearby = require("smallling_guide/nearby")

local journey = require("smallling_guide/journey")

local M = {}
M.pages = {
    { id = "auto", zh = "自动", en = "Auto" },
    { id = "craft", zh = "制作", en = "Craft" },
    { id = "camp", zh = "建家", en = "Camp", show = survival.camp },
    { id = "season", zh = "季节", en = "Season", show = survival.season },
    { id = "kitchen", zh = "烹饪", en = "Cook", show = kitchen },
    { id = "combat", zh = "战斗", en = "Combat", show = field.combat },
    { id = "character", zh = "角色", en = "Survivor", show = field.character },
    { id = "cave", zh = "洞穴", en = "Caves", show = survival.cave },
}

local function manual(state, lang, index)
    local items = { "axe", "pickaxe", "researchlab", "backpack", "torch", "campfire" }
    for _, key in ipairs({ "rope", "boards", "cutstone", "papyrus", "hammer", "shovel", "razor", "trap",
        "bugnet", "fishingrod", "sewing_kit", "bedroll_straw", "boatrepairkit", "armor_lifejacket", "transistor" }) do
        if craft.available(state, key) then items[#items + 1] = key end
    end
    local id = items[index] or items[1]
    if index > 6 and items[index] then return craft.card(state, lang, id), #items end
    local title, hint, _, card = new_opening(lang)(state.stock, state.phase, state.lit, id)
    if not card then card = { title = title, hint = hint, id = id, rows = {} } end
    if id == "backpack" and not (state.stock.knows_pack or state.stock.science) then
        card.note = lang == "en" and "Prototype at a science machine" or "首次制作需靠近科学机器"
    end
    return card, #items
end
M.pages[2].show = manual

local function automatic(state, lang, auto, boss)
    local en = lang == "en"
    if auto.urgent then
        return { title = en and "Survival alert" or "生存预警", hint = auto.title, rows = {}, urgent = true }
    elseif boss and state.phase ~= "night" and not (state.cave and state.lit == false) then
        return field.combat(state, lang, 1)
    elseif state.cave or (state.phase == "day" and
        (auto.id == "complete" or state.established or journey.established(state))) then
        local card, stage = journey.recommend(state, lang)
        card.stage = stage
        return card
    elseif auto.card then
        auto.card.stage = state.phase == "day" and 1 or nil
        return auto.card
    elseif auto.hint then
        local placed = { place_lab = "researchlab", place_fire = "campfire" }
        return { title = auto.title, rows = {}, hint = auto.hint, id = placed[auto.id],
            stage = state.phase == "day" and 1 or nil }
    end
    return { title = en and "Survival guide" or "生存指南", rows = {},
        hint = auto.title or (en and "Waiting for the world clock." or "正在等待世界时间同步。") }
end

local alerts = {
    health = { "生命偏低 · 先脱离战斗", "Low health · retreat first" },
    hunger = { "快饿了 · 先吃适合角色的食物", "Hungry · find suitable food" },
    sanity = { "理智偏低 · 远离怪物", "Low sanity · avoid monsters" },
}

local function danger(state, lang, auto, boss)
    local en = lang == "en"
    if auto.urgent and alerts[auto.id] then return alerts[auto.id][en and 2 or 1] end
    if (state.phase == "night" or state.cave) and state.lit == false then
        return en and "Darkness · find light now" or "身处黑暗 · 立刻靠近光源或点亮火把"
    end
    if boss then return nearby.label(state.nearby[boss[1]], boss[en and 3 or 2], lang) end
    if state.cave and (state.nightmare == "warn" or state.nightmare == "wild") then
        return en and "Ruins · stay clear of fissures" or "遗迹梦魇警戒 · 远离裂隙和梦魇灯座"
    end
    if type(state.temperature) == "number" then
        if state.temperature <= 3 then return en and "Cold · warm up now" or "体温过低 · 先取暖" end
        if state.temperature >= 67 then return en and "Hot · cool down now" or "体温过高 · 先降温" end
    end
    if state.phase == "dusk" then return en and "Dusk · prepare a light" or "黄昏 · 入夜前备好照明" end
    if state.phase == "night" and not state.lit then return en and "Night · check your light" or "夜晚 · 先确认照明" end
end

function M.decorate(state, lang, auto, card, boss)
    boss = boss or field.threat(state)
    local warning = danger(state, lang, auto, boss)
    if warning then
        card.footer, card.warning = warning, true
    elseif not card.footer and card.target and state.nearby then
        card.footer = nearby.locate(state.nearby, card.target, lang, state.stock)
        -- The preferred resource may be outside the camera. Still point out
        -- another visible shortage, but never a stack the player already has.
        if not card.footer then
            for _, row in ipairs(card.gather or card.rows) do
                if row.key and row.key ~= card.target and (row.have or 0) < row.need then
                    card.footer = nearby.locate(state.nearby, row.key, lang, state.stock)
                    if card.footer then break end
                end
            end
        end
    end
    return card
end

---@return table
function M.view(state, lang, page, index, auto)
    local item, boss = M.pages[page], field.threat(state)
    local card, total
    if not state.stock and not auto.urgent then
        card = { title = lang == "en" and "Checking inventory" or "正在同步物品栏", rows = {},
            hint = auto.title or (lang == "en" and "Waiting for inventory data." or "背包数据就绪后会自动更新。") }
    elseif item.id == "auto" or not state.stock then
        card = automatic(state, lang, auto, boss)
    else
        card, total = item.show(state, lang, index)
    end
    -- Advanced ingredients are read lazily. A failed count is unknown, not zero.
    if state.stock and state.stock.incomplete then
        if auto.urgent then
            card = automatic(state, lang, auto, boss)
        else
            card = { title = lang == "en" and "Checking inventory" or "正在同步物品栏", rows = {},
                hint = lang == "en" and "Waiting for item counts. Your selection is saved."
                    or "部分物品数量暂时不可用。同步后会回到当前任务。" }
        end
        total = 1
    end
    if not card then
        card = { title = item[lang], rows = {},
            hint = lang == "en" and "Waiting for this task." or "正在等待任务数据。" }
    end
    card.page, card.total, card.day = page, total or 1, state.day or "?"
    card.index = index <= card.total and index or 1
    return M.decorate(state, lang, auto, card, boss)
end

-- Directory pages have ten choices; opening one never changes the tracked task.
M.page_size = 10
function M.directory(state, lang, card, section)
    local item = M.pages[card.page]
    local total = math.ceil(card.total / M.page_size)
    section = math.max(1, math.min(section, total))
    local first = (section - 1) * M.page_size + 1
    local menu = item.id == "kitchen" and cookbook.menu(state)
    local choices = {}
    for i = first, math.min(first + M.page_size - 1, card.total) do
        local name
        if item.id == "combat" and i == 1 then
            name = lang == "en" and "Nearby threat" or "附近威胁与准备"
        elseif menu then
            name = i == 1 and (lang == "en" and "Suggested dish" or "根据背包推荐") or menu[i - 1][lang]
        else
            name = item.show(state, lang, i).title
        end
        choices[#choices + 1] = { label = i .. "  " .. name, selected = i == card.index }
    end
    return { page = card.page, day = card.day, title = item[lang] .. (lang == "en" and " index" or "目录"),
        choices = choices, index = section, total = total, rows = {}, hint = "",
        warning = card.warning, footer = card.warning and card.footer or nil }
end

return M
