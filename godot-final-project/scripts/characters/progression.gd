extends RefCounted
class_name Progression

# Progression data model and experience pipeline (CHR-5, PRG-1 to PRG-12, SKL-1 to SKL-29).
# Manages character level, skill levels, attribute levels, and experience gain calculations.

# Emitted whenever a skill gains experience
signal skill_gained_exp(skill_name: String, exp_gained: float, current_exp: float)
# Emitted whenever a skill levels up
signal skill_leveled_up(skill_name: String, new_level: int)
# Emitted whenever an attribute gains experience
signal attribute_gained_exp(attribute_name: String, exp_gained: float, current_exp: float)
# Emitted whenever an attribute levels up
signal attribute_leveled_up(attribute_name: String, new_level: int)
# Emitted whenever the character gains level experience
signal character_gained_exp(exp_gained: float, current_exp: float)
# Emitted whenever the character levels up
signal character_leveled_up(new_level: int)

# Default starting level for characters, skills, and attributes (TRT-4, PRG-12)
const DEFAULT_LEVEL: int = 1
# Default potential multiplier for leveling speed (PRG-4)
const DEFAULT_POTENTIAL: float = 100.0
# Experience required for a skill to level up (SKL-20, SKL-21)
const SKILL_LEVEL_UP_EXP: float = 1000.0
# Experience required for an attribute to level up (PRG-5, PRG-6)
const ATTRIBUTE_LEVEL_UP_EXP: float = 1000.0
# Base character level experience requirement (PRG-8)
const BASE_CHARACTER_EXP_REQUIRED: float = 500.0
# Additional character level experience requirement per level (PRG-8)
const CHARACTER_EXP_PER_LEVEL: float = 300.0
# Percentage of raw skill experience granted to the associated attribute (PRG-7)
const RAW_SKILL_EXP_TO_ATTRIBUTE_RATIO: float = 0.1

# Current character level (PRG-1)
var character_level: int = DEFAULT_LEVEL
# Current character level experience tracked as float (SKL-29, PRG-8, PRG-9)
var character_exp: float = 0.0

# Tracked skills: skill_name -> { "level": int, "exp": float, "starting_level": int }
var _skills: Dictionary = {}
# Tracked attributes: attribute_name -> { "level": int, "exp": float, "starting_level": int }
var _attributes: Dictionary = {}


# Calculates skill experience gain from raw experience (SKL-19):
# Gain = Raw Skill Exp * (Potential / (100 + 25 * Skill Level))
static func calculate_skill_exp_gain(raw_exp: float, skill_level: int, potential: float = DEFAULT_POTENTIAL) -> float:
	# Denominator scales by 25 per skill level
	var divisor: float = 100.0 + 25.0 * float(maxi(1, skill_level))
	return raw_exp * (potential / divisor)


# Calculates attribute experience gain from raw experience (PRG-10):
# Gain = Raw Attribute Exp * (Potential / (100 + 25 * Attribute Level))
static func calculate_attribute_exp_gain(raw_attr_exp: float, attribute_level: int, potential: float = DEFAULT_POTENTIAL) -> float:
	# Denominator scales by 25 per attribute level
	var divisor: float = 100.0 + 25.0 * float(maxi(1, attribute_level))
	return raw_attr_exp * (potential / divisor)


# Reads a float safely from a dictionary variant value
static func _read_dict_float(dict: Dictionary, key: String, default: float = 0.0) -> float:
	var val: Variant = dict.get(key, default)
	if val is float:
		return val
	if val is int:
		var whole: int = val
		return float(whole)
	return default


# Reads an int safely from a dictionary variant value
static func _read_dict_int(dict: Dictionary, key: String, default: int = DEFAULT_LEVEL) -> int:
	var val: Variant = dict.get(key, default)
	if val is int:
		return val
	if val is float:
		var decimal_val: float = val
		return roundi(decimal_val)
	return default


# Returns the character level
func get_character_level() -> int:
	return character_level


# Returns the current character level experience (SKL-29)
func get_character_exp() -> float:
	return character_exp


# Returns experience required to reach the next character level: 500 + 300 * Character Level (PRG-8)
func get_character_exp_required() -> float:
	return BASE_CHARACTER_EXP_REQUIRED + CHARACTER_EXP_PER_LEVEL * float(character_level)


# Returns the current level of a skill, defaulting to starting level or 1 (PRG-12)
func get_skill_level(skill_name: String) -> int:
	if not _skills.has(skill_name):
		return DEFAULT_LEVEL
	var data: Dictionary = _skills[skill_name]
	return _read_dict_int(data, "level", DEFAULT_LEVEL)


