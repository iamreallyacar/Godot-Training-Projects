extends Entity
class_name Character

# Emitted whenever current HP or Max HP changes
signal hp_changed(hp: int, max_hp: int)
# Emitted whenever the character's team changes
signal team_changed(team: Team)
# Emitted whenever the character's reputation changes (SQS-18)
signal reputation_changed(new_reputation: int)
# Emitted whenever the character's resident status changes (AFL-2)
signal resident_status_changed(new_status: String)
# Emitted whenever the tool belt slot assignments change (GSC-36)
signal tool_belt_changed
# Emitted whenever the active held tool changes (GSC-37, GSC-38, GSC-40)
signal active_tool_changed(new_tool_id: String)
# Emitted whenever the carried furniture overhead changes (BLD-5, GSC-31)
signal carried_furniture_changed(furniture_id: String)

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
# Reputation awarded per completed town quest (SQS-17)
const TOWN_QUEST_REPUTATION_REWARD: int = 10

# Resident status options (AFL-2)
const RESIDENT_STATUS_NONE: String = "none"
const RESIDENT_STATUS_RESIDENT: String = "resident"
const RESIDENT_STATUS_LIVESTOCK: String = "livestock"

# Number of dedicated tool belt slots (GSC-3)
const TOOL_BELT_SLOT_COUNT: int = 10

# The kind characters are saved and sent as
const KIND: String = "character"

# Base step animation duration in seconds
const BASE_STEP_ANIMATION_TIME: float = 0.20
# Default step animation duration in seconds
const STEP_ANIMATION_TIME: float = BASE_STEP_ANIMATION_TIME
# Step hop bounce height in pixels
const STEP_HOP_HEIGHT: float = 3.0

@export var species: SpeciesResource:
	set(value):
		species = value
		_update_equipment_slots()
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
# Accumulated player reputation (SQS-18)
var reputation: int = 0
# The affiliation resident status of this NPC (AFL-2)
var resident_status: String = RESIDENT_STATUS_NONE

# Stats after species, class, and equipment modifiers are applied
var current_stats: Dictionary = {}
# General stats combining species, class, and armor/accessory modifiers
var _general_stats: Dictionary = {}
# Melee weapon stat modifiers from hands (main_hand, off_hand)
var _melee_weapon_stats: Dictionary = {}
# Ranged weapon stat modifiers from the dedicated ranged slot
var _ranged_weapon_stats: Dictionary = {}
# Energy debt towards the next action. Capped at 0 (debt-free, ready to act).
var current_energy: int = 0
# How this character acts when no player controls it: a name from NPCBehaviours
var behaviour: String = NPCBehaviours.DEFAULT
# Current HP. -1 means not set yet, so the character starts at full HP
var hp: int = -1

# Items this character carries
var inventory: Inventory = Inventory.new()
# Equipment this character wears
var equipment: Equipment = Equipment.new()
# Progression and skill tracking shared by players and NPCs (CHR-5)
var progression: Progression = Progression.new()
# Dedicated tool belt slots storing assigned tool item ids (GSC-3)
var tool_belt: Array[String] = []
# Currently active tool held in hand, or empty if hands are empty (TLS-4)
var active_tool_id: String = ""
# Currently carried building part or furniture displayed above head (BLD-5, GSC-31)
var carried_furniture_id: String = ""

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

# Connects equipment change and progression attribute signals to stat recalculation
func _init() -> void:
	equipment.changed.connect(recalculate_stats)
	progression.attribute_leveled_up.connect(_on_attribute_leveled_up)

	# Initialize empty tool belt slots (GSC-3)
	for _i in TOOL_BELT_SLOT_COUNT:
		tool_belt.append("")


# Recalculates stats when an attribute levels up (PRG-11)
func _on_attribute_leveled_up(_attribute_name: String, _new_level: int) -> void:
	recalculate_stats()


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	recalculate_stats()

	# New characters start at full HP; loaded ones keep theirs, capped at Max HP
	if hp < 0:
		hp = get_max_hp()
	else:
		hp = mini(hp, get_max_hp())
	super()
	_update_carried_furniture_visual()


