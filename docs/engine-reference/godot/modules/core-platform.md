# Godot Core and Platform — Quick Reference

Last verified: 2026-12-03 (P4: run on 4.7.2 + source at 4.7.2-stable; ADR engine check: headless probes on 4.7.2) | Engine: Godot 4.7

## Files and saves
- `FileAccess.open(path, flags) -> FileAccess` (null on failure; `FileAccess.get_open_error() -> Error`); `store_*` return `bool` (4.4+); `close()`, `flush()` (no fsync)
- `DirAccess.rename_absolute(from, to) -> Error` replaces an existing target on Windows (remove + MoveFileW, not atomic), Android and iOS (POSIX `rename`, atomic)
- `DirAccess.remove_absolute(path)` returns `FAILED` when the file does not exist
- `user://`: Android `Context.getFilesDir()`; iOS app `Documents` directory
- At runtime a WRITE open truncates in place (the editor-only backup-save is off): write to a temp file and rename yourself
- `FileAccess.get_as_text() -> String` reads a whole file (`res://` `.json` in the editor)
- `static DirAccess.get_files_at(path) -> PackedStringArray` lists `res://` (editor) and `user://` (Windows), sorted; a missing folder returns `[]` AND logs an engine ERROR: check `DirAccess.dir_exists_absolute()` first. In an exported package: unverified
- `ResourceLoader.list_directory(path) -> PackedStringArray` exists (4.7.2): the remap-aware listing for exported packs; export behaviour unverified
- `Time.get_unix_time_from_system() -> float`: seconds with a fraction (store `int()` of it in JSON)

## JSON
- Every parsed number is `float` (`3` → `3.0`); integers above 2^53 lose precision
- `JSON.stringify(data, indent := "", sort_keys := true, full_precision := false)`; `int` → `3`, int-valued `float` → `3.0`
- `JSON.parse_string()` returns null and logs an ERROR on bad input; `JSON.new().parse(text, keep_text := false) -> Error` + `get_error_line()` / `get_error_message()`

## Containers and calls
- `Dictionary.duplicate(true)` deep-copies nested Arrays/Dictionaries (4.5's `duplicate_deep()` concerns nested Resources)
- A runtime error inside `Callable.call()` in a debug build aborts that function; `call()` returns the typed-return default (`{}` for `-> Dictionary`) and the caller continues. Release builds: unverified (some VM checks exist only with DEBUG_ENABLED)

## Scene tree and signals
- `Node.process_priority` orders `_process` across unrelated tree branches (lower first), within one process thread group; physics uses `process_physics_priority`
- Children's `_ready` runs before the parent's
- A default-flag signal is synchronous: every handler runs before `emit()` returns
- `free()` removes the node's connections (next emit is silent); a `queue_free()`'d node stays connected and is still called until the end of that frame
- A lambda that does not reference `self` is not tied to the node that made it: it stays connected and keeps running after that node is freed. Connect methods, not lambdas
- Typed signal parameters are not checked on `emit()` (even a wrong-typed literal compiles); a typed handler parameter rejects it with an ERROR and only that handler is skipped

## Tweens
- `Tween.pause()` then `custom_step(delta) -> bool` advances it by exactly `delta` and it stays put on real frames; does nothing while the bound node is outside the tree

## RandomNumberGenerator
- PCG32; `seed`, `state` (64-bit, exceeds 2^53 — store as string)
- `randf()` consumes two 32-bit draws; `randi()`/`randi_range()` integer-exact on all platforms; `randf_range()`/`randfn()` may differ in the last bit across CPUs/compilers
- seed 12345 → first `randi()` values 1321476956, 17539747, 3348728241, 2863338820

## Integers
- `int` is 64-bit and wraps silently on overflow; `INT64_MIN / -1` crashes the process

## Timing and monitors (P4 U15)
- `Time.get_ticks_usec() -> int`, `get_ticks_msec() -> int`; `Engine.get_frames_per_second() -> float`; `RenderingServer.get_rendering_info(info) -> int`
- `Performance.get_monitor(monitor) -> float`: TIME_FPS 0, TIME_PROCESS 1, TIME_PHYSICS_PROCESS 2, MEMORY_STATIC 4, MEMORY_STATIC_MAX 5, OBJECT_COUNT 7, OBJECT_NODE_COUNT 9, OBJECT_ORPHAN_NODE_COUNT 10, RENDER_TOTAL_OBJECTS_IN_FRAME 11, RENDER_TOTAL_PRIMITIVES_IN_FRAME 12, RENDER_TOTAL_DRAW_CALLS_IN_FRAME 13, RENDER_VIDEO_MEM_USED 14, RENDER_TEXTURE_MEM_USED 15, RENDER_BUFFER_MEM_USED 16, PIPELINE_COMPILATIONS_CANVAS 34
- Whether MEMORY_STATIC and the timers read real values in a release export: unverified (device)
- `application/config/version` default ""; `Engine.max_fps` 0 = unlimited (`application/run/max_fps` default 0)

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
- Connecting lambdas from views to service signals (a lambda without `self` outlives the view)
- Assuming a `queue_free()`'d node stops receiving signals at once
- Storing RNG state or ids > 2^53 as JSON numbers
- Expecting `canceled == true` on iOS touch cancel (iOS sends pressed=false at (-1,-1))
- Expecting a back event on iOS
- Using `randf_range()` in deterministic simulation
