extends Resource
class_name SpeciesResource

@export var display_name: String = "Unknown Species"
@export var base_stats: Dictionary = {
	"max_hp": 100,
	"atk": 10,
	"def": 5,
	"speed": 100,
	# Levelling speed multipliers, where 100 is normal. Unused until progression exists
	"max_hp_potential": 100,
	"atk_potential": 100,
	"def_potential": 100,
}
@export var armor_slots: Dictionary = {
	"head": 1,
	"body": 1,
	"legs": 1,
	"feet": 1,
}
