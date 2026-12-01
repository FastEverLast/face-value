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
@export var wrong_pan_speed := 600.0
@export var fast_travel_target : Node2D
@export var arrival_pause := 0.6	# How long you see the player waiting before you get control

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sfx := $AudioStreamPlayer

signal attack

var _state := {}
var _done := false
var _loaded := false	# False during the first frames, so levers restored after dying do not trigger a pan
var _busy := false		# True while the pan is running
var _remembered := false

func _ready() -> void:
	print("TICK READY ", name, " key=", _key(), " saved=", GameState.ticked_squares)	# Debug
	for lever in levers:
		_state[lever] = lever.default_state	# Starting state of this lever
		lever.activated.connect(_on_changed.bind(lever, true))
		lever.deactivated.connect(_on_changed.bind(lever, false))
	_remembered = GameState.ticked_squares.has(_key())
	_refresh(false)	# Set the first picture without the pop effect
	
	await get_tree().process_frame
	await get_tree().process_frame
	_loaded = true
	
func _on_changed(lever : Area2D, on : bool) -> void:
	_state[lever] = on
	_refresh(_loaded)
	
func _on_lever_trap_activated() -> void:
	_refresh(_loaded, true)
	
	if not is_inside_tree():	
		return
	
	await get_tree().create_timer(6.7).timeout
	
	if not is_inside_tree():	
		return
	
	attack.emit()

func _refresh(animate : bool, wrong := false) -> void:
	var done := false
	if wrong == false:
		if not levers.is_empty():
			if all_required:
				done = _state.values().all(func(v): return v)
			else:
				done = _state.values().any(func(v): return v)
				
<<<<<<< HEAD
	if _remembered and not wrong:
		done = true	# A saved tick stays green, whatever the levers say
	if done:
		_save()
=======
	
>>>>>>> 556a0fd10e94f725d5de91cf0aee1e11c2188b55
	
	if animate and pan_to_show and (wrong or done != _done) and not _busy:
		_done = done
		_show_with_camera(done, wrong)
		return
		
	if done:
		sprite.frame = 1
	else:
		sprite.frame = 2
	
	if animate and (wrong or done != _done):	# Little pop when the picture changes
		scale = Vector2(1.4, 1.4)
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT)
	_done = done
	

func _set_look(done : bool) -> void:
	if done:
		_save()
	sprite.frame = 1 if done else 2	# 1 = tick, 2 = cross
	scale = Vector2(1.4, 1.4)	# Little pop
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT)

func _show_with_camera(done : bool, wrong := false) -> void:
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
	if absf(target.x) < half.x * 0.7 and absf(target.y) < half.y * 0.7 and fast_travel_target == null:	# Already on screen, no pan needed (but fast travel still runs)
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
	
	if wrong == false:
		sfx.stream = load("res://assets/audio/sfx/game/tense.wav")
		sfx.play()
		await get_tree().create_timer(1.69).timeout
		_set_look(done)	# The picture changes only now, when the camera has arrived, in line with the sfx
		await get_tree().create_timer(hold_time, false).timeout
	elif wrong:
		sfx.stream = load("res://assets/audio/sfx/game/tense_wrong.wav")
		sfx.play()
		await get_tree().create_timer(1.69).timeout
		_set_look(done)	# The picture changes only now, when the camera has arrived, in line with the sfx
		await get_tree().create_timer(hold_time, false).timeout
	
	var travel_back := travel
	if wrong:
		travel_back = clampf(target.length() / wrong_pan_speed, 0.4, 1.2)
		var back := create_tween()
		back.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		back.tween_property(cam, "offset", Vector2.ZERO, travel_back)
		back.parallel().tween_property(cam, "zoom", base, travel_back)
		await back.finished
	
	else:
		if fast_travel_target != null and done:
			var player: Node2D = cam.get_parent()
			var jump : Vector2 = player.global_position - fast_travel_target.global_position
			player.global_position = fast_travel_target.global_position
			cam.offset += jump
			cam.reset_smoothing()
			travel = clampf(cam.offset.length() / pan_speed, 0.7, 2.5)
		
		var back := create_tween()
		back.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		back.tween_property(cam, "offset", Vector2.ZERO, travel)
		back.parallel().tween_property(cam, "zoom", base, travel)
		await back.finished
		
		if fast_travel_target != null and done:
			await get_tree().create_timer(arrival_pause, false).timeout
	
	GameState.reading = false	# Player can move again
	_busy = false
	_refresh(false)	# Make sure the picture matches the real state

func _key() -> String:
	return str(owner.scene_file_path if owner else "") + "#" + str(name)	# Level file plus box name

func _save() -> void:
	print("TICK SAVE ", name, " key=", _key())
	_remembered = true
	if not GameState.ticked_squares.has(_key()):
		GameState.ticked_squares.append(_key())
