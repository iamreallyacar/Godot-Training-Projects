extends CanvasLayer
class_name InventoryWindow

# Asks the ActionSystem to drop items from a slot or from cursor. The window never changes ground items itself
signal drop_requested(slot_index: int, count: int, item_id: String)

const SLOT_SCENE: PackedScene = preload("res://scenes/ui/inventory_slot.tscn")

# Standardized minimum width for each equipment slot column to ensure uniform spacing
const EQUIPMENT_SLOT_CELL_WIDTH: float = 56.0

# The character being shown, if provided
var character: Character
# The inventory being shown, or null before the local player has a character
var inventory: Inventory
# The equipment being shown, or null before the local player has a character
var equipment: Equipment
# The species deciding which equipment slots appear
var species: SpeciesResource

# Currently held item on the mouse cursor
var _held_item_id: String = ""
var _held_count: int = 0

# Floating visual element following the mouse cursor when holding an item
var _held_item_cursor: Control
var _held_item_icon: TextureRect
var _held_count_label: Label

@onready var window: Control = $Window
@onready var slot_grid: GridContainer = %SlotGrid
@onready var equipment_container: Container = %EquipmentGrid
@onready var drop_one_button: Button = %DropOneButton
@onready var drop_all_button: Button = %DropAllButton


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Set up the floating cursor visual for holding items
	_setup_held_cursor_visual()
	_refresh()
	_refresh_equipment()


# Ensures any held item is returned to inventory if the window leaves the scene tree
func _exit_tree() -> void:
	_return_held_item_to_inventory()


# Updates the position of the floating item cursor every frame to track the mouse
func _process(_delta: float) -> void:
	if _held_item_cursor and _held_item_cursor.visible:
		_held_item_cursor.global_position = _held_item_cursor.get_global_mouse_position()


# Creates and configures the floating visual indicator that follows the cursor
func _setup_held_cursor_visual() -> void:
	_held_item_cursor = Control.new()
	_held_item_cursor.name = "HeldItemCursor"
	_held_item_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_held_item_cursor.z_index = 100
	_held_item_cursor.visible = false

	# Floating icon centered at mouse position
	_held_item_icon = TextureRect.new()
	_held_item_icon.custom_minimum_size = Vector2(32, 32)
	_held_item_icon.position = Vector2(-16, -16)
	_held_item_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_held_item_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_held_item_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_held_item_cursor.add_child(_held_item_icon)

	# Label showing stack count at bottom right of icon
	_held_count_label = Label.new()
	_held_count_label.position = Vector2(4, 2)
	_held_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_held_count_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_held_count_label.add_theme_constant_override("outline_size", 4)
	_held_count_label.add_theme_font_size_override("font_size", 10)
	_held_item_cursor.add_child(_held_count_label)

	add_child(_held_item_cursor)


# ==============================================================================
# Setup
# ==============================================================================

# Shows a character's inventory and equipment, replacing what was shown before
func set_character(new_character: Character) -> void:
	# Return any currently held item before switching character
	_return_held_item_to_inventory()

	character = new_character
	if character:
		set_inventory(character.inventory)
		set_equipment(character.equipment, character.species)
	else:
		set_inventory(null)
		set_equipment(null, null)


# Shows this inventory, replacing the one shown before
func set_inventory(new_inventory: Inventory) -> void:
	if inventory and inventory.changed.is_connected(_refresh):
		inventory.changed.disconnect(_refresh)

	# Follow the new inventory's changes, if there is one
	inventory = new_inventory
	if inventory:
		inventory.changed.connect(_refresh)
	_refresh()


# Shows this equipment and species slots, replacing the ones shown before
func set_equipment(new_equipment: Equipment, new_species: SpeciesResource = null) -> void:
	if equipment and equipment.changed.is_connected(_refresh_equipment):
		equipment.changed.disconnect(_refresh_equipment)

	# Follow the new equipment's changes, if there is one
	equipment = new_equipment
	species = new_species
	if equipment:
		equipment.changed.connect(_refresh_equipment)
	_refresh_equipment()


# ==============================================================================
# Input & Toggling
# ==============================================================================

# Opens and closes the window with the inventory key, or drops held item when clicking outside
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		toggle()
		return

	# Clicking outside the inventory window while holding an item drops it (GSC-24)
	if window.visible and has_held_item():
		var mouse_button_event := event as InputEventMouseButton
		if mouse_button_event and mouse_button_event.button_index == MOUSE_BUTTON_LEFT and mouse_button_event.pressed:
			var mouse_pos: Vector2 = mouse_button_event.position
			var window_rect: Rect2 = window.get_global_rect()
			if not window_rect.has_point(mouse_pos):
				# Drop all held items onto player's tile, costing one turn
				drop_requested.emit(-1, _held_count, _held_item_id)
				_clear_held_item()
				get_viewport().set_input_as_handled()


