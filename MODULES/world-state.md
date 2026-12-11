# World State

Component: World State in `ARCHITECTURE.md`

M1 stores Floor 1 entities, their positions, health, tags, and the completed-turn counter. Carried contents, timed-effect counters, hold flags, and the victory flag arrive with the milestones that use them.

## MODULES

- WorldState: owns the authoritative floor entities and applies approved changes. Public.
- EntityState: one entity's authoritative fields. Public.
- FloorSnapshot: an immutable copy of one floor's turn counter and entities. Public.
- WorldSnapshot: an immutable copy of every floor's authoritative state. Public.
- FloorState: private mutable storage for one floor.

WorldState is constructed as `WorldState.new()` and receives only approved changes from Rules Engine through CON-2.

## PUBLIC INTERFACE

### WorldState.seed_floor

Signature: `seed_floor(definition: FloorDefinition) -> void`
Serves: SYS-24
Uses: None
Does: Creates one object or creature entity for every spawn in the definition and starts that floor's turn counter at zero.
Edge cases:

- A floor that is already seeded -> replaces that floor's entities and turn counter with a fresh set.

Errors:

- None; the definition comes from the fixed catalog.

### WorldState.add_character

Signature: `add_character(slot: int, floor_number: int, kind: StringName, position: Vector2i, max_health: int) -> EntityState`
Serves: SYS-1
Uses: None
Does: Adds a character for the slot at full health, gives it the id `player_<slot>`, and returns the stored entity.
Edge cases:

- A slot that already holds a character -> assertion failure because Network Session admits each slot once.

Errors:

- None for approved changes; a duplicate slot trips a caller invariant assertion.

### WorldState.get_character

Signature: `get_character(slot: int) -> EntityState`
Serves: SYS-2, SYS-4
Uses: None
Does: Returns the character for the slot, or null when the slot has no character.
Edge cases:

- Unknown slot -> null.

Errors:

- None.

### WorldState.get_entities_at

Signature: `get_entities_at(floor_number: int, position: Vector2i) -> Array[EntityState]`
Serves: SYS-2
Uses: None
Does: Returns every entity on the tile in stable insertion order.
Edge cases:

- Empty tile -> empty array.
- Unknown floor -> empty array.

Errors:

- None.

### WorldState.move_entity

Signature: `move_entity(entity_id: StringName, target: Vector2i) -> void`
Serves: SYS-2, SYS-29
Uses: None
Does: Sets the approved entity's position to the target tile.
Edge cases:

- None; Rules Engine validates the target before sending the change.

Errors:

- None for approved changes; an unknown entity id trips a caller invariant assertion.

### WorldState.complete_turn

Signature: `complete_turn(floor_number: int) -> void`
Serves: SYS-2, SYS-4, SYS-29
Uses: None
Does: Increments the floor's completed-turn counter.
Edge cases:

- None; Rules Engine completes a turn only on an existing floor.

Errors:

- None for approved changes; an unknown floor trips a caller invariant assertion.

### WorldState.get_snapshot

Signature: `get_snapshot() -> WorldSnapshot`
Serves: SYS-1, SYS-2, SYS-4, SYS-29
Uses: None
Does: Returns a deep copy of every floor's authoritative state.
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

### FloorSnapshot

Fields:

- `number`: `int` - floor number.
- `turn_count`: `int` - completed turns on that floor.
- `entities`: `Array[EntityState]` - independent copies of the floor entities.

### WorldSnapshot

Fields:

- `floors`: `Array[FloorSnapshot]` - one independent copy per seeded floor.

## OWNED DATA

### Authoritative floor store

```gdscript
class FloorState:
    var number: int
    var turn_count: int
    var entities: Array[EntityState]
```

The store is `Dictionary[int, FloorState]`, keyed by floor number. Entities are appended in this order: objects from the definition, creatures from the definition, then admitted characters. Object ids are `object_<n>`, creature ids are `creature_<n>`, and character ids are `player_<slot>`, each numbered in that insertion order.

M1 stores no carried contents, timed-effect counters, hold flags, or victory flag.

## UNIT TESTS

- WorldState: seed_floor creates one object entity per object spawn with its health and tags
- WorldState: seed_floor creates one creature entity per creature spawn
- WorldState: seed_floor starts the floor turn count at zero
- WorldState: seed_floor replaces an existing floor with a fresh entity set and turn count
- WorldState: get_entities_at returns every entity on one tile and an empty array for an empty tile
- WorldState: add_character places the slot character at the entrance with full health
- WorldState: add_character assigns player_<slot> ids and the owner slot
- WorldState: get_character returns the character for a slot and null for an unknown slot
- WorldState: get_snapshot includes characters with category CHARACTER
- WorldState: get_snapshot deep-copies entities so a later move does not alter the returned snapshot
- WorldState: get_snapshot returns an empty floor list before any floor is seeded
- WorldState: move_entity updates the entity position and leaves other entities unchanged
- WorldState: complete_turn increments the floor turn count without changing positions or health
