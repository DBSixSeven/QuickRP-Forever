local _, NS = ...
local L = NS.L

-- =========================================================================
-- MAIN EDITOR WINDOW
-- =========================================================================
local mainWin = NS.CreateThemedFrame("Frame", "QuickRPForeverMainWindow", UIParent)
mainWin:SetSize(800, 550)
mainWin:SetPoint("CENTER")
mainWin:SetFrameStrata("HIGH")
mainWin:SetToplevel(true)
mainWin:SetBackdrop(NS.BACKDROP_MAIN_WINDOW)
mainWin:SetBackdropColor(0.11, 0.08, 0.07, 0.98)
mainWin:SetBackdropBorderColor(0.55, 0.42, 0.28, 1)
mainWin:SetMovable(true)
mainWin:EnableMouse(true)
mainWin:SetClampedToScreen(true)
mainWin:RegisterForDrag("LeftButton")
mainWin:SetScript("OnDragStart", mainWin.StartMoving)
mainWin:SetScript("OnDragStop", mainWin.StopMovingOrSizing)
mainWin:Hide()

table.insert(UISpecialFrames, "QuickRPForeverMainWindow")

-- Top Window Header
local mainTitle = mainWin:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
mainTitle:SetPoint("TOPLEFT", mainWin, "TOPLEFT", 18, -12)
mainTitle:SetText("|cffffd100QuickRP|r |cffffffffForever|r")

local mainSubTitle = mainWin:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
mainSubTitle:SetPoint("LEFT", mainTitle, "RIGHT", 10, -1)
mainSubTitle:SetText(L.MAIN_SUBTITLE)

local mainCloseBtn = CreateFrame("Button", nil, mainWin, "UIPanelCloseButton")
mainCloseBtn:SetPoint("TOPRIGHT", mainWin, "TOPRIGHT", -4, -4)
NS.SetFrameTooltip(mainCloseBtn, L.CLOSE_EDITOR, L.CLOSE_EDITOR_TIP)

local mainSettingsBtn = CreateFrame("Button", nil, mainWin)
mainSettingsBtn:SetSize(20, 20)
mainSettingsBtn:SetPoint("RIGHT", mainCloseBtn, "LEFT", -4, 0)
mainSettingsBtn:SetNormalTexture("Interface\\Buttons\\UI-OptionsButton")
mainSettingsBtn:SetPushedTexture("Interface\\Buttons\\UI-OptionsButton")
local mainSettingsPushed = mainSettingsBtn:GetPushedTexture()
if mainSettingsPushed then
    mainSettingsPushed:SetVertexColor(0.75, 0.75, 0.75)
end
mainSettingsBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
mainSettingsBtn:SetScript("OnClick", function()
    NS.OpenSettings()
end)
NS.SetFrameTooltip(mainSettingsBtn, L.SETTINGS_BTN_TITLE, L.SETTINGS_BTN_TIP)

local mainTourBtn = NS.CreateTrp3Button(mainWin, "?", false, "GameFontNormalSmall")
mainTourBtn:SetSize(22, 20)
mainTourBtn:SetPoint("RIGHT", mainSettingsBtn, "LEFT", -4, 0)
mainTourBtn:SetScript("OnClick", function()
    if NS.StartTour then NS.StartTour() end
end)
NS.SetFrameTooltip(mainTourBtn, L.TOUR_BTN_TITLE, L.TOUR_BTN_TIP)

mainWin.CloseButton = mainCloseBtn
mainWin.SettingsButton = mainSettingsBtn
if NS.RegisterAppearanceFrame then NS.RegisterAppearanceFrame(mainWin, "window", 0.11, 0.08, 0.07, 0.55, 0.42, 0.28) end
if NS.Skins then
    NS.Skins:RegisterFontString(mainTitle)
    NS.Skins:RegisterFontString(mainSubTitle)
    NS.Skins:RegisterCloseButton(mainCloseBtn, true)
    NS.Skins:RegisterIconButton(mainSettingsBtn, { isIconTexture = true, pad = 3, textureFile = "Interface\\Buttons\\UI-OptionsButton" })
end

local mainProfileBtn = NS.CreateTrp3Button(mainWin, "Profile", false, "GameFontNormalSmall")
mainProfileBtn:SetSize(160, 20)
mainProfileBtn:SetPoint("RIGHT", mainTourBtn, "LEFT", -6, 0)
mainProfileBtn:SetScript("OnClick", function(self)
    NS.OpenProfileMenu(self, "SWITCH")
end)
NS.SetFrameTooltip(mainProfileBtn, "RP Character Profile", "Click to switch between your saved RP character profiles.")

-- -------------------------------------------------------------------------
-- LEFT SIDEBAR: Hierarchical Navigation (Folders & Groups)
-- -------------------------------------------------------------------------
local leftBg = NS.CreateThemedFrame("Frame", nil, mainWin)
leftBg:SetPoint("TOPLEFT", mainWin, "TOPLEFT", 12, -36)
leftBg:SetPoint("BOTTOMLEFT", mainWin, "BOTTOMLEFT", 12, 12)
leftBg:SetWidth(224)
leftBg:SetBackdrop(NS.BACKDROP_PANEL_DARK)
leftBg:SetBackdropColor(0.07, 0.05, 0.04, 0.92)
leftBg:SetBackdropBorderColor(0.36, 0.28, 0.20, 0.85)
if NS.RegisterAppearanceFrame then NS.RegisterAppearanceFrame(leftBg, "panel", 0.07, 0.05, 0.04, 0.36, 0.28, 0.20) end
mainWin.Sidebar = leftBg

local sidebarWatermark = leftBg:CreateTexture(nil, "BACKGROUND", nil, 1)
sidebarWatermark:SetSize(80, 80)
sidebarWatermark:SetPoint("BOTTOM", leftBg, "BOTTOM", 0, 192)
sidebarWatermark:SetTexture("Interface\\AddOns\\QuickRPForever\\Media\\Icons\\qrpf")
sidebarWatermark:SetVertexColor(0.60, 0.48, 0.35, 0.16)

local groupHeader = leftBg:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
groupHeader:SetPoint("TOPLEFT", leftBg, "TOPLEFT", 10, -8)
groupHeader:SetText(L.SIDEBAR_HEADER)

local groupScroll = CreateFrame("ScrollFrame", nil, leftBg, "UIPanelScrollFrameTemplate")
groupScroll:SetPoint("TOPLEFT", leftBg, "TOPLEFT", 6, -26)
groupScroll:SetPoint("BOTTOMRIGHT", leftBg, "BOTTOMRIGHT", -26, 188)
mainWin.SidebarScroll = groupScroll
if NS.Skins then NS.Skins:RegisterScrollFrame(groupScroll) end

local groupChild = CreateFrame("Frame", nil, groupScroll)
groupChild:SetSize(188, 1)
groupScroll:SetScrollChild(groupChild)

-- -------------------------------------------------------------------------
-- ACTION BUTTONS BELOW FOLDER NAMES (Play, Delete, Import/Export)
-- -------------------------------------------------------------------------
local actionsHeader = leftBg:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
actionsHeader:SetPoint("BOTTOMLEFT", leftBg, "BOTTOMLEFT", 12, 168)
actionsHeader:SetText(L.ACTIONS_HEADER)

