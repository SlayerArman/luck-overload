extends Area2D

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	scale = Vector2.ONE * GameManager.bullet_size
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position += direction * GameManager.bullet_speed * delta

func _on_body_entered(body: Node2D) -> void:
	GameManager.add_trauma(0.1)
	queue_free()
