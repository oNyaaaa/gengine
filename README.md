Counter: ![](https://komarev.com/ghpvc/?username=oNyaaaa&color=green)
#

[![IMAGE ALT TEXT HERE](https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQJB17t2K6ZW7cF6968tpKKD-i8bTxCpkiHqHOFMSjDmg&s)](https://discord.gg/sJTPKJsfJ2)
#

[![IMAGE ALT TEXT HERE](https://img.youtube.com/vi/6ttxM8QytEU/0.jpg)](https://www.youtube.com/watch?v=6ttxM8QytEU)

# gEngine

A custom Garry's Mod Lua framework built around engine utilities, client/server communication, anti-cheat experiments, vehicle customization, and reusable VGUI components.

## Features

### 🛡️ Anti-Cheat System
- Client heartbeat communication.
- Console variable monitoring.
- Experimental ESP detection.
- Aimbot-related behaviour monitoring.
- Player movement and timescale checks.
- Administrator detection notifications.

### 🚗 Vehicle Customization
- Vehicle glow effects.
- Dynamic lighting effects.
- Custom vehicle interaction menu.
- Networked vehicle effects.
- `engine_pimpmyride` console command. [Must be looking at the vehicle]

### 🎨 VGUI Library
Custom reusable Derma components:

- `Engine_Button` – Custom clickable button.
- `EngineScroll` – Custom scroll panel.
- `engine_frame` – Custom frame.

### ⚙️ Framework
- Automatic Lua file loading.
- Shared, client, and server file separation.
- Recursive directory loading.
- Centralized `SH.Engine` namespace.
- Network communication between client and server.

## Installation

1. Download or clone this repository.
2. Place the Lua files inside your Garry's Mod addon.
3. Ensure the folder structure is preserved.
4. Start your server and check the console for `[gengine]` loading messages.

## Console Commands

| Command | Description |
|---|---|
| `engine_pimpmyride` | Opens the vehicle customization menu. |

## Directory Structure

```text
lua/
├── autorun/
│   └── gengine.lua
└── gengine/
    ├── core/
    │   ├── cl_dots.lua
    │   └── cl_engine_vincity.lua
    ├── server/
    │   ├── sv_core.lua
    │   └── sv_emgine.lua
    ├── shared/
    │   ├── sh_config.lua
    │   └── sh_deployable.lua
    └── ui/
        ├── button.lua
        ├── dscrollpnale.lua
        ├── frame.lua
        ├── label.lua
        └── liniker.lua
```

## Requirements

- Garry's Mod
- Lua environment with Garry's Mod APIs
- Server and client Lua execution

## Development Status

gEngine is a personal development project. Features and systems are experimental and may change as development continues.

Anti-cheat functionality should not be considered production-ready or guaranteed to detect cheats.

## Author

Developed by **oNyaaaa**.
