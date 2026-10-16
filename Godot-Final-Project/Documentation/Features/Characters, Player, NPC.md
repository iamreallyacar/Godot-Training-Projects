# Player, NPC, Character

- A player is an instance of a character controlled by the player
- An NPC is an instance of a character controlled by the computer
- Characters have a species and class resource

# Character

## Attributes

Combat Stats
- HP, Max HP - Health
- MP/Qi, Max MP/Qi - Mana/Qi
- Atk - Affects physical damage
- Def - Affects physical defence
- Acc - Accuracy
- Eva - Evasion rate
- Mag - Magic Damage
- Mdf - Magic Defence
- Spd - Speed

Survival Stats
- Stamina, Max Stamina
- Hunger, Max Hunger
- Sleep, Max Sleep

Progression Stats
- Cultivation (gained from reading manual)
- Exp
- Level
- Trait Points

Element Affinity
- Fire
- Water
- Earth
- Metal
- Wood

Others
- Affinity: -infinite to infinite, unique to NPCs
- Humiliation: 0 to 100
- Karma: -100 to 100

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