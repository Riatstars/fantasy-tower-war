# ADR-0001: Match Simulation — Fixed-Step Clock, Per-Step Order (Phase −1 … 7), Determinism and Struct-of-Arrays State

## Status

Proposed

> Who may move this to `Accepted`: the user, or `technical-director` on the user's explicit
> confirmation. **Acceptance conditions** (like ADR-0006): (1) the P2 phone spike has run on a
> device of the minimum-phone reference class (`architecture.md` § Minimum phone) and shows the
> GDScript struct-of-arrays sim within its step budget at 600 pawns on 30 ropes (TR-marching-008,
> ADR-0009 B2/B3), or this ADR is revised to name the GDExtension fallback for
> phases 3–5; (2) the AD-8 fixed-output test (first 16 `SeededStream.randf()` values, i.e. the first 16 engine `randi()` draws, for a fixed seed) gives
> identical values on Windows and on the phone; (3) ADR-0002's probes V1 (`process_priority`) and
> V2 (synchronous signal emission) pass on 4.7.2; (4) ADR-0007's assumptions A1–A5 are reconciled
> (§ Sibling ADRs below); (5) the user has answered the open sub-decisions — done 2026-12-03
> (§ Decisions taken).

## Date

2026-12-03 (drafted). Records AD-1, AD-7 and AD-8, decided 2026-12-02 by the user.

## Last Verified

2026-12-03 — against Godot 4.7.2 engine reference (`modules/core-platform.md`, P4 results) and the
20 Approved GDDs as of the match-layer consistency check of 2026-12-03.

## Decision Makers

User (AD-1, AD-7, AD-8 on 2026-12-02; Keep Levels F2 `prev` on 2026-12-03; sub-decisions 1–4 on 2026-12-03; the match-build hooks of ADR-0010 sub-decision 5 on 2026-12-03); technical-director (draft).

## Summary

