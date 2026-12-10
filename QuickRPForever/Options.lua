local _, NS = ...
local L = NS.L
local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
local LDBIcon = LibStub and LibStub("LibDBIcon-1.0", true)

-- =========================================================================
-- LIBDATABROKER & LIBDBICON-1.0 MINIMAP BUTTON
-- =========================================================================
local dataObj = nil
if LDB then
    dataObj = LDB:NewDataObject("QuickRPForever", {
        type = "launcher",
        text = "QuickRP Forever",
        icon = "Interface\\AddOns\\QuickRPForever\\Media\\Icons\\qrpf",
        OnClick = function(_, button)
            if (IsShiftKeyDown and IsShiftKeyDown()) or button == "MiddleButton" then
                NS.OpenSettings()
            elseif button == "RightButton" then
                NS.ToggleQuickWindow()
            else
                NS.ToggleMainWindow()
            end
        end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("QuickRP Forever", 1, 0.82, 0)
            if NS.db then
                tooltip:AddLine("Profile: " .. NS.db:GetCurrentProfile(), 0.7, 0.85, 1.0)
            end
            tooltip:AddLine(L.MINIMAP_LEFT, 0.85, 0.85, 0.85)
            tooltip:AddLine(L.MINIMAP_RIGHT, 0.85, 0.85, 0.85)
            tooltip:AddLine(L.MINIMAP_SETTINGS, 0.85, 0.85, 0.85)
            tooltip:AddLine(L.MINIMAP_DRAG, 0.85, 0.85, 0.85)
        end,
    })
end

function NS.UpdateCompartmentVisibility()
    local prof = NS.GetProfile()
    if not LDBIcon or not prof then return end
    prof.minimap = prof.minimap or { hide = false, minimapPos = 220, showInCompartment = true }
    if prof.minimap.showInCompartment == nil then
        prof.minimap.showInCompartment = true
    end
    if LDBIcon.IsButtonCompartmentAvailable and LDBIcon:IsButtonCompartmentAvailable() then
        local inComp = LDBIcon.IsButtonInCompartment and LDBIcon:IsButtonInCompartment("QuickRPForever")
        if prof.minimap.showInCompartment then
            if not inComp and LDBIcon.AddButtonToCompartment then
                LDBIcon:AddButtonToCompartment("QuickRPForever")
            end
        else
            if inComp and LDBIcon.RemoveButtonFromCompartment then
                LDBIcon:RemoveButtonFromCompartment("QuickRPForever")
            end
        end
    end
end

function NS.RegisterMinimapIcon()
    local prof = NS.GetProfile()
    if not LDBIcon or not dataObj or not prof then return end
    prof.minimap = prof.minimap or { hide = false, minimapPos = 220, showInCompartment = true }
    if not LDBIcon:IsRegistered("QuickRPForever") then
        LDBIcon:Register("QuickRPForever", dataObj, prof.minimap)
    end
    NS.UpdateCompartmentVisibility()
end

function NS.UpdateMinimapVisibility()
    local prof = NS.GetProfile()
    if not LDBIcon or not prof then return end
    prof.minimap = prof.minimap or { hide = false, minimapPos = 220, showInCompartment = true }
    LDBIcon:Refresh("QuickRPForever", prof.minimap)
    if prof.minimap.hide then
        LDBIcon:Hide("QuickRPForever")
    else
        LDBIcon:Show("QuickRPForever")
    end
    NS.UpdateCompartmentVisibility()
end

-- =========================================================================
-- OPTIONS / ADDON SETTINGS PANEL (GAME MENU -> OPTIONS -> ADDONS)
-- =========================================================================
local optionsPanel = NS.CreateThemedFrame("Frame", "QuickRPForeverOptionsPanel")
optionsPanel.name = "QuickRP Forever"
local optionsCategory = nil

local optScroll = CreateFrame("ScrollFrame", "QuickRPForeverOptionsScrollFrame", optionsPanel, "UIPanelScrollFrameTemplate")
optScroll:SetPoint("TOPLEFT", optionsPanel, "TOPLEFT", 4, -6)
optScroll:SetPoint("BOTTOMRIGHT", optionsPanel, "BOTTOMRIGHT", -28, 6)
optScroll:EnableMouseWheel(true)
if NS.Skins then NS.Skins:RegisterScrollFrame(optScroll) end

local optContent = CreateFrame("Frame", nil, optScroll)
optContent:SetSize(590, 780)
optScroll:SetScrollChild(optContent)

local optTitle = optContent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
optTitle:SetPoint("TOPLEFT", optContent, "TOPLEFT", 12, -10)
optTitle:SetText("|cffffd100QuickRP Forever|r")

local optSub = optContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
optSub:SetPoint("TOPLEFT", optTitle, "BOTTOMLEFT", 0, -4)
optSub:SetText(L.OPT_SUBTITLE)

local optIcon = optContent:CreateTexture(nil, "ARTWORK")
optIcon:SetSize(42, 42)
optIcon:SetPoint("TOPRIGHT", optContent, "TOPRIGHT", -8, -10)
optIcon:SetTexture("Interface\\AddOns\\QuickRPForever\\Media\\Icons\\qrpf")

local optOpenEditorBtn = NS.CreateTrp3Button(optContent, L.OPT_OPEN_EDITOR, true)
optOpenEditorBtn:SetSize(170, 26)
optOpenEditorBtn:SetPoint("TOPLEFT", optSub, "BOTTOMLEFT", 0, -16)
optOpenEditorBtn:SetScript("OnClick", function()
    NS.ShowMainWindow()
end)
NS.SetFrameTooltip(optOpenEditorBtn, L.OPT_OPEN_EDITOR_TITLE, L.OPT_OPEN_EDITOR_TIP)

local optOpenQuickBtn = NS.CreateTrp3Button(optContent, L.OPT_TOGGLE_QUICK, false)
optOpenQuickBtn:SetSize(180, 26)
optOpenQuickBtn:SetPoint("LEFT", optOpenEditorBtn, "RIGHT", 10, 0)
optOpenQuickBtn:SetScript("OnClick", function()
    NS.ToggleQuickWindow()
end)
NS.SetFrameTooltip(optOpenQuickBtn, L.OPT_TOGGLE_QUICK_TITLE, L.OPT_TOGGLE_QUICK_TIP)

local optImpExpBtn = NS.CreateTrp3Button(optContent, L.OPT_IMP_EXP, false)
optImpExpBtn:SetSize(180, 26)
optImpExpBtn:SetPoint("LEFT", optOpenQuickBtn, "RIGHT", 10, 0)
optImpExpBtn:SetScript("OnClick", function()
    NS.OpenImpExpWindow("EXPORT")
end)
NS.SetFrameTooltip(optImpExpBtn, L.IMP_EXP_TIP_TITLE, L.OPT_IMP_EXP_TIP)

-- Minimap & Addon Compartment Checkboxes + Action Row
local minimapCheck = CreateFrame("CheckButton", "QuickRPForeverMinimapCheck", optContent, "UICheckButtonTemplate")
minimapCheck:SetPoint("TOPLEFT", optOpenEditorBtn, "BOTTOMLEFT", 0, -14)
minimapCheck.text = minimapCheck:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
minimapCheck.text:SetPoint("LEFT", minimapCheck, "RIGHT", 6, 0)
minimapCheck.text:SetPoint("RIGHT", minimapCheck, "LEFT", 285, 0)
minimapCheck.text:SetJustifyH("LEFT")
minimapCheck.text:SetText(L.OPT_SHOW_MINIMAP)
minimapCheck:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    if not prof then return end
    prof.minimap = prof.minimap or {}
    prof.minimap.hide = not self:GetChecked()
    NS.UpdateMinimapVisibility()
