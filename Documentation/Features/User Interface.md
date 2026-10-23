# Title Screen

- `TTL-1` New Game always creates a new save file (see [[Features/Save and Load]]) - [Implemented]
- `TTL-2` New Game opens [[#Character Creation]] - [Implemented]
- `TTL-3` Load Game opens the [[#Save List]] - [Implemented]
- `TTL-4` A "Let others join" checkbox lets others join the game started with New Game, Load Game or Resume (see [[Features/Multiplayer]]) - [Implemented]
- `TTL-5` Join Game connects to a host at the typed address (see `JON-2`) - [Implemented]
- `TTL-6` Resume continues the most recent save - [Implemented]
- `TTL-7` Resume is disabled when there is no save - [Implemented]
- `TTL-8` Settings opens the Graphics and Sound tabs of [[#Settings]] - [Medium]
- `TTL-9` Quit closes the game - [Implemented]

# Pause Menu

- `PAU-1` Esc opens and closes the pause menu - [Implemented]
- `PAU-2` Esc closes the save list first if it is open - [Implemented]
- `PAU-3` The playing field can't be clicked while the pause menu is open - [Implemented]
- `PAU-4` Resume closes the pause menu - [Implemented]
- `PAU-5` Save saves the current game - [Implemented]
- `PAU-6` Load opens the [[#Save List]] - [Implemented]
- `PAU-7` Loading from the pause menu closes the pause menu - [Implemented]
- `PAU-8` Save and Load are only shown to the host (see `HST-1`) - [Implemented]
- `PAU-9` Settings opens [[#Settings]] - [Medium]
- `PAU-10` Quit closes the game - [Implemented]
- `PAU-11` Return to Title leaves the game and goes back to the title screen - [Implemented]

# Save List

- `SLS-1` Shows every save file name - [Implemented]
- `SLS-6` Shows each save's saved date and time - [Implemented]
- `SLS-2` Shows a message when there are no saves - [Implemented]
- `SLS-3` The Load button is enabled only once a save is selected - [Implemented]
- `SLS-4` Double-clicking or pressing Enter on a save loads it right away - [Implemented]
- `SLS-5` Back returns to the previous buttons - [Implemented]

# Settings

- `STN-1` Game tab: only affects the current save (only the host can change it, see `HST-2`) - [Low]
- `STN-4` The Game tab can't be opened from the title screen - [Low]
- `STN-2` Graphics tab: applies to all saves - [Medium]
- `STN-3` Sound tab: applies to all saves - [Medium]

# Character Creation

- `CRC-1` Choose name - [Implemented]
- `CRC-2` Choose gender - [Low]
- `CRC-3` Choose age - [Low]
- `CRC-4` Choose [[Features/Characters#Species|species]] - [Implemented]
- `CRC-5` Choose [[Features/Characters#Class|class]] - [Implemented]
- `CRC-6` Appearance editor shows the portrait next to the sprite - [Low]
- `CRC-7` Appearance parts: hair, clothes, accessory (see [[Features/Characters#Appearance]]) - [Low]

# Game Screen

## World View

- `GSC-1` Playing field - [Implemented]
- `GSC-2` The camera follows the player - [Implemented]

## HUD Elements

- `GSC-3` Hotbar with 10 slots - [Medium]
- `GSC-5` Equipment slots, which depend on [[Features/Characters#Species|species]] - [Implemented]
- `GSC-6` Tooltip - [Implemented]
- `GSC-7` Message log - [Implemented]
- `GSC-8` On-screen pause menu button as an alternative to Esc - [Implemented]
- `GSC-11` A display of the time, the day of the week and the date - [Medium]
- `GSC-13` A health bar on the HUD shows the player's current HP and Max HP - [Implemented]

## Info Hub

The info hub shows information about whatever the mouse is over. For now that is mainly NPCs; it can show more kinds of information later.

- `GSC-14` An info hub at the top centre of the screen - [Implemented]
- `GSC-15` The info hub shows the name, team and HP of the character under the mouse - [Implemented]
- `GSC-16` The info hub only follows the mouse, and hides when the mouse is over nothing - [Implemented]
- `GSC-17` When several characters share the hovered tile, the info hub shows the most important one: enemy first, then Neutral, then Friendly or Player - [Implemented]
- `GSC-18` When several characters share the hovered tile, the info hub notes how many others there are (e.g. "+2 more") - [Implemented]
- `GSC-19` The scroll wheel cycles through the characters on the hovered tile in the info hub - [Low]

## Inventory Window

- `GSC-4` Inventory with 100 slots - [Implemented]
- `GSC-9` The inventory window opens and closes with the I key or an on-screen Inventory button - [Implemented]
- `GSC-10` Clicking a slot selects it - [Implemented]
- `GSC-12` Drop 1 or Drop All drops from the selected slot onto your tile (see `GRD-5`) - [Implemented]
- `GSC-20` Clicking an item attaches its stack to the mouse cursor to move it - [Implemented]
- `GSC-21` Clicking an inventory slot while holding an item places, swaps, or merges it into that slot - [Implemented]
- `GSC-22` Clicking an equipment slot with a valid item equips it; clicking an equipped slot picks it up - [Implemented]
- `GSC-23` Closing the inventory window returns any item held on the cursor back to the inventory - [Implemented]
- `GSC-24` Clicking outside the inventory window or clicking Drop drops the held item onto your tile, costing one turn (see `GRD-5`) - [Implemented]

# World Map Screen

- `WMS-1` Opens when the player walks off the edge of a map (see `WLM-2`) - [Implemented]
- `WMS-2` Shows the world map - [Implemented]
- `WMS-3` Pause menu button - [Implemented]
