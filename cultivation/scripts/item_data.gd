class_name ItemData
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var max_stack: int = 99
@export var is_placeable: bool = false
@export var has_collision: bool = false
@export var tile_source_id: int = 0
@export var tile_atlas_coords: Vector2i = Vector2i.ZERO

# Helper: automatically generates an AtlasTexture icon from the tile sheet if no custom icon was set
func get_icon_texture() -> Texture2D:
	if icon:
		return icon
	if is_placeable:
		var atlas_tex := AtlasTexture.new()
		atlas_tex.atlas = preload("res://assets/roguelikeSheet_transparent.png")
		# 16x16 tile with 1px separation = 17px step
		atlas_tex.region = Rect2(tile_atlas_coords.x * 17, tile_atlas_coords.y * 17, 16, 16)
		return atlas_tex
	return null
