-- Five milestones, re-evaluated from the current world. Only the HUD remembers
-- a confirmed base. Gear, weather, lighting and danger always use current data.
local safe = require("smallling_guide/compat")
local book = require("smallling_guide/blueprints")
local list = require("smallling_guide/checklist")
local craft = require("smallling_guide/craft")
local survival = require("smallling_guide/survival")
local field = require("smallling_guide/field")
local opening = require("smallling_guide/opening")
local production = require("smallling_guide/production")
local M = {}

local milestones = {
    { "开局工具", "First tools" }, { "安家做饭", "Set up camp" }, { "换季准备", "Weather" },
    { "下洞补给", "Cave kit" }, { "探索遗迹", "Ruins" },
}
local alternatives = {
    sw = { [4] = { "出航准备", "Sailing" }, [5] = { "远洋补给", "Ocean travel" } },
    ham = { [4] = { "丛林探路", "Jungle" }, [5] = { "神庙探险", "Temples" } },
}

function M.established(state)
    local seen = state.nearby
    return seen and seen.firepit and seen.cookpot and seen.researchlab2 and seen.icebox and true or false
end

function M.name(state, lang, number)
    local local_names = alternatives[safe.region(state)]
    local name = (local_names and local_names[number]) or milestones[number]
    return name[lang == "en" and 2 or 1]
end

local function task(state, lang, key, stage)
    local card = craft.card(state, lang, key)
    card.title = M.name(state, lang, stage) .. " · " .. card.title
    return card
end

local function travel(state, lang, region, number)
    local en = lang == "en"
    local sea, early = region == "sw", number == 4
    local kit
    if sea then
        kit = early and { "boatrepairkit", "armor_lifejacket" } or { "boatrepairkit", "armor_windbreaker", "healingsalve" }
    else
        kit = early and { "pithhat", "gasmaskhat" } or { "footballhat", "hammer", "healingsalve" }
    end
    local card = { rows = {}, title = M.name(state, lang, number) }
    for _, key in ipairs(kit) do
        if book.available(state, key) then
            local have = list.owns(state.stock, key)
            list.add(card, book.label(key, lang), have and 1 or 0, 1)
            if not have then card.id = card.id or key end
        end
    end
    list.add(card, en and "Light" or "光源", state.stock.light and 1 or 0, 1)
    if not state.stock.light then card.id = "torch" end
    if sea then
        card.hint = en and "Inspect the boat, carry light and food, and chart a return route before sailing."
            or "出航前检查船体耐久，带照明和口粮，沿岛链规划返程路线。"
    else
        card.hint = en and "Mark a path to town. Check for poisonous fog and traps before exploring temples."
            or "记下回城路线，注意毒雾。进入神庙前准备光源和护甲，沿途留意机关。"
    end
    return card
end

local function caves(state, lang)
    local en, stock = lang == "en", state.stock
    local kit = survival.cave(state, lang, 1)
    if state.cave and state.lit == false and stock.light then
        kit.hint = en and "Use your light now. Move to a lit area before checking supplies."
            or "立即点亮随身光源，先退到亮处再整理补给。"
        return kit, false
    end
    if not stock.light then
        kit.id = "torch"
        if state.cave and state.lit == false then
            kit.hint = en and "Find light immediately. Make a torch only if it is safe."
                or "立即靠近现有光源或点亮火把，先脱离黑暗再补给。"
        end
        return kit, false
    end
    local lights = 0
    for _, key in ipairs({ "torch", "minerhat", "lantern", "molehat", "lighter" }) do
        lights = lights + production.carried(stock, key)
    end
    if lights >= 2 then
        kit.rows, kit.missing, kit.target = {}, nil, nil
        list.add(kit, en and "Light sources" or "两件光源", lights, 2)
        list.add(kit, en and "Pickaxe" or "镐子", stock.pickaxe and 1 or 0, 1)
    elseif kit.target or kit.unknown_spare then
        kit.id, kit.amount = "torch", production.carried(stock, "torch") + 1
        kit.hint = en and "Pack a spare torch or its ingredients. Check fuel before going deeper."
            or "再备一把火把或带齐它的用料。确认照明耐久后再深入。"
        return kit, false
    end
    if not stock.pickaxe then
        kit.id = "pickaxe"
        kit.hint = en and "Bring a pickaxe for the entrance and underground minerals."
            or "带上镐子，方便开洞和采集地下矿物。"
        return kit, false
    end
    kit.hint = en and "Pack food, find a sinkhole and mark an escape route. Watch for bats at dusk."
        or "带上口粮，找堵住的洞口。入洞前标记出口，黄昏留意蝙蝠。"
    return kit, true