The match must play out identically for the same level, seed and inputs on the same steps, on a
Helio G85-class phone, with six GDDs placing work in one shared per-step order. Decided: a
`MatchRunner` node drives an engine-free `MatchSim` (`RefCounted`) at a fixed 1/60 s step from its
own accumulator (≤ `max_steps_per_frame` per frame, no interpolation, pause = no step); each step
runs phases −1 … 7 in a fixed order with ordered direct calls, integer step timers, fixed
tie-breaks and one FIFO command queue; match state is held in packed struct-of-arrays; the only
randomness is the rival's `SeededStream` over the engine `RandomNumberGenerator`, locked by a
fixed-output test.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | Core (GDScript language, RNG, frame loop) |
| **Layer** | Core |
| **Knowledge Risk** | HIGH (4.5–4.7 post-cutoff; Core has no module page beyond `core-platform.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`; `docs/engine-reference/godot/modules/core-platform.md` (RandomNumberGenerator, Integers, Frame order); `docs/architecture/architecture.md` § Engine Knowledge Gap Summary and § Engine awareness (which cite `current-best-practices.md` 4.7 packed-array setter note and P4 report `verification/2026-12-03-p4/report.md`). `breaking-changes.md` and `deprecated-apis.md` were not re-read by this draft; their Core/GDScript rows are taken as summarised in architecture.md |
| **Post-Cutoff APIs Used** | `@abstract` (4.5, verified per architecture.md) for the Core-side interfaces; 4.7 typed-return override rule (explicit `return`); 4.7 packed-array element writes skip the property setter (sim arrays are plain members, no setters) |
| **Verification Required** | (V1) RNG fixed-output test: first 16 `SeededStream.randf()` (engine `randi()` / 2^32) for a fixed seed equal on Windows and Android (AD-8, P2). (V2) 600-pawn step cost on the reference phone (P2). (V3) `process_priority` order and synchronous signal emission (ADR-0002 V1, V2). (V4) verified 4.7.2 (engine check 2026-12-03) |

### Engine APIs used

| API | Version risk | Verified where |
|---|---|---|
| `RefCounted` for `MatchSim` and every sim system | LOW | Present in 4.3, unchanged 4.4–4.7 (architecture.md § API Boundaries) |
| `Node._process(delta)` in `MatchRunner` | LOW | Frame order verified: input flushed and delivered before `_process` (`core-platform.md` § Frame order, P4 U18) |
| `Node.process_priority` (frame bands, ADR-0002) | LOW | Verified 4.7.2 (engine check 2026-12-03; `core-platform.md` § Scene tree and signals) |
| Synchronous signal emission (`cut_swiped` handled before `emit` returns) | LOW | Verified 4.7.2 (engine check 2026-12-03); phase −1 → phase 0 same-step depends on it |
| `PackedInt32Array`, `PackedFloat64Array`, `PackedVector2Array`, `PackedByteArray` | LOW (4.7 setter change) | 4.7 element-write-skips-setter: `current-best-practices.md` via architecture.md:204 |
| `RandomNumberGenerator.seed`, `.randf()` | HIGH (NOT SOURCEABLE before P4) | PCG32, `randf()` consumes two 32-bit draws, `randi()` integer-exact on all platforms: `core-platform.md` § RandomNumberGenerator (P4 U3). `randf()` cross-platform equality is **not** stated there → fixed-output test on device (V1) |
| GDScript `int` 64-bit, silent wrap | — | `core-platform.md` § Integers (P4 U4). Not relied on (no counter approaches 2^63) |
| `Time.get_ticks_usec()` | LOW | P4 U15 verified. Used only for dropped-time logging and profiling, never inside sim rules |
| `sqrt()` (rope length `L`) | — | IEEE-754 correctly rounded; no engine-reference entry. `atan2` deliberately not used in rules (§ D-items, D6) |
| `round()` (Rival AI F1 only) | — | Verified 4.7.2: halves away from zero (2.5 → 3, −2.5 → −3), returns `float`; `roundi()` same as `int` |
| `physics/common/max_physics_steps_per_frame` | — | Not used; `core-platform.md` notes excess time is also removed from `_process` delta at 8 physics steps (133 ms), beyond our 4-step cap, so harmless |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (composition root, `MatchContext` injection, `SimEvents` channel, frame bands; Accepted before or together with this one, its Ordering Note); ADR-0004 (tuning and level records loaded and validated: M1–M7, I1–I3, K1–K4, R-rules, L1); ADR-0003 (pause flag `ScreenFlow.is_paused()`, `start_requested`/`match_quit`); ADR-0007 (shared: `PointerInput.step()` is phase −1, `HitTestProvider`) |
| **Enables** | ADR-0006 (`MatchView` and `SimEventKind` it draws); ADR-0009 (the step budget it measures); ADR-0010 (Core-side `UnitProvider`, `LaunchPolicy`, `RaceModifiers`, `ScoreKeeper` contracts, incl. the `on_match_built` hooks of Decision 12); ADR-0005 (`MatchSession`'s deciding-step recording sequence, TR-levelstate-004) |
| **Blocks** | Every Core match epic: Troop Generation, Keep Levels, Rope Links, Troop Marching & Clashes, Level State & Match Flow; Rival AI (Feature, runs in phase 1b) |
| **Ordering Note** | ADR-0001 and ADR-0007 share TR-input-003, TR-input-005, TR-rope-004 and AD-7; neither is Accepted until both agree (A1–A5 below). The P2 spike (needs P3's first Android export) gates acceptance |

## Context

### Problem Statement

Six match GDDs (Troop Generation, Keep Levels, Rope Links, Troop Marching & Clashes, Level State &
Match Flow, Rival AI) and Touch & Mouse Input each place work in one per-step order and depend on
its exact sequencing: same-step capture consequences, `seq` and `rope_id` orders, the deciding
step, the Armed start. Level State rule 11 and Rival AI AC21 require that the same level record,
seed and inputs on the same steps give the same outcome and `time`. The match-layer consistency
check (2026-12-03) found 0 contradictions but ~20 points where two faithful implementations would
differ. This ADR pins the clock, the order, the arithmetic and the state layout before any match
code is written.

### Constraints

- Engine-free, headless-testable sim (Architecture Principle 1); no `Node`, no wall clock in rules; no gameplay autoloads (AD-2).
- 600 pawns on 30 ropes on the minimum phone (Helio G85 class, Mali-G52, 60 Hz), GDScript first; GDExtension only if P2 fails (architecture.md § Can defer).
- All gameplay values data-driven (TR-cross-001); invariants checked at load (ADR-0004).
- No threads (architecture.md § Data Flow).
- The engine reference does not confirm cross-platform `randf()` equality or `atan2` reproducibility.

### Requirements

- Fixed `step_dt` = 1/60 s; game time never follows frame rate; pause advances nothing (Level State rule 10, Troop Marching rule 17).
- The per-step order of `troop-marching-clashes.md` § Per-step order, phases −1, 0, 1, 1b, 2–7, exactly.
- Same inputs on the same steps → same state, same `SimEvent`s, same `time` (TR-levelstate-006).
- Step cost targets (ADR-0009 B2–B5, targets to confirm in P2): whole step ≤ 2 ms (p99 per step, worst of 3 runs — ADR-0009 owns the statistic); phases 3–5 ≤ 0.5 ms at 600 pawns (AC-M43); Rope Links ≤ 0.2 ms (AC31); Input ≤ 0.1 ms.

## Decision

**1. Clock (AD-1).** `MatchRunner` (a `Node` in the Level scene, `process_priority` band 0 per
ADR-0002) keeps a float accumulator. Each frame: if `flow.is_paused()` (ADR-0003) or the sim is
Armed or Closed, it sets `acc = 0` and steps nothing (so no burst of catch-up steps follows a pause
or the Armed wait); otherwise `acc += delta`, then `while acc ≥ STEP_DT and n < max_steps_per_frame:
sim.step(); session.after_step(); acc −= STEP_DT; n += 1`. Time still in `acc` beyond the cap is
dropped (`acc = 0`) and logged with the dropped amount (rate-limited). `max_steps_per_frame` is data
(match tuning, default 4). No render interpolation: views draw the latest completed step. Open
Question 8 answered by AD-1 as written: `time` counts steps, so a phone that drops time plays the
match slower in wall time but its `time` (and any time-based star goal) is not penalised.

**2. Step numbering.** `step_index` S is the 0-based index of the step being run; step 0 is the
clock's first step (on an Armed level, the first step after the first tie is accepted), so Level
State F3's `start_step` is always 0. `clock_steps` is the number of completed clock steps: 0 before
step 0, S + 1 at the end of step S. So "timer reads 1 after step 0 and the first beat fires on step
149" (Troop Generation AC26) and "the first beat arrives when `clock_steps` reaches 150" (Level State
AC3/AC24) are the same event. `tied_step`, `last_flip`, rival due steps and `SimEvent.step` all use
S. After the deciding step D, end-delay ticks keep the numbering (D + 1, D + 2, …; Level State F4)
but run no phase.

**3. Per-step order.** `MatchSim.step()` in state Running:

| Phase | Call (owner) | Work and rules pinned here |
|---|---|---|
| pre | `MatchSim` | Clear `captured_this_step` flags. On S = 0 only: append `CLOCK_STARTED`, call `RivalAI.on_clock_started(0)` (first `rng()` draw: first think interval; Rival AI rule 3, Level State AC28) |
| −1 | `PointerInput.step()` (Input, AD-7) | Swipe test from the previous step's sample to the latest; `cut_swiped` → `MatchSession.on_cut_swiped` → `sim.queue_player()` appended to the **same** FIFO; origin-captured drag cancel (reads owners as phase 7 of S − 1 left them); trail. Changes no sim state |
| 0 | `RopeLinks.phase_input(S)` | Drain the whole FIFO in order (frame commands first, then this step's `cut_swiped`). Ties judged by `tie_legal` against ropes created earlier in this phase; `tied_step = S`; `rope_id` from the tie counter in application order. Cut Active → Cutting; cut Extending → Fading. Cut of a missing or non-cuttable rope: ignored, no event |
| 1 | `TroopGeneration.phase_beats()` | Each owned keep: `gen_timer += 1`; at `gen_interval_steps`: subtract it, apply F1 with the level from phase 6 of S − 1. Keep-id order |
| 1b | `RivalAI.phase_decide(S)` | Only when `S == due_step`. Cuts (rope-creation order), then ties (keeps by `troops` desc, lower id; candidates ascending id), **live**: each `tie`/`cut` changes the rope list the next `tie_legal` sees. Rival `rope_id`s follow phase 0's. Next think interval drawn last; `due_step = S + think_steps` |
| 2 | `RopeLinks.phase_sends(S)` | Ropes in ascending `rope_id`: advance integer timers (a rope tied this step, in phase 0 or 1b, does not advance: Active from S + 12, first pawn S + 30, then every 36 steps — sub-decision 2), launch due pawns via `Marching.launch()` (`unit_for` then `veteran_for_launch`, each launch takes next `seq`); then Cutting → Fading |
| 3 | `Marching.phase_march()` | Every Marching pawn, incl. those launched in phase 2: `marches += 1` |
| 4 | `Marching.phase_clashes()` | Keep pairs ascending (lower id, higher id); per matchup lead-vs-lead (largest `marches × speed`, ties lower `seq`) while the F4 test holds (exact form, D-item A4). `PAWN_CLASHED` order within one keep pair: the matchup whose lower-id→higher-id side has the lower owner id first (sub-decision 4) |
| 5 | `Marching.phase_arrivals()` | Pawns with `marches == arrive_marches`, keep id ascending; at each keep, its owner-at-phase-start side first, then others, each by `seq`. On capture `MatchSim` dispatches synchronously, in order: `TroopGeneration.on_captured` → `KeepLevels.on_captured` → `RopeLinks.on_captured` → `RivalAI.on_captured(keep, old, new, S)` → `ScoreKeeper.on_captured`; sets `captured_this_step[keep]`. Full allied keep: hops / backstop / `RopeLinks.ally_arrived_full` (sync) |
| 6 | `KeepLevels.phase_recompute()` → `RopeLinks.on_level_dropped()` | Keep-id order; keeps with `captured_this_step` skipped (level stays 1, no level event; next step uses `prev` 1 — Keep Levels F2 `prev` row, decided 2026-12-03). Drops cut newest ropes (F4) → Fading |
| 7 | `LevelState.phase_test(S)` | F1/F2 on the final state. On decision: `deciding_step = S`, append `MATCH_ENDING` then `MATCH_WON`/`MATCH_LOST`, `RivalAI.on_match_ending()`, state → Ending, `request_step = S + max(1, end_delay_steps)` |
| post | `MatchSim` | `step_index += 1` (so `clock_steps` = S + 1) |

In state Ending, `step()` runs **no phase**: it only advances the tick (`step_index += 1`) so
`MatchSession.after_step()` can request the overlay once the tick numbered `request_step` has run, i.e. when `step_index > request_step` (LSMF F4, AC15/AC16: tick D + 90 at baseline, D + 1 at `end_delay` 0); that tick appends `RESULT_REQUESTED` (LSMF event table). In Armed,
Closed, or after `discard()`, `step()` is a no-op (and the runner does not call it).

**3b. Profiler hook (ADR-0009).** `MatchContext.profiler` is optional: null in shipped wiring (`MatchSession` never sets it); only ADR-0009's harness builds a `MatchContext` with one. When it is not null, `step()` in Running calls `begin_step(S)` at its start (before `pre`), `mark(boundary)` after each phase in ADR-0009's boundary order (phase 6 twice: after `KeepLevels.phase_recompute()`, after `RopeLinks.on_level_dropped()`) and `end_step()` on return; Ending ticks call nothing. The sim never reads a clock itself (Guideline 1); the profiler never reads or changes sim state.

**4. Commands (one FIFO, D1).** `MatchSim` owns one `InputCommand` queue. Frame events
(`tie_released`, `cut_tapped`, keyboard) are appended when emitted during `frame_update()`
(band −100, before the runner); `cut_swiped` is appended during phase −1. Phase 0 applies the
queue in append order. While Armed, `queue_player()` judges ties on arrival until one passes
`tie_legal`; that one is marked pre-accepted (not judged again in step 0), the state becomes Running
with step 0 pending, and every later command is queued unjudged. During Ending and Closed,
`queue_player()` discards commands silently (Rope Links AC32g). Commands queued before a Pause stay
queued and apply on the first step after Resume (Level State edge case).

**5. Integer time.** Every duration the sim uses is an integer number of steps, converted from data
seconds **once**: global tuning at load, race-modified values (Factions) once at match build. Rope
age is `S − tied_step`, compared as integers (`≥ rope_min_age_steps`); the stall test is
`S − last_flip ≥ stall_time_steps`; `stall_periods = stall_steps / stall_time_steps` (integer
division). The GDD's named mode is kept per value — `round` for `gen_interval` (TG rule 1), the
rope times (RL R1), `rope_min_age`, `stall_time`; `ceil` for `end_delay` (LSMF F4) — applied after a snap to thousandths of a step, which removes
binary-inexact products: `q = round(x × 60 000)`, then `(q + 500) / 1000` for round and
`(q + 999) / 1000` for ceil in integer arithmetic; any value not within 0.001 step of an integer is
logged (sub-decision 1, decided 2026-12-03, user; 4.15 s → 249, 2.05 s → 123). Match time is integer: `time_tenths =
(clock_steps + 3) / 6` (integer division), `time = time_tenths / 10.0` only for display and Save
(LSMF F3); `elapsed_time()` uses the last completed step and freezes at D. Rival AI F1 is the one
runtime conversion: `think_steps = int(round(think_base × factor))` with
`think_base = 60.0 × think × ai_think_scale` computed at build (same left-to-right product as F1).

**6. Exact arithmetic where a rule compares floats.** Rope length `L = sqrt(dx² + dy²)` from keep
positions (integer-valued, IEEE `sqrt` is correctly rounded); `arrive_marches` from F1 with its ε,
computed once at launch. Pawn distance is never accumulated: `d = marches × speed × step_dt` only
for drawing. F4's meeting test is evaluated in its scaled form `marches_p × speed_p + marches_q ×
speed_q ≥ L × 60` (F4 multiplied by 60; no ε, equality holds as F4 states). F6 (`blocking_keep`) is
evaluated with integer-coordinate cross/dot products: in-cone ⇔ `dot > 0 ∧ |cross| ≤ tan(tol) ×
dot` (`tan(tol)` once at load), off-line ⇔ `cross² ≤ r² × |t − o|²`, nearer ⇔ squared distances;
equal distances → lower keep id (RL F6). One `RopeLinks.blocking_keep()` serves both the Input
preview (provider) and `tie_legal`, so they cannot disagree.

**7. Tie-breaks.** Equal distances or scores always resolve to the lower id: Input F1 nearest keep
and swipe crossing order (lower keep id / lower `rope_id`, ADR-0007, TMI :246), RL F6, Rival AI F3
argmax (edge case :194), lead pawn (lower `seq`, TMC). Storage order never decides anything
(AC-M14): pawn removal is swap-remove, so phases 4 and 5 group and sort by key (`seq`, keep id),
never by array index.

**8. Capture consequences are ordered synchronous calls, never signals or deferred calls** (TMC
rules 11–12, architecture §2). A second capture of the same keep in one step re-runs the same
calls; each is idempotent (timer 0, level 1, no outgoing rope left to cut) and the flag is a flag,
not a count. `relay_count(k)` is per keep and is **not** reset on capture (RL F3: reset only at
match start).

**9. Determinism (AD-8).** The only randomness is `SeededStream` (Foundation): engine
`RandomNumberGenerator`, `reseed(rival.seed)` at every match build, `randi()` only, mapped to [0, 1) as `randi() / 2^32` (never `randf()`, which can return exactly 1.0 (verified 4.7.2), nor
`randf_range`/`randfn`, which `core-platform.md` says may differ in the last bit across CPUs), drawn
only by Rival AI in the order of its rule 3. A fixed-output unit test asserts the first 16 `SeededStream.randf()` (and the underlying `randi()`)
values for a fixed seed; the same test runs on the phone in P2. If Windows and Android differ, the
fallback is our own integer generator on GDScript 64-bit `int` arithmetic (silent wrap
verified, P4 U4; AD-8's rejected alternative). The determinism contract is defined on **(LevelRecord, seed, the
`InputCommand`s applied in each step's phase 0)**; automated determinism tests feed commands per
step directly, bypassing Input. A replay from raw pointer input would also need Input's per-step
pointer samples (match-layer B-D8); that is ADR-0007's, not needed in UAT.

**10. Struct-of-arrays state.** `KeepTable`: `owner`, `troops`, `level`, `gen_timer`
(`PackedInt32Array`), `pos` (`PackedVector2Array`). `Marching`: `seq`, `owner`, `origin`,
`target`, `hp`, `strength`, `marches`, `arrive_marches`, `relays` (`PackedInt32Array`), `speed`,
`length` (`PackedFloat64Array`, so F1/F4 use the same doubles as the GDD math), `lane`
(`PackedVector2Array`), `size` (`PackedFloat32Array`, drawing only), `veteran`, `state`
(`PackedByteArray`), `kind` (index into the build's `UnitStats` table). Ropes: one small array set in
`RopeLinks` (≤ 45 live). Arrays are plain members (no setters; 4.7 note), preallocated at build to
`pawns_in_flight_max` + headroom and grown by doubling if a level exceeds it (sends are never
refused). `MatchView` exposes these arrays read-only to views; views must not write them.

**Fallen pawns** (Troop Marching States table, rule 15, AC-M35): a pawn whose `hp` reaches 0 in phase 4 gets `state` Fallen and its step in `fall_step` (`PackedInt32Array`); it no longer marches, clashes or arrives and is not counted by `pawns_in_flight`, `incoming` or `marching_strength`, but stays in the arrays until `Marching.phase_march()` removes it on step `fall_step + pawn_fade_steps` (round(`pawn_fade_time` × 60) = 54). A pawn lost to hops, backstop or no rope (`PAWN_LOST`) is removed on its step and is never Fallen. `PawnView` (architecture.md § API Boundaries: pos, owner, kind, size, veteran, facing) also reports each pawn's `state` (Marching | Fallen) and `fall_step`, so ADR-0006 draws the fade from `pawns()`. `pawns_in_flight_max` bounds Marching pawns only.

**11. Events.** Sim systems declare no signals; they append to `MatchSim`'s `SimEvents` buffer
(packed `SimEventBatch` per ADR-0002 sub-decision 3: `kind`, `step`, four `int` args). `MatchSession`
learns the deciding step and the request step through `after_step()` queries, not from `SimEvents`
(ADR-0002 sub-decision 2). An Armed-time `tie_refused` is raised outside any step: it is appended to
`SimEvents` with `step = -1` and drained the same frame like any other event (sub-decision 3); nothing
in Core reads it.

**12. Match build (with ADR-0010 sub-decision 5).** `LaunchPolicy` and `RaceModifiers` gain
`on_match_built(record: LevelRecord) -> void` (no-op UAT-1 defaults), beside the existing
`ScoreKeeper.on_match_built(level_id)`. `MatchSim.build()` calls the three in the order
`RaceModifiers` → `LaunchPolicy` → `ScoreKeeper`: `RaceModifiers.on_match_built(record)` and
`LaunchPolicy.on_match_built(record)` first, before any system is initialised (so `KeepLevels`
reads frozen races through `level_modifiers(owner)` and race-modified durations are converted once,
Decision 5), then `KeepTable` → `TroopGeneration` → `KeepLevels` → `RopeLinks` → `Marching` →
`RivalAI` reseed, and `ScoreKeeper.on_match_built(record.level_id)` last. All three run inside
`build()`, before step 0, never inside a step; `MatchContext` gains only the optional `profiler` (ADR-0009, Decision 3b).

### Architecture Diagram

```
Frame (input delivered before _process — core-platform.md § Frame order, P4 U18)
 band −100 AppRoot: pointer_input.frame_update() ──tie_released/cut_tapped/keys──► MatchSession ──► sim.queue_player()  [FIFO]
 band    0 MatchRunner: if paused/armed/closed: acc=0 else acc+=delta
              while acc ≥ 1/60 and n < max_steps_per_frame:
                 sim.step() ─────────────────────────────────────────────────────────────┐
                 session.after_step()  (deciding step → record+flush; request_step → overlay)
              excess dropped + logged
 band  100 LevelView: batch = sim.drain_events() → TableView, HudScreenLayer (read sim.view())
 band 1000 EndOfFrame: save.end_of_frame()

MatchSim.step()  (Running)                                                               │
 pre  clear captured flags; S=0: CLOCK_STARTED, RivalAI.on_clock_started                  ◄┘
 −1   PointerInput.step() ──cut_swiped──► MatchSession ──► same FIFO
  0   RopeLinks.phase_input     (FIFO in order; tie_legal live)
  1   TroopGeneration.phase_beats
 1b   RivalAI.phase_decide      (S == due_step; cuts then ties, live)
  2   RopeLinks.phase_sends ──► Marching.launch (UnitProvider.unit_for, LaunchPolicy.veteran_for_launch)
  3   Marching.phase_march
  4   Marching.phase_clashes
  5   Marching.phase_arrivals ──capture──► TG → KL → RL → RivalAI → ScoreKeeper (sync, ordered)
                               ──full ally──► RopeLinks.ally_arrived_full (sync) → relay launch
  6   KeepLevels.phase_recompute (skip captured) ──► RopeLinks.on_level_dropped
  7   LevelState.phase_test ──decision──► MATCH_ENDING, MATCH_WON/LOST; RivalAI.on_match_ending
 post step_index += 1
State: KeepTable / Marching / RopeLinks packed arrays ──read-only──► MatchView ──► views
```

### Key Interfaces

```gdscript
## Engine-free match simulation. Only MatchSession and MatchRunner hold it.
class_name MatchSim extends RefCounted
## Builds in order (Decision 12): RaceModifiers.on_match_built → LaunchPolicy.on_match_built →
## KeepTable → TroopGeneration → KeepLevels → RopeLinks → Marching → RivalAI reseed →
## ScoreKeeper.on_match_built; then enters &"armed" or &"running".
func build(record: LevelRecord, ctx: MatchContext) -> void
## Queues a player command. Armed: a tie is judged on arrival (tie_legal); Ending/Closed: discarded.
func queue_player(cmd: InputCommand) -> void
## Runs one step: phases −1..7 when Running; only advances the end-delay tick when Ending.
func step() -> void
## Read-only state of the latest completed step.
func view() -> MatchView
## Hands this frame's events to the single drainer (LevelView, ADR-0002) and clears the buffer.
func drain_events() -> SimEventBatch
## &"armed", &"running", &"ending", &"closed".
func state() -> StringName
## Index of the next step to run (== clock_steps); 0 before step 0.
func step_index() -> int
## Deciding step, or -1 before the match is decided.
func deciding_step() -> int
## Step on which the result overlay is due (Level State F4), or -1.
func request_step() -> int
## Level State F3 with the last completed step; 0.0 before step 0; frozen from the deciding step.
func elapsed_time() -> float
## Animation clock for views (ADR-0006 anim_step, fade_alpha): the last completed match step, 0 before step 0; frozen at the deciding step through Ending and Closed.
func anim_step() -> int
## Result record (outcome, level_id, stars filled by MatchSession, time) once decided; else null.
func result() -> MatchResult
## Marks Closed (after the overlay request).
func close() -> void
## Drops all state; step() becomes a no-op.
func discard() -> void

## Everything MatchSim may call, injected by MatchSession (ADR-0002). UAT-1 defaults in Core.
class_name MatchContext extends RefCounted
var tuning: MatchTuning              # loaded and validated by ADR-0004; durations already in steps
var input: PointerInput              # phase −1 (AD-7)
var rng: SeededStream                # reseeded at build from record.rival_seed
var units: UnitProvider              # unit_for(owner, level); default: baseline pawn
var launch: LaunchPolicy             # default: never veteran; on_match_built no-op
var race_mods: RaceModifiers         # default: identity; on_match_built no-op
var score: ScoreKeeper               # default: win_stars 1, no gold
var log: Log
var profiler: StepProfiler           # ADR-0009 per-phase timing hook (Decision 3b); optional, null in shipped wiring; timing only

## Match-build hooks on the Core army interfaces (Decision 12; ADR-0010 sub-decision 5).
## Only MatchSim.build() calls them, in this order. Other members as architecture.md § API Boundaries.
@abstract class_name RaceModifiers extends RefCounted
func on_match_built(record: LevelRecord) -> void    # new; UAT-1 default no-op (Factions freezes races)
@abstract class_name LaunchPolicy extends RefCounted
func on_match_built(record: LevelRecord) -> void    # new; UAT-1 default no-op (UnitCards snapshots levels)
@abstract class_name ScoreKeeper extends RefCounted
func on_match_built(level_id: String) -> void       # existing; StarsRewards resets its tracker

## Core-side unit lookup, called by Marching.launch() in phase 2. Keyed by OWNER, never race:
## the sim knows owners only. UAT-1 default: baseline pawn. The Feature implementation (UAT-2)
## resolves owner → race through the race frozen at match build (Factions.race_of(owner),
## ADR-0010) and returns UnitRoster.unit_for(race, level); UnitRoster's race-keyed signature is
## a Feature data lookup and is never called by the sim.
@abstract class_name UnitProvider extends RefCounted
@abstract func unit_for(owner: int, level: int) -> UnitStats

## Match tuning after load-time conversion. Every *_steps field is an int (Decision 5).
class_name MatchTuning extends RefCounted
var max_steps_per_frame: int         # default 4
var gen_interval_steps: int          # round(2.5 × 60) = 150
var rope_extend_steps: int           # 12
var first_send_steps: int            # 18
var send_interval_steps: int         # 36
var rope_fade_steps: int             # 54
var end_delay_steps: int             # ceil(1.5 × 60) = 90
var rope_min_age_steps: int          # 120
var stall_time_steps: int            # 2,700
var pawn_fade_steps: int             # round(0.9 × 60) = 54 (Troop Marching pawn_fade_time; Fallen pawns, Decision 10)
# … the remaining GDD knobs (troop_cap, gen_amount[], thresholds, relay_hops_max,
#   pawns_in_flight_max, capture_troops, rival weights) as typed fields; layout is ADR-0004's.

## A player command. kind: TIE (a=from, b=to) or CUT (a=rope_id, t = swipe fraction or -1).
class_name InputCommand extends RefCounted
enum Kind { TIE, CUT }
var kind: Kind
var a: int
var b: int
var t: float
var pre_accepted: bool               # the Armed tie accepted on arrival; not judged again in step 0

## Drives the clock (AD-1). Node in the Level scene, process_priority band 0 (ADR-0002).
class_name MatchRunner extends Node
func setup(sim: MatchSim, session: MatchSession, flow: ScreenFlow, tuning: MatchTuning, log: Log) -> void

## Rival randomness (AD-8). Foundation. Only Rival AI draws.
class_name SeededStream extends RefCounted
func reseed(seed: int) -> void
## Uniform in [0, 1): float(rng.randi()) / 4294967296.0 — exact, one 32-bit draw per call. Engine randf() is not used: it returns exactly 1.0 with probability 2^-26 (verified 4.7.2).
func randf() -> float

## One conversion helper, used only by loaders/build (never inside a step).
class_name StepTime extends RefCounted
static func round_steps(seconds: float) -> int   # thousandths snap, then integer round (sub-decision 1)
static func ceil_steps(seconds: float) -> int

## Kinds carried in SimEventBatch (ADR-0002). Args are ints; meaning per kind.
enum SimEventKind {
    CLOCK_STARTED,                 # —
    ROPE_TIED,                     # rope_id, origin, target, owner
    ROPE_CUT,                      # rope_id, reason (PLAYER, RIVAL, LEVEL_DROP, CAPTURE)
    TIE_REFUSED,                   # origin, target, reason (NOT_YOURS, SELF, BLOCKED, DUPLICATE, REVERSE, SLOTS), side
    PAWN_LAUNCHED, PAWN_RELAYED,   # seq, origin, target, owner
    PAWN_CLASHED,                  # x, y (table px, rounded midpoint), loss, keep-pair key
    KEEP_HIT, KEEP_REINFORCED,     # keep, amount, attacker/owner
    KEEP_CAPTURED,                 # keep, old_owner, new_owner
    LEVEL_ROSE, LEVEL_DROPPED,     # keep, old, new
    TROOPS_GAINED, KEEP_AT_CAP,    # keep, amount
    PAWN_LOST,                     # keep, seq, reason (HOPS, BACKSTOP, NO_ROPE)
    MATCH_ENDING, MATCH_WON, MATCH_LOST,
    RESULT_REQUESTED,              # — (the Ending tick numbered request_step)
}
```

Sim systems (`KeepTable`, `TroopGeneration`, `KeepLevels`, `RopeLinks`, `Marching`, `LevelState`,
`RivalAI`) keep the phase methods and queries of architecture.md § Module Ownership; phase methods
gain the step index where a rule reads it (`phase_input(step)`, `phase_decide(step)`,
`phase_sends(step)`, `phase_test(step)`, `on_captured(keep, old, new, step)` for Rival AI).

### Implementation Guidelines

1. `MatchSim` and every sim system must be `RefCounted`, must never extend `Node`, read `Time`, `OS`, `Engine` or any wall clock, or use `randf()`/`randi()` globals; Rival AI must draw only from the injected `SeededStream`.
2. Only `MatchSim.step()` may call phase methods, and it must call them in the order of Decision 3. Nothing outside the sim may write sim arrays; only Troop Generation and Marching write `troops`, only Keep Levels writes `level`.
3. Capture consequences must be ordered direct calls in the order TG → KL → RL → RivalAI → ScoreKeeper; sim systems must not declare signals, use `call_deferred`, or `await`.
4. Every timer must be an `int` step counter; durations must be converted from seconds once (load or build) through `StepTime`; rules must compare integers, never seconds.
5. F4 must use the scaled integer-times-speed form; F6 must use the cross/dot form; pawn distance must never be accumulated across steps.
6. Equal distances, scores and orders must resolve to the lower id (`keep`, `rope_id`, `seq`); no rule may depend on array index after a swap-remove.
7. Phase 0 must drain the single FIFO in append order; `cut_swiped` must reach it synchronously during phase −1.
8. The runner must not accumulate time while paused, Armed or Closed, must cap steps at `max_steps_per_frame` and must log dropped time.
9. `step()` in Ending must run no phase; Rival AI, generation, sends and marching must not advance after the deciding step.
10. Phase 6 must skip keeps captured this step and raise no level event for them.
11. Packed arrays must be plain members (no `set`/`get`), preallocated at build; the step must not allocate per pawn in steady state.
11b. `build()` must call `RaceModifiers.on_match_built` and `LaunchPolicy.on_match_built` before initialising any system and `ScoreKeeper.on_match_built` last (Decision 12); no hook may run inside a step.
12. Tests: one determinism test per AC that names it (LSMF AC22, RAI AC21/AC21b, RL AC32b, TMC AC-M14, AC-M46) run twice in one process and compare full `SimEventBatch` logs; the RNG fixed-output test lives in `tests/unit/seeded_stream/`.
13. Rule geometry (L, F4, F6) is computed on scalar int/float values read from the arrays, never with Vector2 methods (length, distance_to, dot, cross): official builds are single-precision and those methods round to float32 (Vector2(4097,0).dot(itself) = 16785408, verified 4.7.2).

## Alternatives Considered

### Alternative 1: Engine physics tick (`_physics_process`) as the match clock
- **Description**: Step the sim from `_physics_process` at 60 Hz; catch-up by `max_physics_steps_per_frame`.
- **Pros**: No accumulator code; the engine already caps catch-up.
- **Cons**: Couples the match to physics settings the game does not use; the catch-up limit is an engine setting (default 8) rather than match data; pause would need `SceneTree.paused` or per-node process modes, which AD-5 rejects.
- **Rejection Reason**: AD-1 (user, 2026-12-02).

### Alternative 2: One step per rendered frame
- **Description**: `step()` once per `_process`.
- **Pros**: Simplest; no dropped time.
- **Cons**: Game speed follows frame rate (30 fps halves speed, 120 Hz doubles it); `time` stops meaning seconds.
- **Rejection Reason**: AD-1.

### Alternative 3: Input step work inside phase 0, or after phase 7
- **Description**: Run the swipe test as part of phase 0, or at the end of the step.
- **Pros**: One phase fewer.
- **Cons**: Inside phase 0 there are two input sources to order inside one phase; after phase 7 every swipe cut lands one step late.
- **Rejection Reason**: AD-7 (user, 2026-12-02).

### Alternative 4: Our own integer PRNG
- **Description**: A small 64-bit integer generator in GDScript.
- **Pros**: Fully under our control.
- **Cons**: Code to maintain; relied on unverified `int` overflow (P4 has since verified silent 64-bit wrap).
- **Rejection Reason**: AD-8; kept as the fallback if the P2 golden values differ between Windows and Android.

### Alternative 5: One object per pawn (`RefCounted` or `Node2D`)
- **Description**: A `Pawn` object holding its fields; or one node per pawn.
- **Pros**: Readable code.
- **Cons**: 600 object dereferences and allocations per step in GDScript; nodes add 600 tree updates per frame.
- **Rejection Reason**: Struct-of-arrays is the architecture's stated layout (architecture.md § Module Ownership); the P2 spike tests it.

## Consequences

### Positive
- The whole match runs headless in unit tests, step by step, with exact assertions on step numbers.
- Every same-step ordering question raised by the match-layer check has one written answer.
- Pause, Armed and Ending fall out of one runner rule; no engine pause machinery.

### Negative
- Struct-of-arrays code is less readable than objects; the sort-by-key discipline (Guideline 6) must be enforced in review.
- On a phone that cannot hold 60 steps per second the match runs slower in wall time.
- Exact-arithmetic forms (F4, F6) differ in shape from the GDD text; each needs a test showing equality with the GDD's worked examples.

### Neutral
- Rendering never interpolates; at 60 Hz this is invisible, on 90/120 Hz displays some frames repeat the same step.

## Risks

- **GDScript too slow for 600 pawns** (AC-M43). Mitigation: P2 spike before acceptance; GDExtension port of phases 3–5 behind the same `Marching` interface (deferred ADR).
- **`SeededStream.randf()` (engine `randi()` / 2^32) differs between Windows and Android.** Mitigation: fixed-output test on both in P2; integer generator fallback.
- **Signal emission not synchronous** (breaks phase −1 → phase 0 same step). Mitigation: ADR-0002 V2 probe; fallback is `MatchSim` pulling `PointerInput`'s swipe results by a return value from `step()` (needs an ADR-0007 change).
- **Float guard in time conversion hides a real data error.** Mitigation: loader logs any value whose `x × 60` is not within 0.001 of an integer.
- **Death spiral at the cap.** If a step costs more than 1/60 s, the runner hits `max_steps_per_frame` every frame; dropped time is logged so P2 and playtests see it.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| troop-marching-clashes.md | **TR-marching-001** Per-step order phases −1…7 (+1b) at `step_dt` 1/60; no randomness (§ Per-step order, rule 17) | Decision 1, 3; Guideline 1–2 |
| troop-marching-clashes.md | **TR-marching-002** Pawn state and match-wide `seq` (rules 1, 3; § Per-step order `seq`) | Decision 10 arrays; `seq` taken at each launch in phase 2/5 order |
| troop-marching-clashes.md | **TR-marching-003** Lead-vs-lead per keep pair, linear (rules 6–8, F4, Step cost) | Phase 4; scaled F4 form (Decision 6); grouping by key |
| troop-marching-clashes.md | **TR-marching-004** Arrival order keep id, own side, `seq`; same-step capture consequences (rules 11–12) | Phase 5; Decision 8 |
| troop-marching-clashes.md | **TR-marching-005** `relay_hops_max`, backstop 600 logged (rule 13, F9) | Phase 5 order hops → backstop → `ally_arrived_full` |
| troop-marching-clashes.md | **TR-marching-006** Queries and events (rule 15) | `Marching` queries; `SimEventKind` |
| troop-marching-clashes.md | **TR-marching-007** `UnitStats`; `unit_for`, `veteran_for_launch` at send (rules 3, 16) | Phase 2 via injected `UnitProvider`, `LaunchPolicy` |
| troop-marching-clashes.md | **TR-marching-009** M1–M7 at load (§ Invariants) | Consumed from ADR-0004; `MatchTuning` is post-validation |
| troop-generation.md | **TR-troopgen-001** Beats every `gen_interval_steps`, cap (rules 1–4, F1) | Phase 1, integer timer (Decision 5) |
| troop-generation.md | **TR-troopgen-002** Timer reset on capture same step; nothing before `clock_started` (rules 5, 7; AC26) | Capture dispatch; no step while Armed; step numbering (Decision 2) |
| troop-generation.md | **TR-troopgen-003** Owns `owner`/`troops`; only Marching changes `troops` otherwise (rule 6) | `KeepTable` write rules (Guideline 2) |
| keep-levels.md | **TR-keeplevels-001** Hysteresis, recompute in phase 6 (rules 2–4, F2) | Phase 6; `prev` row on capture steps (decided 2026-12-03) |
| keep-levels.md | **TR-keeplevels-002** `max_ropes`; drops cut newest; capture reset without `level_dropped` (rules 5–7, F4) | Phase 6 → `on_level_dropped`; captured keeps skipped |
| keep-levels.md | **TR-keeplevels-003** Initial level from starting troops; `LevelModifiers` (rules 8, 10) | `build()` init order; `RaceModifiers` in `MatchContext`, `on_match_built` before `KeepLevels` initialises (Decision 12) |
| rope-links.md | **TR-rope-001** `tie_legal` refusals, F6 (rules 2–3, F1, F6) | One `blocking_keep()` in cross/dot form (Decision 6) |
| rope-links.md | **TR-rope-002** States; sends ascending `rope_id` (rules 4, 8; F2; Order within a step) | Phase 2; integer rope timers (Decision 5, sub-decision 2) |
| rope-links.md | **TR-rope-003** Relay via synchronous `ally_arrived_full` (rule 10, F3) | Phase 5 sync call; `relay_count` survives capture |
| rope-links.md | **TR-rope-004** (shared with ADR-0007) Provider every frame, Armed included (rule 9) | `RopeLinks` implements `HitTestProvider`; Extending part is step-derived (age / extend steps), consistent with no interpolation |
| rope-links.md | **TR-rope-005** Armed ties queued, applied in step 0 phase 0 in received order (Edge Cases :219; AC32e) | Decision 4 |
| level-state-match-flow.md | **TR-levelstate-001** States; build initialises in order (rules 1–2) | `build()` order; state machine in `MatchSim.state()` |
| level-state-match-flow.md | **TR-levelstate-002** Win/loss as phase 7 on final state (rule 3) | Phase 7 |
| level-state-match-flow.md | **TR-levelstate-003** `match_ending` then won/lost; freeze; `end_delay` ticks not counted while paused (rules 4, 6, F4) | Phase 7; Ending ticks (Decision 3); runner pause rule |
| level-state-match-flow.md | **TR-levelstate-005** `elapsed_time()`, F3 integer time (rule 5, F3) | Decision 5 |
| level-state-match-flow.md | **TR-levelstate-006** Determinism (rule 11) | Decisions 4–9; determinism tests (Guideline 12) |
| level-state-match-flow.md | **TR-levelstate-007** `start(level_id)` for all restarts; quit records nothing (rules 8–9) | `discard()` + `build()`; `MatchSession` owns the call |
| rival-ai.md | **TR-rival-001** Acts only through `tie`/`cut` (rule 1) | Rival holds `RopeLinks` verbs only; live `tie_legal` |
| rival-ai.md | **TR-rival-002** One seeded stream, reseeded per build, fixed draw order (rule 3) | `SeededStream` (Decision 9) |
| rival-ai.md | **TR-rival-003** Think timer in steps from `clock_started`; phase 1b; stops at `match_ending` (rules 4, 9; AC1) | `due_step`; pre-step `on_clock_started`; phase 7 `on_match_ending` |
| unit-cards-upgrades.md | **TR-cards-002** `veteran_for_launch` deterministic per send order (rule 10) | Called once per actual launch in phase 2 `rope_id` order; never for relays |
| touch-mouse-input.md | **TR-input-003** (shared with ADR-0007) Frame group / step group (rule 16) | Phase −1 placement; frame band −100 before the runner |
| touch-mouse-input.md | **TR-input-005** (shared with ADR-0007) Provider injected (rules 8, 14) | `MatchSession` registers `RopeLinks` at build, `null` at discard (A5) |

## Performance Implications

- **CPU**: Step targets (ADR-0009 B2–B5; p99 per step, worst of 3 runs; confirmed or revised in P2): ≤ 2 ms per step; phases 3–5 ≤ 0.5 ms at 600 pawns; Rope Links ≤ 0.2 ms; Input ≤ 0.1 ms. With `max_steps_per_frame` 4 the sim's worst frame is ~8 ms of the 16.6 ms frame; a normal 60 Hz frame runs one step.
- **Memory**: ~20 packed arrays × ~1,000 entries ≈ < 100 KB; `SimEventBatch` reused (ADR-0002).
- **Load Time**: Conversion and preallocation at match build: negligible.
- **Network**: None.

## Migration Plan

No code exists. Build order: `SeededStream` + fixed-output test → `KeepTable` + `TroopGeneration` + `KeepLevels` → `RopeLinks` → `Marching` → `LevelState` → `MatchSim` + `MatchRunner` → `RivalAI`. The P2 spike may build a throwaway `Marching` first.

**Rollback plan**: If GDScript misses the budget, port phases 3–5 to GDExtension behind `Marching`; nothing else changes. If `SeededStream.randf()` (engine `randi()`) differs across platforms, swap `SeededStream`'s implementation for the integer generator; golden values are re-recorded.

## Validation Criteria

- P2 on a reference-class phone: phases 3–5 within target at 600 pawns / 30 ropes; whole frame within 16.6 ms with the HUD drawing.
- RNG fixed-output test passes on Windows and Android with the same 16 values.
- Determinism tests: two runs of each scripted match produce byte-identical `SimEventBatch` logs (LSMF AC22, RAI AC21, RL AC32b, TMC AC-M14).
- Ordering tests: TG AC26 (beat on step 149), LSMF AC3/AC5/AC15/AC28, RAI AC1 (S + 292) and AC20 (2,700 vs 2,699), RL AC8 (S + 30, sub-decision 2), AC32d–f, TMC AC-M46, KL capture-step `prev` case.

## Related

- ADR-0002 (composition, `SimEventBatch`, frame bands, `after_step`), ADR-0003 (pause), ADR-0004 (tuning load), ADR-0006 (draws `MatchView`), ADR-0007 (input, provider), ADR-0009 (budgets), ADR-0010 (army interfaces).
- GDDs: troop-marching-clashes.md § Per-step order; level-state-match-flow.md rules 1–11, F3, F4; rope-links.md § Order within a step; troop-generation.md rules 1–9; keep-levels.md F2; rival-ai.md rules 3–9, F1, F4, F5; unit-cards-upgrades.md rule 10; touch-mouse-input.md rule 16.

## Match-layer determinism notes (D-items) — disposition

Reports: match-layer `A-tmc-tg-kl.md` (A), `B-rl-tmi.md` (B), `C-lsmf-rai.md` (C).

| D-item | Disposition | Rule / source |
|---|---|---|
| A1 Phase 6 and a keep captured this step | Settled | Per-step `captured_this_step` flag; F2 not applied, level 1, no level event, next `prev` 1 (keep-levels.md F2 `prev` row, user 2026-12-03) |
| A2 Synchronous `keep_captured` listeners | Settled | Ordered direct calls TG → KL → RL → RivalAI → ScoreKeeper inside phase 5, before the next arrival; deferred signals forbidden (TMC rules 11–12; architecture §2) |
| A3 Double capture in one step | Settled | Calls idempotent; flag not count (TMC edge case :278; LSMF :156) |
| A4 F4 meeting test without ε | Settled | Scaled form `m_p·v_p + m_q·v_q ≥ 60·L` — algebraically F4; `d` never accumulated (TMC F1 product form) |
| A5 `gen_interval_steps` rounding mode | Settled (sub-decision 1, decided 2026-12-03) | Mode `round` from TG rule 1; thousandths-of-a-step snap (Decision 5) |
| A6 `pawn_clashed` order within one keep pair | Settled (sub-decision 4, decided 2026-12-03) | Results independent; lower-owner-id side first (phase 4 row) |
| A7 Phase 6 event order | Settled | Keep-id order (keep-levels.md :176) |
| A8 Step index vs `clock_steps` | Settled | Decision 2 (TG AC26, LSMF AC3, F3) |
| B-D1 Phase 0 queue with two sources | Settled | One FIFO; frame events at emission, `cut_swiped` in phase −1 (TMC phase 0 row; AD-7) |
| B-D2 Does a rope tied on S tick in S's phase 2 | Settled (sub-decision 2, decided 2026-12-03) | No (first pawn S + 30, matches RL AC8's 10.0 → 10.5 s exactly) |
| B-D3 Integer rope timers | Settled | Decision 5 (RL F3 age in steps; R1 whole steps; TMC rule 17) |
| B-D4 Equal-distance tie-breaks in Input | Settled | Lower keep id / lower `rope_id` (TMI :246, RL F6; ADR-0007 Guidelines) |
| B-D5 Extending rope geometry in the provider | Settled | Step-derived fraction `age / rope_extend_steps` of the last completed step (RL rule 9 + AD-1 no interpolation); contract text is ADR-0007's |
| B-D6 F6 float boundary | Settled | Cross/dot form on integer coordinates; one function for preview and `tie_legal` (RL F6, rule 3) |
| B-D7 `relay_count` survives capture | Settled | Reset only at match start (RL F3 :133) |
| B-D8 Replay needs per-step pointer samples | Settled (scope) | Determinism contract defined on per-step `InputCommand`s; raw-pointer replay is ADR-0007's and not in UAT |
| C-D1 Integer match time | Settled | `(clock_steps + 3) / 6` integer division (LSMF F3, AC22b) |
| C-D2 Armed queue; where Armed `tie_refused` goes | Settled | Queue: Decision 4 (LSMF rule 2, RL :219, AC32e). Event: `SimEvents` with `step = -1` (sub-decision 3, decided 2026-12-03) |
| C-D3 Step-0 event order; rival due step | Settled | `CLOCK_STARTED` pre-step of step 0; first draw there; pass on `S_start + think_steps` (LSMF AC28; RAI rule 3, AC1) |
| C-D4 Rival pass live `tie_legal`; rival `rope_id` after phase 0's | Settled | RAI rule 6, edge case :192; RL AC32d third clause |
| C-D5 Seconds → steps conversion (1.1 × 60) | Settled (sub-decision 1, decided 2026-12-03) | Convert once; thousandths-of-a-step snap; rope age and stall compared as integers |
| C-D6 SeededStream scope; F3 equal scores | Settled | AD-8; RAI rule 3; lower keep id (RAI :194) |
| C-D7 Capture vs pass same step | Settled | `RivalAI.on_captured(keep, old, new, S)` in phase 5 dispatch; `S − last_flip ≥ stall_time_steps` (RAI :205, AC20) |

## Sibling ADRs — consistency

- **ADR-0007 assumptions.** **A1 confirmed**: `MatchSim.step()` calls `PointerInput.step()` as phase −1 on every Running step, step 0 included, and never otherwise (Ending ticks run no phase). **A2 confirmed**: `cut_swiped` reaches `queue_player()` synchronously and is applied in the same step's phase 0 after commands already queued, in emission order (depends on ADR-0002 V2). **A3 confirmed with a clarification**: no *match step* (no phase) runs while Armed, paused or Ending, and the frame group still runs; during Ending the runner still calls `step()` to count end-delay ticks, which runs no phase. **A4 confirmed**: `AppRoot` band −100 calls `frame_update()` before `MatchRunner` (band 0), per ADR-0002 sub-decision 1. **A5 confirmed**: `MatchSession` sets `RopeLinks` as provider at build and `null` on discard.
- **ADR-0002 sub-decisions.** Agree with all three: frame bands (1), `match_session.after_step()` after each `step()` reading `deciding_step()`/`request_step()` (2), packed reused `SimEventBatch` (3); single drain by `LevelView`. This ADR supplies the `SimEventKind` list and the queries ADR-0002 G8 asked for.
- **ADR-0003.** Agree: pause = `ScreenFlow.is_paused()`; the runner does not step and does not accumulate while paused.

## Gaps found in architecture.md (reported, not changed)

1. `architecture.md:519` `step()` "no-op unless Running" leaves nobody counting Level State F4's end-delay ticks, which "keep their step numbering" and are not counted while paused (LSMF rule 6, F4). This ADR: `step()` in Ending advances the tick only.
2. `architecture.md:521` `drain_events() -> Array[SimEvent]` vs ADR-0002's `SimEventBatch`; this ADR follows ADR-0002.
3. `architecture.md:247`/`:516–524` `LevelState`/`MatchSim` expose no `deciding_step`/`request_step`/`step_index`/`result`; added here for `after_step()` (ADR-0002 G8).
4. `architecture.md:548` `ScoreKeeper.on_captured` and the Rival's `on_captured` carry no step; Rival AI rule 8 needs the step (`last_flip`). Added for Rival AI only.
5. `architecture.md:312` data flow §1 "drain SimEvents" by two views (ADR-0002 G9; settled there).
6. `architecture.md:517` `MatchContext` lists `PointerInput` but not `SeededStream` or `Log`; added.
7. `architecture.md` § API Boundaries has no `on_match_built` on `LaunchPolicy`/`RaceModifiers` (ADR-0010 sub-decision 5); added in Decision 12.

## Decisions taken (2026-12-03, user)

1. **Seconds → steps conversion guard** — (b) snap to thousandths of a step, then the GDD's named mode in integers; log any value not within 0.001 step of an integer (Decision 5).
2. **Rope timers on the tie step** — (a) a rope tied in step S does not advance in S's phase 2: Active from S + 12, first pawn S + 30, then every 36 steps (Decision 3, phase 2).
3. **Where an Armed-time `tie_refused` goes** — (a) appended to `SimEvents` with `step = -1`, drained the same frame (Decision 11).
4. **`pawn_clashed` order inside one keep pair** — (a) the matchup whose lower-id→higher-id side has the lower owner id first (Decision 3, phase 4).
5. **Match-build hooks (ADR-0010 sub-decision 5, owned here)** — (a) `on_match_built(record: LevelRecord)` on `LaunchPolicy` and `RaceModifiers`, called RaceModifiers → LaunchPolicy → ScoreKeeper at match build (Decision 12).

Note for the main session: skill step 5.5 (engine-specialist validation by `godot-specialist`) was not run — this drafting agent has no Agent tool. TD-ADR skipped (lean mode).
