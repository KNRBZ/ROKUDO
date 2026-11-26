## EnemyBase
## Base class for all enemies
##
## Provides:
## - Health and damage system
## - Animation management
## - Basic AI behavior
## - Collision detection

extends CharacterBody2D

class_name EnemyBase

signal health_changed(new_health: int)
signal died

# Stats
var max_health: int = 30
var health: int = 30
var attack_damage: int = 10
var defense: int = 0
var speed: float = 100.0

# State
var is_dead: bool = false
var is_attacking: bool = false
var invulnerable: bool = false

# References
var animated_sprite: AnimatedSprite2D = null
var collision_shape: CollisionShape2D = null
var player: Player = null

# Behavior
var detection_range: float = 300.0
var attack_range: float = 50.0
var current_target_distance: float = 0.0
var state: String = "patrol"  # patrol, alert, attacking, dead

func _ready() -> void:
	_setup_references()
	_find_player()
	
	print("[EnemyBase] Ready - Health: %d, Attack: %d" % [health, attack_damage])

func _setup_references() -> void:
	animated_sprite = $AnimatedSprite2D if has_node("AnimatedSprite2D") else null
	collision_shape = $CollisionShape2D if has_node("CollisionShape2D") else null

func _find_player() -> void:
	# Try to find player in scene
	player = get_tree().get_first_child_in_group("player") as Player
	if player == null:
		# Fallback: search by name
		player = get_tree().root.find_child("Player", true, false) as Player

func _physics_process(delta: float) -> void:
	if is_dead or player == null:
		return
	
	# Update distance to player
	current_target_distance = global_position.distance_to(player.global_position)
	
	# AI behavior based on state
	match state:
		"patrol":
			_behavior_patrol(delta)
		"alert":
			_behavior_alert(delta)
		"attacking":
			_behavior_attacking(delta)

## Patrol behavior
func _behavior_patrol(delta: float) -> void:
	# Check if player is detected
	if current_target_distance < detection_range:
		state = "alert"
		print("[EnemyBase] Enemy detected player!")
		return
	
	# Simple patrol: move in a direction
	velocity = Vector2.RIGHT.rotated(randf() * TAU) * speed * 0.5
	move_and_slide()

## Alert behavior
func _behavior_alert(delta: float) -> void:
	# Check if player left detection range
	if current_target_distance > detection_range * 1.5:
		state = "patrol"
		return
	
	# Chase player if not in attack range
	if current_target_distance > attack_range:
		var direction_to_player = (player.global_position - global_position).normalized()
		velocity = direction_to_player * speed
		move_and_slide()
	else:
		state = "attacking"

## Attacking behavior
func _behavior_attacking(delta: float) -> void:
	# Check if player is still in range
	if current_target_distance > attack_range * 2:
		state = "alert"
		return
	
	# Attack player
	if not is_attacking:
		attack_player()

## Attack the player
func attack_player() -> void:
	if is_attacking or player == null:
		return
	
	is_attacking = true
	print("[EnemyBase] Attacking player!")
	
	# Deal damage to player
	player.take_damage(attack_damage)
	
	# Wait before next attack
	await get_tree().create_timer(1.0).timeout
	is_attacking = false

## Take damage
func take_damage(damage: int) -> void:
	if invulnerable or is_dead:
		return
	
	# Apply damage (defense reduces damage)
	var actual_damage = max(1, damage - defense)
	health -= actual_damage
	health_changed.emit(health)
	
	# Apply invulnerability
	invulnerable = true
	await get_tree().create_timer(0.2).timeout
	invulnerable = false
	
	print("[EnemyBase] Took %d damage (Health: %d/%d)" % [actual_damage, health, max_health])
	
	# Check if dead
	if health <= 0:
		die()

## Die
func die() -> void:
	is_dead = true
	state = "dead"
	
	print("[EnemyBase] Enemy died!")
	
	# Stop movement
	velocity = Vector2.ZERO
	
	# Play death animation (if available)
	if animated_sprite and animated_sprite.sprite_frames:
		if animated_sprite.sprite_frames.has_animation("death"):
			animated_sprite.play("death")
			await animated_sprite.animation_finished
	
	# Emit signal
	died.emit()
	
	# Queue for deletion
	await get_tree().create_timer(0.5).timeout
	queue_free()

## Get remaining health percentage
func get_health_percentage() -> float:
	return float(health) / float(max_health)

## Set up enemy stats from definition (for different enemy types)
func setup_from_definition(definition: Dictionary) -> void:
	max_health = definition.get("max_health", 30)
	health = max_health
	attack_damage = definition.get("attack_damage", 10)
	defense = definition.get("defense", 0)
	speed = definition.get("speed", 100.0)
	detection_range = definition.get("detection_range", 300.0)
	attack_range = definition.get("attack_range", 50.0)
	
	print("[EnemyBase] Configured from definition: Health=%d, Damage=%d" % [max_health, attack_damage])