end

local function ruins(state, lang)
    local en = lang == "en"
    local kit, ready = caves(state, lang)
    if not ready then return kit end
    local card = survival.cave(state, lang, 4)
    if state.cave and (state.nightmare == "warn" or state.nightmare == "wild") then
        card.hint = en and "Leave the fissures now. Regroup by a safe light and wait for the cycle to calm."
            or "先远离裂隙和灯座，退到有照明的安全处，等暴动结束后再深入。"
        return card
    end
    local gear = field.combat_kit(state, lang)
    local needs = { "spear", "footballhat", "healingsalve" }
    for i, key in ipairs(needs) do
        if gear.rows[i].have == 0 then
            if i == 3 and state.character == "wanda" then
                gear.title = M.name(state, lang, 5)
                gear.hint = en and "Bring an Ageless Watch. Normal healing will not turn back time."
                    or "先带返老还童表。普通治疗物品不能回溯年龄。"
                return gear
            end
            if book.available(state, key) then return task(state, lang, key, 5) end
            return gear
        end
    end
    card.hint = en and "Keep a light in reserve. Mark a retreat path, scout the ruins edge and avoid clockwork groups."
        or "留下返程照明。沿遗迹外围标记退路，避开发条生物群，遇到梦魇预兆及时撤退。"
    return card
end

local function explore(state, lang, forced)
    local region = safe.region(state)
    if alternatives[region] then
        local early = travel(state, lang, region, 4)
        if forced == 4 or (not forced and early.missing) then return early, 4 end
        return travel(state, lang, region, 5), 5
    end
    local kit, ready = caves(state, lang)
    if forced == 5 or (not forced and state.cave and ready) then return ruins(state, lang), 5 end
    return kit, 4
end

function M.recommend(state, lang)
    if state.cave then return explore(state, lang) end
    local next_task = survival.followup(state, lang)
    if next_task.prepared then return explore(state, lang) end
    if next_task.next_gear then
        next_task.id = next_task.next_gear
        local name = book.label(next_task.id, lang)
        next_task.footer = lang == "en" and ("Next · " .. name .. " · Track for supplies")
            or ("下一步准备" .. name .. "。点「追踪」查看用料。")
    end
    return next_task, next_task.stage or 2
end

function M.inspect(state, lang, stage)
    if stage == 1 then
        local title, hint, id, card = opening(lang)(state.stock, "day")
        if card then return card end
        return { title = title, hint = hint, rows = {}, id = id == "place_lab" and "researchlab" or nil }
    elseif stage == 2 then
        local site = survival.camp(state, lang, 1)
        if site.next_build and book.available(state, site.next_build) then
            return task(state, lang, site.next_build, 2)
        end
        return site
    elseif stage == 3 then
        local season = survival.season(state, lang, 1)
        if season.next_gear then return task(state, lang, season.next_gear, 3) end
        return season
    end
    local card = explore(state, lang, stage)
    return card
end

function M.overview(state, lang, current)
    local en = lang == "en"
    local topic = current.title
    if current.id then
        local label = book.label(current.id, lang)
        if not topic:find(label, 1, true) then topic = topic .. " · " .. label end
    end
    local card = { title = en and "Survival route" or "生存路线", rows = {}, choices = {},
        id = current.id, amount = current.amount, hint = (en and "Now · " or "当前建议 · ") .. topic,
        warning = current.warning, footer = current.warning and current.footer or nil }
    for i = 1, #milestones do
        card.choices[i] = { stage = i, label = i .. "  " .. M.name(state, lang, i), selected = current.stage == i }
    end
    card.choices[6] = { mark = true, label = state.established and (en and "Recheck camp" or "重查营地")
        or (en and "Camp ready" or "已建好营地") }
    card.note = en and "Pick a stage. Auto follows your progress."
        or "点选阶段查看准备。点「自动」继续跟随进度。"
    return card
end

return M
