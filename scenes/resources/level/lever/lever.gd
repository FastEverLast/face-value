extends Area2D

signal activated
signal deactivated
@onready var animation := $AnimatedSprite2D

@export var default_state := false

var _player_inside := false
var _current_state := false

signal tutorial_show
signal tutorial_hide

func _ready() -> void:	# Make sure the lever has the correct sprite
	if default_state:
		animation.play("on")
		await animation.animation_finished
		_current_state = true
	elif default_state == false:
		animation.play("off")
		await animation.animation_finished
		_current_state = false


func _on_body_entered(_body):
	_player_inside = true
	tutorial_show.emit()

func _on_body_exited(_body):
	_player_inside = false
	tutorial_hide.emit()
	
func _unhandled_input(event: InputEvent) -> void:
	if not _player_inside:
		return
	if not event.is_action_pressed("interact"):
		return
	
	
	get_viewport().set_input_as_handled()
	
	
	if _current_state == false:
		activated.emit()
		animation.play("on")
		await animation.animation_finished
		_current_state = true
	elif _current_state:
		deactivated.emit()
		animation.play("off")
		await animation.animation_finished
		_current_state = false
		
