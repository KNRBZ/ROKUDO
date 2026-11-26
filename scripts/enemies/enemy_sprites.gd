# Enemy sprite configuration
# Centralized sprite sheet data for all enemies

class_name EnemySpriteConfig

# Kitsune configuration
const KITSUNE_SPRITESHEET = "res://assets/enemies/kitsune/kitsune_spritesheet.png"
const KITSUNE_FRAME_SIZE = Vector2(48, 48)
const KITSUNE_SCALE = 2.0

var kitsune_animations = {
	"idle": {
		"frames": 8,
		"row": 0,
		"speed": 0.5
	},
	"attack": {
		"frames": 8,
		"row": 1,
		"speed": 1.5
	},
	"run": {
		"frames": 8,
		"row": 2,
		"speed": 1.2
	},
	"hurt": {
		"frames": 8,
		"row": 3,
		"speed": 1.0
	}
}

# Jorōgumo configuration
const JOROGUMO_SPRITESHEET = "res://assets/enemies/jorogumo/jorogumo_spritesheet.png"
const JOROGUMO_FRAME_SIZE = Vector2(48, 48)
const JOROGUMO_SCALE = 2.0

var jorogumo_animations = {
	"idle": {
		"frames": 8,
		"row": 0,
		"speed": 0.5
	},
	"attack": {
		"frames": 8,
		"row": 1,
		"speed": 1.5
	},
	"run": {
		"frames": 8,
		"row": 2,
		"speed": 1.2
	},
	"hurt": {
		"frames": 8,
		"row": 3,
		"speed": 1.0
	}
}

# Direction mapping (8-directional isometric)
var direction_frames = {
	"down_left": 0,
	"down": 1,
	"down_right": 2,
	"right": 3,
	"up_right": 4,
	"up": 5,
	"up_left": 6,
	"left": 7
}

func get_frame(enemy_type: String, animation: String, direction: String, frame: int) -> int:
	var anim_data = {}
	
	match enemy_type:
		"kitsune":
			anim_data = kitsune_animations
		"jorogumo":
			anim_data = jorogumo_animations
	
	if animation not in anim_data:
		return 0
	
	var dir_offset = direction_frames.get(direction, 0)
	var row = anim_data[animation]["row"]
	var frames_per_row = anim_data[animation]["frames"]
	
	return row * frames_per_row + dir_offset + frame

func get_animation_speed(enemy_type: String, animation: String) -> float:
	var anim_data = {}
	
	match enemy_type:
		"kitsune":
			anim_data = kitsune_animations
		"jorogumo":
			anim_data = jorogumo_animations
	
	return anim_data.get(animation, {}).get("speed", 1.0)

func get_frame_count(enemy_type: String, animation: String) -> int:
	var anim_data = {}
	
	match enemy_type:
		"kitsune":
			anim_data = kitsune_animations
		"jorogumo":
			anim_data = jorogumo_animations
	
	return anim_data.get(animation, {}).get("frames", 1)

func get_direction_from_angle(angle: float) -> String:
	var norm_angle = fmod(angle, TAU)
	if norm_angle < 0:
		norm_angle += TAU
	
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
