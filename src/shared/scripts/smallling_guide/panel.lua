-- The game supplies all widgets and a tintable square. All coordinates are HUD units.
local W, H, TRACK = 380, 388, 100
local safe = require("smallling_guide/compat")
local palette = {
    body = { 0.055, 0.105, 0.112, 0.96 }, header = { 0.105, 0.215, 0.218, 1 },
    tab = { 0.135, 0.235, 0.235, 1 }, hover = { 0.22, 0.37, 0.36, 1 },
    track = { 0.20, 0.30, 0.30, 1 }, ready = { 0.45, 0.85, 0.65, 1 },
    gold = { 1, 0.81, 0.47, 1 }, text = { 0.99, 0.975, 0.88, 1 },
    muted = { 0.75, 0.85, 0.81, 1 }, danger = { 1, 0.57, 0.43, 1 },
}

local function clamp(x) return math.max(0, math.min(1, x)) end

-- Wrap by words and whole UTF-8 characters. Text widgets measure the final font below.
local function lines(str)
    local out, line, units = {}, "", 0
    for word in str:gmatch("%S+%s*") do
        local english = not word:find("[\128-\255]")
        if english and units > 0 and units + #word > 37 and #out < 2 then
            out[#out + 1], line, units = line:gsub("%s+$", ""), "", 0
        end
        for ch in word:gmatch("[^\128-\191][\128-\191]*") do
            local n = #ch > 1 and 2 or 1
            if units + n > 37 and #out < 2 and not ch:find("%s") and not ("，。！？、"):find(ch, 1, true) then
                out[#out + 1], line, units = line:gsub("%s+$", ""), "", 0
            end
            line, units = line .. ch, units + n
        end
    end
    if line ~= "" then out[#out + 1] = line:gsub("%s+$", "") end
    return out
end

local function fit(text, value, width, colour)
    if text._guide_value ~= value then
        text._guide_value = value
        text:SetScale(1, 1, 1)
        text:SetString(value)
        local measured = text:GetRegionSize()
        if measured and measured > width then
            local s = width / measured
            text:SetScale(s, s, 1)
        end
    end
    text:SetColour(unpack(colour or palette.text))
end

return function(G, controls, lang, key, pages, actions)
    local en = lang == "en"
    local Widget, Image = G.require("widgets/widget"), G.require("widgets/image")
    local Text, Button = G.require("widgets/text"), G.require("widgets/button")
    local anchor = (controls.top_root or controls):AddChild(Widget("GuideAnchor"))
    -- Never expose a partially built panel if a custom widget fails during init.
    anchor:Hide()
    if not controls.top_root then
        anchor:SetHAnchor(G.ANCHOR_MIDDLE)
        anchor:SetVAnchor(G.ANCHOR_TOP)
        anchor:SetScaleMode(G.SCALEMODE_PROPORTIONAL)
    end
    local measure = anchor:AddChild(Widget("GuideScale"))
    measure:SetPosition(100, -100, 0)
    local root = anchor:AddChild(Widget("SurvivalGuide"))
    local panel = root:AddChild(Widget("GuidePanel"))

    local function box(parent, x, y, w, h, colour, button)
        local img = parent:AddChild(Image("images/global.xml", "square.tex"))
        img:SetSize(w, h)
        img:SetTint(unpack(colour))
        img:SetPosition(x, y, 0)
        img:SetClickable(button == true)
        return img
    end
    local function text(parent, x, y, size)
        local label = parent:AddChild(Text(G.BODYTEXTFONT, size, ""))
        label:SetPosition(x, y, 0)
        label:SetClickable(false)
        return label
    end
    local function button(parent, id, title, x, y, w, h, fn)
        local b = parent:AddChild(Button())
        b.name = "Guide_" .. id
        b:SetPosition(x, y, 0)
        local bg = box(b, 0, 0, w, h, palette.tab, true)
        local caption = text(b, 0, 0, 18)
        local selected, hover = false, false
        local function style()
            bg:SetTint(unpack(selected and palette.gold or hover and palette.hover or palette.tab))
            fit(caption, title, w - 10, selected and palette.body or palette.text)
        end
        local gain, lose = b.OnGainFocus, b.OnLoseFocus
        function b:OnGainFocus()
            if gain then gain(self) end
            hover = true
            style()
        end
        function b:OnLoseFocus()
            if lose then lose(self) end
            hover = false
            style()
        end
        b.highlight = function(value, caption_text)
            selected, title = value, caption_text or title
            style()
        end
        b:SetOnClick(fn)
        style()
        return b
    end

    local shortcut = key and " " .. key or ""
    local tab = button(root, "open", (en and "Guide" or "指南") .. shortcut, -W/2 + 52, -16, 104, 32, actions.fold)
    local bg = box(panel, 0, -H/2, W, H, palette.body)
    local bar = box(panel, -50, -18, W - 100, 36, palette.header, true)
    bar.name = "Guide_drag"
    local heading = text(panel, -50, -18, 19)
    local directory = button(panel, "index", en and "Index" or "目录", 57, -18, 64, 36, actions.directory)
    button(panel, "fold", (en and "Hide" or "收起") .. shortcut, 140, -18, 100, 36, actions.fold)
    local tabs = {}
    for i, page in ipairs(pages) do
        local x = -135 + (i - 1) % 4 * 90
        local y = -57 - math.floor((i - 1) / 4) * 30
        tabs[i] = button(panel, page.id, page[lang], x, y, 86, 27, function() actions.choose(i) end)
    end
    local prev = button(panel, "prev", "<", -156, -124, 46, 30, function() actions.step(-1) end)
    local next_button = button(panel, "next", ">", 156, -124, 46, 30, function() actions.step(1) end)
    local title = text(panel, 0, -124, 22)
    local choices = {}
    for i = 1, 10 do
        local x = (i - 1) % 2 == 0 and -90 or 90
        local y = -168 - 34 * math.floor((i - 1) / 2)
        choices[i] = button(panel, "choice_" .. i, "", x, y, 174, 30, function() actions.pick(i) end)
    end
    local rows = {}
    for i = 1, 4 do
        local row = panel:AddChild(Widget("GuideRow" .. i))
        row:SetPosition(0, -158 - (i - 1) * 26, 0)
        box(row, -16, 0, TRACK, 7, palette.track)
        rows[i] = { root = row, label = text(row, -126, 0, 18), count = text(row, 74, 0, 18),
            fill = box(row, -16, 0, TRACK, 7, palette.gold), status = text(row, 144, 0, 17) }
    end
    local rule = box(panel, 0, 0, W - 32, 1, palette.track)
    local hints = { text(panel, 0, 0, 19), text(panel, 0, 0, 19), text(panel, 0, 0, 19) }
    local note, footer = text(panel, 0, 0, 17), text(panel, 0, 0, 18)

    -- Normalize the position within the safe area so resolution or HUD scale changes
    -- cannot strand the drag handle offscreen. Measure the actual parent transform.
    local u, v, drag = 0.10, 0.10, nil
    local function place(cursor)
        local sw, sh = G.TheSim:GetScreenSize()
        if not (sw and sh and sw > 0 and sh > 0) then return end
        local origin, marker = anchor:GetWorldPosition(), measure:GetWorldPosition()
        local sx, sy = math.abs(marker.x - origin.x) / 100, math.abs(marker.y - origin.y) / 100
        if sx <= 0 or sy <= 0 then return end
        local scale = math.min(1, sw * 0.94 / (W * sx), sh * 0.94 / (H * sy))
        local w, h = W * scale * sx, H * scale * sy
        local roomx, roomy = math.max(1, sw - w - 16), math.max(1, sh - h - 16)
        if cursor and drag then
            u = clamp(drag.u + (cursor.x - drag.x) / roomx)
            v = clamp(drag.v - (cursor.y - drag.y) / roomy)
        end
        root:SetScale(scale, scale, 1)
        root:SetPosition((8 + roomx * u + w/2 - sw/2) / sx, -(8 + roomy * v) / sy, 0)
    end
    local function stop()
        if drag then drag = nil; bar:StopUpdating() end
    end
    function bar:OnMouseButton(button_id, down)
        if button_id ~= G.MOUSEBUTTON_LEFT then return false end
        if down and actions.active() then
            local p = safe.read(G.TheInput, "GetScreenPosition")
            if not (p and safe.number(p.x) and safe.number(p.y)) then return true end
            drag = { x = p.x, y = p.y, u = u, v = v }
            self:StartUpdating()
        else
            stop()
        end
        return true
    end
    function bar:OnControl(control) return control == G.CONTROL_ACCEPT end
    function bar:OnUpdate()
        if not drag or not actions.active() or not safe.read(G.TheInput, "IsMouseDown", G.MOUSEBUTTON_LEFT) then
            stop()
        else
            local p = safe.read(G.TheInput, "GetScreenPosition")
            if not (p and safe.number(p.x) and safe.number(p.y)) or not pcall(place, p) then stop() end
        end
    end

    local function render(view)
        local day = en and "Day " .. view.day or "第 " .. view.day .. " 天"
        local paging = view.total > 1
        local has_index = paging or view.choices ~= nil
        if has_index then
            directory:Show()
            directory.highlight(view.choices ~= nil, view.choices and (en and "Back" or "返回") or (en and "Index" or "目录"))
        else
            directory:Hide()
        end
        local x = has_index and -83 or -50
        bar:SetSize(has_index and 214 or 280, 36)
        bar:SetPosition(x, -18, 0)
        heading:SetPosition(x, -18, 0)
        local prefix = has_index and (en and "Guide · " or "指南 · ") or (en and "Guide  /  " or "生存指南  /  ")
        fit(heading, prefix .. day .. (en and "  ·  Drag" or "  ·  拖动"), has_index and 201 or 264, palette.muted)
        for i, b in ipairs(tabs) do b.highlight(view.page == i) end
        if paging then prev:Show(); next_button:Show() else prev:Hide(); next_button:Hide() end
        local index = paging and ("  " .. view.index .. "/" .. view.total) or ""
        fit(title, view.title .. index, paging and 254 or W - 30, view.urgent and palette.danger or palette.gold)
        for i, b in ipairs(choices) do
            local choice = view.choices and view.choices[i]
            if choice then
                b.highlight(choice.selected, choice.label)
                b:Show()
            else
                b:Hide()
            end
        end
        for i, widgets in ipairs(rows) do
            local row = view.rows[i]
            if row then
                widgets.root:Show()
                local colour = row.have >= row.need and palette.ready or palette.gold
                fit(widgets.label, row.label, 101)
                fit(widgets.count, row.have .. " / " .. row.need, 64)
                local gap = row.need - row.have
                local status = gap > 0 and ((en and "Need " or "缺 ") .. gap) or (en and "Ready" or "已齐")
                fit(widgets.status, status, 66, colour)
                local width = TRACK * clamp(row.have / row.need)
                if width > 0 then
                    widgets.fill:SetSize(width, 7)
                    widgets.fill:SetPosition(-16 - TRACK/2 + width/2, 0, 0)
                    widgets.fill:SetTint(unpack(colour))
                    widgets.fill:Show()
                else
                    widgets.fill:Hide()
                end
            else
                widgets.root:Hide()
            end
        end
        local y = -148 - #view.rows * 26
        if view.choices then y = -148 - 34 * math.ceil(#view.choices / 2) end
        rule:SetPosition(0, y, 0)
        local message = lines(view.hint)
        for i, label in ipairs(hints) do
            if message[i] then
                y = y - 22
                label:SetPosition(0, y, 0)
                fit(label, message[i], W - 28)
                label:Show()
            else
                label:Hide()
            end
        end
        local function optional(label, str, colour)
            if str and str ~= "" then
                y = y - 23
                label:SetPosition(0, y, 0)
                fit(label, str, W - 28, colour)
                label:Show()
            else
                label:Hide()
            end
        end
        optional(note, view.note, palette.muted)
        optional(footer, view.footer, view.warning and palette.danger or palette.ready)
        local h = 19 - y
        bg:SetSize(W, h)
        bg:SetPosition(0, -h/2, 0)
    end

    root:Hide()
    anchor:Show()
    return function(visible, view)
        if not visible then stop(); root:Hide(); return end
        place()
        root:Show()
        if view then
            tab:Hide()
            panel:Show()
            render(view)
        else
            stop()
            panel:Hide()
            tab:Show()
        end
    end, function()
        stop()
        anchor:Hide()
        if anchor.Kill then anchor:Kill() end
    end
end
