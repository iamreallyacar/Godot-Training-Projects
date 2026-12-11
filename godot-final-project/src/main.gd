extends Node


func _ready() -> void:
	var catalog := DungeonCatalog.new()
	var world := WorldState.new()
	var rules := RulesEngine.new(catalog, world)
	var network := NetworkSession.new(rules)
	var view := GameView.new(catalog, network)
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
