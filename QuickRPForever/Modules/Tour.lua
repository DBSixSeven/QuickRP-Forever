local _, NS = ...
local L = NS.L

-- =========================================================================
-- INTERACTIVE GUIDED TOUR (ONBOARDING WALKTHROUGH)
-- =========================================================================
local TOTAL_STEPS = 8

local tourActive = false
local currentStep = 1
local sessionDismissed = false
local tourOpenedImpExp = false

local uiScale = 1
local function RefreshUIScale()
    uiScale = UIParent:GetEffectiveScale() or 1
end

local function GetRectInUIParent(frame)
    if not frame or not frame:IsVisible() then return nil end
    local l, r, t, b = frame:GetLeft(), frame:GetRight(), frame:GetTop(), frame:GetBottom()
    if not l or not r or not t or not b then return nil end
    local s = frame:GetEffectiveScale() or uiScale
    local factor = s / uiScale
    return l * factor, r * factor, t * factor, b * factor
end

local function MergeRects(r1, r2)
    if not r1 then return r2 end
    if not r2 then return r1 end
    return {
        l = math.min(r1.l, r2.l),
        r = math.max(r1.r, r2.r),
        t = math.max(r1.t, r2.t),
        b = math.min(r1.b, r2.b),
    }
end

local function GetFrameRectTable(frame)
    local l, r, t, b = GetRectInUIParent(frame)
    if not l then return nil end
    return { l = l, r = r, t = t, b = b }
end

local function EnsureTextGroupSelected()
    local prof = NS.GetProfile()
    if not prof or not prof.items then return end
    local cur = prof.selectedId and prof.items[prof.selectedId]
    if cur and not cur.isFolder then
        if cur.parentId and prof.items[cur.parentId] and prof.items[cur.parentId].collapsed then
            prof.items[cur.parentId].collapsed = false
            if NS.RefreshMainWindow then NS.RefreshMainWindow() end
        end
        return
    end

    local candidates = {}
    for _, item in pairs(prof.items) do
        if not item.isFolder then
            table.insert(candidates, item)
        end
    end
    table.sort(candidates, function(a, b)
        return (a.order or 1) < (b.order or 1)
    end)

    if candidates[1] then
        local target = candidates[1]
        if target.parentId and prof.items[target.parentId] then
            prof.items[target.parentId].collapsed = false
        end
        prof.selectedId = target.id
        if NS.RefreshMainWindow then NS.RefreshMainWindow() end
    end
end

local function CloseImpExpIfOpenedByTour()
    if tourOpenedImpExp then
        tourOpenedImpExp = false
        local impExp = _G.QuickRPForeverImpExpWindow
        if impExp and impExp:IsShown() then
            impExp:Hide()
        end
    end
end

-- =========================================================================
-- FIRST-RUN PROMPT DIALOG
-- =========================================================================
local promptFrame = NS.CreateThemedFrame("Frame", "QuickRPForeverTourPrompt", UIParent)
promptFrame:SetSize(460, 170)
promptFrame:SetPoint("CENTER")
promptFrame:SetFrameStrata("FULLSCREEN_DIALOG")
promptFrame:SetFrameLevel(120)
promptFrame:SetBackdrop(NS.BACKDROP_MAIN_WINDOW)
promptFrame:SetBackdropColor(0.12, 0.09, 0.07, 0.98)
promptFrame:SetBackdropBorderColor(0.85, 0.65, 0.25, 1)
promptFrame:EnableMouse(true)
promptFrame:SetClampedToScreen(true)
promptFrame:Hide()
table.insert(UISpecialFrames, "QuickRPForeverTourPrompt")
promptFrame:SetScript("OnHide", function()
    if not tourActive then
        sessionDismissed = true
    end
end)

local promptTitle = promptFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
promptTitle:SetPoint("TOPLEFT", promptFrame, "TOPLEFT", 18, -16)
promptTitle:SetPoint("RIGHT", promptFrame, "RIGHT", -18, 0)
promptTitle:SetJustifyH("LEFT")
promptTitle:SetTextColor(1.0, 0.82, 0.18)
promptTitle:SetText(L.TOUR_PROMPT_TITLE)

