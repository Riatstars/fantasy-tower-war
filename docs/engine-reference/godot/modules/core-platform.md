# Godot Core and Platform — Quick Reference

Last verified: 2026-12-03 (P4: run on 4.7.2 + source at 4.7.2-stable; ADR engine checks 1 and 2: headless probes on 4.7.2; Android 14 x86_64 emulator, debug APK; 2026-12-04 P2 rehearsal: debug and release APKs on the emulator) | Engine: Godot 4.7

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
- An overflowing literal parses: `[1e400]` → `OK` with `inf` (`-1e400` → `-inf`); `NaN` and `Infinity` literals are rejected (error 43). A corrupted or hand-edited file can deliver `inf` and `1e300` (`verification/2026-12-03-adr-check/check2/` — `out_p10.txt`)

## Containers and calls
- `Dictionary.duplicate(true)` deep-copies nested Arrays/Dictionaries (4.5's `duplicate_deep()` concerns nested Resources)
- `Callable.bind()` works on a static func (`Owner.step.bind(data)` or `Callable(Owner, "step").bind(data)`): bound arguments are appended AFTER the call's arguments; storable in `Array[Callable]` (`verification/2026-12-03-adr-check/check2/` — `out_p10.txt`)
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
- `randf()` range is [0, 1], not [0, 1): it returns exactly 1.0 when the first draw is ≥ 2^31 and the second ≥ 0xFFFFFF80 (p = 2^-26, about once in 67 M calls; probed: `state = 6792046047914391429` → `randf() == 1.0`), and exactly 0.0 when the first draw is 0. For a strict [0, 1) use `float(randi()) / 4294967296.0` (exact in doubles, one draw) (`verification/2026-12-03-adr-check/check2/` — `pcg.py`, `out_p1.txt`)

## Integers and floats
- `int` is 64-bit and wraps silently on overflow; `INT64_MIN / -1` crashes the process
- `floori()` / `int()` of `INF`, `NAN` or a value beyond int64 (`1e300`, `1e19`) returns INT64_MIN (−9223372036854775808) on Windows x86-64 — undefined in C++, so ARM64 likely saturates instead (reasoned, not probed). Check `is_finite()` and clamp before converting (`verification/2026-12-03-adr-check/check2/` — `out_p10.txt`)
- `round()` halves away from zero (`2.5` → `3.0`, `-2.5` → `-3.0`) and returns `float`; `roundi()` gives the same as `int`
- `int / int` truncates as expected but raises the `integer_division` warning (`debug/gdscript/warnings/integer_division` default 1 = Warn); use `@warning_ignore("integer_division")` on intended lines
- Seconds × 60 in doubles is usually but not always whole: `1.1 * 60.0 == 66.0` exactly, but `4.15 * 60.0` = 249.00000000000003 (`ceil` → 250) and `2.05 * 60.0` = 122.99999999999999 (`int()` → 122); 32 of the 6,000 two-decimal durations 0.01–60.00 s are inexact. `round` is unaffected (`verification/2026-12-03-adr-check/check2/` — `inexact.py`, `out_p1b.txt`)
- `sqrt(float)` is the C double `sqrt` (correctly rounded under IEEE 754)

## Vector2 precision
- Official builds are single-precision: `Vector2` components are float32 and its methods compute in float32. `Vector2(1, 1).length()` = 1.4142135381698608 (vs `sqrt(2.0)` = 1.4142135623730951); `Vector2(4097, 0).dot(itself)` = 16785408 (exact 16785409). Integer pixel positions are stored exactly; exact geometry must use scalar `int`/`float`, not `length()`, `distance_to()`, `dot()` or `cross()` (`verification/2026-12-03-adr-check/check2/` — `out_p1.txt`)
- `PackedFloat64Array` holds doubles (`[0.1][0] == 0.1`); `PackedFloat32Array` and `PackedVector2Array` do not

## Timing and monitors (P4 U15)
- `Time.get_ticks_usec() -> int`, `get_ticks_msec() -> int`; `Engine.get_frames_per_second() -> float`; `RenderingServer.get_rendering_info(info) -> int`
- `Performance.get_monitor(monitor) -> float`: TIME_FPS 0, TIME_PROCESS 1, TIME_PHYSICS_PROCESS 2, MEMORY_STATIC 4, MEMORY_STATIC_MAX 5, OBJECT_COUNT 7, OBJECT_NODE_COUNT 9, OBJECT_ORPHAN_NODE_COUNT 10, RENDER_TOTAL_OBJECTS_IN_FRAME 11, RENDER_TOTAL_PRIMITIVES_IN_FRAME 12, RENDER_TOTAL_DRAW_CALLS_IN_FRAME 13, RENDER_VIDEO_MEM_USED 14, RENDER_TEXTURE_MEM_USED 15, RENDER_BUFFER_MEM_USED 16, PIPELINE_COMPILATIONS_CANVAS 34
- Release export (Android 4.7.2 release template, emulator): `Time.get_ticks_usec()` and the monitors read real values (`TIME_PROCESS`, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_VIDEO_MEM_USED`, `OBJECT_COUNT` non-zero), but **`MEMORY_STATIC` reads 0** (debug APK ~31 MB, editor ~25 MB): take release memory from `adb shell dumpsys meminfo <package>` (TOTAL PSS read fine for both builds) (`verification/2026-12-04-p2-rehearsal/`)
- `print()` reaches `adb logcat` (tag `godot`, level I) in a release export as well as in a debug one (`verification/2026-12-04-p2-rehearsal/`)
- `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` read in `_process` is the previous rendered frame's value: read it one frame after the content changes (`verification/2026-12-03-adr-check/check2/` — `out_p8_gl.txt`)
- Engine defaults: `display/window/vsync/vsync_mode` 1 (enabled)
- `application/config/version` default ""; `Engine.max_fps` 0 = unlimited (`application/run/max_fps` default 0)

## Lifecycle notifications (Node)
- APPLICATION_RESUMED 2014, PAUSED 2015, FOCUS_IN 2016, FOCUS_OUT 2017, WM_GO_BACK_REQUEST 1007
- Android and iOS: background = FOCUS_OUT then PAUSED; foreground = FOCUS_IN then RESUMED; iOS resign-active alone = FOCUS_OUT/FOCUS_IN only
- GO_BACK is Android only; `application/config/quit_on_go_back` (default true)
- Observed on the Android 14 emulator (4.7.2 debug APK, two runs): Home → FOCUS_OUT 2017 then PAUSED 2015 (2–4 ms apart); return → FOCUS_IN 2016 then RESUMED 2014 (108 ms apart); Back → WM_GO_BACK_REQUEST 1007, then the app quits (`quit_on_go_back` default) with no FOCUS_OUT or PAUSED logged after it. Real-phone timing unverified (`verification/2026-12-03-adr-check/emulator/out_logcat.txt`)

## Frame order
- Platform `process_events()` flushes buffered input at frame start → `_input`/`_unhandled_input` → physics steps → `_process` → render
- `Input.use_accumulated_input` default true: consecutive same-index `InputEventScreenDrag`s are merged
- Android touches are posted to the engine thread and delivered at the next frame's flush
- `physics/common/max_physics_steps_per_frame` default 8; excess time is removed from `_process` delta too

## Display
- `DisplayServer.get_display_safe_area() -> Rect2i` in screen pixels (iOS: safeAreaInsets × scale)
- `display/window/handheld/orientation` int: 0 Landscape, 1 Portrait, 2 Reverse Landscape, 3 Reverse Portrait, 4 Sensor Landscape, 5 Sensor Portrait, 6 Sensor (engine default 0)
- Engine defaults when unset: viewport 1152×648, stretch mode "disabled", aspect "keep"
- `canvas_items` + `expand` on a 720 × 1,280 base: `Viewport.get_visible_rect()` starts at (0, 0) and is never smaller than the base (window 450×1000 → 720×1600; 1000×600 → 2133×1280); `Viewport.size_changed` fires on each resize (`verification/2026-12-03-adr-check/check2/` — `stretch/`)
- The visible size is whole pixels (2133, not 2133.33), so the final transform's two axis scales can differ slightly (X 0.468823, Y 0.46875): map screen to world with `get_final_transform()`, not one scale
- Android 14 emulator, 720×1600 screen, same settings: visible rect 720 × 1,600 (`verification/2026-12-03-adr-check/emulator/out_logcat.txt`)
- `DisplayServer.get_display_safe_area()` on the Android 14 emulator (no cutout): `(0, 0, 720, 1600)` = `screen_get_size()`, i.e. screen pixels with scale 1 (`verification/2026-12-04-p2-rehearsal/`)
- With an emulated notch (AVD 720×1650, 280 dpi, overlay `com.android.internal.display.cutout.emulation.tall`, gesture navigation): Android reports `DisplayCutout` insets top 84 px, and `get_display_safe_area()` = `(0, 84, 720, 1566)`: the cutout inset in screen pixels, top only; the gesture-navigation area at the bottom is NOT excluded (the app runs immersive). Under `canvas_items`/`expand` the visible rect is 720 × 1,650 (`verification/2026-12-04-p2-rehearsal/out_cutout_redmi12c.txt`). A real notched phone repeats this in P2

## Feature tags
- Editor run: `is_debug_build()` true, `debug` true, `editor` true, `template` false, `release` false, `editor_hint` false
- A custom feature tag set in an export preset is NOT active in an editor run (`has_feature("perf_probe")` false): code that asserts a tag needs an injectable feature check to be tested in the editor (`verification/2026-12-03-adr-check/check2/` — `out_p9.txt`)
- `OS.get_name() -> String`: `Windows` in the editor, `Android` in the APK
- Android APK tags (emulator, `verification/2026-12-04-p2-rehearsal/`): debug APK → `debug` true, `release` false, **`template` true**, `editor` false, `mobile` true, `android` true, `is_debug_build()` true; release APK → `debug` false, `release` true, `template` true, `mobile` true, `android` true, `is_debug_build()` false
- A preset's custom feature tag IS active in its export: `custom_features="perf_probe"` → `has_feature("perf_probe")` true in the release APK (`verification/2026-12-04-p2-rehearsal/`)
- `template` is true in debug exports too: tell debug from release with `is_debug_build()` or the `debug`/`release` tags, never `template`

## Export (CLI)
- `--export-debug <preset> <path>` and `--export-release <preset> <path>` are listed by `--help` (editor binary only); the preset name must match `export_presets.cfg` (`verification/2026-12-03-adr-check/check2/` — `out_help.txt`)
- A headless `--export-debug` with the Android preset built an x86_64 APK that installed and ran on the emulator (`import_etc2_astc = true` in the project). Whether a failed export sets a non-zero exit code: unverified

## Common Mistakes
- Comparing loaded JSON numbers with `is int`
- Connecting lambdas from views to service signals (a lambda without `self` outlives the view)
- Assuming a `queue_free()`'d node stops receiving signals at once
- Storing RNG state or ids > 2^53 as JSON numbers
- Expecting `canceled == true` on iOS touch cancel (iOS sends pressed=false at (-1,-1))
- Expecting a back event on iOS
- Using `randf_range()` in deterministic simulation
- Treating `randf()` as [0, 1) (it can return exactly 1.0); `int(randf() * n)` can index out of range
- Exact geometry with `Vector2` methods (float32 even when the inputs are integers)
- `floori()` on an unchecked JSON number (`inf` → INT64_MIN on Windows)
- `ceil(seconds * 60)` or `int(seconds * 60)` without a guard (4.15 s → 250 steps)
