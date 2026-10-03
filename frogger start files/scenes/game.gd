extends Node2D

var car_scene: PackedScene = preload("res://scenes/car.tscn")


func _on_areas_body_entered(body: Node2D) -> void:
	print(body)
	print("has stomped the finish zone")


func _on_car_timer_timeout() -> void:
	var car = car_scene.instantiate() as Area2D
	var spawn_position = $CarSpawn.get_children().pick_random() as Marker2D
	car.position = spawn_position.position
	$Objects.add_child(car)
	car.connect("body_entered", go_to_title)
	
func go_to_title(_body):
	print("defeat")
