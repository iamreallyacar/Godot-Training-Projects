class_name ActorTag
extends ObjectTag
# Gives an object a Next Turn and turns (see Requirements/Characters.md, Actor). TurnCycle runs the turns

const NAME: StringName = &"Actor"

var next_turn: float = 0.0


# Makes the tag for an Actor that can act at once
func _init() -> void:
	super(NAME, [AttributesTag.NAME])
