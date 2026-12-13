extends CharacterBody2D

@export var xp_gem_scene: PackedScene

@export var max_hp: float = 30.0
@export var move_speed: float = 165.0
@export var attack_range: float = 95.0
@export var attack_cooldown: float = 1.4

@export var arena_left: float = -950.0
@export var arena_right: float = 950.0
@export var arena_top: float = -550.0
@export var arena_bottom: float = 500.0
@export var wall_padding: float = 32.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var hp: float
var knockback_velocity: Vector2 = Vector2.ZERO
var target: Node2D = null

var is_hurt: bool = false
var is_attacking: bool = false
var attack_timer: float = 0.0

func _ready() -> void:
	hp = max_hp
	target = get_tree().get_first_node_in_group("player")
	
	global_position = _clamp_to_arena(global_position)
	
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("running")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return

	if attack_timer > 0.0:
		attack_timer -= delta

	knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, 8.0 * delta)

	var to_target: Vector2 = target.global_position - global_position
	var dist: float = to_target.length()
	var dir: Vector2 = to_target.normalized()

	if dir.x != 0.0:
		sprite.flip_h = dir.x < 0.0

	if not is_hurt and not is_attacking and dist <= attack_range and attack_timer <= 0.0:
		start_attack()

	var current_speed: float = 0.0 if is_attacking else move_speed
	velocity = (dir * current_speed) + knockback_velocity
	move_and_slide()
	
	global_position = _clamp_to_arena(global_position)

	if not is_hurt and not is_attacking and sprite.animation != "running":
		sprite.play("running")

func _clamp_to_arena(pos: Vector2) -> Vector2:
	return Vector2(
		clampf(pos.x, arena_left + wall_padding, arena_right - wall_padding),
		clampf(pos.y, arena_top + wall_padding, arena_bottom - wall_padding)
	)

func start_attack() -> void:
	is_attacking = true
	attack_timer = attack_cooldown
	sprite.play("attack")

func take_damage(amount: float, impulse: Vector2) -> void:
	hp -= amount
	knockback_velocity += impulse
	flash_hit()

	if hp <= 0.0:
		die()
		return

	is_attacking = false
	is_hurt = true
	sprite.play("hurt")

func _on_animation_finished() -> void:
	if sprite.animation == "hurt":
		is_hurt = false
		sprite.play("running")
	elif sprite.animation == "attack":
		is_attacking = false
		sprite.play("running")

func flash_hit() -> void:
	sprite.modulate = Color(3.0, 3.0, 3.0, 1.0)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)

func die() -> void:
	spawn_death_particles()
	GameManager.trigger_hitstop(0.025)

	if xp_gem_scene:
		var gem = xp_gem_scene.instantiate()
		gem.global_position = _clamp_to_arena(global_position)
		get_tree().current_scene.call_deferred("add_child", gem)

	GameManager.add_trauma(0.18)
	queue_free()

func spawn_death_particles() -> void:
	var particles := CPUParticles2D.new()
	particles.global_position = global_position
	particles.emitting = true
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 14 + (GameManager.crank_level * 2)
	particles.lifetime = 0.35
	particles.spread = 180.0
	particles.initial_velocity_min = 120.0
	particles.initial_velocity_max = 320.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	particles.color = Color("ffffffff")
	get_tree().current_scene.add_child(particles)
	get_tree().create_timer(0.5).timeout.connect(particles.queue_free)
