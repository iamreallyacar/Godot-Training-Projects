> Player-facing requirements: [[Features/Characters]]

Files: `scenes/characters/character.tscn`, `scripts/characters/character.gd`, `scripts/entities/entity.gd`, `resources/species_resource.gd`, `resources/class_resource.gd`, `data/species/`, `data/classes/`

# Character Basics

## Player & NPC

- [x] Players and NPCs use the same scene (`character.tscn`); the only difference is `player_id`
- [x] `species` (SpeciesResource) and `character_class` (ClassResource) are `.tres` resources in `data/`
- [x] `current_stats` is a Dictionary keyed by stat name (`"max_hp"`, `"speed"`). `_calculate_stats` copies the species' `base_stats`, then adds each of the class's `stat_modifiers`
- [x] `get_speed()` reads `"speed"` and falls back to 100
- [ ] Shared progression system, and the NPC advantage

## Identity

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

## Teams

- [x] `Team` enum: PLAYER, FRIENDLY, NEUTRAL, HOSTILE
- [x] `is_hostile_to(other)` and `can_share_tile_with(other)` hold the team rules
- [x] Pathfinding and movement ask `can_share_tile_with` to decide which tiles are blocked (see [[Implementation/Controls#Pathfinding]])
- [ ] Name colours

## Saving

- [x] `save()` adds species and class resource paths, team, player ID, energy and inventory to the kind and grid position from `Entity.save()`
- [x] `load_data()` calls `super(data)` for the position, then restores the rest. A missing energy value means full energy, and a missing inventory means an empty one (see [[Implementation/Save and Load]])
- [x] Every character has an `inventory` (see [[Implementation/Objects#Inventory]])

# Stats

- [x] `speed` is used by the turn system (see [[Implementation/World#Energy and Ticks]])
- `max_hp` exists in the species and class data but nothing uses it yet
- [ ] Every other stat in [[Features/Characters#Stats]]
- [ ] Decide how potentials, survival stats and element affinity are stored in `current_stats`

# Skills, Traits and Status Effects

Not started.

# Appearance

- [x] Temporary `Sprite2D` using `assets/Character Sprite Testing.png` (Pixelorama source: `.pxo` beside it)
- [ ] Sprite parts and portraits

# Species

- [x] `SpeciesResource`: `display_name`, `base_stats`, `armor_slots`
- [x] One placeholder species in `data/species/`
- [ ] Real species, species groups, starting skills and appearance options

# Class

- [x] `ClassResource`: `display_name`, `stat_modifiers`
- [x] One placeholder class in `data/classes/`
- [ ] Real classes, starting skills and traits
