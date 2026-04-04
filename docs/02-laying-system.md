# Laying System

## Overview

The laying system allows players to lie down on beds, couches, medical tables, and other horizontal surfaces. It shares the same foundational architecture as the core sitting system but uses a distinct animation set and a directional exit mechanic based on the player's camera angle.

All logic resides in `client.lua`.

---

## Workflow

```
Player triggers /lay or targeting interaction
         │
         ▼
LayOnClosestBed()
  ├─ GetAvailableBed()           ← scan nearby objects from Models[]
  ├─ CanPlayerReachSeat()        ← shared raycast path check
  ├─ CanPlayerSitInSeat()        ← shared tilt / position validity
         │
         ▼
    LayDownOnBed(data)
  ├─ Load lay animation from Config.BedTypes
  ├─ Teleport OR walk to lay position
  ├─ Wait → apply anim with offset
  ├─ FreezeEntityPosition()
  ├─ SetEntityCollision(false)
         │
         ▼
    sit:checkThread (shared monitoring loop)
         │
         ▼
    GetUpFromBed()
  ├─ Determine exit direction from GetGameplayCamRelativeHeading()
  ├─ Play directional exit animation
  ├─ Restore collision + unfreeze
  ├─ Fire sit:onGetUp { type = 'lay' }
```

---

## Key Functions

### `LayOnClosestBed()`

Entry point called by `/lay` and targeting interactions.

1. Calls `GetAvailableBed()` to find the nearest layable entity.
2. Passes the result to `LayDownOnBed(data)`.

### `GetAvailableBed()`

Mirrors `GetAvailableSeat()` but filters for entries that have a `lay` definition in `Models[]` instead of `sit`.

- Respects `Config.MaxInteractionDist`.
- Returns the closest valid bed/lay surface.

### `LayDownOnBed(data)`

Core execution function:

1. Looks up the lay animation config from `Config.BedTypes[data.type]`.
2. Teleports or walks the player to the position defined in the lay seat's `vector4`.
3. Plays the animation via `TaskPlayAnim()` with the configured offset.
4. Freezes position and disables collision.
5. Fires the `sit:onLay` event.
6. Starts the shared `sit:checkThread` monitoring loop.

### `GetUpFromBed()`

Handles the exit sequence with a directional animation:

1. Reads `GetGameplayCamRelativeHeading()` to determine if the player is facing "left" or "right" relative to the bed.
2. Selects the appropriate exit animation (`getup_left` / `getup_right`) from the bed type config.
3. Plays the exit animation and awaits completion.
4. Calls cleanup: unfreeze, restore collision, reset metadata.
5. If `Config.AlwaysTeleportToSeat` is `true`, teleports the player back to their pre-lay position (`metadata.lastPos`).
6. Fires `sit:onGetUp` with `{type = 'lay'}`.

---

## Bed Type Configuration

Bed types are defined in `config.lua` under `Config.BedTypes`:

```lua
Config.BedTypes = {
    bed = {
        anim = { dict = 'switch@trevor@bed', name = 'in_bed_loop' },
        offset = vector4(0.0, 0.0, 0.5, 0.0),
        exitLeft  = { dict = 'anim@scripted@...', name = 'getup_l' },
        exitRight = { dict = 'anim@scripted@...', name = 'getup_r' },
    },
    layside = {
        anim   = { dict = '...', name = 'lay_idle' },
        offset = vector4(0.0, 0.0, 0.2, 0.0),
    },
    medical = {
        scenario = 'PROP_HUMAN_BED_SLEEP',
    },
    -- ...
}
```

The `exitLeft` / `exitRight` keys are optional. If absent, the player simply stands up without an exit animation.

---

## State / Metadata (Laying-specific fields)

| Field | Type | Description |
|-------|------|-------------|
| `isLaying` | bool | Player is currently laying |
| `entity` | number | Entity handle of the bed/couch object |
| `type` | string | Lay type key (e.g. `'bed'`, `'layside'`) |
| `animation` | table | `{dict, name}` of active animation |
| `targetPos` | vector4 | World position and heading of the lay spot |
| `lastPos` | vector3 | Player position before laying down |

---

## Teleport Mode

When `Config.AlwaysTeleportToSeat = true`:

- The player is teleported directly to the lay position instead of walking.
- On exit, the player is teleported back to `metadata.lastPos`.

This is useful for roleplay servers where immersive walking animations are not desired for every interaction.

---

## Supported Lay Types

| Type | Description |
|------|-------------|
| `bed` | Standard bed (e.g. in-game house beds) |
| `lay` | Flat couch or bench |
| `layside` | Side-lying on a couch |
| `layside_reverse` | Side-lying, mirrored direction |
| `busstop` | Bench at a bus stop |
| `medical` | Medical table / hospital bed |
| `tattoo` | Tattoo artist client table |
| `default` | Fallback for unknown types |

---

## Shared Infrastructure

The laying system reuses these functions from the core sitting system:

- `CanPlayerReachSeat(entity, pos)` – Raycast line-of-sight check.
- `CanPlayerSitInSeat(entity, data)` – Object tilt validation.
- `sit:checkThread` – Auto-exit monitoring loop.
- Metadata object – Shared state table.
