# Tower War — Master Architecture

## Document Status

- Version: 1
- Status: Written, not yet reviewed — pending `/architecture-review` (which registers the TR-IDs and builds the traceability matrix). The template gives this document no status vocabulary of its own; this line states its state in words.
- Last Updated: 2026-12-02
- Engine: Godot 4.7 (installed 4.7.2.stable), GDScript, Compatibility renderer, Godot Physics 2D configured (no physics bodies used)
- Platforms: iOS and Android, portrait 720 × 1,280 logical; Windows for desktop playtesting (mouse)
- Settings resolved: `modes.rigor` standard → `workflow` standard, `docs.density` balanced, `review_mode` lean (as instructed), `automation` guided
- Focus: `full`. At `workflow: standard` only the layer map and the critical-ADR list are required; the other sections are included because the full walkthrough was asked for, and are marked where they go beyond the tier.
- GDDs Covered (20 Approved MVP GDDs): troop-generation, keep-levels, rope-links, troop-marching-clashes, level-state-match-flow, rival-ai, campaign-level-data, touch-mouse-input, screen-flow-scene-manager, save-progress, world-map-regions, level-hud, menus-screens, currencies-economy, stars-rewards, unit-roster-stats, factions, unit-cards-upgrades, faction-collection-unlocks, collection-upgrade-screens. Also read: game-concept.md, systems-index.md, gdd-cross-review-2026-12-02.md (open list), design/registry/entities.yaml (134 entries, via `registry.sh list`), design/ux/level-hud.md and world-map.md (by search).
- ADRs Referenced: none exist (`docs/architecture/` holds only an empty `tr-registry.yaml`).
- Decisions: AD-1…AD-8 decided by the user on 2026-12-02 (§ Architecture Decisions). Design decisions of 2026-12-02 folded in: Input's step work is phase −1; `set_map_position` before the conquest flush (one write); one "progress updated" message after a UAT-1 → UAT-2 migration; the Collection unlock reveal freezes in the background and resumes; the Green Vale split (region `gv` holds gv-01–03, region `r2` "Forest" holds gv-04–05; r3–r5 fog-only records).
- TD-ARCHITECTURE: 2026-12-02 — skipped — lean mode
- LP-FEASIBILITY: 2026-12-02 — skipped — lean mode

**Coverage limits of this document** (stated so a gap does not read as a clean result):
- GDDs were read by section and by search, not whole. Fully read sections: Troop Marching & Clashes (Detailed Design, Formulas), Save & Progress (Summary to Tuning Knobs), Screen Flow (Summary to Dependencies), Level State (Detailed Design, events), Campaign Level Data (Detailed Design), Touch & Mouse Input (Core Rules, States, Interactions). Read by Summary, Dependencies/Interactions and search only: the other 14. Acceptance Criteria were read only where a search hit them.
- The four UX specs were consulted by search (data-file names, frame/step timing, performance checks), not reviewed.
- Feature details of the UAT-2 army GDDs (formulas, validation rules of their blocks) are not restated here; the architecture fixes only their interfaces and storage.

## Engine Knowledge Gap Summary

Engine Godot 4.7 · LLM training covers about 4.3 · post-cutoff: 4.4 (thin), 4.5, 4.6, 4.7 (all HIGH in `VERSION.md`).

