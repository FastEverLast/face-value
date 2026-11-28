extends Label

var _tween : Tween

func _ready() -> void:
	modulate.a = 0.0	# Invisible until memory arrives
	Lore.flash_requested.connect(_on_flash_requested)

func _on_flash_requested(line: String) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()	# A new memory replaces an old one
	text = line
	visible_ratio = 0.0
	modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_property(self, "visible_ratio", 1.0, 0.04 * line.length()) # Types lines out, letter by letter
	_tween.tween_interval(2.2) # Stays readable for 2.2 seconds
	_tween.tween_property(self, "modulate:a", 0.0, 1.0) # Fades away
