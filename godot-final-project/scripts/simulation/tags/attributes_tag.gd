class_name AttributesTag
extends ObjectTag
# Holds how far an object's attributes have moved from what its tags give (see [[Requirements/Stats]]).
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

static var VALUES: ValueShape = ValueShape.new({"changes": ValueShape.whole_by_name(ALL).optional_in_content()})

# Levels gained or lost in play, by attribute; negative once a level falls below its start
var changes: Dictionary[StringName, int] = {}


# Makes the tag with the changes the object already has
func _init(new_changes: Dictionary[StringName, int] = {}) -> void:
	super(DEFINITION)
	changes = new_changes


# Makes the tag from plain data, where JSON gives every number as a float
static func from_values(values: Dictionary) -> ObjectTag:
	var tag: AttributesTag = AttributesTag.new()
	var read: Dictionary = VALUES.read(values)
	if read.has("changes"):
		var read_changes: Dictionary[StringName, int] = read["changes"]
		tag.changes = read_changes
	return tag


# Returns how far an attribute has moved from what tags give
func change(attribute: StringName) -> int:
	return changes.get(attribute, 0)


# Returns this tag's own state as plain data
func to_values() -> Dictionary:
	return {"changes": changes}
