local addonName, NS = ...

local Skins = {}
NS.Skins = Skins

local registry = {
    windows = {},
    panels = {},
    buttons = {},
    closeButtons = {},
    iconButtons = {},
    editBoxes = {},
    scrollFrames = {},
    checkBoxes = {},
    sliders = {},
    rows = {},
    cards = {},
    fontStrings = {},
}

local seen = setmetatable({}, { __mode = "k" })
local skinnedByProvider = setmetatable({}, { __mode = "k" })
local trackedShells = setmetatable({}, { __mode = "k" })
local savedBackdrops = setmetatable({}, { __mode = "k" })
local savedFonts = setmetatable({}, { __mode = "k" })

local BACKDROP_REGIONS = {
    "TopLeftCorner",
    "TopRightCorner",
    "BottomLeftCorner",
    "BottomRightCorner",
    "TopEdge",
    "BottomEdge",
    "LeftEdge",
    "RightEdge",
    "Center",
}

local activeKit = nil
local daylightHooked = false
local isRefreshing = false

local function RememberEntry(list, obj, meta)
    if not obj then return nil end
    local entry = seen[obj]
    if entry then
        if meta then
            for k, v in pairs(meta) do
                entry[k] = v
            end
        end
        return entry
    end
    entry = meta or {}
    entry.obj = obj
    seen[obj] = entry
    table.insert(list, entry)
    return entry
end

local function SetBackdropRegionsAlpha(frame, alpha)
    if not frame then return end
    for _, key in ipairs(BACKDROP_REGIONS) do
        local region = frame[key]
        if region and region.SetAlpha then
            region:SetAlpha(alpha)
        end
    end
end

local function CaptureBackdrop(frame)
    if not frame or savedBackdrops[frame] then return end
    if frame.GetBackdrop then
        local ok, bd = pcall(frame.GetBackdrop, frame)
        if ok and bd then
            local bgR, bgG, bgB, bgA = 0.08, 0.07, 0.06, 0.96
            local brR, brG, brB, brA = 0.45, 0.35, 0.25, 1.0
            if frame.GetBackdropColor then
                local cok, r, g, b, a = pcall(frame.GetBackdropColor, frame)
                if cok and r then bgR, bgG, bgB, bgA = r, g, b, a end
            end
            if frame.GetBackdropBorderColor then
                local bok, r, g, b, a = pcall(frame.GetBackdropBorderColor, frame)
                if bok and r then brR, brG, brB, brA = r, g, b, a end
            end
            savedBackdrops[frame] = {
                backdrop = bd,
                bg = { bgR, bgG, bgB, bgA },
                border = { brR, brG, brB, brA },
            }
        end
    end
end

local function ClearQuickBackdrop(frame, kit)
    if not frame then return end
    CaptureBackdrop(frame)
    if kit and kit.Backdrop then
        pcall(kit.Backdrop, frame)
    else
        SetBackdropRegionsAlpha(frame, 0)
    end
    if frame.SetBackdropColor then
        pcall(frame.SetBackdropColor, frame, 0, 0, 0, 0)
    end
    if frame.SetBackdropBorderColor then
        pcall(frame.SetBackdropBorderColor, frame, 0, 0, 0, 0)
    end
end

local function RestoreQuickBackdrop(frame)
    if not frame then return end
    SetBackdropRegionsAlpha(frame, 1)
    local saved = savedBackdrops[frame]
    if saved and frame.SetBackdrop then
        pcall(frame.SetBackdrop, frame, saved.backdrop)
        if frame.SetBackdropColor and saved.bg then
            pcall(frame.SetBackdropColor, frame, unpack(saved.bg))
        end
        if frame.SetBackdropBorderColor and saved.border then
            pcall(frame.SetBackdropBorderColor, frame, unpack(saved.border))
        end
    end
end

local function CaptureFont(fs)
    if not fs or savedFonts[fs] or not fs.GetFont then return end
    local ok, path, size, flags = pcall(fs.GetFont, fs)
    if ok and path then
        savedFonts[fs] = { path = path, size = size, flags = flags }
    end
end

local function ApplyFontFace(fs, fontPath)
    if not fs or not fontPath or not fs.GetFont or not fs.SetFont then return end
    CaptureFont(fs)
    local ok, _, size, flags = pcall(fs.GetFont, fs)
    if ok and size then
        pcall(fs.SetFont, fs, fontPath, size, flags or "")
    end
end

local function GetDaylightKit()
    local dui = _G.DaylightUI
    if not dui then return nil end
    if dui.API and dui.API.IsModuleEnabled and not dui.API.IsModuleEnabled("Skins") then
        return nil
    end
    if activeKit then
        return activeKit
    end
    if dui.Skins and type(dui.Skins.Kit) == "function" then
        local ok, kit = pcall(dui.Skins.Kit)
        if ok and kit then
            activeKit = kit
            return kit
        end
    end
    return nil
end

