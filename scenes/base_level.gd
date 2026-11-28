extends Node2D

@export var free_retries := false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Lore.start_level(get_tree().current_scene.scene_file_path)	# Remembers where the story is, so dying replays the same lines
	$UI.visible = true
	GameState.start_level(free_retries)
