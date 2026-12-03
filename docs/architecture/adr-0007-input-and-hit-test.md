# ADR-0007: Input pipeline and the hit-test provider interface

## Status

Proposed

> **Who may move this to `Accepted`: the user, or `technical-director` on the
> user's explicit confirmation. No other agent, and no skill on its own.**
> Not before: (a) the open sub-decisions at the end are confirmed (done 2026-12-03,
> § Decisions taken), (b) ADR-0001 agrees with the assumptions in § ADR Dependencies
> (its draft confirms A1–A5, § Sibling ADRs; both are Accepted together), and (c) the
> device checks V1–V3 (§ Validation Criteria) have run in the P2 phone spike
> (`architecture.md` § Unverified Godot 4.7 API claims: an ADR that relies on an
> unverified claim is not Accepted until it is checked).

## Date

2026-12-03

## Last Verified

2026-12-03 (against Godot 4.7.2 engine reference incl. `verification/2026-12-03-p4/`, `architecture.md` v1, Touch & Mouse Input GDD as Approved)

## Decision Makers

User (AD-7, 2026-12-02; rope tap band exception, 2026-12-03; Input/Rope Links provider ownership, Touch & Mouse Input rule 8, 2026-11-22); technical-director (drafting); sub-decisions 1–2 decided 2026-12-03 by the user. TD-ADR skipped — lean mode. Engine specialist validation (skill step 5.5): not run by this drafting agent — see the note under § Decisions taken.

## Summary

