-- Use the game's own IME, cursor, focus and submit handling. No raw key logger.
-- If another HUD removes TextEdit, the category buttons still browse the book.
local safe = require("smallling_guide/compat")
local catalog = require("smallling_guide/catalog")

return function(G, parent, prompt, actions, colour)
    local input, last, active
    local function display()
        if not input or (not input.editing and input:GetString() == "") then
            prompt:Show()
        else
            prompt:Hide()
        end
    end
    local function setup()
        local TextEdit = G.require("widgets/textedit")
        input = parent:AddChild(TextEdit(G.BODYTEXTFONT, 18, ""))
        input.name = "Guide_query"
        input:SetRegionSize(212, 26)
        input:SetPosition(-65, -161, 0)
        input:SetTextLengthLimit(24)
        if input.SetAllowNewline then input:SetAllowNewline(false) end
        if input.EnableScrollEditWindow then input:EnableScrollEditWindow(true) end
        if input.SetIdleTextColour then input:SetIdleTextColour(unpack(colour)) end
        if input.SetEditTextColour then input:SetEditTextColour(unpack(colour)) end
        input:SetColour(unpack(colour))
        input:SetClickable(true)
        local editing = input.SetEditing
        assert(editing and input.GetString and input.SetString)
        function input:SetEditing(on)
            if on and not self.editing and (not active or not actions.active()) then return end
            editing(self, on)
            if actions.editing then actions.editing(self.editing) end
            display()
        end
        input.OnTextEntered = function(str)
            if active then actions.command("query", catalog.clean(str)) end
        end
    end
    if not pcall(setup) then
        if input then input:Hide() end
        input = nil
    end

    local box = { available = input ~= nil }
    function box.blur()
        if input and input.editing then input:SetEditing(false) end
    end
    function box.read()
        return input and catalog.clean(input:GetString()) or ""
    end
    function box.show(query, reset)
        active = query ~= nil
        if not active then
            box.blur()
            last = nil
            return
        end
        if input then
            -- A periodic inventory refresh must never replace an IME draft.
            if query ~= last or reset then input:SetString(query) end
            last = query
            local ui = G.TheFrontEnd
            if input.editing and ui then
                local screen = safe.read(ui, "GetActiveScreen")
                if not screen or screen.name ~= "HUD" or safe.read(screen, "IsChatInputScreenOpen")
                    or (ui.textProcessorWidget and ui.textProcessorWidget ~= input) then box.blur() end
            end
            display()
        end
    end
    return box
end
