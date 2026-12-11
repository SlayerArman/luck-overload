extends CharacterBody2D

@export var xp_gem_scene: PackedScene

@export var max_hp: float = 30.0
@export var move_speed: float = 165.0

@onready var sprite: Sprite2D = $Sprite2D

var hp: float
var knockback_velocity: Vector2 = Vector2.ZERO
var target: Node2D = null

func _ready() -> void:
	hp = max_hp
	target = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	
	knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, 8.0 * delta)
	
	var dir: Vector2 = (target.global_position - global_position).normalized()
	velocity = (dir * move_speed) + knockback_velocity
	move_and_slide()

func take_damage(amount: float, impulse: Vector2) -> void:
	hp -= amount
	knockback_velocity += impulse
	flash_hit()
	
	if hp <= 0.0:
		die()

func flash_hit() -> void:
	sprite.modulate = Color(3.0, 3.0, 3.0, 1.0)
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color("#ff3b5c"), 0.1)

func die() -> void:
	if xp_gem_scene:
		var gem = xp_gem_scene.instantiate()
		gem.global_position = global_position
		get_tree().current_scene.call_deferred("add_child", gem)
	
	GameManager.add_trauma(0.15)
	queue_free()
