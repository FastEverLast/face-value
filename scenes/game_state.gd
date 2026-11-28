extends Node

const MAX_MEMORY = 10
var memory := 5
var current_form:Form = Form.BASE
var wheel_open : bool = false
var shift_lock := 0
var hidden_count := 0
var reading := false
var memory_at_level_start := 5
var free_retries := false
var entrances_used : Array[String] = []
var seen_conversations :  Array[String] = []
var used_pans : Array[String] = []

enum Form { BASE, GUARD, CAT, STATUE }

signal memory_changed(new_value)
signal form_changed(new_form)

func change_memory(amount):
	memory = clampi(memory + amount, 0, MAX_MEMORY)
	memory_changed.emit(memory)
	if memory == 0:
		SceneManager.change_level("res://scenes/levels/tutorial_level.tscn")
		reset()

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
