extends CharacterBody2D

@export var speed: float = 120.0

@onready var sprite: AnimatedSprite2D = $Sprite2D if has_node("Sprite2D") else $AnimatedSprite2D
@onready var preview: Sprite2D = $BlockPreview
@onready var objects_layer: TileMapLayer = get_node_or_null("../ObjectsLayer")

# Inventory
var inventory: InventoryData
var facing_direction: String = "down"

func _ready() -> void:
	if preview:
		preview.top_level = true
		preview.modulate.a = 0.5 # 50% transparent ghost effect

	# Initialize 9-slot inventory & starter test items
	inventory = InventoryData.new(9)
	_setup_starter_items()
	
	inventory.active_slot_changed.connect(func(_idx): update_active_item_preview())
	inventory.slot_updated.connect(func(_idx): update_active_item_preview())
	
	# Find HotbarUI in scene and connect it
	var hotbar: HotbarUI = get_tree().root.find_child("HotbarUI", true, false)
	if hotbar:
		hotbar.setup(inventory)

	update_active_item_preview()

func _setup_starter_items() -> void:
	var wood_wall := ItemDatabase.get_item("wood_wall")
	if wood_wall:
		inventory.add_item(wood_wall, 20)

	var stone_wall := ItemDatabase.get_item("stone_wall")
	if stone_wall:
		inventory.add_item(stone_wall, 20)

	var wood_floor := ItemDatabase.get_item("wood_floor")
	if wood_floor:
		inventory.add_item(wood_floor, 20)

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	
	update_animation(direction)
	update_block_preview()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("place_block"):
		var target_cell := get_target_placement_cell()
		place_block(target_cell)

func update_active_item_preview() -> void:
	if not preview or not inventory:
		return
	
	var active_slot := inventory.get_active_slot()
	if active_slot and active_slot.item and active_slot.quantity > 0 and active_slot.item.is_placeable:
		preview.visible = true
		preview.region_enabled = true
		var coords := active_slot.item.tile_atlas_coords
		preview.region_rect = Rect2(coords.x * 17, coords.y * 17, 16, 16)
	else:
		preview.visible = false

func get_facing_step() -> Vector2i:
	match facing_direction:
		"up":
			return Vector2i(0, -1)
		"down":
			return Vector2i(0, 1)
		"left":
			return Vector2i(-1, 0)
		"right":
			return Vector2i(1, 0)
		_:
			return Vector2i(0, 1)

func get_player_rect() -> Rect2:
	var player_size := Vector2(16, 16)
	return Rect2(global_position - player_size / 2.0, player_size)

func is_player_overlapping_cell(cell: Vector2i) -> bool:
	if not objects_layer or not objects_layer.tile_set:
		return false
		
	var tile_size := Vector2(objects_layer.tile_set.tile_size)
	var cell_center_global := objects_layer.to_global(objects_layer.map_to_local(cell))
	var cell_rect := Rect2(cell_center_global - tile_size / 2.0, tile_size)
	
	return get_player_rect().intersects(cell_rect)

func is_cell_occupied(cell: Vector2i) -> bool:
	if not objects_layer:
		return false
	return objects_layer.get_cell_source_id(cell) != -1

func get_target_placement_cell() -> Vector2i:
	if not objects_layer:
		return Vector2i.ZERO
		
	var current_cell := objects_layer.local_to_map(objects_layer.to_local(global_position))
	var step := get_facing_step()
	var target_cell := current_cell + step
	
	var max_range := 10
	var steps_taken := 0
	while (is_player_overlapping_cell(target_cell) or is_cell_occupied(target_cell)) and steps_taken < max_range:
		target_cell += step
		steps_taken += 1
		
	return target_cell

func update_block_preview() -> void:
	if not preview or not preview.visible or not objects_layer:
		return
		
	var target_cell := get_target_placement_cell()
	preview.global_position = objects_layer.to_global(objects_layer.map_to_local(target_cell))

func place_block(cell: Vector2i) -> void:
	if not objects_layer or not inventory:
		return
		
	var active_slot := inventory.get_active_slot()
	if not active_slot or not active_slot.item or active_slot.quantity <= 0 or not active_slot.item.is_placeable:
		return
		
	objects_layer.set_cell(cell, active_slot.item.tile_source_id, active_slot.item.tile_atlas_coords)
	inventory.use_active_slot(1)

func update_animation(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		if abs(direction.x) > abs(direction.y):
			if direction.x > 0:
				facing_direction = "right"
			else:
				facing_direction = "left"
		else:
			if direction.y > 0:
				facing_direction = "down"
			else:
				facing_direction = "up"
		
		sprite.play("walk_" + facing_direction)
	else:
		sprite.play("idle_" + facing_direction)
