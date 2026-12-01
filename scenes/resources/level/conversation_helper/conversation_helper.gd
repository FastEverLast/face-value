extends Area2D

@export var speakers : Array[Node2D]
@export var audiences : Array[Node2D]
@export var lines : Array[String]

@export var walk_during := false
@export var walk_points : Array[Vector2]

@export var pause_between := 0.5
@export var walk_direction : Vector2
@export var walk_time := 0.6
@export var wait_time := 0.0
@export var is_guard := false
@export var base := false
@export var cat := false
@export var chase_scene := false
@export var forward_walk_time := 3.0
@export var funny_surprise := false
@export var corridor : Node2D
@export var automatic_move_speed := 50.0
@export var after_wait_time := 0.0
@export var pan_from := Vector2.ZERO
<<<<<<< HEAD
@export var collllector := false
=======
>>>>>>> 556a0fd10e94f725d5de91cf0aee1e11c2188b55

var _playing := false
var _player : Node2D = null
var _emitted := false

signal maximise_dist
signal get_him
signal stop_attack

func _ready() -> void:
	if walk_direction == Vector2(-1.0, 0.0):
		walk_direction = Vector2.LEFT
	elif walk_direction == Vector2(1.0, 0.0):
		walk_direction = Vector2.RIGHT
	elif walk_direction == Vector2(0.0, -1.0):
		walk_direction = Vector2.UP
	elif walk_direction == Vector2(0.0, 1.0):
		walk_direction = Vector2.DOWN

func _on_body_entered(body : Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if ((GameState.current_form != GameState.Form.GUARD) and is_guard) and ((GameState.current_form != GameState.Form.BASE) and base) and ((GameState.current_form != GameState.Form.CAT) and cat):
		return
		
	if _playing:
		return
	
	var key : String = get_tree().current_scene.scene_file_path + "/" + str(get_path())	# Unique name for this conversation: the level plus this node's name
	if GameState.seen_conversations.has(key):	# Already seen, even before dying
		if _emitted == false:
			_emitted = true
			maximise_dist.emit()
		if funny_surprise:
			corridor.visible = true
		return
	
	if speakers.size() != lines.size() or audiences.size() != lines.size():
		push_error("Not equal amounts of speakers and lines to say")
		return
	
	_player = body
	
	await get_tree().create_timer(wait_time, false).timeout
	
	_playing = true
	GameState.reading = true
	
	await get_tree().create_timer(after_wait_time, false).timeout
	
	for i in speakers:
		i.start_talking() # Stop the guard from walking.
		
	_player.talk_direction = walk_direction
	await get_tree().create_timer(walk_time, false).timeout
	_player.talk_direction = Vector2.ZERO
	
	for x in lines.size():
		var speaker : Node2D = speakers[x]
		var audience : Node2D = audiences[x] # Lets the speaker know who to turn to.
		
		if speaker.has_meta("dying"): # Dead guard says nothing
			continue
		
		for guard in speakers: 
			if guard == speaker:
				guard.face(audience) # Look at who you are talking to.
			elif audience.is_in_group("player"):
				guard.face(audience)
			else:
				guard.face(speaker) # Otherwhise look at the person speaking.
			
		var bubble : Node = speaker.get_node("SpeechBubble")
		await bubble.say(lines[x]) # Wait until he has finished his line.
		
		if walk_during and x < walk_points.size() and walk_points[x] != Vector2.ZERO:
			for g in speakers:
				if g == speaker:
					g._cutscene_walk = true
					while not g.has_meta("dying") and g.global_position.distance_to(walk_points[x]) > 2.0:
						g._move_toward(walk_points[x], automatic_move_speed)
						await get_tree().physics_frame # One step per physics frame
					g._cutscene_walk = false
					g.velocity = Vector2.ZERO
		
		await get_tree().create_timer(pause_between, false).timeout
		
	for guard in speakers:
		guard.stop_talking()
		
	GameState.reading = false
	GameState.seen_conversations.append(key)
	_playing = false
	
	if chase_scene:
		GameState.reading = true
		_player.talk_direction = walk_direction
		_player.walk_speed = 125.0
		
		await get_tree().create_timer(forward_walk_time, false).timeout
		
		GameState.reading = false
		_player.walk_speed = 50.0
		_player.talk_direction = Vector2.ZERO
		
		get_him.emit()
		
	else:
		maximise_dist.emit()
		if funny_surprise:
			corridor.visible = true
	
	if collllector:
		await get_tree().create_timer(1.3, false).timeout
		SceneManager.go_to_main_menu()



func _on_stop_chase_body_entered(_body: Node2D) -> void:
	stop_attack.emit()
