# Player, NPC, Character

- A player is an instance of a character controlled by the player
- An NPC is an instance of a character controlled by the computer
- Characters have a species and class resource

# Character

## Attributes

Combat Stats
- HP, Max HP - Health: 100
- MP, Max MP - Mana: 100
- Atk - Affects physical damage: 10
- Def - Affects physical defence: 10
- Acc - Accuracy: 10
- Eva - Evasion rate: 10
- Mag - Magic Damage: 10
- Mdf - Magic Defence: 10
- Spd - Speed: 100

Survival Stats
- Stamina, Max Stamina: 100
- Hunger, Max Hunger: 100
- Sleep, Max Sleep: 100

Progression Stats
- Exp
- Level
- Trait Points

Others
- Affinity: -infinite to infinite, unique to NPCs
- Humiliation: 0 to 100

## Skills

- Production Skills: For player character affects item quality at the production stations and learnable recipes
	- Crafting
	- Carpentry
	- Stonework
	- Blacksmithing
	- Cooking
- Collection Skills
	- Foraging
	- Chopping
	- Mining
	- Digging
- Combat Skills
	- Two handed
	- Dual wield
	- Shield

- Non combat skill implication for NPCs?
	- Foraging - NPC can probably forage wild plants and bring them to storage chest?
	- Chopping - NPC can probably chop tree and bring them to storage chest?
	- Mining - NPC can probably mine stone and ore, and bring them to storage chest?
	- Digging - NPC can probably dig up dirt and bring them to storage chest?
	- How will NPC decide between different work options?
	- NPC automatically requesting item upgrades?

## Traits

- Fixed stat improvements
- Unique properties

## Memory of Defeat

- Unique to player characters
- Being defeated by a unique NPC in combat will add the NPC to memory of defeat
- NPC can be added up to 5 times, once for each defeat
- Each defeat reduces damage dealt to the NPC by 20% and increases damage taken from the NPC by 20%, up to 100% for both

## Equipment Slots

- Humanoid???
- Animal???
- Bird???
- Insect???
- Arachnid???
## Status Effects (Low Priority)

- ???

## Personality Types

- Affects dialogues and humiliation effects
- Humble - Defeating others inflicts less humiliation on them, being defeated results in receiving less humiliation
- Brat - Defeating others inflicts more humiliation on them, being defeated results in receiving more humiliation

## Species

- Humanoid
	- Human
	- Elf
	- Dwarf
- Animals
- Bird
- Insects
- Arachnid

- Species category affects:
	- Equipment slots
	- Starting skills
	- Starting stats
	- Appearance options

## Class

- Farmer

- Class affects
	- Starting stats
	- Starting skills
	- Starting traits