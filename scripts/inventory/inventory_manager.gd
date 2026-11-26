## InventoryManager
## Manages player inventory, items, and equipment
##
## Inventory structure:
## {
##   "weapons": [...],
##   "consumables": [...],
##   "materials": [...],
##   "questitems": [...]
## }

extends Node

class_name InventoryManager

signal item_added(item_name: String, quantity: int)
signal item_removed(item_name: String, quantity: int)
signal item_used(item_name: String)
signal inventory_changed
signal equipment_changed

# Inventory data
var inventory: Dictionary = {
	"weapons": [],
	"consumables": [],
	"materials": [],
	"questitems": [],
}

var equipped_weapon: String = "bamboo_staff"
var max_inventory_size: int = 100

func _ready() -> void:
	print("[InventoryManager] Ready")

## Add item to inventory
func add_item(item_name: String, quantity: int = 1, category: String = "materials") -> bool:
	if not category in inventory:
		push_warning("[InventoryManager] Unknown category: %s" % category)
		return false
	
	# Check capacity
	if get_inventory_count() + quantity > max_inventory_size:
		print("[InventoryManager] Inventory full!")
		return false
	
	# Add item
	for i in range(quantity):
		inventory[category].append(item_name)
	
	item_added.emit(item_name, quantity)
	inventory_changed.emit()
	
	print("[InventoryManager] Added %d x %s" % [quantity, item_name])
	return true

## Remove item from inventory
func remove_item(item_name: String, quantity: int = 1, category: String = "materials") -> bool:
	if not category in inventory:
		return false
	
	var removed = 0
	for i in range(quantity):
		if item_name in inventory[category]:
			inventory[category].erase(item_name)
			removed += 1
		else:
			break
	
	if removed > 0:
		item_removed.emit(item_name, removed)
		inventory_changed.emit()
		print("[InventoryManager] Removed %d x %s" % [removed, item_name])
		return true
	
	return false

## Check if player has item
func has_item(item_name: String, quantity: int = 1) -> bool:
	var count = 0
	for category in inventory:
		for item in inventory[category]:
			if item == item_name:
				count += 1
	
	return count >= quantity

## Count items of type
func count_item(item_name: String) -> int:
	var count = 0
	for category in inventory:
		for item in inventory[category]:
			if item == item_name:
				count += 1
	
	return count

## Use consumable item
func use_consumable(item_name: String) -> bool:
	if not remove_item(item_name, 1, "consumables"):
		return false
	
	item_used.emit(item_name)
	
	# Apply effects (would be specific per item)
	match item_name:
		"healing_potion":
			# Heal player
			if has_node("/root/Main/Player"):
				var player = get_node("/root/Main/Player") as Player
				player.heal(50)
		"chi_potion":
			# Restore chi
			if has_node("/root/Main/Player"):
				var player = get_node("/root/Main/Player") as Player
				player.add_chi(25)
	
	print("[InventoryManager] Used: %s" % item_name)
	return true

## Equip weapon
func equip_weapon(weapon_name: String) -> bool:
	if not has_item(weapon_name, 1, "weapons"):
		return false
	
	equipped_weapon = weapon_name
	equipment_changed.emit()
	
	print("[InventoryManager] Equipped: %s" % weapon_name)
	return true

## Get equipped weapon
func get_equipped_weapon() -> String:
	return equipped_weapon

## Get inventory count
func get_inventory_count() -> int:
	var count = 0
	for category in inventory:
		count += inventory[category].size()
	
	return count

## Get inventory percentage filled
func get_inventory_percentage() -> float:
	return float(get_inventory_count()) / float(max_inventory_size)

## Get inventory contents by category
func get_items_by_category(category: String) -> Array:
	return inventory.get(category, [])

## Clear inventory
func clear_inventory() -> void:
	inventory = {
		"weapons": [],
		"consumables": [],
		"materials": [],
		"questitems": [],
	}
	inventory_changed.emit()
	print("[InventoryManager] Inventory cleared")

## Get all items as dictionary
func get_inventory_dict() -> Dictionary:
	return inventory.duplicate(true)

## Load inventory from dictionary
func load_inventory_dict(inventory_dict: Dictionary) -> void:
	inventory = inventory_dict.duplicate(true)
	inventory_changed.emit()
	print("[InventoryManager] Inventory loaded")

## Get total item slots (future: stacking system)
func get_unique_items_count() -> int:
	var unique_items = {}
	for category in inventory:
		for item in inventory[category]:
			if item not in unique_items:
				unique_items[item] = 0
			unique_items[item] += 1
	
	return unique_items.size()

## Sort inventory
func sort_inventory() -> void:
	for category in inventory:
		inventory[category].sort()
	inventory_changed.emit()
