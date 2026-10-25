extends CanvasLayer
class_name ToolBelt

# Displays the 10-slot Tool Belt on the HUD (GSC-3).
# Supports assigning tools with left click (GSC-36) and toggling active tool in hand with right click (GSC-37 - GSC-39).

const SLOT_SCENE: PackedScene = preload("res://scenes/ui/inventory_slot.tscn")
const SLOT_COUNT: int = 10

# Color tint applied to the active tool slot button
const ACTIVE_TINT: Color = Color(1.3, 1.3, 0.7, 1.0)
const NORMAL_TINT: Color = Color(1.0, 1.0, 1.0, 1.0)

var character: Character
var inventory_window: InventoryWindow

@onready var slot_container: HBoxContainer = %SlotContainer


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	_build_slots()
	refresh()


# Builds the 10 slot buttons if not already present
func _build_slots() -> void:
	if not slot_container:
		return

	# Clear any placeholder children
	for child in slot_container.get_children():
		slot_container.remove_child(child)
		child.queue_free()

	# Create 10 tool belt slots (GSC-3)
	for index in SLOT_COUNT:
		var slot_button: InventorySlot = SLOT_SCENE.instantiate()
		slot_button.custom_minimum_size = Vector2(40, 40)
		slot_button.pressed.connect(func() -> void: _on_slot_clicked(index))
		slot_button.right_clicked.connect(func() -> void: _on_slot_right_clicked(index))
		slot_container.add_child(slot_button)


# Attaches a character to this tool belt and connects change signals
func set_character(new_character: Character) -> void:
	if character:
		if character.tool_belt_changed.is_connected(refresh):
			character.tool_belt_changed.disconnect(refresh)
		if character.active_tool_changed.is_connected(_on_active_tool_changed):
			character.active_tool_changed.disconnect(_on_active_tool_changed)

	character = new_character
	if character:
		character.tool_belt_changed.connect(refresh)
		character.active_tool_changed.connect(_on_active_tool_changed)

	refresh()


# Refreshes all 10 slots to display currently assigned tools and active state
func refresh() -> void:
	if not is_instance_valid(slot_container):
		return

	var active_tool_id: String = character.get_active_tool_id() if character else ""

	# Update each of the 10 tool slots
	for index in SLOT_COUNT:
		if index >= slot_container.get_child_count():
			break
		var slot_button: InventorySlot = slot_container.get_child(index) as InventorySlot
		if not slot_button:
			continue

		var item_id: String = character.get_tool_belt_slot(index) if character else ""
		slot_button.set_contents(item_id, 1 if not item_id.is_empty() else 0)

		# Highlight slot if it is the currently held active tool
		if not item_id.is_empty() and item_id == active_tool_id:
			slot_button.modulate = ACTIVE_TINT
		else:
			slot_button.modulate = NORMAL_TINT


# Called when the character's active held tool changes
func _on_active_tool_changed(_new_tool_id: String) -> void:
	refresh()


# Handles left-clicking a tool belt slot: assigns tool from cursor (GSC-36) or toggles tool
func _on_slot_clicked(index: int) -> void:
	if not character:
		return

	# 1. If an item is held on cursor from inventory, attempt to assign it to this slot (GSC-36)
	if inventory_window and inventory_window.has_held_item():
		var held_id: String = inventory_window.get_held_item_id()
		var item: ItemResource = GameData.get_item(held_id)
		if item and item.is_tool():
			character.set_tool_belt_slot(index, held_id)
			var taken: Dictionary = inventory_window.take_held_item()
			if character.inventory:
				var item_str: String = str(taken.get("item", ""))
				var count_val: int = 1
				var raw_count: Variant = taken.get("count", 1)
				if raw_count is int:
					count_val = raw_count
				character.inventory.add_item(item_str, count_val)
			refresh()
			return

	# 2. If no item held on cursor, left-click acts as toggle holding/holstering
	var slot_tool_id: String = character.get_tool_belt_slot(index)
	if slot_tool_id.is_empty():
		return

	if character.get_active_tool_id() == slot_tool_id:
		character.holster_tool()
	else:
		character.hold_tool(slot_tool_id)


# Handles right-clicking a tool belt slot: holds inactive, holsters active, or switches tool (GSC-37 - GSC-39)
func _on_slot_right_clicked(index: int) -> void:
	if not character:
		return

	var slot_tool_id: String = character.get_tool_belt_slot(index)
	if slot_tool_id.is_empty():
		return

	# If already active, holster returning to empty hands (GSC-38)
	if character.get_active_tool_id() == slot_tool_id:
		character.holster_tool()
	# If inactive or different tool, hold it directly (GSC-37, GSC-39)
	else:
		character.hold_tool(slot_tool_id)
