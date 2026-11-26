# ROKUDŌ - Contributing Guidelines

## Code Style & Conventions

### GDScript Standards

#### Naming Conventions
```gdscript
# Classes/Scripts: PascalCase
class_name PlayerController extends Node2D

# Functions/Methods: snake_case
func update_animation() -> void

# Variables: snake_case
var player_health: int = 100
var is_attacking: bool = false

# Constants: SCREAMING_SNAKE_CASE
const MAX_HEALTH: int = 100
const SPRINT_MULTIPLIER: float = 1.5

# Enums: PascalCase with SCREAMING_SNAKE_CASE values
enum State { IDLE, WALKING, ATTACKING, DEAD }
```

#### Formatting
- Indentation: Tabs (Godot default)
- Line length: Aim for ≤100 characters
- Spacing: Spaces around operators, blank line before functions

#### Comments
Only add comments for **non-obvious logic**:

```gdscript
# GOOD - Explains why, not what
func apply_damage(amount: int) -> void:
  # Reduce damage by armor value to simulate protection
  var actual_damage = max(1, amount - armor)
  health -= actual_damage

# BAD - States the obvious
func apply_damage(amount: int) -> void:
  # Subtract damage from health
  health -= amount
```

#### Signal Usage
Use signals for communication between systems:

```gdscript
# Define at top of class
signal health_changed(new_health: int)
signal died

# Emit with context
func take_damage(amount: int) -> void:
  health -= amount
  health_changed.emit(health)
  if health <= 0:
    died.emit()
```

#### Type Hints
Always use type hints:

```gdscript
# GOOD
func get_player_position() -> Vector2:
  return player.global_position

func update_ui(value: int, max_value: int) -> void:
  pass

# BAD
func get_player_position():
  return player.global_position
```

---

## Workflow

### Branch Strategy
- `main`: Production-ready code
- `develop`: Integration branch
- `feature/*`: Feature branches (e.g., `feature/kappa-boss`)
- `fix/*`: Bug fix branches (e.g., `fix/animation-stutter`)

### Commit Messages
Clear, descriptive commit messages:

```
[Category] Brief description (50 chars max)

Longer explanation of what changed and why (if needed).
Explain the problem, the solution, and any implications.

Category can be:
- feat: New feature
- fix: Bug fix
- refactor: Code reorganization
- docs: Documentation changes
- chore: Maintenance tasks
- perf: Performance improvements
```

**Examples**:
```
feat: implement player dash mechanic

- Add dash direction from input stick
- Add invulnerability frames during dash
- Add visual/audio feedback on dash activation
- Add cooldown system for dash ability

fix: resolve jitter in camera follow

The camera was updating before physics was solved, causing
visible jitter. Now updating in physics_process and after
physics_server.sync_body_state().
```

### Pull Requests

1. **Title**: Clear, descriptive
2. **Description**: 
   - What changed and why
   - Testing performed
   - Any known issues
3. **Review**: Self-review first, then request review
4. **Testing**: Ensure no regressions

**Checklist**:
- [ ] Code follows style guidelines
- [ ] All type hints present
- [ ] No unnecessary debug prints
- [ ] Tested on target device (if applicable)
- [ ] Documentation updated
- [ ] Commit messages clear

---

## Development Workflow

### Starting New Work

1. **Create branch** from `develop`:
   ```bash
   git checkout develop
   git pull
   git checkout -b feature/my-feature
   ```

2. **Make changes** in logical commits:
   ```bash
   git commit -m "feat: add feature X"
   git commit -m "feat: add feature X part 2"
   ```

3. **Keep branch updated**:
   ```bash
   git fetch origin
   git rebase origin/develop
   ```

4. **Push and create PR**:
   ```bash
   git push origin feature/my-feature
   ```

### Code Review Checklist

**Reviewer should verify**:
- [ ] Code follows guidelines
- [ ] Type hints are correct
- [ ] Logic is sound
- [ ] No obvious performance issues
- [ ] Error handling present
- [ ] Comments are helpful
- [ ] Tests are adequate
- [ ] No duplicate code

