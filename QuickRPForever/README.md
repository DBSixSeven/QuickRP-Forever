# QuickRP Forever

**QuickRP Forever** is a lightweight, fast roleplay message, emote, and sequence manager for **WoW: Forever (1.60.1)** and **WoW Retail (12.2.0)**. Organize your character's greetings, tavern banter, combat callouts, and multi-line RP scenes into folders and groups, then trigger them with a single click, keybindable slash command, or floating Quick RP bar.

---

## Key Features

### Organized Folders & Drag-and-Drop Hierarchy
- **Folders & Groups**: Group your roleplay lines by character, location, or theme using collapsible folders and standalone groups.
- **Drag & Drop**: Drag groups in the sidebar to reorder them or move them into and out of folders.
- **Inline Renaming**: Rename any folder or group directly from the header bar with a single click.
- **Folder Dashboard**: Select any folder to view all contained groups and trigger, edit, or delete them from one place.

### Random Pools & Ordered Sequence Builder
- **Random Mode**: Plays a random line from the selected group each time you trigger it.
- **Sequence Mode**: Plays lines in exact step-by-step order, tracking your current step (`Step X/Y`) with a one-click **Reset** button.
- **Built-in Sequence & Line Editor**: Add lines with per-line chat channel selection, edit existing lines inline, and reorder steps up or down with arrow buttons.

### Multi-Channel Support
Assign any individual line to one of six chat channels:
- **Emote** (`/e`)
- **Say** (`/s`)
- **Yell** (`/y`)
- **Party** (`/p`)
- **Guild** (`/g`)
- **Raid** (`/raid`)

### Dynamic Name & Total RP 3 Tokens
Personalize your roleplay lines automatically using your character, current target, and Total RP 3 (TRP3) profile data:
- `%pf` / `%tf` - Player / Target first name
- `%pl` / `%tl` - Player / Target last name
- `%p` / `%t` - Player / Target full name
- `%pt` / `%tt` - Player / Target title & full TRP3 prefix
- `%pc` / `%tc` - Player / Target custom class / Guild Roster / TRP3 class description
- `%tr` - Target RP status (`"IC"` or `"OOC"`)
- `%tv` - Target level
- `%tod` - Current time-of-day word (`"morning"`, `"afternoon"`, `"evening"`, `"night"`)

*Note: Uses `Integrations/TRP3.lua` when Total RP 3 is loaded (including an optional **OOC Safety Warning** and a **TRP3 Toolbar** button), falling back gracefully to standard WoW unit names when TRP3 is absent.*

### Optional Guild RP & Event Automations
Configure optional automated Guild chat responses per profile under *Options -> AddOns -> QuickRP Forever*:
- **Individually Toggleable Event Triggers**:
  - **Guild Join**: Welcome new guild members when they join.
  - **Member Logon**: Greet guild members coming online (verified against the Guild Roster with a configurable per-member cooldown).
  - **Level-Ups**: Congratulate guild members when they level up in the roster, earn a milestone level achievement, or call out `"ding"`.
  - **Greeting Keywords**: Reply to customizable greeting keywords (`morning`, `good morning`, `gm`, `evening`, `good night`, `hello`, `well met`, `o/`, `o7`, etc.) in Guild chat.
- **Time-of-Day, Character & Class Tailoring**:
  - Automatically adapts greetings to **Morning**, **Afternoon**, **Evening**, or **Night**, infuses lore-flavored lines for your character's class (all 13 WoW classes supported), and recognizes the target member's class (`%tc`) and Total RP 3 profile.
  - Click **Create Editable Guild Groups** in Settings to generate a `"Guild Automations"` folder with 7 editable groups (`Guild_Welcome`, `Guild_Logon`, `Guild_LevelUp`, `Guild_Morning`, `Guild_Afternoon`, `Guild_Evening`, `Guild_Night`) that you can customize per character in the Main Editor, or click **Test Preview** to preview lines locally.
- **Anti-Spam & Combat Safeguards**: Includes humanized response delay (`1s–8s` with jitter), per-member cooldown (`5m–120m`), configurable reply chance (`10%–100%`), and automatic pause during combat or while `/afk` / `/dnd`.

