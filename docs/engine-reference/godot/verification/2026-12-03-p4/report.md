# P4 — Godot 4.7.2 engine-claim verification (DRAFT)

Engine run: Godot v4.7.2.stable.official.ed1daf0bf, headless, Windows 11, probe project `probe/` (gl_compatibility).
Source: raw.githubusercontent.com/godotengine/godot/4.7.2-stable (copies in `src/`).

### U1 — FileAccess / DirAccess save protocol
Verdict: VERIFIED WITH CHANGES
Facts:
- `static FileAccess.open(path: String, flags: FileAccess.ModeFlags) -> FileAccess` (null on failure); `static FileAccess.get_open_error() -> Error`; `FileAccess.close() -> void`; `FileAccess.get_error() -> Error`; `flush() -> void`.
- `store_string/store_line/store_buffer -> bool` (confirmed, returns `true` on success).
- `static DirAccess.rename_absolute(from: String, to: String) -> Error`; `static DirAccess.remove_absolute(path: String) -> Error`; `static FileAccess.file_exists(path) -> bool`; `static DirAccess.copy_absolute(from, to, chmod_flags := -1) -> Error`.
- `remove_absolute` on a missing file returns `FAILED` (1), not OK — the protocol must ignore that error (or check `file_exists` first) on first save.
- Opening a missing file: `open()` returns null, `get_open_error()` = 7 (`ERR_FILE_NOT_FOUND`).
- Rename over an EXISTING target succeeds on every target platform, so the explicit "remove old .bak" step is NOT required — but keep it harmless:
  - Windows: `DirAccessWindows::rename` itself does `remove(new_path)` then `MoveFileW` — succeeds (probe: err=OK, target replaced) but is NOT atomic (brief window with no target).
  - Android: `user://` uses `DirAccessUnix` (`OS_Android::initialize_core`, `DirAccess::make_default<DirAccessUnix>(ACCESS_USERDATA)`), whose `rename` is POSIX `::rename()` — atomic replace.
  - iOS: `OS_AppleEmbedded::initialize_core` → `OS_Unix::initialize_core` → `DirAccessUnix`; POSIX `::rename()` atomic replace.
- `user://` location: Android = `Context.getFilesDir()` (app-internal, `/data/data/<pkg>/files`; `GodotIO.getDataDir()`, `OS_Android::get_user_data_dir`). iOS = app sandbox `Documents` dir (`NSDocumentDirectory`, `OS_AppleEmbedded::get_user_data_dir`) — note: Documents is visible in the Files app if `UIFileSharingEnabled`/`LSSupportsOpeningDocumentsInPlace` is set in the export, and is backed up to iCloud. Windows editor run: `%APPDATA%/Godot/app_userdata/<name>/`.
- `FileAccess` "backup save" (write to temp then rename on close) exists in `FileAccessUnix/Windows` but is off unless `FileAccess::set_backup_save(true)` (static default `false`, core/io/file_access.h; not called from main/main.cpp — editor use). At game runtime a WRITE open truncates in place, so the project's own .tmp step IS needed.
Evidence: `probe/probe_u1.gd` → `out_u1.txt` ("rename over existing (Windows) err=0 OK b now=AAA a exists=false", "remove missing err=1 Failed", "open missing -> <Object#null> get_open_error=7 File not found"). Source: drivers/windows/dir_access_windows.cpp `DirAccessWindows::rename` (l.339-346); drivers/unix/dir_access_unix.cpp `DirAccessUnix::rename` (l.401-431, EXDEV falls back to copy+remove); platform/android/os_android.cpp l.120-134; drivers/apple_embedded/os_apple_embedded.mm `get_user_data_dir` l.396.
Impact on the architecture: protocol is valid; mark "remove old .bak" as optional (and ignore FAILED from remove when the file does not exist). There is no fsync API: `flush()` only flushes stdio buffers, so durability across power loss is not guaranteed — the re-open-and-parse + .bak fallback is the real safety net.

