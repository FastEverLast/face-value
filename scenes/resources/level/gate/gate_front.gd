extends StaticBody2D

var _is_open := false
var _pressed := 0
@onready var sfx := $AudioStreamPlayer
@export var required := 1
@export var stay_open := false
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var animation := $AnimatedSprite2D

func _ready() -> void:
	animation.animation = "open"
	animation.frame = 0


func _open() -> void:
	if _is_open:
		return
		
	_is_open = true
	await get_tree().create_timer(0.4, false).timeout
	shape.set_deferred("disabled", true)
		
	sfx.stream = load("res://assets/audio/sfx/game/gate_opening.wav")
	sfx.play()	
	animation.play("open")
	await animation.animation_finished
	


func _close() -> void:
	if _is_open == false:
		return
	
	_is_open = false
	await get_tree().create_timer(0.4, false).timeout
	shape.set_deferred("disabled", false)
		
	sfx.stream = load("res://assets/audio/sfx/game/gate_closing.wav")
	sfx.play()	
	animation.play("close")
	await animation.animation_finished
	
	
	

func _on_floor_button_activated() -> void:
	_pressed += 1
	if _pressed >= required:
		_open()

func _on_floor_button_released() -> void:
	_pressed -= 1
	if _pressed < required and not stay_open:
		_close()


func _on_guard_panel_helper_body_entered(_body: Node2D) -> void:
	_close()
