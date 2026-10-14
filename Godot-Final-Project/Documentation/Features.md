# Differences from Elin

This project aims to solve a few problems and complexity of Elin to make development and maintenance easier

## Problems

| Problem                                                                                                              | Solution                                                                                                                                                                                                                                                                                                                                  |
| -------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Elin no native solution for multiplayer                                                                              | Only tick when a player makes an action. If one player is actively making actions whilst the other is idle, the idle player defaults to waiting                                                                                                                                                                                           |
| Elin's world is isometric so using arrow keys or wasd are not intuitive because the player ends up moving diagonally | Use regular square tiles without turning them by an angle                                                                                                                                                                                                                                                                                 |
| Player character and npc sprites don't match portrait which ruins immersion                                          | Map parts of sprites to parts of portraits. So a blue long hair on sprite will automatically give a blue long hair on portrait. Standardize portrait dimensions, like the face shape etc. To separate unique npcs, give them unique accessories on their portrait and sprite                                                              |
| Buildings can only have 1 floor                                                                                      | Make it so extremely expensive ladders can be purchased. Putting it against the wall indoors will create an identical space above. Putting ladders should also make mining any of the walls of the building impossible to simplify problems. Ladders can also not be mined unless the upper floor that it leads to is completely cleared. |
| Riding and Hosting (symbiosis) takes out the need to manage team battle strategies and adds complexity               | Don't implement these features                                                                                                                                                                                                                                                                                                            |

## Complexity

| Complexity                                                                                                                                                                                                            | Simplification                                                                                                                                                                                                                                                 |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Player sprite has different look for looking left right up and down, and animation for actions. However, npc characters don't and always face forward, except for non humanoids (they face the two diagonals forward) | The player character having directional sprites don't add much value to the game. All humanoid character sprites should only face forward. The non humanoids character sprites either face left or right since facing forward will look very awkward for them. |
| Each attribute like str or end affects a variety of different stats which adds a layer of complexity                                                                                                                  | Only use simple stats like str affecting attack damage                                                                                                                                                                                                         |
| Player character feat and npc character feat works differently                                                                                                                                                        | Player character and npc character should both have a similar progression system. Npc characters should be given an advantage in some other ways to encourage players recruiting allies                                                                        |
|                                                                                                                                                                                                                       |                                                                                                                                                                                                                                                                |

# Turn Handling and Speed

Example:
Speed: 100 - player 1
Energy Generation: 1.00 energy per tick
Speed: 200 - player 2
Energy Generation: 2.00 energy per tick
Speed: 200 - computer 1
Energy Generation: 2.00 energy per tick
Threshold: 100 energy for action
Loop:
	- Game ticks
	- List of all entities in scene with 100 or above energy
	- Organize entities from high energy to low energy, further sort by player 1 > player 2 > random computer sequence
	- Pass turn in order to all entities in the list

Game ticks to 50, player 2 and computer are on the list. Player 2 and computer are tied in terms of energy. Player 2 takes precedence and acts first. Player 2's energy is reduced to 0. Computer acts. Computer energy is reduced to 0.

Game ticks to 100, player 1, player 2, and computer are all tied. Player 1 takes precedence, acts, and reset energy to 0. Player 2 acts and reset energy to 0. Computer acts and reset energy to 0.


# User Interface

## Title Screen

- New Game - Creates a new game
- Load Game - Pulls up a list of save files
- Resume - Continues the latest save file
- Settings - Opens the settings screen
- Quit - Closes the game

## Pause Menu

- Accessible from inside the game by pressing esc

- Load Game
- Save
- Settings
- Quit

## Settings Menu

- Game - Only affects current save file, this setting is not accessible from the main menu. Only accessible by the host.
- Graphics
- Sound

## New Game

- Future implementation, current build should send the player straight into the world

- Character Creation
	- Name
	- Gender
	- Age
	- Species
	- Class
- Appearance Editor
	- Show portrait alongside sprite
	- Components:
		- Accessory
		- Hair
		- Clothes

## Game Screen

- Playing field
- Tooltip
- Logs
- Hotbar + Inventory + Equipment Slots
- Pause menu button

## World Map Screen

