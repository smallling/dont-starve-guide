local new_opening = require("smallling_guide/opening")

-- Evaluated in priority order. Percentages are fractions, day numbers start at 1.
local tips = {
    {
        id = "health", alert = true,
        when = function(s) return s.health and s.health <= 0.30 end,
        zh = "生命偏低，先脱离战斗，再用治疗物品恢复。",
        en = "Low health. Leave combat before healing.",
    },
    {
        id = "hunger", alert = true,
        when = function(s) return s.hunger and s.hunger <= 0.25 end,
        zh = "饥饿值偏低。如果能吃浆果，烤熟后比生吃更顶饿。",
        en = "Hungry? If you eat berries, roasting them makes them more filling.",
    },
    {
        id = "sanity", alert = true,
        when = function(s) return s.sanity and s.sanity <= 0.20 end,
        zh = "理智偏低，远离怪物。多数角色可以采花恢复理智。",
        en = "Low sanity. Avoid monsters. Picking flowers helps most survivors.",
    },
    {
        id = "dusk",
        when = function(s) return s.phase == "dusk" end,
        zh = "天快黑了。留 2 根树枝和 2 份草，随时能做火把。",
        en = "Dusk. Keep 2 twigs and 2 cut grass for a torch.",
    },
    {
        id = "night",
        when = function(s) return s.phase == "night" end,
        zh = "夜里尽量待在光源旁，出发前检查火把耐久。",
        en = "Stay near light at night. Check your torch before moving.",
    },
    {
        id = "day1",
        when = function(s) return s.phase == "day" and s.day == 1 end,
        zh = "第一天，捡 1 根树枝和 1 块燧石，做把斧头砍树。",
        en = "Day 1. Pick up 1 twig and 1 flint to craft an axe.",
    },
    {
        id = "day2",
        when = function(s) return s.phase == "day" and s.day == 2 end,
        zh = "做科学机器需要 1 个金块、4 根木头和 4 块石头。",
        en = "A science machine needs 1 gold nugget, 4 logs and 4 rocks.",
    },
    {
        id = "day3",
        when = function(s) return s.phase == "day" and s.day == 3 end,
        zh = "在科学机器旁用 4 份草和 4 根树枝做背包，能多带些物资。",
        en = "Prototype a backpack near a science machine with 4 grass and 4 twigs.",
    },
}

local DISPLAY_TIME = 8
local ALERT_COOLDOWN = 45

-- Prefer advice the current survivor can actually follow.
local exceptions = {
    wanda = { health = { zh = "年龄过高。先脱离战斗，再用返老还童表回溯年龄。",
        en = "Too old. Retreat and use an Ageless Watch." } },
    wormwood = { health = { zh = "生命偏低，先脱离战斗，用肥料等方式治疗。",
        en = "Low health. Retreat and use fertilizer to heal." } },
    wathgrithr = { hunger = { zh = "饥饿值偏低，先吃肉类或含肉料理。",
        en = "Hungry. Eat meat or a meat dish." } },
    warly = { hunger = { zh = "饥饿值偏低，尽快用便携烹饪锅做一道料理。",
        en = "Hungry. Make a meal in the portable crock pot." } },
}

local function message(tip, state, lang)
    local role = exceptions[state.character]
    return (role and role[tip.id] or tip)[lang]
end

-- Keep all history scoped to a single HUD. Never write to the game save.
return function(mode, language)
    local lang = language == "en" and "en" or "zh"
    local opening = new_opening(lang)
    local last_day, next_alert = {}, {}
    local current, expires, progress_key, progress_until

    return function(state, now, pinned)
        if not state then
            current, progress_key = nil, nil
            return nil
        end

        -- Remember access to a station even when a warning temporarily covers it.
        local title, detail, goal, card
        if state.stock and state.day and state.phase and mode ~= "alerts"
            and (pinned or state.day <= 3 or state.phase ~= "day") then
            title, detail, goal, card = opening(state.stock, state.phase, state.lit)
            if state.stock.incomplete then title, detail, goal, card = nil, nil, nil, nil end
        end

        local at_risk
        for _, tip in ipairs(tips) do
            -- Static day tips are a fallback for unavailable inventory data.
            local fallback = not title and not at_risk and mode ~= "alerts" and state.day
            if (tip.alert or fallback) and tip.when(state) then
                if tip.alert then
                    at_risk, progress_key = at_risk or tip, nil
                end
                if current == tip and now < expires then
                    return message(tip, state, lang), tip.alert, tip.id
                end
                local ready
                if tip.alert then
                    ready = now >= (next_alert[tip.id] or 0)
                else
                    ready = last_day[tip.id] ~= state.day
                end
                if ready then
                    current, expires = tip, now + DISPLAY_TIME
                    if tip.alert then
                        next_alert[tip.id] = now + ALERT_COOLDOWN
                    else
                        last_day[tip.id] = state.day
                    end
                    return message(tip, state, lang), tip.alert, tip.id
                end
            end
        end
        current = nil
        if at_risk or not title then
            progress_key = nil
            -- The full panel keeps its safety warning during the compact popup's cooldown.
            if pinned and at_risk then return message(at_risk, state, lang), true, at_risk.id end
            return nil
        end

        -- Reopen only for a change that affects the displayed advice.
        local key = state.day .. "/" .. state.phase .. "/" .. title .. "/" .. detail
        if key ~= progress_key then
            progress_key, progress_until = key, now + DISPLAY_TIME
        end
        if pinned or now < progress_until then
            return title, false, goal, detail, card
        end
        return nil
    end
end
