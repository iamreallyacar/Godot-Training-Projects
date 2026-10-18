> How this is built: [[Implementation/User Interface]]

# Title Screen

- [x] New Game always creates a new save file (see [[Features/Save and Load]])
- [ ] New Game opens [[#Character Creation]] (currently it goes straight to a static 10 x 10 field)
- [x] Load Game opens the [[#Save List]]
- [ ] Host Game starts a new game that others can join (see [[Features/Multiplayer]])
- [ ] Join Game connects to a host; the address box can be left empty to use the same computer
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
- [x] Load opens the [[#Save List]]
- [x] Loading from the pause menu closes the pause menu
- [ ] Save and Load are only shown to the host (see [[Features/Multiplayer]])
- [ ] Settings opens [[#Settings]]
- [x] Quit closes the game

# Save List

- [x] Shows every save file
- [x] Shows a message when there are no saves
- [x] The Load button is enabled only once a save is selected
- [x] Double-clicking or pressing Enter on a save loads it right away
- [x] Back returns to the previous buttons

# Settings

- [ ] Game tab: only affects the current save, only the host can change it, and it can't be opened from the title screen
- [ ] Graphics tab: applies to all saves
- [ ] Sound tab: applies to all saves

# Character Creation

- [ ] Choose name
- [ ] Choose gender
- [ ] Choose age
- [ ] Choose [[Features/Characters#Species|species]]
- [ ] Choose [[Features/Characters#Class|class]]
- [ ] Appearance editor shows the portrait next to the sprite
- [ ] Appearance parts: hair, clothes, accessory (see [[Features/Characters#Appearance]])

# Game Screen

- [x] Playing field (placeholder: static 10 x 10 field)
- [x] Camera follows the player
- [ ] Tooltip
- [ ] Message log
- [ ] Hotbar with 10 slots
- [ ] Inventory with 50 slots
- [ ] Equipment slots, which depend on [[Features/Characters#Species|species]]
- [ ] On-screen pause menu button (Esc already works)

# World Map Screen

- [ ] Opens when the player walks off the edge of a map
- [ ] Shows the world map
- [ ] Pause menu button
