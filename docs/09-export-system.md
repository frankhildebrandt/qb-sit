# Export System

## Overview

`qb-sit` exposes a public Lua API via FiveM exports. Any other resource running on the same client can call these functions to query sitting/laying state or to trigger sitting/laying actions programmatically.

All exports are defined at the bottom of `client.lua` (lines 1670–1704).

---

## Calling Exports

Use FiveM's `exports` table with the resource name `qb-sit`:

```lua
local result = exports['qb-sit']:FunctionName()
```

---

## State Query Exports

### `IsSitting()` → `bool`

Returns `true` if the local player is currently in a sitting animation.

```lua
if exports['qb-sit']:IsSitting() then
    -- player is seated
end
```

---

### `IsLaying()` → `bool`

Returns `true` if the local player is currently in a laying animation.

```lua
if exports['qb-sit']:IsLaying() then
    -- player is laying down
end
```

---

### `IsNearSeat()` → `bool`

Returns `true` if a sitable object exists within `Config.MaxInteractionDist` of the player.

```lua
if exports['qb-sit']:IsNearSeat() then
    -- show a custom UI hint
end
```

---

### `IsNearBed()` → `bool`

Returns `true` if a layable object exists within `Config.MaxInteractionDist` of the player.

---

### `GetClosestSeat()` → `table | nil`

Returns the data table of the nearest available seat, or `nil` if none found.

Returned table fields:

| Field | Type | Description |
|-------|------|-------------|
| `entity` | number | Entity handle of the seat object |
| `type` | string | Seat type key (e.g. `'chair'`) |
| `pos` | vector4 | World position and heading of the seat |
| `index` | number | Seat index within the model definition |

```lua
local seat = exports['qb-sit']:GetClosestSeat()
if seat then
    print('Nearest seat entity:', seat.entity)
    print('Type:', seat.type)
end
```

---

### `GetClosestBed()` → `table | nil`

Returns the data table of the nearest available bed, or `nil` if none found. Same structure as `GetClosestSeat()`.

---

## Action Exports

### `SitOnClosestSeat()`

Triggers the full sitting flow on the closest available seat. Equivalent to the player typing `/sit`.

```lua
exports['qb-sit']:SitOnClosestSeat()
```

---

### `LayOnClosestBed()`

Triggers the full laying flow on the closest available bed. Equivalent to `/lay`.

```lua
exports['qb-sit']:LayOnClosestBed()
```

---

## Common Use Cases

### Prevent other actions while sitting

```lua
CreateThread(function()
    while true do
        Wait(0)
        if exports['qb-sit']:IsSitting() or exports['qb-sit']:IsLaying() then
            DisableControlAction(0, 140, true)  -- disable phone, etc.
        end
    end
end)
```

### Auto-sit when entering a vehicle seat (cinematic)

```lua
AddEventHandler('myScript:onCutsceneStart', function()
    Wait(500)
    exports['qb-sit']:SitOnClosestSeat()
end)
```

### Show custom HUD when near interactable

```lua
CreateThread(function()
    while true do
        Wait(500)
        local near = exports['qb-sit']:IsNearSeat() or exports['qb-sit']:IsNearBed()
        SendNUIMessage({ type = 'nearSeat', value = near })
    end
end)
```
