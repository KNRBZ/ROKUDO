## CombatManager
## Handles combat interactions between entities (player, enemies)
##
## Responsibilities:
## - Attack resolution
## - Damage calculation
## - Hit detection
## - Hitstop effects
## - Feedback (screen shake, particles)

extends Node

class_name CombatManager

signal hit_detected(attacker: Node, target: Node, damage: int)
signal critical_hit(attacker: Node, target: Node, damage: int)

# Combat tuning
var base_attack_damage: float = 10.0
var base_crit_chance: float = 0.15
var base_crit_multiplier: float = 1.5

# Hitstop effect
var hitstop_duration: float = 0.1
var hitstop_enabled: bool = true

func _ready() -> void:
	print("[CombatManager] Ready")

## Execute attack - returns actual damage dealt
func execute_attack(
	attacker: Node,
	target: Node,
	damage: int = -1,
	is_heavy: bool = false
) -> int:
	
	if damage < 0:
		damage = int(base_attack_damage)
	
	# Heavy attacks do more damage
	if is_heavy:
		damage = int(damage * 1.5)
	
	# Check for critical hit
	var is_critical = randf() < base_crit_chance
	if is_critical:
		damage = int(damage * base_crit_multiplier)
	
	# Apply to target
	if target.has_method("take_damage"):
		target.take_damage(damage)
	
	# Emit signal
	hit_detected.emit(attacker, target, damage)
	if is_critical:
		critical_hit.emit(attacker, target, damage)
	
	# Apply effects
	_apply_hit_effects(attacker, target, damage)
	
	print("[CombatManager] Hit - Damage: %d%s" % [
		damage,
		" (CRITICAL)" if is_critical else ""
	])
	
	return damage

## Apply visual/audio effects on hit
func _apply_hit_effects(attacker: Node, target: Node, damage: int) -> void:
	# Hitstop
	if hitstop_enabled:
		_apply_hitstop()
	
	# Screen shake
	_apply_screen_shake(target, damage)
	
	# Audio feedback
	_play_hit_sound(damage)

## Apply hitstop effect (freeze time briefly)
func _apply_hitstop() -> void:
	var original_physics = Engine.physics_ticks_per_second
	Engine.physics_ticks_per_second = 1  # Effectively pauses physics
	
	await get_tree().create_timer(hitstop_duration).timeout
	Engine.physics_ticks_per_second = original_physics

## Apply screen shake on hit
func _apply_screen_shake(target: Node, damage: int) -> void:
	# Find camera in scene
	var camera: CameraController = null
	for node in get_tree().get_root().get_children():
		if node.has_node("Camera2D"):
			var cam = node.get_node("Camera2D") as CameraController
			if cam:
				camera = cam
				break
	
	if camera:
		# Shake intensity based on damage
		var shake_intensity = clampf(damage / 20.0, 0.1, 0.5)
		camera.apply_shake(shake_intensity, 0.1)

## Play hit sound
func _play_hit_sound(damage: int) -> void:
	# Find audio manager
	var audio_manager: AudioManager = null
	for node in get_tree().get_root().get_children():
		if node is AudioManager:
			audio_manager = node
			break
	
	if audio_manager:
		audio_manager.play_sfx("hit_impact")

## Check if two entities can collide in combat
func can_collide(attacker: Node, target: Node) -> bool:
	# Simple check: different types (player vs enemy)
	var attacker_is_player = attacker.is_in_group("player")
	var target_is_player = target.is_in_group("player")
	
	# Players don't hit players, enemies don't hit enemies
	return attacker_is_player != target_is_player

## Get damage multiplier for attack type
func get_attack_multiplier(attack_type: String) -> float:
	match attack_type:
		"light":
			return 1.0
		"heavy":
			return 1.5
		"special":
			return 2.0
		"critical":
			return base_crit_multiplier
		_:
			return 1.0

## Calculate effective damage with modifiers
func calculate_effective_damage(
	base_damage: int,
	attacker_stats: Dictionary = {},
	target_stats: Dictionary = {}
) -> int:
	
	var damage = float(base_damage)
	
	# Apply attacker bonuses
	if attacker_stats.has("attack_bonus"):
		damage *= (1.0 + attacker_stats.attack_bonus)
	
	# Apply target resistance
	if target_stats.has("defense"):
		damage -= target_stats.defense
	
	# Ensure minimum damage
	damage = max(1.0, damage)
	
	return int(damage)

## Check if attack lands (hit/miss system - future feature)
func does_attack_hit() -> bool:
	# Placeholder: all attacks currently hit
	# Future: add accuracy/dodge stats
	return true

## Apply knockback to target
func apply_knockback(target: Node, direction: Vector2, force: float = 100.0) -> void:
	if target.has_method("set_movement"):
		target.set_movement(direction.normalized() * force, false)

## Enable/disable hitstop effects
func set_hitstop_enabled(enabled: bool) -> void:
	hitstop_enabled = enabled
	print("[CombatManager] Hitstop %s" % ("enabled" if enabled else "disabled"))
