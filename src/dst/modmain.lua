local G = GLOBAL
if G.TheNet:IsDedicated() then return end

local safe = G.require("smallling_guide/compat")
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
        if safe.amount(cycles) then state.day = cycles + 1 end
        state.cave = safe.read(world, "HasTag", "cave")
        local phase = world.state.phase
        if not state.cave and (phase == "day" or phase == "dusk" or phase == "night") then
            state.phase = phase
        end
        if state.cave or state.phase == "night" then state.lit = safe.read(player, "IsInLight") end
        if expanded then
            state.player, state.edition = player, "dst"
            state.season, state.season_days = world.state.season, world.state.remainingdaysinseason
            if state.cave then state.nightmare = world.state.nightmarephase end
            state.temperature = safe.read(player, "GetTemperature")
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
