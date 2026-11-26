# ROKUDŌ - Technical Architecture

## Overview

ROKUDŌ uses a modular, signal-based architecture following Godot 4.x best practices. Each system is independently managed with clear interfaces.

## Core Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        ROKUDŌ Main Scene                        │
└─────────────────────────────────────────────────────────────────┘
                                 │
        ┌────────────────────────┼────────────────────────┐
        │                        │                        │
   ┌────▼─────┐          ┌──────▼──────┐         ┌──────▼─────┐
   │  Camera  │          │   Player    │         │  World     │
   │Controller│          │  Controller │         │  Manager   │
   └──────────┘          └──────┬──────┘         └────────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        │                       │                       │
   ┌────▼────┐          ┌──────▼──────┐         ┌──────▼─────┐
   │ Combat  │          │  Animation  │         │  Input     │
   │ Manager │          │State Machine│         │  Handler   │
   └─────────┘          └─────────────┘         └────────────┘
        │
   ┌────▼─────────────────────────────────────────────────┐
   │              Enemy AI & Managers                      │
   │  (Behavior Trees, Pathfinding, Aggro System)        │
   └───────────────────────────────────────────────────────┘
```

## System Components

### 1. Game State Manager
**File**: `scripts/core/game_state.gd`

Responsible for:
- Global game state (current realm, player progress)
- Scene transitions
- Game paused/unpaused state
- Difficulty settings

```gdscript
class_name GameState extends Node

signal realm_changed(realm: String)
signal game_paused
signal game_resumed

var current_realm: String = "between"
var player_progress: Dictionary = {}
var game_paused: bool = false
```

### 2. Input Handler (Mobile/Touch)
**File**: `scripts/core/input_handler.gd`

Handles:
- Touchscreen input (left analog stick + right action buttons)
- Input mapping (move, attack, dash, special)
- Multi-touch support
- Input validation & debouncing

**UI Layout**:
```
┌─────────────────────────────────────────┐
│          iPhone Landscape               │
├────────────────┬────────────────────────┤
│                │                        │
│ Left Stick:    │  Right Action Area:    │
│ Movement       │  - Attack              │
│ (Analog)       │  - Heavy Attack        │
│                │  - Dash                │
│                │  - Special             │
│                │  - Transform           │
│                │  - Interact            │
└────────────────┴────────────────────────┘
```

### 3. Camera Controller
**File**: `scripts/core/camera_controller.gd`

Features:
- Smooth follow of player character
- Dynamic zoom (boss fights, zoom in special events)
- Boundary enforcement at level edges
- Parallax background support
- Hitstop effect support

### 4. Scene Manager
**File**: `scripts/core/scene_manager.gd`

Handles:
- Scene loading/unloading
- Transitions between levels, hub, menus
- Persistent data across scenes
- Save point management

### 5. Player Controller System

#### Player Base Class
**File**: `scripts/player/player.gd`

Main player character node. Responsible for:
- Character state (position, health, energy)
- Form management (humanoid/Tanuki)
- Animation signals

#### Movement Controller
**File**: `scripts/player/movement_controller.gd`

Handles:
- Walking & running
- Dashing/dodging
- Jumping (context-based)
- Form-specific movement differences

#### Animation State Machine
**File**: `scripts/player/animation_state_machine.gd`

Manages:
- Idle → Walk → Run transitions
- Attack animations
- Transform animations (smooth blending)
- Jump/land sequences
- Special ability animations

#### Transformation System
**File**: `scripts/player/transformation.gd`

Manages humanoid ↔ Tanuki transformation:
- Animation blending
- Gameplay mechanic differences
- Ability unlocks per form
- Visual effects during transform

### 6. Combat System

#### Combat Manager
**File**: `scripts/combat/combat_manager.gd`

Central combat authority:
- Attack resolution
- Damage calculation
- Hit detection
- Hitstop effects
- Combat feedback (particles, screen shake)

#### Hit Detection
**File**: `scripts/combat/hit_detection.gd`

- Collision-based hit boxes
- Invulnerability frames
- Knockback application
- Status effects application

#### Damage System
**File**: `scripts/combat/damage_system.gd`

- Base damage calculation
- Armor/resistance modifiers
- Critical hit system
- Status effect damage

### 7. Enemy AI System

#### Enemy Base Class
**File**: `scripts/enemies/enemy_base.gd`

Shared enemy properties:
- Health, armor, stats
- Animation controller
- Loot drops

#### Behavior Tree
**File**: `scripts/enemies/behavior_tree.gd`

Simple behavior tree for enemy AI:
```
Root
├── Selector
│   ├── Is Dead?
│   ├── Is Attacking?
│   │   └── Attack Sequence
│   ├── Can See Player?
│   │   ├── Chase Player
│   │   └── Rotate to Face
│   └── Patrol Pattern
```

#### Aggro System
**File**: `scripts/enemies/aggro_system.gd`

- Detection ranges
- Line-of-sight checks
- Aggro timers
- Alert states (idle, alert, attacking)

### 8. Boss System

#### Boss Base Class
**File**: `scripts/bosses/boss_base.gd`

Extends enemy with:
- Phase management
- Special attack patterns
- Arena mechanics
- Loot/soul shard rewards

#### Boss Attack Patterns
**File**: `scripts/bosses/attack_patterns.gd`

Pre-defined attack sequences with timing.

### 9. World Management

#### Level Manager
**File**: `scripts/world/level_manager.gd`

- Enemy spawning
- Checkpoint management
- Environmental hazard handling
- Transition triggers

#### Dialogue System
**File**: `scripts/dialogue/dialogue_manager.gd`

- NPC dialogue trees
- Dialogue UI
- Choice system
- Dialogue history

#### Quest System
**File**: `scripts/quests/quest_manager.gd`

- Quest tracking
- Objective completion
- Quest rewards
- Quest dialogue integration

### 10. Inventory & Item System

#### Inventory Manager
**File**: `scripts/inventory/inventory_manager.gd`

- Item storage
- Item management
- Equipment system
- Resource tracking

#### Weapon System
**File**: `scripts/inventory/weapon_system.gd`

- Weapon switching
- Weapon forms (staff, bow, blowgun, katana, kusarigama)
- Weapon upgrades
- Weapon abilities

#### Crafting System
**File**: `scripts/inventory/crafting_system.gd`

- Recipe management
- Crafting UI
- Material requirements
- Output validation

### 11. Game Systems

#### Karma System
**File**: `scripts/systems/karma_system.gd`

- Track player moral choices
- Modify world/NPC behavior
- Alter story branches
- Signal consequences

#### Yin/Yang System
**File**: `scripts/systems/yin_yang_system.gd`

- Track Yin/Yang balance
- Manage dual ability sets
- Apply passive effects

#### Chi Energy System
**File**: `scripts/systems/chi_system.gd`

- Chi pool management
- Chi regeneration
- Chi costs for abilities
- Chi decay/stress mechanics

#### Soul Shard System
**File**: `scripts/systems/soul_shard_system.gd`

- Soul shard collection
- Keep vs Sacrifice choices
- Memory unlocks
- Ability grants

### 12. Save/Load System

#### Save Manager
**File**: `scripts/save/save_manager.gd`

- Serialization of player data
- Save file versioning
- Corruption detection
- Save slot management

```gdscript
# Save file structure
{
  "version": 1,
  "timestamp": 1234567890,
  "character": {
    "level": 1,
    "health": 100,
    "max_health": 100,
    "position": {"x": 0, "y": 0}
  },
  "inventory": {...},
  "world_state": {...},
  "karma": 0,
  "soul_shards": [],
  "progression": {...}
}
```

### 13. UI System

#### UI Manager
**File**: `scripts/ui/ui_manager.gd`

- HUD management
- Menu screen transitions
- Popup dialogs
- Screen fade effects

#### HUD
**File**: `scripts/ui/hud.gd`

Displays:
- Health bar
- Chi bar
- Yin/Yang indicator
- Minimap
- Current weapon
- Active ability indicators
- Resource count

#### Menu System
**File**: `scripts/ui/menu_system.gd`

- Main menu
- Pause menu
- Inventory screen
- Character sheet
- Settings menu

### 14. Audio System

#### Audio Manager
**File**: `scripts/core/audio_manager.gd`

Handles:
- Background music (seamless transitions)
- Sound effect playback (with pooling)
- Volume control per category (music, SFX, dialogue)
- Fade in/out

```gdscript
class_name AudioManager extends Node

