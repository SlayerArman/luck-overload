extends Node

signal shake_requested(amount: float)
signal crank_level_changed(new_level: int)
signal xp_changed(current: int, required: int)
signal level_up_triggered(new_level: int)

var crank_level: int = 1:
	set(value):
		crank_level = clampi(value, 1, 11)
		crank_level_changed.emit(crank_level)

var current_xp: int = 0
var xp_to_next: int = 5

var move_speed: float = 320.0
var fire_rate: float = 0.2
var bullet_speed: float = 750.0
var bullet_size: float = 1.0
var bullet_damage: float = 10.0
var knockback_force: float = 300.0
var recoil_force: float = 80.0
var multishot: int = 1
var spread_angle: float = 6.0
var magnet_radius: float = 110.0

func add_xp(amount: int) -> void:
	current_xp += amount
	while current_xp >= xp_to_next:
		current_xp -= xp_to_next
		xp_to_next = int(xp_to_next * 1.45) + 3
		crank_level += 1
		level_up_triggered.emit(crank_level)
	xp_changed.emit(current_xp, xp_to_next)

func add_trauma(base_amount: float) -> void:
	var crank_multiplier: float = 1.0 + (crank_level - 1) * 0.25
	shake_requested.emit(base_amount * crank_multiplier)

func reset_stats() -> void:
	crank_level = 1
	current_xp = 0
	xp_to_next = 5
	move_speed = 320.0
	fire_rate = 0.2
	bullet_speed = 750.0
	bullet_size = 1.0
	bullet_damage = 10.0
	knockback_force = 300.0
	recoil_force = 80.0
	multishot = 1
	spread_angle = 6.0
	magnet_radius = 110.0