| Domain | Risk for this game | What matters here | Systems |
|---|---|---|---|
| **Input** | HIGH | 4.7: mouse/keyboard `device` is `DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD`, never `0` (verified; Input rule 15 already says so). 4.6: touch/mouse focus separate from keyboard focus (verified). Touch event fields, mouse-from-touch emulation and OS pointer cancel are NOT SOURCEABLE (Input OQ8). | Touch & Mouse Input, Level HUD, Menus |
| **UI** | HIGH | 4.6 dual focus; 4.7 stretch defaults for new projects `canvas_items`/`expand` (set explicitly in project settings, do not rely on defaults); 4.5 recursive Control disable; AccessKit screen reader (Accessibility, Alpha). Safe-area API NOT SOURCEABLE. | Menus, Collection, World Map screen, HUD screen layer |
| **Rendering (2D, Compatibility)** | MEDIUM | 4.7: `CanvasItem` lines have no antialias feather (ropes look thinner; verified). MultiMesh 2D and Compatibility 2D batching NOT SOURCEABLE; the reference covers 3D/post-processing only. | Level HUD table layer, pawn drawing (AD-6) |
| **Core (file I/O, JSON, RNG, notifications)** | HIGH (no module) | Only `FileAccess.store_*` returning `bool` (4.4) is in the reference. `user://` on phones, atomic rename, JSON number typing, `RandomNumberGenerator` determinism, app-lifecycle and back notifications are NOT SOURCEABLE. | Save & Progress, data loaders, Rival AI, Screen Flow platform glue |
| **GDScript language** | HIGH | 4.5 `@abstract`, variadic args; 4.7 typed-return overrides need explicit `return`; 4.7 packed-array element writes skip the property setter (matters for struct-of-arrays sim state). All verified. | Every module |
| **Animation (Tween)** | LOW–MEDIUM | `create_tween()` unchanged; `Tween.tween_await()` new in 4.7 (verified). | Menus, World Map sequences, Collection reveal |
| **Audio** | LOW (Vertical Slice) | 4.7 `area_mask` default change affects 2D/3D positional players only; game audio is non-positional. | Audio (not in UAT) |
| Physics, Navigation, Networking | Not used | Pawns move along straight lines computed by the sim; no bodies, no navigation, no network. Module docs not loaded (not in the game's domains). | — |

**Architecture consequence.** Every Foundation module that touches a NOT SOURCEABLE API (Save,
PlatformEvents, Input adapter, data loaders) isolates it behind one adapter class with a fake for
tests, and each adapter has a verification task on the installed 4.7.2 before its ADR is
Accepted (Open Items, U1–U17).

## Technical Requirements Baseline

Extracted from 20 GDDs | 92 requirements | 0 registered, 92 provisional
(TR registry: read, `requirements: []` — every ID below is **provisional** until `/architecture-review` registers it; do not cite them as permanent.)

Slugs follow the GDD filename stems shortened as the registry allows: `troopgen`, `keeplevels`, `rope`, `marching`, `levelstate`, `rival`, `campaign`, `input`, `screenflow`, `save`, `worldmap`, `hud`, `menus`, `economy`, `stars`, `roster`, `factions`, `cards`, `collection`, `colscreens`.

| Req ID | GDD | Requirement | Domain |
|---|---|---|---|
| TR-troopgen-001 | troop-generation | Owned keeps gain `gen_amount[level]` every `gen_interval` (2.5 s = 150 steps), capped at `troop_cap` 60; neutral keeps never generate | Core |
| TR-troopgen-002 | troop-generation | Timer reset on capture in the same step; no generation before `clock_started` (Armed exception) | Core |
| TR-troopgen-003 | troop-generation | Owns `owner`/`troops` per keep; others read, only Marching changes `troops` by its rules | Core |
| TR-troopgen-004 | troop-generation | Invariants I1–I3 checked at load; values data-driven | Data |
| TR-keeplevels-001 | keep-levels | Level 1–3 from troops with `level_drop_margin` hysteresis; recompute in phase 6 before next beat | Core |
| TR-keeplevels-002 | keep-levels | `max_ropes[level]`; `level_dropped` cuts newest ropes; capture resets to 1 with no `level_dropped` | Core |
| TR-keeplevels-003 | keep-levels | Initial level from starting troops, no history; `LevelModifiers` per race (UAT-2) | Core |
| TR-rope-001 | rope-links | `tie_legal` refusals (`not_yours`, `self`, `duplicate`, `reverse`, `slots`, `blocked`); `blocking_keep` F6 | Core |
| TR-rope-002 | rope-links | Rope states Extending/Active/Cutting/Fading; sends every `send_interval` in ascending `rope_id` | Core |
| TR-rope-003 | rope-links | Relay of allied pawns at full keeps via synchronous `ally_arrived_full` → `relayed`/`no_rope` | Core |
| TR-rope-004 | rope-links | Implements Input's hit-test provider every frame, Armed included | Core/Input |
| TR-rope-005 | rope-links | Ties while Armed queued and applied in step 0's phase 0 in received order | Core |
| TR-rope-006 | rope-links | Own step cost ≤ 0.2 ms with 15 keeps, 30 ropes, 300 pawns (AC31, target) | Performance |
| TR-marching-001 | troop-marching-clashes | Fixed per-step order phases 0–7 (+1b) at `step_dt` 1/60 s; no randomness | Core |
| TR-marching-002 | troop-marching-clashes | Pawn state (`seq`, owner, origin, target, lane, unit stats copy, `hp`, marches, relays); match-wide `seq` counter | Core |
| TR-marching-003 | troop-marching-clashes | Clash resolution lead-vs-lead per keep pair, linear in pawns (no all-pairs) | Core |
| TR-marching-004 | troop-marching-clashes | Arrival order: keep id ascending, own side first, then `seq`; same-step capture consequences | Core |
| TR-marching-005 | troop-marching-clashes | Relay limit `relay_hops_max`; backstop `pawns_in_flight_max` 600, logged as defect | Core |
| TR-marching-006 | troop-marching-clashes | Queries `pawns_in_flight`, `marching_strength`, `incoming`, `pawns()`; events clash/hit/reinforce/capture/lost | Core |
| TR-marching-007 | troop-marching-clashes | `UnitStats` contract (id, speed, strength, size); `unit_for` and `veteran_for_launch` at send | Core |
| TR-marching-008 | troop-marching-clashes | Phases 3–5 ≤ 0.5 ms per step with 600 pawns on 30 ropes on the target phone (AC-M43, target) | Performance |
| TR-marching-009 | troop-marching-clashes | Invariants M1–M7 checked when data loads | Data |
| TR-levelstate-001 | level-state-match-flow | States Loading/Armed/Running/Ending/Closed; build initialises every match system in order | Core |
| TR-levelstate-002 | level-state-match-flow | Win/loss test as phase 7 on the step's final state | Core |
| TR-levelstate-003 | level-state-match-flow | Deciding step: `match_ending` then `match_won`/`match_lost`; board freezes; `end_delay` 90 ticks not counted while paused | Core |
| TR-levelstate-004 | level-state-match-flow | Recording order: `score_win` → `record_level_result` (or `record_level_played`) → synchronous `flush()` before the overlay request | Save |
| TR-levelstate-005 | level-state-match-flow | `elapsed_time()` getter; `time` = steps/60 rounded to 0.1 s | Core |
| TR-levelstate-006 | level-state-match-flow | Same level, same inputs on same steps → same outcome and time (determinism) | Core |
| TR-levelstate-007 | level-state-match-flow | `start(level_id)` for start, Restart, Retry, Next; `match_quit` records nothing | Core |
| TR-rival-001 | rival-ai | Acts only through `tie`/`cut`; reads the same board facts as the HUD | Feature |
| TR-rival-002 | rival-ai | One seeded stream from `rival.seed`, reseeded per build, fixed draw order, used only by the rival | Core |
| TR-rival-003 | rival-ai | Think timer in steps from `clock_started`; pass runs in phase 1b; stops at `match_ending` | Feature |
| TR-rival-004 | rival-ai | Stall breaker counters; tuning file with ranges, clamped in shipped builds | Data |
| TR-campaign-001 | campaign-level-data | Regions and levels as data files (one per level, one per region); format by ADR | Data |
| TR-campaign-002 | campaign-level-data | Typed parse: missing required field or wrong type → Rejected | Data |
| TR-campaign-003 | campaign-level-data | Loader validates L1, I2, R3/M2, M3, B1–B8 at campaign load and on every build request | Data |
| TR-campaign-004 | campaign-level-data | Dev builds stop with an error naming level, rule, values; shipped builds drop the level and log | Data |
| TR-campaign-005 | campaign-level-data | Dev hot reload of a level file without restart | Tools |
| TR-campaign-006 | campaign-level-data | Registers known level/region ids with Save; offers `next()` and the sequence to World Map | Feature |
| TR-input-001 | touch-mouse-input | One active pointer; logical 720 × 1,280 coordinates | Input |
| TR-input-002 | touch-mouse-input | Gesture state machine (Idle/Pressed/Dragging/Swiping/Ignored/Locked); touch vs mouse button rules | Input |
| TR-input-003 | touch-mouse-input | Frame group (events, drag feedback, `pointer_active`) and step group (swipe test, origin check, trail) | Input |
| TR-input-004 | touch-mouse-input | `lock()`/`unlock()`; a pointer held through unlock is ignored until release | Input |
| TR-input-005 | touch-mouse-input | Hit-test provider injected; Input calls no system by name | Input |
| TR-input-006 | touch-mouse-input | Keyboard fallback (Tab/arrows/Space/X/P/M/Esc) producing the same events, for desktop and automated tests | Input |
| TR-input-007 | touch-mouse-input | UI controls take presses before world hit tests | UI/Input |
| TR-input-008 | touch-mouse-input | Input step cost ≤ 0.1 ms (AC33 placeholder) | Performance |
| TR-screenflow-001 | screen-flow-scene-manager | Screens (Title, World Map, Level, Collection) and at most one overlay; transitions table; illegal moves ignored (dev error) | Foundation |
| TR-screenflow-002 | screen-flow-scene-manager | One transition at a time; input locked during fades | Foundation |
| TR-screenflow-003 | screen-flow-scene-manager | Overlays pause the match; `pause_allowed` honoured | Foundation |
| TR-screenflow-004 | screen-flow-scene-manager | Back mapping per screen; app background opens Pause in a Level | Platform |
| TR-screenflow-005 | screen-flow-scene-manager | Message queue: waits behind overlays/transitions/Ending; `message_pending()`; withdraw on `save_recovered`, raise `message_withdrawn` | Foundation |
| TR-screenflow-006 | screen-flow-scene-manager | Loading failure returns to the previous screen with a message box | Foundation |
| TR-save-001 | save-progress | Separate progress and settings files; settings have no backup, no migration | Save |
| TR-save-002 | save-progress | End-of-frame flush when changed; explicit synchronous `flush()`; writes never overlap | Save |
| TR-save-003 | save-progress | Temp file, verify, replace; single backup; `.corrupt` pairs (keep 3) | Save |
| TR-save-004 | save-progress | Schema version; pure migration steps N→N+1 on a copy; checks after the last step; write-back | Save |
| TR-save-005 | save-progress | Newer-version file → read-only session; `flush()` succeeds without writing | Save |
| TR-save-006 | save-progress | Merge rules (stars max, time min, `beaten` sticky); named blocks replaced as reported; unknown ids/blocks kept | Save |
| TR-save-007 | save-progress | `register_goal_names` held-goals count; `register` of known ids; skipped when absent | Save |
| TR-save-008 | save-progress | Events: one-time messages, `save_recovered`, `profile_reset`; Save calls no system | Save |
| TR-save-009 | save-progress | Write ≤ 50 ms on the target phone (AC22) | Performance |
| TR-save-010 | save-progress | Retry once on app-to-background (engine notification in UAT) | Platform |
| TR-worldmap-001 | world-map-regions | Node and region states derived from Save + Campaign on every open and after own records; nothing stored | Feature |
| TR-worldmap-002 | world-map-regions | Conquest sequence once per region; `score_conquest` → `record_region_conquered` → `flush()` | Feature |
| TR-worldmap-003 | world-map-regions | Sequences skippable, never block; freeze on app background | Presentation |
| TR-worldmap-004 | world-map-regions | `set_map_position` deferred to Idle; waits on `message_pending()`, `overlay_closed`, `message_withdrawn` | Feature |
| TR-worldmap-005 | world-map-regions | Map sizes/timings in a `world_map` UI data file; texts in the strings file | Data |
| TR-hud-001 | level-hud | Read-only every frame; table layer in table pixels, screen layer in safe area | Presentation |
| TR-hud-002 | level-hud | Draw up to 600 pawns, 30+ ropes, 15 keeps at 60 fps on the minimum phone | Performance |
| TR-hud-003 | level-hud | Flash cap: ≥ 21 steps between flash starts per keep (V8) | Presentation |
| TR-hud-004 | level-hud | Strip timers in unpaused rendered time; Armed ghost drag | Presentation |
| TR-hud-005 | level-hud | Every size/time in data; every string in the strings file | Data |
| TR-menus-001 | menus-screens | Title, Pause, Win/Lose, confirmation, message box, transition cover; raises `overlay_closed(kind)` | Presentation |
| TR-menus-002 | menus-screens | Reads result record, `best_time`, `is_unlocked`, `win_report()` (UAT-2), `elapsed_time()` | Presentation |
| TR-menus-003 | menus-screens | `menus.tres` data; 24 px text floor, overflow to `min_font_px` | Data |
| TR-economy-001 | currencies-economy | Wallet: four totals, `add_currency`, `spend_currency`, `can_afford`, `balance`, `currency_changed`; `balance_cap` | Core |
| TR-economy-002 | currencies-economy | Wallet calls only Save (`wallet` block); price/amount lookups from data | Core |
| TR-economy-003 | currencies-economy | `wallet` migration step; validation on load | Save |
| TR-stars-001 | stars-rewards | `score_win` (goals, gold) returns `held_stars`; `win_report()`; tracker reset at match build; `keeps_lost` from `keep_captured` | Feature |
| TR-stars-002 | stars-rewards | `score_conquest`, `conquest_reward`; `stars` block; migration step pays into the copy's `wallet` | Feature |
| TR-stars-003 | stars-rewards | `register_goal_names` before Save loads | Save |
| TR-roster-001 | unit-roster-stats | Three kinds per race filling `UnitStats`; `unit_for(owner, level)`; budget checks U1–U3 at load | Data |
| TR-factions-001 | factions | `race_of(owner)` fixed at match build; `LevelModifiers`/`GenerationModifiers` hooks | Feature |
| TR-factions-002 | factions | Race records data; fallback to human roster | Data |
| TR-cards-001 | unit-cards-upgrades | Card levels 1–5; `upgrade_card` spends gold; `cards` block + migration | Feature |
| TR-cards-002 | unit-cards-upgrades | `veteran_for_launch(owner, kind_id)` deterministic per send order; rival always no | Core |
| TR-collection-001 | faction-collection-unlocks | Owned set and active race; `unlock` spends diamonds; `collection` block + migration | Feature |
| TR-collection-002 | faction-collection-unlocks | Events `race_unlocked`, `active_race_changed`; `is_owned`, `active_race` | Feature |
| TR-colscreens-001 | collection-upgrade-screens | One screen reading three army systems; one call per tap; unlock reveal waits on `overlay_closed` and `message_pending()` | Presentation |
| TR-colscreens-002 | collection-upgrade-screens | `collection_badge()` answered for the World Map; `collection.tres` data | Presentation |
| TR-cross-001 | all | Gameplay values data-driven; strings in one strings file (one language in UAT) | Data |

No GDD contributed nothing. Settings, Audio, Feedback & Juice, Tutorial, Mobile Platform
Integration, Accessibility, Localization, God & Goddess Powers and Guardian Castles have no GDD:
their requirements are not in the baseline, and only their seams (events, data hooks) are left.

## System Layer Map

```
┌────────────────────────────────────────────────────────────────────────────┐
│ PRESENTATION   Level HUD (TableView + HudScreenLayer) · Menus & Screens ·    │
│                World Map screen (WorldMapView) · Collection & Upgrade Screens │
│                [VS/Alpha seams: Feedback & Juice, Audio, Tutorial, Settings UI]│
├────────────────────────────────────────────────────────────────────────────┤
│ FEATURE        Rival AI · Campaign Level Data · World Map model (derivation) │
│                Stars & Rewards · Unit Roster & Stats · Factions ·            │
│                Unit Cards & Upgrades · Faction Collection & Unlocks          │
│                [Alpha seams: God & Goddess Powers, Guardian Castles]         │
├────────────────────────────────────────────────────────────────────────────┤
│ CORE           MatchSim (step orchestrator) ⊃ Troop Generation · Keep Levels │
│                · Rope Links · Troop Marching & Clashes · Level State & Match │
│                Flow;  MatchRunner (clock driver);  Currencies & Economy       │
├────────────────────────────────────────────────────────────────────────────┤
│ FOUNDATION     AppRoot (composition root) · Screen Flow & Scene Manager ·    │
│                Touch & Mouse Input · Save & Progress · DataLoader + Validators│
│                · Strings · PlatformEvents · SeededStream · Log              │
│                [VS seam: Settings values, Mobile Platform Integration]       │
├────────────────────────────────────────────────────────────────────────────┤
│ PLATFORM       Godot 4.7.2 (Compatibility renderer, SceneTree, Input, File,  │
│                Translation) · Android / iOS / Windows                        │
└────────────────────────────────────────────────────────────────────────────┘
```

Dependencies point **down only**. A lower layer reaches a higher one only through an interface
it defines and the higher layer implements (Input's `HitTestProvider`, Save's migration
registry and lookups) or through signals the higher layer listens to.

### Assignments and why

| System (GDD) | Layer | Module(s) | Reason |
|---|---|---|---|
| Screen Flow & Scene Manager | Foundation | `ScreenFlow` (pure state machine), `ScreenHost`/`OverlayHost` (views) | Navigation spine; calls only Input's lock and Save's `delete_progress()` (its direction rule) |
| Touch & Mouse Input | Foundation | `PointerInput` (gesture state machine), `InputAdapter` (engine events → pointer records) | Called by nobody; defines the provider Rope Links implements |
| Save & Progress | Foundation | `SaveService`, `SaveStorage` (file adapter), `MigrationRegistry` | Calls no system; everything above reports to it |
| (infrastructure) | Foundation | `AppRoot`, `DataLoader`, `Strings`, `PlatformEvents`, `SeededStream`, `Log` | Engine-API adapters and wiring; no GDD, implied by the GDDs' data and platform rules |
| Troop Generation, Keep Levels, Rope Links, Troop Marching & Clashes | Core | inside `MatchSim` | The match rules. **Deviation from systems-index:** the index puts Troop Generation in Foundation as a design-order statement; architecturally it is match state inside the Core sim, because it changes only during steps and depends on Keep Levels each step |
| Level State & Match Flow | Core | `LevelState` inside `MatchSim`, plus `MatchSession` (build/teardown, recording) | Owns phase 7 and the match lifecycle; talks to Save and Screen Flow below it |
| Currencies & Economy | Core | `Wallet`, `EconomyData` | Index places it in Core; depends only on Save and data |
| Rival AI | Feature | `RivalAI`, run by `MatchSim` in phase 1b | Uses Core verbs only; data-tuned behaviour |
| Campaign Level Data | Feature | `CampaignData` (loaded records, sequence), `LevelValidator` | Content plus the invariants of Core systems; Core never imports it (Level State receives a `LevelRecord`) |
| World Map & Regions | Feature + Presentation | `WorldMapModel` (pure derivation F1–F3), `WorldMapView` (screen, sequences) | Splitting keeps F1–F3 unit-testable and the screen thin |
| Stars & Rewards, Unit Roster & Stats, Factions, Unit Cards & Upgrades, Faction Collection & Unlocks | Feature | `StarsRewards`, `UnitRoster`, `Factions`, `UnitCards`, `RaceCollection` | Army layer (UAT-2); each plugs into Core through injected interfaces (`UnitProvider`, `LaunchPolicy`, `RaceModifiers`, `ScoreKeeper`) with UAT-1 defaults |
| Level HUD | Presentation | `TableView` (keeps, ropes, `PawnLayer`), `HudScreenLayer` (top band, strip, Pause) | Read-only; draws published state each frame |
| Menus & Screens | Presentation | `TitleScreen`, `PauseOverlay`, `ResultOverlay`, `ConfirmBox`, `MessageBox`, `TransitionCover` | Draws; raises `overlay_closed(kind)` |
| Collection & Upgrade Screens | Presentation | `CollectionScreen` | Reads three army systems; answers `collection_badge()` |

### Engine awareness: Foundation and Core modules touching HIGH/MEDIUM domains

- **Save & Progress → Core file I/O (HIGH, no module).** Only verified fact: `FileAccess.store_*` return `bool` since 4.4 (breaking-changes, 4.3→4.4). `user://` on Android/iOS, rename semantics and phone write cost are NOT SOURCEABLE (Save OQ2). Isolated in `SaveStorage`.
- **Touch & Mouse Input → Input (HIGH).** Verified, `modules/input.md` 4.7: "`InputEvent.device` is `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD` (was `0` …). Identify events by type, not `device == 0`." 4.6 dual focus. Touch event fields and emulation settings NOT SOURCEABLE (Input OQ8). Isolated in `InputAdapter`.
- **Screen Flow → UI (HIGH) and platform notifications (NOT SOURCEABLE).** Verified, `modules/ui.md` 4.6: "Mouse/touch focus is now SEPARATE from keyboard/gamepad focus." Back and background notifications isolated in `PlatformEvents` (Screen Flow OQ9).
- **MatchSim → GDScript language (HIGH).** Verified, `current-best-practices.md` 4.7: "Writing one element of a packed array no longer calls the property's setter." The sim keeps packed arrays as plain members without setters, so this is harmless and wanted.
- **SeededStream → Core RNG (NOT SOURCEABLE).** Decided: engine `RandomNumberGenerator` behind `SeededStream`, locked by a fixed-output test (AD-8).

## Module Ownership

Code root `src/` (Godot). Proposed tree:

```
src/foundation/   app_root.gd, screen_flow/, input/, save/, data/, strings/, platform/, util/ (seeded_stream.gd, log.gd)
src/core/match/   match_sim.gd, match_runner.gd, match_session.gd, keep_table.gd, troop_generation.gd,
                  keep_levels.gd, rope_links.gd, marching.gd, level_state.gd, sim_events.gd
src/core/economy/ wallet.gd, economy_data.gd
src/feature/      campaign/, rival/, world_map/ (world_map_model.gd), stars/, army/ (roster, factions, cards, collection)
src/presentation/ hud/, menus/, world_map/ (world_map_view.gd), collection/
assets/data/      levels/*.json, regions/*.json, tuning/*.json, ui/*.tres, strings/strings.csv   (AD-3)
tests/unit/<system>/, tests/integration/<system>/   (gdUnit4)
```

### Foundation

| Module | Owns | Exposes | Consumes | Engine APIs (risk) |
|---|---|---|---|---|
| `AppRoot` | Service construction and wiring order; the end-of-frame hook | Nothing (root) | Every service | `Node._ready`, `_process` (LOW); `PackedScene.instantiate()` (verified) |
| `ScreenFlow` | Current screen, the one overlay, transition lock flag, pause flag, message queue, transitions table (data) | `request(move, payload)`, `request_result_overlay(record)`, `set_pause_allowed()`, `message_pending()`; signals `screen_changed`, `overlay_opened`, `pause_state_changed`, `start_requested(level_id)`, `match_quit`, `message_withdrawn` | Input `lock()`/`unlock()`; Save `delete_progress()` and its events; `PlatformEvents`; Menus' `overlay_closed` | None directly (pure) |
| `ScreenHost` / `OverlayHost` | Instantiated screen and overlay scenes, cover fade | `show_screen(id, payload)`, `show_overlay(kind, payload)` | `ScreenFlow` signals | `PackedScene.instantiate()`, `CanvasLayer`, `create_tween()` (LOW) |
| `PointerInput` | Gesture state, active pointer, drag feedback, swipe trail, `pointer_active`, cursor-hint flag | `lock()`, `unlock()`, `set_hit_test_provider()`, `frame_update()`, `step()`, getters; signals `tie_released`, `cut_tapped`, `cut_swiped`, `gesture_cancelled`, `back_pressed`, `pause_pressed`, `mute_toggled`, `hint_shown` | `HitTestProvider` (implemented by Rope Links) | None (pure); fed `PointerEvent` records |
| `InputAdapter` | Mapping of engine events to `PointerEvent`/key records; logical-coordinate transform | Feeds `PointerInput` | Engine input | `_unhandled_input`, `InputEventScreenTouch/Drag`, `InputEventMouseButton/Motion`, `InputEventKey` (⚠ HIGH, U6); `DEVICE_ID_MOUSE` (verified 4.7) |
| `SaveService` | In-memory profile, settings, state (Not loaded/Read-only/Fresh/Loaded/Dirty/Migrating), failure streak, registries (known ids, goal names, migrations) | API in § API Boundaries; signals `message_raised(kind)`, `save_recovered`, `profile_reset` | `SaveStorage`; registered lookups and steps | None (pure) |
| `SaveStorage` (`FileSaveStorage`, `MemorySaveStorage`) | Paths, temp/backup/corrupt files | `read(kind)`, `write_atomic(kind, text) -> bool`, `quarantine()`, `delete_all()` | — | `FileAccess`, `DirAccess`, `user://` (⚠ NOT SOURCEABLE, U1) |
| `DataLoader` + validators | Parsed content and tuning records; the dev-stop / shipped-drop-or-clamp policy | `load_campaign()`, `load_tuning(name)`, `reload_level(id)` (dev) | Files | `FileAccess`, `JSON` (⚠ U2); `ResourceLoader.load` for `.tres` (⚠ U12); `OS.is_debug_build()` (⚠ U13) |
| `Strings` | Key → text for UAT-1 (one language) | `text(key, args)` | Translation | `tr()`, CSV Translation import (partly verified, U14) |
| `PlatformEvents` | Engine lifecycle/back glue (UAT); replaced by Mobile Platform Integration later | signals `app_backgrounded`, `app_foregrounded`, `back_requested` | Engine notifications | `_notification` with `NOTIFICATION_APPLICATION_PAUSED/RESUMED`, `NOTIFICATION_WM_GO_BACK_REQUEST` (⚠ NOT SOURCEABLE, U5) |
| `SeededStream` | One PRNG state | `randf() -> float`, `reseed(seed)` | — | `RandomNumberGenerator` (⚠ U3; AD-8) |

### Core

| Module | Owns | Exposes | Consumes | Engine APIs |
|---|---|---|---|---|
| `KeepTable` | Struct-of-arrays keep state: `owner`, `troops` (written by Troop Generation and Marching only), `level` (Keep Levels only), `gen_timer`, position | Read-only accessors | Level record | `PackedInt32Array`, `PackedVector2Array` (LOW; 4.7 setter note verified) |
| `TroopGeneration` | Beat timers, `gen_amount`, I1–I3 | `init()`, `phase_beats()`, `on_captured(keep)` | `KeepTable.level`; `RaceModifiers` | none |
| `KeepLevels` | Thresholds, hysteresis, `max_ropes` | `init()`, `phase_recompute() -> dropped keeps`, `on_captured(keep)` | `KeepTable.troops`; `RaceModifiers` | none |
| `RopeLinks` | Ropes (id, origin, target, owner, state, timers, `tied_step`, lane), tie counter, input queue | `tie_legal()`, `tie()`, `cut()`, `ropes()`, `enqueue_player()`, `phase_input()`, `phase_sends()`, `ally_arrived_full()`, `on_captured()`, `on_level_dropped()`; implements `HitTestProvider` | `KeepTable`; Marching for launch | none |
| `Marching` | Pawns (struct-of-arrays: `seq`, owner, origin, target, lane, speed, strength, `hp`, size, marches, relays, veteran, state), `seq` counter | `launch()`, `phase_march()`, `phase_clashes()`, `phase_arrivals()`, queries `pawns_in_flight`, `marching_strength`, `incoming`, `pawn_view()` | `KeepTable`; `RopeLinks.ally_arrived_full`; `UnitProvider`, `LaunchPolicy` | none |
| `LevelState` | Match state, clock steps, deciding step, end-delay ticks, result record | `phase_test()`, `elapsed_time()`, `state()` | Marching, `KeepTable` | none |
| `MatchSim` | Phase order, same-step capture dispatch order, per-step `SimEvents` buffer | `build(record, ctx)`, `queue_player()`, `step()`, `view()`, `drain_events()` | All of the above; `RivalAI` (phase 1b); `PointerInput.step()` in phase −1 (AD-7) | none (no `Node`) |
| `MatchRunner` | Step accumulator, `max_steps_per_frame` | Node in the Level scene | `MatchSim`, `ScreenFlow` pause flag | `Node._process(delta)` (LOW; AD-1) |
| `MatchSession` | Build/teardown on `start_requested`/`match_quit`; recording sequence on the deciding step; overlay request after `end_delay` | — | `CampaignData`, `MatchSim`, `SaveService`, `ScreenFlow`, `ScoreKeeper` | none |
| `Wallet` | Four totals, `balance_cap`, `currency_changed` | `balance`, `add_currency`, `spend_currency`, `can_afford`, price lookups (via `EconomyData`) | `SaveService` (`wallet` block) | none |

Note: `MatchSession` consumes `CampaignData` (Feature) only as a `LevelRecord` value passed in by
`AppRoot`'s wiring of a `LevelSource` interface; Core does not import the Feature class.

### Feature

| Module | Owns | Exposes | Consumes |
|---|---|---|---|
| `RivalAI` | Think timer, stall counter, `SeededStream` | `init(record)`, `on_clock_started()`, `phase_decide()`, `on_captured()`, `on_match_ending()` | `RopeLinks` (`tie`, `cut`, `tie_legal`, `ropes`), `KeepTable`, `Marching.incoming`; tuning file |
| `CampaignData` + `LevelValidator` | Loaded regions/levels, campaign order, `next()`/`prev()` | `regions()`, `levels()`, `level(id) -> LevelRecord` (re-parsed and validated), `next(id)`, `region_of(id)`; implements `LevelSource` | `DataLoader`; constants of Input, Rope, Marching, Troop Gen, HUD for the invariants; registers ids with Save |
| `WorldMapModel` | Nothing persistent (derived) | `derive() -> MapState`, `is_unlocked(id)`, `current_node()`, `pending_celebrations()` | `SaveService` getters, `CampaignData` |
| `StarsRewards` | Match tracker (`keeps_lost`), held goals working copy, last `WinReport` | `score_win`, `win_report`, `score_conquest`, `conquest_reward`, `on_match_built`; implements `ScoreKeeper` | `Wallet`, `SaveService`, `CampaignData`; `keep_captured` from `SimEvents` |
| `UnitRoster` | Kinds per race (`UnitStats`) | `unit_for(race, level)`, `kinds()`; implements `UnitProvider` | Data |
| `Factions` | Race records, `LevelModifiers` | `race_of(owner)`, `races()`; implements `RaceModifiers` | `RaceCollection.active_race()`, `CampaignData` |
| `UnitCards` | Card levels, per-match launch counters | `upgrade_card`, card getters, `veteran_for_launch`; implements `LaunchPolicy`; signal `card_upgraded` | `Wallet`, `SaveService`, `RaceCollection.is_owned`, `UnitRoster` |
| `RaceCollection` | Owned set, active race | `collection()`, `is_owned`, `active_race`, `can_unlock`, `unlock`, `set_active`; signals `race_unlocked`, `active_race_changed` | `Wallet`, `SaveService`, `Factions` |

### Presentation

| Module | Owns | Consumes | Engine APIs |
|---|---|---|---|
| `TableView` (`KeepSprites`, `RopeLayer`, `PawnLayer`, `InputFeedbackLayer`) | Visual-only state (pop timers, flash gap per keep, fades) | `MatchSim.view()`, `drain_events()`, `PointerInput` feedback, `RopeLinks.tie_legal` | `Node2D`, `CanvasItem._draw` (4.7 line change verified), `MultiMeshInstance2D` (⚠ U7; AD-6), `_draw()` fallback |
| `HudScreenLayer` | Strip queue and timers, strength bar | Same + `LevelState.state()`, `Strings` | `CanvasLayer`, `Control`, safe area (⚠ U10) |
| Menus (`TitleScreen`, overlays, `TransitionCover`) | Layout and animation; raises `overlay_closed(kind)` | `ScreenFlow`, `SaveService.best_time`, `WorldMapModel.is_unlocked`, `StarsRewards.win_report`, `LevelState.elapsed_time` | `Control`, `Button`, `create_tween()` (LOW), dual focus (verified 4.6) |
| `WorldMapView` | Sequence playback state, highlight | `WorldMapModel`, `ScreenFlow` (`message_pending`, `message_withdrawn`), Menus `overlay_closed`, `StarsRewards`, `PlatformEvents` | `Control`/`TextureButton`, `create_tween()`, `Tween.tween_await()` (verified 4.7, optional) |
| `CollectionScreen` | Selection, reveal state | `RaceCollection`, `UnitCards`, `Wallet`, `Factions`, `UnitRoster`, `ScreenFlow` | `Control`, `ScrollContainer` (LOW) |

### Dependency diagram

```
 Presentation:  TableView  HudScreenLayer  Menus  WorldMapView  CollectionScreen
                    │            │           │         │              │
 Feature:       RivalAI  CampaignData  WorldMapModel  StarsRewards  UnitRoster  Factions  UnitCards  RaceCollection
                    │    (LevelSource)      │       (ScoreKeeper) (UnitProvider)(RaceModifiers)(LaunchPolicy)
 Core:          MatchSim ─ KeepTable, TroopGeneration, KeepLevels, RopeLinks, Marching, LevelState
                MatchRunner   MatchSession            Wallet
                    │              │                    │
 Foundation:    PointerInput ◄─(HitTestProvider, impl. RopeLinks)   ScreenFlow   SaveService ◄─(migrations, lookups registered from above)
                InputAdapter   PlatformEvents   DataLoader   Strings   SeededStream   AppRoot (wires all)
 Platform:      Godot 4.7.2 (SceneTree, Input, FileAccess, JSON, Translation, Compatibility renderer)
```

Core interfaces filled from Feature (dependency inversion; UAT-1 defaults in brackets):
`LevelSource` [CampaignData], `UnitProvider` [baseline pawn], `LaunchPolicy` [never veteran],
`RaceModifiers` [identity], `ScoreKeeper` [`win_stars` 1, no gold]. Core never imports a Feature class.

## Data Flow

Everything runs on the main thread. No data flow crosses a thread boundary: no `Thread`, no
`WorkerThreadPool`, synchronous file writes (Save keeps a write under 50 ms, its AC22). A
thread is added only by an ADR if the phone spike shows a need.

### 1. Frame update path (one rendered frame in a Level)

```
Engine frame
 ├─ InputAdapter._unhandled_input(event)      engine events → PointerEvent records (UI Controls consumed first)
 ├─ AppRoot/Level _process(delta)
 │   ├─ PointerInput.frame_update()           frame group: state machine, drag feedback, pointer_active,
 │   │                                         F1/F6 via HitTestProvider (RopeLinks); emits tie_released / cut_tapped
 │   │        └─(signal)→ MatchSession → MatchSim.queue_player(cmd)   [Armed: RopeLinks.tie_legal checked on arrival]
 │   ├─ MatchRunner: acc += delta; while acc ≥ 1/60 and n < max_steps_per_frame and not paused:
 │   │        MatchSim.step()  (see 2)        ; acc −= 1/60
 │   ├─ TableView / HudScreenLayer             read MatchSim.view() (latest completed step), drain SimEvents,
 │   │                                         read PointerInput feedback; draw. No interpolation (AD-1)
 │   └─ AppRoot end-of-frame: SaveService.end_of_frame()  → flush() if Dirty since the last attempt
 └─ Render
```

Data: `PointerEvent` (sync call, adapter → PointerInput); `InputCommand` (signal → queue);
`MatchView` (shared read-only state: packed arrays owned by the sim, read by views); `SimEvent`
list (buffer, drained once per frame). Pause: `ScreenFlow.pause_state_changed` → `MatchRunner`
stops stepping; Input's frame group and the HUD keep running (Armed preview, Input rule 6).

### 2. Step path (one 1/60 s step inside `MatchSim.step()`)

```
step S
 −1  PointerInput.step()            swipe test → cut_swiped queued; origin-captured check; trail   (decided 2026-12-02)
  0  RopeLinks.phase_input()        apply queued ties/cuts in received order (Armed: step 0 holds the first tie + later ones)
  1  TroopGeneration.phase_beats()
 1b  RivalAI.phase_decide()         when its think timer fires: cuts, then ties (same tie_legal as the player)
  2  RopeLinks.phase_sends()        ascending rope_id → Marching.launch() (unit_for, veteran_for_launch); cut ropes → Fading
  3  Marching.phase_march()
  4  Marching.phase_clashes()
  5  Marching.phase_arrivals()      keep id ascending, own side first, seq; on capture MatchSim dispatches, in order:
                                    TroopGeneration.on_captured → KeepLevels.on_captured → RopeLinks.on_captured
                                    → RivalAI.on_captured → ScoreKeeper.on_captured; relay = RopeLinks.ally_arrived_full (sync)
  6  KeepLevels.phase_recompute() → RopeLinks.on_level_dropped()
  7  LevelState.phase_test()        on decision: SimEvents match_ending, match_won/lost; RivalAI.on_match_ending
```

`clock_started` is pushed before phase −1 of step 0. Capture consequences are **ordered calls by
the orchestrator**, not signals, so the same-step order is explicit and deterministic
(Troop Marching rule 12). Every presentation-facing event (`rope_tied`, `rope_cut`, `tie_refused`,
`pawn_clashed`, `keep_hit`, `keep_reinforced`, `keep_captured`, `level_rose`, `level_dropped`,
gained troops, `pawn_lost`, `match_ending`, …) is appended to `SimEvents` with its step number;
the HUD drains them after the frame's steps, so a frame that ran two steps shows both steps'
events and the flash gap (21 steps) is counted in steps, not frames.

### 3. Event / signal path between services (outside the step)

| Event | Producer → consumer | Kind |
|---|---|---|
| `start_requested(level_id)`, `match_quit`, `pause_state_changed` | ScreenFlow → MatchSession, MatchRunner | Signal |
| result overlay request `{outcome, level_id, stars, time}` | MatchSession → ScreenFlow | Sync call (allowed: up-to-down) |
| `pause_allowed` | MatchSession → ScreenFlow | Sync call |
| `lock()` / `unlock()` | ScreenFlow → PointerInput | Sync call (Screen Flow's direction-rule exception) |
| `back_pressed`, `pause_pressed` | PointerInput, HUD → ScreenFlow | Signal |
| `app_backgrounded` / `app_foregrounded` / `back_requested` | PlatformEvents → ScreenFlow, SaveService (retry), WorldMapView (freeze), CollectionScreen (freeze reveal, decided 2026-12-02) | Signal |
| `message_raised(kind, payload)`, `save_recovered`, `profile_reset` | SaveService → ScreenFlow; `profile_reset` → Wallet, UnitCards, RaceCollection, StarsRewards | Signal |
| `message_withdrawn`; `message_pending()` | ScreenFlow → WorldMapView; query from WorldMapView, CollectionScreen | Signal; sync query |
| `overlay_closed(kind)` | Menus overlays → WorldMapView, CollectionScreen | Signal |
| `currency_changed`, `card_upgraded`, `race_unlocked`, `active_race_changed` | Army services → CollectionScreen, WorldMapView badge | Signal |
| `screen_changed`, `overlay_opened` | ScreenFlow → ScreenHost/OverlayHost (and Audio later) | Signal |

Signals are typed and connected with `signal.connect(callable)` (deprecated-apis: no string
connects). No global event bus.

### 4. Save / load path

```
Launch (Init order, 5)                       Deciding step S (win)                     Conquest on the map
SaveStorage.read(progress) ─► parse         MatchSession:                             WorldMapView (Idle → Celebrating):
  ├ fail → backup → fail → .corrupt, fresh    ScoreKeeper.score_win(id, time)          sequence + fog clear (skippable,
  ├ newer → Read-only (fresh in memory)         └ Wallet.add_currency → report_block      frozen in background)
  └ older → MigrationRegistry v1→…→v5           (wallet), report_block(stars)          then, decided 2026-12-02:
       on a copy (pure steps)                 Save.record_level_result(id, stars, t)    Save.set_map_position(level)
  → rule 10 checks (ids, ranges,              Save.flush()  ── one write ──►           StarsRewards.score_conquest(region)
     held-goals count)                        (end_delay 90 ticks) → ScreenFlow           Save.record_region_conquered(region)
  → write-back (migrated) or Dirty            result overlay request                    Save.flush() ── one write ──►
  → owners read blocks: block(name)
```

- **Serialised:** the progress profile (`version`, `levels{id: {beaten, best_stars, best_time|null, plays}}`, `conquered[]`, `map_position`, `first_run_done`, `saved_at`, `blocks{wallet, cards, collection, stars}`) and the settings file. Owned and serialised by `SaveService` only; each named block's content is owned by its system and stored opaque.
- **Never serialised:** a match in progress, the current screen, rival state, anything derivable from level data (Save rule 4).
- **Writes:** end-of-frame flush after any reported change; explicit `flush()` by MatchSession (deciding step) and WorldMapView (conquest); retry on `app_backgrounded` when Dirty from a failure.
- **Migration notice (decided 2026-12-02):** a UAT-1 save opened in UAT-2 shows one message box "Your progress was updated: +X gold, +Y diamonds" once after migration. Steps stay pure: each step may append a grant note to the migration context it returns (data, not a call); after a successful migrated load `SaveService` raises one `message_raised(&"progress_updated", {gold, diamonds})`, queued by Screen Flow like the other one-time messages. Exact payload and wording go to ADR-0005/ADR-0010 and the Save GDD.

### 5. Initialisation order (`AppRoot._ready`)

1. `Log`, `Strings`, `PlatformEvents`, `SaveStorage`.
2. `DataLoader`: global tuning files (Troop Gen, Keep Levels, Rope, Marching, Input, Rival, HUD constants); out-of-range globals clamped and logged in shipped builds, error in development (Campaign Level Data rule 8 policy).
3. UAT-2: `Factions`, `UnitRoster` data (races, `UnitStats`, budgets U1–U3), `EconomyData` (prices, amounts, E5 check).
4. `CampaignData.load_all()`: parse and validate every level and region; drop failures (shipped) or stop (dev); build the sequence.
5. Registrations with Save: `CampaignData` → known level/region ids; `StarsRewards` → `register_goal_names`; each UAT-2 owner → its migration step.
6. `SaveService.load_settings()`, then `load_profile()` (parse → migrate → check → write-back) → one-time messages queued.
7. Army owners read their blocks (`block(name)`), run their own checks, `report_block` again if they corrected anything.
8. `PointerInput`, `ScreenFlow` (transitions table from data), `ScreenHost`/`OverlayHost`; wire signals.
9. `ScreenFlow.start()` → Title; queued messages show over it, one at a time.

A match is built later, on `start_requested`: `CampaignData.level(id)` (re-parsed and
re-validated) → `MatchSession` builds `MatchSim` (init order: KeepTable → TroopGeneration →
KeepLevels → RopeLinks → Marching → RivalAI reseed → ScoreKeeper `on_match_built`; Factions
`race_of` resolved and frozen) → `RopeLinks` registered as `PointerInput`'s provider → Armed or Running.

## API Boundaries

GDScript, statically typed. Signatures are the contract; bodies are not. Every public method has
a doc comment in code (coding standards). Engine types used: `RefCounted`, `Node`, `Signal`,
`Callable`, `StringName`, `PackedInt32Array`, `PackedFloat32Array`, `PackedVector2Array`,
`Dictionary`, `Array[T]` — all present in 4.3 and unchanged in the 4.4–4.7 breaking-change
tables; `@abstract` is 4.5+ (verified, current-best-practices). 4.7 rule: an override of a
typed method needs an explicit `return` (verified).

### Foundation: Touch & Mouse Input

```gdscript
### Defined by Input (Foundation); implemented by RopeLinks (Core). Input never names Rope Links.
@abstract
class_name HitTestProvider extends RefCounted
@abstract func keeps() -> Array[KeepHit]            # centre, keep id, is_player flag
@abstract func cuttable_ropes() -> Array[RopeSegment] # player's Extending/Active ropes, lane-adjusted
@abstract func blocking_keep(origin: int, target: int) -> int   # -1 when none (Rope Links F6)

class_name PointerInput extends RefCounted
signal tie_released(from_keep: int, to_keep: int)    # to_keep -1 = none
signal cut_tapped(rope_id: int)
signal cut_swiped(rope_id: int, t: float)
signal gesture_cancelled
signal back_pressed
signal pause_pressed
signal mute_toggled
signal hint_shown(kind: StringName)
func set_hit_test_provider(p: HitTestProvider) -> void   # null outside a Level
func lock() -> void
func unlock() -> void
func push_event(e: PointerEvent) -> void   # from InputAdapter, frame time
func frame_update() -> void                # every rendered frame, every match state
func step() -> void                        # phase −1 of every match step (decided 2026-12-02)
func drag_feedback() -> DragFeedback       # pointer, origin, target, over_origin; null when no drag
func swipe_trail() -> PackedVector2Array
func pointer_active() -> bool
```
Invariants: one active pointer; coordinates are logical 720 × 1,280; no event while locked; a
pointer held through `unlock()` is ignored until released; events are identified by type, never
`device == 0` (verified 4.7). Guarantees: `tie_released`/`cut_tapped` on the frame they happen;
`cut_swiped` only from `step()`.

### Foundation: Screen Flow

```gdscript
class_name ScreenFlow extends RefCounted
signal screen_changed(screen: StringName, payload: Dictionary)
signal overlay_opened(kind: StringName, payload: Dictionary)
signal overlay_dismissed(kind: StringName)
signal pause_state_changed(paused: bool)
signal start_requested(level_id: String)     # first start, Restart, Retry, Next level
signal match_quit
signal message_withdrawn
func request(move: StringName, payload: Dictionary = {}) -> bool   # false + log if illegal or busy
func request_result_overlay(record: MatchResult) -> void           # second call ignored
func set_pause_allowed(allowed: bool) -> void
func on_transition_finished() -> void        # from ScreenHost/OverlayHost: unlocks input
func on_overlay_closed(kind: StringName) -> void  # from Menus (overlay_closed)
func message_pending() -> bool
func is_paused() -> bool
```
Invariants: one screen, at most one overlay, one transition at a time; requests during a
transition are rejected, not queued. Guarantees: calls only `PointerInput.lock()/unlock()` and
`SaveService.delete_progress()`; everything else it says is a signal.

### Foundation: Save & Progress

```gdscript
class_name SaveService extends RefCounted
signal message_raised(kind: StringName, payload: Dictionary)  # restored_backup, unreadable, newer_version, not_saved, progress_updated
signal save_recovered
signal profile_reset
func _init(storage: SaveStorage, clock: Callable) -> void
func register_known_ids(level_ids: PackedStringArray, region_ids: PackedStringArray) -> void
func register_goal_names(names: Array[StringName], beaten_goal: StringName) -> void
func register_migration(from_version: int, step: Callable) -> void  # step(profile: Dictionary, ctx: MigrationContext) -> Dictionary
func load_settings() -> void
func load_profile() -> void                 # once; before the Title
func record_level_result(level_id: String, stars: int, time: float) -> void
func record_level_played(level_id: String) -> void
func record_region_conquered(region_id: String) -> void
func set_map_position(level_id: String) -> void
func set_first_run_done() -> void
func report_block(name: StringName, data: Dictionary) -> void   # replaced, not merged
func block(name: StringName) -> Dictionary                       # {} if never reported
func flush() -> bool                        # synchronous; true in Read-only without writing
func end_of_frame() -> void                 # flush() if a change was reported since the last attempt
func delete_progress() -> void              # raises profile_reset before returning
# read-only getters
func level_result(level_id: String) -> LevelResult   # null if none
func best_time(level_id: String) -> Variant          # float or null
func conquered_regions() -> PackedStringArray
func map_position() -> String
func first_run_done() -> bool
func settings() -> Dictionary
func set_setting(key: StringName, value: Variant) -> void
```
Invariants: callers never hold a reference into the profile (getters return copies or values).
Guarantees: never calls another system; writes never overlap; a failed write leaves live and
backup untouched; progress only grows except by `delete_progress()` and rule 10 corrections.
`SaveStorage` (abstract): `read(kind) -> String`, `write_atomic(kind, text) -> bool`,
`quarantine(kind) -> void`, `delete(kind) -> bool`; `FileSaveStorage` uses `user://` (⚠ U1),
`MemorySaveStorage` serves tests.

### Core: the match

```gdscript
class_name MatchSim extends RefCounted
func build(record: LevelRecord, ctx: MatchContext) -> void   # ctx: tuning, UnitProvider, LaunchPolicy, RaceModifiers, ScoreKeeper, PointerInput
func queue_player(cmd: InputCommand) -> void   # tie(from,to) or cut(rope_id[, t]); Armed: judged on arrival
func step() -> void                             # phases −1..7; no-op unless Running
func view() -> MatchView                        # read-only: keeps, ropes, pawns, state
func drain_events() -> Array[SimEvent]
func elapsed_time() -> float                    # Level State F3
func state() -> StringName                      # &"armed", &"running", &"ending", &"closed"
func discard() -> void

class_name RopeLinks extends HitTestProvider
func tie_legal(origin: int, target: int, owner: int) -> StringName   # &"ok" or a refusal
func tie(origin: int, target: int, owner: int) -> StringName         # Rival AI and phase 0
func cut(rope_id: int, owner: int) -> bool
func ropes() -> Array[RopeInfo]                                        # with tied_step (rope age)
func ally_arrived_full(keep: int, pawn: int) -> StringName            # &"relayed" or &"no_rope", synchronous

class_name Marching extends RefCounted
func pawns_in_flight(owner: int) -> int        # Marching state only
func marching_strength(owner: int) -> int
func incoming(keep: int, owner: int) -> int
func pawn_view() -> PawnView                    # packed arrays: pos, owner, kind, size, veteran, facing

### Core-side interfaces implemented in Feature (UAT-1 defaults in Core)
@abstract class_name UnitProvider extends RefCounted
@abstract func unit_for(owner: int, level: int) -> UnitStats
@abstract class_name LaunchPolicy extends RefCounted
@abstract func veteran_for_launch(owner: int, kind_id: StringName) -> bool
@abstract class_name RaceModifiers extends RefCounted
@abstract func level_modifiers(owner: int) -> LevelModifiers
@abstract class_name ScoreKeeper extends RefCounted
@abstract func on_match_built(level_id: String) -> void
@abstract func on_captured(keep: int, old_owner: int, new_owner: int) -> void
@abstract func score_win(level_id: String, time: float) -> int   # stars 1–3
```
Invariants: only `MatchSim` calls phase methods; only Troop Generation and Marching write
`troops`, only Keep Levels writes `level`; nothing outside the sim mutates sim state; the rival
uses the same `tie`/`cut`. Guarantees: same `LevelRecord`, seed and `InputCommand`s on the same
steps → same state and `SimEvent`s (TR-levelstate-006).

`MatchSession` (Core) owns the deciding-step recording: `score_win` → `record_level_result`
(or `record_level_played`) → `flush()` → after 90 end-delay ticks → `request_result_overlay`.

### Core: economy

```gdscript
class_name Wallet extends RefCounted
signal currency_changed(currency: StringName, balance: int)
func balance(currency: StringName) -> int
func add_currency(currency: StringName, amount: int, reason: StringName) -> int   # capped at balance_cap
func can_afford(currency: StringName, cost: int) -> bool
func spend_currency(currency: StringName, cost: int) -> bool
func star_gold(level_id: String) -> int
func win_gold(level_id: String) -> int
func region_diamonds(region_id: String) -> int
func card_upgrade_cost(card_id: StringName, to_level: int) -> int
func race_unlock_cost(race_id: StringName) -> int
```
Calls only `SaveService.report_block(&"wallet", …)`; re-reads on `profile_reset`.

### Feature

```gdscript
class_name CampaignData extends RefCounted           # implements LevelSource
func regions() -> Array[RegionRecord]
func levels() -> Array[LevelRecord]                  # loaded (valid) only, campaign order
func level(id: String) -> LevelRecord                # re-parsed and re-validated; null + reason on failure
func next(id: String) -> String                      # "" = none
func prev(id: String) -> String
func region_of(id: String) -> String

class_name WorldMapModel extends RefCounted
func derive() -> MapState                            # node states F1, region states F2, current node F3
func is_unlocked(level_id: String) -> bool
func pending_celebrations() -> PackedStringArray     # conquered, not in Save's set, campaign order

class_name StarsRewards extends ScoreKeeper
func win_report() -> WinReport
func score_conquest(region_id: String) -> int
func conquest_reward(region_id: String) -> int

class_name UnitCards extends LaunchPolicy
signal card_upgraded(card_id: StringName, level: int)
func upgrade_card(card_id: StringName) -> bool

class_name RaceCollection extends RefCounted
signal race_unlocked(race_id: StringName)
signal active_race_changed(race_id: StringName)
func is_owned(race_id: StringName) -> bool
func active_race() -> StringName
func can_unlock(race_id: StringName) -> bool
func unlock(race_id: StringName) -> bool
func set_active(race_id: StringName) -> void

class_name Factions extends RaceModifiers
func race_of(owner: int) -> StringName               # resolved at match build, frozen
```

### Presentation

- Menus overlays emit `overlay_closed(kind: StringName)` on the frame the close fade ends; `ScreenFlow.on_overlay_closed()` is wired to it.
- `CollectionScreen.collection_badge() -> bool` is the one call into a screen (read by `WorldMapView`; Collection & Upgrade Screens rule 15).
- Views receive services through `setup(services: Services)` before entering the tree; they never construct services or reach them globally.

## ADR Audit

**No ADRs exist** (`docs/architecture/adr-*.md`: none; the Status/Summary/Domain scan returned
nothing). The quality table is therefore empty, and this is a finding, not a pass: none of the
decisions in this document is yet recorded where stories can cite it.

| ADR | Engine Compat | Version | GDD Linkage | Conflicts | Valid |
|---|---|---|---|---|---|
| — (none) | — | — | — | — | — |

### Traceability coverage

All 92 baseline requirements: **0 covered by an ADR, 92 gaps.** Each gap is assigned below to
the ADR that will cover it (Required ADRs). Grouped:

| Requirements | Covered by (to write) |
|---|---|
| TR-marching-001…007, 009; TR-troopgen-001…003; TR-keeplevels-001…003; TR-rope-001…003, 005; TR-levelstate-001…003, 005…007; TR-rival-001…003; TR-cards-002 | ADR-0001 Match simulation |
| TR-input-003 (step group placement), TR-rope-004, TR-input-005 | ADR-0001 + ADR-0007 |
| TR-cross-001; TR-save-008; TR-economy-002; TR-colscreens-001 (event wiring) | ADR-0002 Composition & events |
| TR-screenflow-001…006; TR-save-010 (background retry); TR-worldmap-003 | ADR-0003 Screen flow & platform glue |
| TR-troopgen-004; TR-rival-004; TR-campaign-001…006; TR-roster-001; TR-factions-002; TR-worldmap-005; TR-hud-005; TR-menus-003; TR-colscreens-002 (data) | ADR-0004 Data formats & validation |
| TR-save-001…007, 009; TR-levelstate-004; TR-economy-003; TR-stars-003; TR-worldmap-002, 004 | ADR-0005 Save |
| TR-hud-001…004; TR-marching-008 (draw side) | ADR-0006 Rendering |
| TR-input-001, 002, 004, 006, 007 | ADR-0007 Input |
| TR-hud-005, TR-menus-003 (strings) | ADR-0008 Strings |
| TR-marching-008, TR-rope-006, TR-input-008, TR-save-009, TR-hud-002 | ADR-0009 Performance budgets |
| TR-economy-001; TR-stars-001, 002; TR-factions-001; TR-cards-001; TR-collection-001, 002; TR-menus-002 (`win_report`) | ADR-0010 Army-layer contracts |
| TR-worldmap-001 | ADR-0002 (stateless derivation as a principle) + World Map stories; no own ADR needed |

## Required ADRs

At `workflow: standard` only the **critical** ADRs (marked ★) are required before coding.
Foundation first. Each records the decided architecture decision (AD-n, decided 2026-12-02 by the user) and stays an open item until written and Accepted.

**Must have before coding starts (Foundation and Core) — critical ★**

1. ★ ADR-0001 **Match simulation: fixed-step clock, per-step order (phase −1 … 7), determinism and struct-of-arrays state** — records AD-1, AD-7 and AD-8. Covers the marching/rope/generation/levels/level-state/rival TRs above. Domain: Core, GDScript.
2. ★ ADR-0002 **Composition root, dependency injection, signals and the per-step event buffer** — records AD-2. Direction rules of Save, Screen Flow, Input, Wallet; no gameplay autoloads.
3. ★ ADR-0003 **Screen and overlay management, input lock, pause without `SceneTree.paused`, and the UAT platform glue (`PlatformEvents`)** — records AD-5; Screen Flow OQ7, OQ9; consumers of background/foreground: Screen Flow, Save, World Map sequences, Collection unlock reveal (decided 2026-12-02).
4. ★ ADR-0004 **Data formats and the load/validate pipeline** — records AD-3; Campaign Level Data OQ3; Troop Marching "file layout is an ADR"; dev-stop vs shipped drop/clamp; hot reload.
5. ★ ADR-0005 **Save format, location, atomic write, backup, schema versions and the migration registry** — records AD-4; Save OQ1, OQ2, OQ7; Faction Collection OQ7; v1 (UAT-1) → v5 (UAT-2) step order; `set_map_position` before the conquest flush so a conquest is one write (decided 2026-12-02, cross-review P4-I1); the one-time "progress updated" message after migration (decided 2026-12-02).
6. ★ ADR-0006 **Table rendering and pawn drawing (2D, Compatibility), portrait 720 × 1,280 stretch, no interpolation** — records AD-6; Accepted only after the 600-pawn phone spike confirms MultiMesh or selects the `_draw()` fallback.
7. ★ ADR-0007 **Input pipeline and the hit-test provider interface** — Touch & Mouse Input OQ8, OQ10: one-pointer rule on multi-touch hardware, touch/mouse emulation settings, OS cancel, Input defines `HitTestProvider` and Rope Links implements it.

**Should have before the relevant system is built**

8. ADR-0008 **Strings and localization-ready text** (CSV `Translation` + `tr()`, one language in UAT) — before the first UI story.
9. ADR-0009 **Performance budgets and the device measurement method** — frame 16.6 ms; sim step ≤ 2 ms worst case (marching phases 3–5 ≤ 0.5 ms at 600 pawns, Rope Links ≤ 0.2 ms, Input ≤ 0.1 ms, all "targets to confirm"); HUD draw; ≤ 300 draw calls; ≤ 512 MB; save write ≤ 50 ms; minimum phone named. Before Production; its numbers come from the Technical Setup spike.
10. ADR-0010 **Army-layer service contracts** (wallet, cards, collection, stars; named blocks; `profile_reset` re-read; migration steps and their grant notes) — before the first UAT-2 story.
11. ADR-0011 **Mobile export pipeline** (export presets, 4.7.2 templates, Android first, signing; `commands.build`) — before the first phone build (systems-index High-Risk: Mobile Platform Integration).

**Can defer to implementation**

- Audio buses and music switching (Vertical Slice, Audio GDD).
- Settings file keys and screen (Vertical Slice).
- GDExtension port of marching phases 3–5 (only if the spike fails AC-M43; `godot-gdextension-specialist`).
- Scrolling map or table for later regions (before region 3: Campaign Level Data OQ4, World Map OQ5).
- Save obfuscation (store build).

## Architecture Principles

1. **The match is a pure, deterministic, engine-free simulation.** `MatchSim` and its systems are `RefCounted` objects stepped in a fixed order at 1/60 s; no randomness except the rival's seeded stream; no `Node`, no wall clock. Presentation reads the latest completed step and never runs inside one. (Pillar 2: a board you read at a glance needs a board that never lies.)
2. **Inject, don't reach.** One composition root builds every service and hands each the collaborators it may call. No gameplay autoloads. The GDDs' direction rules become constructor parameters, so a forbidden call cannot compile without changing the wiring.
3. **Derive, don't store.** Save keeps only what was earned; unlocks, region states, the current node and starting levels are derived each time from Save + content (Save rule 4, World Map rule 2).
4. **Data in files, invariants at load.** Every gameplay value and every player-facing string lives in `assets/data/`; every file is validated at load with the owning GDD's invariants; development builds stop loudly, shipped builds drop a bad level or clamp a bad global and log it.
5. **Engine APIs behind adapters where the reference is silent.** File I/O, JSON, RNG, input events, lifecycle notifications and MultiMesh each sit behind one adapter with a test fake, and each has a 4.7.2 verification task before its ADR is Accepted.

### Architecture Decisions (decided 2026-12-02, user)

Each is decided; the ADR named records it in full. Alternatives are listed only as the short
rationale for the record.

| ID | Decision | Rationale (alternatives considered) | ADR |
|---|---|---|---|
| AD-1 | **Match clock: our own step accumulator in `MatchRunner._process(delta)`** calls `MatchSim.step()` once per 1/60 s of elapsed time, at most `max_steps_per_frame` (data, default 4) per frame; excess time is dropped and logged. Pause = the runner does not step. No render interpolation: views draw the latest completed step. | Keeps the sim engine-free and headless-testable, and gives Screen Flow rule 5's pause exactly. Rejected: the engine physics tick (couples the match to physics settings the game does not use; catch-up limit an engine setting) and one step per rendered frame (game speed would follow frame rate). | ADR-0001 |
| AD-2 | **One `AppRoot` composition root injects every service; typed signals between services; ordered direct calls inside the step; a per-step `SimEvents` buffer drained by presentation.** No gameplay autoloads, no global event bus. | Satisfies the DI coding standard and makes the GDDs' direction rules structural; same-step capture consequences run in an explicit order. Rejected: autoload singletons (global state in tests, direction rules unenforceable), a global event bus (implicit listener order). | ADR-0002 |
| AD-3 | **JSON for campaign content and gameplay tuning** (`assets/data/levels/*.json`, `regions/*.json`, `tuning/*.json`), validated by typed loaders (missing or wrong-typed field = Rejected); **`.tres` custom Resources for presentation sizes and timings** (`ui/hud.tres`, `menus.tres`, `collection.tres`, `world_map.tres`); **one CSV strings file** imported as a Translation and read with `tr()`. | Strict parse-failure rule and trivial dev hot reload where invariants matter; inspector tuning where they do not; GDD file names stay valid; Localization later adds columns. Rejected: all-`.tres` (a missing field silently takes a default), all-JSON (no inspector for visual tuning). | ADR-0004, ADR-0008 |
| AD-4 | **Save as JSON text in `user://`** (`progress.json`, `progress.json.bak`, `progress.json.tmp`, `settings.json`); write protocol: write temp, check every `store_*` returned `true`, close, re-open and parse, remove old backup, rename live → backup, rename temp → live. **Schema v1 at UAT-1; UAT-2 migration steps v1→v2 `wallet`, v2→v3 `cards`, v3→v4 `collection`, v4→v5 `stars`** (pure functions registered with `SaveService.register_migration`). No obfuscation in UAT. | Keeps unknown blocks and ids untouched (Save rules 9, 10) and device-independent (rule 13); readable for support; `wallet` before `stars` as Save rule 9 requires. Rejected: `ConfigFile` (awkward nesting), binary `store_var` or a saved `Resource` (opaque; loading a user-writable `.tres` can run code). | ADR-0005 |
| AD-5 | **One persistent root scene with a `ScreenHost` (one screen) and an `OverlayHost` `CanvasLayer` (at most one overlay)**, driven by the pure `ScreenFlow` state machine; **pause is Screen Flow's own flag** (the runner stops stepping); `SceneTree.paused` is not used. UAT platform glue in one `PlatformEvents` node. | Services outlive screen changes without autoloads; lock, fades and pause sit in one place; the state machine is unit-testable. Rejected: `change_scene_to_packed` (needs autoloads), all screens instanced at once (memory, manual process disabling). | ADR-0003 |
| AD-6 | **Pawns drawn by one `PawnLayer` using `MultiMeshInstance2D`** (per-instance transform, colour and custom data; small canvas shader for bob, facing and frame), **fallback a single custom `_draw()`**; the choice is settled by the 600-pawn phone spike. Ropes and slot dots in one `_draw()` layer; keeps are nodes. Rope widths set for 4.7's featherless lines. | One draw call for all pawns regardless of Compatibility batching. Rejected: one node per pawn (600 node updates per frame from GDScript). | ADR-0006 |
| AD-7 | **Input's per-step work runs in phase −1**, before phase 0 of the per-step order; its `cut_swiped` events join the queue phase 0 applies on the same step. | A swipe cut applies on the step it is detected. Rejected: inside phase 0 (two input sources to order), after phase 7 (every swipe a step late). | ADR-0001, ADR-0007 |
| AD-8 | **Rival randomness from the engine `RandomNumberGenerator`** behind `SeededStream` (`reseed(seed)`, `randf()`), **locked by a fixed-output unit test** (first 16 draws for a fixed seed), also run on the phone in the spike. | No generator to maintain; any engine change on upgrade fails the test. Rejected: our own integer generator (relies on unverified `int` overflow behaviour); kept as the fallback if the golden values differ between Windows and Android. | ADR-0001 |

Related design decisions of 2026-12-02 this document follows: phase −1 (AD-7); `set_map_position`
before the conquest flush, so a conquest is one save write (data flow §4, ADR-0005); one
"progress updated: +X gold, +Y diamonds" message after a UAT-1 → UAT-2 migration (data flow §4,
ADR-0005/0010); the Collection unlock reveal freezes in the background like the World Map's
sequences (data flow §3, ADR-0003); the Green Vale split — region `gv` (order 1) holds gv-01–03,
region `r2` "Forest" (order 2) holds gv-04–05, r3–r5 are fog-only records (Campaign Level Data rule 12).

## Open Questions

Open items below remain open after the 2026-12-02 decisions: the ADRs still to write (§ Required
ADRs, critical ★ 0001–0007), the Technical Setup gate prerequisites, and the unverified engine
claims.

### Minimum phone (reference class, decided 2026-12-03)

No physical device is named yet. Every "on the minimum phone" acceptance criterion, the P2 spike
and ADR-0009's numbers are measured on a device that meets this class and is no faster than it.

| Item | Reference class |
|---|---|
| OS | Android 10 (API 29) or newer |
| SoC | MediaTek Helio G85 class: 2× Cortex-A75 @ 2.0 GHz + 6× Cortex-A55, Mali-G52 MC2 GPU |
| Graphics | OpenGL ES 3.0+ (Compatibility renderer); Vulkan not required |
| RAM | 3 GB total (app budget ≤ 512 MB, P1) |
| Screen | 720 × 1,600 (HD+), ~6.5", 60 Hz |
| Storage | eMMC 5.1 (the ≤ 50 ms save write is measured on this class) |
| Example devices | Redmi 9 / Redmi Note 9 (Helio G85), or any 2020–21 phone with the same SoC and GPU |
| iOS | Set when the iOS target is scheduled (Android first) |

Until a device of this class is in hand, the device criteria and the spike stay open. Desktop
numbers are not evidence.

### Technical Setup gate prerequisites

| # | Item | Owner | Feeds |
|---|---|---|---|
| P1 | **Device performance budgets**: minimum phone = the reference class above (Android first; iOS later); confirm frame 16.6 ms, sim step ≤ 2 ms worst case (marching phases 3–5 ≤ 0.5 ms at 600 pawns, Rope Links ≤ 0.2 ms, Input ≤ 0.1 ms — all GDD "targets to confirm"), HUD draw budget, ≤ 300 draw calls, ≤ 512 MB, save write ≤ 50 ms | technical-director, performance-analyst, user (device) | ADR-0009 |
| P2 | **600-pawn phone spike**: gv-05 layout, 30 ropes, GDScript struct-of-arrays sim + MultiMesh `PawnLayer` (then the `_draw()` fallback if needed); also measures the save write and runs the RNG fixed-output test on the device | performance-analyst, godot-gdscript-specialist, godot-specialist | ADR-0001, ADR-0006, ADR-0009 |
| P3 | **First mobile export**: no `export_presets.cfg`, no 4.7.2 export templates installed, `commands.build` unset; an Android export must run before P2 can | devops-engineer | ADR-0011 |
| P4 | **Engine checks** on the installed 4.7.2 for every claim U1–U18 below; confirmed facts added to `docs/engine-reference/godot/` (a Core/Platform page). **Done 2026-12-03**: facts in `modules/core-platform.md`, evidence in `verification/2026-12-03-p4/`; device follow-ups (U3, U5, U6, U7, U10, U13) run in P2 | godot-specialist | ADR-0003, 0004, 0005, 0006, 0007 |

### Unverified Godot 4.7 API claims (U1–U18)

Not covered by `docs/engine-reference/godot/` ("NOT SOURCEABLE" unless marked partly verified).
An ADR that relies on one is not Accepted until it is checked.

| # | API / setting | Used by |
|---|---|---|
| U1 | `FileAccess.open`, `get_open_error()`, `close()`; `DirAccess.rename_absolute()` / `remove_absolute()`; rename over an existing file on Android, iOS, Windows; `user://` location on Android/iOS (only `store_*` returning `bool` since 4.4 is verified) | Save (ADR-0005) |
| U2 | `JSON.parse_string()` / `JSON.new().parse()` + `get_error_line()`; `JSON.stringify()`; numbers parsed as `float` | Data loader, Save |
| U3 | `RandomNumberGenerator.seed`, `.state`, `randf()` determinism across platforms | Rival AI (AD-8) |
| U4 | GDScript `int` 64-bit wraparound on overflow | AD-8 fallback only |
| U5 | `NOTIFICATION_APPLICATION_PAUSED` / `_RESUMED`, `NOTIFICATION_APPLICATION_FOCUS_OUT` / `_IN`, `NOTIFICATION_WM_GO_BACK_REQUEST`; Android `application/config/quit_on_go_back`; any iOS back-swipe event | PlatformEvents (ADR-0003) |
| U6 | `InputEventScreenTouch` (`index`, `pressed`, `canceled`), `InputEventScreenDrag`; `emulate_mouse_from_touch` / `emulate_touch_from_mouse`; OS pointer-cancel delivery; multi-touch delivery (`DEVICE_ID_MOUSE` and type-based identification are verified, 4.7) | Input (ADR-0007) |
| U7 | `MultiMeshInstance2D`, `MultiMesh.use_colors` / `use_custom_data`, `set_instance_transform_2d()`, `set_instance_color()`, `set_instance_custom_data()`, `visible_instance_count` on the Compatibility renderer | PawnLayer (AD-6) |
| U8 | 2D draw-call batching on the Compatibility renderer | `_draw()` fallback (AD-6) |
| U9 | `draw_texture_rect_region()`, `draw_polyline()`, `draw_line()` signatures (partly verified: 4.7 removed the line antialias feather) | TableView |
| U10 | `DisplayServer.get_display_safe_area()` | HUD screen layer |
| U11 | `display/window/handheld/orientation` (portrait), viewport 720 × 1,280 settings (partly verified: 4.7 new-project stretch defaults `canvas_items` / `expand`) | Project settings (ADR-0006) |
| U12 | `ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE / _REPLACE)` for dev hot reload of `.tres` | Data loader (ADR-0004) |
| U13 | `OS.is_debug_build()` / `OS.has_feature("debug")` for the dev-stop vs shipped-drop policy | Data loader |
| U14 | CSV → `Translation` import settings; `TranslationServer` (partly verified: `tr()` usage, 4.6 CSV plural/context columns) | Strings (ADR-0008) |
| U15 | `Time.get_ticks_usec()`; `Performance.get_monitor()` (partly verified: `Time` singleton preferred) | Profiling (ADR-0009) |
| U16 | `Engine.max_fps`; `physics/common/max_physics_steps_per_frame` | Only if AD-1 is ever revisited; not used now |
| U17 | Property name of the 4.5 recursive Control mouse/focus disable (partly verified: the feature is listed) | Overlay input blocking |
| U18 | Frame order: input for a frame is delivered before that frame's `_process(delta)`, so phase −1 sees it on the same frame (AD-7) | MatchRunner, Input (ADR-0001, ADR-0007) |

**Results (P4, 2026-12-03):** checked by probes on the installed 4.7.2 and the 4.7.2-stable source; report `docs/engine-reference/godot/verification/2026-12-03-p4/report.md`, facts in `docs/engine-reference/godot/modules/core-platform.md`. Verified: U3, U4, U9, U12, U15, U17, U18. Verified with changes: U1, U2, U5, U7, U8, U11, U16. Partly checked: U10 (Android needs a device), U13 (exports not checked), U14 (CSV import options not checked). **Contradicted: U6** — an iOS touch cancel arrives as `pressed=false, canceled=false` at (-1, -1); only Android sets `canceled=true` (ADR-0007 must treat both as an abort). Each ADR records the changes that apply to it.

### Other open questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | Write the critical ADRs 0001–0007 from AD-1…AD-8 (all Proposed until the checks they rely on pass) | technical-director via `/architecture-decision` | Before the first story |
| 2 | Can GDScript hold phases 3–5 within 0.5 ms at 600 pawns on the minimum phone (AC-M43), and the whole frame within 16.6 ms with the HUD drawing them? Spike: gv-05 layout, 600 pawns, 30 ropes, Android first | performance-analyst, godot-gdscript-specialist | Technical Setup, before ADR-0006 and ADR-0009 are Accepted |
| 3 | ~~Which phone is the "minimum phone" for every device AC? (P1)~~ Resolved 2026-12-03: a reference class (§ Minimum phone); a physical device of that class is still needed for the spike and device ACs | producer, user | Device before the spike |
| 4 | Mobile export pipeline (P3) | devops-engineer | Technical Setup (ADR-0011) |
| 5 | ~~Engine checks U1–U17 (P4)~~ Done 2026-12-03 (U1–U18, § Results above); device follow-ups in P2 | godot-specialist | — |
| 6 | Payload and wording of the migration "progress updated" message (who computes X and Y: grant notes from the `wallet`/`stars` steps) | technical-director with economy-designer | ADR-0005/0010, before the first UAT-2 story |
| 7 | Cross-review items still open in design: P2-W13 (farming mitigation), P2-W2 (1,226 px fixtures), P4-I1 and P4-I2 decided 2026-12-02 (one-write conquest; the migration message) — confirm in the GDDs | game-designer, economy-designer | Not blocking architecture |
| 8 | `max_steps_per_frame` default (4) and what a dropped step means for the time-based star goal on a struggling phone (time counts steps, so a slowed match is not penalised) | technical-director | ADR-0001 |