end)
NS.SetFrameTooltip(minimapCheck, L.OPT_MINIMAP_TITLE, L.OPT_MINIMAP_TIP)
NS.minimapCheck = minimapCheck
if NS.Skins then NS.Skins:RegisterCheckBox(minimapCheck) end

local compartmentCheck = CreateFrame("CheckButton", "QuickRPForeverCompartmentCheck", optContent, "UICheckButtonTemplate")
compartmentCheck:SetPoint("LEFT", minimapCheck, "LEFT", 295, 0)
compartmentCheck.text = compartmentCheck:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
compartmentCheck.text:SetPoint("LEFT", compartmentCheck, "RIGHT", 6, 0)
compartmentCheck.text:SetPoint("RIGHT", optContent, "RIGHT", -12, 0)
compartmentCheck.text:SetJustifyH("LEFT")
compartmentCheck.text:SetText(L.OPT_SHOW_COMPARTMENT)
compartmentCheck:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    if not prof then return end
    prof.minimap = prof.minimap or {}
    prof.minimap.showInCompartment = self:GetChecked() and true or false
    NS.UpdateCompartmentVisibility()
end)
NS.SetFrameTooltip(compartmentCheck, L.OPT_COMPARTMENT_TITLE, L.OPT_COMPARTMENT_TIP)
NS.compartmentCheck = compartmentCheck
if NS.Skins then NS.Skins:RegisterCheckBox(compartmentCheck) end

local resetDefaultsBtn = NS.CreateTrp3Button(optContent, L.OPT_RESTORE_DEFAULTS, false, "GameFontNormalSmall")
resetDefaultsBtn:SetSize(160, 24)
resetDefaultsBtn:SetPoint("TOPLEFT", minimapCheck, "BOTTOMLEFT", 0, -6)
resetDefaultsBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    if not prof then return end
    prof.items = prof.items or {}
    for id, it in pairs(NS.DefaultData.items) do
        if not prof.items[id] then
            prof.items[id] = NS.DeepCopy(it)
        end
    end
    if NS.RefreshMainWindow then NS.RefreshMainWindow() end
    if NS.RefreshQuickWindow then NS.RefreshQuickWindow() end
    print(L.MSG_DEFAULTS_RESTORED)
end)
NS.SetFrameTooltip(resetDefaultsBtn, L.OPT_RESTORE_TITLE, L.OPT_RESTORE_TIP)

local importExampleBtn = NS.CreateTrp3Button(optContent, L.OPT_IMPORT_EXAMPLE, false, "GameFontNormalSmall")
importExampleBtn:SetSize(145, 24)
importExampleBtn:SetPoint("LEFT", resetDefaultsBtn, "RIGHT", 6, 0)
importExampleBtn:SetScript("OnClick", function()
    NS.ImportExamplePack()
end)
NS.SetFrameTooltip(importExampleBtn, L.OPT_IMPORT_EXAMPLE_TITLE, L.OPT_IMPORT_EXAMPLE_TIP)

local optTourBtn = NS.CreateTrp3Button(optContent, L.TOUR_BTN_TITLE, false, "GameFontNormalSmall")
optTourBtn:SetSize(100, 24)
optTourBtn:SetPoint("LEFT", importExampleBtn, "RIGHT", 6, 0)
NS.SetFrameTooltip(optTourBtn, L.TOUR_BTN_TITLE, L.TOUR_BTN_TIP)
optTourBtn:SetScript("OnClick", function()
    if not (InCombatLockdown and InCombatLockdown()) and HideUIPanel then
        if SettingsPanel and SettingsPanel:IsShown() then
            pcall(HideUIPanel, SettingsPanel)
        end
        if GameMenuFrame and GameMenuFrame:IsShown() then
            pcall(HideUIPanel, GameMenuFrame)
        end
    end
    if NS.StartTour then NS.StartTour() end
end)

-- -------------------------------------------------------------------------
-- RP CHARACTER PROFILES SECTION (AceDB-3.0)
-- -------------------------------------------------------------------------
local profHeader = optContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
profHeader:SetPoint("TOPLEFT", resetDefaultsBtn, "BOTTOMLEFT", 0, -14)
profHeader:SetText("|cffffd100RP Character Profiles (AceDB-3.0)|r")

local switchProfileBtn = NS.CreateTrp3Button(optContent, "Active: Default", false, "GameFontNormalSmall")
switchProfileBtn:SetSize(210, 24)
switchProfileBtn:SetPoint("TOPLEFT", profHeader, "BOTTOMLEFT", 0, -8)
switchProfileBtn:SetScript("OnClick", function(self)
    NS.OpenProfileMenu(self, "SWITCH")
end)
NS.SetFrameTooltip(switchProfileBtn, "Switch Profile", "Each character automatically gets its own profile.\nClick to switch to another character or custom RP profile.")

local copyProfileBtn = NS.CreateTrp3Button(optContent, "Copy From...", false, "GameFontNormalSmall")
copyProfileBtn:SetSize(120, 24)
copyProfileBtn:SetPoint("LEFT", switchProfileBtn, "RIGHT", 8, 0)
copyProfileBtn:SetScript("OnClick", function(self)
    NS.OpenProfileMenu(self, "COPY")
end)
NS.SetFrameTooltip(copyProfileBtn, "Copy Profile", "Copy folders and phrases from another profile into the active profile.")

local resetProfileBtn = NS.CreateTrp3Button(optContent, "Reset Profile", false, "GameFontNormalSmall")
resetProfileBtn:SetSize(110, 24)
resetProfileBtn:SetPoint("LEFT", copyProfileBtn, "RIGHT", 8, 0)
resetProfileBtn:SetScript("OnClick", function()
    if NS.db then
        NS.db:ResetProfile()
    end
end)
NS.SetFrameTooltip(resetProfileBtn, "Reset Profile", "Resets the active profile back to default RP content.")

local newProfileBox = NS.CreateThemedFrame("EditBox", nil, optContent, "InputBoxTemplate")
newProfileBox:SetSize(195, 22)
newProfileBox:SetPoint("TOPLEFT", switchProfileBtn, "BOTTOMLEFT", 5, -8)
newProfileBox:SetAutoFocus(false)
newProfileBox:SetFontObject("ChatFontNormal")
newProfileBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
NS.SetFrameTooltip(newProfileBox, "New RP Profile Name", "Enter a custom profile name (e.g. 'Valen - Tavern') and click Create / Switch.")
if NS.Skins then NS.Skins:RegisterEditBox(newProfileBox) end

local createProfileBtn = NS.CreateTrp3Button(optContent, "Create / Switch Profile", true, "GameFontNormalSmall")
createProfileBtn:SetSize(165, 24)
createProfileBtn:SetPoint("LEFT", newProfileBox, "RIGHT", 8, 0)
createProfileBtn:SetScript("OnClick", function()
    local name = strtrim(newProfileBox:GetText() or "")
    if name ~= "" and NS.db then
        NS.db:SetProfile(name)
        newProfileBox:SetText("")
        newProfileBox:ClearFocus()
    end
end)
newProfileBox:SetScript("OnEnterPressed", function()
    local fn = createProfileBtn:GetScript("OnClick")
    if fn then fn(createProfileBtn) end
end)

