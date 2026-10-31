class_name AttributesTag
extends ObjectTag
# Holds how far an object's attributes have moved from what its tags give (see Requirements/Stats.md).
# Stats calculates the levels, so adding or removing a tag cannot leave one out of date

const NAME: StringName = &"Attributes"
const STR: StringName = &"STR"
const END: StringName = &"END"
const DEX: StringName = &"DEX"
const PER: StringName = &"PER"
const LER: StringName = &"LER"
const WIL: StringName = &"WIL"
const CHA: StringName = &"CHA"
const MAG: StringName = &"MAG"
const SPD: StringName = &"SPD"
const LUK: StringName = &"LUK"
const ALL: Array[StringName] = [STR, END, DEX, PER, LER, WIL, CHA, MAG, SPD, LUK]
const MIN_SPD: int = 10

static var DEFINITION: TagDefinition = TagDefinition.from_data({
	"name": NAME,
	"description": "Has attribute levels.",
	"requires": [],
	"exclusive_group": "",
	"lifetime": "permanent",
	"added_again": "nothing",
	"works_in": [Location.EVERYWHERE],
	"properties": {},
	"reacts_to": [],
})

# Levels gained or lost in play, by attribute; negative once a level falls below its start
var changes: Dictionary[StringName, int] = {}


# Makes the tag with the changes the object already has
func _init(new_changes: Dictionary[StringName, int] = {}) -> void:
	super(DEFINITION)
	changes = new_changes


# Makes the tag from plain data, where JSON gives every number as a float
static func from_values(values: Dictionary) -> ObjectTag:
	var tag: AttributesTag = AttributesTag.new()
	if not values.has("changes"):
		return tag

	# Each change is read one by one, so an unknown attribute stops here
	var read: Dictionary = values["changes"]
	for attribute: StringName in read:
		assert(ALL.has(attribute), "There is no attribute %s" % attribute)
		var change_value: float = read[attribute]
		tag.changes[attribute] = int(change_value)
	return tag


# Returns what is wrong with this tag's values in a content entry
static func value_problems(values: Dictionary) -> Array[String]:
	var found: Array[String] = []
	if values.is_empty():
		return found
	if values.keys() != ["changes"] or not values["changes"] is Dictionary:
		return ["Attributes takes only changes"]

	# Each change must be one from_values can read
	var read: Dictionary = values["changes"]
	for attribute: StringName in read:
		if not ALL.has(attribute):
			found.append("there is no attribute %s" % attribute)
		elif not PropertyCatalog.is_whole(read[attribute]):
			found.append("attribute change %s must be a whole number" % attribute)
	return found


# Returns what is wrong with this tag's values in a save, which always lists its changes
static func saved_value_problems(values: Dictionary) -> Array[String]:
	if values.is_empty():
		return ["Attributes needs its changes"]
	return value_problems(values)


# Returns how far an attribute has moved from what tags give
func change(attribute: StringName) -> int:
	return changes.get(attribute, 0)


# Returns this tag's own state as plain data
func to_values() -> Dictionary:
	return {"changes": changes}
