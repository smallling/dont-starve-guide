-- One local, screen-limited query per open-panel sample. Retain no entity references.
local safe = require("smallling_guide/compat")
local encounters = require("smallling_guide/encounters")
local M = {}
local pickable = {
    sapling = true, sapling_moon = true, grass = true, reeds = true,
    berrybush = true, berrybush2 = true, berrybush_juicy = true, carrot_planted = true, flower_cave = true,
    flower_cave_double = true, flower_cave_triple = true,
}
local sources = {
    twigs = { { "twigs", "树枝", "Twigs" }, { "sapling", "小树苗", "Sapling" },
        { "sapling_moon", "月岛树苗", "Moon sapling" } },
    cutgrass = { { "cutgrass", "草", "Cut grass" }, { "grass", "草丛", "Grass tuft" } },
    flint = { { "flint", "燧石", "Flint" }, { "rock1", "巨石", "Boulder", "pickaxe" },
        { "rock2", "金矿石", "Gold boulder", "pickaxe" } },
    log = { { "log", "木头", "Log" }, { "evergreen", "常青树", "Evergreen", "axe" },
        { "evergreen_sparse", "常青树", "Evergreen", "axe" }, { "deciduoustree", "桦树", "Birchnut", "axe" } },
    rocks = { { "rocks", "石头", "Rocks" }, { "rock1", "巨石", "Boulder", "pickaxe" },
        { "rock2", "金矿石", "Gold boulder", "pickaxe" }, { "rock_flintless", "巨石", "Boulder", "pickaxe" } },
    goldnugget = { { "goldnugget", "金块", "Gold" }, { "rock2", "金矿石", "Gold boulder", "pickaxe" } },
    charcoal = { { "charcoal", "木炭", "Charcoal" } },
    ice = { { "ice", "冰", "Ice" }, { "rock_ice", "小冰川", "Glacier", "pickaxe" } },
    berries_juicy = { { "berries_juicy", "多汁浆果", "Juicy berries" },
        { "berrybush_juicy", "多汁浆果丛", "Juicy berry bush" } },
    berries = { { "berries", "浆果", "Berries" }, { "berrybush", "浆果丛", "Berry bush" },
        { "berrybush2", "浆果丛", "Berry bush" } },
    carrot = { { "carrot", "胡萝卜", "Carrot" }, { "carrot_planted", "胡萝卜", "Carrot" } },
    nitre = { { "nitre", "硝石", "Nitre" }, { "rock1", "巨石", "Boulder", "pickaxe" } },
    cutreeds = { { "cutreeds", "芦苇", "Reeds" }, { "reeds", "芦苇丛", "Reeds" } },
    lightbulb = { { "lightbulb", "荧光果", "Light bulb" }, { "flower_cave", "荧光花", "Light flower" },
        { "flower_cave_double", "荧光花", "Light flower" }, { "flower_cave_triple", "荧光花", "Light flower" } },
}
local watch = {
    "firepit", "campfire", "coldfire", "researchlab", "researchlab2", "cookpot", "icebox", "lightning_rod", "firesuppressor",
    "spiderden", "houndmound", "wasphive", "tallbirdnest", "mermhouse", "walrus_camp",
    "treasurechest", "meatrack", "birdcage", "beebox", "tent", "chiminea", "coldfirepit",
}
local known = {}
for _, boss in ipairs(encounters.entries) do known[boss[1]] = true end
for key in pairs(encounters.aliases) do known[key] = true end
-- Loose resources only. Do not point players to an enemy as if it were a drop.
local list = require("smallling_guide/checklist")
for _, key in ipairs({ "spidergland", "gears", "silk", "beefalowool", "pigskin", "ash", "boneshard", "honey",
    "seeds", "honeycomb", "houndstooth", "meat", "smallmeat", "bird_egg", "sand", "cutlichen", "cave_banana" }) do
    sources[key] = { { key, list.label(key, "zh"), list.label(key, "en") } }
