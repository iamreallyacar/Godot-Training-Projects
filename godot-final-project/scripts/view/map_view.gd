class_name MapView
extends Node2D
# Draws the map a client knows about and keeps the camera on it

const TILE_SIZE: int = 48

# What each Terrain.Ground looks like. A ground with several variants gets one per tile, picked by _variant_index
const GROUND_TILES: Dictionary[int, Array] = {
	Terrain.Ground.GRASS: [
		preload("res://assets/tiles/tile_grass_flat.png"),
		preload("res://assets/tiles/tile_grass_medium.png"),
		preload("res://assets/tiles/tile_grass_tall.png"),
	],
	Terrain.Ground.FOREST_FLOOR: [preload("res://assets/tiles/tile_forest_placeholder.png")],
	Terrain.Ground.WATER: [preload("res://assets/tiles/tile_ocean_placeholder.png")],
	Terrain.Ground.DIRT: [preload("res://assets/tiles/tile_dirt.png")],
}

# Large primes that scatter neighbouring tiles across the variants
const VARIANT_SCATTER_X: int = 73856093
const VARIANT_SCATTER_Y: int = 19349663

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


# Returns what a ground looks like on a tile
func tile_texture(ground: int, tile: Vector2i) -> Texture2D:
	assert(GROUND_TILES.has(ground), "No tile is drawn for ground %d" % ground)
	var variants: Array = GROUND_TILES[ground]
	var texture: Texture2D = variants[_variant_index(tile, variants.size())]
	return texture


# [Provisional] Picks a tile's variant from its position alone, so it never changes between draws, loads or
# players, and needs nothing in the save
func _variant_index(tile: Vector2i, variant_count: int) -> int:
	return posmod((tile.x * VARIANT_SCATTER_X) ^ (tile.y * VARIANT_SCATTER_Y), variant_count)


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

	# A tile taller than TILE_SIZE sits on its square's bottom edge and reaches into the tile above, like grass blades,
	# so rows are drawn top to bottom for the overhang to land on top of the row before
	for y: int in client.map_size:
		for x: int in client.map_size:
			var ground_texture: Texture2D = tile_texture(client.ground_at(Vector2i(x, y)), Vector2i(x, y))
			var overhang: float = ground_texture.get_height() - TILE_SIZE
			draw_texture(ground_texture, Vector2(x, y) * TILE_SIZE - Vector2(0.0, overhang))

	# Sprites sit in the middle of their tile, whatever their size
	for entry: Dictionary in client.objects_in_draw_order():
		var path: String = entry["sprite"]
		var texture: Texture2D = sprite_texture(path)
		var tile: Vector2i = entry["tile"]
		draw_texture(texture, tile_center(tile) - texture.get_size() / 2.0)
