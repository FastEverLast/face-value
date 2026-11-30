extends Node

signal flash_requested(text)	# Tells the on screen label to show a line

const FRAGMENT_LINES : Array[String] = [
	"Four of us at the gate.",
	"A cold handshake with ▒▒▒▒",
	"A key that was never mine, turning anyway.",
	"... You'll be waiting at the other side, right?",
	"A hospital bill, folded small",
	"There was a song. Now there is only the space between the notes.",
	"▒▒▒▒ was right about me.",
	"Stone hands. Warm. Then, not warm.",
	"Boots on a stone floor. Not mine. Mine, now...",
	"Laughter, small and quick. We're high up...",
	"I promised. I promised all of them...",
	"Someone said don't. I did anyway.",
	"Each of them wanted one thing. I wanted all of it.",
	"I only needed one more face.",
	"I counted the faces on the wall. More than I was told.",
	"The face was taken as payment.",
	"I wrote it down so that i would believe it. It was a lie",
]

# The collectors voice, and thoughts
const LEVEL_LINES : Array[String] = [
	"One face, taken. Debtor unnamed. Balance unpaid.",
	"The Mirror cracked. I set its shards in my floor. A borrowed face does not cross them.", # Level 1 -> 2 transition
	"Three faces borrowed. Three lives paid",
	"The treasure stolen is not the cause for my anger. Im angry for the faces that were given...",
	"I will not chose for you. Come and stand were i can see you.",
]

const LEVEL_ORDER : Array[String] = [
	"res://scenes/levels/tutorial_level.tscn",
	"res://scenes/levels/level1.tscn",
	"res://scenes/levels/level2.tscn",
	"res://scenes/levels/level3.tscn",
]

var fragments_found := 0
var level_lines_index := 0
var washed_once := false
var _fragments_at_level_start := 0
var _current_level := ""

func start_level(path: String) -> void:
	if path != _current_level: # A new level, remember where the story was
		_current_level = path
		_fragments_at_level_start = fragments_found
	else:		# The same level again, replay from where we were
		fragments_found = _fragments_at_level_start

func flash_fragments() -> void:
	if fragments_found >= FRAGMENT_LINES.size():
		return
	flash_requested.emit(FRAGMENT_LINES[fragments_found])
	fragments_found += 1

func flash_text(line: String) -> void:
	flash_requested.emit(line)

func next_level_line() -> Array: # Returns header, line
	var index := LEVEL_ORDER.find(_current_level) # What level wre we leaving
	if index == -1:
		index = level_lines_index
	index = mini(index, LEVEL_LINES.size() - 1)
	
	level_lines_index += 1
	return["ENTRY " + str(index + 1), LEVEL_LINES[index]]

func reset() -> void:
	fragments_found = 0
	level_lines_index = 0
	washed_once = false
	_fragments_at_level_start = 0
	_current_level = ""