local playBtn = NS.CreateTrp3Button(leftBg, L.BTN_PLAY, true, "GameFontNormalSmall")
playBtn:SetSize(84, 22)
playBtn:SetPoint("BOTTOMLEFT", leftBg, "BOTTOMLEFT", 10, 144)
NS.SetFrameTooltip(playBtn, L.PLAY_GROUP, L.PLAY_GROUP_TIP)

local delItemBtn = NS.CreateTrp3Button(leftBg, L.BTN_DELETE, false, "GameFontNormalSmall")
delItemBtn:SetSize(114, 22)
delItemBtn:SetPoint("BOTTOMRIGHT", leftBg, "BOTTOMRIGHT", -10, 144)
NS.SetFrameTooltip(delItemBtn, L.DELETE_ITEM, L.DELETE_ITEM_TIP)

local impExpBtn = NS.CreateTrp3Button(leftBg, L.BTN_IMP_EXP, false, "GameFontNormalSmall")
impExpBtn:SetSize(204, 22)
impExpBtn:SetPoint("BOTTOM", leftBg, "BOTTOM", 0, 120)
NS.SetFrameTooltip(impExpBtn, L.IMP_EXP_TIP_TITLE, L.IMP_EXP_TIP_DESC)

-- -------------------------------------------------------------------------
-- CREATE NEW SECTION (Name box, + Group button, + Folder button)
-- -------------------------------------------------------------------------
local createHeader = leftBg:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
createHeader:SetPoint("BOTTOMLEFT", leftBg, "BOTTOMLEFT", 12, 98)
createHeader:SetText(L.CREATE_HEADER)

local newNameBox = NS.CreateThemedFrame("EditBox", nil, leftBg, "InputBoxTemplate")
newNameBox:SetSize(204, 20)
newNameBox:SetPoint("BOTTOM", leftBg, "BOTTOM", 0, 76)
newNameBox:SetAutoFocus(false)
newNameBox:SetFontObject("ChatFontNormal")
if NS.Skins then NS.Skins:RegisterEditBox(newNameBox) end
newNameBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
NS.SetFrameTooltip(newNameBox, L.NEW_NAME, L.NEW_NAME_TIP)

local addGroupBtn = NS.CreateTrp3Button(leftBg, L.BTN_NEW_GROUP, true, "GameFontNormalSmall")
addGroupBtn:SetSize(204, 22)
addGroupBtn:SetPoint("BOTTOM", leftBg, "BOTTOM", 0, 52)
NS.SetFrameTooltip(addGroupBtn, L.NEW_GROUP_TITLE, L.NEW_GROUP_TIP)

local addFolderBtn = NS.CreateTrp3Button(leftBg, L.BTN_NEW_FOLDER, false, "GameFontNormalSmall")
addFolderBtn:SetSize(204, 22)
addFolderBtn:SetPoint("BOTTOM", leftBg, "BOTTOM", 0, 28)
NS.SetFrameTooltip(addFolderBtn, L.NEW_FOLDER_TITLE, L.NEW_FOLDER_TIP)

-- Toggle Quick RP Window Button
local toggleRpWinBtn = NS.CreateTrp3Button(leftBg, L.BTN_QUICK_WIN, false)
toggleRpWinBtn:SetSize(204, 22)
toggleRpWinBtn:SetPoint("BOTTOM", leftBg, "BOTTOM", 0, 4)
NS.SetFrameTooltip(toggleRpWinBtn, L.QUICK_WIN_TITLE, L.QUICK_WIN_TIP)
toggleRpWinBtn:SetScript("OnClick", function()
    NS.ToggleQuickWindow()
end)

-- -------------------------------------------------------------------------
-- RIGHT CONTENT PANEL: Group Messages & Cards OR Folder Management
-- -------------------------------------------------------------------------
local rightBg = NS.CreateThemedFrame("Frame", nil, mainWin)
rightBg:SetPoint("TOPLEFT", leftBg, "TOPRIGHT", 8, 0)
rightBg:SetPoint("BOTTOMRIGHT", mainWin, "BOTTOMRIGHT", -12, 12)
rightBg:SetBackdrop(NS.BACKDROP_PANEL_DARK)
rightBg:SetBackdropColor(0.08, 0.06, 0.05, 0.85)
rightBg:SetBackdropBorderColor(0.36, 0.28, 0.20, 0.85)
if NS.RegisterAppearanceFrame then NS.RegisterAppearanceFrame(rightBg, "panel", 0.08, 0.06, 0.05, 0.36, 0.28, 0.20) end
mainWin.RightPanel = rightBg

-- Content Header
local itemTitle = rightBg:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
itemTitle:SetPoint("TOPLEFT", rightBg, "TOPLEFT", 14, -10)

local itemSubInfo = rightBg:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
itemSubInfo:SetPoint("LEFT", itemTitle, "RIGHT", 10, -1)

local renameBtn = NS.CreateTrp3Button(rightBg, L.BTN_RENAME, false, "GameFontNormalSmall")
renameBtn:SetSize(82, 22)
renameBtn:SetPoint("TOPRIGHT", rightBg, "TOPRIGHT", -10, -8)
NS.SetFrameTooltip(renameBtn, L.BTN_RENAME, L.RENAME_TIP)

local renameBox = NS.CreateThemedFrame("EditBox", nil, rightBg, "InputBoxTemplate")
renameBox:SetSize(220, 22)
renameBox:SetPoint("TOPLEFT", rightBg, "TOPLEFT", 16, -8)
renameBox:SetAutoFocus(false)
renameBox:SetFontObject("ChatFontNormal")
renameBox:Hide()
if NS.Skins then NS.Skins:RegisterEditBox(renameBox) end

local saveRenameBtn = NS.CreateTrp3Button(rightBg, L.BTN_SAVE, true, "GameFontNormalSmall")
saveRenameBtn:SetSize(74, 22)
saveRenameBtn:SetPoint("LEFT", renameBox, "RIGHT", 6, 0)
saveRenameBtn:Hide()

local cancelRenameBtn = NS.CreateTrp3Button(rightBg, L.BTN_CANCEL, false, "GameFontNormalSmall")
cancelRenameBtn:SetSize(70, 22)
cancelRenameBtn:SetPoint("LEFT", saveRenameBtn, "RIGHT", 4, 0)
cancelRenameBtn:Hide()

local function HideRenameControls()
    renameBox:Hide()
    renameBox:ClearFocus()
    saveRenameBtn:Hide()
    cancelRenameBtn:Hide()
    itemTitle:Show()
    itemSubInfo:Show()
    local prof = NS.GetProfile()
    if prof and prof.items and prof.items[prof.selectedId] then
        renameBtn:Show()
    end
end

local function CommitRename()
    local prof = NS.GetProfile()
    local cur = prof and prof.items and prof.items[prof.selectedId]
    local newName = strtrim(renameBox:GetText() or "")
    if cur and newName ~= "" then
        cur.name = newName
    end
    HideRenameControls()
    if NS.RefreshMainWindow then NS.RefreshMainWindow() end
end

renameBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    local cur = prof and prof.items and prof.items[prof.selectedId]
    if not cur then return end
    itemTitle:Hide()
    itemSubInfo:Hide()
    renameBtn:Hide()
    renameBox:SetText(cur.name or "")
    renameBox:Show()
    saveRenameBtn:Show()
    cancelRenameBtn:Show()
    renameBox:SetFocus()
    renameBox:HighlightText()
