# Engine-specialist check — ADR-0002/0003/0004/0005/0007/0008 (Godot 4.7.2)

Date: 2026-12-03. Checker: godot-specialist (step 5.5 of /architecture-decision). Report only; no repo edits.
Probes: throwaway project under C:\Users\APC\AppData\Local\Temp\claude\s\077890938545\scratchpad\engine-probe\ run with the installed 4.7.2 editor binary (headless).

Legend: CONFIRMED (source) | CONTRADICTED (truth + Old/New fix) | STILL UNVERIFIED (why)

## ADR-0002 — Composition and events

Probe: `engine-probe/p2.gd`, `p2_typed_rt.gd`, `p2_typed_ct.gd` (4.7.2, headless, `-s`).

| Claim | Verdict | Evidence |
|---|---|---|
| V1 `process_priority` orders `_process` across unrelated branches | CONFIRMED | Nodes added in tree order EndOfFrame(1000) → BranchA/LevelView(100) → MatchRunner(0) → BranchB/Deep/AppRoot(−100); two frames printed `AppRoot(-100), MatchRunner(0), LevelView(100), EndOfFrame(1000)` both times. Note: holds within one process thread group (default; do not set `process_thread_group`); physics uses the separate `process_physics_priority`. |
| V2 default-flag signal is synchronous; handler runs before `emit()` returns | CONFIRMED | `V2 handler ran before emit() returned: true` |
| V3 connection to a freed Node removed automatically, no error on next emit | CONFIRMED, with two nuances | `free()`: connections 2 → 1, next emit silent. `queue_free()`: still connected and **still called for the rest of that frame** (`hits: 1, connected: true`), gone next frame. Lambda nuance: a lambda created in a view that **does not reference `self`** is NOT tied to the view — it stayed connected after `free()` and kept running (`lambda(no self) calls after view freed: 1`); a lambda using `self` was removed. Guideline 7 (methods, not lambdas) is therefore load-bearing, not style. |
| V4 children `_ready` before parent | CONFIRMED | `ready GrandChild, ready Child, ready Parent` |
| Typed signal params are a declaration, not a runtime check (§ Negative) | CONFIRMED | `emit("not an int")` on `signal changed(v: int)`: compiles (even a literal String — `p2_typed_ct.gd` parses and runs), untyped listener receives a `String`. Only a **typed handler parameter** catches it: `ERROR: Error calling from signal 'changed' … Cannot convert argument 1 from String to int`; that handler is skipped, `emit()` continues and returns. |
| `Signal.connect(callable)`, `Callable.bind()`, `@abstract`, typed-return override, `func(...args)` spies, `PackedInt32Array`, `PackedScene.instantiate()` | CONFIRMED (reference) / `bind` LOW-unverified, unchanged | `deprecated-apis.md`, `breaking-changes.md`, `current-best-practices.md`; rest-param lambda connected in `p2_typed_rt.gd` on 4.7.2 (`func(...a)` received the payload). |
| No autoloads, no `SceneTree.paused` | CONFIRMED compliant | Rule 9; guideline 2. No autoload or `paused` use found. |

Counts: CONFIRMED 7 | CONTRADICTED 0 | STILL UNVERIFIED 0 (`Callable.bind()` remains reference-unlisted, LOW).

Suggested (non-blocking) text changes:
- Engine Compatibility, Verification Required — Old: `All four are long-standing 4.x behaviour but are **not in the engine reference**: unverified — confirm with a probe on 4.7.2 (P2 spike or a P4 follow-up) before this ADR is Accepted` New: `All four verified on 4.7.2 by headless probe (2026-12-03, engine-check report): V1 priority order holds across branches; V2 synchronous; V3 removed on free() (a queue_free()'d view is still called until end of frame; a lambda that does not use self is NOT removed); V4 child-first.`
- Implementation Guideline 7 — Old: `to a method of the listener (not a lambda capturing a view)` New: `to a method of the listener (never a lambda: a lambda that does not reference self is not disconnected when its view is freed — verified 4.7.2)`
- § Negative — Old: `Signal parameter types are a declaration, not a runtime check in GDScript (unverified on 4.7.2); payload correctness rests on tests.` New: `Signal parameter types are a declaration, not a check: emit() accepts any payload (verified 4.7.2); only a typed handler parameter rejects it, with an ERROR log and the handler skipped. Handlers declare typed parameters; payload correctness rests on tests.`
- Guideline 14 (optional) — add: `A view that is queue_free()'d still receives service signals until the end of that frame; its handlers must not assume the view is still shown.`


