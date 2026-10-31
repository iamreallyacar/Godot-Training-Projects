class_name PropertyCatalog
extends RefCounted
# States every property's merge rule, in one place (see Requirements/Objects.md, Combining Tags)

enum MergeRule { ADD, HIGHEST, LOWEST, COMBINE, EXCLUSIVE }

const NAME: StringName = &"name"
const SPRITE: StringName = &"sprite"
const INTERACTIONS: StringName = &"interactions"
const MAX_HP_FLAT: StringName = &"max_hp_flat"
const ATTRIBUTE_PREFIX: String = "attr."

static var _rules: Dictionary[StringName, MergeRule] = _make_rules()


# Returns the merge rule of each property
static func _make_rules() -> Dictionary[StringName, MergeRule]:
	var rules: Dictionary[StringName, MergeRule] = {
		NAME: MergeRule.EXCLUSIVE,
		SPRITE: MergeRule.EXCLUSIVE,
		INTERACTIONS: MergeRule.COMBINE,
		MAX_HP_FLAT: MergeRule.ADD,
	}

	# Starting levels and flat bonuses both add (see Requirements/Stats.md)
	for attribute: StringName in AttributesTag.ALL:
		rules[attribute_property(attribute)] = MergeRule.ADD
	return rules


# Returns the property that gives an attribute levels
static func attribute_property(attribute: StringName) -> StringName:
	return StringName(ATTRIBUTE_PREFIX + attribute)


# Returns a property's merge rule
static func rule(property: StringName) -> MergeRule:
	assert(_rules.has(property), "Property %s states no merge rule" % property)
	return _rules[property]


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