# Updates equipment slots based on the character's species
func _update_equipment_slots() -> void:
	if equipment and species and not species.equipment_slots.is_empty():
		equipment.setup_slots(species.equipment_slots)


# Works out the character's stats from its species, class, and equipped items. Anything that changes stats (equipment, status effects,
# cultivation) adds to this and calls it again. Unknown stat names in the resources are reported, since they'd never be read
func recalculate_stats() -> void:
	_general_stats = {}
	_melee_weapon_stats = {}
	_ranged_weapon_stats = {}

	if species:
		_general_stats = species.base_stats.duplicate()
	if character_class:
		# For each stat in character class, add to general stats
		for stat: String in character_class.stat_modifiers:
			_general_stats[stat] = _general_stats.get(stat, 0) + character_class.stat_modifiers[stat]
	if progression:
		# For each attribute bonus from progression, add to general stats (PRG-11)
		for stat: String in progression.get_attribute_bonuses():
			_general_stats[stat] = _general_stats.get(stat, Stats.DEFAULTS.get(stat, 0)) + progression.get_attribute_bonus(stat)

	# Add stat modifiers from equipped items, categorizing hand weapons, ranged weapons, and armor/accessories (EQP-11)
	if equipment:
		for slot_name: String in equipment.get_slots():
			var item_id: String = equipment.get_slot_item(slot_name)
			if item_id.is_empty():
				continue
			var item: ItemResource = GameData.get_item(item_id)
			if item == null:
				continue

			# Select target dictionary based on slot type: hands are melee, ranged slot is ranged, armor is general
			var target_dict: Dictionary = _general_stats
			if slot_name == Equipment.SLOT_MAIN_HAND or slot_name == Equipment.SLOT_OFF_HAND:
				target_dict = _melee_weapon_stats
			elif slot_name == Equipment.SLOT_RANGED:
				target_dict = _ranged_weapon_stats

			for stat: String in item.stat_modifiers:
				var mod_val: Variant = item.stat_modifiers[stat]
				var amount: int = 0
				if mod_val is int:
					var whole_amount: int = mod_val
					amount = whole_amount
				elif mod_val is float:
					var decimal_amount: float = mod_val
					amount = roundi(decimal_amount)
				target_dict[stat] = target_dict.get(stat, 0) + amount

	# Default current_stats combines general stats with melee weapon stats for standard melee and display
	current_stats = _general_stats.duplicate()
	for stat: String in _melee_weapon_stats:
		current_stats[stat] = current_stats.get(stat, 0) + _melee_weapon_stats[stat]

	# Warn about stat names that nothing will ever read
	for stat: String in current_stats:
		if not Stats.is_known(stat):
			push_warning("[Stats] Unknown stat \"%s\" on %s, so it is ignored" % [stat, TurnLog.describe(self)])


# Hands control of the character to a new controller, replacing any old one
func set_controller(new_controller: CharacterController) -> void:
	if controller:
		controller.queue_free()
	controller = new_controller
	add_child(controller)


# ==============================================================================
# Stats & Energy
# ==============================================================================

# Returns the character's display name, falling back to species, player slot, or NPC
func get_display_name() -> String:
	if not character_name.is_empty():
		return character_name
	if species and not species.display_name.is_empty():
		return species.display_name
	if is_player:
		return "Player %d" % slot
	return "NPC"


# Returns a stat's value, or its default if species and class don't set it
func get_stat(stat: String) -> int:
	var value: float = current_stats.get(stat, Stats.DEFAULTS.get(stat, 0))
	return int(value)


# Returns character's speed
func get_speed() -> float:
	return float(get_stat(Stats.SPEED))


# Returns character's Max HP
func get_max_hp() -> int:
	return get_stat(Stats.MAX_HP)


