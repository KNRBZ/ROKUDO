# ROKUDŌ - Development Roadmap & Progress

## Current Status: Phase 1 ✅ COMPLETE

**Completion Date**: 2026-11-26  
**Duration**: Initial build session  
**Status**: Technical foundation ready for Phase 2

### Phase 1 Completion Summary

All core systems implemented and committed to repository:

✅ **1.1 Project Setup** - Complete
- Repository structure established
- Documentation created (README, ARCHITECTURE, GUIDELINES)
- .gitignore and git initialized

✅ **1.2 iOS Configuration** - Complete
- export_presets.cfg configured for iOS
- Landscape-only orientation enforced
- Safe Area and Dynamic Island support configured
- Viewport set to 1024x576

✅ **1.3 Core Systems** - Complete
- GameState: Global state management, progression tracking
- InputHandler: Touch-based controls (analog stick + buttons)
- CameraController: Dynamic follow, zoom, boundaries
- AudioManager: Music and SFX management
- SceneManager: Scene transitions with fade effects

✅ **1.4-1.5 Player & Enemy Systems** - Complete
- Player: Character class with health, chi, form switching
- AnimationStateMachine: State-based animation management
- MovementController: Input-to-movement integration
- EnemyBase: Foundation AI, detection, combat

✅ **1.6-1.9 Game Systems** - Complete
- CombatManager: Attack resolution, damage, hitstop
- SaveManager: JSON persistence, multiple slots
- InventoryManager: Item management, equipment
- HUD: Stats display, interaction hints

✅ **1.8 CI/CD** - Complete
- GitHub Actions workflow configured
- iOS build automation ready
- Artifact storage configured

---

## Phase 2 - Vertical Slice: Chikushō Realm

**Target Start**: Immediately after Phase 1  
**Target Completion**: 2026-12-31  
**Priority**: CRITICAL - This demonstrates full gameplay

### Phase 2.1 Visual Assets (Priority: HIGHEST)
- [x] Repository created
- [x] Directory structure established
- [x] project.godot configured
- [x] Documentation started

#### 1.2 iOS Configuration (Next)
- [ ] Landscape-only orientation enforced
- [ ] Safe Area handling
- [ ] Dynamic Island support
- [ ] Viewport configuration for iPhone aspect ratios
- [ ] Screen notch accommodation

#### 1.3 Core Systems Foundation
- [ ] Game state management
- [ ] Scene manager
- [ ] Input handler (touch controls)
- [ ] Camera system (dynamic follow, zoom)
- [ ] Asset loader & resource manager

#### 1.4 Player System Foundation
- [ ] Player controller base class
- [ ] Animation state machine
- [ ] Movement system (walk, run, dash)
- [ ] Transformation system (humanoid ↔ Tanuki)
- [ ] Input mapping (touchscreen UI)

#### 1.5 Combat System Foundation
- [ ] Combat manager
- [ ] Hit detection & collision
- [ ] Damage system
- [ ] Knockback/hitstop
- [ ] Basic attack animations

#### 1.6 Audio System
- [ ] Audio manager
- [ ] Music player (looping, fade)
- [ ] SFX player (3D audio when applicable)
- [ ] Audio settings (volume control)

#### 1.7 UI Foundation
- [ ] HUD base (health, chi, stats display)
- [ ] Menu system
- [ ] Screen management
- [ ] Touch UI controls

#### 1.8 GitHub Actions & CI/CD
- [ ] Automated build pipeline
- [ ] iOS export configuration
- [ ] Build artifact storage
- [ ] Documentation of build process

#### 1.9 Initial Test Infrastructure
- [ ] Unit test framework
- [ ] Example test cases
- [ ] CI integration

---

## Phase 2 - Vertical Slice: Chikushō Realm

**Target**: Fully playable, visually convincing section of Animal Realm with Kappa boss

### Phase 2 Timeline (Estimated)

#### 2.1 Visual Assets (Priority: HIGH)
- [ ] Tanuki character design (humanoid form)
- [ ] Tanuki character design (animal form)
- [ ] Tanuki animation set (idle, walk, run, attack, jump, transform)
- [ ] Forest environment tileset
- [ ] Bamboo assets
- [ ] Water/river tiles
- [ ] Rock formations
- [ ] Vegetation (trees, plants, grass)
- [ ] Lighting & shadow setup
- [ ] Parallax background layers

#### 2.2 Enemies & NPCs
- [ ] Enemy 1 design & animations (Kitsune or Jorōgumo)
- [ ] Enemy 2 design & animations (smaller forest creature)
- [ ] Elite enemy design & animations
- [ ] Basic NPC character
- [ ] Enemy behavior AI (patrol, aggro, attack)

#### 2.3 Boss: Kappa
- [ ] Kappa character design
- [ ] Kappa animation set (idle, walk, attack, special moves)
- [ ] Boss arena design
- [ ] Water level mechanics
- [ ] Boss AI & attack patterns
- [ ] Multi-phase combat system
- [ ] Boss defeat sequence

