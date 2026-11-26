## MovementController
## Handles player movement input and physics
##
## Integrates with:
## - InputHandler (touch input)
## - Player (movement state)
## - AnimationStateMachine (animation updates)

extends Node

class_name MovementController

var player: Player = null
var input_handler: InputHandler = null
var animation_state_machine: AnimationStateMachine = null

# Movement variables
var current_direction: Vector2 = Vector2.ZERO
var is_sprinting: bool = false

# Physics
var gravity: float = 800.0
var is_grounded: bool = true

func _ready() -> void:
	# Get references
	player = get_parent() as Player
	
	# Find InputHandler (should be in scene tree)
	for node in get_tree().get_root().get_children():
		if node is InputHandler:
			input_handler = node
			break
	
	# Get animation state machine from parent
	if player:
		for child in player.get_children():
			if child is AnimationStateMachine:
				animation_state_machine = child
				break
	
	# Connect input signals
	if input_handler:
		input_handler.movement_input.connect(_on_movement_input)
		input_handler.attack_input.connect(_on_attack_input)
		input_handler.heavy_attack_input.connect(_on_heavy_attack_input)
		input_handler.dash_input.connect(_on_dash_input)
		input_handler.transform_input.connect(_on_transform_input)
		input_handler.special_input.connect(_on_special_input)
		input_handler.interact_input.connect(_on_interact_input)
	
	print("[MovementController] Ready")

func _physics_process(_delta: float) -> void:
	if not player or GameState.is_game_paused:
		return
	
	# Apply movement
	player.set_movement(current_direction, is_sprinting)
	
	# Update animation direction
	if animation_state_machine and current_direction.length() > 0:
		animation_state_machine.update_direction(current_direction)

## Handle movement input from touchscreen
func _on_movement_input(direction: Vector2) -> void:
	current_direction = direction
	
	# Determine if sprinting (secondary button could trigger, or just speed threshold)
	is_sprinting = direction.length() > 0.5

## Handle light attack input
func _on_attack_input() -> void:
	if player:
		player.attack(false)

## Handle heavy attack input
func _on_heavy_attack_input() -> void:
	if player:
		player.attack(true)

## Handle dash input
func _on_dash_input() -> void:
	if player:
		player.dash(current_direction if current_direction.length() > 0 else player.get_direction())

## Handle transform input
func _on_transform_input() -> void:
	if player:
		player.transform()

## Handle special ability input
func _on_special_input() -> void:
	# Placeholder for special abilities (Yin/Yang abilities, etc.)
	print("[MovementController] Special ability triggered")

## Handle interact input
func _on_interact_input() -> void:
	# Placeholder for interactions (NPCs, objects, etc.)
	print("[MovementController] Interact triggered")

## Stop movement
func stop_movement() -> void:
	current_direction = Vector2.ZERO
	if player:
		player.stop_movement()

## Get current movement direction
func get_direction() -> Vector2:
	return current_direction

## Set is_sprinting
func set_sprinting(sprinting: bool) -> void:
	is_sprinting = sprinting