# Opens the window if it's closed, otherwise closes it and returns any held items (GSC-23)
func toggle() -> void:
	if window.visible:
		# Closing returns any item held on cursor back to the inventory
		_return_held_item_to_inventory()
		window.visible = false
	else:
		window.visible = true


# ==============================================================================
# Display
# ==============================================================================

# Redraws every slot and the drop buttons from the inventory
func _refresh() -> void:
	if not slot_grid:
		return

	var slot_count: int = inventory.get_capacity() if inventory else 0
	_build_slots(slot_count)

	# Fill each slot button from its inventory slot
	for index: int in slot_count:
		var slot_button: InventorySlot = slot_grid.get_child(index) as InventorySlot
		slot_button.set_contents(inventory.get_slot_item(index), inventory.get_slot_count(index))

	_update_slot_interactivity()
	_update_drop_buttons()


# Redraws every equipment slot from the equipment and species
func _refresh_equipment() -> void:
	if not equipment_container:
		return

	# Work out which slots to show from the species or equipment
	var slots_to_show: Array[String] = []
	if species and not species.equipment_slots.is_empty():
		slots_to_show = species.equipment_slots
	elif equipment:
		slots_to_show = equipment.get_slots()

	_build_equipment_slots(slots_to_show)

	# Fill each equipment slot button and label
	for index: int in slots_to_show.size():
		var slot_name: String = slots_to_show[index]
		var slot_cell: Control = equipment_container.get_child(index)
		var label: Label = slot_cell.get_node("SlotLabel") as Label
		var slot_button: InventorySlot = slot_cell.get_node("SlotButton") as InventorySlot
		label.text = Equipment.get_slot_display_name(slot_name)
		var item_id: String = equipment.get_slot_item(slot_name) if equipment else ""
		slot_button.set_contents(item_id, 1 if not item_id.is_empty() else 0)

	# Standardize all equipment cell widths so slots are spaced evenly
	var standardized_width: float = EQUIPMENT_SLOT_CELL_WIDTH
	for index: int in equipment_container.get_child_count():
		var cell: Control = equipment_container.get_child(index)
		var label: Label = cell.get_node_or_null("SlotLabel") as Label
		if label:
			standardized_width = maxf(standardized_width, label.get_combined_minimum_size().x)

	for index: int in equipment_container.get_child_count():
		var cell: Control = equipment_container.get_child(index)
		cell.custom_minimum_size = Vector2(standardized_width, 0)

	_update_slot_interactivity()


# Makes the grid hold exactly slot_count slot buttons
func _build_slots(slot_count: int) -> void:
	# Remove extra slots
	while slot_grid.get_child_count() > slot_count:
		var extra: Node = slot_grid.get_child(slot_grid.get_child_count() - 1)
		slot_grid.remove_child(extra)
		extra.queue_free()

	# Add missing slots with click handlers
	while slot_grid.get_child_count() < slot_count:
		var slot_button: InventorySlot = SLOT_SCENE.instantiate()
		slot_button.toggle_mode = false
		slot_button.pressed.connect(func() -> void: _on_inventory_slot_clicked(slot_button.get_index()))
		slot_button.right_clicked.connect(func() -> void: _on_inventory_slot_right_clicked(slot_button.get_index()))
		slot_grid.add_child(slot_button)


# Makes the equipment container hold exactly slots_to_show.size() slot entries
func _build_equipment_slots(slots_to_show: Array[String]) -> void:
	var required_count: int = slots_to_show.size()

	# Remove extra slots
	while equipment_container.get_child_count() > required_count:
		var extra: Node = equipment_container.get_child(equipment_container.get_child_count() - 1)
		equipment_container.remove_child(extra)
		extra.queue_free()

	# Add missing slots
	while equipment_container.get_child_count() < required_count:
		var cell := VBoxContainer.new()
		cell.custom_minimum_size = Vector2(EQUIPMENT_SLOT_CELL_WIDTH, 0)
		cell.add_theme_constant_override("separation", 2)
		cell.alignment = BoxContainer.ALIGNMENT_CENTER

		# Label above the slot button showing the slot name
		var label := Label.new()
		label.name = "SlotLabel"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 10)
		cell.add_child(label)

		# Slot button showing the equipped item icon (centered to stay square regardless of label width)
		var slot_button: InventorySlot = SLOT_SCENE.instantiate()
		slot_button.name = "SlotButton"
		slot_button.toggle_mode = false
		slot_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		slot_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot_button.pressed.connect(func() -> void: _on_equipment_cell_clicked(cell))
		cell.add_child(slot_button)

		equipment_container.add_child(cell)


