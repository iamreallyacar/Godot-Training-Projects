class_name Hud
extends ProgressBar
# Shows this player's HP (see Requirements/User Interface.md, HUD); the other bars wait for their stats

var client: GameClient

@onready var hp_label: Label = $HpLabel


# Starts showing what a client knows, in place of any client shown before
func show_client(new_client: GameClient) -> void:
	if client != null:
		client.map_received.disconnect(_show_hp)
		client.object_changed.disconnect(_on_object_changed)
	client = new_client
	client.map_received.connect(_show_hp)
	client.object_changed.connect(_on_object_changed)

	# A client that has already joined will not be sent its map again
	if client.has_map():
		_show_hp()


func _on_object_changed(id: int) -> void:
	if id == client.player_id:
		_show_hp()


func _show_hp() -> void:
	var entry: Dictionary = client.player_entry()
	var hp: int = entry["hp"]
	var max_hp: int = entry["max_hp"]
	max_value = max_hp
	value = hp
	hp_label.text = "HP %d / %d" % [hp, max_hp]
