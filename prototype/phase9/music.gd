extends Node

const TRACKS := {
	"title": "river", "story": "river", "reward": "river",
	"battle": "crossing", "ending": "dawn",
}
const SCENE_LEVELS := {
	"title": -5.0, "story": -8.0, "reward": -7.0, "battle": -6.5, "ending": -5.0,
}
const CUE_LEVELS := {
	"click": -12.0, "page": -11.0, "turn": -13.0, "knock": -3.0,
	"hit": -6.0, "guard": -6.0, "burst": -4.5, "win": -5.0, "lose": -5.0,
}

var _tracks: Dictionary = {}
var _sounds: Dictionary = {}
var _scene := ""
var _muted := false
var _fade: Tween


func _load_sound(kind: String) -> AudioStreamOggVorbis:
	var path := "res://phase9/audio/%s.ogg" % kind
	# Editor exports remap audio. A fresh source checkout still has its raw Ogg files.
	if ResourceLoader.exists(path, "AudioStreamOggVorbis"):
		return load(path) as AudioStreamOggVorbis
	if FileAccess.file_exists(path):
		return AudioStreamOggVorbis.load_from_file(path)
	return null


func _player(kind: String, looping: bool) -> AudioStreamPlayer:
	var sound := _load_sound(kind)
	if not sound:
		push_warning("Missing audio for %s" % kind)
		return null
	sound.loop = looping
	var player := AudioStreamPlayer.new()
	player.name = kind
	player.stream = sound
	player.max_polyphony = 1 if looping else 3
	add_child(player)
	return player


func set_scene(kind: String) -> void:
	if not TRACKS.has(kind) or _scene == kind:
		return
	_scene = kind
	if _muted:
		return
	_crossfade()


func _crossfade() -> void:
	var track: String = TRACKS[_scene]
	if not _tracks.has(track):
		var incoming := _player(track, true)
		if not incoming:
			return
		_tracks[track] = incoming
	if _fade and _fade.is_valid():
		_fade.kill()
	_fade = create_tween().set_parallel()
	for key in _tracks:
		var player: AudioStreamPlayer = _tracks[key]
		if key == track:
			if not player.playing:
				player.volume_linear = 0.0
				player.play()
			_fade.tween_property(player, "volume_linear", db_to_linear(SCENE_LEVELS[_scene]), 0.85)
		elif player.playing:
			_fade.tween_property(player, "volume_linear", 0.0, 0.65)
			_fade.tween_callback(player.stop).set_delay(0.66)


func cue(kind: String) -> void:
	if _muted or not CUE_LEVELS.has(kind):
		return
	if not _sounds.has(kind):
		var player := _player(kind, false)
		if not player:
			return
		player.volume_db = CUE_LEVELS[kind]
		_sounds[kind] = player
	_sounds[kind].play()


func set_muted(value: bool) -> void:
	if _muted == value:
		return
	_muted = value
	if _muted:
		if _fade and _fade.is_valid():
			_fade.kill()
		for player in get_children():
			player.stop()
	elif not _scene.is_empty():
		_crossfade()
