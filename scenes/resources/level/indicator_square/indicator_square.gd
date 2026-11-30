extends Area2D

@export var levers : Array[Area2D]
@export var cross_texture : Texture2D
@export var tick_texture : Texture2D
@export var all_required := true
@export var pan_to_show := true	# Turn off for a square that should just change without a pan
@export var pan_speed := 220.0
@export var zoom_out := 0.15
@export var delay_before := 0.6	# Time to watch the lever flip before the camera leaves
@export var hold_time := 1.2	# How long the camera stays on the square after it changes
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _state := {}
var _done := false
var _loaded := false	# False during the first frames, so levers restored after dying do not trigger a pan
var _busy := false		# True while the pan is running

func _ready() -> void:
	for lever in levers:
		_state[lever] = lever.default_state	# Starting state of this lever
		lever.activated.connect(_on_changed.bind(lever, true))
		lever.deactivated.connect(_on_changed.bind(lever, false))
	_refresh(false)	# Set the first picture without the pop effect
	
	await get_tree().process_frame
	await get_tree().process_frame
	_loaded = true
	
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
