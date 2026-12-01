extends Node2D

@onready var ShiftButton := $Shift if has_node("Shift") else $Interact
@onready var screen_popup: Node2D = $"."
@onready var _player : Node2D
@onready var lever_text: Node2D = $"."

@export var shift_enabled := true
@export var e_enabled := false

var _shifted := false
var _top := true
var _right := false
var _left := false


const wait_time := 0.45

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	screen_popup.visible = false
	lever_text.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if shift_enabled:
		if event.is_action_pressed("wheel_open"):
			_shifted = true
	elif e_enabled:
		if event.is_action_pressed("interact"):
			_shifted = true
		
# FOR SHIFT BUTTON:

func _on_big_gate_interacted():		# Used to make sure the button doesn't appear multiple times because that would be weird...
	_top = true													#
	_left = false												#
	_right = false												#
	if GameState.current_form != GameState.Form.GUARD:			#
		screen_popup.visible = true								#
																#
func _on_vent_double_wall_walked():#  <-------------------------#
	_top = true													#
	_left = false												#
	_right = false												#
	_shifted = false											#
																#
	if not is_inside_tree():									#
		return													#
																#
	await get_tree().create_timer(wait_time, false).timeout		#
	if GameState.current_form != GameState.Form.CAT:			#
		screen_popup.visible = true								#
																#
func _on_floor_button_released():#  <---------------------------/
	_shifted = false
	
	if not is_inside_tree():	
		return
		
	await get_tree().create_timer(wait_time, false).timeout
	if _does_statue_exist() == false:
		_top = true
		_left = false
		_right = false
		screen_popup.visible = true
	
func _does_statue_exist() -> bool:
	for sibling in (get_parent().get_parent()).get_children():
		if sibling != self and (sibling is Statue): 	# Check if the statue is already an instance before showing the button again
			return true
		
	return false
	
# FOR INTERACT BUTTON:

func _on_guard_panel_tutorial_show() -> void:
	_top = true
	_left = false
	_right = false
	_shifted = false									
	await get_tree().create_timer(wait_time, false).timeout
	screen_popup.visible = true


func _on_guard_panel_tutorial_hide() -> void:
	_shifted = true			
							
	if not is_inside_tree():	
		return
		
	await get_tree().create_timer(wait_time, false).timeout
	
	if not is_inside_tree():	
		return
		
	screen_popup.visible = false
	
	
func _on_lever_tutorial_show() -> void:
	_top = false
	_left = false
	_right = true
	_shifted = false	
							
	if not is_inside_tree():	
		return	
			
	await get_tree().create_timer(wait_time, false).timeout
	screen_popup.visible = true
	

func _on_lever_tutorial_hide() -> void:
	_shifted = true
	screen_popup.visible = false

func _on_lever_text_show() -> void:
	lever_text.visible = true

func _on_lever_text_hide() -> void:
	lever_text.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if _shifted == false:
		if _top:
			screen_popup.global_position = _player.global_position
		elif _right:
			screen_popup.global_position = _player.global_position + Vector2(16, 19) 
		elif _left:
			screen_popup.global_position = _player.global_position - Vector2(16, -19) 
			
	elif _shifted == true:
		screen_popup.visible = false

func _on_note_tutorial_show(_body) -> void:
	_top = false
	_left = false
	_right = true
	_shifted = false
	
	if not is_inside_tree():
		return
			
	await get_tree().create_timer(wait_time, false).timeout
	screen_popup.visible = true

func _on_note_tutorial_hide(_body) -> void:
	_shifted = true
	screen_popup.visible = false
