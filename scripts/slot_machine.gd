extends CanvasLayer

@onready var panel: PanelContainer = $ColorRect/CenterContainer/PanelContainer
@onready var header_label: Label = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HeaderLabel
@onready var reel1: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ReelsBox/Reel1
@onready var reel2: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ReelsBox/Reel2
@onready var reel3: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ReelsBox/Reel3
@onready var desc_label: Label = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ResultDescLabel
@onready var accept_button: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/AcceptButton
@onready var reroll_button: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/RerollButton

@onready var reels: Array[Button] = [reel1, reel2, reel3]

const COLOR_GOLD := Color("#ffd541")
const COLOR_CRIMSON := Color("#ff2a4b")
const COLOR_NEON_GREEN := Color("#38ff8b")
const COLOR_DIM := Color(0.75, 0.75, 0.8, 1.0)

var chosen_upgrade: Dictionary = {}
var previous_upgrade_id: String = ""
var is_spinning: bool = false
var rerolls_left: int = 1
var pending_levels: Array[int] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	GameManager.level_up_triggered.connect(_on_level_up)
	accept_button.pressed.connect(_on_accept_pressed)
	reroll_button.pressed.connect(_on_reroll_pressed)
	
	for reel in reels:
		reel.focus_mode = Control.FOCUS_NONE
		reel.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _unhandled_input(event: InputEvent) -> void:
	if not visible or is_spinning:
		return
	
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_on_accept_pressed()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		if rerolls_left > 0:
			get_viewport().set_input_as_handled()
			_on_reroll_pressed()

func _on_level_up(new_level: int) -> void:
	pending_levels.append(new_level)
	if not visible:
		_start_next_level_up()

func _start_next_level_up() -> void:
	if pending_levels.is_empty():
		visible = false
		get_tree().paused = false
		return
	
	var current_lvl: int = pending_levels.pop_front()
	visible = true
	get_tree().paused = true
	rerolls_left = 1
	previous_upgrade_id = ""
	
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.82, 0.82)
	panel.modulate.a = 0.0
	var enter_tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	enter_tween.tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	enter_tween.tween_property(panel, "modulate:a", 1.0, 0.15)
	
	header_label.modulate = COLOR_GOLD
	header_label.text = "CRANK %d/11 — +50 HP & SPINNING!" % current_lvl
	spin_reels()

func spin_reels() -> void:
	is_spinning = true
	accept_button.disabled = true
	reroll_button.disabled = true
	accept_button.text = "SPINNING..."
	reroll_button.text = "PUSH LUCK (%d)" % rerolls_left
	
	header_label.modulate = COLOR_GOLD
	desc_label.modulate = COLOR_DIM
	desc_label.text = "Rolling the house odds..."
	
	var pool: Array[Dictionary] = GameManager.UPGRADES.filter(
		func(u: Dictionary) -> bool: return u["id"] != previous_upgrade_id
	)
	if pool.is_empty():
		pool = GameManager.UPGRADES
	chosen_upgrade = pool.pick_random()
	previous_upgrade_id = chosen_upgrade["id"]
	
	for reel in reels:
		reel.modulate = Color.WHITE
	
	var lock_steps: Array[int] = [10, 15, 20]
	var total_steps: int = lock_steps[2]
	
	for step in range(1, total_steps + 1):
		for r_idx in range(3):
			if step < lock_steps[r_idx]:
				var next_icon: String = _pick_different_icon(reels[r_idx].text)
				reels[r_idx].text = next_icon
			elif step == lock_steps[r_idx]:
				reels[r_idx].text = chosen_upgrade["icon"]
				_punch_reel(reels[r_idx], r_idx == 2)
		
		var progress: float = float(step) / float(total_steps)
		var step_delay: float = lerpf(0.04, 0.11, progress * progress)
		await get_tree().create_timer(step_delay, true, false, true).timeout
	
	# Jackpot reveal!
	header_label.modulate = COLOR_NEON_GREEN
	header_label.text = "JACKPOT: " + chosen_upgrade["title"]
	desc_label.modulate = Color.WHITE
	desc_label.text = chosen_upgrade["desc"]
	
	_celebrate_jackpot()
	
	is_spinning = false
	accept_button.disabled = false
	accept_button.text = "CASH IN [SPACE]"
	accept_button.grab_focus()
	
	reroll_button.disabled = (rerolls_left <= 0)
	reroll_button.text = "PUSH LUCK (%d) [R]" % rerolls_left if rerolls_left > 0 else "NO REROLLS"

func _pick_different_icon(current_icon: String) -> String:
	if GameManager.UPGRADES.size() <= 1:
		return current_icon
	var candidate: String = GameManager.UPGRADES.pick_random()["icon"]
	while candidate == current_icon:
		candidate = GameManager.UPGRADES.pick_random()["icon"]
	return candidate

func _punch_reel(reel: Button, is_final_reel: bool) -> void:
	reel.pivot_offset = reel.size * 0.5
	reel.scale = Vector2(1.32, 1.32) if is_final_reel else Vector2(1.2, 1.2)
	reel.modulate = COLOR_GOLD
	
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	tween.tween_property(reel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(reel, "modulate", Color.WHITE, 0.22)

func _celebrate_jackpot() -> void:
	for i in range(reels.size()):
		var reel: Button = reels[i]
		reel.pivot_offset = reel.size * 0.5
		var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_interval(i * 0.05)
		tween.tween_property(reel, "modulate", COLOR_NEON_GREEN, 0.1)
		tween.parallel().tween_property(reel, "scale", Vector2(1.15, 1.15), 0.1)
		tween.tween_property(reel, "modulate", COLOR_GOLD, 0.18)
		tween.parallel().tween_property(reel, "scale", Vector2.ONE, 0.18)

func _on_reroll_pressed() -> void:
	if is_spinning or rerolls_left <= 0:
		return
	rerolls_left -= 1
	header_label.modulate = COLOR_CRIMSON
	header_label.text = "DOUBLE OR NOTHING..."
	spin_reels()

func _on_accept_pressed() -> void:
	if is_spinning:
		return
	GameManager.apply_upgrade(chosen_upgrade["id"])
	GameManager.add_trauma(0.45)
	_start_next_level_up()
