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

var _catalog: DungeonCatalog
var _network: NetworkSession
var _renderer: GameViewRenderer = GameViewRenderer.new()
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
	return _renderer.get_entity_visual(kind)


func get_tag_cue(tag: StringName) -> TagCueVisual:
	return _renderer.get_tag_cue(tag)


func get_entity_tag_cues(entity: EntityState) -> Array[TagCueVisual]:
	return _renderer.get_entity_tag_cues(entity)


func get_entity_health_text(entity: EntityState) -> String:
	return _renderer.get_entity_health_text(entity)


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
	_renderer.draw_background(self, size)
	if _screen != Screen.SESSION:
		return
	_renderer.draw_floor(self, _floor, MAP_ORIGIN, TILE_SIZE)
	_renderer.draw_entities(self, _latest_snapshot, _floor.number, MAP_ORIGIN, TILE_SIZE)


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
	var inspector_scroll := ScrollContainer.new()
	inspector_scroll.position = Vector2(1028, 494)
	inspector_scroll.size = Vector2(244, 214)
	inspector_scroll.clip_contents = true
	inspector_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_session_panel.add_child(inspector_scroll)
	_inspector_label = Label.new()
	_inspector_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspector_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inspector_label.add_theme_font_size_override("font_size", 13)
	inspector_scroll.add_child(_inspector_label)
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



