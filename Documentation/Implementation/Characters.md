> Player-facing requirements: [[Features/Characters]]

Files: `scenes/characters/character.tscn`, `scripts/characters/character.gd`, `scripts/entities/entity.gd`, `resources/species_resource.gd`, `resources/class_resource.gd`, `data/species/`, `data/classes/`

# Character Basics

## Character Control

- [x] `CHR-1, CHR-2` Players and NPCs use the same scene (`character.tscn`); the only difference is `player_id`
- [x] `CHR-3` `species` (SpeciesResource) and `character_class` (ClassResource) are `.tres` resources in `data/`
- [x] `CHR-4` `current_stats` is a Dictionary keyed by stat name (`"max_hp"`, `"speed"`). `_calculate_stats` copies the species' `base_stats`, then adds each of the class's `stat_modifiers`
- [x] `CHR-4` `get_speed()` reads `"speed"` and falls back to 100
- [ ] `CHR-5` Players and NPCs use one shared progression system (see [[Implementation/Characters#Progression]])
- [x] `CHR-6` Only the player's own character gets `PlayerController` and a camera; NPCs get `NPCController` (see [[Implementation/Controls#Movement]])
- [ ] `CHR-7` Recruited NPCs switch to a follow-the-player behaviour and still act automatically in fights (see [[Implementation/NPC AI#Roles]])

### Identity

- [x] `Character` extends `Entity`, the base class for anything placed on the map. `Entity` holds `tile_map`, `grid_pos`, `entity_id`, `snap_to_tile`, and the shared part of `save` and `load_data`
- [x] `Character` overrides `snap_to_tile` to cancel the step animation first, and `get_kind()` returns `"character"`
- [x] `entity_id` (int): identifies a thing in the world. `-1` means not assigned yet. Assigned by the Game Scene and never reused
- [x] `player_id` (String): identifies the person controlling the character. Empty means NPC
- [x] `is_player` is a getter computed from `player_id`, so there is only one source of truth
- [x] The Game Scene keeps `entities` (entity ID to Entity), `players` (player ID to Character), and `next_entity_id`
- [x] `spawn_entity(data, entity_id)` builds any entity from saved-entity-style data and registers it. For characters, `_set_up_character` adds controls or NPC AI and connects inventory sync
- [x] `despawn_entity(entity_id)` removes it from every lookup table before freeing it
- [x] Only characters go into `players` and the turn order, checked with `entity as Character`
- Why two ID types: a node reference can't be sent over the network or saved, so entities are identified by number. `entity_id` names a thing in the world; `player_id` names a person, so it can outlive a connection. Peer IDs are covered in [[Implementation/Multiplayer]].

### Saving

- [x] `save()` adds species and class resource paths, team, player ID, energy and inventory to the kind and grid position from `Entity.save()`
- [x] `load_data()` calls `super(data)` for the position, then restores the rest. A missing energy value means full energy, and a missing inventory means an empty one (see [[Implementation/Save and Load]])
- [x] Every character has an `inventory` (see [[Implementation/Objects#Inventory]])

## NPC Advantages and Growth

- [ ] `CHR-8` A spawn trait that buffs the whole team while the NPC is a party member (needs [[Implementation/Characters#Traits]])
- [ ] `CHR-9` Team buffs from several party members combine
- [ ] `CHR-10` NPCs away from the player gain skill exp and attribute exp from work and food (see [[Implementation/NPC AI#Work]])

# Death

## Player Defeat

- [ ] `DTH-1` Defeat moves the player and their party to the home settlement and ends the fight (needs HP and combat, see [[Implementation/Controls#Combat]])
- [ ] `DTH-2` Challenge duels use a temporary arena and apply no death penalties
- [ ] `DTH-3` Defeat never removes items
- [ ] `DTH-4` Death penalties are skipped for the first 90 in-game days (needs [[Implementation/World#World Clock]])
- [ ] `DTH-5` Each death adds humiliation, growing slightly with every further death (needs [[Implementation/Relationships#Humiliation]])
- [ ] `DTH-6` Each death after the grace period picks one random stat from the easier-to-increase stats and lowers it by up to 5
- [ ] `DTH-7` The reduction applies to the attribute's current level and is permanent

## Companion Defeat

- [ ] `DTH-8` Party members, slaves and pets respawn 7 days after death on their own timer, or immediately when the player visits a healer
- [ ] `DTH-9` NPCs take no death penalty

# Teams

## Team Rules

- [x] `TEM-1` `Team` enum: PLAYER, FRIENDLY, NEUTRAL, HOSTILE
- [x] `TEM-2` `is_hostile_to(other)` holds the enemy rules
- [x] `TEM-3, TEM-4` `can_share_tile_with(other)` holds the tile sharing rules. Pathfinding and movement use it to decide which tiles are blocked (see [[Implementation/Controls#Pathfinding and Movement]])
- [ ] `TEM-5` Name colours

## Friendly Team

- [ ] `TEM-6, TEM-7` Party members, pets, slaves and the player's master are assigned the Friendly team when they join

## Hostility

- [ ] `TEM-8` Friendlies start a fight with nearby Hostiles on their own (see [[Implementation/NPC AI#Hostile Behaviour]])
- [ ] `TEM-9` Attacks between Player and Friendly characters are refused
- [ ] `TEM-10` Attacking a Neutral switches its team to Hostile
- [ ] `TEM-11` Attacking a Friendly NPC turns the NPCs around it Hostile temporarily, reset by the player's death, leaving the map with enough time passed, or the weekly cycle

# Stats

## Combat Stats

- [ ] `STA-1` HP / Max HP / Max HP Potential. `max_hp` exists in the species and class data but nothing uses it yet
- [ ] `STA-2` SP / Max SP / Max SP Potential, and SP spent on spells, mystical arts and breakthroughs
- [ ] `STA-3` Atk / Atk Potential, used only by physical damage
- [ ] `STA-4` Def / Def Potential, used only by physical defence
- [ ] `STA-5` Acc, applied to physical and ranged attacks only
- [ ] `STA-6` Eva, applied to physical and ranged attacks only
- [ ] `STA-7` Mys, used only by spell and mystical art strength and damage (both scale with it)
- [ ] `STA-8` Res, used only by defence against spells and mystical arts
- [x] `STA-9` `speed` is used by the turn system (see [[Implementation/World#Turn System]])
- [ ] `STA-16` Acc against Eva decides hits for melee and ranged physical attacks
- [ ] `STA-15` Spell and mystical art damage skips the Acc and Eva hit check and is reduced only by Res
- [ ] `STA-10` Potentials are stored alongside the stats and scale levelling speed
- [ ] Decide how potentials are stored in `current_stats`

## Survival Stats

- [ ] `STA-11, STA-12, STA-13` Stamina, Hunger and Sleep, each with a maximum

## Element Affinity

- [ ] `STA-14` Fire, Water, Earth, Metal and Wood affinity per character. Decide how it is stored in `current_stats`

## Social

Affinity, Humiliation and Karma are in [[Implementation/Relationships]].

# Progression

## Progression Flow

- [ ] `PRG-1, PRG-2` Skill exp from skill-using actions; a skill level up grants exp to its attribute
- [ ] `PRG-3` Eating food grants attribute exp (see [[Implementation/Objects#Items]])
- [ ] `PRG-4` An attribute level up grants character exp towards the character level
- [ ] `PRG-5` Cultivation tier raises base stat potential (see [[Implementation/Cultivation#Tiers]])
- [ ] `PRG-6` Level-up exp is scaled by potential / 100

## Trait Points

- [ ] `PRG-7, PRG-8` +1 trait point per level up, and 1 at level 1
- [ ] `PRG-9` NPCs that spawn at a higher level start with trait points for their level
- [ ] `PRG-10` Spend trait points on the character, with the same rules for players and NPCs

# Skills

- [ ] `SKL-1, SKL-2` Skill exp from use; each skill names an attribute that gets exp when it levels up
- [ ] `SKL-3` No skill is gated by who the character is

## Production

- [ ] `SKL-4` Crafting, Carpentry, Stonework, Blacksmithing and Cooking skills that affect item quality and unlock recipes
- [ ] `SKL-5` Production skill sets the quality of items NPCs craft from the production queue
- [ ] `SKL-6` NPCs in settlements can use every recipe the player knows

## Collection

- [ ] `SKL-7` Foraging, Chopping, Mining and Digging skills
- [ ] `SKL-8, SKL-9` Exploration teams leave the settlement and gain skill exp for each day away without walking to resources
- [ ] `SKL-10` Skill level raises the quality and quantity of what the team brings back
- [ ] `SKL-11` The player picks the collection skill an NPC uses

## Combat

- [ ] `SKL-12` Two-handed, Dual wield and Shield skills that apply to any held weapon
- [ ] `SKL-13` Casting and Mystical Arts skills that add to spell and mystical art damage; results use only stats and these skills, never held weapons
- [ ] `SKL-14` Bow weapon skill, trained by attacks with the ranged slot weapon
- [ ] `SKL-15` One weapon skill per melee weapon type (Sword, Mace, Spear), applied together with the wielding style skill
- [ ] `SKL-16` Each action grants exp only to the skills it used

# Traits

- [ ] `TRT-1` Traits that give fixed stat bonuses
- [ ] `TRT-2` Traits with unique effects

# Status Effects

- [ ] `STE-1` Status effect system (low priority)
- [ ] `STE-2` Breakthrough failure applies severe negative effects lasting several in-game days

# Appearance

- [x] Temporary `Sprite2D` using `assets/Character Sprite Testing.png` (Pixelorama source: `.pxo` beside it)
- [ ] `APP-1, APP-2` Humanoid sprites face forward; non-humanoids face left or right
- [ ] `APP-3` Sprite parts map to portrait parts
- [ ] `APP-4` All portraits share the same base proportions
- [ ] `APP-5` Unique NPCs have a unique accessory on both sprite and portrait

# Species

- [x] `SpeciesResource`: `display_name`, `base_stats`, `armor_slots`
- [x] One placeholder species in `data/species/`

## Species Groups

- [ ] `SPC-1` Humanoid (Human, Elf, Dwarf), Animal, Bird, Insect and Arachnid groups

## Species Properties

- [x] `SPC-2` Species `base_stats`
- [x] `SPC-3` Species `armor_slots`
- [ ] `SPC-4` Equipment slots per species group, including the main hand, off hand and ranged slots. `SpeciesResource.armor_slots` only covers armour, so rename or extend it to hold every slot
- [ ] `SPC-5` Starting skills
- [ ] `SPC-6` Appearance options

# Class

- [x] `ClassResource`: `display_name`, `stat_modifiers`
- [x] One placeholder class in `data/classes/`
- [x] `CLS-1` Class `stat_modifiers`
- [ ] `CLS-2` Starting skills
- [ ] `CLS-3` Starting traits
- [ ] `CLS-4` Farmer class