end)

renameBox:SetScript("OnEnterPressed", CommitRename)
renameBox:SetScript("OnEscapePressed", HideRenameControls)
saveRenameBtn:SetScript("OnClick", CommitRename)
cancelRenameBtn:SetScript("OnClick", HideRenameControls)

-- -------------------------------------------------------------------------
-- SEQUENCE BUILDER & PLAYBACK CONTROLS (Row 1 below Title)
-- -------------------------------------------------------------------------
local seqModeBtn = NS.CreateTrp3Button(rightBg, L.BTN_MODE_SEQ, false)
seqModeBtn:SetSize(142, 24)
seqModeBtn:SetPoint("TOPLEFT", rightBg, "TOPLEFT", 12, -36)
NS.SetFrameTooltip(seqModeBtn, L.MODE_TIP_TITLE, L.MODE_TIP_DESC)

local resetSeqBtn = NS.CreateTrp3Button(rightBg, L.BTN_RESET_SEQ, false, "GameFontNormalSmall")
resetSeqBtn:SetSize(125, 24)
resetSeqBtn:SetPoint("LEFT", seqModeBtn, "RIGHT", 6, 0)
NS.SetFrameTooltip(resetSeqBtn, L.RESET_SEQ_TITLE, L.RESET_SEQ_TIP)

local seqStatusLabel = rightBg:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
seqStatusLabel:SetPoint("LEFT", resetSeqBtn, "RIGHT", 10, 0)

local playNextBtn = NS.CreateTrp3Button(rightBg, L.BTN_PLAY_NEXT, true)
playNextBtn:SetSize(142, 24)
playNextBtn:SetPoint("TOPRIGHT", rightBg, "TOPRIGHT", -10, -36)
NS.SetFrameTooltip(playNextBtn, L.PLAY_NEXT_TITLE, L.PLAY_NEXT_TIP)

-- -------------------------------------------------------------------------
-- INLINE ADD STEP / LINE BAR (Row 2 below Sequence Bar)
-- -------------------------------------------------------------------------
local addLineChannelBtn = NS.CreateTrp3Button(rightBg, L.CH_EMOTE, false)
addLineChannelBtn:SetSize(82, 24)
addLineChannelBtn:SetPoint("TOPLEFT", rightBg, "TOPLEFT", 12, -66)
addLineChannelBtn.currentChannel = "EMOTE"
NS.SetFrameTooltip(addLineChannelBtn, L.SELECT_CHANNEL, L.SELECT_CHANNEL_TIP)

addLineChannelBtn:SetScript("OnClick", function(self)
    NS.OpenChannelMenu(self, function(selectedCh)
        self.currentChannel = selectedCh
        local info = NS.CHANNEL_INFO[selectedCh]
        self:SetText(info.label)
        local fs = self:GetFontString()
        if fs then
            fs:SetTextColor(info.color.r, info.color.g, info.color.b)
        end
    end, self.currentChannel)
end)

local addLineBtn = NS.CreateTrp3Button(rightBg, L.BTN_ADD_STEP, true)
addLineBtn:SetSize(108, 24)
addLineBtn:SetPoint("TOPRIGHT", rightBg, "TOPRIGHT", -10, -66)
NS.SetFrameTooltip(addLineBtn, L.ADD_STEP_TITLE, L.ADD_STEP_TIP)

local newLineBox = NS.CreateThemedFrame("EditBox", nil, rightBg, "InputBoxTemplate")
newLineBox:SetPoint("LEFT", addLineChannelBtn, "RIGHT", 8, 0)
newLineBox:SetPoint("RIGHT", addLineBtn, "LEFT", -6, 0)
newLineBox:SetHeight(24)
newLineBox:SetAutoFocus(false)
newLineBox:SetFontObject("ChatFontNormal")
if NS.Skins then NS.Skins:RegisterEditBox(newLineBox) end
newLineBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
NS.SetFrameTooltip(newLineBox, L.NEW_STEP_TITLE, L.NEW_STEP_TIP)

newLineBox:SetScript("OnEnterPressed", function()
    local func = addLineBtn:GetScript("OnClick")
    if func then func(addLineBtn) end
end)

-- Tokens Helper Banner
local tokenBannerFrame = CreateFrame("Frame", nil, rightBg)
tokenBannerFrame:SetPoint("TOPLEFT", addLineChannelBtn, "BOTTOMLEFT", 0, -4)
tokenBannerFrame:SetPoint("RIGHT", rightBg, "RIGHT", -10, 0)
tokenBannerFrame:SetHeight(18)
tokenBannerFrame:EnableMouse(true)

local tokenBanner = tokenBannerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
tokenBanner:SetPoint("TOPLEFT", tokenBannerFrame, "TOPLEFT", 0, 0)
tokenBanner:SetPoint("TOPRIGHT", tokenBannerFrame, "TOPRIGHT", 0, 0)
tokenBanner:SetJustifyH("LEFT")
tokenBanner:SetJustifyV("TOP")
tokenBanner:SetWordWrap(true)
tokenBanner:SetNonSpaceWrap(true)
tokenBanner:SetText(L.TOKEN_BANNER)

NS.MainWinUI = {
    mainWin = mainWin,
    profileBtn = mainProfileBtn,
    settingsBtn = mainSettingsBtn,
    tourBtn = mainTourBtn,
    sidebar = leftBg,
    rightPanel = rightBg,
    seqModeBtn = seqModeBtn,
    playNextBtn = playNextBtn,
    channelBtn = addLineChannelBtn,
    newLineBox = newLineBox,
    addLineBtn = addLineBtn,
    tokenBanner = tokenBannerFrame,
    quickWinBtn = toggleRpWinBtn,
    impExpBtn = impExpBtn,
}

local function MeasureButtonTextWidth(btn, fallback)
    local fs = btn:GetFontString()
    if not fs then return fallback end
    if fs.GetUnboundedStringWidth then
        local w = fs:GetUnboundedStringWidth()
        if w and w > 0 then return w end
    end
    btn:SetWidth(350)
    local w = fs:GetStringWidth()
    return (w and w > 0) and w or fallback
end

local function UpdateMainLayoutSizes()
    local addW = math.max(96, MeasureButtonTextWidth(addLineBtn, 76) + 24)
    addLineBtn:SetWidth(addW)

    local delW = math.min(134, math.max(106, MeasureButtonTextWidth(delItemBtn, 86) + 20))
    delItemBtn:SetWidth(delW)
    playBtn:SetWidth(204 - delW - 6)

    local bannerW = rightBg:GetWidth()
    if not bannerW or bannerW <= 0 then bannerW = 530 end
    tokenBanner:SetWidth(math.max(360, bannerW - 22))
    tokenBannerFrame:SetHeight(math.max(18, tokenBanner:GetStringHeight() + 6))
end

NS.SetFrameTooltip(tokenBannerFrame, L.TOKEN_GUIDE_TITLE, L.TOKEN_GUIDE_DESC, "ANCHOR_BOTTOMLEFT")

