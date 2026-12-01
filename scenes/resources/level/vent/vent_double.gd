extends StaticBody2D

@onready var top_half: Sprite2D = $TopHalf
@onready var bottom_half: Sprite2D = $BottomHalf
@onready var wall_left: Sprite2D = get_node_or_null("WallLeft") 	# Only if they exist
@onready var wall_right: Sprite2D = get_node_or_null("WallRight")

signal wall_walked


# Raises or lowers the vent's front layers together, apart becomes a nightmare
func _set_front(front: bool) -> void:
	top_half.z_index = 1 if front else 0
	var wall_z := 1 if front else -1		
	if wall_left != null:
		wall_left.z_index = wall_z
	if wall_right != null:
		wall_right.z_index = wall_z


func _on_zone_body_entered(body):
	if body.is_in_group("player"):
		GameState.shift_lock += 1
		if GameState.current_form == GameState.Form.CAT:
			_set_front(true)
			if body.has_node("CatForm"):
				body.get_node("CatForm").z_index = -1
	elif body.is_in_group("hound"):
		body.modulate.a = 0.35
		_set_front(true)
		if body.has_node("Sprite2D"):
			body.get_node("Sprite2D").z_index = -1


func _on_zone_body_exited(body):
	if body.is_in_group("player"):
		GameState.shift_lock -= 1
		_set_front(false)
		if body.has_node("CatForm"):
			body.get_node("CatForm").z_index = 0
	elif body.is_in_group("hound"):
		body.modulate.a = 1.0
		_set_front(false)
		if body.has_node("Sprite2D"):
			body.get_node("Sprite2D").z_index = 0


func _on_z_detection_body_entered(body) -> void:
	if body.is_in_group("player"):
		if GameState.current_form == GameState.Form.CAT:
			_set_front(true)
			if body.has_node("CatForm"):
				body.get_node("CatForm").z_index = -1
		if GameState.current_form == GameState.Form.BASE:
			_set_front(false)
	elif body.is_in_group("hound"):
		_set_front(true)
		if body.has_node("Sprite2D"):
			body.get_node("Sprite2D").z_index = -1


func _on_z_detection_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_node("CatForm"):
			body.get_node("CatForm").z_index = 0
		if body.global_position.y > global_position.y + 8:
			_set_front(false)
	elif body.is_in_group("hound"):
		if body.has_node("Sprite2D"):
			body.get_node("Sprite2D").z_index = 0
		if body.global_position.y > global_position.y + 8:
			_set_front(false)


func _on_player_detector_body_entered(_body: Node2D) -> void:
	if GameState.current_form != GameState.Form.CAT:
		wall_walked.emit()
