-- One navigator per HUD. Only identifiers, counts and text survive a refresh.
-- Never retain a game entity, inventory function or recipe object here.
local safe = require("smallling_guide/compat")
local planner = require("smallling_guide/planner")
local journey = require("smallling_guide/journey")
local catalog = require("smallling_guide/catalog")
local goals = require("smallling_guide/goal")
local book = require("smallling_guide/blueprints")
local M = {}
M.__index = M

function M.new(lang)
    return setmetatable({ lang = lang, mode = "main", page = 1, index = 1,
        search_page = 1, category = "all", query = "", history = {} }, M)
end

local function switch(self, mode, index)
    self.mode, self.index, self.section = mode, index or 1, nil
    if mode ~= "search" and mode ~= "detail" then
        self.cache, self.history, self.detail = nil, {}, nil
    end
end

local function search(self)
    switch(self, "search", self.search_page)
    self.history, self.cache, self.detail = {}, nil, nil
end

local function handbook(self, state)
    local region = safe.region(state)
    if not self.cache or region ~= self.region or self.survivor ~= state.character then
        self.cache = catalog.build(state)
        self.region, self.survivor = region, state.character
    end
    return self.cache
end

local function take(pages, index)
    local card = pages[index] or pages[1]
    card.index, card.total = pages[index] and index or 1, #pages
    return card
end

local function special(self, state, auto)
    local lang, mode = self.lang, self.mode
    if mode == "route" then
        return journey.overview(state, lang, planner.view(state, lang, 1, 1, auto))
    elseif mode == "stage" then
        local card = journey.inspect(state, lang, self.index)
        card.index, card.total = self.index, 5
        return card
    elseif mode == "goal" then
        local goal = self.goal
        local card = take(goals.cards(state, lang, goal), self.index)
        card.goal_label, card.quantity = goal.name, goal.amount
        card.limit = goals.limit(goal)
        return card
    end
    local db = handbook(self, state)
    if mode == "detail" then
        local entry = db.by_id[self.detail]
        if entry then
            local pages = catalog.details(state, db, entry, lang)
            if #pages > 0 then return take(pages, self.index), entry end
        end
        switch(self, "search", self.search_page)
        self.history, self.detail = {}, nil
    end
    return catalog.results(db, lang, self.query, self.category, self.index)
end

local function trackable(self, state, card, entry)
    if self.mode == "goal" or self.section then return end
    if entry then
        if entry.kind == "boss" then return end
        return { id = entry.id, kind = entry.kind, amount = 1, name = entry[self.lang] }
    end
    local key = card.id
    if not key then return end
    if book.available(state, key) then
        return { id = key, kind = "craft", amount = card.amount or 1, name = book.label(key, self.lang) }
    elseif self.mode == "main" and planner.pages[self.page].id == "kitchen" then
        return { id = key, kind = "food", amount = 1, name = card.dish }
    end
end

function M:view(state, auto)
    self.last, self.candidate = nil, nil
    if not state.stock or state.stock.incomplete then return planner.view(state, self.lang, 1, 1, auto) end
    if journey.established(state) then self.established = true end
    state.established = self.established
    local card, entry
    if self.mode == "main" then
        card = planner.view(state, self.lang, self.page, self.index, auto)
        if not state.stock.incomplete then
            self.index = card.index
            if self.section and card.total > 1 then
                card = planner.directory(state, self.lang, card, self.section)
                self.section = card.index
            else
                self.section = nil
            end
        end
    else
        card, entry = special(self, state, auto)
        card.page, card.day = 0, state.day or "?"
        card.index, card.total = card.index or 1, card.total or 1
        planner.decorate(state, self.lang, auto, card)
        if not state.stock.incomplete then
            self.index = card.index
            if self.mode == "search" then self.search_page = card.index end
        end
    end
    if state.stock.incomplete then return planner.view(state, self.lang, 1, 1, auto) end
    self.candidate = trackable(self, state, card, entry)
    card.mode, card.tracked, card.can_track = self.mode, self.goal ~= nil, self.candidate ~= nil
    self.last = card
    return card
end

local function pick(self, choice, slot)
    if not choice then return end
    if self.section then
        switch(self, "main", (self.section - 1) * planner.page_size + slot)
    elseif choice.stage then
        switch(self, "stage", choice.stage)
    elseif choice.mark then
        self.established = not self.established
    elseif choice.ref then
        if self.mode == "detail" then
            if #self.history >= 16 then table.remove(self.history, self.history[1].goal_page and 2 or 1) end
            self.history[#self.history + 1] = { id = self.detail, index = self.index }
        end
        self.detail = choice.ref
        switch(self, "detail")
    end
end

function M:act(action, value, draft)
    local card = self.last
    if action == "fold" then
        self.section, self.cache, self.last = nil, nil, nil
    elseif action == "choose" and planner.pages[value] then
        self.page = value
        switch(self, "main")
    elseif action == "route" then
        switch(self, "route")
    elseif action == "search" then
        local prev = self.mode == "detail" and table.remove(self.history)
        if prev and prev.goal_page and self.goal then
            switch(self, "goal", prev.goal_page)
        elseif prev then
            self.detail = prev.id
            switch(self, "detail", prev.index)
        else
            search(self)
        end
    elseif action == "ingredient" and card and self.mode == "goal" then
        local row = card.rows[value]
        if row and row.key then
            self.history = { { goal_page = self.index } }
            self.detail = row.key
            switch(self, "detail")
        end
    elseif action == "goal" and self.goal then
        switch(self, "goal")
    elseif action == "goal" or action == "track" then
        if action == "track" and self.candidate and card then
            if not self.goal or self.goal.id ~= self.candidate.id or self.goal.kind ~= self.candidate.kind then
                self.goal = self.candidate
            end
            switch(self, "goal")
        else
            self.query, self.category, self.search_page = "", "all", 1
            search(self)
        end
    elseif action == "cancel" and self.mode == "goal" then
        self.goal, self.page = nil, 1
        switch(self, "main")
    elseif (action == "plus" or action == "minus") and self.mode == "goal" then
        local n = self.goal.amount + (action == "plus" and 1 or -1)
        self.goal.amount, self.index = math.min(goals.limit(self.goal), math.max(1, n)), 1
    elseif action == "query" and self.mode == "search" then
        self.query, self.index, self.cache = catalog.clean(value), 1, nil
    elseif action == "filter" and self.mode == "search" then
        if draft then self.query = catalog.clean(draft) end
        for _, category in ipairs(catalog.categories) do
            if category[1] == value then self.category, self.index = value, 1 end
        end
    elseif card and action == "step" and (value == 1 or value == -1) then
        local index = (card.index - 1 + value) % card.total + 1
        if self.section then self.section = index else self.index = index end
    elseif card and action == "directory" and self.mode == "main" then
        if self.section then self.section = nil
        elseif card.total > 1 then self.section = math.ceil(self.index / planner.page_size) end
    elseif card and action == "pick" and card.choices then
        pick(self, card.choices[value], value)
    end
end

return M
