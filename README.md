# QuickRP Forever

**QuickRP Forever** is a lightweight, fast roleplay message, emote, and sequence manager for World of Warcraft. Organize your character's greetings, tavern banter, combat callouts, and multi-line RP scenes into folders and groups—then fire them off with a single click, a macro, or a floating RP bar.

***

## Key Features

### Organized Folders & Drag-and-Drop

*   **Folders & Groups**: Sort your roleplay lines by character, location, or theme using collapsible folders and standalone groups.
*   **Drag & Drop**: Drag groups in the sidebar to reorder them or move them into and out of folders.
*   **Quick Renaming**: Rename any folder or group right from the header bar with a single click.
*   **Folder Overview**: Click any folder to see all of its groups in one place, making it easy to trigger, edit, or clean up your lines.

### Random Pools & Step-by-Step Sequences

*   **Random Mode**: Picks a random line from the group each time you trigger it—great for varied greetings, battle cries, or idle emotes.
*   **Sequence Mode**: Plays your lines in exact order, tracking where you are (`Step X/Y`) with a one-click **Reset** button—ideal for speeches, spells, or multi-part scenes.
*   **Easy Line Editor**: Add lines with their own chat channel, edit existing lines inline, and move steps up or down with arrow buttons.

### Multi-Channel Support

Choose the right chat channel for every single line:

*   **Emote** (`/e`)
*   **Say** (`/s`)
*   **Yell** (`/y`)
*   **Party** (`/p`)
*   **Guild** (`/g`)
*   **Raid** (`/raid`)

### Dynamic Name & Total RP 3 Tokens

Automatically personalize your roleplay lines using your character's name, your current target, and Total RP 3 (TRP3) profile details:

*   `%pf` / `%tf` - Your / Target's first name
*   `%pl` / `%tl` - Your / Target's last name
*   `%p` / `%t` - Your / Target's full name
*   `%pt` / `%tt` - Your / Target's title and full TRP3 prefix
*   `%tc` - Target's custom TRP3 class description
*   `%tr` - Target's RP status (`IC` or `OOC`)

_Works seamlessly with **Total RP 3** (including an optional **OOC Safety Warning** so you don't accidentally emote while Out of Character, plus a **TRP3 Toolbar** button), and automatically falls back to standard WoW character names if TRP3 isn't installed._

### Listener & TRP3 Extended Ready

*   **Listener Friendly**: Sends messages cleanly through standard WoW chat channels and normalizes smart quotes so **Listener** highlights your speech accurately. Includes an optional **0.5s chat delay** in Settings to keep rapid sequences from getting throttled.
*   **TRP3 Extended Support**: Trigger your QuickRP Forever groups directly from **TRP3 Extended** items, quests, and campaigns using the built-in workflow effect or `/qrp trigger <folder>/<group>`.

### Three Ways to Trigger Your RP

Pick the style that fits your UI best under _Options -> AddOns -> QuickRP Forever_:

*   **Floating Quick RP Window**: A compact, draggable, and resizable window with dedicated channel buttons (`Emote`, `Say`, `Yell`, `Party`, `Guild`, `Raid`). It stays open even when you press `Esc`, and remembers your preferred size.
*   **Action Bar Flyout**: A small, draggable `QuickRP` bar that expands your folders and groups vertically or horizontally—with an optional **Auto-collapse** setting so it tucks away when you aren't hovering over it.
*   **OPie Radial Ring**: If you use **OPie**, QuickRP Forever automatically builds and updates a `QuickRPForever` ring (with sub-rings for your folders) for fast radial triggering.

### Easy Import, Export & Sharing

*   **Readable Text Format**: Export your folders and groups as clean, plain text so you can back them up or edit them outside the game.
*   **One-Line Share Codes**: Turn any export into a single compact share code to easily paste into Discord, forums, or guild notes.
*   **Built-in Starter Template**: The Import tab includes a ready-to-copy example template so you can see how formatting works right away, or click **Clear** to paste someone else's pack.

### Minimap Button, Custom Look & Guided Tour

*   **Minimap Button**: `Left-Click` opens the main editor, `Right-Click` toggles your Quick RP trigger bar/window, and `Shift-Click` or `Middle-Click` opens Settings.
*   **Quick Settings Access**: Jump straight into Settings from the gear icon in either the Main Editor or the Floating Window.
*   **Custom Appearance**: Personalize fonts, font sizes (`8–24`), text outlines, backgrounds, borders, and transparency per profile with instant live previews.
*   **Interactive Guided Tour**: New to the addon? Launch the built-in 7-step visual walkthrough anytime using the `?` button in the header, in Settings, or by typing `/qrp tour`.

***

## Slash Commands

*   `/qrp` or `/rp` - Open or close the main QuickRP Forever window
*   `/qrp win` - Show or hide your active Quick RP trigger bar/window
*   `/qrp opt` - Open QuickRP Forever settings
*   `/qrp exp` or `/qrp imp` - Open the Import / Export window
*   `/qrp tour` - Start the interactive Guided Tour
*   `/qrp trigger <folder>/<group>` - Trigger a specific group by folder path (great for macros and TRP3 Extended)
*   `/qrp <group>` - Trigger a group by name from chat or a macro.
