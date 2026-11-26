# ROKUDŌ

**An isometric 2D action-adventure game with roguelite and survival elements for iOS**

## Overview

ROKUDŌ is a handcrafted, high-quality action-adventure game inspired by Japanese mythology and games like Hades. The player guides a Tanuki through six mythological realms of the afterlife, each representing different aspects of human existence.

### Key Features

- **Isometric 2D Perspective**: Handcrafted 2D environments with atmospheric depth
- **Dual-Form Protagonist**: Switch between humanoid and animal Tanuki forms
- **Rich Combat System**: Multiple weapon forms, Yin/Yang abilities, Chi energy system
- **Moral Choice System**: Karma-based decisions with real story consequences
- **Six Realms**: Each with unique environment, enemies, bosses, and mechanics
  - Naraka (Hell) - Fire and punishment
  - Gaki (Hungry Ghosts) - Scarcity and greed
  - Chikushō (Animals) - Nature and instinct
  - Ashura (War) - Conflict and power
  - Ningen (Humans) - Decisions and hope
  - Ten (Heaven) - Perfection and pride

- **Hub World**: "The Between" for preparation, crafting, and dialogue
- **Dynamic Storytelling**: Story told through environment, characters, and player choices

## Development Status

**Current Phase**: Phase 1 - Technical Foundation

This project is under active development. See [DEVELOPMENT.md](DEVELOPMENT.md) for detailed progress and roadmap.

## Project Structure

```
ROKUDO/
├── assets/              # All game assets (graphics, audio, fonts)
├── scenes/              # Godot scene files (.tscn)
├── scripts/             # GDScript source code
├── data/                # Game data files (JSON/resource definitions)
├── tests/               # Unit and integration tests
└── .github/workflows/   # CI/CD automation
```

## Technical Requirements

- **Engine**: Godot 4.1+
- **Language**: GDScript
- **Target Platform**: iOS (iPhone, Landscape-only)
- **Target FPS**: 60 FPS
- **Display**: 1024x576 (Landscape), Safe Area support, Dynamic Island support

## Building for iOS

### Prerequisites
- Godot 4.1+ with iOS export templates
- Xcode 14+
- Apple Developer Account (for signing/deployment)

### Export Steps
1. Open project in Godot
2. Go to Project → Export
3. Select iOS export configuration
4. Configure signing certificates
5. Export as IPA

See [BUILDING.md](BUILDING.md) for detailed instructions.

## Architecture

ROKUDŌ uses a modular architecture with clear separation of concerns:

- **Core Systems**: Game state, input, camera, scene management
- **Player System**: Character controller, animation state machine, abilities
- **Combat System**: Combat manager, hit detection, feedback
- **Enemy AI**: Individual behavior trees, aggro system
- **World Systems**: Level management, dialogue, quests, inventory
- **UI System**: HUD, menus, screen management

See [ARCHITECTURE.md](ARCHITECTURE.md) for technical details.

## Code Style & Conventions

- **Language**: GDScript
- **Naming**: snake_case for functions/variables, PascalCase for classes
- **Signals**: Use Godot signals for event communication
- **Comments**: Only for non-obvious logic
- **Organization**: Scenes and scripts organized by functional area

See [CONTRIBUTING.md](CONTRIBUTING.md) for detailed guidelines.

## Asset Guidelines

### Visual Style
- Handcrafted 2D illustrations
- Detailed, expressive character designs
- Atmospheric lighting and shadows
- Clear, readable silhouettes

### Sprite Quality
- High resolution (2x+ screen size)
- PNG with transparency
- Proper sprite sheet organization
- Consistent scaling and alignment

See [ASSET_GUIDELINES.md](ASSET_GUIDELINES.md) for complete requirements.

## Contributing

This project is under single-developer active development with AI assistance. For contribution guidelines, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[To be determined - using this for development]

## Credits

- **Game Design & Technical Direction**: KNRBZ
- **AI Development Assistance**: GitHub Copilot
- **Engine**: Godot Engine 4.1+

---

**Last Updated**: 2026-11-26  
**Development Phase**: Phase 1 - Technical Foundation
