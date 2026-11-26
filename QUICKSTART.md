# ROKUDŌ - Quick Reference & Development Guide

**Project Location**: `/workspaces/ROKUDO/`  
**Repository Status**: Phase 1 Complete, Ready for Phase 2  
**Last Updated**: 2026-11-26

---

## 🎮 Project Overview

ROKUDŌ is a handcrafted isometric 2D action-adventure game for iOS, inspired by Japanese mythology and games like Hades. 

**Current Stage**: Technical Foundation Complete ✅  
**Next Stage**: Chikushō Vertical Slice (Phase 2)

---

## 📁 Project Structure

```
ROKUDO/
├── assets/                  # Game assets (graphics, audio, fonts)
│   ├── characters/         # Character sprites
│   ├── enemies/            # Enemy sprites
│   ├── bosses/             # Boss sprites
│   ├── environments/       # Level environments
│   ├── ui/                 # UI elements
│   ├── effects/            # Particle and effect sprites
│   └── audio/              # Music and SFX
│
├── scenes/                  # Godot scene files (.tscn)
│   ├── main/               # Main game scene
│   ├── menus/              # Menu scenes
│   ├── levels/             # Level scenes
│   ├── ui/                 # UI scenes
│   └── ...
│
├── scripts/                 # GDScript source code
│   ├── core/               # Core systems (game state, input, camera)
│   ├── player/             # Player controller
│   ├── combat/             # Combat system
│   ├── enemies/            # Enemy scripts
│   ├── bosses/             # Boss scripts
│   ├── inventory/          # Inventory/equipment
│   ├── ui/                 # UI scripts
│   ├── save/               # Save/load system
│   └── systems/            # Game systems (Yin/Yang, Chi, Karma)
│
├── data/                    # Game data files
│   ├── items/              # Item definitions
│   ├── enemies/            # Enemy definitions
│   ├── abilities/          # Ability definitions
│   └── ...
│
├── Documentation:
│   ├── README.md           # Project overview
│   ├── ARCHITECTURE.md     # Technical design
│   ├── ASSET_GUIDELINES.md # Art/audio standards
│   ├── CONTRIBUTING.md     # Development workflow
│   ├── BUILDING.md         # Build instructions
│   ├── DEVELOPMENT.md      # Roadmap
│   └── PHASE1_REPORT.md    # Completion report
│
└── .github/workflows/      # CI/CD automation
```

---

## 🚀 Getting Started

### Prerequisites
- Godot 4.1+ (Download from godotengine.org)
- Git
- Text editor or IDE (VS Code, Sublime, etc.)

### Setup
```bash
# Navigate to project
cd /workspaces/ROKUDO

# Open in Godot
godot

# Select project → Open ROKUDÓ folder
```

---

## 🎯 Key Systems

### 1. Game State (Global)
**File**: `scripts/core/game_state.gd`  
**Access**: `GameState` (autoload singleton)

```gdscript
# Update player health
GameState.update_player_health(80)

# Get current realm
var realm = GameState.get_current_realm()

# Track progression
GameState.mark_realm_completed("chikusho")
```

### 2. Input Handler (Touch Controls)
**File**: `scripts/core/input_handler.gd`

Left side: Analog stick (movement)  
Right side: 6 action buttons (attack, dash, transform, etc.)

Signals:
- `movement_input(direction: Vector2)`
- `attack_input`, `dash_input`, `transform_input`

### 3. Player Character
**File**: `scripts/player/player.gd`

Methods:
- `take_damage(amount)` - Apply damage
- `heal(amount)` - Heal player
- `transform()` - Switch Humanoid ↔ Tanuki
- `attack(heavy)` - Execute attack

Properties:
- `health`, `max_health`
- `chi`, `max_chi`
- `current_form` - "humanoid" or "tanuki"

### 4. Combat System
**File**: `scripts/combat/combat_manager.gd`

```gdscript
# Execute attack
var damage = combat_manager.execute_attack(attacker, target, 20, false)

# Check collision
if combat_manager.can_collide(player, enemy):
    combat_manager.execute_attack(player, enemy)
```

### 5. Save/Load System
**File**: `scripts/save/save_manager.gd`

```gdscript
# Save game
save_manager.save_game("slot1")

# Load game
save_manager.load_game("slot1")

# List saves
var saves = save_manager.get_save_files()
```

### 6. Inventory System
**File**: `scripts/inventory/inventory_manager.gd`

```gdscript
# Add item
inventory.add_item("healing_potion", 1, "consumables")

# Check if has item
if inventory.has_item("bamboo_staff"):
    inventory.equip_weapon("bamboo_staff")

# Use consumable
inventory.use_consumable("healing_potion")
```

---

## 🎨 Asset Integration

### Animation System Ready
**File**: `scripts/player/animation_state_machine.gd`

States ready to animate:
- `idle`, `walk`, `run`
- `light_attack`, `heavy_attack`
- `dash`, `hurt`, `death`
- `transform`, `jump`, `land`

