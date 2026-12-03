# ADR-0004: Data formats and the load/validate pipeline

## Status

Proposed

> **Who may move this to `Accepted`: the user, or `technical-director` on the
> user's explicit confirmation. No other agent, and no skill on its own.**
> Not Accepted until the unverified engine items in Engine Compatibility are
> checked (P3 export for the JSON-in-package and directory-listing items; a
> debug and a release APK for `OS.is_debug_build()`, U13 device follow-up).

## Date

2026-12-03 (records AD-3, decided 2026-12-02 by the user)

## Last Verified

2026-12-03 — against Godot 4.7.2 (`docs/engine-reference/godot/modules/core-platform.md`,
`verification/2026-12-03-p4/report.md` U2, U12, U13) and the 20 Approved MVP GDDs.

## Decision Makers

User (AD-3, 2026-12-02); technical-director (this record); sub-decisions 1–8 decided 2026-12-03 by the user (§ Decisions taken).

## Summary

Every gameplay value and every piece of campaign content must be read from files and checked
against the owning GDD's invariants before use, with development builds stopping loudly and
shipped builds dropping a bad level or clamping a bad global. This ADR records AD-3 — JSON for
content and tuning (`assets/data/levels/*.json`, `regions/*.json`, `tuning/*.json`) read by typed
loaders where a missing or wrong-typed field is a parse failure, `.tres` custom Resources for
presentation sizes and timings (`assets/data/ui/*.tres`), the strings CSV left to ADR-0008 — and
defines the one load/validate pipeline (`DataLoader`, `JsonReader`, `DataReport`, `DataPolicy`),
the file layout, the dev-stop vs shipped drop/clamp mechanism and dev hot reload.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | Core (file I/O, JSON, Resources, build feature detection) |
| **Layer** | Foundation (`DataLoader` + validators, layer map of `docs/architecture/architecture.md`) |
| **Knowledge Risk** | HIGH — post-cutoff engine (4.5–4.7); Core had no module page before P4 |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/core-platform.md`, `verification/2026-12-03-p4/report.md` (U1, U2, U12, U13, U14), `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md` |
| **Post-Cutoff APIs Used** | `@abstract` (4.5, verified); `ResourceLoader.CacheMode` values incl. `CACHE_MODE_REPLACE` (verified on 4.7.2, U12); `JSON.new().parse()` number typing (verified on 4.7.2, U2) |
| **Verification Required** | (1) An Android export lists `res://assets/data/levels/` and `regions/` and reads every `.json` in them (P3). (2) `OS.is_debug_build()` is true in a debug APK and false in a release APK (U13 device follow-up; observed on emulator APKs 2026-12-04, `verification/2026-12-04-p2-rehearsal/`; phone repeat with ADR-0011 A6). (3) A `.tres` edited on disk during an editor run is seen by `ResourceLoader.load(path, "", CACHE_MODE_REPLACE)` (dev only). (4) `FileAccess.get_as_text()` and `DirAccess.get_files_at()` behave as assumed on 4.7.2. |

**Engine APIs this decision uses**

| API | Version risk | Verified where |
|---|---|---|
| `FileAccess.open(path, FileAccess.READ) -> FileAccess` (null on failure), `FileAccess.get_open_error()` | HIGH (Core) | `modules/core-platform.md` § Files and saves; P4 U1 |
| `FileAccess.get_as_text()` | LOW (4.x API) | **unverified** — confirm in a P2/P3 probe |
| `DirAccess.get_files_at(path) -> PackedStringArray` on `res://` in the editor and in an exported package | MEDIUM | **unverified** — confirm in P3 (exported APK) |
| `JSON.new().parse(text) -> Error`, `get_data()`, `get_error_line()`, `get_error_message()`; every number parses as `float`; integers above 2^53 lose precision | HIGH (Core) | `modules/core-platform.md` § JSON; P4 U2 |
| `ResourceLoader.load(path, "", cache_mode)`; `CACHE_MODE_REUSE` (1, default), `CACHE_MODE_REPLACE` (2); `ResourceLoader.exists(path)` | HIGH (Core) | P4 U12 (signature and enum). In-place update of an already-held instance under `REPLACE`: **unverified**, and not relied on |
| `OS.is_debug_build()` | HIGH (Core) | P4 U13 — editor run verified (`true`); exported debug/release APKs observed on the Android emulator 2026-12-04: true in debug, false in release (`verification/2026-12-04-p2-rehearsal/`); phone repeat with ADR-0011 A6 |
| Custom `Resource` with `class_name` and typed `@export` vars, saved as `.tres` | LOW (unchanged since 4.0; absent from the 4.4–4.7 breaking-change tables) | `breaking-changes.md` (no entry); not otherwise in the reference |
| `.json` files included in an export, and `.tres` converted to binary on export but still loadable by its `.tres` path | MEDIUM (export settings) | **unverified** — confirm in P3 (ADR-0011) |
| `push_error()`, `push_warning()` | LOW | pre-cutoff, unchanged |
| `@abstract` classes and methods | HIGH (4.5) | `current-best-practices.md` |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (composition root and injection: `AppRoot` builds `DataLoader`, chooses the `DataPolicy` and wires every loader; no autoloads) |
| **Enables** | ADR-0001 (the `LevelRecord` and the validated tuning a match is built from; M1–M7 of TR-marching-009 run through this pipeline), ADR-0003 (the "nothing playable" and build-time load failures handed to Screen Flow rule 11; the dev error view), ADR-0005 (known level/region ids registered with Save; shares the JSON number rule), ADR-0006 (`hud.tres` sizes), ADR-0008 (strings sit beside this pipeline in `assets/data/strings/`), ADR-0010 (economy, roster, races, cards data files and their validators) |
| **Blocks** | Campaign Level Data stories; every story that reads a tuning value or a `ui/*.tres` value (Troop Generation, Keep Levels, Rope Links, Troop Marching, Input, Rival AI, Level HUD, Menus, World Map, Collection screens) |
| **Ordering Note** | ADR-0002 must be Accepted first. ADR-0001 and this ADR can be implemented in parallel once `LevelRecord` (here) and `MatchContext` (ADR-0001) are agreed. |

