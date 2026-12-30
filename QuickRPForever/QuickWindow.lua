local _, NS = ...
local L = NS.L

-- =========================================================================
-- COMPACT RP QUICK-WINDOW (FOR IN-GAME RP USE)
-- =========================================================================
local WIN_DEFAULT_W = 280
local WIN_DEFAULT_H = 420
local WIN_MIN_W = 200
local WIN_MIN_H = 200
local WIN_MAX_W = 540
local WIN_MAX_H = 760

local rpWin = NS.CreateThemedFrame("Frame", "QuickRPForeverQuickWindow", UIParent)
rpWin:SetSize(WIN_DEFAULT_W, WIN_DEFAULT_H)
rpWin:SetPoint("RIGHT", UIParent, "RIGHT", -40, 0)
rpWin:SetBackdrop(NS.BACKDROP_MAIN_WINDOW)
rpWin:SetBackdropColor(0.12, 0.09, 0.07, 0.96)
rpWin:SetBackdropBorderColor(0.55, 0.42, 0.28, 1)
rpWin:SetMovable(true)
rpWin:SetResizable(true)
if rpWin.SetResizeBounds then
    rpWin:SetResizeBounds(WIN_MIN_W, WIN_MIN_H, WIN_MAX_W, WIN_MAX_H)
end
rpWin:EnableMouse(true)
rpWin:SetClampedToScreen(true)
rpWin:RegisterForDrag("LeftButton")
rpWin:SetScript("OnDragStart", rpWin.StartMoving)
rpWin:SetScript("OnDragStop", rpWin.StopMovingOrSizing)
rpWin:Hide()

local function ApplyQuickWinSize()
    local prof = NS.GetProfile()
    if prof and prof.quickWinSize and prof.quickWinSize.w and prof.quickWinSize.h then
        local w = math.max(WIN_MIN_W, math.min(WIN_MAX_W, prof.quickWinSize.w))
        local h = math.max(WIN_MIN_H, math.min(WIN_MAX_H, prof.quickWinSize.h))
        rpWin:SetSize(w, h)
    end
end

local rpCloseBtn = CreateFrame("Button", nil, rpWin, "UIPanelCloseButton")
rpCloseBtn:SetPoint("TOPRIGHT", rpWin, "TOPRIGHT", -4, -4)
NS.SetFrameTooltip(rpCloseBtn, L.CLOSE, L.QUICK_CLOSE_TIP)

local rpSettingsBtn = CreateFrame("Button", nil, rpWin)
rpSettingsBtn:SetSize(18, 18)
rpSettingsBtn:SetPoint("RIGHT", rpCloseBtn, "LEFT", -2, 0)
rpSettingsBtn:SetNormalTexture("Interface\\Buttons\\UI-OptionsButton")
rpSettingsBtn:SetPushedTexture("Interface\\Buttons\\UI-OptionsButton")
local rpSettingsPushed = rpSettingsBtn:GetPushedTexture()
if rpSettingsPushed then
    rpSettingsPushed:SetVertexColor(0.75, 0.75, 0.75)
end
rpSettingsBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
rpSettingsBtn:SetScript("OnClick", function()
    NS.OpenSettings()
end)
NS.SetFrameTooltip(rpSettingsBtn, L.SETTINGS_BTN_TITLE, L.SETTINGS_BTN_TIP)

local rpTitle = rpWin:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rpTitle:SetPoint("TOPLEFT", rpWin, "TOPLEFT", 12, -10)
rpTitle:SetPoint("RIGHT", rpSettingsBtn, "LEFT", -6, 0)
rpTitle:SetJustifyH("LEFT")
rpTitle:SetWordWrap(false)
rpTitle:SetText("|cffffd100QuickRP|r |cffffffffForever|r")

