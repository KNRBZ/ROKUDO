# Kappa Boss - First major encounter
# Boss behavior: Multiple attack patterns, phases, water magic attacks

extends Node2D

class_name KappaBoss

signal died
signal phase_changed(phase: int)

@export var max_health: float = 200.0
@export var damage: float = 15.0
@export var speed: float = 80.0

var health: float
var is_dead: bool = false
var current_phase: int = 1
var phase_threshold: float = 0.66  # Phase 2 at 66%, Phase 3 at 33%

var attack_timer: float = 0.0
var attack_cooldown: float = 2.0
var invulnerable: bool = false
var invulnerable_timer: float = 0.0

# Reference to player
var player: Node2D = null

# Behavior state
var state: String = "idle"  # idle, attacking, charging, hurt

func _ready():
	health = max_health
	find_player()

func _process(delta: float) -> void:
	if is_dead or not player:
		return
	
	# Update invulnerability
	if invulnerable:
		invulnerable_timer -= delta
		if invulnerable_timer <= 0:
			invulnerable = false
	
	# Update state machine
	match state:
		"idle":
			_update_idle(delta)
		"attacking":
			_update_attacking(delta)
		"charging":
			_update_charging(delta)
		"hurt":
			_update_hurt(delta)
	
	# Check for phase changes
	_check_phase_change()

func _update_idle(delta: float) -> void:
	# Move toward player
	var direction = (player.global_position - global_position).normalized()
	global_position += direction * speed * delta
	
	# Check if in range to attack
	var distance_to_player = global_position.distance_to(player.global_position)
	if distance_to_player < 100:
		attack_timer += delta
		if attack_timer >= attack_cooldown:
			attack_timer = 0.0
			_choose_attack()

func _choose_attack() -> void:
	# Different attack patterns based on phase
	var attack_choice = randi() % 3
	
	match current_phase:
		1:
			# Phase 1: Magic attacks
			if attack_choice == 0:
				_attack_magic()
			else:
				_attack_claw()
		2:
			# Phase 2: More aggressive
			if attack_choice == 0:
				_attack_magic()
			elif attack_choice == 1:
				_attack_claw()
			else:
				_charge_attack()
		3:
			# Phase 3: Most aggressive
			if attack_choice == 0:
				_charge_attack()
			else:
				_attack_magic()
				_attack_claw()

func _attack_magic() -> void:
	state = "attacking"
	# Create water magic projectiles
	var projectile_count = 3 + current_phase
	for i in range(projectile_count):
		var angle = (TAU / projectile_count) * i + randf_range(-0.2, 0.2)
		var direction = Vector2(cos(angle), sin(angle))
		# Spawn projectile here (would need projectile system)

func _attack_claw() -> void:
	state = "attacking"
	# Melee claw attack - damage player if in range
	var distance = global_position.distance_to(player.global_position)
	if distance < 80:
		player.take_damage(damage)
	
	await get_tree().create_timer(0.5).timeout
	state = "idle"

func _charge_attack() -> void:
	state = "charging"
	attack_cooldown = 3.0
	
	# Charge at player
	var direction = (player.global_position - global_position).normalized()
	var charge_speed = speed * 2.0
	var charge_time = 1.5
	var elapsed = 0.0
	
	while elapsed < charge_time and not is_dead:
		global_position += direction * charge_speed * get_physics_process_delta_time()
		elapsed += get_physics_process_delta_time()
		await get_tree().process_frame
	
	# Check collision with player
	if global_position.distance_to(player.global_position) < 80:
		player.take_damage(damage * 1.5)
	
	state = "idle"
	attack_cooldown = 2.0

func _update_attacking(delta: float) -> void:
	# Update attacking state (animation would go here)
	pass

func _update_charging(delta: float) -> void:
	# Update charging state (animation would go here)
	pass

func _update_hurt(delta: float) -> void:
	# Recovery from being hit
	await get_tree().create_timer(0.3).timeout
	state = "idle"

func _check_phase_change() -> void:
	var health_ratio = health / max_health
	var new_phase = 1
	
	if health_ratio < 0.33:
		new_phase = 3
	elif health_ratio < 0.66:
		new_phase = 2
	
	if new_phase != current_phase:
		current_phase = new_phase
		phase_changed.emit(current_phase)
		attack_cooldown = max(1.0, attack_cooldown - 0.5)  # Faster attacks in later phases

func take_damage(damage_amount: float) -> void:
	if invulnerable or is_dead:
		return
	
	health -= damage_amount
	state = "hurt"
	invulnerable = true
	invulnerable_timer = 0.5
	
	# Screen shake effect
	if AudioManager:
		AudioManager.screenshake(damage_amount / 10.0)
	
	# Death check
	if health <= 0:
		die()

func die() -> void:
	is_dead = true
	state = "dead"
	# Play death animation
	await get_tree().create_timer(1.0).timeout
	died.emit()

func find_player() -> void:
	player = get_tree().get_first_node_in_group("player")
	if not player:
		# Fallback: search in scene
		player = get_parent().find_child("Player", true, false)

func _on_player_in_range() -> void:
	if state == "idle":
		state = "attacking"
