local new_guide = require("smallling_guide/guide")

return function(G, snapshot, mode, language)
    local Text = G.require("widgets/text")
    return function(controls)
        if controls.smallling_guide then return end
        local parent = controls.top_root or controls
        local label = parent:AddChild(Text(G.BODYTEXTFONT, 25, ""))
        controls.smallling_guide = label
        if not controls.top_root then
            label:SetHAnchor(G.ANCHOR_MIDDLE)
            label:SetVAnchor(G.ANCHOR_TOP)
            label:SetScaleMode(G.SCALEMODE_PROPORTIONAL)
        end
        label:SetPosition(0, -76, 0)
        if label.SetClickable then label:SetClickable(false) end
        if label.EnableShadow then label:EnableShadow(true) end
        label:Hide()

        local update = new_guide(mode, language)
        local previous
        -- The widget owns the task, so removing the HUD also stops polling.
        label.inst:DoPeriodicTask(1, function()
            local message, urgent = update(snapshot(controls), G.GetTime())
            if previous == message then return end
            previous = message
            if not message then
                label:Hide()
                return
            end
            label:SetColour(1, urgent and 0.68 or 0.94, urgent and 0.49 or 0.75, 1)
            label:SetString(message)
            label:Show()
        end, 1)
    end
end
