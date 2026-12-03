# ADR-0010: Army-layer service contracts

## Status
Proposed

## Date
2026-12-03

## Last Verified
2026-12-03

## Decision Makers
User (AD-2, AD-4 and the 2026-12-02 migration-notice decision; sub-decisions 1–9, the shared message payload and the init order, 2026-12-03 — see § Decisions taken); technical-director (this draft). Engine-specialist validation and TD-ADR not run on this draft (lean review mode; the main session runs the godot-specialist check).

## Summary
The UAT-2 army layer (the `Wallet`, `UnitCards`, `RaceCollection` and `StarsRewards` services, plus `Factions` at match build) needs a single contract for its typed calls and signals, the content of its four named save blocks, how each owner validates and converts numbers in its own block, the `profile_reset` re-read, and the four migration steps with their grant notes. Decided: each service is an injected `RefCounted` owning exactly one block (`wallet`, `cards`, `collection`, `stars`). It reads and normalises that block itself at launch and on `profile_reset`, reports a fresh copy on every change, and registers one pure migration step (v1→v2 `wallet`, v2→v3 `cards`, v3→v4 `collection`, v4→v5 `stars`). Only the `stars` step grants anything, and it reports the amounts it actually added through `ctx.add_grant()`. Refusals return `StringName` reasons, and the economy invariants E1–E5 (with Faction Collection C1 as a log-only check) run once the campaign has loaded.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2-stable) |
| **Domain** | Core (GDScript services, data, save blocks) |
| **Layer** | Feature (the army layer, UAT-2; `Wallet`/`EconomyData` sit in Core per the System Layer Map, and this ADR fixes their contract too) |
| **Knowledge Risk** | LOW for the APIs used here (plain GDScript, `RefCounted`, typed signals, `Dictionary`, `Callable`); the engine version overall is HIGH (VERSION.md), so the two post-cutoff items below are cited from the reference |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/core-platform.md` (JSON, Integers), `verification/2026-12-03-p4/report.md` (U2) |
| **Post-Cutoff APIs Used** | `@abstract` classes/methods (4.5, `breaking-changes.md:68`), used by the Core interfaces these services implement. Variadic `func(...args)` signal spies in tests (4.5, `breaking-changes.md:67`) |
| **Verification Required** | (1) A loaded block number is `float` and must be normalised (verified, `core-platform.md:13`). A unit test round-trips each block through `JSON.stringify` → `JSON.new().parse()` and asserts the result is identical after normalisation. (2) Callable.bind() on a static function: verified headless on 4.7.2 (engine check 2026-12-03) — bound data is appended after the call's (profile, ctx) arguments |

### Engine APIs used

| API | Version risk | Verified where |
|---|---|---|
| `class_name X extends RefCounted`, typed `signal s(a: T)`, `s.emit()`, `s.connect(callable)` | LOW (4.0) | `deprecated-apis.md:28` (callable connects) |
| `@abstract class` / `@abstract func` (the Core interfaces `LaunchPolicy`, `RaceModifiers`, `ScoreKeeper`) | HIGH (4.5) | `breaking-changes.md:68`, `current-best-practices.md:32` |
| JSON numbers parse as `float`; `int` stringifies as `3`, int-valued float as `3.0` | LOW, behaviour verified | `modules/core-platform.md:13-14` |
| `int` 64-bit, silent wrap | verified | `modules/core-platform.md:23` (values stay ≤ 999,999 by `balance_cap`) |
| `Callable.bind()` on a static func (`Owner.migrate_vX_vY.bind(data)`) | LOW (4.0) | verified 4.7.2: bound args are appended after the call args |
| `floori()`, `roundi()`, `is_finite()` | LOW (4.0) | verified 4.7.2. `floori`/`int()` of INF, NaN or a value beyond int64 returns INT64_MIN on Windows (platform-dependent: undefined in C++) — the reader checks `is_finite` and clamps before converting |
| Typed `Dictionary[K, V]` (4.4) | — | **Not used**: not in the engine reference; plain `Dictionary` with doc comments instead |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (composition root, constructor injection, `profile_reset` wiring, `Services` record), ADR-0005 (named blocks stored opaque and replaced, `report_block`/`block`, `MigrationContext`, `ctx.add_grant()`, `register_migration`, owners normalising their own numbers), ADR-0004 (tuning files `currencies_economy.json`, `unit_cards.json`, `factions.json`, `unit_roster.json`, `stars_rewards.json`, `faction_collection.json`, the shipped baseline copies, `DataReport`/`DataPolicy`), ADR-0001 (the Core interfaces `LaunchPolicy`, `RaceModifiers`, `ScoreKeeper`, owner ids, the match-build order) |
| **Enables** | None of ADR-0001…0011. It unlocks the UAT-2 epics |
| **Blocks** | Every UAT-2 story: Currencies & Economy, Stars & Rewards (UAT-2 scoring), Unit Cards & Upgrades, Faction Collection & Unlocks, Factions at match build, Collection & Upgrade Screens, the Win overlay's UAT-2 lines (Menus & Screens) |
| **Ordering Note** | Not critical at `workflow: standard`; required "before the first UAT-2 story" (architecture.md § Required ADRs, item 10). Sub-decision 5 (decided 2026-12-03, user) adds `on_match_built` to ADR-0001's Core interfaces `LaunchPolicy` and `RaceModifiers`; ADR-0001 must carry it before it is Accepted, or have it appended |

## Context

### Problem Statement
Four UAT-2 systems each own a named block in the progress file, call each other in a fixed direction, and feed the match through Core interfaces. architecture.md lists their names, and AD-4 fixes the migration order. Four things are still unfixed: the exact signatures, where architecture.md and the Approved GDDs disagree (ADR-0002 gap G1); the block shapes Save has to count inside (the `stars` held-goals check); the number conversion ADR-0005 hands to owners; and the init order of the economy checks, which need the loaded campaign (ADR-0002 gap G4). Faction Collection OQ7 (second half) also asks whether its invariant C1 moves into the economy loader. These must be settled before the first UAT-2 story, or each story invents its own version.

### Current State
UAT-1 ships schema v1 with `blocks: {}` and Core defaults for every army interface (`LaunchPolicy` never veteran, `RaceModifiers` identity, `ScoreKeeper` one star, no gold). No army code exists.

### Constraints
- AD-2: no autoloads; each service receives only the collaborators its GDD's direction rule allows; typed synchronous signals; no event bus.
- AD-4 / ADR-0005: blocks are opaque to Save and replaced, not merged. Steps are pure (no live service, no event, no `add_currency`, no `report_block`, no clock), run on a deep copy, and report grants only through `ctx.add_grant(gold, diamonds)`.
- JSON numbers load as `float` (verified). Save normalises only its own fields; each owner normalises its block.
- Every amount, price, level cap and table is data (TR-cross-001). The GDDs are Approved and are not edited here.

### Requirements
- Purchases are one write: the spend and the thing bought are reported in the same frame (Currencies & Economy rule 9).
- An old UAT-1 save is re-scored once, each grant is paid once, and the "progress updated" message never names more than the counters show.
- Delete progress resets all four working copies before the Title shows, with no change events.
- `veteran_for_launch` is deterministic, O(1) per launch, inside the sim step budget (ADR-0009).

## Decision

**Shape.** Five Feature/Core services, each a `RefCounted` built once by `AppRoot`/`Composition` (ADR-0002) with constructor-injected collaborators:

| Service | Layer | Owns (block) | Calls (direction rule) | Implements |
|---|---|---|---|---|
| `Wallet` | Core | `wallet` | `SaveService` only; lookups delegate to its `EconomyData` record | — |
| `RaceCollection` | Feature | `collection` | `Wallet`, `SaveService`; reads the `RaceTable` data record | — |
| `UnitCards` | Feature | `cards` | `Wallet`, `SaveService`, `RaceCollection.is_owned`; reads the `UnitRoster` kinds and its `UnitCardsTuning` | `LaunchPolicy` |
| `StarsRewards` | Feature | `stars` | `Wallet`, `SaveService` (getters, `report_block`), `CampaignData` | `ScoreKeeper` |
| `Factions` | Feature | none | `RaceCollection.active_race()`; reads `RaceTable` | `RaceModifiers` |

`RaceCollection` reads the validated race list from the `RaceTable` data record (ADR-0004's `factions.json` output), not from the `Factions` service. This breaks the construction cycle architecture.md's Module Ownership table implies (Factions → RaceCollection → Factions) (decided 2026-12-03, user, sub-decision 6).

**Refusals are `StringName` reasons** (`&"ok"` or a named refusal), the pattern `RopeLinks.tie_legal` already uses. The GDDs name the reasons (Currencies & Economy rule 7 `short`/`invalid`; Unit Cards rule 4 `unknown`/`locked`/`max`/`short`/`invalid`; Faction Collection rule 5 `unknown`/`owned`/`no_price`/`short`). This replaces architecture.md's `bool` returns (decided 2026-12-03, user, sub-decisions 1–2).

**The wallet (settles ADR-0002 G1).** These follow Currencies & Economy, which is Approved and whose ACs test them:
- `currency_changed(currency, balance, delta)` carries the change (rule 13; AC2 `currency_changed(gold, 110, +110)`, AC4 `−100`, AC7 `+50` at the cap).
- `add_currency(currency, amount) -> bool` has no `reason` parameter (rule 6 has none, and AC8 lists the public calls exactly). It is `true` for ok, including an add cut or fully absorbed by `balance_cap` (rule 8).
- `spend_currency(currency, cost) -> StringName` returns `&"ok"`, `&"short"` or `&"invalid"` (rule 7).
- `balance()` is computed as earned − spent and is never stored.
- The five lookups delegate to `EconomyData` and return `EconomyData.NONE` (−1) for "none". Callers must treat `NONE` as "no reward / no purchase", never as 0 (Edge Cases; decided 2026-12-03, user, sub-decision 3).

**Events fire synchronously during the call, after the state change and the `report_block`**, so a listener that reads back sees the new state. Inside a purchase the order is: `spend_currency` → `currency_changed` → the buyer applies the purchase → `report_block` → `card_upgraded` / `race_unlocked`. The screen redraws on each event (Collection & Upgrade Screens rule 14), so the transient state between the two events is never left on screen.

**Named blocks (content owned here, stored opaque by Save).** Keys are `String`. Every integer is written as `int`, and arrays are written in ascending order, so the file is deterministic.

| Block | Shape (JSON) | Load normalisation by the owner (logged, never damage) |
|---|---|---|
| `wallet` | `{"gold_earned": 0, "gold_spent": 0, "diamonds_earned": 0, "diamonds_spent": 0}` | Each total: non-number or non-finite (`is_finite`; JSON 1e400 parses to inf) → 0; negative → 0; above 2^53 → 2^53; fraction → `floori`. Then spent > earned → spent = earned; earned > spent + `balance_cap` → earned = spent + `balance_cap` (rule 12, AC21) |
| `cards` | `{"<card_id>": level, …}`, only cards above level 1 (Unit Cards rule 15) | Non-number, not whole or < 1 → entry dropped (level 1). Above `card_level_max` → lowered. Unknown card id → kept and ignored |
| `collection` | `{"unlocked": ["beast", …], "active": "human"}` | `unlocked` not an array → `[]`; non-string entries dropped; unknown ids kept (rule 11). `active` not a loaded, owned race → `human` (rule 11) |
| `stars` | `{"<level_id>": ["time", "win", …], …}` (held goal names per level; decided 2026-12-03, user, sub-decision 7) | `win` restored on a `beaten` level lacking it; goals cleared on a level that is not `beaten`; unknown goal names kept; non-string entries dropped (rule 9) |

Each owner has one pure static normaliser, `normalise(raw: Dictionary, …) -> BlockLoad` (the corrected data plus a list of corrections). Its working copy holds typed values: `int`, and `StringName` for ids. When it reads its block, the owner calls `report_block` with the corrected copy **only if a correction was made**. A block that is absent (`{}`) becomes the defaults in memory, is not reported, and logs one info line (decided 2026-12-03, user, sub-decision 8). Each report is a **newly built** `Dictionary`; an owner never keeps or mutates a dictionary it has reported or received from `block()`.

**Reading and re-reading.** Each owner has `load_block()`, which `AppRoot` calls at init step 7 (ADR-0002 order: `Wallet`, `UnitCards`, `RaceCollection`, `StarsRewards`; no owner's check depends on another's block). Each also has `on_profile_reset()`, which `AppRoot` connects to `SaveService.profile_reset` (ADR-0002) and which runs the same read. After a reset every block reads `{}`, so the defaults apply. A reset raises **no** `currency_changed`, `card_upgraded`, `race_unlocked` or `active_race_changed` (Currencies & Economy rule 14, Faction Collection rule 17). `StarsRewards` also drops its win report and returns to Idle. In a Read-only session nothing differs for owners: Save merges reports in memory and never writes (Save rule 9).

**Migration steps (AD-4 numbering; answers Faction Collection OQ7 first half: its step ends at v4).** Each is a `static func` on its owner, bound with `Callable.bind()` to read-only data and registered at init step 5 in ascending order:

| Step | Registered by | Bound data | Body (on the copy) | Grant note |
|---|---|---|---|---|
| v1→v2 | `Wallet` | none | If `blocks.wallet` is absent, create the four zero totals | none |
| v2→v3 | `UnitCards` | none | If `blocks.cards` is absent, create `{}` | none |
| v3→v4 | `RaceCollection` | none | If `blocks.collection` is absent, create `{"unlocked": [], "active": "human"}` | none |
| v4→v5 | `StarsRewards` | `StarsMigrationData` (per known level: `star_time` in tenths or −1, region id; `EconomyData` lookups; `balance_cap`; goal names) | See below | `ctx.add_grant(gold_added, diamonds_added)` |

The v4→v5 body (Stars & Rewards rule 10) runs in this order. Every whole number it reads from the copy (the `wallet` totals) goes through the same whole-number reader the owners use; `best_time` is read as a number that must be finite and ≥ 0, otherwise the level gets no `time` goal (rule 10's checks have not run on the copy yet).
1. For each level in `levels` that is `beaten` and known to this build, the held goals are `win`, plus `time` when the level has a `star_time` and its stored best time is ≤ it. The comparison is done in integer tenths: `roundi(best_time × 10) ≤ star_time_tenths` (decided 2026-12-03, user, sub-decision 9). `clean` is never given, and unknown levels are skipped.
2. Set that level's `best_stars` to the count of its held goals.
3. Write `blocks.stars`.
4. `gold` = Σ `star_gold(level)` over the goals given, using each level's present region. `diamonds` = Σ `region_diamonds(r)` over the conquered regions this build knows, skipping `NONE` and 0.
5. Add each to the copy's `blocks.wallet` earned total, cut to fit `balance_cap` (`added = max(0, min(amount, cap − balance))`), and call `ctx.add_grant(gold_added, diamonds_added)` with the amounts **actually added**. Currencies & Economy rule 12 and Save rule 14 require this, so the message never promises more than the counters show.

If `blocks.stars` already exists, the step changes nothing and grants nothing. A copy whose `levels` or `blocks` is not a `Dictionary` → `ctx.fail("…")`, and Save treats the file as damaged. Save sums the notes and, after the first successful write of the migrated profile, raises the one-time message in the shared payload shape (ADR-0005; decided 2026-12-03, user); nothing is raised when both sums are 0 or in a Read-only session. This settles architecture.md Open Question 6: X and Y are computed by the v4→v5 step after the cap, and the wording and key choice are ADR-0005's. Worked example (Save AC36): gv-01 beaten at 95.0 s and gv-02 at 140.0 s, both with `star_time` 120.0, and `gv` conquered → gold 100 × 2 + 100 × 1 = 300, diamonds 50 → `message_raised(&"progress_updated", {text_key: &"msg_progress_updated", args: {gold: 300, diamonds: 50}})`.

**Economy invariants and their order (settles ADR-0002 G4; step numbers are ADR-0002's init list, which owns the order).** Init step 3 parses and types `currencies_economy.json` and its shipped baseline copy (`JsonReader` types only; no value is repaired one by one, Currencies & Economy rule 11). After `CampaignData.load_all()` (step 4), `AppRoot` builds `EconomyFacts`, a Core value record that lets Core never import Feature. It holds: each loaded level's region and that region's `order`; the levels per region; the regions with levels; the first level in campaign order; the loaded `diamonds` race ids (from `RaceTable`); and each card id's tier (from the roster). Then, in this order:
1. **`EconomyData.validate(facts, report)`** checks E3, E1, E2, E4, E5 and reports every breach, one finding per invariant. A finding repaired in LENIENT mode replaces the whole table with the baseline, keeps any extra `race_cost` in 1–1,000, then re-checks E4/E5 and only logs them (AC17, AC17b).
2. **Faction Collection C1**, `RaceCollection.check_c1(economy, facts, report)`: one ERROR finding with `repair: ""` (dev stop; shipped logs and changes no price). It is **kept as Faction Collection's log-only check, run here, immediately after E1–E5** (decided 2026-12-03, user, sub-decision 4; Faction Collection OQ7 second half).
3. **Unit Cards C1–C4** against the roster: shipped repair as its GDD says. In findings these are named `UC-C1…UC-C4` so they cannot be confused with Faction Collection's `FC-C1`.

Only then are the services constructed and the `stars` step bound (step 5). So the step sees the final table, and the step and the live wallet read identical amounts.

**Match build.** `Factions` freezes `race_of(player)` = `RaceCollection.active_race()` and `race_of(rival)` = `LevelRecord.rival_race` (already resolved level → region → `human` by ADR-0004; an id not in `RaceTable` → `human`, logged). `UnitCards` snapshots the card levels of every kind into a per-match array and zeroes the per-owner, per-kind counters. `StarsRewards` resets `keeps_lost`. All three need a build call. `ScoreKeeper.on_match_built(level_id)` exists, but `LaunchPolicy` and `RaceModifiers` have none. This ADR adds `on_match_built(record: LevelRecord) -> void` on both, with no-op UAT-1 defaults, called by `MatchSim.build` in this order: `RaceModifiers` → `LaunchPolicy` → `ScoreKeeper` (decided 2026-12-03, user, sub-decision 5; the interfaces are owned by ADR-0001). `StarsRewards` counts `keeps_lost` from the ordered call `ScoreKeeper.on_captured` (ADR-0002), not from `SimEvents`.

### Architecture Diagram

```
                 views (CollectionScreen, Win overlay, WorldMapView) ── self-connect to signals, call requests
                       │ unlock / set_active / upgrade_card / balance / win_report / score_conquest
 Feature ┌─────────────┴───────────────────────────────────────────────────────────────────┐
         │ RaceCollection ◄──is_owned── UnitCards (LaunchPolicy)     StarsRewards (ScoreKeeper)
         │   │ ▲ active_race                │                               │
         │   │ └──────────── Factions (RaceModifiers)                       │
         │   │  reads RaceTable          reads UnitRoster, UnitCardsTuning  reads CampaignData
         └───┼──────────────────────────────┼───────────────────────────────┼──────────────────┘
             │ spend(diamonds)              │ spend(gold)                   │ add(gold / diamonds)
 Core        └──────────────────────────────┴──────────► Wallet ◄──────────┘   lookups → EconomyData (+EconomyFacts)
                                                          │ report_block(&"wallet")
 Foundation  every owner: block(name) / report_block(name) ──► SaveService ──profile_reset──► 4 owners.on_profile_reset()
             registered pure steps: v1→2 wallet · v2→3 cards · v3→4 collection · v4→5 stars (ctx.add_grant)
