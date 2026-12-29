-- DS components and DST replicas expose the same percentage interface.
local safe = require("smallling_guide/compat")
local function percent(meter)
    local value = safe.read(meter, "GetPercent")
    if type(value) == "number" and value >= 0 and value <= 1 then
        return value
    end
end

return function(player, meters)
    if not player or not meters or not safe.read(player, "IsValid") or safe.read(player, "HasTag", "playerghost") then
        return
    end
    if safe.read(meters.health, "IsDead") then return end

    local state = {
        health = percent(meters.health),
        hunger = percent(meters.hunger),
    }
    -- On the Lunar Island, a low sanity percentage is not an insanity warning.
    local sanity = meters.sanity
    if sanity and not safe.read(sanity, "IsLunacyMode") then
        state.sanity = percent(sanity)
    end
    return state
end
