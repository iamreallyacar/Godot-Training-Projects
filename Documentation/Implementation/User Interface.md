> Player-facing requirements: [[Features/User Interface]]

Files: `scenes/ui/` and `scripts/ui/` (`title_screen`, `pause_menu`, `save_load_menu`, `inventory_window`, `inventory_slot`)

# Title Screen

- [x] `TTL-1` New Game clears the pending save data, picks the next free save name and starts the Game Scene
- [x] `TTL-2` New Game opens Character Creation, then starts the Game Scene (see [[Implementation/Multiplayer#Character Slots]])
- [x] `TTL-3` Load Game opens the save list, then starts the Game Scene with the chosen save (see [[Implementation/Save and Load#Loading]])
- [x] `TTL-4` The "Let others join" checkbox makes New Game, Resume and Load Game host first
- [x] `TTL-5` Join Game connects to the typed address (see [[Implementation/Multiplayer#Joining]])
- [x] `TTL-6, TTL-7` Resume loads the latest save, and is disabled when there is none
- [ ] `TTL-8` Settings button exists but isn't connected
- [x] `TTL-9` Quit closes the game
- [x] A "Connecting..." message: the Slot Picker shows it until the slot list arrives
- [ ] A shorter join timeout than ENet's default of about 30 seconds

# Pause Menu

- [x] `PAU-1, PAU-2` Esc toggles the menu, or closes the save list if it is open
- [x] `PAU-3` A full-screen overlay stops mouse input, so clicks never reach the field
- [x] `PAU-4` Resume closes the pause menu
- [x] `PAU-5, PAU-6, PAU-7` Save and Load only emit signals (`save_requested`, `load_requested`); `Session` does the saving and loading, so the menu never touches save data
- [x] `PAU-8` Save and Load are hidden for clients
- [ ] `PAU-9` Settings button exists but isn't connected
- [x] `PAU-10` Quit closes the game
- [x] `PAU-11` Return to Title leaves the game (see [[Implementation/Multiplayer#Model]])
- [ ] Confirm before returning to the title or quitting with unsaved progress
- Notes: it is a `CanvasLayer` on layer 10, above the inventory window

# Save List

- [x] `SLS-1, SLS-2` The list shows each save's date and time, or a no-saves label
- [x] `SLS-3` Load starts disabled and is enabled by selecting a save
- [x] `SLS-4` Double-click or Enter loads right away
- [x] `SLS-5` Back returns to the previous buttons
- Notes: `SaveLoadMenu` is one reusable scene used by both the title screen and the pause menu. It only emits `save_file_selected` and `back_requested`; the parent decides what loading means

# Settings

Not started.

- [ ] `STN-1` Game tab: affects only the current save, host only, unavailable from the title screen
- [ ] `STN-2` Graphics tab saved for all saves
- [ ] `STN-3` Sound tab saved for all saves

# Character Creation

Files: `scenes/ui/character_creation.tscn`, `scripts/ui/character_creation.gd`. One scene used by the title screen (host) and the Game Scene (joining players); it only emits `character_created` and `back_requested`

- [x] `CRC-1` Name input, up to 16 characters; Create is disabled while it's empty
- [ ] `CRC-2, CRC-3` Gender and age inputs. Left out until they affect gameplay
- [x] `CRC-4` Species picker, filled from every resource in `data/species/`
- [x] `CRC-5` Class picker, filled from every resource in `data/classes/`
- [ ] `CRC-6` Appearance editor with portrait beside sprite
- [ ] `CRC-7` Hair, clothes and accessory parts (see [[Implementation/Characters#Appearance]])

# Game Screen

## World View

- [x] `GSC-1` The field is the placeholder map in [[Implementation/World#Maps]]
- [x] `GSC-2` The camera is added to the local player's character at runtime, so it follows them

## HUD Elements

- [ ] `GSC-3` Hotbar with 10 slots
- [x] `GSC-4` Inventory window with one button per inventory slot, showing the item's icon, a count above 1, and the name as a tooltip
- [x] `GSC-9` Opened by the I key or an on-screen button, so it can be reached by mouse alone (`MOV-2`)
- [x] `GSC-10` Select a slot, then Drop 1 or Drop All, using only the left mouse button (`MOV-1`)
- [ ] Drop a chosen amount (only 1 or the whole stack for now)
- [ ] Moving items between slots
- [ ] `GSC-5` Equipment slots from the species
- [ ] `GSC-6` Tooltip
- [ ] `GSC-7` Message log
- [ ] `GSC-8` Pause menu button
- [ ] `GSC-11` Time, weekday and date display
- Notes:
  - Windows are `CanvasLayer`s that stop mouse input, so clicks never reach the field; buttons have no keyboard focus, so keys don't press them
  - The window never changes the inventory. It emits `drop_requested`, and `ActionSystem` turns that into a drop action, the same route as field clicks
  - It redraws on the inventory's `changed` signal; on a client that is the host's copy arriving (see [[Implementation/Multiplayer#Sync]])

# World Map Screen

- [x] `WMS-1` Opens when the player walks off the edge of a map
- [x] `WMS-2` Shows the world map
- [ ] `WMS-3` Pause menu button
