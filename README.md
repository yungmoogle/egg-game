# Eggroll

A fully managed Roblox project using Rojo, Wally, and Lune.

## Quick Start

```bash
git clone <repo-url>
cd eggroll
rokit install          # Install tools (rojo, wally, lune)
wally install          # Install packages (React, etc.)
rojo build -o game.rbxl  # Build the place file

# Open game.rbxl in Roblox Studio
```

## Project Structure

```
eggroll/
├── src/
│   ├── client/           # Client scripts (StarterPlayerScripts)
│   ├── character/        # Character scripts (StarterCharacterScripts)
│   ├── server/           # Server scripts (ServerScriptService)
│   └── shared/           # Shared modules (ReplicatedStorage)
│       ├── EggModules/       # Egg physics, UI, effects
│       ├── Items/            # Grapple hook, jetpack, item UI
│       ├── GameCustomization/ # Skins, trails, applicators
│       ├── CustomizationSystem/ # Loader, constants
│       └── StageConfig.luau
├── assets/               # Exported .rbxm files
│   ├── Workspace/
│   │   ├── Lobby.rbxm
│   │   ├── Stages.rbxm
│   │   ├── Props.rbxm
│   │   └── TrackPieceWorkshop.rbxm
│   ├── ServerStorage/
│   │   ├── Entities.rbxm
│   │   ├── StageTemplates.rbxm
│   │   └── TrackPieces.rbxm
│   ├── ReplicatedStorage/
│   │   ├── SkinRemotes.rbxm
│   │   └── CustomizationRemotes.rbxm
│   ├── StarterCharacter.rbxm
│   ├── Terrain.rbxm
│   └── Lighting.rbxm
├── .lune/
│   └── export-assets.luau  # Asset export script
├── Packages/             # Wally packages (gitignored)
├── default.project.json
├── rokit.toml            # Tool versions
├── wally.toml            # Package dependencies
└── wally.lock            # Lock file
```

## Tools

| Tool | Purpose |
|------|---------|
| [Rokit](https://github.com/rojo-rbx/rokit) | Toolchain manager |
| [Rojo](https://rojo.space/) | Sync files to Roblox Studio |
| [Wally](https://wally.run/) | Package manager |
| [Lune](https://lune-org.github.io/docs/) | Luau runtime for automation |

---

## Studio Organization Guidelines

Keep your Roblox Studio project organized for easy exporting:

### Workspace Structure

```
Workspace/
├── Terrain            (auto-handled)
├── Camera             (auto-handled)
├── Lobby/             (folder - lobby content)
├── Stages/            (folder - all stages)
├── Props/             (folder - loose meshes, decals, decorations)
└── TrackPieceWorkshop/ (folder - track building area)
```

### Rules

1. **No loose items in Workspace** - always put things in named folders
2. **No special characters** in names - avoid `/`, `\`, `:`, `*`, `?`, `"`, `<`, `>`, `|`
3. **Group related things** - meshes go in Props, stages go in Stages, etc.
4. **Use clear names** - `TungTung1` not `Meshes/tung tung`

### Service Organization

| Service | What goes there |
|---------|-----------------|
| Workspace | Game world (in folders: Lobby, Stages, Props, etc.) |
| ServerStorage | Templates, entities, server-only assets |
| ReplicatedStorage | Shared modules (managed by Rojo) + RemoteEvents folders |
| ServerScriptService | Server scripts (managed by Rojo) |
| StarterPlayerScripts | Client scripts (managed by Rojo) |
| StarterCharacterScripts | Character scripts (managed by Rojo) |

---

## Daily Workflow

### Working on Code

```bash
rojo serve
# Connect via Rojo plugin in Studio
# Edit code in VS Code - changes sync live
```

### After Changing Things in Studio

When you modify models, terrain, lighting, etc. in Studio:

```bash
# 1. Save your place
#    File > Download a Copy > eggroll.rbxl

# 2. Export assets
lune run export-assets eggroll.rbxl

# 3. Commit
git add assets/
git commit -m "Update assets"
git push
```

### Building the Place from Scratch

```bash
rojo build -o game.rbxl
# Open game.rbxl in Studio
```

---

## Commands Reference

| Command | Description |
|---------|-------------|
| `rokit install` | Install/update tools |
| `wally install` | Install packages |
| `rojo serve` | Start live sync server |
| `rojo build -o game.rbxl` | Build place from project |
| `lune run export-assets <file>` | Export Studio assets to .rbxm |

---

## What Gets Committed

| Path | Committed | Notes |
|------|-----------|-------|
| `src/` | Yes | Scripts |
| `assets/` | Yes | Exported models/terrain |
| `.lune/` | Yes | Automation scripts |
| `default.project.json` | Yes | Build config |
| `rokit.toml` | Yes | Tool versions |
| `wally.toml` | Yes | Package deps |
| `wally.lock` | Yes | Reproducible builds |
| `Packages/` | No | Run `wally install` |
| `*.rbxl` / `*.rbxlx` | No | Run `rojo build` |

---

## How It Works

This is a **fully managed** Rojo setup:

1. **Scripts** live in `src/` - synced via Rojo
2. **Assets** (models, terrain) are exported from Studio as `.rbxm` files using Lune
3. **Packages** (React, etc.) are managed by Wally
4. **Place files** are generated from project config + assets

Anyone can clone and build the complete game:
```bash
rokit install && wally install && rojo build -o game.rbxl
```

---

## Packages

Managed via [Wally](https://wally.run/). See `wally.toml`.

Current packages:
- `react` - React for Roblox
- `react-roblox` - React Roblox renderer
