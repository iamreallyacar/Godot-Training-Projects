class_name GameView
extends Control

enum Screen {
	TITLE,
	SESSION,
}

enum TargetMode {
	NONE,
	ATTACK,
	PICK_UP,
	THROW,
}

const TILE_SIZE := 40
const MAP_ORIGIN := Vector2(216, 72)
const INVALID_TILE := Vector2i(-1, -1)
const MAX_ADDRESS_LENGTH := 15
const VICTORY_MESSAGE := "Victory! The goal was reached, and the dungeon stays open."

const BACKGROUND_COLOR := Color(0.08, 0.08, 0.1)
const WALL_COLOR := Color(0.23, 0.23, 0.28)
const FLOOR_COLOR := Color(0.42, 0.36, 0.27)
const STAIRS_COLOR := Color(0.85, 0.7, 0.28)
const STAIRS_STRIPE_COLOR := Color(0.42, 0.32, 0.12)
const GOAL_COLOR := Color(0.95, 0.82, 0.22)
const GRID_COLOR := Color(0.16, 0.16, 0.19)
const TEXT_COLOR := Color(0.95, 0.95, 0.95)

var _catalog: DungeonCatalog
var _network: NetworkSession
var _screen: Screen = Screen.TITLE
var _floor: FloorDefinition = null
var _latest_snapshot: WorldSnapshot = null
var _message: String = ""
var _health_text: String = ""
var _address: String = ""
var _title_panel: Control
var _session_panel: Control
var _address_label: Label
var _title_message_label: Label
var _health_label: Label
var _message_label: Label
var _victory_label: Label
var _floor_label: Label
var _status_label: Label
var _hold_button: Button
var _inspector_label: Label
var _carried_bar: VBoxContainer
var _reset_container: HBoxContainer
var _reset_confirm_pending: bool = false
var _last_local_turn_count: int = -1
var _target_mode: TargetMode = TargetMode.NONE
var _selected_object_id: StringName = &""
var _inspected_tile: Vector2i = INVALID_TILE
var _inspected_object_id: StringName = &""
var _inspector_lines: Array[String] = []


func _init(catalog: DungeonCatalog, network: NetworkSession) -> void:
	_catalog = catalog
	_network = network
	_floor = catalog.get_floor_one()
	_build_ui()


func host_session() -> void:
	if (
		_network.get_role() != NetworkSession.SessionRole.NONE
		or _network.get_connection_status() != NetworkSession.ConnectionStatus.IDLE
	):
		return
	var result := _network.host_session()
	if not result.ok:
		_message = result.message
		_refresh_ui()
		return
	_screen = Screen.SESSION
	poll_session()


func handle_map_click(screen_position: Vector2) -> void:
	if _screen != Screen.SESSION:
		return
	var tile := get_tile_at(screen_position)
	if tile == INVALID_TILE:
		return
	match _target_mode:
		TargetMode.ATTACK:
			_target_mode = TargetMode.NONE
			if _network.send_attack(tile):
				poll_session()
		TargetMode.PICK_UP:
			_target_mode = TargetMode.NONE
			var object_id := _pick_up_object_at(tile)
			if object_id != &"" and _network.send_pick_up(object_id):
				poll_session()
		TargetMode.THROW:
			_target_mode = TargetMode.NONE
			if _selected_object_id != &"" and _network.send_throw(_selected_object_id, tile):
				poll_session()
		_:
			if _network.send_move(tile):
				poll_session()


func get_tile_at(screen_position: Vector2) -> Vector2i:
	var local := screen_position - MAP_ORIGIN
	if local.x < 0.0 or local.y < 0.0:
		return INVALID_TILE
	var tile := Vector2i(floori(local.x / TILE_SIZE), floori(local.y / TILE_SIZE))
	if tile.x >= _floor.size.x or tile.y >= _floor.size.y:
		return INVALID_TILE
	return tile


func handle_wait_pressed() -> void:
	if _screen != Screen.SESSION:
		return
	if _network.send_wait():
		poll_session()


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


func join_session(address: String) -> void:
	if _screen != Screen.TITLE:
		return
	var result := _network.join_session(address)
	_message = result.message
	_refresh_ui()


