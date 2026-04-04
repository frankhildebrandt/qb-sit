# Debug System

## Overview

The debug system provides a comprehensive set of developer tools for visualizing seat positions, testing PolyZone configurations, and calibrating new model offsets. It is entirely opt-in and has no performance impact in production.

All debug logic resides in `client.lua` (lines 1396–1667).

---

## Enabling Debug Mode

**Method 1 — Config flag (persistent)**:
```lua
-- config.lua
Config.Debugmode = true
```

**Method 2 — Runtime toggle**:
```
/sit:debug
```

Toggling via command flips the runtime `debugMode` boolean without restarting the resource.

---

## Visual Overlays

When debug mode is active, a continuous thread draws 3D text and markers over every nearby seat and lay position:

### Seat Labels

Rendered above each seat position in the world:

```
[chair] idx:1
x: 0.00  y: -0.10  z: 0.05  h: 180.0
OCCUPIED
```

**Color coding**:
| Color | Meaning |
|-------|---------|
| White | Available sit position |
| Light gray | Available lay position |
| Red | Currently occupied |
| Yellow | Position under cursor (nearest) |

### Direction Vectors

A short line is drawn from the seat position in the direction the player will face when seated. This makes it easy to verify that the heading offset is correct.

### Object Tilt Indicator

If the object's rotation exceeds `Config.MaxTilt`, the seat label turns orange and shows `TILTED` to indicate the seat would be rejected.

---

## Debug Commands

### `/sit:debug`

Toggle debug mode on/off at runtime.

---

### `/sit:getcenter`

Calculates and prints the geometric center of all seat positions within the current nearest PolyZone group.

**Use case**: When building a new PolyZone, run this command after positioning all seat markers to get the correct `center = vector3(...)` value for the zone definition.

**Output** (printed to F8 console and chat):
```
Zone center: vector3(123.45, -456.78, 28.12)
```

---

### `/sit:getfarthestdist`

Finds the seat that is farthest from the computed zone center and prints that distance.

**Use case**: Determines the minimum `radius` value needed to encompass all seats in the zone.

**Output**:
```
Farthest seat distance: 14.32 meters
Suggested radius: 20.0
```

---

### `/sit:loadGroup <name>`

Manually loads a PolyZone group at runtime, bypassing the `enabled` flag in `config.lua`.

```
/sit:loadGroup gabz_mrpd
```

**Use case**: Test a disabled zone without editing `config.lua` and restarting.

---

### `/sit:unloadGroup <name>`

Unregisters all targeting zones for the named group at runtime.

```
/sit:unloadGroup gabz_mrpd
```

---

## F8 Console Logging

When `Config.Debugmode = true`, the following events print to the F8 developer console:

| Event | Log message |
|-------|-------------|
| Seat scan | `[qb-sit] Found N sitable objects` |
| Seat validated | `[qb-sit] Seat valid: type=chair entity=12345` |
| Seat rejected (tilt) | `[qb-sit] Seat rejected: tilt=25.3°` |
| Raycast fail | `[qb-sit] Raycast blocked, TeleportFallback=false` |
| Sit start | `[qb-sit] Sitting on entity=12345 type=chair` |
| Lay start | `[qb-sit] Laying on entity=12345 type=bed` |
| Auto-exit | `[qb-sit] Auto-exit: entity deleted / distance / anim broken` |

---

## Workflow for Calibrating New Seats

1. Enable debug mode: `/sit:debug`.
2. Approach the new object.
3. Observe the rendered offset markers — confirm position and facing direction look correct.
4. If position is wrong, adjust the `vector4` in `Models` or `PolyZones`.
5. Use `/sit:getcenter` to get the zone center if working on a PolyZone group.
6. Use `/sit:getfarthestdist` to confirm the zone's `radius` covers all seats.
7. Disable debug mode before release: `Config.Debugmode = false`.
