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

-- Keep timers scoped to this HUD. Nothing is persisted to the player's save.
return function(mode, language)
    local lang = language == "en" and "en" or "zh"
    local last_day, next_alert = {}, {}
    local current, expires

    return function(state, now)
        if state then
            local at_risk = false
            for _, tip in ipairs(tips) do
                local allowed = tip.alert or (not at_risk and mode ~= "alerts" and state.day ~= nil)
                if allowed and tip.when(state) then
                    -- During an alert cooldown do not suggest unrelated crafting.
                    if tip.alert then at_risk = true end
                    if current == tip and now < expires then
                        return tip[lang], tip.alert, tip.id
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
                        return tip[lang], tip.alert, tip.id
                    end
                end
            end
        end
        current = nil
        return nil
    end
end
