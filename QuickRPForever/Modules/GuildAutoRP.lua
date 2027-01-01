local _, NS = ...
local L = NS.L

-- =========================================================================
-- AUTOMATED GUILD ROLEPLAY & EVENT RESPONDER MODULE
-- =========================================================================
NS.GuildAutoDefaults = {
    enabled = false,
    onJoin = true,
    onLogon = true,
    onLevelUp = true,
    onKeywords = true,
    useTimeOfDay = true,
    usePlayerClass = true,
    useTargetClass = true,
    suppressCombat = true,
    delaySec = 3,
    playerCooldownMin = 30,
    replyChance = 100,
    keywords = "morning, good morning, gm, afternoon, good afternoon, evening, good evening, good night, goodnight, gn, hello, hi, hey, greetings, well met, ahoy, o/, \\o, o7",
}

function NS.GetGuildAutoSettings()
    local prof = NS.GetProfile()
    if not prof then return NS.GuildAutoDefaults end
    if type(prof.guildAuto) ~= "table" then
        prof.guildAuto = NS.DeepCopy(NS.GuildAutoDefaults)
    else
        for k, v in pairs(NS.GuildAutoDefaults) do
            if prof.guildAuto[k] == nil then
                prof.guildAuto[k] = v
            end
        end
    end
    return prof.guildAuto
end

-- =========================================================================
-- TIME OF DAY HELPERS
-- =========================================================================
function NS.GetTimeOfDayBucket()
    local hour = nil
    if date then
        local ok, d = pcall(date, "*t")
        if ok and type(d) == "table" and d.hour then
            hour = tonumber(d.hour)
        end
    end
    if not hour and GetGameTime then
        local h = GetGameTime()
        hour = tonumber(h)
    end
    hour = hour or 12

    if hour >= 5 and hour < 12 then
        return "MORNING"
    elseif hour >= 12 and hour < 18 then
        return "AFTERNOON"
    elseif hour >= 18 and hour < 23 then
        return "EVENING"
    else
        return "NIGHT"
    end
end

function NS.GetTimeOfDayWord(bucket)
    local b = bucket or NS.GetTimeOfDayBucket()
    if b == "MORNING" then
        return L.TOD_MORNING or "morning"
    elseif b == "AFTERNOON" then
        return L.TOD_AFTERNOON or "afternoon"
    elseif b == "EVENING" then
        return L.TOD_EVENING or "evening"
    else
        return L.TOD_NIGHT or "night"
    end
end

-- =========================================================================
-- SPEAKER CLASS FLAVOR & BUILT-IN POOLS
-- =========================================================================
local CLASS_KEY_PREFIX = {
    WARRIOR     = "WARRIOR",
    PALADIN     = "PALADIN",
    HUNTER      = "HUNTER",
    ROGUE       = "ROGUE",
    PRIEST      = "PRIEST",
    DEATHKNIGHT = "DK",
    SHAMAN      = "SHAMAN",
    MAGE        = "MAGE",
    WARLOCK     = "WARLOCK",
    MONK        = "MONK",
    DRUID       = "DRUID",
    DEMONHUNTER = "DH",
    EVOKER      = "EVOKER",
}

local function GetPlayerClassFile()
    if UnitClass then
        local _, classFile = UnitClass("player")
        if classFile and CLASS_KEY_PREFIX[classFile] then
            return classFile
        end
    end
    return nil
end

local function GetClassLineForCategory(classFile, category)
    local prefix = classFile and CLASS_KEY_PREFIX[classFile]
    if not prefix then return nil end
    local key = "GA_CLS_" .. prefix .. "_" .. category
    local val = L[key]
    if type(val) == "string" and val ~= "" and val ~= key then
        return val
    end
    return nil
end

local cachedClassLinesSet = nil
local cachedClassLinesLocale = nil

local function BuildAllClassLinesSet()
    local loc = (NS.GetActiveLocale and NS.GetActiveLocale()) or "enUS"
    if cachedClassLinesSet and cachedClassLinesLocale == loc then
        return cachedClassLinesSet
    end
    local set = {}
    local cats = { "WELCOME", "LOGON", "LEVEL", "GREET" }
    for _, prefix in pairs(CLASS_KEY_PREFIX) do
        for _, cat in ipairs(cats) do
            local key = "GA_CLS_" .. prefix .. "_" .. cat
            local val = L[key]
            if type(val) == "string" and val ~= "" and val ~= key then
                set[val] = true
            end
        end
    end
    cachedClassLinesSet = set
    cachedClassLinesLocale = loc
    return set
end

