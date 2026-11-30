extends Area2D

signal activated

@onready var sprite : AnimatedSprite2D = $Sprite2D
@onready var activate_sound : AudioStreamPlayer = $ActivateSound

var _player_inside := false
var _used := false

signal tutorial_show
signal tutorial_hide

func _ready() -> void:
	sprite.frame = 1

func _on_body_entered(_body):
	_player_inside = true
	if not _used:
		tutorial_show.emit()
	
func _on_body_exited(_body):
	_player_inside = false
	tutorial_hide.emit()
	
func _unhandled_input(event: InputEvent) -> void:
	if _used or not _player_inside:
		return
	if not event.is_action_pressed("interact"):
		return
	var box = get_tree().get_first_node_in_group("textbox")
	if box != null and box.is_open():
		return
	if GameState.current_form != GameState.Form.GUARD:
		if box != null:
			box.show_text("The panel wants a guard's badge.")
		get_viewport().set_input_as_handled()
		return
	
	_used = true
	tutorial_hide.emit()
	sprite.frame = 0
	activate_sound.volume_db = 5.0
	activate_sound.stream = load("res://assets/audio/sfx/game/guard_panel.wav")
	activate_sound.play()
	activated.emit()


func _on_guard_panel_helper_body_entered(_body: Node2D) -> void:
	_used = false
	sprite.frame = 1
	activate_sound.volume_db = 6.4
	activate_sound.stream = load("res://assets/audio/sfx/game/lever.wav") 	# Yeah yeah IK IK
	activate_sound.play()
