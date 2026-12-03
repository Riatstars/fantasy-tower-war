# ADR-0009: Performance budgets and the device measurement method

## Status

Proposed

> **Who may move this to `Accepted`: the user, or `technical-director` on the
> user's explicit confirmation. No other agent, and no skill on its own.**
>
> **Acceptance condition (specific to this ADR):** every number in § Budgets is a
> GDD "target to confirm". This ADR is Accepted only after the P2 spike (§ P2 spike
> protocol) has run on a phone of the reference class, and each number has been
> **confirmed or revised from the spike's evidence** by the user. A desktop run is
> not evidence. Until then the budgets are working targets, not gates.

## Date

2026-12-03

## Last Verified

2026-12-03

## Decision Makers

User (minimum phone reference class, decided 2026-12-03; budget targets from the
Approved GDDs); technical-director (measurement method, drafted; sub-decisions 1–6 decided 2026-12-03 by the user); performance-analyst
(runs the spike and writes the verdicts).

## Summary

Five Approved GDDs set device budgets as "targets to confirm" (marching phases 3–5, Rope
Links, Input, the save write, HUD drawing) and the architecture adds frame, step, draw-call
and memory ceilings, but nothing says how, where or on what they are measured. This ADR
fixes the budget table, the minimum-phone reference class, one measurement method per budget
(release-template build, `Time.get_ticks_usec()` phase marks through an injected
`StepProfiler`, `Performance` monitors, 10 s warm-up, 60 s windows, p99 worst of three runs,
thermal rules), the two worst-case scenarios, the P2 spike runbook, where results are
recorded, and what happens on a miss.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | Core (profiling, timing, platform measurement) |
| **Layer** | Core — the budgets bind `MatchSim` and its phases; the `StepProfiler` hook lives in Core. Not a Foundation (critical) ADR: architecture.md lists it under "Should have", before Production |
| **Knowledge Risk** | HIGH (4.7 is post-cutoff; VERSION.md) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md` (l.32: `Time` preferred over `OS` ticks), `modules/core-platform.md` (frame order, files, feature tags), `modules/rendering.md` (§ Compatibility 2D, l.74–77), `verification/2026-12-03-p4/report.md` (§ U7, U8, U13, U15, U16, U18) |
| **Post-Cutoff APIs Used** | None introduced after 4.3 is required. The 4.7.2 behaviour of the monitors and timers used is verified in P4 (U15, U16) |
| **Verification Required** | On the reference-class Android phone, in P2: (V1) a release-template export runs the harness and `Time`/`Performance` return non-zero values (emulator-observed 2026-12-04; re-confirmed on the phone in step 2); (V2) how the harness's raw data leaves a release build (log output to logcat, or `user://` retrieval) (emulator-observed 2026-12-04: `print()` reaches logcat, tag `godot`; re-confirmed on the phone in step 2); (V3) whether `MEMORY_STATIC` is non-zero in a release export (**answered 2026-12-04**: 0 in the release APK, ~31 MB in the debug APK — debug-only; B8 reads `dumpsys meminfo` TOTAL PSS, readable in both); (V4) custom feature tags and `OS.has_feature()` in an exported build (emulator-observed 2026-12-04: the preset's `perf_probe` tag is active in its export, `is_debug_build()` false in release; re-confirmed on the phone in step 2). Evidence: `verification/2026-12-04-p2-rehearsal/` (Android 14 x86_64 emulator — functional only, never budget evidence) |

**APIs this ADR relies on:**