local rpSubTitle = rpWin:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
rpSubTitle:SetPoint("TOPLEFT", rpTitle, "BOTTOMLEFT", 0, -2)
rpSubTitle:SetPoint("RIGHT", rpSettingsBtn, "LEFT", -6, 0)
rpSubTitle:SetJustifyH("LEFT")
rpSubTitle:SetWordWrap(false)
rpSubTitle:SetText(L.QUICK_SUBTITLE)

local rpHeaderDividerFrame = CreateFrame("Frame", nil, rpWin)
rpHeaderDividerFrame:EnableMouse(false)
rpHeaderDividerFrame:SetPoint("TOPLEFT", rpWin, "TOPLEFT", 10, -40)
rpHeaderDividerFrame:SetPoint("TOPRIGHT", rpWin, "TOPRIGHT", -10, -40)
rpHeaderDividerFrame:SetHeight(1)

local rpHeaderDivider = rpHeaderDividerFrame:CreateTexture(nil, "ARTWORK")
rpHeaderDivider:SetAllPoints(rpHeaderDividerFrame)
rpHeaderDivider:SetTexture("Interface\\Buttons\\WHITE8X8")
rpHeaderDivider:SetVertexColor(0.55, 0.42, 0.28, 0.42)

local rpScroll = CreateFrame("ScrollFrame", nil, rpWin, "UIPanelScrollFrameTemplate")
rpScroll:SetPoint("TOPLEFT", rpWin, "TOPLEFT", 10, -45)
rpScroll:SetPoint("BOTTOMRIGHT", rpWin, "BOTTOMRIGHT", -10, 20)
rpScroll._needsScroll = false
if rpScroll.ScrollBar then
    rpScroll.ScrollBar:Hide()
end

local rpScrollChild = CreateFrame("Frame", nil, rpScroll)
rpScrollChild:SetSize(256, 1)
rpScroll:SetScrollChild(rpScrollChild)

rpWin.CloseButton = rpCloseBtn
rpWin.SettingsButton = rpSettingsBtn
rpWin.ScrollFrame = rpScroll
if NS.RegisterAppearanceFrame then NS.RegisterAppearanceFrame(rpWin, "window", 0.12, 0.09, 0.07, 0.55, 0.42, 0.28) end
if NS.Skins then
    NS.Skins:RegisterFontString(rpTitle)
    NS.Skins:RegisterFontString(rpSubTitle)
    NS.Skins:RegisterCloseButton(rpCloseBtn, true)
    NS.Skins:RegisterIconButton(rpSettingsBtn, { isIconTexture = true, pad = 3, textureFile = "Interface\\Buttons\\UI-OptionsButton" })
    NS.Skins:RegisterScrollFrame(rpScroll)
end

local rpResizeGrip = CreateFrame("Button", nil, rpWin)
rpResizeGrip:SetSize(16, 16)
rpResizeGrip:SetPoint("BOTTOMRIGHT", rpWin, "BOTTOMRIGHT", -4, 4)
rpResizeGrip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
rpResizeGrip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
rpResizeGrip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
rpResizeGrip:SetScript("OnMouseDown", function(_, button)
    if button == "LeftButton" then
        rpWin:StartSizing("BOTTOMRIGHT")
    end
end)
rpResizeGrip:SetScript("OnMouseUp", function()
    rpWin:StopMovingOrSizing()
    local prof = NS.GetProfile()
    if prof then
        prof.quickWinSize = {
            w = math.floor(rpWin:GetWidth() + 0.5),
            h = math.floor(rpWin:GetHeight() + 0.5),
        }
    end
    NS.RefreshFloatingWindow()
end)

rpWin:SetScript("OnSizeChanged", function()
    if rpWin:IsShown() then
        NS.RefreshFloatingWindow()
    end
end)

local folderBtnPool = {}
local collectionCardPool = {}
local folderChildCounts = {}
local channelCounts = {}
local activeChannels = {}
local activeBtnList = {}
local activeChList = {}
local activeInfoList = {}
local navItems = {}
local focusedNavIndex = 0
local CHAIN_PLAY_INFO = {
    icon = "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up",
    color = { r = 1.00, g = 0.82, b = 0.00, hex = "ffffd100" },
}

