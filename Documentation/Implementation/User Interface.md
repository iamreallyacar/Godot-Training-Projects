> Player-facing requirements: [[Features/User Interface]]

Files: `scenes/ui/` and `scripts/ui/` (`title_screen`, `pause_menu`, `save_load_menu`, `inventory_window`, `inventory_slot`)

# Title Screen

- [x] `title_screen.tscn` is the main scene. Buttons are connected in the scene to `_on_..._pressed` handlers
- [x] `TTL-1` New Game: clears `SaveManager.pending_save_data`, sets `current_save_file` to the next free name, changes to the Game Scene
- [ ] `TTL-2` New Game opens character creation
- [x] `TTL-3` Load Game opens the save list and puts the loaded data in `SaveManager.pending_save_data`, then changes to the Game Scene (see [[Implementation/Save and Load#Loading]])
- [x] `TTL-4` The "Let others join" checkbox makes New Game, Resume and Load Game enter the game through `_enter_game()`, which hosts first
- [x] `TTL-5` Join Game connects to the address in `AddressInput` (default `127.0.0.1`) (see [[Implementation/Multiplayer#Joining]])
- [x] `TTL-6` Resume puts the latest save's data in `SaveManager.pending_save_data`, then changes to the Game Scene
- [x] `TTL-7` Resume is disabled when `SaveManager.get_latest_save_file()` is empty
- [ ] `TTL-8` Settings button exists but isn't connected
- [x] `TTL-9` Quit closes the game
- [ ] A "Connecting…" message, and a shorter timeout than ENet's default of about 30 seconds

# Pause Menu

- [x] A `CanvasLayer` on layer 10, an instance inside the Game Scene, hidden by default
- [x] `PAU-1, PAU-2` Esc is the `ui_cancel` action, handled in `_unhandled_input`: it closes the save list if open, otherwise toggles the menu
- [x] `PAU-3` Its full-screen `Overlay` and `CenterContainer` stop mouse input, so clicks never reach the field's `_unhandled_input`
- [x] `PAU-4` Resume closes the pause menu
- [x] `PAU-5` Save emits `save_requested`; the Game Scene saves. The menu never saves or loads by itself
- [x] `PAU-6` Load opens the save list
- [x] `PAU-7` Load emits `load_requested(file_name)` and closes the menu
- [x] `PAU-8` `set_host_mode(is_host)` hides Save and Load for clients
- [ ] `PAU-9` Settings button exists but isn't connected
- [x] `PAU-10` Quit closes the game
- [x] `PAU-11` Return to Title emits `return_to_title_requested`; the Game Scene leaves the game (see [[Implementation/Multiplayer#Leaving]])
- [ ] Confirm before returning to the title or quitting with unsaved progress

# Save List

- [x] `SLS-1, SLS-2` `refresh_save_list` fills an `ItemList` from `SaveManager.get_save_files()` with each save's date and time, or shows the no-saves label
- [x] `SLS-3` The Load button starts disabled and is enabled by `item_selected`
- [x] `SLS-4` `item_activated` (double-click or Enter) loads right away
- [x] `SLS-5` `back_requested` returns to the previous buttons
- [x] `SaveLoadMenu` (`save_load_menu.tscn`) is one reusable scene, instanced in both the title screen and the pause menu
- [x] It emits `save_file_selected(file_name)` and `back_requested`; the parent decides what loading means

# Settings

Not started.

- [ ] `STN-1` Game tab: affects only the current save, host only, unavailable from the title screen
- [ ] `STN-2` Graphics tab saved for all saves
- [ ] `STN-3` Sound tab saved for all saves

# Character Creation

Not started.

- [ ] `CRC-1, CRC-2, CRC-3` Name, gender and age inputs
- [ ] `CRC-4` Species picker
- [ ] `CRC-5` Class picker
- [ ] `CRC-6` Appearance editor with portrait beside sprite
- [ ] `CRC-7` Hair, clothes and accessory parts (see [[Implementation/Characters#Appearance]])

# Game Screen

## World View

- [x] `GSC-1` The field is the placeholder map in [[Implementation/World#Maps]]
- [x] `GSC-2` The camera is a `Camera2D` added to the local player's character at runtime, so it follows them (see [[Implementation/Controls#From click to action]])

## HUD Elements

- [ ] `GSC-3` Hotbar with 10 slots
- [x] `GSC-4` `InventoryWindow` (`inventory_window.tscn`) is a `CanvasLayer` on layer 5, under the pause menu, instanced in the Game Scene
- [x] It builds one `InventorySlot` button per inventory slot at runtime, so it follows the slot count in `Inventory` (`DEFAULT_SLOT_COUNT`)
- [x] `set_inventory(inventory)` is called from `_add_local_player_controls`, and the window redraws on the inventory's `changed` signal. On a client that is the host's copy arriving (see [[Implementation/Multiplayer#Sync]])
- [x] `GSC-9` Opened and closed by the `toggle_inventory` input action (I) or the on-screen Inventory button, so it can be reached by mouse alone (`MOV-2`)
- [x] `GSC-10` Dropping uses only the left mouse button (`MOV-1`): click a slot to select it, then Drop 1 or Drop All. The slots share a `ButtonGroup`, so only one is selected; clicking it again deselects it
- [x] The window never changes the inventory. It emits `drop_requested(slot_index, count)`, and the Game Scene turns that into `Actions.drop` through `_request_local_action`, the same route as clicks on the field
- [x] Empty slots are disabled, and the selection is cleared when its slot empties
- [x] The window and its buttons stop mouse input, so clicks on them never reach the field. Buttons have `focus_mode` none, so keys don't press them
- [x] A slot shows the item's icon (`ItemResource.get_display_icon()`, `icon.svg` until icons are drawn), the count above 1, and the item name as a tooltip
- [ ] Drop a chosen amount (only 1 or the whole stack for now)
- [ ] Moving items between slots
- [ ] `GSC-5` Equipment slots from the species
- [ ] `GSC-6` Tooltip
- [ ] `GSC-7` Message log
- [ ] `GSC-8` Pause menu button

# World Map Screen

Not started.

- [ ] `WMS-1` Opens when the player walks off the edge of a map
- [ ] `WMS-2` Shows the world map
- [ ] `WMS-3` Pause menu button
