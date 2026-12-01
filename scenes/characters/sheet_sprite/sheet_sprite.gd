extends AnimatedSprite2D
class_name SheetSprite

@export var sheet : Texture2D	# Drop the whole sprite sheet here
@export var frame_size := Vector2i(16, 16)	# Size of ONE frame in pixels
@export var directions : PackedStringArray = ["down", "left", "right", "up"]	# Row order of the sheet
@export var has_idle_rows := false	# True: rows 1 to 4 are idle, rows 5 to 8 are walk
@export var walk_frames := 0	# 0 = use every column, otherwise only this many frames per row
@export var idle_frames := 0	# Same, for idle rows
@export var walk_frames_per_row : PackedInt32Array = []
@export var fps := 8.0	# Animation speed
@export var auto_drive := true	# True: this script picks idle or walk by itself (guards).
@export var move_threshold := 5.0	# Speed above which he counts as walking
@export var fps_per_direction : PackedFloat32Array = []

var _facing := "down"
var _locked := false	# True when the wash zone makes him walk toward the box
var _last_pos := Vector2.ZERO
var  _still_time := 0.0

func _ready() -> void:
	var parent_node := get_parent()
	if parent_node is Node2D:
		_last_pos = parent_node.global_position
	if sheet != null:
		_build()
	if sprite_frames != null and sprite_frames.has_animation("idle_down"):
		play("idle_down")

func _build() -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var row := 0
	if has_idle_rows:
		for d in directions:
			_add_row(frames, "idle_" + d, row, idle_frames, _fps_for(directions.find(d)))
			row += 1
	for d in directions:
		_add_row(frames, "walk_" + d, row, _walk_count(directions.find(d)), _fps_for(directions.find(d)))
		row += 1
	if not has_idle_rows:
		for d in directions:	# Idle is the first frame of the walk row
			frames.add_animation("idle_" + d)
			frames.set_animation_speed("idle_" + d, fps)
			frames.add_frame("idle_" + d, frames.get_frame_texture("walk_" + d, 0))
	sprite_frames = frames
	

func _add_row(frames : SpriteFrames, anim : String, row : int, count : int, speed : float) -> void:
	var columns := floori(float(sheet.get_width()) / frame_size.x)
	var n := columns if count <= 0 else mini(count, columns)
	frames.add_animation(anim)
	frames.set_animation_speed(anim, speed)
	frames.set_animation_loop(anim, true)
	for i in n:
		var tex := AtlasTexture.new()
		tex.atlas = sheet
		tex.region = Rect2(i * frame_size.x, row * frame_size.y, frame_size.x, frame_size.y)
		frames.add_frame(anim, tex)

func _dir_name(v : Vector2) -> String:
	if absf(v.x) > absf(v.y):
		return "right" if v.x > 0.0 else "left"
	return "down" if v.y > 0.0 else "up"

func walk_toward(dir : Vector2) -> void:	# Called by the wash zone
	_locked = true
	_facing = _dir_name(dir)
	if sprite_frames != null and sprite_frames.has_animation("walk_" + _facing):
		play("walk_" + _facing)

func _physics_process(delta : float) -> void:
	if not auto_drive or _locked or sprite_frames == null:
		return
	var body := get_parent()
	if not (body is CharacterBody2D):
		return
	var moved : Vector2 = body.global_position - _last_pos
	_last_pos = body.global_position
	
	var is_moving := delta > 0.0 and (moved.length() / delta) > move_threshold
	if is_moving:
		_still_time = 0.0
	else:
		_still_time += delta
	var moving := is_moving or _still_time < 0.1
	
	if "vision" in body and body.vision != null:
		_facing = _dir_name(Vector2.from_angle(body.vision.rotation))
	elif moving:
		_facing = _dir_name(moved)
	var anim := ("walk_" if moving else "idle_") + _facing
	if animation != anim and sprite_frames.has_animation(anim):
		play(anim)
	elif not is_playing():
		play(anim)

func _walk_count(i : int) -> int:
	if i >= 0 and i < walk_frames_per_row.size():
		return walk_frames_per_row[i]
	return walk_frames

func change_sheet(new_sheet : Texture2D) -> void:
	sheet = new_sheet
	_build()
	if sprite_frames.has_animation("idle_" + _facing):
		play("idle_" + _facing)

func _fps_for(i : int) -> float:
	if i >= 0 and i < fps_per_direction.size():
		return fps_per_direction[i]
	return fps