## Context

### Problem Statement

The GDDs require that every gameplay value and all campaign content be data (coding standard,
TR-cross-001), and they define a single bad-data policy (Campaign Level Data rule 8): a level
record and every level-vs-tuning check is Rejected, never clamped; global tuning constants are
checked once at app start by their owners and, in a shipped build, clamped and logged; a
development build stops with an error naming the file, the rule and the values, all failures
reported before stopping. Campaign Level Data OQ3 and Troop Marching ("the file layout is an
ADR") leave the syntax, the file layout and the tooling open. Without one pipeline every system
would invent its own reader, the "missing field silently defaults" class of bug would return,
and the dev/shipped split would be implemented a dozen different ways.

### Current State

No code and no `assets/data/` exist yet. AD-3 fixed the formats on 2026-12-02; P4 (2026-12-03)
verified the JSON and `ResourceLoader` facts this pipeline depends on.

### Constraints

- AD-2: no gameplay autoloads; the loader and the policy are injected.
- Layering: Foundation cannot import Core or Feature types, and Core never imports a Feature class
  (`LevelSource` inversion, architecture.md § Dependency diagram).
- Godot 4.7.2 JSON parses every number as `float`; integers above 2^53 lose precision (U2).
- `res://` is read-only in an exported build: content never changes at runtime in a shipped build.
- A `.tres` omits properties equal to their script default, so a missing value cannot be detected
  by reading the file (the reason AD-3 rejected all-`.tres`).
- Main thread only; no `Thread` (architecture.md § Data Flow).

### Requirements

- Typed parse: a missing required field or a wrong type is a parse failure (Rejected); unknown
  fields are ignored and logged once (CLD rule 2, Edge Cases, AC14, AC14e).
- Validation at campaign load and again on every build request (CLD rule 8, States table).
- Development stops after reporting every failure; shipped drops levels/regions (B3, B7, rule 7)
  or clamps/repairs globals per the owning GDD, and logs each (CLD rule 8; Rival AI, Factions
  rule 13, Unit Roster rule 13 repairs).
- Dev hot reload of a level file without restart (CLD rule 11, AC19); roster/race changes apply
  from the next match build (Unit Roster and Factions edge cases).
- All UI sizes and timings in data, tunable without code (Level HUD rule 15, Menus rule 13,
  World Map rule 14, Collection screens rule 18).
- Unit-testable without files: every check runs against in-memory documents.

## Decision

**Formats (AD-3, recorded).** Campaign content and gameplay tuning are JSON text files under
`res://assets/data/`; presentation sizes and timings are `.tres` files of custom `Resource`
classes under `res://assets/data/ui/`; player-facing strings are one CSV file imported as a
Translation, decided in ADR-0008 and only referenced here. The rule for a new value: if any
invariant, cross-file check or gameplay rule reads it, it goes in JSON; if only a view reads it
and a wrong value can only look wrong, it may go in a `.tres`.

**File layout** (decided 2026-12-03, user — sub-decisions 5 and 6):

```
assets/data/
  levels/<level_id>.json        one per level   (gv-01.json … gv-05.json)       CLD rule 2
  regions/<region_id>.json      one per region  (gv.json, r2.json, r3 … r5)     CLD rule 1, B7
  tuning/<owner>.json           one per owning GDD, snake_case stem:
      troop_generation.json  keep_levels.json  rope_links.json  troop_marching.json
      touch_mouse_input.json  rival_ai.json  campaign_level_data.json (keeps_max …)
      level_state.json (end_delay, max_steps_per_frame — ADR-0001)
      UAT-2: currencies_economy.json  stars_rewards.json  unit_roster.json  factions.json
             unit_cards.json  faction_collection.json
  ui/hud.tres  ui/menus.tres  ui/collection.tres  ui/world_map.tres                AD-3
  strings/strings.csv                                                               ADR-0008
```

Each tuning file is a flat JSON object of the keys its GDD's Tuning Knobs table names (nested only
where the GDD defines a record list, e.g. races, roster kinds). A file belongs to exactly one
owner, which alone parses and validates it; other systems receive the owner's typed record.

**Pipeline.** Four Foundation pieces, then owner-side parsers and validators:

1. `DataFiles` — the engine adapter (Principle 5): reads text, lists a directory sorted by path,
   loads a resource. `FileDataFiles` uses `FileAccess`, `DirAccess`, `ResourceLoader`;
   `MemoryDataFiles` serves tests.
2. `DataLoader` — turns files into `DataDocument`s: reads, parses with `JSON.new().parse()` (never
   `JSON.parse_string()`, which cannot tell a parse error from `null` and logs an engine error),
   requires a top-level object, and records an unreadable or unparsable file as a `parse` finding
   with the line and message. It knows no record types.
3. `JsonReader` — the only place JSON values become typed GDScript values. `req_int` accepts a
   number only if it is whole and |v| ≤ 2^53 (so `130.5` and `"2"` fail, AC14e; a seed above
   2^53 fails rather than silently changing); `req_float` accepts any number; `req_bool`,
   `req_string` exact types only; `opt_*` variants for optional fields; nested objects and arrays
   of objects through child readers that share one failure flag. Unknown keys are reported once
   as a NOTE on `finish()`.
