extends Node2D

@export var free_retries := false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Lore.start_level(get_tree().current_scene.scene_file_path)	# Remembers where the story is, so dying replays the same lines
	$UI.visible = true
	GameState.start_level(free_retries)
	
	if GameState.spawn_at_checkpoint:
		GameState.spawn_at_checkpoint = false
		var player : Node2D = get_tree().get_first_node_in_group("player")
		if player != null and GameState.checkpoint_has_position and get_tree().current_scene.scene_file_path == GameState.checkpoint_level:
			player.global_position = GameState.checkpoint_position	#Move him to the checkpoint
			var cam : Camera2D = player.get_node_or_null("Camera2D")
			if cam != null:
				cam.reset_smoothing()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED \
			and not get_tree().paused and not GameState.wheel_open:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
