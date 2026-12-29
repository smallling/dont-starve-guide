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
    if state.character == "wurt" then assert(meat == 0) end
    if state.character == "wathgrithr" then assert(meat > 0) end
    local veg, egg = use.carrot or use.carrot_cooked, use.bird_egg or use.bird_egg_cooked
    local expected
    if meat >= 3 then expected = "bonestew"
    elseif meat > 1.5 and use.honey then expected = "honeyham"
    elseif meat > 0 and veg and egg then expected = "perogies"
    elseif meat > 0 then expected = "meatballs"
    elseif veg then expected = "ratatouille"
    elseif use.berries or use.berries_cooked then expected = "jammypreserves" end
    assert(card.id == expected)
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
print(("Cooking: %d inventory and diet scenarios passed"):format(checked))
