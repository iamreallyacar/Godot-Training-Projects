class_name ActorTag
extends ObjectTag
# Gives an object a Next Turn and turns (see Requirements/Characters.md, Actor). TurnCycle runs the turns

const NAME: StringName = &"Actor"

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


# Returns this tag's own state as plain data
func to_values() -> Dictionary:
	return {"next_turn": next_turn, "group": group}
