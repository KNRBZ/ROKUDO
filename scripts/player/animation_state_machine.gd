## AnimationStateMachine
## Manages player character animation states and transitions
##
## States:
## - idle: Character not moving
## - walk: Character walking
## - run: Character sprinting
## - light_attack: Light attack animation
## - heavy_attack: Heavy attack animation
## - dash: Dodge/dash animation
## - hurt: Take damage animation
## - death: Death animation
## - transform: Humanoid <-> Tanuki transformation
## - jump: Jump animation
## - land: Landing animation

extends Node

class_name AnimationStateMachine

signal state_changed(new_state: String)
signal animation_finished

# References
var player: Player = null
var animated_sprite: AnimatedSprite2D = null

# State tracking
var current_state: String = "idle"
var previous_state: String = "idle"
var is_transitioning: bool = false

# Animation mapping (will need actual animations in assets)
var state_animations: Dictionary = {
	"idle": "idle",
	"walk": "walk",
	"run": "run",
	"light_attack": "attack_light",
	"heavy_attack": "attack_heavy",
	"dash": "dash",
	"hurt": "hurt",
	"death": "death",
	"transform": "transform",
	"jump": "jump",
	"land": "land",
}

func _ready() -> void:
	player = get_parent() as Player
	animated_sprite = player.get_node("AnimatedSprite2D") if player else null
	
	if animated_sprite:
		animated_sprite.animation_finished.connect(_on_animation_finished)
	
	print("[AnimationStateMachine] Ready")

func _process(_delta: float) -> void:
	if not player or not animated_sprite or is_transitioning:
		return
	
	# Update state based on player state
	_update_state_from_player()

## Update state based on player activity
func _update_state_from_player() -> void:
	var target_state = "idle"
	
	# Determine state from player input/activity
	if player.health <= 0:
		target_state = "death"
	elif player.is_transforming:
		target_state = "transform"
	elif player.is_attacking:
		target_state = "light_attack"  # Could be heavy_attack
	else:
		var velocity_length = player.current_velocity.length()
		if velocity_length > player.sprint_speed * 0.8:
			target_state = "run"
		elif velocity_length > 0:
			target_state = "walk"
		else:
			target_state = "idle"
	
	if target_state != current_state:
		set_state(target_state)

## Trigger a specific animation state
func trigger_state(state: String) -> void:
	if state not in state_animations:
		push_warning("[AnimationStateMachine] Unknown state: %s" % state)
		return
	
	set_state(state)

## Set animation state
func set_state(new_state: String) -> void:
	if new_state == current_state or not state_animations.has(new_state):
		return
	
	previous_state = current_state
	current_state = new_state
	
	# Update animation
	if animated_sprite:
		var animation_name = state_animations[new_state]
		
		# Handle direction-based animations
		animated_sprite.animation = animation_name
		animated_sprite.play()
	
	state_changed.emit(new_state)
	print("[AnimationStateMachine] State changed to: %s" % new_state)

## Called when animation finishes
func _on_animation_finished() -> void:
	# Return to idle if not looping
	if current_state in ["light_attack", "heavy_attack", "hurt", "dash", "jump", "land"]:
		set_state("idle")
	
	animation_finished.emit()

## Update animation based on movement direction
func update_direction(direction: Vector2) -> void:
	if direction.length() == 0:
		return
	
	# Update sprite facing direction
	if animated_sprite:
		if direction.x < 0:
			animated_sprite.flip_h = true
		elif direction.x > 0:
			animated_sprite.flip_h = false
	
	# Could also handle 8-directional animations here
	# For now, just update flip

## Get current animation name
func get_current_animation() -> String:
	return state_animations.get(current_state, "idle")

## Get current state
func get_state() -> String:
	return current_state

## Check if in specific state
func is_state(state: String) -> bool:
	return current_state == state

## Check if transitioning
func is_transitioning_state() -> bool:
	return is_transitioning
