local G = GLOBAL
if G.TheNet:IsDedicated() then return end

local read_player = G.require("smallling_guide/player")
local make_hud = G.require("smallling_guide/hud")

local function snapshot(controls)
    local player = G.ThePlayer
    if not player or (controls.owner and controls.owner ~= player) then return end

    -- Read only the local player's replicated meters, even when hosting.
    local state = read_player(player, player.replica)
    if not state then return end

    local world = G.TheWorld
    if world and world.state then
        local cycles = world.state.cycles
        state.day = cycles and cycles + 1
        if not world:HasTag("cave") then
            state.phase = world.state.phase
        end
    end
    return state
end

AddClassPostConstruct("widgets/controls", make_hud(
    G, snapshot, GetModConfigData("mode"), GetModConfigData("language")
))
