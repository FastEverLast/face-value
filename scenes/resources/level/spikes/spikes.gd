extends Area2D

@onready var animation := $AnimatedSprite2D
@onready var die_sfx := $AudioStreamPlayer2D

@export var allow_death_sounds := true

var _activated := false

func lower_now() -> void:
	animation.animation = "subtract"
	animation.stop()
	animation.frame = animation.sprite_frames.get_frame_count("subtract") - 1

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
	
	var burst := CPUParticles2D.new()
	burst.one_shot = true
	burst.amount = 10
	burst.lifetime = 0.45
	burst.explosiveness = 1.0
	burst.direction = Vector2(0, -1)
	burst.spread = 50.0
	burst.initial_velocity_min = 30.0
	burst.initial_velocity_max = 70.0
	burst.gravity = Vector2(0, 220)
	burst.scale_amount_min = 1.5
	burst.scale_amount_max = 2.5
	burst.color = Color(0.75, 0.1, 0.1)	# Change this if you want gray instead
	burst.position = enemy.global_position + Vector2(0, -6)
	enemy.get_parent().add_child(burst)
	burst.emitting = true
	get_tree().create_timer(1.0).timeout.connect(burst.queue_free)
	
	var side := 1.0 if randf() > 0.5 else -1.0 # Falls to the left or the right based on a random value
	var start_y : float = sprite.position.y # Remember were the prite normally sits
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(2.0, 2.0, 2.0), 0.05)
	tween.tween_property(sprite, "position:y", start_y - 3.0, 0.08).set_ease(Tween.EASE_OUT)	# Jolts up, as if the spikes lifted him
	tween.tween_property(sprite, "rotation", side * PI / 2.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)	# Falls over sideways, pivoting at his feet
	tween.parallel().tween_property(sprite, "position:y", start_y, 0.3)	# Comes back down while falling
	tween.parallel().tween_property(sprite, "modulate", Color(0.4, 0.1, 0.1), 0.3)	# Goes dark red while falling
	tween.tween_interval(0.5)	# Lies there for half a second
	tween.tween_property(sprite, "modulate:a", 0.0, 0.5)	# Fades away
	
	if allow_death_sounds:
		var random_start := randf_range(0.02, 0.12)				# So that all the guards' death sounds don't play at the same time
		await get_tree().create_timer(random_start).timeout
		die_sfx.stream = load("res://assets/audio/sfx/game/guard_death_by_blade.wav")
		die_sfx.play()
	
	await tween.finished
	
	
	
	if is_instance_valid(enemy):
		enemy.hide()
