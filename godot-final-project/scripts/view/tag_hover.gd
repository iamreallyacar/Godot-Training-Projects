class_name TagHover
extends RichTextLabel
# Shows the object under the cursor, every tag it has and what each mouse button would do to it (see
# [[Requirements/Objects#Tags]] and [[Requirements/Controls#Mouse Buttons]])

# [Provisional] The shades of the colours named in [[Requirements/Teams#Display]]
const PLAYER_COLOR: Color = Color.DEEP_SKY_BLUE
const FRIENDLY_COLOR: Color = Color.LIME_GREEN
const ENEMY_COLOR: Color = Color.TOMATO
const NEUTRAL_COLOR: Color = Color.WHITE

# How each mouse button is named in the tooltip
const BUTTON_LINES: Dictionary[String, String] = {"left": "Left click", "right": "Right click", "middle": "Middle click"}

var client: GameClient
var map_view: MapView

# What the host was last asked about, and its answer as tooltip lines; only the host knows the rules
var _asked: Array = []
var _interactions: String = ""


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


# Returns the lines saying what each mouse button would do; a button with nothing to do has none
static func interaction_text(reply: Dictionary) -> String:
	var lines: Array[String] = []
	for button: String in BUTTON_LINES:
		var listed: Array = reply[button]
		if not listed.is_empty():
			lines.append("%s: %s" % [BUTTON_LINES[button], ", ".join(listed)])
	return "\n".join(lines)


# Starts showing what a client knows, in place of any client shown before
func show_client(new_client: GameClient, new_map_view: MapView) -> void:
	client = new_client
	map_view = new_map_view
	_asked = []
	_interactions = ""


# Follows the cursor to whatever object is on its tile
func _process(_delta: float) -> void:
	show_tile(map_view.hovered_tile())


# Shows the object in focus on a tile, or nothing if it has none
func show_tile(tile: Vector2i) -> void:
	var entry: Dictionary = client.object_at(tile)
	visible = not entry.is_empty()
	if visible:
		var focus: int = entry["id"]
		_ask_about(tile, focus)
		text = rich_text(entry) if _interactions.is_empty() else "%s\n%s" % [rich_text(entry), _interactions]


# Asks the host what each button would do, once for each thing that could change the answer. An answer to
# an older question is dropped, as the cursor has moved on
func _ask_about(tile: Vector2i, focus: int) -> void:
	var asking: Array = [tile, focus, client.player_tile()]
	if asking == _asked:
		return
	_asked = asking
	_interactions = ""
	var request: Dictionary = {"type": InteractionsRequest.TYPE, "tile": tile, "focus": focus}
	client.ask(request, func(reply: Dictionary) -> void:
		if asking == _asked:
			_interactions = interaction_text(reply)
	)