local promptDesc = promptFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
promptDesc:SetPoint("TOPLEFT", promptTitle, "BOTTOMLEFT", 0, -10)
promptDesc:SetPoint("RIGHT", promptFrame, "RIGHT", -18, 0)
promptDesc:SetJustifyH("LEFT")
promptDesc:SetJustifyV("TOP")
promptDesc:SetWordWrap(true)
promptDesc:SetText(L.TOUR_PROMPT_DESC)

local promptStartBtn = NS.CreateTrp3Button(promptFrame, L.TOUR_BTN_START, true, "GameFontHighlightSmall")
promptStartBtn:SetHeight(24)

local promptLaterBtn = NS.CreateTrp3Button(promptFrame, L.TOUR_BTN_LATER, false, "GameFontNormalSmall")
promptLaterBtn:SetHeight(24)

local promptSkipBtn = NS.CreateTrp3Button(promptFrame, L.TOUR_BTN_SKIP, false, "GameFontNormalSmall")
promptSkipBtn:SetHeight(24)

if NS.RegisterAppearanceFrame then
    NS.RegisterAppearanceFrame(promptFrame, "window", 0.12, 0.09, 0.07, 0.85, 0.65, 0.25)
end
if NS.Skins then
    NS.Skins:RegisterFontString(promptTitle)
    NS.Skins:RegisterFontString(promptDesc)
end

local function MeasureBtnW(btn, minW)
    local fs = btn:GetFontString()
    local w = fs and fs:GetStringWidth() or 0
    return math.max(minW or 80, math.ceil(w + 24))
end

local function LayoutPromptFrame()
    promptTitle:SetText(L.TOUR_PROMPT_TITLE)
    promptDesc:SetText(L.TOUR_PROMPT_DESC)
    promptStartBtn:SetText(L.TOUR_BTN_START)
    promptLaterBtn:SetText(L.TOUR_BTN_LATER)
    promptSkipBtn:SetText(L.TOUR_BTN_SKIP)

    local wStart = MeasureBtnW(promptStartBtn, 100)
    local wLater = MeasureBtnW(promptLaterBtn, 115)
    local wSkip = MeasureBtnW(promptSkipBtn, 85)
    local totalBtnW = wStart + wLater + wSkip + 16 + 36
    local frameW = math.max(460, totalBtnW)
    promptFrame:SetWidth(frameW)
    promptDesc:SetWidth(frameW - 36)

    promptStartBtn:SetWidth(wStart)
    promptLaterBtn:SetWidth(wLater)
    promptSkipBtn:SetWidth(wSkip)

    promptSkipBtn:ClearAllPoints()
    promptSkipBtn:SetPoint("BOTTOMLEFT", promptFrame, "BOTTOMLEFT", 18, 16)

    promptStartBtn:ClearAllPoints()
    promptStartBtn:SetPoint("BOTTOMRIGHT", promptFrame, "BOTTOMRIGHT", -18, 16)

    promptLaterBtn:ClearAllPoints()
    promptLaterBtn:SetPoint("RIGHT", promptStartBtn, "LEFT", -8, 0)

    local descH = promptDesc:GetStringHeight() or 40
    local titleH = promptTitle:GetStringHeight() or 18
    promptFrame:SetHeight(math.max(155, math.ceil(titleH + descH + 74)))
end

promptStartBtn:SetScript("OnClick", function()
    promptFrame:Hide()
    NS.StartTour()
end)

promptLaterBtn:SetScript("OnClick", function()
    sessionDismissed = true
    promptFrame:Hide()
end)

promptSkipBtn:SetScript("OnClick", function()
    local prof = NS.GetProfile()
    if prof then
        prof.hasCompletedTour = true
    end
    sessionDismissed = true
    promptFrame:Hide()
end)

-- =========================================================================
-- VISUAL OVERLAY, DIMMING MASKS, HIGHLIGHT BOX & POINTER ARROW
-- =========================================================================
local dimOverlay = CreateFrame("Frame", "QuickRPForeverTourDimOverlay", UIParent)
dimOverlay:SetAllPoints(UIParent)
dimOverlay:SetFrameStrata("FULLSCREEN_DIALOG")
dimOverlay:SetFrameLevel(95)
dimOverlay:Hide()

