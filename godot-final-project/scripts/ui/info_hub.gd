extends CanvasLayer
class_name InfoHub

# Shows the name, team and HP of the character under the mouse, and hides over nothing

# A tile the mouse can never be over, so the next lookup always runs
const NO_TILE: Vector2i = Vector2i(2147483647, 2147483647)

@onready var panel: PanelContainer = $Panel
@onready var name_label: Label = %NameLabel
@onready var team_label: Label = %TeamLabel
@onready var hp_label: Label = %HPLabel

# Tick to also show the hovered character's energy and queued action while developing (host only)
@export var show_debug_info: bool = false

# The world whose characters can be hovered
var world: World
# The tile map used to turn the mouse position into a tile
var tile_map: TileMapLayer
# The character currently shown
var character: Character
# Returns the debug text for a character. Set on the host only, since clients don't know energy or actions
var debug_source: Callable
# Shows the debug text under the HP, added in code so the scene stays unchanged
var _debug_label: Label
# The tile the mouse was over last frame, so the lookup only runs when it changes
var hovered_tile: Vector2i = NO_TILE


# Starts hidden until the mouse is over a character
func _ready() -> void:
	panel.visible = false

	# The debug line sits under the HP
	_debug_label = Label.new()
	_debug_label.visible = false
	hp_label.get_parent().add_child(_debug_label)


# Follows a world, so its characters can be hovered
func set_world(new_world: World) -> void:
	world = new_world
	tile_map = world.tile_map
	_hide()


# Checks what the mouse is over and updates the hub when it changes
func _process(_delta: float) -> void:
	# Nothing to hover without a world. A map being unloaded leaves the scene tree before it is freed
	if not is_instance_valid(world) or not is_instance_valid(tile_map) or not tile_map.is_inside_tree():
		_hide()
		return

	# The shown character may have been defeated or despawned
	if character and not is_instance_valid(character):
		character = null
		hovered_tile = NO_TILE

	# Energy changes every step, so the debug line is refreshed every frame
	_update_debug_label()

	# Only look again when the mouse moves onto another tile, or the shown character moved away
	var tile: Vector2i = tile_map.local_to_map(tile_map.get_local_mouse_position())
	if tile == hovered_tile and (character == null or character.grid_pos == tile):
		return
	hovered_tile = tile

	# Show the first character on the tile, or hide over nothing
	var found: Array[Character] = world.get_characters_at(tile)
	if found.is_empty():
		_hide()
	else:
		_show_character(found[0])


# Shows a character, and follows its HP and team as they change
func _show_character(new_character: Character) -> void:
	if new_character == character:
		panel.visible = true
		return
	_disconnect_character()

	# Follow the new character's HP and team
	character = new_character
	character.hp_changed.connect(_on_hp_changed)
	character.team_changed.connect(_on_team_changed)

	# Fill in the text
	name_label.text = _get_display_name(character)
	team_label.text = str(Character.Team.find_key(character.team)).capitalize()
	_on_hp_changed(character.hp, character.get_max_hp())
	panel.visible = true


# Hides the hub and stops following the shown character
func _hide() -> void:
	_disconnect_character()
	character = null
	panel.visible = false


# Stops following the shown character's HP and team, if it still exists
func _disconnect_character() -> void:
	if is_instance_valid(character):
		if character.hp_changed.is_connected(_on_hp_changed):
			character.hp_changed.disconnect(_on_hp_changed)
		if character.team_changed.is_connected(_on_team_changed):
			character.team_changed.disconnect(_on_team_changed)


# Refreshes the team label when the displayed character's team changes
func _on_team_changed(new_team: Character.Team) -> void:
	team_label.text = str(Character.Team.find_key(new_team)).capitalize()


# Returns the character's name, falling back to its species for unnamed NPCs
func _get_display_name(target: Character) -> String:
	return target.get_display_name()


# Shows the shown character's energy and action, when the debug view is on and this computer knows them
func _update_debug_label() -> void:
	var showing: bool = show_debug_info and debug_source.is_valid() and is_instance_valid(character)
	_debug_label.visible = showing
	if showing:
		_debug_label.text = debug_source.call(character)


# Redraws the HP text
func _on_hp_changed(hp: int, max_hp: int) -> void:
	hp_label.text = "HP %d / %d" % [hp, max_hp]
