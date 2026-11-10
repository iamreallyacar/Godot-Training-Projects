class_name CharacterTag
extends ObjectTag
# Makes an object a character (see [[Requirements/Characters]]). A tag whose system is not built yet
# is left out of what this requires

const NAME: StringName = &"Character"

static var DEFINITION: TagDefinition = TagDefinition.from_data({
	"name": NAME,
	"description": "Is a character.",
	"requires": [ActorTag.NAME, HealthTag.NAME, AttributesTag.NAME],
	"exclusive_group": "",
	"lifetime": "permanent",
	"added_again": "nothing",
	"works_in": [Location.EVERYWHERE],
	"properties": {},
	"reacts_to": [],
})


# It has no values
static var VALUES: ValueShape = ValueShape.new()


# Makes the tag
func _init() -> void:
	super(DEFINITION)


# Makes the tag from plain data; it has no state of its own
static func from_values(_values: Dictionary) -> ObjectTag:
	return CharacterTag.new()
