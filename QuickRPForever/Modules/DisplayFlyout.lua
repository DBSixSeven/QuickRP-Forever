local _, NS = ...
local L = NS.L

-- =========================================================================
-- ACTION BAR FLYOUT ADAPTER (COMPACT EXPANDABLE TRIGGER BAR)
-- =========================================================================
local anchor = NS.CreateThemedFrame("Button", "QuickRPFlyoutAnchor", UIParent)
anchor:SetSize(128, 26)
anchor:SetPoint("RIGHT", UIParent, "RIGHT", -40, 0)
anchor:SetFrameStrata("MEDIUM")
anchor:SetFrameLevel(20)
anchor:SetBackdrop(NS.BACKDROP_CARD)
anchor:SetBackdropColor(0.14, 0.11, 0.09, 0.96)
anchor:SetBackdropBorderColor(0.65, 0.48, 0.28, 1)
anchor:SetMovable(true)
anchor:EnableMouse(true)
anchor:SetClampedToScreen(true)
anchor:RegisterForDrag("LeftButton")
anchor:Hide()

local anchorContent = CreateFrame("Frame", nil, anchor)
anchorContent:SetAllPoints(anchor)
anchorContent:EnableMouse(false)

local anchorIcon = anchorContent:CreateTexture(nil, "ARTWORK")
anchorIcon:SetSize(16, 16)
anchorIcon:SetPoint("LEFT", anchorContent, "LEFT", 6, 0)
anchorIcon:SetTexture("Interface\\AddOns\\QuickRPForever\\Media\\Icons\\qrpf")

local anchorText = anchorContent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
anchorText:SetPoint("LEFT", anchorIcon, "RIGHT", 5, 0)
anchorText:SetText("|cffffd100QuickRP|r")

local anchorIndicator = anchorContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
anchorIndicator:SetPoint("LEFT", anchorText, "RIGHT", 4, 0)
anchorIndicator:SetText("|cffaaaaaa+|r")

local flyoutSettingsBtn = CreateFrame("Button", nil, anchor)
flyoutSettingsBtn:SetSize(16, 16)
flyoutSettingsBtn:SetPoint("RIGHT", anchor, "RIGHT", -5, 0)
flyoutSettingsBtn:SetNormalTexture("Interface\\Buttons\\UI-OptionsButton")
flyoutSettingsBtn:SetPushedTexture("Interface\\Buttons\\UI-OptionsButton")
local flyoutSettingsPushed = flyoutSettingsBtn:GetPushedTexture()
if flyoutSettingsPushed then
    flyoutSettingsPushed:SetVertexColor(0.75, 0.75, 0.75)
end
flyoutSettingsBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
flyoutSettingsBtn:SetScript("OnClick", function()
    NS.OpenSettings()
end)
NS.SetFrameTooltip(flyoutSettingsBtn, L.SETTINGS_BTN_TITLE, L.SETTINGS_BTN_TIP)

local flyoutContainer = NS.CreateThemedFrame("Frame", nil, UIParent)
flyoutContainer:SetSize(160, 32)
flyoutContainer:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
flyoutContainer:SetFrameStrata("MEDIUM")
flyoutContainer:SetFrameLevel(10)
flyoutContainer:SetBackdrop(NS.BACKDROP_PANEL_DARK)
flyoutContainer:SetBackdropColor(0.10, 0.08, 0.07, 0.96)
flyoutContainer:SetBackdropBorderColor(0.50, 0.38, 0.24, 0.95)
flyoutContainer:SetClampedToScreen(true)
flyoutContainer:EnableMouse(true)
flyoutContainer:SetAlpha(0)
flyoutContainer:Hide()

local flyoutScroll = CreateFrame("ScrollFrame", nil, flyoutContainer, "UIPanelScrollFrameTemplate")
flyoutScroll:SetPoint("TOPLEFT", flyoutContainer, "TOPLEFT", 0, 0)
flyoutScroll:SetPoint("BOTTOMRIGHT", flyoutContainer, "BOTTOMRIGHT", 0, 0)
flyoutScroll:EnableMouseWheel(true)
if flyoutScroll.ScrollBar then
    flyoutScroll.ScrollBar:Hide()
