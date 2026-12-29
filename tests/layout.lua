-- Sweep the production planner and panel using the same mock widgets as the
-- installed ZIP tests. Keep the input order stable across Lua builds and hosts.
package.path = "src/shared/scripts/?.lua;" .. package.path
local ui = dofile("tests/widgets.lua")
local new_panel = require("smallling_guide/panel")
local planner = require("smallling_guide/planner")
local navigator = require("smallling_guide/navigator")
local new_guide = require("smallling_guide/guide")
local G = { require = require, BODYTEXTFONT = "font",
    TheSim = { GetScreenSize = function() return ui.width, ui.height end } }
local samples = tonumber(arg[1]) or 12
assert(samples >= 1 and samples % 1 == 0)

local seed = 72421
local function pick(values)
    seed = (seed * 48271) % 2147483647
    return values[1 + seed % #values]
end
local sizes = { { 640, 360 }, { 800, 600 }, { 1024, 768 }, { 1280, 720 },
    { 1366, 768 }, { 1920, 1080 }, { 2560, 1080 }, { 3840, 2160 } }
local scales = { 0.65, 1, 1.2, 1.75, 2.5 }
local people = { "wilson", "wanda", "wurt", "willow", "wormwood", "wathgrithr", "wolfgang", "warly",
    "walani", "wheeler", "unknown", "walter" }
local seasons = { "autumn", "spring", "winter", "summer", "temperate", "humid", "lush",
    "aporkalypse", "mild", "wet", "green", "dry" }
local items = { "twigs", "cutgrass", "goldnugget", "rocks", "flint", "log", "monstermeat", "smallmeat",
    "meat", "berries", "carrot", "ice", "silk", "rope", "boards", "bird_egg", "honey", "transistor" }
local flags = { "axe", "pickaxe", "backpack", "light", "knows_pack", "lab_buffered", "fire_buffered" }
local function snapshot(i)
    local n = (i - 1) % #seasons + 1
    local state = { day = 10000 + i, edition = n <= 3 and "dst" or "ds",
        character = people[(i - 1) % #people + 1], phase = pick({ "day", "night", "dusk" }),
        season = seasons[n], season_days = pick({ 2, 4, 5, 12 }), stock = {}, lit = i % 2 == 0,
        two_seasons = n == 4, health = pick({ 0.1, 0.5, 1 }), hunger = pick({ 0.18, 0.8, 1 }),
        sanity = pick({ 0.05, 0.8, 1 }), temperature = pick({ 2, 20, 37, 68 }) }
    if i % 4 == 3 then state.phase, state.cave, state.nightmare = nil, true, "wild" end
    for _, id in ipairs(items) do state.stock[id] = pick({ 0, 1, 2, 3, 5, 24, 120, 999, 0 }) end
    for _, id in ipairs(flags) do state.stock[id] = pick({ true, false }) end
    if i % 3 == 1 then
        state.nearby = { deerclops = { dir = 2, distance = 3 }, icebox = { dir = 4, distance = 5 },
            spiderden = { dir = 6, distance = 10 } }
    end
    if i % 13 == 0 then state.stock = nil end
    return state
end

local count = 0
for _, lang in ipairs({ "zh", "en" }) do
    local parent = ui.widget("Controls")
    local update = new_panel(G, parent, lang, "F8", planner.pages, {})
    local guide = new_guide("pinned", lang)
    local function render(view)
        update(true, view)
        parent:layout()
        assert(#view.rows <= 4 and #view.title > 0)
        count = count + 1
    end
    for i = 1, samples do
        ui.width, ui.height = unpack(sizes[(i - 1) % #sizes + 1])
        ui.scale = scales[(i - 1) % #scales + 1]
        local s = snapshot(i)
        local title, urgent, id, hint, card = guide(s, i, true)
        local auto = { title = title, urgent = urgent, id = id, hint = hint, card = card }
        for page = 1, #planner.pages do
            local first = planner.view(s, lang, page, 1, auto)
            render(first)
            for j = 2, first.total do
                local view = planner.view(s, lang, page, j, auto)
                assert(view.index == j and view.total == first.total)
                render(view)
            end
            if first.total > 1 then
                local selected, listed = 0, 0
                for j = 1, math.ceil(first.total / planner.page_size) do
                    local menu = planner.directory(s, lang, first, j)
                    assert(#menu.choices <= 10 and menu.index == j)
                    for _, choice in ipairs(menu.choices) do
                        listed = listed + 1
                        assert(choice.label:match("^%d+") == tostring(listed))
                        if choice.selected then selected = selected + 1 end
                    end
                    render(menu)
                end
                assert(listed == first.total and selected == 1)
            end
        end
        if s.stock then
            local nav = navigator.new(lang)
            local function act(action, value)
                nav:act(action, value)
                local view = nav:view(s, auto)
                render(view)
                return view
            end
            act("route")
            act("pick", 1)
            for _ = 2, 5 do act("step", 1) end
            act("search")
            act("step", -1)
            act("query", string.rep("齿", 24))
            for _, id in ipairs({"researchlab2", "twigs", "minerhat", "deerclops", "meatballs", "icebox"}) do
                local results = act("query", id)
                if #results.choices > 0 then
                    local first = act("pick", 1)
                    for _ = 2, first.total do act("step", 1) end
                    if first.can_track then
                        local goal = act("track")
                        if goal.limit > 1 then goal = act("plus") end
                        for _ = 2, goal.total do act("step", 1) end
                    end
                    act("search")
                end
            end
        end
        update(true)
        parent:layout()
        update(false)
        assert(parent:content() == "")
    end
end
print(("Layout: %d simulated panel and index views passed"):format(count))