func leave_session() -> void:
	if (
		_screen != Screen.SESSION
		and _network.get_role() == NetworkSession.SessionRole.NONE
		and _network.get_connection_status() == NetworkSession.ConnectionStatus.IDLE
	):
		return
	_network.leave_session()
	_screen = Screen.TITLE
	_floor = _catalog.get_floor_one()
	_latest_snapshot = null
	_health_text = ""
	_message = ""
	_clear_action_state()
	_refresh_ui()
	queue_redraw()


func poll_session() -> void:
	for outcome: ActionOutcome in _network.poll_updates():
		_apply_outcome(outcome)
	for notice: SessionNotice in _network.poll_notices():
		_apply_notice(notice)


func handle_hold_pressed() -> void:
	if _screen != Screen.SESSION:
		return
	if _network.send_toggle_hold():
		poll_session()


func get_status_text() -> String:
	var floor := _local_floor()
	if floor == null:
		return ""
	var text := "Your turn" if floor.turn_slot == _network.get_local_slot() else "Waiting for turn"
	if not floor.held_slots.is_empty():
		text += " - Time held"
	return text


func get_floor_status_text() -> String:
	var character := get_local_character()
	if character == null:
		return ""
	return "Floor %d/%d" % [character.floor_number, _catalog.get_floor_count()]


func get_victory_message() -> String:
	if _latest_snapshot != null and _latest_snapshot.victory_reached:
		return VICTORY_MESSAGE
	return ""


func get_hold_button_text() -> String:
	var floor := _local_floor()
	if floor == null or not floor.held_slots.has(_network.get_local_slot()):
		return "Hold Time"
	return "Release Time"


func get_address_text() -> String:
	return _address


func append_address_text(text: String) -> void:
	for index: int in text.length():
		if _address.length() >= MAX_ADDRESS_LENGTH:
			return
		var character: String = text[index]
		if character == "." or (character >= "0" and character <= "9"):
			_address += character
	_refresh_ui()


func backspace_address() -> void:
	if not _address.is_empty():
		_address = _address.left(_address.length() - 1)
		_refresh_ui()


func clear_address() -> void:
	_address = ""
	_refresh_ui()


func handle_attack_pressed() -> void:
	if _screen != Screen.SESSION:
		return
	_target_mode = TargetMode.ATTACK


func handle_pick_up_pressed() -> void:
	if _screen != Screen.SESSION:
		return
	_target_mode = TargetMode.PICK_UP


func handle_drop_pressed() -> void:
	if _screen != Screen.SESSION:
		return
	if not _is_selected_object_carried():
		return
	if _network.send_drop(_selected_object_id):
		poll_session()


func handle_throw_pressed() -> void:
	if _screen != Screen.SESSION:
		return
	if not _is_selected_object_carried():
		return
	_target_mode = TargetMode.THROW


func handle_eat_pressed() -> void:
	if _screen != Screen.SESSION:
		return
	var edible_id := _edible_object_id_for_local_player()
	if edible_id == &"":
		return
	if _network.send_eat(edible_id):
		poll_session()


func handle_cancel_pressed() -> void:
	_target_mode = TargetMode.NONE
	_reset_confirm_pending = false
	_refresh_ui()


func is_reset_available() -> bool:
	return _screen == Screen.SESSION and _network.get_role() == NetworkSession.SessionRole.HOST


func is_reset_confirmation_open() -> bool:
	return _reset_confirm_pending


func handle_reset_pressed() -> void:
	if not is_reset_available():
		return
	_reset_confirm_pending = true
	_refresh_ui()


func handle_confirm_reset_pressed() -> void:
	if not is_reset_available() or not _reset_confirm_pending:
		return
	_reset_confirm_pending = false
	if _network.send_reset():
		poll_session()
	_refresh_ui()


func handle_right_click(screen_position: Vector2) -> void:
	if _target_mode != TargetMode.NONE:
		_target_mode = TargetMode.NONE
		return
	if _screen != Screen.SESSION:
		return
	var tile := get_tile_at(screen_position)
	if tile == INVALID_TILE:
		_inspected_tile = INVALID_TILE
		_inspected_object_id = &""
	else:
		_inspected_tile = tile
		_inspected_object_id = &""
	_rebuild_inspector()
	_refresh_ui()


func select_carried_object(object_id: StringName) -> void:
	for object: EntityState in get_carried_objects():
		if object.id == object_id:
			_selected_object_id = object_id
			_inspected_tile = INVALID_TILE
			_inspected_object_id = object_id
			_rebuild_inspector()
			_refresh_ui()
			return