end

local flyoutScrollChild = CreateFrame("Frame", nil, flyoutScroll)
flyoutScrollChild:SetSize(204, 1)
flyoutScroll:SetScrollChild(flyoutScrollChild)

anchor.SettingsButton = flyoutSettingsBtn
anchor.Container = flyoutContainer
flyoutContainer.ScrollFrame = flyoutScroll
if NS.RegisterAppearanceFrame then
    NS.RegisterAppearanceFrame(anchor, "flyout", 0.14, 0.11, 0.09, 0.65, 0.48, 0.28)
    NS.RegisterAppearanceFrame(flyoutContainer, "bar", 0.10, 0.08, 0.07, 0.50, 0.38, 0.24)
end
if NS.Skins then
    NS.Skins:RegisterFontString(anchorText)
    NS.Skins:RegisterFontString(anchorIndicator)
    NS.Skins:RegisterIconButton(flyoutSettingsBtn, { isIconTexture = true, pad = 2, textureFile = "Interface\\Buttons\\UI-OptionsButton" })
    NS.Skins:RegisterScrollFrame(flyoutScroll)
end

local flyoutBtnPool = {}
local flyoutLabelPool = {}
local flyoutChannelBtnPool = {}
local channelCounts = {}
local CHAIN_PLAY_INFO = {
    icon = "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up",
    color = { r = 1.00, g = 0.82, b = 0.00, hex = "ffffd100" },
}

local function SetupFlyoutPill(cBtn, item, ch, chInfo, labelText, countVal, pillW, x, y)
    cBtn:ClearAllPoints()
    cBtn:SetSize(pillW, 20)
    cBtn:SetPoint("TOPLEFT", flyoutScrollChild, "TOPLEFT", x, y)
    if NS.Skins and NS.Skins:IsExternalSkinActive() then
        NS.Skins:SkinButton(cBtn, false)
    else
        cBtn:SetBackdropColor(0.14, 0.11, 0.09, 0.90)
        cBtn:SetBackdropBorderColor(0.35, 0.28, 0.20, 0.85)
    end
    cBtn._itemId = item.id
    cBtn._channel = ch
    local td = cBtn._tipData
    td.groupName = item.name
    td.channelLabel = labelText
    td.r = chInfo.color.r
    td.g = chInfo.color.g
    td.b = chInfo.color.b
    td.mode = item.mode
    td.count = countVal
    cBtn:Show()
end

local isDragging = false
local wasExpandedBeforeDrag = false
local isExpanded = false
local flyoutOpenAbove = false
local targetAlpha = 0
local hoverLeaveDelay = 0
local FlyoutOnUpdate

local function EnsureFlyoutOnUpdate()
    if anchor:GetScript("OnUpdate") ~= FlyoutOnUpdate then
        anchor:SetScript("OnUpdate", FlyoutOnUpdate)
    end
end

local function RestoreAnchorPosition()
    local prof = NS.GetProfile()
    if prof and prof.flyoutPos and prof.flyoutPos.point then
        anchor:ClearAllPoints()
        anchor:SetPoint(
            prof.flyoutPos.point,
            UIParent,
            prof.flyoutPos.relPoint or prof.flyoutPos.point,
            prof.flyoutPos.x or 0,
            prof.flyoutPos.y or 0
        )
    end
end

local function UpdateAnchorIndicator()
    anchorIndicator:SetText(isExpanded and "|cffffd100-|r" or "|cffaaaaaa+|r")
end

local function ExpandFlyout()
    if not anchor:IsShown() then return end
    isExpanded = true
    targetAlpha = 1
    hoverLeaveDelay = 0
    if NS.DisplayFlyout then
        NS.DisplayFlyout:Refresh()
    end
    flyoutContainer:Show()
    UpdateAnchorIndicator()
    EnsureFlyoutOnUpdate()
