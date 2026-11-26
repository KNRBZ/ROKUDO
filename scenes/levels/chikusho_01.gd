# First playable level - Chikushō Forest
# This scene demonstrates the complete vertical slice with player, enemies, and environment

extends Node2D

class_name ChikushoLevel

@onready var tilemap = $TileMap
@onready var player = $Player
@onready var parallax_bg = $ParallaxBackground
@onready var enemies_container = $Enemies

# Player spawn position
const PLAYER_SPAWN = Vector2(512, 288)

# Enemy spawns
var enemy_spawns = [
	{"position": Vector2(300, 200), "type": "kitsune", "count": 2},
	{"position": Vector2(700, 250), "type": "jorogumo", "count": 1},
	{"position": Vector2(400, 400), "type": "kitsune", "count": 1},
]

# Boss spawn
const BOSS_SPAWN = Vector2(900, 150)

func _ready():
	# Initialize parallax scrolling
	setup_parallax()
	
	# Spawn player
	spawn_player()
	
	# Spawn enemies for vertical slice
	spawn_enemies()
	
	# Spawn boss
	spawn_boss()
	
	# Connect signals
	player.died.connect(_on_player_died)
	GameState.level_started.emit("chikusho_01")

func setup_parallax() -> void:
	# Configure parallax layers for depth effect
	parallax_bg.scroll_offset = Vector2.ZERO
	
	# Layers scroll at different speeds to create parallax effect
	# Layer 0 (background): slow scroll
	# Layer 1 (mid): medium scroll
	# Layer 2 (foreground): fast scroll
	var layers = parallax_bg.get_children()
	for i in range(layers.size()):
		if layers[i] is ParallaxLayer:
			layers[i].motion_mirroring = Vector2(1024, 0)  # Seamless horizontal scrolling

func spawn_player() -> void:
	if player:
		player.global_position = PLAYER_SPAWN
		player.reset()

func spawn_enemies() -> void:
	# Clear existing enemies
	for child in enemies_container.get_children():
		child.queue_free()
	
	# Spawn new enemies from spawn data
	for spawn_data in enemy_spawns:
		for i in range(spawn_data["count"]):
			var enemy = _create_enemy(spawn_data["type"])
			if enemy:
				var offset = Vector2(randf_range(-30, 30), randf_range(-30, 30))
				enemy.global_position = spawn_data["position"] + offset
				enemies_container.add_child(enemy)
				
				# Connect enemy signals
				enemy.died.connect(_on_enemy_died.bindv([enemy]))

func _create_enemy(enemy_type: String) -> Node2D:
	match enemy_type:
		"kitsune":
			return create_kitsune()
		"jorogumo":
			return create_jorogumo()
	return null

func create_kitsune() -> Node2D:
	# Create a Kitsune enemy instance
	var kitsune = EnemyBase.new()
	kitsune.name = "Kitsune"
	
	var definition = {
		"type": "kitsune",
		"health": 30,
		"damage": 8,
		"speed": 100,
		"detection_range": 250,
		"attack_range": 60,
	}
	kitsune.setup_from_definition(definition)
	return kitsune

func create_jorogumo() -> Node2D:
	# Create a Jorōgumo enemy instance
	var jorogumo = EnemyBase.new()
	jorogumo.name = "Jorogumo"
	
	var definition = {
		"type": "jorogumo",
		"health": 40,
		"damage": 10,
		"speed": 80,
		"detection_range": 280,
		"attack_range": 70,
	}
	jorogumo.setup_from_definition(definition)
	return jorogumo

func spawn_boss() -> void:
	# Spawn Kappa boss at designated location
	var boss = KappaBoss.new()
	boss.name = "Kappa"
	boss.global_position = BOSS_SPAWN
	enemies_container.add_child(boss)
	boss.died.connect(_on_boss_died)

func _on_enemy_died(enemy: Node2D) -> void:
	# Handle enemy defeat
	enemy.queue_free()
	
	# Award player experience/resources
	if player:
		player.gain_experience(50)
		# Spawn loot here

func _on_boss_died() -> void:
	# Boss defeated - level complete
	GameState.level_completed.emit("chikusho_01")
	
	# Could transition to next level
	await get_tree().create_timer(2.0).timeout
	if SceneManager:
		SceneManager.load_scene("res://scenes/main/main.tscn")

func _on_player_died() -> void:
	# Player defeated - show game over
	GameState.game_over.emit()
	await get_tree().create_timer(2.0).timeout
	if SceneManager:
		SceneManager.load_scene("res://scenes/main/main.tscn")

func _process(delta: float) -> void:
	# Update camera to follow player
	if player:
		var camera = get_viewport().get_camera_2d()
		if camera:
			camera.global_position = player.global_position