func get_selected_object_id() -> StringName:
	return _selected_object_id


func get_carried_objects() -> Array[EntityState]:
	var carried: Array[EntityState] = []
	var character := get_local_character()
	if character == null or _latest_snapshot == null:
		return carried
	var local_slot := _network.get_local_slot()
	for floor: FloorSnapshot in _latest_snapshot.floors:
		if floor.number != character.floor_number:
			continue
		for entity: EntityState in floor.entities:
			if entity.category == EntityState.Category.OBJECT and entity.carrier_slot == local_slot:
				carried.append(entity)
	return carried


func get_carried_labels() -> Array[String]:
	var labels: Array[String] = []
	for object: EntityState in get_carried_objects():
		labels.append(_catalog.get_kind_name(object.kind))
	return labels


func get_inspector_lines() -> Array[String]:
	return _inspector_lines.duplicate()


func get_target_mode() -> TargetMode:
	return _target_mode


func get_entity_visual(kind: StringName) -> EntityVisual:
	var visual := EntityVisual.new()
	match kind:
		&"player":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.3, 0.8, 0.95)
		&"slime":
			visual.shape = EntityVisual.Shape.CIRCLE
			visual.color = Color(0.4, 0.85, 0.35)
		&"acid_slime":
			visual.shape = EntityVisual.Shape.DOWN_TRIANGLE
			visual.color = Color(0.68, 0.92, 0.22)
		&"armored_brute":
			visual.shape = EntityVisual.Shape.WIDE_RECTANGLE
			visual.color = Color(0.34, 0.35, 0.38)
		&"hungry_beast":
			visual.shape = EntityVisual.Shape.HEXAGON
			visual.color = Color(0.75, 0.26, 0.22)
		&"knight":
			visual.shape = EntityVisual.Shape.TALL_RECTANGLE
			visual.color = Color(0.72, 0.76, 0.82)
		&"guardian":
			visual.shape = EntityVisual.Shape.DIAMOND
			visual.color = Color(0.85, 0.22, 0.55)
		&"campfire":
			visual.shape = EntityVisual.Shape.TRIANGLE
			visual.color = Color(0.9, 0.45, 0.1)
		&"torch":
			visual.shape = EntityVisual.Shape.VERTICAL_BAR
			visual.color = Color(0.95, 0.7, 0.2)
		&"wooden_crate":
			visual.shape = EntityVisual.Shape.SQUARE
			visual.color = Color(0.55, 0.36, 0.18)
		&"water_puddle":
			visual.shape = EntityVisual.Shape.OVAL
			visual.color = Color(0.2, 0.45, 0.85)
		&"water_flask":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.4, 0.7, 0.95)
		&"edible_ration":
			visual.shape = EntityVisual.Shape.DIAMOND
			visual.color = Color(0.4, 0.7, 0.25)
		&"clay_pot":
			visual.shape = EntityVisual.Shape.TRAPEZOID
			visual.color = Color(0.72, 0.4, 0.28)
		&"heavy_stone":
			visual.shape = EntityVisual.Shape.HEXAGON
			visual.color = Color(0.5, 0.5, 0.55)
		&"moss_tuft":
			visual.shape = EntityVisual.Shape.CLUSTER
			visual.color = Color(0.25, 0.5, 0.3)
		&"metal_door":
			visual.shape = EntityVisual.Shape.TALL_RECTANGLE
			visual.color = Color(0.56, 0.58, 0.62)
		&"acid_pool":
			visual.shape = EntityVisual.Shape.OVAL
			visual.color = Color(0.45, 0.88, 0.2)
		&"acid_vial":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.58, 0.92, 0.26)
		&"fixing_resin":
			visual.shape = EntityVisual.Shape.CLUSTER
			visual.color = Color(0.74, 0.52, 0.22)
		&"spark_crystal":
			visual.shape = EntityVisual.Shape.DIAMOND
			visual.color = Color(0.95, 0.9, 0.28)
		&"metal_grate":
			visual.shape = EntityVisual.Shape.SQUARE
			visual.color = Color(0.46, 0.5, 0.56)
		&"frost_vent":
			visual.shape = EntityVisual.Shape.OVAL
			visual.color = Color(0.55, 0.9, 0.96)
		&"frost_flask":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.68, 0.95, 1.0)
		&"explosive_keg":
			visual.shape = EntityVisual.Shape.TRAPEZOID
			visual.color = Color(0.82, 0.2, 0.16)
		&"honey_jar":
			visual.shape = EntityVisual.Shape.TRAPEZOID
			visual.color = Color(0.92, 0.68, 0.16)
		&"honey_spill":
			visual.shape = EntityVisual.Shape.OVAL
			visual.color = Color(0.86, 0.6, 0.14)
		&"sweetcake":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.95, 0.55, 0.75)
		&"petrify_flask":
			visual.shape = EntityVisual.Shape.VERTICAL_BAR
			visual.color = Color(0.62, 0.62, 0.66)
		_:
			visual.shape = EntityVisual.Shape.NEUTRAL
			visual.color = Color(0.8, 0.8, 0.85)
	return visual


