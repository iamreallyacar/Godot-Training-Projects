class_name GridConfig
extends RefCounted

const GRID_WIDTH: int = 30
const GRID_HEIGHT: int = 30
const TILE_SIZE: int = 64
const MAP_PIXEL_WIDTH: int = GRID_WIDTH * TILE_SIZE
const MAP_PIXEL_HEIGHT: int = GRID_HEIGHT * TILE_SIZE
const STEP_INTERVAL: float = 0.20

const DEFAULT_BIND_ADDRESS: String = "127.0.0.1"
const DEFAULT_PORT: int = 7777
const MAX_CLIENTS: int = 1
const MAX_TRANSPORT_PEERS: int = 8

const PLAYER_1_ID: int = 1
const PLAYER_2_ID: int = 2
const NPC_ID: int = 3

const PLAYER_1_SPAWN: Vector2i = Vector2i(15, 15)
const PLAYER_2_SPAWN: Vector2i = Vector2i(13, 15)
const NPC_SPAWN: Vector2i = Vector2i(15, 12)

const NPC_PATROL_MIN_X: int = 12
const NPC_PATROL_MAX_X: int = 18
const NPC_PATROL_Y: int = 12
const NPC_INITIAL_DIRECTION: int = -1


static func is_in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.x < GRID_WIDTH and tile.y >= 0 and tile.y < GRID_HEIGHT


static func tile_to_world_center(tile: Vector2i) -> Vector2:
	var half_tile: float = float(TILE_SIZE) * 0.5
	return Vector2(float(tile.x * TILE_SIZE) + half_tile, float(tile.y * TILE_SIZE) + half_tile)


static func world_to_tile(world_pos: Vector2) -> Vector2i:
	return Vector2i(floori(world_pos.x / float(TILE_SIZE)), floori(world_pos.y / float(TILE_SIZE)))