-- Content Scroll Frame
local lineScroll = CreateFrame("ScrollFrame", nil, rightBg, "UIPanelScrollFrameTemplate")
lineScroll:SetPoint("TOPLEFT", tokenBannerFrame, "BOTTOMLEFT", 0, -4)
lineScroll:SetPoint("BOTTOMRIGHT", rightBg, "BOTTOMRIGHT", -26, 8)
mainWin.ContentScroll = lineScroll
if NS.Skins then NS.Skins:RegisterScrollFrame(lineScroll) end

local lineChild = CreateFrame("Frame", nil, lineScroll)
lineChild:SetSize(508, 1)
lineScroll:SetScrollChild(lineChild)

local function GetLineContentWidth()
    local w = lineScroll:GetWidth()
    if not w or w <= 0 then w = 508 end
    lineChild:SetWidth(w)
    return w
end

impExpBtn:SetScript("OnClick", function()
    NS.OpenImpExpWindow("EXPORT")
end)

-- =========================================================================
-- REFRESH MAIN WINDOW & POOLS (TREE VIEW, FOLDER DASHBOARD & CARDS)
-- =========================================================================
local sidebarBtnPool = {}
local cardPool = {}
local folderRowPool = {}

local function SortByOrder(a, b)
    if (a.order or 1) ~= (b.order or 1) then
        return (a.order or 1) < (b.order or 1)
    end
    return (a.name or "") < (b.name or "")
end

local function OnSidebarBtnClick(self)
    local prof = NS.GetProfile()
    local item = self.itemData
    if not prof or not item then return end
    prof.selectedId = item.id
    if item.isFolder then
        item.collapsed = not item.collapsed
    end
    NS.RefreshMainWindow()
end

