package.path = "src/shared/scripts/?.lua;" .. package.path
local kitchen = require("smallling_guide/kitchen")

-- Check the proposed four portions against independent food-group thresholds.
local values = {
    meat = 1, cookedmeat = 1, monstermeat = 1, cookedmonstermeat = 1,
    smallmeat = 0.5, cookedsmallmeat = 0.5, drumstick = 0.5, drumstick_cooked = 0.5,
}
local checked = 0
local function verify(state, card)
    local use, amount, missing, meat = {}, 0, 0, 0
    for _, row in ipairs(card.rows) do
        assert(row.key and not use[row.key], "must combine duplicate ingredients")
        assert(row.need > 0 and row.have == (state.stock[row.key] or 0))
        amount = amount + row.need
        missing = missing + math.max(0, row.need - row.have)
        meat = meat + (values[row.key] or 0) * row.need
        use[row.key] = row.need
    end
    assert(amount == 4 and (card.missing or 0) == missing)
    assert((use.monstermeat or 0) + (use.cookedmonstermeat or 0) <= 1)
    if state.edition == "ds" then assert(not use.ice) end
    local function number(key)
        return (use[key] or 0) + (use[key .. "_cooked"] or 0)
    end
    local fruits = number("berries") + number("berries_juicy")
    local veg, egg = number("carrot"), number("bird_egg")
    local fish = number("fishmeat") + number("fish") + number("fishmeat_small") + number("pondfish")
        + number("eel") + number("pondeel")
    local ice, twigs = number("ice"), number("twigs")
    local is_meat_dish = meat > 0 or fish > 0 or number("froglegs") > 0 or number("tallbirdegg") > 0
        or card.id == "justeggs" or card.id == "veggieomlet"
    if state.character == "wurt" then assert(not is_meat_dish) end
    if state.character == "wathgrithr" then assert(is_meat_dish) end
    -- Derive a unique result from the actual ingredients rather than the book's ID.
    local expected
    if fish >= 2 and meat >= 1 and ice == 0 then expected = "surfnturf"
    elseif number("fig") > 0 and veg >= 2 then expected = "figatoni"
    elseif (use.cutlichen or use.kelp or use.kelp_cooked or use.kelp_dried) and number("eel") > 0 then expected = "unagi"
    elseif fish >= 2 and ice > 0 then expected = "ceviche"
    elseif number("potato") >= 2 and number("garlic") > 0 then expected = "mashedpotatoes"
    elseif number("tomato") > 0 and number("onion") > 0 then expected = "salsa"
    elseif number("pepper") > 0 and meat > 0 and meat <= 1.5 then expected = "pepperpopper"
    elseif number("cave_banana") > 0 and ice > 0 and twigs > 0 then expected = "bananapop"
    elseif use.royal_jelly then expected = "jellybean"
    elseif number("acorn") > 0 and fruits >= 2 then expected = "trailmix"
    elseif use.watermelon and twigs > 0 and ice > 0 then expected = "watermelonicle"
    elseif number("potato") > 0 and twigs >= 1 and twigs <= 2 then expected = "potatotornado"
    elseif number("asparagus") > 0 and veg >= 2 then expected = "asparagussoup"
    elseif use.cactus_flower and veg >= 2 then expected = "flowersalad"
    elseif number("pumpkin") > 0 and number("honey") >= 2 then expected = "pumpkincookie"
    elseif number("honey") >= 3 then expected = "taffy"
    elseif use.tallbirdegg and veg >= 1 then expected = "talleggs"
    elseif use.butter and fruits > 0 and egg > 0 then expected = "waffles"
    elseif (use.butter or use.goatmilk) and use.honey and ice > 0 then expected = "icecream"
    elseif fish >= 1 and twigs == 1 then expected = "fishsticks"
    elseif fish >= 1 and number("corn") > 0 then expected = "fishtacos"
    elseif (use.drumstick or 0) >= 2 and meat > 1 and fruits + veg > 0 then expected = "turkeydinner"
    elseif egg > 1 and meat > 1 and veg == 0 then expected = "baconeggs"
    elseif meat >= 1.5 and veg >= 2 then expected = "hotchili"
    elseif meat > 0 and twigs == 1 then expected = "kabobs"
    elseif meat > 0 and veg >= 1 and egg >= 1 then expected = "perogies"
    elseif meat >= 3 then expected = "bonestew"
    elseif meat > 1.5 and use.honey then expected = "honeyham"
    elseif meat > 0 and use.honey then expected = "honeynuggets"
    elseif meat > 0 and meat < 1 and ice >= 2 then expected = "bunnystew"
    elseif meat > 0 then expected = "meatballs"
    elseif number("froglegs") > 0 and veg > 0 then expected = "frogglebunwich"
    elseif use.butterflywings and veg > 0 then expected = "butterflymuffin"
    elseif number("eggplant") > 0 and veg > 0 then expected = "stuffedeggplant"
    elseif number("pomegranate") >= 3 and twigs > 0 then expected = "fruitmedley"
    elseif number("dragonfruit") > 0 then expected = "dragonpie"
    elseif number("cave_banana") >= 2 then expected = "bananajuice"
    elseif use.forgetmelots and use.honey and ice > 0 then expected = "sweettea"
    elseif egg >= 3 then expected = "justeggs"
    elseif egg > 0 and veg > 0 then expected = "veggieomlet"
    elseif veg > 0 then expected = "ratatouille"
    elseif fruits > 0 then expected = "jammypreserves" end
    assert(card.id == expected, card.id .. " unexpectedly yields " .. tostring(expected))
    return missing
