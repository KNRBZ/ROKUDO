# ROKUDŌ - Asset Guidelines

## Visual Style Overview

ROKUDŌ uses a handcrafted, illustrative 2D art style inspired by:
- Hand-painted fantasy illustrations
- Japanese traditional art aesthetics
- Atmospheric lighting and depth
- Clear, readable character silhouettes
- Expressive, detailed animation

**NO** geometric placeholders, programmer art, or simple shapes as final assets.

---

## Character Design Guidelines

### Tanuki Character

#### Humanoid Form
- Upright bipedal posture
- Distinct animal features (ears, tail, paws visible)
- Expressive facial features
- Clear silhouette
- Detailed clothing/natural features blend
- Height reference: ~1.5-2 tile sizes

**Key Features**:
- Visible personality through idle animations
- Flexible hands/arms for weapon handling
- Dynamic tail expressing emotions
- Quick, precise movement

#### Animal (Tanuki) Form
- Four-legged quadruped
- More compact, dense silhouette
- Furry, cute appearance (but not cartoony)
- Rounded proportions
- Tail more prominent
- Height reference: ~1 tile size

**Key Features**:
- Lower center of gravity
- Quick, darting movements
- Curl/roll into ball ability
- More agile and sneaky appearance

### Animation Requirements Per Character

Each character requires these animation sets:

**Locomotion**:
- Idle (2-3 frame cycles)
- Walk (6-8 frame cycles)
- Run/Sprint (6-8 frame cycles)
- Jump (rise, apex, fall)
- Land (1-2 frame)

**Combat** (Varies by form):
- Light Attack (3-4 frame)
- Heavy Attack (4-5 frame)
- Combo Continuation (2-3 sequences)
- Parry/Block
- Dodge/Roll
- Hit Reaction (knockback)

**Special States**:
- Transformation sequence (smooth blending, 15-20 frames)
- Stun/Daze
- Knockdown/Getup

**Form-Specific**:
- Humanoid: Weapon wielding, climbing, interacting with objects
- Tanuki: Curling, burrowing, sneaking behaviors

### Sprite Sheet Organization

**Format**: Horizontal sprite sheet (PNG, 32-bit RGBA)
**Grid**: Uniform frame size, consistent spacing
**Naming**: `[character]_[action]_[direction].png`

Example:
```
tanuki_walk_right.png (8 frames @ 64x64)
tanuki_attack_up.png (4 frames @ 128x96)
boss_kappa_attack_phase1.png (6 frames @ 256x256)
```

**Quality Standards**:
- Minimum 2x screen resolution
- Anti-aliased edges
- No visible compression artifacts
- Consistent pixel density across all sprites
- Proper alpha transparency (no white fringes)

---

## Enemy & Boss Design

### Enemy Design Template

**Visual**:
- Distinct silhouette
- Readable animation frames
- Consistent style with environment
- Clear "weak points" or vulnerabilities

**Animation**:
- Idle/patrol loops
- Attack wind-up (telegraphing)
- Attack execution (clear hit frame)
- Damage reaction (knockback)
- Death sequence

**Examples - Chikushō Realm Enemies**:

#### Kitsune (Fox Spirit)
- Vulpine features (fox ears, tail, features)
- Clothing hints at mystical nature
- Quick, darting animations
- Color palette: Orange, cream, mystical blues

#### Jorōgumo (Spider Woman)
- Spider & humanoid hybrid
- Multiple limbs or suggested limbs
- Unsettling grace
- Color palette: Dark browns, iridescent, greens

### Boss Design

Bosses require:
- Iconic, memorable design
- Multiple animation sets (phase-specific)
- Clear attack patterns with visual telegraphing
- Larger sprite size (2-4x normal enemy)
- Distinctive color scheme
- Environmental interaction visuals

**Example - Kappa (First Boss)**:
- Turtle-like features with humanoid elements
- Aquatic design (shells, water elements)
- Water attack animations
- Diving/surfacing sequences
- Color palette: Deep teals, greens, aquatic blues, gold accents

---

## Environment Design

### Tileset Guidelines

**Chikushō (Animal Realm) - Forest**

Create modular tileset:
- Base ground tiles (grass, dirt, moss)
- Transition tiles (grass→stone, water→land)
- Tall elements (trees, rocks, bamboo)
- Interactive elements (chests, doors, NPCs)
- Hazards (water, spikes, fire)

**Tile Size**: 64x64 pixels (at 2x resolution = 32x32 game units)

**Organization**:
```
Tileset Structure:
├── Ground Layer
│   ├── Grass variants (3-4 types)
│   ├── Dirt variants (2-3 types)
│   └── Stone variants (2-3 types)
├── Obstacle Layer
│   ├── Tree bases
│   ├── Rock formations
│   └── Bamboo patches
├── Decoration Layer
│   ├── Foliage details
│   ├── Moss/lichen
│   └── Fallen leaves
└── Interactive Layer
    ├── Chests
    ├── NPCs
    └── Hazards
```

### Background/Parallax Layers

Multi-layer background for depth:
- **Far Background**: Sky/atmosphere (slowest parallax)
- **Mid Background**: Distant trees/landscape
- **Near Background**: Close foliage (fastest parallax)
- **Foreground**: Optional (over character)

**Parallax Speed**: 0.3-0.5x camera speed for each layer

### Lighting & Shadows

