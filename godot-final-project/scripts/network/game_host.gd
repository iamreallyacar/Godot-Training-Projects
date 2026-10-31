class_name GameHost
extends RefCounted
# Owns the simulation and tells clients what happens (see Documentation/Architecture.md)

const WILD_MAP_SIZE: int = 50
const PLAYER_SPRITE: String = "res://assets/characters/character_test_placeholder.png"

var map: GameMap
var player: GameObject


# Starts a new game
func _init() -> void:
	map = GameMap.new(WILD_MAP_SIZE)
	player = GameObject.new(PLAYER_SPRITE)
	map.place(player, Vector2i(WILD_MAP_SIZE / 2, WILD_MAP_SIZE / 2))


# Connects a client and tells it the current state
func join(client: GameClient) -> void:
	client.receive_map(map.snapshot())
