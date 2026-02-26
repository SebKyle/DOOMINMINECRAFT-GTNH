# OpenComputers DOOM Compatibility Module (GTNH)

This folder contains a compatibility layer for running a **Lua-targeted port of original DOOM** inside OpenComputers.

## Important limitation

OpenComputers cannot execute the original C source directly. The practical route is:

1. Keep original DOOM gameplay/render logic semantics.
2. Port or transpile the C core to Lua.
3. Bind platform-specific `I_*` functions to this compatibility module.

This module implements that platform boundary for OC/OpenOS (timing, input, screen output, and sound stubs).

## Why this module exists

Linux DOOM isolates platform code mainly in:

- `i_system.c` / `i_system.h`
- `i_video.c` / `i_video.h`
- `i_sound.c` / `i_sound.h`

The `doom_compat` module mirrors this interface in OC Lua so your translated game core can call familiar hooks:

- `I_Init`, `I_Quit`, `I_Error`, `I_GetTime`, `I_WaitVBL`
- `I_StartFrame`, `I_StartTic`, `I_BaseTiccmd`
- `I_SetPalette`, `I_UpdateNoBlit`, `I_FinishUpdate`, `I_ReadScreen`
- `I_*Sound` and `I_*Music` stubs

## Files

- `doom_compat/constants.lua`: DOOM event and key constants (`doomdef.h` parity).
- `doom_compat/keymap.lua`: OpenComputers keyboard -> DOOM key translation.
- `doom_compat/system.lua`: timing/lifecycle hooks.
- `doom_compat/input.lua`: event bridge (`key_down`/`key_up` to DOOM events).
- `doom_compat/video.lua`: indexed framebuffer presenter to OC text screen.
- `doom_compat/sound.lua`: no-op sound backend for initial bring-up.
- `doom_compat/runtime.lua`: aggregate runtime object exposing `I_*` methods.
- `oc_doom_demo.lua`: smoke test.

## OpenComputers Lua differences this module already handles

- Uses OC modules (`component`, `event`, `keyboard`, `computer`) via `require`.
- Uses cooperative waiting via `event.pull` / `computer.pullSignal`.
- Avoids unavailable/limited host features from desktop Lua environments.
- Uses GPU text operations (`gpu.set`) instead of framebuffer APIs from desktop ports.

## Run the smoke test in OpenOS

1. Copy `oc-doom-compat` files onto an OC filesystem.
2. Ensure module path includes `doom_compat` (same folder is easiest).
3. Run:

```
lua oc_doom_demo.lua
```

Press `Esc` or `Ctrl+C` to exit.

## Integration contract for your DOOM core

Your translated DOOM core should:

1. Create runtime:

```lua
local doom = require("doom_compat").new({screenWidth=80, screenHeight=25})
```

2. Call init sequence once:

```lua
doom:I_Init()
```

3. On each tic/frame:

- `doom:I_StartFrame()`
- poll events via `doom:pollEvent()` / `doom:pollEvents(n)` and feed your `D_PostEvent` equivalent
- update game logic
- provide 320x200 indexed frame using `doom:setIndexedFrame(frame)`
- `doom:I_FinishUpdate()`

4. Shutdown cleanly:

```lua
doom:I_Quit("normal shutdown")
```

## Next milestone checklist

1. Replace the ASCII renderer with color-aware downsampling (still text mode).
2. Add mouse/touch translation to `ev_mouse`.
3. Implement optional beeper-based audio fallback.
4. Port WAD I/O and cache subsystem (`w_wad.c`, `z_zone.c`) to Lua tables/byte arrays.
5. Port fixed-point math/render hot loops with performance profiling on OC tier target hardware.