-- -------------------------------------------------------------------------
-- DISPLAY / TRIGGER UI SECTION
-- -------------------------------------------------------------------------
local displayHeader = optContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
displayHeader:SetPoint("TOPLEFT", newProfileBox, "BOTTOMLEFT", -5, -14)
displayHeader:SetText(L.OPT_DISPLAY_HEADER)

local function GetDisplayModeLabel(mode)
    if mode == "FLYOUT" then
        return L.OPT_DISPLAY_FLYOUT
    elseif mode == "OPIE" then
        return L.OPT_DISPLAY_OPIE
    end
    return L.OPT_DISPLAY_WINDOW
end

local displayModeBtn = NS.CreateTrp3Button(optContent, L.OPT_DISPLAY_WINDOW, false, "GameFontNormalSmall")
displayModeBtn:SetSize(210, 24)
displayModeBtn:SetPoint("TOPLEFT", displayHeader, "BOTTOMLEFT", 0, -8)
displayModeBtn:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    local curMode = (prof and prof.displayMode) or "WINDOW"
    local opieAvailable = NS.IsOPieAvailable and NS.IsOPieAvailable()
    local items = {
        { value = "WINDOW", label = L.OPT_DISPLAY_WINDOW },
        { value = "FLYOUT", label = L.OPT_DISPLAY_FLYOUT },
        {
            value = "OPIE",
            label = opieAvailable and L.OPT_DISPLAY_OPIE or (L.OPT_DISPLAY_OPIE .. " " .. L.OPT_DISPLAY_OPIE_MISSING),
            disabled = not opieAvailable,
        },
    }
    NS.OpenDropdownMenu(self, items, curMode, function(selected)
        local p = NS.GetProfile()
        if not p then return end
        p.displayMode = selected
        NS.RefreshProfileUI()
        if NS.ApplyDisplayMode then
            NS.ApplyDisplayMode()
        end
    end)
end)
NS.SetFrameTooltip(displayModeBtn, L.OPT_DISPLAY_MODE_TITLE, L.OPT_DISPLAY_MODE_TIP)

local flyoutDirBtn = NS.CreateTrp3Button(optContent, L.OPT_FLYOUT_VERTICAL, false, "GameFontNormalSmall")
flyoutDirBtn:SetSize(165, 24)
flyoutDirBtn:SetPoint("LEFT", displayModeBtn, "RIGHT", 8, 0)
flyoutDirBtn:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    local curDir = (prof and prof.flyoutDirection) or "VERTICAL"
    local items = {
        { value = "VERTICAL", label = L.OPT_FLYOUT_VERTICAL },
        { value = "HORIZONTAL", label = L.OPT_FLYOUT_HORIZONTAL },
    }
    NS.OpenDropdownMenu(self, items, curDir, function(selected)
        local p = NS.GetProfile()
        if not p then return end
        p.flyoutDirection = selected
        NS.RefreshProfileUI()
        if NS.DisplayFlyout then
            NS.DisplayFlyout:Refresh()
        end
    end)
end)
NS.SetFrameTooltip(flyoutDirBtn, L.OPT_FLYOUT_DIR_TITLE, L.OPT_FLYOUT_DIR_TIP)

local flyoutAutoCheck = CreateFrame("CheckButton", "QuickRPForeverFlyoutAutoCheck", optContent, "UICheckButtonTemplate")
flyoutAutoCheck:SetPoint("TOPLEFT", displayModeBtn, "BOTTOMLEFT", 0, -8)
flyoutAutoCheck.text = flyoutAutoCheck:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
flyoutAutoCheck.text:SetPoint("LEFT", flyoutAutoCheck, "RIGHT", 6, 0)
flyoutAutoCheck.text:SetText(L.OPT_FLYOUT_AUTOCOLLAPSE)
flyoutAutoCheck:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    if not prof then return end
    prof.flyoutAutoCollapse = self:GetChecked() and true or false
end)
NS.SetFrameTooltip(flyoutAutoCheck, L.OPT_FLYOUT_AUTO_TITLE, L.OPT_FLYOUT_AUTO_TIP)

local oocWarnCheck = CreateFrame("CheckButton", "QuickRPForeverOOCWarnCheck", optContent, "UICheckButtonTemplate")
oocWarnCheck:SetPoint("TOPLEFT", flyoutAutoCheck, "BOTTOMLEFT", 0, -4)
oocWarnCheck.text = oocWarnCheck:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
oocWarnCheck.text:SetPoint("LEFT", oocWarnCheck, "RIGHT", 6, 0)
oocWarnCheck.text:SetPoint("RIGHT", oocWarnCheck, "LEFT", 285, 0)
oocWarnCheck.text:SetJustifyH("LEFT")
oocWarnCheck.text:SetText(L.OPT_WARN_OOC)
oocWarnCheck:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    if not prof then return end
    prof.warnOOC = self:GetChecked() and true or false
end)
NS.SetFrameTooltip(oocWarnCheck, L.OPT_WARN_OOC_TITLE, L.OPT_WARN_OOC_TIP)

local throttleCheck = CreateFrame("CheckButton", "QuickRPForeverThrottleCheck", optContent, "UICheckButtonTemplate")
throttleCheck:SetPoint("LEFT", oocWarnCheck, "LEFT", 295, 0)
throttleCheck.text = throttleCheck:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
throttleCheck.text:SetPoint("LEFT", throttleCheck, "RIGHT", 6, 0)
throttleCheck.text:SetPoint("RIGHT", optContent, "RIGHT", -12, 0)
throttleCheck.text:SetJustifyH("LEFT")
throttleCheck.text:SetText(L.OPT_CHAT_THROTTLE)
throttleCheck:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    if not prof then return end
    prof.chatThrottle = self:GetChecked() and true or false
end)
NS.SetFrameTooltip(throttleCheck, L.OPT_CHAT_THROTTLE_TITLE, L.OPT_CHAT_THROTTLE_TIP)
if NS.Skins then
    NS.Skins:RegisterCheckBox(flyoutAutoCheck)
    NS.Skins:RegisterCheckBox(oocWarnCheck)
    NS.Skins:RegisterCheckBox(throttleCheck)
end

-- -------------------------------------------------------------------------
-- APPEARANCE / STYLING SECTION (LibSharedMedia-3.0)
-- -------------------------------------------------------------------------
local appearanceHeader = optContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
appearanceHeader:SetPoint("TOPLEFT", oocWarnCheck, "BOTTOMLEFT", 0, -10)
appearanceHeader:SetText(L.OPT_APPEARANCE_HEADER)

local skinningCheck = CreateFrame("CheckButton", "QuickRPForeverSkinningCheck", optContent, "UICheckButtonTemplate")
skinningCheck:SetPoint("TOPLEFT", appearanceHeader, "BOTTOMLEFT", 0, -6)
skinningCheck.text = skinningCheck:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
skinningCheck.text:SetPoint("LEFT", skinningCheck, "RIGHT", 6, 0)
skinningCheck.text:SetText(L.OPT_SKINNING_ENABLED)
skinningCheck:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    if not prof then return end
    prof.skinningEnabled = self:GetChecked() and true or false
    if NS.UpdateAppearance then NS.UpdateAppearance() end
    if NS.RefreshMainWindow then NS.RefreshMainWindow() end
    if NS.RefreshFloatingWindow then NS.RefreshFloatingWindow() end
    if NS.DisplayFlyout and NS.DisplayFlyout.Refresh then NS.DisplayFlyout:Refresh() end