end

local function CollapseFlyout()
    isExpanded = false
    targetAlpha = 0
    hoverLeaveDelay = 0
    UpdateAnchorIndicator()
    if flyoutContainer:IsShown() then
        EnsureFlyoutOnUpdate()
    end
end

anchor:HookScript("OnHide", function()
    isDragging = false
    CollapseFlyout()
    flyoutContainer:SetAlpha(0)
    flyoutContainer:Hide()
end)

anchor:SetScript("OnDragStart", function(self)
    isDragging = true
    wasExpandedBeforeDrag = isExpanded
    GameTooltip:Hide()
    CollapseFlyout()
    flyoutContainer:SetAlpha(0)
    flyoutContainer:Hide()
    self:StartMoving()
end)

anchor:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if self.SetUserPlaced then
        self:SetUserPlaced(false)
    end
    isDragging = false
    local prof = NS.GetProfile()
    if prof then
        local point, _, relPoint, x, y = self:GetPoint()
        if point then
            prof.flyoutPos = {
                point = point,
                relPoint = relPoint,
                x = math.floor(x + 0.5),
                y = math.floor(y + 0.5),
            }
        end
    end
    if wasExpandedBeforeDrag and prof and prof.flyoutAutoCollapse == false then
        ExpandFlyout()
    end
end)

anchor:SetScript("OnEnter", function(self)
    local prof = NS.GetProfile()
    if prof and prof.flyoutAutoCollapse ~= false and not isDragging then
        ExpandFlyout()
    end
    GameTooltip:SetOwner(self, flyoutOpenAbove and "ANCHOR_BOTTOM" or "ANCHOR_TOP")
    GameTooltip:AddLine(L.FLYOUT_TOOLTIP_TITLE, 1.0, 0.82, 0.0)
    GameTooltip:AddLine(L.FLYOUT_TOOLTIP_TIP, 0.88, 0.88, 0.88, true)
    GameTooltip:Show()
end)

anchor:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

anchor:SetScript("OnClick", function()
    if isExpanded then
        CollapseFlyout()
    else
        ExpandFlyout()
    end
end)

FlyoutOnUpdate = function(_, elapsed)
    -- Smooth fade transition
    local curAlpha = flyoutContainer:GetAlpha()
    local fading = math.abs(curAlpha - targetAlpha) > 0.01
    if fading then
        local step = elapsed / 0.12
        if curAlpha < targetAlpha then
            curAlpha = math.min(targetAlpha, curAlpha + step)
        else
            curAlpha = math.max(targetAlpha, curAlpha - step)
        end
        flyoutContainer:SetAlpha(curAlpha)
        if curAlpha <= 0.01 and targetAlpha == 0 then
            flyoutContainer:Hide()
            fading = false
        end
    elseif targetAlpha == 0 and flyoutContainer:IsShown() then
        flyoutContainer:Hide()
    end

    -- Auto-collapse when pointer leaves anchor + container (or camera mouselook starts)
    local prof = NS.GetProfile()
    if isExpanded and not isDragging and prof and prof.flyoutAutoCollapse ~= false then
        if IsMouselooking and IsMouselooking() then
            CollapseFlyout()
        elseif anchor:IsMouseOver() or flyoutContainer:IsMouseOver() then
            hoverLeaveDelay = 0
        else
            hoverLeaveDelay = hoverLeaveDelay + elapsed
            if hoverLeaveDelay >= 0.3 then
                CollapseFlyout()
            end
        end
    end

    if not isExpanded and not fading and targetAlpha == 0 then
        anchor:SetScript("OnUpdate", nil)
    end
end

local flyoutEventFrame = CreateFrame("Frame")
if pcall(flyoutEventFrame.RegisterEvent, flyoutEventFrame, "GLOBAL_MOUSE_DOWN") then
    flyoutEventFrame:SetScript("OnEvent", function()
        if not isExpanded or isDragging then return end
        local prof = NS.GetProfile()
        if prof and prof.flyoutAutoCollapse ~= false then
            if not anchor:IsMouseOver() and not flyoutContainer:IsMouseOver() then
                CollapseFlyout()
            end
        end
    end)
