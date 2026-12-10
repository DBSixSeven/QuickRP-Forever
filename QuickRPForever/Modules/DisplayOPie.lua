local _, NS = ...
local L = NS.L

-- =========================================================================
-- OPIE RADIAL RING & ACTIONBOOK ADAPTER (CONDITIONAL INTEGRATION)
-- =========================================================================
local DEFAULT_GROUP_ICON = "Interface\\Icons\\INV_Misc_Note_01"
local DEFAULT_FOLDER_ICON = "Interface\\Icons\\INV_Misc_Bag_08"
local MAIN_RING_NAME = "QuickRPForever"
local ACTION_TYPE_ID = "quickrp.group"
local CATEGORY_NAME = "QuickRP Forever"

local abInstance = nil
local abRegistered = false
local actionSlotCache = {}
local registeredSubRings = {}
local tokenOwners = {}
local pendingRefresh = false
local reportedSyncError = false

function NS.IsOPieAvailable()
    local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("OPie"))
        or (_G.OPie ~= nil)
        or (_G.OneRingLib ~= nil)
    return (loaded and (_G.OPie ~= nil or _G.OneRingLib ~= nil)) and true or false
end

local function SortItems(a, b)
    local oa = a.order or 999
    local ob = b.order or 999
    if oa ~= ob then return oa < ob end
    return (a.name or "") < (b.name or "")
end

local function SanitizeTokenPart(raw, fallback, maxLen)
    local clean = tostring(raw or ""):gsub("[^A-Za-z0-9]", "")
    if clean == "" then
        clean = fallback or "Item"
    end
    if maxLen and #clean > maxLen then
        clean = clean:sub(1, maxLen)
    end
    return clean
end

local function AllocateUniqueToken(ringName, prefix, rawId, usedInRing)
    local cleanId = SanitizeTokenPart(rawId, "Item", 26)
    local base = prefix .. "_" .. cleanId
    local candidate = base
    local suffix = 2
    while usedInRing[candidate] or (tokenOwners[candidate] and tokenOwners[candidate] ~= ringName) do
        candidate = base .. "_" .. suffix
        suffix = suffix + 1
    end
    usedInRing[candidate] = true
    tokenOwners[candidate] = ringName
    return candidate
end

