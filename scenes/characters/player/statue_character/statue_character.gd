extends CharacterBody2D
class_name Statue

var _player : Node2D = null
var _pushing := false
var _ghost := false		# True while the player is still overlapping the new statue and can walk through it
var _move_time := 0.0

@onready var push_sound : AudioStreamPlayer = $PushSound

# Constants are better
const _push_speed := 60.0	# Higher number = lighter, Lower number = heavier 

func _ready() -> void:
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
		var move_dir : Vector2 = input_dir.normalized()	# Direction the player wants to walk in, length 1
		
		if move_dir.dot(to_statue) > 0.7:	# The dot product is 1 if both arrows point the same way, 0 if sideways, -1 if opposite. Above 0.7 means the player is walking towards the statue
			target_velocity = move_dir * _push_speed	# Push in the way the player is walking
	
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


func _on_detection_body_entered(body: Node2D) -> void:
	if body == _player:
		_pushing = true


func _on_detection_body_exited(body: Node2D) -> void:
	if body == _player:
		_pushing = false