end

local function trial(state)
    local best, total = kitchen(state, "zh", 1)
    local gap = verify(state, best)
    local lowest = 5
    for page = 2, total do
        local card = kitchen(state, "en", page)
        lowest = math.min(lowest, verify(state, card))
    end
    assert(gap == lowest, "recommended dish is not the closest match")
    checked = checked + 1
    return best.id, gap
end

for _, edition in ipairs({ "ds", "dst" }) do
    for meat = 0, 3 do
        for berries = 0, 4 do
            for veg = 0, 3 do
                for eggs = 0, 1 do
                    for monster = 0, 2 do
                        trial({ edition = edition, health = 0.6, stock = {
                            meat = meat, berries = berries, carrot = veg, bird_egg = eggs,
                            monstermeat = monster, ice = 3, honey = 1, cost = { 1, 1, 2, 2 },
                        } })
                    end
                end
            end
        end
    end
end

local examples = {
    { { monstermeat = 8, ice = 3 }, "meatballs" },
    { { smallmeat = 1, ice = 3 }, "bunnystew" },
    { { smallmeat = 1, ice = 2, berries = 1 }, "bunnystew" },
    { { smallmeat = 1, berries = 1, carrot = 1, ice = 1 }, "meatballs" },
    { { fishmeat_small = 1, twigs = 1, ice = 2 }, "fishsticks" },
    { { dragonfruit_cooked = 1, twigs = 3 }, "dragonpie" },
    { { meat = 1, fishmeat = 2, carrot = 1 }, "surfnturf" },
    { { butter = 1, bird_egg = 1, berries_juicy_cooked = 1, twigs = 1 }, "waffles" },
    { { cookedsmallmeat = 1, bird_egg_cooked = 1, carrot_cooked = 1, berries_cooked = 1 }, "perogies" },
    { { meat = 2, cookedmeat = 1, berries = 1 }, "bonestew" },
    { { meat = 2, honey = 1, carrot = 1 }, "honeyham" },
    { { berries = 3, berries_cooked = 1 }, "jammypreserves" },
    { { carrot = 3, carrot_cooked = 1, monstermeat = 1 }, "ratatouille", "wurt" },
    { { monstermeat = 1, berries = 4 }, "meatballs", "wathgrithr" },
}
for _, example in ipairs(examples) do
    local result, gap = trial({ edition = "dst", stock = example[1], character = example[3], health = 0.6 })
    assert(result == example[2] and gap == 0)
end
-- Exercise both substitutions and the exact shopping list for every dish.
for _, game in ipairs({ "ds", "dst" }) do
    local state = { edition = game, stock = {} }
    local _, total = kitchen(state, "en", 1)
    assert(total == (game == "ds" and 22 or 43))
    for i = 2, total do
        state.stock = {}
        local card = kitchen(state, "zh", i)
        for _, row in ipairs(card.rows) do
            assert(row.label ~= row.key, "untranslated ingredient " .. row.key)
            state.stock[row.key] = row.need
        end
        local full = kitchen(state, "en", i)
        assert(card.id == full.id and verify(state, full) == 0)
        checked = checked + 1
    end
end
local supplies = { meat = 3, berries = 3, carrot = 1, bird_egg = 1,
    onion = 1, tomato = 1, ice = 1, watermelon = 1, twigs = 2 }
for _, scenario in ipairs({ { "health", 0.4, "perogies" }, { "hunger", 0.15, "bonestew" },
    { "sanity", 0.3, "salsa" }, { "temperature", 60, "watermelonicle" } }) do
    assert(trial({ edition = "dst", stock = supplies, [scenario[1]] = scenario[2] }) == scenario[3])
end
print(("Cooking: %d inventory and diet scenarios passed"):format(checked))
