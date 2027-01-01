# Changelog

All notable changes to **QuickRP Forever** are documented in this file.

## [1.3.1] - 2027-01-01
### Fixed
- **Duplicate Guild Auto-RP Greetings**: Guild Auto-RP per-player cooldowns for login and greeting-keyword replies now persist across `/reload` and relogs, and properly block each other inside the cooldown window (while still allowing separate `"good night"` farewells). This prevents automatically greeting guildmates again when they say `"Hello"` in guild chat right after you already greeted them.

## [1.3.0] - 2026-12-30
### Added
- **GamePad Support & Keybindings**: Added bindable actions under **Keybindings → QuickRP Forever** (`Toggle Quick RP Window`, `Toggle Main Editor Window`, `Open QuickRP Settings`, localized across all 11 client languages) usable with both keyboard and controller buttons. Added built-in D-pad / left-stick navigation in the **Quick RP Window** with a gold focus outline, auto-scrolling, `A` / `PAD1` to send or toggle folders, and `B` / `PAD2` to close.
- **ConsolePort Cursor Integration**: Registers QuickRP Forever's windows with **ConsolePort** (`ConsolePort_Cursor`) when installed, automatically handing off controller navigation to ConsolePort's cursor with no conflicts.

### Fixed
- **Guild Auto-RP Logon Detection**: Guild Auto-RP now detects members logging on through guild roster updates (polled every 15 seconds) in addition to system chat messages, so login greetings trigger much more reliably.
- **Guild Auto-RP Cooldown & Restrictions**: Cooldowns now start only after a guild message is actually sent (so a blocked or skipped reply no longer puts a member on a 30-minute cooldown). Added broader client chat/encounter restriction checks and 60-second pauses for blocked chat or roster requests.

## [1.2.4] - 2026-12-28
### Fixed
- **Blocked Guild Auto-RP Replies**: QuickRP Forever now checks whether chat messaging is currently locked by the game client before sending automated guild replies. If the client still blocks an automated send, it is quietly skipped with a 30-second cooldown to prevent repeated `ADDON_ACTION_BLOCKED` errors during boss fights or locked instances. Manual sends from buttons or hotkeys remain unaffected whenever chat is not locked.

## [1.2.3] - 2026-12-22
### Fixed
- **Night Farewell Replies**: Fixed an issue where saying `"Good night"` (or similar night farewells) in guild chat during evening hours could receive an evening or generic greeting instead of a night reply.

## [1.2.2] - 2026-12-20
### Fixed
- **Self Level-Up Guard**: Fixed an issue where Guild Automation could congratulate your own character when leveling up.

## [1.2.1] - 2026-12-20
### Fixed
- **Placeholder & Token Replacement**: Fixed an issue where dynamic tokens such as `%tf`, `%t`, `%p`, and `%tod` were not replaced before sending messages (which could cause `<no target>f` to appear in chat).
- **Guild Automation Level-Up Detection**: Guild Automation now checks the guild roster periodically in the background and recognizes more `"ding"` phrasings in guild chat, so guild members leveling up are congratulated automatically even if you haven't opened the Guild window.

### Changed
- **WoW: Forever Focus**: Updated addon metadata and documentation to target **WoW: Forever (`1.60.1`)** exclusively for now (Retail support will be revisited in a future update).

## [1.2.0] - 2026-12-13
### Added
- **Chained Posts (Multi-Step Random Scenes)**:
  - Attach follow-up steps (`1.1`, `1.2`, etc.) underneath any root line using the new **`->`** / **`<-`** button on message cards in the Main Editor.
  - In **Random** mode, triggering a group picks a random root line (`1.` or `2.`) and then steps through its follow-ups in order on subsequent clicks—even across different channels (e.g. `Say` → `Emote`)—before rolling a new random root.
  - Groups with chained steps now show a **Play** / **Next (1.1)** button in both the **Quick RP Window** and **Action Bar Flyout** for one-click scene progression.
  - Added `-> [Channel] message` syntax support to **Import / Export** (fully backward-compatible with existing `!QRPF:1:` and `!QRPF:2:` share codes), updated the Guided Tour, and localized all new UI strings across all 11 WoW client languages.

