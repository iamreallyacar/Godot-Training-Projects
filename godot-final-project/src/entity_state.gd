class_name EntityState
extends RefCounted

enum Category {
	OBJECT,
	CREATURE,
	CHARACTER,
}

var id: StringName = &""
var kind: StringName = &""
var category: Category = Category.OBJECT
var floor_number: int = 0
var position: Vector2i = Vector2i.ZERO
var health: int = 0
var max_health: int = 0
var tags: Array[StringName] = []
var tag_timers: Dictionary[StringName, int] = {}
var heavy_step_count: int = 0
var owner_slot: int = -1
var carrier_slot: int = -1