local focusRing = CreateFrame("Frame", nil, rpScrollChild)
focusRing:SetFrameStrata("DIALOG")
focusRing:EnableMouse(false)
focusRing:Hide()

local function MakeEdgeLine(parent)
    local tex = parent:CreateTexture(nil, "OVERLAY")
    tex:SetTexture("Interface\\Buttons\\WHITE8X8")
    tex:SetVertexColor(1.0, 0.82, 0.0, 0.95)
    return tex
end

local focusTop = MakeEdgeLine(focusRing)
focusTop:SetHeight(2)
focusTop:SetPoint("TOPLEFT", focusRing, "TOPLEFT", -1, 1)
focusTop:SetPoint("TOPRIGHT", focusRing, "TOPRIGHT", 1, 1)

local focusBottom = MakeEdgeLine(focusRing)
focusBottom:SetHeight(2)
focusBottom:SetPoint("BOTTOMLEFT", focusRing, "BOTTOMLEFT", -1, -1)
focusBottom:SetPoint("BOTTOMRIGHT", focusRing, "BOTTOMRIGHT", 1, -1)

local focusLeft = MakeEdgeLine(focusRing)
focusLeft:SetWidth(2)
focusLeft:SetPoint("TOPLEFT", focusRing, "TOPLEFT", -1, 1)
focusLeft:SetPoint("BOTTOMLEFT", focusRing, "BOTTOMLEFT", -1, -1)

local focusRight = MakeEdgeLine(focusRing)
focusRight:SetWidth(2)
focusRight:SetPoint("TOPRIGHT", focusRing, "TOPRIGHT", 1, 1)

local function ClearGamePadFocus()
    focusedNavIndex = 0
    focusRing:Hide()
end

local function ScrollToNavWidget(widget)
    if not widget or not rpScroll then return end
    local scrollTop = rpScrollChild:GetTop()
    local viewH = rpScroll:GetHeight() or 0
    local wTop = widget:GetTop()
    local wBottom = widget:GetBottom()
    if not (scrollTop and wTop and wBottom and viewH > 0) then return end

    local itemTop = scrollTop - wTop
    local itemBottom = scrollTop - wBottom
    local curScroll = rpScroll:GetVerticalScroll() or 0
    local maxScroll = math.max(0, (rpScrollChild:GetHeight() or 0) - viewH)

    if itemTop < curScroll then
        rpScroll:SetVerticalScroll(math.max(0, itemTop - 4))
    elseif itemBottom > (curScroll + viewH) then
        rpScroll:SetVerticalScroll(math.min(maxScroll, itemBottom - viewH + 4))
    end
end

local function SetGamePadFocus(idx)
    local count = #navItems
    if count == 0 then
        ClearGamePadFocus()
        return
    end
    if idx < 1 then idx = count end
    if idx > count then idx = 1 end
    focusedNavIndex = idx
    local widget = navItems[idx]
    if not widget or not widget:IsShown() then
        ClearGamePadFocus()
        return
    end
    focusRing:ClearAllPoints()
    focusRing:SetAllPoints(widget)
    focusRing:SetFrameLevel(widget:GetFrameLevel() + 10)
    focusRing:Show()
    ScrollToNavWidget(widget)
end

local function HandleGamePadButton(button)
    if not rpWin:IsShown() then return false end
    if button == "PAD2" then
        NS.HideFloatingWindow()
        return true
    end
    if #navItems == 0 then return false end
    if button == "PADDUP" or button == "PADDLEFT" or button == "PADLSTICKUP" then
        SetGamePadFocus((focusedNavIndex <= 0) and 1 or (focusedNavIndex - 1))
        return true
    elseif button == "PADDDOWN" or button == "PADDRIGHT" or button == "PADLSTICKDOWN" then
        SetGamePadFocus((focusedNavIndex <= 0) and 1 or (focusedNavIndex + 1))
        return true
    elseif button == "PAD1" then
        if focusedNavIndex > 0 and navItems[focusedNavIndex] then
            local target = navItems[focusedNavIndex]
            if target:IsShown() and target.Click then
                target:Click()
            end
            return true
        else
            SetGamePadFocus(1)
            return true
        end
    end
    return false
