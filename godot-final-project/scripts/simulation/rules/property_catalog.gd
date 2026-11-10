class_name PropertyCatalog
extends RefCounted
# States every property's merge rule, in one place (see [[Requirements/Objects#Combining Tags]])

enum MergeRule { ADD, HIGHEST, LOWEST, COMBINE, EXCLUSIVE }

const NAME: StringName = &"name"
const SPRITE: StringName = &"sprite"
const INTERACTIONS: StringName = &"interactions"
const MAX_HP_FLAT: StringName = &"max_hp_flat"
const PROTECTION: StringName = &"protection"
const DODGE: StringName = &"dodge"
const SIGHT_RANGE: StringName = &"sight_range"
const ATTRIBUTE_PREFIX: String = "attr."

# [Provisional] What an equipped object gives its wearer; all else stays its own, as equipment gives nothing
# beyond these, or a worn object's name would clash with its wearer's (see [[Requirements/Equipment]])
const WORN_PROPERTIES: Array[StringName] = [PROTECTION, DODGE]

# Built on first use, not in a static initializer: tags read it from their own static initializers, and
# the engine can run those first, depending on which script loads first
static var _rules: Dictionary[StringName, MergeRule] = {}


# Returns the merge rule of each property, building them on first use
static func _all_rules() -> Dictionary[StringName, MergeRule]:
	if _rules.is_empty():
		_rules = _make_rules()
	return _rules


# Makes the merge rule of each property
static func _make_rules() -> Dictionary[StringName, MergeRule]:
	var rules: Dictionary[StringName, MergeRule] = {
		NAME: MergeRule.EXCLUSIVE,
		SPRITE: MergeRule.EXCLUSIVE,
		INTERACTIONS: MergeRule.COMBINE,
		MAX_HP_FLAT: MergeRule.ADD,
		PROTECTION: MergeRule.ADD,
		DODGE: MergeRule.ADD,
		SIGHT_RANGE: MergeRule.ADD,
	}

	# Starting levels and flat bonuses both add (see [[Requirements/Stats]])
	for attribute: StringName in AttributesTag.ALL:
		rules[attribute_property(attribute)] = MergeRule.ADD
	return rules


# Returns the property that gives an attribute levels
static func attribute_property(attribute: StringName) -> StringName:
	return StringName(ATTRIBUTE_PREFIX + attribute)


# Returns a property's merge rule
static func rule(property: StringName) -> MergeRule:
	assert(_all_rules().has(property), "Property %s states no merge rule" % property)
	return _all_rules()[property]


# Returns the properties at most one working tag can give
static func exclusive_properties() -> Array[StringName]:
	var exclusive: Array[StringName] = []
	for property: StringName in _all_rules():
		if _all_rules()[property] == MergeRule.EXCLUSIVE:
			exclusive.append(property)
	return exclusive


# Returns whether plain data holds a whole number
static func is_whole(value: Variant) -> bool:
	if not value is float and not value is int:
		return false
	var number: float = value
	return number == floorf(number)


# Returns what is wrong with properties in plain data, each problem starting with their owner
static func problems(owner: String, data: Dictionary) -> Array[String]:
	var found: Array[String] = []
	for property: StringName in data:
		if not _all_rules().has(property):
			found.append("%s: property %s states no merge rule" % [owner, property])
		elif not _is_readable(property, data[property]):
			found.append("%s: property %s must be %s" % [owner, property, _expected(property)])
	return found


# Returns whether a value has the type its property's rule needs
static func _is_readable(property: StringName, value: Variant) -> bool:
	match _all_rules()[property]:
		MergeRule.ADD, MergeRule.HIGHEST, MergeRule.LOWEST:
			return is_whole(value)
		MergeRule.COMBINE:
			return _is_text_list(value)
	return value is String


# Returns whether a value is a list of text
static func _is_text_list(value: Variant) -> bool:
	if not value is Array:
		return false
	var list: Array = value
	return list.all(func(entry: Variant) -> bool: return entry is String)


# Returns what a property's rule needs, in words
static func _expected(property: StringName) -> String:
	match _all_rules()[property]:
		MergeRule.ADD, MergeRule.HIGHEST, MergeRule.LOWEST:
			return "a whole number"
		MergeRule.COMBINE:
			return "a list of text"
	return "text"


# Returns properties from plain data as their rules need them
static func read_all(data: Dictionary) -> Dictionary[StringName, Variant]:
	var read: Dictionary[StringName, Variant] = {}
	for property: StringName in data:
		read[property] = _read(property, data[property])
	return read


# Returns one property's value in its proper type; JSON gives every number as a float
static func _read(property: StringName, value: Variant) -> Variant:
	match rule(property):
		MergeRule.ADD, MergeRule.HIGHEST, MergeRule.LOWEST:
			var number: float = value
			assert(number == floorf(number), "Property %s must be whole, got %s" % [property, value])
			return int(number)
		MergeRule.COMBINE:
			var list: Array[StringName] = []
			var plain: Array = value
			list.assign(plain)
			return list
		_:
			var text: String = value
			return text
