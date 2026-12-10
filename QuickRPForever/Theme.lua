---@type string, QuickRPForeverNS
local _, NS = ...
local GetCursorPosition = GetCursorPosition
local select = select

NS._trackedTrp3Buttons = NS._trackedTrp3Buttons or setmetatable({}, { __mode = "k" })

-- =========================================================================
-- TRP3-INSPIRED BACKDROP AND THEME DEFINITIONS
-- =========================================================================
NS.BACKDROP_MAIN_WINDOW = {
    bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile     = true,
    tileSize = 32,
    edgeSize = 20,
    insets   = { left = 5, right = 5, top = 5, bottom = 5 },
}

NS.BACKDROP_PANEL_DARK = {
    bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile     = true,
    tileSize = 16,
    edgeSize = 12,
    insets   = { left = 3, right = 3, top = 3, bottom = 3 },
}

NS.BACKDROP_CARD = {
    bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile     = true,
    tileSize = 16,
    edgeSize = 12,
    insets   = { left = 3, right = 3, top = 3, bottom = 3 },
}

function NS.CreateThemedFrame(frameType, name, parent, template)
    local inherits = "BackdropTemplate"
    if template and template ~= "" then
        inherits = inherits .. ", " .. template
    end
    local ok, frame = pcall(CreateFrame, frameType, name, parent, inherits)
    if ok and frame then return frame end
    return CreateFrame(frameType, name, parent, template)
end

function NS.SetFrameTooltip(frame, title, text, anchor)
    frame._tipTitle = title
    frame._tipText = text
    frame._tipAnchor = anchor
    if not frame._tipHooked then
        frame._tipHooked = true
        frame:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, self._tipAnchor or "ANCHOR_RIGHT")
            if self._tipTitle then
                GameTooltip:AddLine(self._tipTitle, 1.0, 0.82, 0.0)
            end
            if self._tipText then
                GameTooltip:AddLine(self._tipText, 0.88, 0.88, 0.88, true)
            end
            GameTooltip:Show()
        end)
        frame:HookScript("OnLeave", function()
            GameTooltip:Hide()
        end)
    end
end

function NS.SetupChannelBtnTooltip(btn)
    if btn._chTipHooked then return end
    btn._chTipHooked = true
    local L = NS.L
    btn:HookScript("OnEnter", function(self)
        local data = self._tipData
        if not data then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(data.groupName .. " - " .. data.channelLabel, data.r, data.g, data.b)
        GameTooltip:AddLine(L.MODE_LABEL .. (data.mode == "SEQUENCE" and L.MODE_SEQUENTIAL or L.MODE_RANDOM), 0.8, 0.8, 0.8)
        GameTooltip:AddLine(L.MESSAGES_LABEL .. data.count, 0.8, 0.8, 0.8)
        GameTooltip:AddLine(L.QUICK_PLAY_TIP, 0.2, 1, 0.2)
        GameTooltip:Show()
    end)
    btn:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

