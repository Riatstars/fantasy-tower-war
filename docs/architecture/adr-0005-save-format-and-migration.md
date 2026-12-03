# ADR-0005: Save format, location, atomic write, backup, schema versions and the migration registry

## Status
Proposed

## Date
2026-12-03

## Last Verified
2026-12-03 (against Godot 4.7.2 P4 results, `docs/engine-reference/godot/modules/core-platform.md`, and the Approved Save & Progress GDD)

## Decision Makers
User (AD-4 and the 2026-12-02 design decisions; sub-decisions 1–7, the shared message payload and the init order, 2026-12-03 — see § Decisions taken); technical-director (drafting)

## Summary
Save & Progress needs one storage format, one place on the device, a write that never destroys the last good copy, and a way to bring a UAT-1 save up to UAT-2 without paying anything twice. Decided (AD-4): JSON text in `user://` (`progress.json`, `.bak`, `.tmp`, `settings.json`), written temp → verify → rename live → backup → rename temp → live, schema v1 at UAT-1 and pure migration steps v1→v2 `wallet`, v2→v3 `cards`, v3→v4 `collection`, v4→v5 `stars` registered with `SaveService.register_migration`, with one "progress updated" message built from the steps' grant notes.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | Core (file I/O, JSON) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH — 4.4–4.7 are post-cutoff; there was no Core module until P4 (2026-12-03) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`; `breaking-changes.md` (Core: `FileAccess.store_*` returns `bool`, 4.4); `deprecated-apis.md` (nothing in this domain); `modules/core-platform.md` (Files and saves, JSON); `verification/2026-12-03-p4/report.md` §U1, §U2; `verification/2026-12-03-p4/out_u1.txt` |
| **Post-Cutoff APIs Used** | `FileAccess.store_string() -> bool` (4.4); `@abstract` (4.5) for `SaveStorage` |
| **Verification Required** | (1) P2 on the reference-class Android phone: `rename_absolute` over and onto `user://` paths, a full write ≤ 50 ms (AC22), kill-during-write leaves a loadable live or backup; (2) the two APIs marked "unverified" below; (3) iOS on-device when the iOS target is scheduled |

| Engine API | Used for | Version risk | Verified where |
|---|---|---|---|
| `FileAccess.open(path, flags) -> FileAccess` (null on failure), `FileAccess.get_open_error() -> Error` | Open temp for write, re-open for read, read live/backup | HIGH (no pre-P4 doc) | `modules/core-platform.md` § Files and saves; `verification/2026-12-03-p4/out_u1.txt` (Windows run) |
| `FileAccess.store_string(s) -> bool` | Write the JSON text; checked every call | 4.4 change (was `void`) | `breaking-changes.md` Core row; `out_u1.txt` ("store_string returned true type bool") |
| `FileAccess.close()`, `FileAccess.get_as_text()`, `FileAccess.get_error()` | Close before rename; verify read | HIGH | `out_u1.txt`; `report.md` §U1 |
| `FileAccess.flush()` | Not relied on (no fsync) | — | `report.md` §U1 ("flush() only flushes stdio buffers") |
| `FileAccess.file_exists(path) -> bool` | Rotation guard, first save, missing-vs-damaged | HIGH | `out_u1.txt` |
| `DirAccess.rename_absolute(from, to) -> Error` | live → backup (replacing the old backup), temp → live, quarantine | HIGH | `report.md` §U1: replaces an existing target on Windows (remove + `MoveFileW`, not atomic), Android and iOS (POSIX `rename`, atomic) — Windows probe run; **Android/iOS from 4.7.2 source only, on-device confirmation is a P2 follow-up** |
| `DirAccess.remove_absolute(path) -> Error` | Temp cleanup, delete progress, pruning `.corrupt` files (never in the rotation) | HIGH | `report.md` §U1: returns `FAILED` on a missing file (guard with `file_exists`) |
| `user://` | Save directory | HIGH | `report.md` §U1: Android `Context.getFilesDir()`; iOS app `Documents`; Windows `%APPDATA%/Godot/app_userdata/<name>/` — from source; on-device P2 |
| `JSON.stringify(data, indent, sort_keys := true, full_precision := false)` | Serialise | HIGH | `modules/core-platform.md` § JSON; `report.md` §U2 |
| `JSON.new().parse(text) -> Error`, `get_data()`, `get_error_line()`, `get_error_message()` | Parse with a reason, no ERROR log spam | HIGH | `report.md` §U2 |
| `DirAccess.get_files_at(path) -> PackedStringArray` | List `.corrupt` files to prune to `corrupt_pairs_kept` | HIGH | **verified on Windows 4.7.2** (engine check 2026-12-03: sorted list; a missing folder returns `[]` plus an engine ERROR — check `DirAccess.dir_exists_absolute()` first); Android in P2 |
| `Time.get_unix_time_from_system() -> float` | The injected clock (`saved_at`, quarantine stamp); bound in `AppRoot`, never called by `SaveService` | MEDIUM | **unverified — confirm in P2 spike** (only `Time.get_ticks_usec()` is verified, U15) |
| `Dictionary.duplicate(true)`, typed signals, `Callable.call()` | Migration copy, events, steps | LOW (pre-4.4, unchanged in 4.4–4.7 tables) | `breaking-changes.md` (no entry) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (composition root: who constructs `SaveService`/`FileSaveStorage`, registration and wiring order, the end-of-frame hook). ADR-0004 for the save tuning file's loader and its validation policy |
| **Enables** | ADR-0010 (army-layer contracts: the contents of the `wallet`, `cards`, `collection`, `stars` blocks and the bodies of their migration steps). Consumed by ADR-0003 (message queue, background retry, TR-save-010) and ADR-0008 (message text keys) |
| **Blocks** | Save & Progress epic (all stories); Level State's recording story (TR-levelstate-004); World Map conquest-record story (TR-worldmap-002, 004); every UAT-2 story that reports a block |
| **Ordering Note** | Implementation may start on `MemorySaveStorage` before P2; `FileSaveStorage` is not Accepted for shipping until the P2 on-device rename and write-time checks pass |

