local addonName, NS = ...
local L = NS.L

-- =========================================================================
-- TOTAL RP 3 (TRP3) INTEGRATION & ABSTRACTION LAYER
-- =========================================================================
NS.TRP3 = {}

local function IsSecret(v)
    return issecretvalue and issecretvalue(v) and true or false
end

local function ParseRawUnitName(unit, fallback)
    local rawName = UnitName and UnitName(unit)
    if not rawName or IsSecret(rawName) or rawName == "" then
        return fallback, fallback, fallback
    end
    local cleanName = rawName:match("^([^%-]+)") or rawName
    cleanName = strtrim(cleanName)
    local first, last = cleanName:match("^([^%s]+)%s+(.+)$")
    if first and last then
        return first, last, cleanName
    end
    return cleanName, cleanName, cleanName
end

local function NonEmpty(val)
    if type(val) ~= "string" or IsSecret(val) then return nil end
    local trimmed = strtrim(val)
    if trimmed == "" then return nil end
    return trimmed
end

function NS.TRP3.IsAvailable()
    return type(_G.TRP3_API) == "table"
end

function NS.TRP3.GetUnitInfo(unit, fallbackName)
    local fallback = fallbackName or ""
    local rawUnitName = UnitName and UnitName(unit)
    if not UnitExists or not UnitExists(unit) or not rawUnitName or IsSecret(rawUnitName) or rawUnitName == "" then
        return {
            first = fallback,
            last = fallback,
            full = fallback,
            title = fallback,
            class = "Adventurer",
            status = "IC",
            isOOC = false,
        }
    end

    local first, last, full = ParseRawUnitName(unit, fallback)
    local pvpTitle = UnitPVPName and NonEmpty(UnitPVPName(unit))
    local wowClass = UnitClass and NonEmpty(select(1, UnitClass(unit)))

    local info = {
        first = first,
        last = last,
        full = full,
        title = pvpTitle or full,
        class = wowClass or full,
        status = "IC",
        isOOC = false,
    }

    if not NS.TRP3.IsAvailable() then
        return info
    end

    local trp = _G.TRP3_API
    local ok = pcall(function()
        local chars = nil
        local charData = nil

        if unit == "player" or (UnitIsUnit and UnitIsUnit(unit, "player")) then
            if trp.profile and trp.profile.getData then
                chars = trp.profile.getData("player/characteristics")
                charData = trp.profile.getData("player/character")
            end
        elseif trp.utils and trp.utils.str and trp.utils.str.getUnitID and trp.register then
            local unitID = trp.utils.str.getUnitID(unit)
            if unitID and trp.register.isUnitIDKnown and trp.register.isUnitIDKnown(unitID) then
                if trp.register.getUnitIDCurrentProfile then
                    local profile = trp.register.getUnitIDCurrentProfile(unitID)
                    if type(profile) == "table" then
                        chars = profile.characteristics
                        charData = profile.character
                    end
                end
                if not charData and trp.register.getUnitIDCharacter then
                    charData = trp.register.getUnitIDCharacter(unitID)
                end
            end
        end

        if type(chars) == "table" then
            local fn = NonEmpty(chars.FN)
            local ln = NonEmpty(chars.LN)
            if fn and ln then
                info.first = fn
                info.last = ln
                info.full = fn .. " " .. ln
            elseif fn then
                info.first = fn
                info.last = fn
                info.full = fn
            elseif ln then
                info.last = ln
                info.full = info.first .. " " .. ln
            end

            local customClass = NonEmpty(chars.CL)
            if customClass then
                info.class = customClass
            end

            local rpWithTitle = nil
            if trp.register and trp.register.getUnitRPNameWithTitle then
                rpWithTitle = NonEmpty(trp.register.getUnitRPNameWithTitle(unit))
            end

            if rpWithTitle then
                info.title = rpWithTitle
            else
                local ft = NonEmpty(chars.FT)
                local ti = NonEmpty(chars.TI)
                if ft then
                    info.title = ft
                elseif ti then
                    info.title = ti .. " " .. info.full
                else
                    info.title = pvpTitle or info.full
                end
            end
        elseif trp.register and trp.register.getUnitRPNameWithTitle then
            local rpWithTitle = NonEmpty(trp.register.getUnitRPNameWithTitle(unit))
            if rpWithTitle then
                info.title = rpWithTitle
            end
        end

        local isOOC = false
        if trp.register and trp.register.isUnitOOC then
            isOOC = trp.register.isUnitOOC(unit) and true or false
        elseif type(charData) == "table" and charData.RP == 2 then
            isOOC = true
        end

        info.isOOC = isOOC
        info.status = isOOC and "OOC" or "IC"
    end)

    if not ok then
        return {
            first = first,
            last = last,
            full = full,
            title = pvpTitle or full,
            class = wowClass or full,
            status = "IC",
            isOOC = false,
        }
    end

    return info
