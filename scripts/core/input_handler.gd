## InputHandler
## Manages touchscreen input for iOS
## Handles virtual analog stick and action buttons
##
## Layout:
## ┌─────────────────────────────────────────┐
## │       Left: Analog Stick               Right: Action Buttons
## │       (Movement)                        (Attack, Dash, Special)
## └─────────────────────────────────────────┘

extends CanvasLayer

signal movement_input(direction: Vector2)
signal attack_input
signal heavy_attack_input
signal dash_input
signal special_input
signal transform_input
signal interact_input

class_name InputHandler

# Screen layout constants
const STICK_RADIUS: float = 60.0
const STICK_CENTER_OFFSET: float = 100.0
const BUTTON_SIZE: float = 70.0
const BUTTON_SPACING: float = 20.0

# Touch tracking
var touch_positions: Dictionary = {}  # touch_index -> Vector2
var stick_touch_id: int = -1
var last_movement: Vector2 = Vector2.ZERO

# UI references (created at runtime)
var stick_visual: ColorRect
var action_buttons: Dictionary = {}

# Input sensitivity
var stick_deadzone: float = 0.2
var stick_sensitivity: float = 1.0

func _ready() -> void:
	# Get viewport size
	var viewport_size = get_viewport().get_visible_rect().size
	
	# Create visual representation of controls
	_setup_ui()
	
	# Connect to input events
	set_process_unhandled_input(true)
	
	print("[InputHandler] Ready - Viewport: %.0fx%.0f" % [viewport_size.x, viewport_size.y])

func _setup_ui() -> void:
	# This creates visual placeholders for the input areas
	# In production, replace with proper UI sprites/textures
	
	var viewport_size = get_viewport().get_visible_rect().size
	
	# Left analog stick (placeholder)
	stick_visual = ColorRect.new()
	stick_visual.color = Color(0.3, 0.3, 0.3, 0.3)
	stick_visual.size = Vector2(STICK_RADIUS * 2, STICK_RADIUS * 2)
	stick_visual.position = Vector2(STICK_CENTER_OFFSET, viewport_size.y - STICK_CENTER_OFFSET - STICK_RADIUS)
	add_child(stick_visual)
	
	# Right side action buttons (placeholder positions)
	var button_names = ["attack", "heavy", "dash", "special", "transform", "interact"]
	var button_x_start = viewport_size.x - (BUTTON_SIZE + BUTTON_SPACING) * 3
	var button_y_start = viewport_size.y - BUTTON_SIZE - BUTTON_SPACING
	
	for i in range(button_names.size()):
		var button = ColorRect.new()
		button.color = Color(0.5, 0.5, 0.5, 0.3)
		button.size = Vector2(BUTTON_SIZE, BUTTON_SIZE)
		
		# Layout in 2x3 grid on right side
		var row = i / 3
		var col = i % 3
		button.position = Vector2(
			viewport_size.x - (col + 1) * (BUTTON_SIZE + BUTTON_SPACING),
			button_y_start - row * (BUTTON_SIZE + BUTTON_SPACING)
		)
		
		add_child(button)
		action_buttons[button_names[i]] = {
			"rect": Rect2(button.position, button.size),
			"button": button
		}
	
	# Note: These are debug visuals. Replace with proper UI system in production.

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch_event = event as InputEventScreenTouch
		
		if touch_event.pressed:
			_handle_touch_down(touch_event.index, touch_event.position)
		else:
			_handle_touch_up(touch_event.index, touch_event.position)
		
		get_tree().root.set_input_as_handled()
	
	elif event is InputEventScreenDrag:
		var drag_event = event as InputEventScreenDrag
		_handle_touch_drag(drag_event.index, drag_event.position)
		get_tree().root.set_input_as_handled()

func _handle_touch_down(touch_id: int, position: Vector2) -> void:
	touch_positions[touch_id] = position
	
	# Check if touch is on left side (movement stick)
	var stick_area = Rect2(
		stick_visual.position,
		stick_visual.size
	)
	
	if stick_area.has_point(position) and stick_touch_id == -1:
		stick_touch_id = touch_id
		return
	
	# Check if touch is on action buttons
	for button_name in action_buttons:
		var button_rect = action_buttons[button_name]["rect"]
		if button_rect.has_point(position):
			_emit_button_signal(button_name)
			return

func _handle_touch_up(touch_id: int, position: Vector2) -> void:
	touch_positions.erase(touch_id)
	
	if touch_id == stick_touch_id:
		stick_touch_id = -1
		last_movement = Vector2.ZERO
		movement_input.emit(Vector2.ZERO)

func _handle_touch_drag(touch_id: int, position: Vector2) -> void:
	touch_positions[touch_id] = position
	
	# Update stick movement
	if touch_id == stick_touch_id:
		var stick_center = stick_visual.position + stick_visual.size / 2
		var delta = (position - stick_center) / STICK_RADIUS
		
		# Apply deadzone
		if delta.length() < stick_deadzone:
			delta = Vector2.ZERO
		else:
			# Normalize to 0-1 range
			delta = delta.normalized() * minf(1.0, delta.length() - stick_deadzone) / (1.0 - stick_deadzone)
		
		delta *= stick_sensitivity
		
		if delta != last_movement:
			last_movement = delta
			movement_input.emit(delta)

func _emit_button_signal(button_name: String) -> void:
	match button_name:
		"attack":
			attack_input.emit()
		"heavy":
			heavy_attack_input.emit()
		"dash":
			dash_input.emit()
		"special":
			special_input.emit()
		"transform":
			transform_input.emit()
		"interact":
			interact_input.emit()

## Get current movement input
func get_movement() -> Vector2:
	return last_movement

## Set analog stick sensitivity
func set_stick_sensitivity(sensitivity: float) -> void:
	stick_sensitivity = clampf(sensitivity, 0.1, 2.0)
	print("[InputHandler] Stick sensitivity set to: %.1f" % stick_sensitivity)

## Set analog stick deadzone
func set_stick_deadzone(deadzone: float) -> void:
	stick_deadzone = clampf(deadzone, 0.0, 0.5)
	print("[InputHandler] Stick deadzone set to: %.2f" % stick_deadzone)
