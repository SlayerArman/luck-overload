extends CharacterBody2D

@export var bullet_scene: PackedScene
@onready var visuals: Node2D = $Visuals
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export_group("Dash Settings")
@export var dash_speed: float = 950.0
@export var dash_duration: float = 0.14
@export var dash_cooldown: float = 0.6

@export_group("Arena Bounds")
@export var arena_left: float = -950.0
@export var arena_right: float = 950.0
@export var arena_top: float = -550.0
@export var arena_bottom: float = 500.0
@export var wall_padding: float = 16.0

@onready var hurtbox: Area2D = $Hurtbox
@onready var invuln_timer: Timer = $InvulnTimer
@onready var magnet_area: Area2D = $MagnetArea
@onready var magnet_shape: CollisionShape2D = $MagnetArea/CollisionShape2D
@onready var muzzle: Marker2D = $Visuals/Muzzle
@onready var fire_timer: Timer = $FireTimer
@onready var dash_timer: Timer = $DashTimer
@onready var dash_cooldown_timer: Timer = $DashCooldownTimer

var recoil_velocity: Vector2 = Vector2.ZERO
var dash_direction: Vector2 = Vector2.ZERO
var is_dashing: bool = false
var is_hurt: bool = false

func _ready() -> void:
	fire_timer.one_shot = true
	dash_timer.one_shot = true
	dash_cooldown_timer.one_shot = true
	invuln_timer.one_shot = true
	
	global_position = _clamp_to_arena(global_position)
	
	magnet_area.area_entered.connect(_on_magnet_area_entered)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")

func _physics_process(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if Input.is_action_just_pressed("ui_page_up"):
		GameManager.crank_level += 1
		print("CRANK LEVEL: ", GameManager.crank_level)
	
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer.is_stopped() and not is_dashing:
		start_dash(input_dir)
	
	if is_dashing:
		velocity = dash_direction * dash_speed
	else:
		recoil_velocity = recoil_velocity.lerp(Vector2.ZERO, 12.0 * delta)
		velocity = (input_dir * GameManager.move_speed) + recoil_velocity
	
	move_and_slide()
	
	var clamped_pos: Vector2 = _clamp_to_arena(global_position)
	if clamped_pos.x != global_position.x:
		recoil_velocity.x = 0.0
	if clamped_pos.y != global_position.y:
		recoil_velocity.y = 0.0
	global_position = clamped_pos
	
	check_hurtbox_damage()
	
	var mouse_pos: Vector2 = get_global_mouse_position()
	visuals.look_at(mouse_pos)
	
	sprite.flip_h = mouse_pos.x < global_position.x
	
	update_animation(input_dir)
	
	if Input.is_action_pressed("shoot") and fire_timer.is_stopped():
		shoot()

func _clamp_to_arena(pos: Vector2) -> Vector2:
	return Vector2(
		clampf(pos.x, arena_left + wall_padding, arena_right - wall_padding),
		clampf(pos.y, arena_top + wall_padding, arena_bottom - wall_padding)
	)

func update_animation(input_dir: Vector2) -> void:
	if is_hurt:
		return
	
	if input_dir.length() > 0.1 or is_dashing:
		if sprite.animation != "running":
			sprite.play("running")
	else:
		if sprite.animation != "idle":
			sprite.play("idle")

func _on_animation_finished() -> void:
	if sprite.animation == "hurt":
		is_hurt = false

func start_dash(input_dir: Vector2) -> void:
	is_dashing = true
	dash_direction = input_dir if input_dir != Vector2.ZERO else (get_global_mouse_position() - global_position).normalized()
	
	set_collision_mask_value(2, false)
	modulate.a = 0.5
	GameManager.add_trauma(0.18)
	
	dash_timer.start(dash_duration)
	dash_cooldown_timer.start(dash_cooldown)
	await dash_timer.timeout
	
	is_dashing = false
	set_collision_mask_value(2, true)
	modulate.a = 1.0

func shoot() -> void:
	if not bullet_scene:
		return
		
	fire_timer.start(GameManager.fire_rate)
	
	var aim_dir: Vector2 = (get_global_mouse_position() - global_position).normalized()
	
	for i in range(GameManager.multishot):
		var bullet = bullet_scene.instantiate()
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = muzzle.global_position
		
		var spread_rad: float = deg_to_rad(randf_range(-GameManager.spread_angle, GameManager.spread_angle)) if GameManager.multishot > 1 else 0.0
		var final_dir: Vector2 = aim_dir.rotated(spread_rad)
		bullet.direction = final_dir
		bullet.rotation = final_dir.angle()
	
	recoil_velocity -= aim_dir * GameManager.recoil_force
	GameManager.add_trauma(0.12)

func _process(_delta: float) -> void:
	if magnet_shape.shape is CircleShape2D:
		magnet_shape.shape.radius = GameManager.magnet_radius

func _on_magnet_area_entered(area: Area2D) -> void:
	if area.has_method("start_magnet"):
		area.start_magnet(self)

func check_hurtbox_damage() -> void:
	if is_dashing or not invuln_timer.is_stopped():
		return
	
	for body in hurtbox.get_overlapping_bodies():
		if body.is_in_group("enemies"):
			GameManager.damage_player(15.0)
			invuln_timer.start(0.65)
			
			is_hurt = true
			sprite.play("hurt")
			
			sprite.modulate = Color("#ff2a4b")
			var tween := create_tween()
			tween.tween_property(sprite, "modulate", Color.WHITE, 0.25)
			break