Touch & Mouse Input must turn engine pointer and key events into the game's gestures on phones (touch) and desktop (mouse, keyboard) without ever naming Rope Links, and Godot 4.7 differs per platform in how it cancels a touch and emulates the mouse. Decided: a thin `InputAdapter` node maps engine events from `_unhandled_input` (after UI controls) into table-coordinate `PointerEvent`/key records for a pure, engine-free `PointerInput` that runs the one-pointer gesture state machine in a frame group and a phase −1 step group (AD-7), and queries an Input-defined `@abstract HitTestProvider` (keeps, cuttable ropes, `blocking_keep`) that Rope Links implements; hit radii, including the user-accepted 80 px rope tap band, are Input's tuning data, not part of the provider contract.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | Input |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.6 dual focus, 4.7 device ids are post-cutoff; touch cancel and emulation behaviour verified only from source and headless probes) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`; `modules/input.md`; `modules/core-platform.md`; `breaking-changes.md`; `deprecated-apis.md`; `current-best-practices.md`; `verification/2026-12-03-p4/report.md` (U6, U13, U17, U18) and `out_batch.txt` (`--U6`) |
| **Post-Cutoff APIs Used** | `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD` semantics (4.7; used only as "never test `device == 0`"); `@abstract` (4.5); typed-return overrides need explicit `return` (4.7); 4.6 separate touch/mouse vs keyboard focus (Menus, AC30); `Control.mouse_behavior_recursive` (4.5, U17) |
| **Verification Required** | V1 OS touch cancel on Android (shade) and iOS (Notification Center) aborts the gesture; V2 a finger press on a STOP Control (Pause button) never reaches `_unhandled_input` as a world press with `emulate_mouse_from_touch` on; V3 multi-touch: a second finger is ignored and the active finger's drags keep arriving (Android drops a MOVE whose pointer count differs); V4 desktop mouse release outside the window still arrives (GDD edge case); V5 feature tag used to pick the pointer family in debug and release APKs (P4 U13 device test; emulator 2026-12-04: `mobile` true in both APKs — phone repeat in P2) |

### Engine APIs used

| API / setting | Version risk | Verified where |
|---|---|---|
| `Node._unhandled_input(event)`; GUI receives events before `_unhandled_input` | LOW | `modules/input.md` (example); delivery order `_input` → GUI → `_shortcut_input` → `_unhandled_input`: `verification/2026-12-03-p4/report.md` U18 |
| Input flushed at frame start, before physics and `_process` (so phase −1 sees this frame's input) | MEDIUM | `report.md` U18; `modules/core-platform.md` § Frame order |
| `InputEventScreenTouch.index`, `.position`, `.pressed`, `.canceled` | HIGH | `report.md` U6, `out_batch.txt` `--U6`; `modules/input.md` § Touch |
| `InputEventScreenDrag.index`, `.position` | HIGH | `report.md` U6 |
| Android `ACTION_CANCEL` → one ScreenTouch per finger, `pressed=false, canceled=true`, last position | HIGH | `report.md` U6 (source only; device test V1 in P2) |
| iOS `touchesCancelled` → ScreenTouch `pressed=false, canceled=false, position=(-1,-1)` (**CONTRADICTS** the earlier claim) | HIGH | `report.md` U6, `modules/core-platform.md` § Common Mistakes (source only; device test V1 in P2) |
| `input_devices/pointing/emulate_mouse_from_touch` (default `true`), `emulate_touch_from_mouse` (default `false`), `android/enable_long_press_as_right_click` (default `false`), `android/enable_pan_and_scale_gestures` (default `false`) | HIGH | `report.md` U6 (headless ProjectSettings probe) |
| `Input.use_accumulated_input` (default `true`, merges consecutive same-index ScreenDrag); `input_devices/buffering/agile_event_flushing` (default `false`) | MEDIUM | `report.md` U18 |
| `InputEventMouseButton.button_index`, `.pressed`, `.position`; `MOUSE_BUTTON_LEFT` | LOW | `modules/input.md` (example). `MOUSE_BUTTON_RIGHT`, `InputEventMouseMotion`: pre-cutoff, not in the reference — **unverified**, confirm in the first implementation test |
| `InputEventKey.keycode`, `.pressed` | LOW | `modules/input.md` (example). `InputEventKey.echo`: **unverified** (pre-cutoff, not in the reference) |
| Never `device == 0`; identify by type | HIGH (4.7) | `modules/input.md` 4.7; `breaking-changes.md`; `deprecated-apis.md` |
| `@abstract` class/method; typed override needs explicit `return` | HIGH (4.5/4.7) | `current-best-practices.md`; `breaking-changes.md` |
| `Control.mouse_behavior_recursive` (`MOUSE_BEHAVIOR_DISABLED`) for non-interactive HUD panels | HIGH (4.5) | `report.md` U17 |
| `OS.has_feature(tag)` | MEDIUM | `report.md` U13 (editor run; exported APKs observed on the emulator 2026-12-04: `has_feature("mobile")` true in the debug and the release APK, `verification/2026-12-04-p2-rehearsal/`; phone repeat in P2, V5) |
| A Control with mouse filter STOP consumes a ScreenTouch press over it (not only the emulated mouse press) | HIGH | **unverified** (V2; headless scene test + device) |
| Mouse capture while a button is held outside the window (Windows) | MEDIUM | **unverified** (V4; GDD OQ8 item) |
| How the viewport → table transform is obtained (stretch `canvas_items`/`expand`, table placement) | HIGH | **unverified**; owned by ADR-0006 (U11 partly verified: engine defaults must be overridden explicitly) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (per-step order; drafted, confirms A1–A5 below), ADR-0002 (composition root, injection, typed signals), ADR-0006 (portrait 720 × 1,280 stretch and where the table sits, which fixes the viewport → table transform), ADR-0004 (Input tuning file and the I1–I4 load checks) |
| **Enables** | ADR-0009 (Input's step budget, TR-input-008, has a defined unit of work to measure); Rope Links' provider implementation under ADR-0001; Level HUD preview/trail drawing under ADR-0006 |
| **Blocks** | Touch & Mouse Input epic (all stories); Rope Links story "hit-test provider" (TR-rope-004); Level HUD stories reading drag feedback, swipe trail, `pointer_active`, `hint_shown`; Screen Flow's input-lock story (consumer of `lock()`/`unlock()`) |
| **Ordering Note** | ADR-0001 shares TR-input-003, TR-input-005 and TR-rope-004 and records AD-7. This ADR assumes of ADR-0001: **(A1)** `MatchSim.step()` calls `PointerInput.step()` as phase −1, before phase 0, on every step and on no other occasion (AD-7); **(A2)** `cut_swiped` events emitted during phase −1 of step S reach `MatchSim.queue_player()` synchronously and are applied in S's phase 0, after any commands already queued, in emission order (AD-7); **(A3)** no step runs while Armed, paused or Ending, and the frame group still runs (Input rule 16); **(A4)** one `_process` caller runs `PointerInput.frame_update()` before `MatchRunner` advances the clock in the same frame, so a `tie_released`/`cut_tapped` of frame F is applied in phase 0 of F's first step (data flow §1; the order is a single explicit call sequence, not node-tree order — ADR-0001/0002 own where); **(A5)** `MatchSession` passes `RopeLinks` to `set_hit_test_provider()` when a match is built and passes `null` on `discard()`. If ADR-0001 is written differently, this ADR is revised before either is Accepted |

## Context

### Problem Statement

Every gesture in the match (tie, cut by tap, cut by swipe) and the desktop/keyboard fallback goes through Input, and Godot 4.7 behaves differently per platform: iOS cancels a touch as an ordinary release at (-1, -1) with `canceled` false while Android sets `canceled` true (P4 U6, contradicting the architecture's earlier claim); a finger also produces emulated mouse events by default; multi-touch delivers every finger. Touch & Mouse Input OQ8 (engine behaviour) and OQ10 (who owns the hit-test interface) were deferred to this ADR, and it is a critical (★) Foundation ADR that must exist before the first story.

### Current State

No code; the GDD is Approved and `architecture.md` fixes the module split (`InputAdapter` with engine calls, pure `PointerInput`, Input-defined `HitTestProvider` implemented by `RopeLinks`) and the API Boundaries signatures. TR ids are provisional (`tr-registry.yaml` is empty until `/architecture-review`).

### Constraints

- Engine-free core: `PointerInput` must be unit-testable headless with synthetic events and a fake provider (Architecture Principle 5; coding standards DI).
- Direction rule: Input calls no system by name; it defines the provider type and emits typed signals (Input rule 8 and § Interactions; AD-2).
- AD-7 (decided 2026-12-02): Input's per-step work is phase −1; its `cut_swiped` joins phase 0's queue on the same step.
- No autoloads (AD-2); every gameplay value from data (coding standards).
- Device behaviour can only be confirmed in the P2 phone spike; until then the reference's source-level facts are the basis.

### Requirements

- One active pointer; logical 720 × 1,280 table coordinates (TR-input-001).
- Gesture state machine and touch vs mouse button rules (TR-input-002), frame and step groups (TR-input-003).
- `lock()`/`unlock()` with the held-pointer rule (TR-input-004); provider injected (TR-input-005); keyboard fallback (TR-input-006); UI controls before world hit tests (TR-input-007).
- Input's per-step cost ≤ 0.1 ms target (TR-input-008, budget owned by ADR-0009).

## Decision

**Two classes plus one interface.** `InputAdapter` (a `Node`, the only Input code that touches engine input APIs) receives events in `_unhandled_input`, so any press a UI Control consumes never becomes a world gesture (rule 3, rule 11), converts positions into table logical coordinates, normalises platform differences, and calls `PointerInput.push_event()` / `push_key()`. `PointerInput` (`RefCounted`, pure) owns the States table of the GDD, F1–F6, the drag feedback, `pointer_active`, the swipe trail and the cursor-hint flag (once per app launch: `PointerInput` lives for the whole app). `HitTestProvider` is declared in Input's module (`src/foundation/input/`) and implemented by `RopeLinks`; Input never references Rope Links, and with a `null` provider (outside a Level) pointer events only update bookkeeping and produce no gesture events.

**Provider contract is geometry and ownership only; radii are Input's data.** The provider returns every keep's id, base position and player flag, the player's cuttable ropes as lane-adjusted segments (Extending ropes only over their drawn part, Rope Links rule 9) with their origin keep, and answers `blocking_keep(origin, target)` (Rope Links F6, which uses the fixed `keep_hit_radius`, never `keep_touch_radius`). Input applies `keep_hit_lift`, `keep_touch_radius` (F1b), `cut_tap_radius_touch`, `cut_click_radius_mouse` and `drag_threshold` itself, from its tuning record. So changing a radius — including the rope tap band, or the Accessibility M3 setting — is a data change, never an interface change. F6 is applied by repeating `blocking_keep` until it returns −1, capped at the number of keeps (a longer chain is a provider bug: log it and use the last answer).

**Rope tap band: 80 px, a documented exception to M1 (decided 2026-12-03, user).** `cut_tap_radius_touch` stays at its baseline 40 px (Touch & Mouse Input F2), an 80 px band across the rope, below accessibility requirement M1's 96 px minimum (`design/accessibility-requirements.md` M1, which records the exception; gate report `production/gate-checks/2026-12-02-technical-setup.md` concern 4). The rationale written in the GDDs: only the player's own ropes are tested and the nearest of them wins (ties to the lower `rope_id`), and a press inside one of the player's own keeps counts as a keep press first (Input rule 3, F2; Rope Links R2 keeps an offset rope's start inside the keep's touch area), so a finger near a keep or between ropes resolves predictably; the 40 px value is a starting guess, a finger-sized reach chosen because the prototype's 14 px mouse radius is about 1.3 mm (F2) and is to be tuned on a phone (Input OQ5, AC31, AC32). The GDDs give no rope-density argument; beyond those points the band is accepted by the user as an exception. The value stays in data within F2's range 10–80 px, so raising it later needs no ADR change.

**One-pointer rule on multi-touch hardware (settles OQ8, multi-touch).** `PointerEvent.pointer_id` is the ScreenTouch/ScreenDrag `index` for touch, and a fixed id per mouse button (left, right) for the mouse. `PointerInput` accepts a press only when it is unlocked, a provider is set and no pointer is active; that press's id becomes the active pointer. Every other id that goes down while one is active is recorded as ignored and stays ignored until its own release, even after the active pointer ends (GDD rule 1, AC1); events for ignored ids are dropped. Releasing the active pointer ends the gesture at its last position. For the mouse, a second button while one is held is ignored; middle button and wheel are never mapped (AC2). Godot's default `use_accumulated_input` merging and `agile_event_flushing` off are kept (P4 U18): drag feedback uses each frame's latest position, and the swipe test uses the last position seen before each step (GDD edge case "more than one sample in a step"); gesture code must never count drag events.

**OS pointer cancel (settles OQ8, cancel; respects the CONTRADICTED U6 finding).** The adapter turns a ScreenTouch release into `PointerEvent.Kind.CANCEL` when `canceled` is true (Android) **or** its position is the iOS sentinel — (decided 2026-12-03, user; sub-decision 2) recognised as a release whose position, as delivered to `_unhandled_input`, has x < 0 or y < 0. A CANCEL never carries a position into the gesture: no MOVE is pushed for it, so a swipe cannot "cross" ropes on its way to (-1, -1) and a pressed rope cannot become a tap. `PointerInput` handles CANCEL of the active pointer exactly as the GDD's "operating system cancelling the pointer": Dragging/Swiping → `gesture_cancelled`; Pressed and Ignored → Idle with nothing emitted; `pointer_active` false. Lock-driven cancels (rule 10) and the origin-captured cancel in phase −1 (rule 9) use the same path. Both cancel forms are rechecked on a device in P2 (V1).

**Touch/mouse emulation settings (settles OQ8, emulation)** — (decided 2026-12-03, user; sub-decision 1). Set explicitly in `project.godot` (P4 U11's lesson: never rely on defaults): `emulate_mouse_from_touch = true`, so engine UI Controls (Menus, World Map nodes, Collection, the HUD's Pause button; Input rule 11) keep working with a finger without each screen handling ScreenTouch; `emulate_touch_from_mouse = false`, so the desktop mouse never also produces touches; `android/enable_long_press_as_right_click = false` and `android/enable_pan_and_scale_gestures = false`, so no synthetic right-clicks or gestures reach the table. Because a finger then arrives twice (ScreenTouch and an emulated mouse event), the adapter reads **one pointer family per run**: the touch family (ScreenTouch/ScreenDrag) when built for a phone, the mouse family (MouseButton/MouseMotion) otherwise. The family is chosen once by `AppRoot` from the platform feature tag (`OS.has_feature("mobile")`, read once as ADR-0011's `BuildInfo.is_mobile`, V5) and injected; tests inject it directly. Events are classified by type, never by `device` (rule 15).

**Coordinates.** The adapter maps every accepted position from viewport coordinates into the table's logical 720 × 1,280 space with a `Transform2D` supplied by the table view (ADR-0006 fixes stretch and placement); `PointerInput` and every consumer see table coordinates only (rule 2, AC3). A release outside the table is still a release (GDD edge case: a release over no keep), except the touch cancel sentinel above.

**Lock.** `lock()` cancels any gesture (`gesture_cancelled` if Dragging/Swiping), clears the keyboard selection and discards pointer and key events for gestures, but keeps bookkeeping of which ids are down. `unlock()` returns to Idle and marks every id still down as ignored until its release (rule 10, AC4, AC41).

**Keyboard fallback.** The adapter maps keys (pressed, non-repeat) to actions and calls `push_key(action)`: Tab/Right `&"next_keep"`, Left `&"prev_keep"`, Down `&"next_target"`, Up `&"prev_target"`, Space/Enter `&"tie"`, X `&"cut"`, P `&"pause"`, M `&"mute"`, Esc `&"back"`. `PointerInput` implements rule 12 with the provider's keeps and ropes and emits the same `tie_released`/`cut_tapped` events as the pointer (X: one `cut_tapped` per cuttable rope whose `from_keep` is the selection, ascending `rope_id`), plus `pause_pressed`, `mute_toggled`, `back_pressed`. Global keys work outside a Level too (no provider needed); all are dropped while locked. The key table is fixed by the GDD and lives in the adapter as one constant table.

**Frame group and step group (AD-7).** `frame_update()` (every rendered frame, every match state) applies the frame's pushed events to the state machine, resolves F1/F2/F6 for presses, releases and the preview, publishes `drag_feedback()` (pointer, origin, target, `over_origin`) and `pointer_active()`, and emits `tie_released`, `cut_tapped`, `gesture_cancelled`, `hint_shown` and the key events. `step()` (phase −1 only) runs the F3 swipe test from the previous step's sample to the latest one (zero length if none newer: nothing reported, so a second step in one frame emits nothing, AC40), emits each crossed rope once per swipe as `cut_swiped(rope_id, t)` nearest crossing first, cancels a drag whose origin is no longer flagged `is_player` (rule 9), and appends to the swipe trail (AC34; trail length and fade are Input OQ6, in data).

### Architecture Diagram

```
 Engine frame (input flushed before _process — P4 U18)
   │  _input → GUI Controls (consume taps on buttons/nodes/Pause) → _unhandled_input
   ▼
 InputAdapter (Node, Foundation)                     project.godot: emulate_mouse_from_touch=true,
   family filter (touch | mouse, injected)           emulate_touch_from_mouse=false, long-press/pan off
   cancel normalise (canceled | iOS sentinel)
   viewport → table Transform2D (from table view, ADR-0006)
   key table → action
   │ push_event(PointerEvent) / push_key(action)
   ▼
 PointerInput (RefCounted, pure, app lifetime)
   frame_update()  ◄── AppRoot _process, before MatchRunner (A4)
   step()          ◄── MatchSim.step() phase −1 (A1, AD-7)
   │ queries                         │ emits (typed signals)
   ▼                                 ▼
 HitTestProvider (@abstract,       tie_released / cut_tapped (frame) ──► MatchSession ──► MatchSim.queue_player
   defined by Input)               cut_swiped (phase −1)          ──► MatchSession ──► same queue, phase 0 same step (A2)
   ▲ implements                    gesture_cancelled, hint_shown, pause_pressed, back_pressed, mute_toggled
 RopeLinks (Core)                    ──► Level HUD / ScreenFlow / (Audio later)
   registered by MatchSession (A5)  getters drag_feedback(), swipe_trail(), pointer_active() ◄── Level HUD reads
 ScreenFlow ── lock()/unlock() ──► PointerInput
