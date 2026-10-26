# Title Screen

| ID     | Requirements                                                                                                   | Priority    |
| ------ | -------------------------------------------------------------------------------------------------------------- | ----------- |
| TTL-1  | New Game assigns a new save slot with the next available number (see [[Requirements/Save and Load]])           | Implemented |
| TTL-2  | New Game opens character creation for the host (see `JON-8`)                                                   | Implemented |
| TTL-3  | Load Game opens the Save List                                                                                  | Implemented |
| TTL-4  | The "Let others join" checkbox allows other players to connect (see [[Requirements/Multiplayer]])              | Implemented |
| TTL-5  | Join Game connects to the entered host IP address (see `JON-2`)                                                | Implemented |
| TTL-6  | Resume loads the most recent save file                                                                         | Implemented |
| TTL-7  | The Resume button is disabled when there are no saves                                                         | Implemented |
| TTL-8  | Settings opens the Settings menu with Graphics and Sound tabs                                                  | Medium      |
| TTL-9  | Quit closes the game                                                                                           | Implemented |
| TTL-10 | New Game immediately creates and writes the save file to disk upon starting                                    | Low         |

# Pause Menu

| ID     | Requirements                                                                                  | Priority    |
| ------ | --------------------------------------------------------------------------------------------- | ----------- |
| PAU-1  | Escape opens and closes the Pause Menu                                                        | Implemented |
| PAU-2  | Escape closes open sub-windows (like the Save List) before closing the Pause Menu             | Implemented |
| PAU-3  | The game map cannot be clicked while the Pause Menu is open                                   | Implemented |
| PAU-4  | Resume closes the Pause Menu                                                                  | Implemented |
| PAU-5  | Save overwrites the current save file                                                         | Implemented |
| PAU-6  | Load opens the Save List                                                                      | Implemented |
| PAU-7  | Loading a save from the Pause Menu closes the menu once loaded                                | Implemented |
| PAU-8  | Save and Load are only visible to the host (see `HST-1`)                                      | Implemented |
| PAU-9  | Settings opens the full Settings menu, including the Game tab                                 | Medium      |
| PAU-10 | Quit warns of unsaved changes and closes the game                                             | Implemented |
| PAU-11 | Return to Title warns of unsaved changes and returns to the Title Screen                      | Implemented |

# Save List

| ID    | Requirements                                                                  | Priority    |
| ----- | ----------------------------------------------------------------------------- | ----------- |
| SLS-1 | The Save List shows every save file in the saves folder                       | Implemented |
| SLS-2 | Shows an empty message when there are no saves                               | Implemented |
| SLS-3 | The Load button is disabled until a save is selected                          | Implemented |
| SLS-4 | Double-clicking or pressing Enter on a save loads it                          | Implemented |
| SLS-5 | Back closes the Save List and returns to the previous menu                   | Implemented |
| SLS-6 | Each save entry shows its date and time alongside the file name               | Implemented |

# Settings

| ID    | Requirements                                                                                  | Priority |
| ----- | --------------------------------------------------------------------------------------------- | -------- |
| STN-1 | The Game tab has world and gameplay options for the current save (host only, see `HST-2`)     | Low      |
| STN-2 | The Game tab cannot be opened from the Title Screen                                           | Low      |
| STN-3 | The Graphics tab has display options that apply to all saves                                  | Medium   |
| STN-4 | The Sound tab has volume options that apply to all saves                                      | Medium   |

# Character Creation

