extends Area2D

@export var xp_value: int = 1
var magnet_target: Node2D = null
var pull_speed: float = 480.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var pop_offset = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(12.0, 28.0)
	var tween = create_tween()
	tween.tween_property(self, "global_position", global_position + pop_offset, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _physics_process(delta: float) -> void:
	if is_instance_valid(magnet_target):
		pull_speed += 900.0 * delta
		global_position = global_position.move_toward(magnet_target.global_position, pull_speed * delta)

func start_magnet(target: Node2D) -> void:
	magnet_target = target

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.add_xp(xp_value)
		GameManager.add_trauma(0.05)
		queue_free()
