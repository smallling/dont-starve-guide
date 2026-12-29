-- DS components and DST replicas expose the same percentage interface.
local function percent(meter)
    if meter and meter.GetPercent then
        local value = meter:GetPercent()
        if type(value) == "number" and value >= 0 and value <= 1 then
            return value
        end
    end
end

return function(player, meters)
    if not player or not meters or not player:IsValid() or player:HasTag("playerghost") then
        return
    end
    if meters.health and meters.health:IsDead() then return end

    local state = {
        health = percent(meters.health),
        hunger = percent(meters.hunger),
    }
    -- On the Lunar Island, a low sanity percentage is not an insanity warning.
    local sanity = meters.sanity
    if sanity and not (sanity.IsLunacyMode and sanity:IsLunacyMode()) then
        state.sanity = percent(sanity)
    end
    return state
end