func get_entity_health_text(entity: EntityState) -> String:
	if entity == null or entity.max_health <= 0:
		return ""
	return "%d/%d" % [entity.health, entity.max_health]


func _process(_delta: float) -> void:
	if (
		_network.get_role() != NetworkSession.SessionRole.NONE
		or _network.get_connection_status() != NetworkSession.ConnectionStatus.IDLE
	):
		poll_session()


func _gui_input(event: InputEvent) -> void:
	if _screen != Screen.SESSION:
		return
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
			handle_map_click(mouse_event.position)
			accept_event()
		elif mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			handle_right_click(mouse_event.position)
			accept_event()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND_COLOR)
	if _screen != Screen.SESSION:
		return
	_draw_floor()
	_draw_entities()


func _apply_notice(notice: SessionNotice) -> void:
	match notice.kind:
		SessionNotice.Kind.JOINED:
			_screen = Screen.SESSION
		SessionNotice.Kind.JOIN_REFUSED:
			_screen = Screen.TITLE
			_message = notice.message
		SessionNotice.Kind.SESSION_ENDED:
			_screen = Screen.TITLE
			_floor = _catalog.get_floor_one()
			_message = notice.message
			_latest_snapshot = null
			_health_text = ""
			_clear_action_state()
	_refresh_ui()
	queue_redraw()


func _clear_action_state() -> void:
	_target_mode = TargetMode.NONE
	_reset_confirm_pending = false
	_last_local_turn_count = -1
	_selected_object_id = &""
	_inspected_tile = INVALID_TILE
	_inspected_object_id = &""
	_inspector_lines = []


func _local_floor() -> FloorSnapshot:
	var character := get_local_character()
	if character == null or _latest_snapshot == null:
		return null
	for floor: FloorSnapshot in _latest_snapshot.floors:
		if floor.number == character.floor_number:
			return floor
	return null


func _apply_outcome(outcome: ActionOutcome) -> void:
	var previous_floor_number := _floor.number if _floor != null else 0
	var previous_turn_count := _last_local_turn_count
	_latest_snapshot = outcome.snapshot
	_message = outcome.message
	var character := get_local_character()
	if character == null:
		_health_text = ""
		_last_local_turn_count = -1
	else:
		_health_text = "%d/%d" % [character.health, character.max_health]
		var floor_changed := _floor == null or _floor.number != character.floor_number
		if floor_changed:
			var next_floor := _catalog.get_floor(character.floor_number)
			if next_floor != null:
				_floor = next_floor
			_inspected_tile = INVALID_TILE
			_target_mode = TargetMode.NONE
			_reset_confirm_pending = false
		var local_floor := _local_floor()
		var current_turn_count := local_floor.turn_count if local_floor != null else -1
		if (
			not floor_changed
			and previous_floor_number == character.floor_number
			and previous_turn_count > 0
			and current_turn_count == 0
		):
			_target_mode = TargetMode.NONE
			_reset_confirm_pending = false
			_inspected_tile = INVALID_TILE
		_last_local_turn_count = current_turn_count
	_repair_carried_selection()
	_rebuild_inspector()
	_refresh_ui()
	queue_redraw()


