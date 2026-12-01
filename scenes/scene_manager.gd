extends Node

@onready var fade: ColorRect = $CanvasLayer/ColorRect
@onready var fade_color_normal := fade.color	# Remembers the normal fade color
@onready var level_change_header: Label = $CanvasLayer/LevelChangeHeader
@onready var level_change_text: Label = $CanvasLayer/LevelChangeText
@onready var type_sound: AudioStreamPlayer = $TypeSound

var busy := false
var catching := false
var _typed_chars := 0
var just_died := false
var card_active := false	# True while the memory card is on screen

const MEMORY_CARD := preload("res://scenes/ui/memory_card/memory_card.tscn")

func _on_memory_empty():
	if busy:
		return
	change_level("res://scenes/levels/tutorial_level.tscn")

func change_level(path: String, show_level_lines := false) -> void:
	if busy:
		return
	else:
		busy = true

	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, 0.4)
	await tween.finished
	
	if show_level_lines and path != "res://scenes/ui/menu/main_menu.tscn":	# Only real level changes, never the menu
		fade.color = Color.BLACK
		get_tree().paused = true
		await _show_level_lines()
	
	get_tree().change_scene_to_file(path)
	get_tree().paused = false

	tween = create_tween()
	tween.tween_property(fade, "modulate:a", 0.0, 0.4)
	await tween.finished
	fade.color = fade_color_normal
	busy = false

func _show_level_lines() -> void:
	var entry : Array = Lore.next_level_line()	# [header, line]
	level_change_header.text = entry[0]
	level_change_text.text = entry[1]
	level_change_text.visible_ratio = 0.0
	_typed_chars = 0
	
	var tween := create_tween()
	tween.tween_property(level_change_header, "modulate:a", 0.7, 0.6)	# The entry number fades in, dim
	tween.tween_property(level_change_text, "modulate:a", 1.0, 0.1)
	tween.tween_method(_type_step, 0.0, 1.0, 0.045 * entry[1].length())
	tween.tween_interval(1.8)	# Holds so it can be read
	tween.tween_property(level_change_text, "modulate:a", 0.0, 0.8)
	tween.parallel().tween_property(level_change_header, "modulate:a", 0.0, 0.8)
	type_sound.stop()
	await tween.finished

func _type_step(ratio: float) -> void:
	level_change_text.visible_ratio = ratio	# Same typing as before
	var shown := int(ratio * level_change_text.text.length())	# Letters visible now
	if shown != _typed_chars:
		_typed_chars = shown
		if shown % 2 == 0:
			type_sound.play(0.5)
	if ratio >= 1.0:
		get_tree().create_timer(0.06).timeout.connect(type_sound.stop)

func restart_level():
	GameState.reset() # agreed fix: reset memory and form on restart
	change_level(get_tree().current_scene.scene_file_path)

func caught():
	if busy or catching:
		return
	catching = true
	GameState.reading = true # Makes it so that the player cannot move (ik hes not actually reading)
	fade.color = Color(0.5, 0.0, 0.0)
	var camera = get_viewport().get_camera_2d()
	var red_tween := create_tween()
	red_tween.tween_property(fade, "modulate:a", 0.7, 0.32)
	
	if camera != null:
		for i in 8:
			camera.offset = Vector2(randf_range(-5, 5), randf_range(-5, 5))	# Camera shake
			await get_tree().create_timer(0.04, true).timeout
		camera.offset = Vector2.ZERO	# Reset camera shake
	
	if GameState.free_retries:		# Tutorial: dying costs nothing
		GameState.change_memory(GameState.memory_at_level_start - GameState.memory)
		GameState.reset_level_state()
		change_level(get_tree().current_scene.scene_file_path)
	else:
		GameState.reset_level_state()
		change_level(get_tree().current_scene.scene_file_path)
		just_died = true
	catching = false

func go_to_main_menu():
	GameState.reset()
	change_level("res://scenes/ui/menu/main_menu.tscn")

func memory_out() -> void:
	if card_active or busy:
		return
	card_active = true
	busy = true	# Blocks other level changes while the card is up
	
	var card := MEMORY_CARD.instantiate()
	add_child(card)
	get_tree().paused = true
	await card.fade_in()
	
	GameState.reset()	# Memory back to 5, levers, killed guards and so on cleared, before the level loads
	get_tree().change_scene_to_file(GameState.checkpoint_level)	# Swap the level behind the black
	await get_tree().process_frame	# Give the new level time to load
	await get_tree().process_frame
	
	await card.fade_out()
	get_tree().paused = false
	card.queue_free()
	card_active = false
	busy = false