local function TryHookDaylightUI()
    if daylightHooked then return end
    local dui = _G.DaylightUI
    if not dui or not dui.API then return end
    daylightHooked = true

    if dui.API.For then
        local ok, me = pcall(dui.API.For, addonName or "QuickRPForever")
        if ok and me and me.RegisterSkin then
            pcall(me.RegisterSkin, "QuickRPForever", function(kit)
                if kit then
                    activeKit = kit
                end
                if NS.Skins and NS.Skins.RefreshAll then
                    NS.Skins:RefreshAll()
                end
            end)
        end
    end

    if dui.API.On then
        pcall(dui.API.On, "StyleChanged", function()
            if NS.Skins and NS.Skins.RefreshAll then
                NS.Skins:RefreshAll()
            end
        end, "QuickRPForever")
        pcall(dui.API.On, "Login", function()
            if NS.Skins and NS.Skins.RefreshAll then
                NS.Skins:RefreshAll()
            end
        end, "QuickRPForever")
    end
end

local function GetElvUISkins()
    local elv = _G.ElvUI
    if type(elv) ~= "table" then return nil, nil end
    local E = elv[1]
    if not E or type(E.GetModule) ~= "function" then return nil, nil end
    local ok, S = pcall(E.GetModule, E, "Skins", true)
    if ok and S then
        return E, S
    end
    return nil, nil
end

local function GetTukuiCore()
    local tukui = _G.Tukui
    if type(tukui) ~= "table" then return nil end
    return tukui[1]
end

function Skins:GetActiveProvider()
    local prof = NS.GetProfile and NS.GetProfile()
    if prof and prof.skinningEnabled == false then
        return nil
    end

    TryHookDaylightUI()

    local dui = _G.DaylightUI
    if dui then
        local skinsEnabled = true
        if dui.API and dui.API.IsModuleEnabled then
            local ok, enabled = pcall(dui.API.IsModuleEnabled, "Skins")
            if ok then
                skinsEnabled = (enabled == true)
            end
        end
        if skinsEnabled and (GetDaylightKit() or (dui.Skins ~= nil)) then
            return "DaylightUI_Kit"
        end
        if dui.API and type(dui.API.Skin) == "function" then
            return "DaylightUI_API"
        end
    end

    local _, elvSkins = GetElvUISkins()
    if elvSkins then
        return "ElvUI"
    end

    if GetTukuiCore() then
        return "Tukui"
    end

    return nil
end

function Skins:IsExternalSkinActive()
    return self:GetActiveProvider() ~= nil
end

local function StoreShell(obj, shell)
    if obj and shell and shell.Show and shell.Hide then
        trackedShells[obj] = shell
    end
end

local function ShowTrackedShell(obj)
    local shell = obj and trackedShells[obj]
    if shell and shell.Show then
        pcall(shell.Show, shell)
        return shell
    end
    return nil
end

local function HideAllTrackedShells()
    for _, shell in pairs(trackedShells) do
        if shell and shell.Hide then
            pcall(shell.Hide, shell)
        end
    end
end

local RefontTreeDaylight

local function RefontRegionsDaylight(kit, apiFont, ...)
    for i = 1, select("#", ...) do
        local r = select(i, ...)
        if r and r.IsObjectType and r:IsObjectType("FontString") then
            CaptureFont(r)
            if kit and kit.Refont then
                pcall(kit.Refont, r)
            elseif apiFont then
                ApplyFontFace(r, apiFont)
            end
        end
    end
end

local function RefontChildrenDaylight(kit, dui, ...)
    for i = 1, select("#", ...) do
        local child = select(i, ...)
        if child and not child._qrpSkipSkinRefont then
            RefontTreeDaylight(child, kit, dui)
        end
    end
end

RefontTreeDaylight = function(root, kit, dui)
    if not root or not root.GetRegions then return end
    local apiFont = dui and dui.API and type(dui.API.Font) == "function" and dui.API.Font() or nil
    RefontRegionsDaylight(kit, apiFont, root:GetRegions())
    if root.GetChildren then
        RefontChildrenDaylight(kit, dui, root:GetChildren())
    end
end

local function ApplyButtonDaylightKit(btn, isRed, kit)
    ClearQuickBackdrop(btn, kit)
    local already = (skinnedByProvider[btn] == "DaylightUI_Kit")
    if already then
        ShowTrackedShell(btn)
    else
        skinnedByProvider[btn] = "DaylightUI_Kit"
        if kit.Button then
            pcall(kit.Button, btn)
        end
        StoreShell(btn, btn._duiShell or btn.shell)
    end
    local fs = btn.text or (btn.GetFontString and btn:GetFontString())
    if fs then
        CaptureFont(fs)
        if kit.Refont then
            pcall(kit.Refont, fs)
        end
    end
    btn._qrpIsRed = (isRed == true)
end

