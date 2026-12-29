-- Export real panel drawing commands from a fixed route. The offline viewer
-- selects these frames. It never reimplements the guide's decisions in JS.
package.path = "src/shared/scripts/?.lua;" .. package.path
local ui = dofile("tests/widgets.lua")
local planner = require("smallling_guide/planner")
local new_guide = require("smallling_guide/guide")
local new_panel = require("smallling_guide/panel")
local G = { require = require, BODYTEXTFONT = "font",
    TheSim = { GetScreenSize = function() return ui.width, ui.height end } }

local near = { distance = 3, dir = 1 }
local gold = { rock2 = { distance = 8, dir = 2 } }
local lab = { researchlab = near }
local camp = { researchlab = near, firepit = near, rock1 = { distance = 12, dir = 4 } }
local pack = { backpack = true, axe = true, pickaxe = true, twigs = 1, cutgrass = 2 }
local route = {
    { "空手出发", "先看看手边能捡到什么。", {}, { sapling = near, flint = { distance = 8, dir = 3 } } },
    { "采到树枝", "树枝够了，下一步只找燧石。", { twigs = 1 }, { flint = near } },
    { "捡到燧石", "两项材料都已集齐，可以制作斧头。", { twigs = 1, flint = 1 } },
    { "装备斧头", "斧头已经在手上，开始准备采矿工具。", { axe = true, twigs = 1 } },
    { "寻找金矿", "背包里有 4 根木头和 2 块石头。看看右上方的金矿石。",
        { axe = true, pickaxe = true, log = 4, rocks = 2 }, gold },
    { "采矿归来", "科学机器的材料够了。点「制作」可以手动跟踪其他配方。",
        { axe = true, pickaxe = true, log = 4, rocks = 4, goldnugget = 1 }, gold },
    { "预制科学机器", "材料已经消耗，现在只需要放下建筑。", { lab_buffered = true } },
    { "靠近科学机器", "在机器旁解锁背包，还差最后一根树枝。",
        { science = true, tech = 1, cutgrass = 4, twigs = 3 }, lab },
    { "背上背包", "眼前已经有科学机器，接下来给营地准备固定火源。", pack, lab },
    { "准备烹饪锅", "已有 1 块石砖和 5 块石头。再捡 1 块石头，就够精炼另外 2 块石砖。",
        { backpack = true, pickaxe = true, tech = 1, cutstone = 1, rocks = 5, charcoal = 2, twigs = 4 }, camp },
    { "用背包配菜", "有 2 块怪物肉和 3 份浆果。这一锅只用 1 块肉。点「目录」可以选别的菜。",
        { backpack = true, monstermeat = 2, berries = 3 }, camp, "kitchen" },
    { "黄昏将至", "背包任务让位给照明。此时缺一根做火把的树枝。", pack, nil, "auto", { phase = "dusk" } },
    { "夜里失去光源", "切到其他栏目，底部的黑暗警告仍会保留。",
        { backpack = true, twigs = 2, cutgrass = 2 }, nil, "auto", { phase = "night", lit = false } },
    { "入冬前四天", "准备暖石和冬帽。点「季节」可以逐项查看配方。",
        { backpack = true, rocks = 8, pickaxe = 1, flint = 2 }, camp, "auto", { day = 17, season_days = 4 } },
    { "遭遇独眼巨鹿", "角色身上有长矛和木甲。先留好退路，检查治疗和照明。",
        { backpack = true, spear = 1, armorwood = 1 }, { deerclops = { distance = 12, dir = 4 } },
        "auto", { day = 30, season = "winter" } },
    { "战斗中受伤", "生命剩 20%，自动页首先提醒撤退。切回战斗页，仍能看到预警。",
        pack, { deerclops = near }, "auto", { day = 30, health = 0.2, season = "winter" } },
    { "带灯下洞", "已经有随身光源，仍需留好返程用的火把材料。打开「洞穴」查看遗迹提示。",
        { backpack = true, light = true, lantern = 1, cutgrass = 3, twigs = 1, pickaxe = true }, nil,
        "auto", { day = 31, cave = true, lit = true, season = "winter" } },
}

local function record(root, display, tag, view)
    display(true, view)
    root:layout()
    local pos = root:find("SurvivalGuide"):GetWorldPosition()
    print("frame", tag)
    root:walk(function(w)
        if not w.color then return end
        local p = w:GetWorldPosition()
        local width, height = w.width, w.height
        if w.message then width, height = w:GetRegionSize() end
        local action = w.clickable and (w.name == "Guide_drag" and w.name or w.parent.name) or ""
        local c = w.color
        local rgba = ("%02x%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255, c[4] * 255)
        print(w.message and "text" or "box", p.x - pos.x + 190, pos.y - p.y,
            width * p.sx, height * p.sy, rgba, action, w.message or "")
    end)
end

print("pages", planner.page_size)
for _, page in ipairs(planner.pages) do print("tab", page.id) end
for _, lang in ipairs({ "zh", "en" }) do
    local root = ui.widget("Controls")
    local display = new_panel(G, root, lang, "F7", planner.pages, {})
    print("locale", lang)
    record(root, display, "folded")
    for _, edition in ipairs({ "ds", "dst" }) do
        local guide = new_guide("pinned", lang)
        print("edition", edition)
        for step, example in ipairs(route) do
            local single = edition == "ds"
            local state = { day = step <= 8 and 1 or 2, phase = "day", edition = edition, two_seasons = single,
                character = "wilson", stock = example[3], nearby = example[4] or {},
                season = single and "summer" or "autumn", season_days = 12 }
            for key, value in pairs(example[6] or {}) do state[key] = value end
            if state.cave then
                state.phase = nil
                if not single then state.nightmare = "warn" end
            end
            print("step", example[1], example[2], example[5] or "auto")
            local title, urgent, id, hint, card = guide(state, step * 10, true)
            local auto = { title = title, urgent = urgent, id = id, hint = hint, card = card }
            for page, tab in ipairs(planner.pages) do
                print("page", tab.id)
                local first = planner.view(state, lang, page, 1, auto)
                record(root, display, "cards", first)
                for n = 2, first.total do
                    record(root, display, "cards", planner.view(state, lang, page, n, auto))
                end
                if first.total > 1 then
                    first.index = 0 -- the browser highlights the user's actual selection
                    for group = 1, math.ceil(first.total / planner.page_size) do
                        record(root, display, "index", planner.directory(state, lang, first, group))
                    end
                end
            end
        end
    end
end