end

function NS.TRP3.IsTargetOOC()
    if not UnitExists or not UnitExists("target") then
        return false
    end
    return NS.TRP3.GetUnitInfo("target", "").isOOC == true
end

function NS.TRP3.GetGuildMemberInfo(rawSenderName, fallbackClass, fallbackRank)
    local raw = NonEmpty(rawSenderName) or L.TARGET_FALLBACK or "Adventurer"
    local cleanName = raw:match("^([^%-]+)") or raw
    cleanName = strtrim(cleanName)
    local first, last = cleanName:match("^([^%s]+)%s+(.+)$")
    if not (first and last) then
        first, last = cleanName, cleanName
    end

    local classStr = NonEmpty(fallbackClass) or cleanName
    local rankStr = NonEmpty(fallbackRank)
    local info = {
        first = first,
        last = last,
        full = cleanName,
        title = rankStr and (rankStr .. " " .. cleanName) or cleanName,
        class = classStr,
        status = "IC",
        isOOC = false,
    }

    if not NS.TRP3.IsAvailable() then
        return info
    end

    local trp = _G.TRP3_API
    pcall(function()
        local unitID = raw
        if not unitID:find("%-") then
            local normRealm = GetNormalizedRealmName and NonEmpty(GetNormalizedRealmName())
            local rawRealm = not normRealm and GetRealmName and GetRealmName()
            local realm = normRealm or (rawRealm and NonEmpty(rawRealm:gsub("%s+", "")))
            if realm then
                unitID = cleanName .. "-" .. realm
            end
        end

        if trp.register and trp.register.isUnitIDKnown and trp.register.isUnitIDKnown(unitID) then
            local chars, charData
            if trp.register.getUnitIDCurrentProfile then
                local profile = trp.register.getUnitIDCurrentProfile(unitID)
                if type(profile) == "table" then
                    chars = profile.characteristics
                    charData = profile.character
                end
            end
            if type(chars) == "table" then
                local fn = NonEmpty(chars.FN)
                local ln = NonEmpty(chars.LN)
                if fn and ln then
                    info.first = fn
                    info.last = ln
                    info.full = fn .. " " .. ln
                elseif fn then
                    info.first = fn
                    info.last = fn
                    info.full = fn
                end
                local customClass = NonEmpty(chars.CL)
                if customClass then
                    info.class = customClass
                end
                local ft = NonEmpty(chars.FT)
                local ti = NonEmpty(chars.TI)
                if ft then
                    info.title = ft
                elseif ti then
                    info.title = ti .. " " .. info.full
                end
            end
            if type(charData) == "table" and charData.RP == 2 then
                info.isOOC = true
                info.status = "OOC"
            end
        end
    end)

    return info
end

local CUSTOM_TOOLBAR_ICON = "Interface\\AddOns\\QuickRPForever\\Media\\Icons\\qrpf"
local FALLBACK_TOOLBAR_ICON = "inv_misc_book_09"
local TOOLBAR_BUTTON_ID = "bb_quickrp_forever"

local toolbarRegistered = false
local workflowHooked = false
local moduleRegistered = false
local hookedToolbarWidgets = setmetatable({}, { __mode = "k" })

local function BuildToolbarTooltipSub()
    local profileName = (NS.db and NS.db.GetCurrentProfile and NS.db:GetCurrentProfile()) or "Default"
    local mode = (NS.GetEffectiveDisplayMode and NS.GetEffectiveDisplayMode()) or "WINDOW"
    return string.format(L.TRP3_TOOLBAR_SUB, profileName, mode)
end