local function CreateDimTex()
    local tex = dimOverlay:CreateTexture(nil, "BACKGROUND")
    tex:SetTexture("Interface\\Buttons\\WHITE8X8")
    tex:SetVertexColor(0, 0, 0, 0.48)
    tex:Hide()
    return tex
end

local dimTop = CreateDimTex()
local dimBottom = CreateDimTex()
local dimLeft = CreateDimTex()
local dimRight = CreateDimTex()

local highlightFrame = NS.CreateThemedFrame("Frame", "QuickRPForeverTourHighlight", UIParent)
highlightFrame:SetSize(120, 36)
highlightFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
highlightFrame:SetFrameStrata("FULLSCREEN_DIALOG")
highlightFrame:SetFrameLevel(100)
if highlightFrame.SetBackdrop then
    highlightFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 14,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    highlightFrame:SetBackdropColor(0, 0, 0, 0)
    highlightFrame:SetBackdropBorderColor(1.0, 0.84, 0.18, 1.0)
end
highlightFrame:Hide()

-- Crisp inner gold outline edges for high visibility across all LSM themes
local function CreateEdgeBar()
    local tex = highlightFrame:CreateTexture(nil, "OVERLAY")
    tex:SetTexture("Interface\\Buttons\\WHITE8X8")
    tex:SetVertexColor(1.0, 0.82, 0.15, 0.95)
    return tex
end

local edgeTop = CreateEdgeBar()
edgeTop:SetHeight(2)
edgeTop:SetPoint("TOPLEFT", highlightFrame, "TOPLEFT", 2, -2)
edgeTop:SetPoint("TOPRIGHT", highlightFrame, "TOPRIGHT", -2, -2)

local edgeBottom = CreateEdgeBar()
edgeBottom:SetHeight(2)
edgeBottom:SetPoint("BOTTOMLEFT", highlightFrame, "BOTTOMLEFT", 2, 2)
edgeBottom:SetPoint("BOTTOMRIGHT", highlightFrame, "BOTTOMRIGHT", -2, 2)

local edgeLeft = CreateEdgeBar()
edgeLeft:SetWidth(2)
edgeLeft:SetPoint("TOPLEFT", highlightFrame, "TOPLEFT", 2, -2)
edgeLeft:SetPoint("BOTTOMLEFT", highlightFrame, "BOTTOMLEFT", 2, 2)

local edgeRight = CreateEdgeBar()
edgeRight:SetWidth(2)
edgeRight:SetPoint("TOPRIGHT", highlightFrame, "TOPRIGHT", -2, -2)
edgeRight:SetPoint("BOTTOMRIGHT", highlightFrame, "BOTTOMRIGHT", -2, 2)

-- Directional pointer arrow anchored between tour card and highlight target
local arrowFrame = CreateFrame("Frame", nil, UIParent)
arrowFrame:SetSize(24, 24)
arrowFrame:SetFrameStrata("FULLSCREEN_DIALOG")
arrowFrame:SetFrameLevel(115)
arrowFrame:Hide()

local arrowTex = arrowFrame:CreateTexture(nil, "OVERLAY")
arrowTex:SetAllPoints(arrowFrame)
arrowTex:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
arrowTex:SetVertexColor(1.0, 0.84, 0.18, 1.0)

-- =========================================================================
-- NAVIGATION CALLOUT CARD
-- =========================================================================
local tourCard = NS.CreateThemedFrame("Frame", "QuickRPForeverTourCard", UIParent)
tourCard:SetSize(380, 195)
tourCard:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
tourCard:SetFrameStrata("FULLSCREEN_DIALOG")
tourCard:SetFrameLevel(110)
tourCard:SetBackdrop(NS.BACKDROP_MAIN_WINDOW)
tourCard:SetBackdropColor(0.12, 0.09, 0.07, 0.98)
tourCard:SetBackdropBorderColor(0.85, 0.65, 0.25, 1.0)
tourCard:EnableMouse(true)
tourCard:SetClampedToScreen(true)
tourCard:Hide()