local function ApplyButtonDaylightAPI(btn, dui)
    ClearQuickBackdrop(btn, nil)
    local shell = ShowTrackedShell(btn)
    if not shell and skinnedByProvider[btn] ~= "DaylightUI_API" then
        skinnedByProvider[btn] = "DaylightUI_API"
        local ok, s = pcall(dui.API.Skin, btn, { bgAlpha = 0.65, borderPx = 1 })
        if ok and s then
            StoreShell(btn, s)
        end
    end
    local fontPath = dui.API and dui.API.Font and dui.API.Font()
    local fs = btn.text or (btn.GetFontString and btn:GetFontString())
    if fs and fontPath then
        ApplyFontFace(fs, fontPath)
    end
end

local function ApplyButtonElvUI(btn, S)
    ClearQuickBackdrop(btn, nil)
    if skinnedByProvider[btn] ~= "ElvUI" then
        skinnedByProvider[btn] = "ElvUI"
        if S and S.HandleButton then
            pcall(S.HandleButton, S, btn)
        end
    end
end

local function ApplyButtonTukui(btn)
    ClearQuickBackdrop(btn, nil)
    if skinnedByProvider[btn] ~= "Tukui" then
        skinnedByProvider[btn] = "Tukui"
        if btn.StripTextures then pcall(btn.StripTextures, btn) end
        if btn.SkinButton then pcall(btn.SkinButton, btn) end
    end
end

function Skins:SkinButton(btn, isRed)
    if not btn then return end
    RememberEntry(registry.buttons, btn, { isRed = (isRed == true) })
    local provider = self:GetActiveProvider()
    if not provider then return end

    if provider == "DaylightUI_Kit" then
        local kit = GetDaylightKit()
        if kit then
            ApplyButtonDaylightKit(btn, isRed, kit)
        end
    elseif provider == "DaylightUI_API" then
        ApplyButtonDaylightAPI(btn, _G.DaylightUI)
    elseif provider == "ElvUI" then
        local _, S = GetElvUISkins()
        ApplyButtonElvUI(btn, S)
    elseif provider == "Tukui" then
        ApplyButtonTukui(btn)
    end
end

local function SkinSingleWindow(entry, provider, kit, dui)
    local frame = entry.obj
    local opts = entry.opts or {}
    if not frame then return end
    ClearQuickBackdrop(frame, kit)

    if provider == "DaylightUI_Kit" and kit then
        if opts.kind == "flyout" or opts.kind == "popup" then
            local shell = ShowTrackedShell(frame)
            if not shell and skinnedByProvider[frame] ~= "DaylightUI_Kit" then
                skinnedByProvider[frame] = "DaylightUI_Kit"
                local ok, s = pcall(kit.Shell, frame, opts.kind == "flyout" and "bar" or "window")
                if ok and s then
                    StoreShell(frame, s)
                end
            end
        else
            if skinnedByProvider[frame] ~= "DaylightUI_Kit" then
                skinnedByProvider[frame] = "DaylightUI_Kit"
                pcall(kit.Window, frame, opts.windowOpts)
            else
                ShowTrackedShell(frame)
            end
        end
        RefontTreeDaylight(frame, kit, dui)
    elseif provider == "DaylightUI_API" and dui then
        local shell = ShowTrackedShell(frame)
        if not shell and skinnedByProvider[frame] ~= "DaylightUI_API" then
            skinnedByProvider[frame] = "DaylightUI_API"
            local skinOpts = (opts.kind == "flyout") and { bgAlpha = 0.72, borderPx = 1 } or { window = true }
            local ok, s = pcall(dui.API.Skin, frame, skinOpts)
            if ok and s then
                StoreShell(frame, s)
            end
        end
        RefontTreeDaylight(frame, nil, dui)
    elseif provider == "ElvUI" then
        if skinnedByProvider[frame] ~= "ElvUI" then
            skinnedByProvider[frame] = "ElvUI"
            if frame.StripTextures then pcall(frame.StripTextures, frame) end
            if frame.SetTemplate then pcall(frame.SetTemplate, frame, "Transparent") end
        end
    elseif provider == "Tukui" then
        if skinnedByProvider[frame] ~= "Tukui" then
            skinnedByProvider[frame] = "Tukui"
            if frame.StripTextures then pcall(frame.StripTextures, frame) end
            if frame.SetTemplate then pcall(frame.SetTemplate, frame, "Transparent") end
        end
    end
end

