> How this is built: [[Implementation/User Interface]]

# Title Screen

- New Game always creates a new save file (see [[Features/Save and Load]])
- New Game opens [[#Character Creation]]
- Load Game opens the [[#Save List]]
- Host Game starts a new game that others can join (see [[Features/Multiplayer]])
- Join Game connects to a host; the address box can be left empty to use the same computer
- Resume continues the most recent save
- Resume is disabled when there is no save
- Settings opens the Graphics and Sound tabs of [[#Settings]]
- Quit closes the game

- Should New Game ask for settings first, such as difficulty or permadeath?
- Should hosting and joining be part of one Multiplayer screen with a name box and an address?

# Pause Menu

- Esc opens and closes the pause menu
- Esc closes the save list first if it is open
- The playing field can't be clicked while the pause menu is open
- Resume closes the pause menu
- Save saves the current game
- Load opens the [[#Save List]]
- Loading from the pause menu closes the pause menu
- Save and Load are only shown to the host (see [[Features/Multiplayer]])
- Settings opens [[#Settings]]
- Quit closes the game

- Should Quit go to the title screen first, with a separate quit to desktop?

# Save List

- Shows every save file
- Shows a message when there are no saves
- The Load button is enabled only once a save is selected
- Double-clicking or pressing Enter on a save loads it right away
- Back returns to the previous buttons

- What does each row show: file name, date, playtime, character name, location, a screenshot? Can saves be deleted or renamed here?

# Settings

- Game tab: only affects the current save, only the host can change it, and it can't be opened from the title screen
- Graphics tab: applies to all saves
- Sound tab: applies to all saves

- What goes in the Game tab: difficulty, permadeath, multiplayer rules, anything else? Can the host change it mid-game?
- Is there a Controls tab for rebinding keys?
- Are there language and accessibility options (text size, colourblind mode) planned?

# Character Creation

- Choose name
- Choose gender
- Choose age
- Choose [[Features/Characters#Species|species]]
- Choose [[Features/Characters#Class|class]]
- Appearance editor shows the portrait next to the sprite
- Appearance parts: hair, clothes, accessory (see [[Features/Characters#Appearance]])

- Do gender and age change anything beyond looks and dialogue, such as stats, skills or lifespan?
- Can the player pick traits, spend points or choose a background at creation?

# Game Screen

- Playing field
- Camera follows the player
- Tooltip
- Message log
- Hotbar with 10 slots
- Inventory with 50 slots
- Equipment slots, which depend on [[Features/Characters#Species|species]]
- On-screen pause menu button as an alternative to Esc

- What goes on the hotbar: items, skills, spells, techniques? Is it triggered by keys 1 to 0 or clicks?
- Is there a clock or date display, a minimap or a quest tracker?
- How are a party of up to 8 and other players shown: a party panel, HP bars over heads? Is there a hotkey for the settlement board?

# World Map Screen

- Opens when the player walks off the edge of a map
- Shows the world map
- Pause menu button

- What does the world map look like: a grid of maps, a graph of locations, a drawn overworld? Does it show danger, type and ownership of each map?
- Does picking a destination move instantly, or does the trip take time and have random events?
