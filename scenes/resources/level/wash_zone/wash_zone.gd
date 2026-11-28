extends Area2D

@onready var animation := $AnimatedSprite2D

var _inside := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	GameState.form_changed.connect(_on_form_changed)
	add_to_group("default")
	add_to_group("activated")
	
func _on_body_entered(body):
	if not body.is_in_group("player"):
		return
	_inside = true
	_strip.call_deferred()
	get_tree().call_group("activated", "activated_func")
	
func activated_func() -> void:
	animation.animation = "activated"

func _on_body_exited(body):
	if not body.is_in_group("player"):
		return
	_inside = false
	get_tree().call_group("default", "default_func")
	
func default_func() -> void:
	animation.animation = "default"

func _on_form_changed(_form):
	if _inside:
		_strip.call_deferred()

func _strip():
	if GameState.current_form != GameState.Form.BASE:
		GameState.shift_to(GameState.Form.BASE)
		if not Lore.washed_once:	# Only the first time
			Lore.washed_once = true
			Lore.flash_text("The floor remembers whose face this is.")
