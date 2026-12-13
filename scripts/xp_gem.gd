extends Area2D

@export var xp_value: int = 1
@export var glow_color: Color = Color(2.2, 1.75, 0.45, 1.0) # Values > 1.0 trigger WorldEnvironment HDR glow

@onready var sprite: Sprite2D = $Sprite2D

var magnet_target: Node2D = null
var pull_speed: float = 480.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	var pop_offset := Vector2.RIGHT.rotated(randf() * TAU) * randf_range(12.0, 28.0)
	var pop_tween := create_tween()
	pop_tween.tween_property(self, "global_position", global_position + pop_offset, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	if is_instance_valid(sprite):
		sprite.modulate = glow_color
		var glow_tween := create_tween().set_loops()
		glow_tween.tween_property(sprite, "modulate", glow_color * 1.35, 0.45).set_trans(Tween.TRANS_SINE)
		glow_tween.tween_property(sprite, "modulate", glow_color * 0.9, 0.45).set_trans(Tween.TRANS_SINE)
	
	_create_glow_halo()

func _create_glow_halo() -> void:
	var halo := Sprite2D.new()
	halo.z_index = -1
	
	var grad_tex := GradientTexture2D.new()
	grad_tex.width = 48
	grad_tex.height = 48
	grad_tex.fill = GradientTexture2D.FILL_RADIAL
	grad_tex.fill_from = Vector2(0.5, 0.5)
	grad_tex.fill_to = Vector2(0.5, 0.0)
	
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.0)])
	grad_tex.gradient = grad
	halo.texture = grad_tex
	
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = add_mat
	
	halo.modulate = Color(minf(glow_color.r, 1.0), minf(glow_color.g, 1.0), minf(glow_color.b, 1.0), 0.7)
	add_child(halo)
	
	var pulse := create_tween().set_loops()
	pulse.tween_property(halo, "scale", Vector2(1.25, 1.25), 0.45).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(halo, "scale", Vector2(0.95, 0.95), 0.45).set_trans(Tween.TRANS_SINE)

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
