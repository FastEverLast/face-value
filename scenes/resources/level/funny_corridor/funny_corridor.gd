@tool
extends StaticBody2D

@export var corridor_texture : Texture2D:	# Drop the corridor picture here
	set(value):
		corridor_texture = value
		_apply()	# Updates right away in the editor too, because of @tool

func _ready() -> void:
	_apply()

func _apply() -> void:
	var sprite := get_node_or_null("Sprite2D")		# The existing Sprite2D child
	if sprite != null and corridor_texture != null:	# Empty means: keep the old picture
		sprite.texture = corridor_texture
