extends Camera2D

@export var decay: float = 2.5
@export var max_offset: Vector2 = Vector2(36.0, 24.0)
@export var max_roll: float = 0.08

var trauma: float = 0.0

func _ready() -> void:
	ignore_rotation = false
	GameManager.shake_requested.connect(_on_shake_requested)

func _on_shake_requested(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)

func _process(delta: float) -> void:
	if trauma > 0.0:
		trauma = maxf(trauma - decay * delta, 0.0)
		apply_shake()
	else:
		offset = Vector2.ZERO
		rotation = 0.0

func apply_shake() -> void:
	var shake_amount: float = trauma * trauma
	offset.x = max_offset.x * shake_amount * randf_range(-1.0, 1.0)
	offset.y = max_offset.y * shake_amount * randf_range(-1.0, 1.0)
	rotation = max_roll * shake_amount * randf_range(-1.0, 1.0)
