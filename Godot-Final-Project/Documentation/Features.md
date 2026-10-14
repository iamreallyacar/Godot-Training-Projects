# Features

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

# World and Time

In Elin, the world time is always scaled to the player so having more speed won't let you do more things in a day but I want to change that. In Elin roughly 100 player turns makes up 1 hour. 24 hours takes 2,400 player turns.

turns per hour is proportional to speed
Since 100 speed is 100 turns per hour, 200 speed should be 200 turns per hour.

Set a separate global clock that accumulates energy at 100 speed. An hour passes every time it consumes 100 turns.

# User Interface

## Title Screen (partial)

- New Game - New Game button is currently implemented such that it sends the player straight into a static 10 x 10 field (partial)
- Load Game - Load Game not functional yet
- Resume - Resume not functional yet
- Settings - Settings not functional yet
- Quit - Quit button is implemented to directly shutdown the game (complete)

## Pause Menu (partial)

- Resume (complete)
- Load - Currently only loads player position (partial)
- Save - Currently only says player position (partial)
- Settings - Settings not functional yet
- Quit (complete)

## Settings (not implemented)

Tabs
- Game
	- Should only affects current save file, this setting should not be accessible from the main menu
	- Should only be accessible by the host
- Graphics
	- Global
- Sound
	- Global

## New Game (partial)

- Current implementation only sends the player into a static map

## Character Creation Screen (not implemented)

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

## Game Screen (partial)

- Playing field (partial)
- Tooltip
- Logs
- Hotbar
- Inventory
- Equipment Slots
- Pause menu button (partial)

## World Map Screen (not implemented)

- Shown when a player walks off the border of a map
- World Map
- Pause menu button

# Player vs NPC

- A player is an instance of a character controlled by the player
- An NPC is an instance of a character controlled by the computer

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
- Should always lock onto the target the user clicked first and then follow targeting preference
- Targeting Preference:
	- Target lowest HP first
	- Target lowest HP percentage
	- Target closest first
- Chase Preference:
	- Chase after target
	- Switch target if out of range
	- Stop actions if target is out of range
- Damage Preference:
	- Melee: Always prefer melee
	- Ranged: Always prefer ranged
	- Adaptive: Melee when close, Ranged when far
	- Spell: Always use spells

# Building

Wall
Door classified under wall
Ladder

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