end)
NS.SetFrameTooltip(skinningCheck, L.OPT_SKINNING_TITLE, L.OPT_SKINNING_TIP)
if NS.Skins then NS.Skins:RegisterCheckBox(skinningCheck) end

local function GetFontFlagLabel(flags)
    if flags == "OUTLINE" then
        return L.OPT_FLAG_OUTLINE
    elseif flags == "THICKOUTLINE" then
        return L.OPT_FLAG_THICK
    elseif flags == "MONOCHROME, OUTLINE" then
        return L.OPT_FLAG_MONO
    end
    return L.OPT_FLAG_NONE
end

local function CreateOptionsSlider(parent, width, minVal, maxVal, stepVal)
    local slider = NS.CreateThemedFrame("Slider", nil, parent)
    slider:SetSize(width, 16)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(stepVal)
    if slider.SetObeyStepOnDrag then
        slider:SetObeyStepOnDrag(true)
    end
    slider:SetBackdrop({
        bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
        edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
        tile = true,
        tileSize = 8,
        edgeSize = 8,
        insets = { left = 3, right = 3, top = 6, bottom = 6 },
    })
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    slider.label = slider:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    slider.label:SetPoint("BOTTOM", slider, "TOP", 0, 2)
    if NS.Skins then NS.Skins:RegisterSlider(slider) end
    return slider
end

local fontSelectBtn = NS.CreateTrp3Button(optContent, "Friz Quadrata TT", false, "GameFontNormalSmall")
fontSelectBtn:SetSize(185, 22)
fontSelectBtn:SetPoint("TOPLEFT", skinningCheck, "BOTTOMLEFT", 0, -8)
fontSelectBtn:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    local curFont = (prof and prof.fontName) or "Friz Quadrata TT"
    local items = {}
    for _, name in ipairs(NS.GetLSMList("font")) do
        table.insert(items, { value = name, label = name })
    end
    NS.OpenDropdownMenu(self, items, curFont, function(selected)
        local p = NS.GetProfile()
        if not p then return end
        p.fontName = selected
        NS.RefreshProfileUI()
        if NS.UpdateAppearance then NS.UpdateAppearance() end
        if NS.RefreshFloatingWindow and NS.IsFloatingWindowShown and NS.IsFloatingWindowShown() then NS.RefreshFloatingWindow() end
    end)
end)
NS.SetFrameTooltip(fontSelectBtn, L.OPT_FONT_TITLE, L.OPT_FONT_TIP)

local fontFlagsBtn = NS.CreateTrp3Button(optContent, L.OPT_FLAG_NONE, false, "GameFontNormalSmall")
fontFlagsBtn:SetSize(140, 22)
fontFlagsBtn:SetPoint("LEFT", fontSelectBtn, "RIGHT", 8, 0)
fontFlagsBtn:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    local curFlags = (prof and prof.fontFlags) or ""
    local items = {
        { value = "", label = L.OPT_FLAG_NONE },
        { value = "OUTLINE", label = L.OPT_FLAG_OUTLINE },
        { value = "THICKOUTLINE", label = L.OPT_FLAG_THICK },
        { value = "MONOCHROME, OUTLINE", label = L.OPT_FLAG_MONO },
    }
    NS.OpenDropdownMenu(self, items, curFlags, function(selected)
        local p = NS.GetProfile()
        if not p then return end
        p.fontFlags = selected
        NS.RefreshProfileUI()
        if NS.UpdateAppearance then NS.UpdateAppearance() end
        if NS.RefreshFloatingWindow and NS.IsFloatingWindowShown and NS.IsFloatingWindowShown() then NS.RefreshFloatingWindow() end
    end)
end)
NS.SetFrameTooltip(fontFlagsBtn, L.OPT_FONT_FLAGS_TITLE, L.OPT_FONT_FLAGS_TIP)

local fontSizeSlider = CreateOptionsSlider(optContent, 150, 8, 24, 1)
fontSizeSlider:SetPoint("LEFT", fontFlagsBtn, "RIGHT", 14, -2)
fontSizeSlider:SetScript("OnValueChanged", function(self, value)
    local rounded = math.floor(value + 0.5)
    self.label:SetText(string.format(L.OPT_FONT_SIZE_FMT, rounded))
    if self._updating then return end
    local prof = NS.GetProfile()
    if prof then
        prof.fontSize = rounded
        if NS.UpdateAppearance then NS.UpdateAppearance() end
        if NS.RefreshFloatingWindow and NS.IsFloatingWindowShown and NS.IsFloatingWindowShown() then NS.RefreshFloatingWindow() end
    end
end)

local bgSelectBtn = NS.CreateTrp3Button(optContent, "Blizzard Dialog Background Dark", false, "GameFontNormalSmall")
bgSelectBtn:SetSize(185, 22)
bgSelectBtn:SetPoint("TOPLEFT", fontSelectBtn, "BOTTOMLEFT", 0, -12)
bgSelectBtn:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    local curBg = (prof and prof.backgroundTexture) or "Blizzard Dialog Background Dark"
    local items = {}
    for _, name in ipairs(NS.GetLSMList("background")) do
        table.insert(items, { value = name, label = name })
    end
    NS.OpenDropdownMenu(self, items, curBg, function(selected)
        local p = NS.GetProfile()
        if not p then return end
        p.backgroundTexture = selected
        NS.RefreshProfileUI()
        if NS.UpdateAppearance then NS.UpdateAppearance() end
    end)
end)
NS.SetFrameTooltip(bgSelectBtn, L.OPT_BG_TITLE, L.OPT_BG_TIP)

local borderSelectBtn = NS.CreateTrp3Button(optContent, "Blizzard Dialog", false, "GameFontNormalSmall")
borderSelectBtn:SetSize(140, 22)
borderSelectBtn:SetPoint("LEFT", bgSelectBtn, "RIGHT", 8, 0)
borderSelectBtn:SetScript("OnClick", function(self)
    local prof = NS.GetProfile()
    local curBorder = (prof and prof.borderTexture) or "Blizzard Dialog"
    local items = {}
    for _, name in ipairs(NS.GetLSMList("border")) do
        table.insert(items, { value = name, label = name })
    end
    NS.OpenDropdownMenu(self, items, curBorder, function(selected)
        local p = NS.GetProfile()
        if not p then return end
        p.borderTexture = selected
        NS.RefreshProfileUI()
        if NS.UpdateAppearance then NS.UpdateAppearance() end
    end)
end)
NS.SetFrameTooltip(borderSelectBtn, L.OPT_BORDER_TITLE, L.OPT_BORDER_TIP)

local bgAlphaSlider = CreateOptionsSlider(optContent, 150, 20, 100, 5)
bgAlphaSlider:SetPoint("LEFT", borderSelectBtn, "RIGHT", 14, -2)
bgAlphaSlider:SetScript("OnValueChanged", function(self, value)
    local pct = math.floor(value / 5 + 0.5) * 5
    self.label:SetText(string.format(L.OPT_BG_ALPHA_FMT, pct))
    if self._updating then return end
    local prof = NS.GetProfile()
    if prof then
        prof.backgroundAlpha = pct / 100
        if NS.UpdateAppearance then NS.UpdateAppearance() end
    end
end)

-- -------------------------------------------------------------------------
-- GUILD RP & AUTOMATIONS SECTION
-- -------------------------------------------------------------------------
local guildHeader = optContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
guildHeader:SetPoint("TOPLEFT", bgSelectBtn, "BOTTOMLEFT", 0, -14)
guildHeader:SetText(L.OPT_GUILD_HEADER)

