-- Run a miniature, deterministic play session without game binaries.
local guide = dofile("src/shared/scripts/smallling_guide/guide.lua")("guide", "zh")
local events = {
    { 0,   { day = 1, phase = "day" } },
    { 30,  { day = 1, phase = "day", health = 0.24 } },
    { 40,  { day = 1, phase = "day", health = 0.24 } },
    { 310, { day = 1, phase = "dusk" } },
    { 420, { day = 1, phase = "night" } },
    { 480, { day = 2, phase = "day" } },
}
for _, event in ipairs(events) do
    local time, state = event[1], event[2]
    local message = guide(state, time)
    print(string.format("%3ds  %s", time, message or "（冷却中，保持安静）"))
end
