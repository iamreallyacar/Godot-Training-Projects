extends Node

## Central registry for all items and blocks in the game.
## Loaded automatically from CSV data into typed ItemData resources.

const DEFAULT_CSV_PATH := "res://data/items.csv"

var _items: Dictionary = {} # Dictionary[String, ItemData]

func _ready() -> void:
	load_items_from_csv(DEFAULT_CSV_PATH)

## Parses a CSV file and registers items in memory.
func load_items_from_csv(path: String) -> void:
	_items.clear()
	
	if not FileAccess.file_exists(path):
		push_error("ItemDatabase: File not found at '%s'" % path)
		return
		
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("ItemDatabase: Failed to open '%s'" % path)
		return

	# Parse header row to map column names to their index
	var headers := file.get_csv_line()
	var col_map: Dictionary = {}
	for i in range(headers.size()):
		col_map[headers[i].strip_edges()] = i

	# Required columns check
	var required_cols := ["id", "name", "description", "max_stack", "is_placeable", "has_collision", "tile_source_id", "atlas_x", "atlas_y"]
	for col in required_cols:
		if not col_map.has(col):
			push_error("ItemDatabase: Missing required column '%s' in %s" % [col, path])
			return

	var count := 0
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.is_empty():
			continue
		
		# Skip empty rows or comment lines starting with #
		var first_cell := row[0].strip_edges()
		if first_cell.is_empty() or first_cell.begins_with("#"):
			continue
		
		if row.size() < headers.size():
			continue

		var item := ItemData.new()
		item.id = row[col_map["id"]].strip_edges()
		item.name = row[col_map["name"]].strip_edges()
		item.description = row[col_map["description"]].strip_edges()
		item.max_stack = row[col_map["max_stack"]].strip_edges().to_int()
		
		var placeable_str := row[col_map["is_placeable"]].strip_edges().to_lower()
		item.is_placeable = (placeable_str == "true" or placeable_str == "1")
		
		var collision_str := row[col_map["has_collision"]].strip_edges().to_lower()
		item.has_collision = (collision_str == "true" or collision_str == "1")
		
		item.tile_source_id = row[col_map["tile_source_id"]].strip_edges().to_int()
		var atlas_x := row[col_map["atlas_x"]].strip_edges().to_int()
		var atlas_y := row[col_map["atlas_y"]].strip_edges().to_int()
		item.tile_atlas_coords = Vector2i(atlas_x, atlas_y)
		
		_items[item.id] = item
		count += 1

	print("ItemDatabase: Successfully loaded %d items from %s" % [count, path])

## Retrieves an ItemData by its unique ID.
func get_item(id: String) -> ItemData:
	if not _items.has(id):
		push_warning("ItemDatabase: Item with ID '%s' not found." % id)
		return null
	return _items[id]

## Checks whether an item ID exists in the database.
func has_item(id: String) -> bool:
	return _items.has(id)

## Returns all registered items as an Array.
func get_all_items() -> Array[ItemData]:
	var result: Array[ItemData] = []
	for item in _items.values():
		result.append(item)
	return result