```

### Key Interfaces

```gdscript
## Defined by Input (Foundation); implemented by RopeLinks (Core). Input never names Rope Links.
## Answers about the current table, valid in every match state including Armed.
## Returned arrays are read-only for the caller and must not be kept past the call.
@abstract
class_name HitTestProvider extends RefCounted

## Every keep on the table: id, base position (table px, level data) and whether the player owns it.
## Input applies keep_hit_lift and keep_touch_radius itself (Touch & Mouse Input F1, F1b).
@abstract func keeps() -> Array[KeepHit]

## The player's Extending and Active ropes, lane-adjusted; an Extending rope only over its drawn part.
## Never the rival's ropes; never Cutting or Fading ropes (Rope Links rule 9).
@abstract func cuttable_ropes() -> Array[RopeSegment]

## Rope Links F6: the keep nearest `origin` in the way to `target`, or -1 when none.
## A test stub that models no blocking returns -1.
@abstract func blocking_keep(origin: int, target: int) -> int


## One keep as seen by the hit test.
class_name KeepHit extends RefCounted
var id: int
var base: Vector2      ## table logical px, the keep's base position from level data
var is_player: bool


## One cuttable rope as seen by the hit test.
class_name RopeSegment extends RefCounted
var rope_id: int
var from_keep: int     ## origin keep id (keyboard X, rule 12)
var a: Vector2         ## lane-adjusted end points, table logical px
var b: Vector2


