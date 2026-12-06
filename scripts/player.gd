extends CharacterBody2D

@export var move_speed: float = 320.0

func _physics_process(_delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_dir * move_speed
	move_and_slide()
	
	look_at(get_global_mouse_position())
