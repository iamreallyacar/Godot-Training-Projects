class_name TagHover
extends RichTextLabel
# Shows the object under the cursor and every tag it has (see Requirements/Objects.md, Tags)

# [Provisional] The shades of the colours Requirements/Teams.md, Display names
const PLAYER_COLOR: Color = Color.DEEP_SKY_BLUE
const FRIENDLY_COLOR: Color = Color.LIME_GREEN
const ENEMY_COLOR: Color = Color.TOMATO
const NEUTRAL_COLOR: Color = Color.WHITE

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


# Returns the colour of an object's name for the player looking at it
static func name_color(entry: Dictionary) -> Color:
	if entry["is_player"]:
		return PLAYER_COLOR
	match entry["seen_as"]:
		Relations.Seen.ENEMY:
			return ENEMY_COLOR
		Relations.Seen.FRIENDLY, Relations.Seen.OWN_GROUP:
			return FRIENDLY_COLOR
	return NEUTRAL_COLOR


# Returns the shown text: the description with its first line, the name, in the name's colour
static func rich_text(entry: Dictionary) -> String:
	var lines: PackedStringArray = describe(entry).split("\n")
	lines[0] = "[color=#%s]%s[/color]" % [name_color(entry).to_html(false), lines[0]]
	return "\n".join(lines)


# Follows the cursor to whatever object is on its tile
func _process(_delta: float) -> void:
	var entry: Dictionary = client.object_at(map_view.hovered_tile())
	visible = not entry.is_empty()
	if visible:
		text = rich_text(entry)
