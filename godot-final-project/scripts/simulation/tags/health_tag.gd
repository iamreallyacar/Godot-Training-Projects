class_name HealthTag
extends ObjectTag
# Gives an object HP; only objects with this tag can be attacked (see [[Requirements/Stats]])

const NAME: StringName = &"Health"

# Raised with an "amount" of damage above 0
const DAMAGED: StringName = &"damaged"
const DEFEATED: StringName = &"defeated"

static var DEFINITION: TagDefinition = TagDefinition.from_data({
	"name": NAME,
	"description": "Has HP and can be attacked.",
	"requires": [AttributesTag.NAME],
	"exclusive_group": "",
	"lifetime": "permanent",
	"added_again": "nothing",
	"works_in": [Location.EVERYWHERE],
	"properties": {PropertyCatalog.INTERACTIONS: [AttackInteraction.NAME, AutoCombatInteraction.NAME]},
	"reacts_to": [DAMAGED, DEFEATED],
})

# HP is the one value, and a new object makes it itself (see on_created)
static var VALUES: ValueShape = ValueShape.new({"hp": ValueShape.whole().at_least(0).saved_only()})

# Only the current value is stored; Max HP is calculated (see Stats.max_hp)
var hp: int = 0


# Makes the tag; ObjectBuilder fills the HP once the object has all its tags
func _init() -> void:
	super(DEFINITION)


# Makes the tag from plain data; a new object has no HP to read until it is created
static func from_values(values: Dictionary) -> ObjectTag:
	var tag: HealthTag = HealthTag.new()
	var read: Dictionary = VALUES.read(values)
	if read.has("hp"):
		tag.hp = read["hp"]
	return tag


# Starts a new object at full HP
func on_created(object: GameObject) -> void:
	hp = Stats.max_hp(object)


# Keeps HP within Max HP when a tag that raised it goes
func on_tags_changed(object: GameObject) -> void:
	hp = mini(hp, Stats.max_hp(object))


# Takes damage, or leaves the game once everything a defeat sets off has heard the object on its tile
func react(event: GameEvent, context: ActionContext) -> void:
	match event.name:
		DAMAGED:
			_take_damage(event, context)
		DEFEATED:
			context.run_last(DefeatRules.defeat.bind(event.object, context))
		_:
			super(event, context)


# Lowers HP and tries to defeat the object at 0. A second blow in the same action cannot defeat twice,
# and one after a stopped defeat tries again
func _take_damage(event: GameEvent, context: ActionContext) -> void:
	var amount: int = event.data["amount"]
	var before: int = hp
	hp = maxi(hp - amount, 0)
	if hp != before:
		context.tell_changed(event.object)
	if hp == 0:
		context.raise_once(event.object, DEFEATED, {}, event.source)


# Returns this tag's own state as plain data
func to_values() -> Dictionary:
	return {"hp": hp}


# Returns what clients are told about this tag
func told_to_clients(object: GameObject) -> Dictionary:
	return {"hp": hp, "max_hp": Stats.max_hp(object)}
