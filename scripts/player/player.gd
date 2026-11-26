## Player
## Main player character node
##
## Responsibilities:
## - Character state (health, chi, stats)
## - Animation management
## - Form switching (humanoid/tanuki)
## - Ability execution
##
## This node requires:
## - AnimatedSprite2D child for rendering
## - CollisionShape2D child for collision
## - MovementController script
## - AnimationStateMachine script

extends CharacterBody2D

class_name Player

signal health_changed(new_health: int)
signal chi_changed(new_chi: int)
signal died
signal form_changed(new_form: String)
signal ability_used(ability_name: String)

# Character stats
var max_health: int = 100
var health: int = 100
var max_chi: int = 50
var chi: int = 50

# Forms
var current_form: String = "humanoid"  # humanoid or tanuki
var is_transforming: bool = false
const HUMANOID_FORM = "humanoid"
const TANUKI_FORM = "tanuki"

# Movement
var current_velocity: Vector2 = Vector2.ZERO
var speed: float = 200.0
var sprint_speed: float = 300.0
var is_sprinting: bool = false

# Combat state
var is_attacking: bool = false
var invulnerable: bool = false
var invulnerable_timer: float = 0.0
const INVULNERABLE_DURATION: float = 0.2

# References
var animated_sprite: AnimatedSprite2D = null
var collision_shape: CollisionShape2D = null
var movement_controller: Node = null
var animation_state_machine: Node = null

# Animation
var animation_direction: Vector2 = Vector2.RIGHT
var last_direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	_setup_references()
	_initialize_stats()
	_connect_signals()
	
	print("[Player] Ready - Health: %d, Chi: %d" % [health, chi])

func _setup_references() -> void:
	# Get references to child nodes
	animated_sprite = $AnimatedSprite2D if has_node("AnimatedSprite2D") else null
	collision_shape = $CollisionShape2D if has_node("CollisionShape2D") else null
	
	# Get script references
	for child in get_children():
		if child.has_meta("MovementController"):
			movement_controller = child
		elif child.has_meta("AnimationStateMachine"):
			animation_state_machine = child
	
	if animated_sprite == null:
		push_error("[Player] AnimatedSprite2D not found!")
	if collision_shape == null:
		push_error("[Player] CollisionShape2D not found!")

func _initialize_stats() -> void:
	# Load from GameState
	health = GameState.get_player_health()
	max_health = GameState.player_progress.max_health
	chi = GameState.get_player_chi()
	max_chi = GameState.player_progress.max_chi
	current_form = GameState.player_progress.current_form

func _connect_signals() -> void:
	# Connect to GameState signals
	GameState.game_paused.connect(_on_game_paused)
	GameState.game_resumed.connect(_on_game_resumed)

func _physics_process(delta: float) -> void:
	if GameState.is_game_paused:
		return
	
	# Update invulnerability timer
	if invulnerable:
		invulnerable_timer -= delta
		if invulnerable_timer <= 0:
			invulnerable = false
	
	# Update animation direction
	if current_velocity.length() > 0:
		last_direction = current_velocity.normalized()
	
	# Update velocity for physics
	velocity = current_velocity

## Update player movement
func set_movement(direction: Vector2, is_sprint: bool = false) -> void:
	animation_direction = direction
	is_sprinting = is_sprint
	
	var target_speed = sprint_speed if is_sprint else speed
	current_velocity = direction * target_speed

## Stop movement
func stop_movement() -> void:
	current_velocity = Vector2.ZERO

## Get current direction
func get_direction() -> Vector2:
	return last_direction

## Apply damage to player
func take_damage(amount: int) -> void:
	if invulnerable or health <= 0:
		return
	
	# Apply damage
	var actual_damage = max(1, amount)
	health -= actual_damage
	health_changed.emit(health)
	
	# Update GameState
	GameState.update_player_health(health)
	
	# Apply invulnerability frames
	apply_invulnerability()
	
	# Trigger hurt animation
	if animation_state_machine:
		animation_state_machine.trigger_state("hurt")
	
	# Camera shake
	if has_node("/root/Main/Camera2D"):
		var camera = get_node("/root/Main/Camera2D") as CameraController
		if camera:
			camera.apply_shake(0.3, 0.1)
	
	print("[Player] Took %d damage (Health: %d/%d)" % [actual_damage, health, max_health])
	
	# Check if dead
	if health <= 0:
		die()