# Updates clickability of slots based on whether an item is held on cursor
func _update_slot_interactivity() -> void:
	var holding: bool = has_held_item()

	# Inventory slots: enabled if holding an item or slot holds an item
	if slot_grid:
		for index: int in slot_grid.get_child_count():
			var slot_button: InventorySlot = slot_grid.get_child(index) as InventorySlot
			if slot_button:
				var has_item: bool = inventory != null and not inventory.get_slot_item(index).is_empty()
				slot_button.disabled = not (holding or has_item)

	# Equipment slots: enabled if holding an item or slot has equipped item
	if equipment_container and equipment:
		var slots_to_show: Array[String] = []
		if species and not species.equipment_slots.is_empty():
			slots_to_show = species.equipment_slots
		else:
			slots_to_show = equipment.get_slots()

		for index: int in equipment_container.get_child_count():
			var slot_cell: Control = equipment_container.get_child(index)
			var slot_button: InventorySlot = slot_cell.get_node_or_null("SlotButton") as InventorySlot
			if slot_button and index < slots_to_show.size():
				var slot_name: String = slots_to_show[index]
				var has_item: bool = not equipment.is_slot_empty(slot_name)
				slot_button.disabled = not (holding or has_item)


# Enables drop buttons only while an item is held on cursor
func _update_drop_buttons() -> void:
	var holding: bool = has_held_item()
	drop_one_button.disabled = not holding
	drop_all_button.disabled = not holding


# Updates the floating cursor visual to match the currently held item
func _update_held_item_display() -> void:
	if not _held_item_cursor:
		return

	if not has_held_item():
		_held_item_cursor.visible = false
		return

	# Show the held item icon and count
	var item: ItemResource = GameData.get_item(_held_item_id)
	if item:
		_held_item_icon.texture = item.get_display_icon()
		_held_count_label.text = str(_held_count) if _held_count > 1 else ""
		_held_item_cursor.visible = true
		_held_item_cursor.global_position = _held_item_cursor.get_global_mouse_position()
	else:
		_held_item_cursor.visible = false


# Clears the held item state and hides the floating cursor
func _clear_held_item() -> void:
	_held_item_id = ""
	_held_count = 0
	_update_held_item_display()
	_update_drop_buttons()
	_update_slot_interactivity()


# Clears and returns the held item on the cursor (for tool belt assignment, GSC-36)
func take_held_item() -> Dictionary:
	var result: Dictionary = {"item": _held_item_id, "count": _held_count}
	_clear_held_item()
	return result


# Returns held items back into inventory; drops any remainder on tile (GSC-23)
func _return_held_item_to_inventory() -> void:
	if not has_held_item():
		return

	# If inventory exists, try to put items back into slots
	if inventory:
		var leftover: int = inventory.add_item(_held_item_id, _held_count)
		if leftover > 0:
			drop_requested.emit(-1, leftover, _held_item_id)
	else:
		drop_requested.emit(-1, _held_count, _held_item_id)

	_clear_held_item()


# ==============================================================================
# Queries
# ==============================================================================

# Returns true if an item is currently held on the cursor
func has_held_item() -> bool:
	return not _held_item_id.is_empty() and _held_count > 0


# Returns the id of the item currently held on the cursor
func get_held_item_id() -> String:
	return _held_item_id


# Returns the count of the item currently held on the cursor
func get_held_count() -> int:
	return _held_count


# ==============================================================================
# Slot Interaction Callbacks
# ==============================================================================

# Handles clicking on an inventory slot: picks up, places, swaps, or merges (GSC-20, GSC-21)
func _on_inventory_slot_clicked(index: int) -> void:
	if not inventory or index < 0 or index >= inventory.get_capacity():
		return

	# 1. Cursor is empty: pick up the slot's stack onto cursor (GSC-20)
	if not has_held_item():
		var slot_item: String = inventory.get_slot_item(index)
		var slot_count: int = inventory.get_slot_count(index)
		if slot_item.is_empty() or slot_count <= 0:
			return

		_held_item_id = slot_item
		_held_count = slot_count
		inventory.remove_from_slot(index, slot_count)
		_update_held_item_display()
		_update_drop_buttons()
		_update_slot_interactivity()
		return

	# 2. Cursor is holding an item (GSC-21)
	var target_item: String = inventory.get_slot_item(index)

	# 2A. Target slot is empty: place entire held stack into slot
	if inventory.is_slot_empty(index):
		inventory.set_slot(index, _held_item_id, _held_count)
		_clear_held_item()
		return

	# 2B. Target slot has the same item: merge stacks up to max stack
	if target_item == _held_item_id:
		var leftover: int = inventory.merge_into_slot(index, _held_item_id, _held_count)
		if leftover < _held_count:
			_held_count = leftover
			if _held_count <= 0:
				_clear_held_item()
			else:
				_update_held_item_display()
			return

	# 2C. Target slot has a different item or is at max stack: swap them
	var old_slot: Dictionary = inventory.swap_slot(index, _held_item_id, _held_count)
	_held_item_id = old_slot.get("item", "")
	_held_count = old_slot.get("count", 0)
	_update_held_item_display()
	_update_drop_buttons()
	_update_slot_interactivity()


