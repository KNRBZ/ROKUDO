# Asset loader and initializer for Phase 2 vertical slice
# Loads all sprite sheets and prepares them for use

extends Node

class_name AssetLoader

# Asset paths
const ASSETS = {
	"player_humanoid": "res://assets/characters/tanuki/humanoid_spritesheet.png",
	"player_animal": "res://assets/characters/tanuki/animal_spritesheet.png",
	"kitsune": "res://assets/enemies/kitsune/kitsune_spritesheet.png",
	"jorogumo": "res://assets/enemies/jorogumo/jorogumo_spritesheet.png",
	"kappa": "res://assets/bosses/kappa/kappa_spritesheet.png",
	"tileset": "res://assets/environments/chikusho/tileset/forest_tileset.png",
	"parallax_bg": "res://assets/environments/chikusho/parallax/forest_parallax.png",
}

# Loaded resources cache
var loaded_resources: Dictionary = {}

func _ready():
	print("🎨 Asset Loader: Initializing...")
	preload_all_assets()
	print("✓ All assets preloaded successfully!")

## Preload all assets into memory
func preload_all_assets() -> void:
	for asset_name in ASSETS:
		var path = ASSETS[asset_name]
		if ResourceLoader.exists(path):
			loaded_resources[asset_name] = load(path)
			print("  ✓ Loaded: %s" % asset_name)
		else:
			push_warning("Asset not found: %s (%s)" % [asset_name, path])

## Get a loaded resource
func get_asset(asset_name: String) -> Resource:
	if asset_name in loaded_resources:
		return loaded_resources[asset_name]
	
	push_error("Asset not loaded: %s" % asset_name)
	return null

## Get texture for drawing manually
func get_texture(asset_name: String) -> Texture2D:
	var resource = get_asset(asset_name)
	if resource is Texture2D:
		return resource
	return null

## Check if an asset is loaded
func has_asset(asset_name: String) -> bool:
	return asset_name in loaded_resources

## Get animation frame from sprite sheet
func get_animation_frame(sprite_sheet: Texture2D, row: int, col: int, frame_size: Vector2) -> Rect2i:
	return Rect2i(col * int(frame_size.x), row * int(frame_size.y), int(frame_size.x), int(frame_size.y))

## Create an AtlasTexture for a specific animation frame
func create_frame_texture(sprite_sheet: Texture2D, row: int, col: int, frame_size: Vector2) -> AtlasTexture:
	var atlas = AtlasTexture.new()
	atlas.atlas = sprite_sheet
	atlas.region = get_animation_frame(sprite_sheet, row, col, frame_size)
	return atlas

## Setup AnimatedSprite2D with sprite sheet
func setup_animated_sprite(animated_sprite: AnimatedSprite2D, asset_name: String, frame_size: Vector2, sprite_config: Dictionary) -> void:
	var texture = get_texture(asset_name)
	if not texture:
		push_error("Cannot setup animated sprite - texture not found: %s" % asset_name)
		return
	
	# Create animation library
	var anim_lib = AnimationLibrary.new()
	
	# Add all animations from sprite config
	for anim_name in sprite_config:
		var anim_data = sprite_config[anim_name]
		var animation = Animation.new()
		
		# Calculate frames per animation
		var frames = anim_data["frames"]
		var row = anim_data["row"]
		var speed = anim_data["speed"]
		
		# Create track for texture changes
		var track_index = animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(track_index, "texture")
		animation.track_set_interpolation_type(track_index, Animation.INTERPOLATION_NEAREST)
		
		# Add keyframes for each frame in animation
		for frame_idx in range(frames):
			var col = frame_idx % 8  # 8 directions
			var frame_texture = create_frame_texture(texture, row, col, frame_size)
			animation.track_insert_key(track_index, frame_idx / float(speed), frame_texture)
		
		animation.length = frames / float(speed)
		anim_lib.add_animation(anim_name, animation)
	
	# Apply animation library
	if animated_sprite.sprite_frames:
		animated_sprite.animation_changed.connect(_on_animation_changed.bindv([animated_sprite]))

## Handle animation change
func _on_animation_changed(sprite: AnimatedSprite2D) -> void:
	# Could add effects, sounds, etc. when animation changes
	pass

## Unload all assets (useful for memory management)
func unload_all_assets() -> void:
	loaded_resources.clear()
	print("✓ All assets unloaded from memory")

## Get memory usage info
func get_memory_info() -> Dictionary:
	var total_size = 0
	for asset_name in loaded_resources:
		var resource = loaded_resources[asset_name]
		if resource is Texture2D:
			total_size += resource.get_size().x * resource.get_size().y * 4  # RGBA
	
	return {
		"loaded_assets": loaded_resources.size(),
		"estimated_memory_mb": total_size / (1024 * 1024)
	}
