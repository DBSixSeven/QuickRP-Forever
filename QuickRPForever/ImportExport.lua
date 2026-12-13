local _, NS = ...
local L = NS.L
local LibDeflate = LibStub and LibStub("LibDeflate", true)

-- =========================================================================
-- IMPORT & EXPORT SYSTEM (STRUCTURED TEXT & BASE64 COMPACT CODES)
-- =========================================================================
local impExpWin = NS.CreateThemedFrame("Frame", "QuickRPForeverImpExpWindow", UIParent)
impExpWin:SetSize(620, 480)
impExpWin:SetPoint("CENTER")
impExpWin:SetFrameStrata("DIALOG")
impExpWin:SetBackdrop(NS.BACKDROP_MAIN_WINDOW)
impExpWin:SetBackdropColor(0.12, 0.09, 0.07, 0.98)
impExpWin:SetBackdropBorderColor(0.55, 0.42, 0.28, 1)
impExpWin:SetMovable(true)
impExpWin:EnableMouse(true)
impExpWin:SetClampedToScreen(true)
impExpWin:RegisterForDrag("LeftButton")
impExpWin:SetScript("OnDragStart", impExpWin.StartMoving)
impExpWin:SetScript("OnDragStop", impExpWin.StopMovingOrSizing)
impExpWin:Hide()

table.insert(UISpecialFrames, "QuickRPForeverImpExpWindow")

local impExpTitle = impExpWin:CreateFontString(nil, "OVERLAY", "GameFontNormal")
impExpTitle:SetPoint("TOPLEFT", impExpWin, "TOPLEFT", 18, -12)
impExpTitle:SetText(L.IMPEXP_TITLE)

local impExpCloseBtn = CreateFrame("Button", nil, impExpWin, "UIPanelCloseButton")
impExpCloseBtn:SetPoint("TOPRIGHT", impExpWin, "TOPRIGHT", -4, -4)
NS.SetFrameTooltip(impExpCloseBtn, L.CLOSE, L.IMPEXP_CLOSE_TIP)
impExpWin.CloseButton = impExpCloseBtn
if NS.RegisterAppearanceFrame then NS.RegisterAppearanceFrame(impExpWin, "window", 0.12, 0.09, 0.07, 0.55, 0.42, 0.28) end
if NS.Skins then
    NS.Skins:RegisterFontString(impExpTitle)
    NS.Skins:RegisterCloseButton(impExpCloseBtn, true)
end

local tabExportBtn = NS.CreateTrp3Button(impExpWin, L.TAB_EXPORT, true)
tabExportBtn:SetSize(100, 24)
tabExportBtn:SetPoint("TOPLEFT", impExpWin, "TOPLEFT", 18, -36)

local tabImportBtn = NS.CreateTrp3Button(impExpWin, L.TAB_IMPORT, false)
tabImportBtn:SetSize(100, 24)
tabImportBtn:SetPoint("LEFT", tabExportBtn, "RIGHT", 6, 0)

local loadExampleBtn = NS.CreateTrp3Button(impExpWin, L.BTN_LOAD_EXAMPLE, false, "GameFontNormalSmall")
loadExampleBtn:SetSize(145, 24)
loadExampleBtn:SetPoint("LEFT", tabImportBtn, "RIGHT", 6, 0)
loadExampleBtn:Hide()
NS.SetFrameTooltip(loadExampleBtn, L.BTN_LOAD_EXAMPLE, L.LOAD_EXAMPLE_TIP)

local clearImpExpBtn = NS.CreateTrp3Button(impExpWin, L.BTN_CLEAR, false, "GameFontNormalSmall")
clearImpExpBtn:SetSize(70, 24)
clearImpExpBtn:SetPoint("LEFT", loadExampleBtn, "RIGHT", 6, 0)
clearImpExpBtn:Hide()
NS.SetFrameTooltip(clearImpExpBtn, L.CLEAR_TITLE, L.CLEAR_TIP)

local impExpHelp = impExpWin:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
impExpHelp:SetPoint("TOPLEFT", tabExportBtn, "BOTTOMLEFT", 0, -8)
impExpHelp:SetPoint("RIGHT", impExpWin, "RIGHT", -18, 0)
impExpHelp:SetJustifyH("LEFT")

