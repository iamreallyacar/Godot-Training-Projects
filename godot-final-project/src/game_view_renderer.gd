class_name GameViewRenderer
extends RefCounted

const BACKGROUND_COLOR := Color(0.08, 0.08, 0.1)
const WALL_COLOR := Color(0.23, 0.23, 0.28)
const FLOOR_COLOR := Color(0.42, 0.36, 0.27)
const STAIRS_COLOR := Color(0.85, 0.7, 0.28)
const STAIRS_STRIPE_COLOR := Color(0.42, 0.32, 0.12)
const GOAL_COLOR := Color(0.95, 0.82, 0.22)
const GRID_COLOR := Color(0.16, 0.16, 0.19)
const TEXT_COLOR := Color(0.95, 0.95, 0.95)
const BURNING_CUE_COLOR := Color(1.0, 0.52, 0.12)
const BURNING_INNER_COLOR := Color(1.0, 0.84, 0.24)
const WET_CUE_COLOR := Color(0.22, 0.62, 1.0)
const FROZEN_CUE_COLOR := Color(0.45, 0.94, 1.0)


func get_entity_visual(kind: StringName) -> EntityVisual:
	var visual := EntityVisual.new()
	match kind:
		&"player":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.3, 0.8, 0.95)
		&"slime":
			visual.shape = EntityVisual.Shape.CIRCLE
			visual.color = Color(0.4, 0.85, 0.35)
		&"acid_slime":
			visual.shape = EntityVisual.Shape.DOWN_TRIANGLE
			visual.color = Color(0.68, 0.92, 0.22)
		&"armored_brute":
			visual.shape = EntityVisual.Shape.WIDE_RECTANGLE
			visual.color = Color(0.34, 0.35, 0.38)
		&"hungry_beast":
			visual.shape = EntityVisual.Shape.HEXAGON
			visual.color = Color(0.75, 0.26, 0.22)
		&"knight":
			visual.shape = EntityVisual.Shape.TALL_RECTANGLE
			visual.color = Color(0.72, 0.76, 0.82)
		&"guardian":
			visual.shape = EntityVisual.Shape.DIAMOND
			visual.color = Color(0.85, 0.22, 0.55)
		&"campfire":
			visual.shape = EntityVisual.Shape.TRIANGLE
			visual.color = Color(0.9, 0.45, 0.1)
		&"torch":
			visual.shape = EntityVisual.Shape.VERTICAL_BAR
			visual.color = Color(0.95, 0.7, 0.2)
		&"wooden_crate":
			visual.shape = EntityVisual.Shape.SQUARE
			visual.color = Color(0.55, 0.36, 0.18)
		&"water_puddle":
			visual.shape = EntityVisual.Shape.OVAL
			visual.color = Color(0.2, 0.45, 0.85)
		&"water_flask":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.4, 0.7, 0.95)
		&"edible_ration":
			visual.shape = EntityVisual.Shape.DIAMOND
			visual.color = Color(0.4, 0.7, 0.25)
		&"clay_pot":
			visual.shape = EntityVisual.Shape.TRAPEZOID
			visual.color = Color(0.72, 0.4, 0.28)
		&"heavy_stone":
			visual.shape = EntityVisual.Shape.HEXAGON
			visual.color = Color(0.5, 0.5, 0.55)
		&"moss_tuft":
			visual.shape = EntityVisual.Shape.CLUSTER
			visual.color = Color(0.25, 0.5, 0.3)
		&"metal_door":
			visual.shape = EntityVisual.Shape.TALL_RECTANGLE
			visual.color = Color(0.56, 0.58, 0.62)
		&"acid_pool":
			visual.shape = EntityVisual.Shape.OVAL
			visual.color = Color(0.45, 0.88, 0.2)
		&"acid_vial":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.58, 0.92, 0.26)
		&"fixing_resin":
			visual.shape = EntityVisual.Shape.CLUSTER
			visual.color = Color(0.74, 0.52, 0.22)
		&"spark_crystal":
			visual.shape = EntityVisual.Shape.DIAMOND
			visual.color = Color(0.95, 0.9, 0.28)
		&"metal_grate":
			visual.shape = EntityVisual.Shape.SQUARE
			visual.color = Color(0.46, 0.5, 0.56)
		&"frost_vent":
			visual.shape = EntityVisual.Shape.OVAL
			visual.color = Color(0.55, 0.9, 0.96)
		&"frost_flask":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.68, 0.95, 1.0)
		&"explosive_keg":
			visual.shape = EntityVisual.Shape.TRAPEZOID
			visual.color = Color(0.82, 0.2, 0.16)
		&"honey_jar":
			visual.shape = EntityVisual.Shape.TRAPEZOID
			visual.color = Color(0.92, 0.68, 0.16)
		&"honey_spill":
			visual.shape = EntityVisual.Shape.OVAL
			visual.color = Color(0.86, 0.6, 0.14)
		&"sweetcake":
			visual.shape = EntityVisual.Shape.ROUNDED_SQUARE
			visual.color = Color(0.95, 0.55, 0.75)
		&"petrify_flask":
			visual.shape = EntityVisual.Shape.VERTICAL_BAR
			visual.color = Color(0.62, 0.62, 0.66)
		_:
			visual.shape = EntityVisual.Shape.NEUTRAL
			visual.color = Color(0.8, 0.8, 0.85)
	return visual