local function GetGroupVisuals(grp)
    local firstEntry = grp and grp.texts and grp.texts[1]
    local ch = firstEntry and firstEntry.channel and tostring(firstEntry.channel):upper() or "EMOTE"
    local info = NS.CHANNEL_INFO and NS.CHANNEL_INFO[ch]
    local icon = (info and info.icon) or DEFAULT_GROUP_ICON
    local col = info and info.color
    local hex = (col and col.hex and #col.hex >= 8 and col.hex:sub(3, 8)) or "ffd100"
    local r = (col and col.r) or 1.0
    local g = (col and col.g) or 0.82
    local b = (col and col.b) or 0.0
    return icon, hex, r, g, b
end

local function GroupTooltip(tooltip, groupId)
    if not tooltip or not groupId then return end
    local grp = NS.FindItem and NS.FindItem(groupId)
    if not grp or grp.isFolder then
        tooltip:SetText(tostring(groupId), 1, 0.82, 0)
        return
    end

    tooltip:SetText(grp.name or tostring(groupId), 1, 0.82, 0)
    local modeText = (grp.mode == "SEQUENCE") and L.MODE_SEQUENTIAL or L.MODE_RANDOM
    local total = (grp.texts and #grp.texts) or 0
    tooltip:AddLine(string.format("%s (%d)", modeText, total), 0.75, 0.75, 0.75)

    if grp.texts and total > 0 then
        local limit = math.min(total, 4)
        for i = 1, limit do
            local line = grp.texts[i]
            if line and line.text and line.text ~= "" then
                local ch = line.channel or "EMOTE"
                local preview = line.text:gsub("[\r\n]+", " ")
                if #preview > 68 then
                    preview = preview:sub(1, 65) .. "..."
                end
                tooltip:AddLine(string.format("[%s] %s", ch, preview), 0.9, 0.9, 0.9, true)
            end
        end
        if total > limit then
            tooltip:AddLine(string.format("+%d more...", total - limit), 0.6, 0.6, 0.6)
        end
    end
end

local function GroupHint(groupId)
    local grp = groupId and NS.FindItem and NS.FindItem(groupId)
    if not grp or grp.isFolder then
        return false, 0, DEFAULT_GROUP_ICON, tostring(groupId or ""), 0
    end
    local icon = GetGroupVisuals(grp)
    local count = (grp.texts and #grp.texts) or 0
    return true, 0, icon, grp.name or tostring(groupId), count, 0, 0, GroupTooltip, groupId
end

local function CallGroup(groupId)
    if not groupId or not NS.TriggerGroup then return end
    NS.TriggerGroup(groupId)
end

local function CreateGroupAction(groupId)
    if type(groupId) ~= "string" or groupId == "" or not abInstance then
        return nil
    end
    if not actionSlotCache[groupId] then
        actionSlotCache[groupId] = abInstance:CreateActionSlot(GroupHint, groupId, "func", CallGroup, groupId)
    end
    return actionSlotCache[groupId]
end

local function DescribeGroupAction(groupId)
    local grp = groupId and NS.FindItem and NS.FindItem(groupId)
    local icon = (grp and GetGroupVisuals(grp)) or DEFAULT_GROUP_ICON
    local label = (grp and grp.name) or tostring(groupId or "")
    return CATEGORY_NAME, label, icon
end

local function AugmentOPieCategory(_, add)
    local prof = NS.GetProfile and NS.GetProfile()
    if not prof or not prof.items then return end

    local groups = {}
    for _, item in pairs(prof.items) do
        if item and not item.isFolder then
            table.insert(groups, item)
        end
    end
    table.sort(groups, SortItems)

    for _, grp in ipairs(groups) do
        add(ACTION_TYPE_ID, grp.id)
    end
end

local function EnsureActionBookRegistered()
    if abRegistered then
        return true
    end
    local opie = _G.OPie
    local abRoot = opie and opie.ActionBook
    if not abRoot or not abRoot.compatible then
        return false
    end

    local okCompat, ab = pcall(abRoot.compatible, abRoot, 2, 21)
    if not okCompat or not ab then
        return false
    end
    abInstance = ab

    local okType = pcall(ab.RegisterActionType, ab, ACTION_TYPE_ID, CreateGroupAction, DescribeGroupAction, 1)
    if not okType then
        -- If our action type is already registered from an earlier load pass, verify it resolves cleanly
        local okProbe = pcall(ab.GetActionDescription, ab, ACTION_TYPE_ID, "")
        if not okProbe then
            return false
        end
    end

    pcall(ab.AugmentCategory, ab, CATEGORY_NAME, AugmentOPieCategory)
    abRegistered = true
    return true
end

local function MakeGroupSlice(grp, sliceToken)
    local icon, hexColor = GetGroupVisuals(grp)
    local label = grp.name or grp.id or "Group"
    if abRegistered then
        return {
            ACTION_TYPE_ID,
            grp.id,
            sliceToken = sliceToken,
            label = label,
            icon = icon,
            c = hexColor,
        }
    end
    return {
        "macrotext",
        "/qrp trigger " .. tostring(grp.id or label),
        sliceToken = sliceToken,
        label = label,
        caption = label,
        icon = icon,
        c = hexColor,
    }
end

local function RegisterRingWithOPie(ringName, ringData)
    local opie = _G.OPie
    local oneRing = _G.OneRingLib
    if opie and opie.CustomRings and opie.CustomRings.SetExternalRing then
        return pcall(opie.CustomRings.SetExternalRing, opie.CustomRings, ringName, ringData)
    elseif opie and opie.RegisterRing then
        return pcall(opie.RegisterRing, opie, ringName, ringData)
    elseif oneRing and oneRing.CreateRing then
        return pcall(oneRing.CreateRing, oneRing, ringName, ringData)
    end
    return false, "No supported OPie ring registration API found"
end

NS.DisplayOPie = {
    Refresh = function()
        if not NS.IsOPieAvailable() then return end
        if InCombatLockdown and InCombatLockdown() then
            pendingRefresh = true
            return
        end

        local prof = NS.GetProfile and NS.GetProfile()
        if not prof or not prof.items then return end

        EnsureActionBookRegistered()

        local roots = {}
        local childrenByParent = {}

        for _, item in pairs(prof.items) do
            if not item.parentId or not prof.items[item.parentId] then
                table.insert(roots, item)
            else
                childrenByParent[item.parentId] = childrenByParent[item.parentId] or {}
                table.insert(childrenByParent[item.parentId], item)
            end
        end

        table.sort(roots, SortItems)
        for _, list in pairs(childrenByParent) do
            table.sort(list, SortItems)
        end

        local mainSlices = {
            name = CATEGORY_NAME,
            hotkey = "ALT-G",
            _u = "QRPFM",
            v = 1,
        }
        local usedMainTokens = {}
        local activeSubRings = {}
        local allOk = true
        local lastErr = nil

        for rootIdx, root in ipairs(roots) do
            if root.isFolder then
                local cleanFolderId = SanitizeTokenPart(root.id, "Folder" .. rootIdx, 24)
                local subRingName = "QuickRPFolder_" .. cleanFolderId
                local disambig = 2
                while activeSubRings[subRingName] do
                    subRingName = "QuickRPFolder_" .. cleanFolderId .. "_" .. disambig
                    disambig = disambig + 1
                end

                local subPrefix = "QRPF_" .. cleanFolderId
                local subSlices = {
                    name = "QuickRP: " .. (root.name or "Folder"),
                    internal = true,
                    _u = subPrefix,
                    v = 1,
                }
                local usedSubTokens = {}
                local children = childrenByParent[root.id] or {}
                for childIdx, child in ipairs(children) do
                    if not child.isFolder then
                        local childToken = AllocateUniqueToken(subRingName, subPrefix, child.id or ("G" .. childIdx), usedSubTokens)
                        table.insert(subSlices, MakeGroupSlice(child, childToken))
                    end
                end

                if #subSlices > 0 then
                    local okSub, errSub = RegisterRingWithOPie(subRingName, subSlices)
                    if okSub then
                        activeSubRings[subRingName] = true
                        registeredSubRings[subRingName] = true
                        local folderToken = AllocateUniqueToken(MAIN_RING_NAME, "QRPFR", root.id or ("F" .. rootIdx), usedMainTokens)
                        table.insert(mainSlices, {
                            "ring",
                            subRingName,
                            sliceToken = folderToken,
                            label = root.name or "Folder",
                            caption = root.name or "Folder",
                            icon = DEFAULT_FOLDER_ICON,
                            c = "ffd100",
                            embed = false,
                        })
                    else
                        allOk = false
                        lastErr = errSub
                    end
                end
            else
                local rootToken = AllocateUniqueToken(MAIN_RING_NAME, "QRPMG", root.id or ("G" .. rootIdx), usedMainTokens)
                table.insert(mainSlices, MakeGroupSlice(root, rootToken))
            end
        end

        for oldSubRing in pairs(registeredSubRings) do
            if not activeSubRings[oldSubRing] then
                RegisterRingWithOPie(oldSubRing, false)
                registeredSubRings[oldSubRing] = nil
            end
        end

        local okMain, errMain = RegisterRingWithOPie(MAIN_RING_NAME, mainSlices)
        if not okMain then
            allOk = false
            lastErr = errMain
        end

        if allOk then
            reportedSyncError = false
        elseif lastErr and not reportedSyncError then
            reportedSyncError = true
            print("|cffff5555[QuickRP Forever]|r OPie ring sync error: " .. tostring(lastErr))
        end

        if abRegistered and abInstance and abInstance.NotifyObservers then
            pcall(abInstance.NotifyObservers, abInstance, ACTION_TYPE_ID)
        end
    end,

    Toggle = function(self)
        if not NS.IsOPieAvailable() then
            print(L.MSG_OPIE_NOT_LOADED)
            if NS.DisplayWindow then
                NS.DisplayWindow:Toggle()
            end
            return
        end

        self:Refresh()

        if IsShiftKeyDown and IsShiftKeyDown() and NS.DisplayWindow then
            NS.DisplayWindow:Toggle()
            return
        end

        print(L.MSG_OPIE_READY)

        local opie = _G.OPie
        if opie and opie.GetRingInfo then
            local okInfo, _, _, ringMacro = pcall(opie.GetRingInfo, opie, MAIN_RING_NAME)
            if okInfo and ringMacro and ringMacro ~= "" then
                print(string.format("|cffaaaaaa[QuickRP Forever]|r OPie Default Key: |cffffffffALT-G|r  |  Macro: |cffffffff%s|r", ringMacro))
            end
        end

        if SlashCmdList and SlashCmdList["OPIE"] then
            pcall(SlashCmdList["OPIE"], "bindings")
        end
    end,
}

local opieEventFrame = CreateFrame("Frame")
opieEventFrame:RegisterEvent("PLAYER_LOGIN")
opieEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
opieEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
opieEventFrame:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_ENABLED" then
        if pendingRefresh then
            pendingRefresh = false
            NS.DisplayOPie:Refresh()
        end
        return
    end

    if not NS.IsOPieAvailable() then return end
    NS.DisplayOPie:Refresh()

    if event == "PLAYER_LOGIN" and C_Timer and C_Timer.After then
        C_Timer.After(0.2, function()
            if NS.DisplayOPie and NS.IsOPieAvailable() then
                NS.DisplayOPie:Refresh()
            end
        end)
    end
end)