local impExpInset = NS.CreateThemedFrame("Frame", nil, impExpWin)
impExpInset:SetPoint("TOPLEFT", impExpHelp, "BOTTOMLEFT", 0, -6)
impExpInset:SetPoint("BOTTOMRIGHT", impExpWin, "BOTTOMRIGHT", -16, 50)
impExpInset:SetBackdrop(NS.BACKDROP_PANEL_DARK)
impExpInset:SetBackdropColor(0.06, 0.05, 0.04, 0.95)
impExpInset:SetBackdropBorderColor(0.35, 0.26, 0.18, 0.8)
if NS.RegisterAppearanceFrame then NS.RegisterAppearanceFrame(impExpInset, "inset", 0.06, 0.05, 0.04, 0.35, 0.26, 0.18) end

local impExpScroll = CreateFrame("ScrollFrame", nil, impExpInset, "UIPanelScrollFrameTemplate")
impExpScroll:SetPoint("TOPLEFT", impExpInset, "TOPLEFT", 6, -6)
impExpScroll:SetPoint("BOTTOMRIGHT", impExpInset, "BOTTOMRIGHT", -26, 6)
if NS.Skins then NS.Skins:RegisterScrollFrame(impExpScroll) end

local EXAMPLE_IMPORT_TEMPLATE = L.EXAMPLE_TEMPLATE

local impExpPlaceholder = impExpScroll:CreateFontString(nil, "ARTWORK", "ChatFontNormal")
impExpPlaceholder:SetPoint("TOPLEFT", impExpScroll, "TOPLEFT", 4, -4)
impExpPlaceholder:SetPoint("RIGHT", impExpScroll, "RIGHT", -20, 0)
impExpPlaceholder:SetJustifyH("LEFT")
impExpPlaceholder:SetJustifyV("TOP")
impExpPlaceholder:SetTextColor(0.55, 0.45, 0.35, 0.85)
impExpPlaceholder:SetText(EXAMPLE_IMPORT_TEMPLATE)
impExpPlaceholder:Hide()

local impExpEditBox = CreateFrame("EditBox", nil, impExpScroll)
impExpEditBox:SetMultiLine(true)
impExpEditBox:SetFontObject("ChatFontNormal")
impExpEditBox:SetWidth(540)
impExpEditBox:SetAutoFocus(false)
impExpEditBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
impExpScroll:SetScrollChild(impExpEditBox)
if NS.Skins then NS.Skins:RegisterEditBox(impExpEditBox, { fontOnly = true }) end

local currentImpExpTab = "EXPORT"

local function UpdatePlaceholder()
    if currentImpExpTab == "IMPORT" and (impExpEditBox:GetText() == "" or impExpEditBox:GetText() == nil) then
        impExpPlaceholder:Show()
    else
        impExpPlaceholder:Hide()
    end
end

impExpEditBox:SetScript("OnTextChanged", function()
    UpdatePlaceholder()
end)

loadExampleBtn:SetScript("OnClick", function()
    impExpEditBox:SetText(EXAMPLE_IMPORT_TEMPLATE)
    impExpEditBox:SetFocus()
    impExpEditBox:HighlightText()
    UpdatePlaceholder()
end)

clearImpExpBtn:SetScript("OnClick", function()
    impExpEditBox:SetText("")
    impExpEditBox:SetFocus()
    UpdatePlaceholder()
end)

impExpInset:SetScript("OnMouseDown", function() impExpEditBox:SetFocus() end)

local impExpActionBtn = NS.CreateTrp3Button(impExpWin, "Execute", true)
impExpActionBtn:SetSize(180, 26)
impExpActionBtn:SetPoint("BOTTOM", impExpWin, "BOTTOM", 0, 14)

local function SortExportItems(a, b)
    if (a.order or 1) ~= (b.order or 1) then
        return (a.order or 1) < (b.order or 1)
    end
    return (a.name or "") < (b.name or "")
end

local function ExportToText(scope)
    local prof = NS.GetProfile()
    if not prof or not prof.items then return "" end
    local lines = {"[QuickRP Forever Export v1]"}

    local function ExportGroup(grp, indent)
        local pfx = indent and "  " or ""
        table.insert(lines, pfx .. "[Group: " .. grp.name .. " | " .. (grp.mode or "RANDOM") .. "]")
        if grp.texts then
            for i, t in ipairs(grp.texts) do
                local chainPfx = (i > 1 and t.isFollowup) and "    -> " or "  "
                table.insert(lines, pfx .. chainPfx .. "[" .. (t.channel or "EMOTE") .. "] " .. (t.text or ""))
            end
        end
    end

    local function ExportFolder(folder)
        table.insert(lines, "[Folder: " .. folder.name .. "]")
        local children = {}
        for _, it in pairs(prof.items) do
            if not it.isFolder and it.parentId == folder.id then
                table.insert(children, it)
            end
        end
        table.sort(children, SortExportItems)
        for _, it in ipairs(children) do
            ExportGroup(it, true)
        end
    end

    local currentItem = prof.items[prof.selectedId]

    if scope == "SELECTED" and currentItem then
        if currentItem.isFolder then
            ExportFolder(currentItem)
        else
            ExportGroup(currentItem, false)
        end
    else
        local folders = {}
        local handled = {}
        for _, it in pairs(prof.items) do
            if it.isFolder then
                table.insert(folders, it)
                handled[it.id] = true
            end
        end
        table.sort(folders, SortExportItems)
        for _, folder in ipairs(folders) do
            ExportFolder(folder)
        end

        local rootGroups = {}
        for _, it in pairs(prof.items) do
            if not it.isFolder and (not it.parentId or not handled[it.parentId]) then
                table.insert(rootGroups, it)
            end
        end
        table.sort(rootGroups, SortExportItems)
        for _, grp in ipairs(rootGroups) do
            ExportGroup(grp, false)
        end
    end

    return table.concat(lines, "\n")