func _repair_carried_selection() -> void:
	if _selected_object_id == &"":
		if _target_mode == TargetMode.THROW:
			_target_mode = TargetMode.NONE
		return
	for object: EntityState in get_carried_objects():
		if object.id == _selected_object_id:
			return
	var remaining := get_carried_objects()
	_selected_object_id = remaining[0].id if not remaining.is_empty() else &""
	if _selected_object_id == &"" and _target_mode == TargetMode.THROW:
		_target_mode = TargetMode.NONE


func _build_ui() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_title_panel = Control.new()
	_title_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_panel.position = Vector2(390, 140)
	_title_panel.size = Vector2(500, 440)
	add_child(_title_panel)
	var title_label := Label.new()
	title_label.text = "Applied Insanity"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.position = Vector2(0, 0)
	title_label.size = Vector2(500, 56)
	title_label.add_theme_font_size_override("font_size", 32)
	_title_panel.add_child(title_label)
	_address_label = Label.new()
	_address_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_address_label.position = Vector2(0, 58)
	_address_label.size = Vector2(500, 30)
	_address_label.add_theme_font_size_override("font_size", 18)
	_title_panel.add_child(_address_label)
	_title_message_label = Label.new()
	_title_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_message_label.position = Vector2(0, 384)
	_title_message_label.size = Vector2(500, 48)
	_title_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_message_label.add_theme_font_size_override("font_size", 18)
	_title_panel.add_child(_title_message_label)
	var host_button := Button.new()
	host_button.text = "Host Session"
	host_button.position = Vector2(50, 96)
	host_button.size = Vector2(180, 48)
	host_button.pressed.connect(host_session)
	_title_panel.add_child(host_button)
	var join_button := Button.new()
	join_button.text = "Join Session"
	join_button.position = Vector2(270, 96)
	join_button.size = Vector2(180, 48)
	join_button.pressed.connect(_join_from_address)
	_title_panel.add_child(join_button)
	_build_keypad()

	_session_panel = Control.new()
	_session_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_session_panel.position = Vector2.ZERO
	_session_panel.size = Vector2(1280, 720)
	add_child(_session_panel)
	_victory_label = Label.new()
	_victory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_label.position = Vector2(216, 16)
	_victory_label.size = Vector2(800, 40)
	_victory_label.add_theme_font_size_override("font_size", 20)
	_victory_label.visible = false
	_session_panel.add_child(_victory_label)
	_health_label = Label.new()
	_health_label.position = Vector2(1028, 72)
	_health_label.size = Vector2(244, 30)
	_health_label.add_theme_font_size_override("font_size", 22)
	_session_panel.add_child(_health_label)
	_message_label = Label.new()
	_message_label.position = Vector2(1028, 104)
	_message_label.size = Vector2(244, 72)
	_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_session_panel.add_child(_message_label)
	_floor_label = Label.new()
	_floor_label.position = Vector2(1028, 184)
	_floor_label.size = Vector2(244, 24)
	_floor_label.add_theme_font_size_override("font_size", 18)
	_session_panel.add_child(_floor_label)
	_status_label = Label.new()
	_status_label.position = Vector2(1028, 210)
	_status_label.size = Vector2(244, 26)
	_status_label.add_theme_font_size_override("font_size", 18)
	_session_panel.add_child(_status_label)
	var wait_button := Button.new()
	wait_button.text = "Wait"
	wait_button.position = Vector2(1028, 242)
	wait_button.size = Vector2(118, 36)
	wait_button.pressed.connect(handle_wait_pressed)
	_session_panel.add_child(wait_button)
	var cancel_button := Button.new()
	cancel_button.text = "Cancel"
	cancel_button.position = Vector2(1154, 242)
	cancel_button.size = Vector2(118, 36)
	cancel_button.pressed.connect(handle_cancel_pressed)
	_session_panel.add_child(cancel_button)
	_hold_button = Button.new()
	_hold_button.position = Vector2(1028, 284)
	_hold_button.size = Vector2(118, 36)
	_hold_button.pressed.connect(handle_hold_pressed)
	_session_panel.add_child(_hold_button)
	var leave_button := Button.new()
	leave_button.text = "Leave Session"
	leave_button.position = Vector2(1154, 284)
	leave_button.size = Vector2(118, 36)
	leave_button.pressed.connect(leave_session)
	_session_panel.add_child(leave_button)
	var attack_button := Button.new()
	attack_button.text = "Attack"
	attack_button.position = Vector2(1028, 326)
	attack_button.size = Vector2(118, 36)
	attack_button.pressed.connect(handle_attack_pressed)
	_session_panel.add_child(attack_button)
	var pick_up_button := Button.new()
	pick_up_button.text = "Pick Up"
	pick_up_button.position = Vector2(1154, 326)
	pick_up_button.size = Vector2(118, 36)
	pick_up_button.pressed.connect(handle_pick_up_pressed)
	_session_panel.add_child(pick_up_button)
	var drop_button := Button.new()
	drop_button.text = "Drop"
	drop_button.position = Vector2(1028, 368)
	drop_button.size = Vector2(118, 36)
	drop_button.pressed.connect(handle_drop_pressed)
	_session_panel.add_child(drop_button)
	var throw_button := Button.new()
	throw_button.text = "Throw"
	throw_button.position = Vector2(1154, 368)
	throw_button.size = Vector2(118, 36)
	throw_button.pressed.connect(handle_throw_pressed)
	_session_panel.add_child(throw_button)
	var eat_button := Button.new()
	eat_button.text = "Eat"
	eat_button.position = Vector2(1028, 410)
	eat_button.size = Vector2(118, 36)
	eat_button.pressed.connect(handle_eat_pressed)
	_session_panel.add_child(eat_button)
	_reset_container = HBoxContainer.new()
	_reset_container.position = Vector2(1028, 452)
	_reset_container.size = Vector2(244, 36)
	_reset_container.add_theme_constant_override("separation", 6)
	_session_panel.add_child(_reset_container)
	_carried_bar = VBoxContainer.new()
	_carried_bar.position = Vector2(20, 72)
	_carried_bar.size = Vector2(180, 240)
	_session_panel.add_child(_carried_bar)
	_inspector_label = Label.new()
	_inspector_label.position = Vector2(1028, 494)
	_inspector_label.size = Vector2(244, 214)
	_inspector_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_session_panel.add_child(_inspector_label)
	_refresh_ui()


