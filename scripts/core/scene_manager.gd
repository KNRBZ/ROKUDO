## SceneManager
## Handles scene loading, unloading, and transitions
##
## Provides:
## - Scene transitions with fade effects
## - Persistent data across scenes
## - Save point management
## - Level loading

extends Node

class_name SceneManager

signal scene_changed(new_scene: String)
signal scene_loading
signal scene_loaded

# Scene tracking
var current_scene: String = ""
var current_scene_path: String = ""

# Transition
var is_transitioning: bool = false
var fade_duration: float = 1.0

# Save state
var save_points: Dictionary = {}

func _ready() -> void:
	print("[SceneManager] Ready")

## Load scene with fade transition
func load_scene(scene_path: String, fade: bool = true) -> void:
	if is_transitioning:
		return
	
	is_transitioning = true
	scene_loading.emit()
	
	print("[SceneManager] Loading scene: %s" % scene_path)
	
	if fade:
		await _fade_to_black()
	
	# Load scene
	var scene = load(scene_path)
	if scene == null:
		push_error("[SceneManager] Failed to load scene: %s" % scene_path)
		is_transitioning = false
		return
	
	# Get current scene and free it
	var current = get_tree().root.get_child(get_tree().root.get_child_count() - 1)
	if current and current.name != "Main":
		current.queue_free()
	
	# Instantiate new scene
	var new_scene_instance = scene.instantiate()
	get_tree().root.add_child(new_scene_instance)
	
	current_scene = new_scene_instance.name
	current_scene_path = scene_path
	
	if fade:
		await _fade_from_black()
	
	is_transitioning = false
	scene_changed.emit(current_scene)
	scene_loaded.emit()

## Fade to black
func _fade_to_black() -> void:
	var fade_rect = ColorRect.new()
	fade_rect.color = Color.BLACK
	fade_rect.anchor_left = 0
	fade_rect.anchor_top = 0
	fade_rect.anchor_right = 1
	fade_rect.anchor_bottom = 1
	fade_rect.color.a = 0
	
	get_tree().root.add_child(fade_rect)
	
	var tween = create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, fade_duration)
	await tween.finished

## Fade from black
func _fade_from_black() -> void:
	var fade_rect = get_tree().root.get_child(get_tree().root.get_child_count() - 1)
	
	if fade_rect:
		var tween = create_tween()
		tween.tween_property(fade_rect, "color:a", 0.0, fade_duration)
		await tween.finished
		fade_rect.queue_free()

## Get current scene name
func get_current_scene() -> String:
	return current_scene

## Check if transitioning
func is_transitioning_scene() -> bool:
	return is_transitioning

## Register save point
func register_save_point(point_name: String, position: Vector2) -> void:
	save_points[point_name] = {
		"position": position,
		"scene": current_scene_path,
	}
	print("[SceneManager] Save point registered: %s" % point_name)

## Get save point
func get_save_point(point_name: String) -> Dictionary:
	return save_points.get(point_name, {})

## List all save points
func get_all_save_points() -> Dictionary:
	return save_points.duplicate()
