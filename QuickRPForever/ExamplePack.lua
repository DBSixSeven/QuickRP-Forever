local _, NS = ...
local L = NS.L

-- =========================================================================
-- EXAMPLE RP PACK (ON-DEMAND STARTER GROUPS)
-- =========================================================================
NS.ExamplePackFolder = {
    id = "folder_example_pack",
    name = "Example RP Pack",
    isFolder = true,
    parentId = nil,
    collapsed = false,
    order = 99,
}

NS.ExamplePackGroups = {
    {
        id = "grp_ex_combat_general",
        name = "Combat_General",
        order = 1,
        mode = "RANDOM",
        texts = {
            { channel = "YELL",  text = "For honor and glory! Charge!" },
            { channel = "YELL",  text = "Stand your ground! Do not falter!" },
            { channel = "SAY",   text = "Watch your flanks, they are trying to surround us!" },
            { channel = "EMOTE", text = "tightens their grip on their weapon, eyes narrowing as they size up %t." },
            { channel = "EMOTE", text = "lets out a sharp breath, wiping sweat and dust from their brow." },
        },
    },
    {
        id = "grp_ex_social_greetings",
        name = "Social_Greetings",
        order = 2,
        mode = "RANDOM",
        texts = {
            { channel = "SAY",   text = "Well met, traveler. Safe journeys to you." },
            { channel = "SAY",   text = "Greetings, %t. What brings you to these parts?" },
            { channel = "EMOTE", text = "offers a polite nod of acknowledgment to %t." },
            { channel = "EMOTE", text = "raises a hand in a friendly greeting." },
        },
    },
    {
        id = "grp_ex_tavern_relax",
        name = "Tavern_Relax",
        order = 3,
        mode = "RANDOM",
        texts = {
            { channel = "SAY",   text = "Innkeeper! Another round over here, when you have a moment." },
            { channel = "SAY",   text = "To fallen friends, and to surviving another day in Azeroth." },
            { channel = "EMOTE", text = "leans back in the chair, taking a slow, appreciative sip from their mug." },
            { channel = "EMOTE", text = "taps a steady rhythm on the wooden table with their fingers." },
        },
    },
    {
        id = "grp_ex_combat_injured",
        name = "Combat_Injured",
        order = 4,
        mode = "RANDOM",
        texts = {
            { channel = "YELL",  text = "I am hit! Need aid over here!" },
            { channel = "SAY",   text = "Thank you for the healing, %t. That was close." },
            { channel = "EMOTE", text = "winces in pain, clutching a bleeding wound on their side." },
            { channel = "EMOTE", text = "steadies their breathing as the pain begins to fade." },
        },
    },
    {
        id = "grp_ex_travel_exploration",
        name = "Travel_Exploration",
        order = 5,
        mode = "RANDOM",
        texts = {
            { channel = "SAY",   text = "Keep your eyes open. Something doesn't feel right about this place." },
            { channel = "SAY",   text = "We should make camp soon before the weather turns." },
            { channel = "EMOTE", text = "shields their eyes from the sun, scanning the distant horizon." },
            { channel = "EMOTE", text = "kneels down briefly to examine tracks in the dirt." },
        },
    },
}

function NS.ImportExamplePack()
    local prof = NS.GetProfile()
    if not prof then return 0 end
    prof.items = prof.items or {}

    local folderId = NS.ExamplePackFolder.id
    if not prof.items[folderId] then
        prof.items[folderId] = NS.DeepCopy(NS.ExamplePackFolder)
    end

    local added = 0
    for _, grp in ipairs(NS.ExamplePackGroups) do
        if not prof.items[grp.id] then
            prof.items[grp.id] = {
                id = grp.id,
                name = grp.name,
                isFolder = false,
                parentId = folderId,
                collapsed = false,
                order = grp.order,
                mode = grp.mode or "RANDOM",
                lastIndex = 0,
                texts = NS.DeepCopy(grp.texts),
            }
            added = added + 1
        end
    end

    if NS.RefreshMainWindow then NS.RefreshMainWindow() end
    if NS.RefreshQuickWindow then NS.RefreshQuickWindow() end
    print(string.format(L.MSG_EXAMPLE_IMPORTED, added))
    return added
end
