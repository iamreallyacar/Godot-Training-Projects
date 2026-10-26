extends CanvasLayer
class_name InfoHub

# Shows the name, team and HP of the character under the mouse, and hides over nothing

# A tile the mouse can never be over, so the next lookup always runs
const NO_TILE: Vector2i = Vector2i(2147483647, 2147483647)

# Team name colors (TEM-7: allies green, enemies red, neutrals white)
const COLOR_ALLY: Color = Color.GREEN
const COLOR_ENEMY: Color = Color.RED
const COLOR_NEUTRAL: Color = Color.WHITE

# Team priority order for multiple characters on the same tile (GSC-16)
# Hostile (0) > Neutral (1) > Friendly (2) > Player (3)
const TEAM_PRIORITY: Dictionary[Character.Team, int] = {
	Character.Team.HOSTILE: 0,
	Character.Team.NEUTRAL: 1,
	Character.Team.FRIENDLY: 2,
	Character.Team.PLAYER: 3,
}

@onready var panel: PanelContainer = $Panel
@onready var name_label: Label = %NameLabel
@onready var team_label: Label = %TeamLabel
@onready var hp_label: Label = %HPLabel

# Tick to also show the hovered character's energy and queued action while developing (host only)
@export var show_debug_info: bool = false

# The world whose characters can be hovered
var world: World
# The maps manager used to query world map danger ratings
var maps: Maps
# The local player character whose standing tile is tracked on the world map
var player: Character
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
# Total number of characters on the tile during the last check
var _last_character_count: int = 0
# Additional characters count on the current tile
var _current_extra_count: int = 0
# Last world map tile displayed, so the danger rating only recalculates when changed
var _last_world_map_tile: Vector2i = NO_TILE
# Last danger rating displayed on the world map
var _last_danger_rating: int = -1


# Starts hidden until the mouse is over a character
func _ready() -> void:
	# Hide panel initially
	panel.visible = false

	# The debug line sits under the HP
	_debug_label = Label.new()
	_debug_label.visible = false
	hp_label.get_parent().add_child(_debug_label)


# Follows a world, so its characters can be hovered
func set_world(new_world: World, new_maps: Maps = null) -> void:
	# Update world reference, maps manager, and tile map
	world = new_world
	if is_instance_valid(new_maps):
		maps = new_maps
	tile_map = world.tile_map
	_hide()


# Checks what the mouse is over and updates the hub when it changes
func _process(_delta: float) -> void:
	# Nothing to hover without a world. A map being unloaded leaves the scene tree before it is freed
	if not is_instance_valid(world) or not is_instance_valid(tile_map) or not tile_map.is_inside_tree():
		_hide()
		return

	# On the world map, entity hover is suppressed and standing tile danger is shown (WLM-26, WMS-6, WMS-7)
	if world.is_world_map:
		_update_world_map_display()
		return

	# The shown character may have been defeated or despawned
	if character and not is_instance_valid(character):
		character = null
		hovered_tile = NO_TILE

	# Energy changes every step, so the debug line is refreshed every frame
	_update_debug_label()

	# Turn mouse position into a tile coordinate and update display
	var tile: Vector2i = tile_map.local_to_map(tile_map.get_local_mouse_position())
	update_tile(tile)


# Updates the displayed information for the given tile
func update_tile(tile: Vector2i) -> void:
	# Cannot check without a valid world reference
	if not is_instance_valid(world):
		_hide()
		return

	# On the world map, entity hover is suppressed and standing tile danger is shown (WLM-26, WMS-6, WMS-7)
	if world.is_world_map:
		_update_world_map_display()
		return

	# Check characters standing on the requested tile
	var found: Array[Character] = world.get_characters_at(tile)
	if found.is_empty():
		_hide()
		hovered_tile = tile
		return

	# If tile, character, and count have not changed, keep current display
	if tile == hovered_tile and character != null and character.grid_pos == tile and found.size() == _last_character_count:
		return

	# Record tile and count state
	hovered_tile = tile
	_last_character_count = found.size()

	# Sort characters by team priority (GSC-16) and show the primary character with stack count (GSC-17)
	var sorted_characters: Array[Character] = _sort_by_priority(found)
	var primary_character: Character = sorted_characters[0]
	var extra_count: int = sorted_characters.size() - 1
	_show_character(primary_character, extra_count)


# Sorts characters by team priority: Hostile > Neutral > Friendly > Player
func _sort_by_priority(characters: Array[Character]) -> Array[Character]:
	# Create a copy and sort by priority rank
	var sorted_list: Array[Character] = characters.duplicate()
	sorted_list.sort_custom(func(a: Character, b: Character) -> bool:
		return _get_character_priority(a) < _get_character_priority(b)
	)
	return sorted_list


# Returns the priority rank of a character for tile stacking display
func _get_character_priority(target: Character) -> int:
	# Look up team priority rank, defaulting to lowest priority
	return TEAM_PRIORITY.get(target.team, 99)


# Shows a character, and follows its HP and team as they change
func _show_character(new_character: Character, extra_count: int = 0) -> void:
	# Update extra count for display
	_current_extra_count = extra_count

	# Restore team and HP label visibility when displaying characters
	team_label.visible = true
	hp_label.visible = true

	# If the character is already shown, refresh the name label and ensure visible
	if new_character == character:
		_update_name_label(character, extra_count)
		panel.visible = true
		return

	# Clean up previous character connections
	_disconnect_character()

	# Follow the new character's HP and team
	character = new_character
	character.hp_changed.connect(_on_hp_changed)
	character.team_changed.connect(_on_team_changed)

	# Fill in the text, team color, and show panel
	_update_name_label(character, extra_count)
	team_label.text = str(Character.Team.find_key(character.team)).capitalize()
	_on_hp_changed(character.hp, character.get_max_hp())
	panel.visible = true


