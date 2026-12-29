-- Check the exact combined input to the browser VM under native Lua 5.1 too.
local browser = assert(loadstring(io.read("*a"), "@offline-guide"))()
package.path = "src/shared/scripts/?.lua;tools/?.lua;tests/?.lua;" .. package.path
local replay = require("replay")
local planner = require("smallling_guide/planner")
local total = 0

local function render(sim)
    local view = sim:draw()
    sim.root:layout()
    assert(view and view.index >= 1 and view.index <= view.total)
    assert(sim.root:find("Guide_index"):visible() == (view.page > 0 and (view.total > 1 or view.choices ~= nil)))
    for _, name in ipairs({ "route", "goal", "search", "track", "fold", "drag" }) do
        assert(sim.root:find("Guide_" .. name):visible())
    end
    for _, tab in ipairs(planner.pages) do assert(sim.root:find("Guide_" .. tab.id):visible()) end
    total = total + 1
    return view
end

for _, lang in ipairs({ "zh", "en" }) do
    for _, edition in ipairs({ "ds", "dst" }) do
        for step = 1, #replay.scenes do
            local sim = replay.new(lang, edition, step)
            local view = render(sim)
            assert(sim:frame(view) == browser("new", lang, edition, step))
            for page, tab in ipairs(planner.pages) do
                sim:click(tab.id)
                local first = render(sim)
                assert(first.page == page and first.index == 1)
                for i = 2, first.total do
                    sim:click("next")
                    local card = render(sim)
                    assert(card.index == i and card.total == first.total)
                end
                if first.total > 1 then
                    sim:click("index")
                    local groups = math.ceil(first.total / planner.page_size)
                    for i = groups, 1, -1 do
                        local menu = render(sim)
                        assert(menu.index == i and menu.total == groups)
                        assert(#menu.choices == math.min(planner.page_size, first.total - (i-1)*planner.page_size))
                        if i > 1 then sim:click("prev") end
                    end
                end
            end
            sim:click("route")
            render(sim)
            sim:click("choice_1")
            for i = 1, 5 do
                if i > 1 then sim:click("next") end
                assert(render(sim).index == i)
            end
            sim:click("search")
            local result = render(sim)
            for i = 2, result.total do
                sim:click("next")
                assert(render(sim).index == i)
            end
            sim:click("submit", "二本")
            assert(render(sim).choices[1].ref == "researchlab2")
            sim:click("choice_1")
            assert(render(sim).can_track)
            sim:click("track")
            local goal = render(sim)
            for i = 2, goal.total do
                sim:click("next")
                assert(render(sim).index == i)
            end
        end
        browser("new", lang, edition, 1)
        assert(browser("items"):find("twigs"))
        assert(browser("change", "twigs", 1):find("1 / 1"))
        assert(browser("change", "axe", 1):find(lang == "zh" and "镐子" or "Pickaxe"))
        assert(browser("new", lang, edition, 1):find("0 / 1"))
        browser("click", "search")
        browser("click", "submit", "猪皮帽")
        browser("click", "choice_1")
        browser("click", "track")
        assert(browser("language", "en"):find("Football helmet"))
        assert(browser("change", "footballhat", 1):find("Ready · Football helmet"))
    end
end
print(("Replay: %d offline scenarios, cards and menus passed"):format(total))
