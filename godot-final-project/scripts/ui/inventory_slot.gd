extends Button
class_name InventorySlot

@onready var icon_rect: TextureRect = $Icon
@onready var count_label: Label = $CountLabel


# Shows an item and its count, or nothing if item_path is empty
func set_contents(item_path: String, count: int) -> void:
	var item := ItemResource.from_path(item_path)
	if item == null:
		icon_rect.texture = null
		count_label.text = ""
		tooltip_text = ""
		disabled = true
		return

	icon_rect.texture = item.get_display_icon()
	count_label.text = str(count) if count > 1 else ""
	tooltip_text = item.display_name
	disabled = false
