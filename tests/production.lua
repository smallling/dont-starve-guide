package.path = "src/shared/scripts/?.lua;" .. package.path
local book = require("smallling_guide/blueprints")
local production = require("smallling_guide/production")
local inventory = require("smallling_guide/inventory")
local passed = 0
local function check(ok) assert(ok); passed = passed + 1 end

-- Independently execute each proposed manufacturing sequence on a copy of
-- the inventory. The only added supplies must be those on the raw list.
local function simulate(state, id, quantity)
    local plan = assert(production.calculate(state, id, quantity))
    local balance, bought, made = {}, 0, {}
    for key, node in pairs(plan.nodes) do balance[key] = node.have end
    for _, row in ipairs(plan.raw) do
        local extra = math.max(0, row.need - row.have)
        bought = bought + extra
        balance[row.key] = balance[row.key] + extra
    end
    assert(bought == plan.missing)
    for _, step in ipairs(plan.steps) do
        assert(not made[step.key] and step.batches > 0)
        made[step.key] = true
        for _, part in ipairs(step.parts) do
            balance[part.key] = balance[part.key] - part.cost * step.batches
            assert(balance[part.key] >= 0, "missing " .. part.key .. " for " .. id)
        end
        balance[step.key] = balance[step.key] + step.batches * step.output
    end
    assert(balance[id] >= quantity and (plan.complete == (#plan.steps == 0)))
    passed = passed + 1
    return plan
end

for _, game in ipairs({ "ds", "dst" }) do
    for _, id in ipairs(book.ids) do
        local state = { edition = game, two_seasons = game == "ds", stock = {} }
        if book.available(state, id) then
            for _, n in ipairs({ 1, 2, 5, 20, 99 }) do
                if n == 1 or not book.structure(id) then
                    local plan = simulate(state, id, n)
                    assert(plan.steps[#plan.steps].key == id)
                    state.stock = { twigs = 7, rocks = 3, boards = 1, rope = 2, cutgrass = 1,
                        cutstone = 1, goldnugget = 5, [id] = n - 1, cost = { [3] = 2, [4] = 2, [6] = 3 } }
                    simulate(state, id, n)
                    state.stock = {}
                end
            end
        end
    end
end

local s = { edition = "dst", stock = { boards = 2, log = 3, transistor = 1, cutstone = 1, rocks = 1 } }
local p = simulate(s, "researchlab2", 1)
check(p.nodes.log.need == 8 and p.nodes.rocks.need == 6 and p.nodes.goldnugget.need == 2)
check(p.missing == 12 and p.steps[1].station == "researchlab" and #p.steps == 4)
s.stock = { rocks = 12, tech = 1 }
p = simulate(s, "researchlab2", 1)
check(p.steps[1].key == "cutstone" and p.steps[1].possible == 4)
s.stock = { rocks = 5, tech = 1 }
p = simulate(s, "researchlab2", 1)
check(p.steps[1].key == "cutstone" and p.steps[1].possible == 1)
s.stock = { rocks = 10, flint = 3 }
p = simulate(s, "heatrock", 1)
check(p.nodes.flint.need == 5 and p.nodes.twigs.need == 2 and p.steps[1].key == "pickaxe")
s.stock = { cutgrass = 10, goldnugget = 1, fireflies = 1 }
p = simulate(s, "minerhat", 1)
check(p.missing == 2 and p.first == "cutgrass" and p.steps[1].key == "strawhat")
s.stock = { tech = 2, strawhat = 1, goldnugget = 1, fireflies = 1 }
p = simulate(s, "minerhat", 1)
check(p.missing == 0 and #p.steps == 1 and not p.steps[1].station)
s.stock = { buffered = function(k) return k == "cookpot" end }
p = assert(production.calculate(s, "cookpot", 1))
check(p.buffered and not p.complete and #p.steps == 0)
s.nearby = { cookpot = { distance = 8 } }
check(simulate(s, "cookpot", 1).complete)

-- Worn tools count for targets. A modded equipment slot may alias another.
local equipped = { prefab = "backpack" }
s.stock = assert(inventory({ inventory = {
    Has = function(_, key) return key == "backpack", key == "backpack" and 1 or 0 end,
    GetEquippedItem = function() return equipped end,
} }, { EQUIPSLOTS = { BODY = "body", BACK = "body" } }, "day", true))
check(simulate(s, "backpack", 2).complete)
check(simulate(s, "backpack", 3).nodes.backpack.batches == 1)

local live = {
    researchlab2 = { ingredients = { { type = "transistor", amount = 1 }, { type = "cutstone", amount = 3 } } },
    transistor = { ingredients = { { type = "cutstone", amount = 1 }, { type = "twigs", amount = 2 } } },
    cutstone = { ingredients = { { type = "rocks", amount = 4 } }, numtogive = 3 },
}
s.stock = { recipe = function(k) return live[k] end, cost = { [4] = 3 } }
for stones = 0, 4 do
    for rocks = 0, 8 do
        s.stock.cutstone, s.stock.rocks = stones, rocks
        p = simulate(s, "researchlab2", 1)
        check(p.missing == 2 + math.max(0, math.ceil((4 - stones) / 3) * 3 - rocks))
    end
end
live.cutstone.ingredients[1].type = "transistor"
s.stock.cutstone = 0
local bad, reason = production.calculate(s, "researchlab2", 1)
check(not bad and reason == "cycle")
for _, n in ipairs({ 0, -2, 100, math.huge, 0/0, "2", 2.5 }) do check(not production.calculate(s, "rope", n)) end
live.cutstone.ingredients[1] = { type = "rocks", amount = 999999 }
check(not production.calculate(s, "researchlab2", 1))
print(("Production: %d inventory balances and dependency cases passed"):format(passed))
