extends CanvasLayer

@onready var chip_tower: Control = $ChipTower
@onready var tower_sprite: AnimatedSprite2D = $ChipTower/TowerSprite
@onready var hp_bar: Range = $HpBar
@onready var xp_bar: Range = $XpBar
@onready var game_over_panel: ColorRect = $GameOverPanel
@onready var game_over_label: Label = $GameOverPanel/CenterContainer/VBoxContainer/GameOverLabel
@onready var restart_button: Button = $GameOverPanel/CenterContainer/VBoxContainer/RestartButton

var base_tower_pos: Vector2
var current_crank: int = 1
var overload_timer: float = 0.0

func _ready() -> void:
	game_over_panel.visible = false
	base_tower_pos = chip_tower.position
	
	tower_sprite.pause()
	
	GameManager.xp_changed.connect(_on_xp_changed)
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.crank_level_changed.connect(_on_crank_level_changed)
	GameManager.player_died.connect(_on_player_died)
	restart_button.pressed.connect(_on_restart_pressed)
	
	_on_xp_changed(GameManager.current_xp, GameManager.xp_to_next)
	_on_health_changed(GameManager.current_hp, GameManager.max_hp)
	_on_crank_level_changed(GameManager.crank_level)

func _on_health_changed(current: float, max_val: float) -> void:
	hp_bar.max_value = max_val
	var tween = create_tween()
	tween.tween_property(hp_bar, "value", current, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_xp_changed(current: int, required: int) -> void:
	xp_bar.max_value = required
	var tween = create_tween()
	tween.tween_property(xp_bar, "value", current, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_crank_level_changed(new_level: int) -> void:
	current_crank = new_level
	
	var total_frames: int = tower_sprite.sprite_frames.get_frame_count("default")
	var target_frame: int = clampi(new_level - 1, 0, total_frames - 1)
	tower_sprite.frame = target_frame
	
	tower_sprite.scale = Vector2(1.3, 0.75)
	var tween = create_tween()
	tween.tween_property(tower_sprite, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	var total_frames: int = tower_sprite.sprite_frames.get_frame_count("default")
	
	if current_crank >= 11 and total_frames >= 12:
		overload_timer += delta
		if overload_timer >= 0.12:
			overload_timer = 0.0
			tower_sprite.frame = 11 if tower_sprite.frame == 10 else 10
		
		chip_tower.position = base_tower_pos + Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0))
	elif current_crank >= 8:
		var wobble: float = (current_crank - 7) * 0.9
		chip_tower.position = base_tower_pos + Vector2(randf_range(-wobble, wobble), 0.0)
	else:
		chip_tower.position = base_tower_pos

func _on_player_died() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = true
	game_over_label.text = "SYSTEM OVERLOAD!\nMAX CRANK REACHED: %d / 11" % GameManager.crank_level
	game_over_panel.visible = true

func _on_restart_pressed() -> void:
	get_tree().paused = false
	GameManager.reset_stats()
	get_tree().reload_current_scene()
