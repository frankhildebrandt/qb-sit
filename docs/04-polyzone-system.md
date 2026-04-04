# PolyZone System

## Overview

The PolyZone system defines preconfigured seating areas for specific real-world locations (interiors, buildings, and ambient spots). Instead of dynamically scanning for object models, these zones hardcode the exact position, dimensions, and seat data for a named location. This provides more reliable seating in high-density interiors and supports targeting-based interaction overlays.

All zone definitions are in `list.lua` (lines 721–5634), stored in the global `PolyZones` table.

---

## Why PolyZones?

- Custom interiors (e.g., Gabz mods) replace vanilla objects with new assets whose model hashes aren't in the base `Models` table.
- High-density spaces (bars, restaurants) benefit from pre-positioned seats rather than runtime scanning.
- Server operators can enable or disable specific location groups via `config.lua` without touching zone data.

---

## Data Structure

```lua
PolyZones = {
    ['location_name'] = {
        enabled = Config.PresetLocations.location_name,  -- bool toggle from config
        center  = vector3(x, y, z),                      -- center of the overall location
        radius  = 50.0,                                   -- outer radius for initial culling
        polys   = {
            ['zone_label'] = {
                sit = {                                    -- optional sitting config
                    type  = 'chair',
                    seats = {
                        [1] = vector4(x, y, z, heading),
                    }
                },
                lay = {                                    -- optional laying config
                    type  = 'bed',
                    seats = {
                        [1] = vector4(x, y, z, heading),
                    }
                },
                poly = {                                   -- hitzone dimensions
                    center = vector3(x, y, z),
                    length = 1.0,
                    width  = 1.0,
                    height = 1.25,
                }
            }
        }
    }
}
```

### Fields

| Field | Type | Description |
|-------|------|-------------|
| `enabled` | bool | Whether this location group is active (set in `config.lua`) |
| `center` | vector3 | World center of the location (used for broad-phase distance culling) |
| `radius` | float | Max distance from center to load individual zones |
| `polys[].sit` | table | Sitting positions and type (same schema as `Models`) |
| `polys[].lay` | table | Laying positions and type |
| `polys[].poly.center` | vector3 | World center of the individual zone hitbox |
| `polys[].poly.length` | float | Hitbox length (Y axis, meters) |
| `polys[].poly.width` | float | Hitbox width (X axis, meters) |
| `polys[].poly.height` | float | Hitbox height (Z axis, meters) |

---

## Registration Flow (`SetupPolyZones`)

At resource start, `SetupPolyZones()` in `client.lua` iterates `PolyZones` and registers each enabled location:

```
For each location in PolyZones:
  if not enabled → skip

  For each poly in location.polys:
    if targeting system is ox_target:
      AddBoxZone(poly.poly.center, poly.poly.length, poly.poly.width, {
        options = buildOptions(poly),   -- 'Sit Down' / 'Lay Down'
      })
    elif targeting is qb-target / qtarget:
      AddBoxZone(...)  -- equivalent call for that system
```

Each zone is registered only once at startup. There is no dynamic streaming — if `radius` culling is needed it is handled by the targeting system's built-in distance checks.

---

## Location Groups

### Vanilla GTA 5 Interiors (8 locations)

| Key | Location |
|-----|----------|
| `coroner` | Coroner's Office |
| `mrpd` | Mission Row Police Department |
| `pacific_standard` | Pacific Standard Bank |
| `paleto_bank` | Paleto Bay Savings Bank |
| `tattoo_shops` | Vanilla tattoo parlors |
| `tequilala` | Tequi-La-La nightclub |
| `trevors_trailer` | Trevor's Trailer |
| `vanilla_unicorn` | Vanilla Unicorn strip club |

### Gabz Custom Interiors (40+ locations)

Community-created high-quality interior replacements. Examples:

| Key | Location |
|-----|----------|
| `gabz_mrpd` | Gabz Mission Row PD |
| `gabz_pillbox` | Gabz Pillbox Medical |
| `gabz_burgershot` | Gabz Burger Shot |
| `gabz_bahama` | Gabz Bahama Mamas |
| `gabz_records` | Gabz Record A Studios |
| `gabz_prison` | Gabz Bolingbroke Penitentiary |
| `gabz_lscustoms` | Gabz LS Customs |
| `gabz_diner` | Gabz 24/7 Diner |
| `gabz_firedept` | Gabz Fire Station |
| `gabz_tuners` | Gabz Tuners Club |
| `gabz_mba` | Gabz Maze Bank Arena |
| `gabz_bennys` | Gabz Benny's Garage |
| `gabz_atom` | Gabz Atomic Mall |

Full list is in `list.lua` and toggle keys are in `Config.PresetLocations`.

### Proof of Concept Zones (3 locations)

Ambient outdoor seating examples:

| Key | Description |
|-----|-------------|
| `ledge` | Sitting on a building ledge |
| `steps` | Sitting on staircase steps |
| `wall` | Sitting on a low wall |

---

## Enabling / Disabling Locations

In `config.lua`:

```lua
Config.PresetLocations = {
    coroner          = true,
    mrpd             = true,
    gabz_mrpd        = false,   -- disabled if Gabz MRPD not installed
    gabz_pillbox     = true,
    -- ...
}
```

Set a key to `false` to prevent that location's zones from being registered. This avoids phantom interaction prompts in interiors the server hasn't installed.

---

## Interaction Trigger

When a player enters a registered box zone and selects "Sit Down" or "Lay Down":

1. The targeting system calls `AttemptToSit(zoneData)` or `AttemptToLay(zoneData)`.
2. The function resolves which seat index to use (closest unoccupied seat within the poly's `seats` array).
3. Passes the resolved `vector4` and type to `SitOnSeat()` or `LayDownOnBed()`.

---

## Debug Tools

- `/sit:loadGroup <name>` – Manually load a PolyZone group at runtime.
- `/sit:unloadGroup <name>` – Manually unload a group.
- `/sit:getcenter` – Outputs the computed center vector3 of the current nearest zone (useful when building new zone definitions).
- `/sit:getfarthestdist` – Finds the farthest seat from the zone center to help set an appropriate `radius` value.
