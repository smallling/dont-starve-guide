local safe = require("smallling_guide/compat")
-- Tactical reminders intentionally avoid fixed hit counts and timings across editions.
local bosses = {
    { "deerclops", "独眼巨鹿", "Deerclops", "先引离营地。看见抬手就拉开距离，避开冰刺后再回身攻击。",
        "Lead it away from base. Back off as it raises its arm. Return after the ice spikes." },
    { "bearger", "熊獾", "Bearger", "远离营地和食物箱。起身准备砸地时后退，震地结束再靠近。",
        "Stay away from food stores. Retreat as it rears up. Return after the ground slam.", "giants" },
    { "dragonfly", "龙蝇", "Dragonfly", "准备防火装备和退路。狂暴时远离连拍范围，避免引到建筑旁。",
        "Pack fire protection. Avoid repeated slams when enraged. Keep it away from buildings.", "giants" },
    { "moose", "麋鹿鹅", "Moose/Goose", "避开正面冲撞，提防鸣叫震落手中武器，远离成群的幼崽。",
        "Dodge the charge. Its honk can disarm you. Avoid groups of angry goslings.", "giants" },
    { "spiderqueen", "蜘蛛女王", "Spider queen", "先引开小蜘蛛，别站在蛛网中央。留出撤退路线再攻击。",
        "Lure away the small spiders. Stay off the web and leave room to retreat.", "all" },
    { "minotaur", "远古守护者", "Ancient guardian", "准备持续照明。横向躲开冲锋，等它停下再靠近。",
        "Keep a light on. Sidestep charges. Approach only once it stops." },
    { "beequeen", "蜂王", "Bee Queen", "带备用养蜂帽和群体伤害手段。先处理紧追的工蜂，避免被包围。",
        "Pack spare beekeeper hats. Clear pursuing grumble bees before they surround you.", "dst" },
    { "klaus", "克劳斯", "Klaus", "避开地面的元素攻击，别先杀宝石鹿。为第二阶段保留补给。",
        "Dodge ground spells. Spare the gem deer and save supplies for the second phase.", "dst" },
    { "leif", "树精守卫", "Treeguard", "先停止砍树，拉开距离。尝试种下松果安抚它，不要把它引到营地。",
        "Stop chopping. Back off and plant pine cones to calm it. Keep it away from camp." },
    { "warg", "座狼", "Varg", "留出撤退路线，先甩开包围的猎犬。座狼会继续召唤，别在原地缠斗。",
        "Break out of the hound pack. Keep moving as the Varg calls more hounds.", "giants" },
    { "antlion", "蚁狮", "Antlion", "夏季可进贡安抚。开战前戴好沙漠护目镜，留意沙刺升起的位置。",
        "Offer tribute in summer. Wear desert goggles and dodge rising sand spikes.", "dst" },
    { "toadstool", "毒菌蟾蜍", "Toadstool", "带上斧头清除强化它的蘑菇树。远离孢子云，给落石留出躲避空间。",
        "Bring axes for mushroom trees. Avoid spore clouds and leave room to dodge falling rocks.", "dst" },
    { "stalker_atrium", "远古织影者", "Ancient Fuelweaver", "保持照明，备好穿越骨牢的手段。优先阻止小暗影靠近并为它恢复生命。",
        "Keep light and a way out of bone cages. Stop woven shadows from healing it.", "dst" },
    { "eyeofterror", "恐怖之眼", "Eye of Terror", "夜间作战要留足照明。侧移躲开连续冲锋，及时清理眼球幼体。",
        "Light the arena. Sidestep repeated charges and deal with hatchlings early.", "dst" },
    { "twinofterror1", "双子魔眼", "Twins of Terror", "带足照明和备用护甲。留意另一只眼的冲锋，别让远程攻击封住退路。",
        "Pack light and spare armor. Watch the other twin and keep a way past ranged attacks.", "dst" },
    { "malbatross", "邪天翁", "Malbatross", "把船驶离礁石，备好船补丁和船桨。留意掀起的浪，优先修补船体。",
        "Steer clear of rocks. Bring patches and an oar. Watch waves and repair leaks first.", "dst" },
    { "crabking", "帝王蟹", "Crab King", "提前准备修船材料和脱身路线。处理威胁船体的蟹钳，留意结冰区域。",
        "Stock boat repairs and plan an escape. Protect the hull from claws and watch for ice.", "dst" },
    { "alterguardian_phase1", "天体英雄 · 滚动", "Celestial champion I", "侧移躲开滚动，不要顺着它的路线逃跑。等它停下再回身。",
        "Dodge sideways across the roll. Wait for it to stop before closing in.", "dst" },
    { "alterguardian_phase2", "天体英雄 · 旋转", "Celestial champion II", "拉开距离躲旋转，别把自己逼进尖刺死角。等攻击结束再靠近。",
        "Outrun the spin. Keep an exit between spikes and return when it stops.", "dst" },
    { "alterguardian_phase3", "天体英雄 · 光束", "Celestial champion III", "远离陷阱和光束路径。看清地面预兆再移动，预留体力和治疗补给。",
        "Avoid traps and beam paths. Read the ground cues and save healing supplies.", "dst" },
    { "daywalker", "梦魇疯猪", "Nightmare Werepig", "先清开周围障碍。躲过连续挥击再反击，别在它冲刺时直线后退。",
        "Clear obstacles first. Dodge a full combo and step aside when it rushes.", "dst" },
    { "daywalker2", "拾荒疯猪", "Scrappy Werepig", "注意它捡起的装备，改变进攻距离。避免被逼到废料堆边缘。",
        "Watch which gear it picks up. Adjust your distance and avoid getting cornered.", "dst" },
    { "tigershark", "虎鲨", "Tiger Shark", "避开跳扑落点。海战前带上修船工具，尽量在有退路的浅滩活动。",
        "Dodge the landing spot. Carry repair kits and keep a route to shore.", "sw" },
    { "twister", "豹卷风", "Sealnado", "远离营地，避免吸走地上的物资。发现吸气预兆就向外撤离。",
        "Lead it away from camp. Move out as soon as it starts drawing things in.", "sw" },
    { "kraken", "海妖", "Quacken", "绕开成排触手和落点，保持船体完好。趁头部露出水面时再进攻。",
        "Avoid tentacles and falling projectiles. Repair the boat and strike the exposed head.", "sw" },
    { "antqueen", "蚁后", "Queen Womant", "带好照明，提前记住巢穴出口。优先躲落石，别被护卫堵住退路。",
        "Light the chamber and mark the exit. Dodge falling rocks and avoid encirclement.", "ham" },
    { "pugalisk", "大蛇", "Pugalisk", "避开正面的凝视，绕到侧面找露出的身体，留出躲开钻地攻击的空间。",
        "Avoid its gaze. Circle to exposed segments and leave space to dodge burrowing attacks.", "ham" },
    { "ancient_herald", "远古先驱", "Ancient Herald", "避开召来的敌群，远离城镇与建筑。补给不足时优先调整遗迹日历。",
        "Avoid summoned mobs. Leave town and adjust the ruins calendar if supplies run low.", "ham" },
}

local M = { entries = bosses, aliases = {
    leif_sparse = "leif", toadstool_dark = "toadstool", twinofterror2 = "twinofterror1",
} }

function M.available(state, boss)
    local region, group = safe.region(state), boss[6]
    if group == "all" or group == region then return true end
    if group == "giants" then return region == "rog" or region == "dst" end
    return not group and (region == "classic" or region == "rog" or region == "dst")
end

return M
