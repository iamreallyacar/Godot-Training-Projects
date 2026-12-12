# Dungeon Catalog

Component: Dungeon Catalog in `ARCHITECTURE.md`

M1 covers only the fixed Floor 1 definition. M3 adds the display name for every Floor 1 object kind and the exact inspector explanation line for every starter tag. Floors 2 to 5, stair pairings, the goal, and the total floor count arrive with the milestones that use them.

## MODULES

- DungeonCatalog: builds the fixed Floor 1 definition and returns the display reference text. Public.
- FloorDefinition: holds one floor's size, tile grid, entrance, and spawn lists and answers layout queries. Public.
- EntitySpawn: describes one starting object or creature. Public.

## PUBLIC INTERFACE

### DungeonCatalog.get_floor_one

Signature: `get_floor_one() -> FloorDefinition`
Serves: CON-1, CON-5, SYS-2, SYS-24
Uses: None
Does: Builds and returns the fixed Floor 1 definition used by Rules Engine and Game View.
Edge cases:

- Repeated calls -> equal content in independent definitions.

Errors:

- None; the catalog is fixed content that is always available.

### DungeonCatalog.get_kind_name

Signature: `get_kind_name(kind: StringName) -> String`
Serves: SYS-7
Uses: None
Does: Returns the display name of a Floor 1 object kind for the inspector and the carried-object bar.
Edge cases:

- Every object kind the catalog defines -> one stable display name.
- A kind outside the defined object kinds -> caller invariant assertion because the catalog is the only source of kinds and names.

Errors:

- None; the catalog is fixed content that is always available.

### DungeonCatalog.get_tag_explanation

Signature: `get_tag_explanation(tag: StringName) -> String`
Serves: SYS-7
Uses: None
Does: Returns the exact one-line inspector explanation for a starter tag, beginning with the tag display name.
Edge cases:

- Every starter tag -> one exact line whose text matches the inspector text.
- A tag outside the starter set -> caller invariant assertion.

Errors:

- None; the catalog is fixed content that is always available.

### FloorDefinition.is_inside

Signature: `is_inside(position: Vector2i) -> bool`
Serves: SYS-2, SYS-24
Uses: None
Does: Reports whether a tile lies inside the floor's size.
Edge cases:

- Negative coordinate -> false.
- Coordinate equal to or greater than the size on either axis -> false.

Errors:

- None.

### FloorDefinition.is_floor_tile

Signature: `is_floor_tile(position: Vector2i) -> bool`
Serves: SYS-2, SYS-24
Uses: None
Does: Reports whether the tile is inside the floor and holds a walkable floor or stairs tile rather than a wall.
Edge cases:

- Position outside the floor -> false.
- Wall tile -> false.
- Stairs tile -> true.

Errors:

- None.

### FloorDefinition

Fields:

- `number`: `int` - floor number, 1 for M1.
- `size`: `Vector2i` - width and height in tiles.
- `tiles`: `PackedStringArray` - one string per row, with `#` for wall, `.` for floor, and `>` for stairs down.
- `entrance`: `Vector2i` - the spawn and respawn tile.
- `object_spawns`: `Array[EntitySpawn]` - starting objects in fixed order.
- `creature_spawns`: `Array[EntitySpawn]` - starting creatures in fixed order.

### EntitySpawn

Fields:

- `kind`: `StringName` - catalog kind identifier, such as `&"wooden_crate"`.
- `position`: `Vector2i` - starting tile.
- `max_health`: `int` - starting and maximum health; 0 means the kind has no health in M1.
- `tags`: `Array[StringName]` - starting tags in fixed order.

## OWNED DATA

### Floor 1 definition

Floor 1 is 16 tiles wide by 12 tiles tall. The entrance is `(2, 9)` and the stairs-down tile is `(14, 10)`. M1 treats the stairs tile as walkable and adds its pairing in M4.

```text
################
#..............#
#..............#
#....##........#
#....##........#
#..............#
#..............#
#.........#....#
#.........#....#
#..............#
#.............>#
################
```

Starting objects, in fixed order:

- `campfire` at `(9, 4)` with `Burning`, no health.
- `torch` at `(3, 9)` with `Burning`, no health.
- `wooden_crate` at `(6, 5)` with `Solid` and `Flammable`, 3 health.
- `wooden_crate` at `(7, 5)` with `Solid` and `Flammable`, 3 health.
- `water_puddle` at `(3, 6)` with `Wet`, no health.
- `water_flask` at `(12, 9)` with `Wet`, no health.
- `edible_ration` at `(4, 8)` with `Edible`, no health.
- `clay_pot` at `(11, 8)` with `Fragile`, no health.
- `heavy_stone` at `(12, 7)` with `Solid` and `Heavy`, no health.
- `moss_tuft` at `(3, 2)` with no tags, no health.
- `moss_tuft` at `(13, 5)` with no tags, no health.

Starting creatures, in fixed order:

- `slime` at `(8, 2)` with no tags, 3 health.
- `slime` at `(11, 2)` with no tags, 3 health.

Every spawn position is a walkable tile, and no spawn shares a tile with another spawn. Spawn order is fixed so World State identifiers and snapshots stay deterministic.

### Object kind display names

The inspector shows these names for objects, and the carried-object bar uses the same names. Creature kinds have no inspector entry because the inspector lists objects only.

```text
campfire: Campfire
torch: Torch
wooden_crate: Wooden crate
water_puddle: Water puddle
water_flask: Water flask
edible_ration: Edible ration
clay_pot: Clay pot
heavy_stone: Heavy stone
moss_tuft: Moss tuft
```

The name table adds one entry for each object kind the catalog defines. A missing entry is a catalog bug, not a fallback.

### Starter tag explanation lines

These are the exact inspector lines, one per starter tag, in the order given by `SYSTEM.md`. The line begins with the tag display name, so one lookup serves both the name and the explanation.

```text
Solid: blocks movement into its tile.
Fixed: cannot be picked up, pushed, or thrown.
Fragile: any one hit destroys it.
Heavy: flies at most 2 tiles, crushes Fragile objects, and slows the character or creature carrying it.
Edible: can be eaten to restore 5 health.
Flammable: catches Burning from nearby fire.
Burning: deals 1 damage each turn and ignites nearby Flammable objects.
Wet: prevents ignition, conducts electricity, and freezes when Cold is applied.
Cold: freezes nearby Wet objects.
Frozen: cannot act, is destroyed by one hit, and thaws after 3 turns.
Conductive: carries a shock to adjacent Conductive objects.
Acidic: corrodes objects on the same or an adjacent tile.
Corroded: strips Fixed and Solid, adds Fragile, and deals 1 damage to characters and creatures each turn.
Explosive: detonates when burned or destroyed.
Sticky: holds characters and creatures in place until washed with Wet.
Sweet: hungry creatures chase and bite it first.
Petrified: cannot act, blocks movement, and can be pushed for 3 turns.
```

M3 gameplay can produce the Solid, Flammable, Wet, Burning, Edible, Fragile, and Heavy tags from the Floor 1 contents and thrown tag transfer. The table is fixed display text, and Game View lists only the tags an entity currently carries, in that entity's tag order.

## UNIT TESTS

- DungeonCatalog: get_kind_name returns the display name for every Floor 1 object kind
- DungeonCatalog: get_kind_name returns "Wooden crate" and "Water puddle"
- DungeonCatalog: get_tag_explanation returns the exact line for Solid
- DungeonCatalog: get_tag_explanation returns the exact line for Wet
- DungeonCatalog: every starter tag has one exact explanation line
