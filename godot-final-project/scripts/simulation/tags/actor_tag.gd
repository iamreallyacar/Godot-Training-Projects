class_name ActorTag
extends ObjectTag
# Gives an object a Next Turn and turns (see [[Requirements/Characters#Actor]]). TurnCycle runs the turns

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

static var VALUES: ValueShape = ValueShape.new({
	"group": ValueShape.text().accepting(ActorTag._is_group, "the name of a group"),
	"next_turn": ValueShape.number().at_least(0.0).saved_only(),
})

var next_turn: float = 0.0

# Every Actor belongs to exactly one group (see [[Requirements/Teams]])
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
	var read: Dictionary = VALUES.read(values)
	var read_group: String = read["group"]
	var tag: ActorTag = ActorTag.new(read_group)
	if read.has("next_turn"):
		tag.next_turn = read["next_turn"]
	return tag


# Returns whether a value names a group
static func _is_group(value: Variant) -> bool:
	var group_name: String = value
	return Relations.exists(group_name)


# Returns this tag's own state as plain data
func to_values() -> Dictionary:
	return {"next_turn": next_turn, "group": group}
