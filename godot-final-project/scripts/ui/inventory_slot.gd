extends Button
class_name InventorySlot

# Emitted when the slot button is clicked with the right mouse button
signal right_clicked

@onready var icon_rect: TextureRect = $Icon
@onready var count_label: Label = $CountLabel


# Handles right-click input events on the slot
func _gui_input(event: InputEvent) -> void:
	var mouse_event := event as InputEventMouseButton
	if mouse_event and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_RIGHT:
		right_clicked.emit()


# Shows an item and its count, or nothing if item_id is empty
func set_contents(item_id: String, count: int) -> void:
	var item := GameData.get_item(item_id)
	if item == null:
		icon_rect.texture = null
		count_label.text = ""
		tooltip_text = ""
		disabled = true
		return

	# Show the item, with a count only when there's more than one
	icon_rect.texture = item.get_display_icon()
	count_label.text = str(count) if count > 1 else ""
	tooltip_text = item.get_tooltip_text()
	disabled = false
