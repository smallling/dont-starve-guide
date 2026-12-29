package.path = "src/shared/scripts/?.lua;" .. package.path
local book = require("smallling_guide/blueprints")
local catalog = require("smallling_guide/catalog")
local craft = require("smallling_guide/craft")
local goal = require("smallling_guide/goal")
local ref = require("smallling_guide/reference")
local count = 0
local function check(ok, label)
    assert(ok, label)
    count = count + 1
end

local function has(keys, value)
    for _, id in ipairs(keys) do if value == id then return true end end
    return false
end

local function verify(state, lang)
    local db = catalog.build(state)
    local id_set = {}
    for _, entry in ipairs(db.all) do
        local id = entry.id
        assert(db.by_id[id] == entry and not id_set[id] and entry.zh ~= id and entry.en ~= id, id)
        id_set[id] = true
        local hits = catalog.find(db, id)
        assert(hits[1] == entry, id)
        if entry.kind == "material" then
            assert(#entry.uses > 0 and craft.source(id, lang), id)
        elseif entry.kind == "craft" then
            assert(book.available(state, id) and ref.uses[id][lang == "zh" and 1 or 2], id)
        end
        for _, part in ipairs(entry.parts) do assert(has(db.by_id[part].uses, id)) end
        for _, product in ipairs(entry.uses) do assert(has(db.by_id[product].parts, id)) end
        local cards = catalog.details(state, db, entry, lang)
        assert(cards[1].hint ~= "" and #cards[1].rows <= 4)
        for j = 2, #cards do
            assert(#cards[j].choices <= 10 and #cards[j].choices > 0)
            for _, row in ipairs(cards[j].choices) do
                assert(db.by_id[row.ref][lang] == row.label)
                assert(has(entry.parts, row.ref) or has(entry.uses, row.ref))
            end
        end
        if entry.kind ~= "boss" then
            local target = { id = id, kind = entry.kind, amount = 1 }
            local limit = goal.limit(target)
            assert(limit == ((entry.kind == "food" or book.structure(id)) and 1 or 99))
            target.amount = limit
            local pages = goal.cards(state, lang, target)
            assert(#pages > 0)
            for _, card in ipairs(pages) do
                assert(#card.rows <= 4 and #card.rows >= 1 and card.hint and not card.blocked and not card.done, id)
                for _, row in ipairs(card.rows) do assert(row.have == 0 and row.need > 0, id) end
            end
            local full = { edition = state.edition, character = state.character, two_seasons = state.two_seasons,
                stock = { [id] = limit }, nearby = { [id] = { distance = 2 } } }
            local complete = goal.cards(full, lang, target)
            assert(#complete == 1 and complete[1].done and not complete[1].missing, id)
        end
        count = count + 1
    end
    for _, group in ipairs(catalog.categories) do
        local items = catalog.find(db, "", group[1])
        local seen = {}
        local n = 0
        local total = math.ceil(#items / catalog.size)
        for i = 1, total do
            local card = catalog.results(db, lang, "", group[1], i)
            assert(#card.choices <= catalog.size and card.total == total and card.index == i)
            for _, choice in ipairs(card.choices) do
                n = n + 1
                assert(not seen[choice.ref] and items[n].id == choice.ref)
                seen[choice.ref] = true
            end
        end
        check(n == #items and n > 0)
    end
    return db
end

for _, lang in ipairs({ "zh", "en" }) do
    local classic = verify({ edition = "ds", stock = {}, two_seasons = true }, lang)
    local dst = verify({ edition = "dst", stock = {} }, lang)
    local rog = verify({ edition = "ds", season = "autumn", stock = {} }, lang)
    check(#classic.all == 124 and #dst.all == 213)
    check(not classic.by_id.transistor and dst.by_id.transistor and rog.by_id.transistor)
    check(not classic.by_id.bearger and rog.by_id.bearger and not rog.by_id.stalker_atrium)
    check(not classic.by_id.royal_jelly and dst.by_id.royal_jelly)
    for query, expected in pairs({ ["二本"] = "researchlab2", ["保暖石"] = "heatrock",
        ["一本"] = "researchlab", ["猪皮帽"] = "footballhat", ["巨鹿"] = "deerclops",
        ["AlCHEmy en-gine"] = "researchlab2", ["beibao"] = "backpack", ["CROCK_POT"] = "cookpot",
        ["sTaLker ATriUm"] = "stalker_atrium", ["斧"] = "axe", ["gear"] = "gears" }) do
        check(catalog.find(dst, query)[1].id == expected, query)
    end
    check(#catalog.find(dst, "猪皮帽", "material") == 0)
    check(#catalog.find(dst, ".*%+[") == 0)
    check(catalog.results(dst, lang, "%%", "all", 9).index == 1)
    check(catalog.find(dst, "axe")[1].id == "axe")
    local wurt = catalog.build({ edition = "dst", character = "wurt", stock = {} })
    local wigfrid = catalog.build({ edition = "dst", character = "wathgrithr", stock = {} })
    check(not wurt.by_id.meatballs and wigfrid.by_id.meatballs and not wigfrid.by_id.fistfulofjam)
    check(catalog.find(dst, "过冬")[1].id == "heatrock")
    check(catalog.find(dst, "回血", "food")[1].id == "perogies")
    check(catalog.find(dst, "照明", "craft")[1].id == "lantern")
    check(#catalog.find(dst, "sanity", "food") > 0)
    check(#catalog.find(dst, "下洞", "material") == 1)
    check(#catalog.find(classic, "防雨", "craft") == 1)
    local wanda = catalog.build({ edition = "dst", character = "wanda", stock = {} })
    local wormwood = catalog.build({ edition = "dst", character = "wormwood", stock = {} })
    check(#catalog.find(wanda, "回血") == 0)
    check(#catalog.find(wormwood, "回血", "food") == 0)
    check(#catalog.find(wormwood, "回血", "craft") == 2)
    check(#catalog.find(wurt, "回血", "food") > 0)
end
check(catalog.clean("金\n\t子\000") == "金子")
check(catalog.clean("gear\228\184") == "gear")
check(catalog.clean(string.rep("火", 35)) == string.rep("火", 24))
check(catalog.clean(nil) == "")
check(catalog.clean("x\192\128\237\160\128y\244\144\128\128") == "xy")
check(catalog.clean("草🌲树") == "草🌲树")
local live = { edition = "dst", stock = { recipe = function(id)
    if id == "rope" then return { ingredients = { { type = "special_grass", amount = 5 } } } end
end } }
local db = catalog.build(live)
check(db.by_id.rope and db.by_id.special_grass and not db.by_id.axe)
check(catalog.details(live, db, db.by_id.rope, "zh")[1].rows[1].need == 5)
check(goal.cards(live, "en", { kind = "craft", id = "axe", amount = 1 })[1].blocked)
print(("Handbook: %d bilingual search, link and goal checks passed"):format(count))
