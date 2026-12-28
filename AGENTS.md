# QuickRP Forever - Project Rules & Conventions

## 1. Repository, Standards & Testing Deployment
- **Source of Truth**: Edit addon files only inside `QuickRPForever\` in this repository (`C:\Users\dalab\Projects\quickrpforever\QuickRPForever`). Never edit files directly in the WoW AddOns folder.
- **Testing Folder**: `E:\Games\World of Warcraft\_forever_\Interface\AddOns\QuickRPForever`
- **Deploy After Edits**: After making changes, run `powershell -NoProfile -ExecutionPolicy Bypass -File .\sync.ps1` from the repository root to mirror only the addon files into the WoW testing folder (excludes `.luarc.json`, `tools/`, `.github/`, and dev files). Wait for user `/reload` in-game test confirmation before bumping or releasing.
- **Code & UI Standards**: Target Lua 5.1 compatibility, zero global leaks, and taint-safe Blizzard UI patterns; avoid writing custom fields onto Blizzard frames; use native Blizzard UI templates/fonts so UI skins (ElvUI, DaylightUI, EllesmereUI, Aurora, Skinner) work cleanly; inset `MinimalSliderWithSteppersTemplate` sliders inside their holder if using Left/Right min/max labels so text doesn't overflow; maintain `.luarc.json` (`"runtime.version": "Lua 5.1"`) and `.pkgmeta` exclusions.
- **Pre-Deploy Verification**: Before every test build and release, run `lua-language-server.exe --check` with `sumneko.lua` + `ketho.wow-api` (`Annotations\Core` and `Annotations\FrameXML`) until 0 problems, plus static checks (TOC existence, Lua 5.1 syntax/block balance, version consistency across `.toc`/verification scripts, locale keys and format specifiers matching across all 11 locales, no deprecated XML templates or unsafe globals).
- **Release Workflow**: When approved for release, bump version in `.toc` and verification scripts, add a concise user-oriented entry to `QuickRPForever/CHANGELOG.md`, re-run all LuaLS + static checks, deploy locally, commit, push to `main`, tag (`vX.Y.Z`), and watch GitHub Actions (`gh run watch`) to confirm GitHub Releases, CurseForge, and Wago succeed. Keep user/issue replies and store descriptions plain-language, accurate to what's actually released, and clear.
- **Git**: Do not commit or push to remote unless explicitly asked by the user.

## 2. Versioning & `.toc` (`QuickRPForever/QuickRPForever.toc`)
- **Version Format**: `MAJOR.MODERATE.MINOR` (currently `1.2.3`).
  - Bump `MINOR` (`0.12.x`) for small fixes, UI adjustments, or minor cleanups.
  - Bump `MODERATE` (`0.x.0`) for new features or notable enhancements.
  - Bump `MAJOR` (`x.0.0`) only for major releases or breaking overhauls.
- **Changelog**: Every version bump must also add a corresponding entry to `QuickRPForever/CHANGELOG.md` (suitable for CurseForge release notes).
- **Supported Client (`## Interface:`)**: Keep `16001` (WoW: Forever 1.60.1). Retail support is deferred for a future release.

## 3. Forever Compatibility & Future-Proofing
- **Chat Sending**: Always use `(C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage` rather than calling global `SendChatMessage` directly.
- **Blizzard Options**: Use modern `Settings.RegisterCanvasLayoutCategory` / `Settings.OpenToCategory` (guarded against `InCombatLockdown()` and wrapped in `pcall`) instead of legacy `InterfaceOptions_*`.
- **Modern AddOn & Guild APIs**: Use `C_AddOns.IsAddOnLoaded` and `C_GuildInfo.GuildRoster` instead of removed legacy globals (`IsAddOnLoaded`, `GuildRoster`, `SetMinResize`/`SetMaxResize`).
- **Retail 12.x Secret Values**: Guard unit, chat, and guild roster values against `issecretvalue` (`issecretvalue and issecretvalue(v)`) before string operations or boolean tests.
- **UI Templates & Libs**: Use `UICheckButtonTemplate` (not removed `InterfaceOptionsCheckButtonTemplate`), keep the `pcall(CreateFrame, ..., "BackdropTemplate, ...")` wrapper in `Theme.lua`, and preserve the `C_UIFileAsset` guard in `LibSharedMedia-3.0.lua` for Forever.

## 4. Localization (`QuickRPForever/Locales/`)
- All 11 official WoW client locales are supported (`enUS`, `deDE`, `esES`, `esMX`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, `zhTW`), all LTR.
- - Every `L.<KEY>` referenced in Lua code must be defined in all 11 locale files, with matching format specifiers (`%s`, `%d`, etc.).
- UI buttons and banners must dynamically size or wrap text (e.g., `GetLineContentWidth()`, `MeasureButtonTextWidth()`, wrapped `tokenBanner`) so longer translations do not clip or overflow the window.

## 5. Libraries & Data Formats (`QuickRPForever/Libs/`)
- Embedded libraries: `LibStub`, `CallbackHandler-1.0`, `AceDB-3.0`, `LibDataBroker-1.1`, `LibDBIcon-1.0`, `LibDeflate`, `LibSharedMedia-3.0` (documented in `Libs\LICENSE.txt`).
- **Profiles**: Uses `AceDB-3.0` (`QuickRPForeverDB`) with automatic per-character profiles, quick switching in the main window header, and full profile management in Blizzard Options.
- **Import/Export**: Encode compact share codes as `!QRPF:2:...` using `LibDeflate`, while preserving `!QRPF:1:...` decoding for backward compatibility.

## 6. Guided Tour & Onboarding (`QuickRPForever/Modules/Tour.lua`)
- Every new feature that introduces new buttons, UI controls, or user interactions must be incorporated into the Guided Tour (updating relevant steps or adding new steps in `Modules/Tour.lua`, plus localized strings in all 11 files under `Locales/`).
