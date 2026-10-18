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

- Should hosting and joining be part of one Multiplayer screen with a name box and an address?
- Does a joining player need a name or profile before connecting?
- Is there a title or logo, background art and music planned?
- Should New Game ask for settings first, such as difficulty or permadeath?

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
- Because the game is turn based, what does "pause" do to other players in multiplayer?
- Should the pause menu show anything else: controls, help, a character sheet, the current save name?

# Save List

- Shows every save file
- Shows a message when there are no saves
- The Load button is enabled only once a save is selected
- Double-clicking or pressing Enter on a save loads it right away
- Back returns to the previous buttons

- What does each row show: file name, date, playtime, character name, location, a screenshot?
- How are saves sorted: newest first, oldest first, by name?
- Can saves be deleted or renamed here?
- Should there be a confirmation before loading when there are unsaved changes?

# Settings

- Game tab: only affects the current save, only the host can change it, and it can't be opened from the title screen
- Graphics tab: applies to all saves
- Sound tab: applies to all saves

- What goes in the Game tab: difficulty, permadeath, multiplayer rules, anything else?
- What goes in Graphics: resolution, fullscreen, UI scale?
- What goes in Sound: master, music and effects volumes?
- Is there a Controls tab for rebinding keys?
- Is there a language option, and are other languages planned?
- Are there accessibility options such as text size or colourblind mode?

# Character Creation

- Choose name
- Choose gender
- Choose age
- Choose [[Features/Characters#Species|species]]
- Choose [[Features/Characters#Class|class]]
- Appearance editor shows the portrait next to the sprite
- Appearance parts: hair, clothes, accessory (see [[Features/Characters#Appearance]])

- What choices exist for gender, and does it do more than change looks?
- What does age do mechanically: stats, skills, lifespan?
- Can the player pick traits, spend points or choose a background at creation?
- Is there a randomise button?
- In multiplayer, does every joining player go through character creation?
- Can the creation choices be changed later, for example at a mirror or a barber?
- Should the creation screen explain what each species and class gives?

# Game Screen

- Playing field
- Camera follows the player
- Tooltip
- Message log
- Hotbar with 10 slots
- Inventory with 50 slots
- Equipment slots, which depend on [[Features/Characters#Species|species]]
- On-screen pause menu button as an alternative to Esc

- What does the tooltip show for characters, items and tiles?
- What goes in the message log, and can it be filtered (combat, trade, system)?
- What goes on the hotbar: items, skills, spells, techniques? Is it triggered by keys 1 to 0 or clicks?
- Is the inventory limited by 50 slots only, or also by weight?
- Where are HP, Qi, stamina, hunger and sleep shown?
- Is there a clock or date display, a minimap or a quest tracker?
- Is there a party panel for other characters and a hotkey for the settlement board?
- Are other characters' HP bars shown over their heads?
- In multiplayer, how are other players' names and status shown?

# World Map Screen

- Opens when the player walks off the edge of a map
- Shows the world map
- Pause menu button

- What does the world map look like: a grid of maps, a graph of locations, a drawn overworld?
- Does picking a destination move instantly, or does the trip take time and have random events?
- In multiplayer, does the whole party travel together, or can members split up?
- Does the world map show danger, type and ownership of each map?
- Can the player return to the previous map by walking back off the edge?
