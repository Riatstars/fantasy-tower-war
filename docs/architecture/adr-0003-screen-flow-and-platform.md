# ADR-0003: Screen and overlay management, input lock, pause without `SceneTree.paused`, and the UAT platform glue (`PlatformEvents`)

## Status

Proposed

> **Who may move this to `Accepted`: the user, or `technical-director` on the
> user's explicit confirmation. No other agent, and no skill on its own.**
> Acceptance also waits on the P2 device follow-up for U5 (lifecycle and Back
> timing on a real phone; see Validation Criteria). The delivery order itself was observed on
> an Android 14 emulator on 2026-12-03 (Decision 6).

## Date

2026-12-03 (records AD-5, decided by the user 2026-12-02)

## Last Verified

2026-12-03 — against Godot 4.7.2 (`docs/engine-reference/godot/modules/core-platform.md`,
`modules/ui.md`, `verification/2026-12-03-p4/report.md` U5, U6, U17), an Android 14 emulator
run of a 4.7.2 debug APK (lifecycle and Back order observed, 2026-12-03) and the Approved
Screen Flow, Save & Progress, World Map & Regions and Collection & Upgrade Screens GDDs.

## Decision Makers

User (AD-5, 2026-12-02; background freeze of the Collection reveal and the
"frozen while `message_pending()`" rule, 2026-12-02; sub-decisions 1–6 and the cross-ADR
message payload, 2026-12-03 — see § Decisions taken); technical-director (this record).

## Summary

