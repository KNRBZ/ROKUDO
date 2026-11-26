## SaveManager
## Handles game save/load persistence
##
## Save file format:
## {
##   "version": 1,
##   "timestamp": unix_timestamp,
##   "character": {...},
##   "world_state": {...},
##   "progression": {...}
## }

extends Node

class_name SaveManager

signal game_saved(save_name: String)
signal game_loaded(save_name: String)
signal save_error(error: String)

# Save file locations
const SAVE_DIR = "user://rokudo_saves/"
const SAVE_EXTENSION = ".json"
const CURRENT_SAVE_VERSION = 1

func _ready() -> void:
	# Create save directory if it doesn't exist
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_absolute(SAVE_DIR)
	
	print("[SaveManager] Ready - Save directory: %s" % SAVE_DIR)

## Save game to file
func save_game(save_slot: String = "autosave") -> bool:
	var save_data = _collect_save_data()
	var file_path = SAVE_DIR + save_slot + SAVE_EXTENSION
	
	# Convert to JSON
	var json_string = JSON.stringify(save_data)
	
	# Write to file
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		var error = "Failed to open file: %s" % file_path
		print("[SaveManager] ERROR: %s" % error)
		save_error.emit(error)
		return false
	
	file.store_string(json_string)
	print("[SaveManager] Game saved to: %s" % file_path)
	game_saved.emit(save_slot)
	
	return true

## Load game from file
func load_game(save_slot: String = "autosave") -> bool:
	var file_path = SAVE_DIR + save_slot + SAVE_EXTENSION
	
	# Check if file exists
	if not FileAccess.file_exists(file_path):
		var error = "Save file not found: %s" % file_path
		print("[SaveManager] ERROR: %s" % error)
		save_error.emit(error)
		return false
	
	# Read file
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		var error = "Failed to open save file: %s" % file_path
		print("[SaveManager] ERROR: %s" % error)
		save_error.emit(error)
		return false
	
	var json_string = file.get_as_text()
	
	# Parse JSON
	var json = JSON.new()
	var error = json.parse(json_string)
	if error != OK:
		var error_msg = "Failed to parse save file JSON"
		print("[SaveManager] ERROR: %s" % error_msg)
		save_error.emit(error_msg)
		return false
	
	var save_data = json.data
	
	# Validate version
	if save_data.get("version", 0) != CURRENT_SAVE_VERSION:
		print("[SaveManager] WARNING: Save file version mismatch")
	
	# Apply save data
	_apply_save_data(save_data)
	
	print("[SaveManager] Game loaded from: %s" % file_path)
	game_loaded.emit(save_slot)
	
	return true

## Collect current game state for saving
func _collect_save_data() -> Dictionary:
	var save_data = {
		"version": CURRENT_SAVE_VERSION,
		"timestamp": Time.get_ticks_msec(),
		"playtime": GameState.total_playtime,
		"character": {
			"level": GameState.player_progress.character_level,
			"health": GameState.player_progress.health,
			"max_health": GameState.player_progress.max_health,
			"chi": GameState.player_progress.chi,
			"max_chi": GameState.player_progress.max_chi,
			"form": GameState.player_progress.current_form,
			"position": GameState.player_progress.get("position", {}),
		},
		"world": {
			"current_realm": GameState.current_realm,
			"realms_completed": GameState.player_progress.realms_completed,
		},
		"progression": {
			"karma": GameState.player_progress.karma,
			"soul_shards_collected": GameState.player_progress.soul_shards_collected,
			"soul_shards_sacrificed": GameState.player_progress.soul_shards_sacrificed,
			"memories_unlocked": GameState.player_progress.memories_unlocked,
		},
		"inventory": GameState.player_progress.inventory,
		"equipment": {
			"equipped_weapon": GameState.player_progress.equipped_weapon,
		},
		"settings": GameState.settings,
	}
	
	return save_data

## Apply save data to game state
func _apply_save_data(save_data: Dictionary) -> void:
	# Validate data exists
	if not save_data:
		push_error("[SaveManager] Invalid save data")
		return
	
	# Apply character data
	if save_data.has("character"):
		var char_data = save_data.character
		GameState.player_progress.character_level = char_data.get("level", 1)
		GameState.player_progress.health = char_data.get("health", 100)
		GameState.player_progress.max_health = char_data.get("max_health", 100)
		GameState.player_progress.chi = char_data.get("chi", 50)
		GameState.player_progress.max_chi = char_data.get("max_chi", 50)
		GameState.player_progress.current_form = char_data.get("form", "humanoid")
	
	# Apply world state
	if save_data.has("world"):
		var world_data = save_data.world
		GameState.current_realm = world_data.get("current_realm", "between")
		GameState.player_progress.realms_completed = world_data.get("realms_completed", [])
	
	# Apply progression
	if save_data.has("progression"):
		var prog_data = save_data.progression
		GameState.player_progress.karma = prog_data.get("karma", 0)
		GameState.player_progress.soul_shards_collected = prog_data.get("soul_shards_collected", [])
		GameState.player_progress.soul_shards_sacrificed = prog_data.get("soul_shards_sacrificed", [])
		GameState.player_progress.memories_unlocked = prog_data.get("memories_unlocked", [])
	
	# Apply inventory
	if save_data.has("inventory"):
		GameState.player_progress.inventory = save_data.inventory
	
	# Apply equipment
	if save_data.has("equipment"):
		var equip_data = save_data.equipment
		GameState.player_progress.equipped_weapon = equip_data.get("equipped_weapon", "bamboo_staff")
	
	# Apply settings
	if save_data.has("settings"):
		GameState.settings = save_data.settings

## Delete save file
func delete_save(save_slot: String) -> bool:
	var file_path = SAVE_DIR + save_slot + SAVE_EXTENSION
	
	var dir = DirAccess.open(SAVE_DIR)
	if dir:
		var error = dir.remove(file_path)
		if error == OK:
			print("[SaveManager] Save deleted: %s" % save_slot)
			return true
	
	print("[SaveManager] Failed to delete save: %s" % save_slot)
	return false

## List all save files
func get_save_files() -> Array:
	var saves = []
	var dir = DirAccess.open(SAVE_DIR)
	
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			if file_name.ends_with(SAVE_EXTENSION):
				saves.append(file_name.trim_suffix(SAVE_EXTENSION))
			file_name = dir.get_next()
	
	return saves

## Check if save file exists
func save_exists(save_slot: String) -> bool:
	var file_path = SAVE_DIR + save_slot + SAVE_EXTENSION
	return FileAccess.file_exists(file_path)

## Get save file info
func get_save_info(save_slot: String) -> Dictionary:
	var file_path = SAVE_DIR + save_slot + SAVE_EXTENSION
	
	if not FileAccess.file_exists(file_path):
		return {}
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {}
	
	var json = JSON.new()
	json.parse(file.get_as_text())
	var save_data = json.data
	
	return {
		"name": save_slot,
		"timestamp": save_data.get("timestamp", 0),
		"playtime": save_data.get("playtime", 0),
		"level": save_data.get("character", {}).get("level", 1),
		"realm": save_data.get("world", {}).get("current_realm", "between"),
	}