local cardStepLabel = tourCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
cardStepLabel:SetPoint("TOPRIGHT", tourCard, "TOPRIGHT", -16, -15)
cardStepLabel:SetJustifyH("RIGHT")
cardStepLabel:SetTextColor(0.85, 0.72, 0.45)

local cardTitle = tourCard:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
cardTitle:SetPoint("TOPLEFT", tourCard, "TOPLEFT", 16, -14)
cardTitle:SetPoint("RIGHT", cardStepLabel, "LEFT", -8, 0)
cardTitle:SetJustifyH("LEFT")
cardTitle:SetTextColor(1.0, 0.82, 0.18)

local cardBody = tourCard:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
cardBody:SetPoint("TOPLEFT", cardTitle, "BOTTOMLEFT", 0, -10)
cardBody:SetPoint("RIGHT", tourCard, "RIGHT", -16, 0)
cardBody:SetJustifyH("LEFT")
cardBody:SetJustifyV("TOP")
cardBody:SetWordWrap(true)

local cardExitBtn = NS.CreateTrp3Button(tourCard, L.TOUR_BTN_EXIT, false, "GameFontNormalSmall")
cardExitBtn:SetHeight(24)

local cardPrevBtn = NS.CreateTrp3Button(tourCard, L.TOUR_BTN_PREV, false, "GameFontNormalSmall")
cardPrevBtn:SetHeight(24)

local cardNextBtn = NS.CreateTrp3Button(tourCard, L.TOUR_BTN_NEXT, true, "GameFontHighlightSmall")
cardNextBtn:SetHeight(24)

if NS.RegisterAppearanceFrame then
    NS.RegisterAppearanceFrame(tourCard, "window", 0.12, 0.09, 0.07, 0.85, 0.65, 0.25)
end
if NS.Skins then
    NS.Skins:RegisterFontString(cardTitle)
    NS.Skins:RegisterFontString(cardStepLabel)
    NS.Skins:RegisterFontString(cardBody)
end

local function LayoutTourCardButtonsAndHeight()
    local wExit = MeasureBtnW(cardExitBtn, 78)
    local wPrev = MeasureBtnW(cardPrevBtn, 78)
    local wNext = MeasureBtnW(cardNextBtn, 86)

    cardExitBtn:SetWidth(wExit)
    cardPrevBtn:SetWidth(wPrev)
    cardNextBtn:SetWidth(wNext)

    local cardW = math.max(380, wExit + wPrev + wNext + 52)
    tourCard:SetWidth(cardW)
    cardBody:SetWidth(cardW - 32)

    cardExitBtn:ClearAllPoints()
    cardExitBtn:SetPoint("BOTTOMLEFT", tourCard, "BOTTOMLEFT", 16, 14)

    cardNextBtn:ClearAllPoints()
    cardNextBtn:SetPoint("BOTTOMRIGHT", tourCard, "BOTTOMRIGHT", -16, 14)

    cardPrevBtn:ClearAllPoints()
    cardPrevBtn:SetPoint("RIGHT", cardNextBtn, "LEFT", -6, 0)

    local titleH = cardTitle:GetStringHeight() or 18
    local bodyH = cardBody:GetStringHeight() or 54
    tourCard:SetHeight(math.max(170, math.ceil(titleH + bodyH + 74)))
end