**To Add Animations**:
1. Create sprite sheets in `assets/characters/`
2. Create AnimatedSprite2D in scene
3. Add animation frames to sprite
4. Animation system automatically plays

### Enemy Animation Ready
**File**: `scripts/enemies/enemy_base.gd`

Ready for:
- Idle/patrol loops
- Attack animations
- Death sequences
- Damage reactions

---

## 📊 Development Roadmap

### ✅ Phase 1 - COMPLETE
- [x] Technical foundation
- [x] Core systems (10+)
- [x] Input/camera/audio
- [x] Player/enemy framework
- [x] Save/load system

### 🟡 Phase 2 - Chikushō Vertical Slice
- [ ] Player character art (humanoid & tanuki forms)
- [ ] Forest environment
- [ ] Enemy designs (Kitsune, Jorōgumo)
- [ ] Kappa boss
- [ ] Combat animations
- [ ] Music & SFX

**Timeline**: ~2-3 weeks

### 🔴 Phase 3-6 - Additional Content
- [ ] Hub world ("The Between")
- [ ] 5 remaining realms
- [ ] Advanced systems
- [ ] Polish & optimization

---

## 🔧 Development Workflow

### Making Changes
```bash
cd /workspaces/ROKUDO

# Create feature branch
git checkout -b feature/my-feature

# Make changes...
git add -A
git commit -m "feat: description of changes"

# Push to GitHub
git push origin feature/my-feature
```

### Code Style
- Functions: `snake_case`
- Classes: `PascalCase`
- Constants: `SCREAMING_SNAKE_CASE`
- Always use type hints
- Comment non-obvious logic only

### Testing
- Test on desktop with mouse (simulate touch)
- Godot built-in profiler for performance
- Keep frame rate at 60 FPS target

---

## 🏗️ Building for iOS

### Setup iOS Export
```
1. Project → Export → iOS
2. Download iOS templates (Editor → Manage Export Templates)
3. Configure code signing:
   - Add Apple Developer Account
   - Set Team ID in export settings
```

### Export IPA
```
1. Project → Export
2. Select "iOS"
3. Click "Export Project"
4. Output as .ipa file
```

### Deploy to Device
```
# Option 1: Use Xcode (most reliable)
# Option 2: LiveContainer app on iPhone
# Option 3: Command line with xcodebuild
```

See [BUILDING.md](/workspaces/ROKUDO/BUILDING.md) for detailed instructions.

---

## 📚 Documentation Guide

| Document | Purpose | Audience |
|----------|---------|----------|
| README.md | Project overview | Everyone |
| ARCHITECTURE.md | Technical design | Developers |
| ASSET_GUIDELINES.md | Art/audio standards | Artists |
| CONTRIBUTING.md | Workflow & code style | Developers |
| BUILDING.md | Build instructions | Build engineers |
| DEVELOPMENT.md | Roadmap & progress | Project managers |
| PHASE1_REPORT.md | Completion details | Stakeholders |

---

## 🐛 Debugging

### Enable Debug Mode
In `scripts/core/game_state.gd`:
```gdscript
# Change to true to enable debug features
var debug_mode: bool = false
```

### Monitor Performance
- Godot Editor: Debug → Monitor tab
- Watch: Frame time, Draw calls, Physics time
- Target: 60 FPS on iPhone 12+

### Common Issues

**Problem**: Player doesn't move  
**Solution**: Check InputHandler is initialized, check Player has MovementController child

**Problem**: Combat not working  
**Solution**: Check CombatManager is in scene, verify target has `take_damage()` method

**Problem**: Crashes on iOS  
**Solution**: Check memory usage, verify safe area is handled, test on simulator first

---

## 🎓 Learning Resources

**Godot Documentation**: https://docs.godotengine.org/4.1/  
**GDScript Guide**: https://docs.godotengine.org/4.1/tutorials/scripting/gdscript/index.html  
**Godot Best Practices**: Search "godot best practices"  
**Signal System**: https://docs.godotengine.org/4.1/tutorials/best_practices/using_signals.html

---

## 📞 Contact & Support

**Repository**: https://github.com/KNRBZ/ROKUDO  
**Issues**: Use GitHub Issues for bugs and features  
**Discussions**: Use GitHub Discussions for design questions

---

## ✅ Checklist for Contributors

Before committing:
- [ ] Code passes syntax check (no errors)
- [ ] Type hints on all functions
- [ ] No unnecessary debug prints
- [ ] Meaningful commit message
- [ ] Related documentation updated
- [ ] Tested basic functionality

Before pushing:
- [ ] All changes committed
- [ ] Rebased on latest develop
- [ ] Ready for code review

---

## 📝 Notes for Phase 2

**Highest Priority**:
1. High-quality Tanuki character sprites
2. Forest environment with parallax layers
3. Kappa boss design and animations
4. Combat animation polish

**Remember**:
- NO placeholder graphics in final build
- Quality > quantity of features
- Each animation must be real frames
- Test visuals at game resolution (1024x576)

---

**Last Updated**: 2026-11-26  
**Next Review**: Phase 2 begins  
**Status**: 🟢 Ready for development
