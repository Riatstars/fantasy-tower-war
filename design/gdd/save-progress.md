# Save & Progress

> **Status**: Approved (lean re-review 2026-11-29, after two revisions the same day; see its review log)
> **Author**: user + Claude
> **Last Updated**: 2026-11-29 (the reward-chain changeset: named blocks, migration order, Delete text; then the review revision: `profile_reset`, `report_block` and `block(name)`, blocks replaced not merged, Read-only state; then the second review revision: migration steps are pure, Stars & Rewards clears stray goals, Delete writes when a file could not be deleted; then the third review revision: rule 10 counts registered goal names only, `register_goal_names`)
> **Last Verified**: 2026-11-22
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Implements Pillar**: 3. Paint the map, grow the army (`design/gdd/game-concept.md` § Pillars)

## Summary

Save & Progress keeps one profile per device holding everything the player has earned outside a match (levels beaten, stars, conquered regions, later currencies and cards) and writes it to the device at the end of the frame of every change (one flush), safely through a temporary file with one backup. Settings live in a separate file so deleting progress keeps them. It exists so the player never presses Save and never loses a result to the phone closing the app; matches themselves are not saved.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `Campaign Level Data (soft, validation only), Stars & Rewards (soft, goal names for one load check)`

## Overview

Save & Progress is the game's memory between sessions. It keeps one profile per device holding
everything the player has earned or chosen outside a match: which levels are unlocked and
beaten, the stars on each, the regions conquered, and later the currencies, unit cards, races
and god powers. It writes that profile to the device at the end of the frame of every change (a level won,
stars awarded, a setting changed) and reads it back when the app starts, so the player never
presses Save and never loses a result to the phone closing the app. A match in progress is not
part of it: matches are short and restart from their level data, as Screen Flow & Scene Manager
already decides.

The system owns the profile's shape, where it lives, how it is written safely and how an old or
damaged file is handled. It does not decide what counts as progress: World Map & Regions decides
when a level unlocks, Stars & Rewards decides how many stars a win is worth, and those systems hand
the result to Save & Progress to keep. Without it, every launch would start the campaign from its
first level.

## Detailed Design

### Core Rules

`systems-designer`, `gameplay-programmer` and `engine-programmer` not consulted — Lean mode. Review manually before production.

