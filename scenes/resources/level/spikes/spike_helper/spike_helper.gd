extends Area2D

@export var time_inbetween := 1.0
@export var consecutive := false
@export var spikes : Array[Node2D]
@export var wait_between_spikes : Array[float]
@export var stay_active := false
@export var anim_speed := 1.0
@export var lever : Area2D
@export var start_lowered := false
@export var lever_only := false
@export var wait_before_start := 0.0

var _continue := true
var _busy := 0
var _running := false
var _player : Node2D

func _key() -> String:
	return get_tree().current_scene.scene_file_path + "#" + str(name)

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	
	if stay_active and GameState.active_spikes.has(_key()):
		_on_body_entered.call_deferred(_player)
	
	if start_lowered:
		_lower_all.call_deferred()

func _on_body_entered(body: Node2D) -> void:
	if lever_only:
		return
	if _running:
		return
	if not (body.is_in_group("player") or body.is_in_group("enemy")):
		return
	
	run_spikes()
	
func run_spikes():
	_running = true
	
	if stay_active and not GameState.active_spikes.has(_key()):
		GameState.active_spikes.append(_key())
		
	await get_tree().create_timer(wait_before_start, false).timeout
	
	while _continue and is_inside_tree():
		if is_instance_valid(_player) and (spikes.all(func(x): return is_instance_valid(x))):	# Check so that the game doesn't crash if you die
			if not consecutive:
				for s in spikes:
					_spike_cycle(s)
				while _busy > 0:
					if not is_inside_tree():
						return
					await get_tree().process_frame
			else:
				for s in spikes:
					_spike_cycle(s)   # Runs in the background, otherwise EVERYTHING holds the consectutive spikes up
					await get_tree().create_timer(wait_between_spikes[spikes.find(s)], false).timeout
					if not is_inside_tree():
						return
				while _busy > 0:   # Otherwise all hell breaks loose, it's actually quite funny
					if not is_inside_tree():
						return
					await get_tree().process_frame
			if not is_inside_tree():
				return
			await get_tree().process_frame
		else:
			break
	_running = false
	

func _spike_cycle(s) -> void:
	_busy += 1
	if is_instance_valid(s):
		s.animation.speed_scale = anim_speed
	
	if is_instance_valid(s):
		await s.pop_out()
	
	if not is_inside_tree(): # Scene was left while waiting
		return
	await get_tree().create_timer(time_inbetween, false).timeout
	
	if not is_inside_tree() or not is_instance_valid(s):
		return
		
	await s.subtract()
	if not is_inside_tree():
		return
	await get_tree().create_timer(time_inbetween, false).timeout
	_busy -= 1


func _on_lever_activated() -> void:
	_continue = true
	if _running:
		return
	run_spikes()


func _on_lever_deactivated() -> void:
	_continue = false

func _lower_all() -> void:
	for s in spikes:
		if is_instance_valid(s):
			s.lower_now()
