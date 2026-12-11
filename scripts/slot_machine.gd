extends CanvasLayer

@onready var header_label: Label = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HeaderLabel
@onready var reel1: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ReelsBox/Reel1
@onready var reel2: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ReelsBox/Reel2
@onready var reel3: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ReelsBox/Reel3
@onready var desc_label: Label = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ResultDescLabel
@onready var accept_button: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/AcceptButton
@onready var reroll_button: Button = $ColorRect/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/RerollButton

var chosen_upgrade: Dictionary = {}
var is_spinning: bool = false
var rerolls_left: int = 1

func _ready() -> void:
	visible = false
	GameManager.level_up_triggered.connect(_on_level_up)
	accept_button.pressed.connect(_on_accept_pressed)
	reroll_button.pressed.connect(_on_reroll_pressed)

func _on_level_up(new_level: int) -> void:
	visible = true
	get_tree().paused = true
	rerolls_left = 1
	header_label.text = "CRANK %d REACHED! SPINNING..." % new_level
	spin_reels()

func spin_reels() -> void:
	is_spinning = true
	accept_button.disabled = true
	reroll_button.disabled = true
	desc_label.text = "Rolling the odds..."
	
	chosen_upgrade = GameManager.UPGRADES.pick_random()
	
	var spin_steps: int = 14
	for i in range(spin_steps):
		reel1.text = GameManager.UPGRADES.pick_random()["icon"]
		reel2.text = GameManager.UPGRADES.pick_random()["icon"]
		reel3.text = GameManager.UPGRADES.pick_random()["icon"]
		await get_tree().create_timer(0.055, true).timeout
	
	reel1.text = chosen_upgrade["icon"]
	await get_tree().create_timer(0.15, true).timeout
	reel2.text = chosen_upgrade["icon"]
	await get_tree().create_timer(0.15, true).timeout
	reel3.text = chosen_upgrade["icon"]
	
	header_label.text = "JACKPOT: " + chosen_upgrade["title"]
	desc_label.text = chosen_upgrade["desc"]
	is_spinning = false
	accept_button.disabled = false
	reroll_button.disabled = (rerolls_left <= 0)
	reroll_button.text = "PUSH LUCK (%d LEFT)" % rerolls_left

func _on_reroll_pressed() -> void:
	if is_spinning or rerolls_left <= 0:
		return
	rerolls_left -= 1
	spin_reels()

func _on_accept_pressed() -> void:
	if is_spinning:
		return
	GameManager.apply_upgrade(chosen_upgrade["id"])
	visible = false
	get_tree().paused = false
	GameManager.add_trauma(0.45)
