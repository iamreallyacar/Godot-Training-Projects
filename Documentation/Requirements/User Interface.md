# Title Screen

| ID     | Requirements                                                                                | Priority    |
| ------ | ------------------------------------------------------------------------------------------- | ----------- |
| TTL-1  | Title screen has a New Game button                                                          | Implemented |
| TTL-2  | Title screen has a Load Game button                                                         | Implemented |
| TTL-3  | Title screen has a Host Game button                                                         | Implemented |
| TTL-4  | Title screen has a Join Game button                                                         | Implemented |
| TTL-5  | Title screen has a Settings button                                                          | Implemented |
| TTL-6  | Title screen has an Exit button                                                             | Implemented |
| TTL-7  | Title screen has a Test Map button for developers                                           | Implemented |
| TTL-8  | Title screen buttons are left-clickable                                                     | Implemented |
| TTL-9  | Pressing Esc on the Title screen exits the game                                             | Implemented |
| TTL-10 | A confirmation prompt is shown before exiting the game from the title screen or pause menu  | Implemented |

# Pause Menu

| ID     | Requirements                                                                                               | Priority    |
| ------ | ---------------------------------------------------------------------------------------------------------- | ----------- |
| PAU-1  | Pressing Esc toggles the Pause Menu open and closed                                                        | Implemented |
| PAU-2  | Opening the pause menu does not pause game logic                                                           | Implemented |
| PAU-3  | Opening the pause menu stops the character from acting and stops time                                      | Implemented |
| PAU-4  | Pause Menu has a Resume button                                                                             | Implemented |
| PAU-5  | Pause Menu has a Save Game button                                                                          | Implemented |
| PAU-6  | Pause Menu has a Load Game button                                                                          | Implemented |
| PAU-7  | Pause Menu has a Settings button                                                                           | Implemented |
| PAU-8  | Pause Menu has an Exit to Title button                                                                     | Implemented |
| PAU-9  | Pause Menu has an Exit to Desktop button                                                                   | Implemented |
| PAU-10 | Host controls are inside the pause menu (see [[Requirements/Multiplayer#Host Controls]])                    | Implemented |
| PAU-11 | Clicking Save Game, Load Game, or Settings from the Pause Menu opens a sub-window with a back button       | Implemented |

# Save List

| ID    | Requirements                                                                                 | Priority    |
| ----- | -------------------------------------------------------------------------------------------- | ----------- |
| SLS-1 | Shows all saves sorted with the most recent at the top                                       | Implemented |
| SLS-2 | Each entry shows save name, character name, time played, and real-world date and time        | Implemented |
| SLS-3 | Clicking a save selects it, showing its details on the side                                  | Implemented |
| SLS-4 | Double clicking a save loads it directly                                                     | Implemented |
| SLS-5 | Delete button with a confirmation popup to delete the selected save                          | Implemented |
| SLS-6 | Rename button to rename the selected save                                                    | Implemented |

# Settings

| ID    | Requirements                                                      | Priority    |
| ----- | ----------------------------------------------------------------- | ----------- |
| STN-1 | Settings window has a Back button that returns to the previous menu | Implemented |
| STN-2 | Audio settings: Master, Music, and Sound Effects volume sliders   | Implemented |
| STN-3 | Display settings: Fullscreen toggle and Resolution dropdown       | Implemented |
| STN-4 | Settings are saved across game sessions                           | Implemented |

# Character Creation

| ID    | Requirements                                                                                           | Priority    |
| ----- | ------------------------------------------------------------------------------------------------------ | ----------- |
| CRC-1 | Character creation has an appearance editor (see [[Requirements/Characters#Appearance]])               | Low         |
| CRC-2 | Players choose a name                                                                                  | Implemented |
| CRC-3 | Players choose a gender                                                                                | Low         |
| CRC-4 | Players choose a species (see [[Requirements/Characters#Species]])                                      | Implemented |
| CRC-5 | Players choose a class (see [[Requirements/Characters#Class]])                                          | Implemented |
| CRC-6 | Players can customize their starting traits using trait points (see [[Requirements/Characters#Traits]]) | Medium      |
| CRC-7 | A Confirm button finishes character creation and starts the game                                       | Implemented |

# Game Screen

## World View

| ID    | Requirements                                           | Priority    |
| ----- | ------------------------------------------------------ | ----------- |
| GSC-1 | The screen displays the current map and characters     | Implemented |
| GSC-2 | The camera centers on and follows the player character | Implemented |

## HUD

| ID     | Requirements                                                                           | Priority    |
| ------ | -------------------------------------------------------------------------------------- | ----------- |
| GSC-3  | A Tool Belt with 10 slots dedicated exclusively to tools                               | Medium      |
| GSC-4  | Equipment slots match the character's species (see [[Requirements/Characters#Species]]) | Implemented |
| GSC-5  | Hovering over an item shows a tooltip with its name, type, and stats                   | Implemented |
| GSC-6  | Hovering over an item shows its description in the tooltip                             | Medium      |
| GSC-7  | A Message Log displays combat events                                                   | Implemented |
| GSC-8  | A Message Log displays dialogue                                                        | Medium      |
| GSC-9  | A Message Log displays world announcements                                             | Medium      |
| GSC-10 | An on-screen button can open the Pause Menu                                            | Implemented |
| GSC-11 | The HUD shows clock time, day of the week, and date                                    | Medium      |
| GSC-12 | A health bar displays HP and Max HP                                                    | Implemented |

## Info Hub

The info hub displays info about the character on the hovered tile.

| ID     | Requirements                                                                                                          | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| GSC-13 | Positioned at the top-center of the screen                                                                            | Implemented |
| GSC-14 | Shows the name, team, and current HP of the character on the hovered tile                                             | Implemented |
| GSC-15 | Updates with mouse position and hides when hovering over empty tiles                                                  | Implemented |
| GSC-16 | When multiple characters share a tile, shows them in order: Hostile, Neutral, Friendly, Player                        | Implemented |
| GSC-17 | When multiple characters share a tile, shows a count (e.g. "+2 more")                                                 | Implemented |
| GSC-18 | Scrolling the mouse wheel cycles through characters on the tile                                                       | Low         |

## Inventory Window

| ID     | Requirements                                                                                                                | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------------- | ----------- |
| GSC-19 | Inventory has 100 slots                                                                                                     | Implemented |
| GSC-20 | The Inventory Window toggles open and closed with 'I' or the HUD button                                                     | Implemented |
| GSC-21 | Left-clicking an occupied inventory slot picks up the item onto the cursor (see `GSC-23`)                                   | Implemented |
| GSC-22 | Drop 1 and Drop All buttons drop items from the cursor-held stack onto the player's tile (see `GRD-5`)                       | Implemented |
| GSC-23 | Left-clicking an item in inventory picks it up on the cursor                                                                | Implemented |
| GSC-24 | Left-clicking a slot while holding an item places, swaps, or merges stacks                                                   | Implemented |
| GSC-25 | Left-clicking an equipment slot with an item equips it; clicking an equipped slot un-equips it to the cursor                 | Implemented |
| GSC-26 | Closing the inventory puts held items back into inventory                                                                   | Implemented |
| GSC-27 | Clicking outside the inventory window or clicking Drop drops the held item onto the player's tile, taking one turn (see `GRD-5`) | Implemented |
| GSC-28 | Right-clicking an item in the inventory triggers that item's primary function                                               | Medium      |
| GSC-29 | Right-clicking weapons, shields, or armour equips the item and swaps with existing equipment                                | Medium      |
| GSC-30 | Right-clicking food consumes the item                                                                                        | Medium      |
| GSC-31 | Right-clicking building parts or furniture causes the character to grab it as carried furniture (see `BLD-5`)                | Implemented |
| GSC-32 | Middle-clicking an item in the inventory opens a context menu with secondary actions                                        | Medium      |
| GSC-33 | Middle-clicking food in the inventory provides an option to grab it as a carried item for gifting (see `MOV-14`)            | Medium      |
| GSC-34 | Middle-clicking building parts or furniture in the inventory provides an option to grab it as a carried item                | Medium      |
| GSC-35 | Grabbing an item or furniture does not close the inventory window                                                           | Medium      |

## Tool Belt

| ID     | Requirements                                                                                          | Priority |
| ------ | ----------------------------------------------------------------------------------------------------- | -------- |
| GSC-36 | Left-clicking a tool onto a Tool Belt slot assigns it to that slot                                    | Medium   |
| GSC-37 | Right-clicking an inactive tool slot in the Tool Belt holds that tool in hand (see `TLS-4`)            | High     |
| GSC-38 | Right-clicking the active tool slot in the Tool Belt holsters the held tool, returning to empty hands | High     |
| GSC-39 | Right-clicking a different tool slot in the Tool Belt switches directly to holding that tool          | High     |
| GSC-40 | Right-clicking a tool inside the inventory window directly holds that tool                           | High     |

# World Map Screen

On the world map, hovering over entities is disabled, and the Info Hub displays the Danger rating of the player's current tile.

| ID    | Requirements                                                                                | Priority    |
| ----- | ------------------------------------------------------------------------------------------- | ----------- |
| WMS-1 | The world map screen displays the player position coordinates                               | Implemented |
| WMS-2 | The world map screen displays the current biome and region name                             | Implemented |
| WMS-3 | The on-screen Pause Menu button remains accessible on the world map                         | Implemented |
| WMS-4 | The Inventory Window button remains accessible on the world map                             | Implemented |
| WMS-5 | Hovering over tiles displays an enter prompt icon for local maps                            | Implemented |
| WMS-6 | The Info Hub displays the Danger rating of the player's current tile on the world map       | Implemented |
| WMS-7 | A Minimap toggle button is available on the world map HUD                                   | Medium      |