-- =========================================================================
-- 7-STEP TOUR DEFINITIONS
-- =========================================================================
local TOUR_STEPS = {
    {
        titleKey = "TOUR_STEP_1_TITLE",
        descKey = "TOUR_STEP_1_DESC",
        side = "BOTTOM",
        onEnter = function()
            CloseImpExpIfOpenedByTour()
            if NS.ShowMainWindow then NS.ShowMainWindow() end
        end,
        getTargetRect = function()
            local ui = NS.MainWinUI
            if not ui then return nil end
            return MergeRects(GetFrameRectTable(ui.profileBtn), GetFrameRectTable(ui.settingsBtn))
        end,
    },
    {
        titleKey = "TOUR_STEP_2_TITLE",
        descKey = "TOUR_STEP_2_DESC",
        side = "RIGHT",
        onEnter = function()
            CloseImpExpIfOpenedByTour()
            if NS.ShowMainWindow then NS.ShowMainWindow() end
        end,
        getTargetRect = function()
            local ui = NS.MainWinUI
            return ui and GetFrameRectTable(ui.sidebar) or nil
        end,
    },
    {
        titleKey = "TOUR_STEP_3_TITLE",
        descKey = "TOUR_STEP_3_DESC",
        side = "BOTTOM",
        onEnter = function()
            CloseImpExpIfOpenedByTour()
            if NS.ShowMainWindow then NS.ShowMainWindow() end
            EnsureTextGroupSelected()
        end,
        getTargetRect = function()
            local ui = NS.MainWinUI
            if not ui then return nil end
            local r = MergeRects(GetFrameRectTable(ui.seqModeBtn), GetFrameRectTable(ui.playNextBtn))
            return r or GetFrameRectTable(ui.rightPanel)
        end,
    },
    {
        titleKey = "TOUR_STEP_4_TITLE",
        descKey = "TOUR_STEP_4_DESC",
        side = "BOTTOM",
        onEnter = function()
            CloseImpExpIfOpenedByTour()
            if NS.ShowMainWindow then NS.ShowMainWindow() end
            EnsureTextGroupSelected()
        end,
        getTargetRect = function()
            local ui = NS.MainWinUI
            if not ui then return nil end
            local r = MergeRects(GetFrameRectTable(ui.channelBtn), GetFrameRectTable(ui.addLineBtn))
            return r or GetFrameRectTable(ui.rightPanel)
        end,
    },
    {
        titleKey = "TOUR_STEP_5_TITLE",
        descKey = "TOUR_STEP_5_DESC",
        side = "BOTTOM",
        onEnter = function()
            CloseImpExpIfOpenedByTour()
            if NS.ShowMainWindow then NS.ShowMainWindow() end
            EnsureTextGroupSelected()
        end,
        getTargetRect = function()
            local ui = NS.MainWinUI
            if not ui then return nil end
            return GetFrameRectTable(ui.tokenBanner) or GetFrameRectTable(ui.rightPanel)
        end,
    },
    {
        titleKey = "TOUR_STEP_6_TITLE",
        descKey = "TOUR_STEP_6_DESC",
        side = "RIGHT",
        onEnter = function()
            CloseImpExpIfOpenedByTour()
            if NS.ShowMainWindow then NS.ShowMainWindow() end
        end,
        getTargetRect = function()
            local ui = NS.MainWinUI
            return ui and GetFrameRectTable(ui.quickWinBtn) or nil
        end,
    },
    {
        titleKey = "TOUR_STEP_7_TITLE",
        descKey = "TOUR_STEP_7_DESC",
        side = "RIGHT",
        onEnter = function()
            local impExp = _G.QuickRPForeverImpExpWindow
            if not (impExp and impExp:IsShown()) then
                tourOpenedImpExp = true
                if NS.OpenImpExpWindow then
                    NS.OpenImpExpWindow("EXPORT")
                end
            end
        end,
        getTargetRect = function()
            return GetFrameRectTable(_G.QuickRPForeverImpExpWindow)
        end,
    },
    {
        titleKey = "TOUR_STEP_8_TITLE",
        descKey = "TOUR_STEP_8_DESC",
        side = "BOTTOM",
        onEnter = function()
            CloseImpExpIfOpenedByTour()
            if NS.ShowMainWindow then NS.ShowMainWindow() end
        end,
        getTargetRect = function()
            local ui = NS.MainWinUI
            return ui and GetFrameRectTable(ui.settingsBtn) or nil
        end,
    },
}

