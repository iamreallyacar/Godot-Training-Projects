extends Resource
class_name SpeciesResource

# Unique name stored in saves and network messages instead of the file path. Never change it once saves use it
@export var id: String = ""
@export var display_name: String = "Unknown Species"
# The stats every character of this species starts from, before class modifiers
@export var base_stats: Dictionary = {
	Stats.MAX_HP: 100,
	Stats.ATK: 10,
	Stats.DEF: 5,
	Stats.SPEED: 100,
	Stats.ACC: 100,
	Stats.EVA: 0,
	# Levelling speed multipliers, where 100 is normal. Unused until progression exists
	Stats.MAX_HP + Stats.POTENTIAL_SUFFIX: 100,
	Stats.ATK + Stats.POTENTIAL_SUFFIX: 100,
	Stats.DEF + Stats.POTENTIAL_SUFFIX: 100,
}
# How many pieces of armour each body part can wear
@export var armor_slots: Dictionary = {
	"head": 1,
	"body": 1,
	"legs": 1,
	"feet": 1,
}
