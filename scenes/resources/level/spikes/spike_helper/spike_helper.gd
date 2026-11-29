extends Area2D

@export var time_inbetween := 1.0
@export var consecutive := false
@export var spikes : Array[Node2D]
@export var wait_between_spikes : Array[float]

var _continue := true
var _busy := 0
var _player : Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")



func _on_body_entered(_body: Node2D) -> void:
	while _continue:
		if (is_instance_valid(_player) == true) and (spikes.all(func(x): return is_instance_valid(x))):	# Check so that the game doesn't crash if you die
			if not consecutive:
				for s in spikes:
					await _spike_cycle(s)
			else:
				for s in spikes:
					_spike_cycle(s)   # Runs in the background, otherwise EVERYTHING holds the consectutive spikes up
					await get_tree().create_timer(wait_between_spikes[spikes.find(s)], false).timeout
				while _busy > 0:   # Otherwise all hell breaks loose, it's actually quite funny
					await get_tree().process_frame
				
		
		


func _spike_cycle(s) -> void:
	_busy += 1
	await s.pop_out()
	await get_tree().create_timer(time_inbetween, false).timeout
	await s.subtract()
	await get_tree().create_timer(time_inbetween, false).timeout
	_busy -= 1
