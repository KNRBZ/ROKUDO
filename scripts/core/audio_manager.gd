## AudioManager
## Centralized audio management for music and sound effects
##
## Features:
## - Background music with crossfade
## - Sound effect playback with pooling
## - Per-category volume control
## - Fade in/out effects

extends Node

class_name AudioManager

signal music_changed(track_name: String)
signal volume_changed(category: String, volume: float)

# Music player
var music_player: AudioStreamPlayer = null
var current_music: String = ""
var music_volume_db: float = 0.0

# SFX players (pool)
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_pool_size: int = 16

# Volume settings (0.0 to 1.0, converted to dB)
var volumes: Dictionary = {
	"master": 0.8,
	"music": 0.6,
	"sfx": 0.8,
	"dialogue": 0.9,
	"ambient": 0.5,
}

# Audio resources (lazy loaded)
var music_library: Dictionary = {}
var sfx_library: Dictionary = {}

func _ready() -> void:
	_setup_music_player()
	_setup_sfx_pool()
	
	print("[AudioManager] Ready - SFX pool size: %d" % sfx_pool_size)

func _setup_music_player() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Music"
	add_child(music_player)

func _setup_sfx_pool() -> void:
	for i in range(sfx_pool_size):
		var sfx_player = AudioStreamPlayer.new()
		sfx_player.name = "SFXPlayer_%d" % i
		sfx_player.bus = "SFX"
		sfx_player.finished.connect(_on_sfx_finished.bind(sfx_player))
		add_child(sfx_player)
		sfx_players.append(sfx_player)

## Play music track (with optional crossfade)
func play_music(track_name: String, fade_duration: float = 2.0) -> void:
	if track_name == current_music and music_player.playing:
		return  # Already playing
	
	print("[AudioManager] Playing music: %s" % track_name)
	
	# Load track if not cached
	var track_path = "res://assets/audio/music/%s.ogg" % track_name
	if track_name not in music_library:
		var audio_stream = load(track_path)
		if audio_stream == null:
			push_error("[AudioManager] Failed to load music: %s" % track_path)
			return
		music_library[track_name] = audio_stream
	
	# Stop current music with fade
	if music_player.playing and fade_duration > 0:
		_fade_music_out(fade_duration)
		# Schedule new music after fade
		await get_tree().create_timer(fade_duration).timeout
	
	# Start new music
	music_player.stream = music_library[track_name]
	music_player.play()
	current_music = track_name
	
	# Fade in
	if fade_duration > 0:
		_fade_music_in(fade_duration)
	
	music_changed.emit(track_name)

## Stop music (with optional fade)
func stop_music(fade_duration: float = 2.0) -> void:
	if not music_player.playing:
		return
	
	print("[AudioManager] Stopping music")
	
	if fade_duration > 0:
		_fade_music_out(fade_duration)
		await get_tree().create_timer(fade_duration).timeout
	
	music_player.stop()
	current_music = ""

## Fade music out
func _fade_music_out(duration: float) -> void:
	var start_db = linear_to_db(music_player.volume_linear)
	var tween = create_tween()
	tween.tween_method(
		func(db: float): music_player.volume_db = db,
		start_db,
		-80.0,
		duration
	)

## Fade music in
func _fade_music_in(duration: float) -> void:
	music_player.volume_db = -80.0
	var target_db = linear_to_db(db_to_linear(music_volume_db))
	var tween = create_tween()
	tween.tween_method(
		func(db: float): music_player.volume_db = db,
		-80.0,
		target_db,
		duration
	)

## Play sound effect
func play_sfx(sound_name: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> AudioStreamPlayer:
	# Load SFX if not cached
	var sfx_path = "res://assets/audio/sfx/%s.ogg" % sound_name
	if sound_name not in sfx_library:
		var audio_stream = load(sfx_path)
		if audio_stream == null:
			push_error("[AudioManager] Failed to load SFX: %s" % sfx_path)
			return null
		sfx_library[sound_name] = audio_stream
	
	# Get available player from pool
	var sfx_player = _get_available_sfx_player()
	if sfx_player == null:
		push_warning("[AudioManager] No available SFX players in pool")
		return null
	
	sfx_player.stream = sfx_library[sound_name]
	sfx_player.volume_db = volume_db
	sfx_player.pitch_scale = pitch_scale
	sfx_player.play()
	
	return sfx_player

## Get next available SFX player from pool
func _get_available_sfx_player() -> AudioStreamPlayer:
	for player in sfx_players:
		if not player.playing:
			return player
	# If all busy, return the first one (it will be interrupted)
	return sfx_players[0] if sfx_players.size() > 0 else null

## Called when SFX finishes
func _on_sfx_finished(player: AudioStreamPlayer) -> void:
	pass  # Player is now available for reuse

## Set volume for a category (0.0 to 1.0)
func set_volume(category: String, volume: float) -> void:
	volume = clampf(volume, 0.0, 1.0)
	volumes[category] = volume
	
	# Apply to audio bus
	var bus_idx = AudioServer.get_bus_index(category.capitalize())
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, volume == 0.0)
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(volume))
	
	volume_changed.emit(category, volume)
	print("[AudioManager] %s volume set to: %.1f%%" % [category, volume * 100])

## Get volume for a category
func get_volume(category: String) -> float:
	return volumes.get(category, 0.5)

## Mute all audio
func set_mute_all(muted: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), muted)
	print("[AudioManager] Audio %s" % ("muted" if muted else "unmuted"))

## Get current music track name
func get_current_music() -> String:
	return current_music

## Check if music is playing
func is_music_playing() -> bool:
	return music_player != null and music_player.playing
