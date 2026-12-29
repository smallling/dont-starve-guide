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

-- The same data drives all eight tabs. No client or game files are required here.
local planner = require("smallling_guide/planner")
local pinned = require("smallling_guide/guide")("pinned", "zh")
local sample = {
    day = 2, phase = "day", edition = "dst", character = "wilson",
    season = "autumn", season_days = 4,
    stock = { axe = true, pickaxe = true, log = 4, rocks = 2, monstermeat = 2, berries = 3 },
    nearby = { rock2 = { distance = 8, dir = 2 } },
}
local title, urgent, id, hint, card = pinned(sample, 1, true)
local auto = { title = title, urgent = urgent, id = id, hint = hint, card = card }
local function describe(label, view)
    print(("\n[%s] %s"):format(label, view.title))
    if view.quantity then print(("  目标总数   %s × %d"):format(view.goal_label, view.quantity)) end
    for _, item in ipairs(view.choices or {}) do
        print((item.selected and "  → " or "    ") .. item.label)
    end
    for _, row in ipairs(view.rows) do
        local gap = row.need - row.have
        print(("  %s   %d / %d   %s"):format(row.label, row.have, row.need, gap > 0 and "缺 " .. gap or "已齐"))
    end
    print("  " .. view.hint)
    if view.note then print("  " .. view.note) end
    if view.footer then print("  " .. view.footer) end
end

for page, tab in ipairs(planner.pages) do describe(tab.zh, planner.view(sample, "zh", page, 1, auto)) end

local nav = require("smallling_guide/navigator").new("zh")
local function action(name, value)
    nav:act(name, value)
    return nav:view(sample, auto)
end
describe("路线", action("route"))
action("search")
describe("搜索二本", action("query", "二本"))
describe("制作详情", action("pick", 1))
describe("追踪原料", action("track"))
sample.stock.boards, sample.stock.transistor = 2, 1
describe("获得 2 块木板和 1 个电子元件", nav:view(sample, auto))
describe("第一步", action("step", 1))
action("track")
action("query", "长矛")
action("pick", 1)
action("track")
sample.stock.spear = 1
describe("已有一把", action("plus"))
sample.stock.spear = 2
describe("完成目标", nav:view(sample, auto))
