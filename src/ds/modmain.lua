local G = GLOBAL
local read_player = G.require("smallling_guide/player")
local make_hud = G.require("smallling_guide/hud")

local function snapshot(controls, expanded)
    local player = controls.owner or G.GetPlayer()
    local state = read_player(player, player and player.components)
    if not state then return end

    local clock = G.GetClock()
    local world = G.GetWorld()
    state.cave = world and world.IsCave and world:IsCave()
    state.character = player.prefab
    if expanded then
        state.player, state.edition = player, "ds"
        local sm = world and world.components and world.components.seasonmanager
        if sm then
            state.season = sm.GetSeasonString and sm:GetSeasonString()
            state.season_days = sm.GetDaysLeftInSeason and sm:GetDaysLeftInSeason()
            state.two_seasons = not (sm.IsAutumn or sm.IsSpring or sm.IsWetSeason)
        end
        local meter = player.components.temperature
        if meter and meter.GetCurrent then state.temperature = meter:GetCurrent() end
    end
    if clock then
        state.day = clock:GetNumCycles() + 1
        if not state.cave then
            state.phase = clock:IsNight() and "night" or clock:IsDusk() and "dusk" or "day"
        end
        if (state.cave or state.phase == "night") and player.LightWatcher and player.LightWatcher.IsInLight then
            state.lit = player.LightWatcher:IsInLight()
        end
    end
    return state, player.components
end

AddClassPostConstruct("widgets/controls", make_hud(
    G, snapshot, GetModConfigData("mode"), GetModConfigData("language"), GetModConfigData("pin_key"),
    GetModConfigData("nearby")
))
