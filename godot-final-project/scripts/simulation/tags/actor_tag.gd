class_name ActorTag
extends ObjectTag
# Gives an object a Next Turn and turns (see Requirements/Characters.md, Actor). TurnCycle runs the turns

const NAME: StringName = &"Actor"

# Raised on an Actor once its turn is paid and before its action runs, so per-turn effects can stop the action
const TURN_STARTED: StringName = &"turn_started"

static var DEFINITION: TagDefinition = TagDefinition.from_data({
	"name": NAME,
	"description": "Takes turns.",
	"requires": [AttributesTag.NAME],
	"exclusive_group": "",
	"lifetime": "permanent",
	"added_again": "nothing",
	"works_in": ["standing", "fixed"],
	"properties": {},
	"reacts_to": [],
})

var next_turn: float = 0.0

# Every Actor belongs to exactly one group (see Requirements/Teams.md)
var group: StringName

# What supplies this Actor's actions; it is not saved, as queued actions are not, and a slot makes it a player's
var controller: Controller = ComputerControl.new()


# Makes the tag for an Actor in a group that can act at once
func _init(new_group: StringName) -> void:
	super(DEFINITION)
	group = new_group


# Makes the tag from plain data; a new Actor has no Next Turn to read, but must have a group
static func from_values(values: Dictionary) -> ObjectTag:
	assert(values.has("group"), "Every Actor belongs to a group")
	var read_group: String = values["group"]
	var tag: ActorTag = ActorTag.new(read_group)
	if values.has("next_turn"):
		tag.next_turn = values["next_turn"]
	return tag


# Returns what is wrong with this tag's values in a content entry: a new Actor has only its group
static func value_problems(values: Dictionary) -> Array[String]:
	if values.keys() != ["group"]:
		return ["Actor needs a group and nothing else"]
	var group_name: String = str(values["group"])
	if not values["group"] is String or not Relations.exists(group_name):
		return ["there is no group %s" % group_name]
	return []


# Returns what is wrong with this tag's values in a save
static func saved_value_problems(values: Dictionary) -> Array[String]:
	if values.size() != 2 or not values.has_all(["next_turn", "group"]):
		return ["Actor needs a next_turn and a group and nothing else"]
	var found: Array[String] = []
	var read_turn: Variant = values["next_turn"]
	if not read_turn is float and not read_turn is int or read_turn < 0.0:
		found.append("next_turn must be a number of at least 0")
	var group_name: String = str(values["group"])
	if not values["group"] is String or not Relations.exists(group_name):
		found.append("there is no group %s" % group_name)
	return found


# Returns this tag's own state as plain data
func to_values() -> Dictionary:
	return {"next_turn": next_turn, "group": group}