local function ApplyCustomToolbarTexture(buttonWidget)
    if not buttonWidget then return end
    local ed = buttonWidget.GetElementData and buttonWidget:GetElementData()
    if ed and ed.id == TOOLBAR_BUTTON_ID and buttonWidget.Icon and buttonWidget.Icon.SetTexture then
        buttonWidget.Icon:SetTexture(CUSTOM_TOOLBAR_ICON)
    end
end

local function EnsureToolbarIconHook(buttonWidget)
    if not buttonWidget or hookedToolbarWidgets[buttonWidget] then return end
    hookedToolbarWidgets[buttonWidget] = true
    if hooksecurefunc and buttonWidget.SetIconTexture then
        pcall(hooksecurefunc, buttonWidget, "SetIconTexture", ApplyCustomToolbarTexture)
    end
end

function NS.TRP3.RegisterToolbarButton()
    if toolbarRegistered then return end
    if not NS.TRP3.IsAvailable() then return end

    local trp = _G.TRP3_API
    if not (trp.toolbar and trp.toolbar.toolbarAddButton) then return end

    local buttonDef = {
        id = TOOLBAR_BUTTON_ID,
        icon = FALLBACK_TOOLBAR_ICON,
        visible = 1,
        text = "QuickRP Forever",
        configText = "QuickRP Forever",
        tooltip = "QuickRP Forever",
        tooltipSub = BuildToolbarTooltipSub(),
        onModelUpdate = function(btnStruct)
            if btnStruct then
                btnStruct.tooltipSub = BuildToolbarTooltipSub()
            end
        end,
        onUpdate = function(buttonWidget)
            EnsureToolbarIconHook(buttonWidget)
            ApplyCustomToolbarTexture(buttonWidget)
        end,
        onClick = function(_, _, button)
            if IsShiftKeyDown and IsShiftKeyDown() then
                if NS.OpenSettings then NS.OpenSettings() end
            elseif button == "RightButton" then
                if NS.ToggleMainWindow then NS.ToggleMainWindow() end
            else
                if NS.ToggleQuickWindow then NS.ToggleQuickWindow() end
            end
        end,
    }

    local ok = pcall(trp.toolbar.toolbarAddButton, buttonDef)
    if ok then
        toolbarRegistered = true
        if LibStub then
            local okLdb, ldb = pcall(LibStub.GetLibrary, LibStub, "LibDataBroker-1.1", true)
            if okLdb and ldb and ldb.GetDataObjectByName then
                local prefix = (trp.globals and trp.globals.addon_name_short) or "TRP3"
                local objName = prefix .. " \226\128\148 QuickRP Forever"
                local obj = ldb:GetDataObjectByName(objName)
                if obj then
                    obj.icon = CUSTOM_TOOLBAR_ICON
                end
            end
        end
    end
end

local function HookTRP3Workflow()
    local trp = _G.TRP3_API
    if type(trp) ~= "table" then return end

    NS.TRP3.RegisterToolbarButton()

    if not workflowHooked and trp.RegisterCallback and _G.TRP3_Addon and _G.TRP3_Addon.Events and _G.TRP3_Addon.Events.WORKFLOW_ON_LOADED then
        workflowHooked = true
        pcall(trp.RegisterCallback, _G.TRP3_Addon, _G.TRP3_Addon.Events.WORKFLOW_ON_LOADED, function()
            NS.TRP3.RegisterToolbarButton()
        end)
    end

    if not moduleRegistered and trp.module and trp.module.registerModule then
        local ok = pcall(trp.module.registerModule, {
            name = "QuickRP Forever",
            id = "quickrp_forever_trp3",
            version = 1,
            minVersion = 0,
            onInit = function()
                HookTRP3Workflow()
            end,
            onStart = function()
                NS.TRP3.RegisterToolbarButton()
            end,
        })
        if ok then
            moduleRegistered = true
        end
    end
end

HookTRP3Workflow()

local trpEventFrame = CreateFrame("Frame")
trpEventFrame:RegisterEvent("ADDON_LOADED")
trpEventFrame:RegisterEvent("PLAYER_LOGIN")
trpEventFrame:SetScript("OnEvent", function(_, event, loadedAddon)
    if event == "ADDON_LOADED" and loadedAddon ~= "totalRP3" and loadedAddon ~= addonName then
        return
    end
    HookTRP3Workflow()
end)