---

## Testing

### Unit Test Structure

Place tests in `tests/` directory:

```gdscript
# tests/test_damage_system.gd
extends GutTest

func test_apply_damage_reduces_health():
  var entity = create_test_entity()
  entity.take_damage(10)
  assert_eq(entity.health, 90)

func test_apply_damage_respects_armor():
  var entity = create_test_entity_with_armor(5)
  entity.take_damage(10)
  # 10 damage - 5 armor = 5 actual damage
  assert_eq(entity.health, 95)

func test_entity_dies_at_zero_health():
  var entity = create_test_entity()
  entity.take_damage(100)
  assert_true(entity.is_dead)
```

### Running Tests

```bash
# Install GUT (Godot Unit Test)
# Then run tests from Godot editor or CLI
```

### Visual Testing

For visual/gameplay features:
1. Test in-game on target viewport size
2. Verify on multiple iPhone models (simulator)
3. Test on actual device if possible
4. Document visual confirmation in PR

---

## Documentation

### Code Documentation

Use doc comments for public functions:

```gdscript
## Applies damage to this entity, respecting armor.
## Returns the actual damage dealt (after reduction).
func take_damage(amount: int) -> int:
  var actual_damage = max(1, amount - armor)
  health -= actual_damage
  return actual_damage
```

### File Documentation

Include header in each script:

```gdscript
## PlayerController
## Handles player input and character movement
## 
## Responsibilities:
## - Process touch input from screen
## - Update character position and animation
## - Manage form transformation
##
## Signals:
## - health_changed(new_health: int)
## - died

extends CharacterBody2D
```

### Game Design Documentation

Keep game design changes documented in relevant `.md` files:
- Gameplay balance changes
- Mechanic decisions
- Story/character changes

---

## Performance Considerations

### Profiling

Use Godot's built-in profiler:
1. Run game in editor
2. Debug > Monitor
3. Watch for spikes in:
   - Frame time
   - Draw calls
   - Physics processing

### Optimization Checklist

- [ ] Object pooling for frequently-created objects
- [ ] Lazy loading for large assets
- [ ] Efficient collision detection
- [ ] Reasonable update frequencies
- [ ] Sprite atlasing for draw call reduction

### Mobile-Specific

- [ ] Test on target iPhone model
- [ ] Monitor battery impact
- [ ] Check memory usage
- [ ] Verify thermal performance
- [ ] Confirm frame rate stability

---

## Project Management

### Issue Tracking

Use GitHub Issues for:
- Bug reports
- Feature requests
- Design questions
- Performance optimization tasks

**Issue template**:
```
## Description
Brief description of issue/feature

## Expected Behavior
What should happen

## Actual Behavior
What currently happens (if bug)

## Steps to Reproduce
1. Step one
2. Step two

## Priority
[ ] Critical (blocks others)
[ ] High (important for phase)
[ ] Medium (nice to have)
[ ] Low (future consideration)
```

---

## Code Quality Tools

### Linting

GDScript doesn't have official linter but follow:
- Godot style guide: https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/style_guide.html

### Formatting

Use editor auto-format:
- Tools → Format code (in script editor)
- Configure in `Editor → Editor Layout → Godot`

---

## Collaboration

### Communication

- **Code reviews**: Constructive, specific feedback
- **Questions**: Ask for clarification if confused
- **Issues**: Provide context and reproducible steps
- **Blocking issues**: Raise immediately

### Respect

- Follow our code style
- Explain reasoning in PRs
- Be open to suggestions
- Help review others' code

---

## Deployment

### Pre-release Checklist

- [ ] All tests passing
- [ ] No debug prints in code
- [ ] Performance acceptable on target device
- [ ] All graphics optimized
- [ ] Audio levels consistent
- [ ] No known critical bugs
- [ ] README updated
- [ ] CHANGELOG updated

---

**Last Updated**: 2026-11-26
