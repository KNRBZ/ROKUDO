## GameState
## Manages global game state, scene transitions, and progression
##
## This is an autoload singleton (see project.godot)

extends Node

signal realm_changed(realm: String)
signal game_paused
signal game_resumed
signal player_level_changed(level: int)

# Current game state
var current_realm: String = "between"
var current_level: int = 1
var is_game_paused: bool = false
var total_playtime: float = 0.0

# Player progression data
var player_progress: Dictionary = {
	"character_level": 1,
	"health": 100,
	"max_health": 100,
	"chi": 50,
	"max_chi": 50,
	"karma": 0,
	"soul_shards_collected": [],
	"soul_shards_sacrificed": [],
	"memories_unlocked": [],
	"realms_completed": [],
	"inventory": {},
	"equipped_weapon": "bamboo_staff",
	"current_form": "humanoid",  # humanoid or tanuki
}

# Settings
var settings: Dictionary = {
	"master_volume": 0.8,
	"music_volume": 0.6,
	"sfx_volume": 0.8,
	"dialogue_volume": 0.9,
	"screen_shake_enabled": true,
	"camera_zoom_speed": 0.5,
	"language": "en",
}

# Game meta
var version: String = "0.1.0"
var last_save_time: float = 0.0
var game_started: bool = false

func _ready() -> void:
	# This should be an autoload, so it persists across scenes
	set_process(true)
	
	print("[GameState] Initialized - Version %s" % version)

func _process(delta: float) -> void:
	if not is_game_paused and game_started:
		total_playtime += delta

## Get current player level
func get_player_level() -> int:
	return player_progress.character_level

## Set player level
func set_player_level(level: int) -> void:
	player_progress.character_level = level
	player_level_changed.emit(level)
	print("[GameState] Player level changed to: %d" % level)

## Get current realm
func get_current_realm() -> String:
	return current_realm

## Change to new realm
func change_realm(new_realm: String) -> void:
	if new_realm == current_realm:
		return
	
	current_realm = new_realm
	realm_changed.emit(new_realm)
	print("[GameState] Realm changed to: %s" % new_realm)

## Pause game
func pause_game() -> void:
	if is_game_paused:
		return
	
	is_game_paused = true
	get_tree().paused = true
	game_paused.emit()
	print("[GameState] Game paused")

## Resume game
func resume_game() -> void:
	if not is_game_paused:
		return
	
	is_game_paused = false
	get_tree().paused = false
	game_resumed.emit()
	print("[GameState] Game resumed")

## Toggle pause state
func toggle_pause() -> void:
	if is_game_paused:
		resume_game()
	else:
		pause_game()

## Update player health
func update_player_health(new_health: int) -> void:
	player_progress.health = clampi(new_health, 0, player_progress.max_health)

## Get player health
func get_player_health() -> int:
	return player_progress.health

## Update player chi
func update_player_chi(new_chi: int) -> void:
	player_progress.chi = clampi(new_chi, 0, player_progress.max_chi)

## Get player chi
func get_player_chi() -> int:
	return player_progress.chi

## Add karma (positive or negative)
func add_karma(amount: int) -> void:
	player_progress.karma += amount
	print("[GameState] Karma changed by %d (now: %d)" % [amount, player_progress.karma])

## Get current karma
func get_karma() -> int:
	return player_progress.karma

## Record soul shard collection
func collect_soul_shard(shard_id: String) -> void:
	if shard_id not in player_progress.soul_shards_collected:
		player_progress.soul_shards_collected.append(shard_id)
		print("[GameState] Soul shard collected: %s" % shard_id)

## Record soul shard sacrifice
func sacrifice_soul_shard(shard_id: String) -> void:
	if shard_id in player_progress.soul_shards_collected:
		player_progress.soul_shards_collected.erase(shard_id)
	if shard_id not in player_progress.soul_shards_sacrificed:
		player_progress.soul_shards_sacrificed.append(shard_id)
		print("[GameState] Soul shard sacrificed: %s" % shard_id)

## Unlock a memory
func unlock_memory(memory_id: String) -> void:
	if memory_id not in player_progress.memories_unlocked:
		player_progress.memories_unlocked.append(memory_id)
		print("[GameState] Memory unlocked: %s" % memory_id)

## Mark realm as completed
func mark_realm_completed(realm: String) -> void:
	if realm not in player_progress.realms_completed:
		player_progress.realms_completed.append(realm)
		print("[GameState] Realm completed: %s" % realm)

## Check if realm is completed
func is_realm_completed(realm: String) -> bool:
	return realm in player_progress.realms_completed

## Update a setting
func set_setting(key: String, value) -> void:
	if key in settings:
		settings[key] = value
		print("[GameState] Setting '%s' changed to: %s" % [key, value])

## Get a setting
func get_setting(key: String, default = null):
	return settings.get(key, default)

## Start the game
func start_game() -> void:
	game_started = true
	total_playtime = 0.0
	print("[GameState] Game started")

## Get formatted playtime
func get_playtime_string() -> String:
	var hours = int(total_playtime) / 3600
	var minutes = (int(total_playtime) % 3600) / 60
	var seconds = int(total_playtime) % 60
	
	return "%02d:%02d:%02d" % [hours, minutes, seconds]

## Reset game to initial state
func reset_game() -> void:
	player_progress = {
		"character_level": 1,
		"health": 100,
		"max_health": 100,
		"chi": 50,
		"max_chi": 50,
		"karma": 0,
		"soul_shards_collected": [],
		"soul_shards_sacrificed": [],
		"memories_unlocked": [],
		"realms_completed": [],
		"inventory": {},
		"equipped_weapon": "bamboo_staff",
		"current_form": "humanoid",
	}
	
	current_realm = "between"
	current_level = 1
	total_playtime = 0.0
	is_game_paused = false
	game_started = false
	
	print("[GameState] Game reset to initial state")
