extends Area2D

@onready var animation := $AnimatedSprite2D

var _activated := false



func pop_out() -> void:
	_activated = true
	animation.animation = "pop_out"
	animation.play("pop_out")
	await animation.animation_finished
	

	
	
func subtract() -> void:
	_activated = false
	animation.animation = "subtract"
	animation.play("subtract")
	await animation.animation_finished
	

	
	


func _on_body_entered(body: Node2D) -> void:
	if (body.is_in_group("player")) == false:
		return
	
	if _activated:
		SceneManager.caught()
	