function NS.ApplyTrp3ButtonStyle(btn, isRed, fontObj, justify)
    btn.isRed = isRed

    local extActive = NS.Skins and NS.Skins:IsExternalSkinActive()
    if not extActive then
        btn:SetBackdrop({
            bgFile   = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 10,
            insets   = { left = 2, right = 2, top = 2, bottom = 2 },
        })

        if isRed then
            btn:SetBackdropColor(0.44, 0.08, 0.08, 0.95)
            btn:SetBackdropBorderColor(0.80, 0.50, 0.25, 1)
        else
            btn:SetBackdropColor(0.16, 0.13, 0.11, 0.95)
            btn:SetBackdropBorderColor(0.48, 0.38, 0.26, 0.85)
        end
    end

    local normalFont = fontObj or (isRed and "GameFontHighlight" or "GameFontNormal")
    local fs = btn:GetFontString()
    if not fs then
        fs = btn:CreateFontString(nil, "OVERLAY", normalFont)
        btn:SetFontString(fs)
    end

    fs:ClearAllPoints()
    if justify == "LEFT" then
        fs:SetPoint("LEFT", btn, "LEFT", 8, 0)
        fs:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
        fs:SetJustifyH("LEFT")
    else
        fs:SetPoint("LEFT", btn, "LEFT", 4, 0)
        fs:SetPoint("RIGHT", btn, "RIGHT", -4, 0)
        fs:SetJustifyH("CENTER")
    end
    fs:SetWordWrap(false)

    btn:SetNormalFontObject(normalFont)
    btn:SetHighlightFontObject("GameFontHighlight")
    btn:SetDisabledFontObject("GameFontDisable")

    NS._trackedTrp3Buttons[btn] = true

    if NS.Skins and NS.Skins.RegisterButton then
        NS.Skins:RegisterButton(btn, isRed)
    end

    if not btn.trp3Hooked then
        btn.trp3Hooked = true
        btn:HookScript("OnEnter", function(self)
            if NS.Skins and NS.Skins:IsExternalSkinActive() then return end
            if self.qrpHoverBg then
                self:SetBackdropColor(self.qrpHoverBg[1], self.qrpHoverBg[2], self.qrpHoverBg[3], self.qrpHoverBg[4] or 1)
            elseif self.isRed then
                self:SetBackdropColor(0.62, 0.12, 0.12, 1)
            else
                self:SetBackdropColor(0.26, 0.20, 0.15, 1)
            end
            if self.qrpHoverBorder then
                self:SetBackdropBorderColor(self.qrpHoverBorder[1], self.qrpHoverBorder[2], self.qrpHoverBorder[3], self.qrpHoverBorder[4] or 1)
            elseif self.isRed then
                self:SetBackdropBorderColor(1.00, 0.75, 0.35, 1)
            else
                self:SetBackdropBorderColor(0.85, 0.70, 0.35, 1)
            end
        end)

        btn:HookScript("OnLeave", function(self)
            if NS.Skins and NS.Skins:IsExternalSkinActive() then return end
            if self.qrpRestBg then
                self:SetBackdropColor(self.qrpRestBg[1], self.qrpRestBg[2], self.qrpRestBg[3], self.qrpRestBg[4] or 0.95)
            elseif self.isRed then
                self:SetBackdropColor(0.44, 0.08, 0.08, 0.95)
            elseif self.isSelectedItem then
                self:SetBackdropColor(0.26, 0.19, 0.12, 0.98)
            else
                self:SetBackdropColor(0.16, 0.13, 0.11, 0.95)
            end
            if self.qrpRestBorder then
                self:SetBackdropBorderColor(self.qrpRestBorder[1], self.qrpRestBorder[2], self.qrpRestBorder[3], self.qrpRestBorder[4] or 1)
            elseif self.isRed then
                self:SetBackdropBorderColor(0.80, 0.50, 0.25, 1)
            elseif self.isSelectedItem then
                self:SetBackdropBorderColor(0.95, 0.75, 0.25, 1)
            else
                self:SetBackdropBorderColor(0.48, 0.38, 0.26, 0.85)
            end
        end)
    end
end

function NS.CreateTrp3Button(parent, text, isRed, fontObj, justify)
    local btn = NS.CreateThemedFrame("Button", nil, parent)
    NS.ApplyTrp3ButtonStyle(btn, isRed, fontObj, justify)
    if text then
        btn:SetText(text)
    end
    return btn
end

-- =========================================================================
-- DRAG AND DROP VISUAL GHOST FRAME
-- =========================================================================
NS.draggedItem = nil
NS.dragGhost = NS.CreateThemedFrame("Frame", nil, UIParent)
NS.dragGhost:SetSize(170, 26)
NS.dragGhost:SetBackdrop(NS.BACKDROP_CARD)
NS.dragGhost:SetBackdropColor(0.24, 0.17, 0.12, 0.95)
NS.dragGhost:SetBackdropBorderColor(1.00, 0.82, 0.00, 1.0)
NS.dragGhost:SetFrameStrata("TOOLTIP")
NS.dragGhost:Hide()
if NS.Skins then NS.Skins:RegisterWindow(NS.dragGhost, { kind = "popup" }) end