### Fixed
- **Retail & Forever Verification**: Improved AceDB-3.0 profile initialization typing and verified zero LuaLS / Ketho WoW API diagnostics across the addon.

## [1.1.2] - 2026-12-09
### Fixed
- **Slash Command `/qrp trigger` Error (`Init.lua`)**: Added the missing `local L = NS.L` reference in `Init.lua` so `/qrp trigger` with no group argument prints the localized warning cleanly instead of indexing a nil `L`.
- **Realm Name Guard (`Integrations/TRP3.lua`)**: Guarded `GetRealmName()` against `nil` before calling `:gsub(...)` in `NS.TRP3.GetGuildMemberInfo`.

### Changed
- **Ketho WoW API & LuaLS Code-Quality Pass (`.luarc.json`, `Config.lua`, `Init.lua`, `Theme.lua`, `Modules/`, `Integrations/`, `Options.lua`)**:
  - Added repo-level `.luarc.json` (Lua 5.1) and LuaLS type annotations (`QuickRPTextEntry`, `QuickRPItem`, `QuickRPGuildAutoSettings`, `QuickRPUnitInfo`, `QuickRPForeverNS`).
  - Unregistered `ADDON_LOADED` after initialization in `Init.lua`, normalized `UISpecialFrames` registration to `table.insert`, standardized `InCombatLockdown` / `IsShiftKeyDown` guards, and parented scroll-child frames directly to their `ScrollFrame`.
  - **Zero-Allocation & GC Optimizations**:
    - Replaced `{ frame:GetRegions() }` / `{ frame:GetChildren() }` table allocations in `Theme.lua` and `Modules/Skins.lua` with zero-allocation vararg recursion.
    - Eliminated per-open popup menu closure allocations in `Theme.lua`, per-refresh sidebar `OnClick` closures in `MainWindow.lua`, and per-refresh scratch tables in `QuickWindow.lua` and `Modules/DisplayFlyout.lua`.
    - Added fast-path token check and reused `tokenMap` in `Config.lua`, hoisted sort comparators in `Config.lua`, `MainWindow.lua`, and `ImportExport.lua`, updated `rosterCache` entries in-place in `Modules/GuildAutoRP.lua`, and cached geometry bounds in `Modules/Tour.lua`'s `OnUpdate` so idle steps only animate border pulse alpha.

## [1.1.1] - 2026-12-08
### Changed
- **Focused Client Support (`QuickRPForever.toc`, `Options.lua`, `QuickWindow.lua`, `Modules/DisplayOPie.lua`, `Integrations/TRP3Extended.lua`, `Modules/GuildAutoRP.lua`)**:
  - Dropped Classic Era (`11509`), TBC Classic (`20506`), and Pandaria Classic (`50504`) from `QuickRPForever.toc`, focusing exclusively on **WoW: Forever (`16001`)** and **WoW Retail (`120200`)**.
  - Removed obsolete legacy Classic API fallbacks (`InterfaceOptions_AddCategory`, `InterfaceOptionsFrame_OpenToCategory`, `InterfaceOptionsFrame`, `SetMinResize`/`SetMaxResize`, global `IsAddOnLoaded`, and global `GuildRoster`).

### Fixed
- **Retail 12.x (Midnight) & Forever Compatibility (`Config.lua`, `Integrations/TRP3.lua`, `Modules/GuildAutoRP.lua`, `Options.lua`)**:
  - Added `issecretvalue` guards across unit token parsing, TRP3 profile lookups, Guild Roster caching, and Guild chat/system event handlers so restricted combat/instance secret values never throw Lua errors.
  - Added active encounter detection (`C_InstanceEncounter.IsEncounterInProgress` / `IsEncounterInProgress`) to Guild Automations combat suppression, added The War Within level 80 milestone achievement ID (`19458`), and guarded `Settings.OpenToCategory` against combat lockdown.