local function SkinSinglePanel(entry, provider, kit, dui)
    local frame = entry.obj
    local role = entry.role or "inset"
    if not frame then return end
    ClearQuickBackdrop(frame, kit)

    if provider == "DaylightUI_Kit" and kit then
        if role == "inset" or role == "panel" then
            if skinnedByProvider[frame] ~= "DaylightUI_Kit" then
                skinnedByProvider[frame] = "DaylightUI_Kit"
                if kit.Inset then
                    local ok, s = pcall(kit.Inset, frame)
                    if ok and s then StoreShell(frame, s) end
                elseif kit.Shell then
                    local ok, s = pcall(kit.Shell, frame, "bar")
                    if ok and s then StoreShell(frame, s) end
                end
            else
                ShowTrackedShell(frame)
            end
        else
            local shell = ShowTrackedShell(frame)
            if not shell and skinnedByProvider[frame] ~= "DaylightUI_Kit" and kit.Shell then
                skinnedByProvider[frame] = "DaylightUI_Kit"
                local look = (role == "popup") and "window" or (role == "row" and "row" or "bar")
                local ok, s = pcall(kit.Shell, frame, look)
                if ok and s then StoreShell(frame, s) end
            end
        end
        RefontTreeDaylight(frame, kit, dui)
    elseif provider == "DaylightUI_API" and dui then
        local shell = ShowTrackedShell(frame)
        if not shell and skinnedByProvider[frame] ~= "DaylightUI_API" then
            skinnedByProvider[frame] = "DaylightUI_API"
            local ok, s = pcall(dui.API.Skin, frame, { bgAlpha = 0.6, borderPx = 1 })
            if ok and s then StoreShell(frame, s) end
        end
        RefontTreeDaylight(frame, nil, dui)
    elseif provider == "ElvUI" or provider == "Tukui" then
        if skinnedByProvider[frame] ~= provider then
            skinnedByProvider[frame] = provider
            if frame.StripTextures then pcall(frame.StripTextures, frame) end
            if frame.SetTemplate then pcall(frame.SetTemplate, frame, "Transparent") end
        end
    end
end

local function SkinSingleCloseButton(entry, provider, kit, S)
    local btn = entry.obj
    if not btn then return end
    ClearQuickBackdrop(btn, kit)

    local hidText = false
    if provider == "DaylightUI_Kit" and kit then
        if entry.windowOwned then
            skinnedByProvider[btn] = "DaylightUI_Kit"
        elseif skinnedByProvider[btn] ~= "DaylightUI_Kit" then
            skinnedByProvider[btn] = "DaylightUI_Kit"
            if kit.Close then
                pcall(kit.Close, btn)
                hidText = true
            elseif kit.Button then
                pcall(kit.Button, btn)
            end
        else
            ShowTrackedShell(btn)
            hidText = (kit.Close ~= nil)
        end
    elseif provider == "ElvUI" and S then
        if skinnedByProvider[btn] ~= "ElvUI" then
            skinnedByProvider[btn] = "ElvUI"
            if S.HandleCloseButton then
                pcall(S.HandleCloseButton, S, btn)
                hidText = true
            elseif S.HandleButton then
                pcall(S.HandleButton, S, btn)
            end
        else
            hidText = (S.HandleCloseButton ~= nil)
        end
    elseif provider == "Tukui" then
        if skinnedByProvider[btn] ~= "Tukui" then
            skinnedByProvider[btn] = "Tukui"
            if btn.SkinCloseButton then
                pcall(btn.SkinCloseButton, btn)
                hidText = true
            elseif btn.SkinButton then
                pcall(btn.SkinButton, btn)
            end
        else
            hidText = (btn.SkinCloseButton ~= nil)
        end
    elseif provider == "DaylightUI_API" then
        ApplyButtonDaylightAPI(btn, _G.DaylightUI)
    end

    if hidText and btn.text and btn.text.Hide then
        btn.text:Hide()
    end
end

local function SkinSingleIconButton(entry, provider, kit, dui, S)
    local btn = entry.obj
    if not btn then return end
    ClearQuickBackdrop(btn, kit)

    if provider == "DaylightUI_Kit" and kit then
        if skinnedByProvider[btn] ~= "DaylightUI_Kit" then
            skinnedByProvider[btn] = "DaylightUI_Kit"
            if entry.isIconTexture and kit.IconButton then
                pcall(kit.IconButton, btn, entry.pad or 4, entry.textureFile)
            elseif kit.Button then
                pcall(kit.Button, btn)
            end
        else
            ShowTrackedShell(btn)
        end
    elseif provider == "DaylightUI_API" and dui then
        ApplyButtonDaylightAPI(btn, dui)
    elseif provider == "ElvUI" and S then
        if skinnedByProvider[btn] ~= "ElvUI" then
            skinnedByProvider[btn] = "ElvUI"
            if S.HandleButton then pcall(S.HandleButton, S, btn) end
        end
    elseif provider == "Tukui" then
        if skinnedByProvider[btn] ~= "Tukui" then
            skinnedByProvider[btn] = "Tukui"
            if btn.SkinButton then pcall(btn.SkinButton, btn) end
        end
    end
end

