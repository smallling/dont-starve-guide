-- The offline viewer and the Lua 5.1 verifier use this same controller.
-- Only the world sample and widgets are simulated. Planning and button callbacks
-- come straight from the mod, including search, history and recipe arithmetic.
local ui = require("widgets")
local planner = require("smallling_guide/planner")
local navigator = require("smallling_guide/navigator")
local new_guide = require("smallling_guide/guide")
local new_panel = require("smallling_guide/panel")
local catalog = require("smallling_guide/catalog")
local book = require("smallling_guide/blueprints")
local list = require("smallling_guide/checklist")
local scenes = require("scenarios")
local G = { require = require, BODYTEXTFONT = "font",
    TheSim = { GetScreenSize = function() return ui.width, ui.height end } }
local M = { scenes = scenes }
M.__index = M

local function snapshot(edition, step)
    local example = scenes[step]
    local single = edition == "ds"
    local state = { day = step <= 8 and 1 or 2, phase = "day", edition = edition, two_seasons = single,
        character = "wilson", stock = {}, nearby = example[4] or {},
        season = single and "summer" or "autumn", season_days = 12 }
    for key, value in pairs(example[3]) do state.stock[key] = value end
    for key, value in pairs(example[6] or {}) do state[key] = value end
    if state.cave then
        state.phase = nil
        if single then state.nightmare = nil
        elseif not state.nightmare then state.nightmare = "warn" end
    end
    return state
end

local function mount(self, lang)
    local nav = self.nav
    self.lang, nav.lang = lang, lang
    local goal = nav.goal
    if goal then goal.name = self.catalog.by_id[goal.id][lang] end
    self.update = new_guide("pinned", lang)
    self.root = ui.widget("Controls")
    local function command(id, value, draft) nav:act(id, value, draft) end
    local function send(id) return function(value) command(id, value) end end
    self.display = new_panel(G, self.root, lang, "F7", planner.pages, {
        active = function() return true end,
        command = command, choose = send("choose"), pick = send("pick"), step = send("step"),
        directory = send("directory"), fold = function()
            self.folded = not self.folded
            command("fold")
        end,
    })
end

function M.new(lang, edition, step)
    local example = assert(scenes[step])
    local s = snapshot(edition, step)
    local nav = navigator.new(lang)
    local self = setmetatable({ nav = nav, state = s, catalog = catalog.build(s) }, M)
    for i, page in ipairs(planner.pages) do
        if page.id == example[5] then nav:act("choose", i) end
    end
    if example[7] then
        local entry = self.catalog.by_id[example[7]]
        nav.goal = { id = entry.id, kind = entry.kind, name = entry[lang], amount = example[8] or 1 }
        nav:act("goal")
    end
    mount(self, lang)
    return self
end

local function adjustable(entry)
    return entry and entry.kind ~= "boss" and not book.structure(entry.id)
end

function M:change(key, value)
    assert(adjustable(self.catalog.by_id[key]))
    assert(type(value) == "number" and value % 1 == 0 and value >= 0 and value <= 9999)
    local stock = self.state.stock
    stock[key] = value > 0 and value or nil
    stock.light = not not (stock.torch or stock.lantern or stock.minerhat or stock.molehat)
end

function M:draw()
    local card
    if not self.folded then
        local title, urgent, id, hint, info = self.update(self.state, 0, true)
        card = self.nav:view(self.state, { title = title, urgent = urgent, id = id, hint = hint, card = info })
    end
    self.display(true, card)
    return card
end

local function push(out, ...)
    out[#out + 1] = table.concat({ ... }, "\t")
end

-- Tab-separated drawing instructions. User text is length-limited and cleaned
-- in the controller and is rendered exclusively as input.value or textContent.
function M:frame(card)
    local out = {}
    local root = self.root
    local pos = root:find("SurvivalGuide"):GetWorldPosition()
    root:walk(function(w)
        if not w.color then return end
        local p, c = w:GetWorldPosition(), w.color
        local width, height = w.width, w.height
        if w.message then width, height = w:GetRegionSize() end
        local action = ""
        if w.clickable then
            action = ((w.editor or w.name == "Guide_drag") and w.name or w.parent.name):sub(7)
        end
        local rgba = ("%02x%02x%02x%02x"):format(math.floor(c[1]*255), math.floor(c[2]*255),
            math.floor(c[3]*255), math.floor(c[4]*255))
        push(out, w.editor and "edit" or w.message and "text" or "box", p.x - pos.x + 190, pos.y - p.y,
            width * p.sx, height * p.sy, rgba, action, w.message or "")
    end)
    if card then
        for _, row in ipairs(card.rows) do
            local entry = self.catalog.by_id[row.key]
            if adjustable(entry) and row.have < row.need then
                local actual = list.have(self.state.stock, row.key)
                push(out, "need", row.key, entry.zh, actual, actual + row.need - row.have)
            end
        end
        local target = self.nav.mode == "goal" and self.nav.goal or self.nav.candidate
        if target and adjustable(self.catalog.by_id[target.id]) then
            local actual = list.have(self.state.stock, target.id)
            if actual < target.amount then
                push(out, "target", target.id, self.catalog.by_id[target.id].zh, actual, target.amount)
            end
        end
    end
    return table.concat(out, "\n")
end

function M:click(id, draft)
    local b = assert(self.root:find("Guide_" .. id), id)
    assert(b:visible() and b.click, id)
    if id == "submit" or (draft and id:match("^filter_")) then
        self.root:find("Guide_query"):SetString(catalog.clean(draft))
    end
    b.click()
end

function M.browser()
    local sim
    return function(command, a, b, c)
        local out = {}
        if command == "scenes" then
            for _, scene in ipairs(scenes) do push(out, scene[1], scene[2]) end
            return table.concat(out, "\n")
        elseif command == "new" then
            sim = M.new(a, b, c)
        elseif command == "language" then
            mount(sim, a)
        elseif command == "items" then
            for _, entry in ipairs(sim.catalog.all) do
                if adjustable(entry) then
                    push(out, entry.id, entry.zh, entry.en, list.have(sim.state.stock, entry.id))
                end
            end
            return table.concat(out, "\n")
        elseif command == "change" then
            sim:change(a, b)
        elseif command == "click" then
            sim:click(a, b)
        else
            error("Unknown replay command")
        end
        return sim:frame(sim:draw())
    end
end

return M
