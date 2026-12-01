extends Area2D

@onready var lever_text: Area2D = $"."


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	lever_text.visible = false


func _on_body_entered(_body: Node2D) -> void:
	lever_text.visible = true


func _on_body_exited(_body: Node2D) -> void:
	lever_text.visible = false