### Listener & Total RP 3 Extended Compatibility
- **Listener Safe Dispatch**: Sends all RP messages through validated official Blizzard channels, normalizes smart/typographic quotation marks for accurate Listener speech highlighting, and includes an optional **0.5s chat micro-throttle** in Settings to protect rapid sequences.
- **TRP3 Extended Workflow Integration**: Connects via `Integrations/TRP3Extended.lua` with global Lua API `QuickRP:TriggerGroup(identifier, stepIndex, channelOverride, stepMode)`, slash execution `/qrp trigger <folder>/<group>`, and custom TRP3 Extended workflow effect registration (`quickrp_fire_group`) when TRP3 Extended is installed.

### Trigger Display Modes (Window, Flyout Bar & OPie Ring)
Choose how you access and fire your RP phrases per profile under *Options -> AddOns -> QuickRP Forever*:
- **Floating Quick RP Window**: A compact, draggable, and **resizable** (`200x200`–`540x760`, default `280x420`) window with collapsible folder section headers (displaying collection counts), structured collection cards (with clear titles, phrase counts, and folder-nesting indicators), uniform responsive multi-column per-channel trigger grids with channel-colored accents, live font reflow, and persistence across `Esc` presses with per-profile saved dimensions.
- **Action Bar Flyout**: A compact, always-draggable `QuickRP` anchor bar that smoothly expands your folders and per-channel trigger buttons **vertically or horizontally** strictly outside the anchor bar (with adaptive scrolling and screen-aware wrapping), plus an optional **Auto-collapse** toggle (hover-expand/auto-hide vs. stay-open for RP scenes).
- **OPie Radial Ring**: When **OPie** is installed, automatically builds and syncs a dynamic `QuickRPForever` ring (including sub-rings for folders); falls back gracefully to the Floating Window if OPie is disabled.

### Import & Export
- **Human-Readable Text Format**: Export all folders and groups (or shareable packs) as clean plain text with `[Folder: ...]`, `[Group: ... | RANDOM/SEQUENCE]`, and `[Channel] message` tags.
- **Compact Share Codes**: Convert any export into a single `!QRPF:2:...` LibDeflate-compressed string for easy sharing on Discord or forums (with full backward compatibility for `!QRPF:1:...` codes).
- **Copyable Import Template**: The Import tab opens with an editable, copyable example template so you can immediately copy (`Ctrl+A`, `Ctrl+C`) and customize it, or click **Clear** to paste your own script.

### Minimap Button, Appearance & Blizzard Options
- Toggleable **Minimap Button** (`Left-Click` opens the main editor, `Right-Click` toggles the active Quick RP trigger UI, `Shift-Click` or `Middle-Click` opens Blizzard AddOn Options) and **Addon Folder** (Compartment) visibility toggle.
- Direct **Settings Gear Buttons** in the Main Editor, floating Quick RP Window, and Action Bar Flyout for one-click access to options.
- **External UI Skinning & LibSharedMedia-3.0 Appearance**: Automatically matches **Daylight UI**, **ElvUI**, or **Tukui** when loaded (toggleable in Settings), or customize fonts, font sizes (`8-24`), outline styles, background/border textures, and panel opacity per profile with live updates.
- **Interactive Guided Tour**: Built-in 7-step visual walkthrough highlighting folders, sequence building, dynamic/TRP3 tokens, display modes, and sharing tools (launch via the header `?` button, Blizzard Settings, or `/qrp tour`).
- Integrated **Blizzard AddOn Options** panel under *Options -> AddOns -> QuickRP Forever*.

---

## Slash Commands
- `/qrp`, `/rp`, or `/quickrp` - Toggle the main QuickRP Forever window
- `/qrp win` - Toggle the active Quick RP trigger UI
- `/qrp opt` - Open QuickRP Forever settings
- `/qrp exp` or `/qrp imp` - Open the Import / Export window
- `/qrp tour` - Start the interactive Guided Tour
- `/qrp trigger <folder>/<group>` - Trigger a group/sequence by path (ideal for TRP3 Extended workflows)
- `/qrp <group>` - Trigger a group by name from a macro or chat

---

## Installation
Supported clients: **WoW: Forever (`1.60.1`)** and **WoW Retail (`12.2.0`)**.
1. Download and extract the `QuickRPForever` folder into your World of Warcraft `Interface/AddOns/` directory.
2. Restart World of Warcraft or type `/reload` in chat.
3. Click the QuickRP Forever minimap button or type `/qrp` to get started.
