# World State

Component: World State in `ARCHITECTURE.md`

M1 stores Floor 1 entities, their positions, health, tags, and the completed-turn counter. M2 adds the per-floor turn position and hold flags, character slot queries, and character removal for leaving or dropped players. M3 adds carried objects, entity lookup, damage, removal, and tag addition, and makes tile queries, character movement, and character removal respect carried objects. Timed-effect counters and the victory flag arrive with the milestones that use them.

## MODULES

- WorldState: owns the authoritative floor entities and applies approved changes. Public.
- EntityState: one entity's authoritative fields. Public.
- FloorSnapshot: an immutable copy of one floor's turn counter, turn position, hold flags, and entities. Public.
- WorldSnapshot: an immutable copy of every floor's authoritative state. Public.
- FloorState: private mutable storage for one floor.

WorldState is constructed as `WorldState.new()` and receives only approved changes from Rules Engine through CON-2.

## PUBLIC INTERFACE

### WorldState.seed_floor

Signature: `seed_floor(definition: FloorDefinition) -> void`
Serves: SYS-24
Uses: None
Does: Creates one object or creature entity for every spawn in the definition, starts that floor's turn counter at zero, clears its turn position, and clears its hold flags.
Edge cases:

- A floor that is already seeded -> replaces that floor's entities, turn counter, turn position, and hold flags with a fresh set.
- Every new object -> starts with `carrier_slot` -1.

Errors:

- None; the definition comes from the fixed catalog.

### WorldState.add_character

Signature: `add_character(slot: int, floor_number: int, kind: StringName, position: Vector2i, max_health: int) -> EntityState`
Serves: SYS-1
Uses: None
Does: Adds a character for the slot at full health, gives it the id `player_<slot>`, and returns the stored entity without changing the floor turn position.
Edge cases:

- A slot that already holds a character -> assertion failure because Network Session admits each slot once.
- A floor with no turn position -> the turn position stays 0 until Rules Engine sets the approved first actor.
- A new character -> starts with no carried objects.

Errors:

- None for approved changes; a duplicate slot trips a caller invariant assertion.

### WorldState.get_character

Signature: `get_character(slot: int) -> EntityState`
Serves: SYS-2, SYS-4, SYS-12, SYS-13
Uses: None
Does: Returns the character for the slot, or null when the slot has no character.
Edge cases:

- Unknown slot -> null.

Errors:

- None.

### WorldState.get_entity

Signature: `get_entity(entity_id: StringName) -> EntityState`
Serves: SYS-3, SYS-5, SYS-6
Uses: None
Does: Returns the entity with the id, or null when no entity has it.
Edge cases:

- Unknown id -> null.

Errors:

- None.

### WorldState.get_character_slots_on_floor

Signature: `get_character_slots_on_floor(floor_number: int) -> Array[int]`
Serves: SYS-12, SYS-13
Uses: None
Does: Returns the owner slots of every character on the floor in ascending slot order.
Edge cases:

- A floor with no characters -> empty array.
- Unknown floor -> empty array.

Errors:

- None.

### WorldState.get_carried_objects

Signature: `get_carried_objects(slot: int) -> Array[EntityState]`
Serves: SYS-5, SYS-6
Uses: None
Does: Returns every object the slot carries in entity insertion order.
Edge cases:

- A slot carrying nothing -> empty array.
- Unknown slot -> empty array.

Errors:

- None.

### WorldState.get_entities_at

Signature: `get_entities_at(floor_number: int, position: Vector2i) -> Array[EntityState]`
Serves: SYS-2, SYS-5
Uses: None
Does: Returns every entity on the tile in stable insertion order, skipping objects another character carries.
Edge cases:

- Empty tile -> empty array.
- Unknown floor -> empty array.
- A carried object -> never returned for a tile because it is not on the map.

Errors:

- None.

### WorldState.get_turn_slot

Signature: `get_turn_slot(floor_number: int) -> int`
Serves: SYS-12
Uses: None
Does: Returns the player slot whose turn it is on the floor, or 0 when no player turn is active.
Edge cases:

- Unknown floor -> 0.

Errors:

- None.

### WorldState.set_turn_slot

Signature: `set_turn_slot(floor_number: int, slot: int) -> void`
Serves: SYS-12
Uses: None
Does: Records the approved turn position for the floor; 0 clears it.
Edge cases:

