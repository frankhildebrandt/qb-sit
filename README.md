# qb-sit

**Version**: 1.0.0  
**Author**: SK Official  
**License**: Apache License 2.0  
**Framework**: FiveM (Cerulean) · GTA 5 · Lua 5.4

A comprehensive sitting and laying system for FiveM roleplay servers. Players can sit on chairs, benches, and hundreds of other GTA 5 objects, or lay down on beds, couches, and medical tables — with correct animations, proper positioning, multi-seat support, and deep integration with popular targeting systems.

---

## Features

- Sit on 300+ supported GTA 5 object models with correctly placed, rotation-aware positioning
- Lay down on beds, couches, and medical surfaces with directional get-up animations
- Preset zones for 50+ vanilla and Gabz custom interiors, toggle-enabled per location
- Targeting integration: `ox_target`, `qb-target`, `qtarget`, or commands-only
- Optional proximity prompts and on-screen help text
- Full controller support alongside keyboard
- Public export API for cross-script integration
- Developer debug mode with 3D overlays and calibration commands

---

## File Structure

```
qb-sit/
├── fxmanifest.lua   FiveM resource manifest
├── config.lua       All settings, localization, key bindings, seat/bed types
├── list.lua         Model hash → seat/lay definitions + PolyZone location data
└── client.lua       Core runtime: sitting, laying, targeting, input, exports
```

---

## Quick Start

### 1. Install dependencies

Ensure one of the following is installed and started before `qb-sit`:

- [`ox_target`](https://github.com/overextended/ox_target) (recommended)
- `qb-target`
- `qtarget`
- Or set `Config.Target = false` to use commands only

### 2. Add to server.cfg

```cfg
ensure qb-sit
```

### 3. Configure

Edit `config.lua`:

```lua
Config.Target = 'ox_target'          -- set your targeting system
Config.MaxInteractionDist = 2.0      -- interaction range in meters
Config.AlwaysTeleportToSeat = false  -- walk vs. teleport to seat
Config.ReduceStress = false          -- enable QBCore stress reduction
```

Enable only the preset locations your server has installed:

```lua
Config.PresetLocations = {
    mrpd             = true,
    gabz_mrpd        = false,  -- disable if Gabz MRPD not installed
    gabz_pillbox     = true,
    -- ...
}
```

### 4. Player usage

| Action | Command | Key (default) |
|--------|---------|---------------|
| Sit on nearest seat | `/sit` | `E` |
| Lay on nearest bed | `/lay` | `G` |
| Stand up | `/standup` or `/getup` | `X` |

---

## Systems & Tools

Detailed documentation for each system:

| System | Description | Documentation |
|--------|-------------|---------------|
| Core Sitting System | Detects, validates, and animates sitting on nearby objects | [docs/01-core-sitting-system.md](docs/01-core-sitting-system.md) |
| Laying System | Laying down on beds and couches with directional exit animations | [docs/02-laying-system.md](docs/02-laying-system.md) |
| Model Definition System | Database of 300+ object model hashes mapped to seat positions | [docs/03-model-definition-system.md](docs/03-model-definition-system.md) |
| PolyZone System | Preconfigured seating zones for 50+ vanilla and custom interiors | [docs/04-polyzone-system.md](docs/04-polyzone-system.md) |
| Targeting Integration | Abstraction layer for ox_target / qb-target / qtarget | [docs/05-targeting-integration.md](docs/05-targeting-integration.md) |
| Configuration System | All settings, localization, key bindings, and type definitions | [docs/06-configuration-system.md](docs/06-configuration-system.md) |
| Input & Control System | Commands, key bindings, prompts, and input blocking | [docs/07-input-control-system.md](docs/07-input-control-system.md) |
| Event System | Events fired and accepted for cross-script integration | [docs/08-event-system.md](docs/08-event-system.md) |
| Export System | Public Lua API for state queries and action triggers | [docs/09-export-system.md](docs/09-export-system.md) |
| Debug System | 3D overlays, calibration commands, and F8 console logging | [docs/10-debug-system.md](docs/10-debug-system.md) |

---

## Architecture Overview

```
fxmanifest.lua
  └─ loads: config.lua → list.lua → client.lua

client.lua
  ├─ Startup
  │   ├─ SetupSeats()        register targeting on all Models[].sit hashes
  │   ├─ SetupBeds()         register targeting on all Models[].lay hashes
  │   └─ SetupPolyZones()    register box zones from PolyZones[]
  │
  ├─ Sitting Flow
  │   ├─ SitOnClosestSeat()
  │   │   ├─ GetAvailableSeat()        scan CObject pool vs Models[]
  │   │   ├─ CanPlayerReachSeat()      raycast path check
  │   │   ├─ CanPlayerSitInSeat()      tilt + position validity
  │   │   └─ SitOnSeat(data)           animate + freeze + monitor
  │   └─ StopSitting()                 cleanup + fire sit:onGetUp
  │
  ├─ Laying Flow
  │   ├─ LayOnClosestBed()
  │   │   └─ LayDownOnBed(data)        animate + freeze + monitor
  │   └─ GetUpFromBed()                directional exit + cleanup
  │
  ├─ Input
  │   ├─ RegisterCommand /sit /lay /standup
  │   ├─ RegisterKeyMapping E / G / X
  │   └─ Prompt thread (optional)
  │
  ├─ Exports (IsSitting, IsLaying, GetClosestSeat, ...)
  └─ Debug thread (optional)
```

---

## Adding New Seats

1. Find the object's model name (e.g. `prop_chair_new_01a`) and its hash.
2. Add an entry to `Models` in `list.lua`:

```lua
[GetHashKey('prop_chair_new_01a')] = {
    sit = {
        type  = 'chair',
        seats = { [1] = vector4(0.0, -0.1, 0.05, 180.0) }
    }
}
```

3. Use `/sit:debug` to visualize and calibrate the offset.

See [Model Definition System](docs/03-model-definition-system.md) for full details.

---

## Dependencies

| Dependency | Required | Purpose |
|------------|----------|---------|
| FiveM server build ≥ 5181 | Yes | Runtime |
| `/assetpacks` | Yes | Asset loading |
| `ox_target` / `qb-target` / `qtarget` | One of, or none | Targeting UI |

---

## License

Licensed under the [Apache License 2.0](LICENSE).