## Context

### Problem Statement
The Save GDD (Approved) fixes the behaviour — two files, one backup, merge-only progress, pure migration steps, five one-time messages — but leaves the format, location and write mechanics to architecture (its OQ1, OQ2, OQ7), and Faction Collection OQ7 and Currencies & Economy AC22 wait on the migration version numbers. Every system that records progress (Level State, World Map, the four army services) calls into this, so it must be fixed before the first Foundation story.

### Constraints
- No autoloads; `SaveService` is a pure `RefCounted` that calls no other system (AD-2, Save direction rule).
- GDScript has no exceptions: failure must be a returned value.
- Every JSON number parses as `float`; integers above 2^53 lose precision (U2).
- No fsync API: durability across power loss is not guaranteed; the re-read and the backup are the safety net (U1).
- Windows `rename` over an existing file is remove + move, not atomic (U1). Phones are POSIX (atomic).
- Unit tests may not touch the file system (coding standards): storage sits behind an adapter with a memory fake.

### Requirements
- One synchronous write per `flush()`; writes never overlap; a failed write leaves live and backup untouched (Save rule 7).
- Unknown ids, unknown blocks and unknown keys survive a load-and-write unchanged (rules 9, 10).
- Byte-portable between devices (rule 13).
- A full MVP profile write ≤ 50 ms on the reference-class phone (AC22, TR-save-009; budget owned by ADR-0009).

## Decision

**Format and location (AD-4).** The progress profile and the settings are UTF-8 JSON text in `user://`. No obfuscation in UAT (deferred to the store build). Files:

| File | Purpose |
|---|---|
| `user://progress.json` | Live progress profile |
| `user://progress.json.bak` | The single backup (the previous live) |
| `user://progress.json.tmp` | Write staging; deleted on launch if present |
| `user://progress.json.corrupt-<unix_s>` / `progress.json.bak.corrupt-<unix_s>` | Quarantined damaged files; the newest `corrupt_pairs_kept` (default 3) stamps kept |
| `user://settings.json` (+ `settings.json.tmp`) | Settings; written safely, no backup, no migration |

**Profile shape (schema v1, UAT-1).** Keys are strings; `JSON.stringify(profile, "\t", true, true)` (tab indent for support readability, sorted keys, full float precision):