### U4 — GDScript int overflow
Verdict: VERIFIED (wraps silently)
Facts:
- `int` is 64-bit signed. `9223372036854775807 + 1` → `-9223372036854775808`; `INT64_MIN - 1` → `9223372036854775807`; `INT64_MAX * 2` → `-2`. No error or warning in a debug run.
- HAZARD: `INT64_MIN / -1` in a debug run hung/crashed the process (no output after that line; process left "Not Responding" — a CPU integer-overflow trap on x86-64). Never divide by an untrusted negative divisor without a guard. (Process PID 19680 could not be killed from this session; it is a leftover probe process.)
Evidence: `probe/probe_u4.gd` → `out_u4.txt`.
Impact on the architecture: ADR should say integer math wraps silently (two's complement); simulation code must clamp/guard (e.g. resource counters) rather than rely on errors. Avoid `int / int` where the divisor may be -1 and the dividend INT64_MIN.

### U2 — JSON
Verdict: VERIFIED WITH CHANGES
Facts:
- `static JSON.parse_string(json_string: String) -> Variant` (returns `null` on error and pushes an engine ERROR to the log — "Parse JSON failed. Error at line 0: ..."). Cannot distinguish a parse error from a literal `null` document.
- `JSON.new().parse(json_text: String, keep_text: bool = false) -> Error` (ERR_PARSE_ERROR = 43 on failure, no log spam), then `get_data() -> Variant`, `get_error_line() -> int`, `get_error_message() -> String`, `get_parsed_text() -> String` (only with keep_text).
- `static JSON.stringify(data: Variant, indent: String = "", sort_keys: bool = true, full_precision: bool = false) -> String`. Keys ARE sorted by default.
- Parsing: EVERY number becomes `float` — `3` → `3.0`, `[1,2]` → `[1.0, 2.0]`. Integers above 2^53 lose precision (`9007199254740993` → 9007199254740992.0; `12345678901234567890` → 1.2345678901234567e19, no error).
- Stringify: an `int` stays an integer literal (`3`, and `9007199254740993` exactly); an int-valued `float` is written WITH `.0` (`3.0`, `1e20` → `100000000000000000000.0`). Default precision is ~15 significant digits (`0.1+0.2` → `0.3`); `full_precision=true` gives round-trip digits (`0.30000000000000004`).
Evidence: `probe/probe_u2_u3.gd` → `out_u2_u3.txt` (section `--U2`).
Impact on the architecture: save loader must convert numbers back with `int(v)` (type-check `is float` then cast) and validate ranges; never store ints > 2^53 (store as strings, e.g. 64-bit RNG state/seed). Use `JSON.new().parse()` (not `parse_string`) in the load path to get line/message and avoid ERROR log noise. Pass `full_precision=true` when saving floats that must round-trip.

### U3 — RandomNumberGenerator
Verdict: VERIFIED (golden values captured)
Facts:
- `seed: int`, `state: int` properties; `randf() -> float`, `randi() -> int` (uint32 range 0..4294967295), `randi_range(from: int, to: int) -> int`, `randf_range(from: float, to: float) -> float`, `randfn(mean := 0.0, deviation := 1.0)`, `rand_weighted(weights: PackedFloat32Array) -> int`, `randomize()`.
- Saving `state` and restoring it reproduces the next value exactly (probe: true). After `seed = 12345`, `state` = -7751912382566491497 (note: 64-bit state is reported as a SIGNED int; it exceeds 2^53 so it cannot go through JSON as a number — see U2).
- Algorithm: PCG32 (XSH RR, 64-bit state, `inc` = PCG_DEFAULT_INC_64) — thirdparty/misc/pcg.cpp `pcg32_random_r`; `seed` setter calls `pcg32_srandom_r(state, seed, inc)`.
- `randf()` consumes TWO `rand()` outputs per call (one for the exponent via CLZ32, one for the mantissa: `ldexp((float)(rand() | 0x80000001), -32 - CLZ32(r0))`), so randf and randi streams interleave; mixing call types changes later values.
- Determinism across platforms: integer path (randi, randi_range — unbiased `pcg32_boundedrand_r`) is bit-exact everywhere. `randf()` uses one uint32->float32 conversion (IEEE round-to-nearest) and an exact `ldexp`: deterministic on any IEEE-754 target (x86-64, ARM64) provided CLZ32 is defined (GCC/Clang `__builtin_clz`, MSVC `_BitScanReverse` — all official targets; otherwise a different fallback formula is compiled). `randf_range` computes `randf()*(to-from)+from` in float32 — a compiler may contract that into an FMA on ARM64 (Clang default `-ffp-contract=on`), so its LAST BIT may differ from x86 Windows. `randfn` uses cos/sqrt/log (libm) — not guaranteed identical across platforms.
- Golden values, `seed = 12345`, fresh generator:
  - `randi()` x16: 1321476956, 17539747, 3348728241, 2863338820, 85463406, 1024873269, 4179236141, 1040420088, 2363282938, 1603148953, 2491055202, 4196633446, 3921778136, 2742593386, 2909386517, 1022020124
  - `randf()` x16 (exact, values are float32 promoted to double; f64 little-endian hex in `out_u3b.txt`): 0.25204190611839294, 0.66667300462722778, 0.02308193407952786, 0.74224168062210083, 0.87326222658157349, 0.97710484266281128, 0.63855975866317749, 0.73795759677886963, 0.98723977804183960, 0.74847155809402466, 0.19818872213363647, 0.09738029539585114, 0.41911217570304871, 0.36759519577026367, 0.56530863046646118, 0.66172075271606445
  - `randi_range(0, 99)` x8: 56, 47, 41, 20, 6, 69, 41, 88
- GDScript `"%g"` is NOT a supported format char (error "unsupported format character") — use `"%.17f"` or compare bit patterns.
Evidence: `probe/probe_u2_u3.gd` → `out_u2_u3.txt`; `probe/probe_u3b.gd` → `out_u3b.txt`; core/math/random_pcg.h `RandomPCG::randf/randd/seed`, core/math/random_pcg.cpp `RandomPCG::random(...)`, core/math/random_number_generator.h l.45-57.
Impact on the architecture: deterministic sim should draw integers (`randi`, `randi_range`) or `randf()` only, never `randf_range`/`randfn` in sim code; compare floats in the golden test with `==` against the exact values above (or compare `randi`). Persist `state` as a string. The golden test should also run on the phone spike (ARM64) to confirm.

> Note for U5–U17 ClassDB/ProjectSettings facts: `probe/probe_batch.gd` → `probe/out_batch.txt` (headless, dummy renderer). ProjectSettings values printed are ENGINE defaults for a project.godot that does not set the key.

### U5 — App lifecycle and back notifications
Verdict: VERIFIED WITH CHANGES (order from source; delivery timing NEEDS DEVICE)
Facts:
- Constants on `Node` (inherited from MainLoop): `NOTIFICATION_APPLICATION_RESUMED = 2014`, `_PAUSED = 2015`, `_FOCUS_IN = 2016`, `_FOCUS_OUT = 2017`; `NOTIFICATION_WM_GO_BACK_REQUEST = 1007`, `NOTIFICATION_WM_CLOSE_REQUEST = 1006`, `NOTIFICATION_OS_MEMORY_WARNING = 2009`.
- Android, going to background: `Godot.onPause` → `renderView.onActivityPaused()` → one runnable on the render (= engine main) thread: `GodotLib.focusout()` (FOCUS_OUT, also WINDOW_EVENT_FOCUS_OUT, audio paused) THEN `GodotRenderer.onActivityPaused()` → `GodotLib.onRendererPaused()` (PAUSED). Order: FOCUS_OUT → PAUSED. `onStop` then pauses the GL thread.
- Android, returning: `onResume` → runnable: renderer flag set, `GodotLib.focusin()` (FOCUS_IN) now; `onRendererResumed()` (RESUMED) is deferred to the first `onDrawFrame`. Order: FOCUS_IN → RESUMED.
- Android FOCUS_OUT/IN are tied to Activity onPause/onResume (not window-focus changes such as the notification shade).
- iOS: `applicationWillResignActive`/scene equivalent → `on_focus_out` (FOCUS_OUT only — e.g. Control Center, incoming-call banner); `applicationDidEnterBackground` → `on_enter_background` → PAUSED (then a no-op focus_out). Return: `WillEnterForeground` → `on_exit_background` → FOCUS_IN then RESUMED; `DidBecomeActive` → FOCUS_IN (no-op if already focused). Order: FOCUS_OUT → PAUSED; FOCUS_IN → RESUMED. A resign-active without backgrounding gives FOCUS_OUT/FOCUS_IN with NO PAUSED.
- Back: Android only. `Godot.onBackPressed` → render thread `GodotLib.back()` → `WINDOW_EVENT_GO_BACK_REQUEST`; also a hardware `AKEYCODE_BACK` key press sends GO_BACK and an `InputEventKey`. Window propagates `NOTIFICATION_WM_GO_BACK_REQUEST` to all nodes and emits `Window.go_back_requested`. iOS: no GO_BACK source anywhere in drivers/apple_embedded — iOS never delivers it (no back-swipe event).
- Setting: `application/config/quit_on_go_back` (bool, default `true`) → `SceneTree.quit_on_go_back` / `set_quit_on_go_back(enabled)`; when true, `SceneTree::_main_window_go_back` sets `_quit` (app quits after the frame). `application/config/auto_accept_quit` default `true`.
Evidence: out_batch.txt `--U5`; platform/android/java/lib/.../GodotGLRenderView.java `onActivityPaused/onActivityResumed`; gl/GodotRenderer.java `onDrawFrame/onActivityPaused`; Godot.kt `onPause/onResume/onBackPressed`; platform/android/java_godot_lib_jni.cpp `GodotLib_back`, `GodotLib_onRendererResumed/Paused`; platform/android/os_android.cpp `main_loop_focusout/focusin`; platform/android/android_input_handler.cpp (AKEYCODE_BACK); drivers/apple_embedded/app_delegate_service.mm, os_apple_embedded.mm `on_focus_out/on_enter_background/on_exit_background`; scene/main/scene_tree.cpp `_main_window_go_back`; scene/main/window.cpp (GO_BACK case).
Impact on the architecture: auto-pause/save on FOCUS_OUT (fires first on both platforms and also covers iOS resign-active), treat PAUSED as "save now, may be killed". Set `quit_on_go_back = false` and handle `NOTIFICATION_WM_GO_BACK_REQUEST` for in-app back; iOS needs an on-screen back/pause button.
Device test: (1) background/foreground the app and log the notification sequence + frame numbers on Android and iOS; (2) confirm a save started in the FOCUS_OUT/PAUSED handler completes before the process is suspended (write, then kill from recents, relaunch, verify); (3) press Back once (gesture nav and 3-button nav) and confirm GO_BACK arrives exactly once (key path and onBackPressed path could both fire).

### U6 — Touch input
Verdict: VERIFIED WITH CHANGES (iOS cancel CONTRADICTS the claim)
Facts:
- `InputEventScreenTouch`: `index: int`, `position: Vector2`, `pressed: bool`, `canceled: bool`, `double_tap: bool`. `InputEvent.is_canceled() -> bool` (no `canceled` property on base InputEvent).
- `InputEventScreenDrag`: `index`, `position`, `relative`, `screen_relative`, `velocity`, `screen_velocity`, `pressure: float`, `tilt: Vector2`, `pen_inverted: bool`.
- `input_devices/pointing/emulate_mouse_from_touch` default `true`; `input_devices/pointing/emulate_touch_from_mouse` default `false`. Also `input_devices/pointing/android/enable_long_press_as_right_click` = false, `.../enable_pan_and_scale_gestures` = false.
- Android: `AMOTION_EVENT_ACTION_CANCEL` → `_cancel_all_touch()` → one `InputEventScreenTouch` per active finger with `pressed=false, canceled=true`, last known position. Index = Android pointer id. ACTION_DOWN first releases any stale touches; POINTER_DOWN/UP add/remove single fingers. A MOVE whose pointer count differs from the tracked set is dropped.
- iOS: `touchesCancelled` → `touches_canceled(tid)` → `touch_press(tid, -1, -1, false, false)`: `pressed=false`, `canceled` is NOT set (false), position = (-1, -1). Index = Godot slot id (`getTouchIDForTouch`, 0..max_touches-1). `double_tap` = `tapCount > 1`.
- Multi-touch: each finger has its own `index` on both platforms.
Evidence: out_batch.txt `--U6`; platform/android/android_input_handler.cpp `process_touch_event`, `_cancel_all_touch`, `_parse_all_touch`; drivers/apple_embedded/godot_view_apple_embedded.mm `touchesCancelled`; drivers/apple_embedded/display_server_apple_embedded.mm `touches_canceled`, `touch_press`.
Impact on the architecture: the gesture layer must treat "release with position (-1,-1)" (iOS) the same as `canceled == true` (Android) — cancel = abort the gesture, never commit it. With `emulate_mouse_from_touch` on, finger 0 also produces mouse events: input code must handle only ScreenTouch/Drag (or turn emulation off and keep UI Controls working — verify).
Device test: on iOS, trigger a system cancel (pull Notification Center mid-drag) and log the event; on Android, same with the shade; confirm the gesture is aborted.

### U7 — MultiMesh 2D on Compatibility
Verdict: VERIFIED WITH CHANGES
Facts:
- `MultiMeshInstance2D.multimesh: MultiMesh`, `.texture: Texture2D`. `MultiMesh.transform_format` enum `TRANSFORM_2D = 0`, `TRANSFORM_3D = 1`; `use_colors`, `use_custom_data` (bool); `instance_count`; `visible_instance_count` (-1 = all); `buffer: PackedFloat32Array`; `physics_interpolation_quality`.
- `set_instance_transform_2d(instance: int, transform: Transform2D)`, `set_instance_color(instance: int, color: Color)`, `set_instance_custom_data(instance: int, custom_data: Color)`, `set_buffer(buffer: PackedFloat32Array)`, `get_buffer()`, `set_buffer_interpolated(curr, prev)`.
- Set the formats BEFORE `instance_count` (allocation happens on instance_count; changing format later re-allocates).
- Bulk `buffer` layout (API side, what `set_buffer` expects): per instance `8 floats transform (2D: [x.x, y.x, 0, origin.x, x.y, y.y, 0, origin.y] — row-major 2x4)` + `4 color` (if use_colors) + `4 custom` (if use_custom_data) → 16 floats per instance for 2D+color+custom; `set_buffer` errors unless size == instances × stride (drivers/gles3/storage/mesh_storage.cpp `multimesh_set_buffer`, `old_stride` check). (Headless probe returned an empty buffer — dummy renderer — so the layout is from source; the transform row order is from the RenderingServer docs convention, NOT probed.)
- Compatibility renderer supports MultiMesh 2D with colors and custom data, BUT stores color and custom data as HALF floats (FP16): "If we have either color or custom data, reserve space for both ... compressed uvec4" (`multimesh_allocate_data`; `Math::make_half_float` in `multimesh_set_buffer`). Custom data has ~11-bit precision (integers exact only up to 2048).
- `INSTANCE_CUSTOM` works in canvas_item shaders on Compatibility: renamed to `instance_custom` (drivers/gles3/storage/material_storage.cpp), unpacked with `unpackHalf2x16` in drivers/gles3/shaders/canvas.glsl.
Evidence: out_batch.txt `--U7`; drivers/gles3/storage/mesh_storage.cpp l.1611-1621, l.2034-2066; drivers/gles3/shaders/canvas.glsl l.26, 148, 192-193.
Impact on the architecture: OK to use MultiMeshInstance2D for unit/projectile rendering; do NOT encode ids or precise values in custom data (FP16) — encode small ints/normalised values only. ADR should state the 16-float layout and FP16 precision.
Device test: render 1 000 instances with color + custom on the phone (Compatibility/GLES3), verify colors and INSTANCE_CUSTOM values visually.

### U8 — 2D batching on Compatibility
Verdict: VERIFIED WITH CHANGES
Facts:
- `RasterizerCanvasGLES3::_record_item_commands` merges consecutive commands into one instanced draw (`glDrawElementsInstanced(..., instance_count)`) when they share: command type, texture, material/shader, clip, blend mode/color, texture filter, texture repeat, lighting state — across CanvasItems too (`_render_items`). Any change calls `_new_batch` (new draw call).
- TYPE_RECT (draw_rect, draw_texture_rect, draw_texture_rect_region, Sprite2D) batch while texture is the same; TYPE_NINEPATCH likewise; TYPE_PRIMITIVE batch while texture AND point count (1–4 points) are equal.
- TYPE_POLYGON: "Polygon's can't be batched, so always create a new batch" — every polygon command is its own draw call (`glDrawElementsInstanced(..., 1)`). MESH / MULTIMESH / PARTICLES are each a separate draw (MultiMesh = 1 draw for all instances).
- Which draw_* calls produce polygons vs primitives (draw_polyline, draw_circle, draw_arc, thick lines) is decided in servers/rendering/renderer_canvas_cull.cpp — NOT CHECKED here. Instance buffer size limit per batch: NOT CHECKED.
Evidence: drivers/gles3/rasterizer_canvas_gles3.cpp l.593-664 (`_render_items`), l.814-1130 (`_record_item_commands`), l.1094 comment, l.1315/1343/1371 draw calls, l.1319-1377 render-info counting.
Impact on the architecture: draw tower/unit sprites from one atlas texture, same material, consecutive in tree order; avoid interleaving polygon draws (circles/arcs/polylines) between sprites; prefer MultiMesh for large homogeneous sets. Measure draw calls with the U15 monitor on device.

### U9 — CanvasItem draw signatures (4.7.2)
Verdict: VERIFIED (signatures); `antialiased` semantics NOT CHECKED
Facts:
- `draw_texture_rect_region(texture: Texture2D, rect: Rect2, src_rect: Rect2, modulate: Color = Color(1,1,1,1), transpose: bool = false, clip_uv: bool = true) -> void`
- `draw_polyline(points: PackedVector2Array, color: Color, width: float = -1.0, antialiased: bool = false) -> void`
- `draw_line(from: Vector2, to: Vector2, color: Color, width: float = -1.0, antialiased: bool = false) -> void`
- `draw_circle(position: Vector2, radius: float, color: Color, filled: bool = true, width: float = -1.0, antialiased: bool = false) -> void`
- `draw_arc(center: Vector2, radius: float, start_angle: float, end_angle: float, point_count: int, color: Color, width: float = -1.0, antialiased: bool = false) -> void`
- Also: `draw_rect(rect, color, filled := true, width := -1.0, antialiased := false)`, `draw_multiline(points, color, width := -1.0, antialiased := false)`, `draw_dashed_line(from, to, color, width := -1.0, dash := 2.0, aligned := true, antialiased := false)`, `draw_multimesh(multimesh: MultiMesh, texture: Texture2D)`, `draw_set_transform(position, rotation := 0.0, scale := Vector2(1,1))`.
- `antialiased` still exists on all line-type calls in 4.7.2; what it now renders (after the 4.7 feather removal noted in rendering.md) was not traced in source.
Evidence: out_batch.txt `--U9`.
Impact on the architecture: signatures match; do not depend on `antialiased` for visual quality until checked in a screenshot.

### U10 — Safe area
Verdict: VERIFIED (iOS) / NEEDS DEVICE (Android coordinate space)
Facts:
- `DisplayServer.get_display_safe_area() -> Rect2i`. Related: `get_display_cutouts() -> Array`, `screen_get_size(screen := -1) -> Vector2i`, `screen_get_scale(screen := -1) -> float`, `window_get_size(window_id := 0)`.
- iOS: `Rect2i(screen_get_position() + insets.topLeft*scale, screen_get_size() - (insets total)*scale)` from `godotView.safeAreaInsets` — SCREEN PIXELS (not viewport units, not window-relative).
- Android: forwards to Java `GodotIO.getDisplaySafeArea` — Java side not inspected; expected physical screen pixels.
Evidence: out_batch.txt `--U10`; drivers/apple_embedded/display_server_apple_embedded.mm l.482-492; platform/android/display_server_android.cpp l.264-268.
Impact on the architecture: convert to viewport coordinates before laying out UI: with stretch mode canvas_items, map through `get_viewport().get_final_transform()` / screen-to-viewport scale (divide by the stretch scale and subtract the letterbox offset). Re-query on resize/orientation.
Device test: on a notched Android phone log `get_display_safe_area()`, `screen_get_size()`, `window_get_size()` in portrait; confirm units and that the rect excludes the cutout/status bar/gesture bar.

### U11 — Window/orientation/stretch settings
Verdict: VERIFIED WITH CHANGES
Facts:
- `display/window/handheld/orientation`: int enum (hint "Landscape,Portrait,Reverse Landscape,Reverse Portrait,Sensor Landscape,Sensor Portrait,Sensor") = `DisplayServer.ScreenOrientation`: SCREEN_LANDSCAPE=0, SCREEN_PORTRAIT=1, SCREEN_REVERSE_LANDSCAPE=2, SCREEN_REVERSE_PORTRAIT=3, SCREEN_SENSOR_LANDSCAPE=4, SCREEN_SENSOR_PORTRAIT=5, SCREEN_SENSOR=6. Engine default 0 (landscape) — must set `1` (or `5` to allow upside-down).
- `display/window/size/viewport_width` / `viewport_height`: engine defaults 1152 / 648 → set 720 / 1280. `window_width_override` / `window_height_override` (0) for desktop testing.
- `display/window/stretch/mode`: string `"disabled" | "canvas_items" | "viewport"` (engine default "disabled"; the 4.7 new-project template writes canvas_items). `display/window/stretch/aspect`: `"ignore" | "keep" | "keep_width" | "keep_height" | "expand"` (engine default "keep"). `display/window/stretch/scale` = 1.0, `display/window/stretch/scale_mode` = "fractional" | "integer".
- Runtime: `DisplayServer.screen_set_orientation(orientation, screen := -1)`.
Evidence: out_batch.txt `--U11`.
Impact on the architecture: write all four keys explicitly in project.godot (do not rely on template defaults): orientation=1, 720×1280, canvas_items, aspect `expand` (or `keep_width` for portrait, so extra height goes to the play area).

### U12 — ResourceLoader cache modes
Verdict: VERIFIED
Facts:
- `ResourceLoader.load(path: String, type_hint: String = "", cache_mode: ResourceLoader.CacheMode = 1) -> Resource`.
- `CacheMode`: CACHE_MODE_IGNORE=0, CACHE_MODE_REUSE=1 (default), CACHE_MODE_REPLACE=2, CACHE_MODE_IGNORE_DEEP=3, CACHE_MODE_REPLACE_DEEP=4.
- `load_threaded_request(path, type_hint := "", use_sub_threads := false, cache_mode := 1) -> Error`; `exists(path, type_hint := "")`; `has_cached(path)`.
Evidence: out_batch.txt `--U12`.
Impact on the architecture: none.

### U13 — Debug/release detection
Verdict: VERIFIED (editor run) / NOT CHECKED (exported builds)
Facts:
- `OS.is_debug_build() -> bool`, `OS.has_feature(tag_name: String) -> bool`.
- Editor/`--headless -s` run of the editor binary: `is_debug_build()=true`, `debug=true`, `release=false`, `editor=true`, `template=false`, `editor_runtime=true`, `editor_hint=false`.
- Exported builds (expected per feature-tag docs, not run): debug export → debug=true, template=true, editor=false; release export → release=true, debug=false, template=true; `is_debug_build()` false only in release export.
Evidence: probe/probe_u4.gd → out_u4.txt.
Impact on the architecture: note that `editor` is true when running a game from the editor binary (not just in tool scripts); use `has_feature("editor_hint")`/`Engine.is_editor_hint()` for tool code and `OS.is_debug_build()` for debug overlays.
Device test: log the five tags in a debug APK and a release APK.

### U14 — Localization
Verdict: VERIFIED (runtime API) / NOT CHECKED (CSV import options)
Facts:
- `Object.tr(message: StringName, context: StringName = &"") -> String`; `Object.tr_n(message, plural_message, n: int, context := &"")`; `Node.atr/atr_n`; `Node.auto_translate_mode` (Inherit, Always, Disabled).
- `TranslationServer.set_locale(locale: String)`, `get_locale()`, `get_loaded_locales() -> PackedStringArray`, `add_translation/remove_translation/has_translation(translation)`, `translate(message, context := &"") -> StringName`, `translate_plural(...)`, `standardize_locale(locale, add_defaults := false)`, `get_translation_object(locale)`, `find_translations(locale: String, exact: bool) -> Array`, `get_or_add_domain(domain) -> TranslationDomain`. (`get_main_domain` does NOT exist.)
- `Translation.add_message/get_message/add_plural_message/get_plural_message(..., context)`, `locale`, `plural_rules_override`. Classes `OptimizedTranslation`, `TranslationDomain`, `ResourceImporterCSVTranslation` exist.
- Settings: `internationalization/locale/translations` (PackedStringArray of .translation paths), `internationalization/locale/fallback` = "en", `internationalization/locale/test` = "".
- CSV import option names, 4.6+ plural/context columns and generated file names: NOT CHECKED (editor/import/resource_importer_csv_translation.cpp not inspected).
Evidence: out_batch.txt `--U14`.
Impact on the architecture: runtime API matches; before writing the localization ADR, run one CSV import in the editor and record options + generated `.translation` files.

### U15 — Timing and performance monitors
Verdict: VERIFIED
Facts:
- `Time.get_ticks_usec() -> int`, `get_ticks_msec() -> int`; `Performance.get_monitor(monitor: Performance.Monitor) -> float`; `Engine.get_frames_per_second() -> float`; `RenderingServer.get_rendering_info(info) -> int`.
- Monitors: TIME_FPS=0, TIME_PROCESS=1, TIME_PHYSICS_PROCESS=2, MEMORY_STATIC=4, MEMORY_STATIC_MAX=5, OBJECT_COUNT=7, OBJECT_NODE_COUNT=9, OBJECT_ORPHAN_NODE_COUNT=10, RENDER_TOTAL_OBJECTS_IN_FRAME=11, RENDER_TOTAL_PRIMITIVES_IN_FRAME=12, RENDER_TOTAL_DRAW_CALLS_IN_FRAME=13, RENDER_VIDEO_MEM_USED=14, RENDER_TEXTURE_MEM_USED=15, RENDER_BUFFER_MEM_USED=16, PIPELINE_COMPILATIONS_CANVAS=34 (MONITOR_MAX=59). RenderingServer.RenderingInfo: TOTAL_OBJECTS_IN_FRAME=0, TOTAL_PRIMITIVES_IN_FRAME=1, TOTAL_DRAW_CALLS_IN_FRAME=2, TEXTURE_MEM_USED=3, BUFFER_MEM_USED=4, VIDEO_MEM_USED=5.
- Compatibility 2D populates draw-call / object / primitive counts: `_render_batch` increments `VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME` (canvas type) per batch.
- Whether MEMORY_STATIC is non-zero in a release export: NOT CHECKED.
Evidence: out_batch.txt `--U15`; drivers/gles3/rasterizer_canvas_gles3.cpp l.1319-1377, 1532.
Impact on the architecture: perf HUD can use `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` on Compatibility; treat MEMORY_STATIC as debug-only until checked.

### U16 — Frame rate and physics step cap
Verdict: VERIFIED WITH CHANGES
Facts:
- `Engine.max_fps: int` (0 = unlimited; setting `application/run/max_fps` default 0). `Engine.max_physics_steps_per_frame: int`; setting `physics/common/max_physics_steps_per_frame` default `8`. `physics/common/physics_ticks_per_second` = 60, `physics/common/physics_jitter_fix` = 0.5, `physics/common/physics_interpolation` = false, `display/window/vsync/vsync_mode` = 1 (enabled).
- Side-effect: in `Main::iteration`, when more physics steps are due than the cap, the dropped time is also subtracted from `process_step` (`process_step -= (physics_steps - max) * physics_step`) — so `_process(delta)` is clamped too after a long hitch (≈ max 8/60 s + remainder at defaults).
Evidence: out_batch.txt `--U16`; main/main.cpp `Main::iteration` (first ~40 lines).
Impact on the architecture: MatchRunner's accumulator in `_process` will not see the full wall time after a stall >133 ms — that is fine (acts as a built-in spiral-of-death clamp) but the ADR should state it, and the sim must not use wall-clock time.

### U17 — Recursive Control disable (4.5+)
Verdict: VERIFIED
Facts:
- `Control.mouse_behavior_recursive: Control.MouseBehaviorRecursive` — MOUSE_BEHAVIOR_INHERITED=0, MOUSE_BEHAVIOR_DISABLED=1, MOUSE_BEHAVIOR_ENABLED=2; setter `set_mouse_behavior_recursive(...)`.
- `Control.focus_behavior_recursive: Control.FocusBehaviorRecursive` — FOCUS_BEHAVIOR_INHERITED=0, FOCUS_BEHAVIOR_DISABLED=1, FOCUS_BEHAVIOR_ENABLED=2; setter `set_focus_behavior_recursive(...)`.
- Effective values: `get_mouse_filter_with_override() -> MouseFilter`, `get_focus_mode_with_override() -> FocusMode`. `FocusMode` now has FOCUS_ACCESSIBILITY=3.
Evidence: out_batch.txt `--U17`.
Impact on the architecture: use `mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED` on a panel root to block a whole HUD section; ui.md's example (setting `mouse_filter`) is wrong and should be replaced.

### U18 — Frame order: input before _process
Verdict: VERIFIED (source) / NEEDS DEVICE (latency only)
Facts:
- `Input.use_accumulated_input` is ON by default (runtime probe: true). In `Input::parse_input_event`, with accumulation on, events go to `buffered_events`, and a new event is merged into the LAST buffered one if `accumulate()` succeeds. `InputEventScreenDrag::accumulate` merges consecutive drags of the SAME `index` (position = latest, relative summed, velocity = latest). Touch press/release are never merged, so ordering of press → drag → release is preserved; only runs of same-finger drags collapse.
- Flush points: each platform's `DisplayServer::process_events()` calls `Input::flush_buffered_events()` at the START of the frame — Android `OS_Android::main_loop_iterate` → `dsa->process_events()` → flush, then `Main::iteration()`; iOS `DisplayServerAppleEmbedded::process_events` → flush. Flush delivers each event synchronously through the viewport (`_input`, GUI, `_shortcut_input`, `_unhandled_input`).
- `Main::iteration` then runs N physics steps (`_physics_process`), then `OS::get_main_loop()->process()` (`_process`), then rendering. With `input_devices/buffering/agile_event_flushing` (default false) it would also flush before each physics step and before process.
- Android threading: touch MotionEvents arrive on the UI thread; `GodotInputHandler.dispatchInputEventRunnable` posts them to the render (engine) thread with `godot.runOnRenderThread` when `shouldDispatchInputToRenderThread()` (= `!agile_event_flushing`, i.e. by default). They run on the engine thread between frames, are buffered by `parse_input_event`, and are delivered at the next frame's `process_events()` flush — always before that frame's `_process`. Events that arrive during a frame wait for the next frame.
Evidence: core/input/input.cpp `parse_input_event` l.1519-1556, `flush_buffered_events` l.1568; core/input/input_event.cpp `InputEventScreenDrag::accumulate` l.1536; main/main.cpp `Main::iteration` (l.4921+; physics loop, flush-if-agile, `process`); platform/android/os_android.cpp `main_loop_iterate` l.380-390; platform/android/display_server_android.cpp `process_events` l.654; platform/android/java/.../input/GodotInputHandler.java `dispatchInputEventRunnable` l.789; platform/android/java_godot_lib_jni.cpp `shouldDispatchInputToRenderThread` l.719; drivers/apple_embedded/display_server_apple_embedded.mm `process_events` l.242.
Impact on the architecture: assumption holds — input for a frame is delivered before `MatchRunner._process(delta)`. Gesture code must use `relative` sums / final `position`, not count drag events (they are merged). Do not enable agile flushing.
Device test: optional — log `Engine.get_process_frames()` in `_input` and `_process` during a fast drag to confirm one merged drag per finger per frame.

## (a) Summary

| U# | Verdict | One-line impact |
|---|---|---|
| U1 | VERIFIED WITH CHANGES | APIs exist; rename replaces on all 3 platforms (Windows non-atomic remove+move, POSIX atomic); remove-before-rename optional; `remove_absolute` on missing file = FAILED; no fsync |
| U2 | VERIFIED WITH CHANGES | All JSON numbers parse as float; int-valued floats stringify as `3.0`; >2^53 loses precision; use `JSON.new().parse()`; `sort_keys` defaults true |
| U3 | VERIFIED | PCG32; golden values captured; randf uses 2 draws; use randi/randi_range/randf only in sim; state > 2^53, store as string |
| U4 | VERIFIED | int64 wraps silently; INT64_MIN / -1 hangs/crashes the process |
| U5 | VERIFIED WITH CHANGES | FOCUS_OUT→PAUSED, FOCUS_IN→RESUMED on both; iOS never sends GO_BACK; `application/config/quit_on_go_back` default true |
| U6 | VERIFIED WITH CHANGES | iOS cancel arrives as pressed=false, canceled=FALSE, pos (-1,-1); Android sets canceled=true |
| U7 | VERIFIED WITH CHANGES | Works on Compatibility; color+custom stored as FP16; 16 floats/instance for 2D+color+custom |
| U8 | VERIFIED WITH CHANGES | Rects/primitives batch by texture+material+state; every polygon = own draw call |
| U9 | VERIFIED | Signatures recorded; `antialiased` effect NOT CHECKED |
| U10 | VERIFIED (iOS) / NEEDS DEVICE (Android) | Returns Rect2i in screen pixels; must convert to viewport coords |
| U11 | VERIFIED WITH CHANGES | Engine defaults are landscape/1152x648/disabled/keep — set all keys explicitly |
| U12 | VERIFIED | none |
| U13 | VERIFIED (editor) / NOT CHECKED (exports) | `editor` tag is true in editor runs |
| U14 | VERIFIED (runtime) / NOT CHECKED (CSV import options) | check importer in editor before L10n ADR |
| U15 | VERIFIED | draw-call monitor populated on Compatibility 2D |
| U16 | VERIFIED WITH CHANGES | max steps default 8; `_process` delta is also clamped after long hitches |
| U17 | VERIFIED | `mouse_behavior_recursive` / `focus_behavior_recursive` (INHERITED/DISABLED/ENABLED) |
| U18 | VERIFIED | input flushed at frame start before physics/_process; drags of same finger merged |

## (b) DRAFT — docs/engine-reference/godot/modules/core-platform.md

```markdown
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
```

## (c) Additions to existing module pages

ui.md
Old:
```
### Recursive Disable (4.5 — NEW)
```gdscript
# Disable all mouse/focus interactions for a hierarchy
# Useful for disabling entire menu sections
%SettingsPanel.mouse_filter = Control.MOUSE_FILTER_IGNORE
# In 4.5+, this can propagate recursively to children
```
```
New:
```
### Recursive Disable (4.5 — NEW)
```gdscript
# Disable mouse/focus for a whole hierarchy (verified on 4.7.2)
%SettingsPanel.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
%SettingsPanel.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
# Values: *_INHERITED = 0, *_DISABLED = 1, *_ENABLED = 2
# Effective result: get_mouse_filter_with_override(), get_focus_mode_with_override()
```
```

input.md
Old:
```
## Common Mistakes
- Not testing both mouse and keyboard focus paths (dual-focus in 4.6)
```
New:
```
### Touch (verified on 4.7.2 source)
- `InputEventScreenTouch`: `index`, `position`, `pressed`, `canceled`, `double_tap`
- Android ACTION_CANCEL → ScreenTouch `pressed=false, canceled=true`; iOS touchesCancelled → `pressed=false, canceled=false, position=(-1,-1)`
- `input_devices/pointing/emulate_mouse_from_touch` default true; `emulate_touch_from_mouse` default false
- `Input.use_accumulated_input` default true merges consecutive same-index ScreenDrag events

## Common Mistakes
- Not testing both mouse and keyboard focus paths (dual-focus in 4.6)
```

rendering.md
Old:
```
## Common Mistakes
- Assuming D3D12 is the default driver on Windows
```
New:
```
### Compatibility 2D (verified, drivers/gles3 at 4.7.2)
- Consecutive rect/ninepatch/primitive commands batch into one instanced draw while texture, material, clip, blend, filter, repeat and lighting match; every polygon command is its own draw call
- MultiMesh color and custom data are stored as half floats (FP16); 2D+color+custom `buffer` = 16 floats per instance
- `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` is populated for canvas rendering

## Common Mistakes
- Assuming D3D12 is the default driver on Windows
```