## A normalised pointer record from InputAdapter. Positions are table logical px.
class_name PointerEvent extends RefCounted
enum Kind { PRESS, MOVE, RELEASE, CANCEL }
enum Source { TOUCH, MOUSE_LEFT, MOUSE_RIGHT }
var kind: Kind
var source: Source
var pointer_id: int    ## touch index, or a fixed id per mouse button
var position: Vector2  ## unused for CANCEL


## Input's tuning, loaded and checked (I1, I3, I4) by the data loader (ADR-0004).
class_name InputTuning extends RefCounted
var keep_hit_radius: float          ## shared rule size (data `keep_radius`), never changed at runtime
var keep_hit_lift: float
var touch_radius_setting: float     ## Accessibility M3 (Alpha); defaults to keep_hit_radius
var cut_tap_radius_touch: float     ## baseline 40 (80 px band; M1 exception, 2026-12-03)
var cut_click_radius_mouse: float   ## baseline 14
var drag_threshold: float           ## baseline 14
var swipe_trail_max_points: int     ## Input OQ6


## Drag preview data (rule 6; rule 12 for the keyboard selection). Read-only for the caller.
class_name DragFeedback extends RefCounted
var pointer: Vector2   ## table logical px; keyboard: the target keep's position
var origin: int        ## origin keep id
var target: int        ## F1 then F6 resolved keep id, -1 = none
var over_origin: bool  ## true only while the pointer is over the origin keep (target is then -1)


