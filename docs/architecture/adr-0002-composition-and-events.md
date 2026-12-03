# ADR-0002: Composition root, dependency injection, signals and the per-step event buffer

## Status
Proposed

## Date
2026-12-03

## Last Verified
2026-12-03 — against `docs/architecture/architecture.md` (v1, 2026-12-02), the 20 Approved MVP GDDs (by section) and `docs/engine-reference/godot/` (4.7, P4 results of 2026-12-03).

## Decision Makers
User (AD-2, decided 2026-12-02; sub-decisions 1–8 and the cross-ADR message payload and init order, decided 2026-12-03 — see § Decisions taken); drafted by technical-director.

## Summary
Tower War's services must reach each other without global state so that the GDDs' direction rules (Save calls no system, the wallet calls only Save, Screen Flow calls only Input's lock and Save's delete, Input calls nobody) hold structurally and every service is unit-testable with fakes. One `AppRoot` composition root builds every service in a fixed order and injects each one's collaborators through its constructor; services talk outside the match step by typed, synchronous signals that `AppRoot` connects; inside the step the sim uses ordered direct calls; and the sim publishes presentation-facing events through a per-step `SimEvents` buffer drained once per rendered frame. No gameplay autoloads and no global event bus.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | Core (scripting / object model) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH for GDScript-language items (4.5 `@abstract`, 4.7 typed-return overrides, both verified); LOW for the object model used (`Node`, `RefCounted`, `Signal`, `Callable`, unchanged in the 4.4–4.7 breaking-change tables) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/core-platform.md` (Frame order), `verification/2026-12-03-p4/report.md` (U18) |
| **Post-Cutoff APIs Used** | `@abstract` classes/methods (4.5, verified); explicit `return` in typed-return overrides (4.7, verified); rest-parameter lambdas `func(...args)` for test signal spies (verified on 4.6.1, `current-best-practices.md`) |
| **Verification Required** | (V1) `Node.process_priority` orders `_process` across unrelated branches of the tree on 4.7.2; (V2) signal emission is synchronous with default connect flags and a handler runs before `emit()` returns; (V3) connections whose target `Node` is freed are removed (no error on the next emit); (V4) children's `_ready` runs before the parent's. All four verified on 4.7.2 by headless probe (2026-12-03, engine-check report): V1 priority order holds across branches; V2 synchronous; V3 removed on free() (a queue_free()'d view is still called until end of frame; a lambda that does not use self is NOT removed); V4 child-first. |

### Engine APIs used

| API | Version risk | Verified where |
|---|---|---|
| `signal name(arg: Type)` declarations; `Signal.connect(callable)`, `Signal.emit()` | LOW | `deprecated-apis.md` (string `connect("sig", obj, "method")` deprecated → `signal.connect(callable)`) |
| `Callable`, `Callable.bind()` | LOW | Not in reference (unchanged 4.0–4.7 per breaking-changes tables) — unverified, LOW |
| `@abstract class_name …` / `@abstract func …` | HIGH (4.5) | `current-best-practices.md` § GDScript (4.5+); `breaking-changes.md` 4.4→4.5 |
| Typed-return override needs explicit `return` | HIGH (4.7) | `breaking-changes.md` 4.6→4.7; `current-best-practices.md` § GDScript (4.7) |
| Lambdas capture locals by value; `func(...args)` connects to any signal | MEDIUM | `current-best-practices.md` § GDScript (4.5+) |
| `RefCounted` services, `Node` hosts | LOW | `architecture.md` § API Boundaries (present in 4.3, unchanged 4.4–4.7) |
| `Node._ready()`, `Node._process(delta)` | LOW | `modules/core-platform.md` § Frame order (`_input`/`_unhandled_input` → physics → `_process` → render; P4 U18 verified) |
| `Node.process_priority` | LOW | Verified 4.7.2 — V1 (headless probe, 2026-12-03) |
| Child-before-parent `_ready` | LOW | Verified 4.7.2 — V4 (headless probe, 2026-12-03) |
| Auto-disconnect on target free | LOW | Verified 4.7.2 — V3 (on `free()`; see guideline 15 for `queue_free()`) |
| `PackedScene.instantiate()` (screens get `setup()` before `add_child`) | LOW | `deprecated-apis.md` (`instance()` → `instantiate()`) |
| `PackedInt32Array` (SimEvents storage, sub-decision 3) | LOW | `current-best-practices.md` § GDScript (4.7): element writes skip the property setter — harmless, the buffer has no setter |
| No autoloads: also keeps the parse check usable | — | `current-best-practices.md`: `--check-only -s <file>` exits 1 on valid code that names an autoload |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None. This is the wiring every other ADR plugs into. |
| **Enables** | ADR-0001 (the `MatchContext` it receives and the `SimEvents` contract it fills), ADR-0003 (Screen Flow's signals and the `PlatformEvents` connections), ADR-0004 (loaded records injected, never read from globals), ADR-0005 (Save's signals and its no-callee direction rule), ADR-0006 (views' `setup(services)` and the per-frame event drain), ADR-0007 (Input's direction rule and provider injection), ADR-0008 (`Strings` injected into views), ADR-0010 (army services' constructors and `profile_reset` wiring) |
| **Blocks** | Every story that constructs, wires or tests a service; the Foundation epic's `AppRoot` / root-scene story; any Presentation story (views depend on `setup(services)`) |
| **Ordering Note** | Should be Accepted before or together with ADR-0001: the sim's outbound channel and its injected context are defined here, the step order there. ADR-0003 must raise `start_requested` when the transition to a Level begins — under the cover, before the Level screen is instanced and `LevelView.setup()` runs (`ScreenFlow.on_cover_shown()`) — so the match exists when the Level scene is set up; a build failure takes the load-failure path (see Implementation Guidelines 12). |

## Context

### Problem Statement
Twenty GDDs define about thirty services with explicit direction rules ("Save & Progress never calls another system", "the wallet calls Save & Progress and nothing else", "Input never calls another system by name", Screen Flow's two exceptions). Godot's default way of sharing services — autoload singletons — makes every service reachable from everywhere, so those rules would be conventions only, and tests would share global state. The match also needs a deterministic order for same-step consequences (Troop Marching rule 12), which an implicitly ordered event bus cannot give. The decision is needed now because every Foundation story constructs or wires a service.

### Constraints
- Coding standard: "All public methods must be unit-testable (dependency injection over singletons)"; gameplay values data-driven.
- AD-5 (ADR-0003): one persistent root scene; services outlive screen changes without autoloads; `SceneTree.paused` unused.
- AD-1 (ADR-0001): `MatchRunner._process(delta)` drives `MatchSim.step()`; views draw the latest completed step, no interpolation.
- Main thread only (architecture.md § Data Flow).
- Solo/indie scope: the mechanism must stay small — no DI framework or addon.

### Requirements
- Every direction rule in the GDDs is visible in a constructor signature.
- Every service can be built in a headless unit test with fakes for its collaborators and for engine adapters (storage, clock, log, platform events).
- Events that a GDD says arrive "in the same frame" or "during the call" do so.
- A frame that runs two steps shows both steps' presentation events; flash gaps count steps (Level HUD).
- Initialisation follows architecture.md § Data Flow 5.

## Decision

**One composition root, constructor injection, typed synchronous signals between services, ordered direct calls inside the step, one per-step `SimEvents` buffer for presentation.** (AD-2, decided 2026-12-02.)

1. **`AppRoot`** is the script of the persistent root scene (AD-5). In `_ready` it builds every app-lifetime service once, in the order of § Initialisation order below, holds them in one `Services` record, and connects every service-to-service signal. It is the only place that constructs a service or connects two services. The building and wiring logic sits in a `RefCounted` `Composition` that `AppRoot` calls with the engine-facing adapters, so an integration test can build the whole graph headless with fakes (the `AppRoot`/`Composition` split is an implementation guideline; who connects signals is sub-decision 7).
2. **Constructor injection.** A service receives in `_init(...)` exactly the collaborators its GDD lets it call, typed, plus its loaded data record and a `Log`. It never constructs another service, never looks one up (no `get_node("/root/…")`, no groups, no `Engine.get_singleton`, no `static var` holding an instance) and never opens a data file. A direction rule is therefore a constructor signature: `SaveService._init(storage, clock, log)` has nothing to call; `Wallet._init(save, economy, log)` can call only Save.
3. **Core-defined interfaces implemented above** (`HitTestProvider`, `LevelSource`, `UnitProvider`, `LaunchPolicy`, `RaceModifiers`, `ScoreKeeper`) are `@abstract` `RefCounted` classes; the implementer is injected (`AppRoot` for app-lifetime ones; `MatchSession` via `MatchContext` per match). A test fake is a subclass.
4. **Signals between services** are declared with typed parameters, past-tense names (`project.yaml` naming), connected with `signal.connect(callable)` and default flags (synchronous). `CONNECT_DEFERRED` and string connects are not used. A service exposes its reactions as public `on_<event>()` handler methods; `AppRoot` connects producer signals to them (decided 2026-12-03, user, sub-decision 7). No listener may depend on the order in which other listeners of the same signal run; where two consumers need an order, the producer makes ordered calls or relays the event after its own update (sub-decision 4).
5. **Inside the step, ordered direct calls.** `MatchSim` calls its systems in the phase order of ADR-0001 and dispatches capture consequences as ordered calls (Troop Generation → Keep Levels → Rope Links → Rival AI → `ScoreKeeper`). Sim systems declare no signals. The one signal raised during a step is Input's `cut_swiped` from phase −1 (Input cannot name the sim, its direction rule); its single listener, `MatchSession`, only appends to the queue phase 0 applies on the same step (AD-7). No sim state changes in a signal handler.
6. **`SimEvents`**: every presentation-facing event (`rope_tied`, `rope_cut`, `tie_refused`, `pawn_clashed`, `keep_hit`, `keep_reinforced`, `keep_captured`, `level_rose`, `level_dropped`, troops gained, `pawn_lost`, `match_ending`, `match_won`/`match_lost`, …; the list is ADR-0001's) is appended with its step number to one buffer owned by `MatchSim`. It is drained **once per rendered frame, by one Presentation owner** (`LevelView`, the Level scene's root), after the frame's steps, and handed in a fixed order to `TableView` then `HudScreenLayer` (decided 2026-12-03, user, sub-decision 1). Views never call `drain_events()` themselves. The buffer is presentation's only: Core and Feature services never read it (`StarsRewards` counts `keeps_lost` from `ScoreKeeper.on_captured`, an ordered call); `MatchSession` learns of the deciding step by an ordered call after each step (sub-decision 2).
7. **Views** (screens, overlays, Level scene views) are not services. Every view has `setup(services: Services, payload: Dictionary) -> bool` (ADR-0003 Decision 3; architecture.md § Presentation, extended with the payload and a ready result): `ScreenHost`/`OverlayHost` call it on a screen or overlay before adding it to the tree, and `LevelView` calls it on its child views (`TableView`, `HudScreenLayer`, ADR-0006) with the same arguments. `false` means the view cannot load and goes through Screen Flow's load-failure path (`on_load_failed()` → previous screen + `load_failed` message). Presentation configs (`HudConfig` …, ADR-0004) reach a view through `Services`, never through the payload, which carries only the request's data (e.g. `level_id`). Non-view Level nodes (`MatchRunner`, ADR-0001) keep their own typed `setup`. A view reads the getters and calls the requests its GDD's Interactions table names, and may connect its own methods to service signals; it never constructs a service or holds one past its own lifetime.
8. **Derive, don't store** (TR-worldmap-001). Derived models (`WorldMapModel`) are stateless services holding only references to their sources (`SaveService`, `CampaignData`); `derive()` recomputes on every call and nothing is cached between calls or persisted.
9. **No gameplay autoloads, no global event bus.** `project.godot` has no `[autoload]` entry for anything under `res://src/`; editor/test tooling autoloads from `addons/` are allowed only if they hold no game state.

### Initialisation order (`AppRoot._ready`)
This is the project's one numbered init list (decided 2026-12-03, user): ADR-0003, ADR-0005, ADR-0008 and ADR-0010 cite these step numbers and must not restate a different order. It follows architecture.md § Data Flow 5 except where gaps G4 and G5 required a change; constructions it leaves implicit are placed explicitly (marked ▲).

1. ▲ `BuildInfo.from_engine()` first (ADR-0011: the one `OS.is_debug_build()` read; `Strings`' `strict` flag and `DataPolicy`'s mode come from it); `Log`; ▲ `DataPolicy` (STRICT when `BuildInfo.is_debug`, ADR-0004) and the init `DataReport` that steps 1–4 share; `Strings` (its `StringKeys` check runs here, before `DataLoader`, ADR-0008; a missing key is an ERROR finding in that report), clock `Callable`. `PlatformEvents`, `InputAdapter`, `ScreenHost`, `OverlayHost`, `EndOfFrame` are child nodes, already `_ready` (V4).
2. `DataLoader` loads the global tuning records (ADR-0004), including Save's tuning `assets/data/tuning/save.json` (`SaveTuning`, ADR-0005) and Screen Flow's transitions table and timings (ADR-0003), and the presentation configs (`HudConfig`, `MenusConfig`, `CollectionConfig`, `WorldMapConfig` via `DataLoader.load_presentation`, ADR-0004) that go into `Services`. ▲ Then the `SaveStorage` is built from that tuning (`FileSaveStorage.new(root, save_tuning, clock)`; a test's `MemorySaveStorage`) — Save's tuning is always loaded before the storage exists.
3. UAT-2: `RaceTable` (the Factions data record, `factions.json`, ADR-0010) and `UnitRoster` data; `currencies_economy.json` and its shipped baseline parsed and typed into `EconomyData` (types only, no invariant check yet: E1, E2, E4, E5 read the loaded campaign, gap G4).
4. `CampaignData.load_all()`; then ▲ `EconomyFacts` built; ▲ `EconomyData.validate` (E3, E1, E2, E4, E5, Currencies & Economy rule 11); ▲ Faction Collection `FC-C1` (log-only); ▲ Unit Cards `UC-C1…UC-C4` (ADR-0010 § Economy invariants); then ▲ `policy.conclude(report)` once, over every finding of steps 1–4 (ADR-0004): `false` ends `_ready` here — steps 5–9 never run, Save is never built, read or written, Screen Flow never starts, and `DataErrorView` lists the findings.
5. `SaveService.new(storage, clock, log)`; ▲ `PointerInput` and `ScreenFlow` constructed and **`message_raised`/`save_recovered` connected to `ScreenFlow` now**, before the profile loads (sub-decision 8; gap G5); ▲ `Wallet`, `StarsRewards`, `RaceCollection`, `UnitCards`, `Factions`, then (UAT-2) the `UnitProvider` `RaceUnitProvider(factions, roster)` (ADR-0010) constructed in that order, each after the collaborators its `_init` takes (ADR-0010 Key Interfaces; they read nothing yet); registrations with Save: known ids, goal names, migration steps (v1→v2 … v4→v5, ascending, each bound to the validated data of step 4).
6. `save.load_settings()`, `save.load_profile()`; each one-time message lands in `ScreenFlow`'s queue as `message_raised(id, {text_key, args})` (§ Signal wiring).
7. Block owners call `load_block()` in this fixed order: ▲ `Wallet`, `UnitCards`, `RaceCollection`, `StarsRewards`; each reports again only if it corrected anything.
8. ▲ `WorldMapModel`, ▲ `MatchSession`, ▲ `CollectionBadge` (sub-decision 5); `Services` record filled; `ScreenHost`/`OverlayHost` given `Services`; the remaining signals connected (§ Signal wiring).
9. `screen_flow.start()` → Title; queued messages show over it one at a time.

Per match (on `start_requested`): in STRICT mode `MatchSession` first calls `reload_tuning(report)` (ADR-0004 sub-decision 3; the bound `Composition.reload_tuning` that `AppRoot` gives it only in STRICT mode), then `policy.conclude(report)`, and takes the match tuning from the returned `TuningSet`; in LENIENT mode it uses the app-start tuning. It then asks `LevelSource.level(id)`, builds `MatchContext` (tuning, `UnitProvider` (`RaceUnitProvider` in UAT-2, ADR-0010), `LaunchPolicy`, `RaceModifiers`, `ScoreKeeper`, `PointerInput`, a fresh `SeededStream`; `profiler` stays null, ADR-0009) and calls `MatchSim.build(record, ctx)`; registers `RopeLinks` as `PointerInput`'s provider; on `match_quit` or a new start it calls `discard()` and clears the provider.

### Frame order (decided 2026-12-03, user, sub-decision 1)
`process_priority` bands (lower runs first; V1): `AppRoot` −100 → `pointer_input.frame_update()`; `MatchRunner` 0 → steps (each followed by `match_session.after_step()`); `LevelView` 100 → one `drain_events()`, present to views; `EndOfFrame` 1000 → `save.end_of_frame()`. Input events are delivered before all `_process` calls (U18, verified).

### Architecture Diagram

```
 Root scene (persistent, AD-5)
 AppRoot (Node, prio −100) ── builds ──► Services (RefCounted record, app lifetime)
   ├─ PlatformEvents (Node) ─signals─┐       log, strings, save, screen_flow, pointer_input, campaign,
   ├─ InputAdapter (Node) ─push_event┼─►    wallet, world_map, match_session, [stars, roster, factions,
   ├─ ScreenHost / OverlayHost ◄─────┤       cards, collection, collection_badge], platform
   │     └─ view.setup(services, payload) -> bool
   └─ EndOfFrame (Node, prio 1000) → save.end_of_frame()

 Signals (typed, synchronous, connected by AppRoot):
   SaveService ──message_raised(id, {text_key, args}) / save_recovered──► ScreenFlow   (connected at init step 5)
   SaveService ──profile_reset──► Wallet, UnitCards, RaceCollection, StarsRewards   (no order dependence)
   ScreenFlow ──start_requested / match_quit──► MatchSession
   PointerInput ──tie_released / cut_tapped / cut_swiped──► MatchSession ──► MatchSim.queue_player
   PointerInput ──back_pressed / pause_pressed──► ScreenFlow.on_back() / on_pause_pressed()
   PlatformEvents ──back_requested──► ScreenFlow.on_back()
   PlatformEvents ──app_backgrounded──► AppRoot handler: ScreenFlow.on_app_backgrounded(), then SaveService.on_app_backgrounded()
   PlatformEvents ──app_backgrounded / app_foregrounded──► WorldMapView, CollectionScreen (self-connected)
 Direct calls allowed downward only: ScreenFlow → PointerInput.lock/unlock, SaveService.delete_progress;
   Wallet → SaveService; MatchSession → MatchSim, SaveService, ScreenFlow, ScoreKeeper; views → getters/requests.

 Level scene (per match)
   MatchRunner (prio 0): while due: sim.step(); session.after_step()
       MatchSim.step(): phase −1 … 7, ordered direct calls; appends (step, kind, args) to SimEvents
   LevelView (prio 100): batch = sim.drain_events()  (once) → TableView.present(view, batch) → HudScreenLayer.present(view, batch, rendered_dt)
```

### Key Interfaces

```gdscript
## Script of the persistent root scene. Builds and wires every app-lifetime service once.
## The only class that constructs services or connects one service's signal to another.
class_name AppRoot extends Node
func _ready() -> void                 # Initialisation order steps 1–9
func _process(_delta: float) -> void  # process_priority FRAME_START: pointer_input.frame_update()

## Engine-free builder AppRoot delegates to; integration tests call it with fakes.
class_name Composition extends RefCounted
## Runs init steps 1–8 and returns the services, or null when DataPolicy.conclude() returned false at
## the end of step 4 (ADR-0004; nothing after step 4 runs). Its only connections are step 5's
## (SaveService.message_raised / save_recovered → ScreenFlow), made before load_profile(); wire() connects the rest.
static func build(env: CompositionEnv) -> Services
## Connects every service-to-service signal listed in ADR-0002 § Signal wiring.
static func wire(s: Services) -> void
## STRICT hot reload (ADR-0004 sub-decision 3): re-runs init step 2's tuning parse and every cross-file
## check in the fixed order into report; returns the typed tuning records and a fresh LevelCheckContext.
## AppRoot gives MatchSession Composition.reload_tuning.bind(env) in STRICT mode only.
static func reload_tuning(report: DataReport, env: CompositionEnv) -> TuningSet

## Engine-facing collaborators, supplied by AppRoot (real) or a test (fakes).
class_name CompositionEnv extends RefCounted
## (tuning: SaveTuning) -> SaveStorage. Called at init step 2, after save.json is loaded:
## AppRoot binds FileSaveStorage.new(root, tuning, clock); tests return a MemorySaveStorage.
var make_storage: Callable
var clock: Callable             # () -> int, Unix seconds for saved_at
var log: Log                    # Log | MemoryLog (asserts "is logged" ACs)
var platform: PlatformEvents    # the root-scene node, or an un-parented instance in tests
var data: DataSource            # file-backed | in-memory fixtures (ADR-0004)

## Typed record of app-lifetime services handed to views. Not a locator: services never receive it.
class_name Services extends RefCounted
var log: Log
var strings: Strings
var platform: PlatformEvents
var save: SaveService
var screen_flow: ScreenFlow
var pointer_input: PointerInput
var campaign: CampaignData
var wallet: Wallet
var world_map: WorldMapModel
var match_session: MatchSession
# Presentation configs (ADR-0004 `ui/*.tres`, loaded at init step 2; STRICT: refreshed by AppRoot's
# refresh_presentation before each screen/overlay setup(), ADR-0004; views read them at open, Decision 7)
var hud_config: HudConfig
var menus_config: MenusConfig
var collection_config: CollectionConfig
var world_map_config: WorldMapConfig
# UAT-2 (null in a UAT-1 build; UAT-1 defaults live in Core)
var stars: StarsRewards
var roster: UnitRoster
var factions: Factions
var cards: UnitCards
var collection: RaceCollection
var collection_badge: CollectionBadge

## Frame-order bands (engine ordering, not gameplay values).
class_name FrameOrder
const FRAME_START := -100
const STEP := 0
const PRESENT := 100
const FRAME_END := 1000

## Direction rules as constructors (bodies elsewhere; signatures are the contract).
# SaveService._init(storage: SaveStorage, clock: Callable, log: Log)          # calls no system
# Wallet._init(save: SaveService, economy: EconomyData, log: Log)             # calls only Save
# ScreenFlow._init(input: PointerInput, save: SaveService, transitions: TransitionTable, log: Log)
#     # calls only input.lock()/unlock() and save.delete_progress(); built at init step 5
# PointerInput._init(tuning: InputTuning, log: Log)                           # calls only its HitTestProvider
# WorldMapModel._init(save: SaveService, campaign: CampaignData)              # stateless derivation
# MatchSession._init(levels: LevelSource, save: SaveService, flow: ScreenFlow,
#                    input: PointerInput, providers: MatchProviders, policy: DataPolicy,
#                    reload_tuning: Callable, log: Log)   # reload_tuning: (report: DataReport) -> TuningSet; empty Callable in LENIENT
#     # providers: tuning + UnitProvider, LaunchPolicy, RaceModifiers, ScoreKeeper (UAT-1 defaults);
#     # its exact shape is ADR-0001's MatchContext

## Handlers AppRoot connects (names proposed; owning ADRs may rename).
# SaveService.on_app_backgrounded() -> void                 # retry once if Dirty from a failure (ADR-0003/0005)
# ScreenFlow.on_message_raised(id: StringName, payload: Dictionary) -> void   # payload {text_key, args}, queued unchanged
# ScreenFlow.on_save_recovered() -> void
# ScreenFlow.on_back() -> void / on_pause_pressed() -> void / on_app_backgrounded() -> void   # ADR-0003
# Wallet.on_profile_reset() -> void                         # re-read block(&"wallet"); no currency_changed
# MatchSession.on_start_requested(level_id: String) -> void
# MatchSession.on_match_quit() -> void
# MatchSession.on_tie_released(from_keep: int, to_keep: int) -> void
# MatchSession.on_cut_tapped(rope_id: int) -> void
# MatchSession.on_cut_swiped(rope_id: int, t: float) -> void   # during phase −1: enqueue only
# MatchSession.after_step() -> void                         # called by MatchRunner after each step() (sub-decision 2)

## Every screen, overlay and Level-scene view (Decision 7; ADR-0003 Decision 3).
## Called before add_child; payload = the ScreenFlow request's payload (e.g. {level_id}).
## Returns false when the view cannot load (load-failure path: on_load_failed()).
# func setup(services: Services, payload: Dictionary) -> bool

## Per-frame presentation input (sub-decisions 1 and 3).
class_name SimEventBatch extends RefCounted
## Number of events drained this frame, in append order (step ascending, then phase order).
func size() -> int
## Step number the event was raised on.
func step(i: int) -> int
## Event kind, a SimEventKind value (enum owned by ADR-0001).
func kind(i: int) -> int
## Integer argument 0–3 (keep id, rope id, owner, amount …; meaning per kind, ADR-0001).
func arg(i: int, slot: int) -> int

# MatchSim.drain_events() -> SimEventBatch   # (architecture.md: Array[SimEvent]; see sub-decision 3)
# TableView.present(view: MatchView, batch: SimEventBatch) -> void
# HudScreenLayer.present(view: MatchView, batch: SimEventBatch, rendered_dt: float) -> void
#     # rendered_dt: the frame delta while ScreenFlow.is_paused() is false, else 0 (ADR-0006; TR-hud-004)
```

### Signal wiring (connected by `AppRoot`/`Composition.wire`)

| Signal | Producer → handler | Note |
|---|---|---|
| `message_raised(id: StringName, payload: Dictionary)`, `save_recovered` | SaveService → ScreenFlow `.on_message_raised(id, payload)`, `.on_save_recovered()` | Connected at init step 5, before `load_profile()` (sub-decision 8). One payload shape for every one-time message (decided 2026-12-03, user): `{text_key: StringName, args: Dictionary}`, e.g. `{text_key: &"msg_progress_updated_gold", args: {gold: 300}}`. Save picks the key (ADR-0005), Screen Flow queues it unchanged (ADR-0003), Menus only formats it with `Strings.text(text_key, args)` (ADR-0008) |
| `profile_reset` | SaveService → Wallet, UnitCards, RaceCollection, StarsRewards `.on_profile_reset()` | Independent listeners; no order assumed |
| `start_requested(level_id)`, `match_quit` | ScreenFlow → MatchSession | |
| `screen_changed`, `overlay_opened`, `overlay_close_requested` | ScreenFlow → ScreenHost, OverlayHost (Audio later) | `overlay_close_requested` starts the close fade (ADR-0003 Decision 3) |
| `tie_released`, `cut_tapped`, `cut_swiped` | PointerInput → MatchSession | `cut_swiped` arrives inside phase −1 |
| `back_pressed`, `pause_pressed` | PointerInput → ScreenFlow `.on_back()`, `.on_pause_pressed()` (ADR-0003) | HUD's Pause button calls `screen_flow.on_pause_pressed()` directly (a request, allowed) |
| `back_requested` | PlatformEvents → ScreenFlow `.on_back()` | Android only |
| `app_backgrounded` | PlatformEvents → one `AppRoot` handler that calls `screen_flow.on_app_backgrounded()` then `save.on_app_backgrounded()` | Ordered calls, never connection order (guideline 8; ADR-0003 Decision 7) |
| `app_backgrounded`, `app_foregrounded` | PlatformEvents → WorldMapView, CollectionScreen | Views self-connect for freezes (ADR-0003 Decision 8); Screen Flow does nothing on foreground |
| `overlay_closed(kind)` | Menus overlay → ScreenFlow `on_overlay_closed` only | Connected by OverlayHost per overlay instance; no screen listens to it (sub-decision 4) |
| `overlay_dismissed(kind)`, `message_withdrawn`, `pause_state_changed` | ScreenFlow → views, MatchRunner | Self-connected in `setup()`; `overlay_dismissed` is emitted by `on_overlay_closed()` after the queue update and is what World Map and Collection listen to (sub-decision 4) |
| `currency_changed`, `card_upgraded`, `race_unlocked`, `active_race_changed` | Army services → views | Self-connected in `setup()`; synchronous (Collection rule 12: "during the call") |

### Implementation Guidelines
1. Only `AppRoot`/`Composition` may construct an app-lifetime service or connect one service's signal to another's handler. Only `MatchSession` constructs per-match objects (`MatchSim`, `MatchContext`, `SeededStream`).
2. A service must receive every collaborator through `_init`; it must never use autoloads, `get_node` paths to the root, groups, `Engine` singletons of its own, or `static var` state to find another service.
3. A service's constructor must list only collaborators its GDD's direction rule allows; adding one is an architecture change reviewed against this ADR.
4. `SaveService` must never hold a reference to another game service; everything it tells others is `message_raised`, `save_recovered` or `profile_reset` (TR-save-008). Migration steps are registered `Callable`s on pure functions, not services.
5. `Wallet` must call only `SaveService.report_block(&"wallet", …)` and `block(&"wallet")`; it reaches buyers and screens only through `currency_changed` (TR-economy-002).
6. `ScreenFlow` must call only `PointerInput.lock()/unlock()` and `SaveService.delete_progress()`; everything else it says is a signal. `PointerInput` must call only its injected `HitTestProvider`.
7. Signals must be connected with `signal.connect(callable)` to a method of the listener (never a lambda: a lambda that does not reference self is not disconnected when its view is freed — verified 4.7.2) and default flags; never `CONNECT_DEFERRED`, never string connects.
8. A listener must not assume it runs before or after another listener of the same signal.
9. Sim systems must not declare or emit signals; they append to `SimEvents`. No code outside `MatchSim` may append to it; only `LevelView` may drain it, once per frame.
10. Every gameplay number and player-facing string must reach code through an injected record (`DataLoader`, ADR-0004) or `Strings` (ADR-0008) — never a literal (TR-cross-001). Engine-ordering constants (`FrameOrder`) are not gameplay values.
11. Derived models must not cache or persist derived state (TR-worldmap-001).
12. ADR-0003 must raise `start_requested` when the transition to a Level begins — from `ScreenFlow.on_cover_shown()`, under the cover, before `ScreenHost` instances the Level screen and calls `LevelView.setup()` — so `MatchSession` has built the match when `setup()` runs. A build failure is reported with `ScreenFlow.on_load_failed()` (previous screen + `load_failed` message); the Level is then never instanced.
13. Tests must build services with fakes: `MemorySaveStorage`, a fixed clock `Callable`, `MemoryLog`, an un-parented `PlatformEvents`, `@abstract`-interface subclasses for providers; signal spies use the verified `func(...args)` + Dictionary pattern. Unit tests call `on_<event>()` handlers directly; one integration test (`tests/integration/composition/`) builds and wires the full graph with `Composition`.
14. A view connected to a service signal must be freed by its host when it leaves; a test asserts no connection to a freed view remains (V3).
15. A view freed with `queue_free()` still receives service signals until the end of that frame (verified 4.7.2); its handlers must not assume it is still shown.

## Alternatives Considered

### Alternative 1: Autoload singletons for services
- **Description**: Save, ScreenFlow, Wallet etc. registered as autoloads, reached by name from anywhere.
- **Pros**: Idiomatic Godot; no wiring code; services survive scene changes.
- **Cons**: Global state shared between tests; direction rules unenforceable (any script can call `SaveService`); the parse check fails on scripts naming an autoload (`current-best-practices.md`).
- **Rejection Reason**: Rejected by the user in AD-2 — global state in tests, direction rules unenforceable.

### Alternative 2: Global event bus
- **Description**: One object with every game signal; producers emit, consumers connect, nobody holds references.
- **Pros**: Loose coupling; little wiring.
- **Cons**: Implicit listener order; same-step capture consequences need an explicit order (Troop Marching rule 12); who-calls-whom disappears from the code, so direction rules cannot be checked.
- **Rejection Reason**: Rejected by the user in AD-2 — implicit listener order.

### Alternative 3: Signals inside the step instead of ordered calls
- **Description**: Sim systems emit `keep_captured` etc. and other systems listen.
- **Pros**: Uniform event model.
- **Cons**: Same-step order would depend on connection order (not a documented guarantee); determinism (TR-levelstate-006) harder to prove.
- **Rejection Reason**: Contradicts AD-2's "ordered direct calls inside the step".

## Consequences

### Positive
- Direction rules are visible in constructors and reviewable in one file (`Composition`).
- Every service is headless-testable with fakes; no test shares state with another.
- Same-step consequences are explicit and deterministic; presentation sees every step's events even when a frame runs several steps.
- No autoloads keeps the framework's parse check usable on every script.

### Negative
- Wiring code to maintain: every new service or signal touches `Composition`.
- `Services` handed to views is a wide record; GDScript cannot hide fields, so "a view uses only what its GDD names" is a review rule, not a compiler rule.
- Signal parameter types are a declaration, not a check: emit() accepts any payload (verified 4.7.2); only a typed handler parameter rejects it, with an ERROR log and the handler skipped. Handlers declare typed parameters; payload correctness rests on tests.
- One more indirection for presentation: views get events from `LevelView`, not from the sim.

## Risks
- **Frame-order assumption (V1) fails on a later engine version** (verified on 4.7.2) → fall back to `AppRoot._process` calling the frame's stages explicitly (sub-decision 1, option B).
- **Listener-order dependence creeps in** (e.g. a screen reading `message_pending()` before ScreenFlow updated its queue) → guideline 8 and the relay of sub-decision 4; a review checklist item.
- **SimEvents allocation cost at 600 pawns** (clash/hit events scale with pawns) → packed `SimEventBatch` (sub-decision 3); measured in the P2 spike against ADR-0009's step budget.
- **Leaked connections to freed views** (V3) → views connect methods, not lambdas; a test per host.
- **`Services` grows into a locator** → services never receive it (guideline 2); reviewed in `/code-review`.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| all GDDs (TR-cross-001) | Gameplay values data-driven; strings in one strings file (Currencies & Economy rule 11 "no code states one of these numbers"; Menus & Screens rules 10, 13; Collection & Upgrade Screens rules 16, 18) | Values reach code only as injected loaded records; `Strings` injected via `Services`; no service opens a file (guidelines 2, 10) |
| save-progress.md (TR-save-008) | Interactions "Direction rule. Save & Progress never calls another system"; rule 14 messages are events; rule 14 `save_recovered`; rule 11 `profile_reset` | `SaveService._init(storage, clock, log)` has no service to call; three signals wired by `AppRoot` to ScreenFlow and the four block owners (guideline 4) |
| currencies-economy.md (TR-economy-002) | Interactions "The wallet calls Save & Progress and nothing else"; rule 11 amounts from data; rule 13 `currency_changed`; rule 14 re-read on `profile_reset`, no event | `Wallet._init(save, economy, log)`; `on_profile_reset()` wired by `AppRoot`; screens self-connect to `currency_changed` (guideline 5) |
| collection-upgrade-screens.md (TR-colscreens-001, event wiring) | Rule 8 reveal waits for `overlay_closed` and `message_pending()` false; rule 12 `card_upgraded` "during the call … the frame of the tap"; rules 13–14 redraw from four events; Interactions direction rule | View receives `Services` in `setup()`; synchronous default-flag signals keep "same frame"; ScreenFlow relays the close after updating its queue (sub-decision 4); `collection_badge()` lives app-long (sub-decision 5, rule 15) |
| world-map-regions.md (TR-worldmap-001, principle only) | Rule 2 "Node states are derived, never stored", on every open and after own records | `WorldMapModel` is a stateless service; `derive()` recomputes every call (guideline 11). Stories carry the rest. |
| screen-flow-scene-manager.md (TR-screenflow-*, ADR-0003) | Dependencies "Direction rule": only `lock()/unlock()` and `delete_progress()` | `ScreenFlow._init(input, save, transitions, log)`; everything else a signal (guideline 6) |
| touch-mouse-input.md (TR-input-*, ADR-0007) | Interactions "Input never calls another system by name" | `PointerInput` holds only its injected `HitTestProvider`; `cut_swiped` in phase −1 only enqueues (Decision 5) |
| level-hud.md, troop-marching-clashes.md rule 12 (ADR-0001/0006) | Same-step capture order; a frame with two steps shows both steps' events | Ordered calls in the step; `SimEvents` per step with step numbers, drained once per frame (Decision 5, 6) |

## Performance Implications
- **CPU**: Signal emission and direct calls are negligible next to the 16.6 ms frame. `SimEvents` append/drain is the one per-step cost that scales with pawns; budgeted under ADR-0009's step budget and measured in the P2 spike.
- **Memory**: One `Services` record and ~25 service objects for the app run; the packed `SimEventBatch` reuses its arrays (no per-event allocation).
- **Load Time**: Initialisation is the data load and save read of ADR-0004/0005; wiring adds microseconds.
- **Network**: None.

## Migration Plan
No service code exists yet (`src/gameplay/troop_generation/troop_generation_formulas.gd` is a pure formula script and stays valid as a dependency-free helper). `project.godot` has no `[autoload]` section and no main scene; the root-scene story adds the main scene with `AppRoot`.

## Validation Criteria
- `tests/integration/composition/`: `Composition.build` + `wire` with `MemorySaveStorage`, fixed clock, `MemoryLog`, in-memory data produce a graph where `delete_progress()` makes all four block owners read empty blocks, and a failed-then-successful flush raises `message_raised(&"not_saved", {text_key: &"msg_not_saved", args: {}})` then `save_recovered` at ScreenFlow; a launch whose load raises a message has it in ScreenFlow's queue before `start()` (init steps 5–6, 9).
- A CI check fails if `project.godot` gains an `[autoload]` entry pointing into `res://src/`, or if a file under `src/` contains `get_node("/root/`, `CONNECT_DEFERRED` or `static var` holding a non-constant.
- A unit test per service constructs it with fakes only (no tree, no files).
- Probes V1–V4 pass on 4.7.2; a test shows a two-step frame yields both steps' events, in step order, with one drain.
- We'll know this was right if no story needs a global to reach a service and no bug traces to listener order.

## Gaps found in architecture.md and the GDDs (reported, not changed here)

- **G1** `architecture.md` § Core: economy (`signal currency_changed(currency, balance)`) omits `delta`; Currencies & Economy rule 13 raises `currency_changed(currency, balance, delta)`. Also rule 6/7 shapes (`add_currency(currency, amount)` without `reason`; `spend_currency` returning a reason `short`/`invalid`) differ from the `bool`/`reason` signatures. ADR-0010 should settle the wallet's signatures; this ADR fixes only its direction.
- **G2** `architecture.md` § Data Flow 4 and § Save API name the migration notice `message_raised(&"progress_updated", {gold, diamonds})`; Save & Progress rule 14 and Screen Flow's Interactions write it as an event `progress_updated(gold, diamonds)` with single-amount key variants. Equivalent in content. Settled 2026-12-03 (user): one shape for every one-time message, `message_raised(id, {text_key, args})`, with Save picking the key (ADR-0005); architecture.md still shows the old payload until amended.
- **G3** `architecture.md` § Module Ownership, Feature row `StarsRewards` lists "`keep_captured` from `SimEvents`" as an input, while § Data Flow 2 delivers captures by the ordered call `ScoreKeeper.on_captured`. This ADR keeps SimEvents presentation-only; the row should read `ScoreKeeper.on_captured`.
- **G4** `architecture.md` § Data Flow 5 step 3 runs the `EconomyData` check before `CampaignData.load_all()` (step 4), but invariants E1, E2, E4 and E5 (Currencies & Economy § Invariants) need the loaded levels and regions. Settled here: init steps 3–4.
- **G5** `architecture.md` § Data Flow 5 builds `ScreenFlow` and wires signals at step 8, after `load_profile()` (step 6) has raised the one-time messages; they would be emitted with no listener. Settled here: init step 5 (sub-decision 8). Also unstated there: Save's tuning must be loaded before `FileSaveStorage` is built (init step 2).
- **G6** `architecture.md` § Presentation puts `collection_badge()` on `CollectionScreen`, but Collection & Upgrade Screens rule 15 needs it to live for the app run and answer while the World Map is current (sub-decision 5).
- **G7** `architecture.md` § Data Flow 3 sends Menus' `overlay_closed` both to ScreenFlow and to the screens, which then read `message_pending()`; the result depends on listener order (sub-decision 4). `overlay_dismissed` is declared on ScreenFlow but used nowhere.
- **G8** Handlers the wiring needs are missing from § API Boundaries: `SaveService` has no app-to-background retry method (§ Data Flow 3 sends `app_backgrounded` to it); `ScreenFlow` has no handlers for `back_pressed`/`pause_pressed`/`message_raised`/`save_recovered`/platform events; `MatchSession` has no API at all, and nothing states how it learns of the deciding step (sub-decision 2). For ADR-0001/0003/0005 to name.
- **G9** § Data Flow 1 has `TableView`/`HudScreenLayer` each "drain SimEvents"; a drain empties the buffer, so two drainers would split the events (sub-decision 1).

## Decisions taken (2026-12-03, user)

Every recommendation below was accepted (decisions file D0); D3 and D4 add the cross-ADR payload and init order.

1. **Frame order and the single drain** — (A) `process_priority` bands: AppRoot −100 input, MatchRunner 0 steps, LevelView 100 drains once and presents, EndOfFrame 1000 saves; (B) stays the fallback.
2. **How `MatchSession` learns the deciding step** — (A) `MatchRunner` calls `match_session.after_step()` after each `step()`.
3. **SimEvents storage** — (A) packed struct-of-arrays `SimEventBatch`, reused every frame.
4. **ScreenFlow vs screens on an overlay close** — (A) Menus' `overlay_closed` goes only to `ScreenFlow.on_overlay_closed`, which updates its queue and then emits `overlay_dismissed(kind)` for World Map and Collection.
5. **Home of `collection_badge()`** — (A) an app-lifetime `CollectionBadge` service built by AppRoot.
6. **`Log`** — (A) a `Log` instance injected into every service (`MemoryLog` in tests).
7. **Who connects service signals** — (A) `AppRoot`/`Composition.wire` connects service-to-service signals to `on_<event>()` handlers; views self-connect in `setup()`.
8. **When the one-time save messages get a listener** — (A) `PointerInput` and `ScreenFlow` built and `message_raised`/`save_recovered` connected before `load_profile()` (init step 5).
9. **One-time message payload (D3, cross-ADR)** — `message_raised(id: StringName, payload: Dictionary)`, payload `{text_key: StringName, args: Dictionary}`; Save picks the key, Screen Flow queues, Menus formats (ADR-0003, ADR-0005, ADR-0008, ADR-0010).
10. **Init order (D4, cross-ADR)** — the numbered list in § Initialisation order is the only one: ScreenFlow wired before `load_profile()` (step 5), economy parsed at step 3 but E1–E5 after `CampaignData.load_all()` (step 4), `save.json` loaded before `FileSaveStorage` is built (step 2).

## Related
- Records AD-2 (`docs/architecture/architecture.md` § Architecture Decisions). Principles 2 and 3 of § Architecture Principles.
- ADR-0001 (match simulation: step order, `MatchContext`, SimEvent kinds), ADR-0003 (screen flow, `PlatformEvents`), ADR-0004 (data loading), ADR-0005 (save), ADR-0006 (rendering, views), ADR-0007 (input), ADR-0008 (strings), ADR-0010 (army contracts).
- GDDs: save-progress.md, currencies-economy.md, collection-upgrade-screens.md, world-map-regions.md, screen-flow-scene-manager.md, touch-mouse-input.md, level-state-match-flow.md.