end
for _, key in ipairs(watch) do known[key] = true end
for _, options in pairs(sources) do
    for _, source in ipairs(options) do known[source[1]] = true end
end

local function visible(item, player, can_see)
    if item == player or not known[item.prefab] or not item.Transform or not item:IsValid() then return false end
    if item:HasTag("INLIMBO") or item:HasTag("NOCLICK") or item:HasTag("stump")
        or item:HasTag("burnt") or item:HasTag("burning") or item:HasTag("barren")
        or item:HasTag("invisible") or item:HasTag("dead") then return false end
    if item.entity and item.entity.IsVisible and not item.entity:IsVisible() then return false end
    if pickable[item.prefab] then
        local comp = item.components and item.components.pickable
        if comp then
            if not comp:CanBePicked() then return false end
        elseif not item:HasTag("pickable") then return false end
    end
    return can_see(player, item)
end

local directions = {
    { "右", "right" }, { "右上", "upper right" }, { "上", "up" }, { "左上", "upper left" },
    { "左", "left" }, { "左下", "lower left" }, { "下", "down" }, { "右下", "lower right" },
}
local function direction(dx, dy)
    if dx == 0 and dy == 0 then return end
    return math.floor(math.atan2(dy, dx) * 4 / math.pi + 0.5) % 8 + 1
end

function M.scan(G, player)
    local sim, can_see = G.TheSim, rawget(G, "CanEntitySeeTarget")
    if not (sim and sim.FindEntities and sim.GetScreenPos and sim.GetScreenSize and can_see
        and player and player.Transform) then return end
    local x, y, z = safe.read(player.Transform, "GetWorldPosition")
    if not (safe.number(x) and safe.number(y) and safe.number(z)) then return end
    local px, py = safe.read(sim, "GetScreenPos", x, y, z)
    local w, h = safe.read(sim, "GetScreenSize")
    if not (safe.number(px) and safe.number(py) and safe.number(w) and safe.number(h) and w > 0 and h > 0) then return end
    local map = {}
    local radius = 20
    local found = safe.read(sim, "FindEntities", x, y, z, radius, nil, { "INLIMBO", "NOCLICK", "FX" })
    if type(found) ~= "table" then return end
    for _, item in ipairs(found) do
        if type(item) == "table" and known[item.prefab] and safe.call("visibility", visible, item, player, can_see) then
            local tx, ty, tz = safe.read(item.Transform, "GetWorldPosition")
            local sx, sy
            if safe.number(tx) and safe.number(ty) and safe.number(tz) then
                sx, sy = safe.read(sim, "GetScreenPos", tx, ty, tz)
            end
            if safe.number(sx) and safe.number(sy) and sx >= 0 and sx <= w and sy >= 0 and sy <= h then
                local dist = math.sqrt((tx - x)^2 + (tz - z)^2)
                local key = encounters.aliases[item.prefab] or item.prefab
                local prev = map[key]
                if dist <= radius and (not prev or dist < prev.distance) then
                    map[key] = { distance = dist, dir = direction(sx - px, sy - py) }
                end
            end
        end
    end
    return map
end

function M.label(item, name, lang)
    local en = lang == "en"
    local dir = directions[item.dir]
    if item.distance < 1 or not dir then return name .. (en and " nearby" or "就在身边") end
    local tiles = math.max(1, math.floor(item.distance / 4 + 0.5))
    if en then
        return name .. " · " .. dir[2] .. " ~" .. tiles .. (tiles == 1 and " tile" or " tiles")
    end
    return name .. " · " .. dir[1] .. "方约 " .. tiles .. " 格地皮"
end

function M.locate(map, target, lang, stock)
    if not map then return end
    local closest, label
    for _, option in ipairs(sources[target] or {}) do
        local hit = map[option[1]]
        if hit and (not option[4] or stock[option[4]]) and (not closest or hit.distance < closest.distance) then
            closest, label = hit, option[lang == "en" and 3 or 2]
        end
    end
    if closest then return M.label(closest, label, lang) end
end

return M
