class_name TagHover
extends Label
# Shows the object under the cursor and every tag it has (see Requirements/Objects.md, Tags)

var client: GameClient
var map_view: MapView


# Returns the text for what a client knows about an object
static func describe(entry: Dictionary) -> String:
	var name_text: String = entry["name"]
	var lines: Array[String] = [name_text]

	# Only objects with HP have this line
	if entry.has("hp"):
		lines.append("HP %d / %d" % [entry["hp"], entry["max_hp"]])

	# Each tag says what it is
	var tags: Array = entry["tags"]
	for tag: Dictionary in tags:
		lines.append("%s: %s" % [tag["name"], tag["description"]])
	return "\n".join(lines)


# Follows the cursor to whatever object is on its tile
func _process(_delta: float) -> void:
	var entry: Dictionary = client.object_at(map_view.hovered_tile())
	visible = not entry.is_empty()
	if visible:
		text = describe(entry)