func _build_keypad() -> void:
	var keys: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0"]
	for index: int in keys.size():
		var key_button := Button.new()
		key_button.text = keys[index]
		key_button.position = Vector2(60 + (index % 3) * 62, 170 + (index / 3) * 52)
		key_button.size = Vector2(50, 44)
		key_button.pressed.connect(append_address_text.bind(keys[index]))
		_title_panel.add_child(key_button)


func _join_from_address() -> void:
	join_session(_address)


func _refresh_ui() -> void:
	_title_panel.visible = _screen == Screen.TITLE
	_session_panel.visible = _screen == Screen.SESSION
	_address_label.text = _address if not _address.is_empty() else "Blank for localhost"
	_title_message_label.text = _message
	_health_label.text = _health_text
	_message_label.text = "" if _message == VICTORY_MESSAGE else _message
	var victory_text := get_victory_message()
	_victory_label.text = victory_text
	_victory_label.visible = not victory_text.is_empty()
	_floor_label.text = get_floor_status_text()
	_status_label.text = get_status_text()
	_hold_button.text = get_hold_button_text()
	_refresh_carried_bar()
	_refresh_reset_controls()
	_inspector_label.text = "\n".join(_inspector_lines)


func _refresh_reset_controls() -> void:
	for child: Node in _reset_container.get_children():
		_reset_container.remove_child(child)
		child.queue_free()
	if not is_reset_available():
		return
	var reset_button := Button.new()
	reset_button.text = "Reset Dungeon"
	reset_button.custom_minimum_size = Vector2(112, 34)
	reset_button.add_theme_font_size_override("font_size", 14)
	reset_button.pressed.connect(handle_reset_pressed)
	_reset_container.add_child(reset_button)
	if _reset_confirm_pending:
		var confirm_button := Button.new()
		confirm_button.text = "Confirm Reset"
		confirm_button.custom_minimum_size = Vector2(112, 34)
		confirm_button.add_theme_font_size_override("font_size", 14)
		confirm_button.pressed.connect(handle_confirm_reset_pressed)
		_reset_container.add_child(confirm_button)


func _refresh_carried_bar() -> void:
	for child: Node in _carried_bar.get_children():
		_carried_bar.remove_child(child)
		child.queue_free()
	var carried := get_carried_objects()
	for object: EntityState in carried:
		var row := Button.new()
		row.text = _catalog.get_kind_name(object.kind)
		row.pressed.connect(select_carried_object.bind(object.id))
		_carried_bar.add_child(row)


