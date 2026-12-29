package.path = "src/shared/scripts/?.lua;" .. package.path
local nearby = require("smallling_guide/nearby")
local passed = 0
local function check(ok)
    assert(ok)
    passed = passed + 1
end
local objects, calls, turn = {}, 0, false
local sim = {}
function sim:GetScreenSize() return 320, 240 end
function sim:GetScreenPos(x, _, z)
    if turn then x, z = -z, x end
    return 160 + x * 10, 120 + z * 10
end
function sim:FindEntities(x, _, z, radius, _, excluded)
    assert(x == 0 and z == 0 and radius == 20 and excluded[1] == "INLIMBO")
    calls = calls + 1
    return objects
end
local function item(name, x, z, tags)
    local obj = { prefab = name, Transform = {}, entity = {}, components = {} }
    function obj.Transform:GetWorldPosition() return x, 0, z end
    function obj.entity:IsVisible() return not obj.hidden end
    function obj:IsValid() return not self.gone end
    function obj:HasTag(tag) return tags and tags[tag] end
    objects[#objects + 1] = obj
    return obj
end
local player = item("wilson", 0, 0)
local G = { TheSim = sim, CanEntitySeeTarget = function(who, what)
    assert(who == player)
    return not what.dark
end }
item("flint", 8, 0)
item("flint", 4, 0)
item("flint", -1, 0, { INLIMBO = true })
item("flint", -1, 0).dark = true
item("flint", -1, 0).hidden = true
item("flint", -1, 0).gone = true
item("flint", -1, 0, { NOCLICK = true })
item("rocks", -2, -2)
item("goldnugget", 19, 0) -- outside the displayed area
item("rock2", -8, 8)
item("grass", 1, 0) -- no pickable tag on client
item("sapling", 3, -3, { pickable = true })
item("evergreen", 2, 0, { stump = true })
item("evergreen", 4, 0, { burning = true })
item("evergreen", 0, -10)
item("berrybush", 5, 0).components.pickable = { CanBePicked = function() return false end }
item("reeds", 5, 0).components.pickable = { CanBePicked = function() return true end }
item("firepit", 0, 0)
item("chest", 0, 1)
item("deerclops", 4, 4)
local map = assert(nearby.scan(G, player))
check(calls == 1 and not map.chest and not map.goldnugget)
check(map.flint.distance == 4 and map.evergreen.distance == 10)
check(not map.grass and not map.berrybush and map.reeds)
check(map.deerclops and map.firepit and map.sapling)
check(nearby.locate(map, "flint", "zh", {}) == "燧石 · 右方约 1 格地皮")
check(nearby.locate(map, "rocks", "en", {}) == "Rocks · lower left ~1 tile")
check(nearby.locate(map, "twigs", "en", {}) == "Sapling · lower right ~1 tile")
check(not nearby.locate(map, "goldnugget", "zh", {}))
check(nearby.locate(map, "goldnugget", "zh", { pickaxe = true }) == "金矿石 · 左上方约 3 格地皮")
check(not nearby.locate(map, "log", "en", {}))
check(nearby.locate(map, "log", "en", { axe = true }) == "Evergreen · down ~3 tiles")
check(nearby.label(map.firepit, "火坑", "zh") == "火坑就在身边")
turn = true
check(nearby.locate(nearby.scan(G, player), "flint", "zh", {}) == "燧石 · 上方约 1 格地皮")
check(not nearby.scan({}, player) and not nearby.scan(G, nil))
check(not nearby.scan({ TheSim = sim }, player))
check(calls == 2 and not nearby.locate(nil, "flint", "en", {}))
print(("Nearby: %d visibility, distance and direction checks passed"):format(passed))
