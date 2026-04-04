# Core Sitting System

## Overview

The core sitting system is the central feature of `qb-sit`. It enables players to sit on any supported chair, bench, barstool, or seat object in the GTA 5 world. The system dynamically detects nearby sitable objects, validates reachability, applies the correct animation or scenario, and manages the player state while seated.

All logic resides in `client.lua`.

---

## Workflow

```
Player triggers /sit or targeting interaction
         │
         ▼
SitOnClosestSeat()
  ├─ GetAvailableSeat()          ← scan nearby objects from Models[]
  ├─ CanPlayerReachSeat()        ← raycast path check
  ├─ CanPlayerSitInSeat()        ← object tilt / position valid
         │
         ▼
    SitOnSeat(data)
  ├─ Load animation dict / scenario
  ├─ Teleport OR walk to seat position
  ├─ Wait 350ms → apply animation with offset
  ├─ FreezeEntityPosition()
  ├─ SetEntityCollision(false)
         │
         ▼
    sit:checkThread (monitoring loop)
  ├─ Distance check → auto-exit if too far
  ├─ Entity deleted → auto-exit
  ├─ Animation broken → auto-exit
         │
         ▼
    StopSitting()
  ├─ ClearPedTasks()
  ├─ Restore collision + unfreeze
  ├─ Fire sit:onGetUp event
```

---

## Key Functions

### `SitOnClosestSeat()`

Entry point called by the `/sit` command and targeting interactions.

1. Calls `GetAvailableSeat()` to find the nearest sitable entity.
2. Passes the result to `SitOnSeat(data)`.

### `GetAvailableSeat()`

Searches the nearby game object pool (`GetGamePool('CObject')`) for entities whose model hash exists in `Models[]` with a `sit` definition.

- Filters by `Config.MaxInteractionDist`.
- Sorts by ascending distance.
- Validates each candidate with `CanPlayerSitInSeat()`.
- Returns the closest valid seat.

### `CanPlayerReachSeat(entity, seatPos)`

Performs a raycast (`StartShapeTestLosProbe`) from the player's position toward the target seat. Returns `false` if an obstruction is detected and `Config.TeleportToLastPosWhenNoRoute` is disabled.

### `CanPlayerSitInSeat(entity, seatData)`

Validates:
- Object tilt (rotation X/Y must be within `Config.MaxTilt` degrees).
- The computed seat world position is not inside geometry (upward raycast).
- Seat is not already occupied by another player.

### `SitOnSeat(data)`

Core execution function. Steps:

1. Marks seat as occupied (`occupied = true` in metadata).
2. Resolves the animation or scenario from the seat `type` mapping in `config.lua`.
3. If `AlwaysTeleportToSeat` is `true`, teleports the player directly; otherwise triggers a walk task.
4. Waits for the player to arrive (distance check loop, 350 ms tick).
5. Plays the animation via `TaskPlayAnim()` or `TaskStartScenarioAtPosition()`.
6. Calls `FreezeEntityPosition(playerPed, true)` and `SetEntityCollision(playerPed, false, false)`.
7. Fires the `sit:onSit` event.
8. Starts `sit:checkThread`.

### `StopSitting()`

Resets all sitting state:

- `ClearPedTasks(playerPed)`
- Restores collision and unfreezes position.
- Resets metadata fields (`isSitting`, `entity`, `type`, etc.).
- Fires `sit:onGetUp` with `{type = 'sit'}`.

---

## State / Metadata

A shared `metadata` table tracks the current sitting state:

| Field | Type | Description |
|-------|------|-------------|
| `isSitting` | bool | Player is currently seated |
| `entity` | number | Entity handle of the seat object |
| `type` | string | Seat type key (e.g. `'chair'`, `'barstool'`) |
| `animation` | table | `{dict, name}` of active animation |
| `frozen` | bool | Whether player is position-frozen |
| `plyFrozen` | bool | Whether player was already frozen before sitting |
| `lastPos` | vector3 | Player position before sitting |
| `targetPos` | vector4 | World position of the seat |

---

## Seat Type Configuration

Seat types are defined in `config.lua` under `Config.SeatTypes`. Each entry maps a type key to an animation scenario or custom anim:

```lua
Config.SeatTypes = {
    chair = {
        scenario = 'PROP_HUMAN_SEAT_CHAIR_MP_PLAYER',
    },
    barstool = {
        anim = { dict = 'anim@amb@casino@...', name = 'sit_idle' },
        offset = vector4(0.0, 0.0, 0.05, 0.0),
    },
    -- ...
}
```

The `offset` field (`vector4`) fine-tunes the player's position relative to the object's transform.

---

## Heading-to-Rotation Conversion

GTA 5 uses a heading value (0–360°) to indicate which direction an object faces. The system converts this to a 3D rotation matrix to correctly position the player relative to the seat's orientation:

```lua
local function HeadingToDirection(heading)
    local rad = math.rad(heading)
    return vector3(-math.sin(rad), math.cos(rad), 0.0)
end
```

Combined with an offset calculation that applies translation relative to the object's rotation, this ensures players always appear at the correct seat position regardless of how the seat object is oriented in the world.

---

## Auto-Exit Monitoring (`sit:checkThread`)

A continuous loop (every 500 ms) checks:

1. **Distance**: If `#(playerPos - seatPos) > Config.MaxInteractionDist * 2`, call `StopSitting()`.
2. **Entity existence**: If `DoesEntityExist(entity)` returns false, call `StopSitting()`.
3. **Animation state**: If the expected animation is no longer playing, call `StopSitting()`.

This ensures the player is always cleanly exited from the sitting state even if the object disappears or the player is teleported away by another script.

---

## Stress Reduction Integration

If `Config.ReduceStress` is `true`, the system triggers a QBCore-compatible stress reduction event each tick while the player is seated:

```lua
TriggerEvent('hud:client:UpdateStress', -1)
```

This is opt-in and disabled by default.
