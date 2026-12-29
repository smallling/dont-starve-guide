-- Normalize the two inventory APIs without opening containers or changing items.
local materials = { "twigs", "flint", "cutgrass", "log", "rocks", "goldnugget" }
local axes = { "axe", "goldenaxe", "lucy", "multitool_axe_pickaxe", "moonglassaxe", "obsidianaxe" }
local picks = { "pickaxe", "goldenpickaxe", "multitool_axe_pickaxe", "pickaxe_lunarplant" }
local lights = { "torch", "lantern", "minerhat", "lighter", "molehat" }
local packs = { "backpack", "piggyback", "krampus_sack", "icepack", "spicepack" }

local safe = require("smallling_guide/compat")

local function build_info(stock, builder, G)
    if not builder then return end
    if builder.IsBuildBuffered then
        stock.buffered = function(id) return safe.read(builder, "IsBuildBuffered", id) == true end
        stock.lab_buffered = stock.buffered("researchlab")
        stock.fire_buffered = stock.buffered("campfire")
    end
    local tech = safe.read(builder, "GetTechTrees") or builder.accessible_tech_trees
    stock.tech = type(tech) == "table" and safe.amount(tech.SCIENCE) and tech.SCIENCE or 0
    stock.science = stock.tech >= 1
    if builder.KnowsRecipe then
        stock.knows = function(id) return safe.read(builder, "KnowsRecipe", id) == true end
        stock.knows_pack = stock.knows("backpack")
    end
    -- Match native rounding even for custom ingredient amounts. Food is not crafting.
    local mod = safe.read(builder, "IngredientMod") or builder.ingredientmod
    local round = rawget(G, "RoundBiasedUp") or rawget(G, "RoundUp")
    if safe.number(mod) and mod > 0 and mod ~= 1 and round then
        stock.cost = setmetatable({}, { __index = function(t, amount)
            local n = safe.call("craft discount", round, amount * mod)
            t[amount] = safe.amount(n) and math.max(1, n) or amount
            return t[amount]
        end })
    end
end

return function(source, G, phase, expanded)
    local inv = source and source.inventory
    if not inv or not inv.Has then return end
    local stock, cache, equipped = {}, {}, {}
    local function count(id)
        if cache[id] == nil then
            -- Never pass checkallcontainers. Only count carried stacks, bag and cursor.
            local _, n = safe.read(inv, "Has", id, 1)
            if not safe.amount(n) then
                stock.incomplete = true
                n = 0
            end
            cache[id] = n
        end
        return cache[id]
    end
    for _, name in ipairs(materials) do stock[name] = count(name) end
    if stock.incomplete then return end
    if inv.GetEquippedItem and G.EQUIPSLOTS then
        local seen = {}
        for _, slot in ipairs({ "HANDS", "BODY", "HEAD", "BACK" }) do
            local key = G.EQUIPSLOTS[slot]
            local item = key and safe.read(inv, "GetEquippedItem", key)
            if item and item.prefab and not seen[item] then
                equipped[item.prefab] = (equipped[item.prefab] or 0) + 1
                seen[item] = true
            end
        end
    end
    local function owns(id) return equipped[id] ~= nil or count(id) > 0 end
    stock.present = function(id) return count(id) + (equipped[id] or 0) end
    local function any(ids)
        for _, id in ipairs(ids) do if owns(id) then return true end end
        return false
    end
    if phase == "day" or expanded then
        stock.axe, stock.pickaxe, stock.backpack = any(axes), any(picks), any(packs)
    end
    if phase ~= "day" or expanded then stock.light = any(lights) end
    if stock.incomplete then return end
    stock.count, stock.owns = count, owns

    -- Avoid stale recipes after a world change or live changes by another mod.
    local get = rawget(G, "GetValidRecipe") or rawget(G, "GetRecipe")
    if get then
        local recipes = {}
        stock.recipe = function(id)
            if recipes[id] == nil then
                local data = safe.call("recipe", get, id)
                recipes[id] = type(data) == "table" and data or false
            end
            return recipes[id] or nil
        end
    end
    build_info(stock, source.builder, G)
    return stock
end