end

local function ImportFromText(rawText)
    local prof = NS.GetProfile()
    if not prof or not prof.items then return 0, 0, 0 end
    if not rawText or strtrim(rawText) == "" then return 0, 0, 0 end

    local trimmed = strtrim(rawText)
    local compressed = trimmed:match("^!QRPF:2:(.+)")
    if compressed and LibDeflate then
        local decoded = LibDeflate:DecodeForPrint(compressed)
        if decoded then
            local decompressed = LibDeflate:DecompressDeflate(decoded)
            if decompressed and decompressed ~= "" then
                rawText = decompressed
            end
        end
    else
        local compact = trimmed:match("^!QRPF:1:(.+)")
        if compact then
            local ok, decoded = pcall(NS.Base64Decode, compact)
            if ok and decoded and decoded ~= "" then
                rawText = decoded
            end
        end
    end

    local importStamp = time()
    local importedFolders = 0
    local importedGroups = 0
    local importedMessages = 0

    local currentFolderId = nil
    local currentGroupId = nil

    local sel = prof.items[prof.selectedId]
    if sel and sel.isFolder then
        currentFolderId = sel.id
    end

    for line in rawText:gmatch("[^\r\n]+") do
        local clean = strtrim(line)
        if clean ~= "" and not clean:match("^%[QuickRP Forever Export") and not clean:match("^%-%-") then
            local fName = clean:match("^%[Folder:%s*(.+)%]$")
            if fName then
                fName = strtrim(fName)
                local fId = "folder_" .. importStamp .. "_" .. importedFolders .. "_" .. math.random(100, 999)
                prof.items[fId] = {
                    id = fId,
                    name = fName,
                    isFolder = true,
                    parentId = nil,
                    collapsed = false,
                    order = 100 + importedFolders,
                }
                currentFolderId = fId
                currentGroupId = nil
                importedFolders = importedFolders + 1

            elseif clean:match("^%[Group:") then
                local gName, gMode = clean:match("^%[Group:%s*([^%]|]+)%s*|%s*([^%]]+)%]$")
                if not gName then
                    gName = clean:match("^%[Group:%s*([^%]]+)%]$")
                    gMode = "RANDOM"
                end
                if gName then
                    gName = strtrim(gName)
                    gMode = strtrim(gMode):upper()
                    if gMode ~= "SEQUENCE" then gMode = "RANDOM" end

                    local gId = "grp_" .. importStamp .. "_" .. importedGroups .. "_" .. math.random(100, 999)
                    prof.items[gId] = {
                        id = gId,
                        name = gName,
                        isFolder = false,
                        parentId = currentFolderId,
                        collapsed = false,
                        order = 100 + importedGroups,
                        mode = gMode,
                        lastIndex = 0,
                        texts = {}
                    }
                    currentGroupId = gId
                    importedGroups = importedGroups + 1
                end

            else
                local isFollow = false
                local followRest = clean:match("^%->%s*(.+)$")
                if followRest then
                    isFollow = true
                    clean = strtrim(followRest)
                end

                local chTag, msgText = clean:match("^%[([%a]+)%]%s*(.+)$")
                local upperCh = chTag and chTag:upper() or "EMOTE"
                if not NS.CHANNEL_INFO[upperCh] then
                    upperCh = "EMOTE"
                    msgText = clean
                end

                if not currentGroupId then
                    local gId = "grp_" .. importStamp .. "_" .. importedGroups .. "_" .. math.random(100, 999)
                    prof.items[gId] = {
                        id = gId,
                        name = "Imported Pack " .. math.random(10, 99),
                        isFolder = false,
                        parentId = currentFolderId,
                        collapsed = false,
                        order = 100,
                        mode = "RANDOM",
                        lastIndex = 0,
                        texts = {}
                    }
                    currentGroupId = gId
                    importedGroups = importedGroups + 1
                end

                local targetGrp = prof.items[currentGroupId]
                if targetGrp and not targetGrp.isFolder then
                    local canFollow = isFollow and (#targetGrp.texts > 0)
                    table.insert(targetGrp.texts, { text = strtrim(msgText), channel = upperCh, isFollowup = canFollow or nil })
                    importedMessages = importedMessages + 1
                end
            end
        end
    end

    return importedFolders, importedGroups, importedMessages
end

local function SwitchImpExpTab(tab)
    currentImpExpTab = tab
    local isExport = (tab == "EXPORT")
    if tabExportBtn.isRed ~= isExport then
        NS.ApplyTrp3ButtonStyle(tabExportBtn, isExport)
    end
    if tabImportBtn.isRed ~= (not isExport) then
        NS.ApplyTrp3ButtonStyle(tabImportBtn, not isExport)
    end
    if isExport then
        loadExampleBtn:Hide()
        clearImpExpBtn:Hide()
        impExpPlaceholder:Hide()
        impExpHelp:SetText(L.EXPORT_HELP)
        impExpActionBtn:SetText(L.BTN_EXPORT_COMPACT)
        local text = ExportToText("ALL")
        impExpEditBox:SetText(text)
        impExpEditBox:SetFocus()
        impExpEditBox:HighlightText()
    else
        loadExampleBtn:Show()
        clearImpExpBtn:Show()
        impExpHelp:SetText(L.IMPORT_HELP)
        impExpActionBtn:SetText(L.BTN_IMPORT_NOW)
        impExpEditBox:SetText(EXAMPLE_IMPORT_TEMPLATE)
        impExpEditBox:SetFocus()
        UpdatePlaceholder()
    end
end

tabExportBtn:SetScript("OnClick", function() SwitchImpExpTab("EXPORT") end)
tabImportBtn:SetScript("OnClick", function() SwitchImpExpTab("IMPORT") end)

impExpActionBtn:SetScript("OnClick", function()
    if currentImpExpTab == "EXPORT" then
        local cur = impExpEditBox:GetText()
        if cur:match("^!QRPF:[12]:") then
            impExpEditBox:SetText(ExportToText("ALL"))
            impExpActionBtn:SetText(L.BTN_EXPORT_COMPACT)
        else
            local code
            if LibDeflate then
                local compressed = LibDeflate:CompressDeflate(cur)
                code = "!QRPF:2:" .. LibDeflate:EncodeForPrint(compressed)
            else
                code = "!QRPF:1:" .. NS.Base64Encode(cur)
            end
            impExpEditBox:SetText(code)
            impExpActionBtn:SetText(L.BTN_EXPORT_READABLE)
        end
        impExpEditBox:SetFocus()
        impExpEditBox:HighlightText()
    else
        local text = impExpEditBox:GetText()
        local fCount, gCount, mCount = ImportFromText(text)
        if NS.RefreshMainWindow then NS.RefreshMainWindow() end
        if NS.RefreshQuickWindow then NS.RefreshQuickWindow() end
        print(string.format(L.MSG_IMPORTED, fCount, gCount, mCount))
        impExpWin:Hide()
    end
end)

function NS.OpenImpExpWindow(tab)
    SwitchImpExpTab(tab or "EXPORT")
    impExpWin:Show()
end

NS.RegisterLocaleRefresh(function()
    EXAMPLE_IMPORT_TEMPLATE = L.EXAMPLE_TEMPLATE
    impExpTitle:SetText(L.IMPEXP_TITLE)
    NS.SetFrameTooltip(impExpCloseBtn, L.CLOSE, L.IMPEXP_CLOSE_TIP)
    tabExportBtn:SetText(L.TAB_EXPORT)
    tabImportBtn:SetText(L.TAB_IMPORT)
    loadExampleBtn:SetText(L.BTN_LOAD_EXAMPLE)
    NS.SetFrameTooltip(loadExampleBtn, L.BTN_LOAD_EXAMPLE, L.LOAD_EXAMPLE_TIP)
    clearImpExpBtn:SetText(L.BTN_CLEAR)
    NS.SetFrameTooltip(clearImpExpBtn, L.CLEAR_TITLE, L.CLEAR_TIP)
    impExpPlaceholder:SetText(EXAMPLE_IMPORT_TEMPLATE)
    if impExpWin:IsShown() then
        SwitchImpExpTab(currentImpExpTab)
    end
end)