```

### Key Interfaces

```gdscript
## Economy amounts and prices, validated against EconomyFacts at init (E3, E1, E2, E4, E5).
## Pure data: shared by Wallet (live lookups) and the v4→v5 migration step (bound copy).
class_name EconomyData extends RefCounted
const NONE := -1
## Parses the file and its shipped baseline; types only (ADR-0004 JsonReader).
static func from_documents(doc: DataDocument, baseline: DataDocument, report: DataReport) -> EconomyData
## Checks E3, E1, E2, E4, E5 in that order; one finding per breach; repairs = whole-table baseline.
func validate(facts: EconomyFacts, report: DataReport) -> void
func balance_cap() -> int
func star_gold(level_id: String) -> int                         # NONE if the level is not loaded
func win_gold(level_id: String) -> int
func region_diamonds(region_id: String) -> int
func card_upgrade_cost(card_id: StringName, to_level: int) -> int  # NONE outside 2..card_level_max
func race_unlock_cost(race_id: StringName) -> int

## Campaign/race/roster facts the economy reads, built by AppRoot after CampaignData.load_all().
class_name EconomyFacts extends RefCounted
var level_region: Dictionary          # String level_id -> String region_id
var region_order: Dictionary          # String region_id -> int order
var levels_per_region: Dictionary     # String region_id -> int
var first_level_id: String            # first level in campaign order, "" if none
var diamond_race_ids: Array[StringName]
var card_tier: Dictionary             # StringName card_id -> int tier 1..3

