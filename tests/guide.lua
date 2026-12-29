package.path = "src/shared/scripts/?.lua;" .. package.path
local new_guide = require("smallling_guide/guide")

local passed = 0
local function expect(guide, state, time, expected)
    local message, alert, id = guide(state, time)
    assert(id == expected, ("at %ds expected %s, got %s"):format(
        time, tostring(expected), tostring(id)))
    if id then
        assert(type(message) == "string" and #message > 0)
        local urgent = id == "health" or id == "hunger" or id == "sanity"
        assert((not not alert) == urgent, "unexpected severity for " .. id)
    else
        assert(message == nil)
    end
    passed = passed + 1
    return message
end

local cases = {
    { { day = 1, phase = "day" }, "day1" },
    { { day = 2, phase = "day" }, "day2" },
    { { day = 3, phase = "day" }, "day3" },
    { { day = 4, phase = "dusk" }, "dusk" },
    { { day = 4, phase = "night" }, "night" },
    { { health = 0.30 }, "health" },
    { { hunger = 0.25 }, "hunger" },
    { { sanity = 0.20 }, "sanity" },
}
for _, case in ipairs(cases) do
    local zh = expect(new_guide(), case[1], 0, case[2])
    local en = assert(expect(new_guide("guide", "en"), case[1], 0, case[2]))
    assert(zh ~= en and not en:find("[^ -~]"), "localization for " .. case[2])
end

local dusk = { day = 1, phase = "dusk" }
local guide = new_guide()
expect(guide, nil, 0, nil)
expect(guide, {}, 1, nil)
expect(guide, { phase = "night" }, 2, nil)
expect(guide, { day = 4, phase = "day" }, 3, nil)
expect(guide, { health = 0.301, hunger = 0.251, sanity = 0.201 }, 4, nil)
expect(guide, dusk, 5, "dusk")
expect(guide, dusk, 12, "dusk")
expect(guide, dusk, 13, nil)
expect(guide, dusk, 120, nil)
expect(guide, { day = 2, phase = "dusk" }, 150, "dusk")
expect(guide, nil, 151, nil)

local alerts = new_guide("alerts")
expect(alerts, dusk, 0, nil)
expect(alerts, { hunger = 0 }, 1, "hunger")
expect(alerts, { hunger = 0.9 }, 2, nil)
expect(alerts, { hunger = 0.1 }, 45, nil)
expect(alerts, { hunger = 0.1 }, 46, "hunger")

local danger = { day = 1, phase = "day", health = 0.2, hunger = 0.1, sanity = 0.1 }
local mixed = new_guide()
expect(mixed, dusk, 0, "dusk")
expect(mixed, danger, 1, "health")
expect(mixed, danger, 8, "health")
expect(mixed, danger, 9, "hunger")
expect(mixed, danger, 17, "sanity")
expect(mixed, danger, 25, nil) -- Do not suggest crafting while still at risk.
expect(mixed, danger, 46, "health")
expect(mixed, { day = 1, phase = "day" }, 47, "day1")
expect(new_guide(), dusk, 0, "dusk") -- An unrelated HUD has its own cooldown.

print(("Guide: %d scenarios passed"):format(passed))