local function GetBuiltInPool(eventType, todBucket)
    local list = {}
    local pClassFile = GetPlayerClassFile()

    if eventType == "JOIN" then
        table.insert(list, L.GA_GEN_WELCOME_1)
        table.insert(list, L.GA_GEN_WELCOME_2)
        table.insert(list, L.GA_TCLS_WELCOME_1)
        table.insert(list, L.GA_TCLS_WELCOME_2)
        local clsLine = GetClassLineForCategory(pClassFile, "WELCOME")
        if clsLine then table.insert(list, clsLine) end
    elseif eventType == "LOGON" then
        table.insert(list, L.GA_GEN_LOGON_1)
        table.insert(list, L.GA_GEN_LOGON_2)
        table.insert(list, L.GA_TOD_LOGON_1)
        table.insert(list, L.GA_TCLS_LOGON_1)
        local clsLine = GetClassLineForCategory(pClassFile, "LOGON")
        if clsLine then table.insert(list, clsLine) end
    elseif eventType == "LEVELUP" then
        table.insert(list, L.GA_GEN_LEVEL_1)
        table.insert(list, L.GA_GEN_LEVEL_2)
        table.insert(list, L.GA_TCLS_LEVEL_1)
        table.insert(list, L.GA_TCLS_LEVEL_2)
        local clsLine = GetClassLineForCategory(pClassFile, "LEVEL")
        if clsLine then table.insert(list, clsLine) end
    else -- KEYWORD
        local b = todBucket or "ANYTIME"
        if b == "MORNING" then
            table.insert(list, L.GA_MORNING_1)
            table.insert(list, L.GA_MORNING_2)
            table.insert(list, L.GA_TCLS_MORNING)
        elseif b == "AFTERNOON" then
            table.insert(list, L.GA_AFTERNOON_1)
            table.insert(list, L.GA_AFTERNOON_2)
            table.insert(list, L.GA_TCLS_AFTERNOON)
        elseif b == "EVENING" then
            table.insert(list, L.GA_EVENING_1)
            table.insert(list, L.GA_EVENING_2)
            table.insert(list, L.GA_TCLS_EVENING)
        elseif b == "NIGHT" then
            table.insert(list, L.GA_NIGHT_1)
            table.insert(list, L.GA_NIGHT_2)
            table.insert(list, L.GA_TCLS_NIGHT)
        else
            table.insert(list, L.GA_ANYTIME_1)
            table.insert(list, L.GA_ANYTIME_2)
            table.insert(list, L.GA_TCLS_ANYTIME)
        end
        local clsLine = GetClassLineForCategory(pClassFile, "GREET")
        if clsLine then table.insert(list, clsLine) end
    end

    return list
end

-- =========================================================================
-- EDITABLE QUICKRP GROUPS GENERATOR
-- =========================================================================
local GUILD_AUTO_FOLDER_ID = "folder_guild_auto"

local function BuildGuildGroupDefs()
    return {
        { id = "grp_guild_welcome",   name = L.GUILD_GRP_WELCOME,   order = 1, pool = GetBuiltInPool("JOIN") },
        { id = "grp_guild_logon",     name = L.GUILD_GRP_LOGON,     order = 2, pool = GetBuiltInPool("LOGON") },
        { id = "grp_guild_levelup",   name = L.GUILD_GRP_LEVELUP,   order = 3, pool = GetBuiltInPool("LEVELUP") },
        { id = "grp_guild_morning",   name = L.GUILD_GRP_MORNING,   order = 4, pool = GetBuiltInPool("KEYWORD", "MORNING") },
        { id = "grp_guild_afternoon", name = L.GUILD_GRP_AFTERNOON, order = 5, pool = GetBuiltInPool("KEYWORD", "AFTERNOON") },
        { id = "grp_guild_evening",   name = L.GUILD_GRP_EVENING,   order = 6, pool = GetBuiltInPool("KEYWORD", "EVENING") },
        { id = "grp_guild_night",     name = L.GUILD_GRP_NIGHT,     order = 7, pool = GetBuiltInPool("KEYWORD", "NIGHT") },
    }
end

function NS.CreateGuildAutoGroups()
    local prof = NS.GetProfile()
    if not prof then return 0 end
    prof.items = prof.items or {}

    if not prof.items[GUILD_AUTO_FOLDER_ID] then
        prof.items[GUILD_AUTO_FOLDER_ID] = {
            id = GUILD_AUTO_FOLDER_ID,
            name = L.GUILD_FOLDER_NAME,
            isFolder = true,
            parentId = nil,
            collapsed = false,
            order = 98,
        }
    end

    local added = 0
    local defs = BuildGuildGroupDefs()
    for _, def in ipairs(defs) do
        local existing = prof.items[def.id]
        if not existing or not existing.texts or #existing.texts == 0 then
            local texts = {}
            for _, line in ipairs(def.pool) do
                if type(line) == "string" and line ~= "" then
                    table.insert(texts, { channel = "GUILD", text = line })
                end
            end
            prof.items[def.id] = {
                id = def.id,
                name = def.name,
                isFolder = false,
                parentId = GUILD_AUTO_FOLDER_ID,
                collapsed = false,
                order = def.order,
                mode = "RANDOM",
                lastIndex = 0,
                texts = texts,
            }
            added = added + 1
        end
    end

    if NS.RefreshMainWindow then NS.RefreshMainWindow() end
    if NS.RefreshQuickWindow then NS.RefreshQuickWindow() end
    print(string.format(L.MSG_GUILD_GROUPS_CREATED, added))
    return added