## Pure gesture engine. Signatures as in architecture.md § API Boundaries, plus push_key().
class_name PointerInput extends RefCounted
signal tie_released(from_keep: int, to_keep: int)   # to_keep -1 = none
signal cut_tapped(rope_id: int)
signal cut_swiped(rope_id: int, t: float)           # only from step()
signal gesture_cancelled
signal back_pressed
signal pause_pressed
signal mute_toggled
signal hint_shown(kind: StringName)                 # &"cursor", once per app launch

func _init(tuning: InputTuning, log: Log) -> void   # log: F1b reduction, F6 chain overrun (ADR-0002 init step 5)
## Sets the table's provider (null outside a Level) and recomputes keep_touch_radius (F1b) from its keeps.
func set_hit_test_provider(p: HitTestProvider) -> void
func lock() -> void
func unlock() -> void
func push_event(e: PointerEvent) -> void   # from InputAdapter, frame time
func push_key(action: StringName) -> void  # from InputAdapter, frame time (added here; see gap 1)
func frame_update() -> void                # every rendered frame, every match state
func step() -> void                        # phase −1 of every match step (AD-7)
func drag_feedback() -> DragFeedback       # null when neither a drag nor a keyboard keep+target selection is active (rule 6, rule 12)
func swipe_trail() -> PackedVector2Array
func pointer_active() -> bool


