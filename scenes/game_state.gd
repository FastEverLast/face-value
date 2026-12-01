extends Node

const MAX_MEMORY = 10
const SAVE_PATH := "user://checkpoint.cfg"	# Save file on the players computer

var memory := 5
var current_form:Form = Form.BASE
var wheel_open : bool = false
var shift_lock := 0
var hidden_count := 0
var reading := false
var memory_at_level_start := 5
var free_retries := false
var checkpoint_level := "res://scenes/levels/tutorial_level.tscn"
var checkpoint_position := Vector2.ZERO
var checkpoint_has_position := false # False: use the normal entrance
var spawn_at_checkpoint := false
var entrances_used : Array[String] = []
var seen_conversations :  Array[String] = []
var used_pans : Array[String] = []
var dead_enemies : Array[String] = []
var active_spikes : Array[String] = []
var flicked_levers : Array[String] = []
var ticked_squares : Array[String] = []

enum Form { BASE, GUARD, CAT, STATUE }

signal memory_changed(new_value)
signal form_changed(new_form)

func _ready() -> void:
	load_checkpoint()

func change_memory(amount):
	memory = clampi(memory + amount, 0, MAX_MEMORY)
	memory_changed.emit(memory)
	if memory == 0:
		spawn_at_checkpoint = true
		SceneManager.memory_out()

func save_checkpoint(level: String, pos: Vector2) -> void:
	checkpoint_level = level
	checkpoint_position = pos
	checkpoint_has_position = true
	var cfg := ConfigFile.new()
	cfg.set_value("checkpoint", "level", level)
	cfg.set_value("checkpoint", "x", pos.x)
	cfg.set_value("checkpoint", "y", pos.y)
	cfg.save(SAVE_PATH)

func load_checkpoint() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	var level : String = cfg.get_value("checkpoint", "level", checkpoint_level)
	
	if not ResourceLoader.exists(level):
		return
	
	checkpoint_level = level
	checkpoint_position = Vector2(cfg.get_value("checkpoint", "x", 0.0), cfg.get_value("checkpoint", "y", 0.0))
	checkpoint_has_position = true

func shift_to(form):
	if shift_lock > 0 or reading:
		return
	if form == current_form:
		return
	elif form != Form.BASE:
		if memory < 1:
			return
		else:
			change_memory(-1)
	current_form = form
	form_changed.emit(form)
	
func reset():
	entrances_used.clear()
	seen_conversations.clear()
	used_pans.clear()
	active_spikes.clear()
	dead_enemies.clear()
	flicked_levers.clear()
	Lore.reset()
	memory = 5
	reset_level_state()
	
func start_level(free : bool) -> void:
	memory_at_level_start = memory
	free_retries = free
	
func reset_level_state():
	current_form = Form.BASE
	wheel_open = false
	shift_lock = 0
	hidden_count = 0
	reading = false

func prepare_next_level():
	current_form = Form.BASE
	wheel_open = false
	shift_lock = 0
	hidden_count = 0
	# memory = maxi(memory, 3)
	memory_changed.emit(memory)
	reading = false
