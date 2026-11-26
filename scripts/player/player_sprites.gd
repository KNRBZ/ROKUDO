# Player sprite configuration and animation frame data
# Maps animation states to sprite sheet frames

class_name PlayerSpriteConfig

# Humanoid form sprite data
const HUMANOID_SPRITESHEET = "res://assets/characters/tanuki/humanoid_spritesheet.png"
const HUMANOID_FRAME_SIZE = Vector2(64, 64)
const HUMANOID_SCALE = 2.0

# Animal form sprite data
const ANIMAL_SPRITESHEET = "res://assets/characters/tanuki/animal_spritesheet.png"
const ANIMAL_FRAME_SIZE = Vector2(64, 64)
const ANIMAL_SCALE = 2.0

# Animation frames for humanoid form (8 directions, multiple frames per animation)
var humanoid_animations = {
	"idle": {
		"frames": 8,  # 8 directions
		"row": 0,
		"speed": 0.5
	},
	"walk": {
		"frames": 8,
		"row": 1,
		"speed": 0.8
	},
	"run": {
		"frames": 8,
		"row": 2,
		"speed": 1.2
	},
	"attack_light": {
		"frames": 8,
		"row": 3,
		"speed": 1.5
	},
	"attack_heavy": {
		"frames": 8,
		"row": 4,
		"speed": 1.5
	},
	"dash": {
		"frames": 8,
		"row": 5,
		"speed": 1.8
	},
	"jump": {
		"frames": 8,
		"row": 6,
		"speed": 1.0
	},
	"land": {
		"frames": 8,
		"row": 7,
		"speed": 0.8
	},
	"hurt": {
		"frames": 8,
		"row": 8,
		"speed": 1.0
	},
	"hurt_stun": {
		"frames": 8,
		"row": 8,
		"speed": 0.3
	},
	"death": {
		"frames": 8,
		"row": 9,
		"speed": 0.6
	}
}

# Animation frames for animal form
var animal_animations = {
	"idle": {
		"frames": 8,
		"row": 0,
		"speed": 0.5
	},
	"walk": {
		"frames": 8,
		"row": 1,
		"speed": 0.8
	},
	"run": {
		"frames": 8,
		"row": 2,
		"speed": 1.2
	},
	"attack_light": {
		"frames": 8,
		"row": 3,
		"speed": 1.5
	},
	"attack_heavy": {
		"frames": 8,
		"row": 4,
		"speed": 1.5
	},
	"dash": {
		"frames": 8,
		"row": 5,
		"speed": 1.8
	},
	"jump": {
		"frames": 8,
		"row": 6,
		"speed": 1.0
	},
	"land": {
		"frames": 8,
		"row": 7,
		"speed": 0.8
	},
	"hurt": {
		"frames": 8,
		"row": 8,
		"speed": 1.0
	},
	"hurt_stun": {
		"frames": 8,
		"row": 8,
		"speed": 0.3
	},
	"transform": {
		"frames": 8,
		"row": 9,
		"speed": 1.2
	},
	"death": {
		"frames": 8,
		"row": 10,
		"speed": 0.6
	}
}

# Direction mapping (isometric 8-directional)
# Maps direction angle to frame offset
var direction_frames = {
	"down_left": 0,    # -135° / 225°
	"down": 1,         # -90° / 270°
	"down_right": 2,   # -45° / 315°
	"right": 3,        # 0°
	"up_right": 4,     # 45°
	"up": 5,           # 90°
	"up_left": 6,      # 135°
	"left": 7          # 180° / -180°
}

# Get frame index for animation
func get_frame(animation: String, direction: String, frame: int, is_animal: bool = false) -> int:
	var anim_data = animal_animations if is_animal else humanoid_animations
	if animation not in anim_data:
		return 0
	
	var dir_offset = direction_frames.get(direction, 0)
	var row = anim_data[animation]["row"]
	var frames_per_row = anim_data[animation]["frames"]
	
	return row * frames_per_row + dir_offset + frame

# Get animation speed
func get_animation_speed(animation: String, is_animal: bool = false) -> float:
	var anim_data = animal_animations if is_animal else humanoid_animations
	return anim_data.get(animation, {}).get("speed", 1.0)

# Get frames per animation
func get_frame_count(animation: String, is_animal: bool = false) -> int:
	var anim_data = animal_animations if is_animal else humanoid_animations
	return anim_data.get(animation, {}).get("frames", 1)

# Get angle from direction string
func get_angle_from_direction(direction: String) -> float:
	var angles = {
		"down_left": PI + PI/4,
		"down": 3*PI/2,
		"down_right": -PI/4,
		"right": 0,
		"up_right": PI/4,
		"up": PI/2,
		"up_left": 3*PI/4,
		"left": PI
	}
	return angles.get(direction, 0.0)

# Get direction from angle
func get_direction_from_angle(angle: float) -> String:
	# Normalize angle to 0-2π
	var norm_angle = fmod(angle, TAU)
	if norm_angle < 0:
		norm_angle += TAU
	
	# Map angle to 8 directions
	if norm_angle < PI/8 or norm_angle >= 15*PI/8:
		return "right"
	elif norm_angle < 3*PI/8:
		return "up_right"
	elif norm_angle < 5*PI/8:
		return "up"
	elif norm_angle < 7*PI/8:
		return "up_left"
	elif norm_angle < 9*PI/8:
		return "left"
	elif norm_angle < 11*PI/8:
		return "down_left"
	elif norm_angle < 13*PI/8:
		return "down"
	else:
		return "down_right"
