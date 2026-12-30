---@class QuickRPTextEntry
---@field text string
---@field channel string
---@field isFollowup? boolean

---@class QuickRPItem
---@field id string
---@field name string
---@field isFolder boolean
---@field parentId? string
---@field collapsed boolean
---@field order number
---@field mode? "RANDOM"|"SEQUENCE"
---@field lastIndex? number
---@field lastRootIndex? number
---@field activeChainRoot? number
---@field activeChainStep? number
---@field lastChannelIndex? table<string, number>
---@field texts? QuickRPTextEntry[]

---@class QuickRPGuildAutoSettings
---@field enabled boolean
---@field onJoin boolean
---@field onLogon boolean
---@field onLevelUp boolean
---@field onKeywords boolean
---@field useTimeOfDay boolean
---@field usePlayerClass boolean
---@field useTargetClass boolean
---@field suppressCombat boolean
---@field delaySec number
---@field playerCooldownMin number
---@field replyChance number
---@field keywords string

---@class QuickRPUnitInfo
---@field first string
---@field last string
---@field full string
---@field title string
---@field class string
---@field status string
---@field isOOC? boolean

---@class QuickRPForeverNS
---@field L table<string, string>
---@field db table
---@field [string] any

---@type string, QuickRPForeverNS
local addonName, NS = ...
local L = NS.L

function NS.DeepCopy(orig)
    if type(orig) ~= "table" then return orig end
    local copy = {}
    for k, v in pairs(orig) do
        copy[NS.DeepCopy(k)] = NS.DeepCopy(v)
    end
    return copy
end

function NS.GetProfile()
    return NS.db and NS.db.profile
end

-- =========================================================================
-- CHANNELS & VISUAL CONFIGURATION
-- =========================================================================
NS.CHANNELS = {"EMOTE", "SAY", "YELL", "PARTY", "GUILD", "RAID"}

NS.CHANNEL_INFO = {
    EMOTE = {
        label = L.CH_EMOTE,
        icon  = "Interface\\Icons\\INV_Misc_Book_09",
        color = { r = 1.00, g = 0.50, b = 0.25, hex = "ffff8040" },
    },
    SAY = {
        label = L.CH_SAY,
        icon  = "Interface\\Icons\\INV_Misc_Note_01",
        color = { r = 1.00, g = 1.00, b = 1.00, hex = "ffffffff" },
    },
    YELL = {
        label = L.CH_YELL,
        icon  = "Interface\\Icons\\Ability_Warrior_WarCry",
        color = { r = 1.00, g = 0.25, b = 0.25, hex = "ffff4040" },
    },
    PARTY = {
        label = L.CH_PARTY,
        icon  = "Interface\\Icons\\Spell_Holy_PrayerOfFortitude",
        color = { r = 0.67, g = 0.67, b = 1.00, hex = "ffaaaaff" },
    },
    GUILD = {
        label = L.CH_GUILD,
        icon  = "Interface\\Icons\\INV_Shirt_GuildTabard_01",
        color = { r = 0.25, g = 1.00, b = 0.25, hex = "ff40ff40" },
    },
    RAID = {
        label = L.CH_RAID,
        icon  = "Interface\\Icons\\INV_BannerPVP_01",
        color = { r = 1.00, g = 0.50, b = 0.00, hex = "ffff7f00" },
    },
}

-- Default template data loaded on clean install
NS.DefaultData = {
    minimapAngle = 220,
    selectedId = "grp_greetings",
    items = {
        ["folder_example"] = {
            id = "folder_example",
            name = L.DEF_FOLDER_NAME,
            isFolder = true,
            parentId = nil,
            collapsed = false,
            order = 1,
        },
        ["grp_greetings"] = {
            id = "grp_greetings",
            name = L.DEF_GREETINGS_NAME,
            isFolder = false,
            parentId = "folder_example",
            collapsed = false,
            order = 1,
            mode = "RANDOM",
            lastIndex = 0,
            texts = {
                { text = L.DEF_GREETING_1, channel = "EMOTE" },
                { text = L.DEF_GREETING_2, channel = "SAY" },
                { text = L.DEF_GREETING_3, channel = "EMOTE" },
            }
        },
        ["grp_combat"] = {
            id = "grp_combat",
            name = L.DEF_COMBAT_NAME,
            isFolder = false,
            parentId = "folder_example",
            collapsed = false,
            order = 2,
            mode = "SEQUENCE",
            lastIndex = 0,
            texts = {
                { text = L.DEF_COMBAT_1, channel = "EMOTE" },
                { text = L.DEF_COMBAT_2, channel = "YELL" },
            }
        },
        ["grp_emotes"] = {
            id = "grp_emotes",
            name = L.DEF_EMOTES_NAME,
            isFolder = false,
            parentId = nil,
            collapsed = false,
            order = 2,
            mode = "RANDOM",
            lastIndex = 0,
            texts = {
                { text = L.DEF_EMOTE_1, channel = "EMOTE" },
                { text = L.DEF_EMOTE_2, channel = "EMOTE" },
            }
        }
    }
}