Screen Flow needs one place that owns the current screen, the single overlay, the
transition lock, the match pause and the one-time message queue, plus a way to hear the
phone's Back and background events without autoloads. Decided (AD-5): one persistent root
scene with a `ScreenHost` (one screen) and an `OverlayHost` `CanvasLayer` (at most one
overlay), driven by the pure `ScreenFlow` state machine; pause is Screen Flow's own flag
(`SceneTree.paused` is never used); one `PlatformEvents` node turns the engine's
lifecycle and Back notifications into three signals consumed by Screen Flow, Save, the
World Map's sequences and the Collection's unlock reveal.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | Core (platform lifecycle notifications) and UI |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH — 4.5–4.7 are post-cutoff (`VERSION.md`); lifecycle/Back delivery was NOT SOURCEABLE until P4 (2026-12-03) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`; `modules/core-platform.md` (Lifecycle notifications, Frame order); `modules/ui.md` (4.6 dual focus, 4.5 recursive disable); `verification/2026-12-03-p4/report.md` (U5, U6, U16, U17, U18) and `out_batch.txt` (`--U5`); `docs/architecture/architecture.md` |
| **Post-Cutoff APIs Used** | `Control.mouse_behavior_recursive` / `focus_behavior_recursive` (4.5, verified on 4.7.2, U17); 4.6 dual focus (behavioural, verified in `ui.md`) |
| **Verification Required** | On an Android phone of the reference class (P2), and on iOS when scheduled: (1) log the lifecycle notification sequence and frame numbers on background/foreground (order already OBSERVED on an Android 14 emulator, 2026-12-03: Home → FOCUS_OUT then PAUSED; return → FOCUS_IN then RESUMED; Back → WM_GO_BACK_REQUEST — the phone confirms timing); (2) a write started in the background handler completes before suspension; (3) one Back press (gesture nav and 3-button nav) yields exactly one `back_requested`; (4) on Windows, whether `NOTIFICATION_APPLICATION_FOCUS_OUT` fires on window focus loss (unverified, desktop only) |

**Engine APIs this decision uses**

| API / setting | Used for | Version risk | Verified where |
|---|---|---|---|
| `Node._notification(what)` with `NOTIFICATION_APPLICATION_FOCUS_OUT` (2017), `_FOCUS_IN` (2016), `_PAUSED` (2015), `_RESUMED` (2014) | `PlatformEvents` background / foreground | HIGH (post-cutoff checks) | `modules/core-platform.md` § Lifecycle notifications; P4 U5 (constants and order from source); **order OBSERVED on an Android 14 emulator (2026-12-03)** (`docs/engine-reference/godot/verification/2026-12-03-adr-check/emulator/out_logcat.txt`): Home → FOCUS_OUT (2017) then PAUSED (2015); return → FOCUS_IN (2016) then RESUMED (2014). Timing on a real phone: P2 |
| `NOTIFICATION_WM_GO_BACK_REQUEST` (1007) | `PlatformEvents` Back (Android only) | HIGH | `core-platform.md` ("GO_BACK is Android only"); P4 U5; **OBSERVED on the Android 14 emulator** (Back → 1007, 2026-12-03) (`docs/engine-reference/godot/verification/2026-12-03-adr-check/emulator/out_logcat.txt`); once-per-press on gesture and 3-button nav still P2 |
| `application/config/quit_on_go_back` (default `true`) → set `false` in `project.godot` | Back on Title / World Map must not quit (rule 6) | HIGH | `core-platform.md`; P4 U5 |
| `Control.mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED`, `focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED` | Block the screen under an open overlay | HIGH (4.5 API) | `modules/ui.md` § Recursive Disable (verified on 4.7.2); P4 U17 |
| 4.6 dual focus (touch focus separate from keyboard focus) | Desktop keyboard focus on overlay buttons | HIGH | `modules/ui.md` § 4.6 |
| `PackedScene.instantiate()`, `Node.add_child()`, `Node.queue_free()` | `ScreenHost` one-screen swap | LOW (pre-cutoff, unchanged in breaking-changes tables) | architecture.md § Module Ownership (`PackedScene.instantiate()` verified); others pre-cutoff, not listed as changed |
| `CanvasLayer` (`layer`) | `OverlayHost` and the transition cover above screens | LOW | pre-cutoff, not listed as changed |
| `create_tween()` | Cover and overlay fades (hosts / Menus) | LOW | architecture.md § Engine Knowledge Gap Summary (unchanged) |
| `Tween.custom_step(delta)`, `Tween.pause()` / `play()` | Optional: drive a sequence's tween from the freezable clock | LOW (4.0 API) | **unverified** — not in `docs/engine-reference/godot/`; confirm in the P2 spike before a story relies on it |
| `SceneTree.paused`, `Node.process_mode` | **Not used** (decision) | — | — |
| Signal emission order = connection order | **Not relied on** (explicit ordered calls instead) | — | not sourceable; avoided by design |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (composition root, injection, typed signals: `AppRoot` builds and wires every object named here); ADR-0007 (`PointerInput.lock()`/`unlock()`, `back_pressed`, `pause_pressed`; UI-before-world press rule TR-input-007); ADR-0004 (format and loader of the transitions table and the Screen Flow timing data) |
| **Enables** | ADR-0001 (MatchRunner's pause contract: it reads `ScreenFlow.is_paused()`); ADR-0005 (the background-retry trigger and the message events Save raises, payload `{text_key, args}`); ADR-0010 (the `progress_updated` amounts, carried in that payload's `args`); ADR-0011 (`quit_on_go_back = false` must survive into export) |
| **Blocks** | Screen Flow & Scene Manager epic; Menus & Screens overlay stories; World Map sequence-freeze stories (rule 11, AC26); Collection unlock-reveal stories (rule 8, AC29); Save background-retry story (AC22, AC34); MatchRunner pause story |
| **Ordering Note** | ADR-0008 (strings) should be Accepted before the first message-box story, since every message is a text key. Acceptance of this ADR also waits on the P2 U5 device check. |

## Context

### Problem Statement

Screen Flow's GDD fixes *what* happens (one screen, at most one overlay, one transition at
a time, overlays pause the match, a Back mapping per screen, a background-to-Pause rule, a
withdrawable message queue) but leaves *how* to Technical Setup (its OQ7) and leaves the
engine's Back and background notifications unsourced (its OQ9). Four systems react to the
app leaving and returning (Screen Flow, Save, the World Map, the Collection), and two of
them must hold a frozen moment while a message box is pending. This must be settled before
any screen, overlay or match story starts, because every one of them is hosted by it.

### Current State

No code exists. P4 (2026-12-03) verified the lifecycle and Back notifications on 4.7.2 and
its source, with changes that the architecture document's `PlatformEvents` row predates (it
names `APPLICATION_PAUSED/RESUMED` as the trigger; P4 says `FOCUS_OUT` fires first on both
platforms and is the only one sent on an iOS resign-active).

### Constraints

- No gameplay autoloads, no global event bus (AD-2, ADR-0002).
- The match sim is engine-free; it is paused by not stepping (AD-1, ADR-0001).
- iOS never delivers a Back event; Android quits on Back by default (P4 U5).
- Every gameplay/feel value is data (coding standards; `cover_fade`, `overlay_fade` are Screen Flow's data).
- GDDs are Approved and are not edited by this ADR.

### Requirements

- One screen current, at most one overlay; illegal moves ignored and logged, dev builds stop (rule 2).
- One transition at a time; input locked during screen and overlay fades; requests during a transition rejected, not queued (rule 4).
- The match does not advance while any overlay is open or the app is away in a Level (rules 5, 7).
- Back mapping per screen (rule 6); background in a Level opens Pause (rule 7).
- Message queue with `message_pending()`, withdrawal on `save_recovered`, `message_withdrawn` (rule 1); `progress_updated` never withdrawn (rule 12).
- Loading failure returns to the previous screen with a message box (rule 11).
- Save retries a failed write once on app-to-background (Save Interactions, AC22).
- World Map sequences and the Collection reveal freeze in the background and stay frozen on return while `message_pending()` is true.

## Decision

**1. One persistent root scene (AD-5).** The main scene is `AppRoot` (ADR-0002). Under it:
`PlatformEvents` (Node), `ScreenHost` (holds exactly one instanced screen scene), `OverlayHost`
(a `CanvasLayer` above screens holding at most one overlay scene) and the transition cover
(a `CanvasLayer` above both). Services are `RefCounted` objects owned by `AppRoot`, so they
outlive every screen change. Screens are instanced on demand and freed when left; no
`change_scene_to_*` call, no screen kept alive in the background. Restart, Retry and Next
level are Level → Level screen changes through the same path (fresh instance under the cover).
This settles Screen Flow **OQ7**.

**2. `ScreenFlow` is a pure state machine** (`RefCounted`, no `Node`, no timers). It owns the
current screen, the one overlay, the transition flag, the pause flag, the message queue and
the transitions table (data). Hosts animate and call back; tests drive it by calling the
callbacks directly. It calls only `PointerInput.lock()/unlock()` and
`SaveService.delete_progress()`; everything else it says is a signal.

**3. Transition protocol.** A legal `request()` locks input, marks a transition and emits
`screen_changed` (or `overlay_opened` / `overlay_close_requested`). For a screen change,
`ScreenHost` fades the cover in (`cover_fade`), frees the old screen, then calls
`ScreenFlow.on_cover_shown()`. For a Level, `on_cover_shown()` emits `start_requested(level_id)`
and `MatchSession` builds the match synchronously, under the cover, **before** the Level screen
is instanced, so the match exists when `LevelView.setup()` runs (ADR-0002 Ordering Note and
guideline 12). If `on_cover_shown()` returns true, the host instances the new screen, calls its
`setup(services, payload)`, then calls `ScreenFlow.on_screen_loaded()`. Any failure (scene
missing, `setup` false, match build failed — `MatchSession` calls `on_load_failed()` during
`start_requested`, so `on_cover_shown()` returns false and the Level is never instanced) makes
Screen Flow return to the previous screen (the World Map if that was a Level) and queue a
`load_failed` message (rule 11); an empty campaign is the World Map screen's `setup` failing,
so the message shows over the Title (AC29). Return protocol: `on_load_failed()` queues `load_failed`, sets the fallback (the previous screen; the World Map after a Level; the Title if the fallback itself failed) and emits `screen_changed(fallback, {})` on that call; the host, already under the cover, records it and fades nothing in. Whenever `on_cover_shown()` or `on_screen_loaded()` returns false, or the host itself reported a missing scene or a false `setup` through `on_load_failed()`, the host frees any screen it instanced and repeats from `on_cover_shown()` for the recorded fallback, in the same transition under the same cover. On success the host fades the cover out and calls
`on_transition_finished()`, which unlocks input. An overlay opens and closes the same way with
`overlay_fade` (`overlay_close_requested(kind)` tells `OverlayHost` to start the close fade);
it counts as open from its open request until Menus raises `overlay_closed(kind)` at the end of
its close fade. That signal goes **only** to `ScreenFlow.on_overlay_closed()`, which updates its
message queue (opening the next message box on the same call if one is waiting) and then emits
`overlay_dismissed(kind)`; screens listen to `overlay_dismissed`, never to Menus'
`overlay_closed` (ADR-0002 sub-decision 4). Replacing one overlay
with another (Pause → Confirmation, Pause → Settings) is one transition: close, then open,
input locked and the match paused throughout. While a transition runs, **every** trigger is
rejected by Screen Flow itself, including Back from `PlatformEvents`, which does not pass
through `PointerInput`'s lock.

**4. Pause is Screen Flow's flag; `SceneTree.paused` is never set.** `is_paused()` is true
while an overlay is open (open request to close-fade end), while a screen transition runs,
and false otherwise; `pause_state_changed` is raised on each change. `MatchRunner` steps only
when it is false (ADR-0001) and discards elapsed time while paused. Overlays, tweens, the HUD
and Input's frame group keep running because nothing in the tree is paused. When an overlay
closes and a message is waiting, the message box opens on the same call and the pause flag
never drops. While an overlay is open, the screen under it has
`mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED` and `focus_behavior_recursive =
FOCUS_BEHAVIOR_DISABLED` set by `ScreenHost` on every `Control` the screen returns from `ui_roots() -> Array[Control]` (the screen root when it is a `Control`; for the Level, whose root is a `Node2D` (ADR-0006), the root `Control` of `HudScreenLayer`) (restored to `INHERITED` on close),
and each overlay has a full-screen backdrop that consumes every press as UI so the table
gets none (TR-input-007, ADR-0007). As a backstop, `MatchSession` drops player commands while
`is_paused()` is true (decided 2026-12-03, user, sub-decision 4).

**5. Background and foreground in a Level (rule 7).** On `app_backgrounded`, in a Level with
no overlay and `pause_allowed` true, Screen Flow opens Pause (the pause flag is set on that
call, before any further step). If a transition is running in a Level at that moment (into
the Level, Restart/Retry/Next, or an overlay's close fade back to the table), Screen Flow
records "pause when ready" and opens Pause at the end of that transition instead of
unlocking, so the match never advances while the app is away (GDD edge case; AC18; the
close-fade case is an extension, sub-decision 5). With `pause_allowed` false (Ending) nothing
opens. On return Screen Flow does nothing: the player resumes by choice. Outside a Level it
does nothing and raises nothing (AC10).

**6. `PlatformEvents` (settles Screen Flow OQ9).** One Node child of `AppRoot`, not an
autoload, the only code that reads lifecycle or Back notifications. Mapping (from P4 U5):
- `FOCUS_OUT` or `PAUSED`, whichever comes first while not away → `app_backgrounded` once; the
  second of the pair is ignored. `FOCUS_OUT` comes first on Android (observed on an Android 14
  emulator 2026-12-03: Home → FOCUS_OUT then PAUSED; return → FOCUS_IN then RESUMED; Back →
  `WM_GO_BACK_REQUEST`) and on iOS (from source), and is the only one
  an iOS resign-active (Control Center, call banner) sends, which is exactly the "system dialog
  that takes focus" Screen Flow's edge case treats as background.
- `FOCUS_IN` or `RESUMED`, whichever comes first while away → `app_foregrounded` once.
- `NOTIFICATION_WM_GO_BACK_REQUEST` → `back_requested`, at most once per frame (P4 device test
  3: the key path and `onBackPressed` might both fire). Android only.
- `project.godot` sets `application/config/quit_on_go_back = false`, so Back on the Title or
  World Map is ignored (rule 6) instead of quitting.
- **iOS has no Back event** (P4 U5). Rule 6's "iOS back swipe" is served by the visible Back
  controls Screen Flow's UI Requirements already demand and by the HUD's Pause button; no
  gesture recogniser is added in UAT.
- Desktop: Esc and P arrive as `PointerInput.back_pressed` / `pause_pressed` (ADR-0007). Input
  must not also map Android's `KEY_BACK` key event, or Back would arrive twice (ADR-0007).
- The notification logic lives in a pure method (`handle_notification(what)`) so tests feed it
  the constants; the Node's `_notification` only forwards. Mobile Platform Integration replaces
  this node from the Vertical Slice behind the same three signals.

**7. Background consumers, in a fixed order.** `AppRoot` connects one handler to
`app_backgrounded` that calls, in this order, `ScreenFlow.on_app_backgrounded()` then
`SaveService.on_app_backgrounded()`; signal connection order is never relied on. Screen Flow
goes first so a message raised by Save's retry in a Level waits behind Pause instead of
taking its place. Save retries once if Dirty from a failed write (TR-save-010), synchronously;
a message it raises (`progress_updated` after a failed write-back, or `save_recovered`) reaches
Screen Flow's queue before the handler returns. `WorldMapView` and `CollectionScreen` connect
to `app_backgrounded` / `app_foregrounded` directly (their relative order does not matter):
this is how the GDDs' "the screen reads the engine's notification itself" is realised — the
screens hear `PlatformEvents`, not Screen Flow, which still sends nothing outside a Level.

**8. Frozen moments stay frozen while `message_pending()` (user, 2026-12-02).** The World
Map's conquest sequence and fog clear and the Collection's unlock reveal take their time from
a `FreezableClock` (decided 2026-12-03, user, sub-decision 2), never from free-running
tweens: on `app_backgrounded` they freeze (reason `background`); on `app_foregrounded` they
freeze for reason `message` if `message_pending()` is true, then clear `background`; on
Screen Flow's `overlay_dismissed(kind)` (never Menus' `overlay_closed`, which reaches Screen
Flow only; ADR-0002 sub-decision 4) and on `message_withdrawn` they clear `message` when
`message_pending()` is false. The first frame after the last thaw advances by zero, so the
long delta of the first frame back (Android stops frames while away; P4 U16) is never applied
and the moment is "on the same frame on the frame of the return" (World Map AC26, Collection
AC29). Neither screen ever asks Screen Flow to hold a message.

**9. One-time message queue.** FIFO of `{id, payload}`, filled by
`on_message_raised(id, payload)` from `SaveService.message_raised(id: StringName, payload:
Dictionary)`. Every one-time message has one payload shape (decided 2026-12-03, user):
`{text_key: StringName, args: Dictionary}`, e.g. `{text_key: &"msg_progress_updated_gold",
args: {gold: 300}}`. Save picks the key (ADR-0005); Screen Flow queues the payload unchanged
and never reads `args`; the message box (Menus) only formats it with `Strings.text(text_key,
args)` (ADR-0008). Ids: `restored_backup`, `unreadable`, `newer_version` (box adds Delete
progress), `not_saved`, `progress_updated` (UAT-2), all from Save, and `load_failed`, which
Screen Flow queues itself in the same shape (`{text_key: &"msg_load_failed", args: {}}`).
`ScreenFlow` is built and connected to `message_raised`/`save_recovered` at ADR-0002 init
step 5, before `load_profile()` (step 6), so launch messages are queued and show over the
Title after `start()` (step 9). A message shows when a screen is current (`start()` has run), no overlay is open, no transition runs and the Level is not in Ending
(`pause_allowed` false); it is shown as overlay `&"message"`. `on_save_recovered()` removes
every waiting `not_saved` entry whose box has not begun to open and raises
`message_withdrawn` once (only if one was removed); an open box stays. No other kind is ever
withdrawn. `message_pending()` = a message box is open (until its close fade ends) or at least
one entry is waiting; it is already false on the frame `message_withdrawn` is raised unless
another box is open or waiting.

### Architecture Diagram

```
AppRoot (main scene, composition root — ADR-0002)
 ├─ PlatformEvents (Node)  _notification ─► handle_notification(what)
 │     signals: app_backgrounded, app_foregrounded, back_requested
 ├─ ScreenHost (Node)      one screen instance ◄── screen_changed
 │     └─ [Title | WorldMapView | Level(TableView, HudScreenLayer, MatchRunner) | CollectionScreen]
 ├─ OverlayHost (CanvasLayer, above screens)  at most one overlay ◄── overlay_opened / overlay_close_requested
 │     └─ [Pause | Win | Lose | Confirm | MessageBox | (Settings, VS)]  ── overlay_closed(kind) ─► ScreenFlow only
 └─ Cover (CanvasLayer, topmost)  TransitionCover fade (cover_fade)