function NS.RefreshMainWindow()
    if not mainWin:IsShown() then
        mainWin._dirty = true
        return
    end
    mainWin._dirty = false
    local prof = NS.GetProfile()
    if not prof or not prof.items then return end

    if NS.db then
        mainProfileBtn:SetText(NS.db:GetCurrentProfile())
    end

    for _, btn in ipairs(sidebarBtnPool) do btn:Hide() end

    local tree = NS.GetOrderedSidebarTree()

    if not prof.selectedId or not prof.items[prof.selectedId] then
        if #tree > 0 then
            prof.selectedId = tree[1].item.id
        else
            prof.selectedId = nil
        end
    end

    local sy = -2
    for i, node in ipairs(tree) do
        local item = node.item
        local depth = node.depth
        local btn = sidebarBtnPool[i]
        if not btn then
            btn = NS.CreateTrp3Button(groupChild, nil, false, "GameFontNormal", "LEFT")
            btn:RegisterForDrag("LeftButton")

            btn:SetScript("OnDragStart", function(self)
                NS.draggedItem = self.itemData
                if not NS.draggedItem then return end
                NS.dragGhostText:SetText(NS.draggedItem.name)
                NS.dragGhostIcon:SetTexture(NS.draggedItem.isFolder and "Interface\\Icons\\INV_Misc_Bag_08" or "Interface\\Icons\\INV_Misc_Note_01")
                NS.dragGhost:Show()
            end)

            btn:SetScript("OnDragStop", function(self)
                NS.dragGhost:Hide()
                if not NS.draggedItem then return end

                local targetBtn = nil
                for _, b in ipairs(sidebarBtnPool) do
                    if b:IsShown() and b:IsMouseOver() and b ~= self then
                        targetBtn = b
                        break
                    end
                end

                if targetBtn and targetBtn.itemData then
                    local targetItem = targetBtn.itemData
                    if targetItem.isFolder then
                        if not NS.draggedItem.isFolder and NS.draggedItem.parentId ~= targetItem.id then
                            NS.draggedItem.parentId = targetItem.id
                            targetItem.collapsed = false
                            print(string.format(L.MSG_MOVED_TO_FOLDER, NS.draggedItem.name, targetItem.name))
                        end
                    else
                        NS.draggedItem.parentId = targetItem.parentId
                        local oldOrd = NS.draggedItem.order or 1
                        NS.draggedItem.order = (targetItem.order or 1)
                        targetItem.order = oldOrd
                        print(string.format(L.MSG_REORDERED, NS.draggedItem.name))
                    end
                elseif leftBg:IsMouseOver() then
                    if NS.draggedItem.parentId ~= nil then
                        NS.draggedItem.parentId = nil
                        print(string.format(L.MSG_MOVED_TO_ROOT, NS.draggedItem.name))
                    end
                end

                NS.draggedItem = nil
                NS.RefreshMainWindow()
            end)

            btn:SetScript("OnClick", OnSidebarBtnClick)
            sidebarBtnPool[i] = btn
        end

        btn.itemData = item
        local isSelected = (item.id == prof.selectedId)
        btn.isSelectedItem = isSelected

        local btnWidth = (depth == 0) and 182 or 166
        local btnX = (depth == 0) and 2 or 16
        btn:SetSize(btnWidth, 26)
        btn:SetPoint("TOPLEFT", groupChild, "TOPLEFT", btnX, sy)

        if item.isFolder then
            local arrowTex = item.collapsed and "Interface\\Buttons\\UI-PlusButton-Up" or "Interface\\Buttons\\UI-MinusButton-Up"
            local folderIcon = "Interface\\Icons\\INV_Misc_Bag_08"
            local folderLabel = "|T" .. arrowTex .. ":12:12:0:0|t |T" .. folderIcon .. ":14:14:0:0|t " .. item.name
            btn:SetText(isSelected and ("|cffffd100" .. folderLabel .. "|r") or folderLabel)

            if NS.Skins and NS.Skins:IsExternalSkinActive() then
                NS.Skins:ApplySidebarRow(btn, isSelected)
            else
                if isSelected then
                    btn:SetBackdropColor(0.28, 0.20, 0.12, 0.98)
                    btn:SetBackdropBorderColor(0.95, 0.75, 0.25, 1)
                else
                    btn:SetBackdropColor(0.18, 0.13, 0.09, 0.90)
                    btn:SetBackdropBorderColor(0.50, 0.38, 0.26, 0.8)
                end
            end

            NS.SetFrameTooltip(btn, L.FOLDER_PREFIX .. item.name, L.SIDEBAR_FOLDER_TIP)
        else
            local count = item.texts and #item.texts or 0
            local noteIcon = "Interface\\Icons\\INV_Misc_Note_01"
            local pfx = (depth == 1) and "  |T" .. noteIcon .. ":14:14:0:0|t " or "|T" .. noteIcon .. ":14:14:0:0|t "
            local grpLabel = pfx .. item.name .. "  |cff888888(" .. count .. ")|r"

            if isSelected then
                btn:SetText("|cffffd100" .. grpLabel .. "|r")
            else
                btn:SetText(grpLabel)
            end

            if NS.Skins and NS.Skins:IsExternalSkinActive() then
                NS.Skins:ApplySidebarRow(btn, isSelected)
            else
                if isSelected then
                    btn:SetBackdropColor(0.26, 0.19, 0.12, 0.98)
                    btn:SetBackdropBorderColor(0.95, 0.75, 0.25, 1)
                else
                    btn:SetBackdropColor(0.14, 0.11, 0.09, 0.85)
                    btn:SetBackdropBorderColor(0.35, 0.28, 0.20, 0.8)
                end
            end

            NS.SetFrameTooltip(btn, L.GROUP_PREFIX .. item.name, L.SIDEBAR_GROUP_TIP)
        end

        btn:Show()
        sy = sy - 30
    end
    groupChild:SetHeight(math.max(1, -sy + 6))

    for _, card in ipairs(cardPool) do card:Hide() end
    for _, row in ipairs(folderRowPool) do row:Hide() end

    local currentItem = prof.items[prof.selectedId]
    HideRenameControls()

    if not currentItem then
        itemTitle:SetText(L.NO_ITEM_SELECTED)
        itemSubInfo:SetText("")
        renameBtn:Hide()
        seqModeBtn:Hide()
        resetSeqBtn:Hide()
        playNextBtn:Hide()
        seqStatusLabel:Hide()
        delItemBtn:Hide()
        addLineChannelBtn:Hide()
        newLineBox:Hide()
        addLineBtn:Hide()
        tokenBannerFrame:Hide()
        lineChild:SetHeight(1)
        return
    end

    delItemBtn:Show()
    renameBtn:Show()

    if currentItem.isFolder then
        seqModeBtn:Hide()
        resetSeqBtn:Hide()
        playNextBtn:Hide()
        seqStatusLabel:Hide()
        addLineChannelBtn:Hide()
        newLineBox:Hide()
        addLineBtn:Hide()
        tokenBannerFrame:Hide()

        itemTitle:SetText("|TInterface\\Icons\\INV_Misc_Bag_08:18:18:0:0|t |cffffd100" .. currentItem.name .. "|r")
        delItemBtn:SetText(L.BTN_DELETE_FOLDER)
        playBtn:SetText(L.BTN_PLAY)
        NS.SetFrameTooltip(delItemBtn, L.BTN_DELETE_FOLDER, L.DELETE_FOLDER_TIP)
        NS.SetFrameTooltip(playBtn, L.PLAY_FOLDER, L.PLAY_FOLDER_TIP)

        local kids = {}
        for _, it in pairs(prof.items) do
            if not it.isFolder and it.parentId == currentItem.id then
                table.insert(kids, it)
            end
        end
        table.sort(kids, SortByOrder)

        itemSubInfo:SetText(#kids == 1 and L.FOLDER_CONTAINS_ONE or string.format(L.FOLDER_CONTAINS_MANY, #kids))

        local rowW = GetLineContentWidth()
        local fy = -4
        for idx, child in ipairs(kids) do
            local row = folderRowPool[idx]
            if not row then
                row = NS.CreateThemedFrame("Frame", nil, lineChild)
                row:SetSize(rowW, 42)
                row:SetBackdrop(NS.BACKDROP_CARD)
                row:SetBackdropColor(0.12, 0.09, 0.08, 0.90)
                row:SetBackdropBorderColor(0.36, 0.28, 0.20, 0.80)
                if NS.RegisterAppearanceFrame then
                    NS.RegisterAppearanceFrame(row, "row", 0.12, 0.09, 0.08, 0.36, 0.28, 0.20)
                end

                local icon = row:CreateTexture(nil, "ARTWORK")
                icon:SetSize(24, 24)
                icon:SetPoint("LEFT", row, "LEFT", 10, 0)
                icon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
                row.icon = icon

                local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                lbl:SetPoint("LEFT", icon, "RIGHT", 10, 0)
                row.title = lbl

                local openBtn = NS.CreateTrp3Button(row, L.BTN_OPEN, true)
                openBtn:SetSize(64, 24)
                openBtn:SetPoint("RIGHT", row, "RIGHT", -10, 0)
                openBtn:SetScript("OnClick", function()
                    if row._prof and row._child then
                        row._prof.selectedId = row._child.id
                        NS.RefreshMainWindow()
                    end
                end)
                row.openBtn = openBtn

                local unparentBtn = NS.CreateTrp3Button(row, L.BTN_MOVE_ROOT, false)
                unparentBtn:SetSize(96, 24)
                unparentBtn:SetPoint("RIGHT", openBtn, "LEFT", -6, 0)
                unparentBtn:SetScript("OnClick", function()
                    if row._child then
                        row._child.parentId = nil
                        NS.RefreshMainWindow()
                    end
                end)
                row.unparentBtn = unparentBtn

                local upBtn = NS.CreateTrp3Button(row, "^", false, "GameFontNormalLarge")
                upBtn:SetSize(24, 24)
                upBtn:SetPoint("RIGHT", unparentBtn, "LEFT", -4, 0)
                upBtn:SetScript("OnClick", function()
                    if row._idx and row._idx > 1 and row._kids and row._child then
                        local prev = row._kids[row._idx - 1]
                        local tmp = row._child.order or 1
                        row._child.order = prev.order or 1
                        prev.order = tmp
                        NS.RefreshMainWindow()
                    end
                end)
                row.upBtn = upBtn

                local downBtn = NS.CreateTrp3Button(row, "v", false, "GameFontNormalLarge")
                downBtn:SetSize(24, 24)
                downBtn:SetPoint("RIGHT", upBtn, "LEFT", -3, 0)
                downBtn:SetScript("OnClick", function()
                    if row._idx and row._kids and row._idx < #row._kids and row._child then
                        local nxt = row._kids[row._idx + 1]
                        local tmp = row._child.order or 1
                        row._child.order = nxt.order or 1
                        nxt.order = tmp
                        NS.RefreshMainWindow()
                    end
                end)
                row.downBtn = downBtn

                folderRowPool[idx] = row
            end
            row:SetWidth(rowW)

            row:SetPoint("TOPLEFT", lineChild, "TOPLEFT", 0, fy)
            local msgCount = child.texts and #child.texts or 0
            local modeLabel = (child.mode == "SEQUENCE") and L.MODE_SEQUENTIAL or L.MODE_RANDOM
            row.title:SetText(child.name .. string.format(L.FOLDER_ROW_INFO, msgCount, modeLabel))
            row._prof = prof
            row._child = child
            row._idx = idx
            row._kids = kids

            row:Show()
            fy = fy - 48
        end
        lineChild:SetHeight(math.max(1, -fy + 6))

    else
        seqModeBtn:Show()
        playNextBtn:Show()
        addLineChannelBtn:Show()
        newLineBox:Show()
        addLineBtn:Show()
        tokenBannerFrame:Show()
        delItemBtn:SetText(L.BTN_DELETE_GROUP)
        playBtn:SetText(L.BTN_PLAY)
        NS.SetFrameTooltip(delItemBtn, L.BTN_DELETE_GROUP, L.DELETE_GROUP_TIP)
        NS.SetFrameTooltip(playBtn, L.PLAY_GROUP, L.PLAY_GROUP_SUB_TIP)

        local parentFolder = currentItem.parentId and prof.items[currentItem.parentId]
        if parentFolder then
            itemTitle:SetText("|TInterface\\Icons\\INV_Misc_Bag_08:14:14:0:0|t |cffaaaaaa" .. parentFolder.name .. " > |r|cffffd100" .. currentItem.name .. "|r")
        else
            itemTitle:SetText("|cffffd100" .. currentItem.name .. "|r")
        end

        local count = currentItem.texts and #currentItem.texts or 0
        local isSeq = (currentItem.mode == "SEQUENCE")
        itemSubInfo:SetText(isSeq and string.format(L.GROUP_SUB_SEQ, count) or string.format(L.GROUP_SUB_RND, count))

        seqModeBtn:SetText(isSeq and L.BTN_MODE_SEQ or L.BTN_MODE_RND)

        local nextIdx = 1
        local nextChainIdx, chainRootNum, chainSubNum, chainTotal = nil, nil, nil, nil
        if isSeq then
            resetSeqBtn:Show()
            nextIdx = ((currentItem.lastIndex or 0) % math.max(1, count)) + 1
            seqStatusLabel:SetText(string.format(L.NEXT_STEP_FMT, nextIdx, count))
            seqStatusLabel:Show()
            playNextBtn:SetText(string.format(L.PLAY_STEP_FMT, nextIdx))
        else
            nextChainIdx, chainRootNum, chainSubNum, chainTotal = NS.GetNextChainInfo(currentItem)
            if nextChainIdx then
                resetSeqBtn:Show()
                seqStatusLabel:SetText(string.format(L.CHAIN_NEXT_FMT, chainRootNum, chainSubNum, chainRootNum, chainTotal))
                seqStatusLabel:Show()
                playNextBtn:SetText(string.format(L.PLAY_CHAIN_FMT, chainRootNum, chainSubNum))
            else
                resetSeqBtn:Hide()
                seqStatusLabel:SetText(L.RANDOM_ORDER)
                seqStatusLabel:Show()
                playNextBtn:SetText(L.BTN_PLAY_RANDOM)
            end
        end

        local cardW = GetLineContentWidth()
        local cy = -2
        local curRootNum = 0
        local curSubNum = 0
        for i, entry in ipairs(currentItem.texts) do
            local isFollowup = (i > 1 and entry.isFollowup == true)
            if not isFollowup then
                curRootNum = curRootNum + 1
                curSubNum = 0
            else
                curSubNum = curSubNum + 1
            end

            local card = cardPool[i]
            if not card then
                card = NS.CreateThemedFrame("Frame", nil, lineChild)
                card:SetSize(cardW, 48)
                card:SetBackdrop(NS.BACKDROP_CARD)
                card:SetBackdropColor(0.12, 0.09, 0.08, 0.90)
                card:SetBackdropBorderColor(0.36, 0.28, 0.20, 0.80)

                local iconFrame = CreateFrame("Button", nil, card)
                iconFrame:SetSize(34, 34)
                iconFrame:SetPoint("LEFT", card, "LEFT", 7, 0)
                local iconTex = iconFrame:CreateTexture(nil, "ARTWORK")
                iconTex:SetAllPoints(iconFrame)
                iconFrame.icon = iconTex

                local iconBorder = NS.CreateThemedFrame("Frame", nil, iconFrame)
                iconBorder:SetAllPoints(iconFrame)
                iconBorder:SetBackdrop({
                    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                    edgeSize = 10,
                    insets   = { left = 1, right = 1, top = 1, bottom = 1 }
                })
                iconBorder:SetBackdropBorderColor(0.55, 0.42, 0.28, 0.9)
                card.iconBtn = iconFrame

                local headerLabel = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                headerLabel:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 8, 2)
                card.headerLabel = headerLabel

                local delBtn = NS.CreateTrp3Button(card, "x", false, "GameFontNormal")
                delBtn:SetSize(22, 24)
                delBtn:SetPoint("RIGHT", card, "RIGHT", -6, 0)
                NS.SetFrameTooltip(delBtn, L.DELETE_STEP, L.DELETE_STEP_TIP)
                card.delBtn = delBtn

                local playCardBtn = NS.CreateTrp3Button(card, ">", true, "GameFontNormalLarge")
                playCardBtn:SetSize(24, 24)
                playCardBtn:SetPoint("RIGHT", delBtn, "LEFT", -4, 0)
                NS.SetFrameTooltip(playCardBtn, L.PLAY_THIS_STEP, L.PLAY_THIS_STEP_TIP)
                card.playBtn = playCardBtn

                local downBtn = NS.CreateTrp3Button(card, "v", false, "GameFontNormal")
                downBtn:SetSize(22, 24)
                downBtn:SetPoint("RIGHT", playCardBtn, "LEFT", -4, 0)
                NS.SetFrameTooltip(downBtn, L.MOVE_DOWN, L.MOVE_DOWN_TIP)
                card.downBtn = downBtn

                local upBtn = NS.CreateTrp3Button(card, "^", false, "GameFontNormal")
                upBtn:SetSize(22, 24)
                upBtn:SetPoint("RIGHT", downBtn, "LEFT", -3, 0)
                NS.SetFrameTooltip(upBtn, L.MOVE_UP, L.MOVE_UP_TIP)
                card.upBtn = upBtn

                local chainBtn = NS.CreateTrp3Button(card, "->", false, "GameFontNormalSmall")
                chainBtn:SetSize(24, 24)
                chainBtn:SetPoint("RIGHT", upBtn, "LEFT", -3, 0)
                card.chainBtn = chainBtn

                local editBox = NS.CreateThemedFrame("EditBox", nil, card, "InputBoxTemplate")
                editBox:SetPoint("TOPLEFT", headerLabel, "BOTTOMLEFT", 0, -2)
                editBox:SetPoint("RIGHT", chainBtn, "LEFT", -6, 0)
                editBox:SetHeight(20)
                editBox:SetAutoFocus(false)
                editBox:SetFontObject("ChatFontNormal")
                NS.SetFrameTooltip(editBox, L.EDIT_MESSAGE, L.EDIT_MESSAGE_TIP)
                if NS.Skins then NS.Skins:RegisterEditBox(editBox) end
                card.editBox = editBox

                iconFrame:SetScript("OnClick", function(self)
                    if not card._entry then return end
                    NS.OpenChannelMenu(self, function(newCh)
                        card._entry.channel = newCh
                        NS.RefreshMainWindow()
                    end, card._entry.channel)
                end)
                iconFrame:SetScript("OnEnter", function(self)
                    local info = card._chInfo
                    if not info then return end
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:AddLine(L.CHANNEL_PREFIX .. info.label, info.color.r, info.color.g, info.color.b)
                    GameTooltip:AddLine(L.CLICK_SWITCH_CHANNEL, 0.8, 0.8, 0.8)
                    GameTooltip:Show()
                end)
                iconFrame:SetScript("OnLeave", function() GameTooltip:Hide() end)

                local function SaveEditedText(self)
                    local e = card._entry
                    if not e then return end
                    local updated = strtrim(self:GetText())
                    if updated ~= "" then
                        e.text = updated
                    else
                        self:SetText(e.text or "")
                    end
                end
                editBox:SetScript("OnEnterPressed", function(self)
                    SaveEditedText(self)
                    self:ClearFocus()
                    if card._index then
                        print(string.format(L.MSG_SAVED_STEP, card._index))
                    end
                end)
                editBox:SetScript("OnEditFocusLost", SaveEditedText)
                editBox:SetScript("OnEscapePressed", function(self)
                    self:SetText((card._entry and card._entry.text) or "")
                    self:ClearFocus()
                end)

                chainBtn:SetScript("OnClick", function()
                    local grp, e, idx = card._item, card._entry, card._index
                    if grp and e and idx and idx > 1 then
                        e.isFollowup = not e.isFollowup
                        if NS.ResetGroupProgress then NS.ResetGroupProgress(grp) end
                        NS.RefreshMainWindow()
                    end
                end)
                upBtn:SetScript("OnClick", function()
                    local grp, idx = card._item, card._index
                    if grp and idx and idx > 1 then
                        grp.texts[idx], grp.texts[idx - 1] = grp.texts[idx - 1], grp.texts[idx]
                        if grp.texts[1] then grp.texts[1].isFollowup = nil end
                        if NS.ResetGroupProgress then NS.ResetGroupProgress(grp) end
                        NS.RefreshMainWindow()
                    end
                end)
                downBtn:SetScript("OnClick", function()
                    local grp, idx = card._item, card._index
                    if grp and idx and idx < #grp.texts then
                        grp.texts[idx], grp.texts[idx + 1] = grp.texts[idx + 1], grp.texts[idx]
                        if grp.texts[1] then grp.texts[1].isFollowup = nil end
                        if NS.ResetGroupProgress then NS.ResetGroupProgress(grp) end
                        NS.RefreshMainWindow()
                    end
                end)
                playCardBtn:SetScript("OnClick", function()
                    if card._item and card._entry and card._index then
                        card._item.lastIndex = card._index
                        NS.SendLine(card._entry)
                        NS.RefreshMainWindow()
                    end
                end)
                delBtn:SetScript("OnClick", function()
                    if card._item and card._index then
                        table.remove(card._item.texts, card._index)
                        if card._item.texts[1] then card._item.texts[1].isFollowup = nil end
                        if NS.ResetGroupProgress then NS.ResetGroupProgress(card._item) end
                        NS.RefreshMainWindow()
                    end
                end)

                cardPool[i] = card
            end

            local indentX = isFollowup and 18 or 0
            card:SetWidth(math.max(180, cardW - indentX))
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", lineChild, "TOPLEFT", indentX, cy)

            if i == 1 then
                card.chainBtn:Hide()
                card.editBox:SetPoint("RIGHT", card.upBtn, "LEFT", -6, 0)
            else
                card.chainBtn:Show()
                card.editBox:SetPoint("RIGHT", card.chainBtn, "LEFT", -6, 0)
                if isFollowup then
                    card.chainBtn:SetText("|cffffd100<-|r")
                    NS.SetFrameTooltip(card.chainBtn, L.CHAIN_OUTDENT_TITLE, L.CHAIN_OUTDENT_TIP)
                else
                    card.chainBtn:SetText("|cffaaaaaa->|r")
                    NS.SetFrameTooltip(card.chainBtn, L.CHAIN_INDENT_TITLE, L.CHAIN_INDENT_TIP)
                end
            end

            local chKey = entry.channel or "EMOTE"
            local chInfo = NS.CHANNEL_INFO[chKey] or NS.CHANNEL_INFO.EMOTE
            card._item = currentItem
            card._entry = entry
            card._index = i
            card._chInfo = chInfo

            card.iconBtn.icon:SetTexture(chInfo.icon)

            local isNextStep = (isSeq and i == nextIdx) or (not isSeq and nextChainIdx == i)
            if isFollowup then
                if isNextStep then
                    card.headerLabel:SetText(string.format(L.CARD_CHAIN_STEP_NEXT, chInfo.color.hex, chInfo.label, curRootNum, curSubNum))
                elseif isSeq then
                    card.headerLabel:SetText(string.format(L.CARD_CHAIN_STEP, chInfo.color.hex, chInfo.label, curRootNum, curSubNum))
                else
                    card.headerLabel:SetText(string.format(L.CARD_CHAIN_LINE, chInfo.color.hex, chInfo.label, curRootNum, curSubNum))
                end
            else
                if isNextStep then
                    card.headerLabel:SetText(string.format(L.CARD_STEP_NEXT, chInfo.color.hex, chInfo.label, curRootNum))
                elseif isSeq then
                    card.headerLabel:SetText(string.format(L.CARD_STEP, chInfo.color.hex, chInfo.label, curRootNum))
                else
                    card.headerLabel:SetText(string.format(L.CARD_LINE, chInfo.color.hex, chInfo.label, curRootNum))
                end
            end

            if NS.Skins and NS.Skins:IsExternalSkinActive() then
                NS.Skins:ApplyCardState(card, isNextStep)
            elseif isNextStep then
                card:SetBackdropBorderColor(1.00, 0.82, 0.20, 1.0)
                card:SetBackdropColor(0.20, 0.15, 0.09, 0.95)
            else
                card:SetBackdropBorderColor(0.36, 0.28, 0.20, 0.80)
                card:SetBackdropColor(0.12, 0.09, 0.08, 0.90)
            end

            card.editBox:SetText(entry.text or "")
            card.editBox:SetCursorPosition(0)

            card:Show()
            cy = cy - 54
        end
        lineChild:SetHeight(math.max(1, -cy + 6))
    end

    UpdateMainLayoutSizes()
    if NS.ApplyFontToFrameTree then pcall(NS.ApplyFontToFrameTree, mainWin) end
    if NS.RefreshQuickWindow then pcall(NS.RefreshQuickWindow) end