local function SkinSingleEditBox(entry, provider, kit, dui, S)
    local eb = entry.obj
    if not eb then return end

    if entry.fontOnly then
        CaptureFont(eb)
        if provider == "DaylightUI_Kit" and kit and kit.Refont then
            pcall(kit.Refont, eb)
        elseif dui and dui.API and dui.API.Font then
            ApplyFontFace(eb, dui.API.Font())
        end
        return
    end

    ClearQuickBackdrop(eb, kit)
    if provider == "DaylightUI_Kit" and kit then
        if skinnedByProvider[eb] ~= "DaylightUI_Kit" then
            skinnedByProvider[eb] = "DaylightUI_Kit"
            if kit.EditBox then
                local ok, s = pcall(kit.EditBox, eb)
                if ok and s then StoreShell(eb, s) end
            end
        else
            ShowTrackedShell(eb)
        end
        CaptureFont(eb)
        if kit.Refont then pcall(kit.Refont, eb) end
    elseif provider == "DaylightUI_API" and dui then
        local shell = ShowTrackedShell(eb)
        if not shell and skinnedByProvider[eb] ~= "DaylightUI_API" then
            skinnedByProvider[eb] = "DaylightUI_API"
            local ok, s = pcall(dui.API.Skin, eb, { bgAlpha = 0.7, borderPx = 1 })
            if ok and s then StoreShell(eb, s) end
        end
        if dui.API.Font then ApplyFontFace(eb, dui.API.Font()) end
    elseif provider == "ElvUI" and S then
        if skinnedByProvider[eb] ~= "ElvUI" then
            skinnedByProvider[eb] = "ElvUI"
            if S.HandleEditBox then pcall(S.HandleEditBox, S, eb) end
        end
    elseif provider == "Tukui" then
        if skinnedByProvider[eb] ~= "Tukui" then
            skinnedByProvider[eb] = "Tukui"
            if eb.SkinEditBox then pcall(eb.SkinEditBox, eb) end
        end
    end
end

local function SkinSingleScrollFrame(entry, provider, kit, S)
    local scroll = entry.obj
    if not scroll then return end
    local bar = scroll.ScrollBar or (scroll.GetName and scroll:GetName() and _G[scroll:GetName() .. "ScrollBar"])
    if not bar then return end

    if provider == "DaylightUI_Kit" and kit then
        if skinnedByProvider[bar] ~= "DaylightUI_Kit" then
            skinnedByProvider[bar] = "DaylightUI_Kit"
            if kit.ScrollBar then pcall(kit.ScrollBar, bar) end
        end
    elseif provider == "ElvUI" and S then
        if skinnedByProvider[bar] ~= "ElvUI" then
            skinnedByProvider[bar] = "ElvUI"
            if S.HandleScrollBar then pcall(S.HandleScrollBar, S, bar) end
        end
    elseif provider == "Tukui" then
        if skinnedByProvider[bar] ~= "Tukui" then
            skinnedByProvider[bar] = "Tukui"
            if bar.SkinScrollBar then pcall(bar.SkinScrollBar, bar) end
        end
    end
end

local function SkinSingleCheckBox(entry, provider, kit, dui, S)
    local cb = entry.obj
    if not cb then return end

    if provider == "DaylightUI_Kit" and kit then
        if skinnedByProvider[cb] ~= "DaylightUI_Kit" then
            skinnedByProvider[cb] = "DaylightUI_Kit"
            if kit.Check then pcall(kit.Check, cb) end
        end
        local label = cb.Text or cb.text or (cb.GetName and cb:GetName() and _G[cb:GetName() .. "Text"])
        if label then
            CaptureFont(label)
            if kit.Refont then pcall(kit.Refont, label) end
        end
    elseif provider == "DaylightUI_API" and dui then
        local label = cb.Text or cb.text or (cb.GetName and cb:GetName() and _G[cb:GetName() .. "Text"])
        if label and dui.API and dui.API.Font then
            ApplyFontFace(label, dui.API.Font())
        end
    elseif provider == "ElvUI" and S then
        if skinnedByProvider[cb] ~= "ElvUI" then
            skinnedByProvider[cb] = "ElvUI"
            if S.HandleCheckBox then pcall(S.HandleCheckBox, S, cb) end
        end
    elseif provider == "Tukui" then
        if skinnedByProvider[cb] ~= "Tukui" then
            skinnedByProvider[cb] = "Tukui"
            if cb.SkinCheckBox then pcall(cb.SkinCheckBox, cb) end
        end
    end
end

local SLIDER_SUFFIXES = { "Text", "Low", "High" }

local function RefontSliderLabel(fs, kit)
    if fs and fs.GetFont then
        CaptureFont(fs)
        if kit.Refont then pcall(kit.Refont, fs) end
    end
end

