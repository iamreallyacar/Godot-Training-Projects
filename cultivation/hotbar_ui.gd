class_name HotbarUI
extends CanvasLayer

@export var slot_ui_scene: PackedScene = preload("res://scenes/ui/slot_ui.tscn")
@onready var container: HBoxContainer = $Control/HBoxContainer

var inventory_data: InventoryData
var slot_uis: Array[SlotUI] = []

func setup(inv: InventoryData) -> void:
	if not container:
		container = $Control/HBoxContainer
	
	inventory_data = inv
	inventory_data.slot_updated.connect(_on_slot_updated)
	inventory_data.active_slot_changed.connect(_on_active_slot_changed)
	
	# Clear any dummy children
	for child in container.get_children():
		child.queue_free()
	slot_uis.clear()
	
	# Instantiate 9 slots
	for i in range(9):
		var slot_ui: SlotUI = slot_ui_scene.instantiate()
		container.add_child(slot_ui)
		slot_uis.append(slot_ui)
		slot_ui.set_key_number(i + 1)
		slot_ui.set_slot_data(inventory_data.get_slot(i))
	
	# Highlight first slot by default
	_on_active_slot_changed(inventory_data.active_slot_index)

func _unhandled_key_input(event: InputEvent) -> void:
	if not inventory_data or not event is InputEventKey:
		return
	
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	
	# Detect keys 1 through 9
	if key_event.keycode >= KEY_1 and key_event.keycode <= KEY_9:
		var slot_index := key_event.keycode - KEY_1
		inventory_data.select_slot(slot_index)

func _on_slot_updated(index: int) -> void:
	if index >= 0 and index < slot_uis.size():
		slot_uis[index].set_slot_data(inventory_data.get_slot(index))

func _on_active_slot_changed(active_index: int) -> void:
	for i in range(slot_uis.size()):
		slot_uis[i].set_active(i == active_index)