## The wallet: four totals, one block. Calls SaveService only.
class_name Wallet extends RefCounted
## Raised after an add or spend that changed a total; delta > 0 add, < 0 spend.
signal currency_changed(currency: StringName, balance: int, delta: int)
func _init(save: SaveService, economy: EconomyData, log: Log) -> void
func balance(currency: StringName) -> int
## Adds to earned, cut at balance_cap. False (logged, no event) for a bad currency or amount < 1 / not whole.
func add_currency(currency: StringName, amount: int) -> bool
func can_afford(currency: StringName, cost: int) -> bool
## All or nothing: &"ok", &"short", &"invalid".
func spend_currency(currency: StringName, cost: int) -> StringName
func star_gold(level_id: String) -> int
func win_gold(level_id: String) -> int
func region_diamonds(region_id: String) -> int
func card_upgrade_cost(card_id: StringName, to_level: int) -> int
func race_unlock_cost(race_id: StringName) -> int
func load_block() -> void
func on_profile_reset() -> void
## v1→v2. Pure.
static func migrate_v1_v2(profile: Dictionary, ctx: MigrationContext) -> Dictionary

## Owned set and active race; block `collection`.
class_name RaceCollection extends RefCounted
signal race_unlocked(race_id: StringName)
signal active_race_changed(race_id: StringName)
func _init(wallet: Wallet, save: SaveService, races: RaceTable, log: Log) -> void
## Every loaded race in order: id, state (&"locked"/&"owned"/&"active"), price (NONE), can_unlock reason.
func collection() -> Array[RaceEntry]
func is_owned(race_id: StringName) -> bool
func active_race() -> StringName                 # always owned; &"human" fallback
## &"ok", &"unknown", &"owned", &"no_price", &"short" (tested in that order). Changes nothing.
func can_unlock(race_id: StringName) -> StringName
## Runs can_unlock, then spend_currency(diamonds); on ok adds, reports, raises race_unlocked. Returns the reason.
func unlock(race_id: StringName) -> StringName
## True on ok (incl. already active, no event); false if not owned or not loaded.
func set_active(race_id: StringName) -> bool
func load_block() -> void
func on_profile_reset() -> void
## FC-C1, log-only (ERROR finding, no repair).
static func check_c1(economy: EconomyData, facts: EconomyFacts, report: DataReport) -> void
static func migrate_v3_v4(profile: Dictionary, ctx: MigrationContext) -> Dictionary