```json
{
  "version": 1,
  "saved_at": 1764756900,
  "first_run_done": false,
  "map_position": "gv-02",
  "levels": { "gv-01": { "beaten": true, "best_stars": 1, "best_time": 95.0, "plays": 2 } },
  "conquered": ["gv"],
  "blocks": {}
}
```

`best_time` is `null` until the first win. `saved_at` is whole Unix seconds from the injected clock. `blocks` exists from v1 (empty) so the top-level shape never changes; UAT-2 fills it. Each block's content is owned by its system (ADR-0010) and stored opaque. Settings: `{"version": 1, "values": {…}}`; keys come with the Settings GDD (Vertical Slice).

**Number typing on load.** Because every parsed number is `float`, the loader normalises Save-owned integer fields (`version`, `best_stars`, `plays`, `saved_at`) with `int()` after checking the value is finite (`is_finite()`), within [0, 2^53] and a whole number (ADR-0010 guideline 5; `int()` of INF is INT64_MIN, core-platform.md), so the in-memory profile always holds `int` and writes `3`, not `3.0`. Block contents are handed to owners as parsed (numbers are `float`); each owner normalises its own block when it reads it (contract for ADR-0010). No value stored in a save may exceed 2^53; a 64-bit value would be stored as a string (none exists in UAT). A wrong-typed Save-owned field takes its fresh default and is logged, not treated as damage; a root that is not an object, or a missing, non-finite, non-whole or below-1 `version`, is damage (decided 2026-12-03, user, sub-decision 5).

**Write protocol (`FileSaveStorage.write_atomic`, AD-4 as amended 2026-12-03, user, sub-decision 1).** Steps, each failure returning `false` and leaving live and backup as they were:

1. Write the temp: open `progress.json.tmp` for write; `null` → fail (log `get_open_error()`). `store_string(text)`, checking the returned `bool` of every `store_*` call; `false` → close, remove temp, fail.
2. `close()` the temp.
3. Re-open the temp for read, `get_as_text()`, `close()`, `JSON.new().parse()` must return `OK` and the parsed `version` must equal the one written. Otherwise remove temp, fail.
4. **Only if a live file exists:** rename live → backup. The rename replaces an existing backup (P4/U1): atomic on Android and iOS (POSIX `rename`), remove + move inside the engine on Windows. If no live file exists (first save, or a previous write stopped between steps 4 and 5), skip step 4 entirely: the backup — then the only good copy — is never touched.
5. Rename temp → live.

AD-4's separate removal of the old backup before step 4 is dropped (sub-decision 1): on the phones a failure can no longer leave the profile with no backup, and on Windows the engine does the same remove + move either way. A kill between steps 4 and 5 leaves no live file and the previous live as backup: the next launch loads the backup silently (AC17) and deletes the temp, losing at most the last reported change. Settings use steps 1–3 and then rename temp → `settings.json` directly (replace-rename; no backup).

