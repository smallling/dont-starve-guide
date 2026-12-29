package.path = "src/shared/scripts/?.lua;" .. package.path
local craft = require("smallling_guide/craft")
local planner = require("smallling_guide/planner")
local passed = 0
local function check(ok) assert(ok); passed = passed + 1 end
local function missing(card)
    local counts = {}
    for _, row in ipairs(assert(card.gather)) do
        assert(row.need > 0 and not counts[row.key])
        counts[row.key] = row.need
    end
    return setmetatable(counts, { __index = function() return 0 end })
end

-- In a standard four-season game both the engine and its two components use stone.
-- Cross-check the recursive list against a direct formula at every inventory boundary.
for boards = 0, 5 do
    for doodads = 0, 3 do
        for cutstone = 0, 5 do
            for n = 0, 17 do
                local stock = { boards = boards, transistor = doodads, cutstone = cutstone,
                    rocks = n, goldnugget = n, log = n }
                local card = craft.card({ edition = "dst", stock = stock }, "zh", "researchlab2")
                local parts = math.max(2 - doodads, 0)
                if boards >= 4 and parts == 0 and cutstone >= 2 then
                    check(not card.target and not card.gather and card.hint:find("材料已齐"))
                else
                    local m = missing(card)
                    local gold, stone, logs = 2 * parts, 3 * (2 + parts - cutstone), 4 * (4 - boards)
                    check(m.goldnugget == math.max(0, gold - n) and m.rocks == math.max(0, stone - n)
                        and m.log == math.max(0, logs - n) and (#card.gather == 0) == (card.target == nil))
                end
            end
        end
    end
end

local s = { edition = "dst", stock = { boards = 1, log = 3 }, nearby = { evergreen = { dir = 1, distance = 8 } } }
local card = craft.card(s, "zh", "treasurechest")
check(card.rows[1].have == 1 and card.rows[1].need == 3 and missing(card).log == 5)
check(card.target == "log" and card.hint:find("木头 x5"))
s.stock.axe = true
local tracked = planner.view(s, "zh", 3, 9, {})
check(tracked.footer:find("常青树"))
s.stock.log = 8
tracked = planner.view(s, "zh", 3, 9, {})
check(tracked.hint:find("原料已齐") and not tracked.footer)
s.stock = { cutgrass = 4 }
check(missing(craft.card(s, "en", "bedroll_straw")).cutgrass == 5)
s.stock = { cutgrass = 2, cost = { [3] = 2, [6] = 3 } }
check(missing(craft.card(s, "en", "bedroll_straw")).cutgrass == 3)
s.stock = {}
check(craft.card(s, "zh", "hammer").rows[3].key == "cutgrass" and not craft.card(s, "zh", "hammer").note)
s.edition, s.two_seasons = "ds", true
card = craft.card(s, "en", "hammer")
check(card.rows[3].key == "rope" and card.note and missing(card).cutgrass == 6)
check(not craft.available(s, "icehat") and not craft.available(s, "pithhat"))
check(missing(craft.card(s, "en", "researchlab2")).goldnugget == 6)
check(missing(craft.card(s, "en", "researchlab2")).rocks == 6)

-- A foreign recipe can change yields, ingredient order or introduce cycles.
local modified = {
    treasurechest = { ingredients = { { type = "boards", amount = 3 } } },
    boards = { numtogive = 2, ingredients = { { type = "log", amount = 4 } } },
}
s.stock.recipe = function(key) return modified[key] end
check(missing(craft.card(s, "zh", "treasurechest")).log == 8)
s.stock.boards = 1
check(missing(craft.card(s, "zh", "treasurechest")).log == 4)
for _, invalid in ipairs({ 0, -1, 1.5, "2", math.huge }) do
    modified.boards.numtogive = invalid
    check(not craft.card(s, "zh", "treasurechest").gather)
end
modified.boards = { ingredients = { { type = "rope", amount = 1 } } }
modified.rope = { ingredients = { { type = "boards", amount = 1 } } }
check(not craft.card(s, "zh", "treasurechest").gather)
modified.boards = nil
check(not craft.card(s, "zh", "treasurechest").gather)
modified.treasurechest.ingredients[3] = { type = "ice", amount = 10 }
check(#craft.card(s, "zh", "treasurechest").rows == 0)
print(("Craft: %d material, discount and edition checks passed"):format(passed))
