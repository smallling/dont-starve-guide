-- Minimal shared subset of the two games' widget APIs. Sizes are synthetic HUD
-- units for geometry assertions; this is not a replacement for testing the game fonts.
local M = { width = 1280, height = 720, scale = 1 }
local methods = {}
local function widget(name)
    local w = setmetatable({ name = name, children = {}, x = 0, y = 0, sx = 1, sy = 1,
        shown = true, inst = {} }, { __index = methods })
    function w.inst:DoPeriodicTask(interval, fn, delay)
        assert(interval == 1 and delay == 1 and not self.tick)
        self.tick = fn
    end
    return w
end

function methods:AddChild(w)
    w.parent = self
    self.children[#self.children + 1] = w
    return w
end
function methods:SetScale(x, y) self.sx, self.sy = x, y or x end
function methods:SetPosition(x, y) self.x, self.y = x, y end
function methods:GetWorldPosition()
    if not self.parent then
        return { x = M.width / 2, y = M.height, sx = M.scale, sy = M.scale }
    end
    local p = self.parent:GetWorldPosition()
    return { x = p.x + self.x * p.sx, y = p.y + self.y * p.sy, sx = self.sx * p.sx, sy = self.sy * p.sy }
end
function methods:SetHAnchor() end
function methods:SetVAnchor() end
function methods:SetScaleMode() end
function methods:SetClickable(b) self.clickable = b end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetString(s) assert(type(s) == "string"); self.message = s end
function methods:SetColour(...) self.color = { ... } end
function methods:SetTint(...) self.color = { ... } end
function methods:SetSize(w, h) assert(w > 0 and h > 0); self.width, self.height = w, h end
function methods:GetRegionSize()
    if self.editor then return self.width, self.height end
    local width = 0
    for ch in self.message:gmatch("[^\128-\191][\128-\191]*") do
        width = width + self.fontsize * (#ch == 1 and 0.56 or 1)
    end
    return width, self.fontsize
end
function methods:SetOnClick(fn) self.click = fn end
function methods:StartUpdating() self.running = true end
function methods:StopUpdating() self.running = false end
function methods:visible()
    return self.shown and (not self.parent or self.parent:visible())
end
function methods:find(name)
    if self.name == name then return self end
    for _, w in ipairs(self.children) do
        local hit = w:find(name)
        if hit then return hit end
    end
end
function methods:walk(fn)
    if not self.shown then return end
    fn(self)
    for _, w in ipairs(self.children) do w:walk(fn) end
end
function methods:content()
    local out = {}
    self:walk(function(w) if w.message then out[#out + 1] = w.message end end)
    return table.concat(out, "|")
end
function methods:layout()
    local labels, buttons = {}, {}
    local panel = self:find("GuidePanel")
    local background = panel and panel:visible() and panel.children[1]
    local bounds
    if background then
        local p = background:GetWorldPosition()
        bounds = { x = p.x, y = p.y, dx = p.sx * background.width / 2, dy = p.sy * background.height / 2 }
    end
    self:walk(function(w)
        local p = w:GetWorldPosition()
        local width, height = w.width, w.height
        if w.message then width, height = w:GetRegionSize() end
        if width then
            local dx, dy = width * p.sx / 2, height * p.sy / 2
            assert(p.x >= dx and p.x + dx <= M.width and p.y >= dy and p.y + dy <= M.height,
                "panel outside screen: " .. (w.message or w.name))
            if bounds then
                assert(math.abs(p.x - bounds.x) + dx <= bounds.dx + 0.01
                    and math.abs(p.y - bounds.y) + dy <= bounds.dy + 0.01,
                    "outside panel: " .. (w.message or w.name))
            end
            if w.clickable then
                for _, prev in ipairs(buttons) do
                    assert(math.abs(prev.x - p.x) >= dx + prev.dx - 0.01 or math.abs(prev.y - p.y) >= dy + prev.dy - 0.01,
                        "overlapping controls: " .. prev.name .. " / " .. w.parent.name)
                end
                buttons[#buttons + 1] = { x = p.x, y = p.y, dx = dx, dy = dy, name = w.parent.name }
            end
            if w.message and (not w.editor or w.message ~= "") then
                assert(w.editor or not w.clickable)
                for _, prev in ipairs(labels) do
                    assert(math.abs(prev.x - p.x) >= dx + prev.dx - 0.01 or math.abs(prev.y - p.y) >= dy + prev.dy - 0.01,
                        "overlapping text: " .. prev.message .. " / " .. w.message)
                end
                labels[#labels + 1] = { x = p.x, y = p.y, dx = dx, dy = dy, message = w.message }
            end
        end
    end)
end

M.widget = widget
local loaders = {}
loaders.widget = function() return widget end
loaders.button = function()
    return function() return widget("Button") end
end
loaders.image = function()
    return function(atlas, texture)
        assert(atlas == "images/global.xml" and texture == "square.tex")
        return widget("Image")
    end
end
loaders.text = function()
    return function(font, size, str)
        assert(font and type(size) == "number")
        local w = widget("Text")
        w.fontsize, w.message = size, str
        return w
    end
end

loaders.textedit = function()
    return function(font, size, str)
        local w = loaders.text()(font, size, str)
        w.editor, w.editing = true, false
        function w:SetEditing(on) self.editing = on end
        function w:GetString() return self.message end
        function w:SetTextLengthLimit(n) self.limit = n end
        function w:SetRegionSize(width, height) self:SetSize(width, height) end
        function w:OnProcess()
            self:SetEditing(false)
            self.OnTextEntered(self:GetString())
        end
        return w
    end
end

for name, loader in pairs(loaders) do package.preload["widgets/" .. name] = loader end
return M
