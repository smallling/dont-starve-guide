package.path = "src/shared/scripts/?.lua;" .. package.path
local new_guide = require("smallling_guide/guide")
local navigator = require("smallling_guide/navigator")
local journey = require("smallling_guide/journey")
local goal = require("smallling_guide/goal")
local checks = 0
local function check(ok, message) assert(ok, message); checks = checks + 1 end

for _, lang in ipairs({ "zh", "en" }) do
    local nav, guide = navigator.new(lang), new_guide("pinned", lang)
    local s = { day = 1, phase = "day", edition = "dst", character = "wilson",
        season = "autumn", season_days = 12, stock = {}, nearby = {} }
    local st, t = s.stock, 0
    local function show(action, value)
        if action then nav:act(action, value) end
        t = t + 1
        local title, urgent, id, hint, card = guide(s, t, true)
        local result = nav:view(s, { title = title, urgent = urgent, id = id, hint = hint, card = card })
        assert(result.title and result.hint and result.total >= result.index and result.index >= 1)
        return result
    end
    local function task(stage, id)
        local card = show()
        check(card.stage == stage and card.id == id, ("expected %s/%s, got %s/%s"):format(
            tostring(stage), tostring(id), tostring(card.stage), tostring(card.id)))
    end
    task(1, "axe")
    st.axe = true
    task(1, "pickaxe")
    st.pickaxe = true
    task(1, "researchlab")
    st.lab_buffered = true
    task(1, "researchlab")
    st.lab_buffered, st.science = nil, true
    task(1, "backpack")
    st.backpack = true
    task(2, nil)
    local hit = { dir = 2, distance = 4 }
    s.nearby.researchlab = hit
    task(2, "firepit")
    s.nearby.firepit = hit
    task(2, "cookpot")
    s.season_days = 3
    task(3, "heatrock")
    s.season_days, s.nearby.cookpot = 10, hit
    task(2, "researchlab2")
    s.nearby.researchlab2 = hit
    task(2, "icebox")
    s.nearby.icebox = hit
    task(3, "heatrock")
    s.nearby = {}
    task(3, "heatrock")
    st.heatrock = 1
    task(3, "winterhat")
    st.winterhat = 1
    task(4, "torch")
    st.torch, st.light = 1, true
    task(4, "torch")
    check(show().amount == 2)
    check(show("track").quantity == 2)
    show("cancel")
    st.cutgrass, st.twigs = 2, 2
    task(4, nil)
    s.cave, s.lit = true, true
    task(5, "spear")
    st.spear = 1
    task(5, "footballhat")
    st.armorwood = 1
    task(5, "healingsalve")
    s.character = "wanda"
    task(5, nil)
    s.character, st.healingsalve = "wilson", 1
    task(5, nil)
    s.nightmare = "wild"
    check(show().warning and show().stage == 5)
    st.twigs, s.lit = 0, false
    task(4, nil)
    check(show().warning)
    st.minerhat = 1
    task(4, nil)
    s.lit = true
    task(5, nil)
    s.nightmare, s.cave, s.lit = nil, false, true
    s.phase = "dusk"
    check(show().warning)
    s.phase = "day"
    s.nearby.deerclops = hit
    check(show().warning and not show().stage)
    s.nearby = {}
    check(show("route").choices[4].selected)
    show("pick", 6)
    check(not nav.established and show().choices[2].selected)
    show("pick", 6)
    check(nav.established and show().choices[4].selected)
    st.backpack = false
    check(show().choices[4].selected)
    st.backpack = true
    check(show("pick", 5).index == 5)
    check(show("step", 1).index == 1 and show("step", -1).index == 5)
    check(show("goal").mode == "search")
    check(show("filter", "material").index == 1)
    check(show("step", 1).index == 2)
    local found = show().choices[1].ref
    check(show("pick", 1).mode == "detail" and nav.detail == found)
    check(show("search").index == 2 and nav.category == "material")
    show("filter", "all")
    check(show("query", "二本").choices[1].ref == "researchlab2")
    show("pick", 1)
    check(show("step", 1).choices[1].ref == "boards")
    show("pick", 1)
    check(show("step", 1).choices[1].ref == "log")
    show("pick", 1)
    check(nav.detail == "log" and show().can_track)
    check(show("search").index == 2 and nav.detail == "boards")
    check(show("search").index == 2 and nav.detail == "researchlab2")
    check(show("search").query == "二本")
    show("pick", 1)
    local target = show("track")
    check(target.limit == 1 and target.total == 5)
    check(show("plus").quantity == 1 and show("step", 1).index == 2)
    check(show("ingredient", 1).mode == "detail" and nav.detail == "log")
    show("step", 1)
    show("pick", 1)
    check(show("search").mode == "detail")
    check(show("search").mode == "goal" and nav.index == 2)
    s.stock = nil
    check(not show().mode and nav.goal and nav.index == 2)
    s.stock = { incomplete = true }
    check(not show().mode and nav.index == 2)
    s.stock = st
    check(show().mode == "goal" and show().index == 2)
    st.boards, st.cutstone, st.transistor = 4, 2, 2
    check(show().total == 1 and show().index == 1)
    st.buffered = function(id) return id == "researchlab2" end
    check(show().ready and not show().done)
    s.nearby.researchlab2 = hit
    check(show().done)
    show("choose", 1)
    check(show().tracked and show("goal").done)
    show("cancel")
    check(not nav.goal and show().mode == "main")
    show("search")
    show("query", "twigs")
    show("pick", 1)
    check(show("track").quantity == 1)
    check(show("minus").quantity == 1)
    for i = 2, 105 do check(show("plus").quantity == math.min(i, 99)) end
    st.twigs = 98
    check(show().missing == 1)
    s.health = 0.15
    check(show().warning and show().mode == "goal")
    check(show("route").warning and show("search").warning and show("pick", 1).warning)
    check(show("choose", 1).urgent)
    s.health, st.twigs = 1, 99
    check(show("goal").done)
    check(show("track").query == "")
    show("query", "meatballs")
    check(show("pick", 1).can_track)
    check(show("track").limit == 1)
    st.meatballs = 1
    check(show().done)
    s.character = "wurt"
    check(show().blocked)
    show("track")
    check(not show("query", "meatballs").choices[1])
    s.character = "wilson"
    check(show().choices[1].ref == "meatballs")
    show("query", "deerclops")
    check(not show("pick", 1).can_track)
    check(show("goal").done and nav.goal.id == "meatballs")
    check(not navigator.new(lang).goal and not navigator.new(lang).established)
    for _, season in ipairs({ "mild", "humid" }) do
        s.edition, s.season = "ds", season
        for stage = 4, 5 do
            local name = journey.name(s, lang, stage)
            check(journey.inspect(s, lang, stage).title == name and name ~= journey.name({}, lang, stage))
        end
    end
end

-- A shared cut stone must not be promised to two operations on different pages.
local state = { edition = "dst", stock = { cutstone = 1 } }
local pages = goal.cards(state, "zh", { id = "researchlab2", kind = "craft", amount = 1 })
local allocated = 0
for _, card in ipairs(pages) do
    for _, row in ipairs(card.rows) do
        if row.key == "cutstone" then allocated = allocated + row.have end
    end
end
check(allocated == 1)
local boards = { id = "boards", kind = "craft", amount = 2 }
state.stock = { log = 8 }
check(goal.cards(state, "zh", boards)[1].hint:find("靠近科学机器"))
state.stock.tech = 1
check(goal.cards(state, "zh", boards)[1].hint:find("制作 2 次"))
print(("Navigator: %d route, goal, warning and history checks passed"):format(checks))