## Card levels; block `cards`. Implements the Core LaunchPolicy.
class_name UnitCards extends LaunchPolicy
signal card_upgraded(card_id: StringName, level: int)
func _init(wallet: Wallet, save: SaveService, collection: RaceCollection,
		roster: UnitRoster, tuning: UnitCardsTuning, log: Log) -> void
## &"ok", &"unknown", &"locked", &"max", &"short", &"invalid".
func upgrade_card(card_id: StringName) -> StringName
func card_level(card_id: StringName) -> int                    # 1 if never upgraded
func card_state(card_id: StringName) -> StringName             # &"locked", &"upgradable", &"maxed"
func next_cost(card_id: StringName) -> int                     # EconomyData.NONE when maxed/unknown
func veteran_every(card_id: StringName, level: int) -> int     # 0 = never
func cards_of(race_id: StringName) -> Array[StringName]        # tier order
func on_match_built(record: LevelRecord) -> void               # snapshot levels, zero counters (sub-decision 5)
func veteran_for_launch(owner: int, kind_id: StringName) -> bool   # rival always false; O(1)
func load_block() -> void
func on_profile_reset() -> void
static func migrate_v2_v3(profile: Dictionary, ctx: MigrationContext) -> Dictionary

## Goals, gold for wins, diamonds for conquests; block `stars`. Implements ScoreKeeper.
class_name StarsRewards extends ScoreKeeper
func _init(wallet: Wallet, save: SaveService, campaign: CampaignData, log: Log) -> void
func goal_names() -> Array[StringName]          # [&"win", &"time", &"clean"]; passed to register_goal_names
func on_match_built(level_id: String) -> void   # Tracking, keeps_lost = 0, win report dropped
func on_captured(keep: int, old_owner: int, new_owner: int) -> void
func score_win(level_id: String, time: float) -> int    # held_stars 0..3; once per match
func win_report() -> WinReport                          # null before the first scored win
func score_conquest(region_id: String) -> int           # full amount, 0 if already conquered / none
func conquest_reward(region_id: String) -> int          # same answer, changes nothing
func held_stars(level_id: String) -> int
func load_block() -> void
func on_profile_reset() -> void
## v4→v5. Pure; data = StarsMigrationData bound at registration.
static func migrate_v4_v5(profile: Dictionary, ctx: MigrationContext, data: StarsMigrationData) -> Dictionary