| ID    | Requirements                                                                                   | Priority    |
| ----- | ---------------------------------------------------------------------------------------------- | ----------- |
| CRC-1 | Name input field                                                                               | Implemented |
| CRC-2 | Gender selection                                                                               | Low         |
| CRC-3 | Age selection                                                                                  | Low         |
| CRC-4 | Species selection (see [[Characters-Old#Species|Species]])                                     | Implemented |
| CRC-5 | Class selection (see [[Characters-Old#Class|Class]])                                           | Implemented |
| CRC-6 | The appearance editor shows the character portrait next to the sprite preview                 | Low         |
| CRC-7 | Appearance options include hair, clothing, and accessories (see [[Characters-Old#Appearance]]) | Low         |

# Game Screen

## World View

| ID    | Requirements                                                  | Priority    |
| ----- | ------------------------------------------------------------- | ----------- |
| GSC-1 | The screen displays the current map and characters            | Implemented |
| GSC-2 | The camera centers on and follows the player character        | Implemented |

## HUD

| ID     | Requirements                                                                              | Priority    |
| ------ | ----------------------------------------------------------------------------------------- | ----------- |
| GSC-3  | A Tool Belt with 10 slots dedicated exclusively to tools                                  | Medium      |
| GSC-5  | Equipment slots match the character's species (see [[Characters-Old#Species|Species]])    | Implemented |
| GSC-6  | Hovering over an item shows a tooltip with its name, type, and stats                      | Implemented |
| GSC-25 | Hovering over an item shows its description in the tooltip                                | Medium      |
| GSC-7  | A Message Log displays combat events                                                      | Implemented |
| GSC-26 | A Message Log displays dialogue                                                           | Medium      |
| GSC-27 | A Message Log displays world announcements                                                | Medium      |
| GSC-8  | An on-screen button can open the Pause Menu                                               | Implemented |
| GSC-11 | The HUD shows clock time, day of the week, and date                                       | Medium      |
| GSC-13 | A health bar displays HP and Max HP                                                       | Implemented |

## Info Hub

The info hub displays info about the character on the hovered tile.

| ID     | Requirements                                                                                                          | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| GSC-14 | Positioned at the top-center of the screen                                                                            | Implemented |
| GSC-15 | Shows the name, team, and current HP of the character on the hovered tile                                             | Implemented |
| GSC-16 | Updates with mouse position and hides when hovering over empty tiles                                                  | Implemented |
| GSC-17 | When multiple characters share a tile, shows them in order: Hostile, Neutral, Friendly, Player                        | Implemented |
| GSC-18 | When multiple characters share a tile, shows a count (e.g. "+2 more")                                                 | Implemented |
| GSC-19 | Scrolling the mouse wheel cycles through characters on the tile                                                       | Low         |

## Inventory Window

| ID     | Requirements                                                                                                                | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------------- | ----------- |
| GSC-4  | Inventory has 100 slots                                                                                                     | Implemented |
| GSC-9  | The Inventory Window toggles open and closed with 'I' or the HUD button                                                     | Implemented |
| GSC-10 | Left-clicking an occupied inventory slot picks up the item onto the cursor (see `GSC-20`)                                   | Implemented |
| GSC-12 | Drop 1 and Drop All buttons drop items from the cursor-held stack onto the player's tile (see `GRD-5`)                       | Implemented |
| GSC-20 | Left-clicking an item in inventory picks it up on the cursor                                                                | Implemented |
| GSC-21 | Left-clicking a slot while holding an item places, swaps, or merges stacks                                                   | Implemented |
| GSC-22 | Left-clicking an equipment slot with an item equips it; clicking an equipped slot un-equips it to the cursor                 | Implemented |
| GSC-23 | Closing the inventory puts held items back into inventory                                                                   | Implemented |
| GSC-24 | Clicking outside the inventory window or clicking Drop drops the held item onto the player's tile, taking one turn (see `GRD-5`) | Implemented |
| GSC-28 | Right-clicking an item in the inventory triggers that item's primary function                                               | Medium      |
| GSC-29 | Right-clicking weapons, shields, or armour equips the item and swaps with existing equipment                                | Medium      |
| GSC-30 | Right-clicking food consumes the item                                                                                        | Medium      |
| GSC-31 | Right-clicking building parts or furniture causes the character to grab it as carried furniture (see `BLD-5`)                | Implemented |
| GSC-32 | Middle-clicking an item in the inventory opens a context menu with secondary actions                                        | Medium      |
| GSC-33 | Middle-clicking food in the inventory provides an option to grab it as a carried item for gifting (see `MOV-14`)            | Medium      |
| GSC-34 | Middle-clicking building parts or furniture in the inventory provides an option to grab it as a carried item                | Medium      |
| GSC-35 | Grabbing an item or furniture does not close the inventory window                                                           | Medium      |

## Tool Belt

| ID     | Requirements                                                                                                   | Priority |
| ------ | -------------------------------------------------------------------------------------------------------------- | -------- |
| GSC-36 | Left-clicking a tool onto a Tool Belt slot assigns it to that slot                                             | Medium   |
| GSC-37 | Right-clicking an inactive tool slot in the Tool Belt holds that tool in hand (see `TLS-4`)                     | High     |
| GSC-38 | Right-clicking the active tool slot in the Tool Belt holsters the held tool, returning to empty hands          | High     |
| GSC-39 | Right-clicking a different tool slot in the Tool Belt switches directly to holding that tool                   | High     |
| GSC-40 | Right-clicking a tool inside the inventory window directly holds that tool                                    | High     |

# World Map Screen

On the world map, hovering over entities is disabled, and the Info Hub displays the Danger rating of the player's current tile.

| ID    | Requirements                                                                                | Priority    |
| ----- | ------------------------------------------------------------------------------------------- | ----------- |
| WMS-1 | Opens when walking off the edge of a map (see `WLM-2`)                                      | Implemented |
| WMS-2 | Displays the world map tiles                                                                | Implemented |
| WMS-3 | Has a pause button to access save and load options                                          | Implemented |
| WMS-4 | Displays settlements on the world map                                                       | Medium      |
| WMS-5 | Pause menu provides access to settings                                                      | Medium      |
| WMS-6 | On the world map, the Info Hub displays the Danger rating of the player's current tile      | Implemented |
| WMS-7 | On the world map, hovering over players or NPCs does not display their info in the Info Hub | Implemented |
