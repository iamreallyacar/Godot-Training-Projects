class_name CombatText
extends Node2D
# Shows each attack above its target (see [[Requirements/Hit Rules]]). Each text is a child of this node

const MISS_TEXT: String = "miss"

# [Provisional] How a text looks; nothing in the requirements fixes these
const SHOW_SECONDS: float = 0.8
const RISE_PIXELS: float = 32.0
const LABEL_WIDTH: float = 96.0
const DRAW_ORDER: int = 10

var client: GameClient
var map_view: MapView


# Returns what an attack shows; a hit for 0 says 0, so it is not mistaken for a miss
static func text_for(hit: bool, damage: int) -> String:
	return str(damage) if hit else MISS_TEXT


# Starts showing the attacks a client hears about, in place of any client shown before
func show_client(new_client: GameClient, new_map_view: MapView) -> void:
	if client != null:
		client.object_attacked.disconnect(_on_object_attacked)
		client.map_received.disconnect(_clear)
	client = new_client
	map_view = new_map_view
	z_index = DRAW_ORDER
	client.object_attacked.connect(_on_object_attacked)
	client.map_received.connect(_clear)


# Takes away what is showing, which belongs to the map the client just left
func _clear() -> void:
	for label: Node in get_children():
		label.queue_free()


# Floats a text up from the top of the target's tile, then removes it
func _on_object_attacked(target_id: int, hit: bool, damage: int) -> void:
	var center: Vector2 = map_view.tile_center(client.tile_of(target_id))
	var label: Label = Label.new()
	label.text = text_for(hit, damage)
	label.custom_minimum_size.x = LABEL_WIDTH
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = center - Vector2(LABEL_WIDTH / 2.0, MapView.TILE_SIZE)
	add_child(label)

	# Rising and fading run together; the text is gone when they end
	var tween: Tween = label.create_tween().set_parallel()
	tween.tween_property(label, "position:y", label.position.y - RISE_PIXELS, SHOW_SECONDS)
	tween.tween_property(label, "modulate:a", 0.0, SHOW_SECONDS)
	tween.chain().tween_callback(label.queue_free)