end

local function AcquireFlyoutFolderBtn(idx)
    local btn = flyoutBtnPool[idx]
    if not btn then
        btn = NS.CreateTrp3Button(flyoutScrollChild, nil, false, "GameFontNormalSmall", "LEFT")
        btn:SetScript("OnClick", function(self)
            if self._item then
                self._item.collapsed = not self._item.collapsed
                NS.DisplayFlyout:Refresh()
            end
        end)
        flyoutBtnPool[idx] = btn
    end
    return btn
end

local function AcquireFlyoutChannelBtn(idx)
    local cBtn = flyoutChannelBtnPool[idx]
    if not cBtn then
        cBtn = NS.CreateTrp3Button(flyoutScrollChild, nil, false, "GameFontNormalSmall", "CENTER")
        NS.SetupChannelBtnTooltip(cBtn)
        cBtn._tipData = {}
        cBtn:SetScript("OnClick", function(self)
            if self._itemId then
                NS.TriggerGroup(self._itemId, self._channel)
            end
            local curProf = NS.GetProfile()
            if curProf and curProf.flyoutAutoCollapse ~= false then
                CollapseFlyout()
            end
        end)
        flyoutChannelBtnPool[idx] = cBtn
    end
    return cBtn
end

local function ConfigureFlyoutScroll(contentW, contentH, needsScroll)
    flyoutScrollChild:SetSize(contentW, contentH)
    flyoutScroll:ClearAllPoints()
    flyoutScroll:SetPoint("TOPLEFT", flyoutContainer, "TOPLEFT", 0, 0)
    flyoutScroll:SetPoint("BOTTOMRIGHT", flyoutContainer, "BOTTOMRIGHT", needsScroll and -22 or 0, 0)
    if flyoutScroll.ScrollBar then
        if needsScroll then
            flyoutScroll.ScrollBar:Show()
        else
            flyoutScroll.ScrollBar:Hide()
        end
    end
    if not needsScroll then
        flyoutScroll:SetVerticalScroll(0)
    end
end