local function SkinSingleSlider(entry, provider, kit, dui, S)
    local slider = entry.obj
    if not slider then return end

    if provider == "DaylightUI_Kit" and kit then
        if skinnedByProvider[slider] ~= "DaylightUI_Kit" then
            skinnedByProvider[slider] = "DaylightUI_Kit"
            if kit.Slider then pcall(kit.Slider, slider) end
        end
        local name = slider.GetName and slider:GetName()
        RefontSliderLabel(slider.label, kit)
        for _, suffix in ipairs(SLIDER_SUFFIXES) do
            RefontSliderLabel(slider[suffix], kit)
            if name then
                RefontSliderLabel(_G[name .. suffix], kit)
            end
        end
    elseif provider == "DaylightUI_API" and dui and dui.API and dui.API.Font then
        local name = slider.GetName and slider:GetName()
        local fontPath = dui.API.Font()
        if slider.label and slider.label.GetFont then
            ApplyFontFace(slider.label, fontPath)
        end
        for _, suffix in ipairs(SLIDER_SUFFIXES) do
            local fs = slider[suffix] or (name and _G[name .. suffix])
            if fs and fs.GetFont then ApplyFontFace(fs, fontPath) end
        end
    elseif provider == "ElvUI" and S then
        if skinnedByProvider[slider] ~= "ElvUI" then
            skinnedByProvider[slider] = "ElvUI"
            if S.HandleSliderFrame then pcall(S.HandleSliderFrame, S, slider) end
        end
    elseif provider == "Tukui" then
        if skinnedByProvider[slider] ~= "Tukui" then
            skinnedByProvider[slider] = "Tukui"
            if slider.SkinSlider then pcall(slider.SkinSlider, slider) end
        end
    end
end

function Skins:RegisterWindow(frame, opts)
    if frame then frame._qrpSkinRegistered = true end
    local entry = RememberEntry(registry.windows, frame, { opts = opts or {} })
    local provider = self:GetActiveProvider()
    if provider and entry then
        SkinSingleWindow(entry, provider, GetDaylightKit(), _G.DaylightUI)
    end
end

function Skins:RegisterPanel(frame, role)
    if frame then frame._qrpSkinRegistered = true end
    local entry = RememberEntry(registry.panels, frame, { role = role or "inset" })
    local provider = self:GetActiveProvider()
    if provider and entry then
        SkinSinglePanel(entry, provider, GetDaylightKit(), _G.DaylightUI)
    end
end

function Skins:RegisterButton(btn, isRed)
    self:SkinButton(btn, isRed)
end

function Skins:RegisterCloseButton(btn, windowOwned)
    local entry = RememberEntry(registry.closeButtons, btn, { windowOwned = (windowOwned == true) })
    local provider = self:GetActiveProvider()
    if provider and entry then
        local _, S = GetElvUISkins()
        SkinSingleCloseButton(entry, provider, GetDaylightKit(), S)
    end
end

function Skins:RegisterIconButton(btn, opts)
    opts = opts or {}
    local entry = RememberEntry(registry.iconButtons, btn, {
        isIconTexture = opts.isIconTexture,
        pad = opts.pad,
        textureFile = opts.textureFile,
    })
    local provider = self:GetActiveProvider()
    if provider and entry then
        local _, S = GetElvUISkins()
        SkinSingleIconButton(entry, provider, GetDaylightKit(), _G.DaylightUI, S)
    end
end

function Skins:RegisterEditBox(eb, opts)
    opts = opts or {}
    local entry = RememberEntry(registry.editBoxes, eb, { fontOnly = opts.fontOnly })
    local provider = self:GetActiveProvider()
    if provider and entry then
        local _, S = GetElvUISkins()
        SkinSingleEditBox(entry, provider, GetDaylightKit(), _G.DaylightUI, S)
    end
end

function Skins:RegisterScrollFrame(scroll)
    local entry = RememberEntry(registry.scrollFrames, scroll, {})
    local provider = self:GetActiveProvider()
    if provider and entry then
        local _, S = GetElvUISkins()
        SkinSingleScrollFrame(entry, provider, GetDaylightKit(), S)
    end
end

function Skins:RegisterCheckBox(cb)
    local entry = RememberEntry(registry.checkBoxes, cb, {})
    local provider = self:GetActiveProvider()
    if provider and entry then
        local _, S = GetElvUISkins()
        SkinSingleCheckBox(entry, provider, GetDaylightKit(), _G.DaylightUI, S)
    end
end

function Skins:RegisterSlider(slider)
    local entry = RememberEntry(registry.sliders, slider, {})
    local provider = self:GetActiveProvider()
    if provider and entry then
        local _, S = GetElvUISkins()
        SkinSingleSlider(entry, provider, GetDaylightKit(), _G.DaylightUI, S)
    end
end

function Skins:RegisterFontString(fs)
    local entry = RememberEntry(registry.fontStrings, fs, {})
    if entry and fs then
        CaptureFont(fs)
        local provider = self:GetActiveProvider()
        if provider == "DaylightUI_Kit" then
            local kit = GetDaylightKit()
            if kit and kit.Refont then pcall(kit.Refont, fs) end
        elseif provider == "DaylightUI_API" and _G.DaylightUI and _G.DaylightUI.API and _G.DaylightUI.API.Font then
            ApplyFontFace(fs, _G.DaylightUI.API.Font())
        end
    end
end