end

function NS.ToggleMainWindow()
    if mainWin:IsShown() then
        mainWin:Hide()
    else
        mainWin:Show()
        if mainWin.Raise then mainWin:Raise() end
        pcall(NS.RefreshMainWindow)
        if NS.CheckFirstRunTour then pcall(NS.CheckFirstRunTour) end
    end
end

function NS.ShowMainWindow()
    if not mainWin:IsShown() then
        mainWin:Show()
        if mainWin.Raise then mainWin:Raise() end
        pcall(NS.RefreshMainWindow)
        if NS.CheckFirstRunTour then pcall(NS.CheckFirstRunTour) end
    elseif mainWin.Raise then
        mainWin:Raise()
    end
end

-- =========================================================================
-- BUTTON EVENT HANDLERS
-- =========================================================================
addGroupBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    if not prof then return end
    local name = strtrim(newNameBox:GetText())
    if name == "" then
        name = L.NEW_GROUP_DEFAULT
    end
    local gId = "grp_" .. tostring(time()) .. "_" .. math.random(1000, 9999)
    local curItem = prof.items[prof.selectedId]
    local parentFolderId = nil
    if curItem then
        if curItem.isFolder then
            parentFolderId = curItem.id
            curItem.collapsed = false
        else
            parentFolderId = curItem.parentId
        end
    end

    prof.items[gId] = {
        id = gId,
        name = name,
        isFolder = false,
        parentId = parentFolderId,
        collapsed = false,
        order = 50,
        mode = "RANDOM",
        lastIndex = 0,
        texts = {}
    }
    prof.selectedId = gId
    newNameBox:SetText("")
    newNameBox:ClearFocus()
    NS.RefreshMainWindow()
