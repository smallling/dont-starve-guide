local G = GLOBAL
local safe = G.require("smallling_guide/compat")
local read_player = G.require("smallling_guide/player")
local make_hud = G.require("smallling_guide/hud")

local function snapshot(controls, expanded)
    local player = controls.owner or G.GetPlayer()
    local state = read_player(player, player and player.components)
    if not state then return end

    local clock = safe.global(G, "GetClock")
    local world = safe.global(G, "GetWorld")
    state.cave = safe.read(world, "IsCave")
    state.character = player.prefab
    if expanded then
        state.player, state.edition = player, "ds"
        local sm = (world and world.components and world.components.seasonmanager)
            or safe.global(G, "GetSeasonManager")
        if sm then
            state.season = safe.season(sm)
            state.season_days = safe.read(sm, "GetDaysLeftInSeason")
            state.two_seasons = (state.season == "summer" or state.season == "winter")
                and not (sm.IsAutumn or sm.IsSpring or sm.IsWetSeason)
        end
        state.temperature = safe.read(player.components.temperature, "GetCurrent")
    end
    if clock then
        local cycles = safe.read(clock, "GetNumCycles")
        if safe.amount(cycles) then state.day = cycles + 1 end
        if not state.cave then
            local night, dusk = safe.read(clock, "IsNight"), safe.read(clock, "IsDusk")
            if night ~= nil and dusk ~= nil then state.phase = night and "night" or dusk and "dusk" or "day" end
        end
    end
    if state.cave or state.phase == "night" then state.lit = safe.read(player.LightWatcher, "IsInLight") end
    return state, player.components
end

AddClassPostConstruct("widgets/controls", make_hud(
    G, snapshot, GetModConfigData("mode"), GetModConfigData("language"), GetModConfigData("pin_key"),
    GetModConfigData("nearby")
))
