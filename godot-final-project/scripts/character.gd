extends Node2D
class_name Character

# Signal that announces that the character has moved a step
signal step_completed

enum Team {
	PLAYER = 1,
	FRIENDLY = 2,
	NEUTRAL = 3,
	HOSTILE = 4,
}

@export var tile_map: TileMapLayer
@export var species: SpeciesResource
@export var character_class: ClassResource
@export var grid_pos: Vector2i = Vector2i(0, 0)
@export var is_player: bool = false
@export var team: Team = Team.NEUTRAL

var current_stats: Dictionary = {}

const ACTION_ENERGY_THRESHOLD: float = 100.0
var current_energy: float = ACTION_ENERGY_THRESHOLD

# Array of 2D vectors
var path: Array[Vector2i] = []
# Flag to prevent starting new movement whilst one is under way
var is_moving: bool = false

# Called when the node enters the scene tree for the first time.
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


# Returns character's speed, or 100.0 if undefined
func get_speed() -> float:
	return float(current_stats.get("speed", 100.0))


# Checks if character has enough energy to act
func can_act() -> bool:
	return current_energy >= ACTION_ENERGY_THRESHOLD


# Gives character 1 tick worth of energy (scaled with speed), capped at threshold
func gain_tick_energy() -> void:
	current_energy = min(ACTION_ENERGY_THRESHOLD, current_energy + (get_speed() / 100.0))


# Consume energy for performing action
func consume_energy(amount: float = ACTION_ENERGY_THRESHOLD) -> void:
	# Max prevents negative energy
	current_energy = max(0.0, current_energy - amount)


# Aligns character with tiles
func snap_to_tile(new_pos: Vector2i) -> void:
	grid_pos = new_pos
	position = tile_map.map_to_local(grid_pos)


func has_path() -> bool:
	return not path.is_empty()


# Clears any remaining movement path
func clear_path() -> void:
	path.clear()


# Receives path from Game Scene
func set_path(new_path: Array[Vector2i]) -> void:
	path = new_path
	if path.size() > 0:
		path.remove_at(0)


func continue_path() -> void:
	# If an animation is in progress, simply return
	if path.is_empty() or is_moving:
		return
	
	# Mark the player as moving
	is_moving = true
	
	# Marks the next tile on the player's path
	var next_tile: Vector2i = path[0]
	# Remove the next tile from the path
	path.remove_at(0)
	
	# Update current tile
	grid_pos = next_tile

	# Moves the player to the next tile
	var tween = create_tween()
	tween.tween_property(self, "position", tile_map.map_to_local(next_tile), 0.1)
	tween.tween_callback(func():
		is_moving = false
		# Announce that the character has moved a step
		step_completed.emit()
	)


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

# Save function for character
func save() -> Dictionary:
	return {
		"grid_x": grid_pos.x,
		"grid_y": grid_pos.y,
		"current_energy": current_energy,
	}


# Load function for character
func load_data(data: Dictionary) -> void:
	snap_to_tile(
		Vector2i(
			int(data.get("grid_x", 0)),
			int(data.get("grid_y", 0))
		)
	)
	current_energy = float(data.get("current_energy", 0.0))
