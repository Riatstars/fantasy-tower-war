# Engine-specialist check (2) — ADR-0001/0006/0009/0010/0011 (Godot 4.7.2)

Date: 2026-12-03. Checker: godot-specialist (step 5.5 of /architecture-decision). Report only; no repo edits.
Probes: throwaway project under C:\Users\APC\AppData\Local\Temp\claude\s\077890938545\scratchpad\engine-probe2\ run with the installed 4.7.2 editor binary (headless). Signatures from the `--doctool` dump at scratchpad\engine-probe-doc\doc\classes\.
Reused (not redone): scratchpad\engine-check-adrs.md (ADR-0002 V1/V2/V3/V4 etc.) and the reference module pages updated 2026-12-03.

Legend: CONFIRMED (source) | CONTRADICTED (truth + Old/New fix) | STILL UNVERIFIED (why)

## ADR-0001 — Match simulation

Probes: `engine-probe2/p1.gd` → `out_p1.txt`, `p1b.gd` → `out_p1b.txt`; `pcg.py` (Python PCG32 model, matches the P4 golden value `seed 12345 → randi 1321476956` and state `-7751912382566491497`), `inexact.py`.

| Claim | Verdict | Evidence |
|---|---|---|
| `RandomNumberGenerator.randf()` is "Uniform in [0, 1)" (Interfaces, `SeededStream.randf()`; Rival AI GDD `rng()` range [0, 1)) | **CONTRADICTED** | `randf()` can return **exactly 1.0**. Source per P4 U3: `ldexp((float)(rand() | 0x80000001), -32 - CLZ32(r0))`; a second draw ≥ 0xFFFFFF80 rounds to 2^32 in float32, so with a first draw ≥ 2^31 the result is 1.0 (probability 2^-26 per call, about once in 67 M draws). Probe: `pcg.py` built PCG32 state 6792046047914391429 (draws 0xD6790899, 0xFFFFFFFF); on 4.7.2 `rng.state = 6792046047914391429; rng.randf()` → `1.00000000000000000 ==1.0:true`. (It also returns exactly 0.0 when the first draw is 0.) Effect in Rival AI: the upper end of F1's jitter and F3's noise is reachable; harmless numerically, but violates the GDD's stated range and any future `int(r × n)` index would go out of range. Fix below. |
| `randf()` equal on Windows and Android (V1) | STILL UNVERIFIED (device), but avoidable | P4 source reading: one uint32→float32 conversion (IEEE round-to-nearest) plus exact `ldexp` — deterministic on any IEEE target with CLZ32 defined. Still a device test (P2). **Recommended:** build the [0, 1) value from `randi()` instead — `float(rng.randi()) / 4294967296.0` is exact in doubles (int < 2^53 to float is exact; division by 2^32 is exact), lies in [0, 1) strictly, and rests only on `randi()`, which the reference already lists as integer-exact on all platforms. That closes both this row and the row above; V1 becomes a confirmation, not a risk. |
| PCG32, `randi()` integer-exact, `seed` resets the stream | CONFIRMED | `core-platform.md` § RandomNumberGenerator; re-probed: `seed = 12345` → first `randi()` 1321476956 |
| V4 `round()` halves away from zero | CONFIRMED | `round(0.5)=1.0, round(1.5)=2.0, round(2.5)=3.0, round(-0.5)=-1.0, round(-2.5)=-3.0, round(66.5)=67.0`; `round()` returns `float` (`type=float`); `roundi()` same results as `int`; `int(round(2.5)) = 3`. Rival AI F1 example (291.6 → 292) holds. |
| `ceil`, `ceili`, `roundi`, `floori` exist | CONFIRMED | `@GlobalScope.xml` (doc dump) and probe |
| Sub-decision 1 example: "literal `ceil(x × 60)` in floats (1.1 s → `ceil` gives 67)"; "(b) … removes float noise (1.1 s → 66)" | **CONTRADICTED** | In 64-bit floats `1.1 * 60.0 == 66.0` **exactly** (`1.1*60=66.00000000000000000`, `ceil=66`), also when 1.1 comes from `JSON.parse` (`json 1.1*60 ceil=66`). The rounding error of 1.1 (≈ 8.9e-17 × 60 = 5.3e-15) is under half an ulp at 66 (7.1e-15). The hazard is real for other values: of the 6,000 two-decimal durations 0.01–60.00 s whose exact product is a whole step, 32 are inexact in doubles; 15 of them make `ceil` one step too long — e.g. **4.15 s → 249.00000000000003 → ceil 250** (probe on 4.7.2), 8.05 s → 484, 16.10 s → 967 — and 17 make `floor`/`int()` one short (2.05 s → 122.99999999999999 → `int()` 122). `round` is unaffected by these. The guard (option b) is still right; only the example is wrong. Text fix below. |
| `PackedFloat64Array` exists and holds doubles | CONFIRMED | `PackedFloat64Array.xml`; probe: `PackedFloat64Array([0.1])[0] == 0.1` true; `PackedFloat32Array` false |
| `PackedVector2Array` for `pos` / `lane` | CONFIRMED with a precision caveat (NEW FACT) | Official builds are single-precision: `Vector2` components are float32 (`PackedVector2Array([Vector2(0.1,0.1)])[0].x == 0.1` false; 16777217 not held exactly). **Vector2 methods compute in float32:** `Vector2(1,1).length() = 1.41421353816986080` vs `sqrt(2.0) = 1.41421356237309510`; `Vector2(4097,0).dot(self) = 16785408.0` (exact 16785409); `Vector2(4097,1).cross(Vector2(-1,4097)) = 16785408.0` (exact 16785410). Integer keep positions on a 720 × 1,280 table are stored exactly, but Decision 6's "`L = sqrt(dx² + dy²)`" and F6's `cross² ≤ r² × |t − o|²` (cross² reaches ~3e12, far above 2^24) are only exact if computed on scalar `int`/`float` values, **not** with `Vector2.length()`, `distance_to()`, `dot()` or `cross()`. Guideline text below. |
| `process_priority` order, synchronous signal emission (V3; Engine-APIs rows marked **Unverified**) | CONFIRMED | Verified 4.7.2 in the first engine check (ADR-0002 V1, V2), now in `core-platform.md` § Scene tree and signals |
| 4.7 packed-array element write skips the property setter | CONFIRMED (reference) | `current-best-practices.md` lines 48–50 |
| `@abstract` (4.5), typed-return override (4.7) | CONFIRMED (reference) | first engine check, ADR-0002 row |
| `int` 64-bit silent wrap; `Time.get_ticks_usec()`; frame order; `max_physics_steps_per_frame` | CONFIRMED (reference) | `core-platform.md` § Integers, § Timing, § Frame order |
| Integer division `(clock_steps + 3) / 6`, `stall_steps / stall_time_steps` | CONFIRMED, advisory | `int / int` truncates as intended; note `debug/gdscript/warnings/integer_division` = 1 (Warn) by default, so each such line gets an editor warning — use `@warning_ignore("integer_division")` on those lines (or a helper) so warnings stay meaningful. |
| `sqrt()` correctly rounded | CONFIRMED (reasoned) | GDScript `sqrt(float)` is the C `sqrt` on double; IEEE-754 requires correct rounding; `sqrt(2.0)` printed the correctly rounded double. Not a device check. |
| 600-pawn step cost on the reference phone (V2) | STILL UNVERIFIED | device (P2) |
| Autoloads / `SceneTree.paused` | compliant | Rule 1 forbids gameplay autoloads; line 371 mentions `SceneTree.paused` only as the rejected alternative's con. |

