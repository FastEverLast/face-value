extends Area2D

@export var flash_white := true
@export var walk_in_speed := 40.0
@export var allow_wash_sounds := true

@onready var animation := $AnimatedSprite2D
@onready var wash_sfx := $AudioStreamPlayer2D

var _inside := false

func _ready() -> void:
	set_collision_mask_value(3, true)
	set_collision_mask_value(8, true)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	GameState.form_changed.connect(_on_form_changed)
	add_to_group("default")
	add_to_group("activated")
	
func _on_body_entered(body):
	if body is Statue:
		_wash_away(body)
		return
	if body.is_in_group("enemy"):
		_wash_away(body)
		return
	if not body.is_in_group("player"):
		return
	_inside = true
	_strip.call_deferred()
	get_tree().call_group("activated", "activated_func")

func _wash_away(enemy: Node2D) -> void:
	if enemy.has_meta("dying"):	# Already dying, so he can't die twice
		return
	enemy.set_meta("dying", true)	# The conversation helper stops his walk and skips his lines because of this
	if enemy.has_method("mark_dead"):
		enemy.mark_dead()
	enemy.set_physics_process(false)
	enemy.set_process(false)
	enemy.set_deferred("collision_layer", 0)
	enemy.set_deferred("collision_mask", 0)
	
	for child in enemy.get_children():
		if child is AudioStreamPlayer:
			child.stop()	# Footsteps off
	for node_name in ["Vision", "LineOfSight", "SpeechBubble"]:
		var node = enemy.get_node_or_null(node_name)
		if node != null:
			node.hide()
	var cone = enemy.get_node_or_null("Vision/Cone")
	if cone != null:
		cone.set_deferred("monitoring", false)
	
	var sprite = enemy.get_node_or_null("Sprite2D")
	if sprite == null:
		enemy.hide()
		return
	
	var to_center : Vector2 = global_position - enemy.global_position
	if to_center.length() > 1.0:
		if sprite.has_method("walk_toward"):
			sprite.walk_toward(to_center)
		var walk = create_tween()
		walk.tween_property(enemy, "global_position", global_position, to_center.length() / walk_in_speed)
		await walk.finished	# He is in the middle of the box now, then the dissolve starts
		if not is_instance_valid(enemy):
			return
	
	if allow_wash_sounds:
		wash_sfx.stream = load("res://assets/audio/sfx/game/guard_death_by_blade.wav")
		wash_sfx.play()
	
	var tween := create_tween().set_parallel()	# Everything below runs at the same time
	
	if flash_white:
		tween.tween_property(sprite, "modulate", Color(3.0, 3.0, 3.0), 0.15)	# Flashes bright white
		tween.tween_property(sprite, "scale", sprite.scale * Vector2(0.1, 1.3), 0.45).set_delay(0.15)	# Gets thin and tall
	tween.tween_property(sprite, "position:y", sprite.position.y - 10.0, 0.45).set_delay(0.15)	# Rises away
	tween.tween_property(sprite, "modulate:a", 0.0, 0.45).set_delay(0.15)	# Fades out
	await tween.finished
	if is_instance_valid(enemy):
		if enemy is Statue:
			enemy.queue_free()	# A statue is gone for good, which also releases any button it was holding
		else:
			enemy.hide()	# He stays in the level, switched off and hidden

func activated_func() -> void:
	animation.animation = "activated"

func _on_body_exited(body):
	if not body.is_in_group("player"):
		return
	_inside = false
	get_tree().call_group("default", "default_func")
	
func default_func() -> void:
	animation.animation = "default"

func _on_form_changed(_form):
	if _inside:
		_strip.call_deferred()

func _strip():
	if GameState.current_form != GameState.Form.BASE:
		GameState.shift_to(GameState.Form.BASE)
		if not Lore.washed_once:	# Only the first time
			Lore.washed_once = true
			Lore.flash_text("The floor remembers whose face this is.")
