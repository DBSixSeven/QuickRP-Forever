local _, NS = ...
local L = NS.L

-- =========================================================================
-- LISTENER & TOTAL RP 3 EXTENDED BRIDGE
-- =========================================================================
NS.TRP3Extended = {}

local QuickRP = _G.QuickRP or {}
_G.QuickRP = QuickRP

-- Public API: Supports both QuickRP:TriggerGroup(id, stepIndex, channelOverride, stepMode)
-- and QuickRP.TriggerGroup(id, stepIndex, channelOverride, stepMode)
function QuickRP.TriggerGroup(arg1, arg2, arg3, arg4, arg5)
    local identifier, stepIndex, channelOverride, stepMode
    if arg1 == QuickRP then
        identifier, stepIndex, channelOverride, stepMode = arg2, arg3, arg4, arg5
    else
        identifier, stepIndex, channelOverride, stepMode = arg1, arg2, arg3, arg4
    end
    if not identifier or not NS.TriggerGroup then
        return false
    end
    local ok, sent = pcall(NS.TriggerGroup, identifier, nil, stepIndex, stepMode, channelOverride)
    return ok and sent and true or false
end

function QuickRP.ResetGroup(arg1, arg2)
    local identifier = (arg1 == QuickRP) and arg2 or arg1
    if not identifier or not NS.FindItem then
        return false
    end
    local grp = NS.FindItem(identifier)
    if not grp or grp.isFolder then
        return false
    end
    grp.lastIndex = 0
    grp.lastChannelIndex = {}
    if NS.RefreshMainWindow then
        pcall(NS.RefreshMainWindow)
    end
    return true
end

function NS.TRP3Extended.IsAvailable()
    return type(_G.TRP3_API) == "table" and type(_G.TRP3_API.extended) == "table"
end

function NS.TRP3Extended.IsListenerAvailable()
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "Listener")
        if ok and loaded then return true end
    end
    return type(_G.ListenerAddon) == "table" or type(_G.Listener) == "table"
end

local effectRegistered = false

local function ResolveExtendedArg(val, eArgs)
    if val == nil then return nil end
    local trp = _G.TRP3_API
    if type(val) == "string" and type(trp) == "table" and trp.script and trp.script.parseArgs then
        local ok, parsed = pcall(trp.script.parseArgs, val, eArgs)
        if ok and parsed ~= nil then
            return parsed
        end
    end
    return val
end

local function ExecuteQuickRPEffect(_, cArgs, eArgs)
    if type(cArgs) ~= "table" then return 0 end

    local rawGroup = ResolveExtendedArg(cArgs[1], eArgs)
    local rawMode = ResolveExtendedArg(cArgs[2], eArgs) or "NEXT"
    local rawChannel = ResolveExtendedArg(cArgs[3], eArgs) or "DEFAULT"

    local groupId = strtrim(tostring(rawGroup or ""))
    if groupId == "" then return 0 end

    local stepIndex = nil
    local stepMode = "NEXT"
    local numericStep = tonumber(rawMode)
    if numericStep and numericStep >= 1 then
        stepIndex = math.floor(numericStep)
    elseif type(rawMode) == "string" and rawMode ~= "" then
        stepMode = rawMode:upper()
    end

    local chOverride = nil
    if type(rawChannel) == "string" then
        local trimmed = strtrim(rawChannel):upper()
        if trimmed ~= "" and trimmed ~= "DEFAULT" then
            chOverride = trimmed
        end
    end

    pcall(QuickRP.TriggerGroup, QuickRP, groupId, stepIndex, chOverride, stepMode)
    return 0
end

local function BuildEffectDefinition()
    return {
        id = "quickrp_fire_group",
        title = L.TRP3_EXT_EFFECT_TITLE,
        description = L.TRP3_EXT_EFFECT_DESC,
        secured = false,
        cArgs = {
            {
                title = L.TRP3_EXT_ARG_GROUP,
                type = "string",
                default = "",
            },
            {
                title = L.TRP3_EXT_ARG_MODE,
                type = "string",
                default = "NEXT",
            },
            {
                title = L.TRP3_EXT_ARG_CHANNEL,
                type = "string",
                default = "DEFAULT",
            },
        },
        method = ExecuteQuickRPEffect,
        getCArgsText = function(cArgs)
            if type(cArgs) ~= "table" then return "" end
            local g = tostring(cArgs[1] or "?")
            local m = tostring(cArgs[2] or "NEXT")
            local c = tostring(cArgs[3] or "DEFAULT")
            return string.format("%s [%s, %s]", g, m, c)
        end,
    }
end

local extWorkflowHooked = false
local extModuleRegistered = false

function NS.TRP3Extended.RegisterEffect()
    if effectRegistered then return true end
    if not NS.TRP3Extended.IsAvailable() then return false end

    local trp = _G.TRP3_API
    local effectDef = BuildEffectDefinition()

    if trp.script and type(trp.script.registerEffects) == "function" then
        local ok = pcall(trp.script.registerEffects, { quickrp_fire_group = effectDef })
        if ok then
            effectRegistered = true
            return true
        end
    end

    if trp.extended and type(trp.extended.registerEffects) == "function" then
        local ok = pcall(trp.extended.registerEffects, { quickrp_fire_group = effectDef })
        if ok then
            effectRegistered = true
            return true
        end
    end

    local candidates = {
        trp.script and trp.script.registerEffect,
        trp.extended and trp.extended.registerEffect,
        trp.extended and trp.extended.tools and trp.extended.tools.registerEffect,
    }

    for _, fn in ipairs(candidates) do
        if type(fn) == "function" then
            local ok = pcall(fn, "quickrp_fire_group", effectDef)
            if ok then
                effectRegistered = true
                return true
            end
        end
    end

    return false
end

local function HookExtendedWorkflow()
    local trp = _G.TRP3_API
    if type(trp) ~= "table" then return end

    NS.TRP3Extended.RegisterEffect()

    if not extWorkflowHooked and trp.RegisterCallback and _G.TRP3_Addon and _G.TRP3_Addon.Events and _G.TRP3_Addon.Events.WORKFLOW_ON_LOADED then
        extWorkflowHooked = true
        pcall(trp.RegisterCallback, _G.TRP3_Addon, _G.TRP3_Addon.Events.WORKFLOW_ON_LOADED, function()
            NS.TRP3Extended.RegisterEffect()
        end)
    end

    if not extModuleRegistered and trp.module and type(trp.module.registerModule) == "function" then
        local ok = pcall(trp.module.registerModule, {
            name = "QuickRP Forever Extended Bridge",
            id = "quickrp_forever_extended",
            version = 1,
            minVersion = 0,
            onInit = function()
                HookExtendedWorkflow()
            end,
            onStart = function()
                NS.TRP3Extended.RegisterEffect()
            end,
        })
        if ok then
            extModuleRegistered = true
        end
    end
end

HookExtendedWorkflow()

local extEventFrame = CreateFrame("Frame")
extEventFrame:RegisterEvent("PLAYER_LOGIN")
extEventFrame:RegisterEvent("ADDON_LOADED")
extEventFrame:SetScript("OnEvent", function(_, event, loadedName)
    if event == "ADDON_LOADED" and loadedName ~= "totalRP3_Extended" and loadedName ~= "TotalRP3_Extended" and loadedName ~= "totalRP3" then
        return
    end
    HookExtendedWorkflow()
end)