ScreenFlow (RefCounted, pure)                         callers / listeners
  request(move, payload) ◄── Menus buttons, WorldMapView, CollectionScreen
  on_back()            ◄── PointerInput.back_pressed (Esc), PlatformEvents.back_requested
  on_pause_pressed()   ◄── PointerInput.pause_pressed (P), HUD Pause button
  on_app_backgrounded()◄── AppRoot ordered handler (then SaveService.on_app_backgrounded())
  on_message_raised()  ◄── SaveService.message_raised      on_save_recovered() ◄── save_recovered
  request_result_overlay(), set_pause_allowed(), on_load_failed() ◄── MatchSession (Core → Foundation)
  ──► PointerInput.lock()/unlock()   ──► SaveService.delete_progress()   (the only calls out)
  on_cover_shown(), on_screen_loaded() ◄── ScreenHost    on_overlay_closed() ◄── Menus overlay_closed
  ──► signals: screen_changed, overlay_opened, overlay_close_requested (hosts),
               overlay_dismissed (screens: WorldMapView, CollectionScreen), pause_state_changed,
               start_requested (from on_cover_shown), match_quit, message_withdrawn
  ◄── queries: is_paused() (MatchRunner, HUD), message_pending() (WorldMapView, CollectionScreen)
```

### Key Interfaces

Signatures follow `architecture.md` § API Boundaries (Foundation: Screen Flow). Methods marked
**(added)** are not in that section; they make the "Consumes" column of § Module Ownership
callable and are reported as a gap.

```gdscript
## Pure navigation state machine: one screen, at most one overlay, one transition at a
## time, the match pause flag and the one-time message queue. Never touches the scene tree.
class_name ScreenFlow extends RefCounted

