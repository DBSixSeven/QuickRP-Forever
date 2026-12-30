---@type string, QuickRPForeverNS
local addonName, NS = ...
local L = NS.L

-- =========================================================================
-- INITIALIZATION, ACEDB-3.0 PROFILES & SLASH COMMANDS
-- =========================================================================
local function EnsureProfileDefaults()
    local prof = NS.GetProfile()
    if not prof then return end
    if not prof.items or not next(prof.items) then
        prof.items = NS.DeepCopy(NS.DefaultData.items)
        prof.selectedId = NS.DefaultData.selectedId
    end
    prof.minimap = prof.minimap or { hide = false, minimapPos = 220 }
    if prof.minimap.showInCompartment == nil then prof.minimap.showInCompartment = true end
    prof.displayMode = prof.displayMode or "WINDOW"
    prof.flyoutDirection = prof.flyoutDirection or "VERTICAL"
    if prof.flyoutAutoCollapse == nil then
        prof.flyoutAutoCollapse = true
    end
    if prof.warnOOC == nil then
        prof.warnOOC = true
    end
    if prof.chatThrottle == nil then
        prof.chatThrottle = true
    end
    if prof.chatThrottleDelay == nil then
        prof.chatThrottleDelay = 0.5
    end
    if prof.hasCompletedTour == nil then
        prof.hasCompletedTour = false
    end
    prof.fontName = prof.fontName or "Friz Quadrata TT"
    prof.fontSize = prof.fontSize or 12
    if prof.fontFlags == nil then
        prof.fontFlags = ""
    end
    prof.backgroundTexture = prof.backgroundTexture or "Blizzard Dialog Background Dark"
    prof.borderTexture = prof.borderTexture or "Blizzard Dialog"
    prof.backgroundAlpha = prof.backgroundAlpha or 0.96
    if prof.skinningEnabled == nil then prof.skinningEnabled = true end
    if NS.GetGuildAutoSettings then
        NS.GetGuildAutoSettings()
    end
end

local function SafeCall(fn)
    if fn then
        pcall(fn)
    end
end

---@param frame Frame|string|nil
function NS.RegisterConsolePortFrame(frame)
    if not frame then return false end
    local cp = rawget(_G, "ConsolePort")
    if type(cp) == "table" and type(cp.AddInterfaceCursorFrame) == "function" then
        local ok, added = pcall(cp.AddInterfaceCursorFrame, cp, frame)
        return ok and added == true
    end
    return false
end

local function RegisterConsolePortFrames()
    local frameNames = {
        "QuickRPForeverQuickWindow",
        "QuickRPForeverMainWindow",
        "QuickRPForeverImpExpWindow",
        "QuickRPForeverTourPrompt",
    }
    for _, name in ipairs(frameNames) do
        if _G[name] then
            NS.RegisterConsolePortFrame(_G[name])
        end
    end
end

local function OnProfileUpdated()
    EnsureProfileDefaults()
    SafeCall(NS.UpdateMinimapVisibility)
    SafeCall(NS.RefreshProfileUI)
    SafeCall(NS.RefreshMainWindow)
    SafeCall(NS.RefreshQuickWindow)
    SafeCall(NS.ApplyDisplayMode)
    SafeCall(NS.UpdateAppearance)
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(_, _, loadedAddon)
    if loadedAddon ~= addonName then return end
    eventFrame:UnregisterEvent("ADDON_LOADED")

    -- Capture pre-AceDB flat SavedVariables if migrating from <= 0.11.x
    local legacyData = nil
    if QuickRPForeverDB and not QuickRPForeverDB.profiles and (QuickRPForeverDB.items or QuickRPForeverDB.groups) then
        legacyData = {
            items = QuickRPForeverDB.items,
            groups = QuickRPForeverDB.groups,
            selectedId = QuickRPForeverDB.selectedId,
            showMinimap = QuickRPForeverDB.showMinimap,
            minimapAngle = QuickRPForeverDB.minimapAngle,
            localeOverride = QuickRPForeverDB.localeOverride,
        }
        wipe(QuickRPForeverDB)
    end

    local defaults = {
        global = {
            localeOverride = nil,
        },
        profile = {
            selectedId = NS.DefaultData.selectedId,
            minimap = {
                hide = false,
                minimapPos = NS.DefaultData.minimapAngle or 220,
                showInCompartment = true,
            },
            displayMode = "WINDOW",
            flyoutDirection = "VERTICAL",
            flyoutAutoCollapse = true,
            warnOOC = true,
            chatThrottle = true,
            chatThrottleDelay = 0.5,
            hasCompletedTour = false,
            fontName = "Friz Quadrata TT",
            fontSize = 12,
            fontFlags = "",
            backgroundTexture = "Blizzard Dialog Background Dark",
            borderTexture = "Blizzard Dialog",
            backgroundAlpha = 0.96,
            skinningEnabled = true,
            guildAuto = NS.GuildAutoDefaults and NS.DeepCopy(NS.GuildAutoDefaults) or nil,
            items = nil,
        },
    }

    local AceDB = LibStub("AceDB-3.0")
    -- Omitted third argument = automatic per-character profile ("CharName - Realm")
    NS.db = AceDB:New("QuickRPForeverDB", defaults)

    if legacyData then
        if legacyData.localeOverride then
            NS.db.global.localeOverride = legacyData.localeOverride
        end
        if legacyData.showMinimap ~= nil then
            NS.db.profile.minimap.hide = not legacyData.showMinimap
        end
        if legacyData.minimapAngle then
            NS.db.profile.minimap.minimapPos = legacyData.minimapAngle
        end
        if legacyData.items and next(legacyData.items) then
            NS.db.profile.items = legacyData.items
            NS.db.profile.selectedId = legacyData.selectedId
        elseif legacyData.groups then
            NS.db.profile.items = {}
            local orderIdx = 1
            for gName, gData in pairs(legacyData.groups) do
                local gId = "grp_" .. tostring(gName):gsub("%s+", "_"):lower()
                NS.db.profile.items[gId] = {
                    id = gId,
                    name = gName,
                    isFolder = false,
                    parentId = nil,
                    collapsed = false,
                    order = orderIdx,
                    mode = gData.mode or "RANDOM",
                    lastIndex = gData.lastIndex or 0,
                    texts = gData.texts or {},
                }
                orderIdx = orderIdx + 1
            end
        end
    end

    EnsureProfileDefaults()

    NS.db.RegisterCallback(NS, "OnProfileChanged", OnProfileUpdated)
    NS.db.RegisterCallback(NS, "OnProfileCopied", OnProfileUpdated)
    NS.db.RegisterCallback(NS, "OnProfileReset", OnProfileUpdated)

    SafeCall(NS.RegisterMinimapIcon)
    SafeCall(NS.UpdateMinimapVisibility)
    SafeCall(NS.RefreshProfileUI)
    SafeCall(NS.RefreshMainWindow)
    SafeCall(NS.ApplyDisplayMode)
    SafeCall(NS.UpdateAppearance)
    SafeCall(RegisterConsolePortFrames)
