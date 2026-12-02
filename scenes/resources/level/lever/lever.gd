extends Area2D

signal activated
signal deactivated
signal tutorial_show
signal tutorial_hide
signal trap_activated

@onready var animation := $AnimatedSprite2D
@onready var sfx := $AudioStreamPlayer2D

@export var default_state := false
@export var remember := false
@export var wrong_lever := false
@export var reset_lever := false

var _player_inside := false
var _current_state := false

func _ready() -> void:	# Make sure the lever has the correct sprite
	if remember and GameState.flicked_levers.has(_key()):	# This lever was flicked before we died
		default_state = true
		_current_state = true
		activated.emit.call_deferred()	# Tells gates and indicators once everything is loaded
	
	if default_state:
		animation.play("on")
		await animation.animation_finished
		_current_state = true
	elif default_state == false:
		animation.play("off")
		await animation.animation_finished
		_current_state = false

func _key() -> String:
	return get_tree().current_scene.scene_file_path + "#" + str(name)

func _remember(on : bool) -> void:
	if not remember or wrong_lever or reset_lever:	# Trap and reset levers must not be restored as "on"
		return
	if on and not GameState.flicked_levers.has(_key()):
		GameState.flicked_levers.append(_key())
	elif not on:
		GameState.flicked_levers.erase(_key())

func _reset_statues() -> void:
	if not reset_lever:
		return
	for statue in get_tree().get_nodes_in_group("statue"):
		if not statue.is_on_plate():	# Statues on a plate stay where they are
			statue.reset_to_home()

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
		_remember(true)
		_reset_statues()
		animation.play("on")
		await animation.animation_finished
		sfx.play()
		_current_state = true
		if wrong_lever:
			trap_activated.emit()
	elif _current_state:
		deactivated.emit()
		_remember(false)
		_reset_statues()
		animation.play("off")
		await animation.animation_finished
		sfx.play()
		_current_state = false
		