4. `DataReport` + `DataPolicy` — every check appends `DataFinding`s (severity, file, subject, rule,
   values, repair). **Validators are policy-free**: they always report and always produce the
   shipped-build result (level dropped, global clamped, race repaired, as the owning GDD says).
   Only `DataPolicy.conclude(report)` branches on the build: STRICT with any ERROR pushes every
   finding and halts; LENIENT logs every finding and continues with the repaired result. So both
   builds run the same checks in the same order and report the same findings (the Unit Roster
   rule 13 requirement), and unit tests assert findings and repairs without a policy at all.

**Owners parse and validate their own data**, above Foundation: each tuning owner provides
`static func from_document(doc, report) -> <Owner>Tuning` (types, then ranges with
clamp-and-report), and cross-file global invariants (Troop Generation I1 and I3/Rope Links R1,
Troop Marching M1–M7, Keep Levels K1–K4, …) run after every file is typed, in the fixed order of
architecture.md § Data Flow §5 step 2, each with the repair its GDD names (e.g. I3 → lower
`send_interval`). `CampaignData` (Feature) parses regions and levels into `RegionRecord` and
`LevelRecord`, runs the per-level checks (L1, I2, R3 with M2, M3, B1, B2, B4, B6, B8) and the
campaign-wide ones (B3, B5, B7) in CLD's order, applies drops (lower file path wins, CLD Edge
Cases), builds the sequence (rule 7) and registers known ids with Save (rule 9).
`LevelRecord` is defined in **Core** (`src/core/match/level_record.gd`): Level State defines the
record it consumes and Campaign fills it (CLD § Interactions), which keeps "Core never imports
Feature" true.

**Bad-data policy.** `DataPolicy` mode is chosen once by `AppRoot`: STRICT when
`OS.is_debug_build()` is true (editor runs, debug exports), LENIENT otherwise (decided 2026-12-03, user;
sub-decision 1). What each mode does:

| Case | STRICT (development) | LENIENT (shipped) |
|---|---|---|
| Level file: parse failure or any per-level check fails (L1, I2, R3/M2, M3, B1, B2, B4, B8) | Stop, after all findings | At campaign load: drop the level, log, `next()` skips it (CLD rules 7, 8). On a build request: `level()` returns null → Screen Flow load failure (rule 11, ADR-0003) |
| Region record fails B7 | Stop | Drop the region and every level naming it, log (B7) |
| B3 duplicates / orphans | Stop | Keep the lower file path, drop the other, log; order gaps are kept and skipped |
| B5, B6 | Warning, never stops | Warning; B6 shrinks the band (Level HUD H1) |
| Optional block bad (`stars`, `rival_race` unknown) | Error (`rival_race`) / note (`stars`) per CLD | Drop the block / play `human`, log (CLD rule 2, Factions rule 14) |
| Global tuning value out of range | Stop | Clamp to the nearest end of its range, log (CLD rule 8, Rival AI Edge Cases) |
| Global cross-file invariant fails | Stop | The owning GDD's repair, in the fixed order, log |
| Race list / roster failures | Stop | Factions rule 13 and Unit Roster rule 13 repairs, incl. the built-in human record Factions allows |
| Global tuning file unreadable, or a key missing/wrong-typed | Stop | Decided 2026-12-03, user (sub-decision 2): the file is Rejected and the app treats it as "nothing playable" (Screen Flow rule 11) |
| `ui/*.tres` value out of range or left at its sentinel | Stop | Clamp to the nearest end of the GDD range, log |
| A content record's string-key field (`name`, `trait.name`, `trait.description`) names a key `Strings.has_key()` lacks (ERROR, rule `&"string_key"`, in the init `DataReport`; checked where the record is loaded — the `RaceTable` and `UnitRoster` loaders at init step 3, `CampaignData` at step 4 — through `Strings`, built at step 1, ADR-0008) | Stop | Keep the record, log once per key; the key itself is drawn (ADR-0008 sub-decision 3) |
| Nothing playable survives campaign load | Stop | No campaign; Screen Flow's load-failure message (CLD Edge Cases, AC14g) |

"Stop" (decided 2026-12-03, user; sub-decision 4): `DataPolicy` pushes every finding with
`push_error()`, then calls the `halt` callable `AppRoot` injected, which shows a bare
`DataErrorView` (a plain list of the findings, no navigation) instead of starting Screen Flow,
or in place of the current screen on a build request. `AppRoot` builds `DataPolicy` at init step 1 (ADR-0002 numbering; mode from `BuildInfo.is_debug`, ADR-0011). Init steps 1–4 share one `DataReport` and `conclude()` runs once, at the end of step 4, so every failure is listed in one pass; a `false` return ends `_ready` there: steps 5–9 never run, Save is never built, read or written, and Screen Flow never starts. CI never depends on the stop: the [Content]
criteria run the same validators over the shipped files as gdUnit4 tests.

