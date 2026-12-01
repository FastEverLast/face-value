extends Node

const MUSIC_FOLDER := "res://assets/audio/music/"	# Drop the tracks here
const EXTENSIONS := ["ogg", "mp3", "wav"]	# File types that count as tracks
const CROSSFADE := 3.0	# Seconds the next track blends in while the old one fades out
const SHUFFLE := false	# True: random order instead of by file name
const LEVEL_DB := 0.0	# Loudness of the tracks inside the Music bus (the player's slider sits on top of this)

var _tracks : Array[AudioStream] = []
var _players : Array[AudioStreamPlayer] = []
var _current := 0
var _index := -1
var _stopped := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS	# Keeps playing while the game is paused
	for i in 2:		# Makes 2 AudioStreamPlayers
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		p.volume_db = -80.0
		add_child(p)	# Add it to the current scene
		_players.append(p)	# Add it to the list of players
	_load_tracks()
	if SHUFFLE:
		_tracks.shuffle()
	_play_next()

func _load_tracks() -> void:
	var dir := DirAccess.open(MUSIC_FOLDER) # Opens the folder with the music
	if dir == null:
		return
	var names : Array[String] = []
	for file in dir.get_files():
		var clean := file.trim_suffix(".import").trim_suffix(".remap")	# Exported games list files with these endings
		if EXTENSIONS.has(clean.get_extension().to_lower()) and not names.has(clean):
			names.append(clean)
	names.sort()	# 01_, 02_, 03_ ... decides the order
	for n in names:
		var stream = load(MUSIC_FOLDER + n)
		if stream is AudioStream:
			_disable_loop(stream)	# A track must end so the next one can start
			_tracks.append(stream)

func _disable_loop(stream : AudioStream) -> void:
	if stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
		stream.loop = false
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_DISABLED

func _play_next() -> void:
	if _tracks.is_empty() or _stopped:
		return
	_index = (_index + 1) % _tracks.size()
	var old := _players[_current]
	_current = 1 - _current
	var fresh := _players[_current]
	fresh.stream = _tracks[_index]
	fresh.volume_db = -80.0
	fresh.play()
	create_tween().tween_property(fresh, "volume_db", LEVEL_DB, CROSSFADE)	# Fade in
	if old.playing:
		var out := create_tween()
		out.tween_property(old, "volume_db", -80.0, CROSSFADE)	# Fade out
		out.tween_callback(old.stop)

func _process(_delta : float) -> void:
	if _tracks.is_empty() or _stopped:
		return
	var p := _players[_current]
	if not p.playing or p.stream == null:
		_play_next()	# Safety net, in case a track stopped by itself
		return
	var left := p.stream.get_length() - p.get_playback_position()
	if left <= CROSSFADE:
		_play_next()	# The new track starts, so "left" is large again next frame

func stop(fade := 1.5) -> void:	# For cutscenes, for example when memory runs out
	_stopped = true
	for p in _players:
		if p.playing:
			var t := create_tween()
			t.tween_property(p, "volume_db", -80.0, fade)
			t.tween_callback(p.stop)

func resume() -> void:
	if _stopped:
		_stopped = false
		_play_next()

func skip() -> void:	# Jumps to the next track, useful for testing
	_play_next()
