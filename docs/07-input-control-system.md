# Input & Control System

## Overview

The input and control system handles all player-initiated interactions with `qb-sit`: chat commands, key bindings, controller support, and optional proximity prompts. It bridges the player's input to the core sitting and laying functions.

All input logic resides in `client.lua`.

---

## Commands

Registered via FiveM's `RegisterCommand`:

| Command | Aliases | Action |
|---------|---------|--------|
| `/sit` | — | Sit on the closest available seat |
| `/lay` | — | Lay on the closest available bed |
| `/standup` | `/getup` | Stand up from current seat or bed |

Chat suggestions for these commands are registered with `TriggerEvent('chat:addSuggestion', ...)` when `Config.AddChatSuggestions = true`.

---

## Key Bindings

Key mappings are registered with `RegisterKeyMapping`, which integrates them into GTA's native control settings menu. Players can rebind them there.

| Action | Default Keyboard | Default Controller |
|--------|------------------|--------------------|
| Sit | `E` | `LLEFT_INDEX` |
| Lay | `G` | `LRIGHT_INDEX` |
| Get Up | `X` | `RRIGHT_INDEX` |

Default values come from `Config.Keys` in `config.lua`. Changing `Config.Keys` changes the defaults that are registered, but already-registered players retain whatever they set in their GTA controls settings.

---

## Prompt System (`Config.UsePrompts = true`)

When prompts are enabled, `qb-sit` runs a continuous proximity thread that displays on-screen text instructions near seats and beds:

### Detection Loop

Every 500 ms:
1. Checks `IsNearSeat()` and `IsNearBed()` to see if the player is within `Config.MaxPromptDist`.
2. If near a seat/bed and not already seated/laying: show the prompt.
3. If the player moves away or sits down: hide the prompt.

### Prompt Display

Prompts are rendered using FiveM's `DisplayHelpTextThisFrame()` or a framework-specific UI depending on the server setup. The text shown depends on whether a keyboard or controller is detected:

**Keyboard prompt** (example):
```
[E] Sit Down
```

**Controller prompt** (example):
```
[LB] Sit Down
```

The exact button labels are built from `Config.Locales` strings combined with the key names from `Config.Keys`.

---

## Help Text While Seated (`Config.ShowHelpText = true`)

While the player is seated or laying, an additional help text is displayed:

**Keyboard**:
```
[X] Stand Up
```

**Controller**:
```
[RB] Stand Up
```

This runs in the `sit:helpTextThread`, which starts on `sit:onSit` / `sit:onLay` and stops on `sit:onGetUp`.

---

## Idle Camera Suppression (`Config.InvalidateIdleCam = true`)

GTA 5 activates a cinematic idle camera after a period of inactivity. While seated, this can look odd and disrupt the player's view.

When `Config.InvalidateIdleCam = true`, the system calls:

```lua
InvalidateIdleCam()
```

...on each tick of the `sit:helpTextThread` to continuously prevent the idle camera from activating.

---

## Input Blocking While Seated

To prevent unintended movement while seated, certain GTA input controls are disabled via `DisableControlAction()`:

- Move forward/backward/left/right
- Sprint
- Jump
- Enter vehicle

These are re-enabled when `StopSitting()` or `GetUpFromBed()` is called.

---

## Controller Detection

The system uses `IsUsingKeyboard(2)` to detect whether the player is currently using a keyboard or controller, and adjusts displayed prompts accordingly. This is re-evaluated each prompt tick so it adapts in real time if the player switches input device.
