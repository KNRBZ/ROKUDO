# Kappa boss sprite configuration

class_name KappaBossSpriteConfig

const KAPPA_SPRITESHEET = "res://assets/bosses/kappa/kappa_spritesheet.png"
const KAPPA_FRAME_SIZE = Vector2(72, 72)
const KAPPA_SCALE = 2.5

var kappa_animations = {
	"idle": {
		"frames": 8,
		"row": 0,
		"speed": 0.5
	},
	"attack_magic": {
		"frames": 8,
		"row": 1,
		"speed": 1.5
	},
	"attack_claw": {
		"frames": 8,
		"row": 2,
		"speed": 1.5
	},
	"charge": {
		"frames": 8,
		"row": 3,
		"speed": 1.2
	},
	"hurt": {
		"frames": 8,
		"row": 4,
		"speed": 1.0
	}
}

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

func get_frame(animation: String, direction: String, frame: int) -> int:
	if animation not in kappa_animations:
		return 0
	
	var dir_offset = direction_frames.get(direction, 0)
	var row = kappa_animations[animation]["row"]
	var frames_per_row = kappa_animations[animation]["frames"]
	
	return row * frames_per_row + dir_offset + frame

func get_animation_speed(animation: String) -> float:
	return kappa_animations.get(animation, {}).get("speed", 1.0)

func get_frame_count(animation: String) -> int:
	return kappa_animations.get(animation, {}).get("frames", 1)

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
