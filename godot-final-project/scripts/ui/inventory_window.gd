extends CanvasLayer
class_name InventoryWindow

# Asks the ActionSystem to drop items from a slot. The window never changes the inventory itself
signal drop_requested(slot_index: int, count: int)

const SLOT_SCENE: PackedScene = preload("res://scenes/ui/inventory_slot.tscn")

# The inventory being shown, or null before the local player has a character
var inventory: Inventory
# The slot picked for dropping, or -1 if none
var selected_slot: int = -1

# Shared by every slot, so only one can be selected at a time
var slot_group := ButtonGroup.new()

@onready var window: Control = $Window
@onready var slot_grid: GridContainer = $Window/MarginContainer/VBoxContainer/SlotGrid
@onready var drop_one_button: Button = $Window/MarginContainer/VBoxContainer/ButtonRow/DropOneButton
@onready var drop_all_button: Button = $Window/MarginContainer/VBoxContainer/ButtonRow/DropAllButton


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Clicking the selected slot again deselects it
	slot_group.allow_unpress = true
	_refresh()


# ==============================================================================
# Setup
# ==============================================================================

# Shows this inventory, replacing the one shown before
func set_inventory(new_inventory: Inventory) -> void:
	if inventory and inventory.changed.is_connected(_refresh):
		inventory.changed.disconnect(_refresh)

	inventory = new_inventory
	if inventory:
		inventory.changed.connect(_refresh)
	_refresh()


# ==============================================================================
# Input
# ==============================================================================

# Opens and closes the window with the inventory key
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		toggle()


# Opens the window if it's closed, otherwise closes it
func toggle() -> void:
	window.visible = not window.visible


# ==============================================================================
# Display
# ==============================================================================

# Redraws every slot and the drop buttons from the inventory
func _refresh() -> void:
	var slot_count: int = inventory.slots.size() if inventory else 0
	_build_slots(slot_count)

	for index in slot_count:
		var slot_button: InventorySlot = slot_grid.get_child(index)
		slot_button.set_contents(inventory.get_slot_item(index), inventory.get_slot_count(index))

	# Forget a selection whose slot has been emptied
	if selected_slot >= 0 and (not inventory or inventory.get_slot_count(selected_slot) == 0):
		_select_slot(-1)
	_update_drop_buttons()


# Makes the grid hold exactly slot_count slot buttons
func _build_slots(slot_count: int) -> void:
	# Remove extra slots. remove_child first, since queue_free leaves them in the grid until the frame ends
	while slot_grid.get_child_count() > slot_count:
		var extra: Node = slot_grid.get_child(slot_grid.get_child_count() - 1)
		slot_grid.remove_child(extra)
		extra.queue_free()

	# Add missing slots
	while slot_grid.get_child_count() < slot_count:
		var slot_button: InventorySlot = SLOT_SCENE.instantiate()
		slot_button.button_group = slot_group
		slot_button.toggled.connect(_on_slot_toggled)
		slot_grid.add_child(slot_button)


# Selects a slot, or clears the selection with -1
func _select_slot(index: int) -> void:
	selected_slot = index
	if index < 0:
		var pressed: BaseButton = slot_group.get_pressed_button()
		if pressed:
			pressed.set_pressed_no_signal(false)
	_update_drop_buttons()


# Enables the drop buttons only while a slot is selected
func _update_drop_buttons() -> void:
	var has_selection: bool = selected_slot >= 0
	drop_one_button.disabled = not has_selection
	drop_all_button.disabled = not has_selection


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Remembers the slot that is pressed now, or none if it was clicked again
# Reads the group rather than the toggled slot, since switching slots also unpresses the old one
func _on_slot_toggled(_is_pressed: bool) -> void:
	var pressed: BaseButton = slot_group.get_pressed_button()
	selected_slot = pressed.get_index() if pressed else -1
	_update_drop_buttons()


# Asks to drop one item from the selected slot
func _on_drop_one_button_pressed() -> void:
	drop_requested.emit(selected_slot, 1)


# Asks to drop the whole stack in the selected slot
func _on_drop_all_button_pressed() -> void:
	drop_requested.emit(selected_slot, inventory.get_slot_count(selected_slot))


# Opens or closes the window from the on-screen button
func _on_toggle_button_pressed() -> void:
	toggle()
