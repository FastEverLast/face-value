extends Area2D

signal activated
signal released
@onready var sprite: Sprite2D = $Sprite2D
@onready var press_sound : AudioStreamPlayer = $PressSound
@onready var release_sound : AudioStreamPlayer = $ReleaseSound

@export var only_activated_by : Node2D
@export var needs_specific := false

var _bodies_on := 0
var _on_me : Array[Node2D] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("floor_button")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	_on_me.append(body)
	
	if needs_specific and (body != only_activated_by):
			return	
	
	_bodies_on += 1
	if _bodies_on == 1:
		sprite.frame = 2
		activated.emit()
		press_sound.play()
		await press_sound.finished


func _on_body_exited(body: Node2D) -> void:
	if not is_inside_tree():
		return
	
	_on_me.erase(body)
	
	if needs_specific and (body != only_activated_by):
			return	
			
	_bodies_on -= 1
	if _bodies_on == 0:
		sprite.frame = 1
		released.emit()
		release_sound.play()
		await release_sound.finished

func holds(body : Node2D) -> bool:	# Is this body standing on the plate?
	return _on_me.has(body)
