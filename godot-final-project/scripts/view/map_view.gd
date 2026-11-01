class_name MapView
extends Node2D
# Draws the map a client knows about and keeps the camera on it

const TILE_SIZE: int = 48
const GRASS_TILE: Texture2D = preload("res://assets/tiles/tile_grass_placeholder.png")
const FOREST_TILE: Texture2D = preload("res://assets/tiles/tile_forest_placeholder.png")

# [Provisional] Each biome's ground and the tile scattered on it, until biomes come from content data
const BIOME_TILES: Dictionary[String, Array] = {
	"Field": [GRASS_TILE, FOREST_TILE],
	"Forest": [FOREST_TILE, GRASS_TILE],
}

# One tile in this many shows the scattered tile (see Requirements/World.md, Wild Map Generation)
const SCATTER_SPACING: int = 12

var client: GameClient

# A drawn texture must stay referenced, or it is freed before the frame renders
var _sprites: Dictionary[String, Texture2D] = {}

@onready var camera: Camera2D = $Camera


# Starts drawing what the given client knows, in place of any client shown before
func show_client(new_client: GameClient) -> void:
	if client != null:
		client.map_received.disconnect(_on_map_received)
		client.object_added.disconnect(_on_object_added)
		client.object_moved.disconnect(_on_object_moved)
		client.object_changed.disconnect(_on_object_changed)
		client.object_removed.disconnect(_on_object_removed)
	client = new_client
	client.map_received.connect(_on_map_received)
	client.object_added.connect(_on_object_added)
	client.object_moved.connect(_on_object_moved)
	client.object_changed.connect(_on_object_changed)
	client.object_removed.connect(_on_object_removed)

	# A client that has already joined will not be sent its map again
	if client.has_map():
		_on_map_received()


# Moves the camera and redraws when a new map arrives
func _on_map_received() -> void:
	var pixels: int = client.map_size * TILE_SIZE
	camera.limit_right = pixels
	camera.limit_bottom = pixels
	_follow_player()
	queue_redraw()


# Redraws when an object joins the map
func _on_object_added(_id: int) -> void:
	queue_redraw()


# Redraws when an object moves
func _on_object_moved(_id: int) -> void:
	_follow_player()
	queue_redraw()


# Redraws when what the client knows of an object changes, as how it is seen decides the draw order
func _on_object_changed(_id: int) -> void:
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


# Returns the ground drawn on a tile; it depends only on the biome and tile, so every client draws the same
func tile_texture(biome: String, tile: Vector2i) -> Texture2D:
	assert(BIOME_TILES.has(biome), "No ground is drawn for biome %s" % biome)
	var tiles: Array = BIOME_TILES[biome]
	var ground: Texture2D = tiles[0]
	var scattered: Texture2D = tiles[1]
	return scattered if hash(tile) % SCATTER_SPACING == 0 else ground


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
			draw_texture(tile_texture(client.map_biome, Vector2i(x, y)), Vector2(x, y) * TILE_SIZE)

	# Sprites sit in the middle of their tile, whatever their size
	for entry: Dictionary in client.objects_in_draw_order():
		var path: String = entry["sprite"]
		var texture: Texture2D = sprite_texture(path)
		var tile: Vector2i = entry["tile"]
		draw_texture(texture, tile_center(tile) - texture.get_size() / 2.0)