end

-- =========================================================================
-- GUILD ROSTER CACHE & MEMBER RESOLUTION
-- =========================================================================
local rosterCache = {}
local rosterInitialized = false
local lastRosterRequestTime = 0

local function IsSecret(v)
    return issecretvalue and issecretvalue(v) and true or false
end

local function SafeUnitFlag(fn, unit)
    if not fn then return false end
    local ok, val = pcall(fn, unit)
    if not ok or IsSecret(val) then return false end
    return val and true or false
end

local function CleanShortName(rawName)
    if type(rawName) ~= "string" or IsSecret(rawName) or rawName == "" then return nil end
    -- Strip hyperlinks if present
    local fromLink = rawName:match("|Hplayer:([^:|]+)")
    local base = fromLink or rawName
    base = base:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%[", ""):gsub("%]", "")
    local short = base:match("^([^%-]+)") or base
    short = strtrim(short)
    if short == "" then return nil end
    return short
end

local function GetPlayerShortName()
    local n = UnitName and UnitName("player")
    return CleanShortName(n)
end

local function IsSelfPlayer(shortName, guid)
    local pGuid = UnitGUID and UnitGUID("player")
    if pGuid and guid and not IsSecret(guid) and guid == pGuid then
        return true
    end
    if type(shortName) == "string" and shortName ~= "" then
        local playerShort = GetPlayerShortName()
        if playerShort and shortName:lower() == playerShort:lower() then
            return true
        end
        if UnitIsUnit then
            local ok, same = pcall(UnitIsUnit, shortName, "player")
            if ok and not IsSecret(same) and same then
                return true
            end
        end
    end
    return false
end

local function RequestGuildRosterRefresh()
    if not IsInGuild or not IsInGuild() then return end
    if NS.IsGuildRosterBlocked and NS.IsGuildRosterBlocked() then return end
    local now = (GetTime and GetTime()) or 0
    if (now - lastRosterRequestTime) < 10 then return end
    lastRosterRequestTime = now
    if C_GuildInfo and C_GuildInfo.GuildRoster then
        pcall(C_GuildInfo.GuildRoster)
    end
end

local function ResolveMemberContext(rawSenderName, explicitLevel, todBucket)
    local short = CleanShortName(rawSenderName) or L.TARGET_FALLBACK or "Adventurer"
    local entry = rosterCache[short:lower()]
    local ga = NS.GetGuildAutoSettings()
    local fallbackClass = (ga.useTargetClass and entry and entry.class) or L.GA_CLASS_FALLBACK or "Adventurer"
    local fallbackRank = entry and entry.rank

    local mInfo
    if NS.TRP3 and NS.TRP3.GetGuildMemberInfo then
        mInfo = NS.TRP3.GetGuildMemberInfo(rawSenderName or short, fallbackClass, fallbackRank)
    else
        local first, last = short:match("^([^%s]+)%s+(.+)$")
        if not (first and last) then
            first, last = short, short
        end
        mInfo = {
            first = first,
            last = last,
            full = short,
            title = fallbackRank and (fallbackRank .. " " .. short) or short,
            class = fallbackClass,
            status = "IC",
        }
    end

    if not ga.useTargetClass then
        mInfo.class = L.GA_CLASS_FALLBACK or "Adventurer"
    elseif mInfo.class == mInfo.full and entry and entry.class and entry.class ~= "" then
        mInfo.class = entry.class
    end

    local lvl = explicitLevel or (entry and entry.level) or ""
    return {
        targetFirst  = mInfo.first,
        targetLast   = mInfo.last,
        targetFull   = mInfo.full,
        targetTitle  = mInfo.title,
        targetClass  = mInfo.class,
        targetStatus = mInfo.status,
        targetLevel  = lvl,
        timeOfDay    = NS.GetTimeOfDayWord(todBucket),
    }
end

-- =========================================================================
-- CANDIDATE LINE PICKER
-- =========================================================================
local lastChosenLine = nil

local function GetCustomGroupLines(groupId, fallbackName)
    local prof = NS.GetProfile()
    if not prof or not prof.items then return nil end
    local grp = prof.items[groupId] or (fallbackName and NS.FindItem(fallbackName))
    if grp and not grp.isFolder and type(grp.texts) == "table" and #grp.texts > 0 then
        local res = {}
        for _, entry in ipairs(grp.texts) do
            if type(entry.text) == "string" and strtrim(entry.text) ~= "" then
                table.insert(res, entry.text)
            end
        end
        if #res > 0 then
            return res
        end
    end
    return nil
end

