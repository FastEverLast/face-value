extends CharacterBody2D
class_name Statue

var _player : Node2D = null
var _pushing := false
var _ghost := false		# True while the player is still overlapping the new statue and can walk through it
var _move_time := 0.0
var _home := Vector2.ZERO

@onready var push_sound : AudioStreamPlayer = $PushSound

# Constants are better
const _push_speed := 60.0	# Higher number = lighter, Lower number = heavier 
const _loop_end := 1.0
const _loop_start := 0.35

func _ready() -> void:
	_home = global_position
	add_to_group("statue")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING 	# Fixes issues so godot doesn't treat up and down differently from left and right
														# i.e. the makes the statue have a constant speed in all directions
	_player = get_tree().get_first_node_in_group("player")
	velocity = Vector2(0,0)		# Start standing still
	
	if _player != null:
		_player.add_collision_exception_with(self)
		add_collision_exception_with(_player)
		_ghost = true


func _physics_process(_delta: float) -> void:
	if _ghost and _player.global_position.distance_to(global_position) > 14.0:	# The player has stepped clear of the statue
		_player.remove_collision_exception_with(self)
		remove_collision_exception_with(_player)
		_ghost = false
		
	var target_velocity : Vector2 = Vector2.ZERO
	var input_dir : Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")	# The keys the player holds, not his real velocity (that drops to zero when he is blocked)
	
	if _pushing and input_dir != Vector2.ZERO and GameState.reading == false and GameState.wheel_open == false: # No movement if changing form or reading
		var to_statue : Vector2 = _player.global_position.direction_to(global_position)	# Arrow of length 1 from player to statue
		var best := Vector2.ZERO	# The straight direction we will push in
		var best_dot := 0.5	# A held key must point at the statue at least this much (0.5 is about 60 degrees)
		for dir in [Vector2(signf(input_dir.x), 0.0), Vector2(0.0, signf(input_dir.y))]:	# The horizontal and the vertical key that are held
			if dir != Vector2.ZERO and dir.dot(to_statue) > best_dot:	# The key that points at the statue best wins
				best = dir
				best_dot = dir.dot(to_statue)
		target_velocity = best * _push_speed	# Always straight, never diagonal
	
	velocity = target_velocity
	move_and_slide()
	
	var moving := get_real_velocity().length() > 20.0
	if moving:
		_move_time += _delta
	else:
		_move_time = 0.0
	if _move_time > 0.1 and not push_sound.playing:
		push_sound.play()
	elif not moving and push_sound.playing:
		push_sound.stop()
	if push_sound.playing and push_sound.get_playback_position() > _loop_end:
		push_sound.play(_loop_start)


func _on_detection_body_entered(body: Node2D) -> void:
	if body == _player:
		_pushing = true


func _on_detection_body_exited(body: Node2D) -> void:
	if body == _player:
		_pushing = false

func is_on_plate() -> bool:
	for plate in get_tree().get_nodes_in_group("floor_button"):
		if plate.holds(self):
			return true
	return false

func reset_to_home() -> void:
	global_position = _home
	velocity = Vector2.ZERO
	_move_time = 0.0
	if push_sound.playing:
		push_sound.stop()
	if _player != null and _player.global_position.distance_to(_home) < 14.0:
		_player.add_collision_exception_with(self)
		add_collision_exception_with(_player)
		_ghost = true
	var sprite := get_node_or_null("Sprite2D")
	if sprite != null:
		sprite.modulate = Color(3.0, 3.0, 3.0)	# Bright flash so you see it happen
		create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.3)
