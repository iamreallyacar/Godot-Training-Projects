extends Entity
class_name BoundaryStructure

# Directional edge-based boundary structure (Wall or Door) positioned between two adjacent tiles (BLP-1 - BLP-9).
# Horizontal walls/doors span 48x54 px (BLP-8); vertical walls/doors span 6x96 px (BLP-9).

const KIND: String = "boundary_structure"

# Structure types
const TYPE_WALL: String = "wall"
const TYPE_DOOR: String = "door"

# Structure orientations
const ORIENTATION_HORIZONTAL: String = "horizontal"
const ORIENTATION_VERTICAL: String = "vertical"

# Textures for front-facing (horizontal) structures (BLP-8)
const TEXTURE_WALL_FRONT: Texture2D = preload("res://assets/structures/structure_wall_front_placeholder.png")
const TEXTURE_DOOR_FRONT_CLOSED: Texture2D = preload("res://assets/structures/structure_door_front_closed_placeholder.png")
const TEXTURE_DOOR_FRONT_OPEN: Texture2D = preload("res://assets/structures/structure_door_front_open_placeholder.png")

# Textures for side-facing (vertical) structures (BLP-9)
const TEXTURE_WALL_SIDE: Texture2D = preload("res://assets/structures/structure_wall_side_placeholder.png")
const TEXTURE_DOOR_SIDE_CLOSED: Texture2D = preload("res://assets/structures/structure_door_side_closed_placeholder.png")
const TEXTURE_DOOR_SIDE_OPEN: Texture2D = preload("res://assets/structures/structure_door_side_open_placeholder.png")

# Structure type: wall or door
@export var structure_type: String = TYPE_WALL
# Orientation: horizontal (front-facing) or vertical (side-facing)
@export var orientation: String = ORIENTATION_HORIZONTAL
# First tile sharing this edge boundary
@export var tile_a: Vector2i = Vector2i.ZERO
# Second tile sharing this edge boundary
@export var tile_b: Vector2i = Vector2i.ZERO
# Open status for doors (BLP-7)
@export var is_open: bool = false
# Item ID of the placed building part (e.g. "wall", "door", BLD-11, BLD-12)
@export var item_id: String = ""
# True if placed by a player; unclaimed maps wipe player-built structures on weekly reset (WKC-6)
@export var is_player_built: bool = false

@onready var sprite: Sprite2D = $Sprite2D


# Called when entering scene tree for the first time
func _ready() -> void:
	if tile_a != tile_b:
		snap_to_edge(tile_a, tile_b)
	else:
		_update_visuals()


# Computes world position for a boundary structure given two adjacent tiles (BLP-4, BLP-5)
static func get_structure_position(target_tile_map: TileMapLayer, first_tile: Vector2i, second_tile: Vector2i) -> Vector2:
	# Horizontal edge: same column, different rows
	if first_tile.x == second_tile.x:
		var center_x: float = target_tile_map.map_to_local(first_tile).x
		var edge_y: float = (target_tile_map.map_to_local(first_tile).y + target_tile_map.map_to_local(second_tile).y) / 2.0
		return Vector2(center_x, edge_y + 3.0)

	# Vertical edge: same row, different columns
	var edge_x: float = (target_tile_map.map_to_local(first_tile).x + target_tile_map.map_to_local(second_tile).x) / 2.0
	var tile_bottom_y: float = target_tile_map.map_to_local(first_tile).y + 24.0
	return Vector2(edge_x, tile_bottom_y + 2.0)


# Returns true if local map position falls within this structure's clickable bounding box (BLD-11, BLD-12)
func contains_local_point(local_pos: Vector2) -> bool:
	# Ensure sprite and texture exist
	if not is_instance_valid(sprite):
		sprite = get_node_or_null("Sprite2D")
	if not is_instance_valid(sprite) or sprite.texture == null:
		return false

	# Grow bounds slightly so thin edges can be reliably clicked with the mouse
	var tex_size: Vector2 = sprite.texture.get_size()
	var bounds: Rect2 = Rect2(position + sprite.offset - tex_size / 2.0, tex_size).grow(4.0)
	return bounds.has_point(local_pos)


