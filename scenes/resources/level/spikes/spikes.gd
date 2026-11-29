extends Area2D

@onready var animation := $AnimatedSprite2D

var _activated := false

func pop_out() -> void:
	_activated = true
	animation.animation = "pop_out"
	animation.play("pop_out")
	await animation.animation_finished
	for body in get_overlapping_bodies():
		_on_body_entered(body)
	
func subtract() -> void:
	_activated = false
	animation.animation = "subtract"
	animation.play("subtract")
	await animation.animation_finished

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") and not body.is_in_group("enemy"):
		return
	
	if _activated:
		if body.is_in_group("player"):
			SceneManager.caught()
		else:
			_kill_enemy(body)

func _kill_enemy(enemy: Node2D) -> void:
	if enemy.has_meta("dying"):		# Already dying, so he cannot die twice
		return
	enemy.set_meta("dying", true)

	if enemy.has_method("mark_dead"):
		enemy.mark_dead()

	enemy.set_physics_process(false)
	enemy.set_process(false)
	enemy.set_deferred("collision_layer", 0)
	enemy.set_deferred("collision_mask", 0)
	
	for child in enemy.get_children():
		if child is AudioStreamPlayer:
			child.stop()
	
	for node_name in ["Vision", "LineOfSight", "SpeechBubble"]:
		var node = enemy.get_node_or_null(node_name)
		if node != null:
			node.hide()
	
	var cone = enemy.get_node_or_null("Vision/Cone")
	if cone != null:
		cone.set_deferred("monitoring", false) # A dead guard cannot stop you
		
	var sprite = enemy.get_node_or_null("Sprite2D")
	if sprite == null:
		enemy.hide()
		return
		
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "modulate", Color(1.0, 0.15, 0.15), 0.12)
	tween.tween_property(sprite, "scale", sprite.scale * Vector2(1.5, 0.15), 0.3).set_delay(0.12).set_ease(Tween.EASE_IN)
	tween.tween_property(sprite, "position:y", sprite.position.y + 4.0, 0.3).set_delay(0.12)	# Sinks onto the spikes
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3).set_delay(0.12)						# Fades out
	await tween.finished
	if is_instance_valid(enemy):
		enemy.hide()
