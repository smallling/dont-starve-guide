local G = GLOBAL
local read_player = G.require("smallling_guide/player")
local make_hud = G.require("smallling_guide/hud")

local function snapshot(controls)
    local player = controls.owner or G.GetPlayer()
    local state = read_player(player, player and player.components)
    if not state then return end

    local clock = G.GetClock()
    local world = G.GetWorld()
    if clock then
        state.day = clock:GetNumCycles() + 1
        if not (world and world.IsCave and world:IsCave()) then
            state.phase = clock:IsNight() and "night" or clock:IsDusk() and "dusk" or "day"
            if state.phase == "night" and player.LightWatcher and player.LightWatcher.IsInLight then
                state.lit = player.LightWatcher:IsInLight()
            end
        end
    end
    return state, player.components
end

AddClassPostConstruct("widgets/controls", make_hud(
    G, snapshot, GetModConfigData("mode"), GetModConfigData("language"), GetModConfigData("pin_key")
))
