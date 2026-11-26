# Scene initialization and setup script
# Creates the complete level 1 scene with all systems initialized

extends Node2D

@onready var camera = $Camera2D
@onready var player = $Player
@onready var hud = $UI/HUD

# Level data
var level_name = "Chikushō - First Forest"
var level_complete = false

func _ready():
	print("═".repeat(60))
	print("ROKUDŌ - PHASE 2 VERTICAL SLICE - LEVEL 1 STARTING")
	print("═".repeat(60))
	
	# Verify all systems are initialized
	verify_systems()
	
	# Setup level
	setup_level()
	
	# Start music
	if AudioManager:
		AudioManager.play_music("chikusho_theme", -10.0)
	
	print("✓ Level 1 fully initialized and ready to play!")
	print("")

func verify_systems() -> void:
	print("\n📋 System Verification:")
	
	# Check core systems - systems is a local variable
	var systems_to_check = [
		{"name": "GameState", "node": GameState},
		{"name": "InputHandler", "node": InputHandler},
		{"name": "AudioManager", "node": AudioManager},
		{"name": "CombatManager", "node": CombatManager},
		{"name": "SaveManager", "node": SaveManager},
		{"name": "SceneManager", "node": SceneManager},
	]
	
	for system in systems_to_check:
		if system["node"]:
			print("  ✓ %s: OK" % system["name"])
		else:
			print("  ✗ %s: MISSING" % system["name"])

func setup_level() -> void:
	print("\n🎮 Level Setup:")
	
	# Initialize player
	if player:
		player.global_position = Vector2(512, 288)
		player.reset()
		print("  ✓ Player spawned at (512, 288)")
	
	# Initialize camera
	if camera:
		camera.global_position = player.global_position
		camera.zoom = Vector2(1.5, 1.5)
		print("  ✓ Camera positioned and zoomed")
	
	# Initialize HUD
	if hud:
		hud.setup()
		print("  ✓ HUD initialized")
	
	# Emit level started signal
	GameState.level_started.emit("level_01")
	print("  ✓ Level started signal emitted")

func _process(delta: float) -> void:
	# Update camera to follow player
	if camera and player:
		var target_pos = player.global_position
		camera.global_position = camera.global_position.lerp(target_pos, 0.1)
	
	# Check level completion
	if not level_complete:
		check_level_complete()

func check_level_complete() -> void:
	# Level complete when boss is defeated
	# (This would be connected to boss defeat signal)
	pass

func _on_player_died() -> void:
	print("💀 Player defeated!")
	await get_tree().create_timer(2.0).timeout
	if SceneManager:
		SceneManager.load_scene("res://scenes/main/main.tscn")

func _on_level_complete() -> void:
	print("✨ Level complete!")
	level_complete = true
	await get_tree().create_timer(2.0).timeout
	if SceneManager:
		SceneManager.load_scene("res://scenes/main/main.tscn")