func _rebuild_inspector() -> void:
	_inspector_lines = []
	if _inspected_object_id != &"":
		var object := _entity_in_snapshot(_inspected_object_id)
		if object != null and object.carrier_slot == _network.get_local_slot():
			_inspector_lines = _object_lines(object)
			return
		_inspected_object_id = _selected_object_id
		if _inspected_object_id != &"":
			var selected := _entity_in_snapshot(_inspected_object_id)
			if selected != null and selected.carrier_slot == _network.get_local_slot():
				_inspector_lines = _object_lines(selected)
				return
		return
	if _inspected_tile == INVALID_TILE:
		return
	var objects := _objects_at_tile(_inspected_tile)
	var lines: Array[String] = []
	for index: int in objects.size():
		if index > 0:
			lines.append("")
		lines.append_array(_object_lines(objects[index]))
	_inspector_lines = lines


func _object_lines(object: EntityState) -> Array[String]:
	var lines: Array[String] = [_catalog.get_kind_name(object.kind)]
	if object.max_health > 0:
		lines.append("%d/%d" % [object.health, object.max_health])
	for tag: StringName in object.tags:
		lines.append(_catalog.get_tag_explanation(tag))
	return lines


func _entity_in_snapshot(entity_id: StringName) -> EntityState:
	if _latest_snapshot == null:
		return null
	for floor: FloorSnapshot in _latest_snapshot.floors:
		for entity: EntityState in floor.entities:
			if entity.id == entity_id:
				return entity
	return null


func _is_selected_object_carried() -> bool:
	if _selected_object_id == &"":
		return false
	for object: EntityState in get_carried_objects():
		if object.id == _selected_object_id:
			return true
	return false


func _edible_object_id_for_local_player() -> StringName:
	for object: EntityState in get_carried_objects():
		if object.id == _selected_object_id and object.tags.has(&"Edible"):
			return object.id
	for object: EntityState in get_carried_objects():
		if object.tags.has(&"Edible"):
			return object.id
	var character := get_local_character()
	if character == null:
		return &""
	for object: EntityState in _objects_at_tile(character.position):
		if object.tags.has(&"Edible"):
			return object.id
	return &""


func _pick_up_object_at(tile: Vector2i) -> StringName:
	var objects := _objects_at_tile(tile)
	if objects.is_empty():
		return &""
	for object: EntityState in objects:
		if not object.tags.has(&"Fixed"):
			return object.id
	return objects[0].id


func _objects_at_tile(tile: Vector2i) -> Array[EntityState]:
	var objects: Array[EntityState] = []
	var character := get_local_character()
	if character == null or _latest_snapshot == null:
		return objects
	for floor: FloorSnapshot in _latest_snapshot.floors:
		if floor.number != character.floor_number:
			continue
		for entity: EntityState in floor.entities:
			if (
				entity.category == EntityState.Category.OBJECT
				and entity.position == tile
				and entity.carrier_slot == -1
			):
				objects.append(entity)
	return objects


func _draw_floor() -> void:
	for y: int in _floor.tiles.size():
		var row := _floor.tiles[y]
		for x: int in row.length():
			var tile := row[x]
			var rect := Rect2(
				MAP_ORIGIN + Vector2(x * TILE_SIZE, y * TILE_SIZE),
				Vector2(TILE_SIZE, TILE_SIZE)
			)
			draw_rect(rect, _tile_color(tile))
			if tile == ">" or tile == "<":
				var bar := Rect2(
					rect.position + Vector2(4, 9),
					Vector2(TILE_SIZE - 8, TILE_SIZE - 18)
				)
				draw_rect(bar, STAIRS_COLOR)
				for stripe: int in 3:
					var stripe_y := bar.position.y + 4.0 + stripe * 6.0
					draw_line(
						Vector2(bar.position.x + 2.0, stripe_y),
						Vector2(bar.position.x + bar.size.x - 2.0, stripe_y),
						STAIRS_STRIPE_COLOR,
						2.0
					)
			elif tile == "G":
				var center := rect.position + rect.size * 0.5
				draw_arc(center, TILE_SIZE * 0.34, 0.0, TAU, 32, GOAL_COLOR, 4.0)
			draw_rect(rect, GRID_COLOR, false, 1.0)


