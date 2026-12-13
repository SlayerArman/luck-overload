extends Node2D

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 750.0

@onready var player: Node2D = $Player
@onready var spawn_timer: Timer = $SpawnTimer
@onready var music: AudioStreamPlayer = $Music

func _ready() -> void:
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	GameManager.crank_level_changed.connect(_on_crank_level_changed)
	
	_setup_music_loop()

func _setup_music_loop() -> void:
	if not is_instance_valid(music) or music.stream == null:
		return
	
	music.process_mode = Node.PROCESS_MODE_ALWAYS
	
	if music.stream is AudioStreamMP3 or music.stream is AudioStreamOggVorbis:
		music.stream.loop = true
	
	if not music.finished.is_connected(music.play):
		music.finished.connect(music.play)
	
	if not music.playing:
		music.play()

func _on_crank_level_changed(new_level: int) -> void:
	spawn_timer.wait_time = maxf(1.2 - (new_level - 1) * 0.085, 0.35)

func _on_spawn_timer_timeout() -> void:
	if not enemy_scene or not is_instance_valid(player):
		return
	
	var spawn_pos: Vector2 = _get_valid_arena_spawn()
	
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemy.global_position = spawn_pos

func _get_valid_arena_spawn() -> Vector2:
	var min_x: float = -950.0 + 32.0
	var max_x: float = 950.0 - 32.0
	var min_y: float = -550.0 + 32.0
	var max_y: float = 500.0 - 32.0
	
	for _i in range(10):
		var random_angle: float = randf() * TAU
		var candidate: Vector2 = player.global_position + Vector2.RIGHT.rotated(random_angle) * spawn_radius
		if candidate.x >= min_x and candidate.x <= max_x and candidate.y >= min_y and candidate.y <= max_y:
			return candidate
	
	var best_pos := Vector2(randf_range(min_x, max_x), randf_range(min_y, max_y))
	for _i in range(6):
		var candidate := Vector2(randf_range(min_x, max_x), randf_range(min_y, max_y))
		if candidate.distance_to(player.global_position) >= 300.0:
			return candidate
	return best_pos