func play_music(track: String, fade_duration: float = 2.0) -> void
func stop_music(fade_duration: float = 2.0) -> void
func play_sfx(sound: String, volume_db: float = 0.0) -> void
func set_category_volume(category: String, volume: float) -> void
```

---

## Signal Communication Pattern

ROKUDŌ uses Godot signals for loose coupling between systems:

```gdscript
# Player emits signals
player.health_changed.connect(hud.update_health)
player.died.connect(game_state.on_player_died)

# Combat manager uses signals
hit_detected.emit(attacker, target, damage)

# Enemies listen to signals
player.position_changed.connect(enemy.on_player_moved)
```

---

## Data Structures

### Character Stats
```gdscript
class_name CharacterStats extends Resource

class Stats:
  var health: int
  var max_health: int
  var attack: int
  var defense: int
  var speed: float
  var stamina: float
  var max_stamina: float
```

### Item Definition
```gdscript
class_name ItemDefinition extends Resource

var id: String
var name: String
var description: String
var icon: Texture2D
var item_type: String  # weapon, consumable, material, questitem
var properties: Dictionary  # Custom properties per item
```

### Enemy Definition
```gdscript
class_name EnemyDefinition extends Resource

var id: String
var display_name: String
var health: int
var attack_power: int
var speed: float
var loot_table: Array[ItemLoot]
var abilities: Array[String]
```

---

## File Naming Conventions

- **Scenes**: `.tscn` files
- **Scripts**: `.gd` files
- **Resources**: `.tres` files
- **Audio**: `.ogg` or `.mp3`
- **Images**: `.png` with transparency
- **Fonts**: `.tres` (Godot font resource)

---

## Performance Considerations

1. **Object Pooling**: Enemy bullets and particles
2. **Spatial Optimization**: Use Godot's spatial indexing
3. **Draw Calls**: Sprite atlasing to reduce batches
4. **Physics**: Kinematic movement over RigidBody where possible
5. **Updates**: Only update visible/active entities

---

## Testing Strategy

- **Unit Tests**: Core systems (inventory, crafting, karma)
- **Integration Tests**: Player/combat/enemy interactions
- **Visual Tests**: Manual inspection of key scenes
- **Performance Tests**: FPS monitoring on target device

---

**Last Updated**: 2026-11-26