func _draw_entities() -> void:
	if _latest_snapshot == null:
		return
	for floor: FloorSnapshot in _latest_snapshot.floors:
		if floor.number != _floor.number:
			continue
		for entity: EntityState in floor.entities:
			if entity.carrier_slot != -1:
				continue
			_draw_entity(entity)


func _draw_entity(entity: EntityState) -> void:
	var center := (
		MAP_ORIGIN
		+ Vector2(entity.position) * TILE_SIZE
		+ Vector2(TILE_SIZE, TILE_SIZE) * 0.5
	)
	var visual := get_entity_visual(entity.kind)
	_draw_visual(visual.shape, center, visual.color)
	if entity.category == EntityState.Category.CHARACTER:
		draw_arc(center, 20.0, 0.0, TAU, 32, TEXT_COLOR, 2.0)
	var health_text := get_entity_health_text(entity)
	if not health_text.is_empty():
		draw_string(
			ThemeDB.fallback_font,
			center + Vector2(-24.0, -22.0),
			health_text,
			HORIZONTAL_ALIGNMENT_CENTER,
			48.0,
			14,
			TEXT_COLOR
		)


func _draw_visual(shape: EntityVisual.Shape, center: Vector2, color: Color) -> void:
	match shape:
		EntityVisual.Shape.CIRCLE:
			draw_circle(center, 16.0, color)
		EntityVisual.Shape.SQUARE:
			draw_rect(Rect2(center - Vector2(14, 14), Vector2(28, 28)), color)
		EntityVisual.Shape.ROUNDED_SQUARE:
			draw_rect(Rect2(center - Vector2(12, 14), Vector2(24, 28)), color)
			draw_rect(Rect2(center - Vector2(14, 12), Vector2(28, 24)), color)
			var corners: Array[Vector2] = [
				center + Vector2(-11, -11),
				center + Vector2(11, -11),
				center + Vector2(-11, 11),
				center + Vector2(11, 11),
			]
			for corner: Vector2 in corners:
				draw_circle(corner, 3.0, color)
		EntityVisual.Shape.OVAL:
			draw_colored_polygon(_ellipse_points(center, Vector2(16, 11)), color)
		EntityVisual.Shape.TRIANGLE:
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -14),
				center + Vector2(-13, 12),
				center + Vector2(13, 12),
			]), color)
		EntityVisual.Shape.DOWN_TRIANGLE:
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-13, -12),
				center + Vector2(13, -12),
				center + Vector2(0, 14),
			]), color)
		EntityVisual.Shape.DIAMOND:
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -16),
				center + Vector2(15, 0),
				center + Vector2(0, 16),
				center + Vector2(-15, 0),
			]), color)
		EntityVisual.Shape.TRAPEZOID:
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-10, -14),
				center + Vector2(10, -14),
				center + Vector2(15, 14),
				center + Vector2(-15, 14),
			]), color)
		EntityVisual.Shape.HEXAGON:
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -16),
				center + Vector2(14, -8),
				center + Vector2(14, 8),
				center + Vector2(0, 16),
				center + Vector2(-14, 8),
				center + Vector2(-14, -8),
			]), color)
		EntityVisual.Shape.VERTICAL_BAR:
			draw_rect(Rect2(center - Vector2(5, 15), Vector2(10, 30)), color)
		EntityVisual.Shape.TALL_RECTANGLE:
			draw_rect(Rect2(center - Vector2(9, 16), Vector2(18, 32)), color)
		EntityVisual.Shape.WIDE_RECTANGLE:
			draw_rect(Rect2(center - Vector2(16, 10), Vector2(32, 20)), color)
		EntityVisual.Shape.CLUSTER:
			draw_circle(center + Vector2(-7, 3), 8.0, color)
			draw_circle(center + Vector2(7, 3), 8.0, color)
			draw_circle(center + Vector2(0, -6), 8.0, color)
		_:
			draw_rect(Rect2(center - Vector2(13, 13), Vector2(26, 26)), color)


func _ellipse_points(center: Vector2, radii: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in 24:
		var angle := TAU * float(index) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points


func _tile_color(tile: String) -> Color:
	if tile == "#":
		return WALL_COLOR
	if tile == ">" or tile == "<":
		return FLOOR_COLOR
	return FLOOR_COLOR