local function CreateGuildCheck(name, labelText, titleText, tipText, fieldKey)
    local cb = CreateFrame("CheckButton", name, optContent, "UICheckButtonTemplate")
    cb.text = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    cb.text:SetPoint("LEFT", cb, "RIGHT", 6, 0)
    cb.text:SetJustifyH("LEFT")
    cb.text:SetText(labelText)
    cb:SetScript("OnClick", function(self)
        local ga = NS.GetGuildAutoSettings and NS.GetGuildAutoSettings()
        if not ga then return end
        ga[fieldKey] = self:GetChecked() and true or false
    end)
    NS.SetFrameTooltip(cb, titleText, tipText)
    if NS.Skins then NS.Skins:RegisterCheckBox(cb) end
    return cb
end

local guildMasterCheck = CreateGuildCheck(
    "QuickRPForeverGuildMasterCheck",
    L.OPT_GUILD_MASTER,
    L.OPT_GUILD_MASTER_TITLE,
    L.OPT_GUILD_MASTER_TIP,
    "enabled"
)
guildMasterCheck:SetPoint("TOPLEFT", guildHeader, "BOTTOMLEFT", 0, -6)
guildMasterCheck.text:SetPoint("RIGHT", guildMasterCheck, "LEFT", 235, 0)

local guildGroupsBtn = NS.CreateTrp3Button(optContent, L.OPT_GUILD_GROUPS_BTN, false, "GameFontNormalSmall")
guildGroupsBtn:SetSize(170, 22)
guildGroupsBtn:SetPoint("LEFT", guildMasterCheck, "LEFT", 242, 0)
guildGroupsBtn:SetScript("OnClick", function()
    if NS.CreateGuildAutoGroups then
        NS.CreateGuildAutoGroups()
    end
end)
NS.SetFrameTooltip(guildGroupsBtn, L.OPT_GUILD_GROUPS_TITLE, L.OPT_GUILD_GROUPS_TIP)

local guildPreviewBtn = NS.CreateTrp3Button(optContent, L.OPT_GUILD_PREVIEW_BTN, false, "GameFontNormalSmall")
guildPreviewBtn:SetSize(115, 22)
guildPreviewBtn:SetPoint("LEFT", guildGroupsBtn, "RIGHT", 6, 0)
guildPreviewBtn:SetScript("OnClick", function()
    if NS.PreviewGuildAutomation then
        NS.PreviewGuildAutomation()
    end
end)
NS.SetFrameTooltip(guildPreviewBtn, L.OPT_GUILD_PREVIEW_TITLE, L.OPT_GUILD_PREVIEW_TIP)

local guildJoinCheck = CreateGuildCheck(
    "QuickRPForeverGuildJoinCheck",
    L.OPT_GUILD_ON_JOIN,
    L.OPT_GUILD_ON_JOIN_TITLE,
    L.OPT_GUILD_ON_JOIN_TIP,
    "onJoin"
)
guildJoinCheck:SetPoint("TOPLEFT", guildMasterCheck, "BOTTOMLEFT", 0, -4)
guildJoinCheck.text:SetPoint("RIGHT", guildJoinCheck, "LEFT", 285, 0)

local guildLogonCheck = CreateGuildCheck(
    "QuickRPForeverGuildLogonCheck",
    L.OPT_GUILD_ON_LOGON,
    L.OPT_GUILD_ON_LOGON_TITLE,
    L.OPT_GUILD_ON_LOGON_TIP,
    "onLogon"
)
guildLogonCheck:SetPoint("LEFT", guildJoinCheck, "LEFT", 295, 0)
guildLogonCheck.text:SetPoint("RIGHT", optContent, "RIGHT", -12, 0)

local guildLevelCheck = CreateGuildCheck(
    "QuickRPForeverGuildLevelCheck",
    L.OPT_GUILD_ON_LEVEL,
    L.OPT_GUILD_ON_LEVEL_TITLE,
    L.OPT_GUILD_ON_LEVEL_TIP,
    "onLevelUp"
)
guildLevelCheck:SetPoint("TOPLEFT", guildJoinCheck, "BOTTOMLEFT", 0, -4)
guildLevelCheck.text:SetPoint("RIGHT", guildLevelCheck, "LEFT", 285, 0)

local guildKeywordCheck = CreateGuildCheck(
    "QuickRPForeverGuildKeywordCheck",
    L.OPT_GUILD_ON_KEYWORD,
    L.OPT_GUILD_ON_KEYWORD_TITLE,
    L.OPT_GUILD_ON_KEYWORD_TIP,
    "onKeywords"
)
guildKeywordCheck:SetPoint("LEFT", guildLevelCheck, "LEFT", 295, 0)
guildKeywordCheck.text:SetPoint("RIGHT", optContent, "RIGHT", -12, 0)

local guildTodCheck = CreateGuildCheck(
    "QuickRPForeverGuildTodCheck",
    L.OPT_GUILD_USE_TOD,
    L.OPT_GUILD_USE_TOD_TITLE,
    L.OPT_GUILD_USE_TOD_TIP,
    "useTimeOfDay"
)
guildTodCheck:SetPoint("TOPLEFT", guildLevelCheck, "BOTTOMLEFT", 0, -4)
guildTodCheck.text:SetPoint("RIGHT", guildTodCheck, "LEFT", 285, 0)

local guildPClassCheck = CreateGuildCheck(
    "QuickRPForeverGuildPClassCheck",
    L.OPT_GUILD_USE_PCLASS,
    L.OPT_GUILD_USE_PCLASS_TITLE,
    L.OPT_GUILD_USE_PCLASS_TIP,
    "usePlayerClass"
)
guildPClassCheck:SetPoint("LEFT", guildTodCheck, "LEFT", 295, 0)
guildPClassCheck.text:SetPoint("RIGHT", optContent, "RIGHT", -12, 0)

local guildTClassCheck = CreateGuildCheck(
    "QuickRPForeverGuildTClassCheck",
    L.OPT_GUILD_USE_TCLASS,
    L.OPT_GUILD_USE_TCLASS_TITLE,
    L.OPT_GUILD_USE_TCLASS_TIP,
    "useTargetClass"
)
guildTClassCheck:SetPoint("TOPLEFT", guildTodCheck, "BOTTOMLEFT", 0, -4)
guildTClassCheck.text:SetPoint("RIGHT", guildTClassCheck, "LEFT", 285, 0)

local guildCombatCheck = CreateGuildCheck(
    "QuickRPForeverGuildCombatCheck",
    L.OPT_GUILD_SUPPRESS_COMBAT,
    L.OPT_GUILD_SUPPRESS_COMBAT_TITLE,
    L.OPT_GUILD_SUPPRESS_COMBAT_TIP,
    "suppressCombat"
)
guildCombatCheck:SetPoint("LEFT", guildTClassCheck, "LEFT", 295, 0)
guildCombatCheck.text:SetPoint("RIGHT", optContent, "RIGHT", -12, 0)

local guildKeywordsLabel = optContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
guildKeywordsLabel:SetPoint("TOPLEFT", guildTClassCheck, "BOTTOMLEFT", 4, -8)
guildKeywordsLabel:SetText(L.OPT_GUILD_KEYWORDS_LABEL)

