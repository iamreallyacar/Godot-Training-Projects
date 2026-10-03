extends CharacterBody2D

var direction: Vector2 = Vector2.ZERO
var speed: int = 10000

func _physics_process(delta: float) -> void:
	direction = Input.get_vector("left", "right", "up", "down")
	velocity = direction * speed * delta
	animation()
	move_and_slide()

# Can we do this better?
func animation():
	if direction:
		if direction.x != 0:
			$AnimatedSprite2D.animation = 'left'
			$AnimatedSprite2D.flip_h = direction.x > 0
		else:
			if direction.y > 0:
				$AnimatedSprite2D.animation = 'down'
			else:
				$AnimatedSprite2D.animation = 'up'
	else:
		$AnimatedSprite2D.frame = 0
