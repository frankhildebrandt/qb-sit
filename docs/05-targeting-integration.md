# Targeting Integration System

## Overview

The targeting integration system connects `qb-sit` to whichever third-party targeting solution the server has installed. It registers interactive options ("Sit Down", "Lay Down") on eligible objects and zones, so players can interact with them via a point-and-click or context-menu targeting UI rather than only using keyboard commands.

All targeting logic resides in `client.lua`.

---

## Supported Targeting Systems

| Value | System | Notes |
|-------|--------|-------|
| `'ox_target'` | Overextended ox_target | Default and recommended |
| `'qb-target'` | QBCore qb-target by BerkieBb | Legacy QBCore option |
| `'qtarget'` | Linden's qtarget | Older community target |
| `false` | Disabled | Players use commands only |

Set the active system in `config.lua`:

```lua
Config.Target = 'ox_target'
```

---

## Abstraction Layer

Rather than calling ox_target or qb-target APIs directly throughout the code, all targeting calls are routed through three internal wrapper functions. These wrappers branch on `Config.Target` and call the appropriate native API:

### `AddTargetModel(models, options)`

Registers interactive options on one or more object model hashes.

```lua
-- Internal signature
AddTargetModel(
    { GetHashKey('prop_chair_01a'), ... },
    {
        { label = Config.Locales.sitdown, action = function(entity) SitOnClosestSeat() end },
    }
)
```

**ox_target**: calls `exports.ox_target:addModel()`  
**qb-target**: calls `exports.qb-target:AddTargetModel()`  
**qtarget**: calls `exports.qtarget:addModel()`

### `AddCircleZone(name, center, radius, options)`

Registers a spherical interaction zone (used for some PolyZone seats).

### `AddBoxZone(name, center, length, width, options)`

Registers a rectangular interaction zone. Used for all PolyZone-based locations where the exact hit area shape matters (e.g., a specific seat in a diner booth).

---

## Setup Flow

When the resource starts, three setup functions run in sequence:

### `SetupSeats()`

1. Collects all model hashes from `Models[]` that have a `sit` definition.
2. Calls `AddTargetModel()` once with the full list and a "Sit Down" option.

### `SetupBeds()`

1. Collects all model hashes from `Models[]` that have a `lay` definition.
2. Calls `AddTargetModel()` once with the full list and a "Lay Down" option.

### `SetupPolyZones()`

1. Iterates `PolyZones[]` from `list.lua`.
2. For each enabled location, iterates all `polys` entries.
3. Calls `AddBoxZone()` for each poly using its `poly.center`, `poly.length`, and `poly.width`.
4. The options array is built dynamically: includes "Sit Down" if the poly has a `sit` key, "Lay Down" if it has a `lay` key, and both if it has both.

---

## Option Labels

Interaction labels are pulled from `Config.Locales` to support multiple languages:

```lua
Config.Locales = {
    sitdown  = 'Sit Down',
    laydown  = 'Lay Down',
    getup    = 'Stand Up',
}
```

Change these strings to localize the targeting menu labels.

---

## Icon Support (ox_target)

When using `ox_target`, each option can include an icon key:

```lua
{ label = 'Sit Down', icon = 'fas fa-chair', action = ... }
```

Icons are Font Awesome classes. Customize them in the option builder inside `SetupSeats()` and `SetupBeds()`.

---

## Disabling Targeting

Set `Config.Target = false` to disable all targeting registration. Players will interact exclusively via `/sit`, `/lay`, and keyboard bindings. This is useful on servers that use a different interaction system not listed above, or that prefer commands-only flow.

---

## Relationship with Prompt System

The targeting system and the prompt system (`Config.UsePrompts`) are independent:

- **Targeting**: Point-and-click UI overlay, registered once at startup on models/zones.
- **Prompts**: Proximity text displayed on-screen when the player is near a seat, no pointing required.

Both can be enabled simultaneously. They trigger the same underlying actions (`SitOnClosestSeat`, `LayOnClosestBed`).
