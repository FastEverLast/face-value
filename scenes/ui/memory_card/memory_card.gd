extends CanvasLayer

@export_multiline var message := "You forgot who you were."
@export var fade_time := 0.6	# Seconds the black takes to come in and to go away
@export var type_speed := 0.05	# Seconds per letter
@export var hold_time := 1.8	# How long the full message stays

@onready var background : ColorRect = $Background
@onready var label : Label = $Message

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS		# Works while the game is paused
	background.modulate.a = 0.0		# Everything starts invisible
	label.modulate.a = 0.0
	label.visible_ratio = 0.0

func fade_in() -> void:	# Black comes in and the message types out
	label.text = message
	label.visible_ratio = 0.0
	var tween := create_tween()
	tween.tween_property(background, "modulate:a", 1.0, fade_time)
	tween.tween_property(label, "modulate:a", 1.0, 0.1)
	tween.tween_property(label, "visible_ratio", 1.0, type_speed * message.length())
	tween.tween_interval(hold_time)
	await tween.finished

func fade_out() -> void:	# Message and black go away
	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 0.0, 0.4)
	tween.tween_property(background, "modulate:a", 0.0, fade_time)
	await tween.finished