1. **One profile per device.** There is exactly one progress profile; no profile picker exists. A second player on the same phone shares it.
2. **Two stores, written separately:** the **progress file** (everything earned in the campaign) and the **settings file** (everything the player chose about the app: volume, mute, vibration, language if added). Deleting progress never touches settings. The settings file is written safely like the progress file (rule 7), with no backup. It has no migration steps and raises no message (decided 2026-11-29): a missing, unreadable or newer-version settings file is replaced by the defaults and logged; a key this build does not know is kept and ignored; a value out of range takes its default. A failed settings write is retried like a failed progress write (rule 6) and raises nothing.
3. **What the progress file holds in MVP:** a schema version; for each level id, its best result (`beaten` yes or no, best stars 0–3 (0 until the level is first won), best time in seconds (**none** until the level is first won; a level with only losses has no time), times played, counting wins and losses but not quits); the set of conquered region ids (meaning "the conquest sequence has been shown"; conquest itself is derived by World Map & Regions from the level results, its F2, decided 2026-11-22); the level the world map last highlighted, so the map opens with the node the player left from highlighted (World Map & Regions rule 9: a highlight only, the map never scrolls); `first_run_done` for the tutorial (false in a fresh profile); and the save's last-written time. Later tiers add currencies (gold, diamonds), owned and upgraded unit cards, unlocked races, the selected race and unlocked god powers. Each of those is added as its own named block by the GDD that owns it, with a schema version bump. The UAT-2 blocks (decided 2026-11-26) are `wallet` (the four currency totals, Currencies & Economy rule 12), `cards` (card levels, Unit Cards & Upgrades rule 15), `collection` (`unlocked` and `active`, Faction Collection & Unlocks rule 2) and `stars` (the held goals per level, Stars & Rewards rule 9). From UAT-2 a level's best stars is the number Stars & Rewards returns from `score_win` (its `held_stars`).
4. **What it never holds:** a match in progress, the current screen, the rival's state, or anything derivable from level data (which levels exist, their layouts, their star thresholds). A level is "unlocked" because the one before it is beaten; that is derived by World Map & Regions, not stored.
5. **Progress only ever grows.** Writes merge: a worse result never replaces a better one (stars, time), and the two are kept independently, the highest stars and the lowest time, even when they come from different wins, `beaten` never goes back to no, a conquered region stays conquered. A level's first win always sets its time: a stored **none** is replaced by any time, and a loss (`record_level_played`) never creates or changes the time or the stars. Apart from the load corrections of rule 10, the only way to lower anything is the explicit "Delete progress" action. This rule covers Save & Progress' own fields (the level results and the conquered set); a named block follows its owner's rules (rule 6).
6. **Who writes:** every owning system reports its change (`record_level_result`, `record_level_played`, `record_region_conquered`, `set_map_position`, `set_first_run_done`, and from UAT-2 its own named block with `report_block(name, data)`, rule 3); Save & Progress takes it into the in-memory profile (a level result is merged by rule 5; a named block is stored as below) and returns at once. **A named block is replaced, not merged** (decided 2026-11-29): Save & Progress stores the block as reported and does not look inside it, with the one exception in rule 10 (the held-goals count). What a block may hold is the owning GDD's rule (the wallet's totals only rise, the higher card level stays, `unlocked` only grows, `active` is the last value set), so a correction that lowers a value stays lowered. An owner reads its block with the getter `block(name)`, at launch once the load of rule 8 has ended (so after every migration step, rule 9) and after `profile_reset` (rule 11); a block that was never reported reads as empty. Gold and diamonds are added through the wallet's `add_currency` (Currencies & Economy rule 6), which is not a call Save & Progress receives: it receives the `wallet` block. **`flush()`** writes every pending change in one synchronous write and returns success or failure; it runs at the end of every frame in which a change was reported since the last flush attempt, and any caller may call it at once. A failed write is therefore retried only by the next reported change, an explicit `flush()` or the app going to the background, never every frame. **Reads** are read-only getters on the in-memory profile, for example `best_time(level_id)` (a time or none) for Menus & Screens' Win overlay; a getter never writes. Writes never overlap. Level State calls `flush()` after recording a result and before asking Screen Flow for the result overlay, so a crash during the overlay loses nothing. Screen Flow never writes (its GDD, Interactions).
7. **Write safely.** Every write goes to a temporary file first, is checked to have been fully written (the engine's write calls return success since 4.4), and only then replaces the live file; the previous live file becomes the single backup. A write that fails leaves the live file and the backup untouched and is reported by `flush()` and the log; the in-memory profile keeps the change and the next flush retries it.
8. **Read on launch, once.** The profile is loaded before the Title shows and kept in memory for the session. The level data and the economy data are loaded before the profile, because validation (rule 10) and Stars & Rewards' migration step (rule 9) read them. If the live file is missing, a fresh profile is created (a new install). If it is present but unreadable or fails validation, the backup is tried; if the backup loads, the game tells the player once that progress was restored from a backup. If both fail, the damaged files are kept under a `.corrupt` name for support, a fresh profile starts, and the player is told once that progress could not be read.
9. **Schema versions.** The file carries a version number. A file older than the current version is migrated step by step on load (each step is a function from version N to N+1 written by the GDD that changed the schema) and written back. **A step is a pure function on the file's data** (decided 2026-11-29): it receives the copy of the profile at version N and the loaded level and economy data, returns the profile at version N+1, calls no live system and raises no event. Running a step is therefore not a call to another system (direction rule): it is data handling registered with Save & Progress, and it runs inside the load, before any owner has read its block (rule 6). If a step fails the copy is thrown away, so nothing it granted survives. Each UAT-2 block has one step that creates it. Currencies & Economy's step (the `wallet` block) runs before Stars & Rewards' step, which gives an old save its held goals and pays its star gold and region diamonds by adding them to the totals in the copy's `wallet` block itself, by Currencies & Economy's amounts and cap; it never calls `add_currency` (Stars & Rewards rule 10; Currencies & Economy rule 12). The `cards` and `collection` steps read no other block, so their place does not matter. A file newer than the game understands (a downgrade) is not loaded: it is kept, a fresh profile starts in memory, writes to the device are refused for the session (a reported change is still merged into the in-memory profile, so the session plays normally), and the player is told that progress this session will not be saved (the player's decision, 2026-11-22). In such a session `flush()` writes nothing and returns success without a write: a refused write is not a failed write, so it never raises "could not be saved" (rule 14) on top of the newer-version message (cross-GDD review R3-W3).
10. **Validation on load:** every value must be in range (stars 0–3, times ≥ 0 or none, level ids and region ids known to Campaign Level Data). A time or stars above 0 stored on a level that is not beaten is cleared (time none, stars 0) and logged. An unknown level or region id (content removed in an update) is kept in the file but ignored, so an update that reorders content never destroys results. An out-of-range value is clamped and logged; a file that cannot be parsed at all is treated as damaged (rule 8). **Named blocks** (decided 2026-11-26): after these checks each UAT-2 block is checked by the rules of the GDD that owns it (`wallet`: Currencies & Economy rule 12; `cards`: Unit Cards & Upgrades rule 15; `collection`: Faction Collection & Unlocks rule 11; `stars`: Stars & Rewards rule 9). Each correction is logged and none is treated as damage. A block whose name this build does not know is kept in the file untouched and written back unchanged, like an unknown id. **Held goals win over best stars:** where a level's best stars differs from the number of goals it holds, best stars is rewritten to that number and logged. Save & Progress makes this one check itself, at load, by counting the goals in the `stars` block; it is the only place it reads inside a named block, and it never changes one. **It counts registered names only** (decided 2026-11-29): before the load of rule 8, Stars & Rewards calls `register_goal_names(names, beaten_goal)` once (its rule 9), where `names` is the set of goals this build knows (`win`, `time`, `clean`) and `beaten_goal` is the one a beaten level always holds (`win`). Save & Progress counts each registered name at most once per level; a name that is not registered is not counted and stays in the block untouched, so the count is 0–3 and equals `held_stars` (Stars & Rewards F2 and AC25). If no names are registered (a UAT-1 build, or a test without Stars & Rewards) this check is skipped and best stars stays as stored. In the count, goals on a level that is not beaten are ignored, so best stars stays 0 there, and a `beaten` level counts as holding `beaten_goal` (`win`) even when its entry is missing or lacks it, so best stars is never rewritten below 1 on a beaten level. Stars & Rewards clears the stray goals and restores the missing `win` itself when it reads the block, and reports it again (its rule 9; decided 2026-11-29). Every other check of a block is run by its owner when the owner reads the block at launch, and an owner that corrects its block reports it again (rule 6).
11. **Delete progress** is a Settings action, offered only when Settings is opened over the Title or the World Map, never during a match (the player's decision, 2026-11-22). It needs Screen Flow's confirmation box; on Yes Screen Flow, which owns the confirmation box, calls **`delete_progress()`** through the one exception in its direction rule (its rule 12): in UAT-1 the box is reached from the newer-version message, and from the Vertical Slice from Settings' entry too (Settings only offers the entry and is already closed when the box shows). The call deletes the progress file and its backup and starts a fresh profile at once (decided 2026-11-22, cross-GDD review R3B2). If both files were deleted, the profile is Fresh and nothing is on disk; if either could not be deleted, the profile is Dirty and the end-of-frame flush overwrites the live file with the fresh profile (decided 2026-11-29), so the old progress cannot load again. Then, before it returns, it raises the event **`profile_reset`** (decided 2026-11-29). Each system that keeps a working copy of a named block (Currencies & Economy, Unit Cards & Upgrades, Faction Collection & Unlocks, Stars & Rewards) listens to it, reads its block again with `block(name)` and finds it empty, so the wallet, the card levels, the collection and the held goals are fresh before the Title shows again. An event keeps the direction rule: Save & Progress calls no system. `profile_reset` is raised by `delete_progress()` only, never at launch; the settings file is kept and the app shows the Title (in UAT-1 the newer-version message is already over the Title, so the Title simply stays, now with the fresh profile). There is no undo. In a read-only session (rule 9, a file from a newer version) Delete progress is still offered, but its confirmation text says it deletes a save from a newer version of the game (the player's decision, 2026-11-22); on Yes both files are deleted, the session stops being read-only and later changes are written normally. **UAT-1 has no Settings screen** (it arrives in the Vertical Slice), so in UAT-1 the newer-version launch message itself carries a second button, **Delete progress**, beside Continue; it opens the same confirmation with the newer-version text (decided 2026-11-22, cross-GDD review B11). From the Vertical Slice, Settings offers Delete progress as above and the message keeps its second button.
12. **Export and import** are not in scope. Progress lives on the device only; there is no account and no cloud copy (brief: Out of scope).
13. **Portability guard.** Nothing in the profile depends on the device (no absolute paths, no screen size), so a future cloud copy could carry the same bytes.
14. **Messages are events.** The one-time messages (restored from backup, could not be read, newer version, could not be saved) are raised as events; Screen Flow shows each as a message box (its Core Rule 12), over the Title at launch. **Could not be saved** is raised at once by the first failed `flush()` after a successful write (or after launch); further failures in the same streak raise nothing more, and the next successful write ends the streak. Screen Flow holds it until no overlay is open (its rule 1), so a failure on a match's deciding step shows after the result overlay, never over it (Level State rule 6).