-- =========================================================================
-- BASE64 ENCODING & DECODING (PURE LUA FOR IMPORT / EXPORT)
-- =========================================================================
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

function NS.Base64Encode(data)
    local sub = string.sub
    return ((data:gsub(".", function(x)
        local r, b = "", x:byte()
        for i = 8, 1, -1 do r = r .. (b % 2 ^ i - b % 2 ^ (i - 1) > 0 and "1" or "0") end
        return r
    end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(x)
        if #x < 6 then return "" end
        local c = 0
        for i = 1, 6 do c = c + (x:sub(i, i) == "1" and 2 ^ (6 - i) or 0) end
        return sub(B64, c + 1, c + 1)
    end) .. ({ "", "==", "=" })[#data % 3 + 1])
end

function NS.Base64Decode(data)
    data = data:gsub("[^" .. B64 .. "=]", "")
    return (data:gsub(".", function(x)
        if x == "=" then return "" end
        local r, f = "", (B64:find(x, 1, true) - 1)
        for i = 6, 1, -1 do r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0") end
        return r
    end):gsub("%d%d%d%d%d%d%d%d", function(x)
        local c = 0
        for i = 1, 8 do c = c + (x:sub(i, i) == "1" and 2 ^ (8 - i) or 0) end
        return string.char(c)
    end))
end

-- =========================================================================
-- NAME PARSER & CHAT TRANSMISSION
-- =========================================================================
local function IsSecret(v)
    return issecretvalue and issecretvalue(v) and true or false
end

local function ParseUnitNames(unit, fallback)
    local rawName = UnitName and UnitName(unit)
    if not rawName or IsSecret(rawName) or rawName == "" then return fallback, fallback, fallback end

    local cleanName = rawName:match("^([^%-]+)") or rawName
    cleanName = strtrim(cleanName)

    local first, last = cleanName:match("^([^%s]+)%s+(.+)$")
    if first and last then
        return first, last, cleanName
    else
        return cleanName, cleanName, cleanName
    end
end

local VALID_BLIZZ_CHANNELS = {
    EMOTE = true,
    SAY = true,
    YELL = true,
    PARTY = true,
    GUILD = true,
    RAID = true,
}

local lastChatSendTime = 0

local function GetClockNow()
    return (GetTimePreciseSec and GetTimePreciseSec()) or (GetTime and GetTime()) or 0
end

local function NormalizeDialogueQuotes(text)
    if type(text) ~= "string" then return "" end
    -- Normalize typographic smart quotes and guillemets to ASCII quotes for Listener's dialogue parser
    text = text:gsub("\226\128\156", '"')
    text = text:gsub("\226\128\157", '"')
    text = text:gsub("\226\128\158", '"')
    text = text:gsub("\194\171", '"')
    text = text:gsub("\194\187", '"')
    text = text:gsub("\226\128\152", "'")
    text = text:gsub("\226\128\153", "'")
    text = text:gsub("\226\128\154", "'")
    text = text:gsub("[\r\n]+", " ")
    return strtrim(text)
end

function NS.IsChatThrottled()
    local prof = NS.GetProfile()
    if prof and prof.chatThrottle == false then
        return false
    end
    local delay = (prof and tonumber(prof.chatThrottleDelay)) or 0.5
    if delay <= 0 then
        return false
    end
    return (GetClockNow() - lastChatSendTime) < delay
end

local tokenMap = {}

local function ReplacePlaceholders(rawText, contextOverride)
    local text = NormalizeDialogueQuotes(rawText)
    if text == "" or not text:find("%", 1, true) then
        return text
    end

    local pInfo, tInfo
    local rawPClass = UnitClass and select(1, UnitClass("player"))
    local pClassFallback = (not IsSecret(rawPClass) and rawPClass) or ""
    if NS.TRP3 and NS.TRP3.GetUnitInfo then
        pInfo = NS.TRP3.GetUnitInfo("player", "")
        tInfo = NS.TRP3.GetUnitInfo("target", L.TARGET_FALLBACK)
    else
        local pFirst, pLast, pFull = ParseUnitNames("player", "")
        local tFirst, tLast, tFull = ParseUnitNames("target", L.TARGET_FALLBACK)
        local rawTClass = (UnitExists and UnitExists("target") and UnitClass) and select(1, UnitClass("target"))
        local tClassFallback = (not IsSecret(rawTClass) and rawTClass) or tFull
        pInfo = { first = pFirst, last = pLast, full = pFull, title = pFull, class = pClassFallback }
        tInfo = { first = tFirst, last = tLast, full = tFull, title = tFull, class = tClassFallback, status = "IC" }
    end

    if type(contextOverride) == "table" then
        tInfo = {
            first  = contextOverride.targetFirst or tInfo.first,
            last   = contextOverride.targetLast or tInfo.last,
            full   = contextOverride.targetFull or tInfo.full,
            title  = contextOverride.targetTitle or tInfo.title,
            class  = contextOverride.targetClass or tInfo.class,
            status = contextOverride.targetStatus or tInfo.status,
        }
    end

    local rawPLevel = UnitLevel and UnitLevel("player")
    local pLevel = (not IsSecret(rawPLevel) and rawPLevel) and tostring(rawPLevel) or ""
    local rawTargetLvl = UnitExists and UnitExists("target") and UnitLevel and UnitLevel("target")
    local tLevelRaw = (type(contextOverride) == "table" and contextOverride.targetLevel)
        or (not IsSecret(rawTargetLvl) and rawTargetLvl)
    local tLevel = (tLevelRaw and not IsSecret(tLevelRaw) and tonumber(tLevelRaw) and tonumber(tLevelRaw) > 0) and tostring(tLevelRaw) or ""
    local todWord = (type(contextOverride) == "table" and contextOverride.timeOfDay)
        or (NS.GetTimeOfDayWord and NS.GetTimeOfDayWord())
        or L.TOD_MORNING
        or "day"

    tokenMap["%pf"] = pInfo.first or ""
    tokenMap["%pl"] = pInfo.last or ""
    tokenMap["%pt"] = pInfo.title or pInfo.full or ""
    tokenMap["%pc"] = pInfo.class or pClassFallback
    tokenMap["%pv"] = pLevel
    tokenMap["%p"]  = pInfo.full or ""
    tokenMap["%tf"] = tInfo.first or L.TARGET_FALLBACK
    tokenMap["%tl"] = tInfo.last or L.TARGET_FALLBACK
    tokenMap["%tt"] = tInfo.title or tInfo.full or L.TARGET_FALLBACK
    tokenMap["%tc"] = tInfo.class or L.TARGET_FALLBACK
    tokenMap["%tr"] = tInfo.status or "IC"
    tokenMap["%tv"] = tLevel
    tokenMap["%t"]  = tInfo.full or L.TARGET_FALLBACK

    text = text:gsub("%%[tT][oO][dD]", todWord)
    return (text:gsub("%%[pt][fltcrv]?", tokenMap))
end

function NS.FormatMessage(rawText, contextOverride)
    return ReplacePlaceholders(rawText, contextOverride)
end

local CHAT_PAUSE_SECONDS = 60
local ROSTER_PAUSE_SECONDS = 60
local chatBlockedUntil = 0
local rosterBlockedUntil = 0
local inSendLine = false
local sendBlocked = false
local blockTracker = CreateFrame("Frame")
blockTracker:RegisterEvent("ADDON_ACTION_BLOCKED")
blockTracker:RegisterEvent("ADDON_ACTION_FORBIDDEN")
blockTracker:SetScript("OnEvent", function(_, _, blockedAddon, blockedAction)
    if IsSecret(blockedAddon) or (blockedAddon ~= addonName and blockedAddon ~= nil) then
        return
    end
    local actionStr = (not IsSecret(blockedAction) and type(blockedAction) == "string") and blockedAction or ""
    if actionStr:find("GuildRoster", 1, true) then
        rosterBlockedUntil = GetClockNow() + ROSTER_PAUSE_SECONDS
    end
    if inSendLine or actionStr:find("SendChatMessage", 1, true) or actionStr:find("SendAddonMessage", 1, true) then
        sendBlocked = true
        chatBlockedUntil = GetClockNow() + CHAT_PAUSE_SECONDS
    end
end)

local function IsRestrictedFlagTrue(fn, ...)
    if type(fn) ~= "function" then return false end
    local ok, val = pcall(fn, ...)
    return ok and not IsSecret(val) and val == true
end

function NS.IsGuildRosterBlocked()
    return rosterBlockedUntil > GetClockNow()
end

function NS.IsChatLocked()
    if chatBlockedUntil > GetClockNow() then
        return true, "blocked"
    end
    if C_ChatInfo and IsRestrictedFlagTrue(C_ChatInfo.InChatMessagingLockdown) then
        return true, "lockdown"
    end
    local restricted = C_RestrictedActions
    if type(restricted) == "table" then
        ---@type table<string, any>?
        local types = Enum and Enum.AddOnRestrictionType
        if type(types) == "table" and type(restricted.IsAddOnRestrictionActive) == "function" then
            local chatType = types["Chat"]
            local encounterType = types["Encounter"]
            if chatType ~= nil and IsRestrictedFlagTrue(restricted.IsAddOnRestrictionActive, chatType) then
                return true, "lockdown"
            end
            if encounterType ~= nil and IsRestrictedFlagTrue(restricted.IsAddOnRestrictionActive, encounterType) then
                return true, "lockdown"
            end
        end
        if IsRestrictedFlagTrue(restricted.IsInRestrictedInstance) then
            return true, "lockdown"
        end
        if IsRestrictedFlagTrue(restricted.IsInRestrictedCombat) then
            return true, "lockdown"
        end
    end
    return false, nil
end

function NS.ClearChatBlock()
    chatBlockedUntil = 0
end

function NS.SendLine(entry, channelOverride, contextOverride, isAuto)
    if not entry or not entry.text or entry.text == "" then return false, false end
    if NS.IsChatThrottled() then return false, false end

    if not isAuto then
        NS.ClearChatBlock()
    end
    local isLocked, lockReason = NS.IsChatLocked()
    if isLocked and (isAuto or lockReason == "lockdown") then
        return false, true
    end

    local ch = entry.channel or "EMOTE"
    if type(channelOverride) == "string" and channelOverride ~= "" and channelOverride:upper() ~= "DEFAULT" then
        ch = channelOverride:upper()
    else
        ch = tostring(ch):upper()
    end
    if not VALID_BLIZZ_CHANNELS[ch] then
        ch = "EMOTE"
    end

    local prof = NS.GetProfile()
    if prof and prof.warnOOC and (ch == "EMOTE" or ch == "SAY" or ch == "YELL") and NS.TRP3 and NS.TRP3.IsTargetOOC and NS.TRP3.IsTargetOOC() then
        local tInfo = NS.TRP3.GetUnitInfo("target", L.TARGET_FALLBACK)
        print(string.format(L.MSG_OOC_WARNING, tInfo.full or L.TARGET_FALLBACK))
    end

    local msg = ReplacePlaceholders(entry.text, contextOverride)
    if msg == "" then return false, false end

    if ch == "PARTY" and (not IsInGroup or not IsInGroup()) then ch = "SAY" end
    if ch == "RAID" and (not IsInRaid or not IsInRaid()) then ch = "SAY" end
    if ch == "GUILD" and (not IsInGuild or not IsInGuild()) then ch = "SAY" end

    local sendChat = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    if not sendChat then return false, false end

    sendBlocked = false
    inSendLine = true
    local ok = pcall(sendChat, msg, ch)
    inSendLine = false
    if ok and not sendBlocked then
        lastChatSendTime = GetClockNow()
        return true, false
    end
    return false, sendBlocked
end

-- Find an item by ID, "Folder/Group" path, or name (case-insensitive)
function NS.FindItem(identifier)
    local prof = NS.GetProfile()
    if not prof or not prof.items or identifier == nil then return nil end

    local idStr = strtrim(tostring(identifier))
    if idStr == "" then return nil end

    if prof.items[idStr] then
        return prof.items[idStr]
    end

    local folderPart, groupPart = idStr:match("^([^/]+)/(.+)$")
    if folderPart and groupPart then
        local folderLower = strtrim(folderPart):lower()
        local groupLower = strtrim(groupPart):lower()
        local matchingFolderIds = {}
        for _, it in pairs(prof.items) do
            if it.isFolder and it.name and strtrim(it.name):lower() == folderLower then
                matchingFolderIds[it.id] = true
            end
        end
        for _, it in pairs(prof.items) do
            if not it.isFolder and it.parentId and matchingFolderIds[it.parentId] and it.name and strtrim(it.name):lower() == groupLower then
                return it
            end
        end
    end

    local lower = idStr:lower()
    local fallbackFolder = nil
    for _, it in pairs(prof.items) do
        if it.name and strtrim(it.name):lower() == lower then
            if not it.isFolder then
                return it
            end
            fallbackFolder = fallbackFolder or it
        end
    end
    return fallbackFolder
end

function NS.HasChainedSteps(grp)
    if not grp or grp.isFolder or not grp.texts then return false end
    for i = 2, #grp.texts do
        if grp.texts[i] and grp.texts[i].isFollowup then
            return true
        end
    end
    return false
end

function NS.GetStepDisplayNumber(grp, targetIdx)
    if not grp or not grp.texts or not targetIdx or targetIdx < 1 then
        return 1, 0
    end
    local rootNum = 0
    local subNum = 0
    for i = 1, math.min(targetIdx, #grp.texts) do
        local entry = grp.texts[i]
        if i == 1 or not (entry and entry.isFollowup) then
            rootNum = rootNum + 1
            subNum = 0
        else
            subNum = subNum + 1
        end
    end
    return rootNum, subNum
end

function NS.GetNextChainInfo(grp)
    if not grp or grp.isFolder or grp.mode == "SEQUENCE" or not grp.texts then
        return nil
    end
    local rootIdx = grp.activeChainRoot
    if not rootIdx or rootIdx < 1 or rootIdx > #grp.texts then
        return nil
    end
    local curStep = grp.activeChainStep or rootIdx
    local nextIdx = curStep + 1
    local count = #grp.texts
    if nextIdx > count or not (grp.texts[nextIdx] and grp.texts[nextIdx].isFollowup) then
        return nil
    end
    local chainEnd = nextIdx
    while chainEnd + 1 <= count and grp.texts[chainEnd + 1] and grp.texts[chainEnd + 1].isFollowup do
        chainEnd = chainEnd + 1
    end
    local rootNum, subNum = NS.GetStepDisplayNumber(grp, nextIdx)
    return nextIdx, rootNum, subNum, (chainEnd - rootIdx)
end

function NS.ResetGroupProgress(grp)
    if not grp or grp.isFolder then return end
    grp.lastIndex = 0
    grp.lastRootIndex = nil
    grp.activeChainRoot = nil
    grp.activeChainStep = nil
    grp.lastChannelIndex = {}
end

local rootScratch = {}

function NS.TriggerGroup(identifier, channelFilter, stepIndex, stepMode, channelOverride)
    local grp = NS.FindItem(identifier)
    if not grp or grp.isFolder or not grp.texts or #grp.texts == 0 then
        print(string.format(L.MSG_GROUP_EMPTY, tostring(identifier)))
        return false
    end

    if NS.IsChatThrottled() then
        return false
    end

    if type(stepMode) == "string" and stepMode:upper() == "RESET" then
        NS.ResetGroupProgress(grp)
    end

    local explicitStep = tonumber(stepIndex)
    if explicitStep and explicitStep >= 1 then
        local targetIdx = math.min(#grp.texts, math.max(1, math.floor(explicitStep)))
        grp.lastIndex = targetIdx
        grp.activeChainRoot = nil
        grp.activeChainStep = nil
        local sent = NS.SendLine(grp.texts[targetIdx], channelOverride)
        if NS.RefreshMainWindow then NS.RefreshMainWindow() end
        if NS.RefreshQuickWindow then NS.RefreshQuickWindow() end
        return sent
    end

    if channelFilter then
        local matching = {}
        for i, entry in ipairs(grp.texts) do
            if (entry.channel or "EMOTE") == channelFilter then
                table.insert(matching, i)
            end
        end
        if #matching == 0 then return false end

        local chosenPos = 1
        if #matching > 1 then
            grp.lastChannelIndex = grp.lastChannelIndex or {}
            local lastIdx = grp.lastChannelIndex[channelFilter]
            if grp.mode == "SEQUENCE" then
                local nextPos = 1
                if lastIdx then
                    for pos, idx in ipairs(matching) do
                        if idx == lastIdx then
                            nextPos = pos + 1
                            break
                        end
                    end
                    if nextPos > #matching then nextPos = 1 end
                end
                chosenPos = nextPos
            else
                repeat
                    chosenPos = math.random(1, #matching)
                until matching[chosenPos] ~= lastIdx
            end
        end

        local chosenIndex = matching[chosenPos]
        grp.lastChannelIndex = grp.lastChannelIndex or {}
        grp.lastChannelIndex[channelFilter] = chosenIndex
        grp.lastIndex = chosenIndex
        local sent = NS.SendLine(grp.texts[chosenIndex], channelOverride)

        if NS.RefreshMainWindow then NS.RefreshMainWindow() end
        if NS.RefreshQuickWindow then NS.RefreshQuickWindow() end
        return sent
    end

    local index = 1
    local total = #grp.texts
    if total > 1 then
        if grp.mode == "SEQUENCE" then
            grp.activeChainRoot = nil
            grp.activeChainStep = nil
            index = (grp.lastIndex or 0) + 1
            if index > total then index = 1 end
        else
            local nextChainIdx = NS.GetNextChainInfo(grp)
            if nextChainIdx then
                index = nextChainIdx
                if index + 1 <= total and grp.texts[index + 1] and grp.texts[index + 1].isFollowup then
                    grp.activeChainStep = index
                else
                    grp.activeChainRoot = nil
                    grp.activeChainStep = nil
                end
            else
                wipe(rootScratch)
                for i = 1, total do
                    if i == 1 or not (grp.texts[i] and grp.texts[i].isFollowup) then
                        table.insert(rootScratch, i)
                    end
                end
                local rootCount = #rootScratch
                local chosenRoot = rootScratch[1] or 1
                if rootCount > 1 then
                    local lastRoot = grp.lastRootIndex
                    local attempts = 0
                    repeat
                        chosenRoot = rootScratch[math.random(1, rootCount)]
                        attempts = attempts + 1
                    until chosenRoot ~= lastRoot or attempts >= 8
                end
                grp.lastRootIndex = chosenRoot
                index = chosenRoot
                if index + 1 <= total and grp.texts[index + 1] and grp.texts[index + 1].isFollowup then
                    grp.activeChainRoot = index
                    grp.activeChainStep = index
                else
                    grp.activeChainRoot = nil
                    grp.activeChainStep = nil
                end
            end
        end
    else
        grp.activeChainRoot = nil
        grp.activeChainStep = nil
    end

    grp.lastIndex = index
    local sent = NS.SendLine(grp.texts[index], channelOverride)

    if NS.RefreshMainWindow then NS.RefreshMainWindow() end
    if NS.RefreshQuickWindow then NS.RefreshQuickWindow() end
    return sent
end

-- =========================================================================
-- HIERARCHY TREE HELPER (FOLDERS & GROUPS WITH INDENTATION & ORDERING)
-- =========================================================================
local function ItemSort(a, b)
    if a.isFolder ~= b.isFolder then
        return a.isFolder and not b.isFolder
    end
    if (a.order or 1) ~= (b.order or 1) then
        return (a.order or 1) < (b.order or 1)
    end
    return (a.name or "") < (b.name or "")
end

function NS.GetOrderedSidebarTree()
    local prof = NS.GetProfile()
    if not prof or not prof.items then return {} end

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

    table.sort(roots, ItemSort)
    for _, list in pairs(childrenByParent) do
        table.sort(list, ItemSort)
    end

    local tree = {}
    for _, root in ipairs(roots) do
        table.insert(tree, { item = root, depth = 0 })
        if root.isFolder and not root.collapsed then
            local kids = childrenByParent[root.id]
            if kids then
                for _, kid in ipairs(kids) do
                    table.insert(tree, { item = kid, depth = 1 })
                end
            end
        end
    end

    return tree
end
