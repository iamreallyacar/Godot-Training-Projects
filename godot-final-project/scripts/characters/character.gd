extends Node2D
class_name Character

enum Team {
	PLAYER = 1,
	FRIENDLY = 2,
	NEUTRAL = 3,
	HOSTILE = 4,
}

# Energy needed before the character can act
const ACTION_ENERGY_THRESHOLD: float = 100.0

# How long the step animation takes, in seconds
const STEP_ANIMATION_TIME: float = 0.1

@export var tile_map: TileMapLayer
@export var species: SpeciesResource
@export var character_class: ClassResource
@export var grid_pos: Vector2i = Vector2i(0, 0)
@export var team: Team = Team.NEUTRAL

# Unique number for this character in the current world, assigned by the Game Scene
var entity_id: int = -1
# The player controlling this character. Empty means it's an NPC
var player_id: String = ""
# Returns true if this character is controlled by a player
var is_player: bool:
	get:
		return not player_id.is_empty()

# Stats after species and class modifiers are applied
var current_stats: Dictionary = {}
var current_energy: float = ACTION_ENERGY_THRESHOLD

# Items this character carries
var inventory: Inventory = Inventory.new()

# Tiles left to walk, in order
var path: Array[Vector2i] = []

# The step animation currently playing, if any
var move_tween: Tween


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	_calculate_stats()
	snap_to_tile(grid_pos)


# Calculates the character's stats
func _calculate_stats() -> void:
	if species:
		current_stats = species.base_stats.duplicate()
	if character_class:
		# For each stat in character class, add to current stats
		for stat in character_class.stat_modifiers:
			current_stats[stat] = current_stats.get(stat, 0) + character_class.stat_modifiers[stat]


# ==============================================================================
# Stats & Energy
# ==============================================================================

# Returns character's speed, or 100.0 if undefined
func get_speed() -> float:
	return float(current_stats.get("speed", 100.0))


# Checks if character has enough energy to act
func can_act() -> bool:
	return current_energy >= ACTION_ENERGY_THRESHOLD


# Gives character 1 tick worth of energy (scaled with speed), capped at threshold
func gain_tick_energy() -> void:
	current_energy = min(ACTION_ENERGY_THRESHOLD, current_energy + (get_speed() / 100.0))


# Consumes energy for performing an action
func consume_energy(amount: float = ACTION_ENERGY_THRESHOLD) -> void:
	# Max prevents negative energy
	current_energy = max(0.0, current_energy - amount)


# ==============================================================================
# Movement
# ==============================================================================

# Aligns character with tiles
func snap_to_tile(new_pos: Vector2i) -> void:
	# Cancel any step animation so it doesn't drag the sprite away after snapping
	if move_tween:
		move_tween.kill()
	grid_pos = new_pos
	position = tile_map.map_to_local(grid_pos)


# Returns true if the character has tiles left to walk
func has_path() -> bool:
	return not path.is_empty()


# Clears any remaining movement path
func clear_path() -> void:
	path.clear()


# Receives path from Game Scene, dropping the starting tile
func set_path(new_path: Array[Vector2i]) -> void:
	path = new_path
	if path.size() > 0:
		path.remove_at(0)


# Moves the character to a tile. The position changes now; the animation only follows
func move_to_tile(tile: Vector2i) -> void:
	grid_pos = tile

	# Stop the previous animation so two never fight over the position
	if move_tween:
		move_tween.kill()

	# Slide the sprite to the new tile
	move_tween = create_tween()
	move_tween.tween_property(self, "position", tile_map.map_to_local(tile), STEP_ANIMATION_TIME)


# Moves the character one tile along its path
func continue_path() -> void:
	if path.is_empty():
		return

	move_to_tile(path.pop_front())


# ==============================================================================
# Team Relations
# ==============================================================================

# Returns true if the other character is an enemy
func is_hostile_to(other: Character) -> bool:
	if not other or other == self:
		return false

	# Hostiles are enemies with Players and Friendlies
	if team == Team.HOSTILE:
		return other.team == Team.PLAYER or other.team == Team.FRIENDLY
	if team == Team.PLAYER or team == Team.FRIENDLY:
		return other.team == Team.HOSTILE

	# Neutrals are currently neutral to everyone
	return false


# Returns true if this character can share a tile / phase with the other character
func can_share_tile_with(other: Character) -> bool:
	if not other or other == self:
		return true

	# Enemies can NEVER share a tile with enemies, players, or allies
	if is_hostile_to(other):
		return false
	if team == Team.HOSTILE and other.team == Team.HOSTILE:
		return false

	# Players, Friendlies, and Neutrals can share tiles
	return true


# ==============================================================================
# Save & Load
# ==============================================================================

# Returns the character's state as a Dictionary for the save file
func save() -> Dictionary:
	return {
		"species": species.resource_path if species else "",
		"class": character_class.resource_path if character_class else "",
		"team": team,
		"player_id": player_id,
		"grid_x": grid_pos.x,
		"grid_y": grid_pos.y,
		"current_energy": current_energy,
		"inventory": inventory.save(),
	}


# Restores the character's state from character data
func load_data(data: Dictionary) -> void:
	# Who the character is
	var species_path: String = data.get("species", "")
	if not species_path.is_empty():
		species = load(species_path)

	var class_path: String = data.get("class", "")
	if not class_path.is_empty():
		character_class = load(class_path)

	team = int(data.get("team", Team.NEUTRAL)) as Team
	player_id = data.get("player_id", "")

	# Where it is and how ready it is to act (new characters start with full energy)
	snap_to_tile(Vector2i(int(data.get("grid_x", 0)), int(data.get("grid_y", 0))))
	current_energy = float(data.get("current_energy", ACTION_ENERGY_THRESHOLD))

	# What it carries
	inventory.load_data(data.get("inventory", []))