end

rpWin:SetScript("OnHide", function()
    ClearGamePadFocus()
end)
local function IsConsolePortCursorActive()
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "ConsolePort_Cursor")
        if ok and loaded then return true end
    end
    return false
end

if rpWin.EnableGamePadButton then
    rpWin:EnableGamePadButton(true)
    rpWin:SetScript("OnGamePadButtonDown", function(self, button)
        if IsConsolePortCursorActive() then
            if not (InCombatLockdown and InCombatLockdown()) and self.SetPropagateKeyboardInput then
                pcall(self.SetPropagateKeyboardInput, self, true)
            end
            return
        end
        local handled = HandleGamePadButton(button)
        if not (InCombatLockdown and InCombatLockdown()) and self.SetPropagateKeyboardInput then
            pcall(self.SetPropagateKeyboardInput, self, not handled)
        end
    end)
end

local function AcquireFolderHeader(idx)
    local btn = folderBtnPool[idx]
    if btn then return btn end

    btn = NS.CreateThemedFrame("Button", nil, rpScrollChild)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    btn:SetBackdropColor(0.19, 0.14, 0.10, 0.94)
    btn:SetBackdropBorderColor(0.52, 0.40, 0.26, 0.85)

    btn:SetScript("OnEnter", function(self)
        if NS.Skins and NS.Skins:IsExternalSkinActive() then return end
        self:SetBackdropColor(0.26, 0.20, 0.14, 1.0)
        self:SetBackdropBorderColor(0.85, 0.68, 0.32, 1.0)
    end)
    btn:SetScript("OnLeave", function(self)
        if NS.Skins and NS.Skins:IsExternalSkinActive() then return end
        self:SetBackdropColor(0.19, 0.14, 0.10, 0.94)
        self:SetBackdropBorderColor(0.52, 0.40, 0.26, 0.85)
    end)
    btn:SetScript("OnClick", function(self)
        if self._item then
            self._item.collapsed = not self._item.collapsed
            NS.RefreshFloatingWindow()
        end
    end)

    local content = CreateFrame("Frame", nil, btn)
    content:SetAllPoints(btn)
    content:EnableMouse(false)
    btn.content = content

    local arrow = content:CreateTexture(nil, "ARTWORK")
    arrow:SetSize(12, 12)
    arrow:SetPoint("LEFT", content, "LEFT", 7, 0)
    btn.arrow = arrow

    local icon = content:CreateTexture(nil, "ARTWORK")
    icon:SetSize(14, 14)
    icon:SetPoint("LEFT", arrow, "RIGHT", 5, 0)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_08")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    btn.icon = icon

    local count = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    count:SetPoint("RIGHT", content, "RIGHT", -8, 0)
    count:SetJustifyH("RIGHT")
    count:SetTextColor(0.62, 0.58, 0.50)
    btn.count = count

    local title = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    title:SetPoint("RIGHT", count, "LEFT", -6, 0)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    title:SetTextColor(0.96, 0.87, 0.66)
    btn.title = title

    if NS.Skins then
        NS.Skins:RegisterFontString(title)
        NS.Skins:RegisterFontString(count)
    end

    folderBtnPool[idx] = btn
    return btn
end