local guildKeywordsBox = NS.CreateThemedFrame("EditBox", nil, optContent, "InputBoxTemplate")
guildKeywordsBox:SetSize(385, 22)
guildKeywordsBox:SetPoint("TOPLEFT", guildKeywordsLabel, "BOTTOMLEFT", 2, -4)
guildKeywordsBox:SetAutoFocus(false)
guildKeywordsBox:SetFontObject("ChatFontNormal")
local function SaveKeywordsBox(self)
    local ga = NS.GetGuildAutoSettings and NS.GetGuildAutoSettings()
    if ga then
        local txt = strtrim(self:GetText() or "")
        if txt ~= "" then
            ga.keywords = txt
        end
    end
end
guildKeywordsBox:SetScript("OnEnterPressed", function(self)
    SaveKeywordsBox(self)
    self:ClearFocus()
end)
guildKeywordsBox:SetScript("OnEditFocusLost", SaveKeywordsBox)
guildKeywordsBox:SetScript("OnEscapePressed", function(self)
    local ga = NS.GetGuildAutoSettings and NS.GetGuildAutoSettings()
    if ga then
        self:SetText(ga.keywords or "")
    end
    self:ClearFocus()
end)
NS.SetFrameTooltip(guildKeywordsBox, L.OPT_GUILD_KEYWORDS_TITLE, L.OPT_GUILD_KEYWORDS_TIP)
if NS.Skins then NS.Skins:RegisterEditBox(guildKeywordsBox) end

local guildResetKwBtn = NS.CreateTrp3Button(optContent, L.OPT_GUILD_RESET_KW, false, "GameFontNormalSmall")
guildResetKwBtn:SetSize(120, 22)
guildResetKwBtn:SetPoint("LEFT", guildKeywordsBox, "RIGHT", 8, 0)
guildResetKwBtn:SetScript("OnClick", function()
    local ga = NS.GetGuildAutoSettings and NS.GetGuildAutoSettings()
    if ga and NS.GuildAutoDefaults then
        ga.keywords = NS.GuildAutoDefaults.keywords
        guildKeywordsBox:SetText(ga.keywords)
        guildKeywordsBox:ClearFocus()
    end
end)
NS.SetFrameTooltip(guildResetKwBtn, L.OPT_GUILD_RESET_KW, L.OPT_GUILD_KEYWORDS_TIP)

local guildDelaySlider = CreateOptionsSlider(optContent, 160, 1, 8, 1)
guildDelaySlider:SetPoint("TOPLEFT", guildKeywordsBox, "BOTTOMLEFT", -2, -18)
guildDelaySlider:SetScript("OnValueChanged", function(self, value)
    local rounded = math.floor(value + 0.5)
    self.label:SetText(string.format(L.OPT_GUILD_DELAY_FMT, rounded))
    if self._updating then return end
    local ga = NS.GetGuildAutoSettings and NS.GetGuildAutoSettings()
    if ga then
        ga.delaySec = rounded
    end
end)

local guildCooldownSlider = CreateOptionsSlider(optContent, 160, 5, 120, 5)
guildCooldownSlider:SetPoint("LEFT", guildDelaySlider, "RIGHT", 18, 0)
guildCooldownSlider:SetScript("OnValueChanged", function(self, value)
    local mins = math.floor(value / 5 + 0.5) * 5
    self.label:SetText(string.format(L.OPT_GUILD_COOLDOWN_FMT, mins))
    if self._updating then return end
    local ga = NS.GetGuildAutoSettings and NS.GetGuildAutoSettings()
    if ga then
        ga.playerCooldownMin = mins
    end
end)

local guildChanceSlider = CreateOptionsSlider(optContent, 160, 10, 100, 5)
guildChanceSlider:SetPoint("LEFT", guildCooldownSlider, "RIGHT", 18, 0)
guildChanceSlider:SetScript("OnValueChanged", function(self, value)
    local pct = math.floor(value / 5 + 0.5) * 5
    self.label:SetText(string.format(L.OPT_GUILD_CHANCE_FMT, pct))
    if self._updating then return end
    local ga = NS.GetGuildAutoSettings and NS.GetGuildAutoSettings()
    if ga then
        ga.replyChance = pct
    end
end)

local LayoutOptionsContent

function NS.RefreshProfileUI()
    if NS.db then
        switchProfileBtn:SetText("Active: " .. NS.db:GetCurrentProfile())
    end
    local prof = NS.GetProfile()
    if minimapCheck and prof then
        minimapCheck:SetChecked(not (prof.minimap and prof.minimap.hide))
    end
    if compartmentCheck and prof then
        compartmentCheck:SetChecked(not prof.minimap or prof.minimap.showInCompartment ~= false)
    end
    if skinningCheck and prof then
        skinningCheck:SetChecked(prof.skinningEnabled ~= false)
    end
    if prof then
        local mode = prof.displayMode or "WINDOW"
        if mode == "OPIE" and not (NS.IsOPieAvailable and NS.IsOPieAvailable()) then
            displayModeBtn:SetText(L.OPT_DISPLAY_OPIE .. " " .. L.OPT_DISPLAY_OPIE_MISSING)
        else
            displayModeBtn:SetText(GetDisplayModeLabel(mode))
        end
        local dir = prof.flyoutDirection or "VERTICAL"
        flyoutDirBtn:SetText(dir == "HORIZONTAL" and L.OPT_FLYOUT_HORIZONTAL or L.OPT_FLYOUT_VERTICAL)
        flyoutAutoCheck:SetChecked(prof.flyoutAutoCollapse ~= false)
        oocWarnCheck:SetChecked(prof.warnOOC ~= false)
        throttleCheck:SetChecked(prof.chatThrottle ~= false)

        fontSelectBtn:SetText(prof.fontName or "Friz Quadrata TT")
        fontFlagsBtn:SetText(GetFontFlagLabel(prof.fontFlags or ""))
        fontSizeSlider._updating = true
        fontSizeSlider:SetValue(prof.fontSize or 12)
        fontSizeSlider._updating = false
        fontSizeSlider.label:SetText(string.format(L.OPT_FONT_SIZE_FMT, math.floor((prof.fontSize or 12) + 0.5)))

        bgSelectBtn:SetText(prof.backgroundTexture or "Blizzard Dialog Background Dark")
        borderSelectBtn:SetText(prof.borderTexture or "Blizzard Dialog")
        local alphaPct = math.floor(((prof.backgroundAlpha or 0.96) * 100) + 0.5)
        bgAlphaSlider._updating = true
        bgAlphaSlider:SetValue(alphaPct)
        bgAlphaSlider._updating = false
        bgAlphaSlider.label:SetText(string.format(L.OPT_BG_ALPHA_FMT, alphaPct))

        local ga = NS.GetGuildAutoSettings and NS.GetGuildAutoSettings()
        if ga then
            guildMasterCheck:SetChecked(ga.enabled == true)
            guildJoinCheck:SetChecked(ga.onJoin ~= false)
            guildLogonCheck:SetChecked(ga.onLogon ~= false)
            guildLevelCheck:SetChecked(ga.onLevelUp ~= false)
            guildKeywordCheck:SetChecked(ga.onKeywords ~= false)
            guildTodCheck:SetChecked(ga.useTimeOfDay ~= false)
            guildPClassCheck:SetChecked(ga.usePlayerClass ~= false)
            guildTClassCheck:SetChecked(ga.useTargetClass ~= false)
            guildCombatCheck:SetChecked(ga.suppressCombat ~= false)
            if not guildKeywordsBox:HasFocus() then
                guildKeywordsBox:SetText(ga.keywords or "")
            end

            local dSec = math.floor((tonumber(ga.delaySec) or 3) + 0.5)
            guildDelaySlider._updating = true
            guildDelaySlider:SetValue(dSec)
            guildDelaySlider._updating = false
            guildDelaySlider.label:SetText(string.format(L.OPT_GUILD_DELAY_FMT, dSec))

            local cdMin = math.floor(((tonumber(ga.playerCooldownMin) or 30) / 5) + 0.5) * 5
            guildCooldownSlider._updating = true
            guildCooldownSlider:SetValue(cdMin)
            guildCooldownSlider._updating = false
            guildCooldownSlider.label:SetText(string.format(L.OPT_GUILD_COOLDOWN_FMT, cdMin))

            local chPct = math.floor(((tonumber(ga.replyChance) or 100) / 5) + 0.5) * 5
            guildChanceSlider._updating = true
            guildChanceSlider:SetValue(chPct)
            guildChanceSlider._updating = false
            guildChanceSlider.label:SetText(string.format(L.OPT_GUILD_CHANCE_FMT, chPct))
        end
    end
    if LayoutOptionsContent then
        LayoutOptionsContent()
    end
