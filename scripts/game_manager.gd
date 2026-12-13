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

const ARENA_LEFT: float = -950.0
const ARENA_RIGHT: float = 950.0
const ARENA_TOP: float = -550.0
const ARENA_BOTTOM: float = 500.0
const ARENA_RECT := Rect2(ARENA_LEFT, ARENA_TOP, ARENA_RIGHT - ARENA_LEFT, ARENA_BOTTOM - ARENA_TOP)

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
		heal_player(50.0)
		level_up_triggered.emit(crank_level)
	xp_changed.emit(current_xp, xp_to_next)

func add_trauma(base_amount: float) -> void:
	var crank_multiplier: float = 1.0 + (crank_level - 1) * 0.25
	shake_requested.emit(base_amount * crank_multiplier)

signal health_changed(current_hp: float, max_hp: float)
signal player_died

var max_hp: float = 100.0
var current_hp: float = 100.0:
	set(value):
		current_hp = clampf(value, 0.0, max_hp)
		health_changed.emit(current_hp, max_hp)
		if current_hp <= 0.0:
			player_died.emit()

func heal_player(amount: float) -> void:
	current_hp += amount

func damage_player(amount: float) -> void:
	current_hp -= amount
	add_trauma(0.4)

func trigger_hitstop(duration: float = 0.03) -> void:
	if crank_level < 4:
		return
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func reset_stats() -> void:
	max_hp = 100.0
	current_hp = 100.0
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

const UPGRADES: Array[Dictionary] = [
	{
		"id": "mega_bullets",
		"icon": "BIG",
		"title": "CANNONBALLS [11]",
		"desc": "Bullet Size +120% & Damage +80%"
	},
	{
		"id": "minigun",
		"icon": "FAST",
		"title": "TRIGGER MELTDOWN [11]",
		"desc": "Fire Rate x2.2 & Recoil +75%"
	},
	{
		"id": "shotgun_chaos",
		"icon": "MULTI",
		"title": "BARREL EXPLOSION [11]",
		"desc": "+3 Extra Bullets & Wider Spread"
	},
	{
		"id": "railgun_knockback",
		"icon": "YEET",
		"title": "GRAVITY HAMMER [11]",
		"desc": "Knockback +250% & Bullet Speed +40%"
	},
	{
		"id": "black_hole_magnet",
		"icon": "PULL",
		"title": "BLACK HOLE POCKETS [11]",
		"desc": "Magnet Radius +180% & Move Speed +25%"
	},
	{
		"id": "jetpack_recoil",
		"icon": "ZOOM",
		"title": "JETPACK RECOIL [11]",
		"desc": "Recoil +300% & Fire Rate +50%"
	}
]

func apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"mega_bullets":
			bullet_size *= 1.8
			bullet_damage *= 1.8
		"minigun":
			fire_rate = maxf(fire_rate * 0.45, 0.03)
			recoil_force *= 1.75
		"shotgun_chaos":
			multishot += 3
			spread_angle = minf(spread_angle + 8.0, 45.0)
		"railgun_knockback":
			knockback_force *= 2.5
			bullet_speed *= 1.4
		"black_hole_magnet":
			magnet_radius *= 2.2
			move_speed *= 1.25
		"jetpack_recoil":
			recoil_force *= 3.0
			fire_rate = maxf(fire_rate * 0.65, 0.03)
