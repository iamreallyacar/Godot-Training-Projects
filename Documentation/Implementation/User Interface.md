> Player-facing requirements: [[Features/User Interface]]

Files: `scenes/ui/` and `scripts/ui/` (`title_screen`, `pause_menu`, `save_load_menu`)

# Title Screen

- [x] `title_screen.tscn` is the main scene. Buttons are connected in the scene to `_on_..._pressed` handlers
- [x] New Game: clears `SaveManager.pending_save_data`, sets `current_save_file` to the next free name, changes to the Game Scene
- [x] Resume and Load Game: put the loaded data in `SaveManager.pending_save_data`, then change to the Game Scene (see [[Implementation/Save and Load#Loading]])
- [x] Resume is disabled when `SaveManager.get_latest_save_file()` is empty
- [x] Host Game and Join Game call into `Network` (see [[Implementation/Multiplayer]])
- [ ] Settings button exists but isn't connected
- [ ] New Game opens character creation

# Pause Menu

- [x] A `CanvasLayer` on layer 10, an instance inside the Game Scene, hidden by default
- [x] Its full-screen `Overlay` and `CenterContainer` stop mouse input, so clicks never reach the field's `_unhandled_input`
- [x] Esc is the `ui_cancel` action, handled in `_unhandled_input`: it closes the save list if open, otherwise toggles the menu
- [x] It never saves or loads by itself; it emits `save_requested` and `load_requested(file_name)` and the Game Scene does the work
- [x] `set_host_mode(is_host)` hides Save and Load for clients
- [ ] Settings button exists but isn't connected

# Save List

- [x] `SaveLoadMenu` (`save_load_menu.tscn`) is one reusable scene, instanced in both the title screen and the pause menu
- [x] It emits `save_file_selected(file_name)` and `back_requested`; the parent decides what loading means
- [x] `refresh_save_list` fills an `ItemList` from `SaveManager.get_save_files()`, or shows the no-saves label
- [x] The Load button starts disabled and is enabled by `item_selected`. `item_activated` (double-click or Enter) loads right away

# Settings

Not started.

# Character Creation

Not started.

# Game Screen

- [x] The camera is a `Camera2D` added to the local player's character at runtime, so it follows them (see [[Implementation/Controls#From click to action]])
- [x] The field is the placeholder map in [[Implementation/World#Maps]]
- [ ] Tooltip, message log, hotbar, inventory, equipment slots and the pause menu button

# World Map Screen

Not started.