# Returns the current experience of a skill as a float (SKL-29)
func get_skill_exp(skill_name: String) -> float:
	if not _skills.has(skill_name):
		return 0.0
	var data: Dictionary = _skills[skill_name]
	return _read_dict_float(data, "exp", 0.0)


# Returns the current level of an attribute, defaulting to starting level or 1 (PRG-12)
func get_attribute_level(attribute_name: String) -> int:
	if not _attributes.has(attribute_name):
		return DEFAULT_LEVEL
	var data: Dictionary = _attributes[attribute_name]
	return _read_dict_int(data, "level", DEFAULT_LEVEL)


# Returns the starting level of an attribute
func get_starting_attribute_level(attribute_name: String) -> int:
	if not _attributes.has(attribute_name):
		return DEFAULT_LEVEL
	var data: Dictionary = _attributes[attribute_name]
	return _read_dict_int(data, "starting_level", DEFAULT_LEVEL)


# Returns the current experience of an attribute as a float (SKL-29)
func get_attribute_exp(attribute_name: String) -> float:
	if not _attributes.has(attribute_name):
		return 0.0
	var data: Dictionary = _attributes[attribute_name]
	return _read_dict_float(data, "exp", 0.0)


# Returns the base stat bonus granted by leveling up this attribute (PRG-11)
func get_attribute_bonus(attribute_name: String) -> int:
	var level_diff: int = maxi(0, get_attribute_level(attribute_name) - get_starting_attribute_level(attribute_name))
	if attribute_name == Stats.MAX_HP:
		return level_diff * 10
	return level_diff


# Returns the names of all attributes that currently have a positive stat bonus
func get_attribute_bonuses() -> Array[String]:
	var result: Array[String] = []
	for attribute_name: String in _attributes:
		if get_attribute_bonus(attribute_name) > 0:
			result.append(attribute_name)
	return result


# Configures starting skill and attribute levels from species and class resources (PRG-12)
func configure_starting_levels(skills_config: Dictionary, attributes_config: Dictionary) -> void:
	# Configure starting skills
	for skill_name: String in skills_config:
		var lvl_val: Variant = skills_config[skill_name]
		var starting_lvl: int = DEFAULT_LEVEL
		if lvl_val is int:
			starting_lvl = lvl_val
		_ensure_skill_entry(skill_name, starting_lvl)

	# Configure starting attributes
	for attribute_name: String in attributes_config:
		var lvl_val: Variant = attributes_config[attribute_name]
		var starting_lvl: int = DEFAULT_LEVEL
		if lvl_val is int:
			starting_lvl = lvl_val
		_ensure_attribute_entry(attribute_name, starting_lvl)