-- =========================================================================
-- HIGHLIGHT, DIMMING & CARD POSITION TRACKER
-- =========================================================================
local function UpdateDimMasks(uiW, uiH, hlL, hlR, hlT, hlB)
    local cL = math.max(0, hlL)
    local cR = math.min(uiW, hlR)
    local cB = math.max(0, hlB)
    local cT = math.min(uiH, hlT)

    local topH = math.max(0, uiH - cT)
    if topH > 0.5 then
        dimTop:ClearAllPoints()
        dimTop:SetPoint("TOPLEFT", dimOverlay, "TOPLEFT", 0, 0)
        dimTop:SetSize(uiW, topH)
        dimTop:Show()
    else
        dimTop:Hide()
    end

    local botH = math.max(0, cB)
    if botH > 0.5 then
        dimBottom:ClearAllPoints()
        dimBottom:SetPoint("BOTTOMLEFT", dimOverlay, "BOTTOMLEFT", 0, 0)
        dimBottom:SetSize(uiW, botH)
        dimBottom:Show()
    else
        dimBottom:Hide()
    end

    local midH = math.max(0, cT - cB)
    local leftW = math.max(0, cL)
    if leftW > 0.5 and midH > 0.5 then
        dimLeft:ClearAllPoints()
        dimLeft:SetPoint("BOTTOMLEFT", dimOverlay, "BOTTOMLEFT", 0, cB)
        dimLeft:SetSize(leftW, midH)
        dimLeft:Show()
    else
        dimLeft:Hide()
    end

    local rightW = math.max(0, uiW - cR)
    if rightW > 0.5 and midH > 0.5 then
        dimRight:ClearAllPoints()
        dimRight:SetPoint("BOTTOMLEFT", dimOverlay, "BOTTOMLEFT", cR, cB)
        dimRight:SetSize(rightW, midH)
        dimRight:Show()
    else
        dimRight:Hide()
    end
end

local function PositionCardAndArrow(uiW, uiH, hlL, hlR, hlT, hlB, preferredSide)
    local cardW = tourCard:GetWidth()
    local cardH = tourCard:GetHeight()
    local gap = 18
    local margin = 12

    local side = preferredSide or "BOTTOM"
    if side == "RIGHT" and (hlR + gap + cardW > uiW - margin) then
        if (hlL - gap - cardW >= margin) then
            side = "LEFT"
        elseif (hlB - gap - cardH >= margin) then
            side = "BOTTOM"
        elseif (hlT + gap + cardH <= uiH - margin) then
            side = "TOP"
        end
    elseif side == "LEFT" and (hlL - gap - cardW < margin) then
        if (hlR + gap + cardW <= uiW - margin) then
            side = "RIGHT"
        elseif (hlB - gap - cardH >= margin) then
            side = "BOTTOM"
        elseif (hlT + gap + cardH <= uiH - margin) then
            side = "TOP"
        end
    elseif side == "BOTTOM" and (hlB - gap - cardH < margin) then
        if (hlT + gap + cardH <= uiH - margin) then
            side = "TOP"
        elseif (hlR + gap + cardW <= uiW - margin) then
            side = "RIGHT"
        elseif (hlL - gap - cardW >= margin) then
            side = "LEFT"
        end
    elseif side == "TOP" and (hlT + gap + cardH > uiH - margin) then
        if (hlB - gap - cardH >= margin) then
            side = "BOTTOM"
        elseif (hlR + gap + cardW <= uiW - margin) then
            side = "RIGHT"
        elseif (hlL - gap - cardW >= margin) then
            side = "LEFT"
        end
    end

    local cardL, cardB
    local hlCX = (hlL + hlR) * 0.5
    local hlCY = (hlB + hlT) * 0.5

    if side == "BOTTOM" then
        cardL = hlCX - cardW * 0.5
        cardB = hlB - gap - cardH
    elseif side == "TOP" then
        cardL = hlCX - cardW * 0.5
        cardB = hlT + gap
    elseif side == "RIGHT" then
        cardL = hlR + gap
        cardB = hlCY - cardH * 0.5
    else -- LEFT
        cardL = hlL - gap - cardW
        cardB = hlCY - cardH * 0.5
    end

    cardL = math.max(margin, math.min(uiW - cardW - margin, cardL))
    cardB = math.max(margin, math.min(uiH - cardH - margin, cardB))

    tourCard:ClearAllPoints()
    tourCard:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", cardL, cardB)

    -- Determine whether card is separated cleanly from highlight box to draw arrow
    local cardR = cardL + cardW
    local cardT = cardB + cardH
    local arrowX, arrowY, rot = nil, nil, nil

    if cardT <= hlB + 2 then
        -- Card is below target -> point UP
        arrowX = math.max(cardL + 24, math.min(cardR - 24, hlCX))
        arrowY = cardT + 6
        rot = math.pi * 0.5
    elseif cardB >= hlT - 2 then
        -- Card is above target -> point DOWN
        arrowX = math.max(cardL + 24, math.min(cardR - 24, hlCX))
        arrowY = cardB - 6
        rot = -math.pi * 0.5
    elseif cardL >= hlR - 2 then
        -- Card is right of target -> point LEFT
        arrowX = cardL - 6
        arrowY = math.max(cardB + 24, math.min(cardT - 24, hlCY))
        rot = math.pi
    elseif cardR <= hlL + 2 then
        -- Card is left of target -> point RIGHT
        arrowX = cardR + 6
        arrowY = math.max(cardB + 24, math.min(cardT - 24, hlCY))
        rot = 0
    end

    if arrowX and arrowY and rot then
        arrowFrame:ClearAllPoints()
        arrowFrame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", arrowX, arrowY)
        if arrowTex.SetRotation then
            pcall(arrowTex.SetRotation, arrowTex, rot)
        end
        arrowFrame:Show()
    else
        arrowFrame:Hide()
    end