# Returns character's Atk: melee weapon attack by default, or ranged weapon attack if is_ranged is true (EQP-11)
func get_atk(is_ranged: bool = false) -> int:
	if is_ranged:
		var base_value: float = _general_stats.get(Stats.ATK, Stats.DEFAULTS.get(Stats.ATK, 0))
		var ranged_value: float = _ranged_weapon_stats.get(Stats.ATK, 0)
		return int(base_value + ranged_value)
	return get_stat(Stats.ATK)


# Returns character's Def (physical defence)
func get_def() -> int:
	return get_stat(Stats.DEF)


# Returns character's Acc (accuracy of physical attacks): melee by default, ranged if is_ranged is true
func get_acc(is_ranged: bool = false) -> int:
	if is_ranged:
		var base_value: float = _general_stats.get(Stats.ACC, Stats.DEFAULTS.get(Stats.ACC, 0))
		var ranged_value: float = _ranged_weapon_stats.get(Stats.ACC, 0)
		return int(base_value + ranged_value)
	return get_stat(Stats.ACC)


# Returns true if the character has a ranged weapon equipped in the ranged slot
func has_ranged_weapon() -> bool:
	if not (equipment and equipment.has_slot(Equipment.SLOT_RANGED)):
		return false
	var item_id: String = equipment.get_slot_item(Equipment.SLOT_RANGED)
	if item_id.is_empty():
		return false
	var item: ItemResource = GameData.get_item(item_id)
	return item != null and item.is_ranged_weapon()


# Returns character's Eva (evasion against physical attacks)
func get_eva() -> int:
	return get_stat(Stats.EVA)


# Returns a stat's Potential (levelling speed multiplier), or 100 (normal) if undefined
func get_potential(stat: String) -> int:
	var value: float = current_stats.get(stat + Stats.POTENTIAL_SUFFIX, Stats.DEFAULT_POTENTIAL)
	return int(value)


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


# Checks if character has enough energy to act (debt-free)
func can_act() -> bool:
	return current_energy >= 0


# Returns the energy the character gains each tick: its Speed. A character with Speed 0 never gains any
func get_energy_per_tick() -> int:
	return maxi(0, roundi(get_speed()))


# Gives the character a number of ticks' worth of energy, recovering towards zero debt (TR-2)
func gain_energy(ticks: int) -> void:
	current_energy = mini(0, current_energy + get_energy_per_tick() * ticks)


# Consumes energy for performing an action, placing energy into debt (negative).
# The character waits until ticks have recovered its energy back to zero (TR-1, TR-15)
func consume_energy(amount: int = ENERGY_PER_TURN) -> void:
	current_energy -= amount


# ==============================================================================
# Movement
# ==============================================================================

# Cancels any step animation, then places the character exactly on a tile
func snap_to_tile(new_pos: Vector2i) -> void:
	if move_tween:
		move_tween.kill()

	# Reset any vertical hop offset on the sprite
	var sprite: Node2D = get_node_or_null("Sprite2D") as Node2D
	if sprite:
		sprite.position.y = 0.0

	super(new_pos)


