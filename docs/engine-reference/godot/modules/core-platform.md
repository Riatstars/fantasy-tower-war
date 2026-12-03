# Godot Core and Platform — Quick Reference

Last verified: 2026-12-03 (run on 4.7.2 + source at 4.7.2-stable) | Engine: Godot 4.7

## Files and saves
- `FileAccess.open(path, flags) -> FileAccess` (null on failure; `FileAccess.get_open_error() -> Error`); `store_*` return `bool` (4.4+); `close()`, `flush()` (no fsync)
- `DirAccess.rename_absolute(from, to) -> Error` replaces an existing target on Windows (remove + MoveFileW, not atomic), Android and iOS (POSIX `rename`, atomic)
- `DirAccess.remove_absolute(path)` returns `FAILED` when the file does not exist
- `user://`: Android `Context.getFilesDir()`; iOS app `Documents` directory
- At runtime a WRITE open truncates in place (the editor-only backup-save is off): write to a temp file and rename yourself

## JSON
- Every parsed number is `float` (`3` → `3.0`); integers above 2^53 lose precision
- `JSON.stringify(data, indent := "", sort_keys := true, full_precision := false)`; `int` → `3`, int-valued `float` → `3.0`
- `JSON.parse_string()` returns null and logs an ERROR on bad input; `JSON.new().parse(text, keep_text := false) -> Error` + `get_error_line()` / `get_error_message()`

## RandomNumberGenerator
- PCG32; `seed`, `state` (64-bit, exceeds 2^53 — store as string)
- `randf()` consumes two 32-bit draws; `randi()`/`randi_range()` integer-exact on all platforms; `randf_range()`/`randfn()` may differ in the last bit across CPUs/compilers
- seed 12345 → first `randi()` values 1321476956, 17539747, 3348728241, 2863338820

## Integers
- `int` is 64-bit and wraps silently on overflow; `INT64_MIN / -1` crashes the process

## Lifecycle notifications (Node)
- APPLICATION_RESUMED 2014, PAUSED 2015, FOCUS_IN 2016, FOCUS_OUT 2017, WM_GO_BACK_REQUEST 1007
- Android and iOS: background = FOCUS_OUT then PAUSED; foreground = FOCUS_IN then RESUMED; iOS resign-active alone = FOCUS_OUT/FOCUS_IN only
- GO_BACK is Android only; `application/config/quit_on_go_back` (default true)

## Frame order
- Platform `process_events()` flushes buffered input at frame start → `_input`/`_unhandled_input` → physics steps → `_process` → render
- `Input.use_accumulated_input` default true: consecutive same-index `InputEventScreenDrag`s are merged
- Android touches are posted to the engine thread and delivered at the next frame's flush
- `physics/common/max_physics_steps_per_frame` default 8; excess time is removed from `_process` delta too

## Display
- `DisplayServer.get_display_safe_area() -> Rect2i` in screen pixels (iOS: safeAreaInsets × scale)
- `display/window/handheld/orientation` int: 0 Landscape, 1 Portrait, 2 Reverse Landscape, 3 Reverse Portrait, 4 Sensor Landscape, 5 Sensor Portrait, 6 Sensor (engine default 0)
- Engine defaults when unset: viewport 1152×648, stretch mode "disabled", aspect "keep"

## Feature tags
- Editor run: `is_debug_build()` true, `debug` true, `editor` true, `template` false, `editor_hint` false

## Common Mistakes
- Comparing loaded JSON numbers with `is int`
- Storing RNG state or ids > 2^53 as JSON numbers
- Expecting `canceled == true` on iOS touch cancel (iOS sends pressed=false at (-1,-1))
- Expecting a back event on iOS
- Using `randf_range()` in deterministic simulation