function Skins:ApplySidebarRow(row, isSelected)
    if not row then return end
    row._qrpSelected = (isSelected == true)
    RememberEntry(registry.rows, row, {})

    local provider = self:GetActiveProvider()
    if not provider then return end

    local kit = GetDaylightKit()
    ClearQuickBackdrop(row, kit)

    if provider == "DaylightUI_Kit" and kit then
        if skinnedByProvider[row] ~= "DaylightUI_Kit" then
            skinnedByProvider[row] = "DaylightUI_Kit"
            if kit.Row then
                local keep = {}
                if row.accentBar then table.insert(keep, row.accentBar) end
                if row.icon then table.insert(keep, row.icon) end
                if row.arrow then table.insert(keep, row.arrow) end
                pcall(kit.Row, row, keep, function() return row._qrpSelected == true end)
            elseif kit.Shell then
                local ok, s = pcall(kit.Shell, row, "row")
                if ok and s then StoreShell(row, s) end
            end
        else
            ShowTrackedShell(row)
        end
        if kit.RepaintRow then
            pcall(kit.RepaintRow, row)
        end
        local shell = trackedShells[row]
        if shell and kit.Paint then
            pcall(kit.Paint, shell, row._qrpSelected and (kit.SELECTED or true) or false)
        end
        RefontTreeDaylight(row, kit, _G.DaylightUI)
    elseif provider == "DaylightUI_API" and _G.DaylightUI then
        local shell = ShowTrackedShell(row)
        if not shell and skinnedByProvider[row] ~= "DaylightUI_API" then
            skinnedByProvider[row] = "DaylightUI_API"
            local ok, s = pcall(_G.DaylightUI.API.Skin, row, { bgAlpha = 0.45, borderPx = 1 })
            if ok and s then
                StoreShell(row, s)
                shell = s
            end
        end
        if shell and shell.SetBackdropBorderColor then
            if row._qrpSelected then
                local r, g, b = 0.85, 0.70, 0.25
                if _G.DaylightUI.API.Accent then
                    local ok, ar, ag, ab = pcall(_G.DaylightUI.API.Accent)
                    if ok and ar then r, g, b = ar, ag, ab end
                end
                pcall(shell.SetBackdropBorderColor, shell, r, g, b, 1)
            else
                pcall(shell.SetBackdropBorderColor, shell, 0.25, 0.25, 0.25, 0.8)
            end
        end
        RefontTreeDaylight(row, nil, _G.DaylightUI)
    elseif provider == "ElvUI" or provider == "Tukui" then
        if skinnedByProvider[row] ~= provider then
            skinnedByProvider[row] = provider
            if row.StripTextures then pcall(row.StripTextures, row) end
            if row.SetTemplate then pcall(row.SetTemplate, row, "Transparent") end
        end
        if row.SetBackdropBorderColor then
            if row._qrpSelected then
                pcall(row.SetBackdropBorderColor, row, 0.9, 0.75, 0.25, 1)
            elseif row.GetBackdropBorderColor and provider == "ElvUI" then
                local E = GetElvUISkins()
                if E and E.media and E.media.bordercolor then
                    local c = E.media.bordercolor
                    pcall(row.SetBackdropBorderColor, row, c[1], c[2], c[3], 1)
                end
            end
        end
    end
end

function Skins:ApplyCardState(card, isNextStep)
    if not card then return end
    card.isNextStep = (isNextStep == true)
    RememberEntry(registry.cards, card, {})

    local provider = self:GetActiveProvider()
    if not provider then return end

    local kit = GetDaylightKit()
    ClearQuickBackdrop(card, kit)

    if provider == "DaylightUI_Kit" and kit then
        local shell = ShowTrackedShell(card)
        if not shell and skinnedByProvider[card] ~= "DaylightUI_Kit" then
            skinnedByProvider[card] = "DaylightUI_Kit"
            if kit.Shell then
                local ok, s = pcall(kit.Shell, card, "row")
                if ok and s then
                    StoreShell(card, s)
                    shell = s
                end
            end
        end
        if shell and kit.Paint then
            pcall(kit.Paint, shell, card.isNextStep and (kit.SELECTED or true) or false)
        end
        RefontTreeDaylight(card, kit, _G.DaylightUI)
    elseif provider == "DaylightUI_API" and _G.DaylightUI then
        local shell = ShowTrackedShell(card)
        if not shell and skinnedByProvider[card] ~= "DaylightUI_API" then
            skinnedByProvider[card] = "DaylightUI_API"
            local ok, s = pcall(_G.DaylightUI.API.Skin, card, { bgAlpha = 0.55, borderPx = 1 })
            if ok and s then
                StoreShell(card, s)
                shell = s
            end
        end
        if shell and shell.SetBackdropBorderColor then
            if card.isNextStep then
                pcall(shell.SetBackdropBorderColor, shell, 0.25, 0.85, 0.35, 1)
            else
                pcall(shell.SetBackdropBorderColor, shell, 0.25, 0.25, 0.25, 0.8)
            end
        end
        RefontTreeDaylight(card, nil, _G.DaylightUI)
    elseif provider == "ElvUI" or provider == "Tukui" then
        if skinnedByProvider[card] ~= provider then
            skinnedByProvider[card] = provider
            if card.StripTextures then pcall(card.StripTextures, card) end
            if card.SetTemplate then pcall(card.SetTemplate, card, "Transparent") end
        end
        if card.SetBackdropBorderColor then
            if card.isNextStep then
                pcall(card.SetBackdropBorderColor, card, 0.25, 0.85, 0.35, 1)
            elseif provider == "ElvUI" then
                local E = GetElvUISkins()
                if E and E.media and E.media.bordercolor then
                    local c = E.media.bordercolor
                    pcall(card.SetBackdropBorderColor, card, c[1], c[2], c[3], 1)
                end
            end
        end
    end