# Moves the character to a tile. The position changes now; the animation only follows
func move_to_tile(tile: Vector2i, duration: float = -1.0) -> void:
	grid_pos = tile

	# Use default step animation time if not specified
	if duration <= 0.0:
		duration = STEP_ANIMATION_TIME

	# Stop the previous animation so two never fight over the position
	if move_tween:
		move_tween.kill()

	# Slide the sprite to the new tile with smooth easing if tile map is available
	var target_pos: Vector2 = tile_map.map_to_local(tile) if tile_map else Vector2(tile * TILE_SIZE)
	if is_inside_tree():
		move_tween = create_tween()
		move_tween.set_parallel(true)
		move_tween.tween_property(self, "position", target_pos, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

		# Hop bounce curve on the visual sprite
		var sprite: Node2D = get_node_or_null("Sprite2D") as Node2D
		if sprite:
			var half_time: float = duration * 0.5
			var hop_tween: Tween = create_tween()
			hop_tween.tween_property(sprite, "position:y", -STEP_HOP_HEIGHT, half_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			hop_tween.chain().tween_property(sprite, "position:y", 0.0, half_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	else:
		position = target_pos


# Returns true if the character is currently animating a step
func is_animating_movement() -> bool:
	return move_tween != null and move_tween.is_valid() and move_tween.is_running()


# ==============================================================================
# Team Relations
# ==============================================================================

# Sets the character's team and announces the change
func set_team(new_team: Team) -> void:
	if team == new_team:
		return
	team = new_team
	team_changed.emit(team)


# Returns true if the other character is an enemy
func is_hostile_to(other: Character) -> bool:
	if not other or other == self:
		return false
	return Character.are_teams_hostile(team, other.team)


# Returns true if this character can share a tile / phase with the other character
func can_share_tile_with(other: Character) -> bool:
	if not other or other == self:
		return true
	return Character.can_teams_share_tile(team, other.team)


# Returns true if this character is on the Player or Friendly team
func is_player_side() -> bool:
	# Check whether current team belongs to the player or friendly side
	return team == Team.PLAYER or team == Team.FRIENDLY



# Returns true if members of the two teams are enemies. Hostiles are enemies with Players and Friendlies;
# Neutrals are currently neutral to everyone
static func are_teams_hostile(a: Team, b: Team) -> bool:
	if a == Team.HOSTILE:
		return b == Team.PLAYER or b == Team.FRIENDLY
	if a == Team.PLAYER or a == Team.FRIENDLY:
		return b == Team.HOSTILE
	return false


# Returns true if members of the two teams can stand on the same tile. Enemies never can, and neither can two Hostiles;
# Players, Friendlies and Neutrals can
static func can_teams_share_tile(a: Team, b: Team) -> bool:
	if Character.are_teams_hostile(a, b):
		return false
	return not (a == Team.HOSTILE and b == Team.HOSTILE)


# ==============================================================================
# Reputation & Quests
# ==============================================================================

# Increases the player's accumulated reputation (SQS-18)
func add_reputation(amount: int) -> void:
	# Ignore non-positive increments
	if amount <= 0:
		return

	# Add to total reputation and emit change signal
	reputation += amount
	reputation_changed.emit(reputation)


# Awards reputation for completing a town quest (SQS-17)
func complete_town_quest() -> void:
	# Add standard town quest reputation reward
	add_reputation(TOWN_QUEST_REPUTATION_REWARD)


# Updates the resident status of this NPC (AFL-2)
func set_resident_status(new_status: String) -> void:
	# Validate that the status is one of the recognized statuses
	if new_status not in [RESIDENT_STATUS_NONE, RESIDENT_STATUS_RESIDENT, RESIDENT_STATUS_LIVESTOCK]:
		push_warning("[Character] Unknown resident status: %s" % new_status)
		return

	# If unchanged, do nothing
	if resident_status == new_status:
		return

	# Update status and notify listeners
	resident_status = new_status
	resident_status_changed.emit(resident_status)


# Returns true if this character is a settlement resident (AFL-2)
func is_resident() -> bool:
	return resident_status == RESIDENT_STATUS_RESIDENT


# Returns true if this character is livestock (AFL-2, ROL-27)
func is_livestock() -> bool:
	return resident_status == RESIDENT_STATUS_LIVESTOCK


# ==============================================================================
# Tool Belt & Held Tool (TLS-4, GSC-3, GSC-36 - GSC-40)
# ==============================================================================

# Assigns a tool item to a specific Tool Belt slot (GSC-36)
func set_tool_belt_slot(slot_index: int, item_id: String) -> void:
	if slot_index < 0 or slot_index >= TOOL_BELT_SLOT_COUNT:
		return

	# Only tools or empty strings can be assigned to Tool Belt slots (GSC-3)
	if not item_id.is_empty():
		var item := GameData.get_item(item_id)
		if item == null or not item.is_tool():
			return

	tool_belt[slot_index] = item_id
	tool_belt_changed.emit()


# Returns the tool item ID assigned to a Tool Belt slot
func get_tool_belt_slot(slot_index: int) -> String:
	if slot_index < 0 or slot_index >= tool_belt.size():
		return ""
	return tool_belt[slot_index]


# Returns a copy of all Tool Belt slot assignments
func get_tool_belt_slots() -> Array[String]:
	return tool_belt.duplicate()


# Holds a tool in hand from the Tool Belt or inventory (TLS-4, GSC-37, GSC-40)
func hold_tool(tool_id: String) -> void:
	# Ignore if already holding this tool
	if tool_id == active_tool_id:
		return

	active_tool_id = tool_id
	active_tool_changed.emit(active_tool_id)


# Holsters the active tool, returning to empty hands (GSC-38)
func holster_tool() -> void:
	# Ignore if hands are already empty
	if active_tool_id.is_empty():
		return

	active_tool_id = ""
	active_tool_changed.emit(active_tool_id)


# Returns true if currently holding an active tool in hand (TLS-4)
func is_holding_tool() -> bool:
	return not active_tool_id.is_empty()


# Returns the active tool item resource currently held in hand, or null if none
func get_active_tool() -> ItemResource:
	if active_tool_id.is_empty():
		return null
	return GameData.get_item(active_tool_id)


# Returns the ID of the active tool currently held in hand
func get_active_tool_id() -> String:
	return active_tool_id


# Holds a building part or furniture as carried furniture displayed above the head (BLD-5, GSC-31)
func carry_furniture(item_id: String) -> void:
	# Carried furniture occupies hands; holster any active tool (BLD-5)
	if is_holding_tool():
		holster_tool()

	carried_furniture_id = item_id
	_update_carried_furniture_visual()
	carried_furniture_changed.emit(carried_furniture_id)


# Clears carried furniture, returning hands to normal (BLD-10)
func clear_carried_furniture() -> void:
	if carried_furniture_id.is_empty():
		return

	carried_furniture_id = ""
	_update_carried_furniture_visual()
	carried_furniture_changed.emit(carried_furniture_id)


# Returns true if the character is currently carrying building parts or furniture overhead (BLD-5)
func has_carried_furniture() -> bool:
	return not carried_furniture_id.is_empty()


# Returns the ID of the carried furniture or building part
func get_carried_furniture_id() -> String:
	return carried_furniture_id


# Returns the ItemResource of the carried furniture, or null
func get_carried_furniture_item() -> ItemResource:
	if carried_furniture_id.is_empty():
		return null
	return GameData.get_item(carried_furniture_id)


# Updates the overhead sprite visual for carried furniture (BLD-5)
func _update_carried_furniture_visual() -> void:
	var sprite: Sprite2D = get_node_or_null("CarriedFurnitureSprite") as Sprite2D
	if not sprite:
		return

	if carried_furniture_id.is_empty():
		sprite.visible = false
		sprite.texture = null
		return

	var item: ItemResource = get_carried_furniture_item()
	if item:
		sprite.texture = item.get_display_icon()
		sprite.visible = true
	else:
		sprite.visible = false


# ==============================================================================
# Save & Load
# ==============================================================================

# Characters are saved as this kind
func get_kind() -> String:
	return KIND


# Characters draw above everything on the ground
func get_container_name() -> String:
	return "Characters"


# Returns the character's state as a Dictionary for save files and network messages
func save() -> Dictionary:
	var data: Dictionary = super()
	data.merge({
		"species": species.id if species else "",
		"class": character_class.id if character_class else "",
		"name": character_name,
		"team": team,
		"slot": slot,
		"behaviour": behaviour,
		"current_energy": current_energy / SAVED_ENERGY_SCALE,
		"hp": hp,
		"entry_side_x": entry_side.x,
		"entry_side_y": entry_side.y,
		"inventory": inventory.save(),
		"equipment": equipment.save(),
		"progression": progression.save(),
		"reputation": reputation,
		"resident_status": resident_status,
		"tool_belt": tool_belt.duplicate(),
		"active_tool_id": active_tool_id,
		"carried_furniture_id": carried_furniture_id,
	})
	return data


# Restores the character's state from character data
func load_data(data: Dictionary) -> void:
	super(data)

	# Who the character is. Without a species or class every stat falls back to its default, so a missing one is reported
	species = GameData.get_species(SaveReader.read_string(data, "species", "", "Character"))
	character_class = GameData.get_class_resource(SaveReader.read_string(data, "class", "", "Character"))
	if species == null or character_class == null:
		push_warning("[Save] Character: no species or class, so it uses default stats: %s" % data)

	# What it is called, and which player slot it fills
	character_name = SaveReader.read_string(data, "name", "", "Character")
	slot = SaveReader.read_int(data, "slot", 0, "Character")

	# The behaviour must be a known one (older saves have none, so they get the default)
	behaviour = SaveReader.read_string(data, "behaviour", NPCBehaviours.DEFAULT, "Character")
	if not NPCBehaviours.has(behaviour):
		push_warning("[Save] Character: unknown behaviour %s, using %s" % [behaviour, NPCBehaviours.DEFAULT])
		behaviour = NPCBehaviours.DEFAULT

	# The team must be one of the known teams
	var team_number: int = SaveReader.read_int(data, "team", Team.NEUTRAL, "Character")
	if Team.values().has(team_number):
		team = team_number as Team
	else:
		push_warning("[Save] Character: unknown team %d, using neutral" % team_number)
		team = Team.NEUTRAL

	# How ready it is to act (debt <= 0; older saves stored positive energy up to 100)
	var saved_energy: float = SaveReader.read_float(data, "current_energy", 0.0, "Character")
	var scaled: int = roundi(saved_energy * SAVED_ENERGY_SCALE)
	current_energy = mini(0, scaled)

	# How hurt it is (older saves have no HP, so the character starts at full HP)
	hp = SaveReader.read_int(data, "hp", -1, "Character")
	entry_side = Vector2i(SaveReader.read_int(data, "entry_side_x", 0, "Character"),
		SaveReader.read_int(data, "entry_side_y", 0, "Character"))

	# What it carries
	inventory.load_data(SaveReader.read_array(data, "inventory", "Character"))

	# What it wears
	equipment.load_data(SaveReader.read_dict(data, "equipment", "Character"))

	# How experienced it is (CHR-5)
	progression.load_data(SaveReader.read_dict(data, "progression", "Character"))

	# Accumulated reputation (SQS-18)
	reputation = SaveReader.read_int(data, "reputation", 0, "Character")

	# Resident status for NPC affiliation (AFL-2)
	var loaded_resident_status: String = SaveReader.read_string(data, "resident_status", RESIDENT_STATUS_NONE, "Character")
	if loaded_resident_status in [RESIDENT_STATUS_NONE, RESIDENT_STATUS_RESIDENT, RESIDENT_STATUS_LIVESTOCK]:
		resident_status = loaded_resident_status
	else:
		push_warning("[Save] Character: unknown resident status %s, using none" % loaded_resident_status)
		resident_status = RESIDENT_STATUS_NONE

	# Tool belt and active held tool (TLS-4, GSC-3)
	var loaded_belt: Array = SaveReader.read_array(data, "tool_belt", "Character")
	tool_belt.clear()
	for i in TOOL_BELT_SLOT_COUNT:
		var tool_item: String = loaded_belt[i] if i < loaded_belt.size() and loaded_belt[i] is String else ""
		tool_belt.append(tool_item)
	active_tool_id = SaveReader.read_string(data, "active_tool_id", "", "Character")
	carried_furniture_id = SaveReader.read_string(data, "carried_furniture_id", "", "Character")
	_update_carried_furniture_visual()
