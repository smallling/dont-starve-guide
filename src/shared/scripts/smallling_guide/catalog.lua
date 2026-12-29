-- A read-only handbook built from the same recipes, meals and encounters as the cards.
local book = require("smallling_guide/blueprints")
local craft = require("smallling_guide/craft")
local cookbook = require("smallling_guide/cookbook")
local kitchen = require("smallling_guide/kitchen")
local encounters = require("smallling_guide/encounters")
local field = require("smallling_guide/field")
local list = require("smallling_guide/checklist")
local ref = require("smallling_guide/reference")
local safe = require("smallling_guide/compat")
local M = {}

M.categories = {
    { "all", "全部", "All" }, { "craft", "制作", "Craft" }, { "material", "材料", "Gather" },
    { "food", "料理", "Meals" }, { "boss", "首领", "Bosses" },
}
M.size = 8
local featured = { "researchlab2", "cookpot", "heatrock", "backpack", "icebox", "winterhat", "lantern", "armorwood" }
local function normalize(text)
    return (text:lower():gsub("[%s_%-]+", ""))
end

local function new_entry(id, kind, zh, en)
    local names = { normalize(zh), normalize(en), normalize(id) }
    for word in (ref.aliases[id] or ""):gmatch("%S+") do names[#names + 1] = normalize(word) end
    return { id = id, kind = kind, zh = zh, en = en, names = names, uses = {}, parts = {} }
end

local function add_topics(index, state)
    for _, topic in ipairs(ref.topics) do
        local keywords, products, benefits = unpack(topic)
        local labels = {}
        for word in keywords:gmatch("%S+") do labels[#labels + 1] = normalize(word) end
        local function tag(entry)
            if not entry then return end
            entry.topics = entry.topics or {}
            entry.topics[#entry.topics + 1] = labels
        end
        if benefits ~= "heal" or state.character ~= "wanda" then
            for key in products:gmatch("%S+") do tag(index.by_id[key]) end
            if benefits and (benefits ~= "heal" or state.character ~= "wormwood") then
                for benefit in benefits:gmatch("%S+") do
                    for _, entry in ipairs(index.all) do if entry.benefit == benefit then tag(entry) end end
                end
            end
        end
    end
end

local function build(state)
    local index = { all = {}, by_id = {} }
    local function add(id, kind, zh, en)
        local old = index.by_id[id]
        if old then return old end
        local entry = new_entry(id, kind, zh or book.label(id, "zh"), en or book.label(id, "en"))
        index.by_id[id] = entry
        index.all[#index.all + 1] = entry
        return entry
    end
    local function connect(product, key)
        local part = add(key, "material")
        for _, parent in ipairs(part.uses) do if parent == product.id then return end end
        part.uses[#part.uses + 1] = product.id
        product.parts[#product.parts + 1] = key
    end
    -- Register every craft first so a sub-recipe always has the right type.
    for _, id in ipairs(featured) do if book.available(state, id) then add(id, "craft") end end
    for _, id in ipairs(book.ids) do if book.available(state, id) then add(id, "craft") end end
    for i = 1, #index.all do
        local product = index.all[i]
        for _, part in ipairs(book.ingredients(state, product.id) or {}) do connect(product, part[1]) end
    end
    for _, recipe in ipairs(cookbook.menu(state)) do
        local product = add(recipe.id, "food", recipe.zh, recipe.en)
        product.benefit = recipe.use
        for _, pattern in ipairs(recipe.patterns) do
            for _, group in ipairs(pattern) do
                for _, key in ipairs(cookbook.options(group, state.edition == "dst")) do connect(product, key) end
            end
        end
    end
    for _, boss in ipairs(encounters.entries) do
        if encounters.available(state, boss) then
            local entry = add(boss[1], "boss", boss[2], boss[3])
            entry.boss = boss
        end
    end
    add_topics(index, state)
    return index
end

-- The built-in book has no player or inventory references. Only cache those
-- immutable editions. A live recipe provider always gets a fresh index.
local defaults = {}
function M.build(state)
    if state.stock.recipe then return build(state) end
    local role = state.character
    local diet = (role == "wurt" or role == "wathgrithr" or role == "wanda" or role == "wormwood") and role or "all"
    local key = safe.region(state) .. "/" .. diet
    if not defaults[key] then defaults[key] = build(state) end
    return defaults[key]
end

-- Drop incomplete UTF-8 tails, controls and pasted newlines. Never execute a
-- user's query as a Lua pattern. IDs can be typed with spaces or underscores.
function M.clean(text)
    if type(text) ~= "string" then return "" end
    local out = {}
    for c in text:sub(1, 128):gmatch("[^\128-\191][\128-\191]*") do
        local b = c:byte()
        local n = b < 128 and 1 or b < 224 and 2 or b < 240 and 3 or 4
        local second = c:byte(2) or 0
        -- Reject overlong sequences, UTF-16 surrogates and values past U+10FFFF.
        if b >= 32 and (b < 127 or (b >= 194 and b <= 244)) and #c == n
            and not (b == 224 and second < 160 or b == 237 and second > 159
                or b == 240 and second < 144 or b == 244 and second > 143) then
            out[#out + 1] = c
        end
        if #out == 24 then break end
    end
    return table.concat(out)
end

function M.find(index, query, category)
    local q = normalize(M.clean(query))
    local groups, result = { {}, {}, {}, {} }, {}
    for _, entry in ipairs(index.all) do
        if not category or category == "all" or category == entry.kind then
            local rank = 5
            if q == "" then
                rank = 1
            else
                for _, name in ipairs(entry.names) do
                    local at = name:find(q, 1, true)
                    if at then rank = math.min(rank, name == q and 1 or at == 1 and 2 or 3) end
                end
            end
            if rank == 5 and #q >= 3 and entry.topics then
                for _, words in ipairs(entry.topics) do
                    for _, word in ipairs(words) do
                        if word:find(q, 1, true) then rank = 4; break end
                    end
                    if rank == 4 then break end
                end
            end
            if rank <= 4 then groups[rank][#groups[rank] + 1] = entry end
        end
    end
    for _, group in ipairs(groups) do
        for _, entry in ipairs(group) do result[#result + 1] = entry end
    end
    return result
end

function M.results(index, lang, query, category, page)
    local en = lang == "en"
    local found = M.find(index, query, category)
    local total = math.max(1, math.ceil(#found / M.size))
    page = math.min(math.max(page, 1), total)
    local card = { title = (en and "Search · " or "搜索 · ") .. #found, choices = {}, rows = {}, hint = "",
        query = query, category = category, index = page, total = total }
    local first = (page - 1) * M.size + 1
    for i = first, math.min(first + M.size - 1, #found) do
        local entry = found[i]
        card.choices[#card.choices + 1] = { ref = entry.id, label = entry[lang] }
    end
    if #found == 0 then
        card.hint = en and "No matches. Try All, a shorter name or an item ID."
            or "没找到。切换到「全部」，或试试短名称、英文名和物品代码。"
    end
    return card
end

local function links(index, lang, pages, keys, title)
    for i = 1, #keys, 10 do
        local card = { title = title, choices = {}, rows = {}, hint = "" }
        for j = i, math.min(#keys, i + 9) do
            local item = index.by_id[keys[j]]
            card.choices[#card.choices + 1] = { label = item[lang], ref = item.id }
        end
        pages[#pages + 1] = card
    end
end

function M.details(state, index, entry, lang)
    local en, key = lang == "en", entry.id
    local title = entry[lang]
    local card
    if entry.kind == "boss" then
        return { field.combat_kit(state, lang, entry.boss) }
    elseif entry.kind == "craft" then
        card = craft.card(state, lang, key)
        local use = ref.uses[key]
        if use and not card.ready and #card.rows > 0 then
            card.hint = use[en and 2 or 1]
            card.footer = en and "Track for the full plan." or "点「追踪」看原料总数和制作顺序。"
        end
    elseif entry.kind == "food" then
        for i, recipe in ipairs(cookbook.menu(state)) do
            if recipe.id == key then card = kitchen(state, lang, i + 1); break end
        end
    else
        card = { title = title, rows = {}, hint = craft.source(key, lang)
            or (en and "Check this ingredient in the current world." or "请在当前世界确认此材料的来源。") }
        list.add(card, en and "On hand" or "随身持有", list.have(state.stock, key), 1, key)
        if #entry.uses > 0 then
            local first = index.by_id[entry.uses[1]][lang]
            card.note = en and ("Used for " .. first .. " · Turn for all uses") or ("可做" .. first .. "，翻页查看用途。")
        end
    end
    if not card then return {} end
    local pages = { card }
    if entry.kind == "food" then
        -- Show only the four portions actually selected for this inventory.
        local keys = {}
        for _, row in ipairs(card.rows) do keys[#keys + 1] = row.key end
        links(index, lang, pages, keys, en and "Find ingredients" or "查食材来源")
    else
        links(index, lang, pages, entry.parts, en and "Find ingredients" or "查材料来源")
    end
    links(index, lang, pages, entry.uses, en and "Used in" or "可以用来做")
    return pages
end

return M