| API / tool | Use | Version risk | Verified where |
|---|---|---|---|
| `Time.get_ticks_usec() -> int` | Phase marks, frame interval, save-write timing | LOW (4.0) | `verification/2026-12-03-p4/report.md` § U15; `deprecated-apis.md` l.32 |
| `Performance.get_monitor(Performance.Monitor) -> float` with `TIME_PROCESS`, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_OBJECTS_IN_FRAME`, `RENDER_VIDEO_MEM_USED`, `OBJECT_NODE_COUNT`, `OBJECT_COUNT`, `PIPELINE_COMPILATIONS_CANVAS`, `MEMORY_STATIC` | Per-frame counters | LOW–MEDIUM | report.md § U15 (enum values); draw-call count populated on Compatibility canvas: `modules/rendering.md` l.77. `MEMORY_STATIC` in release: **0** (V3, release APK on the emulator 2026-12-04; debug-only); the other counters read non-zero there (`verification/2026-12-04-p2-rehearsal/`) |
| `Engine.get_frames_per_second()` | Informational only, never a gate | LOW | report.md § U15 |
| VSync default on (`display/window/vsync/vsync_mode` = 1), `Engine.max_fps` 0 | Frame interval locks to the 60 Hz refresh; a miss shows as ≥ 33 ms | LOW | report.md § U16 |
| `_process` delta clamped after a long hitch (excess physics steps removed) | Why frame intervals are taken from `Time`, not `delta` | MEDIUM | `modules/core-platform.md` § Frame order; report.md § U16 |
| Input flushed at frame start, before `_process` | Phase −1 sees the frame's input; marks are taken inside `step()` | LOW | `modules/core-platform.md` § Frame order; report.md § U18 |
| `FileAccess` to `user://` | Harness writes its CSVs; the save fixture is written through ADR-0005's `FileSaveStorage` | MEDIUM | `modules/core-platform.md` § Files and saves |
| `OS.is_debug_build()`, `OS.has_feature(tag)` | Harness asserts it runs in a release-template build with the `perf_probe` tag | MEDIUM | Editor run verified 4.7.2: a preset's custom tag is not active in the editor (`has_feature("perf_probe")` false); exports observed on the emulator 2026-12-04 (V4; `verification/2026-12-04-p2-rehearsal/`): the tag is active in its preset's export (`perf_probe` true in the release APK), `is_debug_build()` false in release and true in debug; `template` is true in both, so it cannot tell debug from release; phone repeat in step 2. The assertion takes an injectable feature check so harness tests run in the editor |
| `print()` reaching Android logcat in a release export | Raw-data retrieval path | — | Emulator-observed 2026-12-04 in the release APK (tag `godot`; `verification/2026-12-04-p2-rehearsal/out_logcat_release.txt`); phone repeat in step 2 (V2) |
| Android `adb` (`dumpsys meminfo`, `dumpsys battery`, `exec-out screencap`, `logcat`) | Memory (PSS), temperature, screenshots, logs | n/a (platform tool, not engine) | Standard Android tooling, confirmed in P2; `dumpsys meminfo` TOTAL PSS read on the emulator 2026-12-04 for the release and debug APKs (`modules/core-platform.md` § Timing and monitors) |
| Editor profiler / remote debugger over adb | Diagnosis only after a miss; never a source of gating numbers | — | Not relied on |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (the phase order −1…7 and `MatchContext`, where the `StepProfiler` is injected); ADR-0002 (composition: who constructs and injects the profiler; null in shipped wiring); ADR-0006 (the pawn drawing method under test: MultiMesh first, `_draw()` fallback); ADR-0005 (the write protocol whose time is measured); ADR-0007 (Input's phase −1 work and provider calls); ADR-0011 (the Android export and a `perf` export preset; P3 must succeed before P2 can run) |
| **Enables** | The deferred "GDExtension port of marching phases 3–5" ADR (only on an AC-M43 miss); a culling/batching rule in Level HUD (only on a HUD miss); `performance.*` keys in `project.yaml` read by `/perf-profile`; the device ACs AC-M43, Rope Links AC31, Input AC33, Save AC22 becoming checkable |
| **Blocks** | Closing any story whose acceptance criterion is tagged [Device] with a time, frame or memory number; the Production gate (architecture.md: "Before Production") |
| **Ordering Note** | Circular by design and resolved by the spike: ADR-0001 and ADR-0006 are Accepted only after the spike, and the spike is defined here. The spike builds a measurement-grade slice of ADR-0001's sim and ADR-0006's `PawnLayer` while both are Proposed; ADR-0001, ADR-0006 and ADR-0009 are then Accepted together on its evidence. ADR-0011 (export) comes first. |

## Context

### Problem Statement

Every performance number in the design is a "target to confirm" (Troop Marching AC-M43, Rope
Links AC31, Touch & Mouse Input AC33, Save AC22, Level HUD's "600 backstop" edge case), and
the architecture keeps the whole game on the main thread in GDScript, adding a thread or a
native port only if a phone spike shows a need. A budget with no method is not checkable: the
same code can "pass" on a desktop, in a debug build, in the first cool second, or on a mean,
and "fail" on a warm phone at p99. The spike that settles ADR-0001, ADR-0006 and this ADR
needs one protocol it can run directly, and Production needs the numbers it produces.

### Current State

No code, no export preset, no device. `project.yaml` has no `performance.*` keys, so
`/perf-profile` reports every budget NOT ASSESSED. The minimum phone is a reference class
(decided 2026-12-03); **no physical device of that class is named or in hand — obtaining one
is a user action** and is the first prerequisite of the spike.

### Constraints

- Main thread only (architecture.md § Data Flow): every budget below is a share of one 16.6 ms frame.
- The sim is engine-free and deterministic (Principle 1): it may not read a clock. Timing must be injected, and must not change sim state or results.
- Testing standards forbid time-dependent assertions in automated tests: timing is a tool run with recorded evidence, not a unit test.
- Desktop numbers are not evidence (architecture.md § Minimum phone).
- Engine facts limited to the reference; release-export behaviour of monitors is partly unverified.

### Requirements

- One method per budget: what is timed, with which API, in which build, over how long, which statistic gates.
- A worst case that covers every GDD criterion that names a load (600 pawns; 15 keeps; 30 ropes; 300 pawns for Rope Links).
- Repeatable on any reference-class phone; robust to thermal state and OS noise.
- Evidence retained in the repo, in the place every QA consumer reads.
- A defined response to each kind of miss, so a miss is a decision, not a scramble.

## Decision

### Minimum phone (reference class)

Recorded from architecture.md § Minimum phone (decided 2026-12-03): Android 10 (API 29)+,
MediaTek Helio G85 class (2× A75 @ 2.0 GHz + 6× A55, Mali-G52 MC2), OpenGL ES 3.0+
(Compatibility), 3 GB RAM, 720 × 1,600 at 60 Hz, eMMC 5.1 (examples: Redmi 9 / Redmi Note 9).
**Measurements count only on a device that meets this class and is no faster.** A pass on a
faster phone is not evidence; a miss on a slower phone is still a miss. iOS is set when the
iOS target is scheduled. **No device is named yet (user action).**

### Budgets (all "target to confirm" until the P2 spike)

| # | Budget | Target | Load / scenario | Gating statistic | Source |
|---|---|---|---|---|---|
| B1 | Frame | 16.6 ms at 60 Hz | S1 and S2, HUD drawing | ≤ 1% of frames in the window have an interval > 25.0 ms (1.5 refresh periods), and none > 100 ms after warm-up | P1; TR-hud-002 |
| B2 | Sim step, whole (`MatchSim.step()`, phases −1…7) | ≤ 2.0 ms | S1 (600 pawns) | p99 per-step cost, worst of 3 runs | P1 |
| B3 | Marching phases 3–5 | ≤ 0.5 ms | S1: 600 pawns, 30 ropes | p99 of (phase 3 + 4 + 5) per step, worst of 3 runs | AC-M43; TR-marching-008 |
| B4 | Rope Links own cost | ≤ 0.2 ms | S2 at 300 pawns (AC31's load); also recorded in S1 | p99 of (phase 0 + phase 2 + `on_level_dropped`) per step | Rope AC31; TR-rope-006 |
| B5 | Input step (phase −1) | ≤ 0.1 ms | S2 with a scripted swipe every step whose segment intersects no rope, so all 30 cuttable ropes are tested each step and none is cut (a run whose cuttable-rope count drops below 30 is void) | p99 of phase −1 per step | Input AC33; TR-input-008 |
| B6 | Table + HUD CPU (presentation) | ≤ 3.0 ms (decided 2026-12-03, user) | S1 and S2 | p99 per frame, worst of 3 runs, of the timed sections of `LevelView`'s band-100 work and the `_draw` layers (`present()` calls and `_draw` bodies, MultiMesh buffer fill, `SimEvents` drain). The pawn buffer fill is also reported as its own section (diagnostic, not gated). ADR-0006 cites this row and sets no draw-side number of its own | TR-hud-002; Level HUD edge case "If pawn count is high", OQ 5 |
| B7 | Draw calls | ≤ 300 | S1 and S2 | max of `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` over the window | P1 |
| B8 | Memory | ≤ 512 MB | S1 sustained run | peak Android `dumpsys meminfo` TOTAL PSS, sampled every 10 s | P1 |
| B9 | Save write | ≤ 50 ms | Full MVP profile fixture through `SaveService.flush()` on `user://` | p95 of 50 writes (max recorded) (decided 2026-12-03, user) | Save AC22; TR-save-009 |

Frame allocation behind B1 (CPU, main thread): sim ≤ 2.0 (B2) + Input frame group ≤ 0.2
(recorded, not gated) + presentation ≤ 3.0 (B6) ≈ 5.2 ms of script; the engine's canvas
submission and driver take the rest, with ≥ 4 ms deliberately unallocated for thermal
throttling, OS noise and the later Audio and Feedback & Juice systems. A step budget of 2 ms
also lets the occasional two-step frame (accumulator jitter, AD-1) fit. GPU time is not
measured directly (no verified API): a B1 miss with B2 and B6 met is read as a GPU/driver
bottleneck and diagnosed with platform tools.

Load-time targets set by other ADRs (data load at app start ≤ 50 ms, one level build ≤ 5 ms,
both ADR-0004; screen input-ready ≤ 0.6 s, ADR-0003 / Screen Flow AC22) are **recorded** in
the spike with the same `Time` marks and reported, but are owned and gated by those ADRs.

### Worst-case scenarios

- **S1 — gv-05 stress (architecture.md P2, as decided).** gv-05's 11 keep positions; every
  keep owned (player and rival mixed) with troops raised so each owner keep is level 3; up to
  30 legal ropes tied through `RopeLinks.tie()` in a scripted order, including at least 8 keep
  pairs roped in both directions by opposite owners so phase 4 clashes every step; ≥ 570
  pawns in flight (95% of `pawns_in_flight_max` 600) held for the whole window. If gv-05's
  geometry cannot hold 30 legal ropes (11 keeps × 3 slots, minus `blocked`/`reverse`
  refusals), the fixture records how many it holds and S2 carries the 30-rope load.
- **S2 — 15-keep fixture (the GDD criteria's load).** A synthetic 15-keep layout that passes
  Campaign Level Data validation (I2 spacing etc.), 30 Active ropes all owned by the player
  (so all 30 are cuttable for B5), measured twice: at 300 pawns (B4, AC31) and at 600 pawns
  (B1, B6, B7: TR-hud-002's "600 pawns, 30+ ropes, 15 keeps").

Both scenarios are **data, not code paths**: a level JSON fixture plus a tuning override
(`gen_amount`, `troop_cap`, `send_interval` raised as needed to reach the pawn count) under
`tests/performance/fixtures/`, loaded through ADR-0004's loaders. Shipped tuning is never
edited for a measurement. The rope list is applied as `InputCommand`s on step 0 so the sim
runs its real rules.

### Instrumentation

- **Step phases.** `MatchSim` receives an optional `StepProfiler` through `MatchContext`
  (null in shipped wiring). `step()` calls `begin_step()`, then `mark(boundary)` after each
  phase, then `end_step()`. The sim never reads a clock; the profiler's implementation
  (`TimedStepProfiler`) reads `Time.get_ticks_usec()` into preallocated packed arrays. With a
  null profiler the cost is one null check per boundary.
- **Attribution rule.** Calls nested inside a phase count to that phase: Rope Links'
  `ally_arrived_full` and every `on_captured` handler run inside phase 5 and are counted in
  B3 (conservative for Marching); B4 is phase 0 + phase 2 + the `on_level_dropped` dispatch in
  phase 6. Nested per-call timing is not used (its overhead would approach what it measures).
- **Frames.** A `FrameRecorder` node in the harness scene samples, once per `_process`, the
  `Time.get_ticks_usec()` interval since its last call (not `delta`, which the engine clamps
  after hitches), `TIME_PROCESS`, draw calls, objects, node count, video memory and canvas
  pipeline compilations into preallocated packed arrays.
- **Presentation.** `LevelView` (the only per-frame presentation `_process`, ADR-0002/0006) times one
  section per frame: `drain_events()`, `TableView.present()` (pawn buffer fill marked inside it) and
  `HudScreenLayer.present()`; each `_draw()` layer adds its body's µs to the same frame's row (keyed by
  `Engine.get_process_frames()`). B6 for a frame = that section + the frame's `_draw()` sum. The recorder is
  a harness-only `FrameSectionRecorder` (per-frame rows, not `StepProfiler`), set on `LevelView` by the
  harness before `setup()` and passed down to its layers; null in shipped wiring.
- **Calibration.** Each run first times 10,000 empty `mark()` pairs; the per-mark overhead is
  reported and must be < 5% of the smallest budget measured with it (< 5 µs for B5). It is
  reported, not subtracted.
- **Verdicts.** The harness emits measurements only (CSV and percentile summaries). The pass
  or fail against this table is written by performance-analyst in `summary.md` — the
  instrument does not judge.

### Build and run rules

- **Gating numbers come from a release-template export** (`OS.is_debug_build()` false) of a
  `perf` export preset owned by ADR-0011: release template, custom feature tag `perf_probe`,
  harness scene as the main scene, `tests/performance/` included (excluded from shipping
  presets). The harness refuses to run (shows an error) if `is_debug_build()` is true or the
  tag is absent (decided 2026-12-03, user; V1, V4). The check reads ADR-0011's injected
  `BuildInfo` (`is_debug`, `tags["perf_probe"]`), which is also the harness tests' injection seam.
- A debug export may be run for diagnosis (editor profiler over adb); its numbers are labelled
  "debug — informational" and never gate.
- **Device preparation** (recorded in `device.md`): battery ≥ 50%; battery saver and any
  "performance mode" off; airplane mode on, Wi-Fi off (adb over USB); no other apps running;
  brightness fixed at 50%; screen timeout ≥ 30 min; charging state recorded (USB for adb is
  allowed); battery temperature at start ≤ 35 °C (`dumpsys battery`).
- **Warm-up.** After the scenario's step 0: discard at least 600 frames (10 s), and continue
  discarding until `PIPELINE_COMPILATIONS_CANVAS` has not changed for 120 frames and (S1) the
  pawn count has reached ≥ 570.
- **Window.** 3,600 frames (60 s) measured; 3,600 steps recorded (one per frame when keeping up).
- **Repeats.** Each scenario: 3 runs, each a fresh app launch. Between runs, cool down ≥ 3 min
  with the screen off, or until battery temperature is within 2 °C of the first run's start.
  The gating value is the **worst run's** statistic.
- **Sustained run.** One continuous 10-minute S1 run; the final 60 s window must meet B1, B2
  and B3 (thermal throttling check). Memory (B8) is sampled throughout this run.
- **Save write (B9).** 50 calls of `SaveService.flush()` with a real `FileSaveStorage` on
  `user://`, each after a reported change of the full MVP profile fixture
  (`tests/performance/fixtures/profile-full-mvp.json`: five levels with results, both regions
  conquered, all four named blocks at plausible maximum size), 1 s apart, timed around
  `flush()`. The first write after launch is reported separately (cold).

### Recording

```
production/qa/evidence/perf/<YYYY-MM-DD>-<device-slug>/
  device.md                 model, SoC, GPU, Android version, RAM, refresh, build hash, engine 4.7.2,
                            export preset, feature tags seen, prep checklist, start temperatures
  runs/s1-run1-frames.csv   one row per frame: interval_us, time_process_us, draw_calls, objects,
  runs/s1-run1-steps.csv    nodes, video_mem, pipeline_compilations / one row per step: per-phase µs, pawns
  runs/...                  (s1 ×3, s2-300 ×3, s2-600 ×3, s1-sustained)
  save-writes.csv           write index, µs, bytes
  meminfo.txt               dumpsys meminfo samples (every 10 s, sustained run)
  calibration.txt           mark overhead per run
  NN-<scenario>.png         retained screenshot of each scenario on the phone (adb screencap)
  summary.md                budget table: target | p99 (or stated statistic) | max | worst run | pass/miss,
                            written by performance-analyst; links every file above
```

After the spike, this ADR's budget table gains a **Status** column (target / confirmed /
revised, date, evidence path), the user confirms each number, and the four standard keys
(`performance.target_framerate`, `frame_budget_ms`, `draw_call_limit`, `memory_ceiling_mb`)
are then added to `project.yaml` with the confirmed numbers (sub-decision 6), never before, so `/perf-profile` reads them. Later device runs (each
milestone, and after any change to Marching or `PawnLayer`) add new dated folders; old ones
are kept.

### P2 spike protocol (runbook)

**Prerequisites:** (1) a phone of the reference class, no faster (user action); (2) P3 done:
an Android release-template export installs and launches (ADR-0011), including the `perf`
preset; (3) the S1/S2 level and tuning fixtures and the full-profile save fixture exist and pass
ADR-0004 validation; (4) the measurement slice is built: ADR-0001's `MatchSim` phases −1…7 in
GDScript struct-of-arrays with the `StepProfiler` hook, ADR-0006's MultiMesh `PawnLayer` and a
`_draw()` fallback selectable by a harness option, ropes and keeps drawn as ADR-0006 specifies,
the `FrameRecorder`, ADR-0005's `FileSaveStorage`.

**Steps:**
1. Record the device and prep checklist in `device.md`; take `dumpsys battery` temperature.
2. Install the `perf` release build. Launch; confirm on screen that the harness reports
   `release`, the `perf_probe` tag and non-zero `Time`/`Performance` readings (V1, V4; seen on
   the emulator 2026-12-04, re-confirmed here on the phone). `MEMORY_STATIC` reads 0 in release
   exports (V3, answered 2026-12-04: debug-only), so B8 comes from `dumpsys meminfo` (step 7).
3. Calibration run (mark overhead).
4. S1 × 3 with MultiMesh `PawnLayer`, cool-down between runs. Screenshot each.
5. S2 at 300 pawns × 3; S2 at 600 pawns × 3.
6. If B1, B6 or B7 missed with MultiMesh: repeat steps 4–5 with the `_draw()` fallback (AD-6
   decides between them on this evidence; ADR-0006 records the choice).
7. S1 sustained 10 min, sampling `dumpsys meminfo` every 10 s from the host.
8. Save-write series (B9), plus the load-time marks of ADR-0004 and ADR-0003 (recorded only).
9. Retrieve raw data: via logcat output if V2 holds (emulator release APK 2026-12-04: it does; confirm on the phone in step 2); otherwise copy from `user://` (if the
   build allows) or fall back to the on-screen summary screenshot and a debug-build repeat
   for raw CSV, labelled as such.
10. Same session, owned by their ADRs, not defined here: the RNG fixed-output test (AD-8,
    ADR-0001), ADR-0005's kill-during-write and rename checks, ADR-0003's lifecycle/Back
    checks, ADR-0007's touch checks, ADR-0006's MultiMesh FP16 colour/custom-data check.
11. performance-analyst writes `summary.md` with a verdict per budget; technical-director
    proposes confirm/revise per number; the user decides; this ADR is updated and goes for
    acceptance together with ADR-0001 and ADR-0006.

### On a miss

A budget is changed only by the user, on a technical-director recommendation that cites the
evidence folder; never silently, never by editing a threshold to fit.

| Miss | Response, in order |
|---|---|
| B3 Marching 3–5 (AC-M43) | (1) One bounded GDScript optimisation pass (typed locals, packed-array access, no per-pawn `Object`/`Dictionary`, grouped clash pass), re-measure. (2) If B2 and B1 still pass, the user may revise B3 (it is a target to confirm). (3) Otherwise write the deferred ADR **GDExtension port of marching phases 3–5** (godot-gdextension-specialist; adds a native Android/iOS build to ADR-0011). (4) A lower `pawns_in_flight_max` is a design change, raised to game-designer, not a technical fix. |
| B4 Rope / B5 Input | Cached arrays rebuilt only on change (already ADR-0007's guidance), re-measure; else the user revises the target with the B2 headroom shown. |
| B2 whole step with B3–B5 met | Profile the other phases (generation, levels, rival, `SimEvents` append — ADR-0002's packed batch option), fix, re-measure. |
| B1 / B6 / B7 presentation | MultiMesh → `_draw()` fallback (ADR-0006); batching rules from U8 (one atlas, no polygons interleaved between sprites); then a culling rule designed in Level HUD (its OQ 5 says one is added only if this test fails). |
| B8 Memory | Texture sizes, import compression, atlas budget (technical-artist); then the audio/asset plan. |
| B9 Save | ADR-0005's mitigations (re-read reduced to a size check, the remove step); a background thread only by a new ADR (architecture.md § Data Flow). |
| Any, only on a device faster than the class | Not evidence; re-run on a class device. |

### Architecture Diagram

```
 tests/performance/perf_harness.tscn  (perf preset main scene, release template)
   ├─ PerfHarness (Node) ─ loads S1/S2 fixtures via ADR-0004 loaders, scripts step-0 ropes
   │     ├─ builds MatchSim with MatchContext.profiler = TimedStepProfiler ──┐
   │     ├─ MatchRunner (AD-1) ── step() ─► phases −1..7 ─ mark(boundary) ──┤ Time.get_ticks_usec()
   │     ├─ LevelView + _draw layers ── FrameSectionRecorder ───────────────┤
   │     └─ FrameRecorder (_process) ── interval + Performance monitors ────┘
   └─ on window end: CSV to user:// and log; on-screen summary (screenshot)
 host: tools/perf/ script ── adb install / launch / logcat / dumpsys meminfo + battery / screencap
       └─► production/qa/evidence/perf/<date>-<device>/  ─► summary.md (performance-analyst verdicts)
```

### Key Interfaces

```gdscript
## Core. Optional per-phase timing hook for MatchSim. MatchSim calls it between phases and
## never reads a clock itself; a profiler must not read or change sim state.
## Injected through MatchContext.profiler (null in shipped wiring).   # ADR-0009 addition
@abstract
class_name StepProfiler extends RefCounted

## Phase boundaries, in call order within one step.
const AFTER_INPUT_STEP := 0      # phase −1 (PointerInput.step)
const AFTER_ROPE_INPUT := 1      # phase 0
const AFTER_BEATS := 2           # phase 1
const AFTER_RIVAL := 3           # phase 1b
const AFTER_SENDS := 4           # phase 2
const AFTER_MARCH := 5           # phase 3
const AFTER_CLASHES := 6         # phase 4
const AFTER_ARRIVALS := 7        # phase 5 (incl. capture dispatch and relays)
const AFTER_LEVELS := 8          # phase 6, KeepLevels.phase_recompute
const AFTER_LEVEL_DROPS := 9     # phase 6, RopeLinks.on_level_dropped
const AFTER_TEST := 10           # phase 7
const BOUNDARY_COUNT := 11

## Called at the start of MatchSim.step(), before phase −1.
@abstract func begin_step(step_index: int) -> void
## Called after the phase that `boundary` names has finished.
@abstract func mark(boundary: int) -> void
## Called when step() returns.
@abstract func end_step() -> void
```

```gdscript
## Foundation util (engine adapter). Records Time.get_ticks_usec() deltas into preallocated
## arrays; allocates nothing per step.
class_name TimedStepProfiler extends StepProfiler
func _init(capacity: int) -> void
## Microseconds spent in each boundary's phase for recorded step `i` (BOUNDARY_COUNT values).
func phase_costs(i: int) -> PackedInt32Array
func recorded() -> int
func reset() -> void

## Harness only (tests/performance/). Samples once per rendered frame.
class_name FrameRecorder extends Node
func start(capacity: int) -> void
func stop() -> void
func frames() -> int
## Columns: interval_us, time_process_us, draw_calls, objects, nodes, video_mem, pipeline_compilations.
func column(name: StringName) -> PackedInt64Array
```

`MatchContext` (owned by ADR-0001) gains one optional field, `profiler: StepProfiler` (default null), and ADR-0001's `step()` calls `begin_step`/`mark`/`end_step` at the boundaries above only when Running (Ending ticks call nothing). ADR-0001 lists both (its Decision 3b and Key Interfaces); the harness builds its own `MatchContext` (shipped `MatchSession` never sets it). This is an
addition to architecture.md § API Boundaries (`MatchSim.build(record, ctx)`, l.517), not a
change to any signature.

### Implementation Guidelines

- `MatchSim` **must never** read `Time`, `OS` or `Engine` clocks; timing enters only through the injected `StepProfiler`.
- A profiler **must not** affect sim results: the same inputs must produce the same `SimEvent`s with and without it (a determinism test runs a fixture both ways).
- Shipped wiring (ADR-0002's `AppRoot`) **must** pass a null profiler and set no `FrameSectionRecorder`.
- Recorders **must** preallocate; no `Array.append`, `Dictionary` or `String` building per step or per frame during a window.
- Automated tests **must never** assert on elapsed time (testing standards); timing lives only in the harness and its evidence.
- A device AC with a number **must** cite an evidence folder under `production/qa/evidence/perf/` from a reference-class device; desktop or debug-build numbers **must not** close it.
- Fixtures **must** be data under `tests/performance/fixtures/`; shipped tuning files **must never** be edited for a measurement.
- Performance budgets **must not** be changed except by the user on a cited evidence folder.
- A desktop headless run of the S1 fixture (600 steps, step p99 logged) may run in CI as an advisory regression tripwire; it never gates and its numbers are never quoted as device evidence.

## Alternatives Considered

### Alternative 1: Measure with the editor profiler on a debug build
- **Description**: Run a debug export with the remote debugger and read the profiler's frame and script times.
- **Pros**: No harness code; per-function detail.
- **Cons**: Debug templates and the live debugger connection add overhead to exactly the GDScript being budgeted; numbers are read by eye, not retained as data; no percentiles.
- **Estimated Effort**: Lower.
- **Rejection Reason**: Inflates the measured cost and leaves no retainable evidence. Kept for diagnosis after a miss.

### Alternative 2: Time only the whole step from outside (`MatchRunner` around `step()`)
- **Description**: No hook in `MatchSim`; one pair of ticks per step.
- **Pros**: Zero change to the sim's interface.
- **Cons**: Cannot check B3, B4 or B5, which are per-phase budgets in three GDDs.
- **Estimated Effort**: Lower.
- **Rejection Reason**: Does not measure what the ACs ask for.

### Alternative 3: Mean or median over a short run
- **Description**: Report the average step and frame time over a few seconds.
- **Pros**: Stable, simple.
- **Cons**: Hides the hitches the player sees; a short run never reaches thermal steady state.
- **Estimated Effort**: Same.
- **Rejection Reason**: The budgets are worst-case budgets; p99 over 60 s, worst of three runs, plus a 10-minute sustained run, is the closest robust statistic. `max` alone is dominated by OS preemption and is recorded, not gated.

## Consequences

### Positive
- Every device AC with a number has one method, one scenario and one place its evidence lives.
- The spike can run straight from this ADR, and its output directly confirms or revises the numbers.
- The sim stays engine-free and deterministic; profiling is injected and absent in shipped builds.
- A miss has a pre-agreed response, including the deferred native port and its trigger.

### Negative
- One extra optional field in `MatchContext` and null checks at 11 boundaries per step.
- A harness, fixtures, a `perf` export preset and a host script to build and maintain.
- Gating on release builds makes raw-data retrieval harder (V2; eased: `print()` reaches logcat in a release export, emulator-observed 2026-12-04).
- Three runs, cool-downs and a 10-minute run make one device session take about 1.5–2 hours.

### Neutral
- The 3.0 ms presentation budget (B6) is new; no GDD set one.
- GPU time is inferred, not measured.

## Risks
- **No reference-class device is obtained** → the spike and every device AC stay open; Production waits. Mitigation: user names and acquires a device (e.g. a Redmi 9) before the spike is scheduled.
- **Release builds give no raw data out (V2)** (emulator 2026-12-04: `print()` reaches logcat in the release APK; the phone confirms in step 2) → fallback chain in step 9; worst case the summary is a screenshot plus a debug-build raw set, labelled.
- **gv-05 cannot hold 30 legal ropes** → S2 carries the 30-rope load; S1's actual rope count is recorded.
- **Mark overhead distorts B5 (0.1 ms)** → calibration gate (< 5 µs per mark); if exceeded, B5 is measured as the mean of 100-step batches with one mark pair per batch.
- **Thermal throttling after minutes, not seconds** → the 10-minute sustained run.
- **Budgets drift from evidence** → budgets change only by user decision citing an evidence folder; `summary.md` is the record.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| troop-marching-clashes.md | TR-marching-008 — AC-M43 [Device]: 600 pawns on 30 ropes on the target phone, phases 3–5 under 0.5 ms per step at 60 fps (target to confirm); OQ 9 | B3 with S1, `StepProfiler` boundaries 4→7, p99 worst of 3 runs; miss path to the deferred GDExtension ADR |
| rope-links.md | TR-rope-006 — AC31 [Device]: 15 keeps, 30 Active ropes, 300 pawns at 60 fps with Rope Links' own step cost under 0.2 ms (target to confirm); OQ 8 | B4 with S2 at 300 pawns; "own cost" defined by the attribution rule |
| touch-mouse-input.md | TR-input-008 — AC33 [Device]: Input processing for one step with 15 keeps and 30 cuttable ropes under 0.1 ms (target to confirm); OQ 11 | B5 with S2 (30 player ropes) and a scripted swipe every step; calibration gate for mark overhead |
| save-progress.md | TR-save-009 — AC22 [Device]: a full MVP profile write under 50 ms on the target phone (target to confirm); `write_time_target_ms` 50 | B9: 50 `flush()` calls with the full-profile fixture on `user://` via ADR-0005's storage, p95 gated, max and cold write reported |
| level-hud.md | TR-hud-002 — every pawn drawn at the 600 backstop; budget = AC-M43 plus the HUD's own draw cost, measured in the phone test (Edge Cases, "If pawn count is high"); OQ 5 | B1, B6, B7 with S1 and S2 at 600 pawns; MultiMesh vs `_draw()` comparison; culling rule only on a miss |

## Performance Implications
- **CPU**: Shipped builds: one null check per phase boundary (11 per step) and per presentation section; negligible. Perf builds: calibrated mark overhead, reported per run.
- **Memory**: Perf builds only: preallocated recorder arrays (≈ 3,600 × 11 ints for steps, 3,600 × 7 for frames per run, < 1 MB).
- **Load Time**: None in shipped builds.
- **Network**: None.

## Migration Plan

No existing code. The `StepProfiler` hook is written with ADR-0001's first `MatchSim` story;
the harness and fixtures with the P2 spike.

**Rollback plan**: The hook is optional and null in shipping; removing it is deleting one field
and the boundary calls. Budget numbers are revised in this ADR (with an evidence link), not
rolled back.

## Validation Criteria
- The P2 spike ran on a reference-class device with the protocol above, and `production/qa/evidence/perf/<date>-<device>/summary.md` exists with a verdict per budget B1–B9.
- Each budget is marked confirmed or revised (by the user) in this ADR, with the evidence path.
- A determinism test shows identical `SimEvent`s for a fixture with and without the profiler.
- `/perf-profile` reads the four `performance.*` keys from `project.yaml` (after the user approves adding them).
- We will know the method was right if a later run on a second class device lands within ±15% of the first on B2/B3, and if no Production device AC is reopened because the scenario under-loaded it.

## Related
- ADR-0001 (phases, `MatchContext`), ADR-0002 (injection and shipped wiring), ADR-0003 (screen load time, recorded only), ADR-0004 (fixtures through the loaders; load-time targets, recorded only), ADR-0005 (write protocol measured), ADR-0006 (pawn drawing choice settled on this evidence), ADR-0007 (Input step work), ADR-0011 (export pipeline and `perf` preset).
- `docs/architecture/architecture.md` § Minimum phone, § Technical Setup gate prerequisites (P1, P2), § Required ADRs ("Can defer to implementation": GDExtension port).
- GDDs: troop-marching-clashes.md (AC-M43, OQ 9), rope-links.md (AC31, OQ 8), touch-mouse-input.md (AC33, OQ 11), save-progress.md (AC22), level-hud.md (Edge Cases, OQ 5).

## Decisions taken (2026-12-03, user)

1. **Gating statistic for step and frame budgets** — (a) p99 over a 60 s window, worst of 3 runs, max recorded.
2. **Build for gating numbers** — (a) release-template `perf` preset with a `perf_probe` feature tag (preset listed in ADR-0011 § 1b).
3. **Scenario set** — (a) both S1 (gv-05) and S2 (15-keep fixture).
4. **Presentation CPU budget B6** — accepted as a target to confirm: ≤ 3.0 ms p99 per frame for `TableView` + `HudScreenLayer`; ADR-0006 cites it (pawn fill reported inside it, not gated).
5. **Save-write gate (B9)** — (a) p95 of 50 writes ≤ 50 ms, max reported.
6. **When to add `performance.*` keys to `project.yaml`** — (a) after the spike, with confirmed numbers.
