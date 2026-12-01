extends Area2D

const HIDE_THRESHOLD := 0.7
const FRAME_BY_FORM := {
	GameState.Form.BASE : 1,
	GameState.Form.GUARD : 2,
	GameState.Form.CAT : 3,
}

@onready var hole: AnimatedSprite2D = $Sprite2D
@onready var hole_shape: CollisionShape2D = $CollisionShape2D

var _player : Node2D = null
var _is_hidden := false

func _ready() -> void:
	hole.stop()
	hole.frame = 0

func _on_enter(body):
	if body.is_in_group("player"):
		_player = body

func _on_exit(body) -> void:
	if body == _player:
		_set_hidden(false)
		_player = null

func _physics_process(delta: float) -> void:
	if _player == null:
		return
	_set_hidden(_overlap_ratio(_player) >= HIDE_THRESHOLD)

func _overlap_ratio(p: Node2D) -> float:
	var ps: CollisionShape2D = p.get_node("CollisionShape2D")
	var psize: Vector2 = ps.shape.size
	var prect := Rect2(ps.global_position - psize / 2.0, psize)

	var hsize: Vector2 = hole_shape.shape.size
	var hrect := Rect2(hole_shape.global_position - hsize / 2.0, hsize)

	return prect.intersection(hrect).get_area() / prect.get_area()

func _set_hidden(value: bool) -> void:
	if value == _is_hidden:
		return
	_is_hidden = value
	if value:
		GameState.hidden_count += 1
		GameState.form_changed.connect(_update_frame)
		_update_frame(GameState.current_form)
	else:
		GameState.hidden_count = maxi(GameState.hidden_count - 1, 0)
		if GameState.form_changed.is_connected(_update_frame):
			GameState.form_changed.disconnect(_update_frame)
		hole.frame = 0
	for p in get_tree().get_nodes_in_group("player"):
		p._refresh_visibility()

func _update_frame(form) -> void:
	hole.frame = FRAME_BY_FORM.get(form, 1)
