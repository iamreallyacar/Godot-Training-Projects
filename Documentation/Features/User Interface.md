# Title Screen

- [x] New Game always creates a new save file
- [ ] New Game opens [[#Character Creation]] (currently it goes straight to a static 10 x 10 field)
- [x] Load Game opens the list of save files
- [x] Resume continues the most recent save
- [x] Resume is disabled when there is no save
- [ ] Settings opens the Graphics and Sound tabs of [[#Settings]]
- [x] Quit closes the game

# Pause Menu

- [x] Esc opens and closes the pause menu
- [x] Esc closes the save list first if it is open
- [x] The playing field can't be clicked while the pause menu is open
- [x] Resume closes the pause menu
- [x] Save saves the current game
- [x] Load opens the list of save files
- [ ] Settings opens [[#Settings]]
- [x] Quit closes the game

# Save and Load

- [x] Each save records the time it was made
- [x] Saves store the world tick count and each character's position and energy
- [x] Characters are saved and loaded by entity ID
- [x] Saves in an older format are refused instead of loading broken data
- [x] Save files are named save_1, save_2, ... and a new game always takes the next free number
- [x] Saving from the pause menu overwrites the save file the current game belongs to
- [x] Saves also store the next free entity ID
- [x] Loading cancels any queued action or walking path
- [x] The save list shows a message when there are no saves
- [x] The Load button is enabled only once a save is selected; double-clicking or pressing Enter on a save loads it right away
- [x] Back returns from the save list to the previous buttons
- [x] Loading from the pause menu closes the pause menu

# Settings

- [ ] Game tab: only affects the current save, only the host can change it, and it can't be opened from the title screen
- [ ] Graphics tab: applies to all saves
- [ ] Sound tab: applies to all saves

# Character Creation

- [ ] Choose name
- [ ] Choose gender
- [ ] Choose age
- [ ] Choose [[Characters#Species|species]]
- [ ] Choose [[Characters#Class|class]]
- [ ] Appearance editor shows the portrait next to the sprite
- [ ] Appearance parts: hair, clothes, accessory (see [[Characters#Appearance]])

# Game Screen

- [x] Playing field (placeholder: static 10 x 10 field)
- [x] Camera follows the player
- [ ] Tooltip
- [ ] Message log
- [ ] Hotbar with 10 slots
- [ ] Inventory with 50 slots
- [ ] Equipment slots, which depend on [[Characters#Species|species]]
- [ ] On-screen pause menu button (Esc already works)

# World Map Screen

- [ ] Opens when the player walks off the edge of a map
- [ ] Shows the world map
- [ ] Pause menu button