## Read-only report for the Win overlay (Stars & Rewards rule 8; TR-menus-002).
class_name WinReport extends RefCounted
var goals: Array[GoalLine]      # win, time, clean in that order
var star_time: float            # -1.0 = no time goal
var keeps_lost: int
var star_gold: int
var win_gold: int
var total_gold: int
class_name GoalLine extends RefCounted
var name: StringName
var available: bool             # false: time goal on a level with no star_time
var met: bool                   # met this attempt
var is_new: bool                # first held by this win
var held_before: bool

## Race of each side, frozen at match build. Implements RaceModifiers.
class_name Factions extends RaceModifiers
func _init(races: RaceTable, collection: RaceCollection, log: Log) -> void
func races() -> Array[RaceRecord]
func on_match_built(record: LevelRecord) -> void        # sub-decision 5
func race_of(owner: int) -> StringName                  # &"" for neutral
func level_modifiers(owner: int) -> LevelModifiers
```

`CollectionBadge` (the app-lifetime home of `collection_badge()` and the in-memory "seen" list, ADR-0002 sub-decision 5) consumes only `RaceCollection.collection()`/`can_unlock`. This ADR agrees with that placement and adds nothing to it.

### Implementation Guidelines
1. A service must receive its collaborators only through `_init` as listed above. `Wallet` must call nothing but `SaveService.report_block(&"wallet", …)`/`block(&"wallet")`.
2. Only `StarsRewards` may call `add_currency`. Only `UnitCards` may call `spend_currency(&"gold", …)`, and only `RaceCollection` may call `spend_currency(&"diamonds", …)` (Currencies & Economy AC27, code review).
3. A buyer must check its own guards before spending, must never apply a purchase before `spend_currency` returns `&"ok"`, and must report its block in the same call, so the purchase shares the frame's single write.
4. Signals must be emitted synchronously after the state change and the `report_block`, never for a refused call, never for a cap-absorbed add, and never from `load_block()`/`on_profile_reset()`.
5. Every block number must go through the owner's whole-number reader. The reader tests `is_finite()` and clamps to [0, 2^53] before `floori()`: `floori(INF)` and `floori(1e300)` are INT64_MIN on Windows and differ on ARM64 (verified 4.7.2 on Windows); the same rule applies to the ADR-0004 and ADR-0005 loaders. Never test a loaded number with `is int`, never write a `float` where the shape says integer, and never write a key that is not a `String`.
6. Each `report_block` must pass a newly built `Dictionary`, and an owner must never mutate what `block()` returned.
7. Migration steps must be `static`. They must touch only the copy and their bound data, must call no service, emit nothing, read no clock, and must never set `version`. Only v4→v5 may call `ctx.add_grant`, with amounts actually added after `balance_cap`.
8. A lookup's `EconomyData.NONE` must be treated as "no reward / no purchase", never as 0, and no amount or price may be written in code (the baseline ships as a data file).
9. `veteran_for_launch` must read only the per-match snapshot, must answer `false` for any owner but the player (Unit Cards rule 13), must never allocate, and must never call another service.
10. Time goals and the migration re-score must compare in integer tenths.
11. Tests: each service is unit-tested with `MemorySaveStorage`-backed `SaveService`, fixture `EconomyData` and stub collaborators. The migration chain v1→v5 is integration-tested (Save AC29/AC32/AC35/AC36, Currencies & Economy AC22, Faction Collection AC15/AC16).

## Alternatives Considered

### Alternative 1: Save owns the block schemas (typed fields on the profile)
- **Description**: `SaveService` defines `wallet`, `cards`, `collection` and `stars` as typed fields, validates them and exposes setters.
- **Pros**: One parser and one place for number conversion.
- **Cons**: It breaks Save rule 6 (blocks opaque, owner's rules) and the direction rule. Every UAT-2 rule change would become a Save change.
- **Rejection Reason**: Contradicts the Approved Save GDD and ADR-0005's "stored opaque; owners normalise".

### Alternative 2: Migration steps call the live services (`add_currency` during load)
- **Description**: The stars step calls `Wallet.add_currency` for each grant.
- **Pros**: The cap and event logic are reused.
- **Cons**: A failed step could leave a grant paid twice (live wallet changed, copy discarded). Events would be raised during load. It is not pure.
- **Rejection Reason**: Save rule 9, AD-4 and AC32 forbid it. The rejected alternative is recorded in architecture.md § Data Flow 4.

### Alternative 3: `bool` returns as in architecture.md § API Boundaries
- **Description**: Keep `spend_currency`, `upgrade_card`, `unlock` and `can_unlock` returning `bool`, and log the reason.
- **Pros**: Simpler signatures.
- **Cons**: The GDDs' ACs assert the reason (`short`, `invalid`, `locked`, `max`, `no_price`), and Unit Cards passes the wallet's reason on. A bool would need a second "why" getter with hidden state.
- **Rejection Reason**: Loses information the Approved rules return (sub-decisions 1–2).

### Alternative 4: Move C1 into the economy loader now
- **Description**: Make FC-C1 an economy invariant (E6) with the whole-table baseline repair.
- **Pros**: One invariant list.
- **Cons**: It changes Currencies & Economy rule 11's list and order, and AC17's per-fixture log counts. That is a design amendment the GDDs say waits on that GDD's owner.
- **Rejection Reason**: Not this ADR's to make. The placement chosen makes a later move a one-file change (sub-decision 4).

## Consequences

### Positive
- Each block has one owner, one normaliser and one re-read path. Save stays ignorant of everything except the `stars` count.
- A UAT-1 save is re-scored exactly once, and the message equals what the counters gained.
- Purchases and grants share the frame's single write by construction.
- No construction cycle, and no Feature import in Core (`EconomyFacts` is a Core value record).

### Negative
- architecture.md § API Boundaries must be amended: the `currency_changed` delta, `add_currency` without `reason`, the `StringName` refusals, the new getters, `on_match_built` on two Core interfaces, `collection()`, and StarsRewards' `keeps_lost` source.
- Five normalisers and four steps to test. The `stars` block shape becomes a contract Save reads (sub-decision 7).
- Changing a `LaunchPolicy`/`RaceModifiers` signature touches ADR-0001.

## Risks
- **Float noise in times.** A stored best time such as 120.00000001 would miss a 120.0 `star_time`. Mitigation: compare in integer tenths (guideline 10), with a unit test at equality.
- **The baseline table also fails E4/E5 against content.** Mitigation: log and start (rule 11); the [Config] test AC16 fails CI before ship.
- **A listener runs during a purchase between `currency_changed` and `race_unlocked`.** Mitigation: views redraw from service state on each event (Collection rule 14) and never cache.
- **A forgotten step registration** makes a v5 file look newer, so the session goes Read-only. That is safe, and it is caught by the integration test that loads a UAT-1 fixture.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| currencies-economy.md | **TR-economy-001**: four totals, `add_currency`, `spend_currency`, `can_afford`, `balance`, `currency_changed`; `balance_cap` (rules 5–8, 13; F1; AC1–AC10) | `Wallet` API with delta in the signal, reason-returning spend, add cut at the cap, balance derived |
| currencies-economy.md | TR-economy-002 (shared with ADR-0002): calls only Save; price/amount lookups from data (rule 11, Interactions direction rule) | Constructor `(save, economy, log)`; lookups delegate to `EconomyData`; `NONE` for missing |
| currencies-economy.md | TR-economy-003 (shared with ADR-0005): `wallet` step; validation on load (rule 12, AC21, AC22) | Step v1→v2 body; `wallet` normaliser |
| currencies-economy.md | Rule 11, Invariants E1–E5 order, AC16, AC17, AC17b | `EconomyData.validate` after `CampaignData.load_all()` with `EconomyFacts`; whole-table baseline repair |
| stars-rewards.md | **TR-stars-001**: `score_win` returns `held_stars`; `win_report()`; tracker reset at match build; `keeps_lost` (rules 1–6, 8; States) | `ScoreKeeper` implementation; `on_match_built`, `on_captured` ordered call; `WinReport` |
| stars-rewards.md | **TR-stars-002**: `score_conquest`, `conquest_reward`; `stars` block; step pays into the copy's `wallet` (rules 7, 9, 10) | `score_conquest` returns full amount; `stars` shape and normaliser; v4→v5 body with `ctx.add_grant` after cap |
| stars-rewards.md | TR-stars-003 (shared with ADR-0005): `register_goal_names` before load (rule 9) | `goal_names()` passed at init step 5 |
| unit-cards-upgrades.md | **TR-cards-001**: levels 1–5; `upgrade_card` spends gold; `cards` block + migration (rules 2–5, 15–17) | `upgrade_card` reason order; `cards` shape/normaliser; v2→v3 step; UC-C1…C4 at init |
| unit-cards-upgrades.md | TR-cards-002 (ADR-0001 owns placement): `veteran_for_launch` deterministic; rival never (rules 7–13) | Per-match snapshot and counters via `on_match_built`; O(1), rival `false` |
| faction-collection-unlocks.md | **TR-collection-001**: owned set and active race; `unlock` spends diamonds; `collection` block + migration (rules 2–6, 9–11, 16, 17) | `RaceCollection` API; `collection` shape/normaliser; v3→v4 step (OQ7: ends at v4) |
| faction-collection-unlocks.md | **TR-collection-002**: `race_unlocked`, `active_race_changed`; `is_owned`, `active_race` | Typed signals, emitted after report; `active_race()` always owned |
| faction-collection-unlocks.md | Invariant C1; OQ7 second half | Log-only `check_c1` run right after E1–E5 (sub-decision 4) |
| factions.md | **TR-factions-001**: `race_of(owner)` fixed at match build; `LevelModifiers`/`GenerationModifiers` hooks (rules 7–9, 14) | `Factions.on_match_built(record)` freezes both races; `level_modifiers(owner)`; `GenerationModifiers` identity in UAT |
| menus-screens.md | **TR-menus-002** (the `win_report()` part, UAT-2) | `WinReport`/`GoalLine` read-only record |
| save-progress.md | TR-save-008 (listeners) and rules 6, 9–11, 14 | `on_profile_reset()` re-read with no events; pure steps; grant notes |
| collection-upgrade-screens.md | Rules 12, 14, 15 (events during the call; redraw; badge) | Synchronous signals after state change; `CollectionBadge` reads `can_unlock` |
| unit-roster-stats.md | Card id = kind id; tiers; U3 bound (Unit Cards rules 1, 11) | `UnitCards` reads roster kinds/tiers; `EconomyFacts.card_tier` |

## Performance Implications
- **CPU**: Outside the match, every call is O(races) or O(cards), at most a few dozen. Inside the step, `veteran_for_launch` is one array/dictionary read and one increment per launch (ADR-0009 budget; no allocation). The migration runs once per old file and stays under 1 ms at UAT sizes.
- **Memory**: Under 10 KB for all working copies.
- **Load Time**: Four `block()` reads and normalisers at init step 7, well under 1 ms. The economy checks run once at start.
- **Network**: None.

## Migration Plan
UAT-1 has no army code, so nothing is rewritten. UAT-2 registers the four steps, which take the schema from v1 to v5. The UAT-1 Core defaults stay for builds without the army services. **Rollback plan**: a build without the steps sees a v5 file as newer and goes Read-only (ADR-0005), so no data is lost. Reverting this ADR means re-issuing the interfaces only, because the block shapes are additive.

## Validation Criteria
- All [Logic] ACs of the four GDDs named above pass against these signatures, unchanged: Currencies & Economy AC1–AC18, AC21; Unit Cards rules 2–17 ACs; Faction Collection AC1–AC19; Stars & Rewards AC1–AC28.
- Integration: a UAT-1 fixture loads in UAT-2 with `message_raised(&"progress_updated", {text_key: &"msg_progress_updated", args: {gold: 300, diamonds: 50}})` once, the wallet holding each grant once (Save AC36, AC32); `delete_progress()` leaves all four working copies fresh inside the `profile_reset` listener with no change event (Save AC31, Currencies & Economy AC23, Faction Collection AC17).
- Round-trip test: each block → stringify → parse → normalise → identical, with no `3.0` in the written file.
- We will know this was right if no UAT-2 story needs a new cross-service call that is not listed here.

## Related
- Depends on ADR-0001 (Core interfaces, match build), ADR-0002 (composition, G1/G4/G6), ADR-0004 (data files, `DataReport`), ADR-0005 (blocks, `MigrationContext`). It does not supersede or contradict any of them. Sub-decision 5 adds `on_match_built` to ADR-0001's interfaces, and sub-decision 7 gives ADR-0005 the `stars` block shape it counts. The one-time message payload is the shape shared with ADR-0002, ADR-0003, ADR-0005 and ADR-0008.
- `design/gdd/currencies-economy.md` (rules 5–14, E1–E5, AC1–AC28), `stars-rewards.md` (rules 1–12), `unit-cards-upgrades.md` (rules 1–17, C1–C4), `faction-collection-unlocks.md` (rules 1–17, C1, OQ7), `factions.md` (rules 7–14), `unit-roster-stats.md`, `collection-upgrade-screens.md` (rules 12, 14, 15), `save-progress.md` (rules 6, 9–11, 14).

## Gaps found in architecture.md and the GDDs (reported, not changed here)
- **G1** `docs/architecture/architecture.md:563` `currency_changed(currency, balance)` has no delta; `currencies-economy.md:37` (rule 13) and AC2/AC4/AC7 (`:343`, `:345`, `:348`) require it. `architecture.md:565-567`: `add_currency(…, reason) -> int` and `spend_currency -> bool` vs rules 6/7 (`currencies-economy.md:30-31`).
- `architecture.md:599` `upgrade_card -> bool` vs `unit-cards-upgrades.md:29` (rule 4 reasons). `architecture.md:606-608`: `can_unlock -> bool`, `unlock -> bool`, `set_active -> void` vs `faction-collection-unlocks.md:30`, `:31`, `:34` (rules 5, 6, 9).
- `architecture.md:601-608` omits `collection()`, which `:267` and Faction Collection rule 14 (`:39`) require. The UnitCards "card getters" (`:266`) are unnamed.
- **G4** `architecture.md:395` (Data Flow 5 step 3) checks `EconomyData` before `CampaignData.load_all()` (`:396`), but E1, E2, E4 and E5 (`currencies-economy.md:190-194`) need the loaded campaign and races.
- **G6** `architecture.md:617` puts `collection_badge()` on `CollectionScreen`; `collection-upgrade-screens.md:57` (rule 15) needs app-lifetime state.
- Internal: `architecture.md:263` has StarsRewards consume `keep_captured` from `SimEvents`, but `:339` dispatches `ScoreKeeper.on_captured` as an ordered call (ADR-0002 follows `:339`).
- Cycle: `architecture.md:265` (Factions consumes `RaceCollection.active_race()`) and `:267` (RaceCollection consumes `Factions`) cannot both be constructor-injected.
- `architecture.md:540-545`: `LaunchPolicy` and `RaceModifiers` have no match-build call, though `unit-cards-upgrades.md:32`, `:37` (rules 7, 12) and `factions.md:34` (rule 9) need counters zeroed and levels/races frozen at build.
- Name clash: Unit Cards invariants C1–C4 (`unit-cards-upgrades.md:141`) and Faction Collection C1 (`faction-collection-unlocks.md:114`). Findings must prefix them `UC-`/`FC-`.
- `architecture.md:264` `unit_for(race, level)` vs `:541` `unit_for(owner, level)`: both stand, at different layers (settled in ADR-0001 Key Interfaces). The Core `UnitProvider.unit_for(owner, level)` is what the sim calls; the Feature implementation is `RaceUnitProvider extends UnitProvider`, `_init(factions: Factions, roster: UnitRoster)`, built at ADR-0002 init step 5 after `Factions`: `unit_for(owner, level)` returns `roster.unit_for(factions.race_of(owner), level)` (no allocation; neutral owner → baseline pawn). `UnitRoster` stays a data record and implements nothing.

## Decisions taken (2026-12-03, user)

Every recommendation was accepted (decisions file D0); D3 and D4 align the message payload and the init order with ADR-0002/0005.

1. **Wallet signatures** — (a) Currencies & Economy's: `currency_changed(currency, balance, delta)`, `add_currency(currency, amount) -> bool`, `spend_currency -> StringName` (`ok`/`short`/`invalid`).
2. **Buyer return types** — (a) `upgrade_card`, `unlock`, `can_unlock` return `StringName` reasons; `set_active` returns `bool`.
3. **"None" from a lookup** — (a) `EconomyData.NONE` (−1) in a typed `int`.
4. **FC-C1 placement** — (a) stays Faction Collection's log-only check, run right after E1–E5 (`RaceCollection.check_c1`).
5. **Match-build call** — (a) `on_match_built(record: LevelRecord)` on `LaunchPolicy` and `RaceModifiers`, no-op UAT-1 defaults, called by `MatchSim.build` in the order RaceModifiers → LaunchPolicy → ScoreKeeper.
6. **Factions ↔ RaceCollection cycle** — (a) `RaceCollection` reads the `RaceTable` record; `Factions` reads `RaceCollection`.
7. **`stars` and `cards` block shapes** — (a) flat maps `{level_id: [goals]}`, `{card_id: level}`.
8. **Absent block at the current version** — (a) defaults in memory, one info log, not reported.
9. **Time comparisons** — (a) integer tenths, `roundi(t × 10) ≤ star_time_tenths`.
10. **Message payload (D3, cross-ADR)** — the v4→v5 grant reaches the player as `message_raised(&"progress_updated", {text_key, args})`, key chosen by Save (ADR-0005).
11. **Init order (D4, cross-ADR)** — economy parsed at ADR-0002 init step 3; `EconomyFacts`, E1–E5, FC-C1, UC-C1…C4 after `CampaignData.load_all()` at step 4; services built and steps registered at step 5; `load_block()` at step 7.