- None; Rules Engine computes the next actor before sending the change.

Errors:

- None for approved changes; an unknown floor trips a caller invariant assertion.

### WorldState.toggle_hold

Signature: `toggle_hold(floor_number: int, slot: int) -> void`
Serves: SYS-12
Uses: None
Does: Adds the slot's hold flag to the floor, or removes it when already set, and keeps the flags unique and in ascending slot order.
Edge cases:

- A slot that already holds -> removes its flag.
- A slot with no character on the floor -> caller invariant assertion.

Errors:

- None for approved changes; an unknown floor or a slot outside the floor's characters trips a caller invariant assertion.

### WorldState.is_floor_held

Signature: `is_floor_held(floor_number: int) -> bool`
Serves: SYS-12
Uses: None
Does: Returns true when at least one slot holds time on the floor.
Edge cases:

- Unknown floor -> false.
- No holds -> false.

Errors:

- None.

### WorldState.move_entity

Signature: `move_entity(entity_id: StringName, target: Vector2i) -> void`
Serves: SYS-2, SYS-5, SYS-29
Uses: None
Does: Sets the approved entity's position to the target tile and moves every object a character carries to the same tile.
Edge cases:

- A character with carried objects -> the objects keep their ids and tags and follow the character.
- A carried object -> moves only with its carrier, never on its own.

Errors:

- None for approved changes; an unknown entity id trips a caller invariant assertion.

### WorldState.attach_object

Signature: `attach_object(entity_id: StringName, slot: int) -> void`
Serves: SYS-5
Uses: None
Does: Marks the object carried by the slot and moves it to the character's tile.
Edge cases:

- The object was on the character's tile or an orthogonally adjacent tile -> it leaves that tile and stops appearing in tile queries.
- The carrier moves later -> the object follows through `move_entity`.

Errors:

- None for approved changes; an unknown entity, an unknown slot, or an object already carried by another slot trips a caller invariant assertion.

### WorldState.detach_object

Signature: `detach_object(entity_id: StringName, position: Vector2i) -> void`
Serves: SYS-5, SYS-6
Uses: None
Does: Clears the carrier and places the object on the approved tile.
Edge cases:

- A drop on the carrier's tile -> the object appears there and is no longer carried.
- A throw landing -> the object appears on the landing tile and is no longer carried.

Errors:

- None for approved changes; an object that is not carried trips a caller invariant assertion.

### WorldState.damage_entity

Signature: `damage_entity(entity_id: StringName, amount: int) -> void`
Serves: SYS-3, SYS-6
Uses: None
Does: Lowers the entity's health by the amount and stops at zero.
Edge cases:

- Amount greater than current health -> health becomes 0.
- An entity with no health -> stays 0; Rules Engine damages only entities that have health.

Errors:

- None for approved changes; an unknown entity trips a caller invariant assertion.

### WorldState.remove_entity

Signature: `remove_entity(entity_id: StringName) -> void`
Serves: SYS-3, SYS-6
Uses: None
Does: Removes an object or creature from its floor and leaves every other entity unchanged.
Edge cases:

- A removed object that another entity carries -> the carrier's carried list shrinks by that object; Rules Engine removes carried objects together with their character.
- A character id -> caller invariant assertion because player removal uses `remove_character`.

Errors:

- None for approved changes; an unknown entity or a character id trips a caller invariant assertion.

### WorldState.add_tag

Signature: `add_tag(entity_id: StringName, tag: StringName) -> void`
Serves: SYS-6
Uses: None
Does: Appends the tag to the entity when it is absent and keeps the existing tag order.
Edge cases:

- A tag the entity already carries -> no change and no duplicate.

Errors:

- None for approved changes; an unknown entity trips a caller invariant assertion.

### WorldState.complete_turn

Signature: `complete_turn(floor_number: int) -> void`
Serves: SYS-2, SYS-4, SYS-12, SYS-29
Uses: None
Does: Increments the floor's completed-turn counter without changing its turn position.
Edge cases:

- None; Rules Engine completes a turn only on an existing floor.

Errors:

- None for approved changes; an unknown floor trips a caller invariant assertion.

### WorldState.remove_character

