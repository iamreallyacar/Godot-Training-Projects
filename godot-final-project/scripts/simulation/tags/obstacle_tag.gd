class_name ObstacleTag
extends ObjectTag
# Keeps everyone off its object's tile (see [[Requirements/Tools]])

const NAME: StringName = &"Obstacle"

static var DEFINITION: TagDefinition = TagDefinition.from_data({
	"name": NAME,
	"description": "No one can stand here.",
	"requires": [],
	"exclusive_group": "",
	"lifetime": "permanent",
	"added_again": "nothing",
	"works_in": ["fixed"],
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
	return ObstacleTag.new()