NS.DisplayFlyout = {
    Show = function()
        RestoreAnchorPosition()
        anchor:Show()
        UpdateAnchorIndicator()
    end,

    Hide = function()
        CollapseFlyout()
        flyoutContainer:SetAlpha(0)
        flyoutContainer:Hide()
        anchor:Hide()
    end,

    Toggle = function(self)
        if anchor:IsShown() then
            self:Hide()
        else
            self:Show()
            self:Refresh()
        end
    end,

    Expand = function()
        ExpandFlyout()
    end,

    Collapse = function()
        CollapseFlyout()
    end,

    Refresh = function()
        local prof = NS.GetProfile()
        if not prof or not prof.items then return end

        for _, btn in ipairs(flyoutBtnPool) do
            btn:Hide()
        end
        for _, lbl in ipairs(flyoutLabelPool) do
            lbl:Hide()
        end
        for _, btn in ipairs(flyoutChannelBtnPool) do
            btn:Hide()
        end

        local uiW = UIParent:GetWidth() or 1200
        local uiH = UIParent:GetHeight() or 768
        local anchorLeft = anchor:GetLeft() or (uiW - 168)
        local anchorRight = anchor:GetRight() or (uiW - 40)
        local anchorBottom = anchor:GetBottom() or (uiH * 0.5 - 13)
        local anchorTop = anchor:GetTop() or (anchorBottom + 26)
        local margin = 12
        local gap = 4

        local tree = NS.GetOrderedSidebarTree()
        local count = #tree
        local direction = prof.flyoutDirection or "VERTICAL"
        local pad = 6
        local colGap = 8

        if count == 0 then
            ConfigureFlyoutScroll(196, 32, false)
            flyoutContainer:SetSize(196, 32)
            flyoutContainer:ClearAllPoints()
            local emptyAbove = (anchorBottom - margin - gap) < 32 and (uiH - anchorTop - margin - gap) >= 32
            flyoutOpenAbove = emptyAbove
            local alignRight = (anchorLeft + 196 + margin) > uiW
            if emptyAbove then
                if alignRight then
                    flyoutContainer:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, gap)
                else
                    flyoutContainer:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, gap)
                end
            else
                if alignRight then
                    flyoutContainer:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -gap)
                else
                    flyoutContainer:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -gap)
                end
            end
            return
        end

        local folderIdx = 0
        local labelIdx = 0
        local chBtnIdx = 0

        if direction == "HORIZONTAL" then
            flyoutOpenAbove = false
            local spaceRight = math.max(0, uiW - anchorRight - margin - gap)
            local spaceLeft = math.max(0, anchorLeft - margin - gap)
            local neededRowW = pad * 2
            for i, node in ipairs(tree) do
                neededRowW = neededRowW + (node.item.isFolder and 154 or 180)
                if i > 1 then
                    neededRowW = neededRowW + colGap
                end
            end

            local openLeft = false
            if spaceRight >= neededRowW then
                openLeft = false
            elseif spaceLeft >= neededRowW then
                openLeft = true
            else
                openLeft = (spaceLeft > spaceRight)
            end

            local maxAvailW = math.max(196, math.floor(openLeft and spaceLeft or spaceRight))
            local maxAvailH = math.max(80, math.floor(uiH - margin * 2))
            local wrapLimitW = math.max(196, maxAvailW - 22)

            local curColX = pad
            local curRowY = -pad
            local rowMaxH = 24
            local maxRowRight = pad
            local rowGap = 8
            local btnHeight = 20
            local gapX = 4
            local gapY = 4

            for _, node in ipairs(tree) do
                local item = node.item
                local colW = item.isFolder and 154 or 180
                if curColX > pad and (curColX + colW + pad) > wrapLimitW then
                    curRowY = curRowY - rowMaxH - rowGap
                    curColX = pad
                    rowMaxH = 24
                end

                if item.isFolder then
                    folderIdx = folderIdx + 1
                    local btn = AcquireFlyoutFolderBtn(folderIdx)
                    btn:ClearAllPoints()
                    btn:SetSize(colW, 24)
                    btn:SetPoint("TOPLEFT", flyoutScrollChild, "TOPLEFT", curColX, curRowY)
                    local arrowTex = item.collapsed and "Interface\\Buttons\\UI-PlusButton-Up" or "Interface\\Buttons\\UI-MinusButton-Up"
                    btn:SetText("|T" .. arrowTex .. ":11:11:0:0|t |TInterface\\Icons\\INV_Misc_Bag_08:12:12:0:0|t " .. item.name)
                    if NS.Skins and NS.Skins:IsExternalSkinActive() then
                        NS.Skins:SkinButton(btn, false)
                    else
                        btn:SetBackdropColor(0.20, 0.15, 0.10, 0.95)
                        btn:SetBackdropBorderColor(0.55, 0.42, 0.28, 0.9)
                    end
                    btn._item = item
                    NS.SetFrameTooltip(btn, L.FOLDER_PREFIX .. item.name, L.QUICK_FOLDER_TIP)
                    btn:Show()
                    rowMaxH = math.max(rowMaxH, 24)
                    maxRowRight = math.max(maxRowRight, curColX + colW)
                    curColX = curColX + colW + colGap
                else
                    wipe(channelCounts)
                    local totalCount = item.texts and #item.texts or 0
                    if item.texts then
                        for _, entry in ipairs(item.texts) do
                            local ch = entry.channel or "EMOTE"
                            channelCounts[ch] = (channelCounts[ch] or 0) + 1
                        end
                    end

                    labelIdx = labelIdx + 1
                    local lbl = flyoutLabelPool[labelIdx]
                    if not lbl then
                        lbl = flyoutScrollChild:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                        lbl:SetJustifyH("LEFT")
                        lbl:SetWordWrap(false)
                        if NS.Skins then NS.Skins:RegisterFontString(lbl) end
                        flyoutLabelPool[labelIdx] = lbl
                    end
                    lbl:ClearAllPoints()
                    lbl:SetPoint("TOPLEFT", flyoutScrollChild, "TOPLEFT", curColX + 2, curRowY - 2)
                    lbl:SetWidth(colW - 4)
                    if totalCount == 0 then
                        lbl:SetText("|TInterface\\Icons\\INV_Misc_Note_01:12:12:0:0|t |cffffd100" .. item.name .. "|r |cff888888(0)|r")
                    else
                        lbl:SetText("|TInterface\\Icons\\INV_Misc_Note_01:12:12:0:0|t |cffffd100" .. item.name .. "|r")
                    end
                    lbl:Show()

                    local curX = curColX
                    local curY = curRowY - 17
                    local colBottom = curY
                    local colRight = curColX + colW

                    if totalCount > 0 then
                        if NS.HasChainedSteps and NS.HasChainedSteps(item) then
                            local nextChainIdx, rootNum, subNum = nil, nil, nil
                            if NS.GetNextChainInfo then
                                nextChainIdx, rootNum, subNum = NS.GetNextChainInfo(item)
                            end
                            local playLabel = nextChainIdx and string.format(L.QUICK_CHAIN_NEXT_FMT, rootNum, subNum) or L.QUICK_PLAY_CHAIN
                            chBtnIdx = chBtnIdx + 1
                            local cBtn = AcquireFlyoutChannelBtn(chBtnIdx)
                            cBtn:SetSize(220, btnHeight)
                            cBtn:SetText("|T" .. CHAIN_PLAY_INFO.icon .. ":11:11:0:0|t |c" .. CHAIN_PLAY_INFO.color.hex .. playLabel .. "|r")
                            local fs = cBtn:GetFontString()
                            local textW = (fs and ((fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth())) or 36
                            local pillW = math.min(colW, math.max(46, math.ceil(textW) + 18))
                            SetupFlyoutPill(cBtn, item, nil, CHAIN_PLAY_INFO, playLabel, totalCount, pillW, curX, curY)
                            curX = curX + pillW + gapX
                            colBottom = curY - btnHeight
                        end
                        for _, ch in ipairs(NS.CHANNELS) do
                            local chCount = channelCounts[ch] or 0
                            if chCount > 0 then
                                local chInfo = NS.CHANNEL_INFO[ch]
                                chBtnIdx = chBtnIdx + 1
                                local cBtn = AcquireFlyoutChannelBtn(chBtnIdx)
                                cBtn:SetSize(220, btnHeight)
                                cBtn:SetText("|T" .. chInfo.icon .. ":11:11:0:0|t |c" .. chInfo.color.hex .. chInfo.label .. "|r")
                                local fs = cBtn:GetFontString()
                                local textW = (fs and ((fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth())) or 36
                                local pillW = math.min(colW, math.max(46, math.ceil(textW) + 18))
                                if curX > curColX and (curX + pillW) > colRight then
                                    curX = curColX
                                    curY = curY - (btnHeight + gapY)
                                end
                                SetupFlyoutPill(cBtn, item, ch, chInfo, chInfo.label, chCount, pillW, curX, curY)
                                curX = curX + pillW + gapX
                                colBottom = curY - btnHeight
                            end
                        end
                    end
                    rowMaxH = math.max(rowMaxH, math.ceil(curRowY - colBottom))
                    maxRowRight = math.max(maxRowRight, curColX + colW)
                    curColX = curColX + colW + colGap
                end
            end

            local contentW = math.max(196, maxRowRight + pad)
            local contentH = math.max(32, math.ceil(-curRowY + rowMaxH + pad))
            local totalH = math.min(contentH, maxAvailH)
            local needsScroll = contentH > (totalH + 1)
            local totalW = math.min(maxAvailW, needsScroll and (contentW + 22) or contentW)

            ConfigureFlyoutScroll(contentW, contentH, needsScroll)
            flyoutContainer:SetSize(totalW, totalH)
            flyoutContainer:ClearAllPoints()

            local desiredTop = math.min(uiH - margin, math.max(margin + totalH, anchorTop))
            local offsetY = desiredTop - anchorTop
            if openLeft then
                flyoutContainer:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -gap, offsetY)
            else
                flyoutContainer:SetPoint("TOPLEFT", anchor, "TOPRIGHT", gap, offsetY)
            end
        else
            local containerW = 204
            local baseRowW = containerW - pad * 2
            local y = -pad
            local btnHeight = 20
            local gapX = 4
            local gapY = 4

            for _, node in ipairs(tree) do
                local item = node.item
                local depth = node.depth
                local rowX = pad + ((depth == 0) and 0 or 12)
                local rowWidth = math.max(100, baseRowW - ((depth == 0) and 0 or 12))

                if item.isFolder then
                    folderIdx = folderIdx + 1
                    local btn = AcquireFlyoutFolderBtn(folderIdx)
                    btn:ClearAllPoints()
                    btn:SetSize(rowWidth, 24)
                    btn:SetPoint("TOPLEFT", flyoutScrollChild, "TOPLEFT", rowX, y)
                    local arrowTex = item.collapsed and "Interface\\Buttons\\UI-PlusButton-Up" or "Interface\\Buttons\\UI-MinusButton-Up"
                    btn:SetText("|T" .. arrowTex .. ":11:11:0:0|t |TInterface\\Icons\\INV_Misc_Bag_08:12:12:0:0|t " .. item.name)
                    if NS.Skins and NS.Skins:IsExternalSkinActive() then
                        NS.Skins:SkinButton(btn, false)
                    else
                        btn:SetBackdropColor(0.20, 0.15, 0.10, 0.95)
                        btn:SetBackdropBorderColor(0.55, 0.42, 0.28, 0.9)
                    end
                    btn._item = item
                    NS.SetFrameTooltip(btn, L.FOLDER_PREFIX .. item.name, L.QUICK_FOLDER_TIP)
                    btn:Show()
                    y = y - 27
                else
                    wipe(channelCounts)
                    local totalCount = item.texts and #item.texts or 0
                    if item.texts then
                        for _, entry in ipairs(item.texts) do
                            local ch = entry.channel or "EMOTE"
                            channelCounts[ch] = (channelCounts[ch] or 0) + 1
                        end
                    end

                    labelIdx = labelIdx + 1
                    local lbl = flyoutLabelPool[labelIdx]
                    if not lbl then
                        lbl = flyoutScrollChild:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                        lbl:SetJustifyH("LEFT")
                        lbl:SetWordWrap(false)
                        if NS.Skins then NS.Skins:RegisterFontString(lbl) end
                        flyoutLabelPool[labelIdx] = lbl
                    end
                    lbl:ClearAllPoints()
                    lbl:SetPoint("TOPLEFT", flyoutScrollChild, "TOPLEFT", rowX + 2, y - 1)
                    lbl:SetWidth(rowWidth - 4)
                    if totalCount == 0 then
                        lbl:SetText("|TInterface\\Icons\\INV_Misc_Note_01:12:12:0:0|t |cffffd100" .. item.name .. "|r |cff888888(0)|r")
                    else
                        lbl:SetText("|TInterface\\Icons\\INV_Misc_Note_01:12:12:0:0|t |cffffd100" .. item.name .. "|r")
                    end
                    lbl:Show()
                    y = y - 15

                    if totalCount > 0 then
                        local curX = rowX
                        local curY = y
                        local rowRight = rowX + rowWidth

                        if NS.HasChainedSteps and NS.HasChainedSteps(item) then
                            local nextChainIdx, rootNum, subNum = nil, nil, nil
                            if NS.GetNextChainInfo then
                                nextChainIdx, rootNum, subNum = NS.GetNextChainInfo(item)
                            end
                            local playLabel = nextChainIdx and string.format(L.QUICK_CHAIN_NEXT_FMT, rootNum, subNum) or L.QUICK_PLAY_CHAIN
                            chBtnIdx = chBtnIdx + 1
                            local cBtn = AcquireFlyoutChannelBtn(chBtnIdx)
                            cBtn:SetSize(220, btnHeight)
                            cBtn:SetText("|T" .. CHAIN_PLAY_INFO.icon .. ":11:11:0:0|t |c" .. CHAIN_PLAY_INFO.color.hex .. playLabel .. "|r")
                            local fs = cBtn:GetFontString()
                            local textW = (fs and ((fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth())) or 36
                            local pillW = math.min(rowWidth, math.max(46, math.ceil(textW) + 18))
                            SetupFlyoutPill(cBtn, item, nil, CHAIN_PLAY_INFO, playLabel, totalCount, pillW, curX, curY)
                            curX = curX + pillW + gapX
                        end

                        for _, ch in ipairs(NS.CHANNELS) do
                            local chCount = channelCounts[ch] or 0
                            if chCount > 0 then
                                local chInfo = NS.CHANNEL_INFO[ch]
                                chBtnIdx = chBtnIdx + 1
                                local cBtn = AcquireFlyoutChannelBtn(chBtnIdx)
                                cBtn:SetSize(220, btnHeight)
                                cBtn:SetText("|T" .. chInfo.icon .. ":11:11:0:0|t |c" .. chInfo.color.hex .. chInfo.label .. "|r")
                                local fs = cBtn:GetFontString()
                                local textW = (fs and ((fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth())) or 36
                                local pillW = math.min(rowWidth, math.max(46, math.ceil(textW) + 18))

                                if curX > rowX and (curX + pillW) > rowRight then
                                    curX = rowX
                                    curY = curY - (btnHeight + gapY)
                                end

                                SetupFlyoutPill(cBtn, item, ch, chInfo, chInfo.label, chCount, pillW, curX, curY)
                                curX = curX + pillW + gapX
                            end
                        end
                        y = curY - btnHeight - 5
                    else
                        y = y - 3
                    end
                end
            end

            local contentH = math.max(32, -y + pad)
            local spaceBelow = math.max(0, anchorBottom - margin - gap)
            local spaceAbove = math.max(0, uiH - anchorTop - margin - gap)
            local openAbove = false
            if spaceBelow >= contentH then
                openAbove = false
            elseif spaceAbove >= contentH then
                openAbove = true
            else
                openAbove = (spaceAbove > spaceBelow)
            end
            flyoutOpenAbove = openAbove

            local availH = openAbove and spaceAbove or spaceBelow
            local totalH = math.min(contentH, math.max(80, math.floor(availH)))
            local needsScroll = contentH > (totalH + 1)
            local totalW = needsScroll and (containerW + 22) or containerW

            ConfigureFlyoutScroll(containerW, contentH, needsScroll)
            flyoutContainer:SetSize(totalW, totalH)
            flyoutContainer:ClearAllPoints()

            local alignRight = (anchorLeft + totalW + margin) > uiW
            if openAbove then
                if alignRight then
                    flyoutContainer:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, gap)
                else
                    flyoutContainer:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, gap)
                end
            else
                if alignRight then
                    flyoutContainer:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -gap)
                else
                    flyoutContainer:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -gap)
                end
            end
        end

        if NS.ApplyFontToFrameTree then NS.ApplyFontToFrameTree(flyoutContainer) end
    end,
}

NS.RegisterLocaleRefresh(function()
    NS.SetFrameTooltip(flyoutSettingsBtn, L.SETTINGS_BTN_TITLE, L.SETTINGS_BTN_TIP)
    if NS.DisplayFlyout and anchor:IsShown() then
        NS.DisplayFlyout:Refresh()
    end
end)