# Handles right-clicking an inventory slot: holds a tool or carries furniture (GSC-40, GSC-31, BLD-5)
func _on_inventory_slot_right_clicked(index: int) -> void:
	if not inventory or not character or index < 0 or index >= inventory.get_capacity():
		return

	# Retrieve item from the right-clicked inventory slot
	var item_id: String = inventory.get_slot_item(index)
	if item_id.is_empty():
		return

	# If the item is a tool, hold it directly in hand or holster if active (GSC-40)
	var item: ItemResource = GameData.get_item(item_id)
	if item and item.is_tool():
		if character.get_active_tool_id() == item_id:
			character.holster_tool()
		else:
			character.hold_tool(item_id)
		return

	# If the item is a building part or furniture, grab it as carried furniture overhead (GSC-31, BLD-5)
	if item and item.is_building_part():
		# Return any currently carried furniture back into inventory
		if character.has_carried_furniture():
			var old_carried: String = character.get_carried_furniture_id()
			character.clear_carried_furniture()
			inventory.add_item(old_carried, 1)

		# Remove one item from the slot and carry it overhead
		inventory.remove_from_slot(index, 1)
		character.carry_furniture(item_id)
		_refresh()
		return


# Handles clicking on an equipment slot cell: picks up or equips/swaps (GSC-22)
func _on_equipment_cell_clicked(cell: Control) -> void:
	if not equipment or not equipment_container:
		return

	var slots_to_show: Array[String] = []
	if species and not species.equipment_slots.is_empty():
		slots_to_show = species.equipment_slots
	else:
		slots_to_show = equipment.get_slots()

	var index: int = cell.get_index()
	if index < 0 or index >= slots_to_show.size():
		return
	var slot_name: String = slots_to_show[index]

	# 1. Cursor is empty: pick up the equipped item onto cursor (GSC-22)
	if not has_held_item():
		if equipment.is_slot_empty(slot_name):
			return
		var unequipped_id: String = equipment.unequip(slot_name)
		if not unequipped_id.is_empty():
			_held_item_id = unequipped_id
			_held_count = 1
			_update_held_item_display()
			_update_drop_buttons()
			_update_slot_interactivity()
		return

	# 2. Cursor is holding an item: check if it can be equipped in this slot
	if not equipment.can_equip(slot_name, _held_item_id):
		return

	# 2A. Equipment slot is empty: equip one item from cursor
	if equipment.is_slot_empty(slot_name):
		equipment.equip(slot_name, _held_item_id)
		_held_count -= 1
		if _held_count <= 0:
			_clear_held_item()
		else:
			_update_held_item_display()
		_update_drop_buttons()
		_update_slot_interactivity()
		return

	# 2B. Equipment slot has an item: swap if held count is exactly 1
	if _held_count == 1:
		var old_equipped_id: String = equipment.unequip(slot_name)
		equipment.equip(slot_name, _held_item_id)
		_held_item_id = old_equipped_id
		_held_count = 1
		_update_held_item_display()
		_update_drop_buttons()
		_update_slot_interactivity()


# ==============================================================================
# Button Callbacks
# ==============================================================================

# Drops 1 item from the cursor stack onto player tile (GSC-24)
func _on_drop_one_button_pressed() -> void:
	if not has_held_item():
		return

	# Drop 1 item and keep the rest on the cursor
	drop_requested.emit(-1, 1, _held_item_id)
	_held_count -= 1
	if _held_count <= 0:
		_clear_held_item()
	else:
		_update_held_item_display()
	_update_drop_buttons()
	_update_slot_interactivity()


# Drops all items from the cursor stack onto player tile (GSC-24)
func _on_drop_all_button_pressed() -> void:
	if not has_held_item():
		return

	# Drop all items and clear the cursor
	drop_requested.emit(-1, _held_count, _held_item_id)
	_clear_held_item()


# Opens or closes the window from the on-screen button
func _on_toggle_button_pressed() -> void:
	toggle()