## Heal player
func heal(amount: int) -> void:
	var old_health = health
	health = mini(health + amount, max_health)
	health_changed.emit(health)
	GameState.update_player_health(health)
	
	print("[Player] Healed %d HP (Health: %d/%d)" % [health - old_health, health, max_health])

## Add chi energy
func add_chi(amount: int) -> void:
	var old_chi = chi
	chi = mini(chi + amount, max_chi)
	chi_changed.emit(chi)
	GameState.update_player_chi(chi)
	
	print("[Player] Gained %d Chi (Chi: %d/%d)" % [chi - old_chi, chi, max_chi])

## Consume chi for ability
func consume_chi(amount: int) -> bool:
	if chi < amount:
		return false
	
	chi -= amount
	chi_changed.emit(chi)
	GameState.update_player_chi(chi)
	
	print("[Player] Consumed %d Chi (Chi: %d/%d)" % [amount, chi, max_chi])
	return true

## Apply invulnerability (after hit)
func apply_invulnerability() -> void:
	invulnerable = true
	invulnerable_timer = INVULNERABLE_DURATION
	
	# Visual feedback (flashing sprite)
	if animated_sprite:
		animated_sprite.modulate = Color(1, 1, 1, 0.5)
		await get_tree().create_timer(INVULNERABLE_DURATION).timeout
		animated_sprite.modulate = Color(1, 1, 1, 1)

## Check if player is invulnerable
func is_invulnerable() -> bool:
	return invulnerable

## Attack action
func attack(heavy: bool = false) -> void:
	if is_attacking or is_transforming or health <= 0:
		return
	
	is_attacking = true
	
	var attack_type = "heavy_attack" if heavy else "light_attack"
	print("[Player] %s" % attack_type)
	
	# Trigger animation
	if animation_state_machine:
		animation_state_machine.trigger_state(attack_type)
	
	# Wait for animation
	await get_tree().create_timer(0.3).timeout
	is_attacking = false

## Dash/dodge action
func dash(direction: Vector2 = Vector2.RIGHT) -> void:
	if is_attacking or is_transforming or chi < 10:
		return
	
	if not consume_chi(10):
		return
	
	# Dash movement
	var dash_speed = 500.0
	var dash_duration = 0.3
	
	current_velocity = direction.normalized() * dash_speed
	
	if animation_state_machine:
		animation_state_machine.trigger_state("dash")
	
	# Audio feedback
	if has_node("/root/Main/AudioManager"):
		var audio_manager = get_node("/root/Main/AudioManager") as AudioManager
		if audio_manager:
			audio_manager.play_sfx("dash")
	
	await get_tree().create_timer(dash_duration).timeout
	current_velocity = Vector2.ZERO

## Transform between forms
func transform() -> void:
	if is_transforming or health <= 0:
		return
	
	if not consume_chi(5):
		return
	
	is_transforming = true
	
	# Change form
	current_form = TANUKI_FORM if current_form == HUMANOID_FORM else HUMANOID_FORM
	
	print("[Player] Transformed to: %s" % current_form)
	
	# Update animation
	if animation_state_machine:
		animation_state_machine.trigger_state("transform")
		await animation_state_machine.animation_finished
	
	# Update GameState
	GameState.player_progress.current_form = current_form
	form_changed.emit(current_form)
	
	is_transforming = false

## Get current form
func get_form() -> String:
	return current_form

## Check if humanoid form
func is_humanoid() -> bool:
	return current_form == HUMANOID_FORM

## Check if tanuki form
func is_tanuki() -> bool:
	return current_form == TANUKI_FORM

## Player dies
func die() -> void:
	print("[Player] Player died")
	
	# Stop movement
	current_velocity = Vector2.ZERO
	
	# Play death animation
	if animation_state_machine:
		animation_state_machine.trigger_state("death")
	
	# Emit signal
	died.emit()
	
	# Update GameState
	GameState.player_progress.health = 0

## Respawn player at position
func respawn(spawn_position: Vector2) -> void:
	global_position = spawn_position
	health = max_health
	chi = max_chi
	health_changed.emit(health)
	chi_changed.emit(chi)
	
	print("[Player] Respawned at %.0f, %.0f" % [spawn_position.x, spawn_position.y])

## Called when game is paused
func _on_game_paused() -> void:
	set_physics_process(false)

## Called when game is resumed
func _on_game_resumed() -> void:
	set_physics_process(true)

## Get current stats
func get_stats() -> Dictionary:
	return {
		"health": health,
		"max_health": max_health,
		"chi": chi,
		"max_chi": max_chi,
		"form": current_form,
		"position": global_position,
	}