local function AcquireCollectionCard(idx)
    local card = collectionCardPool[idx]
    if card then return card end

    card = NS.CreateThemedFrame("Frame", nil, rpScrollChild)
    card:SetBackdrop(NS.BACKDROP_CARD)
    card:SetBackdropColor(0.10, 0.08, 0.07, 0.90)
    card:SetBackdropBorderColor(0.40, 0.31, 0.22, 0.85)
    card:EnableMouse(false)

    local chrome = CreateFrame("Frame", nil, card)
    chrome:SetAllPoints(card)
    chrome:EnableMouse(false)
    card.chrome = chrome

    local count = chrome:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    count:SetPoint("TOPRIGHT", chrome, "TOPRIGHT", -8, -6)
    count:SetJustifyH("RIGHT")
    count:SetTextColor(0.62, 0.58, 0.50)
    card.count = count

    local title = chrome:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", chrome, "TOPLEFT", 8, -5)
    title:SetPoint("RIGHT", count, "LEFT", -6, 0)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    card.title = title

    local divider = chrome:CreateTexture(nil, "ARTWORK")
    divider:SetHeight(1)
    divider:SetTexture("Interface\\Buttons\\WHITE8X8")
    divider:SetVertexColor(0.52, 0.40, 0.26, 0.40)
    card.divider = divider

    local nestBar = chrome:CreateTexture(nil, "ARTWORK")
    nestBar:SetWidth(2)
    nestBar:SetPoint("TOPRIGHT", card, "TOPLEFT", -5, -2)
    nestBar:SetPoint("BOTTOMRIGHT", card, "BOTTOMLEFT", -5, 2)
    nestBar:SetTexture("Interface\\Buttons\\WHITE8X8")
    nestBar:SetVertexColor(0.65, 0.49, 0.27, 0.55)
    card.nestBar = nestBar

    if NS.Skins then
        NS.Skins:RegisterFontString(title)
        NS.Skins:RegisterFontString(count)
    end

    card.buttons = {}
    collectionCardPool[idx] = card
    return card
end

local function AcquireCardChannelButton(card, idx)
    local cBtn = card.buttons[idx]
    if cBtn then return cBtn end

    cBtn = NS.CreateTrp3Button(card, nil, false, "GameFontNormalSmall", "CENTER")
    local fs = cBtn:GetFontString()
    if fs then
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", cBtn, "LEFT", 7, 0)
        fs:SetPoint("RIGHT", cBtn, "RIGHT", -5, 0)
        fs:SetJustifyH("CENTER")
        fs:SetWordWrap(false)
    end

    local accentFrame = CreateFrame("Frame", nil, cBtn)
    accentFrame:SetAllPoints(cBtn)
    accentFrame:EnableMouse(false)
    accentFrame:SetFrameLevel(cBtn:GetFrameLevel() + 2)
    cBtn.accentFrame = accentFrame

    local stripe = accentFrame:CreateTexture(nil, "OVERLAY")
    stripe:SetWidth(2)
    stripe:SetPoint("TOPLEFT", accentFrame, "TOPLEFT", 3, -3)
    stripe:SetPoint("BOTTOMLEFT", accentFrame, "BOTTOMLEFT", 3, 3)
    stripe:SetTexture("Interface\\Buttons\\WHITE8X8")
    cBtn.colorStripe = stripe

    NS.SetupChannelBtnTooltip(cBtn)
    cBtn._tipData = {}
    cBtn:SetScript("OnClick", function(self)
        if self._itemId then
            NS.TriggerGroup(self._itemId, self._channel)
        end
    end)
    card.buttons[idx] = cBtn
    return cBtn
end

