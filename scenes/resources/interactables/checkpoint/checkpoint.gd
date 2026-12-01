extends StaticBody2D

@export var spawn_offset := Vector2(0, 20)	# Where you appear, relative to the checkpoint. Below it, so you don't spawn inside it
@export var entrance_stairs : ExitLevel

signal tutorial_show
signal tutorial_hide

var _player_inside := false

func activate() -> void:
	Lore.flash_text("Checkpoint saved.")
	var respawn_pos := global_position + spawn_offset  # Fallback if no staircase is assigned
	if entrance_stairs != null:
		respawn_pos = entrance_stairs.get_spawn_position()
	else:
		push_warning("Checkpoint has no entrance_stairs assigned!")
	GameState.save_checkpoint(get_tree().current_scene.scene_file_path, respawn_pos)

func _on_interact_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = true
	tutorial_show.emit()

func _on_interact_area_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_inside = false
	tutorial_hide.emit()

func _unhandled_input(event: InputEvent) -> void:
	if not _player_inside or GameState.reading or GameState.wheel_open:	# Not while a cutscene or the wheel is active
		return
	if not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	activate()
