# Dungeon Catalog

Component: Dungeon Catalog in `ARCHITECTURE.md`

M1 covers only the fixed Floor 1 definition. Floors 2 to 5, stair pairings, the goal, display kind names, tag names, inspector lines, and the total floor count arrive with the milestones that use them.

## MODULES

- DungeonCatalog: builds the fixed Floor 1 definition. Public.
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

## UNIT TESTS

- DungeonCatalog: get_floor_one returns a 16 by 12 floor with the entrance at (2, 9) and stairs down at (14, 10)
- DungeonCatalog: get_floor_one includes every Floor 1 object, creature, health value, and starting tag
- DungeonCatalog: get_floor_one places every spawn on a walkable tile inside the grid
- DungeonCatalog: get_floor_one returns independent definitions on repeated calls
- FloorDefinition: is_inside rejects negative and size-edge coordinates
- FloorDefinition: is_floor_tile accepts floor and stairs tiles and rejects walls and outside positions
