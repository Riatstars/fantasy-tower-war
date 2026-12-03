# Tower War — Master Architecture

## Document Status

- Version: 2
- Status: Written, not yet reviewed — pending `/architecture-review` (which registers the TR-IDs and builds the traceability matrix). The template gives this document no status vocabulary of its own; this line states its state in words.
- Last Updated: 2026-12-04 (revision 2: aligned with the eleven ADR drafts ADR-0001…ADR-0011 as reviewer-approved on 2026-12-04 and the user's decisions of 2026-12-03; first version 2026-12-02)
- Engine: Godot 4.7 (installed 4.7.2.stable), GDScript, Compatibility renderer on every platform (`project.godot` also sets `rendering/renderer/rendering_method.mobile = "gl_compatibility"`, 2026-12-04: the 4.7.2 default of that override is `mobile`, Vulkan — verified), Godot Physics 2D configured (no physics bodies used)
- Platforms: iOS and Android, portrait 720 × 1,280 logical; Windows for desktop playtesting (mouse)
- Settings resolved: `modes.rigor` standard → `workflow` standard, `docs.density` balanced, `review_mode` lean (as instructed), `automation` guided
- Focus: `full`. At `workflow: standard` only the layer map and the critical-ADR list are required; the other sections are included because the full walkthrough was asked for, and are marked where they go beyond the tier.
- GDDs Covered (20 Approved MVP GDDs): troop-generation, keep-levels, rope-links, troop-marching-clashes, level-state-match-flow, rival-ai, campaign-level-data, touch-mouse-input, screen-flow-scene-manager, save-progress, world-map-regions, level-hud, menus-screens, currencies-economy, stars-rewards, unit-roster-stats, factions, unit-cards-upgrades, faction-collection-unlocks, collection-upgrade-screens. Also read: game-concept.md, systems-index.md, gdd-cross-review-2026-12-02.md (open list), design/registry/entities.yaml (134 entries, via `registry.sh list`), design/ux/level-hud.md and world-map.md (by search).
- ADRs Referenced: ADR-0001…ADR-0011, drafted 2026-12-03 and reviewer-approved 2026-12-04, all Status Proposed (acceptance is a separate step with its own conditions); `tr-registry.yaml` holds the 92 baseline IDs (registered 2026-12-04).
- Decisions of 2026-12-03 (user), folded into this revision: every recommendation in the drafts' open sub-decisions accepted (D0), with D1 fixed table depth layers (ropes, pawns, keeps; slot dots in the plaque layer), D2 AD-4 write order (rename live → backup directly), D3 one one-time-message payload `{text_key, args}`, D4 initialisation order (§ Data Flow 5), D5 ADR-0011 identity, keystore custody and toolchain, D6 ADR-0008 and ADR-0011 critical (★, nine in total).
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
| **Input** | HIGH | 4.7: mouse/keyboard `device` is `DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD`, never `0` (verified; Input rule 15 already says so). 4.6: touch/mouse focus separate from keyboard focus (verified). P4 (2026-12-03): `InputEventScreenTouch` fields and the emulation defaults are verified (`emulate_mouse_from_touch` true, `emulate_touch_from_mouse` false); OS cancel differs per platform — Android `pressed=false, canceled=true`, iOS `pressed=false, canceled=false` at (-1, -1) (U6 contradicted; ADR-0007 treats both as an abort). | Touch & Mouse Input, Level HUD, Menus |
| **UI** | HIGH | 4.6 dual focus; 4.7 stretch defaults for new projects `canvas_items`/`expand` (set explicitly in project settings, do not rely on defaults); 4.5 recursive Control disable; AccessKit screen reader (Accessibility, Alpha). `DisplayServer.get_display_safe_area() -> Rect2i` in screen pixels (P4; the Android value needs a device, U10). | Menus, Collection, World Map screen, HUD screen layer |
| **Rendering (2D, Compatibility)** | MEDIUM | 4.7: `CanvasItem` lines have no antialias feather (ropes look thinner; verified). Verified by P4 (`modules/rendering.md` § Compatibility 2D): consecutive rect/ninepatch/primitive commands batch into one instanced draw while texture, material, clip and blend match, and every polygon command is its own draw call; MultiMesh 2D colour and custom data are stored as FP16. `rendering_method.mobile` defaults to `mobile` (Vulkan), so `project.godot` sets `rendering/renderer/rendering_method.mobile = "gl_compatibility"` explicitly (2026-12-04; ADR-0006, ADR-0011). | Level HUD table layer, pawn drawing (AD-6) |
| **Core (file I/O, JSON, RNG, notifications)** | HIGH (no module) | P4 (2026-12-03, `modules/core-platform.md`): `FileAccess.store_*` return `bool`; `DirAccess.rename_absolute()` replaces an existing target (atomic POSIX rename on Android/iOS, remove + move on Windows); `user://` is the Android files dir / iOS `Documents`; every parsed JSON number is a `float`; `RandomNumberGenerator.randi()` is integer-exact on all platforms, while `randf()` can return exactly 1.0 (so `SeededStream` maps `randi()` / 2^32); background is `FOCUS_OUT` then `PAUSED` on Android and iOS. Notification delivery timing and the phone write cost remain P2 device checks. | Save & Progress, data loaders, Rival AI, Screen Flow platform glue |
| **GDScript language** | HIGH | 4.5 `@abstract`, variadic args; 4.7 typed-return overrides need explicit `return`; 4.7 packed-array element writes skip the property setter (matters for struct-of-arrays sim state). All verified. | Every module |
| **Animation (Tween)** | LOW–MEDIUM | `create_tween()` unchanged; `Tween.tween_await()` new in 4.7 (verified). | Menus, World Map sequences, Collection reveal |
| **Audio** | LOW (Vertical Slice) | 4.7 `area_mask` default change affects 2D/3D positional players only; game audio is non-positional. | Audio (not in UAT) |
| Physics, Navigation, Networking | Not used | Pawns move along straight lines computed by the sim; no bodies, no navigation, no network. Module docs not loaded (not in the game's domains). | — |

**Architecture consequence.** Every Foundation module that touches a NOT SOURCEABLE API (Save,
PlatformEvents, Input adapter, data loaders) isolates it behind one adapter class with a fake for
tests, and each adapter has a verification task on the installed 4.7.2 before its ADR is
Accepted (Open Items, U1–U18; checked by P4 on 2026-12-03, device follow-ups in P2).

## Technical Requirements Baseline

Extracted from 20 GDDs | 92 requirements | 92 registered (2026-12-04), 0 provisional
(TR registry: `docs/architecture/tr-registry.yaml` holds all 92 IDs below with this table's text, registered 2026-12-04; `/architecture-review` revises wording against the GDDs and never renumbers.)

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
| TR-worldmap-002 | world-map-regions | Conquest sequence once per region; `score_conquest` → `record_region_conquered` → `set_map_position` (if not yet reported this visit) → `flush()`, one write | Feature |
| TR-worldmap-003 | world-map-regions | Sequences skippable, never block; freeze on app background | Presentation |
| TR-worldmap-004 | world-map-regions | `set_map_position` reported before the conquest flush when a region is pending (one write), else at Idle (end-of-frame flush); the wait for Idle uses `message_pending()`, ScreenFlow's `overlay_dismissed` (relay of Menus' `overlay_closed`), `message_withdrawn` | Feature |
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
| (infrastructure) | Foundation | `AppRoot` (+ engine-free `Composition`), `DataLoader` + `DataPolicy`, `Strings`, `PlatformEvents`, `FreezableClock`, `BuildInfo`, `SeededStream`, `Log` | Engine-API adapters and wiring; no GDD, implied by the GDDs' data and platform rules |
| Troop Generation, Keep Levels, Rope Links, Troop Marching & Clashes | Core | inside `MatchSim` | The match rules. **Deviation from systems-index:** the index puts Troop Generation in Foundation as a design-order statement; architecturally it is match state inside the Core sim, because it changes only during steps and depends on Keep Levels each step |
| Level State & Match Flow | Core | `LevelState` inside `MatchSim`, plus `MatchSession` (build/teardown, recording) | Owns phase 7 and the match lifecycle; talks to Save and Screen Flow below it |
| Currencies & Economy | Core | `Wallet`, `EconomyData` | Index places it in Core; depends only on Save and data |
| Rival AI | Feature | `RivalAI`, run by `MatchSim` in phase 1b | Uses Core verbs only; data-tuned behaviour |
| Campaign Level Data | Feature | `CampaignData` (loaded records, sequence), `LevelValidator` | Content plus the invariants of Core systems; Core never imports it (Level State receives a `LevelRecord`) |
| World Map & Regions | Feature + Presentation | `WorldMapModel` (pure derivation F1–F3), `WorldMapView` (screen, sequences) | Splitting keeps F1–F3 unit-testable and the screen thin |
| Stars & Rewards, Unit Roster & Stats, Factions, Unit Cards & Upgrades, Faction Collection & Unlocks | Feature | `StarsRewards`, `UnitRoster`, `Factions`, `UnitCards`, `RaceCollection` | Army layer (UAT-2); each plugs into Core through injected interfaces (`UnitProvider`, `LaunchPolicy`, `RaceModifiers`, `ScoreKeeper`) with UAT-1 defaults |
| Level HUD | Presentation | `TableView` (keeps, ropes, `PawnLayer`), `HudScreenLayer` (top band, strip, Pause) | Read-only; draws published state each frame |
| Menus & Screens | Presentation | `TitleScreen`, `PauseOverlay`, `ResultOverlay`, `ConfirmBox`, `MessageBox`, `TransitionCover` | Draws; raises `overlay_closed(kind)` |
| Collection & Upgrade Screens | Presentation | `CollectionScreen`; app-lifetime `CollectionBadge` (built by `AppRoot`) | Reads three army systems; `collection_badge()` lives in `CollectionBadge` because rule 15 needs the "seen" list for the whole app run and an answer while the World Map is current, when no Collection screen exists (AD-5) |

### Engine awareness: Foundation and Core modules touching HIGH/MEDIUM domains

- **Save & Progress → Core file I/O (HIGH, no module).** Only verified fact: `FileAccess.store_*` return `bool` since 4.4 (breaking-changes, 4.3→4.4). P4 verified `user://` locations (Android files dir, iOS `Documents`) and replace-on-rename (atomic on Android/iOS, remove + move on Windows); the phone write cost is a P2 measurement (Save OQ2). Isolated in `SaveStorage`.
- **Touch & Mouse Input → Input (HIGH).** Verified, `modules/input.md` 4.7: "`InputEvent.device` is `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD` (was `0` …). Identify events by type, not `device == 0`." 4.6 dual focus. Touch event fields and emulation settings NOT SOURCEABLE (Input OQ8). Isolated in `InputAdapter`.
- **Screen Flow → UI (HIGH) and platform notifications (NOT SOURCEABLE).** Verified, `modules/ui.md` 4.6: "Mouse/touch focus is now SEPARATE from keyboard/gamepad focus." Back and background notifications isolated in `PlatformEvents` (Screen Flow OQ9). P4: on Android and iOS background is `FOCUS_OUT` then `PAUSED`, foreground `FOCUS_IN` then `RESUMED`, and an iOS resign-active is `FOCUS_OUT`/`FOCUS_IN` alone; `PlatformEvents` raises `app_backgrounded` on whichever of the pair comes first and ignores the second (ADR-0003).
- **MatchSim → GDScript language (HIGH).** Verified, `current-best-practices.md` 4.7: "Writing one element of a packed array no longer calls the property's setter." The sim keeps packed arrays as plain members without setters, so this is harmless and wanted.
- **SeededStream → Core RNG (NOT SOURCEABLE).** Decided: engine `RandomNumberGenerator` behind `SeededStream`, locked by a fixed-output test (AD-8). P4: `randi()` is integer-exact on all platforms, but `randf()` can return exactly 1.0 (probability 2^-26 per call, verified 4.7.2), so `SeededStream.randf()` is `float(randi()) / 2^32`, in [0, 1) exactly; engine `randf()` is not used (ADR-0001).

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
| `ScreenFlow` | Current screen, the one overlay, transition lock flag, pause flag, message queue, screen Back handler, transitions table (data: `assets/data/ui/screen_flow.json`, fades in `screen_flow.tres`; ADR-0003, ADR-0004) | `start()`, `request(move, payload)`, `request_result_overlay(record)`, `set_pause_allowed()`, `set_screen_back_handler()`, `message_pending()`, `is_paused()`, `current_screen()`, `current_overlay()`; handlers `on_cover_shown() -> bool`, `on_screen_loaded() -> bool`, `on_load_failed()`, `on_transition_finished()`, `on_overlay_closed()`, `on_back()`, `on_pause_pressed()`, `on_app_backgrounded()`, `on_message_raised()`, `on_save_recovered()`; signals `screen_changed`, `overlay_opened`, `overlay_close_requested`, `overlay_dismissed`, `pause_state_changed`, `start_requested(level_id)` (from `on_cover_shown()`), `match_quit`, `message_withdrawn` | Input `lock()`/`unlock()`; Save `delete_progress()` and its events; `PlatformEvents`; Menus' `overlay_closed` | None directly (pure) |
| `ScreenHost` / `OverlayHost` | Instantiated screen and overlay scenes, cover fade | `show_screen(id, payload)`, `show_overlay(kind, payload)` | `ScreenFlow` signals | `PackedScene.instantiate()`, `CanvasLayer`, `create_tween()` (LOW) |
| `PointerInput` | Gesture state, active pointer, drag feedback, swipe trail, `pointer_active`, cursor-hint flag | `lock()`, `unlock()`, `set_hit_test_provider()`, `push_event()`, `push_key()`, `frame_update()`, `step()`, getters; signals `tie_released`, `cut_tapped`, `cut_swiped`, `gesture_cancelled`, `back_pressed`, `pause_pressed`, `mute_toggled`, `hint_shown` | `HitTestProvider` (implemented by Rope Links) | None (pure); fed `PointerEvent` records |
| `InputAdapter` | Mapping of engine events to `PointerEvent`/key records; logical-coordinate transform | Feeds `PointerInput` | Engine input | `_unhandled_input`, `InputEventScreenTouch/Drag`, `InputEventMouseButton/Motion`, `InputEventKey` (⚠ HIGH, U6); `DEVICE_ID_MOUSE` (verified 4.7) |
| `SaveService` | In-memory profile, settings, state (Not loaded/Read-only/Fresh/Loaded/Dirty/Migrating), failure streak, registries (known ids, goal names, migrations) | API in § API Boundaries; signals `message_raised(id, payload)` (payload `{text_key, args}`, D3), `save_recovered`, `profile_reset` | `SaveStorage`; registered lookups and steps | None (pure) |
| `SaveStorage` (`FileSaveStorage`, `MemorySaveStorage`) | Paths, temp/backup/corrupt files; storage tuning from `assets/data/tuning/save.json` (`save_size_warning_kb`, `corrupt_pairs_kept`) | `exists(kind)`, `read(kind)`, `write_atomic(kind, text) -> bool`, `quarantine(kind)`, `delete(kind) -> bool`, `remove_temp_files()` | Save tuning (loaded before `FileSaveStorage` is built, D4) | `FileAccess`, `DirAccess`, `user://` (verified with changes, P4 U1) |
| `DataLoader`, `DataPolicy`, `JsonReader`, `DataReport` | Parsed documents (`DataDocument` from JSON, `.tres` resources) and the dev-stop / shipped-drop-or-clamp policy. **Not** the typed records: each owner (Core/Feature) builds and owns its own typed record from the document, since Foundation cannot hold Core/Feature types (ADR-0004) | `load_campaign(report)`, `load_tuning(name, report)`, `reload_level(path, report)` (every build request, in **all** builds: Campaign Level Data rule 8 re-parses and re-validates; the path is recorded at campaign load), `load_presentation(name, report)`, `is_strict()`; `DataPolicy.conclude(report)` once at the end of init step 4 | Files through the `DataFiles` adapter | `FileAccess`, `DirAccess`, `JSON.new().parse()` (verified with changes, U2); `ResourceLoader.load` with `CACHE_MODE_REPLACE` in STRICT (verified, U12); STRICT/LENIENT from `BuildInfo.is_debug`, the one `OS.is_debug_build()` read (ADR-0011; exports partly checked, U13) |
| `Strings` | Key → text for UAT-1 (one language) | `text(key, args)`, `text_count(base, n, args)`, `ordinal(n)`, `format_int(n)`, `has_key(key)`, `missing_keys(keys)` (§ API Boundaries, ADR-0008) | Translation | `tr()`, CSV Translation import (partly verified, U14) |
| `PlatformEvents` | Engine lifecycle/back glue (UAT); replaced by Mobile Platform Integration later | signals `app_backgrounded`, `app_foregrounded`, `back_requested`; `handle_notification(what)` (pure mapping, test entry), `is_away()` | Engine notifications | `_notification` with `NOTIFICATION_APPLICATION_FOCUS_OUT`/`_FOCUS_IN` (first on Android and iOS) and `_PAUSED`/`_RESUMED` (the second of each pair is ignored), `NOTIFICATION_WM_GO_BACK_REQUEST` (verified with changes, P4 U5; delivery timing is a P2 device check) |
| `SeededStream` | One PRNG state | `randf() -> float` (= `float(randi()) / 2^32`, in [0, 1) exactly; one 32-bit draw per call), `reseed(seed)` | — | `RandomNumberGenerator.randi()` only (verified P4 U3; AD-8); engine `randf()` is not used, it can return exactly 1.0 |

### Core

| Module | Owns | Exposes | Consumes | Engine APIs |
|---|---|---|---|---|
| `KeepTable` | Struct-of-arrays keep state: `owner`, `troops` (written by Troop Generation and Marching only), `level` (Keep Levels only), `gen_timer`, position | Read-only accessors | Level record | `PackedInt32Array`, `PackedVector2Array` (LOW; 4.7 setter note verified) |
| `TroopGeneration` | Beat timers, `gen_amount`, I1–I3 | `init()`, `phase_beats()`, `on_captured(keep)` | `KeepTable.level`; `RaceModifiers` | none |
| `KeepLevels` | Thresholds, hysteresis, `max_ropes` | `init()`, `phase_recompute() -> dropped keeps`, `on_captured(keep)` | `KeepTable.troops`; `RaceModifiers` | none |
| `RopeLinks` | Ropes (id, origin, target, owner, state, timers, `tied_step`, lane), tie counter, input queue | `tie_legal()`, `tie()`, `cut()`, `ropes()`, `enqueue_player()`, `phase_input()`, `phase_sends()`, `ally_arrived_full()`, `on_captured()`, `on_level_dropped()`; implements `HitTestProvider` | `KeepTable`; Marching for launch | none |
| `Marching` | Pawns (struct-of-arrays: `seq`, owner, origin, target, lane, speed, strength, `hp`, size, marches, relays, veteran, state), `seq` counter | `launch()`, `phase_march()`, `phase_clashes()`, `phase_arrivals()`, queries `pawns_in_flight`, `marching_strength`, `incoming`, `pawn_view()` | `KeepTable`; `RopeLinks.ally_arrived_full`; `UnitProvider`, `LaunchPolicy` | none |
| `LevelState` | Match state, clock steps, deciding step, end-delay ticks, result record | `phase_test()`, `elapsed_time()`, `state()` | Marching, `KeepTable` | none |
| `MatchSim` | Phase order, same-step capture dispatch order, per-step `SimEvents` buffer (packed, reused) | `build(record, ctx)`, `queue_player()`, `step()`, `view()`, `drain_events() -> SimEventBatch` (drained only by `LevelView`), `state()`, `step_index()`, `deciding_step()`, `request_step()`, `elapsed_time()`, `anim_step()`, `result()`, `close()`, `discard()` | All of the above; `RivalAI` (phase 1b); `PointerInput.step()` in phase −1 (AD-7) | none (no `Node`) |
| `MatchRunner` | Step accumulator, `max_steps_per_frame` | Node in the Level scene (`process_priority` 0) | `MatchSim`, `MatchSession.after_step()` after each `step()`, `ScreenFlow.is_paused()` | `Node._process(delta)` (LOW; AD-1) |
| `MatchSession` | Build/teardown on `start_requested`/`match_quit` (STRICT: `reload_tuning(report)` then `policy.conclude()` first, ADR-0004); recording sequence on the deciding step; overlay request after `end_delay` | `on_start_requested(level_id)`, `on_match_quit()`, `on_tie_released(from, to)`, `on_cut_tapped(rope_id)`, `on_cut_swiped(rope_id, t)`, `after_step()` (reads `deciding_step()`/`request_step()`) | `LevelSource` (`CampaignData`), `MatchSim`, `SaveService`, `ScreenFlow`, `PointerInput`, `MatchProviders` (tuning, `UnitProvider`, `LaunchPolicy`, `RaceModifiers`, `ScoreKeeper`), `DataPolicy`, `reload_tuning` (STRICT only), `Log` (ADR-0002) | none |
| `Wallet` | Four totals, `balance_cap`, `currency_changed(currency, balance, delta)` | `balance`, `add_currency -> bool` (no `reason`), `spend_currency -> StringName` (`ok`/`short`/`invalid`), `can_afford`, price lookups (via `EconomyData`; `EconomyData.NONE` = −1 for "none"), `load_block()`, `on_profile_reset()` | `SaveService` (`wallet` block) | none |

Note: `MatchSession` consumes `CampaignData` (Feature) only as a `LevelRecord` value passed in by
`AppRoot`'s wiring of a `LevelSource` interface; Core does not import the Feature class.
`LevelRecord` and `LevelSource` are Core types (`src/core/match/level_record.gd`, ADR-0004);
`CampaignData` builds the record and implements `LevelSource`.
Phase methods take the step index where a rule reads it: `phase_input(step)`, `phase_decide(step)`,
`phase_sends(step)`, `phase_test(step)` (ADR-0001).

### Feature

| Module | Owns | Exposes | Consumes |
|---|---|---|---|
| `RivalAI` | Think timer, stall counter, `SeededStream` | `init(record)`, `on_clock_started()`, `phase_decide(step)`, `on_captured(keep, old, new, step)` (Rival AI rule 8 needs the step for `last_flip`; ADR-0001), `on_match_ending()` | `RopeLinks` (`tie`, `cut`, `tie_legal`, `ropes`), `KeepTable`, `Marching.incoming`; tuning file |
| `CampaignData` + `LevelValidator` | Loaded regions/levels, campaign order, `next()`/`prev()` | `load_all(report)`, `has_playable()`, `regions()`, `levels()`, `level(id) -> LevelRecord` (re-parsed and validated; null on failure), `last_failure() -> Array[DataFinding]` (why the last `level()` returned null), `known_level_ids()`, `known_region_ids()`, `next(id)`, `prev(id)`, `region_of(id)`; implements `LevelSource` | `DataLoader`; constants of Input, Rope, Marching, Troop Gen, HUD for the invariants; registers ids with Save |
| `WorldMapModel` | Nothing persistent (derived) | `derive() -> MapState`, `is_unlocked(id)`, `current_node()`, `pending_celebrations()` | `SaveService` getters, `CampaignData` |
| `StarsRewards` | Match tracker (`keeps_lost`), held goals working copy, last `WinReport` | `score_win`, `win_report`, `score_conquest`, `conquest_reward`, `on_match_built`; implements `ScoreKeeper` | `Wallet`, `SaveService`, `CampaignData`; captures by the ordered call `ScoreKeeper.on_captured` in phase 5 (SimEvents are presentation-only, ADR-0002) |
| `UnitRoster` | Kinds per race (`UnitStats`) | `unit_for(race, level)`, `kinds()` (a data record; implements nothing) | Data |
| `RaceUnitProvider` (UAT-2) | Nothing | Implements the Core `UnitProvider`: `unit_for(owner, level)` = `roster.unit_for(factions.race_of(owner), level)`; neutral owner → baseline pawn; no allocation (ADR-0010) | `Factions`, `UnitRoster` |
| `Factions` | Race records, `LevelModifiers` | `race_of(owner)`, `races()`, `level_modifiers(owner)`, `on_match_built(record)` (race frozen at build); implements `RaceModifiers` | `RaceTable` (race data), `RaceCollection.active_race()` |
| `UnitCards` | Card levels, per-match launch counters | `upgrade_card -> StringName` (reason), `card_level`, `card_state`, `next_cost`, `veteran_every`, `cards_of`, `on_match_built(record)` (levels snapshotted, counters zeroed), `veteran_for_launch`; implements `LaunchPolicy`; signal `card_upgraded` | `Wallet`, `SaveService`, `RaceCollection.is_owned`, `UnitRoster` |
| `RaceCollection` | Owned set, active race | `collection() -> Array[RaceEntry]`, `is_owned`, `active_race`, `can_unlock -> StringName`, `unlock -> StringName`, `set_active -> bool`; signals `race_unlocked`, `active_race_changed` | `Wallet`, `SaveService`, `RaceTable` (race data, not the `Factions` service: breaks the Factions ↔ RaceCollection constructor cycle, ADR-0010) |

### Presentation

| Module | Owns | Consumes | Engine APIs |
|---|---|---|---|
| `LevelView` (root of the Level scene, `process_priority` 100) | Nothing persistent | `MatchSim.drain_events()` once per frame; hands the `SimEventBatch` to `TableView.present(view, batch)` then `HudScreenLayer.present(view, batch, rendered_dt)` (`rendered_dt` = frame delta, 0 while paused); its `setup(services, payload) -> bool` runs both views' `setup` | `Node2D` (LOW) |
| `TableView` (`KeepSprites`, `RopeLayer`, `PawnLayer`, `InputFeedbackLayer`) | Visual-only state (pop and float timers, flash gate per keep); no fading-pawn state | `MatchSim.view()` (pawns incl. Fallen ones with their `fall_step`, from `PawnView`), `MatchSim.anim_step()`, the frame's `SimEventBatch` from `LevelView` (never drains itself), `PointerInput` feedback, `RopeLinks.tie_legal` | `Node2D`, `CanvasItem._draw` (4.7 line change verified), `MultiMeshInstance2D` (verified P4 U7; AD-6), `_draw()` fallback |
| `HudScreenLayer` | Strip queue and timers, strength bar | Same + `LevelState.state()`, `Strings` | `CanvasLayer`, `Control`, safe area (⚠ U10) |
| Menus (`TitleScreen`, overlays, `TransitionCover`) | Layout and animation; raises `overlay_closed(kind)` | `ScreenFlow`, `SaveService.best_time`, `WorldMapModel.is_unlocked`, `StarsRewards.win_report`, `LevelState.elapsed_time` | `Control`, `Button`, `create_tween()` (LOW), dual focus (verified 4.6) |
| `WorldMapView` | Sequence playback state, highlight | `WorldMapModel`, `ScreenFlow` (`message_pending`, `message_withdrawn`, `overlay_dismissed`), `StarsRewards`, `CollectionBadge`, `PlatformEvents`, `FreezableClock` | `Control`/`TextureButton`, `create_tween()`, `Tween.tween_await()` (verified 4.7, optional) |
| `CollectionScreen` | Selection, reveal state | `RaceCollection`, `UnitCards`, `Wallet`, `Factions`, `UnitRoster`, `ScreenFlow` (`message_pending`, `overlay_dismissed`, `set_screen_back_handler`), `CollectionBadge`, `FreezableClock` | `Control`, `ScrollContainer` (LOW) |
| `CollectionBadge` (app-lifetime, built by `AppRoot`) | In-memory "seen" list for the app run | `RaceCollection.collection()`/`can_unlock`; told by `CollectionScreen` on open; read by `WorldMapView` | none |

### Dependency diagram

```
 Presentation:  TableView  HudScreenLayer  Menus  WorldMapView  CollectionScreen
                    │            │           │         │              │
 Feature:       RivalAI  CampaignData  WorldMapModel  StarsRewards  UnitRoster  Factions  UnitCards  RaceCollection
                    │    (LevelSource)      │       (ScoreKeeper) (data only)   (RaceModifiers)(LaunchPolicy)
 Core:          MatchSim ─ KeepTable, TroopGeneration, KeepLevels, RopeLinks, Marching, LevelState
                MatchRunner   MatchSession            Wallet
                    │              │                    │
 Foundation:    PointerInput ◄─(HitTestProvider, impl. RopeLinks)   ScreenFlow   SaveService ◄─(migrations, lookups registered from above)
                InputAdapter   PlatformEvents   DataLoader   Strings   SeededStream   AppRoot (wires all)
 Platform:      Godot 4.7.2 (SceneTree, Input, FileAccess, JSON, Translation, Compatibility renderer)
```

Core interfaces filled from Feature (dependency inversion; UAT-1 defaults in brackets):
`LevelSource` [CampaignData], `UnitProvider` [baseline pawn; UAT-2 `RaceUnitProvider(factions, roster)`], `LaunchPolicy` [never veteran],
`RaceModifiers` [identity], `ScoreKeeper` [`win_stars` 1, no gold]. Core never imports a Feature class.

## Data Flow

Everything runs on the main thread. No data flow crosses a thread boundary: no `Thread`, no
`WorkerThreadPool`, synchronous file writes (Save keeps a write under 50 ms, its AC22). A
thread is added only by an ADR if the phone spike shows a need.

### 1. Frame update path (one rendered frame in a Level)

```
Engine frame
 ├─ InputAdapter._unhandled_input(event)      engine events → PointerEvent records (UI Controls consumed first)
 ├─ _process(delta) in process_priority bands (lower first; FrameOrder, ADR-0002)
 │   ├─ AppRoot (−100): PointerInput.frame_update()   frame group: state machine, drag feedback, pointer_active,
 │   │                                         F1/F6 via HitTestProvider (RopeLinks); emits tie_released / cut_tapped
 │   │        └─(signal)→ MatchSession → MatchSim.queue_player(cmd)   [Armed: RopeLinks.tie_legal checked on arrival]
 │   ├─ MatchRunner (0): acc += delta; while acc ≥ 1/60 and n < max_steps_per_frame and not ScreenFlow.is_paused():
 │   │        MatchSim.step()  (see 2); MatchSession.after_step()   ; acc −= 1/60
 │   │        (Ending: step() runs no phase and only advances the end-delay tick; paused: nothing accumulates)
 │   ├─ LevelView (100): batch = MatchSim.drain_events()  (once) → TableView.present(view, batch)
 │   │        → HudScreenLayer.present(view, batch, rendered_dt); views read MatchSim.view() (latest completed step)
 │   │        and PointerInput feedback; draw. No interpolation (AD-1)
 │   └─ EndOfFrame (1000): SaveService.end_of_frame()  → flush() if a change was reported since the last attempt
 └─ Render
```

Data: `PointerEvent` (sync call, adapter → PointerInput); `InputCommand` (signal → queue);
`MatchView` (shared read-only state: packed arrays owned by the sim, read by views);
`SimEventBatch` (packed struct-of-arrays — `kind`, `step`, 4 int args — reused every frame;
drained once per frame by `LevelView` only). Pause: `MatchRunner` reads `ScreenFlow.is_paused()`
and stops stepping; Input's frame group and the HUD keep running (Armed preview, Input rule 6).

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
                                    → RivalAI.on_captured(keep, old, new, S) → ScoreKeeper.on_captured; relay = RopeLinks.ally_arrived_full (sync)
  6  KeepLevels.phase_recompute() → RopeLinks.on_level_dropped()
  7  LevelState.phase_test()        on decision: SimEvents match_ending, match_won/lost; RivalAI.on_match_ending
```

`clock_started` is pushed before phase −1 of step 0. Capture consequences are **ordered calls by
the orchestrator**, not signals, so the same-step order is explicit and deterministic
(Troop Marching rule 12). Every presentation-facing event (`rope_tied`, `rope_cut`, `tie_refused`,
`pawn_clashed`, `keep_hit`, `keep_reinforced`, `keep_captured`, `level_rose`, `level_dropped`,
gained troops, `pawn_lost`, `match_ending`, …) is appended to `SimEvents` with its step number;
`LevelView` drains them once after the frame's steps and hands the batch to `TableView` then
`HudScreenLayer`, so a frame that ran two steps shows both steps' events and the flash gap
(21 steps) is counted in steps, not frames. A tie refused while Armed is appended with
`step = -1` and drained the same frame. Core and Feature never read `SimEvents`: after each
`step()` the runner calls `MatchSession.after_step()`, which reads `deciding_step()` and
`request_step()` and records at the end of the deciding step even when the frame runs another step.

### 3. Event / signal path between services (outside the step)

| Event | Producer → consumer | Kind |
|---|---|---|
| `start_requested(level_id)`, `match_quit`, `pause_state_changed` | ScreenFlow → MatchSession, MatchRunner; `start_requested` is emitted from `on_cover_shown()`, under the cover and before the Level screen is instanced, so the match exists when `LevelView.setup()` runs (a build failure calls `on_load_failed()`) | Signal |
| result overlay request `{outcome, level_id, stars, time}` | MatchSession → ScreenFlow | Sync call (allowed: up-to-down) |
| `pause_allowed` | MatchSession → ScreenFlow | Sync call |
| `lock()` / `unlock()` | ScreenFlow → PointerInput | Sync call (Screen Flow's direction-rule exception) |
| `back_pressed`, `pause_pressed` | PointerInput → `ScreenFlow.on_back()` / `on_pause_pressed()`; the HUD Pause button calls `ScreenFlow.on_pause_pressed()` | Signal; sync call |
| `app_backgrounded` / `app_foregrounded` / `back_requested` | PlatformEvents (raised on `FOCUS_OUT`/`FOCUS_IN` or `PAUSED`/`RESUMED`, whichever comes first) → AppRoot's ordered background handler: `ScreenFlow.on_app_backgrounded()` (Pause) then `SaveService.on_app_backgrounded()` (retry once if Dirty from a failure); `back_requested` → `ScreenFlow.on_back()`; WorldMapView (freeze sequences) and CollectionScreen (freeze reveal, decided 2026-12-02) self-connect and freeze through `FreezableClock` | Signal |
| `message_raised(id, payload)` with payload `{text_key, args}` (D3), `save_recovered` | SaveService → `ScreenFlow.on_message_raised()` / `on_save_recovered()`, connected before `load_profile()` (D4) | Signal |
| `profile_reset` | SaveService → Wallet, UnitCards, RaceCollection, StarsRewards `.on_profile_reset()` (no order assumed) | Signal |
| `overlay_closed(kind)` | Menus overlay → `ScreenFlow.on_overlay_closed()` only | Signal |
| `overlay_dismissed(kind)`, `message_withdrawn`; `message_pending()` | ScreenFlow → WorldMapView, CollectionScreen (relayed after ScreenFlow has updated its queue, so `message_pending()` is current; no listener-order dependence); query from both | Signal; sync query |
| `currency_changed`, `card_upgraded`, `race_unlocked`, `active_race_changed` | Army services → CollectionScreen, WorldMapView badge | Signal |
| `screen_changed`, `overlay_opened`, `overlay_close_requested` | ScreenFlow → ScreenHost/OverlayHost (and Audio later); `overlay_close_requested` starts the overlay's close fade | Signal |

Signals are typed and connected with `signal.connect(callable)` (deprecated-apis: no string
connects). No global event bus.

### 4. Save / load path

```
Launch (Init order, 5)                       Deciding step S (win)                     Conquest on the map
SaveStorage.remove_temp_files()             MatchSession.after_step():                WorldMapView (Idle → Celebrating):
SaveStorage.read(progress) ─► parse           ScoreKeeper.score_win(id, time)          sequence + fog clear (skippable,
  ├ fail → live to .corrupt, backup ─► parse    └ Wallet.add_currency → report_block      frozen in background)
  │        backup fails too → .corrupt, fresh     (wallet), report_block(stars)          then (World Map rule 6, AC28):
  ├ newer → Read-only (fresh in memory)       Save.record_level_result(id, stars, t)    StarsRewards.score_conquest(region)
  └ older → MigrationRegistry v1→…→v5         Save.flush()  ── one write ──►           Save.record_region_conquered(region)
       on a copy (pure steps)                 (end_delay 90 ticks) → ScreenFlow         Save.set_map_position(level)
  → rule 10 checks (ids, ranges,              result overlay request                      (only if not yet reported this visit)
     held-goals count)                                                                   Save.flush() ── one write ──►
  → write-back (migrated) or Dirty
  → owners read blocks: block(name)
```

- **Serialised:** the progress profile (`version`, `levels{id: {beaten, best_stars, best_time|null, plays}}`, `conquered[]`, `map_position`, `first_run_done`, `saved_at`, `blocks{wallet, cards, collection, stars}`) and the settings file. Owned and serialised by `SaveService` only; each named block's content is owned by its system and stored opaque.
- **Never serialised:** a match in progress, the current screen, rival state, anything derivable from level data (Save rule 4).
- **Writes:** end-of-frame flush after any reported change; explicit `flush()` by MatchSession (deciding step) and WorldMapView (conquest); retry on `app_backgrounded` when Dirty from a failure.
- **Migration notice (decided 2026-12-02):** a UAT-1 save opened in UAT-2 shows one message box "Your progress was updated: +X gold, +Y diamonds" once after migration. Steps stay pure: each step may append a grant note to the migration context it returns (data, not a call); after the first successful write of the migrated profile (held until the first successful write of the session if the write-back fails) `SaveService` raises one `message_raised(&"progress_updated", payload)`, queued by Screen Flow like the other one-time messages; nothing is raised when both sums are 0 or in Read-only. **Payload (decided 2026-12-03, D3):** every one-time message uses `{text_key: StringName, args: Dictionary}`, e.g. `{text_key: &"msg_progress_updated_gold", args: {gold: 300}}`; Save picks the variant key (`msg_progress_updated`, `_gold`, `_diamonds`; Save rule 14), Menus only formats it, Screen Flow only queues it (ADR-0003, ADR-0005, ADR-0008, ADR-0010).
- **Write protocol (AD-4, decided 2026-12-03, D2):** write temp, check every `store_*` bool, close, re-open and parse, rename live → backup (the rename replaces the old backup), rename temp → live; if no live file exists the backup is never touched. A damaged live file is renamed `.corrupt-<stamp>` as soon as the backup is restored (ADR-0005).

### 5. Initialisation order (`AppRoot._ready`)

ADR-0002 owns this numbered list (decided 2026-12-03, D4); ADR-0003, ADR-0005, ADR-0008 and ADR-0010 cite its step numbers.

1. `BuildInfo.from_engine()` (the one `OS.is_debug_build()` read, ADR-0011); `Log`; `DataPolicy` (STRICT when `BuildInfo.is_debug`, ADR-0004) and the one init `DataReport` steps 1–4 share; `Strings` (its `StringKeys` check reports into that report, ADR-0008); clock `Callable`. `PlatformEvents`, `InputAdapter`, `ScreenHost`, `OverlayHost`, `EndOfFrame` are child nodes of the root scene, already `_ready`.
2. `DataLoader`: global tuning files (Troop Gen, Keep Levels, Rope, Marching, Input, Rival, HUD constants, Screen Flow's table and fades, and Save's `save.json`) and the four presentation configs (`HudConfig`, `MenusConfig`, `CollectionConfig`, `WorldMapConfig`) for `Services`; out-of-range globals clamped and logged in shipped builds, error in development (Campaign Level Data rule 8 policy). Then the `SaveStorage` is built from Save's tuning (`FileSaveStorage.new(root, save_tuning, clock)`).
3. UAT-2: `RaceTable` (Factions data) and `UnitRoster` data (races, `UnitStats`, budgets U1–U3); the economy file and its shipped baseline are parsed and typed into `EconomyData` now, but its invariants wait for step 4.
4. `CampaignData.load_all()`: parse and validate every level and region; drop failures (shipped) or report them (dev); build the sequence. Then `EconomyFacts`, the economy invariants E3, E1, E2, E4, E5, Faction Collection's log-only FC-C1 and Unit Cards UC-C1…UC-C4; then `policy.conclude(report)` once over every finding of steps 1–4. `false` (a development build with an error) ends init here: Save is never built, read or written, Screen Flow never starts, and `DataErrorView` lists the findings.
5. `SaveService.new(storage, clock, log)`; `PointerInput` and `ScreenFlow` built and `message_raised`/`save_recovered` connected to ScreenFlow **before** the profile loads; `Wallet`, `StarsRewards`, `RaceCollection`, `UnitCards`, `Factions`, then (UAT-2) `RaceUnitProvider(factions, roster)` built in that order (they read nothing yet). Registrations with Save: `CampaignData` → known level/region ids; `StarsRewards` → `register_goal_names`; each UAT-2 owner → its migration step (v1→v2 … v4→v5, ascending).
6. `SaveService.load_settings()`, then `load_profile()` (temp cleanup → parse → migrate → check → write-back); each one-time message lands in ScreenFlow's queue.
7. Block owners call `load_block()` in a fixed order — `Wallet`, `UnitCards`, `RaceCollection`, `StarsRewards` — and `report_block` again only if they corrected anything.
8. `WorldMapModel`, `MatchSession`, `CollectionBadge`; the `Services` record filled; `ScreenHost`/`OverlayHost` given `Services`; the remaining signals connected.
9. `ScreenFlow.start()` → Title; queued messages show over it, one at a time.

A match is built later, on `start_requested` (emitted from `ScreenFlow.on_cover_shown()`, under the
cover, before the Level screen is instanced; ADR-0003): in STRICT mode `MatchSession` first calls
`reload_tuning(report)` and `policy.conclude(report)` (ADR-0004); then `LevelSource.level(id)`
(`CampaignData`, re-parsed and re-validated; null → `ScreenFlow.on_load_failed()`) → `MatchSession`
builds `MatchContext` (tuning, `PointerInput`, a fresh `SeededStream`, `UnitProvider`, `LaunchPolicy`,
`RaceModifiers`, `ScoreKeeper`, `Log`; `profiler` null) and `MatchSim` (build order, ADR-0001:
`RaceModifiers.on_match_built` (Factions resolves and freezes `race_of`) → `LaunchPolicy.on_match_built`
(UnitCards snapshots card levels, zeroes launch counters) → KeepTable → TroopGeneration → KeepLevels →
RopeLinks → Marching → RivalAI reseed → `ScoreKeeper.on_match_built`; UAT-1 defaults are no-ops) →
`RopeLinks` registered as `PointerInput`'s provider → Armed or Running.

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
@abstract func keeps() -> Array[KeepHit]            # base position (F1 subtracts Input's keep_hit_lift), keep id, is_player flag
@abstract func cuttable_ropes() -> Array[RopeSegment] # player's Extending/Active ropes, lane-adjusted; RopeSegment.from_keep = origin keep (keyboard X, rule 12)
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
func push_key(action: StringName) -> void  # keyboard fallback record from InputAdapter, frame time (ADR-0007)
func frame_update() -> void                # every rendered frame, every match state
func step() -> void                        # phase −1 of every match step (decided 2026-12-02)
func drag_feedback() -> DragFeedback       # pointer, origin, target, over_origin; null when neither a drag nor a keyboard keep+target selection is active (rule 6, rule 12; ADR-0007)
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
signal overlay_close_requested(kind: StringName)  # to OverlayHost: start the close fade
signal overlay_dismissed(kind: StringName)   # after on_overlay_closed() updated the queue; screens listen to this
signal pause_state_changed(paused: bool)
signal start_requested(level_id: String)     # first start, Restart, Retry, Next level; from on_cover_shown()
signal match_quit
signal message_withdrawn
func _init(input: PointerInput, save: SaveService, transitions: TransitionTable, log: Log) -> void   # ADR-0002 init step 5
func start() -> void                         # opens the Title; queued launch messages show over it
func request(move: StringName, payload: Dictionary = {}) -> bool   # false + log if illegal or busy
func request_result_overlay(record: MatchResult) -> void           # second call ignored
func set_pause_allowed(allowed: bool) -> void
func set_screen_back_handler(handler: Callable) -> void  # screen takes Back while set; cleared on every screen change
func on_cover_shown() -> bool                # from ScreenHost: cover in, old screen freed; emits start_requested for a Level; false = load failed
func on_screen_loaded() -> bool              # from ScreenHost after the new screen's setup succeeded; false = load failed
func on_load_failed(reason: StringName) -> void   # from ScreenHost (scene/setup failure) or MatchSession (build failed)
func on_transition_finished() -> void        # from ScreenHost/OverlayHost: unlocks input (or opens a pending Pause)
func on_overlay_closed(kind: StringName) -> void  # from Menus (overlay_closed, its only listener); updates the queue, then emits overlay_dismissed
func on_back() -> void                       # PointerInput.back_pressed, PlatformEvents.back_requested
func on_pause_pressed() -> void              # P key, HUD Pause button
func on_app_backgrounded() -> void           # AppRoot's ordered background handler, before Save's retry
func on_message_raised(id: StringName, payload: Dictionary) -> void   # from SaveService; payload queued unchanged
func on_save_recovered() -> void             # withdraws waiting not_saved entries
func message_pending() -> bool
func is_paused() -> bool
func current_screen() -> StringName
func current_overlay() -> StringName         # &"" when none
```
Invariants: one screen, at most one overlay, one transition at a time; requests during a
transition are rejected, not queued. Guarantees: calls only `PointerInput.lock()/unlock()` and
`SaveService.delete_progress()`; everything else it says is a signal.

### Foundation: Strings

```gdscript
class_name Strings extends RefCounted
func _init(source: TextSource, strict: bool) -> void      # strict = BuildInfo.is_debug (development builds)
func text(key: StringName, args: Dictionary = {}) -> String   # {name} placeholders from args
func text_count(base: StringName, n: int, args: Dictionary = {}) -> String   # <base>_one / <base>_other
func ordinal(n: int) -> String                             # ordinal_<n> (UAT-2)
func format_int(n: int) -> String                          # thousands separator, never abbreviated
func has_key(key: StringName) -> bool
func missing_keys(keys: Array[StringName]) -> Array[StringName]   # startup and CI check of StringKeys
```
The only way player-facing text is obtained (ADR-0008). Keys are flat `snake_case` with an area
prefix; content `name` fields hold keys; a missing key in a shipped build draws the key and logs once.

### Foundation: Save & Progress

```gdscript
class_name SaveService extends RefCounted
signal message_raised(id: StringName, payload: Dictionary)  # id: restored_backup, unreadable, newer_version, not_saved, progress_updated; payload {text_key: StringName, args: Dictionary} (D3)
signal save_recovered
signal profile_reset
func _init(storage: SaveStorage, clock: Callable, log: Log) -> void   # built at ADR-0002 init step 5
func register_known_ids(level_ids: PackedStringArray, region_ids: PackedStringArray) -> void
func register_goal_names(names: Array[StringName], beaten_goal: StringName) -> void
func register_migration(from_version: int, step: Callable) -> void  # step(profile: Dictionary, ctx: MigrationContext) -> Dictionary; ascending from 1, contiguous
func current_version() -> int               # 1 + number of registered steps (1 in UAT-1, 5 in UAT-2)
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
func on_app_backgrounded() -> void          # retry once if Dirty from a failed write (TR-save-010); after ScreenFlow's handler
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
`SaveStorage` (abstract): `exists(kind) -> bool`, `read(kind) -> String`,
`write_atomic(kind, text) -> bool` (D2 protocol: temp, every `store_*` checked, close, re-open and
parse, rename live → backup, rename temp → live; never touches the backup when no live file exists),
`quarantine(kind) -> void`, `delete(kind) -> bool`, `remove_temp_files() -> void`;
`FileSaveStorage._init(root, tuning: SaveTuning, clock)` uses `user://` (verified with changes, P4 U1),
`MemorySaveStorage` serves tests.

### Core: the match

```gdscript
class_name MatchSim extends RefCounted
func build(record: LevelRecord, ctx: MatchContext) -> void   # ctx: tuning, PointerInput, SeededStream, UnitProvider, LaunchPolicy, RaceModifiers, ScoreKeeper, Log; optional StepProfiler (ADR-0009)
func queue_player(cmd: InputCommand) -> void   # tie(from,to) or cut(rope_id[, t]); Armed: judged on arrival; Ending/Closed: discarded
func step() -> void                             # Running: phases −1..7; Ending: advances the end-delay tick only (runs no phase; the runner does not call it while paused); otherwise no-op
func view() -> MatchView                        # read-only: keeps, ropes, pawns, state
func drain_events() -> SimEventBatch            # once per frame, by LevelView only; clears the buffer
func elapsed_time() -> float                    # Level State F3
func anim_step() -> int                         # animation clock for views: last completed step, frozen at the deciding step (ADR-0006)
func state() -> StringName                      # &"armed", &"running", &"ending", &"closed"
func step_index() -> int                        # next step to run (== clock_steps)
func deciding_step() -> int                     # -1 before the match is decided
func request_step() -> int                      # step the result overlay is due (Level State F4), or -1
func result() -> MatchResult                    # null until decided
func close() -> void                            # Closed, after the overlay request
func discard() -> void

class_name SimEventBatch extends RefCounted     # packed, reused every frame (ADR-0002)
func size() -> int
func step(i: int) -> int                        # -1 for a tie refused while Armed
func kind(i: int) -> int                        # SimEventKind (ADR-0001)
func arg(i: int, slot: int) -> int              # slot 0–3, meaning per kind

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
func pawn_view() -> PawnView                    # packed arrays: pos, owner, kind, size, veteran, facing, state (Marching | Fallen), fall_step (ADR-0001)

### Core-side interfaces implemented in Feature (UAT-1 defaults in Core)
@abstract class_name UnitProvider extends RefCounted
@abstract func unit_for(owner: int, level: int) -> UnitStats
@abstract class_name LaunchPolicy extends RefCounted
func on_match_built(record: LevelRecord) -> void   # snapshot levels, zero counters; UAT-1 default no-op (ADR-0001, ADR-0010)
@abstract func veteran_for_launch(owner: int, kind_id: StringName) -> bool
@abstract class_name RaceModifiers extends RefCounted
func on_match_built(record: LevelRecord) -> void   # resolve and freeze races; UAT-1 default no-op (ADR-0001, ADR-0010)
@abstract func level_modifiers(owner: int) -> LevelModifiers
@abstract class_name ScoreKeeper extends RefCounted
@abstract func on_match_built(level_id: String) -> void
@abstract func on_captured(keep: int, old_owner: int, new_owner: int) -> void
@abstract func score_win(level_id: String, time: float) -> int   # stars 1–3
@abstract class_name LevelSource extends RefCounted             # LevelRecord and LevelSource live in src/core/match/ (ADR-0004)
@abstract func level(id: String) -> LevelRecord
```
Invariants: only `MatchSim` calls phase methods; only Troop Generation and Marching write
`troops`, only Keep Levels writes `level`; nothing outside the sim mutates sim state; the rival
uses the same `tie`/`cut`. Guarantees: same `LevelRecord`, seed and `InputCommand`s on the same
steps → same state and `SimEvent`s (TR-levelstate-006).

`MatchSession` (Core) owns the deciding-step recording: `score_win` → `record_level_result`
(or `record_level_played`) → `flush()` → after 90 end-delay ticks → `request_result_overlay`.
It learns both moments in `after_step()`, which `MatchRunner` calls after each `step()` and which
reads `deciding_step()`/`request_step()`. Handlers wired by `AppRoot`: `on_start_requested(level_id)`,
`on_match_quit()`, `on_tie_released(from_keep, to_keep)`, `on_cut_tapped(rope_id)`,
`on_cut_swiped(rope_id, t)` (arrives in phase −1: enqueue only), `after_step()`.
Constructor (ADR-0002): `_init(levels: LevelSource, save, flow, input, providers: MatchProviders, policy: DataPolicy,
reload_tuning: Callable, log)`; `reload_tuning` is given only in STRICT mode, and `on_start_requested()` calls it and
`policy.conclude()` before `levels.level(id)` (ADR-0004).

### Core: economy

```gdscript
class_name Wallet extends RefCounted
signal currency_changed(currency: StringName, balance: int, delta: int)   # delta > 0 add, < 0 spend
func balance(currency: StringName) -> int
func add_currency(currency: StringName, amount: int) -> bool   # capped at balance_cap; false (logged, no event) for a bad currency or amount
func can_afford(currency: StringName, cost: int) -> bool
func spend_currency(currency: StringName, cost: int) -> StringName   # all or nothing: &"ok", &"short", &"invalid"
func load_block() -> void
func on_profile_reset() -> void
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
func load_all(report: DataReport) -> void
func has_playable() -> bool
func last_failure() -> Array[DataFinding]            # why the last level() returned null
func known_level_ids() -> PackedStringArray          # loaded only
func known_region_ids() -> PackedStringArray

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
func upgrade_card(card_id: StringName) -> StringName   # reason (Unit Cards rule 4)
func card_level(card_id: StringName) -> int
func card_state(card_id: StringName) -> StringName      # &"locked", &"upgradable", &"maxed"
func next_cost(card_id: StringName) -> int              # EconomyData.NONE when maxed/unknown
func on_match_built(record: LevelRecord) -> void

class_name RaceCollection extends RefCounted
signal race_unlocked(race_id: StringName)
signal active_race_changed(race_id: StringName)
func is_owned(race_id: StringName) -> bool
func active_race() -> StringName
func collection() -> Array[RaceEntry]                 # every loaded race: id, state, price, can_unlock reason
func can_unlock(race_id: StringName) -> StringName    # &"ok", &"unknown", &"owned", &"no_price", &"short"
func unlock(race_id: StringName) -> StringName        # the reason; on ok spends, reports, raises race_unlocked
func set_active(race_id: StringName) -> bool          # false if not owned or not loaded

class_name Factions extends RaceModifiers
func races() -> Array[RaceRecord]
func on_match_built(record: LevelRecord) -> void     # RaceModifiers; resolves and freezes race_of
func race_of(owner: int) -> StringName               # resolved at match build, frozen; &"" for neutral
```

### Presentation

- Menus overlays emit `overlay_closed(kind: StringName)` on the frame the close fade ends; only `ScreenFlow.on_overlay_closed()` is wired to it, and screens listen to ScreenFlow's `overlay_dismissed(kind)`, relayed after its queue is updated.
- `CollectionBadge.collection_badge() -> bool` is answered by an app-lifetime service built by `AppRoot` (it holds the in-memory "seen" list for the app run; `CollectionScreen` tells it on open, `WorldMapView` reads it; Collection & Upgrade Screens rule 15). No call goes into a screen.
- `LevelView` (Level scene root) is the single caller of `MatchSim.drain_events()`; `TableView.present(view, batch)` and `HudScreenLayer.present(view, batch, rendered_dt)` receive the batch (`rendered_dt` 0 while paused).
- Every view (screen, overlay, Level-scene view) has `setup(services: Services, payload: Dictionary) -> bool`, called before it enters the tree; `false` takes Screen Flow's load-failure path (`on_load_failed()`). Presentation configs (`HudConfig`, `MenusConfig`, `CollectionConfig`, `WorldMapConfig`) come from `Services`, never from the payload (ADR-0002 Decision 7). Views never construct services or reach them globally.

## ADR Audit

**Revision 2 (2026-12-04):** ADR-0001…ADR-0011 are drafted (2026-12-03) and reviewer-approved
(2026-12-04), all Status Proposed; none is Accepted, so stories still cannot cite them (a story
referencing a Proposed ADR is blocked). The quality table and the coverage below are filled by
`/architecture-review`. (Revision 1 of 2026-12-02 found no ADRs.)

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
| — (none yet; a platform requirement such as "the UAT build installs and runs on an Android 10+ phone", from the systems-index High-Risk row, is for `/architecture-review` to register) | ADR-0011 Mobile export |

## Required ADRs

At `workflow: standard` only the **critical** ADRs (marked ★) are required before coding: nine
— ADR-0001…0008 and ADR-0011 (ADR-0008 and ADR-0011 made critical on 2026-12-03, D6).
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

8. ★ ADR-0008 **Strings and localization-ready text** (CSV `Translation` + `tr()`, one language in UAT; the one-time message payload `{text_key, args}`, D3) — critical (decided 2026-12-03, D6); before the first UI story.
9. ADR-0009 **Performance budgets and the device measurement method** — frame 16.6 ms; sim step ≤ 2 ms worst case (marching phases 3–5 ≤ 0.5 ms at 600 pawns, Rope Links ≤ 0.2 ms, Input ≤ 0.1 ms, all "targets to confirm"); HUD draw; ≤ 300 draw calls; ≤ 512 MB; save write ≤ 50 ms; minimum phone named. Before Production; its numbers come from the Technical Setup spike.
10. ADR-0010 **Army-layer service contracts** (wallet, cards, collection, stars; named blocks; `profile_reset` re-read; migration steps and their grant notes) — before the first UAT-2 story.
11. ★ ADR-0011 **Mobile export pipeline** (export presets, 4.7.2 templates, Android first, signing; `commands.build`; package `com.riatstars.towerwar`; the `rendering_method.mobile` override) — critical (decided 2026-12-03, D6: Foundation layer, and P3 blocks P2); before the first phone build (systems-index High-Risk: Mobile Platform Integration).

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
| AD-2 | **One `AppRoot` composition root injects every service; typed signals between services; ordered direct calls inside the step; a per-step `SimEvents` buffer drained once per frame by one presentation owner (`LevelView`) as a packed `SimEventBatch`.** No gameplay autoloads, no global event bus. | Satisfies the DI coding standard and makes the GDDs' direction rules structural; same-step capture consequences run in an explicit order. Rejected: autoload singletons (global state in tests, direction rules unenforceable), a global event bus (implicit listener order). | ADR-0002 |
| AD-3 | **JSON for campaign content and gameplay tuning** (`assets/data/levels/*.json`, `regions/*.json`, `tuning/*.json`), validated by typed loaders (missing or wrong-typed field = Rejected); **`.tres` custom Resources for presentation sizes and timings** (`ui/hud.tres`, `menus.tres`, `collection.tres`, `world_map.tres`); **one CSV strings file** imported as a Translation and read with `tr()`. | Strict parse-failure rule and trivial dev hot reload where invariants matter; inspector tuning where they do not; GDD file names stay valid; Localization later adds columns. Rejected: all-`.tres` (a missing field silently takes a default), all-JSON (no inspector for visual tuning). | ADR-0004, ADR-0008 |
| AD-4 | **Save as JSON text in `user://`** (`progress.json`, `progress.json.bak`, `progress.json.tmp`, `settings.json`); write protocol: write temp, check every `store_*` returned `true`, close, re-open and parse, rename live → backup (the rename replaces the old backup: atomic on Android/iOS, remove + move inside the engine on Windows), rename temp → live; if no live file exists the backup is never touched (revised 2026-12-03, D2: the separate "remove old backup" step is dropped). **Schema v1 at UAT-1; UAT-2 migration steps v1→v2 `wallet`, v2→v3 `cards`, v3→v4 `collection`, v4→v5 `stars`** (pure functions registered with `SaveService.register_migration`). No obfuscation in UAT. | Keeps unknown blocks and ids untouched (Save rules 9, 10) and device-independent (rule 13); readable for support; `wallet` before `stars` as Save rule 9 requires. Rejected: `ConfigFile` (awkward nesting), binary `store_var` or a saved `Resource` (opaque; loading a user-writable `.tres` can run code). | ADR-0005 |
| AD-5 | **One persistent root scene with a `ScreenHost` (one screen) and an `OverlayHost` `CanvasLayer` (at most one overlay)**, driven by the pure `ScreenFlow` state machine; **pause is Screen Flow's own flag** (the runner stops stepping); `SceneTree.paused` is not used. UAT platform glue in one `PlatformEvents` node. | Services outlive screen changes without autoloads; lock, fades and pause sit in one place; the state machine is unit-testable. Rejected: `change_scene_to_packed` (needs autoloads), all screens instanced at once (memory, manual process disabling). | ADR-0003 |
| AD-6 | **Pawns drawn by one `PawnLayer` using `MultiMeshInstance2D`** (per-instance transform, colour and custom data; small canvas shader for bob, facing and frame), **fallback a single custom `_draw()`**; the choice is settled by the 600-pawn phone spike. Fixed depth layers, bottom to top: ropes, then pawns, then keeps (no depth sort between pawns and keeps); slot dots in the plaque layer above the pawns (decided 2026-12-03, D1); keeps are nodes. Rope widths set for 4.7's featherless lines. | One draw call for all pawns regardless of Compatibility batching. Rejected: one node per pawn (600 node updates per frame from GDScript). | ADR-0006 |
| AD-7 | **Input's per-step work runs in phase −1**, before phase 0 of the per-step order; its `cut_swiped` events join the queue phase 0 applies on the same step. | A swipe cut applies on the step it is detected. Rejected: inside phase 0 (two input sources to order), after phase 7 (every swipe a step late). | ADR-0001, ADR-0007 |
| AD-8 | **Rival randomness from the engine `RandomNumberGenerator`** behind `SeededStream` (`reseed(seed)`, `randf()` computed as `float(randi()) / 2^32` — engine `randf()` can return exactly 1.0, verified 4.7.2), **locked by a fixed-output unit test** (first 16 `randi()` draws for a fixed seed), also run on the phone in the spike. | No generator to maintain; any engine change on upgrade fails the test. Rejected: our own integer generator (relies on unverified `int` overflow behaviour); kept as the fallback if the golden values differ between Windows and Android. | ADR-0001 |

Related design decisions of 2026-12-02 this document follows: phase −1 (AD-7); `set_map_position`
before the conquest flush, so a conquest is one save write (data flow §4, ADR-0005); one
"progress updated: +X gold, +Y diamonds" message after a UAT-1 → UAT-2 migration (data flow §4,
ADR-0005/0010); the Collection unlock reveal freezes in the background like the World Map's
sequences (data flow §3, ADR-0003); the Green Vale split — region `gv` (order 1) holds gv-01–03,
region `r2` "Forest" (order 2) holds gv-04–05, r3–r5 are fog-only records (Campaign Level Data rule 12).

## Open Questions

Open items below remain open after the 2026-12-02 decisions: the ADRs still to write (§ Required
ADRs, critical ★ 0001–0008 and 0011, all drafted 2026-12-03 and Proposed), the Technical Setup
gate prerequisites, and the engine checks left for a device.

### Minimum phone (reference class, decided 2026-12-03)

Reference device (decided 2026-12-04, user): **Redmi 12C, 3 GB** (Helio G85, Mali-G52 MC2, 6.71" 720 × 1,650, 60 Hz, Android 12); not yet in hand. Every "on the minimum phone" acceptance criterion, the P2 spike
and ADR-0009's numbers are measured on a device that meets this class and is no faster than it.

| Item | Reference class |
|---|---|
| OS | Android 10 (API 29) or newer |
| SoC | MediaTek Helio G85 class: 2× Cortex-A75 @ 2.0 GHz + 6× Cortex-A55, Mali-G52 MC2 GPU |
| Graphics | OpenGL ES 3.0+ (Compatibility renderer); Vulkan not required |
| RAM | 3 GB total (app budget ≤ 512 MB, P1) |
| Screen | 720 × 1,600–1,650 (HD+), ~6.5–6.7", 60 Hz |
| Storage | eMMC 5.1 (the ≤ 50 ms save write is measured on this class) |
| Example devices | **Redmi 12C 3 GB (reference, decided 2026-12-04)**; also Redmi 9 3 GB (Helio G80, a G85 twin), Samsung Galaxy A05 (Helio G85, but 4 GB); or any phone with the same SoC/GPU, ≤ 3 GB and a 720-px-wide screen. PC emulator AVD `towerwar_api34` mirrors its screen (720 × 1,650, 280 dpi), 3 GB RAM, a tall notch cutout and gesture navigation; functional checks only |
| iOS | Set when the iOS target is scheduled (Android first) |

Until a device of this class is in hand, the device criteria and the spike stay open. Desktop
numbers are not evidence.

### Technical Setup gate prerequisites

| # | Item | Owner | Feeds |
|---|---|---|---|
| P1 | **Device performance budgets**: minimum phone = the reference class above (Android first; iOS later); confirm frame 16.6 ms, sim step ≤ 2 ms worst case (marching phases 3–5 ≤ 0.5 ms at 600 pawns, Rope Links ≤ 0.2 ms, Input ≤ 0.1 ms — all GDD "targets to confirm"), HUD draw budget, ≤ 300 draw calls, ≤ 512 MB, save write ≤ 50 ms | technical-director, performance-analyst, user (device) | ADR-0009 |
| P2 | **600-pawn phone spike**: two scenarios (ADR-0009) — S1 gv-05 (its 11 keeps, up to 30 legal ropes, ≥ 570 pawns in flight; if gv-05 cannot hold 30 legal ropes the fixture records how many, and S2 carries the 30-rope load) and S2 a synthetic 15-keep fixture (the load AC31, AC33 and TR-hud-002 name, which gv-05 cannot show); GDScript struct-of-arrays sim + MultiMesh `PawnLayer` (then the `_draw()` fallback if needed); also measures the save write and runs the RNG fixed-output test on the device | performance-analyst, godot-gdscript-specialist, godot-specialist | ADR-0001, ADR-0006, ADR-0009 |
| P3 | **First mobile export**: toolchain installed on this PC (D5; ADR-0011 U-1…U-4, 2026-12-03): JDK 17 (Temurin), Android SDK (this SDK release uses the new `android` CLI, not `sdkmanager`), Godot 4.7.2 export templates (SHA-512 verified). Done 2026-12-04: U-5 and U-6 — release keystore created and linked (outside the repo + password manager + one offline copy, never in CI during UAT) and a signed release export verified; `export_presets.cfg` written and tracked after A9 proved it secret-free (commit 370c2cf); `rendering/renderer/rendering_method.mobile = "gl_compatibility"` set (commit fe65f08). Still open: `commands.build` in `project.yaml`, U-7 (an Android 10+ phone connected for USB debugging) and the ADR-0011 checks that need it. Package `com.riatstars.towerwar`. An arm64 Android export must run on the phone before P2 can; an x86_64 debug build serves the PC emulator (functional checks only, never performance) | devops-engineer | ADR-0011 |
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
| 1 | ~~Write the critical ADRs~~ Drafted 2026-12-03, reviewer-approved 2026-12-04 (ADR-0001…0011, Proposed). Accept the nine critical ones (0001–0008, 0011) once the checks each relies on pass | technical-director, user | Before the first story |
| 2 | Can GDScript hold phases 3–5 within 0.5 ms at 600 pawns on the minimum phone (AC-M43), and the whole frame within 16.6 ms with the HUD drawing them? Spike: S1 gv-05 layout and S2 a 15-keep fixture, 600 pawns, 30 ropes, Android first (ADR-0009) | performance-analyst, godot-gdscript-specialist | Technical Setup, before ADR-0006 and ADR-0009 are Accepted |
| 3 | ~~Which phone is the "minimum phone" for every device AC? (P1)~~ Resolved 2026-12-03: a reference class (§ Minimum phone); a physical device of that class is still needed for the spike and device ACs | producer, user | Device before the spike |
| 4 | Mobile export pipeline (P3) | devops-engineer | Technical Setup (ADR-0011) |
| 5 | ~~Engine checks U1–U17 (P4)~~ Done 2026-12-03 (U1–U18, § Results above); device follow-ups in P2 | godot-specialist | — |
| 6 | ~~Payload and wording of the migration "progress updated" message~~ Resolved 2026-12-03 (D3): payload `{text_key, args}`, Save picks the variant key from the steps' grant notes; the strings themselves are ADR-0008's file | technical-director with economy-designer | — |
| 7 | Cross-review items still open in design: P2-W13 (farming mitigation), P2-W2 (1,226 px fixtures), P4-I1 and P4-I2 decided 2026-12-02 (one-write conquest; the migration message) — confirm in the GDDs | game-designer, economy-designer | Not blocking architecture |
| 8 | `max_steps_per_frame` default (4) and what a dropped step means for the time-based star goal on a struggling phone (time counts steps, so a slowed match is not penalised) | technical-director | ADR-0001 |

