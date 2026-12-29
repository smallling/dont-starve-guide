local G = GLOBAL
if G.TheNet:IsDedicated() then return end

local read_player = G.require("smallling_guide/player")
local make_hud = G.require("smallling_guide/hud")

local function snapshot(controls, expanded)
    local player = G.ThePlayer
    if not player or (controls.owner and controls.owner ~= player) then return end

    -- Read only the local player's replicated meters, even when hosting.
    local state = read_player(player, player.replica)
    if not state then return end
    state.character = player.prefab

    local world = G.TheWorld
    if world and world.state then
        local cycles = world.state.cycles
        state.day = cycles and cycles + 1
        state.cave = world:HasTag("cave")
        if not state.cave then state.phase = world.state.phase end
        if (state.cave or state.phase == "night") and player.IsInLight then
            state.lit = player:IsInLight()
        end
        if expanded then
            state.player, state.edition = player, "dst"
            state.season, state.season_days = world.state.season, world.state.remainingdaysinseason
            if player.GetTemperature then state.temperature = player:GetTemperature() end
        end
    end
    -- A joining client can have a replica before its inventory data arrives.
    local inv = player.replica.inventory
    if world and world.ismastersim == false and inv and not inv.classified then
        return state
    end
    return state, player.replica
end

AddClassPostConstruct("widgets/controls", make_hud(
    G, snapshot, GetModConfigData("mode"), GetModConfigData("language"), GetModConfigData("pin_key"),
    GetModConfigData("nearby")
))