## [1.1.0] - 2026-11-21
### Added
- **Guild RP & Event Automations (`Modules/GuildAutoRP.lua`, `Options.lua`, `Config.lua`, `Integrations/TRP3.lua`)**:
  - Added an opt-in **Guild RP & Automations** system in Settings (`profile.guildAuto`), allowing every automation trigger to be toggled independently:
    - **Welcome New Guild Members**: Automatically posts an RP welcome in `/g` when a player joins the guild (`CHAT_MSG_SYSTEM` / `ERR_GUILD_JOIN_S`).
    - **Greet Members Coming Online**: Greets guild members when they log on (verified against the Guild Roster so non-guild friends never trigger `/g` posts, with a configurable per-member cooldown).
    - **Congratulate Level-Ups**: Detects member level-ups via `GUILD_ROSTER_UPDATE` level increases, milestone `CHAT_MSG_GUILD_ACHIEVEMENT` events, and `"ding"` callouts in Guild chat.
    - **Keyword Chat Replies**: Responds to configurable comma-separated greeting keywords in Guild chat (`morning`, `good morning`, `gm`, `afternoon`, `evening`, `good night`, `gn`, `hello`, `hi`, `hey`, `greetings`, `well met`, `ahoy`, `o/`, `o7`, etc.) using whole-word frontier matching on short greeting messages.
  - **Time-of-Day Variations**: Toggleable time-of-day awareness (`05:00–11:59` Morning, `12:00–17:59` Afternoon, `18:00–22:59` Evening, `23:00–04:59` Night) plus a new `%tod` dynamic token.
  - **Character & Class Tailoring**:
    - **Speaker Class Flavor**: Includes lore-themed greetings, welcomes, logon lines, and level-up congratulations for all 13 WoW classes (`Warrior`, `Paladin`, `Hunter`, `Rogue`, `Priest`, `Death Knight`, `Shaman`, `Mage`, `Warlock`, `Monk`, `Druid`, `Demon Hunter`, `Evoker`).
    - **Target Class & TRP3 Recognition**: Resolves the triggering guild member's class, level, rank, and Total RP 3 profile (if known in `TRP3_API.register`) even without targeting them, plus new `%pc` (Player Class) and `%tv` (Target Level) tokens.
  - **Editable Guild Groups & Local Chat Preview**:
    - Added a **Create Editable Guild Groups** button in Settings that generates a `"Guild Automations"` folder containing 7 editable groups (`Guild_Welcome`, `Guild_Logon`, `Guild_LevelUp`, `Guild_Morning`, `Guild_Afternoon`, `Guild_Evening`, `Guild_Night`) pre-tailored to your character's class.
    - Added a **Test Preview** button in Settings to preview generated guild lines locally in your chat window without posting to Guild chat.
  - **Anti-Spam & Immersion Safeguards**: Configurable humanized response delay (`1s–8s` with random jitter), per-member cooldown (`5m–120m`), reply probability (`10%–100%`), self-ignore, and automatic suppression during combat or while flagged `/afk` or `/dnd`.