end

local lastHlL, lastHlR, lastHlT, lastHlB, lastUiW, lastUiH, lastTourStep

local function ResetTourGeometryCache()
    lastHlL, lastHlR, lastHlT, lastHlB = nil, nil, nil, nil
    lastUiW, lastUiH, lastTourStep = nil, nil, nil
end

local function UpdateTourGeometry()
    if not tourActive then return end
    local step = TOUR_STEPS[currentStep]
    if not step then return end

    -- If the target window was closed manually during the tour, gracefully end tour
    if currentStep ~= 7 then
        local ui = NS.MainWinUI
        if not (ui and ui.mainWin and ui.mainWin:IsShown()) then
            NS.EndTour(false)
            return
        end
    else
        local impExp = _G.QuickRPForeverImpExpWindow
        if not (impExp and impExp:IsShown()) then
            NS.EndTour(false)
            return
        end
    end

    -- Subtle gold pulse animation runs every frame without re-anchoring
    local pulse = 0.65 + 0.35 * math.sin(GetTime() * 4.5)
    highlightFrame:SetBackdropBorderColor(1.0, 0.84, 0.18, pulse)
    edgeTop:SetVertexColor(1.0, 0.84, 0.18, pulse)
    edgeBottom:SetVertexColor(1.0, 0.84, 0.18, pulse)
    edgeLeft:SetVertexColor(1.0, 0.84, 0.18, pulse)
    edgeRight:SetVertexColor(1.0, 0.84, 0.18, pulse)

    RefreshUIScale()
    local uiW = UIParent:GetWidth() or 1024
    local uiH = UIParent:GetHeight() or 768

    local rect = step.getTargetRect and step.getTargetRect()
    if not rect then
        rect = { l = uiW * 0.5 - 120, r = uiW * 0.5 + 120, t = uiH * 0.5 + 40, b = uiH * 0.5 - 40 }
    end

    local pad = 5
    local hlL = rect.l - pad
    local hlR = rect.r + pad
    local hlT = rect.t + pad
    local hlB = rect.b - pad

    if lastTourStep == currentStep
        and lastUiW == uiW and lastUiH == uiH
        and lastHlL == hlL and lastHlR == hlR and lastHlT == hlT and lastHlB == hlB
    then
        return
    end

    lastTourStep = currentStep
    lastUiW, lastUiH = uiW, uiH
    lastHlL, lastHlR, lastHlT, lastHlB = hlL, hlR, hlT, hlB

    highlightFrame:ClearAllPoints()
    highlightFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", hlL, hlT)
    highlightFrame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", hlR, hlB)
    highlightFrame:Show()

    UpdateDimMasks(uiW, uiH, hlL, hlR, hlT, hlB)
    PositionCardAndArrow(uiW, uiH, hlL, hlR, hlT, hlB, step.side)
end

highlightFrame:SetScript("OnUpdate", function()
    pcall(UpdateTourGeometry)
end)