func get_tag_cue(tag: StringName) -> TagCueVisual:
	var cue := TagCueVisual.new()
	cue.tag = tag
	match tag:
		&"Burning":
			cue.kind = TagCueVisual.CueKind.FLAME_FLICKER
			cue.color = BURNING_CUE_COLOR
			cue.label = "orange flame flicker"
		&"Wet":
			cue.kind = TagCueVisual.CueKind.DROPLETS
			cue.color = WET_CUE_COLOR
			cue.label = "blue droplets"
		&"Frozen":
			cue.kind = TagCueVisual.CueKind.ICE_BORDER
			cue.color = FROZEN_CUE_COLOR
			cue.label = "cyan ice border"
		_:
			cue.kind = TagCueVisual.CueKind.NONE
			cue.color = Color.TRANSPARENT
			cue.label = ""
	return cue


func get_entity_tag_cues(entity: EntityState) -> Array[TagCueVisual]:
	var cues: Array[TagCueVisual] = []
	if entity == null:
		return cues
	for tag: StringName in entity.tags:
		var cue := get_tag_cue(tag)
		if cue.kind != TagCueVisual.CueKind.NONE:
			cues.append(cue)
	return cues


func get_entity_health_text(entity: EntityState) -> String:
	if entity == null or entity.max_health <= 0:
		return ""
	return "%d/%d" % [entity.health, entity.max_health]


func draw_background(canvas: CanvasItem, canvas_size: Vector2) -> void:
	canvas.draw_rect(Rect2(Vector2.ZERO, canvas_size), BACKGROUND_COLOR)


func draw_floor(
	canvas: CanvasItem, floor: FloorDefinition, map_origin: Vector2, tile_size: int
) -> void:
	for y: int in floor.tiles.size():
		var row := floor.tiles[y]
		for x: int in row.length():
			var tile := row[x]
			var rect := Rect2(
				map_origin + Vector2(x * tile_size, y * tile_size),
				Vector2(tile_size, tile_size)
			)
			canvas.draw_rect(rect, _tile_color(tile))
			if tile == ">" or tile == "<":
				var bar := Rect2(
					rect.position + Vector2(4, 9),
					Vector2(tile_size - 8, tile_size - 18)
				)
				canvas.draw_rect(bar, STAIRS_COLOR)
				for stripe: int in 3:
					var stripe_y := bar.position.y + 4.0 + stripe * 6.0
					canvas.draw_line(
						Vector2(bar.position.x + 2.0, stripe_y),
						Vector2(bar.position.x + bar.size.x - 2.0, stripe_y),
						STAIRS_STRIPE_COLOR,
						2.0
					)
			elif tile == "G":
				var center := rect.position + rect.size * 0.5
				canvas.draw_arc(center, tile_size * 0.34, 0.0, TAU, 32, GOAL_COLOR, 4.0)
			canvas.draw_rect(rect, GRID_COLOR, false, 1.0)


func draw_entities(
	canvas: CanvasItem,
	snapshot: WorldSnapshot,
	floor_number: int,
	map_origin: Vector2,
	tile_size: int
) -> void:
	if snapshot == null:
		return
	for floor: FloorSnapshot in snapshot.floors:
		if floor.number != floor_number:
			continue
		for entity: EntityState in floor.entities:
			if entity.carrier_slot != -1:
				continue
			_draw_entity(canvas, entity, map_origin, tile_size)


func _draw_entity(
	canvas: CanvasItem, entity: EntityState, map_origin: Vector2, tile_size: int
) -> void:
	var center := (
		map_origin
		+ Vector2(entity.position) * tile_size
		+ Vector2(tile_size, tile_size) * 0.5
	)
	var visual := get_entity_visual(entity.kind)
	_draw_visual(canvas, visual.shape, center, visual.color)
	if entity.category == EntityState.Category.CHARACTER:
		canvas.draw_arc(center, 20.0, 0.0, TAU, 32, TEXT_COLOR, 2.0)
	for cue: TagCueVisual in get_entity_tag_cues(entity):
		_draw_tag_cue(canvas, cue, center, tile_size)
	var health_text := get_entity_health_text(entity)
	if not health_text.is_empty():
		canvas.draw_string(
			ThemeDB.fallback_font,
			center + Vector2(-24.0, -22.0),
			health_text,
			HORIZONTAL_ALIGNMENT_CENTER,
			48.0,
			14,
			TEXT_COLOR
		)