end

local divider = optContent:CreateTexture(nil, "ARTWORK")
divider:SetHeight(1)
divider:SetPoint("TOPLEFT", guildDelaySlider, "BOTTOMLEFT", 0, -14)
divider:SetPoint("RIGHT", optContent, "RIGHT", -12, 0)
divider:SetColorTexture(0.40, 0.30, 0.20, 0.6)

local guideHeader = optContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
guideHeader:SetPoint("TOPLEFT", divider, "BOTTOMLEFT", 0, -14)
guideHeader:SetText(L.OPT_GUIDE_HEADER)

local guideBody = optContent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
guideBody:SetPoint("TOPLEFT", guideHeader, "BOTTOMLEFT", 0, -6)
guideBody:SetWidth(540)
guideBody:SetJustifyH("LEFT")
guideBody:SetWordWrap(true)
guideBody:SetText(L.OPT_GUIDE_BODY)

local function MeasureOptionBtnWidth(btn, minW)
    local fs = btn and btn.GetFontString and btn:GetFontString()
    local w = fs and fs:GetStringWidth() or 0
    return math.max(minW or 76, math.ceil(w + 16))
end

LayoutOptionsContent = function()
    local scrollW = optScroll and optScroll:GetWidth() or 0
    local contentW = math.max(555, math.floor(scrollW))
    optContent:SetWidth(contentW)
    local availW = contentW - 18

    local wEd = MeasureOptionBtnWidth(optOpenEditorBtn, 145)
    local wQk = MeasureOptionBtnWidth(optOpenQuickBtn, 155)
    local wIe = MeasureOptionBtnWidth(optImpExpBtn, 145)
    if (wEd + wQk + wIe + 20) > availW then
        local scale = (availW - 20) / (wEd + wQk + wIe)
        wEd = math.max(110, math.floor(wEd * scale))
        wQk = math.max(110, math.floor(wQk * scale))
        wIe = math.max(110, math.floor(wIe * scale))
    end
    optOpenEditorBtn:SetWidth(wEd)
    optOpenQuickBtn:SetWidth(wQk)
    optImpExpBtn:SetWidth(wIe)

    local wRes = MeasureOptionBtnWidth(resetDefaultsBtn, 120)
    local wEx = MeasureOptionBtnWidth(importExampleBtn, 115)
    local wTour = MeasureOptionBtnWidth(optTourBtn, 76)
    if (wRes + wEx + wTour + 12) > availW then
        local scale = (availW - 12) / (wRes + wEx + wTour)
        wRes = math.max(96, math.floor(wRes * scale))
        wEx = math.max(96, math.floor(wEx * scale))
        wTour = math.max(68, math.floor(wTour * scale))
    end

    resetDefaultsBtn:SetWidth(wRes)
    importExampleBtn:SetWidth(wEx)
    optTourBtn:SetWidth(wTour)
    resetDefaultsBtn:ClearAllPoints()
    profHeader:ClearAllPoints()
    resetDefaultsBtn:SetPoint("TOPLEFT", minimapCheck, "BOTTOMLEFT", 0, -6)
    profHeader:SetPoint("TOPLEFT", resetDefaultsBtn, "BOTTOMLEFT", 0, -14)

    local wGGrp = MeasureOptionBtnWidth(guildGroupsBtn, 140)
    local wGPrv = MeasureOptionBtnWidth(guildPreviewBtn, 95)
    local maxRightW = math.max(200, availW - 244)
    if (wGGrp + wGPrv + 6) > maxRightW then
        local scale = (maxRightW - 6) / (wGGrp + wGPrv)
        wGGrp = math.max(105, math.floor(wGGrp * scale))
        wGPrv = math.max(76, math.floor(wGPrv * scale))
    end
    guildGroupsBtn:SetWidth(wGGrp)
    guildPreviewBtn:SetWidth(wGPrv)

    local wRKw = MeasureOptionBtnWidth(guildResetKwBtn, 100)
    guildResetKwBtn:SetWidth(wRKw)
    local kwBoxW = math.max(220, availW - wRKw - 22)
    guildKeywordsBox:SetWidth(kwBoxW)

    guideBody:SetWidth(math.max(320, contentW - 24))
    local guideH = math.max(220, math.ceil(guideBody:GetStringHeight() or 260))
    local totalH = 835 + guideH + 28
    if optContent.GetTop and guideBody.GetBottom then
        local top = optContent:GetTop()
        local bot = guideBody:GetBottom()
        if top and bot and (top - bot) > 100 then
            totalH = math.max(totalH, math.ceil((top - bot) + 28))
        end
    end
    optContent:SetHeight(totalH)
end

LayoutOptionsContent()

optScroll:SetScript("OnSizeChanged", LayoutOptionsContent)
optionsPanel:SetScript("OnShow", function()
    LayoutOptionsContent()
    if C_Timer and C_Timer.After then
        C_Timer.After(0, LayoutOptionsContent)
    end
end)

if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    optionsCategory = Settings.RegisterCanvasLayoutCategory(optionsPanel, "QuickRP Forever")
    Settings.RegisterAddOnCategory(optionsCategory)
end

function NS.OpenSettings()
    local AceConfigRegistry = LibStub and LibStub("AceConfigRegistry-3.0", true)
    local AceConfigDialog = LibStub and LibStub("AceConfigDialog-3.0", true)
    if AceConfigRegistry and AceConfigRegistry.GetOptionsTable and AceConfigRegistry:GetOptionsTable("QuickRPForever", "dialog", "QuickRPForever") and AceConfigDialog and AceConfigDialog.Open then
        AceConfigDialog:Open("QuickRPForever")
        return
    end
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    if Settings and Settings.OpenToCategory and optionsCategory then
        local categoryID = (optionsCategory.GetID and optionsCategory:GetID()) or optionsCategory.ID or "QuickRP Forever"
        pcall(Settings.OpenToCategory, categoryID)
    end
end