- Shown when a player walks off the border of a map
- World Map
- Settings Button

## Settings Screen

# Character

## Character Attributes

- HP, Max HP
- MP, Max MP
- Sta, Max Sta - Stamina
- Atk - Affects physical damage
- Def - Affects physical defence
- Acc - Accuracy
- Eva - Evasion rate
- Mag - Affects magical damage
- Mdf - Affects magical defence
- Spd - Speed, affects how quickly moves are made. Should be a very difficult attribute to increase

- Hunger, Max Hunger
- Sleep - Not sleeping for extended periods will temporarily lower stats like skill acquisition rate

- Level - Gained from performing actions (low priority)
- Trait points - Fixed amount gained every level, used for learning traits (low priority)

- Affinity - Affinity to the player. Unique to NPC only.

- Humiliation - Being defeated results in humiliation gauge increasing. When humiliation gauge crosses certain threshold, a percentage of stats will be temporarily lowered. Humiliation can be removed through defeating other opponents, or seeking therapy

## Personality Types

- Affects dialogues and humiliation effects
- Humble - Defeating others inflicts less humiliation on them, being defeated results in receiving less humiliation
- Brat - Defeating others inflicts more humiliation on them, being defeated results in receiving more humiliation
- Tsundere
- Deredere

## Skills

- Production Skills
	- Crafting
	- Carpentry
	- Stonework
	- Blacksmithing
	- Cooking
- Collection Skills
	- Gathering
	- Mining
	- Digging
- Combat Skills
	- Two handed
	- Dual wield
	- Shield

### Equipment Slots

- Humanoid
	- Head
	- Chest
	- Legs
	- Feet
	- Back
	- Neck
	- Ring × 2
	- Hand × 2
- Animal???
- Bird???
- Insect???
- Arachnid???
### Status Effects (Low Priority)

- ???

### Species

- Humanoid
	- Human (High Priority)
	- Elf
	- Dwarf
- Animals
	- Pig
	- ???
- Bird
	- Chicken
	- ???
- Insects
	- Ant
	- ???
- Arachnid
	- Spider
	- ???

- Species category affects available equipment slots
- Species affects appearance options

# Base Building/Management

## Base Attributes

- Size

## Production Queuing

- User can queue production at any production station
- User can assign production stations to residents through the home management board
- Residents assigned to the production station will expend their stamina to work on queued jobs

## Storage

- Share - whether residents can interact with the storage container
- Filter - what kind of items can enter
- Priority - which container to dump items into first

## Object Types

- Utilities
	- Production stations
		- Crafting station
		- Carpentry station
		- Stonework station
		- Blacksmith station
		- Cooking station
	- Storage Containers
		- Chest
	- Home Management Utilities
		- Home Management Board
- Building components - Walls, doors, ladders
	- Wall
	- Door
	- Ladder
- Tools
	- Axe
	- Pickaxe
	- Shovel
- Equipments
	- Sword
	- Shield
	- Helmet
	- Chest plate
	- Leggings
	- Boots
	- Necklace
	- Ring
	- Cape
- Currency
	- Moni

# Controls

- Full mouse control + optional keyboard shortcuts
- Auto pathfinding by clicking on destination tile

# Inventory

- 27 slots
- Right of screen

# Combat

- Auto combat
- Targeting Preference:
	- Target lowest HP first
	- Target closest first
- Damage Preference:
	- Melee: Always prefer melee
	- Ranged: Always prefer ranged
	- Adaptive: Melee when close, Ranged when far
	- Spell: Always use spells

# Building

- 

# Dungeons

- Static Dungeons
- Randomly Generated Dungeons
- Dungeon reset mechanics: ?

# Uncategorized

- Action permissions are unified for most land
- Building and breaking is allowed everywhere
- Copulation with the player character requires the player to play a taiko drum game, percentage of perfect/good/bad/miss determines the conceiving success rate and affinity changes. Copulation always results in an egg of either race involved

# Allies, Enemies, Neutral

- Allies will have their names in green
- Enemies will have their names in red
- Neutral NPC will have their names in white

# Residents, Livestock

# Goddesses

# Humiliation

# Slave/Master