signal screen_changed(screen: StringName, payload: Dictionary)
signal overlay_opened(kind: StringName, payload: Dictionary)
signal overlay_close_requested(kind: StringName)  # to OverlayHost: start the close fade
## Emitted by on_overlay_closed() after the message queue is updated; screens listen to this,
## never to Menus' overlay_closed (ADR-0002 sub-decision 4).
signal overlay_dismissed(kind: StringName)
signal pause_state_changed(paused: bool)
## First start, Restart, Retry, Next level. Emitted from on_cover_shown(), under the cover and
## before the Level screen is instanced (ADR-0002 guideline 12).
signal start_requested(level_id: String)
signal match_quit
signal message_withdrawn

## (added) Built by AppRoot at ADR-0002 init step 5; table and timings come from the data
## loader at init step 2 (ADR-0004). Parameter order is ADR-0002's constructor contract.
func _init(input: PointerInput, save: SaveService, transitions: TransitionTable, log: Log) -> void
## (added) Opens the Title; queued launch messages then show over it (init order step 9).
func start() -> void
## Asks for a move from the transitions table. False (and a log entry; dev builds stop for an
## unknown screen) when illegal or while a transition runs. Never queued.
func request(move: StringName, payload: Dictionary = {}) -> bool
## From MatchSession after the end delay. A second call is ignored.
func request_result_overlay(record: MatchResult) -> void
## From MatchSession: false on the deciding step (calls lock()); true again when the result
## overlay is requested or the match is rebuilt (Screen Flow Interactions, Level State row).
func set_pause_allowed(allowed: bool) -> void
## (added) From ScreenHost once the cover is fully in and the old screen is freed, before the
## new screen is instanced. Emits start_requested for a Level (MatchSession builds the match
## synchronously). Returns false when loading failed during this call (build failure reported
## through on_load_failed()); the host then does not instance the screen and keeps the cover up.
func on_cover_shown() -> bool
## (added) From ScreenHost after the new screen's setup succeeded. Returns false when loading
## failed during this call (the host keeps the cover up).
func on_screen_loaded() -> bool
## (added) From ScreenHost (scene/setup failure) or MatchSession (build failed).
func on_load_failed(reason: StringName) -> void
## From ScreenHost/OverlayHost when a fade-in ends: unlocks input (or opens a pending Pause).
func on_transition_finished() -> void
## From Menus' overlay_closed(kind) at the end of a close fade (its only listener). Updates
## the message queue (may open the next box on this call), then emits overlay_dismissed(kind).
func on_overlay_closed(kind: StringName) -> void
## (added) Back from PointerInput.back_pressed and PlatformEvents.back_requested.
func on_back() -> void
## (added) P key and the HUD Pause button.
func on_pause_pressed() -> void
## (added) Called by AppRoot's ordered background handler, before Save's retry.
func on_app_backgrounded() -> void
## (added) From SaveService.message_raised. payload = {text_key: StringName, args: Dictionary},
## queued unchanged (Decision 9).
func on_message_raised(id: StringName, payload: Dictionary) -> void
## (added) From SaveService.save_recovered: withdraws waiting not_saved entries.
func on_save_recovered() -> void
## (added) Lets the current screen take Back while set (Collection reveal, rule 6). An empty
## Callable clears it; cleared automatically on every screen change.
func set_screen_back_handler(handler: Callable) -> void
func message_pending() -> bool
func is_paused() -> bool
## (added) Read-only, for views and tests (AC1).
func current_screen() -> StringName
func current_overlay() -> StringName   # &"" when none

