## HUD
## Heads-Up Display showing player stats and game information
##
## Displays:
## - Health bar
## - Chi bar
## - Current weapon
## - Active abilities
## - Minimap (placeholder)
## - Interaction hints

extends CanvasLayer

class_name HUD

# References
var player: Player = null
var game_state: GameState = null

# UI elements (created at runtime)
var health_label: Label = null
var chi_label: Label = null
var weapon_label: Label = null
var form_label: Label = null

func _ready() -> void:
	# Get references
	player = get_tree().root.find_child("Player", true, false) as Player
	game_state = GameState
	
	# Create UI elements
	_setup_ui()
	
	# Connect to signals
	if player:
		player.health_changed.connect(_on_player_health_changed)
		player.chi_changed.connect(_on_player_chi_changed)
		player.form_changed.connect(_on_player_form_changed)
	
	print("[HUD] Ready")

func _setup_ui() -> void:
	# This creates placeholder UI elements
	# In production, replace with proper UI design
	
	# Health label
	health_label = Label.new()
	health_label.text = "HP: 100/100"
	health_label.position = Vector2(20, 20)
	health_label.add_theme_font_size_override("font_size", 24)
	add_child(health_label)
	
	# Chi label
	chi_label = Label.new()
	chi_label.text = "Chi: 50/50"
	chi_label.position = Vector2(20, 60)
	chi_label.add_theme_font_size_override("font_size", 24)
	add_child(chi_label)
	
	# Weapon label
	weapon_label = Label.new()
	weapon_label.text = "Weapon: Bamboo Staff"
	weapon_label.position = Vector2(20, 100)
	weapon_label.add_theme_font_size_override("font_size", 20)
	add_child(weapon_label)
	
	# Form label
	form_label = Label.new()
	form_label.text = "Form: Humanoid"
	form_label.position = Vector2(20, 130)
	form_label.add_theme_font_size_override("font_size", 20)
	add_child(form_label)
	
	# Note: These are debug visuals. Replace with proper UI system in production.

func _on_player_health_changed(new_health: int) -> void:
	if health_label and player:
		health_label.text = "HP: %d/%d" % [new_health, player.max_health]

func _on_player_chi_changed(new_chi: int) -> void:
	if chi_label and player:
		chi_label.text = "Chi: %d/%d" % [new_chi, player.max_chi]

func _on_player_form_changed(new_form: String) -> void:
	if form_label:
		var form_display = new_form.capitalize()
		form_label.text = "Form: %s" % form_display

## Update equipped weapon display
func update_weapon_display(weapon_name: String) -> void:
	if weapon_label:
		var weapon_display = weapon_name.capitalize()
		weapon_label.text = "Weapon: %s" % weapon_display

## Show interaction hint
func show_interaction_hint(hint_text: String) -> void:
	# Placeholder for interaction hints
	print("[HUD] Interaction hint: %s" % hint_text)

## Hide interaction hint
func hide_interaction_hint() -> void:
	# Placeholder
	pass

## Update damage indicator (floating damage text)
func show_damage_number(position: Vector2, damage: int, is_critical: bool = false) -> void:
	# Placeholder - would create floating damage text
	var color = Color.RED if not is_critical else Color.GOLD
	print("[HUD] Damage: %d at %.0f, %.0f %s" % [
		damage,
		position.x,
		position.y,
		"(CRITICAL)" if is_critical else ""
	])
