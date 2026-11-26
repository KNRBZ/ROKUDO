## CameraController
## Manages dynamic camera follow, zoom, and boundaries
##
## Features:
## - Smooth follow of target (player)
## - Dynamic zoom based on context
## - Level boundary enforcement
## - Parallax background support

extends Camera2D

class_name CameraController

signal zoom_changed(new_zoom: float)

# Follow settings
var follow_target: Node2D = null
var follow_enabled: bool = true
var follow_speed: float = 5.0
var follow_distance: Vector2 = Vector2(0, -20)  # Offset from target

# Zoom settings
var base_zoom: float = 1.0
var min_zoom: float = 0.5
var max_zoom: float = 2.0
var zoom_speed: float = 2.0
var target_zoom: float = 1.0

# Level boundaries
var level_bounds: Rect2 = Rect2(0, 0, 1024, 576)
var enforce_bounds: bool = true

# Camera shake
var shake_intensity: float = 0.0
var max_shake_intensity: float = 0.5
var shake_decay: float = 10.0

func _ready() -> void:
	set_physics_process(true)
	
	# Set initial zoom
	zoom = Vector2(base_zoom, base_zoom)
	target_zoom = base_zoom
	
	print("[CameraController] Ready - Following: %s" % (follow_target.name if follow_target else "None"))

func _physics_process(delta: float) -> void:
	if follow_target == null:
		return
	
	# Update position to follow target
	if follow_enabled:
		_update_follow(delta)
	
	# Update zoom
	_update_zoom(delta)
	
	# Apply shake
	_update_shake(delta)
	
	# Enforce boundaries
	if enforce_bounds:
		_enforce_boundaries()

func _update_follow(delta: float) -> void:
	var target_pos = follow_target.global_position + follow_distance
	
	# Smooth camera follow
	global_position = global_position.lerp(target_pos, follow_speed * delta)

func _update_zoom(delta: float) -> void:
	if zoom.x != target_zoom:
		var new_zoom = lerpf(zoom.x, target_zoom, zoom_speed * delta)
		zoom = Vector2(new_zoom, new_zoom)
		zoom_changed.emit(new_zoom)

func _update_shake(delta: float) -> void:
	if shake_intensity > 0.0:
		# Apply random shake
		var shake_offset = Vector2(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity)
		)
		offset = shake_offset
		
		# Decay shake
		shake_intensity = maxf(0.0, shake_intensity - shake_decay * delta)
	else:
		offset = Vector2.ZERO

func _enforce_boundaries() -> void:
	var viewport_size = get_viewport_rect().size / zoom
	var half_width = viewport_size.x / 2
	var half_height = viewport_size.y / 2
	
	# Clamp camera position within bounds
	var clamped_x = clampf(
		global_position.x,
		level_bounds.position.x + half_width,
		level_bounds.position.x + level_bounds.size.x - half_width
	)
	
	var clamped_y = clampf(
		global_position.y,
		level_bounds.position.y + half_height,
		level_bounds.position.y + level_bounds.size.y - half_height
	)
	
	global_position = Vector2(clamped_x, clamped_y)

## Set the target to follow
func set_follow_target(target: Node2D) -> void:
	follow_target = target
	print("[CameraController] Following target: %s" % target.name)

## Enable/disable camera follow
func set_follow_enabled(enabled: bool) -> void:
	follow_enabled = enabled
	print("[CameraController] Follow %s" % ("enabled" if enabled else "disabled"))

## Set camera zoom target
func set_zoom_target(new_zoom: float) -> void:
	target_zoom = clampf(new_zoom, min_zoom, max_zoom)
	print("[CameraController] Zoom target set to: %.2f" % target_zoom)

## Set camera zoom target (smooth transition)
func zoom_to(new_zoom: float, smooth: bool = true) -> void:
	target_zoom = clampf(new_zoom, min_zoom, max_zoom)
	print("[CameraController] Zooming to: %.2f" % target_zoom)

## Zoom in (boss fight, special events)
func zoom_in() -> void:
	zoom_to(base_zoom * 0.75)

## Zoom out (large arena, overview)
func zoom_out() -> void:
	zoom_to(base_zoom * 1.5)

## Zoom to base
func zoom_reset() -> void:
	zoom_to(base_zoom)

## Apply camera shake (hit impact, explosion, etc.)
func apply_shake(intensity: float, duration: float = 0.1) -> void:
	shake_intensity = minf(intensity, max_shake_intensity)
	
	# Note: In production, duration could schedule decay differently
	print("[CameraController] Shake applied - Intensity: %.2f" % intensity)

## Set level boundaries
func set_level_bounds(bounds: Rect2) -> void:
	level_bounds = bounds
	print("[CameraController] Level bounds set - Size: %.0fx%.0f" % [bounds.size.x, bounds.size.y])

## Enable/disable boundary enforcement
func set_enforce_bounds(enforce: bool) -> void:
	enforce_bounds = enforce
	print("[CameraController] Boundary enforcement %s" % ("enabled" if enforce else "disabled"))

## Get current camera position
func get_camera_position() -> Vector2:
	return global_position

## Get camera viewport size (accounting for zoom)
func get_viewport_size() -> Vector2:
	return get_viewport_rect().size / zoom
