# Configuration System

## Overview

All user-facing settings for `qb-sit` are centralized in `config.lua`. The file is structured as a single `Config` table with named sub-tables for different concerns (behavior, localization, preset locations, seat/bed types). It is loaded first in `fxmanifest.lua` so its values are available to `list.lua` and `client.lua`.

---

## File Location

```
config.lua   (root of resource, ~317 lines)
```

---

## Behavior Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| `Config.Debugmode` | bool | `false` | Enables 3D debug overlays on nearby seats |
| `Config.UseTMCFramework` | bool | `false` | Use TMC Framework notification API instead of default |
| `Config.TeleportToLastPosWhenNoRoute` | bool | `false` | Teleport the player if no walkable path to seat exists |
| `Config.AlwaysTeleportToSeat` | bool | `false` | Always teleport (skip walk animation) |
| `Config.MaxInteractionDist` | float | `2.0` | Maximum distance (meters) to interact with a seat |
| `Config.MaxPromptDist` | float | `1.8` | Maximum distance to show proximity prompts |
| `Config.MaxTilt` | float | `20.0` | Maximum object tilt (degrees) before seat is considered unsuitable |
| `Config.Target` | string/bool | `'ox_target'` | Targeting system: `'ox_target'`, `'qb-target'`, `'qtarget'`, or `false` |
| `Config.UsePrompts` | bool | `false` | Show proximity prompts near seats |
| `Config.ShowHelpText` | bool | `true` | Show on-screen help text while seated |
| `Config.InvalidateIdleCam` | bool | `true` | Disable GTA's idle camera while seated |
| `Config.ReduceStress` | bool | `false` | Fire stress-reduction event each tick while seated (QBCore) |
| `Config.AddChatSuggestions` | bool | `true` | Register `/sit` and `/lay` in the chat suggestion list |

---

## Localization (`Config.Locales`)

All player-facing strings are defined here. Replace values to translate or rebrand:

```lua
Config.Locales = {
    -- Targeting / prompts
    sitdown          = 'Sit Down',
    laydown          = 'Lay Down',
    getup            = 'Stand Up',

    -- Notifications
    no_seat_found    = 'No seat found nearby.',
    no_bed_found     = 'No bed found nearby.',
    seat_occupied    = 'This seat is already occupied.',
    cant_reach_seat  = 'You cannot reach this seat.',

    -- Key mapping descriptions (shown in GTA controls menu)
    keybind_sit      = 'Sit on nearest seat',
    keybind_lay      = 'Lay on nearest bed',
    keybind_getup    = 'Stand up',

    -- Chat suggestions
    chat_sit         = 'Sit on the nearest seat',
    chat_lay         = 'Lay on the nearest bed',
    chat_standup     = 'Stand up from seat or bed',
}
```

---

## Key Bindings (`Config.Keys`)

Default key assignments for keyboard and controller:

```lua
Config.Keys = {
    keyboard = {
        sit   = 'E',
        lay   = 'G',
        getup = 'X',
    },
    controller = {
        sit   = 'LLEFT_INDEX',
        lay   = 'LRIGHT_INDEX',
        getup = 'RRIGHT_INDEX',
    }
}
```

These register via `RegisterKeyMapping` (FiveM native), so players can rebind them in the GTA controls settings.

---

## Preset Location Toggles (`Config.PresetLocations`)

Boolean flags that enable or disable PolyZone groups defined in `list.lua`. Set a key to `false` if the corresponding custom interior is not installed on the server:

```lua
Config.PresetLocations = {
    -- Vanilla
    coroner          = true,
    mrpd             = true,
    pacific_standard = true,
    paleto_bank      = true,
    tattoo_shops     = true,
    tequilala        = true,
    trevors_trailer  = true,
    vanilla_unicorn  = true,

    -- Gabz
    gabz_mrpd        = true,
    gabz_pillbox     = true,
    gabz_burgershot  = true,
    gabz_bahama      = true,
    -- ... (full list in config.lua)

    -- Proof of concept
    ledge            = true,
    steps            = true,
    wall             = true,
}
```

---

## Seat Type Definitions (`Config.SeatTypes`)

Maps seat type keys to their animation or scenario config. The sitting system looks up the seat's `type` field here to determine what animation to play:

```lua
Config.SeatTypes = {
    chair = {
        scenario = 'PROP_HUMAN_SEAT_CHAIR_MP_PLAYER',
    },
    barstool = {
        anim   = { dict = 'anim@amb@...', name = 'sit_idle' },
        offset = vector4(0.0, 0.0, 0.05, 0.0),
    },
    -- ...
    default = {
        scenario = 'PROP_HUMAN_SEAT_CHAIR',
    }
}
```

Fields per entry:

| Field | Type | Description |
|-------|------|-------------|
| `scenario` | string | GTA native scenario name (uses `TaskStartScenarioAtPosition`) |
| `anim.dict` | string | Animation dictionary name |
| `anim.name` | string | Animation clip name within dictionary |
| `offset` | vector4 | `(x, y, z, heading)` fine-tune offset relative to seat position |

Either `scenario` or `anim` must be present; `offset` is optional.

---

## Bed Type Definitions (`Config.BedTypes`)

Same structure as `Config.SeatTypes` but for laying animations:

```lua
Config.BedTypes = {
    bed = {
        anim       = { dict = 'switch@trevor@bed', name = 'in_bed_loop' },
        offset     = vector4(0.0, 0.0, 0.5, 0.0),
        exitLeft   = { dict = '...', name = 'getup_l' },
        exitRight  = { dict = '...', name = 'getup_r' },
    },
    medical = {
        scenario = 'PROP_HUMAN_BED_SLEEP',
    },
    -- ...
}
```

Extra fields for bed types:

| Field | Type | Description |
|-------|------|-------------|
| `exitLeft` | table | `{dict, name}` played when getting up on the left side |
| `exitRight` | table | `{dict, name}` played when getting up on the right side |

---

## Adding a New Seat or Bed Type

1. Choose a unique key (e.g., `'throne'`).
2. Add the entry to `Config.SeatTypes` or `Config.BedTypes` in `config.lua`.
3. Reference the new key in `Models` entries in `list.lua`:

```lua
[GetHashKey('prop_throne_01')] = {
    sit = { type = 'throne', seats = { [1] = vector4(0.0, 0.0, 0.1, 0.0) } }
}
```