# Updates the name label text with display name, extra count (GSC-17), and team color (TEM-7)
func _update_name_label(target: Character, extra_count: int) -> void:
	# Set base display name and append extra character count if any
	var base_name: String = _get_display_name(target)
	if extra_count > 0:
		name_label.text = "%s (+%d more)" % [base_name, extra_count]
	else:
		name_label.text = base_name

	# Apply team-specific color to the name label
	_apply_team_color(target.team)


# Applies name color based on team (TEM-7: allies green, enemies red, neutrals white)
func _apply_team_color(target_team: Character.Team) -> void:
	# Choose color based on team relation
	var color: Color = COLOR_NEUTRAL
	if target_team == Character.Team.HOSTILE:
		color = COLOR_ENEMY
	elif target_team == Character.Team.PLAYER or target_team == Character.Team.FRIENDLY:
		color = COLOR_ALLY

	# Set color override on the name label
	name_label.add_theme_color_override("font_color", color)


# Hides the hub and stops following the shown character
func _hide() -> void:
	# Clear character tracking and state
	_disconnect_character()
	character = null
	_last_character_count = 0
	_current_extra_count = 0
	hovered_tile = NO_TILE
	_last_world_map_tile = NO_TILE
	_last_danger_rating = -1

	# Reset label visibility for character displays
	if is_instance_valid(team_label):
		team_label.visible = true
	if is_instance_valid(hp_label):
		hp_label.visible = true

	# Hide panel if valid
	if is_instance_valid(panel):
		panel.visible = false


# Updates the Info Hub display for the world map, showing the danger rating of the standing tile (WLM-26, WMS-6, WMS-7)
func _update_world_map_display() -> void:
	# Disconnect any previously hovered character
	_disconnect_character()
	character = null

	# Suppress debug label on world map
	if is_instance_valid(_debug_label):
		_debug_label.visible = false

	# Cannot display danger rating without a valid maps manager
	if not is_instance_valid(maps):
		_hide()
		return

	# Retrieve the active player character
	var current_player: Character = _get_player()
	if not is_instance_valid(current_player):
		_hide()
		return

	# Query danger rating for the player's current standing tile
	var standing_tile: Vector2i = current_player.grid_pos
	var map_type: String = world.get_map_type_at(standing_tile)
	var danger: int = maps.get_tile_danger_rating(standing_tile, map_type)

	# Avoid unnecessary redraws if tile and danger have not changed
	if standing_tile == _last_world_map_tile and danger == _last_danger_rating and panel.visible:
		return

	# Record tile and danger state
	_last_world_map_tile = standing_tile
	_last_danger_rating = danger

	# Update name label to show danger rating
	name_label.text = "Danger: %d" % danger
	name_label.add_theme_color_override("font_color", COLOR_NEUTRAL)

	# Hide team and HP labels on the world map
	team_label.text = ""
	team_label.visible = false
	hp_label.text = ""
	hp_label.visible = false

	# Show panel container
	panel.visible = true


# Returns the active player character on the current world
func _get_player() -> Character:
	# Return explicitly assigned player if valid
	if is_instance_valid(player):
		return player

	# Without a valid world, no player can be found
	if not is_instance_valid(world):
		return null

	# Look up player by local slot
	if world.players.has(Network.local_slot):
		return world.players[Network.local_slot]

	# Check any registered player on this world
	if not world.players.is_empty():
		return world.players.values()[0]

	# Search world entities for a player character
	for entity: Entity in world.entities.values():
		var character_entity := entity as Character
		if is_instance_valid(character_entity) and character_entity.is_player:
			return character_entity

	# Return null if no active player character is found
	return null


# Stops following the shown character's HP and team, if it still exists
func _disconnect_character() -> void:
	# Disconnect signals if connected
	if is_instance_valid(character):
		if character.hp_changed.is_connected(_on_hp_changed):
			character.hp_changed.disconnect(_on_hp_changed)
		if character.team_changed.is_connected(_on_team_changed):
			character.team_changed.disconnect(_on_team_changed)


# Refreshes the team label and name color when the displayed character's team changes
func _on_team_changed(new_team: Character.Team) -> void:
	# Update team label text
	team_label.text = str(Character.Team.find_key(new_team)).capitalize()

	# Re-apply team color to name label
	_apply_team_color(new_team)


# Returns the character's name, falling back to its species for unnamed NPCs
func _get_display_name(target: Character) -> String:
	# Query character display name
	return target.get_display_name()


# Shows the shown character's energy and action, when the debug view is on and this computer knows them
func _update_debug_label() -> void:
	# Determine if debug label should be shown
	var showing: bool = show_debug_info and debug_source.is_valid() and is_instance_valid(character)
	_debug_label.visible = showing
	if showing:
		_debug_label.text = debug_source.call(character)


# Redraws the HP text
func _on_hp_changed(hp: int, max_hp: int) -> void:
	# Format HP text
	hp_label.text = "HP %d / %d" % [hp, max_hp]
