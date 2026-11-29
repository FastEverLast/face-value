extends StaticBody2D

@export var spawn_offset := Vector2(0, 20)	# Where you appear, relative to the checkpoint. Below it, so you don't spawn inside it

func activate() -> void:	# Call this from your E-press code
	GameState.save_checkpoint(get_tree().current_scene.scene_file_path, global_position + spawn_offset)
	# Change the prite so that the player has visual feedback