#### 2.4 Gameplay Systems for Chikushō
- [ ] Level layout & navigation
- [ ] Platforming mechanics
- [ ] Environmental hazards (water, vegetation)
- [ ] Treasure chest system
- [ ] Basic resource collection
- [ ] Checkpoint/save system

#### 2.5 Combat Refinement
- [ ] Light attack combo
- [ ] Heavy attack
- [ ] Dash/dodge mechanics
- [ ] Parry system
- [ ] Hit feedback (screen shake, particles, sound)
- [ ] Enemy knockback reactions

#### 2.6 Audio for Chikushō
- [ ] Ambient music (forest theme)
- [ ] Boss battle music
- [ ] Footstep SFX
- [ ] Attack impact sounds
- [ ] Enemy vocalizations
- [ ] Environment sounds (wind, water, leaves)

#### 2.7 Testing & Refinement
- [ ] Gameplay balance testing
- [ ] Visual polish pass
- [ ] Performance optimization
- [ ] Bug fixing
- [ ] iOS device testing

---

## Phase 3 - Hub World: "The Between"

**Target**: Central hub for preparation, crafting, and story progression

### Phase 3 Objectives
- [ ] Hub world design & assets
- [ ] Seelenschrein (Soul Shrine) - soul shard management
- [ ] Schmiede (Forge) - weapon upgrading
- [ ] Waschhaus (Washroom) - item cleaning
- [ ] Dojo - combat training
- [ ] Geistermarkt (Ghost Market) - merchant
- [ ] Erinnerungsaltar (Memory Altar) - story fragments
- [ ] Six portals to realms
- [ ] Dynamic hub changes (Karma system)
- [ ] Hub NPCs & dialogue

---

## Phase 4 - Game Systems

**Target**: Core gameplay systems implementation

### Phase 4 Objectives
- [ ] Complete inventory system
- [ ] Crafting & kintsugi system
- [ ] Survival mechanics (hunger, exhaustion)
- [ ] Yin & Yang ability system
- [ ] Chi energy system
- [ ] Karma tracking & consequences
- [ ] Soul Shard collection & choices
- [ ] Quest system
- [ ] Dialogue system
- [ ] Bestiary

---

## Phase 5 - Five Remaining Realms

**Target**: Naraka, Gaki, Ashura, Ningen, Ten

Each realm includes:
- Unique environment design
- 2-3 enemy types
- Elite enemy variant
- Unique boss
- Specific mechanics
- Thematic music & audio
- NPC interactions
- Story elements

---

## Phase 6 - Polish & Optimization

**Target**: Production-ready game

### Phase 6 Objectives
- [ ] Animation quality pass
- [ ] Effect quality pass
- [ ] Camera refinement
- [ ] UI polish
- [ ] Performance optimization (target 60 FPS)
- [ ] Particle effects
- [ ] Sound design finalization
- [ ] Game balance tuning
- [ ] Bug fixes
- [ ] iOS testing & certification

---

## Quality Checkpoints

### Visual Acceptance Criteria
- [x] Landscape orientation enforced
- [ ] Camera perspective correct (isometric)
- [ ] Character animations are smooth & expressive
- [ ] Environment is detailed & readable
- [ ] Lighting creates depth
- [ ] No visual artifacts or placeholder graphics

### Gameplay Acceptance Criteria
- [ ] Controls feel responsive on touchscreen
- [ ] Combat feels impactful & satisfying
- [ ] Enemy AI behaves intelligently
- [ ] Difficulty is challenging but fair
- [ ] Game runs at 60 FPS on target devices
- [ ] Story beats are clear & impactful

### Technical Acceptance Criteria
- [ ] Code is modular & maintainable
- [ ] No memory leaks or crashes
- [ ] Save/load system works reliably
- [ ] iOS export builds successfully
- [ ] All major systems are tested

---

## Known Issues & Considerations

- Asset creation is time-intensive; prioritize high-quality Chikushō visuals
- iOS signing requires developer account setup
- Performance optimization may require profiling on physical device
- Dialogue system design pending narrative team input

---

## Milestone Tracking

| Phase | Target Date | Status | Notes |
|-------|-------------|--------|-------|
| Phase 1 | 2026-12-10 | 🟡 In Progress | Technical foundation |
| Phase 2 | 2026-12-31 | 🔴 Pending | Vertical slice critical |
| Phase 3 | 2027-01-15 | 🔴 Pending | Hub world |
| Phase 4 | 2027-02-01 | 🔴 Pending | Core systems |
| Phase 5 | 2027-03-15 | 🔴 Pending | Additional realms |
| Phase 6 | 2027-04-01 | 🔴 Pending | Polish |

---

**Last Updated**: 2026-11-26  
**Next Review**: After iOS configuration complete
