-- Presets shared by the browser and native verification. The replay copies
-- each inventory before use, so editing it never mutates the next scene.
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
    { "追踪炼金引擎", "已有 2 块木板和 1 块石砖。试着补齐一项原料，再翻页看制作顺序。切换游戏版本可对比两套配方。",
        { backpack = true, tech = 1, boards = 2, cutstone = 1, transistor = 1, log = 3, rocks = 1 },
        { firepit = near, cookpot = near, researchlab = near }, "auto", { day = 8 }, "researchlab2" },
    { "准备两把长矛", "目标总数为 2，手上已有 1 把。先补足绳子用的草。也可以用加减按钮改变目标数量。",
        { spear = 1, flint = 1, cutgrass = 1, twigs = 2, backpack = true, tech = 1 }, camp,
        "auto", { day = 9 }, "spear", 2 },
    { "营地建成", "四座核心建筑和过冬装备都已备好。点「路线」查看接下来的阶段，再点「自动」继续跟进。",
        { backpack = true, tech = 2, heatrock = 1, winterhat = 1, pickaxe = 1, torch = 1, light = true },
        { firepit = near, cookpot = near, researchlab2 = near, icebox = near }, "auto", { day = 15 } },
    { "遗迹入口", "带了两件光源、镐子和武器。看看还缺哪种防护，再搜索「猪皮帽」了解材料来源。",
        { backpack = true, light = true, lantern = 1, torch = 1, pickaxe = 1, spear = 1 }, nil,
        "auto", { day = 33, cave = true, lit = true, season = "winter", nightmare = "calm" } },
}

return route