NS.RegisterLocaleRefresh(function()
    optSub:SetText(L.OPT_SUBTITLE)
    optOpenEditorBtn:SetText(L.OPT_OPEN_EDITOR)
    NS.SetFrameTooltip(optOpenEditorBtn, L.OPT_OPEN_EDITOR_TITLE, L.OPT_OPEN_EDITOR_TIP)
    optOpenQuickBtn:SetText(L.OPT_TOGGLE_QUICK)
    NS.SetFrameTooltip(optOpenQuickBtn, L.OPT_TOGGLE_QUICK_TITLE, L.OPT_TOGGLE_QUICK_TIP)
    optImpExpBtn:SetText(L.OPT_IMP_EXP)
    NS.SetFrameTooltip(optImpExpBtn, L.IMP_EXP_TIP_TITLE, L.OPT_IMP_EXP_TIP)
    minimapCheck.text:SetText(L.OPT_SHOW_MINIMAP)
    NS.SetFrameTooltip(minimapCheck, L.OPT_MINIMAP_TITLE, L.OPT_MINIMAP_TIP)
    compartmentCheck.text:SetText(L.OPT_SHOW_COMPARTMENT)
    NS.SetFrameTooltip(compartmentCheck, L.OPT_COMPARTMENT_TITLE, L.OPT_COMPARTMENT_TIP)
    resetDefaultsBtn:SetText(L.OPT_RESTORE_DEFAULTS)
    NS.SetFrameTooltip(resetDefaultsBtn, L.OPT_RESTORE_TITLE, L.OPT_RESTORE_TIP)
    importExampleBtn:SetText(L.OPT_IMPORT_EXAMPLE)
    NS.SetFrameTooltip(importExampleBtn, L.OPT_IMPORT_EXAMPLE_TITLE, L.OPT_IMPORT_EXAMPLE_TIP)
    optTourBtn:SetText(L.TOUR_BTN_TITLE)
    NS.SetFrameTooltip(optTourBtn, L.TOUR_BTN_TITLE, L.TOUR_BTN_TIP)
    displayHeader:SetText(L.OPT_DISPLAY_HEADER)
    NS.SetFrameTooltip(displayModeBtn, L.OPT_DISPLAY_MODE_TITLE, L.OPT_DISPLAY_MODE_TIP)
    NS.SetFrameTooltip(flyoutDirBtn, L.OPT_FLYOUT_DIR_TITLE, L.OPT_FLYOUT_DIR_TIP)
    flyoutAutoCheck.text:SetText(L.OPT_FLYOUT_AUTOCOLLAPSE)
    NS.SetFrameTooltip(flyoutAutoCheck, L.OPT_FLYOUT_AUTO_TITLE, L.OPT_FLYOUT_AUTO_TIP)
    oocWarnCheck.text:SetText(L.OPT_WARN_OOC)
    NS.SetFrameTooltip(oocWarnCheck, L.OPT_WARN_OOC_TITLE, L.OPT_WARN_OOC_TIP)
    throttleCheck.text:SetText(L.OPT_CHAT_THROTTLE)
    NS.SetFrameTooltip(throttleCheck, L.OPT_CHAT_THROTTLE_TITLE, L.OPT_CHAT_THROTTLE_TIP)
    appearanceHeader:SetText(L.OPT_APPEARANCE_HEADER)
    skinningCheck.text:SetText(L.OPT_SKINNING_ENABLED)
    NS.SetFrameTooltip(skinningCheck, L.OPT_SKINNING_TITLE, L.OPT_SKINNING_TIP)
    NS.SetFrameTooltip(fontSelectBtn, L.OPT_FONT_TITLE, L.OPT_FONT_TIP)
    NS.SetFrameTooltip(fontFlagsBtn, L.OPT_FONT_FLAGS_TITLE, L.OPT_FONT_FLAGS_TIP)
    NS.SetFrameTooltip(bgSelectBtn, L.OPT_BG_TITLE, L.OPT_BG_TIP)
    NS.SetFrameTooltip(borderSelectBtn, L.OPT_BORDER_TITLE, L.OPT_BORDER_TIP)
    guildHeader:SetText(L.OPT_GUILD_HEADER)
    guildMasterCheck.text:SetText(L.OPT_GUILD_MASTER)
    NS.SetFrameTooltip(guildMasterCheck, L.OPT_GUILD_MASTER_TITLE, L.OPT_GUILD_MASTER_TIP)
    guildGroupsBtn:SetText(L.OPT_GUILD_GROUPS_BTN)
    NS.SetFrameTooltip(guildGroupsBtn, L.OPT_GUILD_GROUPS_TITLE, L.OPT_GUILD_GROUPS_TIP)
    guildPreviewBtn:SetText(L.OPT_GUILD_PREVIEW_BTN)
    NS.SetFrameTooltip(guildPreviewBtn, L.OPT_GUILD_PREVIEW_TITLE, L.OPT_GUILD_PREVIEW_TIP)
    guildJoinCheck.text:SetText(L.OPT_GUILD_ON_JOIN)
    NS.SetFrameTooltip(guildJoinCheck, L.OPT_GUILD_ON_JOIN_TITLE, L.OPT_GUILD_ON_JOIN_TIP)
    guildLogonCheck.text:SetText(L.OPT_GUILD_ON_LOGON)
    NS.SetFrameTooltip(guildLogonCheck, L.OPT_GUILD_ON_LOGON_TITLE, L.OPT_GUILD_ON_LOGON_TIP)
    guildLevelCheck.text:SetText(L.OPT_GUILD_ON_LEVEL)
    NS.SetFrameTooltip(guildLevelCheck, L.OPT_GUILD_ON_LEVEL_TITLE, L.OPT_GUILD_ON_LEVEL_TIP)
    guildKeywordCheck.text:SetText(L.OPT_GUILD_ON_KEYWORD)
    NS.SetFrameTooltip(guildKeywordCheck, L.OPT_GUILD_ON_KEYWORD_TITLE, L.OPT_GUILD_ON_KEYWORD_TIP)
    guildTodCheck.text:SetText(L.OPT_GUILD_USE_TOD)
    NS.SetFrameTooltip(guildTodCheck, L.OPT_GUILD_USE_TOD_TITLE, L.OPT_GUILD_USE_TOD_TIP)
    guildPClassCheck.text:SetText(L.OPT_GUILD_USE_PCLASS)
    NS.SetFrameTooltip(guildPClassCheck, L.OPT_GUILD_USE_PCLASS_TITLE, L.OPT_GUILD_USE_PCLASS_TIP)
    guildTClassCheck.text:SetText(L.OPT_GUILD_USE_TCLASS)
    NS.SetFrameTooltip(guildTClassCheck, L.OPT_GUILD_USE_TCLASS_TITLE, L.OPT_GUILD_USE_TCLASS_TIP)
    guildCombatCheck.text:SetText(L.OPT_GUILD_SUPPRESS_COMBAT)
    NS.SetFrameTooltip(guildCombatCheck, L.OPT_GUILD_SUPPRESS_COMBAT_TITLE, L.OPT_GUILD_SUPPRESS_COMBAT_TIP)
    guildKeywordsLabel:SetText(L.OPT_GUILD_KEYWORDS_LABEL)
    NS.SetFrameTooltip(guildKeywordsBox, L.OPT_GUILD_KEYWORDS_TITLE, L.OPT_GUILD_KEYWORDS_TIP)
    guildResetKwBtn:SetText(L.OPT_GUILD_RESET_KW)
    NS.SetFrameTooltip(guildResetKwBtn, L.OPT_GUILD_RESET_KW, L.OPT_GUILD_KEYWORDS_TIP)
    if NS.RefreshProfileUI then NS.RefreshProfileUI() end
    guideHeader:SetText(L.OPT_GUIDE_HEADER)
    guideBody:SetText(L.OPT_GUIDE_BODY)
    LayoutOptionsContent()
end)