**Load (`SaveService.load_profile`, once, before the Title: ADR-0002 init step 6, after `ScreenFlow` is connected to Save's message signals at step 5).** Delete any `.tmp`. Read live: *missing* → read backup (loads with no message; neither → Fresh, no message); *damaged* → read backup (loads → `restored_backup`, and the damaged live is quarantined at once so a later rotation never moves it into the backup slot — decided 2026-12-03, user, sub-decision 2; backup also damaged or missing → both quarantined, Fresh, `unreadable`). A file is *damaged* if it cannot be read, does not parse, has no valid `version`, or a migration step fails. `version` > current → Read-only session, fresh profile in memory, `newer_version`, no file touched. `version` < current → migrate (below). Then the rule 10 checks on the current-version profile: ranges clamped, stars/time cleared on a not-beaten level, unknown level/region ids kept and ignored, the held-goals count when goal names are registered. A non-migrated load with corrections is Dirty (written at the first end-of-frame flush); a migrated load is written back at once with its corrections in the same write. `saved_at` and size above `save_size_warning_kb` are logged only.

**Migration registry.** Each schema change is one pure step from N to N+1, registered at start-up (init order step 5, ADR-0002) by the owning service as a `Callable` bound to its own read-only data (level data, economy amounts):

| Step | Registered by | Creates / does | Grant note |
|---|---|---|---|
| v1 → v2 | `Wallet` (Currencies & Economy rule 12) | `blocks.wallet` with four zero totals | none |
| v2 → v3 | `UnitCards` (Unit Cards rule 15) | `blocks.cards` empty | none |
| v3 → v4 | `RaceCollection` (Faction Collection rule 16) | `blocks.collection` `unlocked` empty, `active` `human` | none |
| v4 → v5 | `StarsRewards` (Stars & Rewards rule 10) | `blocks.stars` held goals; rewrites best stars; adds star gold and region diamonds into the copy's `blocks.wallet` (amounts and `balance_cap` from economy data) | gold and diamonds actually added |

UAT-1 ships at v1 with no steps; UAT-2 ships at v5. This answers Save OQ7, Faction Collection OQ7 (its step ends at **v4**) and Currencies & Economy AC22 (`wallet` step v1→v2 is lower than `stars` v4→v5). The current version is 1 + the number of registered steps; registration must be contiguous from 1 in ascending order, and a gap or duplicate is a development-build error (decided 2026-12-03, user, sub-decision 6). A build that forgot a step therefore sees a v5 file as newer and goes Read-only: the safe failure.

Migration runs on `profile.duplicate(true)`. For each step Save calls `step.call(copy, ctx)`; the step may mutate and must return the copy (never touching live services, never raising events). A returned value that is not a non-empty `Dictionary` (including the `null` a step yields after a GDScript runtime error), or `ctx.fail(reason)`, is a failure; on success Save continues with the returned `Dictionary`, never with the argument it passed: the whole copy and the context are discarded and the file is *damaged* (backup, then fresh), so nothing a step granted survives (AC18, AC32). After each successful step Save sets `version` = N+1. Steps report grants with `ctx.add_grant(gold, diamonds)` — returned data in the context, not a call (architecture §4; the GDD's "grant note beside the profile").

**One-time message payload (decided 2026-12-03, user; shared with ADR-0002, ADR-0003, ADR-0008, ADR-0010).** Every one-time message Save raises has one shape: `message_raised(id: StringName, payload: Dictionary)` with payload `{text_key: StringName, args: Dictionary}`. Save picks the key (Save rule 14; sub-decision 4); Screen Flow queues the payload unchanged; Menus only formats it with `Strings.text(text_key, args)`. `args` holds exactly the placeholders the key uses:

| `id` | `text_key` | `args` |
|---|---|---|
| `restored_backup` | `msg_restored_backup` | `{}` |
| `unreadable` | `msg_unreadable` | `{}` |
| `newer_version` | `msg_newer_version` | `{}` |
| `not_saved` | `msg_not_saved` | `{}` |
| `progress_updated` | `msg_progress_updated` (both > 0) / `msg_progress_updated_gold` (diamonds 0) / `msg_progress_updated_diamonds` (gold 0) | `{gold: g, diamonds: d}` / `{gold: g}` / `{diamonds: d}` (`int`) |

Example: `message_raised(&"progress_updated", {text_key: &"msg_progress_updated_gold", args: {gold: 300}})`. This settles ADR-0002 gap G2: the GDDs' event "progress updated with gold and diamonds" (Save rule 14, Screen Flow AC31) is this message.

**"Progress updated" message (decided 2026-12-02).** After a migrated load, Save sums the grant notes. If both sums are 0, nothing is raised. Otherwise Save raises `progress_updated` in the shape above. It is raised after the first successful write of the migrated profile: right after a successful write-back, after any `restored_backup` message; if the write-back fails, `not_saved` is raised instead and `progress_updated` is held until the first successful write of the session (alongside `save_recovered`). Never raised in Read-only. If the session ends with no successful write, the next launch migrates again and raises it then.

**Flush and failure streak.** `report_*`/`record_*`/`set_*` merge into memory and set a "changed since last attempt" flag. `end_of_frame()` (called by `AppRoot`'s end-of-frame hook, ADR-0002) calls `flush()` only when that flag is set. `flush()` is synchronous: serialise once, `write_atomic` once, update state, then emit signals. In Read-only it writes nothing and returns `true`. A first failure after a success (or after launch) raises `not_saved`; further failures in the streak raise nothing; the success that ends a streak raises `save_recovered` (and any held `progress_updated`). Retry on app background (TR-save-010) is ADR-0003's wiring into `on_app_backgrounded()`.

**One write per recorded outcome.** Level State: `score_win` → `record_level_result` (or `record_level_played`) → `flush()` → result overlay request (TR-levelstate-004). World Map conquest (decided 2026-12-02, P4-I1): `score_conquest` (UAT-2) → `record_region_conquered` → `set_map_position` (only if the return position has not been reported yet in this visit) → `flush()`. Save's guarantee that makes this one write: every report made before a `flush()` goes into that write, and the following `end_of_frame()` writes nothing if nothing was reported after it. The order of the reports before the flush does not matter to Save; the order above is World Map rule 6 / AC28's.

### Architecture Diagram

```
 Level State / World Map / army services        AppRoot (end-of-frame hook, ADR-0002)
        │ record_* / report_block / flush()            │ end_of_frame()
        ▼                                              ▼
 ┌──────────────── SaveService (pure, RefCounted) ────────────────┐
 │ profile (Dict) · settings · state · streak · registries         │──► signals: message_raised(id, {text_key, args}),
 │ MigrationRegistry: [v1→2 wallet][v2→3 cards][v3→4 coll][v4→5 stars]   save_recovered, profile_reset
 │      run on duplicate(true) with MigrationContext (grant notes)  │      (→ ScreenFlow, army services)
 └───────────────┬─────────────────────────────────────────────────┘
                 │ read / exists / write_atomic / quarantine / delete
        ┌────────┴─────────┐
  FileSaveStorage     MemorySaveStorage (tests; fault injection per protocol step)
        │ FileAccess / DirAccess / JSON
  user://progress.json  .bak  .tmp  .corrupt-<unix_s>   settings.json
```

### Key Interfaces

Consistent with architecture.md § API Boundaries "Foundation: Save & Progress"; additions are marked `# ADR-0005 addition` and listed in the report.

```gdscript
## Storage adapter. Only FileSaveStorage touches the engine's file APIs.
@abstract
class_name SaveStorage extends RefCounted
## kind: &"progress", &"progress_backup", &"settings"
## Returns true if the file for `kind` exists.                           # ADR-0005 addition
@abstract func exists(kind: StringName) -> bool
## Returns the file's text, or "" if it cannot be read (check exists() first).
@abstract func read(kind: StringName) -> String
## Temp, store (every bool checked), close, re-open and parse, rotate, rename. False = nothing changed.
@abstract func write_atomic(kind: StringName, text: String) -> bool
## Renames the file for `kind` to <name>.corrupt-<unix_s> (clock injected at construction); prunes to corrupt_pairs_kept stamps.
@abstract func quarantine(kind: StringName) -> void
## Deletes the file for `kind`. True if it is gone afterwards (missing counts as gone).
@abstract func delete(kind: StringName) -> bool
## Deletes leftover *.tmp files. Called once at the start of a load.   # ADR-0005 addition
@abstract func remove_temp_files() -> void

class_name FileSaveStorage extends SaveStorage
## root defaults to "user://"; tests pass a temp folder. tuning from assets/data/tuning/save.json,
## loaded at ADR-0002 init step 2 before this is built (sub-decision 7).
func _init(root: String, tuning: SaveTuning, clock: Callable) -> void

## Passed to every migration step. Data only; discarded with the copy on failure.
class_name MigrationContext extends RefCounted
## The version the step migrates from.
var from_version: int
## Records gold and diamonds a step actually added to the copy's wallet (after balance_cap).
func add_grant(gold: int, diamonds: int) -> void
## Marks the step failed; the copy is discarded and the file treated as damaged.
func fail(reason: String) -> void
func failed() -> bool
func grant_gold() -> int
func grant_diamonds() -> int

class_name SaveService extends RefCounted
## id: restored_backup, unreadable, newer_version, not_saved, progress_updated.
## payload: {text_key: StringName, args: Dictionary} — see § One-time message payload.
signal message_raised(id: StringName, payload: Dictionary)
signal save_recovered
signal profile_reset
## clock() -> int unix seconds. log: injected Log (ADR-0002 sub-decision 6). Built at ADR-0002 init step 5.
func _init(storage: SaveStorage, clock: Callable, log: Log) -> void
## step(profile: Dictionary, ctx: MigrationContext) -> Dictionary; return {} or call ctx.fail() on failure.
## Must be called in ascending from_version order starting at 1, before load_profile().
func register_migration(from_version: int, step: Callable) -> void
## 1 + number of registered steps (1 in UAT-1, 5 in UAT-2).          # ADR-0005 addition
func current_version() -> int
## Retries once if the profile is Dirty from a failed write (TR-save-010; wired by ADR-0003). # ADR-0005 addition
func on_app_backgrounded() -> void
# … every other method exactly as architecture.md § API Boundaries (register_known_ids,
# register_goal_names, load_settings, load_profile, record_*, set_map_position,
# set_first_run_done, report_block, block, flush, end_of_frame, delete_progress, getters).
```

### Implementation Guidelines
- `SaveService` must never call another system; steps are `Callable`s it invokes on data only (Save direction rule).
- Every `store_*` return value must be checked; a write must never be reported successful without the re-open-and-parse.
- `write_atomic` must never remove or rotate the backup when no live file exists.
- Migration must run on `duplicate(true)`; a failed step must discard the copy and its context entirely.
- Steps must not set `version`, call `add_currency`/`report_block`, emit signals, or read the wall clock.
- Load must use `JSON.new().parse()`, never `JSON.parse_string()` (no reason, ERROR log noise; U2).
- Never compare parsed JSON numbers with `is int`; normalise Save-owned integers on load; never store a value > 2^53 as a JSON number.
- Dictionary keys in the profile must be `String` (convert `StringName` block names and ids with `String()`).
- Getters must return copies or values; no caller may hold a reference into the profile.
- Signals must be emitted only after the write and the state update are complete.
- `delete_progress()` deletes live, backup and temp; if either of live/backup could not be deleted the profile is Dirty (rule 11); it raises `profile_reset` before returning.
- Settings follow the same write, no backup, no migration, no messages; a missing/damaged/newer settings file becomes defaults (logged).
- Unit tests use `MemorySaveStorage` with fault injection at each protocol step (open, store, re-read, rename live → backup, rename temp → live, delete); `FileSaveStorage` is covered by integration tests in a temp folder.
- Check the folder exists (`DirAccess.dir_exists_absolute()`) before `DirAccess.get_files_at()`: a missing folder returns [] but logs an engine ERROR (verified 4.7.2).

## Alternatives Considered

### Alternative 1: `ConfigFile`
- **Description**: INI-style sections and keys.
- **Pros**: Built in, readable.
- **Cons**: Awkward nesting for per-level records and opaque named blocks; its own number typing.
- **Rejection Reason**: Named blocks and unknown-key preservation map naturally onto JSON objects (AD-4).

### Alternative 2: Binary `store_var` or a saved `Resource` (`.tres`/`.res`)
- **Description**: Serialise Variants or a custom Resource.
- **Pros**: Typed values round-trip (no float-for-int issue); less code.
- **Cons**: Opaque for support; a user-writable `.tres` can carry script references and run code on load; harder to keep unknown blocks byte-for-byte.
- **Rejection Reason**: Security and readability (AD-4).

### Alternative 3: Obfuscation or checksum in UAT
- **Description**: XOR/encrypt or sign the file.
- **Pros**: Deters casual editing of currencies.
- **Cons**: Harder support; no UAT need.
- **Rejection Reason**: Deferred to the store build (AD-4, Required ADRs "can defer").

## Consequences

### Positive
- Every Save AC except the device ones (AC22, AC23) is testable headless with `MemorySaveStorage`.
- Unknown ids/blocks/keys survive, so content updates and newer blocks never destroy progress.
- A migrated grant can never be paid twice: steps are pure and a failure discards the copy.
- A conquest and a level win are each exactly one write.

### Negative
- JSON's float numbers force a normalisation pass on Save's fields and on every owner's block.
- The file is player-editable in UAT (accepted; obfuscation deferred).
- No fsync: after a power loss on some file systems the live file may be empty or torn; the backup then restores it with a message, losing the last write.
- Windows (desktop playtest only) rotation is not atomic; a crash there can leave no live file (backup loads silently).

## Risks
- **On-device rename differs from the source reading** (e.g. a vendor file system, EXDEV) — P2 runs the protocol on the reference phone; `DirAccessUnix::rename` falls back to copy + remove on EXDEV (U1), which is not atomic, but `user://` files share one directory so EXDEV should not occur.
- **Write time > 50 ms on eMMC** — the re-read and two renames are metadata-heavy; measured in P2 (ADR-0009). Mitigation if it fails: drop the re-read to a size check (the separate backup removal is already gone, sub-decision 1).
- **iOS `Documents` is visible in the Files app if file sharing is enabled in the export, and is backed up to iCloud** (U1) — ADR-0011 must not enable `UIFileSharingEnabled`/`LSSupportsOpeningDocumentsInPlace`; iCloud/Android Auto Backup restoring a save to another device is acceptable because the file is portable (rule 13) — unverified for Android Auto Backup.
- **A GDScript runtime error inside a step in a release build** may not surface as a returned failure (unverified behaviour) — steps must validate their inputs and use `ctx.fail()`; a release-build test of a faulty step runs in P2.
- **Launch messages emitted before Screen Flow listens** would be lost — prevented by ADR-0002's init order (`ScreenFlow` connected at step 5, `load_profile()` at step 6; sub-decision 3); the composition integration test covers it.

## GDD Requirements Addressed

TR ids are provisional (architecture.md § Technical Requirements Baseline; `tr-registry.yaml` is still empty).

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| save-progress.md | TR-save-001: separate progress and settings files; settings no backup, no migration (rule 2, AC5) | `progress.json` vs `settings.json`; settings write without rotation; defaults on any settings failure |
| save-progress.md | TR-save-002: end-of-frame flush when changed; synchronous `flush()`; no overlap (rule 6, AC15, AC16, AC27) | Changed-since-attempt flag; `end_of_frame()`; single-threaded synchronous `write_atomic`; signals after the write |
| save-progress.md | TR-save-003: temp, verify, replace; single backup; `.corrupt` pairs keep 3 (rules 7, 8, AC7–AC10, AC17) | Write protocol steps 1–5 with the no-live guard; load path; `quarantine(kind)` pruned to `corrupt_pairs_kept` |
| save-progress.md | TR-save-004: schema version; pure steps N→N+1 on a copy; checks after last step; write-back (rules 9, 10, AC11, AC18, AC32, AC35) | Migration registry v1→v5, `duplicate(true)`, `MigrationContext`, rule 10 after the last step, immediate write-back |
| save-progress.md | TR-save-005: newer file → Read-only; `flush()` succeeds without writing (rule 9, AC12, AC28) | `version` > `current_version()` → Read-only; `flush()` returns `true` with no I/O |
| save-progress.md | TR-save-006: merge rules; blocks replaced; unknown ids/blocks kept (rules 5, 6, 10, AC3, AC13, AC30) | Merge in memory; `blocks` stored opaque and replaced; unknown keys never dropped by the loader |
| save-progress.md | TR-save-007: `register_goal_names` count; known ids; skipped when absent (rule 10, AC29) | Registrations before `load_profile`; checks skipped when a registry is empty |
| save-progress.md | TR-save-009: write ≤ 50 ms on the target phone (AC22) | Small text profile, one write per flush; measured in P2 under ADR-0009 |
| level-state-match-flow.md | TR-levelstate-004: `score_win` → record → synchronous `flush()` before the overlay (Level State rule 6; Save AC20) | `flush()` is synchronous and returns the result before Level State requests the overlay |
| currencies-economy.md | TR-economy-003: `wallet` migration step; validation on load (rule 12, AC22) | Step v1→v2, registered by `Wallet`; lower than `stars` v4→v5; owner validates its block on read |
| stars-rewards.md | TR-stars-003: `register_goal_names` before Save loads (rule 9) | Registration before `load_profile()`; step v4→v5 returns its grant note through `ctx.add_grant` |
| world-map-regions.md | TR-worldmap-002: `score_conquest` → `record_region_conquered` → `flush()` once per region (rule 6, AC6, AC24) | One write per flush guarantee; order recorded as World Map's |
| world-map-regions.md | TR-worldmap-004: `set_map_position` timing (rule 9, AC12, AC28) | Before the conquest flush when a region is pending (one write), else at Idle (end-of-frame flush) |
| save-progress.md | Rule 14 / AC36: one "progress updated" message after migration | Sum of grant notes; `message_raised(&"progress_updated", {text_key, args})` with Save's key choice; held until the first successful write |
| faction-collection-unlocks.md | OQ7 (first half): schema version of its step; rule 16, AC15 | v3→v4 |

## Performance Implications
- **CPU**: Stringify + parse of a UAT-2 profile (5 levels, 4 small blocks, ~2 KB) is well under 1 ms; only on a reported change, never per frame.
- **Memory**: The profile and one transient deep copy during migration: a few KB.
- **Load Time**: One read (two on a backup restore), one parse, ≤ 4 migration steps once per save lifetime, one write-back.
- **Network**: None.
- **Write**: ≤ 50 ms target on the reference-class phone (ADR-0009), dominated by open/close and two renames on eMMC.

## Migration Plan
Greenfield: no save code exists. UAT-1 ships schema v1 with no registered steps. UAT-2 adds the four steps in the order above, each with its owner's story; an internal UAT-1 save is the AC36 fixture.

## Validation Criteria
- Save AC1–AC19, AC25–AC36 pass as unit tests on `MemorySaveStorage`, including fault injection at each protocol step (a failure at step 4, rename live → backup, and a failure at step 5, rename temp → live, each followed by a relaunch, must still load the previous good profile; with no live file, a write never touches the backup).
- `FileSaveStorage` integration tests in a temp folder on Windows: rotation, quarantine and pruning, temp cleanup.
- P2 on the reference-class Android phone: protocol runs on `user://`; full write ≤ 50 ms (AC22); app killed mid-write 20 times leaves a loadable live or backup every time; AC23 survival checks.
- We will know this was right if no UAT tester loses progress and the UAT-1 → UAT-2 migration pays each grant once.

## Related
- ADR-0002 (composition, wiring and end-of-frame hook), ADR-0003 (message queue, background retry), ADR-0004 (save tuning file loader, JSON number policy for content), ADR-0008 (message text keys), ADR-0009 (write budget), ADR-0010 (block contents and step bodies), ADR-0011 (iOS file-sharing flags).
- `design/gdd/save-progress.md` (rules 2–14, AC1–AC36), `world-map-regions.md` (rules 6, 9, AC28), `level-state-match-flow.md` (rule 6), `currencies-economy.md` (rule 12, AC22), `stars-rewards.md` (rules 9, 10), `unit-cards-upgrades.md` (rule 15), `faction-collection-unlocks.md` (rule 16, OQ7).
- Engine validation (godot-specialist) and TD-ADR: not run in this draft — lean mode skips TD-ADR; the godot-specialist check is for the main session to run.

## Decisions taken (2026-12-03, user)

Every recommendation was accepted (decisions file D0), with sub-decision 1 as worded in D2; D3 and D4 add the shared payload and init order.

1. **Backup rotation** — (b) rename live → `.bak` directly, relying on replace-rename; order: write temp, check every `store_*` bool, close, re-open and parse, rename live → backup, rename temp → live; with no live file the backup is never touched.
2. **Damaged live with a good backup** — (a) quarantine the damaged live as `.corrupt-<stamp>` at load.
3. **Launch messages to Screen Flow** — (a) ADR-0002 connects `ScreenFlow` to `message_raised`/`save_recovered` at init step 5, before `load_profile()` at step 6.
4. **Who picks the "progress updated" key** — (a) Save, in the payload's `text_key`.
5. **Wrong-typed Save-owned field** — (a) field default + log; a bad root or `version` is damage.
6. **Current schema version** — (a) 1 + contiguous registered steps; a gap or duplicate is a dev error.
7. **Save tuning file** — (a) `assets/data/tuning/save.json` (`save_size_warning_kb`, `corrupt_pairs_kept`), loaded by ADR-0004's loader at ADR-0002 init step 2 and passed to `FileSaveStorage`.
8. **One-time message payload (D3, cross-ADR)** — `message_raised(id, {text_key: StringName, args: Dictionary})` for every message (§ One-time message payload).
