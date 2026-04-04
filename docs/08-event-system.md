# Event System

## Overview

`qb-sit` uses FiveM's client-side event system to both broadcast state changes (so other scripts can react) and accept external commands (so other scripts can trigger sitting/laying programmatically).

All event registrations and triggers are in `client.lua`.

---

## Events Fired by qb-sit

These events are triggered *by* `qb-sit` and can be listened to by any other resource.

### `sit:onSit`

Fired immediately after the player enters the sitting animation.

**Payload**: none

**Example listener**:
```lua
AddEventHandler('sit:onSit', function()
    -- player is now seated
    TriggerEvent('myScript:playerSat')
end)
```

---

### `sit:onLay`

Fired immediately after the player enters the laying animation.

**Payload**: none

---

### `sit:onGetUp`

Fired when the player stands up from either sitting or laying.

**Payload**: `data` (table)

| Field | Type | Description |
|-------|------|-------------|
| `type` | string | `'sit'` if getting up from sitting, `'lay'` if from laying |

**Example listener**:
```lua
AddEventHandler('sit:onGetUp', function(data)
    if data.type == 'sit' then
        -- player stood up from a seat
    elseif data.type == 'lay' then
        -- player got up from a bed
    end
end)
```

---

### Internal Thread Events

These are internal events used to manage thread lifecycles. They are not intended for external use but are documented for completeness:

| Event | Purpose |
|-------|---------|
| `sit:helpTextThread` | Start/stop the help-text display thread |
| `sit:checkThread` | Start/stop the position monitoring thread |

---

## Events Accepted by qb-sit

These events can be triggered *by external scripts* to control the sitting/laying state programmatically.

### `sit:sitDown`

Instructs `qb-sit` to sit the player on the closest available seat, as if they had typed `/sit`.

**Payload**: none

**Example**:
```lua
TriggerEvent('sit:sitDown')
```

---

### `sit:layDown`

Instructs `qb-sit` to lay the player on the closest available bed, as if they had typed `/lay`.

**Payload**: none

**Example**:
```lua
TriggerEvent('sit:layDown')
```

---

### `sit:getUp`

Instructs `qb-sit` to stand the player up from their current sitting or laying state.

**Payload**: none

**Example**:
```lua
TriggerEvent('sit:getUp')
```

---

## Integration Patterns

### Checking state before acting

Use the export functions rather than tracking events manually:

```lua
if exports['qb-sit']:IsSitting() or exports['qb-sit']:IsLaying() then
    -- player is currently on a seat or bed
end
```

See `09-export-system.md` for the full export API.

### Reacting to sit/stand for other systems

```lua
-- Example: disable inventory while sitting
AddEventHandler('sit:onSit', function()
    LocalPlayer.state:set('canOpenInventory', false, false)
end)

AddEventHandler('sit:onGetUp', function()
    LocalPlayer.state:set('canOpenInventory', true, false)
end)
```

### Forcing a player to sit via another script

```lua
-- Seat the player at a specific moment (e.g., after a cutscene)
TriggerEvent('sit:sitDown')
```
