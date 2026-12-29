-- Normalize the two inventory APIs without opening containers or changing items.
local materials = { "twigs", "flint", "cutgrass", "log", "rocks", "goldnugget" }
local axes = { "axe", "goldenaxe", "lucy", "multitool_axe_pickaxe", "moonglassaxe", "obsidianaxe" }
local picks = { "pickaxe", "goldenpickaxe", "multitool_axe_pickaxe", "pickaxe_lunarplant" }
local lights = { "torch", "lantern", "minerhat", "lighter", "molehat" }
local packs = { "backpack", "piggyback", "krampus_sack", "icepack", "spicepack" }

local function owns_any(inv, equipped, names)
    for _, name in ipairs(names) do
        if equipped[name] or inv:Has(name, 1) then return true end
    end
    return false
end

local function build_info(stock, builder, G)
    if not builder then return end
    if builder.IsBuildBuffered then
        stock.lab_buffered = builder:IsBuildBuffered("researchlab")
        stock.fire_buffered = builder:IsBuildBuffered("campfire")
    end
    local tech = builder.GetTechTrees and builder:GetTechTrees() or builder.accessible_tech_trees
    stock.science = tech and (tech.SCIENCE or 0) >= 1
    stock.knows_pack = builder.KnowsRecipe and builder:KnowsRecipe("backpack")

    -- Use the edition's own rounding rule for crafting discounts.
    local mod = builder.IngredientMod and builder:IngredientMod() or builder.ingredientmod
    local round = rawget(G, "RoundBiasedUp") or rawget(G, "RoundUp")
    if type(mod) == "number" and mod > 0 and mod ~= 1 and round then
        stock.cost = {}
        for n = 1, 4 do stock.cost[n] = math.max(1, round(n * mod)) end
    end
end

return function(source, G, phase)
    local inv = source and source.inventory
    if not inv or not inv.Has then return end
    local stock = {}
    for _, name in ipairs(materials) do
        -- Two arguments include backpack stacks and the cursor, never nearby chests.
        local _, count = inv:Has(name, 1)
        if type(count) ~= "number" or count < 0 or count % 1 ~= 0 then return end
        stock[name] = count
    end
    local equipped = {}
    if inv.GetEquippedItem and G.EQUIPSLOTS then
        for _, slot in ipairs({ "HANDS", "BODY", "HEAD" }) do
            local key = G.EQUIPSLOTS[slot]
            local item = key and inv:GetEquippedItem(key)
            if item and item.prefab then equipped[item.prefab] = true end
        end
    end
    if phase == "day" then
        stock.axe = owns_any(inv, equipped, axes)
        stock.pickaxe = owns_any(inv, equipped, picks)
        stock.backpack = owns_any(inv, equipped, packs)
    else
        stock.light = owns_any(inv, equipped, lights)
    end
    build_info(stock, source.builder, G)
    return stock
end
