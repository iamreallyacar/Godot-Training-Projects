class_name MapView
extends Node2D
# Draws the map a client knows about and keeps the camera on it

const TILE_SIZE: int = 48
const GRASS_TILE: Texture2D = preload("res://assets/tiles/tile_grass_placeholder.png")
const SCATTER_TILE: Texture2D = preload("res://assets/tiles/tile_forest_placeholder.png")

# One tile in this many shows SCATTER_TILE (see Requirements/World.md, Wild Map Generation)
const SCATTER_SPACING: int = 12

var client: GameClient

# A drawn texture must stay referenced, or it is freed before the frame renders
var _sprites: Dictionary[String, Texture2D] = {}

@onready var camera: Camera2D = $Camera


# Starts drawing what the given client knows
func show_client(new_client: GameClient) -> void:
	client = new_client
	client.map_received.connect(_on_map_received)
	client.object_moved.connect(_on_object_moved)
	client.object_removed.connect(_on_object_removed)


# Moves the camera and redraws when a new map arrives
func _on_map_received() -> void:
	var pixels: int = client.map_size * TILE_SIZE
	camera.limit_right = pixels
	camera.limit_bottom = pixels
	_follow_player()
	queue_redraw()


# Redraws when an object moves
func _on_object_moved(_id: int) -> void:
	_follow_player()
	queue_redraw()


# Redraws when an object leaves the map
func _on_object_removed(_id: int) -> void:
	queue_redraw()


# Keeps the camera on this client's player
func _follow_player() -> void:
	camera.position = tile_center(client.player_tile())
	camera.reset_smoothing()


# Returns the texture for a sprite path, loading it the first time
func sprite_texture(path: String) -> Texture2D:
	if not _sprites.has(path):
		var texture: Texture2D = load(path)
		assert(texture != null, "Missing sprite %s" % path)
		_sprites[path] = texture
	return _sprites[path]


# Returns the ground drawn on a tile; it depends only on the tile, so every client draws the same
func tile_texture(tile: Vector2i) -> Texture2D:
	return SCATTER_TILE if hash(tile) % SCATTER_SPACING == 0 else GRASS_TILE


# Returns the tile under the cursor
func hovered_tile() -> Vector2i:
	return _tile_at(get_global_mouse_position())


# Returns the tile under a pixel of the screen, as a mouse event reports it
func tile_on_screen(pixel: Vector2) -> Vector2i:
	return _tile_at(get_canvas_transform().affine_inverse() * pixel)


# Returns the tile under a pixel of the map
func _tile_at(pixel: Vector2) -> Vector2i:
	return Vector2i((pixel / TILE_SIZE).floor())


# Returns the pixel at the middle of a tile
func tile_center(tile: Vector2i) -> Vector2:
	return Vector2(tile * TILE_SIZE) + Vector2(TILE_SIZE, TILE_SIZE) / 2.0


# Draws the tiles, then the objects on top of them
func _draw() -> void:
	if client == null or not client.has_map():
		return

	# The map is plain grass until it has terrain; identical tiles would hide every step
	for y: int in client.map_size:
		for x: int in client.map_size:
			draw_texture(tile_texture(Vector2i(x, y)), Vector2(x, y) * TILE_SIZE)

	# Sprites sit in the middle of their tile, whatever their size
	for entry: Dictionary in client.objects:
		var path: String = entry["sprite"]
		var texture: Texture2D = sprite_texture(path)
		var tile: Vector2i = entry["tile"]
		draw_texture(texture, tile_center(tile) - texture.get_size() / 2.0)