end

function Skins:RestoreAll()
    HideAllTrackedShells()

    for _, entry in ipairs(registry.windows) do
        RestoreQuickBackdrop(entry.obj)
    end
    for _, entry in ipairs(registry.panels) do
        RestoreQuickBackdrop(entry.obj)
    end
    for _, entry in ipairs(registry.buttons) do
        RestoreQuickBackdrop(entry.obj)
    end
    for _, entry in ipairs(registry.closeButtons) do
        RestoreQuickBackdrop(entry.obj)
        if entry.obj and entry.obj.text and entry.obj.text.Show then
            entry.obj.text:Show()
        end
    end
    for _, entry in ipairs(registry.iconButtons) do
        RestoreQuickBackdrop(entry.obj)
    end
    for _, entry in ipairs(registry.editBoxes) do
        if not entry.fontOnly then
            RestoreQuickBackdrop(entry.obj)
        end
    end
    for _, entry in ipairs(registry.rows) do
        RestoreQuickBackdrop(entry.obj)
    end
    for _, entry in ipairs(registry.cards) do
        RestoreQuickBackdrop(entry.obj)
    end

    for fs, saved in pairs(savedFonts) do
        if fs and fs.SetFont and saved and saved.path then
            pcall(fs.SetFont, fs, saved.path, saved.size or 12, saved.flags or "")
        end
    end
end

function Skins:RefreshAll()
    if isRefreshing then return end
    isRefreshing = true

    local provider = self:GetActiveProvider()
    if not provider then
        self:RestoreAll()
        isRefreshing = false
        return
    end

    local kit = GetDaylightKit()
    local dui = _G.DaylightUI
    local _, S = GetElvUISkins()

    for _, entry in ipairs(registry.windows) do
        SkinSingleWindow(entry, provider, kit, dui)
    end
    for _, entry in ipairs(registry.panels) do
        SkinSinglePanel(entry, provider, kit, dui)
    end
    for _, entry in ipairs(registry.buttons) do
        if provider == "DaylightUI_Kit" and kit then
            ApplyButtonDaylightKit(entry.obj, entry.isRed, kit)
        elseif provider == "DaylightUI_API" and dui then
            ApplyButtonDaylightAPI(entry.obj, dui)
        elseif provider == "ElvUI" then
            ApplyButtonElvUI(entry.obj, S)
        elseif provider == "Tukui" then
            ApplyButtonTukui(entry.obj)
        end
    end
    for _, entry in ipairs(registry.closeButtons) do
        SkinSingleCloseButton(entry, provider, kit, S)
    end
    for _, entry in ipairs(registry.iconButtons) do
        SkinSingleIconButton(entry, provider, kit, dui, S)
    end
    for _, entry in ipairs(registry.editBoxes) do
        SkinSingleEditBox(entry, provider, kit, dui, S)
    end
    for _, entry in ipairs(registry.scrollFrames) do
        SkinSingleScrollFrame(entry, provider, kit, S)
    end
    for _, entry in ipairs(registry.checkBoxes) do
        SkinSingleCheckBox(entry, provider, kit, dui, S)
    end
    for _, entry in ipairs(registry.sliders) do
        SkinSingleSlider(entry, provider, kit, dui, S)
    end
    for _, entry in ipairs(registry.rows) do
        if entry.obj then
            self:ApplySidebarRow(entry.obj, entry.obj._qrpSelected == true)
        end
    end
    for _, entry in ipairs(registry.cards) do
        if entry.obj then
            self:ApplyCardState(entry.obj, entry.obj.isNextStep == true)
        end
    end
    for _, entry in ipairs(registry.fontStrings) do
        local fs = entry.obj
        if fs then
            if provider == "DaylightUI_Kit" and kit and kit.Refont then
                pcall(kit.Refont, fs)
            elseif provider == "DaylightUI_API" and dui and dui.API and dui.API.Font then
                ApplyFontFace(fs, dui.API.Font())
            end
        end
    end

    isRefreshing = false
end