NS.dragGhostIcon = NS.dragGhost:CreateTexture(nil, "ARTWORK")
NS.dragGhostIcon:SetSize(16, 16)
NS.dragGhostIcon:SetPoint("LEFT", NS.dragGhost, "LEFT", 6, 0)

NS.dragGhostText = NS.dragGhost:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
NS.dragGhostText:SetPoint("LEFT", NS.dragGhostIcon, "RIGHT", 6, 0)
NS.dragGhostText:SetPoint("RIGHT", NS.dragGhost, "RIGHT", -6, 0)
NS.dragGhostText:SetJustifyH("LEFT")

NS.dragGhost:SetScript("OnUpdate", function(self)
    local cx, cy = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    self:ClearAllPoints()
    self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx / scale + 15, cy / scale - 15)
end)

-- =========================================================================
-- CUSTOM TRP3-STYLE CHANNEL POPUP MENU
-- =========================================================================
local channelMenu = NS.CreateThemedFrame("Frame", "QuickRPForeverChannelMenu", UIParent)
channelMenu:SetSize(136, #NS.CHANNELS * 26 + 10)
channelMenu:SetBackdrop(NS.BACKDROP_CARD)
channelMenu:SetBackdropColor(0.10, 0.08, 0.07, 0.98)
channelMenu:SetBackdropBorderColor(0.70, 0.52, 0.30, 1)
channelMenu:SetFrameStrata("FULLSCREEN_DIALOG")
channelMenu:SetClampedToScreen(true)
channelMenu:Hide()
if NS.Skins then NS.Skins:RegisterWindow(channelMenu, { kind = "popup" }) end

local profileMenu = NS.CreateThemedFrame("Frame", "QuickRPForeverProfileMenu", UIParent)
profileMenu:SetSize(210, 120)
profileMenu:SetBackdrop(NS.BACKDROP_CARD)
profileMenu:SetBackdropColor(0.10, 0.08, 0.07, 0.98)
profileMenu:SetBackdropBorderColor(0.70, 0.52, 0.30, 1)
profileMenu:SetFrameStrata("FULLSCREEN_DIALOG")
profileMenu:SetClampedToScreen(true)
profileMenu:Hide()
if NS.Skins then NS.Skins:RegisterWindow(profileMenu, { kind = "popup" }) end

local dropdownMenu = NS.CreateThemedFrame("Frame", "QuickRPForeverDropdownMenu", UIParent)
dropdownMenu:SetSize(220, 80)
dropdownMenu:SetBackdrop(NS.BACKDROP_CARD)
dropdownMenu:SetBackdropColor(0.10, 0.08, 0.07, 0.98)
dropdownMenu:SetBackdropBorderColor(0.70, 0.52, 0.30, 1)
dropdownMenu:SetFrameStrata("FULLSCREEN_DIALOG")
dropdownMenu:SetClampedToScreen(true)
dropdownMenu:Hide()
if NS.Skins then NS.Skins:RegisterWindow(dropdownMenu, { kind = "popup" }) end

local menuCatcher = CreateFrame("Button", nil, UIParent)
menuCatcher:SetAllPoints(UIParent)
menuCatcher:SetFrameStrata("FULLSCREEN")
menuCatcher:Hide()
menuCatcher:SetScript("OnClick", function()
    channelMenu:Hide()
    profileMenu:Hide()
    dropdownMenu:Hide()
    menuCatcher:Hide()
end)

local function HideCatcherIfNoMenus()
    if not channelMenu:IsShown() and not profileMenu:IsShown() and not dropdownMenu:IsShown() then
        menuCatcher:Hide()
    end
end

channelMenu:SetScript("OnHide", HideCatcherIfNoMenus)

local channelMenuButtons = {}
local activeChannelCallback = nil

local function OnChannelMenuBtnClick(self)
    channelMenu:Hide()
    menuCatcher:Hide()
    if activeChannelCallback and self._channel then
        activeChannelCallback(self._channel)
    end
end

function NS.OpenChannelMenu(anchorBtn, onSelectCallback, currentSelected)
    activeChannelCallback = onSelectCallback
    channelMenu:ClearAllPoints()

    local btnBottom = anchorBtn:GetBottom() or 400
    if btnBottom < (channelMenu:GetHeight() + 20) then
        channelMenu:SetPoint("BOTTOMLEFT", anchorBtn, "TOPLEFT", 0, 4)
    else
        channelMenu:SetPoint("TOPLEFT", anchorBtn, "BOTTOMLEFT", 0, -4)
    end

    for i, ch in ipairs(NS.CHANNELS) do
        local btn = channelMenuButtons[i]
        local info = NS.CHANNEL_INFO[ch]
        if not btn then
            btn = CreateFrame("Button", nil, channelMenu)
            btn:SetSize(126, 24)
            btn:SetPoint("TOPLEFT", channelMenu, "TOPLEFT", 5, -5 - (i - 1) * 26)

            local hl = btn:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints(btn)
            hl:SetColorTexture(0.35, 0.25, 0.15, 0.6)

            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(18, 18)
            icon:SetPoint("LEFT", btn, "LEFT", 4, 0)
            btn.icon = icon

            local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            fs:SetPoint("LEFT", icon, "RIGHT", 8, 0)
            fs:SetJustifyH("LEFT")
            btn.label = fs

            local check = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            check:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
            btn.check = check

            btn:SetScript("OnClick", OnChannelMenuBtnClick)
            channelMenuButtons[i] = btn
        end

        btn._channel = ch
        btn.icon:SetTexture(info.icon)
        btn.label:SetText(info.label)
        btn.label:SetTextColor(info.color.r, info.color.g, info.color.b)

        if currentSelected == ch then
            btn.check:SetText("|cffffd100v|r")
        else
            btn.check:SetText("")
        end
    end

    menuCatcher:Show()
    channelMenu:Show()
end

-- =========================================================================
-- RP CHARACTER PROFILE SWITCHER POPUP MENU
-- =========================================================================
profileMenu:SetScript("OnHide", HideCatcherIfNoMenus)

local profileMenuButtons = {}
local activeProfileMode = "SWITCH"

local function OnProfileMenuBtnClick(self)
    local pName = self._profileName
    local mode = activeProfileMode
    profileMenu:Hide()
    menuCatcher:Hide()
    if not NS.db or not pName then return end
    local currentProfile = NS.db:GetCurrentProfile()
    if mode == "COPY" then
        if pName ~= currentProfile then
            NS.db:CopyProfile(pName)
        end
    elseif mode == "DELETE" then
        if pName ~= currentProfile then
            NS.db:DeleteProfile(pName)
            if NS.RefreshProfileUI then NS.RefreshProfileUI() end
        end
    else
        NS.db:SetProfile(pName)
    end
end

function NS.OpenProfileMenu(anchorBtn, mode)
    if not NS.db then return end
    for _, b in ipairs(profileMenuButtons) do b:Hide() end

    activeProfileMode = mode or "SWITCH"
    local profiles = NS.db:GetProfiles()
    table.sort(profiles)
    local currentProfile = NS.db:GetCurrentProfile()

    local list = {}
    for _, pName in ipairs(profiles) do
        if mode ~= "COPY" or pName ~= currentProfile then
            table.insert(list, pName)
        end
    end

    if #list == 0 then
        table.insert(list, currentProfile)
    end

    profileMenu:SetSize(220, #list * 22 + 10)
    profileMenu:ClearAllPoints()
    local btnBottom = anchorBtn:GetBottom() or 400
    if btnBottom < (profileMenu:GetHeight() + 20) then
        profileMenu:SetPoint("BOTTOMLEFT", anchorBtn, "TOPLEFT", 0, 4)
    else
        profileMenu:SetPoint("TOPLEFT", anchorBtn, "BOTTOMLEFT", 0, -4)
    end

    for i, pName in ipairs(list) do
        local btn = profileMenuButtons[i]
        if not btn then
            btn = CreateFrame("Button", nil, profileMenu)
            btn:SetSize(210, 20)
            btn:SetPoint("TOPLEFT", profileMenu, "TOPLEFT", 5, -5 - (i - 1) * 22)

            local hl = btn:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints(btn)
            hl:SetColorTexture(0.35, 0.25, 0.15, 0.6)

            local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            fs:SetPoint("LEFT", btn, "LEFT", 6, 0)
            fs:SetPoint("RIGHT", btn, "RIGHT", -20, 0)
            fs:SetJustifyH("LEFT")
            btn.label = fs

            local check = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            check:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
            btn.check = check

            btn:SetScript("OnClick", OnProfileMenuBtnClick)
            profileMenuButtons[i] = btn
        end

        btn._profileName = pName
        btn.label:SetText(pName)
        if mode ~= "COPY" and pName == currentProfile then
            btn.label:SetTextColor(1.0, 0.82, 0.0)
            btn.check:SetText("|cffffd100*|r")
        else
            btn.label:SetTextColor(0.9, 0.9, 0.9)
            btn.check:SetText("")
        end

        btn:Show()
    end

    menuCatcher:Show()
    profileMenu:Show()
end

-- =========================================================================
-- GENERIC SCROLLABLE DROPDOWN POPUP MENU
-- =========================================================================
local dropdownScroll = CreateFrame("ScrollFrame", nil, dropdownMenu, "UIPanelScrollFrameTemplate")
dropdownScroll:SetPoint("TOPLEFT", dropdownMenu, "TOPLEFT", 5, -5)
dropdownScroll:SetPoint("BOTTOMRIGHT", dropdownMenu, "BOTTOMRIGHT", -5, 5)
if NS.Skins then NS.Skins:RegisterScrollFrame(dropdownScroll) end

local dropdownChild = CreateFrame("Frame", nil, dropdownScroll)
dropdownChild:SetSize(210, 1)
dropdownScroll:SetScrollChild(dropdownChild)

dropdownMenu:SetScript("OnHide", HideCatcherIfNoMenus)

local dropdownMenuButtons = {}
local activeDropdownCallback = nil

local function OnDropdownMenuBtnClick(self)
    local entry = self._entry
    if not entry or entry.disabled then return end
    local cb = activeDropdownCallback
    dropdownMenu:Hide()
    menuCatcher:Hide()
    if cb then
        cb(entry.value)
    end
end

function NS.OpenDropdownMenu(anchorBtn, items, currentValue, onSelect)
    if not items or #items == 0 then return end
    for _, b in ipairs(dropdownMenuButtons) do b:Hide() end

    activeDropdownCallback = onSelect

    local needsScroll = #items > 10
    local visibleRows = needsScroll and 10 or #items
    local baseWidth = math.max(190, (anchorBtn:GetWidth() or 190) + 10)
    local menuWidth = needsScroll and (baseWidth + 22) or baseWidth
    local menuHeight = visibleRows * 22 + 10

    dropdownMenu:SetSize(menuWidth, menuHeight)
    dropdownScroll:ClearAllPoints()
    dropdownScroll:SetPoint("TOPLEFT", dropdownMenu, "TOPLEFT", 5, -5)
    dropdownScroll:SetPoint("BOTTOMRIGHT", dropdownMenu, "BOTTOMRIGHT", needsScroll and -26 or -5, 5)
    if dropdownScroll.ScrollBar then
        if needsScroll then
            dropdownScroll.ScrollBar:Show()
        else
            dropdownScroll.ScrollBar:Hide()
        end
    end

    local btnWidth = menuWidth - (needsScroll and 32 or 10)
    dropdownChild:SetSize(btnWidth, math.max(1, #items * 22))
    dropdownScroll:SetVerticalScroll(0)

    dropdownMenu:ClearAllPoints()
    local btnBottom = anchorBtn:GetBottom() or 400
    if btnBottom < (menuHeight + 20) then
        dropdownMenu:SetPoint("BOTTOMLEFT", anchorBtn, "TOPLEFT", 0, 4)
    else
        dropdownMenu:SetPoint("TOPLEFT", anchorBtn, "BOTTOMLEFT", 0, -4)
    end

    for i, entry in ipairs(items) do
        local btn = dropdownMenuButtons[i]
        if not btn then
            btn = CreateFrame("Button", nil, dropdownChild)
            btn:SetHeight(20)
            btn:SetPoint("TOPLEFT", dropdownChild, "TOPLEFT", 0, -(i - 1) * 22)

            local hl = btn:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints(btn)
            hl:SetColorTexture(0.35, 0.25, 0.15, 0.6)

            local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            fs:SetPoint("LEFT", btn, "LEFT", 6, 0)
            fs:SetPoint("RIGHT", btn, "RIGHT", -20, 0)
            fs:SetJustifyH("LEFT")
            btn.label = fs

            local check = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            check:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
            btn.check = check

            btn:SetScript("OnClick", OnDropdownMenuBtnClick)
            dropdownMenuButtons[i] = btn
        end

        btn._entry = entry
        btn:SetWidth(btnWidth)
        btn.label:SetText(entry.label or tostring(entry.value))

        if entry.disabled then
            btn.label:SetTextColor(0.5, 0.5, 0.5)
            btn.check:SetText("")
        elseif entry.value == currentValue then
            btn.label:SetTextColor(1.0, 0.82, 0.0)
            btn.check:SetText("|cffffd100*|r")
        else
            btn.label:SetTextColor(0.9, 0.9, 0.9)
            btn.check:SetText("")
        end

        btn:Show()
    end

    menuCatcher:Show()
    dropdownMenu:Show()
end

-- =========================================================================
-- LIBSHAREDMEDIA-3.0 (LSM) APPEARANCE & STYLING SYSTEM
-- =========================================================================
local FALLBACK_MEDIA = {
    font = {
        ["Friz Quadrata TT"] = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",
        ["Arial Narrow"]     = "Fonts\\ARIALN.TTF",
        ["Skurri"]           = "Fonts\\skurri.ttf",
        ["Morpheus"]         = "Fonts\\MORPHEUS.ttf",
    },
    background = {
        ["Blizzard Dialog Background Dark"] = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        ["Blizzard Tooltip"]                = "Interface\\Tooltips\\UI-Tooltip-Background",
        ["Solid"]                           = "Interface\\Buttons\\WHITE8X8",
    },
    border = {
        ["Blizzard Dialog"]  = "Interface\\DialogFrame\\UI-DialogBox-Border",
        ["Blizzard Tooltip"] = "Interface\\Tooltips\\UI-Tooltip-Border",
    },
}

local function GetLSM()
    return LibStub and LibStub("LibSharedMedia-3.0", true)
end

function NS.GetLSMList(mediaType)
    local lsm = GetLSM()
    local names = {}
    local seen = {}

    if lsm and lsm.List then
        for _, name in ipairs(lsm:List(mediaType)) do
            if not seen[name] then
                seen[name] = true
                table.insert(names, name)
            end
        end
    end

    if #names == 0 and FALLBACK_MEDIA[mediaType] then
        for name in pairs(FALLBACK_MEDIA[mediaType]) do
            table.insert(names, name)
        end
        table.sort(names)
    end

    return names
end

function NS.FetchLSM(mediaType, key, fallbackPath)
    local lsm = GetLSM()
    if lsm and lsm.Fetch and key then
        local path = lsm:Fetch(mediaType, key, true)
        if path then return path end
    end
    if FALLBACK_MEDIA[mediaType] and key and FALLBACK_MEDIA[mediaType][key] then
        return FALLBACK_MEDIA[mediaType][key]
    end
    return fallbackPath
end

local appearanceFrames = {}
local frameAppearanceMeta = setmetatable({}, { __mode = "k" })
local regionSizeDeltas = setmetatable({}, { __mode = "k" })

local function SafeDefaultFont()
    return STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end

function NS.RegisterAppearanceFrame(frame, role, r, g, b, borderR, borderG, borderB)
    if not frame then return end
    frameAppearanceMeta[frame] = {
        role = role or "window",
        bgRGB = { r or 0.12, g or 0.09, b or 0.07 },
        borderRGB = { borderR or 0.55, borderG or 0.42, borderB or 0.28 },
    }
    if NS.Skins and not frame._qrpSkinRegistered then
        local rKind = role or "window"
        if rKind == "window" then
            NS.Skins:RegisterWindow(frame)
        elseif rKind == "flyout" then
            NS.Skins:RegisterWindow(frame, { kind = "flyout" })
        elseif rKind == "popup" then
            NS.Skins:RegisterWindow(frame, { kind = "popup" })
        else
            NS.Skins:RegisterPanel(frame, rKind)
        end
    end
    for _, existing in ipairs(appearanceFrames) do
        if existing == frame then return end
    end
    table.insert(appearanceFrames, frame)
end

local appliedFontCache = setmetatable({}, { __mode = "k" })

local function UpdateRegionFont(region, fontPath, baseSize, fontFlags)
    if not region or not region.GetFont or not region.SetFont then return end

    local delta = regionSizeDeltas[region]
    if delta == nil then
        local okGet, _, curSize = pcall(region.GetFont, region)
        if not okGet then return end
        local refSize = curSize or 12
        delta = math.floor((refSize - 12) + 0.5)
        if delta < -3 then delta = -3 end
        if delta > 4 then delta = 4 end
        regionSizeDeltas[region] = delta
    end

    local targetSize = math.max(8, math.min(28, baseSize + delta))
    local sig = fontPath .. "|" .. targetSize .. "|" .. fontFlags
    if appliedFontCache[region] == sig then return end

    local okSet, applied = pcall(region.SetFont, region, fontPath, targetSize, fontFlags)
    if not okSet or applied == false then
        pcall(region.SetFont, region, SafeDefaultFont(), targetSize, "")
    end
    appliedFontCache[region] = sig
end

local function ApplyFontToRegions(fontPath, baseSize, fontFlags, ...)
    for i = 1, select("#", ...) do
        local region = select(i, ...)
        if region and region.GetObjectType and region:GetObjectType() == "FontString" then
            UpdateRegionFont(region, fontPath, baseSize, fontFlags)
        end
    end
end

local function ApplyFontToChildren(fontPath, baseSize, fontFlags, ...)
    for i = 1, select("#", ...) do
        local child = select(i, ...)
        NS.ApplyFontToFrameTree(child, fontPath, baseSize, fontFlags)
    end
end

function NS.ApplyFontToFrameTree(frame, fontPath, baseSize, fontFlags)
    if not frame then return end
    if NS.Skins and NS.Skins:IsExternalSkinActive() then
        return
    end
    if not fontPath or fontPath == "" then
        local prof = NS.GetProfile()
        local fontName = (prof and prof.fontName) or "Friz Quadrata TT"
        baseSize = (prof and prof.fontSize) or 12
        fontFlags = (prof and prof.fontFlags) or ""
        fontPath = NS.FetchLSM("font", fontName, SafeDefaultFont())
        if not fontPath or fontPath == "" then
            fontPath = SafeDefaultFont()
        end
    end

    if frame.GetRegions then
        ApplyFontToRegions(fontPath, baseSize, fontFlags, frame:GetRegions())
    end
    if frame.GetObjectType and frame:GetObjectType() == "EditBox" then
        UpdateRegionFont(frame, fontPath, baseSize, fontFlags)
    end
    if frame.GetChildren then
        ApplyFontToChildren(fontPath, baseSize, fontFlags, frame:GetChildren())
    end
end

function NS.UpdateAppearance()
    wipe(appliedFontCache)
    local extActive = NS.Skins and NS.Skins:IsExternalSkinActive()
    if extActive then
        NS.Skins:RefreshAll()
        return
    elseif NS.Skins and NS.Skins.RestoreAll then
        NS.Skins:RestoreAll()
    end
    local prof = NS.GetProfile()
    local fontName = (prof and prof.fontName) or "Friz Quadrata TT"
    local baseSize = (prof and prof.fontSize) or 12
    local fontFlags = (prof and prof.fontFlags) or ""
    local bgName = (prof and prof.backgroundTexture) or "Blizzard Dialog Background Dark"
    local borderName = (prof and prof.borderTexture) or "Blizzard Dialog"
    local bgAlpha = (prof and prof.backgroundAlpha) or 0.96

    local fontPath = NS.FetchLSM("font", fontName, SafeDefaultFont())
    if not fontPath or fontPath == "" then
        fontPath = SafeDefaultFont()
    end
    local bgPath = NS.FetchLSM("background", bgName, "Interface\\DialogFrame\\UI-DialogBox-Background-Dark")
    if not bgPath or bgPath == "" then
        bgPath = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark"
    end
    local borderPath = NS.FetchLSM("border", borderName, "Interface\\DialogFrame\\UI-DialogBox-Border")
    if not borderPath or borderPath == "" then
        borderPath = "Interface\\DialogFrame\\UI-DialogBox-Border"
    end

    local windowBackdrop = {
        bgFile = bgPath,
        edgeFile = borderPath,
        tile = true,
        tileSize = 32,
        edgeSize = 20,
        insets = { left = 5, right = 5, top = 5, bottom = 5 },
    }
    local panelBackdrop = {
        bgFile = bgPath,
        edgeFile = borderPath,
        tile = true,
        tileSize = 16,
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    }

    local handled = {}
    for _, frame in ipairs(appearanceFrames) do
        if frame and frame.SetBackdrop then
            handled[frame] = true
            local meta = frameAppearanceMeta[frame]
            local isWindow = (meta and meta.role == "window")
            local bg = (meta and meta.bgRGB) or { 0.12, 0.09, 0.07 }
            local br = (meta and meta.borderRGB) or { 0.55, 0.42, 0.28 }
            pcall(frame.SetBackdrop, frame, isWindow and windowBackdrop or panelBackdrop)
            pcall(frame.SetBackdropColor, frame, bg[1], bg[2], bg[3], bgAlpha)
            pcall(frame.SetBackdropBorderColor, frame, br[1], br[2], br[3], 1)
            NS.ApplyFontToFrameTree(frame, fontPath, baseSize, fontFlags)
        end
    end

    local namedFrames = {
        _G.QuickRPForeverMainWindow,
        _G.QuickRPForeverQuickWindow,
        _G.QuickRPFlyoutAnchor,
        _G.QuickRPForeverImpExpWindow,
    }
    for _, frame in ipairs(namedFrames) do
        if frame and not handled[frame] then
            if frame.SetBackdrop then
                pcall(frame.SetBackdrop, frame, windowBackdrop)
                pcall(frame.SetBackdropColor, frame, 0.12, 0.09, 0.07, bgAlpha)
                pcall(frame.SetBackdropBorderColor, frame, 0.55, 0.42, 0.28, 1)
            end
            NS.ApplyFontToFrameTree(frame, fontPath, baseSize, fontFlags)
        end
    end

    if NS._trackedTrp3Buttons then
        for btn in pairs(NS._trackedTrp3Buttons) do
            if btn and btn.GetFontString then
                UpdateRegionFont(btn:GetFontString(), fontPath, baseSize, fontFlags)
            end
        end
    end
end

local lsm = GetLSM()
if lsm and lsm.RegisterCallback then
    lsm.RegisterCallback(NS, "LibSharedMedia_Registered", function()
        if NS.UpdateAppearance then
            NS.UpdateAppearance()
        end
    end)
end