## ADR-0008 — Strings and localization

Probe: `engine-probe/assets/data/strings/strings.csv` (header `keys,en,_notes`, 3 rows incl. a quoted cell with a comma and `{gold}`) and `engine-probe/csv2/other.csv` (header `id,en,notes`), imported with `--headless --path . --import` (exit 0, no errors); then `engine-probe/p8.gd`. Importer option list from `--doctool` dump (`engine-probe-doc/doc/classes/ResourceImporterCSVTranslation.xml`). This closes the CSV-import item P4 U14 left open.

| Claim | Verdict | Evidence |
|---|---|---|
| V1a key-column header name | CONFIRMED — header text is irrelevant | `id,en,notes` imported exactly like `keys,en`: `other.en.translation` `get_message(&"hello") = Hello`. The first column is the key column whatever it is called; `keys` is only our convention (CI enforces it). |
| V1b generated file name(s) | CONFIRMED | `res://assets/data/strings/strings.en.translation`, written **next to the CSV** (not under `.godot/`): `.import` `dest_files=["res://assets/data/strings/strings.en.translation"]`. One file per locale column. These files live in the source tree — decide commit vs gitignore (ADR-0011/export). |
| V1c `_`-prefixed column ignored | CONFIRMED | `_notes` produced no file. Contrast: a plain `notes` column produced `other.notes.translation` with `locale=notes` — any non-`_` extra column becomes a bogus locale. Sub-decision 6 option (a) is safe. |
| V1d `compress` option | CONFIRMED, but it is an **int, default 1**, not a bool | 4.7.2 importer options: `compress=1` (int), `delimiter=0`, `unescape_keys=false`, `unescape_translations=true` (cells' `\n` become newlines). Observed: `compress=0` → `Translation` (count 3, `get_message_list()` works); `compress=1` (default) and `compress=2` → `OptimizedTranslation`. Enum labels not shown by the doc dump (no descriptions in the binary) — record values, not names. |
| V2 `Translation.get_message()` for a missing key | CONFIRMED | Returns empty `StringName` (`'' type=StringName == &"": true`) for both `OptimizedTranslation` (compress 1) and plain `Translation` (compress 0, and `Translation.new()`). |
| V2 `tr()` for a missing key | CONFIRMED | `RefCounted.tr(&"no_such_key")` → `'no_such_key'` (`String`) — the key itself, which already matches the shipped-build fallback of § 6. Existing key → `Tower War`. |
| V2 OptimizedTranslation side effects | NEW FACT | `get_message_count()` → 0 and `get_message_list()` → `[]`, each with `WARNING: OptimizedTranslation does not store the message texts to be translated.` It stores 32-bit hashes, not keys, so a missing key can in principle hash-collide and return another key's text (source recollection, probability ≈ 2^-32 per lookup; negligible, but `has_key()` is only exact with `compress=0`). |
| `TranslationServer.add_translation/set_locale/get_locale/get_loaded_locales/get_translation_object` | CONFIRMED | `get_translation_object(locale: String) -> Translation`; returned the loaded object (`same as loaded: true`); `get_loaded_locales() = ["en"]`. |
| V3 `String.format()` with a Dictionary | CONFIRMED | `"+{gold} gold".format({"gold": "300"})` → `+300 gold`; int value also stringified (`+300 gold`); unknown placeholder left intact (`Hi Bob, {missing}!`); a `StringName` key works. (`String` is a builtin, so `ClassDB` has no signature for it — behaviour is the evidence.) |
| V4 `Font.has_char()` | CONFIRMED, with a caveat | `Font.has_char(char: int) -> bool`. `FontFile` (arial.ttf): `A` true, `·` U+00B7 true, `中` U+4E2D false. **Caveat:** a `Font` with `fallbacks` answers for the fallbacks too (`FontVariation(arial)+fallback(msyh)` → true for `中`), and OS system-font fallback is NOT considered by `has_char` (arial alone false on a PC that has CJK fonts). The CI glyph test must call `has_char` on the UAT `FontFile` itself, not on a theme font/variation with fallbacks. |
| `auto_translate_mode` Disabled constant | CONFIRMED | `Node.AUTO_TRANSLATE_MODE_INHERIT = 0`, `_ALWAYS = 1`, `_DISABLED = 2`; property hint `Inherit,Always,Disabled`. A `Label` child (Inherit) of a Disabled root: `can_auto_translate() = false`. The root `Window` defaults to ALWAYS (1). Note: `Node.tr()` itself still translates under Disabled (`node.tr(existing) = Tower War`) — the mode only stops automatic property translation. |
| `OptimizedTranslation.generate(from: Translation) -> bool` (4.7) | CONFIRMED | ClassDB signature on 4.7.2. Not called by the ADR. |
| A debug and a release APK draw the same text | STILL UNVERIFIED | Device/export (P2/P3). |
| 4.6 CSV plural/context column format | STILL UNVERIFIED (not needed) | Not used in UAT; no import was run with those columns. |
| Autoloads / `SceneTree.paused` | CONFIRMED compliant | `Strings` injected by `AppRoot` (AD-2). |

Counts: CONFIRMED 12 (incl. 1 new fact) | CONTRADICTED 1 (compress is an int option, not on/off — minor) | STILL UNVERIFIED 2.

CONTRADICTED / text fixes (Old → New):
- C8-1 (compress type). Risks — Old: `mitigation: import with `compress` off (a few KB in UAT) or fall back to `tr(key) != key`.` New: `Verified 4.7.2: get_message() returns &"" for a missing key under both settings, so has_key() works either way. Decision: strings.csv.import sets compress=0 (int option, default 1 = OptimizedTranslation) so the imported resource is a plain Translation: exact has_key() (OptimizedTranslation compares 32-bit hashes), and get_message_list() works for tooling (it returns [] with a WARNING on OptimizedTranslation).`
- Decision §1 — Old: `Columns: `keys`, `en` (the importer's key-column header name is unverified, V1). Optional translator-notes column `_notes` **(proposed — user to confirm, sub-decision 6)**: kept only if V1 shows the importer ignores it; otherwise notes go to a sidecar `strings_notes.csv` with the same keys.` New: `Columns: `keys`, `en`, and translator notes in `_notes` **(proposed — user to confirm, sub-decision 6)**. The importer takes the first column as the key column whatever its header (our header `keys` is a convention the CI test enforces) and ignores any column whose header starts with `_`; any other extra column would be imported as a locale (verified 4.7.2).`
- Decision §1, 2nd bullet — Old: `Godot's CSV importer turns it into a `.translation` resource;` New: `Godot's CSV importer (options compress=0, delimiter=0 comma, unescape_translations=true) writes `assets/data/strings/strings.en.translation` next to the CSV;`
- Diagram — Old: `strings.en.translation*  (*name unverified)` New: `strings.en.translation  (verified 4.7.2)`
- Engine Compatibility, Verification Required — Old: `V1 (CSV import on the installed editor: header format, generated `.translation` file names, whether a `_`-prefixed column is ignored, the `compress` option); V2 (missing-key return value of `tr()` and `Translation.get_message()`); V3 (`String.format()` with a Dictionary on 4.7.2); V4 (glyph coverage check with `Font.has_char()`); ` New: `V1–V4 verified on 4.7.2 (engine-check 2026-12-03); remaining: `
- Decision §6 CI bullet (V4 caveat) — Old: `every character of every `en` cell is in the UAT font (`Font.has_char`, V4).` New: `every character of every `en` cell is in the UAT font (`has_char()` on the UAT `FontFile` itself — a font with fallbacks answers for its fallbacks).`
- Engine APIs row — Old: `exact enum constant name **unverified**` New: ``Node.AUTO_TRANSLATE_MODE_DISABLED` (= 2), verified 4.7.2`
- Sub-decision 4 rationale keeps "plural column format is unverified" — still true.


## ADR-0004 — Data formats and validation

Probe: `engine-probe/p_rest.gd` (files `engine-probe/data/levels/a.json`, `b.json`).

| Claim | Verdict | Evidence |
|---|---|---|
| `FileAccess.get_as_text()` | CONFIRMED | `FileAccess.get_as_text() -> String`; returned `{"id": 3, "w": 2.5}` from `res://` |
| `DirAccess.get_files_at(path)` on `res://` (editor) | CONFIRMED (editor) | `static DirAccess.get_files_at(path: String) -> PackedStringArray`; `res://data/levels` → `["a.json", "b.json"]` |
| `DirAccess.get_files_at()` in an exported package | STILL UNVERIFIED (P3) | Export-only. Note: `ResourceLoader.list_directory(directory_path: String) -> PackedStringArray` exists on 4.7.2 (returned `["a.json", "b.json"]` in the editor); it is the engine's remap-aware listing for exported packs (`.tres`→`.remap`/`.res` renames). For `.json` only, `get_files_at` is probably fine; consider `list_directory` as the P3 fallback (unverified in an export). |
| `JSON.new().parse()` number typing | CONFIRMED (U2 again) | `{"id": 3}` → `id` is `float`, `is int = false` |
| `OS.is_debug_build()` in editor | CONFIRMED | `true` in a `--headless -s` editor-binary run (U13 again). Exported debug/release: STILL UNVERIFIED (device, U13) |
| `ResourceLoader.load(path, "", CACHE_MODE_REPLACE)`, CacheMode values | CONFIRMED (U12) | reference; in-place update under REPLACE STILL UNVERIFIED (not relied on) |
| `.json` included in export; `.tres` binary-converted but loadable by `.tres` path | STILL UNVERIFIED (P3) | export |
| Deprecated/renamed APIs; autoloads; `SceneTree.paused` | none found | `JSON.parse_string()` explicitly forbidden (good). No autoload. |

Counts: CONFIRMED 6 | CONTRADICTED 0 | STILL UNVERIFIED 3 (export listing, export inclusion, release `is_debug_build`).

Suggested text (non-blocking) — Engine APIs rows: Old `| `FileAccess.get_as_text()` | LOW (4.x API) | **unverified** — confirm in a P2/P3 probe |` New `| `FileAccess.get_as_text() -> String` | LOW | verified 4.7.2 (engine-check 2026-12-03) |`; and for `get_files_at`: Old `**unverified** — confirm in P3 (exported APK)` New `editor `res://` verified 4.7.2; exported APK unverified (P3) — if it lists remapped names, use `ResourceLoader.list_directory()` (exists on 4.7.2)`. Verification Required item (4): Old `(4) `FileAccess.get_as_text()` and `DirAccess.get_files_at()` behave as assumed on 4.7.2.` New `(4) [verified in the editor 2026-12-03; only the export case remains, item 1]`.


## ADR-0005 — Save format and migration

Probe: `engine-probe/p_rest.gd`.

| Claim | Verdict | Evidence |
|---|---|---|
| `DirAccess.get_files_at()` on `user://` | CONFIRMED (Windows) | `["p.corrupt.1", "p.corrupt.2", "p.json"]` (sorted). Missing directory → `[]` **plus an engine `ERROR: Couldn't open directory at path "user://no_dir"`** — guard with `DirAccess.dir_exists_absolute()` first to avoid log noise. Android/iOS: P2 |
| `Time.get_unix_time_from_system() -> float` | CONFIRMED | signature from ClassDB; value `1796307702.004` (seconds, fractional) — store `int()` of it if `saved_at` must be an integer (JSON writes an int-valued float as `N.0`, U2) |
| `JSON.stringify(data, indent, sort_keys, full_precision)` | CONFIRMED | `static JSON.stringify(data: Variant, indent: String = "", sort_keys: bool = true, full_precision: bool = false) -> String`. Draft row writes `indent` without its default — cosmetic |
| `Dictionary.duplicate(true)` deep-copies nested containers | CONFIRMED | copy's nested array mutated, source unchanged. (4.5 `duplicate_deep()` deprecation is for nested **Resources**; not applicable.) |
| Runtime error inside a called `Callable` (debug) | CONFIRMED (debug) | `SCRIPT ERROR: Invalid call. Nonexistent function 'foo' in base 'Nil'` → the step aborts, `Callable.call()` returns the typed-return default `{}` and the caller continues. So in a debug build the ADR's "empty returned Dictionary = failure" catches it. |
| Same in a release build | STILL UNVERIFIED (reasoned) | No export built. From GDScript VM knowledge (pre-cutoff, not checked on 4.7.2 source): many VM checks are compiled only with `DEBUG_ENABLED`; in a release template an invalid call may not abort the function, so execution can continue past the error with `null` values and return a non-empty, half-migrated Dictionary. The draft's Risk line (261) is right to not rely on it; keep "steps validate inputs and use `ctx.fail()`" plus the post-migration checks as the real guard. P2 release-build test stands. |
| FileAccess/DirAccess/`rename_absolute`/`store_string -> bool` | CONFIRMED (U1, reference) | `core-platform.md` |
| Autoloads / `SceneTree.paused` | compliant | |

Counts: CONFIRMED 6 | CONTRADICTED 0 | STILL UNVERIFIED 1 (release-build error semantics) + device items already listed (P2).

Suggested text (non-blocking): `get_files_at` row Old `**unverified — confirm in P2 spike**` New `verified on Windows 4.7.2 (missing dir → [] plus an engine ERROR; check `DirAccess.dir_exists_absolute()` first); Android/iOS in P2`. `Time` row Old `**unverified — confirm in P2 spike** (only `Time.get_ticks_usec()` is verified, U15)` New `verified 4.7.2: returns float seconds with a fraction; stored as int`.


## ADR-0003 — Screen flow and platform

Probe: `engine-probe/p_rest.gd`, `p_rest2.gd`.

| Claim | Verdict | Evidence |
|---|---|---|
| `Tween.custom_step()/pause()/play()` | CONFIRMED | `Tween.custom_step(delta: float) -> bool`, `pause() -> void`, `play() -> void`. A paused tween (in tree) advanced by `custom_step(0.5)` → `x=50.0`, `is_running=false`, and stayed at 50.0 after a real frame — i.e. pause + custom_step gives a tween driven only by the freezable clock. Caveat: custom_step did nothing when the bound node was not yet inside the tree (first attempt, x stayed 0.0). |
| `NOTIFICATION_APPLICATION_FOCUS_OUT` = 2017 | CONFIRMED | ClassDB constant |
| FOCUS_OUT fires on Windows window-focus loss | STILL UNVERIFIED (desktop, not headless-probeable) | From pre-cutoff source recollection: `DisplayServerWindows` handles `WM_ACTIVATEAPP` and sends `MainLoop::NOTIFICATION_APPLICATION_FOCUS_IN/OUT`, which `SceneTree` propagates to all nodes — so on Alt-Tab it most likely fires (app-level, not per window). Caveat: when run from the 4.4+ editor with the game **embedded** in the Game tab, focus behaviour can differ from a standalone window; test with a standalone run. |
| `CanvasLayer.layer` | CONFIRMED | `int`, range ±2^31 |
| `queue_free()` swap | CONFIRMED (behaviour) | from ADR-0002 probe: a `queue_free()`'d node stays in the tree and keeps receiving signals until end of frame; gone next frame. A screen swapped out in the same frame can still `_process`/react once — hosts should disconnect or the screen should ignore events after `exit`. |
| `mouse_behavior_recursive` blocks a screen | CONFIRMED (U17) + probe | press on a `PanelContainer` (STOP by default) with `MOUSE_BEHAVIOR_DISABLED` passed to `_unhandled_input`. |
| No `SceneTree.paused`, no autoloads | compliant | rule at line 338, 341 (line 172 mentions "autoload" only in the negative) |

Counts: CONFIRMED 6 | CONTRADICTED 0 | STILL UNVERIFIED 1 (Windows FOCUS_OUT) + the device items (P2).

Suggested text: `Tween` row Old `**unverified** — not in `docs/engine-reference/godot/`; confirm in the P2 spike before a story relies on it` New `verified 4.7.2: a paused tween advanced by custom_step(delta) moves only by that delta (the bound node must be inside the tree)`.


## ADR-0007 — Input and hit test

Probe: `engine-probe/p_rest.gd`, `p_rest2.gd` — events pushed with `root.push_input()` (the headless display server does not dispatch `Input.parse_input_event`, so the Input-singleton touch→mouse emulation is not exercised; each event family was pushed separately).

| Claim | Verdict | Evidence |
|---|---|---|
| `InputEventMouseMotion` | CONFIRMED | `relative: Vector2`, `button_mask: int` present; pushed and routed |
| `MOUSE_BUTTON_RIGHT` | CONFIRMED | `= 2` (`MOUSE_BUTTON_LEFT = 1`) |
| `InputEventKey.echo` | CONFIRMED | `bool` property |
| Project settings names/defaults | CONFIRMED | `input_devices/pointing/emulate_mouse_from_touch = true`, `emulate_touch_from_mouse = false`, `input_devices/pointing/android/enable_long_press_as_right_click = false`, `.../android/enable_pan_and_scale_gestures = false` |
| V2 STOP Control consumes a ScreenTouch press (not only the emulated mouse press) | CONFIRMED (headless, viewport side) | ScreenTouch press on a STOP Button → `_unhandled_input` saw nothing; that finger's later drag (off the button) and release also not seen (touch focus stays with the Button). Mouse press/release on the Button also consumed. Press beside it → seen. Device confirmation with real emulation still P2. |
| `mouse_behavior_recursive` DISABLED panels pass presses | CONFIRMED | press and drag over a `PanelContainer` with `MOUSE_BEHAVIOR_DISABLED` reached `_unhandled_input`; a `MOUSE_FILTER_PASS` Control also passed drag and release |
| NEW FACT: a world drag crossing a STOP Control | NEW (affects the gesture model) | A finger pressed in the world, then `ScreenDrag` over the STOP Button → **not delivered** to `_unhandled_input` (consumed by the Button); the release over the Button **is** delivered. Same for mouse: `MouseMotion` of a world drag over the Button consumed, release delivered. So while a rope drag passes over the Pause button (or any STOP HUD Control) the adapter gets no MOVE events; it must use the release position and not assume continuous MOVEs. |
| V1 OS touch cancel, V3 multi-touch on device, V4 mouse release outside the window, V5 feature tags in APKs | STILL UNVERIFIED | device / desktop interaction (P2) |
| Never `device == 0` | CONFIRMED compliant | guideline line 240 matches the 4.7 change |

Counts: CONFIRMED 7 (+1 new fact) | CONTRADICTED 0 | STILL UNVERIFIED 4 (V1, V3, V4, V5).

Suggested text: Engine APIs row Old `| A Control with mouse filter STOP consumes a ScreenTouch press over it (not only the emulated mouse press) | HIGH | **unverified** (V2; headless scene test + device) |` New `| A Control with mouse filter STOP consumes a ScreenTouch press over it, and that finger's later drags and release | HIGH | verified headless 4.7.2 via Viewport.push_input (engine-check 2026-12-03); device with emulation in P2 |`. Row Old `. `MOUSE_BUTTON_RIGHT`, `InputEventMouseMotion`: pre-cutoff, not in the reference — **unverified**, confirm in the first implementation test` New `; `MOUSE_BUTTON_RIGHT` (= 2), `InputEventMouseMotion`: verified 4.7.2`. Row Old `. `InputEventKey.echo`: **unverified** (pre-cutoff, not in the reference)` New `; `InputEventKey.echo` (bool): verified 4.7.2`. Add to Implementation Guidelines: `A world drag that crosses an interactive (STOP) HUD Control receives no MOVE events while over it (its release still arrives, verified 4.7.2); gestures must commit on the release position and never require continuous MOVEs.`


## Cross-cutting: deprecated/renamed APIs, autoloads, SceneTree.paused

- No API in the six drafts is deprecated or renamed in 4.5–4.7 per `deprecated-apis.md` / `breaking-changes.md`. `Dictionary.duplicate(true)` (ADR-0005) is not covered by the 4.5 `duplicate_deep()` note (that is for nested Resources).
- No draft uses an autoload or `SceneTree.paused`; all forbid both explicitly (ADR-0002 rule 9 + CI check; ADR-0003 rules at lines 338/341).
- Nothing in the drafts contradicts the engine reference. One reference gap worth backfilling into `docs/engine-reference/godot/`: the CSV importer facts (ADR-0008 V1) and the "STOP Control swallows hover drags" fact (ADR-0007).

## Totals
| ADR | CONFIRMED | CONTRADICTED | STILL UNVERIFIED |
|---|---|---|---|
| 0002 | 7 | 0 | 0 |
| 0008 | 12 | 1 (compress is an int option, default 1 = OptimizedTranslation) | 2 |
| 0004 | 6 | 0 | 3 (export) |
| 0005 | 6 | 0 | 1 (release-build error semantics) |
| 0003 | 6 | 0 | 1 (Windows FOCUS_OUT) |
| 0007 | 7 | 0 | 4 (device) |

## Addendum (main session, 2026-12-03)
Project-setting defaults re-probed on 4.7.2 by `probe_export_defaults.gd` (output `out_export_defaults.txt`), first found by the ADR-0011 drafter: `rendering_method.mobile` defaults to `mobile`; `import_etc2_astc` false; `convert_text_resources_to_binary` true.
