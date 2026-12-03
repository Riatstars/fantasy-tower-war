# ADR-0006: Table Rendering and Pawn Drawing (2D, Compatibility), Portrait 720 × 1,280 Stretch, No Interpolation

## Status
Proposed

**Acceptance condition:** this ADR moves to Accepted only after the P2 600-pawn phone spike, run on a device of the minimum-phone reference class (architecture.md § "Minimum phone (reference class, decided 2026-12-03)"), has either confirmed the `MultiMeshInstance2D` pawn path or selected the single `_draw()` fallback against the pass/fail criteria in § Validation Criteria. Desktop numbers are not evidence.

## Date
2026-12-03

## Last Verified
2026-12-03 (against `docs/engine-reference/godot/` incl. `modules/rendering.md` § Compatibility 2D and `verification/2026-12-03-p4/report.md` U7–U11, U15, U16; Godot 4.7.2 installed)

## Decision Makers
User (AD-6 and AD-1, decided 2026-12-02); technical-director (this record); sub-decisions 1–6 decided 2026-12-03 by the user (§ Decisions taken).

## Summary
The Level HUD must draw up to 600 pawns, 30+ ropes and 15 keeps at 60 fps on a Helio G85-class phone under Godot 4.7's Compatibility renderer, in a portrait 720 × 1,280 logical table, without interpolation. Pawns are drawn by one `PawnLayer` backed by a single `MultiMeshInstance2D` (per-instance transform, colour and custom data; a small canvas shader for bob, facing and frame), with a single custom `_draw()` as the fallback chosen by the P2 spike; ropes are one `_draw()` layer, keeps are nodes, the project stretches `canvas_items`/`expand` from a 720 × 1,280 base, and every view draws the latest completed step from the single per-frame `SimEvents` drain of ADR-0002.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | Rendering (2D, Compatibility) and UI (stretch, safe area) |
| **Layer** | Presentation (Level HUD: `TableView`, `HudScreenLayer`; architecture.md § System Layer Map). The project-settings part is applied by a Foundation setup story but owned here. |
| **Knowledge Risk** | HIGH (4.7 is post-cutoff; architecture.md rates Rendering 2D Compatibility MEDIUM for this game) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`; `modules/rendering.md` (4.7 line change; § Compatibility 2D); `modules/core-platform.md` (§ Display, § Frame order); `breaking-changes.md` (4.6→4.7: `CanvasItem` line feather, new-project stretch defaults); `deprecated-apis.md`; `current-best-practices.md`; `verification/2026-12-03-p4/report.md` U7, U8, U9, U10, U11, U15, U16 and `verification/2026-12-03-p4/project.godot` |
| **Post-Cutoff APIs Used** | 4.7 featherless `CanvasItem` lines (verified); 4.7 new-project stretch template (verified; this project sets the keys explicitly); `@abstract` (4.5, verified) for the `PawnLayer` contract; MultiMesh 2D on Compatibility with FP16 colour/custom data (verified from source, U7) |
| **Verification Required** | In P2 on the reference phone: MultiMesh colour/custom-data rendering of 1,000 instances (U7 device test); draw calls per layer via `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` (emulator-observed 2026-12-04 with 600 instances: `ArrayMesh` quad upright, FP16 colour/custom data reach the canvas shader, whole table 4 draw calls; `verification/2026-12-04-p2-rehearsal/`; phone repeat in P2); what `antialiased` renders after the feather removal (U9 not checked); Android safe-area units (U10; emulator with an emulated notch 2026-12-04: screen px, top cutout inset only; real-phone repeat); the active renderer on Android is Compatibility (see Risks; emulator 2026-12-04: `gl_compatibility`/`opengl3`) |

### Engine APIs used

| API / setting | Version risk | Verified where |
|---|---|---|
| `MultiMeshInstance2D.multimesh`, `.texture`; `MultiMesh.transform_format = TRANSFORM_2D`, `use_colors`, `use_custom_data`, `instance_count`, `visible_instance_count`, `buffer`/`set_buffer()`; set formats before `instance_count` | HIGH (post-cutoff behaviour on Compatibility) | `verification/2026-12-03-p4/report.md` U7; `modules/rendering.md` § Compatibility 2D |
| Bulk buffer layout: 16 floats per instance (8 transform + 4 colour + 4 custom); `set_buffer` errors unless size = `instance_count` × stride; colour and custom stored as FP16 | HIGH | U7; transform row order verified 4.7.2 on GLES3 (PC): [x.x, y.x, 0, origin.x, x.y, y.y, 0, origin.y] — on-screen device test still P2 |
| `set_instance_transform_2d()`, `set_instance_color()`, `set_instance_custom_data()` (spike comparison path only) | MEDIUM | U7 |
| `MultiMesh.mesh` with a 2D quad (`QuadMesh` or a 4-vertex `ArrayMesh`) | MEDIUM | verified 4.7.2: the default QuadMesh (FACE_Z, 1 × 1, centred) has v = 1 at the screen-top vertex in 2D, so it draws textures upside down; use a 4-vertex ArrayMesh with 2D UVs sized to one atlas cell |
| `canvas_item` shader on the MultiMeshInstance2D: `INSTANCE_CUSTOM` (Compatibility renames to `instance_custom`, unpacked from half floats), `VERTEX`, `UV`, `COLOR` in `vertex()` | MEDIUM | U7; a canvas_item vertex() using INSTANCE_CUSTOM, VERTEX, UV and COLOR compiles on 4.7.2 (GLES3 and dummy, engine check 2026-12-03) |
| `CanvasItem._draw()`, `queue_redraw()`, `draw_texture_rect_region(texture, rect, src_rect, modulate, transpose, clip_uv)`, `draw_line`, `draw_polyline`, `draw_multiline`, `draw_rect`, `draw_set_transform` | LOW (signatures) / MEDIUM (batching) | U9 (signatures, 4.7.2); U8 (rects batch by texture/material/state, every polygon command is its own draw; **which line calls are polygons not checked**) |
| 4.7: `CanvasItem` lines have no antialias feather | HIGH (post-cutoff) | `breaking-changes.md` 4.6→4.7; `modules/rendering.md` 4.7; `antialiased` effect **not checked** (U9) |
| `Sprite2D` per keep from one atlas texture | LOW | U8 (TYPE_RECT batching while texture matches, across CanvasItems) |
| `CanvasItem.texture_filter = TEXTURE_FILTER_NEAREST` on the table root (pixel art) | LOW (pre-cutoff) | verified 4.7.2: TEXTURE_FILTER_NEAREST = 1; default PARENT_NODE (0), so children inherit |
| `CanvasLayer` (screen layer above the table, below `OverlayHost`) | LOW | architecture.md § Module Ownership (ADR-0003 orders the hosts) |
| `display/window/size/viewport_width`/`_height`, `display/window/stretch/mode`, `/aspect`, `/scale`, `/scale_mode`, `display/window/handheld/orientation` | HIGH (4.7 template change) | U11; `modules/core-platform.md` § Display; `breaking-changes.md` 4.6→4.7 |
| `rendering/renderer/rendering_method` = `gl_compatibility` and its `.mobile` override | MEDIUM | `project.godot` sets both (2026-12-04, commit fe65f08); the `.mobile` key appears in `verification/2026-12-03-p4/project.godot:8`; its engine default is `"mobile" |
| `Viewport.get_visible_rect()`, `Viewport.size_changed` (table placement under `expand`) | LOW (pre-cutoff) | verified 4.7.2 (PC window): under canvas_items/expand the visible rect is at (0, 0) and ≥ 720 × 1,280 (450×1000 → 720×1600; 1000×600 → 2133×1280); size_changed fires on resize. The size is whole px, so the two axis scales can differ slightly — use get_final_transform(). P2 logs it on the phone |
| `DisplayServer.get_display_safe_area() -> Rect2i` (screen pixels; convert through the viewport's final transform) | MEDIUM | U10 (iOS verified; Android emulator without cutout 2026-12-04: (0, 0, 720, 1600) = `screen_get_size()`, screen px at scale 1; with an emulated 84 px notch (Redmi 12C-shaped AVD, 720 × 1,650) 2026-12-04: (0, 84, 720, 1566), the cutout inset in screen px, bottom gesture area not excluded — `verification/2026-12-04-p2-rehearsal/out_cutout_redmi12c.txt`; a real notched phone repeats it in P2) |
| `Performance.get_monitor(RENDER_TOTAL_DRAW_CALLS_IN_FRAME)`, `Time.get_ticks_usec()` | LOW | U15 (draw-call monitor populated for Compatibility canvas) |
| `Engine.max_fps` / `application/run/max_fps` | LOW | U16 |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (`MatchView`/`PawnView` content, the SimEvent kinds and payloads incl. Troop Marching's Fallen state and fall step in `PawnView`, a frozen-at-decision clock step for animation; must be Accepted first); ADR-0002 (`LevelView` as the single per-frame drain, `SimEventBatch`, `setup(services, payload) -> bool`, `Services.hud_config`, `HudScreenLayer.present(view, batch, rendered_dt)`); ADR-0003 (Screen Flow's pause flag `is_paused()`, `OverlayHost` above the screen layer); ADR-0004 (`HudConfig` in `ui/hud.tres` and its load checks, incl. `keep_flash_gap` ≥ 21); ADR-0008 (strings for the screen layer); ADR-0011 (P3 Android export, needed before the P2 spike can run) |
| **Enables** | ADR-0007 (the viewport → table transform its `InputAdapter.setup(..., to_table)` takes); ADR-0009 (a defined draw-side unit of work to budget and measure) |
| **Blocks** | The Level HUD epic (TableView, PawnLayer, RopeLayer, keep sprites, plaques, input feedback, HudScreenLayer); the project-settings setup story (stretch, orientation, renderer keys); any story whose evidence is a phone screenshot of the Level screen |
| **Ordering Note** | Writable now; Accepted only after P3 (export) and P2 (spike) — the spike exercises this ADR, ADR-0001's sim and ADR-0009's budgets together but records draw-side and sim-side times separately so a sim overrun does not decide the drawing path. |

## Context

### Problem Statement
The match is a pure 1/60 s simulation (ADR-0001) that publishes packed state; the Level HUD must turn it into a table a player reads in one glance (Pillar 2) on a phone in portrait. The worst case is the Troop Marching backstop: 600 pawns in flight on 30 ropes with 15 keeps, plaques, effects and the screen layer, at 60 fps on a Helio G85 / Mali-G52 MC2 phone using OpenGL ES 3 (Compatibility). The renderer batches rects by texture and state, but every polygon command is its own draw call (U8), and per-node work from GDScript scales badly at 600 objects. The decision is needed now because it fixes the Level HUD's structure, the project's stretch settings (which ADR-0007's coordinate transform depends on) and what the P2 spike measures.

### Constraints
- Godot 4.7.2, Compatibility renderer, GDScript only (GDExtension only if a spike fails and a later ADR says so).
- Main thread only (architecture.md § Data Flow); no autoloads (AD-2); views get services through `setup(services, payload) -> bool` (ADR-0002), `HudConfig` included (`services.hud_config`).
- Views never run inside a step and never mutate sim state; they draw the latest completed step, no interpolation (AD-1).
- Every size, width and time is data (`HudConfig`, `ui/hud.tres`; Level HUD rule 15; ADR-0004).
- Pixel art: one art pixel = 2 logical px (art bible §3), no sub-pixel sprite positions (Level HUD Visual/Audio).
- Targets (P1, ratified by ADR-0009): frame 16.6 ms; ≤ 300 draw calls; ≤ 512 MB.

### Requirements
- Draw up to 600 live pawns plus fading fallen pawns, 30+ ropes (art bible allows up to 45), 15 keeps with plaques and slot dots, effects, input feedback and the screen layer at 60 fps on the reference phone (TR-hud-002, TR-marching-008 draw side).
- Table layer in table pixels; screen layer in the safe area (TR-hud-001).
- Flash cap counted in steps (TR-hud-003); strip and Armed-ghost timers in unpaused rendered time (TR-hud-004).
- Supply ADR-0007 with the viewport → table transform.

## Decision

**AD-6, decided by the user 2026-12-02, recorded here:** pawns are drawn by one `PawnLayer` using `MultiMeshInstance2D` (per-instance transform, colour and custom data; a small canvas shader for bob, facing and frame); the fallback is a single custom `_draw()`; the P2 600-pawn phone spike settles which ships. Ropes are one `_draw()` layer; keeps are nodes; rope widths are set for 4.7's featherless lines. **AD-1 (draw side):** views draw the latest completed step; no render interpolation.

**1. Project settings (written explicitly in `project.godot`; never left to engine or template defaults — U11).** `display/window/size/viewport_width` 720, `viewport_height` 1280; `display/window/stretch/mode` `"canvas_items"`; `display/window/stretch/aspect` `"expand"`; `display/window/stretch/scale` 1.0, `scale_mode` `"fractional"`; `display/window/handheld/orientation` 1 (Portrait); `rendering/renderer/rendering_method` `"gl_compatibility"` **and** `rendering/renderer/rendering_method.mobile` `"gl_compatibility"` (both set in `project.godot` 2026-12-04, commit fe65f08); table root `texture_filter` Nearest. `application/run/max_fps` 60 on mobile (decided 2026-12-03, user; sub-decision 4).

**2. Table placement.** Under `expand` the visible viewport is at least 720 × 1,280 logical px, so the table is drawn at scale 1 and placed by one pure helper, `TablePlacement`: origin = round(((w − 720) / 2, (h − 1,280) / 2)) of the visible rect — letterboxed on tall phones, pillarboxed on wide displays, the surround filled Deep Wood (UX spec). `TableView` re-places on `size_changed`. The same helper gives ADR-0007's adapter its viewport → table `Transform2D` (a pure translation), so Input and drawing can never disagree. The screen layer (`HudScreenLayer`, a `CanvasLayer` of Controls) anchors to the safe area, converted from screen pixels to viewport units through the viewport's final transform (U10); wide displays anchor the Pause corner to the table's right edge (Level HUD edge case).

**3. Scene structure and draw order** (bottom to top; fixed layers, no per-object depth sort — sub-decisions 1 and 2, decided 2026-12-03):

| # | Node | Kind | Draws |
|---|---|---|---|
| 1 | `Terrain` | `Sprite2D` / textures | Level ground and decor |
| 2 | `RopeLayer` | one `Node2D` with `_draw()` | Every rope: body, owner pattern (beads / chevrons as atlas rects), pins, Extending growth, send pulse, Fading sag |
| 3 | `PawnLayer` | `MultiMeshInstance2D` (or the `_draw()` fallback) | Live pawns and fading fallen pawns, one draw call |
| 4 | `KeepSprites` | 15 `Sprite2D` from one keep atlas | Keeps by level, owner marks and race; plaque-edge flash and capture burst as modulate/child sprites from the same atlas |
| 5 | `PlaqueLayer` | one `_draw()` | All plaque tags, then all slot dots, then all numbers and "+N" (grouped by texture so they batch) |
| 6 | `EffectsLayer` | one `_draw()` | Clash puff and sparks, arrival flash, capture burst (rule 7, flash cap) |
| 7 | `FloatTextLayer` | one `_draw()` | Level-rise text, capture words |
| 8 | `InputFeedbackLayer` | one `_draw()` | Preview rope, target ring, refusal cross, swipe trail, Armed ghost |
| — | `HudScreenLayer` | `CanvasLayer` + Controls | Title, strength bar, Pause button, message strip |

Fixed layers ropes → pawns → keeps, never a per-object depth sort (decided 2026-12-03, user; sub-decision 1): ropes cannot pass through a keep (Rope Links F6), so pawns overlap keeps only where they leave or enter one, where "behind the keep" reads as entering it. Slot dots are drawn in `PlaqueLayer` with the plaques, above pawns (decided 2026-12-03, user; sub-decision 2) — not in the rope layer as AD-6's text says. Level HUD rule 7 now reads "drawn above ropes and below keeps (fixed layers, ADR-0006)", and the Troop Marching depth wording matches (both applied 2026-12-03); the `design/ux/level-hud.md` draw-order line gets the same one-line edit from the main session.

**4. Pawns.** `PawnLayer` allocates once per match: capacity = `pawns_in_flight_max` (600, Marching tuning) + `fading_pawns_max` (HudConfig; 120, sub-decision 6). Each frame it fills one reused `PackedFloat32Array` of capacity × 16 floats and calls `set_buffer()` once, then sets `visible_instance_count` to live + fading (decided 2026-12-03, user; sub-decision 3; per-instance setters are the spike's comparison path). Per instance: **transform** = translation to the pawn's table position rounded to whole logical px, scale = the kind's `size` factor; **colour** = white with alpha for the fallen-pawn fade (FP16 is ample); **custom** (FP16, small integers exact to 2,048 — U7): `r` = figure row in the pawn atlas (kind × owner × veteran; human_t1 row for a kind with no figure, logged once per kind), `g` = facing (−1 / +1), `b` = bob phase (0–1, from the pawn's `seq`), `a` = reserved 0. The canvas shader picks the frame column from `anim_step` and the phase, flips UV inside the cell for facing, and offsets the quad by a bob of whole art pixels (2 logical px). `anim_step` is a uniform set each frame from the match's clock step (ADR-0001), **not** `TIME`: the board freezes while paused, in Ending and under overlays (Level HUD rule 13, States table). The reduced-motion flag (accessibility, committed) sets bob amplitude 0. Pawns are written in `PawnView` order with no per-frame sort (pawn-on-pawn overlap stays within a lane). Fallen pawns are the pawns `PawnView` reports in Troop Marching's Fallen state, each with its fall step (Troop Marching States table and AC-M35: `pawns()` keeps a pawn that lost a clash until `pawn_fade_time` has passed; `pawn_lost` — hops, backstop, no_rope — draws no fade). ADR-0001 must expose that state and step in `PawnView` (ADR-0001 Decision 10). Alpha = 1 − (S − fall_step) / `pawn_fade_steps` (round(`pawn_fade_time` × 60) = 54); drawn until S + 54 and not after (AC13); at most `fading_pawns_max` are written, newest first (sub-decision 6).

**Fallback:** the same `PawnLayer` contract implemented by one `Node2D` whose `_draw()` issues one `draw_texture_rect_region` per instance from the same atlas (rects batch while the texture matches — U8), with frame, facing (mirrored atlas cells or a flipped source rect) and bob computed on the CPU by the same `PawnLook` code the tests use. Exactly one implementation is instanced per Level; the choice is a `HudConfig` value until P2 settles it, then fixed in this ADR.

**5. Ropes, keeps, plaques.** `RopeLayer` redraws (`queue_redraw()`) only on frames where the sim advanced or a rope animation is running. Rope bodies use `draw_line` or `draw_multiline` segments at width > 0 (verified 4.7.2 GLES3: these batch into one draw; `draw_polyline`, a thin `draw_multiline` and an unfilled `draw_rect` cost one draw call each) at widths from `HudConfig`, in whole logical px, even, never relying on `antialiased` (U9 not checked): `rope_width_px` 4 (two art pixels) for Active/Extending and the same for Fading, with the preview at the same width (decided 2026-12-03, user; sub-decision 5; art sign-off on the P2 screenshot). The rival's dashed line is one `draw_multiline` per rope, never one call per dash; if P2 shows line calls becoming polygon draws beyond the rope layer's share, ropes switch to tiled textured quads from one rope texture (Risks). Keeps are `Sprite2D` nodes sharing one atlas; plaques and slot dots are drawn by `PlaqueLayer` in texture-grouped passes (all tags, all dots, then all text) so 15 plaques cost a handful of batches, not 30+.

**6. Frame flow and events (consistent with ADR-0002).** `LevelView` (Level scene root, process band 100) drains `MatchSim.drain_events()` **once** per rendered frame after the frame's steps and passes the same `SimEventBatch`, in order, to `TableView.present(view, batch)` then `HudScreenLayer.present(view, batch, rendered_dt)`. No view calls `drain_events()`. Events carry their step number, so a frame that ran two steps shows both steps' events, and the flash cap (`keep_flash_gap` = 21 steps, per keep, a pure `FlashGate` in `TableView`) compares step numbers, never frames. `rendered_dt` is the frame's `delta` while `ScreenFlow.is_paused()` is false and 0 while paused; the strip timer and the Armed-ghost delay count it, so they run in Armed (no steps) and stop under Pause. Views hold only visual state (pop and float timers, flash gate, strip queue). No interpolation: positions are those of the latest completed step; a frame with no new step draws the same picture.

### Architecture Diagram

```
Engine frame (ADR-0002 bands)
  AppRoot (-100)  PointerInput.frame_update()
  MatchRunner (0) MatchSim.step() x n   (latest completed step = what is drawn)
  LevelView (100) batch := sim.drain_events()            <- the only drain
        ├─ TableView.present(view, batch)
        │    ├─ RopeLayer      _draw()       <- view.ropes, rope events
        │    ├─ PawnLayer      MultiMesh     <- view.pawns (PawnView: live + Fallen), anim_step
        │    ├─ KeepSprites    Sprite2D x15  <- view.keeps, FlashGate(step numbers)
        │    ├─ PlaqueLayer    _draw()       <- troops, max_ropes, rope counts, beat events
        │    ├─ EffectsLayer / FloatTextLayer _draw()
        │    └─ InputFeedbackLayer _draw()   <- PointerInput.drag_feedback(), swipe_trail(), RopeLinks.tie_legal
        └─ HudScreenLayer.present(view, batch, rendered_dt)  (CanvasLayer, safe area)
  Render: Compatibility (GLES3) canvas batching; pawns = 1 draw call

TablePlacement(visible_rect) ──► TableView.position
                             └─► InputAdapter to_table() (ADR-0007)
```

### Key Interfaces

```gdscript
## Pure placement of the 720 x 1,280 table in the visible viewport (stretch canvas_items / expand).
class_name TablePlacement extends RefCounted
const TABLE_SIZE := Vector2(720, 1280)
## Table origin in viewport units, whole logical px; centred (letterbox / pillarbox).
static func table_origin(visible_size: Vector2) -> Vector2
## Viewport -> table transform (a translation at scale 1). ADR-0007's InputAdapter receives
## a Callable returning this for the current visible rect.
static func viewport_to_table(visible_size: Vector2) -> Transform2D

## Level scene root (ADR-0002). The only caller of MatchSim.drain_events().
class_name LevelView extends Node2D
## ADR-0002 view rule (Decision 7). Called by ScreenHost after MatchSession built the match
## (ADR-0003 on_cover_shown); calls TableView.setup and HudScreenLayer.setup with the same
## arguments and returns false if either does (load-failure path).
func setup(services: Services, payload: Dictionary) -> bool
## Per frame (process band 100): one drain, then TableView, then HudScreenLayer.
func _process(delta: float) -> void

## Table layer. Read-only: never mutates sim state.
class_name TableView extends Node2D
## HudConfig is read from services.hud_config (ADR-0002 Services), not passed separately.
func setup(services: Services, payload: Dictionary) -> bool
## Draws the latest completed step; consumes this frame's events in order.
func present(view: MatchView, batch: SimEventBatch) -> void

## Screen layer (CanvasLayer of Controls), anchored to the safe area.
class_name HudScreenLayer extends CanvasLayer
## HudConfig is read from services.hud_config (ADR-0002 Services), not passed separately.
func setup(services: Services, payload: Dictionary) -> bool
## rendered_dt: frame delta while not paused, else 0 (strip timer, Armed ghost; TR-hud-004).
func present(view: MatchView, batch: SimEventBatch, rendered_dt: float) -> void

## Pawn drawing contract; exactly one implementation per Level (MultiMesh or _draw fallback).
@abstract class_name PawnLayer extends Node2D
## Allocates once per match; capacity = pawns_in_flight_max + fading_pawns_max.
@abstract func configure(capacity: int, look: PawnLook, atlas: Texture2D) -> void
## Writes live pawns then fading pawns; anim_step = MatchSim.anim_step() (ADR-0001: last completed step, frozen at the deciding step), also the `step` passed to fade_alpha.
@abstract func present(pawns: PawnView, anim_step: int) -> void   # live pawns, then Fallen (≤ fading_pawns_max, newest first)
## Instances drawn on the last present(); for tests and the spike overlay.
@abstract func drawn_count() -> int

## Pure per-pawn look, shared by both PawnLayer paths, the shader's inputs and unit tests (AC13, AC23).
class_name PawnLook extends RefCounted
func _init(config: HudConfig, figures: PawnFigureTable, log: Log) -> void
## Atlas row for (kind, owner, veteran); human_t1 row and one log line per unknown kind.
func figure_row(kind: int, owner: int, veteran: bool) -> int
## Animation frame column; the shader evaluates the same formula.
func frame(anim_step: int, phase: float) -> int
## Bob offset in logical px, a multiple of 2 (one art pixel); 0 when reduced motion is on.
func bob_px(anim_step: int, phase: float) -> int
## Fallen-pawn alpha: 1 − (step − fall_step) / fade_steps, clamped to [0, 1]; 0 from fall_step + fade_steps (AC13).
## fade_steps = MatchTuning.pawn_fade_steps (ADR-0001).
func fade_alpha(step: int, fall_step: int, fade_steps: int) -> float

## Flash cap V8 (TR-hud-003): one flash start per keep per keep_flash_gap steps.
class_name FlashGate extends RefCounted
func _init(keep_count: int, gap_steps: int) -> void
## True if a flash (or capture burst) may start on this keep at this step; records the start.
func try_start(keep: int, step: int) -> bool
```

`MultiMesh` buffer stride (constant in `MultiMeshPawnLayer`): 16 floats = transform `[x.x, y.x, 0, origin.x, x.y, y.y, 0, origin.y]` (row order verified 4.7.2, GLES3 storage) + colour RGBA + custom RGBA.

### Implementation Guidelines
- Views must draw the latest completed step only and must never interpolate, extrapolate or read wall-clock time for positions.
- Only `LevelView` may call `MatchSim.drain_events()`, exactly once per rendered frame; `TableView` then `HudScreenLayer` receive the same batch in that order.
- Views must never write to sim state, `MatchView` arrays or any service other than raising `pause_pressed`.
- Pawns must be drawn by exactly one `PawnLayer` (one draw call); never one node per pawn.
- `MultiMesh` formats (`transform_format`, `use_colors`, `use_custom_data`) must be set before `instance_count`; `instance_count` is set once per match, never per frame; per-frame size changes go through `visible_instance_count`.
- Custom data must carry only small integers (< 2,048) or normalised values (FP16, U7); never ids, `seq` or positions.
- Pawn animation must be driven by the `anim_step` uniform from the match clock, never the shader's `TIME`.
- Sprite positions must be rounded to whole logical px; ropes and previews may use fractional end points.
- Line widths must come from `HudConfig`, in whole even logical px; code must not depend on `antialiased` for appearance.
- A dashed rope must be one `draw_multiline` (or one textured quad), never one call per dash; no polygon draw calls (`draw_polyline`, thin `draw_multiline`, unfilled `draw_rect`, `draw_circle`, `draw_colored_polygon`, …) inside a loop over pawns or ropes; dashes are drawn at width > 0.
- Draws that share a texture must be grouped: plaque tags, then dots, then text; keeps from one atlas; pawns from one atlas.
- `project.godot` must set every key in Decision §1 explicitly, including `rendering_method.mobile`.
- Every pixel size, width, time and capacity named here (`rope_width_px`, `fading_pawns_max`, `pawn_fade_time`, `keep_flash_gap`, bob amplitude, frame period) must live in `HudConfig` or the owning GDD's tuning file.
- No autoloads; views receive services in `setup(services, payload) -> bool` (ADR-0002 Decision 7) and read `HudConfig` from `services.hud_config`; no view takes the config as a separate parameter.
- `_draw()` layers must call `queue_redraw()` only when their inputs changed or an animation they own is running.

## Alternatives Considered

### Alternative 1: One node per pawn (`Sprite2D` / `AnimatedSprite2D`)
- **Description**: A pooled node per live pawn, positioned from `PawnView` each frame.
- **Pros**: Simplest code; per-pawn depth sort via `y_sort_enabled`; editor-inspectable.
- **Cons**: Up to 600 node property updates per frame from GDScript, plus node bookkeeping; batching depends on tree order.
- **Rejection Reason**: Rejected by the user in AD-6 (600 node updates per frame from GDScript on a Helio G85-class phone).

### Alternative 2: `_draw()` as the primary pawn path
- **Description**: One custom `_draw()` issuing 600 atlas rects per frame.
- **Pros**: No shader, no MultiMesh buffer layout risk; rects batch into roughly one draw (U8).
- **Cons**: 600 GDScript draw calls and CPU-side animation every frame; command buffer rebuilt each frame.
- **Rejection Reason**: Not rejected — kept as the fallback; MultiMesh is preferred because it is one draw call independent of Compatibility batching rules and moves animation to the GPU. P2 decides.

### Alternative 3: Render interpolation between steps
- **Description**: Draw positions blended between the last two steps by the accumulator remainder.
- **Pros**: Smoother motion on displays above 60 Hz or under frame jitter.
- **Cons**: Doubles view state, shows a board the sim never had, costs CPU per pawn.
- **Rejection Reason**: Rejected by the user in AD-1: views draw the latest completed step (Pillar 2: a board that never lies).

## Consequences

### Positive
- Pawn draw cost is one draw call at any count; the GPU does bob, facing and frames.
- One placement helper serves drawing and input, so taps and pixels share one coordinate space.
- Step-numbered events make the flash cap and fades deterministic and unit-testable without a renderer.
- The `PawnLayer` contract lets the spike swap implementations without touching `TableView`.

### Negative
- No per-object depth sort between keeps, ropes and pawns (fixed layer order instead).
- A shader and a buffer layout to maintain, with an FP16 precision limit on per-instance data.
- Without interpolation, motion can stutter when a frame runs 0 or 2 steps (frame jitter, >60 Hz displays).
- Two pawn implementations exist until P2 removes one.

## Risks
- **Android runs the Mobile (Vulkan) renderer, not Compatibility.** Until 2026-12-04 `project.godot` set only `renderer/rendering_method`; the `.mobile` override is now set (commit fe65f08; the P4 probe project also sets it). Mitigation: set `rendering_method.mobile = "gl_compatibility"` explicitly; P2 confirms the active renderer from the startup log (emulator 2026-12-04: `gl_compatibility`/`opengl3`; phone repeat in P2).
- **MultiMesh buffer row order wrong** (verified on PC GLES3; a device-driver difference is unlikely since the packing is engine code). Mitigation: P2 renders known transforms and compares with a screenshot; the per-instance setters are the fallback fill.
- **QuadMesh orientation in 2D** (verified 4.7.2: flipped vertically — the ArrayMesh below is the decision, not a fallback). Mitigation: a 4-vertex `ArrayMesh` built in code with 2D UVs if the quad renders flipped; that ArrayMesh (v = 0 at the top) draws upright on Android GLES3 (emulator 2026-12-04, `verification/2026-12-04-p2-rehearsal/screen_debug_20s.png`).
- **Rope lines become polygon draws** (U8: not checked which line calls are polygons); 30–45 ropes with dashes could exceed the draw budget. Mitigation: one `draw_multiline` per dashed rope; P2 measures the rope layer's draw calls; fallback to tiled textured quads from one rope texture.
- **Featherless lines look thin or aliased** (4.7). Mitigation: widths in `HudConfig`, P2 screenshot on the phone, art sign-off.
- **GDScript buffer fill too slow** (600 × 16 floats per frame). Mitigation: measured in P2 against the per-instance setters; fill only live+fading slots; GDExtension only through a later ADR.
- **Safe-area units on Android** (U10). Mitigation: P2 logs them; UAT-1 accepts notch overlap (Level HUD OQ3).
- **Stutter without interpolation** on 90/120 Hz phones. Mitigation: `max_fps` 60 (sub-decision 4); accepted by AD-1.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| level-hud.md | **TR-hud-001** — rule 1 (read-only every frame), rule 2 (table layer in table pixels, screen layer in the safe area); edge cases "display aspect not 9:16", "notch"; AC14 | Views get state through `present()` and never write it; `TablePlacement` places the 720 × 1,280 table at scale 1 under `canvas_items`/`expand`; `HudScreenLayer` anchors to the converted safe area |
| level-hud.md | **TR-hud-002** — rule 7 (pawns each frame, kind figure, size, veteran mark, fade), edge case "pawn count is high" (every pawn drawn, budget measured in the phone test), OQ5; AC13, AC23 | One `PawnLayer` (MultiMesh, one draw call) with `_draw()` fallback, capacity 600 + fading; `PawnLook` gives figure row, frame, bob; P2 pass/fail criteria below |
| level-hud.md | **TR-hud-003** — rule 7 flash cap V8 (`keep_flash_gap` 21 steps; capture burst counts as a flash); AC31 | `FlashGate` per keep compares SimEvent step numbers from the single drain; a two-step frame applies both steps in order |
| level-hud.md | **TR-hud-004** — States and Transitions (strip timer in unpaused rendered time), rule 12, rule 13 (Armed ghost after `armed_ghost_delay`); AC4, AC22, AC28 | `HudScreenLayer.present(..., rendered_dt)` with `rendered_dt` = 0 while Screen Flow is paused; the ghost is drawn by `InputFeedbackLayer` from that timer |
| troop-marching-clashes.md | **TR-marching-008 (draw side)** — AC-M43: phases 3–5 ≤ 0.5 ms with 600 pawns on 30 ropes on the target phone, plus the HUD's own draw cost (level-hud.md edge case) | The spike measures draw-side time and draw calls separately from sim phases; pawn draw is O(1) draw calls and one buffer upload |
| level-hud.md | Visual/Audio "no sub-pixel positions for sprites"; art bible §3 (1 art px = 2 logical px) | Positions rounded to whole logical px; bob in 2 px steps; Nearest filter |
| design/ux/level-hud.md | Draw order (line 171); aspect variants (lines 249–250) | Fixed layer order in Decision §3 (sub-decisions 1 and 2; Level HUD rule 7 updated to match); centred letterbox / pillarbox |

## Performance Implications
- **CPU**: One `PackedFloat32Array` fill (≤ 720 × 16 floats) and one `set_buffer()` per frame for pawns; `_draw()` layers rebuild only when inputs change. Draw-side budget is ADR-0009 **B6**: `TableView` + `HudScreenLayer` ≤ 3.0 ms, p99 per frame, worst of 3 runs, on the reference phone (decided 2026-12-03, ADR-0009 sub-decisions 1 and 4). The pawn buffer fill is timed as its own section inside B6 — recorded for diagnosis, not a separate gate.
- **GPU / draw calls**: Pawns 1; keeps a few (one atlas); plaques a few batches; ropes measured. Whole frame ≤ 300 (ADR-0009 B7); a table-layer share of ≤ 80 is a working guide for review, not a budget.
- **Memory**: MultiMesh buffer 720 × 16 × 4 B ≈ 46 KB (GPU side FP16 for colour/custom); atlases small (pixel art). No per-frame allocation.
- **Load Time**: Shader compile once per match build (warm-up excluded from spike frame stats; Shader Baker optional later).
- **Network**: None.

## Migration Plan
No code exists. Decision §1's project keys were set in `project.godot` on 2026-12-04 (commit fe65f08; before that it held only `renderer/rendering_method`, so landscape 1152 × 648 with stretch disabled was in effect — core-platform.md § Display). The spike builds both `PawnLayer` implementations; after P2 the losing one is deleted and this ADR is updated to name the survivor before acceptance.

## Validation Criteria

### P2 600-pawn phone spike — pass/fail criteria for this ADR
**Setup.** ADR-0009's P2 protocol, which owns the device class, build, scenarios and statistics: a device meeting the minimum-phone reference class, no faster than it; the `perf` release-template export (ADR-0011), Compatibility renderer confirmed in the startup log; scenarios S1 (gv-05, 11 keeps; both owners, rival ropes dashed, clashes every step, so it carries the fallen-pawn fades — the peak fallen count drawn is recorded) and S2 (15-keep fixture, 30 player ropes, 600 pawns, as ADR-0009 defines it), each with all kinds and at least 10% veterans; plaques, slot dots, effects at the flash cap, screen layer visible. Warm-up, 60 s windows, 3 runs, worst run gates (ADR-0009 § Build and run rules). Presentation sections timed by ADR-0009's `FrameSectionRecorder` (B6); draw calls with `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` (U15).

**Pass (all required), MultiMesh path first:**
1. **Frame time** — ADR-0009 B1 as defined there (≤ 1% of frames with an interval > 25.0 ms, none > 100 ms after warm-up, worst of 3 runs).
2. **Draw calls** — ADR-0009 B7 (max over the window ≤ 300 for the whole frame); disabling `PawnLayer` lowers the count by ≤ 1.
3. **Draw-side CPU** — ADR-0009 B6 (`TableView` + `HudScreenLayer` ≤ 3.0 ms, p99 per frame, worst of 3 runs); the pawn fill is reported inside it, not gated. Recorded separately from the sim step so a sim overrun (TR-marching-008, ADR-0001/0009) does not decide the draw path.
4. **Correctness**: 1,000-instance colour + custom-data test renders correctly (U7 device test); known transforms land where expected (buffer row order); retained phone screenshot in `production/qa/evidence/` shows facing, bob, veteran mark, fallen fade and both rope patterns at the chosen widths.
5. **Not pass/fail here**: the 10-minute sustained run is ADR-0009's (B1–B3 gated on its final window).

**Decision rule.** MultiMesh passes 1–4 → Accepted with MultiMesh. MultiMesh fails 1–3 and the `_draw()` fallback passes 1–4 under the same setup → Accepted with the fallback (Decision §4 rewritten). Both fail → stays Proposed; the result goes to the user with options (draw-side GDExtension, a visual pawn cap or aggregation via a Level HUD design change, lower budgets in ADR-0009).

### Automated (gdUnit4, no renderer)
- `TablePlacement`: 720 × 1,280 → origin (0, 0); 720 × 1,600 → (0, 160); 900 × 1,280 → (90, 0); `viewport_to_table` round-trips.
- `FlashGate`: AC31 sequences (0, 6, 12, 21, 30, 42 → starts at 0, 21, 42; capture cases).
- `PawnLook.fade_alpha`: AC13 (fades until S + 54, not drawn after); a `pawn_lost` pawn is never Fallen and draws no fade.
- `PawnLook`: AC23 rows, unknown-kind fallback with one log line; bob in 2 px steps; reduced motion → 0.
- `HudScreenLayer` view model: AC4, AC22, AC28 timers with `rendered_dt` 0 while paused.
- A two-step frame delivers both steps' events in step order through one drain (with ADR-0002's test).

## Decisions taken (2026-12-03, user)
1. **Depth between keeps, ropes and pawns** — (a) fixed layers ropes → pawns → keeps (D1).
2. **Where slot dots are drawn** — (a) in `PlaqueLayer`, above pawns (D1).
3. **Pawn buffer fill** — (a) one reused `PackedFloat32Array` and `set_buffer()` per frame; (b) measured in P2 as the comparison.
4. **Frame cap on mobile** — (a) `application/run/max_fps` 60.
5. **Rope widths** — (a) `rope_width_px` 4 for all rope states and the preview, in `HudConfig`; art sign-off on the P2 screenshot.
6. **Fading-pawn capacity** — `fading_pawns_max` 120 in `HudConfig`; overflow drops the oldest fade.

## Gaps found in architecture.md, the GDDs and the project (reported, not changed here)
- **G1** `docs/architecture/architecture.md:700` (AD-6) puts slot dots in the rope `_draw()` layer and pawns in one MultiMesh; `design/ux/level-hud.md:171` orders "keeps, ropes and pawns (depth-sorted); plaques and slot runes" and `design/gdd/level-hud.md:30` (rule 7) says pawns are "depth-sorted with the keeps". A single MultiMesh and a single rope layer cannot be depth-sorted against keep nodes. **Resolved 2026-12-03** by sub-decisions 1–2 (fixed layers, dots in `PlaqueLayer`); Level HUD rule 7 and the Troop Marching wording are updated; `architecture.md:700` (AD-6 slot-dot wording) and `design/ux/level-hud.md:171` still need the matching edit.
- **G2** `project.godot:16-18` sets only `renderer/rendering_method`; no display, stretch, orientation or `.mobile` renderer keys (the P4 probe project sets `.mobile` at `verification/2026-12-03-p4/project.godot:8`). Effective until then: landscape, 1152 × 648, stretch disabled. **Fixed 2026-12-04** (commit fe65f08): every Decision §1 project key is set, incl. the `.mobile` renderer override and `application/run/max_fps.mobile` 60.
- **G3** `architecture.md:31` still lists MultiMesh 2D and Compatibility batching as NOT SOURCEABLE; P4 verified both (`modules/rendering.md:74`).
- **G4** `architecture.md:315` has `TableView`/`HudScreenLayer` each drain SimEvents; superseded by ADR-0002's single drain (its G9).
- **G5** `architecture.md:537` `PawnView` (pos, owner, kind, size, veteran, facing) has no animation clock or fallen-pawn data; ADR-0001 must expose a clock step frozen at the deciding step and, in `PawnView`, Troop Marching's Fallen state with each pawn's fall step (AC-M35; ADR-0001 Decision 10).
- **G6** `design/art/art-bible.md:78` says §8 confirms 1 art px = 2 logical px, but §8 (`art-bible.md:226-231`) is "[To be designed]"; no GDD or UX spec gives a rope line width (new `HudConfig` key, sub-decision 5).
- **G7** TR-hud-002 says 30+ ropes; `art-bible.md:58` allows up to 45 ropes on screen. The spike uses 30 (P2); 45 is a recorded stress case.

## Related
- ADR-0001 (match simulation; `MatchView`, `PawnView`, SimEvent kinds, Fallen pawns in `PawnView`, clock step) — depends on.
- ADR-0002 (composition; `LevelView` single drain; `SimEventBatch`) — depends on, consistent with its sub-decision 1.
- ADR-0003 (screen flow; pause flag; overlay host order), ADR-0004 (`HudConfig`), ADR-0007 (viewport → table transform consumer), ADR-0008 (strings), ADR-0009 (budgets), ADR-0011 (export for P2).
- `design/gdd/level-hud.md`, `design/ux/level-hud.md`, `design/gdd/troop-marching-clashes.md` (AC-M43), `design/art/art-bible.md` §2–3.
- `docs/architecture/architecture.md` § Architecture Decisions AD-1, AD-6; § Open Questions P2, U7–U11.
