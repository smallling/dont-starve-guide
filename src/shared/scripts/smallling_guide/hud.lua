local new_guide = require("smallling_guide/guide")
local read_inventory = require("smallling_guide/inventory")

-- The handler resolves the active HUD each time. It never holds an old player or widget.
local function bind_pin_key(G, key)
    if key ~= "F7" and key ~= "F8" then return end
    local code = G["KEY_" .. key]
    if not code or not G.TheInput or not G.TheInput.AddKeyDownHandler then return end
    G.TheInput:AddKeyDownHandler(code, function()
        local ui = G.TheFrontEnd
        local screen = ui and ui:GetActiveScreen()
        if not screen or screen.name ~= "HUD" or ui.textProcessorWidget then return end
        if screen.HasInputFocus and screen:HasInputFocus() then return end
        if screen.IsChatInputScreenOpen and screen:IsChatInputScreenOpen() then return end
        local label = screen.controls and screen.controls.smallling_guide
        if label and label.toggle_pin then label.toggle_pin() end
    end)
    return key
end

return function(G, snapshot, mode, language, pin_key)
    local Text = G.require("widgets/text")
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

        local function refresh()
            local state, source = snapshot(controls)
            if mode ~= "alerts" and state and state.phase and state.day
                and (pinned or state.day <= 3 or state.phase ~= "day") then
                state.stock = read_inventory(source, G, state.phase)
            end
            local title, urgent, _, hint = update(state, G.GetTime(), pinned)
            if hint and key then
                local action = language == "en" and (pinned and "Auto" or "Pin")
                    or (pinned and "自动" or "常驻")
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
                refresh()
            end
        end
        label.inst:DoPeriodicTask(1, refresh, 1)
    end
end