end)

local function RefreshBindingLabels()
    _G.BINDING_HEADER_QUICKRPFOREVER = L.BINDING_HEADER_QUICKRPFOREVER
    _G.BINDING_NAME_QUICKRPFOREVER_TOGGLE_QUICK = L.BINDING_NAME_TOGGLE_QUICK
    _G.BINDING_NAME_QUICKRPFOREVER_TOGGLE_MAIN = L.BINDING_NAME_TOGGLE_MAIN
    _G.BINDING_NAME_QUICKRPFOREVER_OPEN_SETTINGS = L.BINDING_NAME_OPEN_SETTINGS
end
RefreshBindingLabels()
if NS.RegisterLocaleRefresh then
    NS.RegisterLocaleRefresh(RefreshBindingLabels)
end

---@param action string
function _G.QuickRPForever_OnBinding(action)
    if action == "QUICK" then
        if NS.ToggleQuickWindow then NS.ToggleQuickWindow() end
    elseif action == "MAIN" then
        if NS.ToggleMainWindow then NS.ToggleMainWindow() end
    elseif action == "SETTINGS" then
        if NS.OpenSettings then NS.OpenSettings() end
    end
end

SLASH_QUICKRPFOREVER1 = "/qrp"
SLASH_QUICKRPFOREVER2 = "/rp"
SLASH_QUICKRPFOREVER3 = "/quickrp"
SlashCmdList["QUICKRPFOREVER"] = function(msg)
    local arg = strtrim(msg or "")
    local lowerArg = arg:lower()
    if arg == "" then
        NS.ToggleMainWindow()
    elseif lowerArg == "win" then
        NS.ToggleQuickWindow()
    elseif lowerArg == "opt" or lowerArg == "options" or lowerArg == "config" or lowerArg == "settings" then
        NS.OpenSettings()
    elseif lowerArg == "exp" or lowerArg == "export" then
        NS.OpenImpExpWindow("EXPORT")
    elseif lowerArg == "imp" or lowerArg == "import" then
        NS.OpenImpExpWindow("IMPORT")
    elseif lowerArg == "tour" then
        if NS.StartTour then NS.StartTour() end
    elseif lowerArg:match("^trigger%s+") or lowerArg == "trigger" then
        local rest = strtrim(arg:sub(8) or "")
        if rest == "" then
            print(string.format(L.MSG_GROUP_EMPTY, ""))
            return
        end
        local resetFirst = rest:match("^[Rr][Ee][Ss][Ee][Tt]%s+(.+)$")
        if resetFirst then
            NS.TriggerGroup(strtrim(resetFirst), nil, nil, "RESET")
        elseif NS.FindItem(rest) then
            NS.TriggerGroup(rest)
        else
            local pathStep, stepNum = rest:match("^(.+)%s+(%d+)$")
            if pathStep and NS.FindItem(strtrim(pathStep)) then
                NS.TriggerGroup(strtrim(pathStep), nil, tonumber(stepNum))
            else
                local pathReset = rest:match("^(.+)%s+[Rr][Ee][Ss][Ee][Tt]$")
                if pathReset and NS.FindItem(strtrim(pathReset)) then
                    NS.TriggerGroup(strtrim(pathReset), nil, nil, "RESET")
                else
                    NS.TriggerGroup(rest)
                end
            end
        end
    else
        NS.TriggerGroup(arg)
    end
end
