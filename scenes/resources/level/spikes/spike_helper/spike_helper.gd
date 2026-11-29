extends Area2D

@export var time_inbetween := 1.0
@export var consecutive := false
@export var spikes : Array[Node2D]
@export var wait_between_spikes : Array[float]

var _continue := true
var _busy := 0
var _running := false
var _player : Node2D

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or _running:
		return
	_running = true
	
	while _continue and is_inside_tree():
		if is_instance_valid(_player) and (spikes.all(func(x): return is_instance_valid(x))):	# Check so that the game doesn't crash if you die
			if not consecutive:
				for s in spikes:
					await _spike_cycle(s)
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