### States and Transitions

| State | Meaning | Leaves when |
|-------|---------|-------------|
| Not loaded | App starting; no profile in memory | Load succeeds → Loaded, or Dirty when the load corrected a value (rule 10: a clamp, a cleared time or stars, a rewritten best stars), which counts as a reported change and is written by the first end-of-frame flush (decided 2026-11-29); live and backup both fail → Fresh (with a one-time message); the file is newer than the game → Read-only (with a one-time message) |
| Read-only | A file from a newer version is on disk and untouched; a fresh profile is in memory; reported changes are merged in memory, every write to the device is refused and `flush()` returns success without writing (rule 9) | `delete_progress()` confirmed → Fresh, and writes work again (rule 11); otherwise never, for the session |
| Fresh | A new profile in memory, nothing on disk yet | First write → Loaded (the file now exists) |
| Loaded | Profile in memory matches the live file | A change is reported → Dirty |
| Dirty | Memory has a change the file does not | `flush()` succeeds → Loaded; fails → Dirty (retried by the next reported change, an explicit `flush()` or app-to-background; never every frame) |
| Migrating | An older file is being upgraded step by step | Last step done and written back → Loaded; the write-back fails → Dirty, with the migrated profile in memory and "could not be saved" raised (rule 14), and the next launch migrates the old file again, paying nothing twice because a step is pure (rule 9); a step fails → the file is treated as damaged (rule 8) |

Deleting progress goes from any state to Fresh, or to Dirty when a file could not be deleted (rule 11). The settings file has the states Not loaded, Fresh, Loaded and Dirty only (no Read-only, no Migrating; rule 2), kept separately.

### Interactions with Other Systems

**Direction rule.** Save & Progress never calls another system. Owning systems call it to record a change, to read the profile and to `delete_progress()`; it answers with the merged profile and a write result, and it raises events that other systems listen to (the one-time messages, rule 14; `profile_reset`, rule 11). A migration step is not such a call: it is a pure function on the file's data that an owning GDD registers (rule 9). Its one upstream need is soft: it reads Campaign Level Data's known ids for validation only (rule 10), and skips that check if the data is absent, so it stays a foundation with no hard upstream dependency. The goal names Stars & Rewards registers are a need of the same kind: a registered lookup, read for one check and skipped when absent (rule 10).