- **Guided Tour & Localization (`Modules/Tour.lua`, `Locales/`)**:
  - Expanded the Interactive Guided Tour to 8 steps with a dedicated **Guild RP & Automations** step and localized all new UI controls, tooltips, and class/time-of-day roleplay pools across all 11 supported WoW client locales (`enUS`, `deDE`, `esES`, `esMX`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`).

## [1.0.3] - 2026-11-20
### Fixed
- **Action Bar Flyout Auto-Collapse (`Modules/DisplayFlyout.lua`)**:
  - Collapsed the flyout immediately when clicking outside the bar/menu (`GLOBAL_MOUSE_DOWN`, guarded for cross-client compatibility) or when camera mouselook starts (`IsMouselooking()`), tightened the hover-leave collapse delay to `0.3s`, and reset drag state cleanly on `OnHide`.

## [1.0.2] - 2026-11-19
### Changed
- **Streamlined Quick RP Window Layout (`QuickWindow.lua`)**:
  - Updated default dimensions (`280x420`, resizable `200x200`–`540x760`), added a header divider and right-clamped title/subtitle, and cleared bottom scrollbar and resize-grip margins.
  - Replaced floating collection labels with structured collection cards featuring clear gold titles, right-aligned phrase counts, inner dividers, and left nesting bars for folder children.
  - Replaced ragged variable-width pills with uniform, responsive multi-column channel trigger button grids (with channel-colored left accent stripes and font-aware localized text measurement).
  - Upgraded folder rows into clean collapsible section headers showing expand/collapse indicators and contained collection counts.
- **Live Font Reflow & Performance (`Options.lua`, `Locales/`, `Config.lua`, `Theme.lua`, `MainWindow.lua`, `QuickWindow.lua`, `Modules/DisplayFlyout.lua`)**:
  - Refreshed an open Quick RP Window automatically when font family, outline, or size changes in Options.
  - Added early-return guards to unused client locale files to cut login memory usage, cached font updates, eliminated per-refresh UI closure/table allocations, paused Flyout `OnUpdate` when idle, and skipped Main Editor rebuilds while hidden.

### Fixed
- **Action Bar Flyout Dragging & Non-Overlapping Placement (`Modules/DisplayFlyout.lua`)**:
  - Parented `flyoutContainer` to `UIParent` at a lower `FrameLevel` (`10`) than `QuickRPFlyoutAnchor` (`20`) and moved anchor chrome into a non-mouse child frame (`anchorContent`) so the flyout bar always stays clickable and draggable.
  - Collapsed and hid the flyout panel on `OnDragStart` (restoring manual open state on `OnDragStop` when auto-collapse is disabled), cleared `SetUserPlaced(false)`, and prevented dragging from being blocked by hover expansion.
  - Added an adaptive `ScrollFrame` (`flyoutScroll`) inside `flyoutContainer` and bounded expansion strictly outside the anchor bar in both **Vertical** (above/below + right-edge alignment) and **Horizontal** (left/right side + multi-row column wrapping) modes so expanded content never slides over the main bar, with tooltips anchored on the opposite side.
- **Quick RP Window Button Hover Styling (`Theme.lua`, `QuickWindow.lua`)**:
  - Added per-button `qrpRestBg` / `qrpRestBorder` and `qrpHoverBg` / `qrpHoverBorder` support in `NS.ApplyTrp3ButtonStyle` so channel buttons preserve their dark resting styling on mouse-leave and highlight with channel-colored borders on hover.

## [1.0.1] - 2026-11-16
### Fixed
- **Per-Channel Output Buttons in Action Bar Flyout & Quick RP Window (`Modules/DisplayFlyout.lua`, `QuickWindow.lua`, `Modules/DisplayWindow.lua`)**:
  - Updated `DisplayFlyout:Refresh()` to render group headers and individual channel trigger pills (`Emote`, `Say`, `Yell`, `Party`, `Guild`, `Raid`) for each group's populated channels in both **Vertical** and **Horizontal** layouts.
  - Pre-sized pooled channel buttons in `QuickWindow.lua` before measuring text width (`GetUnboundedStringWidth()`), wired folder clicks to `NS.RefreshFloatingWindow()`, and ensured `NS.RefreshQuickWindow()` refreshes an open Quick RP Window regardless of active display mode.
- **Daylight UI Header Alignment (`MainWindow.lua`, `QuickWindow.lua`, `ImportExport.lua`, `Modules/Tour.lua`)**:
  - Registered window title/subtitle/card FontStrings with `NS.Skins:RegisterFontString` instead of assigning `.TitleText`, preventing `Kit.Window` from re-anchoring titles over subtitles or step labels.

## [1.0.0] - 2026-11-15
### Added
- **Configurable Trigger Display Modes (`Modules/DisplayWindow.lua`, `Modules/DisplayFlyout.lua`, `Modules/DisplayOPie.lua`)**:
  - Choose per profile in *Options -> Display / Trigger UI* between the **Floating Quick RP Window** (`WINDOW`), collapsible **Action Bar Flyout** (`FLYOUT`), and **OPie Radial Ring** (`OPIE`).
  - **Action Bar Flyout**: Compact, draggable `QuickRPFlyoutAnchor` bar with smooth fade transitions, **Vertical / Horizontal** growth direction, collapsible folders, per-channel trigger buttons (`Emote`, `Say`, `Yell`, `Party`, `Guild`, `Raid`), optional auto-collapse on hover leave or click, and a quick settings gear button.
  - **OPie Radial Ring**: Registers a native `quickrp.group` ActionBook action type (`OPie.ActionBook:compatible(2, 21)`) and `"QuickRP Forever"` category with compliant `sliceToken` / `label` fields, channel hex colors, folder sub-rings, `ALT-G` default binding, combat-safe login/deferred refresh, and `/opie bindings` quick access from *Toggle Quick RP Window* (with graceful fallback when OPie is not loaded).
- **Total RP 3 & TRP3 Extended Integration (`Integrations/TRP3.lua`, `Integrations/TRP3Extended.lua`)**:
  - Extended dynamic tokens with `%pt` (Player Title / Full TRP3 Name), `%tt` (Target Title / Full TRP3 Name), `%tc` (Target Custom / TRP3 Class), and `%tr` (Target RP Status: `"IC"` or `"OOC"`), with safe fallbacks when TRP3 is absent.
  - Added an **OOC Safety Warning** option (*Warn when emoting at OOC targets*) before sending `Say`, `Yell`, or `Emote` lines at a TRP3-flagged OOC target.
  - Registered the **QuickRP Forever** button (`bb_quickrp_forever`) inside TRP3's IC toolbar during `TRP3_Addon.Events.WORKFLOW_ON_LOADED` with the custom `qrpf` icon, live profile/mode tooltip, and mode toggle.
  - Exposed global `QuickRP:TriggerGroup(identifier, stepIndex, channelOverride, stepMode)` and `QuickRP:ResetGroup(identifier)` APIs, added `/qrp trigger <folder>/<group>` (supporting optional `reset` or step number), and registered the `quickrp_fire_group` (*"QuickRP: Fire Group or Sequence"*) TRP3 Extended workflow effect when loaded.
- **Listener Chat Compatibility (`Init.lua`, `Options.lua`)**:
  - Verified official Blizzard channel dispatches (`CHAT_MSG_SAY`, `CHAT_MSG_EMOTE`, `CHAT_MSG_YELL`, `CHAT_MSG_PARTY`, `CHAT_MSG_GUILD`, `CHAT_MSG_RAID`), normalized curly/guillemet dialogue quotes for Listener parsing, and added a toggleable **0.5s chat micro-throttle** option (`profile.chatThrottle`, enabled by default).
- **External UI Skinning & LibSharedMedia-3.0 Appearance System (`Modules/Skins.lua`, `Theme.lua`, `Libs/LibSharedMedia-3.0`)**:
  - Added native UI skinning integration for **Daylight UI** (via `DaylightUI.API.For("QuickRPForever").RegisterSkin`, `DaylightUI.Skins.Kit`, `DaylightUI.API.Skin` fallback, and `StyleChanged`/`Login` listeners), **ElvUI**, and **Tukui**, plus an **Allow external UI skinning** toggle (`profile.skinningEnabled`, enabled by default) in Settings for live switching without `/reload`.
  - Integrated embedded `LibSharedMedia-3.0` (`Libs\LibSharedMedia-3.0\lib.xml`) with per-profile **Font**, **Font Size (8-24)**, **Font Outline**, **Background Texture**, **Border Texture**, and **Background Opacity (20%-100%)** controls applied live via `NS.UpdateAppearance()`.
- **Interactive 7-Step Guided Tour (`Modules/Tour.lua`)**:
  - Added a 7-step interactive onboarding walkthrough with a first-run prompt (`Start Tour`, `Remind Me Later`, `Skip`), softly shaded spotlight overlay, pulsing border, pointer arrow, drag/resize tracking, combat lockdown auto-pause (`PLAYER_REGEN_DISABLED`), header `?` button, Settings button, and `/qrp tour` command.
- **Settings, Minimap & Addon Folder Controls (`Options.lua`, `MainWindow.lua`, `QuickWindow.lua`)**:
  - Added a **Show in Addon Folder** checkbox (`profile.minimap.showInCompartment`, enabled by default) synced via `LibDBIcon-1.0` compartment APIs.
  - Added top-right gear/settings buttons to Main Editor and Quick RP Window, `Shift-Click` / `Middle-Click` minimap settings shortcuts, cross-client Settings opening (`Settings.OpenToCategory` & `InterfaceOptionsFrame_OpenToCategory`), and the `/quickrp` slash alias.
- **Localization**: Added localized UI labels, tooltips, appearance options, integration strings, and Guided Tour steps across all 11 supported WoW client locales (`enUS`, `deDE`, `esES`, `esMX`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`).

