extends Node2D

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 750.0

@onready var player: Node2D = $Player
@onready var spawn_timer: Timer = $SpawnTimer

func _ready() -> void:
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	GameManager.crank_level_changed.connect(_on_crank_level_changed)

func _on_crank_level_changed(new_level: int) -> void:
	spawn_timer.wait_time = maxf(1.2 - (new_level - 1) * 0.085, 0.35)

func _on_spawn_timer_timeout() -> void:
	if not enemy_scene or not is_instance_valid(player):
		return
	
	var random_angle: float = randf() * TAU
	var spawn_pos: Vector2 = player.global_position + Vector2.RIGHT.rotated(random_angle) * spawn_radius
	
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemy.global_position = spawn_pos
