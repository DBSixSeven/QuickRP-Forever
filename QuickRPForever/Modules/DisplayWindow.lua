local _, NS = ...
local L = NS.L

-- =========================================================================
-- DISPLAY ADAPTER ROUTER & FLOATING WINDOW ADAPTER
-- =========================================================================
NS.DisplayWindow = {
    Show = function()
        if NS.ShowFloatingWindow then NS.ShowFloatingWindow() end
    end,
    Hide = function()
        if NS.HideFloatingWindow then NS.HideFloatingWindow() end
    end,
    Toggle = function()
        if NS.ToggleFloatingWindow then NS.ToggleFloatingWindow() end
    end,
    Refresh = function()
        if NS.RefreshFloatingWindow then NS.RefreshFloatingWindow() end
    end,
    IsShown = function()
        return NS.IsFloatingWindowShown and NS.IsFloatingWindowShown() or false
    end,
}

function NS.GetEffectiveDisplayMode()
    local prof = NS.GetProfile()
    local mode = (prof and prof.displayMode) or "WINDOW"
    if mode == "OPIE" and not (NS.IsOPieAvailable and NS.IsOPieAvailable()) then
        return "WINDOW"
    end
    if mode ~= "WINDOW" and mode ~= "FLYOUT" and mode ~= "OPIE" then
        return "WINDOW"
    end
    return mode
end

function NS.ApplyDisplayMode()
    local prof = NS.GetProfile()
    local requested = (prof and prof.displayMode) or "WINDOW"
    local effective = NS.GetEffectiveDisplayMode()

    if requested == "OPIE" and effective == "WINDOW" then
        print(L.MSG_OPIE_NOT_LOADED)
    end

    if effective == "FLYOUT" then
        NS.DisplayWindow:Hide()
        if NS.DisplayFlyout then
            NS.DisplayFlyout:Show()
            NS.DisplayFlyout:Refresh()
        end
    elseif effective == "OPIE" then
        NS.DisplayWindow:Hide()
        if NS.DisplayFlyout then
            NS.DisplayFlyout:Hide()
        end
        if NS.DisplayOPie then
            NS.DisplayOPie:Refresh()
        end
    else
        if NS.DisplayFlyout then
            NS.DisplayFlyout:Hide()
        end
        if NS.DisplayWindow:IsShown() then
            NS.DisplayWindow:Refresh()
        end
    end
end

function NS.RefreshQuickWindow()
    local mode = NS.GetEffectiveDisplayMode()
    if mode == "FLYOUT" then
        if NS.DisplayFlyout then NS.DisplayFlyout:Refresh() end
    elseif mode == "OPIE" then
        if NS.DisplayOPie then NS.DisplayOPie:Refresh() end
    end
    if NS.DisplayWindow:IsShown() then
        NS.DisplayWindow:Refresh()
    end
    if NS.IsOPieAvailable and NS.IsOPieAvailable() and NS.DisplayOPie and mode ~= "OPIE" then
        NS.DisplayOPie:Refresh()
    end
end

function NS.ToggleQuickWindow()
    local prof = NS.GetProfile()
    local requested = (prof and prof.displayMode) or "WINDOW"
    local mode = NS.GetEffectiveDisplayMode()

    if requested == "OPIE" and mode == "WINDOW" then
        print(L.MSG_OPIE_NOT_LOADED)
    end

    if mode == "FLYOUT" and NS.DisplayFlyout then
        NS.DisplayFlyout:Toggle()
    elseif mode == "OPIE" and NS.DisplayOPie then
        NS.DisplayOPie:Toggle()
    else
        NS.DisplayWindow:Toggle()
    end
end