Signature: `remove_character(slot: int) -> void`
Serves: SYS-13
Uses: None
Does: Removes the slot's character and every object it carries from its floor and clears the slot's hold flag, leaving the turn position for Rules Engine to repair in the same resolution.
Edge cases:

- A slot with no character -> caller invariant assertion.
- The removed character was the current actor -> the turn position stays unchanged until Rules Engine sets the approved next actor.
- The character carried objects -> those objects are removed with the character.

Errors:

- None for approved changes; an unknown slot trips a caller invariant assertion.

### WorldState.get_snapshot

Signature: `get_snapshot() -> WorldSnapshot`
Serves: SYS-1, SYS-2, SYS-3, SYS-4, SYS-5, SYS-6, SYS-12, SYS-13, SYS-29
Uses: None
Does: Returns a deep copy of every floor's authoritative state, including its turn position, hold flags, and each entity's carrier.
Edge cases:

- No seeded floors -> a snapshot with an empty floor list.
- Later changes -> do not alter a snapshot already returned.

Errors:

- None.

### EntityState

Fields:

- `id`: `StringName` - deterministic id, such as `player_1` or `object_3`.
- `kind`: `StringName` - catalog kind identifier.
- `category`: `EntityState.Category` - OBJECT, CREATURE, or CHARACTER.
- `floor_number`: `int` - floor that holds the entity.
- `position`: `Vector2i` - current tile.
- `health`: `int` - current health; 0 for a kind with no health.
- `max_health`: `int` - maximum health; 0 for a kind with no health.
- `tags`: `Array[StringName]` - active tags in fixed order.
- `owner_slot`: `int` - player slot for a CHARACTER, otherwise -1.
- `carrier_slot`: `int` - player slot carrying this object, otherwise -1.

### FloorSnapshot

Fields:

- `number`: `int` - floor number.
- `turn_count`: `int` - completed player actions on that floor.
- `turn_slot`: `int` - player slot whose turn it is, or 0 when no player turn is active.
- `held_slots`: `Array[int]` - independent copy of the slots holding time, in ascending order.
- `entities`: `Array[EntityState]` - independent copies of the floor entities.

### WorldSnapshot

Fields:

- `floors`: `Array[FloorSnapshot]` - one independent copy per seeded floor.

## OWNED DATA

### Authoritative floor store

```gdscript
class FloorState:
    var number: int = 0
    var turn_count: int = 0
    var turn_slot: int = 0
    var held_slots: Array[int] = []
    var entities: Array[EntityState] = []
```

The store is `Dictionary[int, FloorState]`, keyed by floor number. Entities are appended in this order: objects from the definition, creatures from the definition, then admitted characters. Object ids are `object_<n>`, creature ids are `creature_<n>`, and character ids are `player_<slot>`.

A turn slot of 0 means no player turn is active. A nonzero turn slot is a player slot on that floor. Held slots are unique and sorted ascending so the same sequence of toggles always produces the same snapshot.

An object stays in its floor's entity list for its whole life. When a character picks it up, the object keeps its id, kind, health, tags, and list position, sets `carrier_slot` to the carrier's slot, and moves to the carrier's tile. Tile queries skip carried objects, and snapshot readers find them through `carrier_slot`. The turn counter counts completed player actions; the creature phase that follows a completed round does not advance it.

M3 stores no timed-effect counters or victory flag.

## UNIT TESTS

- WorldState: seed_floor starts every object with carrier_slot -1
- WorldState: attach_object marks the object carried, moves it to the character's tile, and get_carried_objects returns it
- WorldState: get_carried_objects returns carried objects in entity order and an empty array when nothing is carried
- WorldState: get_entities_at omits a carried object
- WorldState: move_entity moves the character and every object it carries
- WorldState: get_snapshot copies carrier_slot and a later attach does not alter the snapshot
- WorldState: get_entity returns the entity for an id and null for an unknown id
- WorldState: detach_object clears the carrier and places the object on the target tile
- WorldState: damage_entity lowers health and clamps at zero
- WorldState: remove_entity removes an object or creature and leaves other entities unchanged
- WorldState: add_tag appends a missing tag once and keeps tag order
- WorldState: remove_character removes the character's carried objects with it

Existing M1 and M2 tests for unchanged World State behavior remain in TASKS.md under T-2 to T-4 and T-14 to T-16 and still run.