function NS.RefreshFloatingWindow()
    local prof = NS.GetProfile()
    if not prof or not prof.items then return end

    for _, btn in ipairs(folderBtnPool) do btn:Hide() end
    for _, card in ipairs(collectionCardPool) do
        for _, b in ipairs(card.buttons) do b:Hide() end
        card:Hide()
    end

    wipe(folderChildCounts)
    for _, it in pairs(prof.items) do
        if not it.isFolder and it.parentId and prof.items[it.parentId] then
            folderChildCounts[it.parentId] = (folderChildCounts[it.parentId] or 0) + 1
        end
    end

    local extSkin = NS.Skins and NS.Skins:IsExternalSkinActive()
    local activeFontSize = (not extSkin and prof.fontSize) or 12
    local extraH = math.max(0, activeFontSize - 12)
    local folderH = 24 + extraH
    local cardHeaderH = 22 + extraH
    local btnHeight = 24 + extraH

    local scrollW = rpScroll:GetWidth()
    if not scrollW or scrollW < 100 then
        scrollW = (rpWin:GetWidth() or WIN_DEFAULT_W) - (rpScroll._needsScroll and 38 or 20)
    end
    rpScrollChild:SetWidth(scrollW)
    local baseRowW = math.max(120, scrollW - 4)

    wipe(navItems)
    local tree = NS.GetOrderedSidebarTree()
    local folderIdx = 0
    local cardIdx = 0
    local y = -2
    local prevDepth = nil

    for idx, node in ipairs(tree) do
        local item = node.item
        local depth = node.depth

        if item.isFolder then
            if idx > 1 then
                y = y - 6
            end
            folderIdx = folderIdx + 1
            local btn = AcquireFolderHeader(folderIdx)
            btn:ClearAllPoints()
            btn:SetSize(baseRowW, folderH)
            btn:SetPoint("TOPLEFT", rpScrollChild, "TOPLEFT", 2, y)

            local arrowTex = item.collapsed and "Interface\\Buttons\\UI-PlusButton-Up" or "Interface\\Buttons\\UI-MinusButton-Up"
            btn.arrow:SetTexture(arrowTex)
            btn.title:SetText(item.name or "")
            btn.count:SetText("(" .. (folderChildCounts[item.id] or 0) .. ")")

            if extSkin then
                NS.Skins:ApplySidebarRow(btn, false)
            else
                btn:SetBackdropColor(0.19, 0.14, 0.10, 0.94)
                btn:SetBackdropBorderColor(0.52, 0.40, 0.26, 0.85)
            end

            btn._item = item
            NS.SetFrameTooltip(btn, L.FOLDER_PREFIX .. item.name, L.QUICK_FOLDER_TIP)
            btn:Show()
            table.insert(navItems, btn)
            y = y - (folderH + 5)
        else
            if prevDepth == 1 and depth == 0 then
                y = y - 4
            end

            wipe(channelCounts)
            local totalCount = item.texts and #item.texts or 0
            if item.texts then
                for _, entry in ipairs(item.texts) do
                    local ch = entry.channel or "EMOTE"
                    channelCounts[ch] = (channelCounts[ch] or 0) + 1
                end
            end

            wipe(activeChannels)
            local hasChains = NS.HasChainedSteps and NS.HasChainedSteps(item)
            if totalCount > 0 and hasChains then
                table.insert(activeChannels, "__PLAY__")
            end
            for _, ch in ipairs(NS.CHANNELS) do
                if (channelCounts[ch] or 0) > 0 then
                    table.insert(activeChannels, ch)
                end
            end

            cardIdx = cardIdx + 1
            local card = AcquireCollectionCard(cardIdx)
            local rowX = (depth == 1) and 12 or 2
            local cardW = (depth == 1) and math.max(100, baseRowW - 10) or baseRowW

            card.title:SetText(item.name or "")
            card.count:SetText("(" .. totalCount .. ")")
            if totalCount > 0 then
                card.title:SetTextColor(1.0, 0.84, 0.25)
            else
                card.title:SetTextColor(0.68, 0.63, 0.55)
            end

            if depth == 1 then
                card.nestBar:Show()
            else
                card.nestBar:Hide()
            end

            local cardH
            if #activeChannels > 0 then
                card.divider:ClearAllPoints()
                card.divider:SetPoint("TOPLEFT", card.chrome, "TOPLEFT", 7, -cardHeaderH)
                card.divider:SetPoint("TOPRIGHT", card.chrome, "TOPRIGHT", -7, -cardHeaderH)
                card.divider:Show()

                local cardPadX = 7
                local gapX = 4
                local gapY = 4
                local innerW = math.max(60, cardW - cardPadX * 2)
                local maxNeededW = 54
                wipe(activeBtnList)
                wipe(activeChList)
                wipe(activeInfoList)

                local nextChainIdx, chainRootNum, chainSubNum = nil, nil, nil
                if hasChains and NS.GetNextChainInfo then
                    nextChainIdx, chainRootNum, chainSubNum = NS.GetNextChainInfo(item)
                end

                for i, ch in ipairs(activeChannels) do
                    local isChainPlay = (ch == "__PLAY__")
                    local chInfo = isChainPlay and CHAIN_PLAY_INFO or NS.CHANNEL_INFO[ch]
                    local chLabel = isChainPlay
                        and (nextChainIdx and string.format(L.QUICK_CHAIN_NEXT_FMT, chainRootNum, chainSubNum) or L.QUICK_PLAY_CHAIN)
                        or chInfo.label
                    local cBtn = AcquireCardChannelButton(card, i)
                    cBtn:SetSize(280, btnHeight)
                    cBtn:SetText("|T" .. chInfo.icon .. ":12:12:0:0:64:64:4:60:4:60|t |c" .. chInfo.color.hex .. chLabel .. "|r")
                    if not extSkin and NS.ApplyFontToFrameTree then
                        NS.ApplyFontToFrameTree(cBtn)
                    end
                    local fs = cBtn:GetFontString()
                    local textW = (fs and ((fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth())) or 36
                    maxNeededW = math.max(maxNeededW, math.ceil(textW) + 18)
                    activeBtnList[i] = cBtn
                    activeChList[i] = isChainPlay and false or ch
                    activeInfoList[i] = chInfo
                end

                local minCellW = math.max(54, maxNeededW)
                local maxFitCols = math.max(1, math.floor((innerW + gapX) / (minCellW + gapX)))
                local cols = math.min(#activeChannels, maxFitCols)
                if #activeChannels == 4 and cols == 3 then
                    cols = 2
                end
                local baseCellW = math.floor((innerW - gapX * (cols - 1)) / cols)
                local rows = math.ceil(#activeChannels / cols)

                for i = 1, #activeBtnList do
                    local cBtn = activeBtnList[i]
                    local ch = activeChList[i]
                    local chInfo = activeInfoList[i]
                    local col = (i - 1) % cols
                    local row = math.floor((i - 1) / cols)
                    local x = cardPadX + col * (baseCellW + gapX)
                    local yBtn = -(cardHeaderH + 5 + row * (btnHeight + gapY))
                    local w = (col == cols - 1) and (innerW - col * (baseCellW + gapX)) or baseCellW

                    cBtn:ClearAllPoints()
                    cBtn:SetSize(w, btnHeight)
                    cBtn:SetPoint("TOPLEFT", card, "TOPLEFT", x, yBtn)
                    cBtn.colorStripe:SetVertexColor(chInfo.color.r, chInfo.color.g, chInfo.color.b, 0.90)

                    cBtn.qrpRestBg = { 0.14, 0.11, 0.09, 0.92 }
                    cBtn.qrpRestBorder = { 0.36, 0.29, 0.21, 0.85 }
                    cBtn.qrpHoverBg = { 0.24, 0.19, 0.14, 1.0 }
                    cBtn.qrpHoverBorder = { chInfo.color.r, chInfo.color.g, chInfo.color.b, 0.95 }

                    if extSkin then
                        NS.Skins:SkinButton(cBtn, false)
                    else
                        cBtn:SetBackdropColor(0.14, 0.11, 0.09, 0.92)
                        cBtn:SetBackdropBorderColor(0.36, 0.29, 0.21, 0.85)
                    end

                    cBtn._itemId = item.id
                    cBtn._channel = ch or nil
                    local td = cBtn._tipData
                    td.groupName = item.name
                    if not ch then
                        td.channelLabel = nextChainIdx and string.format(L.QUICK_CHAIN_NEXT_FMT, chainRootNum, chainSubNum) or L.QUICK_PLAY_CHAIN
                        td.count = totalCount
                    else
                        td.channelLabel = chInfo.label
                        td.count = channelCounts[ch]
                    end
                    td.r = chInfo.color.r
                    td.g = chInfo.color.g
                    td.b = chInfo.color.b
                    td.mode = item.mode
                    cBtn:Show()
                    table.insert(navItems, cBtn)
                end

                for i = #activeBtnList + 1, #card.buttons do
                    card.buttons[i]:Hide()
                end

                cardH = cardHeaderH + 5 + rows * btnHeight + (rows - 1) * gapY + 6
            else
                card.divider:Hide()
                for _, b in ipairs(card.buttons) do b:Hide() end
                cardH = cardHeaderH + 4
            end

            card:ClearAllPoints()
            card:SetSize(cardW, cardH)
            card:SetPoint("TOPLEFT", rpScrollChild, "TOPLEFT", rowX, y)
            if extSkin then
                NS.Skins:ApplyCardState(card, false)
            else
                card:SetBackdropColor(0.10, 0.08, 0.07, 0.90)
                card:SetBackdropBorderColor(0.40, 0.31, 0.22, 0.85)
            end
            card:Show()
            y = y - (cardH + ((depth == 1) and 5 or 7))
        end

        prevDepth = depth
    end

    local contentHeight = math.max(1, -y + 4)
    rpScrollChild:SetHeight(contentHeight)

    local visibleHeight = rpScroll:GetHeight() or 0
    local needsScroll = visibleHeight > 0 and contentHeight > (visibleHeight + 1)
    if needsScroll ~= rpScroll._needsScroll then
        rpScroll._needsScroll = needsScroll
        rpScroll:ClearAllPoints()
        rpScroll:SetPoint("TOPLEFT", rpWin, "TOPLEFT", 10, -45)
        rpScroll:SetPoint("BOTTOMRIGHT", rpWin, "BOTTOMRIGHT", needsScroll and -28 or -10, 20)
        if rpScroll.ScrollBar then
            if needsScroll then
                rpScroll.ScrollBar:Show()
            else
                rpScroll.ScrollBar:Hide()
            end
        end
        if not needsScroll then
            rpScroll:SetVerticalScroll(0)
        end
        if not rpWin._reflowing then
            rpWin._reflowing = true
            NS.RefreshFloatingWindow()
            rpWin._reflowing = false
        end
    elseif not needsScroll then
        rpScroll:SetVerticalScroll(0)
    end
    if NS.ApplyFontToFrameTree then NS.ApplyFontToFrameTree(rpWin) end
    if focusedNavIndex > 0 then
        if focusedNavIndex > #navItems then
            focusedNavIndex = #navItems
        end
        if focusedNavIndex >= 1 then
            SetGamePadFocus(focusedNavIndex)
        else
            ClearGamePadFocus()
        end
    end
end

function NS.ShowFloatingWindow()
    ApplyQuickWinSize()
    rpWin:Show()
    NS.RefreshFloatingWindow()
end

function NS.HideFloatingWindow()
    rpWin:Hide()
end

function NS.IsFloatingWindowShown()
    return rpWin:IsShown() and true or false
end

function NS.ToggleFloatingWindow()
    if rpWin:IsShown() then
        NS.HideFloatingWindow()
    else
        NS.ShowFloatingWindow()
    end
end

NS.RefreshQuickWindow = NS.RefreshFloatingWindow
NS.ToggleQuickWindow = NS.ToggleFloatingWindow

NS.RegisterLocaleRefresh(function()
    rpSubTitle:SetText(L.QUICK_SUBTITLE)
    NS.SetFrameTooltip(rpCloseBtn, L.CLOSE, L.QUICK_CLOSE_TIP)
    NS.SetFrameTooltip(rpSettingsBtn, L.SETTINGS_BTN_TITLE, L.SETTINGS_BTN_TIP)
    NS.RefreshFloatingWindow()
end)
