extends CanvasLayer

@onready var crank_label: Label = $MarginContainer/VBoxContainer/HBoxContainer/CrankLabel
@onready var xp_bar: Range = $MarginContainer/VBoxContainer/XpBar

func _ready() -> void:
	GameManager.xp_changed.connect(_on_xp_changed)
	GameManager.crank_level_changed.connect(_on_crank_level_changed)
	_on_xp_changed(GameManager.current_xp, GameManager.xp_to_next)
	_on_crank_level_changed(GameManager.crank_level)

func _on_xp_changed(current: int, required: int) -> void:
	xp_bar.max_value = required
	xp_bar.value = current

func _on_crank_level_changed(new_level: int) -> void:
	if new_level >= 11:
		crank_label.text = "CRANK LEVEL: 11 [OVERLOAD!!]"
		crank_label.modulate = Color("#ff3b5c")
	else:
		crank_label.text = "CRANK LEVEL: %d / 11" % new_level
		var t: float = float(new_level - 1) / 10.0
		crank_label.modulate = Color.WHITE.lerp(Color("#ffaa00"), t)
