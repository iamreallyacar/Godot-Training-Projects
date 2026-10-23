extends Button
class_name InventorySlot

@onready var icon_rect: TextureRect = $Icon
@onready var count_label: Label = $CountLabel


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