### Changed & Fixed
- **Blizzard Settings Layout (`Options.lua`)**: Wrapped the Settings canvas in a `UIPanelScrollFrameTemplate` scroll frame (`QuickRPForeverOptionsScrollFrame`) with dynamic height measurement (`LayoutOptionsContent`) so **Quick Reference & Commands** never clips, and moved **Restore Default Content**, **Import Example Pack**, and **Take Tour** onto a dedicated row below the Minimap and Addon Folder checkboxes.
- **Load Order, Classic Compatibility & UI Resilience (`QuickRPForever.toc`, `Libs/LibSharedMedia-3.0`, `Theme.lua`, `MainWindow.lua`, `QuickWindow.lua`, `ImportExport.lua`)**:
  - Declared `OptionalDeps` (`totalRP3`, `totalRP3_Extended`, `OPie`, `Listener`, `DaylightUI`, `DaylightUI_Skins`, `ElvUI`, `Tukui`) in `QuickRPForever.toc`.
  - Guarded `C_UIFileAsset.IsKnownFile` in `LibSharedMedia-3.0` for Classic/Forever clients, moved frame metadata to weak-keyed tables, guarded dynamic button/row/card `SetBackdropColor` refreshes against overwriting external UI skins, preserved custom window header/subtitle anchors and unbounded channel button pill widths, raised `QuickRPForeverMainWindow` to `HIGH` strata, and initialized backdrop frame sizes safely across Tour and Flyout panels.

## [0.14.0] - 2026-11-14
### Added
- **Example RP Pack**: Added `ExamplePack.lua` containing 5 starter RP groups (`Combat_General`, `Social_Greetings`, `Tavern_Relax`, `Combat_Injured`, and `Travel_Exploration`) under an **Example RP Pack** folder.
- **Options Import Button**: Added an **Import Example Pack** button in *Options -> AddOns -> QuickRP Forever* to load the starter pack on demand without overwriting existing groups.
- **Localization**: Added localized strings for the Example RP Pack importer across all 11 supported WoW client locales.

## [0.13.0] - 2026-11-14
### Changed
- **Persistent Quick RP Window**: Pressing `Esc` during combat or while closing menus no longer closes the Quick RP Window. It now stays open until closed manually or toggled via `/rp win`.
- **Per-Channel Output Buttons**: Text groups in the Quick RP Window now display the group name followed by compact buttons for only the output channels present in that group (`Emote`, `Say`, `Yell`, `Party`, `Guild`, `Raid`), with independent per-channel sequential/random playback.
- **Resizable Quick RP Window**: Added a bottom-right resize grip with live button reflow and per-profile saved window dimensions.
- **Adaptive Scrollbar**: The Quick RP Window scrollbar now appears only when content overflows the window height.
