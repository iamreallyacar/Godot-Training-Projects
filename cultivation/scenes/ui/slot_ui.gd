class_name SlotUI
extends PanelContainer

@onready var icon_rect: TextureRect = $MarginContainer/Icon
@onready var count_label: Label = $CountLabel
@onready var key_label: Label = $KeyLabel

@export var normal_modulate: Color = Color(0.7, 0.7, 0.7, 0.9)
@export var active_modulate: Color = Color(1.0, 0.9, 0.3, 1.0) # Yellow glow for active slot

var current_slot_data: SlotData

func _ready() -> void:
	_ensure_nodes()
	set_active(false)
	_update_display()

func _ensure_nodes() -> void:
	if not icon_rect:
		icon_rect = get_node_or_null("MarginContainer/Icon")
	if not count_label:
		count_label = get_node_or_null("CountLabel")
	if not key_label:
		key_label = get_node_or_null("KeyLabel")

func set_slot_data(slot_data: SlotData) -> void:
	current_slot_data = slot_data
	_update_display()

func set_key_number(num: int) -> void:
	_ensure_nodes()
	if key_label:
		key_label.text = str(num)

func _update_display() -> void:
	_ensure_nodes()
	if not icon_rect:
		return

	if current_slot_data and current_slot_data.item and current_slot_data.quantity > 0:
		icon_rect.texture = current_slot_data.item.get_icon_texture()
		icon_rect.visible = true
		if count_label:
			count_label.text = str(current_slot_data.quantity) if current_slot_data.quantity > 1 else ""
	else:
		icon_rect.texture = null
		icon_rect.visible = false
		if count_label:
			count_label.text = ""

func set_active(is_active: bool) -> void:
	self_modulate = active_modulate if is_active else normal_modulate