local function ChooseGuildAutoLine(eventType, todBucket)
    local ga = NS.GetGuildAutoSettings()
    local effectiveBucket = (ga.useTimeOfDay and (todBucket or NS.GetTimeOfDayBucket())) or "ANYTIME"

    local rawPool = nil
    if eventType == "JOIN" then
        rawPool = GetCustomGroupLines("grp_guild_welcome", L.GUILD_GRP_WELCOME)
    elseif eventType == "LOGON" then
        rawPool = GetCustomGroupLines("grp_guild_logon", L.GUILD_GRP_LOGON)
    elseif eventType == "LEVELUP" then
        rawPool = GetCustomGroupLines("grp_guild_levelup", L.GUILD_GRP_LEVELUP)
    else -- KEYWORD
        if effectiveBucket == "MORNING" then
            rawPool = GetCustomGroupLines("grp_guild_morning", L.GUILD_GRP_MORNING)
        elseif effectiveBucket == "AFTERNOON" then
            rawPool = GetCustomGroupLines("grp_guild_afternoon", L.GUILD_GRP_AFTERNOON)
        elseif effectiveBucket == "EVENING" then
            rawPool = GetCustomGroupLines("grp_guild_evening", L.GUILD_GRP_EVENING)
        elseif effectiveBucket == "NIGHT" then
            rawPool = GetCustomGroupLines("grp_guild_night", L.GUILD_GRP_NIGHT)
        end
    end

    if not rawPool then
        rawPool = GetBuiltInPool(eventType, effectiveBucket)
    elseif ga.usePlayerClass then
        -- Ensure player's class flavor line is eligible if not already in custom group
        local cat = (eventType == "JOIN" and "WELCOME")
            or (eventType == "LOGON" and "LOGON")
            or (eventType == "LEVELUP" and "LEVEL")
            or "GREET"
        local clsLine = GetClassLineForCategory(GetPlayerClassFile(), cat)
        if clsLine then
            local found = false
            for _, t in ipairs(rawPool) do
                if t == clsLine then
                    found = true
                    break
                end
            end
            if not found then
                table.insert(rawPool, clsLine)
            end
        end
    end

    local classLinesSet = not ga.usePlayerClass and BuildAllClassLinesSet() or nil
    local filtered = {}
    for _, line in ipairs(rawPool) do
        local keep = true
        if not ga.useTargetClass and line:find("%%tc") then
            keep = false
        end
        if keep and classLinesSet and classLinesSet[line] then
            keep = false
        end
        if keep then
            table.insert(filtered, line)
        end
    end

    local candidates = (#filtered > 0) and filtered or rawPool
    if not candidates or #candidates == 0 then return nil end

    local idx = 1
    if #candidates > 1 then
        local attempts = 0
        repeat
            idx = math.random(1, #candidates)
            attempts = attempts + 1
        until candidates[idx] ~= lastChosenLine or attempts >= 5
    end
    lastChosenLine = candidates[idx]
    return candidates[idx]
end

-- =========================================================================
-- COOLDOWNS, ANTI-SPAM SAFEGUARDS & DISPATCH QUEUE
-- =========================================================================
local playerCooldowns = {}
local lastGlobalAutoTime = 0
local replyQueue = {}
local recentSystemLogons = {}
local MIN_GLOBAL_COOLDOWN = 15
local MAX_REPLY_QUEUE = 30
local REPLY_TTL_SECONDS = 120

local function CanRunGuildAuto()
    local ga = NS.GetGuildAutoSettings()
    if not ga.enabled then return false end
    if not IsInGuild or not IsInGuild() then return false end

    if ga.suppressCombat ~= false then
        if (InCombatLockdown and InCombatLockdown()) or SafeUnitFlag(UnitAffectingCombat, "player") then
            return false
        end
        if SafeUnitFlag(UnitIsAFK, "player") or SafeUnitFlag(UnitIsDND, "player") then
            return false
        end
        local inEncounter = false
        if C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress then
            local ok, val = pcall(C_InstanceEncounter.IsEncounterInProgress)
            if ok and not IsSecret(val) and val then inEncounter = true end
        elseif IsEncounterInProgress then
            local ok, val = pcall(IsEncounterInProgress)
            if ok and not IsSecret(val) and val then inEncounter = true end
        end
        if inEncounter then
            return false
        end
    end

    return true
end

local function GetWallNow()
    return (time and time()) or math.floor((GetTime and GetTime()) or 0)
end

local function GetCooldownKey(eventType, shortName, todBucket)
    local lower = shortName:lower()
    if eventType == "KEYWORD" and todBucket == "NIGHT" then
        return "NIGHT:" .. lower
    end
    return eventType .. ":" .. lower
end

local function GetPersistedCooldownMap()
    local ga = NS.GetGuildAutoSettings()
    if type(ga.recentGreets) ~= "table" then
        ga.recentGreets = {}
    end
    return ga.recentGreets
end

local function IsOnCooldown(eventType, shortName, todBucket)
    local monoNow = (GetTime and GetTime()) or 0
    if (monoNow - lastGlobalAutoTime) < MIN_GLOBAL_COOLDOWN then
        return true
    end

    local key = GetCooldownKey(eventType, shortName, todBucket)
    local ga = NS.GetGuildAutoSettings()
    local cdSec
    local lastTime
    if eventType == "LEVELUP" then
        cdSec = 120
        lastTime = playerCooldowns[key]
        if not lastTime then return false end
        return (monoNow - lastTime) < cdSec
    elseif eventType == "JOIN" then
        cdSec = 300
        lastTime = playerCooldowns[key]
        if not lastTime then return false end
        return (monoNow - lastTime) < cdSec
    else
        cdSec = math.max(60, (tonumber(ga.playerCooldownMin) or 30) * 60)
        local persisted = GetPersistedCooldownMap()
        local wallNow = GetWallNow()
        lastTime = persisted[key] or playerCooldowns[key]
        if not lastTime then return false end
        local elapsed = wallNow - lastTime
        if elapsed < 0 or elapsed >= cdSec then
            persisted[key] = nil
            playerCooldowns[key] = nil
            return false
        end
        return true
    end
end

local function MarkCooldown(eventType, shortName, todBucket)
    local monoNow = (GetTime and GetTime()) or 0
    lastGlobalAutoTime = monoNow

    local key = GetCooldownKey(eventType, shortName, todBucket)
    if eventType == "LEVELUP" or eventType == "JOIN" then
        playerCooldowns[key] = monoNow
        return
    end

    local wallNow = GetWallNow()
    local persisted = GetPersistedCooldownMap()
    local ga = NS.GetGuildAutoSettings()
    local maxKeep = math.max(300, (tonumber(ga.playerCooldownMin) or 30) * 60)
    for k, ts in pairs(persisted) do
        if type(ts) ~= "number" or (wallNow - ts) < 0 or (wallNow - ts) >= maxKeep then
            persisted[k] = nil
        end
    end

    persisted[key] = wallNow
    playerCooldowns[key] = wallNow

    local lower = shortName:lower()
    if eventType == "LOGON" then
        persisted["KEYWORD:" .. lower] = wallNow
        playerCooldowns["KEYWORD:" .. lower] = wallNow
    elseif eventType == "KEYWORD" and todBucket ~= "NIGHT" then
        persisted["LOGON:" .. lower] = wallNow
        playerCooldowns["LOGON:" .. lower] = wallNow
    end
end

local function ScheduleGuildAutoReply(eventType, rawTargetName, explicitLevel, todBucket)
    if not CanRunGuildAuto() then return end

    local shortName = CleanShortName(rawTargetName)
    if not shortName then return end

    if IsSelfPlayer(shortName) then
        return
    end

    if IsOnCooldown(eventType, shortName, todBucket) then
        return
    end

    local key = shortName:lower()
    local isNightKeyword = (eventType == "KEYWORD" and todBucket == "NIGHT")
    for i = #replyQueue, 1, -1 do
        local existing = replyQueue[i]
        if existing.key == key then
            local existingIsNight = (existing.eventType == "KEYWORD" and existing.todBucket == "NIGHT")
            if eventType == "JOIN" and existing.eventType == "LOGON" then
                table.remove(replyQueue, i)
            elseif existing.eventType == eventType and existingIsNight == isNightKeyword then
                return
            elseif (eventType == "LOGON" and existing.eventType == "KEYWORD" and not existingIsNight)
                or (eventType == "KEYWORD" and not isNightKeyword and existing.eventType == "LOGON")
            then
                return
            end
        end
    end

    if #replyQueue >= MAX_REPLY_QUEUE then
        return
    end

    local ga = NS.GetGuildAutoSettings()
    local chance = tonumber(ga.replyChance) or 100
    if chance < 100 and math.random(1, 100) > chance then
        return
    end

    local now = (GetTime and GetTime()) or 0
    local baseDelay = tonumber(ga.delaySec) or 3
    local jitter = (math.random() * 1.4) - 0.5
    local finalDelay = math.max(1.0, baseDelay + jitter)

    table.insert(replyQueue, {
        eventType = eventType,
        key = key,
        shortName = shortName,
        rawTargetName = rawTargetName,
        explicitLevel = explicitLevel,
        todBucket = todBucket,
        due = now + finalDelay,
        expires = now + REPLY_TTL_SECONDS,
    })
    RequestGuildRosterRefresh()
end

-- =========================================================================
-- KEYWORD & SYSTEM MESSAGE PARSERS
-- =========================================================================
local NIGHT_KEYWORDS = {
    ["good night"] = true,
    ["goodnight"] = true,
    ["good nite"] = true,
    ["g'night"] = true,
    ["gnight"] = true,
    ["gn"] = true,
    ["night"] = true,
    ["nite"] = true,
    ["nighty"] = true,
    ["nighty night"] = true,
    ["gute nacht"] = true,
    ["bonne nuit"] = true,
    ["buenas noches"] = true,
    ["buonanotte"] = true,
    ["boa noite"] = true,
}

local cachedKeywordRaw = nil
local cachedKeywordList = {}

local function EscapeLuaPattern(s)
    return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

local function GetParsedKeywords()
    local ga = NS.GetGuildAutoSettings()
    local raw = ga.keywords or NS.GuildAutoDefaults.keywords
    if raw == cachedKeywordRaw then
        return cachedKeywordList
    end
    cachedKeywordRaw = raw
    wipe(cachedKeywordList)

    for token in raw:gmatch("[^,]+") do
        local kw = strtrim(token):lower()
        if kw ~= "" then
            local escaped = EscapeLuaPattern(kw)
            local isWord = kw:match("^%w") and kw:match("%w$")
            table.insert(cachedKeywordList, {
                raw = kw,
                escaped = escaped,
                isWord = isWord and true or false,
                isNight = NIGHT_KEYWORDS[kw] or false,
            })
        end
    end
    return cachedKeywordList
end

local function MatchDingMessage(msg)
    if type(msg) ~= "string" then return nil end
    local clean = strtrim(msg)
    if #clean == 0 or #clean > 36 or clean:find("%?") then
        return nil
    end
    local lower = clean:lower()
    if lower:match("%f[%w]ding%f[%W]") or lower:match("%f[%w]dinged%f[%W]") then
        local lvl = lower:match("(%d+)")
        return true, lvl
    end
    return nil
end

local function MatchGreetingKeyword(msg)
    if type(msg) ~= "string" then return nil end
    local clean = strtrim(msg)
    if #clean == 0 or #clean > 52 or clean:find("%?") then
        return nil
    end
    local lower = clean:lower()
    local kwList = GetParsedKeywords()
    local firstMatch = nil
    for _, item in ipairs(kwList) do
        local matched = false
        if item.isWord then
            if lower:find("%f[%w]" .. item.escaped .. "%f[%W]") then
                matched = true
            end
        else
            if lower == item.raw
                or lower:find("^" .. item.escaped .. "%s")
                or lower:find("%s" .. item.escaped .. "$")
                or lower:find("%s" .. item.escaped .. "%s")
            then
                matched = true
            end
        end
        if matched then
            if item.isNight then
                return item
            end
            if not firstMatch then
                firstMatch = item
            end
        end
    end
    return firstMatch
end

local function BuildSystemPattern(globalFormatStr)
    if type(globalFormatStr) ~= "string" or globalFormatStr == "" then return nil end
    local pat = EscapeLuaPattern(globalFormatStr)
    pat = pat:gsub("%%%%%d+%$s", "(.+)")
    pat = pat:gsub("%%%%s", "(.+)")
    pat = pat:gsub("%%%%d", "(%%d+)")
    return "^" .. pat .. "$"
end

local guildJoinPattern = BuildSystemPattern(_G.ERR_GUILD_JOIN_S)
local friendOnlinePattern = BuildSystemPattern(_G.ERR_FRIEND_ONLINE_SS)
local guildOnlinePattern = BuildSystemPattern(_G.ERR_GUILD_MEMBER_ONLINE_S)

local LEVEL_ACHIEVEMENT_IDS = {
    [6] = 10, [7] = 20, [8] = 30, [9] = 40, [10] = 50,
    [11] = 60, [12] = 70, [13] = 80, [4826] = 85, [6193] = 90,
    [9060] = 100, [10671] = 110, [12544] = 120, [14783] = 60, [15805] = 70,
    [19458] = 80,
}

-- =========================================================================
-- LOCAL CHAT PREVIEW (FOR TESTING IN SETTINGS WITHOUT SPAMMING /G)
-- =========================================================================
function NS.PreviewGuildAutomation()
    local ga = NS.GetGuildAutoSettings()
    local todBucket = NS.GetTimeOfDayBucket()
    local todWord = NS.GetTimeOfDayWord(todBucket)

    local hasTarget = UnitExists and UnitExists("target")
    local rawTarget = hasTarget and UnitName and UnitName("target")
    local rawClass = hasTarget and UnitClass and select(1, UnitClass("target"))
    local rawLevel = hasTarget and UnitLevel and UnitLevel("target")

    local sampleTarget = (not IsSecret(rawTarget) and rawTarget) or nil
    local sampleClass = (not IsSecret(rawClass) and rawClass) or nil
    local sampleLevel = (not IsSecret(rawLevel) and rawLevel) or nil

    if not sampleTarget or sampleTarget == "" then
        for _, entry in pairs(rosterCache) do
            local pShort = GetPlayerShortName()
            if entry.fullName and CleanShortName(entry.fullName) ~= pShort then
                sampleTarget = entry.fullName
                sampleClass = entry.class
                sampleLevel = entry.level
                break
            end
        end
    end

    local pClass = UnitClass and select(1, UnitClass("player"))
    sampleTarget = sampleTarget or "Thalorin"
    sampleClass = sampleClass or (not IsSecret(pClass) and pClass) or (L.GA_CLASS_FALLBACK or "Paladin")
    sampleLevel = (sampleLevel and tonumber(sampleLevel) and tonumber(sampleLevel) > 0) and sampleLevel or 60

    local ctx = ResolveMemberContext(sampleTarget, sampleLevel, todBucket)
    if ga.useTargetClass and (not ctx.targetClass or ctx.targetClass == ctx.targetFull) then
        ctx.targetClass = sampleClass
    end

    local welcomeRaw = ChooseGuildAutoLine("JOIN", todBucket) or ""
    local greetRaw   = ChooseGuildAutoLine("KEYWORD", todBucket) or ""
    local levelRaw   = ChooseGuildAutoLine("LEVELUP", todBucket) or ""

    print(string.format(L.MSG_GUILD_PREVIEW_HEADER, todWord))
    if welcomeRaw ~= "" then
        print("  |cffddbb88[Join]|r |cff40ff40" .. NS.FormatMessage(welcomeRaw, ctx) .. "|r")
    end
    if greetRaw ~= "" then
        print("  |cffddbb88[Greet/Logon]|r |cff40ff40" .. NS.FormatMessage(greetRaw, ctx) .. "|r")
    end
    if levelRaw ~= "" then
        print("  |cffddbb88[Level-Up]|r |cff40ff40" .. NS.FormatMessage(levelRaw, ctx) .. "|r")
    end
end

-- =========================================================================
-- EVENT FRAME & DISPATCHER
-- =========================================================================
local autoFrame = CreateFrame("Frame")
autoFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
autoFrame:RegisterEvent("GUILD_ROSTER_UPDATE")
autoFrame:RegisterEvent("CHAT_MSG_GUILD")
autoFrame:RegisterEvent("CHAT_MSG_SYSTEM")
pcall(autoFrame.RegisterEvent, autoFrame, "CHAT_MSG_GUILD_ACHIEVEMENT")

local rosterTickerStarted = false

local function EnsureGuildRosterPolling()
    if rosterTickerStarted then return end
    if C_Timer and C_Timer.NewTicker then
        rosterTickerStarted = true
        C_Timer.NewTicker(15, function()
            local ga = NS.GetGuildAutoSettings()
            if ga.enabled and (ga.onLevelUp or ga.onLogon) and CanRunGuildAuto() then
                RequestGuildRosterRefresh()
            end
        end)
    end
end

local dispatchElapsed = 0
autoFrame:SetScript("OnUpdate", function(_, elapsed)
    dispatchElapsed = dispatchElapsed + elapsed
    if dispatchElapsed < 0.5 then return end
    dispatchElapsed = 0

    if #replyQueue == 0 then return end
    local now = (GetTime and GetTime()) or 0

    if not CanRunGuildAuto() then
        return
    end
    if NS.IsChatLocked and NS.IsChatLocked() then
        return
    end

    for i = #replyQueue, 1, -1 do
        local item = replyQueue[i]
        if now >= item.expires then
            table.remove(replyQueue, i)
        elseif IsOnCooldown(item.eventType, item.shortName, item.todBucket) then
            table.remove(replyQueue, i)
        end
    end

    for i = 1, #replyQueue do
        local item = replyQueue[i]
        if now >= item.due then
            table.remove(replyQueue, i)
            local chosenLine = ChooseGuildAutoLine(item.eventType, item.todBucket)
            if chosenLine and chosenLine ~= "" then
                local ctx = ResolveMemberContext(item.rawTargetName, item.explicitLevel, item.todBucket)
                local sent = NS.SendLine({ text = chosenLine, channel = "GUILD" }, "GUILD", ctx, true)
                if sent then
                    MarkCooldown(item.eventType, item.shortName, item.todBucket)
                end
            end
            return
        end
    end
end)

autoFrame:SetScript("OnEvent", function(_, event, arg1, arg2, _, _, _, _, _, _, _, _, _, arg12)
    if event == "PLAYER_ENTERING_WORLD" then
        RequestGuildRosterRefresh()
        if C_Timer and C_Timer.After then
            C_Timer.After(3, RequestGuildRosterRefresh)
        end
        EnsureGuildRosterPolling()
        return
    end

    if event == "GUILD_ROSTER_UPDATE" then
        if not GetNumGuildMembers or not GetGuildRosterInfo then return end
        local total = GetNumGuildMembers() or 0
        if total <= 0 then return end

        local now = (GetTime and GetTime()) or 0
        local ga = NS.GetGuildAutoSettings()
        local isFirstScan = not rosterInitialized

        for i = 1, total do
            local name, rank, _, level, classDisplayName, _, _, _, isOnline, _, classFileName, _, _, _, _, _, guid = GetGuildRosterInfo(i)
            local short = not IsSecret(name) and CleanShortName(name)
            if short then
                local key = short:lower()
                local prev = rosterCache[key]
                local safeRank = (not IsSecret(rank) and rank) or (prev and prev.rank)
                local safeClass = (not IsSecret(classDisplayName) and classDisplayName) or (prev and prev.class)
                local safeClassFile = (not IsSecret(classFileName) and classFileName) or (prev and prev.classFile)
                local safeOnline = (not IsSecret(isOnline) and (isOnline == true or isOnline == 1)) and true or false
                local numLevel = (not IsSecret(level) and tonumber(level)) or 0

                if not isFirstScan and prev and ga.enabled and ga.onLogon then
                    if prev.online == false and safeOnline and not IsSelfPlayer(short, guid) then
                        ScheduleGuildAutoReply("LOGON", short, nil, NS.GetTimeOfDayBucket())
                    end
                end

                if recentSystemLogons[key] and safeOnline then
                    if (now - recentSystemLogons[key]) < 30 and ga.enabled and ga.onLogon and not IsSelfPlayer(short, guid) then
                        ScheduleGuildAutoReply("LOGON", short, nil, NS.GetTimeOfDayBucket())
                    end
                    recentSystemLogons[key] = nil
                end

                if not isFirstScan and prev and ga.enabled and ga.onLevelUp then
                    if safeOnline and prev.level and prev.level > 0 and numLevel > prev.level then
                        if not IsSelfPlayer(short, guid) then
                            ScheduleGuildAutoReply("LEVELUP", short, numLevel, NS.GetTimeOfDayBucket())
                        end
                    end
                end

                if prev then
                    prev.fullName  = short
                    prev.rank      = safeRank
                    prev.level     = (numLevel > 0 and numLevel) or prev.level or 0
                    prev.class     = safeClass
                    prev.classFile = safeClassFile
                    prev.online    = safeOnline
                else
                    rosterCache[key] = {
                        fullName  = short,
                        rank      = safeRank,
                        level     = numLevel,
                        class     = safeClass,
                        classFile = safeClassFile,
                        online    = safeOnline,
                    }
                end
            end
        end

        for key, ts in pairs(recentSystemLogons) do
            if (now - ts) >= 30 then
                recentSystemLogons[key] = nil
            end
        end

        rosterInitialized = true
        return
    end

    if not CanRunGuildAuto() then return end
    if IsSecret(arg1) or IsSecret(arg2) or IsSecret(arg12) then return end
    local ga = NS.GetGuildAutoSettings()

    if event == "CHAT_MSG_SYSTEM" and type(arg1) == "string" then
        -- 1. Check Guild Join
        if ga.onJoin and guildJoinPattern then
            local joinedName = arg1:match(guildJoinPattern)
            if joinedName then
                local short = CleanShortName(joinedName)
                if short then
                    ScheduleGuildAutoReply("JOIN", short, nil, NS.GetTimeOfDayBucket())
                end
                return
            end
        end

        -- 2. Check Member Logon
        if ga.onLogon then
            local onlineName = nil
            if guildOnlinePattern then
                onlineName = arg1:match(guildOnlinePattern)
            end
            if not onlineName and friendOnlinePattern then
                local m1, m2 = arg1:match(friendOnlinePattern)
                onlineName = arg1:match("|Hplayer:([^:|]+)") or m2 or m1
            end
            if onlineName then
                local short = CleanShortName(onlineName)
                if short then
                    local key = short:lower()
                    if rosterCache[key] then
                        ScheduleGuildAutoReply("LOGON", short, nil, NS.GetTimeOfDayBucket())
                    else
                        recentSystemLogons[key] = (GetTime and GetTime()) or 0
                        RequestGuildRosterRefresh()
                    end
                end
            end
        end
        return
    end

    if event == "CHAT_MSG_GUILD_ACHIEVEMENT" and type(arg1) == "string" and type(arg2) == "string" then
        if IsSelfPlayer(CleanShortName(arg2), arg12) then
            return
        end
        if ga.onLevelUp then
            local achId = tonumber(arg1:match("|Hachievement:(%d+):"))
            if achId and LEVEL_ACHIEVEMENT_IDS[achId] then
                ScheduleGuildAutoReply("LEVELUP", arg2, LEVEL_ACHIEVEMENT_IDS[achId], NS.GetTimeOfDayBucket())
            else
                RequestGuildRosterRefresh()
            end
        end
        return
    end

    if event == "CHAT_MSG_GUILD" and type(arg1) == "string" and type(arg2) == "string" then
        -- Ignore player's own messages
        if arg12 and UnitGUID and arg12 == UnitGUID("player") then
            return
        end
        local shortSender = CleanShortName(arg2)
        local playerShort = GetPlayerShortName()
        if not shortSender or (playerShort and shortSender:lower() == playerShort:lower()) then
            return
        end

        -- 1. Check if the member announced a level-up ("ding!")
        if ga.onLevelUp then
            local isDing, dingLvl = MatchDingMessage(arg1)
            if isDing then
                ScheduleGuildAutoReply("LEVELUP", arg2, dingLvl, NS.GetTimeOfDayBucket())
                return
            end
        end

        -- 2. Check Greeting Keywords
        if ga.onKeywords then
            local matchedKw = MatchGreetingKeyword(arg1)
            if matchedKw then
                local bucket = matchedKw.isNight and "NIGHT" or NS.GetTimeOfDayBucket()
                ScheduleGuildAutoReply("KEYWORD", arg2, nil, bucket)
            end
        end
    end
end)