end)

addFolderBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    if not prof then return end
    local name = strtrim(newNameBox:GetText())
    if name == "" then
        name = L.NEW_FOLDER_DEFAULT
    end
    local fId = "folder_" .. tostring(time()) .. "_" .. math.random(1000, 9999)
    prof.items[fId] = {
        id = fId,
        name = name,
        isFolder = true,
        parentId = nil,
        collapsed = false,
        order = 10,
    }
    prof.selectedId = fId
    newNameBox:SetText("")
    newNameBox:ClearFocus()
    NS.RefreshMainWindow()
end)

newNameBox:SetScript("OnEnterPressed", function()
    local func = addGroupBtn:GetScript("OnClick")
    if func then func(addGroupBtn) end
end)

delItemBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    local cur = prof and prof.items[prof.selectedId]
    if cur then
        if cur.isFolder then
            for _, it in pairs(prof.items) do
                if it.parentId == cur.id then
                    it.parentId = nil
                end
            end
            print(string.format(L.MSG_DELETED_FOLDER, cur.name))
        else
            print(string.format(L.MSG_DELETED_GROUP, cur.name))
        end
        prof.items[cur.id] = nil
        prof.selectedId = nil
        NS.RefreshMainWindow()
    end
end)

playBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    local cur = prof and prof.items[prof.selectedId]
    if not cur then
        print(L.MSG_SELECT_GROUP)
        return
    end
    if cur.isFolder then
        local firstChild = nil
        for _, it in pairs(prof.items) do
            if not it.isFolder and it.parentId == cur.id then
                if not firstChild or SortByOrder(it, firstChild) then
                    firstChild = it
                end
            end
        end
        if firstChild then
            NS.TriggerGroup(firstChild.id)
            NS.RefreshMainWindow()
        else
            print(string.format(L.MSG_FOLDER_EMPTY, cur.name))
        end
    else
        NS.TriggerGroup(cur.id)
        NS.RefreshMainWindow()
    end
