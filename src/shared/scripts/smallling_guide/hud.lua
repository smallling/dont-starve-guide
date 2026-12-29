local new_guide = require("smallling_guide/guide")
local read_inventory = require("smallling_guide/inventory")
local new_panel = require("smallling_guide/panel")
local planner = require("smallling_guide/planner")
local nearby = require("smallling_guide/nearby")
local safe = require("smallling_guide/compat")

local function active_controls(G)
    local ui = G.TheFrontEnd
    local screen = safe.read(ui, "GetActiveScreen")
    if not screen or screen.name ~= "HUD" or ui.textProcessorWidget then return end
    for _, test in ipairs({ "HasInputFocus", "IsChatInputScreenOpen" }) do
        if screen[test] then
            local ok, blocked = pcall(screen[test], screen)
            if not ok or blocked then return end
        end
    end
    return screen.controls
end

-- The handler resolves the active HUD each time. It never holds an old player or widget.
local function bind_pin_key(G, key)
    if key ~= "F7" and key ~= "F8" then return end
    local code = G["KEY_" .. key]
    if not code or not G.TheInput or not G.TheInput.AddKeyDownHandler then return end
    local bound = pcall(G.TheInput.AddKeyDownHandler, G.TheInput, code, function()
        local controls = active_controls(G)
        local label = controls and controls.smallling_guide
        if label and label.toggle_pin then label.toggle_pin() end
    end)
    if bound then return key end
    safe.problem("hotkey")
end

return function(G, snapshot, mode, language, pin_key, nearby_mode)
    local Text = G.require("widgets/text")
    language = language == "en" and "en" or "zh"
    local key
    local function add_line(controls, size, y)
        local parent = controls.top_root or controls
        local line = parent:AddChild(Text(G.BODYTEXTFONT, size, ""))
        if not controls.top_root then
            line:SetHAnchor(G.ANCHOR_MIDDLE)
            line:SetVAnchor(G.ANCHOR_TOP)
            line:SetScaleMode(G.SCALEMODE_PROPORTIONAL)
        end
        line:SetPosition(0, y, 0)
        if line.SetClickable then line:SetClickable(false) end
        if line.EnableShadow then line:EnableShadow(true) end
        line:Hide()
        return line
    end

    return function(controls)
        if controls.smallling_guide then return end
        local label = add_line(controls, 25, -72)
        local detail = add_line(controls, 21, -100)
        detail:SetColour(1, 1, 1, 1)
        controls.smallling_guide = label
        local update = new_guide(mode, language)
        local pinned = mode == "pinned"
        local last_title, last_hint
        local draw, dispose
        local scan_time, last_map
        local page, index, total = 1, 1, 1
        local section, sections

        local function refresh()
            local expanded = draw ~= nil and pinned
            local now = G.GetTime()
            local state, source = safe.call("player state", snapshot, controls, expanded)
            if mode ~= "alerts" and state and (expanded or (state.phase and state.day
                and (pinned or state.day <= 3 or state.phase ~= "day"))) then
                state.stock = safe.call("inventory", read_inventory, source, G, state.phase, expanded)
                if expanded and state.stock and nearby_mode ~= "off" then
                    -- Several buttons can fire within one game tick. Do not rescan on each click.
                    if not scan_time or now < scan_time or now - scan_time >= 0.5 then
                        last_map = safe.call("nearby", nearby.scan, G, state.player)
                        scan_time = now
                    end
                    state.nearby = last_map
                end
            end
            if not expanded or not state or not state.stock then scan_time, last_map = nil, nil end
            local title, urgent, id, hint, card = update(state, now, pinned)
            if draw then
                local view
                if expanded and state then
                    view = planner.view(state, language, page, index,
                        { title = title, urgent = urgent, id = id, hint = hint, card = card })
                    if state.stock and not state.stock.incomplete then
                        index, total = view.index, view.total
                        if section and total > 1 then
                            view = planner.directory(state, language, view, section)
                            section, sections = view.index, view.total
                        else
                            section = nil
                        end
                    end
                end
                if pcall(draw, state ~= nil, view) then
                    if view then title, hint = nil, nil end
                else
                    -- Preserve compact advice and alerts if a HUD replacement breaks widgets.
                    safe.problem("panel")
                    safe.call("panel cleanup", dispose)
                    draw, dispose = nil, nil
                end
            end
            if hint and key then
                local action = language == "en" and (pinned and "Auto" or "Pin")
                    or (pinned and "自动" or "常驻")
                if draw then action = language == "en" and "Guide" or "面板" end
                hint = hint .. "    [" .. key .. " " .. action .. "]"
            end
            if last_title == title and last_hint == hint then return end
            last_title, last_hint = title, hint
            if title then
                label:SetColour(1, urgent and 0.68 or 0.94, urgent and 0.49 or 0.75, 1)
                label:SetString(title)
                label:Show()
            else
                label:Hide()
            end
            if hint then
                detail:SetString(hint)
                detail:Show()
            else
                detail:Hide()
            end
        end

        if mode ~= "alerts" then
            key = key or bind_pin_key(G, pin_key or "F7")
            label.toggle_pin = function()
                pinned = not pinned
                section = nil
                refresh()
            end
            -- Fall back to compact tips when the host has no screen transform.
            if G.TheSim and G.TheSim.GetScreenSize then
                local function active() return active_controls(G) == controls end
                draw, dispose = safe.call("panel setup", new_panel, G, controls, language, key, planner.pages, {
                    active = active,
                    fold = function() if active() then label.toggle_pin() end end,
                    choose = function(value)
                        if not active() then return end
                        page, index, section = value, 1, nil
                        refresh()
                    end,
                    step = function(delta)
                        if not active() then return end
                        if section and sections then
                            section = (section - 1 + delta) % sections + 1
                        else
                            index = (index - 1 + delta) % total + 1
                        end
                        refresh()
                    end,
                    directory = function()
                        if not active() or total <= 1 then return end
                        if section then section = nil else section = math.ceil(index / planner.page_size) end
                        refresh()
                    end,
                    pick = function(slot)
                        if not active() or not section then return end
                        local target = (section - 1) * planner.page_size + slot
                        if target > total then return end
                        index, section = target, nil
                        refresh()
                    end,
                })
            end
        end
        label.inst:DoPeriodicTask(1, refresh, 1)
    end
end
