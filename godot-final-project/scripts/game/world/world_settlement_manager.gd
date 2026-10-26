extends RefCounted
class_name WorldSettlementManager

# Manages settlement attributes (owning faction, fertility, resident population caps)
# and settlement lifecycle tracking for World. (SAT-1, SAT-2, SAT-3, CLM-1, HOM-1, AFL-2, ROL-27)

# Emitted when the settlement's owning faction changes (SAT-1)
signal owning_faction_changed(new_faction: String)
# Emitted when the settlement's fertility changes (SAT-2)
signal fertility_changed(current: int, maximum: int)
# Emitted when the settlement's population count or cap changes (SAT-3)
signal population_changed(current: int, maximum: int)

# Default owning faction for player-claimed settlements (SAT-1)
const FACTION_PLAYER: String = "player"
# Default maximum fertility for settlements (SAT-2)
const DEFAULT_MAX_FERTILITY: int = 100
# Default maximum population for settlements (SAT-3)
const DEFAULT_MAX_POPULATION: int = 10

var world: World

# True if this map is a settlement (TRM-2)
var is_settlement: bool = false
# Faction that owns this settlement, or empty if wild/unclaimed (SAT-1)
var owning_faction: String = ""
# Current fertility of the settlement, deciding crop growth capacity (SAT-2)
var current_fertility: int = DEFAULT_MAX_FERTILITY
# Maximum fertility capacity of the settlement (SAT-2)
var max_fertility: int = DEFAULT_MAX_FERTILITY
# Maximum population cap for residents in this settlement (SAT-3)
var max_population: int = DEFAULT_MAX_POPULATION


# Initializes the settlement manager with a World reference
func _init(p_world: World) -> void:
	world = p_world


# Initializes settlement state from map id during World setup (CLM-1, HOM-1, SAT-1, SAT-2, SAT-3)
func setup(new_map_id: String) -> void:
	# Settlement initialization (CLM-1, HOM-1, SAT-1, SAT-2, SAT-3)
	if new_map_id == Maps.HOME_MAP_ID or Maps.is_settlement(new_map_id):
		is_settlement = true
		world.danger_rating = Maps.SETTLEMENT_DANGER
		if new_map_id == Maps.HOME_MAP_ID and owning_faction.is_empty():
			owning_faction = FACTION_PLAYER


# Returns the number of resident NPCs currently in this settlement (SAT-3, HOM-2, ROL-27)
func get_current_population() -> int:
	var count: int = 0
	# Count characters who are residents and not players or livestock
	for entity: Entity in world.entities.values():
		var character := entity as Character
		if character and not character.is_player and character.is_resident():
			count += 1
	return count


# Sets the current fertility of the settlement, clamped to [0, max_fertility] (SAT-2)
func set_fertility(amount: int) -> void:
	# Clamp fertility to valid bounds
	var clamped_value: int = clampi(amount, 0, max_fertility)
	if current_fertility == clamped_value:
		return

	# Update value and notify listeners
	current_fertility = clamped_value
	fertility_changed.emit(current_fertility, max_fertility)


# Sets the maximum fertility capacity of the settlement (SAT-2)
func set_max_fertility(new_max: int) -> void:
	# Maximum fertility cannot be negative
	var clamped_max: int = maxi(0, new_max)
	if max_fertility == clamped_max:
		return

	# Update max fertility and clamp current fertility if it exceeds the new cap
	max_fertility = clamped_max
	current_fertility = mini(current_fertility, max_fertility)
	fertility_changed.emit(current_fertility, max_fertility)


# Modifies fertility by a relative delta (SAT-2)
func modify_fertility(delta: int) -> void:
	# Delegate to set_fertility with clamped addition
	set_fertility(current_fertility + delta)


# Sets the maximum resident population cap for this settlement (SAT-3)
func set_max_population(new_max: int) -> void:
	# Max population cannot be negative
	var clamped_max: int = maxi(0, new_max)
	if max_population == clamped_max:
		return

	# Update max population and emit change signal
	max_population = clamped_max
	population_changed.emit(get_current_population(), max_population)


# Sets the owning faction of this settlement (SAT-1, CLM-1)
func set_owning_faction(new_faction: String) -> void:
	# If unchanged, do nothing
	if owning_faction == new_faction:
		return

	# Update owning faction and settlement status
	owning_faction = new_faction
	if not owning_faction.is_empty():
		is_settlement = true
		world.danger_rating = Maps.SETTLEMENT_DANGER
	owning_faction_changed.emit(owning_faction)


# Callback when a character's resident status changes while on this map (SAT-3, AFL-2)
func on_character_resident_status_changed(_new_status: String) -> void:
	# Update settlement population listeners if this is a settlement
	if is_settlement:
		population_changed.emit(get_current_population(), max_population)


# Handles character spawn or incoming transfer for settlement population accounting (SAT-3)
func on_character_spawned(character: Character) -> void:
	# Emit population changed if the incoming character is a resident in a settlement
	if is_settlement and character != null and character.is_resident():
		population_changed.emit(get_current_population(), max_population)


# Handles character despawn or outgoing transfer for settlement population accounting (SAT-3)
func on_character_despawned(was_resident: bool) -> void:
	# Emit population changed if departing character was a resident in a settlement
	if is_settlement and was_resident:
		population_changed.emit(get_current_population(), max_population)


# Returns settlement state dictionary for world saving (SAT-1, SAT-2, SAT-3)
func save_data() -> Dictionary:
	# Package settlement properties
	return {
		"is_settlement": is_settlement,
		"owning_faction": owning_faction,
		"current_fertility": current_fertility,
		"max_fertility": max_fertility,
		"max_population": max_population,
	}


# Restores settlement attributes from saved map data (SAT-1, SAT-2, SAT-3, CLM-1)
func load_data(data: Dictionary) -> void:
	# Restore settlement attributes (SAT-1, SAT-2, SAT-3, CLM-1)
	var default_is_settlement: bool = (world.map_id == Maps.HOME_MAP_ID or Maps.is_settlement(world.map_id))
	is_settlement = SaveReader.read_bool(data, "is_settlement", default_is_settlement, "Map " + world.map_id)
	var default_faction: String = FACTION_PLAYER if (world.map_id == Maps.HOME_MAP_ID) else ""
	owning_faction = SaveReader.read_string(data, "owning_faction", default_faction, "Map " + world.map_id)
	max_fertility = SaveReader.read_int(data, "max_fertility", DEFAULT_MAX_FERTILITY, "Map " + world.map_id)
	current_fertility = SaveReader.read_int(data, "current_fertility", max_fertility, "Map " + world.map_id)
	max_population = SaveReader.read_int(data, "max_population", DEFAULT_MAX_POPULATION, "Map " + world.map_id)