Counts: CONFIRMED 12 (incl. 1 new fact) | CONTRADICTED 2 | STILL UNVERIFIED 2 (V1 device — avoidable; V2 device).

Text fixes (Old verbatim and unique in the draft → New):

- C1-1 (randf range). Interfaces — Old: `## Uniform in [0, 1); RandomNumberGenerator.randf().` New: `## Uniform in [0, 1): float(rng.randi()) / 4294967296.0 — exact, one 32-bit draw per call. Engine randf() is not used: it returns exactly 1.0 with probability 2^-26 (verified 4.7.2).`
  Decision 9 — Old: `` `reseed(rival.seed)` at every match build, `randf()` only (never`` New: `` `reseed(rival.seed)` at every match build, `randi()` only, mapped to [0, 1) as `randi() / 2^32` (never `randf()`, which can return exactly 1.0 (verified 4.7.2), nor``
  Consequential (no Old/New given — the user decides): the AD-8 fixed-output test asserts the first 16 `SeededStream.randf()` values (= P4's 16 `randi()` golden values / 2^32), V1 becomes "first 16 `randi()` equal on Windows and Android", and the "integer generator fallback" in Risks / Rollback is already the chosen path. If the user prefers to keep engine `randf()` (AD-8 wording), the minimum fix is instead: Old `## Uniform in [0, 1); RandomNumberGenerator.randf().` New `## RandomNumberGenerator.randf(): uniform in [0, 1] — exactly 1.0 is possible (p = 2^-26, verified 4.7.2); the Rival AI GDD's [0, 1) range must be amended or the value clamped.`
- C1-2 (1.1 × 60). Sub-decision 1 — Old: `(1.1 s → `ceil` gives 67)` New: `(1.1 × 60 is exactly 66.0 in doubles, but e.g. 4.15 s → 249.00000000000003 → `ceil` gives 250, and 2.05 s → 122.99999999999999 → `int()` gives 122; verified 4.7.2)`. Old: `removes float noise (1.1 s → 66)` New: `removes float noise (4.15 s → 249)`. (Table row "C-D5 Seconds → steps conversion (1.1 × 60)" is a label from the match-layer report; optional to change.)
- Confirmations. Old: `| `Node.process_priority` (frame bands, ADR-0002) | LOW | **Unverified** — ADR-0002 V1 |` New: `| `Node.process_priority` (frame bands, ADR-0002) | LOW | Verified 4.7.2 (engine check 2026-12-03; `core-platform.md` § Scene tree and signals) |`. Old: `| Synchronous signal emission (`cut_swiped` handled before `emit` returns) | LOW | **Unverified** — ADR-0002 V2; phase −1 → phase 0 same-step depends on it |` New: `| Synchronous signal emission (`cut_swiped` handled before `emit` returns) | LOW | Verified 4.7.2 (engine check 2026-12-03); phase −1 → phase 0 same-step depends on it |`. Old: `| `round()` (Rival AI F1 only) | — | **Unverified** semantics in the reference (half away from zero per match-layer report C) — V4 |` New: `| `round()` (Rival AI F1 only) | — | Verified 4.7.2: halves away from zero (2.5 → 3, −2.5 → −3), returns `float`; `roundi()` same as `int` |`. Old: `(V4) GDScript `round()` on a positive `float` rounds halves away from zero (used only by Rival AI F1; unverified, see table)` New: `(V4) verified 4.7.2 (engine check 2026-12-03)`.
- Add to Implementation Guidelines (new rule; no Old): `Rule geometry (L, F4, F6) is computed on scalar int/float values read from the arrays, never with Vector2 methods (length, distance_to, dot, cross): official builds are single-precision and those methods round to float32 (Vector2(4097,0).dot(itself) = 16785408, verified 4.7.2).`

## ADR-0006 — Table rendering

Probes: `engine-probe2/p6.gd` run twice — headless (dummy renderer, `out_p6_headless.txt`) and **windowed on the PC with `--rendering-driver opengl3 --rendering-method gl_compatibility`** (Intel Iris Xe, `out_p6_gl.txt`); `engine-probe2/stretch/` (project 720×1280, canvas_items/expand; windowed runs at `--resolution` 450x1000, 1000x600, 360x800); `engine-probe2/p8.gd` → `out_p8_gl.txt` (20 calls of each line type in one CanvasItem, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, GLES3). Note: the dummy renderer does not store MultiMesh data (`buffer` read back `[]`), so the buffer facts come from the GLES3 run only.

| Claim | Verdict | Evidence |
|---|---|---|
| Bulk `buffer` 2D transform row order `[x.x, y.x, 0, origin.x, x.y, y.y, 0, origin.y]` (§ stride, line 197) | CONFIRMED (GLES3 storage, PC) | `set_instance_transform_2d(0, Transform2D(x=(1,2), y=(3,4), origin=(5,6)))` → buffer `[1, 3, 0, 5, 2, 4, 0, 6]`, then colour `0.25, 0.5, 0.75, 1`, then custom `7, -1, 0.5, 0` (16 floats). Reverse: writing `[11..18]` into instance 1 → `get_instance_transform_2d(1)` = x (11, 15), y (12, 16), origin (14, 18). The layout code is in `drivers/gles3` (same on Android GLES3); the on-screen device test (U7) still stands. |
| `QuadMesh` orientation under a 2D (Y-down) transform | **CONTRADICTED** (the draft's default expectation; its Risk was right) | `QuadMesh` default `orientation = 2` (FACE_Z), `size = (1, 1)`, centred: vertices `(0.5,-0.5)/(-0.5,-0.5)/(0.5,0.5)/(-0.5,0.5)` with UVs `(1,1)/(0,1)/(1,0)/(0,0)`. The vertex at y = −0.5 (screen **top** in 2D) has v = 1: a `QuadMesh` in a `MultiMeshInstance2D` draws its texture **upside down**. Also 1 × 1 px unless `size` is set. Use the mitigation as the decision: a 4-vertex `ArrayMesh` with 2D UVs (v = 0 at the top), sized to one atlas cell (or a QuadMesh with `size` = cell and `v` flipped in the shader). |
| `canvas_item` shader on MultiMeshInstance2D using `INSTANCE_CUSTOM`, `VERTEX`, `UV`, `COLOR` in `vertex()` | CONFIRMED (compile, both dummy and GLES3) | Shader writing `cd = INSTANCE_CUSTOM; VERTEX += …; UV.x = mix(…); COLOR *= …` compiled with no error and exposed its uniform `anim_step`; a control shader with an unknown identifier failed with `SHADER ERROR` on both renderers (so compilation really ran). Rendering output not inspected (U7 device test). |
| `Viewport.get_visible_rect()`, `Viewport.size_changed` | CONFIRMED | doc dump `Viewport.xml` (method const, signal); probe printed both |
| `aspect = "expand"` guarantees a visible rect ≥ 720 × 1,280 | CONFIRMED (PC window) | 450×1000 → visible `720 × 1600`; 360×800 → `720 × 1600`; 1000×600 → `2133 × 1280`; position always `(0, 0)`; `size_changed` fired on each resize. NEW FACTS: the visible size is whole px (`2133`, not 2133.33), so the final transform's two scales can differ slightly (`X 0.468823, Y 0.46875`) — ADR-0007's viewport→table transform must use `get_final_transform()` (both axes), not one scale. |
| `CanvasItem.texture_filter = TEXTURE_FILTER_NEAREST` | CONFIRMED | `CanvasItem.TEXTURE_FILTER_NEAREST = 1`; member default 0 = `TEXTURE_FILTER_PARENT_NODE` (children inherit the table root's Nearest) |
| `rendering_method.mobile` engine default "unverified" | CONFIRMED = `"mobile"` | `modules/rendering.md` § Renderer and import defaults (probed 4.7.2, `out_export_defaults.txt`); the draft's rule to set it explicitly is correct |
| U8: which line calls become polygon draws | ANSWERED (NEW FACT, GLES3 on PC) | Draw calls for 20 calls in one CanvasItem: `draw_line` thin **1**, `draw_line` width 4 **1**, `draw_line` width 4 antialiased **1**; `draw_multiline` width 4 **1**; `draw_rect` filled **1** — all batch. **One draw per call:** `draw_polyline` (thin 20, width 4 → 20), `draw_multiline` thin (20), `draw_rect` unfilled width 2 (20). Consequence: a sagged rope via `draw_polyline` costs one draw call per rope (30–45 calls); the same sag as `draw_multiline` segments (width > 0) or per-segment `draw_line` batches into one. A **thin** (`width` −1) `draw_multiline` dash pattern does NOT batch — keep dashes at width > 0. Batching logic is renderer-side (drivers/gles3), not platform-specific, but P2 should still read the monitor on the phone. |
| U9: what `antialiased` renders after the 4.7 feather removal | PARTLY ANSWERED | `draw_line(…, 4.0, true)` still batches (1 draw) but emits 18 primitives per line vs 2 without — antialiasing still adds geometry on 4.7.2. Visual result not inspected (feel item). |
| `CanvasItem._draw`, `draw_*` signatures, `Sprite2D` rect batching, `CanvasLayer`, stretch/orientation keys, `get_display_safe_area`, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `Engine.max_fps` | CONFIRMED (reference) | P4 U8–U11, U15, U16; `core-platform.md` § Display / Timing |
| MultiMesh 1,000-instance colour+custom render on device; Android safe-area units; active renderer on Android | STILL UNVERIFIED | device (P2/P3) |
| `TIME` not used; no autoloads; no `SceneTree.paused` | compliant | guidelines 206, 213; pause comes from `ScreenFlow.is_paused()` |

Counts: CONFIRMED 9 (incl. 2 new facts) | CONTRADICTED 1 | STILL UNVERIFIED 3 (device) + U9 visual.

Text fixes (Old verbatim and unique → New):

- C6-1 (QuadMesh). Engine APIs row — Old: `**unverified** — orientation of a `QuadMesh` under a 2D transform (Y-down) not in the reference; P2 renders a known asymmetric frame` New: `verified 4.7.2: the default QuadMesh (FACE_Z, 1 × 1, centred) has v = 1 at the screen-top vertex in 2D, so it draws textures upside down; use a 4-vertex ArrayMesh with 2D UVs sized to one atlas cell`. Risks — Old: `- **QuadMesh orientation in 2D** (unverified).` New: `- **QuadMesh orientation in 2D** (verified 4.7.2: flipped vertically — the ArrayMesh below is the decision, not a fallback).`
- Row order — Old: `U7 (layout from source; **transform row order not probed** — confirm in P2)` New: `U7; transform row order verified 4.7.2 on GLES3 (PC): [x.x, y.x, 0, origin.x, x.y, y.y, 0, origin.y] — on-screen device test still P2`. Old: `(row order to confirm in P2, U7)` New: `(row order verified 4.7.2, GLES3 storage)`. Old: `- **MultiMesh buffer row order wrong** (U7 not probed).` New: `- **MultiMesh buffer row order wrong** (verified on PC GLES3; a device-driver difference is unlikely since the packing is engine code).`. Old: `the bulk `buffer` transform row order (U7: from docs convention, not probed); ` New: `` (empty — remove).
- Shader row — Old: `U7 (`INSTANCE_CUSTOM` on Compatibility verified from source); the rest pre-cutoff, **unverified in the reference**` New: `U7; a canvas_item vertex() using INSTANCE_CUSTOM, VERTEX, UV and COLOR compiles on 4.7.2 (GLES3 and dummy, engine check 2026-12-03)`.
- Filter row — Old: `**unverified in the reference** (stable since 4.0)` New: `verified 4.7.2: TEXTURE_FILTER_NEAREST = 1; default PARENT_NODE (0), so children inherit`.
- `.mobile` row — Old: `its engine default is **unverified**` New: `its engine default is `"mobile"` (Vulkan) — verified 4.7.2, `modules/rendering.md``.
- Viewport row — Old: `**unverified in the reference**; P2 logs the visible rect on a 720 × 1,600 phone` New: `verified 4.7.2 (PC window): under canvas_items/expand the visible rect is at (0, 0) and ≥ 720 × 1,280 (450×1000 → 720×1600; 1000×600 → 2133×1280); size_changed fires on resize. The size is whole px, so the two axis scales can differ slightly — use get_final_transform(). P2 logs it on the phone`.
- C6-U8 (line calls). Verification Required — Old: `which line calls become polygon draws (U8 not checked); ` New: `` (empty — answered on PC GLES3, see Decision §5). Decision §5 — Old: `Rope bodies use `draw_line`/`draw_polyline` (sag)` New: `Rope bodies use `draw_line` or `draw_multiline` segments at width > 0 (verified 4.7.2 GLES3: these batch into one draw; `draw_polyline`, a thin `draw_multiline` and an unfilled `draw_rect` cost one draw call each)`. Guideline (line 209) — Old: `no polygon draw calls (`draw_circle`, `draw_colored_polygon`, …) inside a loop over pawns or ropes.` New: `no polygon draw calls (`draw_polyline`, thin `draw_multiline`, unfilled `draw_rect`, `draw_circle`, `draw_colored_polygon`, …) inside a loop over pawns or ropes; dashes are drawn at width > 0.`

## ADR-0010 — Army-layer contracts

Probe: `engine-probe2/mig.gd` (`class_name MigStep` with `static func step(profile: Dictionary, ctx: String, data: Array) -> Dictionary`) + `p10.gd` → `out_p10.txt` (headless; plain `-s` run — gdUnit4 is not installed in the probe, so "under gdUnit4" is not literally exercised; gdUnit4 runs the same VM).

| Claim | Verdict | Evidence |
|---|---|---|
| `Callable.bind()` on a static func, used as a migration step | CONFIRMED | Both `MigStep.step.bind([1, 2])` and `Callable(MigStep, "step").bind([3])` are valid; `c.call(profile, ctx)` runs the static func with the bound data **appended after** the call arguments (`{"a":1,"ctx":"CTX","data":[1,2]}`), which matches `migrate_v4_v5(profile, ctx, data)`; storable in `Array[Callable]`; `get_bound_arguments()` → `[[1, 2]]`. |
| `floori()`, `roundi()`, `is_finite()` exist | CONFIRMED | `@GlobalScope.xml`; probe: `floori(2.9)=2`, `floori(-0.5)=-1`, `roundi(12.3*10)=123`; `is_finite(1e300)=true`, `INF`/`NAN` false |
| `roundi(best_time × 10)` for whole-tenths times (sub-decision 9) | CONFIRMED | e.g. `12.3 * 10.0 = 123.0` exactly; `roundi` absorbs any ±1-ulp noise either way, which a float `<=` would not |
| NEW FACT: `floori()` / `int()` of an out-of-range or non-finite float | **hazard for the normalisers** | On Windows x86-64 4.7.2: `floori(1e300)`, `floori(INF)`, `floori(NAN)`, `int(1e19)` all return **−9223372036854775808** (INT64_MIN). The C++ cast is undefined behaviour; on ARM64 the hardware conversion saturates instead (1e300 → INT64_MAX, NaN → 0 — reasoned from AArch64 `FCVTZS`, not probed), so the same save normalises differently on PC and phone. `JSON.new().parse("[1e400]")` → `[inf]` with `OK` (`NaN`/`Infinity` literals are rejected, error 43), so a corrupted or hand-edited save CAN deliver `inf` and 1e300 to the reader. Ordering "negative → 0; fraction → floori" does not catch it (1e300 passes the negative test, then floori makes it negative). Fix: the whole-number reader rejects non-finite values (`is_finite`) and clamps to ≤ 2^53 **before** `floori`. Text below. |
| `@abstract` (4.5), variadic `func(...args)` spies (4.5), typed signals, callable `connect` | CONFIRMED (reference + first engine check) | `breaking-changes.md`; rest-param lambda verified in the first check (ADR-0002 row) |
| JSON numbers are `float` (Verification 1) | CONFIRMED (reference) | `core-platform.md` § JSON |
| Autoloads / `SceneTree.paused` | compliant | AD-2 line 60: no autoloads; no `paused` use |

Counts: CONFIRMED 6 | CONTRADICTED 0 | STILL UNVERIFIED 0 (+1 new fact that needs a text change; ARM64 saturation reasoned, not probed).

Text fixes (Old verbatim and unique → New):

- Old: `(2) `Callable.bind()` on a static function, used as a registered migration step, runs headless under gdUnit4 (pre-cutoff 4.0 API, not in the reference; LOW)` New: `(2) Callable.bind() on a static function: verified headless on 4.7.2 (engine check 2026-12-03) — bound data is appended after the call's (profile, ctx) arguments`.
- Old: `| `Callable.bind()` on a static func | LOW (4.0) | unverified in the reference; confirmed by the first migration unit test |` New: `| `Callable.bind()` on a static func (`Owner.migrate_vX_vY.bind(data)`) | LOW (4.0) | verified 4.7.2: bound args are appended after the call args |`.
- Old: `| `floori()`, `roundi()`, `is_finite()` | LOW (4.0) | unverified in the reference; standard global scope |` New: `| `floori()`, `roundi()`, `is_finite()` | LOW (4.0) | verified 4.7.2. `floori`/`int()` of INF, NaN or a value beyond int64 returns INT64_MIN on Windows (platform-dependent: undefined in C++) — the reader checks `is_finite` and clamps before converting |`.
- C10-1 (reader order). Old: `Each total: non-number → 0; negative → 0; fraction → `floori` (Edge Cases).` New: `Each total: non-number or non-finite (`is_finite`; JSON 1e400 parses to inf) → 0; negative → 0; above 2^53 → 2^53; fraction → `floori` (Edge Cases).`
- Guideline 5 — add after `Every block number must go through the owner's whole-number reader.` (no Old needed if appended): `The reader tests is_finite() and clamps to [0, 2^53] before floori(): floori(INF) and floori(1e300) are INT64_MIN on Windows and differ on ARM64 (verified 4.7.2 on Windows).` (The same reader rule applies to ADR-0004/0005 loaders — `cards` levels and any other block number.)

## ADR-0009 — Performance budgets

Probe: `engine-probe2/p9.gd` → `out_p9.txt` (headless, editor binary); `Performance.xml`, `OS.xml` from the doc dump; draw-call monitor behaviour also exercised in ADR-0006's `p8.gd` (GLES3, PC).

| Claim | Verdict | Evidence |
|---|---|---|
| `Performance.get_monitor(Performance.Monitor) -> float` and the eight constants used | CONFIRMED | doc dump: `get_monitor(monitor: int enum Performance.Monitor) -> float`; `TIME_PROCESS 1, MEMORY_STATIC 4, OBJECT_COUNT 7, OBJECT_NODE_COUNT 9, RENDER_TOTAL_OBJECTS_IN_FRAME 11, RENDER_TOTAL_DRAW_CALLS_IN_FRAME 13, RENDER_VIDEO_MEM_USED 14, PIPELINE_COMPILATIONS_CANVAS 34` — identical to `core-platform.md` § Timing and monitors. Returns `float` (probe). |
| `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` reads canvas draws on Compatibility | CONFIRMED (PC GLES3) | `p8.gd` read 0/1/20 for known canvas content; the value read in `_process` is the previous rendered frame's — read it one frame after the content changes |
| VSync default 1, `Engine.max_fps` 0 | CONFIRMED | probe: `vsync_mode=1 max_fps=0` (engine defaults, project does not set them) |
| `OS.is_debug_build()`, `OS.has_feature(tag)` (editor) | CONFIRMED (editor run) | `OS.has_feature(tag_name: String) -> bool`; editor run: `perf_probe=false` (a custom tag from an export preset is NOT active in an editor run), `template=false, release=false, debug=true, editor=true`, `is_debug_build=true`. Consequence for the harness: its "must be release + perf_probe" assertion fails in editor runs by design; tests of the harness itself need an injectable feature check. |
| `MEMORY_STATIC` non-zero in a release export (V3) | STILL UNVERIFIED (export/device) — expect **zero** | Editor binary: `MEMORY_STATIC = 25033163.0`. From pre-cutoff source recollection (not checked on 4.7.2 source): `Memory` updates its usage counter only under `DEBUG_ENABLED`, so release templates likely report 0 (same counter as `OS.get_static_memory_usage()`). Plan the 512 MB budget's release-build reading on an external source (`adb shell dumpsys meminfo <package>` PSS) and keep `MEMORY_STATIC` as debug-only; P2 confirms. |
| Release-template monitors/timers non-zero (V1), raw-data retrieval and `print()` to logcat (V2), custom feature tags in an export (V4) | STILL UNVERIFIED | export/device (no templates installed). |
| `Time.get_ticks_usec()`, `Engine.get_frames_per_second()`, frame order / delta clamp, `FileAccess` to `user://` | CONFIRMED (reference) | `core-platform.md` § Timing, § Frame order, § Files and saves |
| Deprecated: `Time` preferred over `OS` ticks | compliant | uses `Time` |
| Autoloads / `SceneTree.paused` | compliant | none used |

Counts: CONFIRMED 6 | CONTRADICTED 0 | STILL UNVERIFIED 2 (V3 — expected 0 in release; V1/V2/V4 export/device).

Suggested text (non-blocking; Old verbatim and unique):
- Old: `| `OS.is_debug_build()`, `OS.has_feature(tag)` | Harness asserts it runs in a release-template build with the `perf_probe` tag | MEDIUM | Editor run only: `modules/core-platform.md` § Feature tags; exports **unverified** (V4) |` New: `| `OS.is_debug_build()`, `OS.has_feature(tag)` | Harness asserts it runs in a release-template build with the `perf_probe` tag | MEDIUM | Editor run verified 4.7.2: a preset's custom tag is not active in the editor (`has_feature("perf_probe")` false); exports unverified (V4). The assertion takes an injectable feature check so harness tests run in the editor |`
- Old: `(V3) whether `MEMORY_STATIC` is non-zero in a release export (U15: NOT CHECKED)` New: `(V3) whether `MEMORY_STATIC` is non-zero in a release export (U15: NOT CHECKED; expected 0 — the counter is likely debug-only; the memory budget's release reading comes from `dumpsys meminfo`)`

## ADR-0011 — Mobile export

Evidence: `godot --help` on the installed 4.7.2 console binary → `engine-probe2/out_help.txt`; `p9.gd` → `out_p9.txt`; reference `modules/rendering.md` / `core-platform.md` (defaults probed 2026-12-03, `verification/2026-12-03-adr-check/out_export_defaults.txt`). Probing stopped here at the coordinator's request; the export-only rows were not attempted (no export templates installed).

| Claim | Verdict | Evidence |
|---|---|---|
| CLI `--export-debug <preset> <path>`, `--export-release <preset> <path>` | CONFIRMED | 4.7.2 `--help`: both listed (editor-only flag "E"); "The preset name should match one defined in export_presets.cfg". Also present: `--export-pack`, `--export-patch`, `--patches`, `--install-android-build-template`, `--import`. |
| `Godot_v4.7.2-stable_win64_console.exe` used in `commands.build` | CONFIRMED | file exists next to the GUI exe in `C:/Users/APC/AppData/Local/Programs/Godot/` |
| `--export-*` implies `--import`; exit code on a failed export | STILL UNVERIFIED | the help lines describing this were not read; needs a real export (A1) |
| `rendering_method.mobile` default `"mobile"`; `import_etc2_astc` default false; `convert_text_resources_to_binary` default true; `quit_on_go_back` default true | CONFIRMED (reference, probed 4.7.2) | `modules/rendering.md` § Renderer and import defaults; `core-platform.md` § Lifecycle |
| `application/config/version` key, default `""` | CONFIRMED | probe: `version=` (empty) |
| `OS.get_name()` | CONFIRMED | `OS.get_name() -> String` (doc dump); editor run returns `Windows` |
| `OS.is_debug_build()`, `OS.has_feature()` (editor) | CONFIRMED (editor) | see ADR-0009 row; APK values STILL UNVERIFIED (A6) |
| Export refuses with ETC2/ASTC off; `.tres` loads by path after binary conversion; `versionName` from `application/config/version`; min/target SDK; secrets in `.godot/export_credentials.cfg`; `GODOT_ANDROID_KEYSTORE_*` env vars; include/exclude glob semantics (`*` crossing `/`); `export_presets.cfg` key names | STILL UNVERIFIED | export-only (no templates). Recollection, not evidence: the exporter's wildcard match lets `*` cross `/`, so `assets/data/*.json` would also take subfolders — A7 settles it. The ADR has the user create the preset in the dialog, so no key names are hand-written; nothing to contradict. |
| Autoloads / `SceneTree.paused` | compliant | none used |

Counts: CONFIRMED 6 | CONTRADICTED 0 | STILL UNVERIFIED 3 groups (CLI import/exit code; feature tags in APK; the export-only list).

Suggested text (non-blocking; Old verbatim and unique):
- Old: `` `--export-release`: **unverified** (same tutorial page; confirm A1)`` New: `` `--export-release`: listed by `--help` on 4.7.2 (engine check 2026-12-03)``
- Old: `| `OS.get_name()` | LOW | **unverified** (4.x API; only logged) |` New: `| `OS.get_name()` | LOW | verified 4.7.2: `-> String` (`Windows` in the editor) |`

## Cross-cutting

- Deprecated/renamed APIs: none of the five drafts uses an API listed in `deprecated-apis.md` or renamed in `breaking-changes.md`; ADR-0009 already uses `Time` (not `OS` ticks). No draft contradicts the engine reference.
- Autoloads / `SceneTree.paused`: none of the five uses either (ADR-0001 mentions `SceneTree.paused` only as a rejected alternative's con).
- Worth backfilling into `docs/engine-reference/godot/` (facts found here): `randf()` can return exactly 1.0; Vector2 methods compute in float32; `floori`/`int()` of INF/NaN/out-of-range is INT64_MIN on Windows and `JSON` parses `1e400` to `inf`; MultiMesh 2D buffer row order; `QuadMesh` is flipped in 2D; which `draw_*` calls batch vs one draw per call (U8); `expand` visible-rect behaviour; a preset's custom feature tag is not active in editor runs.
- Probe files are in `C:\Users\APC\AppData\Local\Temp\claude\s\077890938545\scratchpad\engine-probe2\` (`p1.gd`, `p1b.gd`, `pcg.py`, `inexact.py`, `p6.gd`, `p8.gd`, `stretch\`, `mig.gd`, `p10.gd`, `p9.gd`, `out_*.txt`).

## Totals

| ADR | CONFIRMED | CONTRADICTED | STILL UNVERIFIED |
|---|---|---|---|
| 0001 | 12 | 2 (randf can return 1.0; 1.1 × 60 is exact) | 2 (device) |
| 0006 | 9 | 1 (QuadMesh flipped in 2D) | 3 (device) + U9 visual |
| 0010 | 6 | 0 (+1 new fact needing text: floori of inf/huge → INT64_MIN) | 0 |
| 0009 | 6 | 0 | 2 (MEMORY_STATIC in release, expected 0; export/device) |
| 0011 | 6 | 0 | 3 groups (export-only) |
