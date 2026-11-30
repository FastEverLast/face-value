extends Area2D

@export var levers : Array[Area2D]
@export var cross_texture : Texture2D
@export var tick_texture : Texture2D
@export var all_required := true
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _state := {}
var _done := false

func _ready() -> void:
	for lever in levers:
		_state[lever] = lever.default_state	# Starting state of this lever
		lever.activated.connect(_on_changed.bind(lever, true))
		lever.deactivated.connect(_on_changed.bind(lever, false))
	_refresh(false)	# Set the first picture without the pop effect
	
func _on_changed(lever : Area2D, on : bool) -> void:
	_state[lever] = on
	_refresh(true)

func _refresh(animate : bool) -> void:
	var done := false
	if not levers.is_empty():
		if all_required:
			done = _state.values().all(func(v): return v)
		else:
			done = _state.values().any(func(v): return v)
		
	if done:
		sprite.frame = 1
	else:
		sprite.frame = 2
	
	if animate and done != _done:	# Little pop when the picture changes
		scale = Vector2(1.4, 1.4)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT)
	_done = done