**Dev hot reload.** Level files need no mechanism: `CampaignData.level(id)` re-reads, re-parses
and re-validates the level's file on every build request in every build (CLD rule 8, States
table), and an editor run reads `res://` from the project folder, so an edit on disk is in effect
at the next start, Restart, Retry or Next (AC19). For tuning JSON and `ui/*.tres` (decided
2026-12-03, user; sub-decision 3): in STRICT mode the loader does not cache — the tuning a match is
built from is re-read and re-validated at each match build, and a `ui/*.tres` at each screen open,
loaded with `ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)` (U12); a running
match keeps what it was built with (Unit Roster rule 12). The re-read is one Composition function, `reload_tuning(report) -> TuningSet` (ADR-0002's `Composition`): it re-runs init step 2's tuning parse and every cross-file check in the fixed order and returns the typed tuning records plus a fresh `LevelCheckContext`. In STRICT mode `MatchSession` calls it on each `start_requested` before `LevelSource.level(id)`, then `policy.conclude(report)`, and builds `MatchContext` from the returned records; `CampaignData` reads its context through the `checks` callable, which returns the latest `TuningSet`'s context. In LENIENT mode everything is read and
validated once at app start and cached (`CACHE_MODE_REUSE`). Campaign-wide structure (ids,
`region_id`, `order`, new or removed files, the ids registered with Save) is read only at app
start in both modes; a dev change to it needs an app restart, and a build request that finds a
level's `id`, `region_id` or `order` changed on disk reports it as a dev error.

**Presentation `.tres`.** `HudConfig`, `MenusConfig`, `CollectionConfig`, `WorldMapConfig` extend
`Resource`; each property is a typed `@export var` whose script default is an out-of-range
**sentinel** (`-1`) (decided 2026-12-03, user; sub-decision 7), so a property never set in the
`.tres` fails its range check instead of silently taking a default. Each class has
`func check(report: DataReport) -> void` with the GDD ranges (e.g. `bar_width_px` 300–584,
`min_font_px` 16–24, `celebration_time` 1.5–6). Campaign Level Data reads `HudConfig`
(`hud_top_px`, `hud_bottom_px`, `pause_hit_px` for B6) and `WorldMapConfig` (B5 keys) through the
same objects. The four configs live in `Services` (ADR-0002). In STRICT mode `ScreenHost` and `OverlayHost` call a `refresh_presentation: Callable` that `AppRoot` gives them, before each `setup(services, payload)`: it re-loads the four files with `load_presentation` (fresh), runs each `check()` and `policy.conclude()`, and replaces the four `Services` fields; in LENIENT mode it is never given or never called. `.tres` files are loaded only from `res://`, never from `user://` (a user-writable
`.tres` can run code; AD-4).

**Authoring tooling (CLD OQ3)** (decided 2026-12-03, user; sub-decision 8): for UAT, levels are
hand-written JSON (the five prototype maps transcribed), checked by the dev hot reload and the
[Content] tests; a layout editor is deferred to before region 3 (with CLD OQ4).

### Architecture Diagram

```
 res://assets/data/            Foundation (src/foundation/data/)                 Owners (Core / Feature / Presentation)
 ─────────────────            ──────────────────────────────────                ─────────────────────────────────────
 levels/*.json  ─┐            DataFiles (adapter; Memory fake)                  CampaignData + LevelValidator (Feature)
 regions/*.json ─┼─ read ──►  DataLoader ── DataDocument ──► JsonReader ──►       → RegionRecord, LevelRecord (Core type)
 tuning/*.json  ─┘            (JSON.new().parse, sorted paths)   (typed fields)   <Owner>Tuning.from_document (each owner)
 ui/*.tres ───────── load ──► DataLoader.load_presentation ─────────────────►    HudConfig/MenusConfig/... .check()
                                        │                                               │ findings + repaired result
                                        ▼                                               ▼
                              DataReport ◄──────────────────────────────────────── every check
                                        │
                              DataPolicy.conclude(report)  ── STRICT + ERROR → push_error all → halt → DataErrorView
                                        │                  ── LENIENT → log all → continue with repairs
 AppRoot init (Data Flow §5): 2 tuning + ui → cross-file checks → 3 races/roster/economy → 4 CampaignData.load_all
                              → 5 register ids with Save → … ; on start_requested: CampaignData.level(id) re-reads one file
```

### Key Interfaces

```gdscript
# ---------- Foundation: src/foundation/data/ ----------

## One finding from a parse or a check. Severity ERROR stops a STRICT build.
class_name DataFinding extends RefCounted
enum Severity { ERROR, WARNING, NOTE }
var severity: Severity
var file: String         ## res:// path of the file the finding is about
var subject: String      ## level, region, race or kind id, or the tuning key
var rule: StringName     ## &"parse", &"range", &"unknown_field", &"L1", &"I2", &"B3", …
var values: Dictionary   ## the offending values, for the message (keep ids, distances, …)
var repair: String       ## what a LENIENT build did ("dropped", "clamped to 0.3"); "" if nothing

## Collects findings for one load or build step. Never decides anything.
class_name DataReport extends RefCounted
func add(finding: DataFinding) -> void
func error(file: String, subject: String, rule: StringName, values: Dictionary, repair: String = "") -> void
func warn(file: String, subject: String, rule: StringName, values: Dictionary, repair: String = "") -> void
func note(file: String, subject: String, rule: StringName, values: Dictionary) -> void
func findings() -> Array[DataFinding]
func has_errors() -> bool

## The dev-stop / shipped-continue decision, in one place. Built by AppRoot only.
class_name DataPolicy extends RefCounted
enum Mode { STRICT, LENIENT }
## halt(findings: Array[DataFinding]) shows the dev error view (AppRoot's wiring).
func _init(mode: Mode, halt: Callable, log: Log) -> void
func mode() -> Mode
func is_strict() -> bool
## Logs every finding. STRICT with any ERROR: push_error each, call halt, return false.
## Otherwise: return true (the validators already applied the LENIENT repairs).
func conclude(report: DataReport) -> bool

## Engine adapter (Principle 5). FileDataFiles: FileAccess / DirAccess / ResourceLoader.
## MemoryDataFiles: path -> text map and path -> Resource map, for tests.
@abstract class_name DataFiles extends RefCounted
## File text, or null when the file cannot be opened.
@abstract func read_text(path: String) -> Variant
## Full paths of files with this extension in dir, sorted ascending (never engine order).
@abstract func list_files(dir: String, extension: String) -> PackedStringArray
## fresh = true: CACHE_MODE_REPLACE (STRICT hot reload); false: CACHE_MODE_REUSE. Null if missing.
@abstract func load_resource(path: String, fresh: bool) -> Resource

## One parsed JSON file. ok = false when unreadable, unparsable or not a top-level object.
class_name DataDocument extends RefCounted
var path: String
var ok: bool
var data: Dictionary     ## {} when not ok

class_name CampaignFiles extends RefCounted
var regions: Array[DataDocument]   ## regions/*.json, sorted by path
var levels: Array[DataDocument]    ## levels/*.json, sorted by path

class_name DataLoader extends RefCounted
func _init(files: DataFiles, policy: DataPolicy) -> void
## Reads every region and level file; a bad file is a parse finding, never an exception.
func load_campaign(report: DataReport) -> CampaignFiles
## tuning/<name>.json. STRICT: read from disk on every call; LENIENT: read once, cached.
func load_tuning(name: StringName, report: DataReport) -> DataDocument
## Re-reads one level file. Called by CampaignData.level() on every build request, in every build.
func reload_level(path: String, report: DataReport) -> DataDocument
## ui/<name>.tres; STRICT: CACHE_MODE_REPLACE on every call; LENIENT: cached. Null + finding if missing.
func load_presentation(name: StringName, report: DataReport) -> Resource
func is_strict() -> bool

## Typed access to one JSON object. The only code that turns JSON values into typed values.
class_name JsonReader extends RefCounted
func _init(doc: DataDocument, subject: String, report: DataReport) -> void
func has(key: String) -> bool
## Whole number with |v| <= 2^53 (JSON numbers arrive as float, U2); else parse finding, returns 0.
func req_int(key: String) -> int
func req_float(key: String) -> float
func req_bool(key: String) -> bool
func req_string(key: String) -> String
func req_object(key: String) -> JsonReader
func req_objects(key: String) -> Array[JsonReader]
func opt_int(key: String, absent: int) -> int
func opt_float(key: String, absent: float) -> float
func opt_string(key: String, absent: String) -> String
func opt_object(key: String) -> JsonReader          ## null when absent
## False once any required field was missing or wrong-typed (shared with child readers).
func ok() -> bool
## Reports every key no req_/opt_ call asked for, once, as a NOTE (CLD Edge Cases).
func finish() -> void

## Range helper for global values: clamps, and reports an ERROR carrying the repair.
class_name DataRange extends RefCounted
static func clamp_int(report: DataReport, file: String, key: String, v: int, lo: int, hi: int) -> int
static func clamp_float(report: DataReport, file: String, key: String, v: float, lo: float, hi: float) -> float

# ---------- Core: src/core/match/ ----------

## The record Level State builds a match from (Level State rule 1; fields per CLD rule 2).
## Defined in Core so Core never imports Campaign (Feature). Filled only by CampaignData.
class_name LevelRecord extends RefCounted
var id: String
var region_id: String
var name: String
var order: int
var wait_for_first_rope: bool
var rival_think: float
var rival_aggro: float
var rival_seed: int
var keeps: Array[KeepSpec]          ## id ascending; KeepSpec: id, position (Vector2i), owner, troops
var node: Vector2i                  ## world map point (World Map rule 1)
var river: PackedVector2Array       ## decor; empty when absent
var rival_race: StringName          ## resolved: level → region → &"human" (Factions rule 8)
var star_time: float                ## -1.0 = no time goal (CLD rule 2 `stars`)

## Core interface implemented by CampaignData (architecture.md § Dependency diagram).
@abstract class_name LevelSource extends RefCounted
## Re-parsed and re-validated on every call; null when it fails (see last_failure()).
@abstract func level(id: String) -> LevelRecord

# ---------- Feature: src/feature/campaign/ ----------

## Values the level checks compare against, assembled by AppRoot from the owners' validated
## records: keep_hit_radius, keep_hit_lift (Input); send_interval, pawns_per_rope_max (Rope Links);
## troop_cap (Troop Generation); pawn_min_spacing, size_max (Troop Marching); keeps_max (CLD);
## speed_min (UnitProvider, UAT-2 / pawn_speed, UAT-1); HudConfig (B6); WorldMapConfig (B5);
## loaded race ids (Factions). Rebuilt by reload_tuning() at each build request in STRICT mode (hot reload).
class_name LevelCheckContext extends RefCounted

class_name CampaignData extends LevelSource
func _init(loader: DataLoader, policy: DataPolicy, checks: Callable) -> void   ## checks() -> LevelCheckContext: app-start one (LENIENT), latest reload_tuning() one (STRICT)
## App start: parse, per-level checks, B3/B5/B7, drops, sequence, into the shared init report;
## AppRoot runs policy.conclude() once, at the end of ADR-0002 init step 4.
func load_all(report: DataReport) -> void
## False when nothing playable survived (Screen Flow rule 11's nothing-playable case).
func has_playable() -> bool
## Why the last level() call returned null (added by this ADR; see § Gaps).
func last_failure() -> Array[DataFinding]
func known_level_ids() -> PackedStringArray       ## loaded only (CLD rule 9)
func known_region_ids() -> PackedStringArray
# regions(), levels(), next(), prev(), region_of() as architecture.md § API Boundaries

# ---------- Owner pattern (each tuning owner, any layer) ----------
# static func from_document(doc: DataDocument, report: DataReport) -> <Owner>Tuning
#   types via JsonReader (missing / wrong-typed → doc rejected), then DataRange per key.
# Presentation: class_name HudConfig extends Resource; @export var hud_top_px: int = -1  # sentinel
#   func check(report: DataReport) -> void   # ranges from Level HUD; sentinel = out of range
```

### Implementation Guidelines

- All data access must go through `DataLoader`/`DataFiles`; no other code may call `FileAccess`,
  `DirAccess`, `JSON` or `ResourceLoader.load` on `assets/data/` (Save's own files are ADR-0005's).
- Loaders must use `JSON.new().parse()`; `JSON.parse_string()` must never be used for data.
- Every JSON value must be read through `JsonReader`; never compare a loaded number with `is int`
  (core-platform.md Common Mistakes). Ids and seeds above 2^53 must not be authored as numbers.
- A missing required field or a wrong type must reject the record (level, region, kind, race) or
  the tuning file — never fall back to a code default. The only built-in records are those a GDD
  names (Factions' fallback human; Troop Marching's default pawn).
- Validators must not branch on the build: they must report every finding and produce the
  LENIENT result; only `DataPolicy.conclude()` may decide to stop. Validators must not stop at
  the first failure (CLD Edge Cases, AC12).
- Checks must run in the order their GDD fixes (CLD rule 8/States table, Factions rule 13, Unit
  Roster rule 13); file enumeration order must never matter — `list_files` sorts.
- Level ↔ tuning checks must never clamp level data (CLD rule 8). Global clamps go to the nearest
  end of the GDD range.
- Consumers must read tuning and `ui/*.tres` at match build or screen open, never per frame, and
  must not keep a reference across builds; scenes must not reference a config `.tres` by an
  exported property (they receive it through `setup(services)`, ADR-0002).
- `.tres` must never be loaded from `user://`.
- Every finding must name the file, the subject (level/region/race/kind id or key), the rule and
  the values; a log line must be readable without the source code.
- Unit tests must use `MemoryDataFiles` and in-memory documents; [Content] tests run the real
  validators over `res://assets/data/` and assert zero ERROR findings (plus the expected B6
  warnings of CLD AC1).

## Alternatives Considered

### Alternative 1: All `.tres` custom Resources (rejected in AD-3)
- **Description**: Levels, regions and tuning as `Resource` subclasses edited in the inspector.
- **Pros**: Inspector editing and typed properties for free; no JSON number handling.
- **Cons**: A property absent from the file silently takes the script default, so "missing field
  = Rejected" cannot be enforced; hot reload goes through the resource cache.
- **Estimated Effort**: Similar.
- **Rejection Reason**: AD-3 (user, 2026-12-02): breaks the strict parse-failure rule where invariants matter.

### Alternative 2: All JSON, presentation included (rejected in AD-3)
- **Description**: `hud.json`, `menus.json`, etc. through the same typed readers.
- **Pros**: One format, one validator style, strict typing everywhere.
- **Cons**: No inspector for visual tuning; UX tuning by hand-editing numbers.
- **Estimated Effort**: Slightly lower.
- **Rejection Reason**: AD-3: presentation values carry no gameplay invariant, and inspector
  tuning is worth more there. The sentinel-default rule recovers most of the strictness.

### Alternative 3: Validate in CI only, trust the data at runtime
- **Description**: [Content] tests gate the data; the game loads without checks.
- **Pros**: Less runtime code and startup time.
- **Cons**: Contradicts CLD rule 8 (validate at load and on every build), breaks the shipped
  drop/clamp policy and dev hot reload safety.
- **Estimated Effort**: Lower.
- **Rejection Reason**: The GDDs require load-time validation; CI checks are kept in addition.

### Alternative 4: A generic schema interpreter instead of hand-written typed readers
- **Description**: Each file described by a schema Dictionary (type, range, required) walked by
  one generic validator.
- **Pros**: Less per-owner code; ranges declared in one table.
- **Cons**: Cross-field and cross-file invariants (I2, R3, U5, T1–T3) still need code; the schema
  becomes a second, untyped description of each record; harder to debug.
- **Estimated Effort**: Higher up front.
- **Rejection Reason**: `JsonReader` + `DataRange` give the typing and clamping uniformly while
  each owner's parser stays plain typed GDScript.

## Consequences

### Positive
- One reader, one report, one policy point: the dev/shipped split cannot drift between systems.
- Both builds run identical checks; tests assert findings and repairs without a build mode.
- JSON's float-only numbers are handled once; the 2^53 trap cannot reach a seed silently.
- Level hot reload falls out of the GDD's "re-validate on every build" rule with no watcher.
- Layering holds: Foundation knows no record type; `LevelRecord` lives with its Core consumer.

### Negative
- Hand-written `from_document` per owner (about 15 small parsers by UAT-2).
- `.tres` values need a sentinel discipline and a `check()` per class; the inspector shows `-1`
  on a new resource until every value is set.
- STRICT builds re-read tuning and `ui/*.tres` at every match build/screen open (a few small files;
  negligible, dev only).
- Changes to campaign structure (ids, order, new files) still need an app restart in development.

### Neutral
- Level files are named by id with hyphens (`gv-01.json`), an exception to snake_case file
  naming for content (sub-decision 6).

## Risks

- **JSON files missing from an exported package, or `res://` listing different in an export**
  (unverified). Mitigation: P3 export check lists and reads every data file on the device; fallback
  is a generated `assets/data/manifest.json` listing the files, read instead of `list_files`.
- **`OS.is_debug_build()` true in the UAT APK**, so a data error stops a tester's game. Mitigation:
  [Content] tests block bad data before any export; sub-decision 1 makes debug exports STRICT;
  U13 device check logs the tags in a debug and a release APK.
- **`CACHE_MODE_REPLACE` updating or not updating an instance already held** (unverified).
  Mitigation: nothing relies on in-place update — consumers re-fetch at build/screen open.
- **Text `.tres` converted to binary on export** (unverified). Mitigation: always load by the
  `.tres` path through `ResourceLoader`, never read the file as text; checked in P3.
- **A tuning value clamped in a shipped build changes balance silently.** Mitigation: every clamp is
  a logged finding; [Content] tests make a shipped clamp a CI failure.
- **Validator order drift** between GDD and code. Mitigation: each GDD order is a unit test (a
  breach names one rule, as Factions and Unit Roster require).

## GDD Requirements Addressed

TR ids are the provisional ones of `docs/architecture/architecture.md` § Technical Requirements
Baseline; `docs/architecture/tr-registry.yaml` is still `requirements: []`.

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| troop-generation.md | TR-troopgen-004 — Invariants I1–I3 checked at load; values data-driven (§ Invariants I1–I3; I3 shares Rope Links R1, shipped fix lowers `send_interval`) | `tuning/troop_generation.json` via `from_document`; I1/I3 as cross-file checks in the fixed order with the GDD's repair; STRICT stop / LENIENT repair+log |
| rival-ai.md | TR-rival-004 — tuning file with ranges, clamped in shipped builds (Edge Cases: knob out of range; AC: `ai_ties_per_pass` 0 → dev stop, shipped 1) | `tuning/rival_ai.json`; `DataRange.clamp_*` per knob reports ERROR with the repair; policy decides stop vs continue |
| campaign-level-data.md | TR-campaign-001 — one file per level and per region; format by ADR (rule 11, OQ3) | `levels/<id>.json`, `regions/<id>.json` (JSON, AD-3); OQ3 tooling: sub-decision 8 |
| campaign-level-data.md | TR-campaign-002 — missing required field or wrong type → Rejected (rule 2, AC14, AC14e) | `JsonReader` typed fields; whole-number rule for ints; shared failure flag rejects the record; unknown fields noted once |
| campaign-level-data.md | TR-campaign-003 — L1, I2, R3/M2, M3, B1–B8 at campaign load and on every build (rule 8, States table, Bounds) | `CampaignData.load_all()` and `level(id)` run the per-level checks; B3/B5/B7 at load only; `LevelCheckContext` carries tuning, HUD and world-map values |
| campaign-level-data.md | TR-campaign-004 — dev stops naming level, rule, values; shipped drops and logs (rule 8, Edge Cases, AC10, AC12, AC14f, AC14g, AC15) | `DataFinding` (file, subject, rule, values, repair); policy-free validators; `DataPolicy.conclude()`; drop rules in the policy table |
| campaign-level-data.md | TR-campaign-005 — dev hot reload of a level file without restart (rule 11, AC19) | `level(id)` re-reads its file on every build request; editor runs read the project folder |
| campaign-level-data.md | TR-campaign-006 — registers known ids with Save; `next()` and the sequence (rules 7, 9; AC13, AC16) | `known_level_ids()`/`known_region_ids()` (loaded only) passed to `SaveService.register_known_ids` at init step 5 (ADR-0005); sequence built after drops |
| unit-roster-stats.md | TR-roster-001 — three kinds per race filling `UnitStats`; budget checks U1–U3 (rules 12, 13; U1–U6) | `tuning/unit_roster.json` parsed by the roster owner; rule 13's fixed order and repairs run policy-free; read at match build and frozen |
| factions.md | TR-factions-002 — race records in data; fallback to the human (rules 1, 13, 14; Edge Cases) | `tuning/factions.json`; rule 13 checks and repairs; the built-in human record is the one allowed code default; unknown `rival_race` → `human` + finding |
| world-map-regions.md | TR-worldmap-005 — map sizes/timings in a `world_map` UI data file (rule 14; CLD B5 keys) | `ui/world_map.tres` (`WorldMapConfig`, sentinel defaults, `check()`); B5 reads it; texts are ADR-0008's |
| level-hud.md | TR-hud-005 — every size/time in data (rule 15, AC20); strings part → ADR-0008 | `ui/hud.tres` (`HudConfig`); `hud_top_px`, `hud_bottom_px`, `pause_hit_px` also feed CLD B6 |
| menus-screens.md | TR-menus-003 — `menus.tres` data; 24 px floor, overflow to `min_font_px` (rule 13; Tuning `min_font_px` 16–24) | `ui/menus.tres` (`MenusConfig`), range-checked; strings part → ADR-0008 |
| collection-upgrade-screens.md | TR-colscreens-002 (data) — `collection.tres` data (rule 18) | `ui/collection.tres` (`CollectionConfig`), range-checked |

Related, covered elsewhere but running through this pipeline: TR-marching-009 (M1–M7 at load,
ADR-0001), TR-cross-001 (ADR-0002), TR-economy-002 price/amount lookups (ADR-0010).

## Performance Implications
- **CPU**: App-start load of every data file (5 levels, 5 regions, ~8 tuning files at UAT-1,
  ~14 at UAT-2, 4 `.tres`) and all checks: target ≤ 50 ms on the minimum phone (owned and
  gated here; recorded in the P2 spike by ADR-0009). A build request re-reads and re-validates one level: ≤ 5 ms target
  (I2 is 105 pairs at 15 keeps). Nothing runs per frame or per step.
- **Memory**: Parsed records well under 1 MB; `DataDocument` dictionaries are dropped after parsing.
- **Load Time**: Part of the app-start budget above; one extra small file read per match build.
- **Network**: None.

## Migration Plan

No existing code or data. First stories: the Foundation data pieces with `MemoryDataFiles` tests;
then the five prototype maps transcribed to `levels/*.json` and the region records; then each
owner's `from_document` as its system is built. **Rollback plan**: the format choice is isolated
behind `DataLoader`/`JsonReader` and each owner's `from_document`; replacing JSON for one family
(e.g. moving tuning to `.tres`) changes one owner's parser and its files, not the policy or the
report.

## Validation Criteria

- CLD AC4–AC14g and the Unit Roster / Factions / Rival AI load criteria pass as unit tests against
  `MemoryDataFiles`, with the same findings asserted for both policy modes.
- [Content] tests (CLD AC1–AC3, AC13, AC22) pass over the real `res://assets/data/`.
- AC19 passes in an editor run: change `rival.think` in `gv-02.json`, Restart, new value in effect.
- A fixture with an I2 breach and a B1 breach stops a STRICT run listing both (AC12) and, in
  LENIENT, drops the level with one log line (AC15).
- P3: an exported Android build loads the campaign (all five levels listed and parsed).
- U13 device check: STRICT in a debug APK, LENIENT in a release APK (sub-decision 1; read through ADR-0011's `BuildInfo.is_debug`).

## Related

- `docs/architecture/architecture.md` — AD-3; Principle 4; § Module Ownership (`DataLoader`);
  § Data Flow §5; § API Boundaries (`CampaignData`); U2, U12, U13.
- ADR-0001 (match simulation; `MatchContext`, M1–M7), ADR-0002 (composition root), ADR-0003
  (Screen Flow load failure; dev error view placement), ADR-0005 (Save; id registration), ADR-0006
  (rendering reads `HudConfig`), ADR-0008 (strings CSV), ADR-0009 (load-time budget), ADR-0010
  (army data files), ADR-0011 (export: JSON inclusion, `.tres` conversion).
- `design/gdd/campaign-level-data.md` (rules 1, 2, 7–9, 11; Bounds; Edge Cases; OQ3),
  `troop-generation.md`, `troop-marching-clashes.md` (Tuning: "the file layout is an ADR"),
  `rival-ai.md`, `unit-roster-stats.md`, `factions.md`, `world-map-regions.md`, `level-hud.md`,
  `menus-screens.md`, `collection-upgrade-screens.md`.

## Decisions taken (2026-12-03, user)

1. **Which builds are STRICT** — (a) `OS.is_debug_build()`: editor runs and debug exports stop, release exports repair (read once through ADR-0011's `BuildInfo.is_debug`).
2. **Global tuning file unreadable / key missing or wrong-typed, shipped build** — (a) the file is Rejected and the app treats it as "nothing playable" (Screen Flow rule 11).
3. **Dev hot reload trigger for tuning JSON and `ui/*.tres`** — (a) STRICT builds re-read at every match build / screen open.
4. **What "the development build stops" looks like** — (a) `push_error` every finding and show a bare `DataErrorView`.
5. **Tuning file layout** — (a) one file per owning GDD, `tuning/<owner>.json`.
6. **Level and region file names** — (a) stem = id verbatim (`gv-01.json`), dev warning when stem and `id` differ.
7. **`.tres` script defaults** — (a) out-of-range sentinels (`-1`).
8. **CLD OQ3 authoring tooling** — (a) hand-written JSON + hot reload + [Content] tests for UAT; a layout editor before region 3.

## Gaps found in architecture.md (reported, not papered over)

- `docs/architecture/architecture.md:233` marks `DataLoader.reload_level(id)` "(dev)", but CLD rule 8
  re-parses and re-validates a level on every build request in every build; this ADR makes it an
  all-builds call (taking the file path recorded at campaign load).
- `docs/architecture/architecture.md:233` gives `DataLoader` ownership of "parsed content and
  tuning records"; Foundation cannot hold Core/Feature record types. This ADR splits it:
  `DataLoader` owns documents and the policy; each owner owns its typed records.
- `docs/architecture/architecture.md:582` — `CampaignData.level(id)` returns "null + reason" but the
  signature has no reason channel; this ADR adds `last_failure() -> Array[DataFinding]`.
- `docs/architecture/architecture.md:192/253` — `LevelRecord`'s home is not stated; this ADR puts it
  in Core (`src/core/match/level_record.gd`) to keep "Core never imports Feature".
- `docs/architecture/architecture.md:227` — Screen Flow's "transitions table (data)" has no format;
  by this ADR's rule it is JSON if it carries rules (ADR-0003 to state).
- `docs/architecture/tr-registry.yaml` holds no requirements; every TR id cited is provisional.

## Authoring checks (this draft)

- Engine validation (step 5.5): NOT ASSESSED — the drafting subagent had no `Agent` tool to spawn
  `godot-specialist`; the main session should run it before the write approval.
- TD-ADR: skipped — lean mode.
- GDD sync: checked the 10 GDDs in GDD Requirements Addressed by search for the file, field and
  method names this ADR uses; no renamed names. The new names (`last_failure()`,
  `known_level_ids()`, `LevelCheckContext`, `DataPolicy` …) appear in no GDD and rename nothing.