## Engine glue. The only Input class that touches engine input types.
class_name InputAdapter extends Node
enum Family { TOUCH, MOUSE }
func setup(pointer_input: PointerInput, family: Family, to_table: Callable) -> void  # to_table() -> Transform2D
```

### Implementation Guidelines

- `PointerInput` must never reference `RopeLinks`, `MatchSim`, `ScreenFlow` or any engine input type; it must be constructible and fully testable headless with `PointerEvent`s and a fake `HitTestProvider`.
- `InputAdapter` must read world input only in `_unhandled_input`, never `_input`, so UI Controls take presses first (TR-input-007). Interactive HUD Controls must stop mouse/touch; non-interactive screen-layer panels over the table must pass presses (`mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED` on their root, U17) — owned with ADR-0006.
- The adapter must read exactly one pointer family per run and must never identify events by `device == 0` (identify by type).
- A touch cancel (either form) must be pushed as `CANCEL` with no preceding `MOVE` to the cancel position.
- `project.godot` must set the four `input_devices/pointing/*` keys explicitly to the values above; `agile_event_flushing` must stay off.
- `cut_swiped` must only be emitted from `step()`; `tie_released`, `cut_tapped` and key events only from `frame_update()` (architecture.md guarantees).
- Every radius and threshold must come from `InputTuning`; no literal pixel values in code. F1b's reduction is logged once per level when it applies.
- F6 iteration must be capped at the keep count; equal-distance ties (keeps, ropes) go to the lower id, as the GDD specifies.
- Gesture code must use the latest position, never count drag events (they are merged, P4 U18).
- Signals connected with `signal.connect(callable)` only (deprecated-apis). Doc comments on every public method.
- Rope Links (under ADR-0001) should return cached arrays rebuilt only when keeps or ropes change, so a frame's provider calls allocate nothing in steady state (TR-input-008 / ADR-0009 budget).
- Gestures act on the release position: while a drag passes over an interactive (STOP) Control no move events reach `_unhandled_input`; the release still does (verified 4.7.2).

## Alternatives Considered

### Alternative 1: Rope Links (Core) defines the hit-test interface, or Input calls Rope Links directly
- **Description**: Input imports a Core type, or Core owns the interface that Foundation consumes.
- **Pros**: One fewer abstract type; the Rope Links author shapes the data.
- **Cons**: Foundation depends upward on Core; Input could not be built or tested before the match; violates Input's direction rule.
- **Estimated Effort**: Similar.
- **Rejection Reason**: Input OQ10 proposed Input-defines / Rope-Links-implements, recorded in `architecture.md` § API Boundaries; it keeps the dependency graph downward.

### Alternative 2: Drive gestures from emulated mouse events on phones (one code path)
- **Description**: Leave emulation on and read only mouse events everywhere.
- **Pros**: One family on every platform; GUI consumption identical to desktop.
- **Cons**: Input could not tell a finger from a mouse, but F2 needs different reaches (40 vs 14 px) and rule 4 vs rule 5 differ (touch cuts by tap and swipe, left mouse never cuts); emulated-mouse cancel and multi-finger behaviour are unverified.
- **Estimated Effort**: Lower.
- **Rejection Reason**: Breaks the touch/mouse rules of the GDD.

### Alternative 3: Turn `emulate_mouse_from_touch` off and read touch only on phones
- **Description**: No duplicate events; Controls would have to accept ScreenTouch.
- **Pros**: No family filter needed.
- **Cons**: Whether engine Buttons respond to touch with emulation off is unverified (P4 U6: "or turn emulation off and keep UI Controls working — verify"); every Menu, map node and Collection control is at risk.
- **Estimated Effort**: Higher risk, unknown rework.
- **Rejection Reason**: Kept as the fallback if V2 shows emulation causes world presses under Controls; not the default.

### Alternative 4: Swipe test in the frame group (every rendered frame)
- **Description**: Test swipe segments per frame and queue cuts.
- **Pros**: Smoother sampling at 120 Hz.
- **Cons**: Contradicts AD-7 and rule 16; cut timing would depend on frame rate, not steps.
- **Rejection Reason**: AD-7 (decided 2026-12-02): phase −1, rejected alternatives "inside phase 0" and "after phase 7".

## Consequences

### Positive
- Input is testable headless end to end except the adapter; every GDD AC tagged [Logic] runs without the engine input system.
- Radii are data, so the rope band, M3's touch radius and phone tuning (OQ5) never reopen the provider contract (gate concern 4 closed).
- Platform cancel differences are contained in one adapter function.

### Negative
- The 80 px rope band is below M1's 96 px: an accepted accessibility exception that AC31/AC32 must validate on a phone.
- A desktop touchscreen is read through emulated mouse only (left button); right-button cuts need a mouse. Acceptable: desktop is a playtest target.
- Two engine behaviours (Control consumption of touch, iOS sentinel position after the viewport transform) stay unverified until P2.

### Neutral
- `PointerInput` lives for the app, so the cursor-hint flag naturally resets only on restart (rule 5).

## Risks

- **Touch passes through a Control to `_unhandled_input` (V2).** A press on Pause would also start a world press. Mitigation: headless scene test pushing a ScreenTouch over a STOP Button before the first HUD story; fallback Alternative 3, or a HUD-registered "screen-layer occupied" query added by amendment.
- **iOS sentinel transformed into non-negative coordinates** by the stretch transform (unverified). Mitigation: detection runs on the position as delivered to the adapter, before the table transform; P2 logs a real iOS cancel; if it differs, the rule changes inside the adapter only.
- **Android drops a MOVE whose pointer count differs from the tracked set** (P4 U6): while a second finger is down, the active finger's drag samples may be lost. Mitigation: the gesture uses the latest known position; V3 measures it; the release still carries a position.
- **Feature tag wrong in an exported build (V5).** Mitigation: log the tag at startup in the P2 APKs; the family is one injected value, easy to change.
- **ADR-0001 diverges from A1–A5.** Mitigation: both stay Proposed until reconciled.

## GDD Requirements Addressed

TR ids are provisional until `/architecture-review` registers them (`tr-registry.yaml` is empty).

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| touch-mouse-input.md | **TR-input-001** — Rule 1 (one pointer), Rule 2 (logical 720 × 1,280); AC1, AC2, AC3 | Active-pointer id rule with ignored ids until their release; mouse button rule; adapter's viewport → table transform |
| touch-mouse-input.md | **TR-input-002** — States and Transitions table; Rules 4, 5 (touch vs mouse), 9 (cancel); F1–F4; AC5, AC7–AC23, AC39, AC41 | `PointerInput` state machine; family filter keeps touch and mouse rules separate; cancel normalisation incl. the iOS sentinel |
| touch-mouse-input.md | **TR-input-003** (shared with ADR-0001) — Rule 16 frame group / step group; Rule 7, F3; AC34, AC40 | `frame_update()` / `step()` split; assumptions A1–A4 on ADR-0001 |
| touch-mouse-input.md | **TR-input-004** — Rule 10 lock; AC4, AC41 | `lock()`/`unlock()` with down-id bookkeeping and the held-pointer rule |
| touch-mouse-input.md | **TR-input-005** (shared with ADR-0001) — Rule 8, Rule 14, F6, § Interactions direction rule; OQ10 | Input-defined `@abstract HitTestProvider`; `set_hit_test_provider()`; F6 loop over `blocking_keep` |
| rope-links.md | **TR-rope-004** (shared with ADR-0001) — Rule 9 (provider every frame, Armed included; own Extending/Active ropes, lane-adjusted); AC16 | Contract fields and invariants of `keeps()`, `cuttable_ropes()`, `blocking_keep()`; registration assumption A5 |
| touch-mouse-input.md | **TR-input-006** — Rule 12 keyboard fallback, Rule 13 (Esc only), Rule 15; AC6, AC24, AC25, AC35–AC38 | Adapter key table → `push_key()`; same events as the pointer; type-based identification |
| touch-mouse-input.md | **TR-input-007** — Rule 3 (UI control first), Rule 11; AC7, AC30; Level HUD H2 / AC29 | `_unhandled_input` only; emulation kept on so Controls work by touch; V2 check |
| touch-mouse-input.md | OQ8 — multi-touch, emulation, OS cancel, pointer capture | Settled in Decision (one-pointer, emulation settings, cancel forms); pointer capture → V4 |
| touch-mouse-input.md / accessibility-requirements.md | F2 `cut_tap_radius_touch` 40 (80 px band) vs M1 96 px; F1/F1b `keep_hit_radius` vs `keep_touch_radius`; M3 | Radii are Input tuning data; band recorded as the user's exception; F1b computed per level by Input, `blocking_keep` stays on `keep_hit_radius` (AC28) |

## Performance Implications

- **CPU**: Frame group: F1 over ≤ 15 keeps and F2 over ≤ 30 ropes on a press/release, F6 ≤ keeps−2 provider calls on preview frames. Step group: one segment test against ≤ 30 ropes. Well inside the 0.1 ms per-step target (TR-input-008, AC33; ADR-0009 B5, confirmed or revised in P2).
- **Memory**: A few small records per event; trail capped by `swipe_trail_max_points`. Provider arrays cached by Rope Links.
- **Load Time**: None beyond reading `InputTuning`.
- **Network**: None.

## Migration Plan

No existing code. First stories: `HitTestProvider` + fake, `PointerInput` with [Logic] ACs, `InputAdapter` + `project.godot` keys, then the Rope Links provider story.

**Rollback plan**: Emulation and family choices are one project setting block and one injected value; the cancel rule is one adapter function. Reverting to Alternative 3 changes only the adapter and settings.

## Validation Criteria

- All [Logic] ACs of Touch & Mouse Input pass headless with synthetic events and a fake provider, including AC40's phase-order recording (with ADR-0001's step); its [Integration] ACs (AC12–AC14 with Rope Links' real provider, AC25 with Screen Flow, AC30 with Menus) pass once those systems exist.
- Adapter unit tests: an Android-style `canceled=true` release and an iOS-style release at (-1, -1) both produce one CANCEL and no MOVE; with emulation on, a finger yields exactly one PRESS in the touch family.
- **V2** headless scene test: a ScreenTouch press over a STOP Button does not reach `_unhandled_input`; a press beside it does.
- **V1, V3, V5** in the P2 phone spike (Android first; iOS when scheduled): shade/Notification Center mid-drag aborts with no tie and no cut; a second finger never acts; feature tags logged in debug and release APKs. **V4** on Windows: release outside the window arrives.
- Device ACs AC31–AC33 on the minimum-phone reference class; if AC31's 90% rope-tap target fails, `cut_tap_radius_touch` is raised in data (the user's exception is revisited, not the contract).

## Related

- ADR-0001 (match simulation, AD-7; shares TR-input-003, TR-input-005, TR-rope-004) — drafted; confirms A1–A5.
- ADR-0002 (composition and signals), ADR-0003 (Screen Flow calls `lock()`/`unlock()`, listens to `back_pressed`/`pause_pressed`), ADR-0004 (tuning load and I1–I4), ADR-0006 (stretch, table transform, HUD Control mouse filters), ADR-0009 (Input step budget).
- `design/gdd/touch-mouse-input.md`, `design/gdd/rope-links.md` (rule 9, F6, R2), `design/gdd/level-hud.md` (H2, rule 13), `design/accessibility-requirements.md` (M1 exception, M3), `docs/architecture/architecture.md` (§ API Boundaries, AD-7, U6, U18).

## Gaps found in architecture.md (for `/architecture-review`)

1. § API Boundaries (`architecture.md:439`) has `push_event(PointerEvent)` but no entry point for key records, while § Module Ownership (`:230`) says the adapter produces "`PointerEvent`/key records". This ADR adds `push_key(action: StringName)`.
2. `keeps()` is commented "centre" (`:423`); F1 measures from the base minus `keep_hit_lift`, which is Input's data. This ADR defines the field as the base position.
3. `cuttable_ropes()` (`:424`) does not mention the rope's origin keep, which keyboard X (rule 12) needs. This ADR adds `RopeSegment.from_keep`.
4. Data flow §1 (`:309–310`) says "AppRoot/Level `_process`" without fixing who calls `frame_update()` before the runner; this ADR states it as assumption A4 for ADR-0001/0002.

## Decisions taken (2026-12-03, user)

1. **Touch/mouse emulation and pointer family** — (a) `emulate_mouse_from_touch` on, `emulate_touch_from_mouse` off, long-press and pan/scale off, one pointer family per run chosen by platform.
2. **iOS cancel detection** — (a) a touch release with any coordinate < 0, as delivered to `_unhandled_input`; P2 confirms on a device.

Note for the main session: skill step 5.5 (engine specialist validation by `godot-specialist`) was not run — this drafting agent has no Agent tool. Run it on this draft before the write approval.
