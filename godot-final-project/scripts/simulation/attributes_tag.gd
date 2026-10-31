class_name AttributesTag
extends ObjectTag
# Holds an object's attribute levels (see Requirements/Stats.md). Attributes are added when the slice needs them

const NAME: StringName = &"Attributes"
const MIN_SPD: int = 10

var spd: int


# Makes the tag with the object's attribute levels
func _init(new_spd: int) -> void:
	super(NAME, [])
	assert(new_spd >= MIN_SPD, "SPD never falls below %d, got %d" % [MIN_SPD, new_spd])
	spd = new_spd
