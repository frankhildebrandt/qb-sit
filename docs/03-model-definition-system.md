# Model Definition System

## Overview

The model definition system is the data layer that maps GTA 5 object model hashes to their seat or lay positions. It is the foundation that enables the sitting and laying systems to know *where* to place the player on any given object.

All definitions live in `list.lua` at the top of the file (lines 1–720), stored in the global `Models` table.

---

## Data Structure

```lua
Models = {
    [MODEL_HASH] = {
        sit = {
            type  = 'chair',              -- seat type key from Config.SeatTypes
            seats = {
                [1] = vector4(x, y, z, heading),   -- relative offset from object origin
                [2] = vector4(x, y, z, heading),   -- second seat (multi-seat objects)
            }
        },
        lay = {
            type  = 'bed',
            seats = {
                [1] = vector4(x, y, z, heading),
            }
        }
    }
}
```

- **Key**: Integer model hash (output of `GetHashKey('prop_name')`).
- **`sit`**: Defines sitting positions. May be `nil` if the object cannot be sat on.
- **`lay`**: Defines laying positions. May be `nil` if the object cannot be laid on.
- **`type`**: References a key in `Config.SeatTypes` or `Config.BedTypes` to resolve animation.
- **`seats`**: Array of `vector4` values. Each entry is a position+heading *relative to the object's own origin and rotation*.

---

## Coordinate System

All seat offsets are **relative to the object's local space**, not world space. The runtime applies a 3D matrix transformation to convert these local offsets into world coordinates:

```
worldPos = objectOrigin + rotateByObjectHeading(offset.xyz)
worldHeading = objectHeading + offset.w
```

This means a chair can be placed anywhere in the world at any rotation and the player will always land in the correct seat.

---

## Multi-Seat Objects

Objects with more than one seat (e.g., benches, diner booths) define multiple entries in the `seats` table:

```lua
['prop_bench_01a'] = {
    sit = {
        type = 'bench',
        seats = {
            [1] = vector4( 0.6, 0.0, 0.0, 0.0),   -- right seat
            [2] = vector4(-0.6, 0.0, 0.0, 0.0),   -- left seat
        }
    }
}
```

At runtime, `GetAvailableSeat()` iterates all seat indices, checks occupancy for each, and returns the closest unoccupied one.

---

## Supported Seat Types (~300+ models)

The following seat type categories are represented in `Models`:

| Type Key | Description | Example Objects |
|----------|-------------|-----------------|
| `chair` | Standard upright chair | `prop_chair_01a`, `prop_chair_02a` |
| `chair2` | Slightly different sit position | Office chairs, modern seats |
| `chair3` | Low-profile variant | Lounge chairs |
| `barstool` | High seated, feet off floor | `prop_barstool_01` |
| `stool` | Medium-height stool | Workshop stools |
| `deck` | Deck/garden chair | `prop_deckchair_01a` |
| `sunlounger` | Reclined outdoor chair | Pool loungers |
| `wall` | Sitting on a wall edge | Low walls, ledges |
| `steps` | Sitting on steps | Staircase edges |
| `ledge` | Perching on a ledge | Building ledges |
| `diner_booth` | Booth bench seat | Diner/restaurant booths |
| `director` | Director / canvas chair | Film set props |
| `tattoo` | Client chair at tattoo shop | Tattoo artist chairs |
| `strip_watch` | Audience watching strip show | Strip club chairs |
| `default` | Fallback for unclassified | Any chair-like object |

---

## Supported Lay Types

| Type Key | Description | Example Objects |
|----------|-------------|-----------------|
| `bed` | Standard bed | House beds, hotel beds |
| `lay` | Flat lay surface | Massage tables, benches |
| `layside` | Side-lying | Couches |
| `layside_reverse` | Side-lying (mirrored) | Left-facing couches |
| `busstop` | Bench lay | Bus stop benches |
| `medical` | Hospital/medical surface | `prop_hospital_bed_01` |
| `tattoo` | Tattoo client table | Piercing/tattoo tables |
| `default` | Fallback | Any flat surface |

---

## Adding New Models

To add a new object:

1. Find the object's model name in-game (e.g., `prop_chair_new_01a`).
2. Get its hash: `GetHashKey('prop_chair_new_01a')` → integer.
3. Place the object in-game, stand at the desired seat position.
4. Use `/sit:debug` to visualize current offsets of nearby objects.
5. Add the entry to `Models` in `list.lua`:

```lua
[GetHashKey('prop_chair_new_01a')] = {
    sit = {
        type  = 'chair',
        seats = { [1] = vector4(0.0, -0.1, 0.05, 180.0) }
    }
}
```

6. Fine-tune `vector4` values until the player sits correctly.

**Tip**: Use the `/sit:debug` command to overlay position and direction helpers on nearby seats, which speeds up offset calibration.

---

## Performance Considerations

- `Models` is indexed by integer hash, making lookups O(1).
- The object pool scan (`GetGamePool('CObject')`) only runs when the player actively triggers `/sit` or `/lay`, not continuously.
- PolyZone-based locations (see `04-polyzone-system.md`) reduce the need for dynamic model scanning in known interior locations.