# Adds raw skill experience and executes the entire experience pipeline:
# 1. Calculates and awards skill experience, leveling up if reaching 1000 exp (SKL-19, SKL-20, SKL-21)
# 2. Grants 1:1 character level experience and levels up if reaching required threshold (PRG-1, PRG-2, PRG-8, PRG-9)
# 3. Grants 10% raw attribute experience to the associated attribute and levels up if reaching 1000 exp (PRG-5, PRG-6, PRG-7, PRG-10, PRG-11)
func add_raw_skill_exp(skill_name: String, raw_exp: float, skill_potential: float = DEFAULT_POTENTIAL, attribute_potential: float = DEFAULT_POTENTIAL) -> void:
	if raw_exp <= 0.0:
		return

	# Step 1: Calculate and apply skill experience
	_ensure_skill_entry(skill_name)
	var current_skill_lvl: int = get_skill_level(skill_name)
	var skill_gain: float = calculate_skill_exp_gain(raw_exp, current_skill_lvl, skill_potential)
	var skill_data: Dictionary = _skills[skill_name]
	var current_skill_exp: float = _read_dict_float(skill_data, "exp", 0.0) + skill_gain

	# Process skill level ups and carryover (SKL-20, SKL-21)
	var updated_skill_lvl: int = _read_dict_int(skill_data, "level", DEFAULT_LEVEL)
	var skill_did_level_up: bool = false
	while current_skill_exp >= SKILL_LEVEL_UP_EXP:
		current_skill_exp -= SKILL_LEVEL_UP_EXP
		updated_skill_lvl += 1
		skill_did_level_up = true
	skill_data["exp"] = current_skill_exp
	skill_data["level"] = updated_skill_lvl
	if skill_did_level_up:
		skill_leveled_up.emit(skill_name, updated_skill_lvl)
	skill_gained_exp.emit(skill_name, skill_gain, current_skill_exp)

	# Step 2: Grant 1:1 character level experience (PRG-2)
	character_exp += skill_gain
	var char_did_level_up: bool = false
	while character_exp >= get_character_exp_required():
		var required_exp: float = get_character_exp_required()
		character_exp -= required_exp
		character_level += 1
		char_did_level_up = true
	if char_did_level_up:
		character_leveled_up.emit(character_level)
	character_gained_exp.emit(skill_gain, character_exp)

	# Step 3: Grant 10% raw attribute experience distributed to associated attributes (PRG-7)
	var associated_stats: Dictionary = Skills.get_associated_attributes(skill_name)
	for associated_stat: String in associated_stats:
		var weight: float = associated_stats[associated_stat]
		var raw_attr_exp: float = raw_exp * RAW_SKILL_EXP_TO_ATTRIBUTE_RATIO * weight
		_ensure_attribute_entry(associated_stat)
		var current_attr_lvl: int = get_attribute_level(associated_stat)
		var attr_gain: float = calculate_attribute_exp_gain(raw_attr_exp, current_attr_lvl, attribute_potential)
		var attr_data: Dictionary = _attributes[associated_stat]
		var current_attr_exp: float = _read_dict_float(attr_data, "exp", 0.0) + attr_gain

		# Process attribute level ups, carryover, and base stat increase (PRG-5, PRG-6, PRG-11)
		var updated_attr_lvl: int = _read_dict_int(attr_data, "level", DEFAULT_LEVEL)
		var attr_did_level_up: bool = false
		while current_attr_exp >= ATTRIBUTE_LEVEL_UP_EXP:
			current_attr_exp -= ATTRIBUTE_LEVEL_UP_EXP
			updated_attr_lvl += 1
			attr_did_level_up = true
		attr_data["exp"] = current_attr_exp
		attr_data["level"] = updated_attr_lvl
		if attr_did_level_up:
			attribute_leveled_up.emit(associated_stat, updated_attr_lvl)
		attribute_gained_exp.emit(associated_stat, attr_gain, current_attr_exp)


# Returns the progression state as a Dictionary for save files
func save() -> Dictionary:
	return {
		"character_level": character_level,
		"character_exp": character_exp,
		"skills": _skills.duplicate(true),
		"attributes": _attributes.duplicate(true),
	}


# Restores progression state from saved data
func load_data(data: Dictionary) -> void:
	character_level = SaveReader.read_int(data, "character_level", DEFAULT_LEVEL, "Progression")
	character_exp = SaveReader.read_float(data, "character_exp", 0.0, "Progression")
	_skills = {}
	_attributes = {}

	# Restore saved skills
	var saved_skills: Dictionary = SaveReader.read_dict(data, "skills", "Progression")
	for skill_name: String in saved_skills:
		var entry: Variant = saved_skills[skill_name]
		if entry is Dictionary:
			var entry_dict: Dictionary = entry
			_skills[skill_name] = {
				"level": SaveReader.read_int(entry_dict, "level", DEFAULT_LEVEL, "Progression"),
				"exp": SaveReader.read_float(entry_dict, "exp", 0.0, "Progression"),
				"starting_level": SaveReader.read_int(entry_dict, "starting_level", DEFAULT_LEVEL, "Progression"),
			}

	# Restore saved attributes
	var saved_attributes: Dictionary = SaveReader.read_dict(data, "attributes", "Progression")
	for attribute_name: String in saved_attributes:
		var entry: Variant = saved_attributes[attribute_name]
		if entry is Dictionary:
			var entry_dict: Dictionary = entry
			_attributes[attribute_name] = {
				"level": SaveReader.read_int(entry_dict, "level", DEFAULT_LEVEL, "Progression"),
				"exp": SaveReader.read_float(entry_dict, "exp", 0.0, "Progression"),
				"starting_level": SaveReader.read_int(entry_dict, "starting_level", DEFAULT_LEVEL, "Progression"),
			}


# Ensures a skill entry exists in the skills table
func _ensure_skill_entry(skill_name: String, starting_level: int = DEFAULT_LEVEL) -> void:
	if not _skills.has(skill_name):
		_skills[skill_name] = {
			"level": starting_level,
			"exp": 0.0,
			"starting_level": starting_level,
		}


# Ensures an attribute entry exists in the attributes table
func _ensure_attribute_entry(attribute_name: String, starting_level: int = DEFAULT_LEVEL) -> void:
	if not _attributes.has(attribute_name):
		_attributes[attribute_name] = {
			"level": starting_level,
			"exp": 0.0,
			"starting_level": starting_level,
		}
