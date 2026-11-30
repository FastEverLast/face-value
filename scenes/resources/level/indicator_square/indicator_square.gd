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
	_refresh(_loaded)

func _refresh(animate : bool) -> void:
	var done := false
	if not levers.is_empty():
		if all_required:
			done = _state.values().all(func(v): return v)
		else:
			done = _state.values().any(func(v): return v)
	
	if animate and pan_to_show and done != _done and not _busy:
		_done = done
		_show_with_camera(done)	# The camera shows it, and the picture changes only when it arrives
		return
	
	if done:
		sprite.frame = 1
	else:
		sprite.frame = 2
	
	if animate and done != _done:	# Little pop when the picture changes
		scale = Vector2(1.4, 1.4)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT)
	_done = done

func _set_look(done : bool) -> void:
	sprite.frame = 1 if done else 2	# 1 = tick, 2 = cross
	scale = Vector2(1.4, 1.4)	# Little pop
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT)

func _show_with_camera(done : bool) -> void:
	_busy = true
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		_set_look(done)
		_busy = false
		return
	
	GameState.reading = true	# Freeze the player while the camera travels
	await get_tree().create_timer(delay_before, false).timeout	# Let the lever visibly flip first
	
	var target : Vector2 = global_position - cam.get_parent().global_position	# Offset that centres the camera on this square
	var half : Vector2 = get_viewport_rect().size / cam.zoom * 0.5
	if absf(target.x) < half.x * 0.7 and absf(target.y) < half.y * 0.7:	# Already on screen, no pan needed
		_set_look(done)
		GameState.reading = false
		_busy = false
		return
	
	if not cam.has_meta("base_zoom"):
		cam.set_meta("base_zoom", cam.zoom)
	var base : Vector2 = cam.get_meta("base_zoom")
	var travel := clampf(target.length() / pan_speed, 0.7, 2.5)	# Longer distance = longer pan, never abrupt
	
	var go := create_tween()
	go.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)	# Slow start, slow stop: no jerk, no motion sickness
	go.tween_property(cam, "offset", target, travel)
	go.parallel().tween_property(cam, "zoom", base - Vector2.ONE * zoom_out, travel)
	await go.finished
	
	await get_tree().create_timer(0.25, false).timeout	# Let the eye settle
	_set_look(done)	# The picture changes only now, when the camera has arrived
	await get_tree().create_timer(hold_time, false).timeout
	
	var back := create_tween()
	back.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	back.tween_property(cam, "offset", Vector2.ZERO, travel)
	back.parallel().tween_property(cam, "zoom", base, travel)
	await back.finished
	
	GameState.reading = false	# Player can move again
	_busy = false
	_refresh(false)	# Make sure the picture matches the real state
