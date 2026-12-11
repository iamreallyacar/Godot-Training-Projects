class_name GameView
extends Control

enum Screen {
	TITLE,
	SESSION,
}

const TILE_SIZE := 48
const MAP_ORIGIN := Vector2(256, 72)
const INVALID_TILE := Vector2i(-1, -1)

var _catalog: DungeonCatalog
var _network: NetworkSession
var _screen: Screen = Screen.TITLE
var _floor: FloorDefinition = null
var _latest_snapshot: WorldSnapshot = null
var _message: String = ""
var _health_text: String = ""


func _init(catalog: DungeonCatalog, network: NetworkSession) -> void:
	_catalog = catalog
	_network = network
	_floor = catalog.get_floor_one()


func host_session() -> void:
	_not_implemented("GameView.host_session")


func handle_map_click(_screen_position: Vector2) -> void:
	_not_implemented("GameView.handle_map_click")


func get_tile_at(_screen_position: Vector2) -> Vector2i:
	_not_implemented("GameView.get_tile_at")
	return INVALID_TILE


func handle_wait_pressed() -> void:
	_not_implemented("GameView.handle_wait_pressed")


func get_screen() -> Screen:
	return _screen


func get_latest_snapshot() -> WorldSnapshot:
	return _latest_snapshot


func get_local_character() -> EntityState:
	_not_implemented("GameView.get_local_character")
	return null


func get_message() -> String:
	return _message


func get_render_state() -> GameRenderState:
	_not_implemented("GameView.get_render_state")
	return GameRenderState.new()


func _not_implemented(method: String) -> void:
	assert(false, "%s is not implemented yet" % method)
