extends CanvasLayer
class_name InventoryWindow

# Asks the ActionSystem to drop items from a slot. The window never changes the inventory itself
signal drop_requested(slot_index: int, count: int)

const SLOT_SCENE: PackedScene = preload("res://scenes/ui/inventory_slot.tscn")

# The character being shown, if provided
var character: Character
# The inventory being shown, or null before the local player has a character
var inventory: Inventory
# The equipment being shown, or null before the local player has a character
var equipment: Equipment
# The species deciding which equipment slots appear
var species: SpeciesResource
# The slot picked for dropping, or -1 if none
var selected_slot: int = -1

# Shared by every slot, so only one can be selected at a time
var slot_group := ButtonGroup.new()

@onready var window: Control = $Window
@onready var slot_grid: GridContainer = %SlotGrid
@onready var equipment_container: Container = %EquipmentGrid
@onready var drop_one_button: Button = %DropOneButton
@onready var drop_all_button: Button = %DropAllButton


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Clicking the selected slot again deselects it
	slot_group.allow_unpress = true
	_refresh()
	_refresh_equipment()


# ==============================================================================
# Setup
# ==============================================================================

# Shows a character's inventory and equipment, replacing what was shown before
func set_character(new_character: Character) -> void:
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
	if not slot_grid:
		return

	var slot_count: int = inventory.slots.size() if inventory else 0
	_build_slots(slot_count)

	# Fill each slot button from its inventory slot
	for index: int in slot_count:
		var slot_button: InventorySlot = slot_grid.get_child(index)
		slot_button.set_contents(inventory.get_slot_item(index), inventory.get_slot_count(index))

	# Forget a selection whose slot has been emptied
	if selected_slot >= 0 and (not inventory or inventory.get_slot_count(selected_slot) == 0):
		_select_slot(-1)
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
		cell.add_theme_constant_override("separation", 2)
		cell.alignment = BoxContainer.ALIGNMENT_CENTER

		# Label above the slot button showing the slot name
		var label := Label.new()
		label.name = "SlotLabel"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 10)
		cell.add_child(label)

		# Slot button showing the equipped item icon
		var slot_button: InventorySlot = SLOT_SCENE.instantiate()
		slot_button.name = "SlotButton"
		cell.add_child(slot_button)

		equipment_container.add_child(cell)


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