- **Directional Lighting**: Key light direction consistent per scene
- **Ambient Lighting**: Base color tone
- **Shadow Casting**: Shadows under characters/objects
- **Dynamic Lighting**: Torches, spells, effects
- **Color Grading**: Per-realm mood (warm vs cool, bright vs dark)

---

## UI Asset Guidelines

### HUD Elements

**Health Bar**:
- Clear fill gradient
- Background color contrast
- Damage flash animation
- Font clear at small sizes

**Chi Bar**:
- Distinct color (blue, cyan, purple)
- Different visual style from health
- Smooth drain/fill animation

**Icons**:
- 64x64 or 128x128 at 2x resolution
- Clear silhouettes
- Consistent stroke weight
- Distinct colors for quick recognition

### Menu Backgrounds

- Thematic to current realm/location
- Readable with text overlay
- Subtle animation or parallax
- Consistent branding

### Fonts

- **UI Font**: Clean, readable sans-serif (Noto Sans recommended)
- **Title Font**: Distinctive, stylistic font matching aesthetic
- **Sizes**: 
  - Menu titles: 48pt
  - Menu text: 24pt
  - HUD numbers: 20pt
  - Dialogue: 20pt

---

## Audio Asset Guidelines

### Music

**Style**: Japanese instruments + modern fantasy orchestration

**Requirements Per Track**:
- Loopable (seamless loop point)
- Consistent energy level
- Clear thematic identity
- Dynamic response to gameplay events

**Instruments**:
- Shakuhachi (bamboo flute)
- Koto (13-string zither)
- Taiko (drums)
- Shamisen (3-string lute)
- Flutes, strings, synthesizers

**Delivery Format**: OGG Vorbis (compressed) or WAV (uncompressed)

### Sound Effects

**Categories**:
- Footsteps (varies by surface)
- Weapon impacts (varies by weapon type)
- Enemy attacks & reactions
- Ambience (wind, water, wildlife)
- UI feedback (clicks, opens, closes)
- Spell/ability effects

**Requirements**:
- Clear attack transient
- Minimal tail (quick decay)
- Mono or stereo as appropriate
- Properly normalized (-6dB to -3dB peak)

**File Format**: OGG (compressed) or MP3

---

## Workflow & Pipeline

### Asset Submission Process

1. **Source Files**: Keep in private working directory
   - PSD (Photoshop), Clip Studio Paint, Procreate
   - XCF (GIMP)
   - Krita files
   
2. **Export**:
   - PNG at 2x resolution (highest quality)
   - Transparent background (RGBA)
   - Properly named files
   
3. **Quality Check**:
   - Visual inspection at game resolution
   - Transparency quality
   - Animation frame count verification
   - File size optimization
   
4. **Commit**:
   - Place in appropriate asset folder
   - Update asset manifest if needed
   - Write commit message describing asset

### File Organization

```
assets/
├── characters/
│   ├── tanuki/
│   │   ├── humanoid_idle.png
│   │   ├── humanoid_walk.png
│   │   ├── humanoid_run.png
│   │   ├── humanoid_attack_light.png
│   │   ├── humanoid_attack_heavy.png
│   │   ├── animal_idle.png
│   │   ├── animal_walk.png
│   │   └── transform.png
│   └── npcs/
│       └── [npc_character]_[action].png
├── enemies/
│   ├── chikusho/
│   │   ├── kitsune_idle.png
│   │   ├── kitsune_attack.png
│   │   └── jorougumo_*.png
│   └── [realm]/
│       └── [enemy]_*.png
├── bosses/
│   ├── kappa_idle.png
│   ├── kappa_attack_phase1.png
│   ├── kappa_attack_phase2.png
│   └── [boss_name]_*.png
├── environments/
│   ├── chikusho/
│   │   ├── tileset_forest.png
│   │   ├── background_far.png
│   │   ├── background_mid.png
│   │   └── background_near.png
│   └── [realm]/
│       └── [specific assets]
├── ui/
│   ├── hud_health_bar.png
│   ├── hud_chi_bar.png
│   ├── icon_attack.png
│   ├── icon_dash.png
│   └── [ui_element].png
├── effects/
│   ├── hit_impact.png
│   ├── damage_number.png
│   ├── particle_spark.png
│   └── [effect_name].png
└── audio/
    ├── music/
    │   ├── realm_chikusho.ogg
    │   ├── boss_kappa.ogg
    │   └── [track_name].ogg
    └── sfx/
        ├── footstep_grass.ogg
        ├── attack_impact.ogg
        ├── ui_click.ogg
        └── [sfx_name].ogg
```

---

## Quality Checklist

Before considering an asset complete:

- [ ] Visual style matches established aesthetic
- [ ] No programmer art or geometric placeholders
- [ ] All required animation frames present
- [ ] Transparent backgrounds properly applied
- [ ] No visible compression artifacts
- [ ] Proper file naming and organization
- [ ] File size optimized but quality maintained
- [ ] Animation tested at game resolution
- [ ] Visually verified in context (in-game)
- [ ] Documented in asset manifest

---

## Legal & Licensing

- All assets must be original creations
- If using reference or inspiration, document source
- Do not use copyrighted material (characters, music, etc.)
- Include proper attribution for any licensed assets
- Maintain asset source files for future modifications

---

**Last Updated**: 2026-11-26