| System | Direction | Data | Interface owner |
|--------|-----------|------|-----------------|
| World Map & Regions | both | In: `record_region_conquered(region)`, `set_map_position(level)`. Out: per-level results and conquered regions, from which it derives unlocks | World Map & Regions owns the unlock rule; Save & Progress owns the stored shape |
| Level State & Match Flow | in | `record_level_result(level, stars, time)` on a win (it counts the play) or `record_level_played(level)` on a loss, then `flush()`, before it asks Screen Flow for the result overlay. A quit records nothing | Level State decides what a result is; Save & Progress merges it |
| Stars & Rewards (UAT-2) | both | In: the star count for a win (`held_stars`, through Level State's `record_level_result`); its `stars` block (held goals per level), reported inside `score_win`; one migration step (its rule 10); `register_goal_names(names, beaten_goal)`, once, before the load (rule 10). Out: the block on load; `beaten`, best time and the conquered set, which it reads. Gold and diamonds do not come here: Stars & Rewards calls the wallet's `add_currency` (Currencies & Economy rule 6) and Save receives the `wallet` block | Stars & Rewards owns the block's meaning; Save & Progress owns storage |
| Tutorial & Onboarding | both | In: `set_first_run_done()`. Out: `first_run_done` | Tutorial |
| Settings (Vertical Slice) | both | In: every setting change. Out: the settings on launch. Also offers the "Delete progress" entry; Screen Flow calls `delete_progress()` on Yes (rule 11; in UAT-1 the newer-version message carries the entry instead) | Settings owns the values; Save & Progress owns the file |
| Currencies & Economy, Unit Cards & Upgrades, Faction Collection & Unlocks, Stars & Rewards (UAT-2) | both | Each adds its own named block and a schema migration step: `wallet`, `cards`, `collection` (`unlocked`, `active`) and `stars` (held goals per level; rule 3). In: the block on every change, with `report_block(name, data)`, stored as reported (rule 6). Out: the block, read with `block(name)` at launch and after a reset; the `profile_reset` event (rule 11) | Each owning GDD owns its block's shape, its growth rule and its check; Save & Progress owns storage and the event |
| Screen Flow & Scene Manager | both | Out: the one-time message events, which Screen Flow shows as message boxes; the confirmation box for Delete progress is its UI. In: on Yes in the Delete confirmation (UAT-1: reached from the newer-version message; from the Vertical Slice from Settings too), Screen Flow calls `delete_progress()` (its one write here, through its direction-rule exception; rule 11); it reads and records nothing else | Save & Progress raises and owns `delete_progress()`; Screen Flow shows and calls it |
| Mobile Platform Integration | in | App-to-background event: if the profile is Dirty from a failed write, retry once. In UAT-1, before that GDD exists, Save & Progress reads the engine's own application-background notification directly (as Screen Flow does for Pause, its Interactions); Mobile Platform Integration takes that glue over from the Vertical Slice | Mobile Platform Integration reports (UAT-1: the engine notification); Save & Progress retries |
| Menus & Screens | out | Draws the message boxes Screen Flow opens for the one-time messages; reads `best_time(level_id)` for the Win overlay (its F1), read-only | Menus & Screens draws and reads; Save & Progress owns the getter |

## Formulas

None. This system defines no numeric rule a balance pass would tune. Its numbers are structural: the schema version (an integer that only rises), one backup copy, and the ranges it validates (stars 0–3, times ≥ 0), which are owned by Stars & Rewards and Level State. The merge rule in Core Rule 5 is a comparison (keep the better of two results), not a formula.

## Edge Cases

`systems-designer` not consulted — Lean mode. Review manually before production.

**Writing**
- **If the device is out of space or the write fails for any reason**: the live file and backup are untouched; the change stays in memory (Dirty); the caller is told the write failed; the failure is logged. The next reported change, an explicit `flush()` and the app-to-background event each retry once; nothing retries every frame. The first failure of a streak raises the one-time message "Progress could not be saved" at once (Rule 14), and Screen Flow shows it when no overlay is open; later failures in the same streak raise nothing.
- **If the app is killed between the temporary write and the replace**: the live file is still the previous good one; the temporary file is deleted on the next launch. At most the last reported change is lost, never the file.
- **If two changes are reported on the same frame** (for example a region conquered and a map position, or any two records a test injects): both are merged in memory, then the end-of-frame flush writes once with both. A level result and a region conquest never share a frame in normal play (World Map records the conquest on the map, after its fog clear).
- **If a change is reported after a flush in the same frame**: it is merged and written by the next flush (the end of that frame); flushes are synchronous, so writes never overlap.
- **If a worse result is reported** (fewer stars, a slower time, `beaten` false after true): the stored result stays; `times played` still rises; the write still happens.
- **If the same result is reported again**: only `times played` rises, and that change is written. A report that changes nothing at all causes no write.
- **If a quit ends the match**: nothing is reported and nothing is written.

**Reading**
- **If the live file is missing and the backup exists** (an interrupted first replace): the backup is loaded, no message is shown, and the next write creates a live file again.
- **If the live file loads but the backup is missing or damaged**: normal play; the next write creates a fresh backup.
- **If both files are damaged**: both are renamed with a `.corrupt` suffix and the time (at most the `corrupt_pairs_kept` newest pairs are kept, default 3; older ones are deleted), a fresh profile starts, and the message "Your progress could not be read and has been reset" shows once.
- **If the file is from a newer version** (the game was downgraded): not loaded, kept as is, a fresh profile starts in memory, and the message "This save is from a newer version of the game. Progress this session will not be saved." shows once, with Continue and Delete progress (rule 11). Every write is refused for the session unless the player deletes, so the newer file is never overwritten by accident.
- **If a migration step fails halfway**: the original file is untouched (migration works on a copy) and the copy is thrown away, so a grant the step had already added to the copy's `wallet` block is gone with it and is never paid twice (rule 9); the file is treated as damaged (backup, then fresh).
- **If the file contains a level or region id the game no longer has**: the entry is kept untouched and ignored by validation; it is written back unchanged.
- **If a value is out of range** (stars 5, time negative): clamped to the nearest valid value and logged; not treated as damage.
- **If the file is larger than expected** (a tampered or bloated file over `save_size_warning_kb`, default 1,024; Tuning Knobs): loaded if it parses, since size alone is not damage; the limit is a log warning only.

**Delete and reset**
- **If Settings is opened from Pause**: Delete progress is not offered (Rule 11), so progress can never be deleted during a match.
- **If Delete progress is confirmed and the file cannot be deleted** (locked): the in-memory profile is still reset and left Dirty, so the end-of-frame flush overwrites the live file with the fresh profile (rule 11); if that fails, the player sees the write-failure message.
- **If the app is uninstalled**: the operating system removes the files; there is no cloud copy. The brief lists cloud save as out of scope.

**Open, owned by other GDDs** (not decided here):
- What a "best time" means when the level was won with a revive or power (Stars & Rewards).
- Whether settings sync between devices (no, until accounts exist).

## Dependencies

Screen Flow & Scene Manager, Level State & Match Flow, Campaign Level Data, World Map & Regions and Menus & Screens have GDDs and were checked against this one (cross-GDD review, 2026-11-22). Stars & Rewards, Currencies & Economy, Unit Cards & Upgrades and Faction Collection & Unlocks have GDDs too (UAT-2; their block contracts were checked on 2026-11-29). Settings, Tutorial & Onboarding and Mobile Platform Integration have no GDD yet, so those contracts are provisional until they are written.

### Depends on (upstream)

No hard dependency; two soft ones, both lookups registered with Save & Progress. The level and region ids used for validation come from Campaign Level Data at load time, through a lookup it registers; Save & Progress does not read that system's files. The goal names used by rule 10's count come from Stars & Rewards the same way (`register_goal_names`, from UAT-2).

| System | Kind | What this system needs | Status |
|--------|------|------------------------|--------|
| Campaign Level Data | Soft | The set of known level ids and region ids, for validation only. Without it, validation of ids is skipped and all ids are kept | Needs Revision (systems index, 2026-11-29) |
| Stars & Rewards (UAT-2; mutual) | Soft | The registered goal names and the goal a beaten level always holds, for rule 10's count only. Without them the count is skipped and best stars stays as stored | See systems index row 17 |

### Depended on by (downstream)

| System | Kind | What it takes from this system |
|--------|------|-------------------------------|
| World Map & Regions | Hard | Per-level results and conquered regions, to derive unlocks; `set_map_position` |
| Level State & Match Flow | Hard | `record_level_result` (win), `record_level_played` (loss) and `flush()` before the result overlay |
| Screen Flow & Scene Manager | Soft | The one-time message events; `delete_progress()`, which it calls on Yes (rule 11) |
| Stars & Rewards (UAT-2) | Hard | Star storage; its `stars` block (held goals) and its migration step; `register_goal_names`; reads of `beaten`, best time and the conquered set; `profile_reset` |
| Settings (Vertical Slice) | Hard | The settings file; it offers the Delete progress entry (Screen Flow makes the call) |
| Tutorial & Onboarding (Vertical Slice) | Soft | `first_run_done` |
| Mobile Platform Integration (Vertical Slice) | Soft | The retry on app-to-background (in UAT-1 Save reads the engine notification itself) |
| Currencies & Economy, Unit Cards & Upgrades, Faction Collection & Unlocks (UAT-2) | Hard | Their own blocks and migration steps (`wallet`, `cards`, `collection`); `report_block`, `block(name)` and `profile_reset` |
| Menus & Screens | Soft | Draws the message boxes; reads `best_time(level_id)` |

### Consistency to fix

- **Done (checked 2026-11-29):** every system in the table above names Save & Progress in its own `systems-index.md` row (rows 8, 11, 13, 14, 15, 17, 19, 20, 23 and 24), and Screen Flow's row 2 names it as a soft dependency.
- Level State & Match Flow's GDD must record the result here and call `flush()` **before** asking Screen Flow for the overlay (Core Rule 6), call `record_level_played` on a loss only, record nothing on `match_quit`, and define what the result record holds so this GDD's stored shape matches it. **Done (2026-11-22):** its result record is `{outcome, level_id, stars, time}`; `stars` is `win_stars` (a fixed 1 in UAT-1, Stars & Rewards supplies it from UAT-2), `time` is seconds to 0.1 (≥ 0.0); a Restart records nothing, like a Quit. Both fit the 0–3 and ≥ 0 ranges validated here.
- Screen Flow's GDD says "Progress is written by Level State and Stars & Rewards before the result overlay opens": consistent with Core Rule 6.

## Tuning Knobs

None of these is a balance value; they are safety limits, kept in the save data file under `assets/data/` (its name is an architecture choice, Open Question 1), never in code.

| Knob | Default | Safe range | Category | What it affects |
|------|---------|------------|----------|-----------------|
| `save_size_warning_kb` | 1,024 | 256–4,096 | Gate | The file size above which a load logs a warning (Edge Cases, Reading). It never refuses a load |
| `corrupt_pairs_kept` | 3 | 1–5 | Gate | How many renamed `.corrupt` file pairs are kept for support before the oldest is deleted (Edge Cases, Reading) |
| `write_time_target_ms` | 50 | 16–100 | Feel | The device target AC22 measures a full MVP profile write against. A target for testing, not a value the game reads |

## Visual/Audio Requirements

A short note only, since this is a Persistence system with no visible feedback of its own.

- No "Saving…" spinner and no save icon: writes are immediate and small, and showing one would suggest the player could lose something by acting too soon.
- The one-time messages (restored from a backup; could not be read; newer version; could not be saved) are Screen Flow's message boxes, drawn by Menus & Screens, each with a Continue button (the newer-version message also has Delete progress, rule 11). No sound of their own.

## Game Feel

The player should never think about saving. The feel targets are absence targets:

- A write never delays the result overlay or a screen change by a visible amount (AC22: under 50 ms).
- No menu item named Save or Load exists anywhere.
- Coming back after days, the World Map opens on the last level the player looked at, with every star where they left it.

## UI Requirements

- **Delete progress**: one entry in Settings (Vertical Slice) and, in a read-only session, a second button on the newer-version message (UAT-1 onward), either followed by Screen Flow's confirmation box with the text "Delete all progress? Stars, conquered regions, gold, diamonds, card upgrades and unlocked races will be lost. Settings are kept." Yes deletes at once and the app goes to the Title; No is the default and matches Back. Not offered when Settings is opened from Pause. In a read-only session (newer-version file) the text is instead "This save is from a newer version of the game. Delete it and all progress? Settings are kept."
- **Three launch messages**, each Screen Flow's message box with a Continue button (the newer-version one also has Delete progress), shown over the Title one at a time: "Your progress was restored from a backup." / "Your progress could not be read and has been reset." / "This save is from a newer version of the game. Progress this session will not be saved." (with Continue and Delete progress).
- **Write-failure message**, raised by the first failed write of a streak and shown by Screen Flow when no overlay is open (Rule 14): "Progress could not be saved. Check free space on your device."

> **UX Flag — Save & Progress**: This system has UI requirements. In Pre-Production, run `/ux-design` for the Settings entry, the confirmation box and the message boxes before writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not this GDD directly.

## Cross-References

Every referenced GDD that exists was checked against this one (cross-GDD review, 2026-11-22; the four UAT-2 block owners on 2026-11-29); entries for Settings, Tutorial & Onboarding and Mobile Platform Integration stay provisional until those GDDs are written.

| This GDD uses | Owned by | Item |
|---------------|----------|------|
| Matches are not saved; the current screen is not saved; Screen Flow writes nothing | Screen Flow & Scene Manager | Its Core Rules 7 and 9 and Interactions; this GDD's Rule 4 agrees |
| The confirmation box; the message box; `match_quit` | Screen Flow & Scene Manager | Delete progress (Rule 11); messages (Rule 14); quits record nothing |
| The result record (stars, time) and the moment it is recorded | Level State & Match Flow | Rule 6, AC20 |
| Star counts and their range 0–3 | Stars & Rewards | Validation (Rule 10) |
| The `stars` block (held goals), `held_stars` from `score_win`, the registered goal names, the step that re-scores an old save | Stars & Rewards | Its rules 5, 9 and 10, AC15, AC25 and AC28; this GDD's rules 3, 9, 10 and AC29 |
| The `wallet` block (four totals), its load check and its migration step; `add_currency` is the wallet's call | Currencies & Economy | Its rules 6, 12 and 14; this GDD's rules 3, 6, 9, 10, 11 |
| The `cards` block, its load check and its migration step | Unit Cards & Upgrades | Its rules 15 and 16; this GDD's rules 3, 6, 9, 10, 11 |
| The `collection` block (`unlocked`, `active`), its load check and its migration step | Faction Collection & Unlocks | Its rules 2, 11, 16 and 17; this GDD's rules 3, 6, 9, 10, 11 |
| Unlock rule (beaten → next unlocked) and map position | World Map & Regions | Rule 4, AC21 |
| Known level and region ids | Campaign Level Data | Validation (Rule 10) |
| Setting values; the Delete progress entry | Settings | Rules 2, 11 |
| First-run flag | Tutorial & Onboarding | Rule 3 |
| App-to-background event | Mobile Platform Integration (UAT-1: the engine notification, read directly, as Screen Flow does) | Retry (Interactions) |
| Message boxes | Menus & Screens | UI Requirements |
| `FileAccess.store_*` return `bool` since 4.4 | `docs/engine-reference/godot/breaking-changes.md` | Rule 7 (check every write) |

## Acceptance Criteria

Section D defines no formulas, so the criteria come from Sections C and E alone. Tags: **[Logic]** automated unit test with an in-memory or temporary-folder file system; **[Integration]** automated test with the named system; **[Device]** checked on the target phone; **[Visual]** screenshot or playtest.

**Core rules**

- **AC1 [Logic] (Rule 1, 8)**: GIVEN a fresh install (no files), WHEN the app launches, THEN a fresh profile is in memory with no level beaten, no region conquered and `first_run_done` false, and no message is raised.
- **AC2 [Logic] (Rules 3, 6)**: GIVEN a fresh profile, WHEN Level State records level 3 won with 2 stars in 95 s and calls `flush()`, THEN `flush()` returns success and the live file exists and contains level 3 as beaten with 2 stars, 95 s and 1 play.
- **AC3 [Logic] (Rule 5)**: GIVEN level 3 stored with 3 stars and 80 s, WHEN a win with 1 star and 120 s is recorded, THEN the file still holds 3 stars and 80 s, and plays is 2; WHEN a win with 2 stars and 70 s is then recorded, THEN the file holds 3 stars and 70 s, and plays is 3.
- **AC4 [Logic] (Rule 5)**: GIVEN region 1 conquered, WHEN any later change is recorded, THEN region 1 is still conquered; there is no call that un-conquers a region.
- **AC5 [Logic] (Rules 2, 11; UAT-1)**: GIVEN progress and a stored volume setting of 30%, WHEN `delete_progress()` is called, THEN the progress file and backup are gone, a fresh profile is in memory and the settings file still holds 30%.
- **AC5b [Integration: Settings, Screen Flow] (Rule 11; Vertical Slice)**: GIVEN Settings opened over the Title or the World Map, THEN Delete progress is offered, and on Yes in the confirmation the app shows the Title. GIVEN Settings opened from Pause, THEN Delete progress is not offered.
- **AC6 [Logic] (Rule 4)**: GIVEN a profile after a won level, THEN the file contains no match state, no screen name and no level layout; a schema listing confirms only the blocks in Rule 3.
- **AC7 [Logic] (Rule 7)**: GIVEN a live file with result A, WHEN result B is written, THEN the live file holds B and the backup holds A; WHEN C is written, THEN live holds C and backup holds B (exactly one backup).
- **AC8 [Logic] (Rule 7)**: GIVEN the file system refuses writes, WHEN a result is recorded and flushed, THEN the live file and backup are unchanged, `flush()` reports failure, the profile is Dirty, and WHEN writes are allowed again and any change is recorded, THEN the file holds both changes.
- **AC9 [Logic] (Rule 8)**: GIVEN a live file with unreadable bytes and a valid backup, WHEN the app launches, THEN the backup's profile is loaded and the "restored from a backup" message is raised exactly once.
- **AC10 [Logic] (Rule 8)**: GIVEN both files unreadable, WHEN the app launches, THEN both are renamed with a `.corrupt` suffix, a fresh profile starts, and the "could not be read" message is raised once.
- **AC11 [Logic] (Rule 9)**: GIVEN a file at schema version 1 and a game at version 3, WHEN it loads, THEN migration steps 1→2 and 2→3 run in order, the profile is valid, and the file is written back at version 3 with the version 1 file kept as the backup.
- **AC12 [Logic] (Rule 9)**: GIVEN a file at version 4 and a game at version 3, WHEN it loads, THEN the file is untouched, a fresh profile starts in memory, the "newer version … will not be saved" message is raised once, and no flush in that session writes any file; WHEN a change is reported and flushed, THEN `flush()` returns success, "could not be saved" is never raised, and the change reads back from the in-memory profile (a recorded win reads `beaten`).
- **AC13 [Logic] (Rule 10)**: GIVEN a file with stars 5 on one level and a level id the game does not know, WHEN it loads, THEN the stars read 3, a log line names the clamp, and the unknown level entry (and an unknown region id) is still present after the next write.
- **AC14 [Logic] (Rule 13)**: GIVEN the file bytes from one device, WHEN loaded on another with a different screen size and install path, THEN the profile is identical.

**Edge cases**

- **AC15 [Logic]**: GIVEN two changes reported on the same frame (a test injects a level result and a region conquered), THEN exactly one write happens (the end-of-frame flush) and the file holds both.
- **AC16 [Logic]**: GIVEN a change recorded after an explicit `flush()` in the same frame, THEN it is written by the end-of-frame flush, the file ends holding both, and no two writes overlap.
- **AC17 [Logic]**: GIVEN the live file missing and a valid backup, WHEN the app launches, THEN the backup loads with no message and the next write recreates the live file.
- **AC18 [Logic]**: GIVEN a migration step that throws, THEN the original file is unchanged and the load follows the damaged-file path (AC9 or AC10).
- **AC19 [Logic]**: GIVEN the same result recorded twice, THEN the second call raises plays to 2 and writes once more; no other field changes.
- **AC25 [Logic] (Rule 3; plays)**: GIVEN level 2 at 1 play, WHEN a loss is recorded (`record_level_played`), THEN plays is 2 and `beaten` is unchanged; WHEN a match is quit, THEN nothing is recorded and no write happens.
- **AC26 [Logic] (Rules 3, 5; best time)**: GIVEN a fresh profile, WHEN level 2 is lost (`record_level_played`), THEN its entry has plays 1, `beaten` no, stars 0 and `best_time(level 2)` returns none; WHEN it is then won with 1 star in 95.0 s, THEN the entry holds `beaten` yes, 1 star, 95.0 s and plays 2, and `best_time` returns 95.0.
- **AC27 [Logic] (Rules 6, 14; retry and message)**: GIVEN the file system refuses writes, WHEN a result is recorded and flushed (failure) and then 120 frames pass with no new change, THEN no further write is attempted and "could not be saved" was raised exactly once; WHEN a new change is reported, THEN one write is attempted at that frame's end and no second message is raised; WHEN writes are allowed and a write succeeds, THEN a later failure raises the message again.
- **AC28 [Logic] (Rules 9, 11; read-only delete, UAT-1)**: GIVEN a read-only session (a file from a newer version) in a UAT-1 build, THEN the launch message shows Continue and Delete progress; WHEN Delete progress is chosen, THEN the confirmation reads the newer-version text; WHEN confirmed, THEN both files are deleted, the profile is Fresh with nothing on disk, the next reported change is written normally and the app shows the Title; WHEN No (or Back) is chosen instead, THEN nothing is deleted, the newer-version message shows again (Screen Flow's states table) and the session stays read-only. GIVEN a Vertical Slice build, THEN Settings over the Title offers the same Delete progress with the same confirmation.
- **AC29 [Logic] (rules 3, 10; named blocks, UAT-2)**: GIVEN a file whose held goals for a beaten level are { win, clean } and whose best stars for it is 3, WHEN it loads, THEN best stars reads 2 and a log line names the level; GIVEN held goals on a level that is not beaten, THEN Save's count ignores them, best stars stays 0 and Save leaves the block unchanged (Stars & Rewards clears them when it reads its block, its rule 9); GIVEN a beaten level with best stars 1 and no entry in the `stars` block, THEN best stars still reads 1; GIVEN a beaten level with best stars 3 and no entry, THEN best stars reads 1; GIVEN a beaten level whose entry is { time } and whose best stars is 2, THEN best stars still reads 2; GIVEN a beaten level whose held goals are { win, time, swift }, where `swift` is not a registered name, and whose best stars is 3, THEN best stars reads 2 and the block still holds `swift` after the next write (Stars & Rewards AC25); GIVEN the same files and no call to `register_goal_names`, THEN no best stars is rewritten; in none of these cases is the file treated as damaged (Stars & Rewards AC15). GIVEN a UAT-1 file, WHEN the UAT-2 build loads it, THEN it holds the `wallet`, `cards` and `collection` blocks and the `stars` block, and the `wallet` step ran before Stars & Rewards' step.
- **AC30 [Logic] (rules 5, 6; a block is replaced)**: GIVEN a test owner that has reported a block and flushed it, WHEN it reports the same block with one value lowered and one entry removed and the frame ends, THEN exactly one write happens and the file holds the second block exactly as reported, with nothing kept from the first; `block(name)` returns the second block. GIVEN a name that was never reported, THEN `block(name)` returns an empty block. GIVEN a file holding a block whose name the build does not know, WHEN it loads and a change is written, THEN that block is in the file unchanged.
- **AC32 [Logic] (rules 6, 9; a step is pure)**: GIVEN a UAT-1 file with a beaten level and a conquered region, and spies on `add_currency`, `report_block` and every event, WHEN the UAT-2 build loads it, THEN no spied call or event happens during migration, the file written back holds the star gold and region diamonds in its `wallet` block, and `block('wallet')` read after the load returns those totals. GIVEN the same UAT-1 file as the live file and as the backup, and a Stars & Rewards step that throws on its first run only, after adding its grants to the copy, WHEN it loads, THEN the live file is unchanged, the backup is migrated and loaded, "restored from a backup" is raised once and `block('wallet')` holds each grant exactly once. GIVEN the step throws on every run, THEN both files follow the damaged path (AC10) and the fresh profile's `wallet` block is empty.
- **AC33 [Logic] (rule 11; a file that cannot be deleted)**: GIVEN a profile with results and a file system that refuses deletes, WHEN `delete_progress()` is called and the frame ends, THEN exactly one write is attempted and the live file holds the fresh profile. GIVEN deletes succeed, WHEN the frame ends, THEN no progress file and no backup exist and no write was attempted.
- **AC31 [Logic] (rule 11; `profile_reset`)**: GIVEN a profile with level results, a conquered region and all four named blocks holding values, and a listener on `profile_reset`, WHEN `delete_progress()` is called, THEN the event is raised exactly once before the call returns, `block(name)` read inside the listener is empty for each of `wallet`, `cards`, `collection` and `stars`, and the next file written holds no level result, no conquered region and none of the earlier block contents. GIVEN any launch (fresh install, normal load, backup restore, both files damaged, newer version), THEN `profile_reset` is never raised. GIVEN a Read-only session, WHEN `delete_progress()` is confirmed, THEN the event is raised once as well.

**Cross-system, device and feel**

- **AC20 [Integration: Level State & Match Flow]**: GIVEN a won match, THEN `record_level_result` and `flush()` complete before Screen Flow's result overlay opens, and killing the app during the overlay loses no result.
- **AC21 [Integration: World Map & Regions]**: GIVEN level 3 beaten in the file, WHEN the World Map opens, THEN level 4 is unlocked and the stored map position is the highlighted node (World Map rule 9; the map has no camera).
- **AC22 [Integration: Mobile Platform Integration; in UAT-1 the engine notification] [Device]**: GIVEN a Dirty profile from a failed write, WHEN the app goes to the background (UAT-1 build, no Mobile Platform Integration), THEN one retry happens; on the target phone, a write of a full MVP profile completes in under 50 ms (target to confirm).
- **AC23 [Device]**: On the target Android and iOS devices, progress survives closing the app from the recent-apps list, a reboot, and an update of the app to a build with the same schema version.
- **AC24 [Visual]**: Retained screenshots in `production/qa/evidence/` show each of the four one-time messages (as message boxes) and the Delete progress confirmation.

**Coverage check:** every core rule (1–14) has at least one criterion (Rule 14 through AC9, AC10, AC12, AC27 and Screen Flow's AC23; the best-time default through AC26; read-only delete through AC28; the named blocks and the registered goal names through AC29, AC30 and AC31; pure migration steps through AC32; a failed delete through AC33; rule 12 is a scope statement and needs none); each edge case that could ship broken has its own; no formula exists to cover. Cross-system: AC20, AC21, AC22.

## Open Questions

| # | Question | Owner | Resolve by |
|---|----------|-------|------------|
| 1 | File format and location (JSON under `user://`, ConfigFile, or a Resource) and whether to obfuscate the file against casual editing. An architecture decision, not a design one | technical-director | Technical Setup: `/architecture-decision` |
| 2 | The engine reference has no Core module: `user://` behaviour on Android and iOS, atomic rename, and write cost on a phone are unverified on 4.7 | technical-director | Before the first phone build |
| 3 | Closed (2026-11-22): "times played" counts wins and losses; quits are not counted (the player's decision) | — | — |
| 4 | Is a single backup enough, or keep the last three? One is chosen for simplicity | gameplay-programmer | After the first mobile playtest |
| 5 | Cloud save and accounts are out of scope. Rule 13 keeps the file portable so they can be added without a migration | producer | When the brief changes |
| 6 | Whether unknown level ids kept in the file should be pruned after N versions, to stop the file growing across content updates | gameplay-programmer | Alpha |
| 7 | The order of the four UAT-2 migration steps and the schema version each ends at. Fixed so far: `wallet` before `stars` (rule 9); `cards` and `collection` may sit anywhere. Faction Collection & Unlocks Open Question 7 and Currencies & Economy AC22 wait on the numbers | technical-director | Architecture (`/create-architecture`), before the first UAT-2 story |
| 8 | What is `plays` (times played, rule 3) for: playtest and balance reading only, or a game rule? | game-designer | Before the first UAT-2 story |