-- =========================================================================
-- TOUR NAVIGATION API
-- =========================================================================
local function ApplyStepText()
    local step = TOUR_STEPS[currentStep]
    if not step then return end

    cardStepLabel:SetText(string.format(L.TOUR_STEP_FMT, currentStep, TOTAL_STEPS))
    cardTitle:SetText(L[step.titleKey] or "")
    cardBody:SetText(L[step.descKey] or "")
    cardExitBtn:SetText(L.TOUR_BTN_EXIT)
    cardPrevBtn:SetText(L.TOUR_BTN_PREV)
    cardNextBtn:SetText(currentStep == TOTAL_STEPS and L.TOUR_BTN_FINISH or L.TOUR_BTN_NEXT)

    if currentStep == 1 then
        cardPrevBtn:Hide()
    else
        cardPrevBtn:Show()
    end

    if NS.ApplyFontToFrameTree then
        pcall(NS.ApplyFontToFrameTree, tourCard)
    end
    LayoutTourCardButtonsAndHeight()
    ResetTourGeometryCache()
end

local function ShowStep(stepIndex)
    if stepIndex < 1 then stepIndex = 1 end
    if stepIndex > TOTAL_STEPS then
        NS.EndTour(true)
        return
    end

    currentStep = stepIndex
    ResetTourGeometryCache()
    local step = TOUR_STEPS[currentStep]
    if step and step.onEnter then
        pcall(step.onEnter)
    end

    ApplyStepText()
    dimOverlay:Show()
    tourCard:Show()
    highlightFrame:Show()
    pcall(UpdateTourGeometry)
end

cardExitBtn:SetScript("OnClick", function()
    NS.EndTour(false)
end)

cardPrevBtn:SetScript("OnClick", function()
    if currentStep > 1 then
        ShowStep(currentStep - 1)
    end
end)

cardNextBtn:SetScript("OnClick", function()
    if currentStep < TOTAL_STEPS then
        ShowStep(currentStep + 1)
    else
        NS.EndTour(true)
    end
end)

function NS.StartTour()
    if InCombatLockdown and InCombatLockdown() then
        print(L.TOUR_COMBAT_PAUSED)
        return
    end
    promptFrame:Hide()
    sessionDismissed = true
    tourActive = true
    ShowStep(1)
end

function NS.EndTour(completed)
    tourActive = false
    ResetTourGeometryCache()
    dimOverlay:Hide()
    highlightFrame:Hide()
    arrowFrame:Hide()
    tourCard:Hide()
    promptFrame:Hide()
    CloseImpExpIfOpenedByTour()

    if completed then
        local prof = NS.GetProfile()
        if prof then
            prof.hasCompletedTour = true
        end
    end
end

function NS.CheckFirstRunTour()
    if tourActive or sessionDismissed or (InCombatLockdown and InCombatLockdown()) then return end
    local prof = NS.GetProfile()
    if not prof or prof.hasCompletedTour then return end

    if NS.ApplyFontToFrameTree then
        pcall(NS.ApplyFontToFrameTree, promptFrame)
    end
    LayoutPromptFrame()
    local ui = NS.MainWinUI
    promptFrame:ClearAllPoints()
    if ui and ui.mainWin and ui.mainWin:IsShown() then
        promptFrame:SetPoint("CENTER", ui.mainWin, "CENTER", 0, 0)
    else
        promptFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    promptFrame:Show()
    if promptFrame.Raise then
        promptFrame:Raise()
    end
end

-- =========================================================================
-- COMBAT LOCKDOWN SAFETY & LOCALE REFRESH
-- =========================================================================
local tourEvents = CreateFrame("Frame")
tourEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
tourEvents:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" then
        local wasVisible = tourActive or promptFrame:IsShown()
        if wasVisible then
            NS.EndTour(false)
            print(L.TOUR_COMBAT_PAUSED)
        end
    end
end)

if NS.MainWinUI and NS.MainWinUI.mainWin then
    NS.MainWinUI.mainWin:HookScript("OnHide", function()
        if promptFrame:IsShown() then
            promptFrame:Hide()
        end
    end)
end

NS.RegisterLocaleRefresh(function()
    if promptFrame:IsShown() then
        LayoutPromptFrame()
    end
    if tourActive then
        ApplyStepText()
        UpdateTourGeometry()
    end
end)
