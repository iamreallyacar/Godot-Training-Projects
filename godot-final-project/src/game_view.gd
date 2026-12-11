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
	var result := _network.host_session()
	if not result.ok:
		_message = result.message
		return
	_screen = Screen.SESSION
	_drain_updates()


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
	if _latest_snapshot == null:
		return null
	var local_slot := _network.get_local_slot()
	for floor: FloorSnapshot in _latest_snapshot.floors:
		for entity: EntityState in floor.entities:
			if (
				entity.category == EntityState.Category.CHARACTER
				and entity.owner_slot == local_slot
			):
				return entity
	return null


func get_message() -> String:
	return _message


func get_render_state() -> GameRenderState:
	var render_state := GameRenderState.new()
	render_state.floor = _floor
	render_state.snapshot = _latest_snapshot
	return render_state


func _drain_updates() -> void:
	for outcome: ActionOutcome in _network.poll_updates():
		_apply_outcome(outcome)


func _apply_outcome(outcome: ActionOutcome) -> void:
	_latest_snapshot = outcome.snapshot
	_message = outcome.message
	var character := get_local_character()
	if character == null:
		_health_text = ""
	else:
		_health_text = "%d/%d" % [character.health, character.max_health]


func _not_implemented(method: String) -> void:
	assert(false, "%s is not implemented yet" % method)