func _draw_tag_cue(
	canvas: CanvasItem, cue: TagCueVisual, center: Vector2, tile_size: int
) -> void:
	var half := float(tile_size) * 0.5 - 2.0
	match cue.kind:
		TagCueVisual.CueKind.FLAME_FLICKER:
			var outer := PackedVector2Array([
				center + Vector2(10.0, -17.0),
				center + Vector2(4.0, -5.0),
				center + Vector2(16.0, -5.0),
			])
			var inner := PackedVector2Array([
				center + Vector2(10.0, -13.0),
				center + Vector2(7.0, -6.0),
				center + Vector2(13.0, -6.0),
			])
			canvas.draw_colored_polygon(outer, cue.color)
			canvas.draw_colored_polygon(inner, BURNING_INNER_COLOR)
		TagCueVisual.CueKind.DROPLETS:
			var offsets: Array[Vector2] = [
				Vector2(-12.0, -10.0),
				Vector2(-14.0, 2.0),
				Vector2(-8.0, 10.0),
			]
			for offset: Vector2 in offsets:
				canvas.draw_circle(center + offset, 3.2, cue.color)
		TagCueVisual.CueKind.ICE_BORDER:
			var border := Rect2(center - Vector2(half, half), Vector2(half * 2.0, half * 2.0))
			canvas.draw_rect(border, cue.color, false, 3.0)
			canvas.draw_line(
				border.position, border.position + Vector2(6.0, 6.0), cue.color, 2.0
			)
			canvas.draw_line(
				border.position + Vector2(border.size.x, 0.0),
				border.position + Vector2(border.size.x - 6.0, 6.0),
				cue.color,
				2.0
			)


func _draw_visual(
	canvas: CanvasItem, shape: EntityVisual.Shape, center: Vector2, color: Color
) -> void:
	match shape:
		EntityVisual.Shape.CIRCLE:
			canvas.draw_circle(center, 16.0, color)
		EntityVisual.Shape.SQUARE:
			canvas.draw_rect(Rect2(center - Vector2(14, 14), Vector2(28, 28)), color)
		EntityVisual.Shape.ROUNDED_SQUARE:
			canvas.draw_rect(Rect2(center - Vector2(12, 14), Vector2(24, 28)), color)
			canvas.draw_rect(Rect2(center - Vector2(14, 12), Vector2(28, 24)), color)
			var corners: Array[Vector2] = [
				center + Vector2(-11, -11),
				center + Vector2(11, -11),
				center + Vector2(-11, 11),
				center + Vector2(11, 11),
			]
			for corner: Vector2 in corners:
				canvas.draw_circle(corner, 3.0, color)
		EntityVisual.Shape.OVAL:
			canvas.draw_colored_polygon(_ellipse_points(center, Vector2(16, 11)), color)
		EntityVisual.Shape.TRIANGLE:
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -14),
				center + Vector2(-13, 12),
				center + Vector2(13, 12),
			]), color)
		EntityVisual.Shape.DOWN_TRIANGLE:
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-13, -12),
				center + Vector2(13, -12),
				center + Vector2(0, 14),
			]), color)
		EntityVisual.Shape.DIAMOND:
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -16),
				center + Vector2(15, 0),
				center + Vector2(0, 16),
				center + Vector2(-15, 0),
			]), color)
		EntityVisual.Shape.TRAPEZOID:
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(-10, -14),
				center + Vector2(10, -14),
				center + Vector2(15, 14),
				center + Vector2(-15, 14),
			]), color)
		EntityVisual.Shape.HEXAGON:
			canvas.draw_colored_polygon(PackedVector2Array([
				center + Vector2(0, -16),
				center + Vector2(14, -8),
				center + Vector2(14, 8),
				center + Vector2(0, 16),
				center + Vector2(-14, 8),
				center + Vector2(-14, -8),
			]), color)
		EntityVisual.Shape.VERTICAL_BAR:
			canvas.draw_rect(Rect2(center - Vector2(5, 15), Vector2(10, 30)), color)
		EntityVisual.Shape.TALL_RECTANGLE:
			canvas.draw_rect(Rect2(center - Vector2(9, 16), Vector2(18, 32)), color)
		EntityVisual.Shape.WIDE_RECTANGLE:
			canvas.draw_rect(Rect2(center - Vector2(16, 10), Vector2(32, 20)), color)
		EntityVisual.Shape.CLUSTER:
			canvas.draw_circle(center + Vector2(-7, 3), 8.0, color)
			canvas.draw_circle(center + Vector2(7, 3), 8.0, color)
			canvas.draw_circle(center + Vector2(0, -6), 8.0, color)
		_:
			canvas.draw_rect(Rect2(center - Vector2(13, 13), Vector2(26, 26)), color)


func _ellipse_points(center: Vector2, radii: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in 24:
		var angle := TAU * float(index) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points


func _tile_color(tile: String) -> Color:
	if tile == "#":
		return WALL_COLOR
	return FLOOR_COLOR
