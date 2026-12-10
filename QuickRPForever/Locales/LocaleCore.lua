local _, NS = ...

NS.Locales = NS.Locales or {}
NS.L = NS.L or {}
NS.localeRefreshCallbacks = NS.localeRefreshCallbacks or {}

local function ResolveLocaleCode(code)
    local resolved = code
    if not resolved or resolved == "AUTO" then
        resolved = GetLocale and GetLocale() or "enUS"
    end
    if resolved == "ptPT" then
        resolved = "ptBR"
    end
    return resolved
end

local activeLocale = ResolveLocaleCode("AUTO")

function NS.GetActiveLocale()
    return activeLocale
end

function NS.SetLocale(code)
    activeLocale = ResolveLocaleCode(code)
end

function NS.RegisterLocaleRefresh(fn)
    table.insert(NS.localeRefreshCallbacks, fn)
end

function NS.ApplyLocale(code)
    NS.SetLocale(code)
    if NS.CHANNEL_INFO then
        NS.CHANNEL_INFO.EMOTE.label = NS.L.CH_EMOTE
        NS.CHANNEL_INFO.SAY.label   = NS.L.CH_SAY
        NS.CHANNEL_INFO.YELL.label  = NS.L.CH_YELL
        NS.CHANNEL_INFO.PARTY.label = NS.L.CH_PARTY
        NS.CHANNEL_INFO.GUILD.label = NS.L.CH_GUILD
        NS.CHANNEL_INFO.RAID.label  = NS.L.CH_RAID
    end
    for _, fn in ipairs(NS.localeRefreshCallbacks) do
        fn()
    end
end

setmetatable(NS.L, {
    __index = function(_, key)
        local active = NS.Locales[activeLocale] or NS.Locales.enUS
        if active and active[key] ~= nil then
            return active[key]
        end
        if NS.Locales.enUS and NS.Locales.enUS[key] ~= nil then
            return NS.Locales.enUS[key]
        end
        return key
    end
})