end)

seqModeBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    local cur = prof and prof.items[prof.selectedId]
    if cur and not cur.isFolder then
        cur.mode = (cur.mode == "RANDOM") and "SEQUENCE" or "RANDOM"
        if NS.ResetGroupProgress then NS.ResetGroupProgress(cur) end
        NS.RefreshMainWindow()
    end
end)

resetSeqBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    local cur = prof and prof.items[prof.selectedId]
    if cur and not cur.isFolder then
        if NS.ResetGroupProgress then
            NS.ResetGroupProgress(cur)
        else
            cur.lastIndex = 0
        end
        NS.RefreshMainWindow()
        print(L.MSG_SEQ_RESET)
    end
end)

playNextBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    local cur = prof and prof.items[prof.selectedId]
    if cur and not cur.isFolder then
        NS.TriggerGroup(cur.id)
        NS.RefreshMainWindow()
    end
end)

addLineBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    local cur = prof and prof.items[prof.selectedId]
    local raw = newLineBox:GetText()
    if not cur or cur.isFolder or not raw or strtrim(raw) == "" then return end

    cur.texts = cur.texts or {}
    local ch = addLineChannelBtn.currentChannel or "EMOTE"

    local addedCount = 0
    for line in raw:gmatch("[^\r\n]+") do
        local clean = strtrim(line)
        if clean ~= "" then
            local isFollow = false
            local followRest = clean:match("^%->%s*(.+)$")
            if followRest and #cur.texts > 0 then
                isFollow = true
                clean = strtrim(followRest)
            end
            local chTag, msgText = clean:match("^%[([%a]+)%]%s*(.+)$")
            local useCh = ch
            if chTag and NS.CHANNEL_INFO[chTag:upper()] then
                useCh = chTag:upper()
                clean = strtrim(msgText)
            end
            table.insert(cur.texts, { text = clean, channel = useCh, isFollowup = isFollow or nil })
            addedCount = addedCount + 1
        end
    end

    newLineBox:SetText("")
    newLineBox:ClearFocus()
    NS.RefreshMainWindow()
    if addedCount > 1 then
        print(string.format(L.MSG_ADDED_STEPS, addedCount))
    end
end)

NS.RegisterLocaleRefresh(function()
    mainSubTitle:SetText(L.MAIN_SUBTITLE)
    NS.SetFrameTooltip(mainCloseBtn, L.CLOSE_EDITOR, L.CLOSE_EDITOR_TIP)
    NS.SetFrameTooltip(mainSettingsBtn, L.SETTINGS_BTN_TITLE, L.SETTINGS_BTN_TIP)
    NS.SetFrameTooltip(mainTourBtn, L.TOUR_BTN_TITLE, L.TOUR_BTN_TIP)
    groupHeader:SetText(L.SIDEBAR_HEADER)
    actionsHeader:SetText(L.ACTIONS_HEADER)
    playBtn:SetText(L.BTN_PLAY)
    delItemBtn:SetText(L.BTN_DELETE)
    impExpBtn:SetText(L.BTN_IMP_EXP)
    NS.SetFrameTooltip(impExpBtn, L.IMP_EXP_TIP_TITLE, L.IMP_EXP_TIP_DESC)
    createHeader:SetText(L.CREATE_HEADER)
    NS.SetFrameTooltip(newNameBox, L.NEW_NAME, L.NEW_NAME_TIP)
    addGroupBtn:SetText(L.BTN_NEW_GROUP)
    NS.SetFrameTooltip(addGroupBtn, L.NEW_GROUP_TITLE, L.NEW_GROUP_TIP)
    addFolderBtn:SetText(L.BTN_NEW_FOLDER)
    NS.SetFrameTooltip(addFolderBtn, L.NEW_FOLDER_TITLE, L.NEW_FOLDER_TIP)
    toggleRpWinBtn:SetText(L.BTN_QUICK_WIN)
    NS.SetFrameTooltip(toggleRpWinBtn, L.QUICK_WIN_TITLE, L.QUICK_WIN_TIP)
    renameBtn:SetText(L.BTN_RENAME)
    NS.SetFrameTooltip(renameBtn, L.BTN_RENAME, L.RENAME_TIP)
    saveRenameBtn:SetText(L.BTN_SAVE)
    cancelRenameBtn:SetText(L.BTN_CANCEL)
    NS.SetFrameTooltip(seqModeBtn, L.MODE_TIP_TITLE, L.MODE_TIP_DESC)
    resetSeqBtn:SetText(L.BTN_RESET_SEQ)
    NS.SetFrameTooltip(resetSeqBtn, L.RESET_SEQ_TITLE, L.RESET_SEQ_TIP)
    NS.SetFrameTooltip(playNextBtn, L.PLAY_NEXT_TITLE, L.PLAY_NEXT_TIP)
    local curCh = addLineChannelBtn.currentChannel or "EMOTE"
    addLineChannelBtn:SetText(NS.CHANNEL_INFO[curCh].label)
    NS.SetFrameTooltip(addLineChannelBtn, L.SELECT_CHANNEL, L.SELECT_CHANNEL_TIP)
    NS.SetFrameTooltip(newLineBox, L.NEW_STEP_TITLE, L.NEW_STEP_TIP)
    addLineBtn:SetText(L.BTN_ADD_STEP)
    NS.SetFrameTooltip(addLineBtn, L.ADD_STEP_TITLE, L.ADD_STEP_TIP)
    tokenBanner:SetText(L.TOKEN_BANNER)
    NS.SetFrameTooltip(tokenBannerFrame, L.TOKEN_GUIDE_TITLE, L.TOKEN_GUIDE_DESC, "ANCHOR_BOTTOMLEFT")
    UpdateMainLayoutSizes()
    NS.RefreshMainWindow()
end)
