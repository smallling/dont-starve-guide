-- Replay one opening with the same rule engine as both packaged mods.
package.path = "src/shared/scripts/?.lua;" .. package.path
local guide = require("smallling_guide/guide")("guide", "zh")
local state = { day = 1, phase = "day", stock = {} }
local function show(time, event)
    local title, _, _, hint = guide(state, time)
    print(string.format("%3ds  %s", time, event))
    print("      " .. (title or "（提示隐藏）"))
    if hint then print("      " .. hint) end
end

show(0, "空手开局")
state.stock.twigs = 1
show(5, "采到树枝")
state.stock.flint = 1
show(10, "捡到燧石")
state.stock = { axe = true }
show(15, "装备斧头")
state.stock = { axe = true, pickaxe = true, log = 4, rocks = 3 }
show(80, "备好工具和木头")
state.stock.goldnugget, state.stock.rocks = 1, 4
show(130, "开采金矿")
state.stock = { lab_buffered = true }
show(170, "预制科学机器")
state.stock = { science = true, twigs = 3, cutgrass = 4 }
show(200, "靠近科学机器")
state.hunger = 0.15
show(210, "饥饿预警")
state.hunger, state.stock.twigs = 0.65, 4
show(218, "吃饱并补齐树枝")
state.stock = { backpack = true }
show(220, "背上背包")
state.phase, state.stock = "dusk", { cutgrass = 3, log = 2 }
show(310, "黄昏没带火把")
state.phase, state.lit, state.stock = "night", true, {}
show(420, "夜间留在亮处")
