extends Entity
class_name Character

# Emitted whenever current HP or Max HP changes
signal hp_changed(hp: int, max_hp: int)

enum Team {
	PLAYER = 1,
	FRIENDLY = 2,
	NEUTRAL = 3,
	HOSTILE = 4,
}

# Energy needed before the character can act. Each tick a character gains its Speed in energy, so a Speed 100 character
# acts every 100 ticks. A whole number, so the ticks until a character is ready can be worked out exactly
const ENERGY_PER_TURN: int = 10000
# Saves store energy with a turn worth 100, as before energy became a whole number, so older saves still load
const SAVED_ENERGY_SCALE: float = 100.0

# How long the step animation takes, in seconds
const STEP_ANIMATION_TIME: float = 0.1

@export var species: SpeciesResource
@export var character_class: ClassResource
@export var team: Team = Team.NEUTRAL

# The name shown for this character
var character_name: String = ""
# The player character slot this character fills. 0 means it's an NPC
var slot: int = 0
# Returns true if this character is controlled by a player
var is_player: bool:
	get:
		return slot > 0

# Stats after species and class modifiers are applied
var current_stats: Dictionary = {}
var current_energy: int = ENERGY_PER_TURN
# Current HP. -1 means not set yet, so the character starts at full HP
var hp: int = -1

# Items this character carries
var inventory: Inventory = Inventory.new()

# The edge of a map this character enters on next: the side it came from on the world map,
# or the edge it left by. Zero means the centre
var entry_side: Vector2i = Vector2i.ZERO

# The step animation currently playing, if any
var move_tween: Tween

# What decides this character's actions on this computer, if anything
var controller: CharacterController


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	_calculate_stats()

	# New characters start at full HP; loaded ones keep theirs, capped at Max HP
	if hp < 0:
		hp = get_max_hp()
	else:
		hp = mini(hp, get_max_hp())
	super()


# Calculates the character's stats
func _calculate_stats() -> void:
	if species:
		current_stats = species.base_stats.duplicate()
	if character_class:
		# For each stat in character class, add to current stats
		for stat in character_class.stat_modifiers:
			current_stats[stat] = current_stats.get(stat, 0) + character_class.stat_modifiers[stat]


# Hands control of the character to a new controller, replacing any old one
func set_controller(new_controller: CharacterController) -> void:
	if controller:
		controller.queue_free()
	controller = new_controller
	add_child(controller)


# ==============================================================================
# Stats & Energy
# ==============================================================================

# Returns character's speed, or 100.0 if undefined
func get_speed() -> float:
	return float(current_stats.get("speed", 100.0))


# Returns character's Max HP, or 100 if undefined
func get_max_hp() -> int:
	return int(current_stats.get("max_hp", 100))


# Returns character's Atk (physical damage), or 0 if undefined
func get_atk() -> int:
	return int(current_stats.get("atk", 0))


# Returns character's Def (physical defence), or 0 if undefined
func get_def() -> int:
	return int(current_stats.get("def", 0))


# Returns a stat's Potential (levelling speed multiplier), or 100 (normal) if undefined
func get_potential(stat: String) -> int:
	return int(current_stats.get(stat + "_potential", 100))


# Lowers HP by an amount, never below 0
func take_damage(amount: int) -> void:
	set_hp(hp - maxi(amount, 0))


# Raises HP by an amount, never above Max HP
func heal(amount: int) -> void:
	set_hp(hp + maxi(amount, 0))


# Returns true if the character has no HP left
func is_defeated() -> bool:
	return hp <= 0


# Sets HP within 0 and Max HP, and announces the change (clients use it for the host's value)
func set_hp(new_hp: int) -> void:
	hp = clampi(new_hp, 0, get_max_hp())
	hp_changed.emit(hp, get_max_hp())


# Checks if character has enough energy to act
func can_act() -> bool:
	return current_energy >= ENERGY_PER_TURN


# Returns the energy the character gains each tick: its Speed. A character with Speed 0 never gains any
func get_energy_per_tick() -> int:
	return maxi(0, roundi(get_speed()))


# Gives the character a number of ticks' worth of energy, never more than one turn (TR-2)
func gain_energy(ticks: int) -> void:
	current_energy = mini(ENERGY_PER_TURN, current_energy + get_energy_per_tick() * ticks)


# Consumes energy for performing an action. Actions worth several turns, like a world-map step,
# leave the energy below zero, so the character waits until it has gained it back
func consume_energy(amount: int = ENERGY_PER_TURN) -> void:
	current_energy -= amount


# ==============================================================================
# Movement
# ==============================================================================

# Cancels any step animation, then places the character exactly on a tile
func snap_to_tile(new_pos: Vector2i) -> void:
	if move_tween:
		move_tween.kill()
	super(new_pos)


# Moves the character to a tile. The position changes now; the animation only follows
func move_to_tile(tile: Vector2i) -> void:
	grid_pos = tile

	# Stop the previous animation so two never fight over the position
	if move_tween:
		move_tween.kill()

	# Slide the sprite to the new tile
	move_tween = create_tween()
	move_tween.tween_property(self, "position", tile_map.map_to_local(tile), STEP_ANIMATION_TIME)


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

# Characters are saved as this kind
func get_kind() -> String:
	return "character"


# Returns the character's state as a Dictionary for save files and network messages
func save() -> Dictionary:
	var data: Dictionary = super()
	data.merge({
		"species": species.resource_path if species else "",
		"class": character_class.resource_path if character_class else "",
		"name": character_name,
		"team": team,
		"slot": slot,
		"current_energy": current_energy / SAVED_ENERGY_SCALE,
		"hp": hp,
		"entry_side_x": entry_side.x,
		"entry_side_y": entry_side.y,
		"inventory": inventory.save(),
	})
	return data


# Restores the character's state from character data
func load_data(data: Dictionary) -> void:
	super(data)

	# Who the character is. Without a species or class every stat falls back to its default, so a missing one is reported
	var species_path: String = SaveReader.read_string(data, "species", "", "Character")
	if not species_path.is_empty():
		species = load(species_path)
	var class_path: String = SaveReader.read_string(data, "class", "", "Character")
	if not class_path.is_empty():
		character_class = load(class_path)
	if species == null or character_class == null:
		push_warning("[Save] Character: no species or class, so it uses default stats: %s" % data)

	character_name = SaveReader.read_string(data, "name", "", "Character")
	slot = SaveReader.read_int(data, "slot", 0, "Character")

	# The team must be one of the known teams
	var team_number: int = SaveReader.read_int(data, "team", Team.NEUTRAL, "Character")
	if Team.values().has(team_number):
		team = team_number as Team
	else:
		push_warning("[Save] Character: unknown team %d, using neutral" % team_number)
		team = Team.NEUTRAL

	# How ready it is to act (new characters start with full energy)
	var saved_energy: float = SaveReader.read_float(data, "current_energy", ENERGY_PER_TURN / SAVED_ENERGY_SCALE, "Character")
	current_energy = roundi(saved_energy * SAVED_ENERGY_SCALE)

	# How hurt it is (older saves have no HP, so the character starts at full HP)
	hp = SaveReader.read_int(data, "hp", -1, "Character")
	entry_side = Vector2i(SaveReader.read_int(data, "entry_side_x", 0, "Character"),
		SaveReader.read_int(data, "entry_side_y", 0, "Character"))

	# What it carries
	inventory.load_data(SaveReader.read_array(data, "inventory", "Character"))