## Engine lifecycle and Back glue for the UAT builds; replaced by Mobile Platform
## Integration (Vertical Slice) behind the same three signals.
class_name PlatformEvents extends Node
signal app_backgrounded
signal app_foregrounded
signal back_requested                       # Android only; at most once per frame
## Pure mapping of a notification id; _notification only forwards here. Test entry point.
func handle_notification(what: int) -> void
func is_away() -> bool

## (decided 2026-12-03, user, sub-decision 2) Time source for moments that freeze in the background.
class_name FreezableClock extends RefCounted
func freeze(reason: StringName) -> void     # &"background", &"message"
func thaw(reason: StringName) -> void
func is_frozen() -> bool
## Returns the delta to apply this frame: 0.0 while frozen and on the first frame after the
## last reason is thawed; otherwise delta.
func advance(delta: float) -> float
```

Screens keep the view rule of `architecture.md` § API Boundaries (Presentation), extended
here with the payload and a ready result: `setup(services: Services, payload: Dictionary) ->
bool` (false = the screen cannot load, e.g. an empty campaign). The `Services` shape and this
signature are ADR-0002's (Decision 7 and Key Interfaces), which adopts it for every view.

`SaveService` gains `on_app_backgrounded() -> void` (retry once if Dirty from a failed write);
its signature belongs to ADR-0005 and is listed here only as the call this ADR orders.

### Implementation Guidelines

- Code must never set `get_tree().paused` or change `process_mode` to pause gameplay; pause is `ScreenFlow.is_paused()` only.
- Code must never call `change_scene_to_file` / `change_scene_to_packed`; screens change only through `ScreenFlow.request()` and `ScreenHost`.
- No node other than `PlatformEvents` may handle `NOTIFICATION_APPLICATION_*` or `NOTIFICATION_WM_GO_BACK_REQUEST`; consumers listen to its signals.
- `PlatformEvents` must be a child of the `AppRoot` scene, never an autoload (AD-2).
- `project.godot` must set `application/config/quit_on_go_back = false`.
- `ScreenFlow` must reject every trigger (requests, Back, Pause, background-to-Pause) while a transition runs, independently of `PointerInput.lock()`.
- `ScreenFlow` must call no system other than `PointerInput.lock()/unlock()` and `SaveService.delete_progress()`.
- `ScreenHost` must not import presentation classes: `AppRoot` injects a map of screen id → `PackedScene` and overlay kind → `PackedScene`.
- The background handler order must be explicit code in `AppRoot` (ScreenFlow, then Save), never connection order.
- Timed moments that freeze in the background must take time from a `FreezableClock` (or an equivalent zero-first-frame rule) and must re-check `message_pending()` on foreground, Screen Flow's `overlay_dismissed` and `message_withdrawn`.
- Only `ScreenFlow` may listen to Menus' `overlay_closed`; screens listen to `overlay_dismissed`.
- `start_requested` must be emitted from `on_cover_shown()`, before the Level screen is instanced and set up; never from `on_screen_loaded()`.
- `cover_fade`, `overlay_fade` and the transitions table must be data (ADR-0004); no fade length in code.
- Every queued message must carry the payload `{text_key: StringName, args: Dictionary}` (ADR-0008); Screen Flow must pass it unchanged and must never pick a key or read `args`, except for its own `load_failed` entry.

## Alternatives Considered

### Alternative 1: `SceneTree.change_scene_to_packed()` per screen
- **Description**: Each screen is the tree's current scene; services survive as autoloads.
- **Pros**: Engine-native; each screen fully freed.
- **Cons**: Services must be autoloads to survive, which AD-2 forbids; overlays and the cover must also be autoloads; harder to test the flow headless.
- **Estimated Effort**: Similar.
- **Rejection Reason**: Needs autoloads (AD-5 rationale, user 2026-12-02).

### Alternative 2: All screens instanced at once, toggled visible
- **Description**: Title, World Map, Level and Collection live under the root permanently.
- **Pros**: No instancing hitch.
- **Cons**: Memory for every screen, manual disabling of processing and input on hidden screens, stale state between visits.
- **Estimated Effort**: Higher (per-screen enable/disable discipline).
- **Rejection Reason**: Memory and manual process disabling (AD-5 rationale).

### Alternative 3: Pause with `SceneTree.paused` and `process_mode`
- **Description**: Pause the tree; mark overlays, HUD and Input `PROCESS_MODE_ALWAYS`.
- **Pros**: Engine-native freeze of everything else.
- **Cons**: The sim is engine-free and is paused by not stepping anyway; every always-running node needs a flag; one forgotten flag freezes a button or lets the table run.
- **Estimated Effort**: Similar, with more ways to fail.
- **Rejection Reason**: AD-5: pause is Screen Flow's own flag.

### Alternative 4: Each consumer handles the engine notification itself
- **Description**: Screen Flow, Save, World Map and Collection each implement `_notification` (the GDDs' literal wording).
- **Pros**: No extra node.
- **Cons**: Four copies of the FOCUS/PAUSED de-duplication; order between Screen Flow and Save undefined; four places for Mobile Platform Integration to replace; pure services would need to be Nodes.
- **Estimated Effort**: Lower at first, higher to maintain.
- **Rejection Reason**: AD-5 puts the glue in one `PlatformEvents` node; the GDDs' intent (the screens hear the platform, not Screen Flow) is kept.

## Consequences

### Positive
- Screen Flow's rules are unit-testable without a scene tree (AC1–AC31 Logic criteria).
- Pause cannot leak: one flag, one reader for stepping, nothing in the tree is ever paused.
- One file to replace for Mobile Platform Integration; iOS/Android differences confined to one pure method.
- Background ordering (Pause before Save's message) is explicit and testable.

### Negative
- A short instancing hitch on every screen change, hidden under the cover (measured by AC22).
- More callback methods on `ScreenFlow` than the architecture listed (reported as a gap).
- Screens with timed moments must use the freezable clock instead of free-running tweens.

### Neutral
- The GDDs' "reads the engine's notification itself" is realised as listening to `PlatformEvents`.
- The background trigger is `FOCUS_OUT`/`FOCUS_IN`, not `PAUSED`/`RESUMED` as architecture.md's Module Ownership row says (P4 change).

## Risks

- **Notification delivery differs on a device** (order observed on an Android 14 emulator 2026-12-03; timing on a real phone NEEDS DEVICE). Mitigation: the de-duplicating mapping accepts either of each pair; P2 device test (1).
- **A write in the background handler does not finish before suspension.** Mitigation: the retry runs on the earliest notification (`FOCUS_OUT`); P2 device test (2); losing it only delays the save to the next write.
- **Back delivered twice on Android.** Mitigation: once-per-frame guard; transition lock rejects a second Back; P2 device test (3).
- **Desktop focus loss opens Pause** (if `FOCUS_OUT` fires on Windows, unverified). Mitigation: accepted for playtesting (sub-decision 3).
- **Touches under an overlay reach the table** if the backdrop does not consume touch events (touch-vs-GUI consumption is ADR-0007's, U6). Mitigation: recursive disable on the screen root plus the paused-command backstop (sub-decision 4).

## GDD Requirements Addressed

TR ids are the provisional ids of `architecture.md` § Technical Requirements Baseline
(`docs/architecture/tr-registry.yaml` is still `requirements: []`).

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| screen-flow-scene-manager.md | TR-screenflow-001: Screens (Title, World Map, Level, Collection) and at most one overlay; transitions table; illegal moves ignored (dev error) — rules 1, 2; AC1, AC3, AC16, AC17 | Decision 1–3: `ScreenHost` one screen, `OverlayHost` one overlay, data transitions table, `request()` returns false + log, dev stop |
| screen-flow-scene-manager.md | TR-screenflow-002: One transition at a time; input locked during fades — rule 4; AC6, AC27 | Decision 3: lock on request, unlock in `on_transition_finished()`; all triggers rejected while busy |
| screen-flow-scene-manager.md | TR-screenflow-003: Overlays pause the match; `pause_allowed` honoured — rules 5, 6, 7; AC7, AC14, AC25 | Decision 4: `is_paused()` flag read by MatchRunner; `set_pause_allowed(false)` locks and suppresses Pause/Back/background |
| screen-flow-scene-manager.md | TR-screenflow-004: Back mapping per screen; app background opens Pause in a Level — rules 6, 7; AC8, AC9, AC10, AC18, AC19 | Decisions 5–6: `on_back()`, `PlatformEvents`, `quit_on_go_back = false`, pause-when-ready during transitions; iOS via visible Back controls |
| screen-flow-scene-manager.md | TR-screenflow-005: Message queue waits behind overlays/transitions/Ending; `message_pending()`; withdraw on `save_recovered`, `message_withdrawn` — rules 1, 12; AC23, AC30, AC31 | Decision 9: FIFO queue, show condition, withdrawal of `not_saved` only, `progress_updated` never withdrawn |
| screen-flow-scene-manager.md | TR-screenflow-006: Loading failure returns to the previous screen with a message box — rule 11; AC13, AC29 | Decision 3: `on_cover_shown() -> bool` (match build), `on_screen_loaded() -> bool`, `on_load_failed()`, `load_failed` message; empty campaign = World Map `setup` failure |
| save-progress.md | TR-save-010: Retry once on app-to-background — rule 6, Interactions, AC22, AC34 | Decision 7: `SaveService.on_app_backgrounded()` called once per background episode, after Screen Flow |
| world-map-regions.md | TR-worldmap-003: Sequences skippable, never block; freeze on app background — rule 11; AC26 | Decisions 7–8: `WorldMapView` listens to `PlatformEvents`; `FreezableClock`; stays frozen while `message_pending()` |
| collection-upgrade-screens.md | Rule 8 and Edge Cases (2026-12-02): reveal freezes in the background, resumes on return, waits under a message box; AC29 | Decisions 7–8 (same mechanism as the World Map); Back during the reveal via `set_screen_back_handler()` (Screen Flow rule 6) |
| screen-flow-scene-manager.md | OQ7 (implementation of screens/overlays) and OQ9 (Back, quit-on-Back, iOS back swipe, background notification) | Decision 1 settles OQ7; Decision 6 settles OQ9 from P4 U5 |

## Performance Implications
- **CPU**: Negligible: `ScreenFlow` handles a few events per second; `PlatformEvents` a few per session. No per-frame cost beyond `FreezableClock.advance()` on two screens.
- **Memory**: One screen and at most one overlay instanced at a time (lower than Alternative 2).
- **Load Time**: Screen instancing and the Level build happen under the cover; Screen Flow AC22 (input-ready ≤ 0.6 s on the reference phone, target to confirm) measures it.
- **Network**: None.

## Migration Plan

No code exists; nothing to migrate. From the Vertical Slice, Mobile Platform Integration
replaces `PlatformEvents` behind the same three signals; no consumer changes.

**Rollback plan**: Every consumer depends on `ScreenFlow`'s interface and on three
`PlatformEvents` signals, not on the hosting scheme. Moving to Alternative 1 or 2 would replace
`ScreenHost` only; replacing the notification mapping touches `handle_notification()` only.

## Validation Criteria

- Screen Flow AC1–AC19, AC23–AC31 pass as unit/integration tests against `ScreenFlow` with a real `PointerInput` and a `SaveService` on `MemorySaveStorage`, driving host callbacks by hand.
- `PlatformEvents` unit tests: FOCUS_OUT then PAUSED → one `app_backgrounded`; FOCUS_OUT/FOCUS_IN alone (iOS resign-active) → one of each; two GO_BACK in one frame → one `back_requested`.
- An ordering test: Save Dirty from a failure, retry succeeds and raises a message in a running Level on `app_backgrounded` → Pause is the open overlay and the message waits behind it.
- World Map AC26 and Collection AC29 pass with `FreezableClock` (including the `progress_updated`-while-away case).
- P2 device checks (1)–(3) of Engine Compatibility pass on the reference-class Android phone; results recorded in `docs/engine-reference/godot/`.
- A grep gate in review: no `paused =` on the tree, no `change_scene_to`, no `NOTIFICATION_APPLICATION_` outside `PlatformEvents`.

## Related

- ADR-0001 (match clock; MatchRunner obeys `is_paused()`), ADR-0002 (composition root and wiring), ADR-0004 (transitions table and timing data), ADR-0005 (Save retry and messages), ADR-0007 (input lock, Back/Pause keys, UI-before-world), ADR-0008 (message text keys), ADR-0010 (`progress_updated` payload), ADR-0011 (export keeps `quit_on_go_back`).
- `design/gdd/screen-flow-scene-manager.md`, `save-progress.md`, `world-map-regions.md`, `collection-upgrade-screens.md`, `menus-screens.md`, `level-state-match-flow.md`.
- `docs/architecture/architecture.md` (AD-5; § API Boundaries; § Data Flow 3).

## Decisions taken (2026-12-03, user)

Every recommendation was accepted (decisions file D0); D3 adds the shared message payload.

1. **Transitions table and fades** — (a) JSON table `assets/data/ui/screen_flow.json` through ADR-0004's typed loader; fades in `assets/data/ui/screen_flow.tres`.
2. **How frozen moments keep time** — (a) a shared `FreezableClock` (zero delta while frozen and on the first frame back).
3. **Desktop focus loss** — (a) same mapping as phones: `FOCUS_OUT` on Windows opens Pause and freezes sequences.
4. **Backstop against table input under an overlay** — (a) overlay backdrop consumes presses and `MatchSession` also drops player commands while `is_paused()`.
5. **Background during an overlay's close fade in a Level** — (a) "pause when ready": reopen Pause when the fade ends.
6. **Collection Back during the reveal** — (a) `ScreenFlow.set_screen_back_handler(Callable)`, cleared on every screen change.
7. **One-time message payload (D3, cross-ADR)** — `message_raised(id, {text_key: StringName, args: Dictionary})`; Save picks the key, Screen Flow queues it unchanged, Menus formats (Decision 9).
