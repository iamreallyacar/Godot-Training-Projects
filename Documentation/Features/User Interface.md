> How this is built: [[Implementation/User Interface]]

# Title Screen

- `TTL-1` New Game always creates a new save file (see [[Features/Save and Load]])
- `TTL-2` New Game opens [[#Character Creation]]
- `TTL-3` Load Game opens the [[#Save List]]
- `TTL-4` A "Let others join" checkbox lets others join the game started with New Game, Load Game or Resume (see [[Features/Multiplayer]])
- `TTL-5` Join Game connects to a host; the address box can be left empty to use the same computer
- `TTL-6` Resume continues the most recent save
- `TTL-7` Resume is disabled when there is no save
- `TTL-8` Settings opens the Graphics and Sound tabs of [[#Settings]]
- `TTL-9` Quit closes the game

- Should New Game ask for settings first, such as difficulty or permadeath?
- Should hosting and joining be part of one Multiplayer screen with a name box and an address?

# Pause Menu

- `PAU-1` Esc opens and closes the pause menu
- `PAU-2` Esc closes the save list first if it is open
- `PAU-3` The playing field can't be clicked while the pause menu is open
- `PAU-4` Resume closes the pause menu
- `PAU-5` Save saves the current game
- `PAU-6` Load opens the [[#Save List]]
- `PAU-7` Loading from the pause menu closes the pause menu
- `PAU-8` Save and Load are only shown to the host (see [[Features/Multiplayer]])
- `PAU-9` Settings opens [[#Settings]]
- `PAU-10` Quit closes the game
- `PAU-11` Return to Title leaves the game and goes back to the title screen


# Save List

- `SLS-1` Shows every save file name with its saved date and time
- `SLS-2` Shows a message when there are no saves
- `SLS-3` The Load button is enabled only once a save is selected
- `SLS-4` Double-clicking or pressing Enter on a save loads it right away
- `SLS-5` Back returns to the previous buttons

- Can saves be deleted or renamed in the save list?

# Settings

- `STN-1` Game tab: only affects the current save, only the host can change it, and it can't be opened from the title screen
- `STN-2` Graphics tab: applies to all saves
- `STN-3` Sound tab: applies to all saves

- What goes in the Game tab: difficulty, permadeath, multiplayer rules, anything else? Can the host change it mid-game?
- Is there a Controls tab for rebinding keys?
- Are there language and accessibility options (text size, colourblind mode) planned?

# Character Creation

- `CRC-1` Choose name
- `CRC-2` Choose gender
- `CRC-3` Choose age
- `CRC-4` Choose [[Features/Characters#Species|species]]
- `CRC-5` Choose [[Features/Characters#Class|class]]
- `CRC-6` Appearance editor shows the portrait next to the sprite
- `CRC-7` Appearance parts: hair, clothes, accessory (see [[Features/Characters#Appearance]])

- Do gender and age change anything beyond looks and dialogue, such as stats, skills or lifespan?
- Can the player pick traits, spend points or choose a background at creation?

# Game Screen

## World View

- `GSC-1` Playing field
- `GSC-2` The camera follows the player

## HUD Elements

- `GSC-3` Hotbar with 10 slots
- `GSC-4` Inventory with 100 slots
- `GSC-9` The inventory window opens and closes with the I key or an on-screen Inventory button
- `GSC-10` Clicking a slot selects it; Drop 1 or Drop All then drops from it onto your tile (see [[Features/Objects#Ground Items|GRD-5]])
- `GSC-5` Equipment slots, which depend on [[Features/Characters#Species|species]]
- `GSC-6` Tooltip
- `GSC-7` Message log
- `GSC-8` On-screen pause menu button as an alternative to Esc

- What goes on the hotbar: items, skills, spells, techniques? Is it triggered by keys 1 to 0 or clicks?
- Is there a clock or date display, a minimap or a quest tracker?
- How are a party of up to 8 and other players shown: a party panel, HP bars over heads? Is there a hotkey for the settlement board?

# World Map Screen

- `WMS-1` Opens when the player walks off the edge of a map
- `WMS-2` Shows the world map
- `WMS-3` Pause menu button

- What does the world map look like: a grid of maps, a graph of locations, a drawn overworld? Does it show danger, type and ownership of each map?
- Does picking a destination move instantly, or does the trip take time and have random events?