# Positions this structure along the shared boundary edge between two adjacent tiles (BLP-4, BLP-5)
func snap_to_edge(first_tile: Vector2i, second_tile: Vector2i) -> void:
	# Canonicalize tiles so tile_a has smaller coordinates
	if first_tile.x < second_tile.x or (first_tile.x == second_tile.x and first_tile.y < second_tile.y):
		tile_a = first_tile
		tile_b = second_tile
	else:
		tile_a = second_tile
		tile_b = first_tile

	grid_pos = tile_a

	if not is_instance_valid(sprite):
		sprite = get_node_or_null("Sprite2D")

	# Position structure and configure sprite offset so wall base sits on boundary edge
	# and base thickness eats 3 pixels into each of the two adjacent tiles (BLP-8, BLP-9)
	if tile_a.x == tile_b.x:
		orientation = ORIENTATION_HORIZONTAL
		# Horizontal edge between tile_a and tile_b (Y_edge = midpoint between tile centers)
		# Base of wall sits at Y_edge + 3 (eating 3 px into tile_b and 3 px into tile_a)
		if tile_map:
			var center_x: float = tile_map.map_to_local(tile_a).x
			var edge_y: float = (tile_map.map_to_local(tile_a).y + tile_map.map_to_local(tile_b).y) / 2.0
			position = Vector2(center_x, edge_y + 3.0)
		if sprite:
			# 54 px tall sprite rises upward from ground contact point at position.y
			sprite.offset = Vector2(0, -27)
	else:
		orientation = ORIENTATION_VERTICAL
		# Vertical edge between tile_a and tile_b (X_edge = midpoint between tile centers)
		# Base of wall sits at tile_bottom_y + 2 (so horizontal wall renders over it at corners, BLP-6)
		if tile_map:
			var edge_x: float = (tile_map.map_to_local(tile_a).x + tile_map.map_to_local(tile_b).x) / 2.0
			var tile_bottom_y: float = tile_map.map_to_local(tile_a).y + 24.0
			position = Vector2(edge_x, tile_bottom_y + 2.0)
		if sprite:
			# 96 px tall sprite rises upward from ground contact point at position.y
			sprite.offset = Vector2(0, -48)

	z_index = 0
	_update_visuals()


# Updates sprite texture matching structure type, orientation, and door open state
func _update_visuals() -> void:
	if not is_instance_valid(sprite):
		sprite = get_node_or_null("Sprite2D")
	if not is_instance_valid(sprite):
		return

	# Assign texture matching configuration
	if structure_type == TYPE_DOOR:
		if orientation == ORIENTATION_HORIZONTAL:
			sprite.texture = TEXTURE_DOOR_FRONT_OPEN if is_open else TEXTURE_DOOR_FRONT_CLOSED
		else:
			sprite.texture = TEXTURE_DOOR_SIDE_OPEN if is_open else TEXTURE_DOOR_SIDE_CLOSED
	else:
		if orientation == ORIENTATION_HORIZONTAL:
			sprite.texture = TEXTURE_WALL_FRONT
		else:
			sprite.texture = TEXTURE_WALL_SIDE


# Returns true if this structure blocks movement across its boundary edge (BLP-1, BLP-2)
func blocks_movement() -> bool:
	if structure_type == TYPE_WALL:
		return true
	# Doors allow pass-through without turn penalty (BLP-2)
	return false


# Updates door open/closed visual depending on whether any character occupies adjacent tiles (BLP-7)
func update_door_state(world: World) -> void:
	if structure_type != TYPE_DOOR:
		return

	# Check if any character occupies either tile sharing the door
	var should_open: bool = false
	for character in world.get_characters():
		if character.grid_pos == tile_a or character.grid_pos == tile_b:
			should_open = true
			break

	# Update visual if state changed
	if is_open != should_open:
		is_open = should_open
		_update_visuals()


# Returns entity kind for save recreation and scene lookup
func get_kind() -> String:
	return KIND


# Returns container name where boundary structures reside to Y-sort alongside characters (BLP-6)
func get_container_name() -> String:
	return "Characters"


# Serializes structure state to dictionary for network and save persistence
func save() -> Dictionary:
	return {
		"kind": KIND,
		"structure_type": structure_type,
		"orientation": orientation,
		"tile_a_x": tile_a.x,
		"tile_a_y": tile_a.y,
		"tile_b_x": tile_b.x,
		"tile_b_y": tile_b.y,
		"is_open": is_open,
		"item_id": item_id,
		"is_player_built": is_player_built,
	}


# Restores structure state from saved dictionary
func load_data(data: Dictionary) -> void:
	structure_type = SaveReader.read_string(data, "structure_type", TYPE_WALL, "BoundaryStructure")
	orientation = SaveReader.read_string(data, "orientation", ORIENTATION_HORIZONTAL, "BoundaryStructure")
	is_open = SaveReader.read_bool(data, "is_open", false, "BoundaryStructure")
	item_id = SaveReader.read_string(data, "item_id", "", "BoundaryStructure")
	is_player_built = SaveReader.read_bool(data, "is_player_built", false, "BoundaryStructure")

	var a_x: int = SaveReader.read_int(data, "tile_a_x", 0, "BoundaryStructure")
	var a_y: int = SaveReader.read_int(data, "tile_a_y", 0, "BoundaryStructure")
	var b_x: int = SaveReader.read_int(data, "tile_b_x", 0, "BoundaryStructure")
	var b_y: int = SaveReader.read_int(data, "tile_b_y", 0, "BoundaryStructure")

	snap_to_edge(Vector2i(a_x, a_y), Vector2i(b_x, b_y))
