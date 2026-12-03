# ADR-0008: Strings and localization-ready text

## Status

Proposed

> **Who may move this to `Accepted`: the user, or `technical-director` on the
> user's explicit confirmation. No other agent, and no skill on its own.**
> Precondition for acceptance (this ADR) — met: the CSV-import check in Validation
> Criteria V1 was run on the installed 4.7.2 editor (engine check 2026-12-03,
> `docs/engine-reference/godot/verification/2026-12-03-adr-check/report.md`), closing
> P4 U14; V2–V4 were verified in the same check. Still unverified, not preconditions:
> debug-vs-release APK text (P2/P3) and the 4.6 CSV plural columns (not used in UAT).

## Date

2026-12-03

## Last Verified

2026-12-03 (against `docs/engine-reference/godot/` as of the P4 checks, and V1–V4 run on 4.7.2 in the engine check of 2026-12-03, `verification/2026-12-03-adr-check/report.md`; unverified: debug-vs-release APK text, 4.6 CSV plural columns)

## Decision Makers

User (AD-3, decided 2026-12-02; sub-decisions 1–7, the shared message payload and critical status, 2026-12-03 — see § Decisions taken); technical-director (this record)

## Summary

Every player-facing string in Tower War must come from one place that a writer can edit and that Localization can later extend without code or layout changes. Decided (AD-3): one CSV strings file, `assets/data/strings/strings.csv`, imported by Godot as a `Translation` and read with `tr()` through a Foundation `Strings` service; one language (`en`) in UAT; keys are flat lowercase `snake_case` with an area prefix (the form the GDDs already use), placeholders are named `{name}`, code holds keys only, and every key is validated at startup and in CI.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable) |
| **Domain** | UI (localization) |
| **Layer** | Foundation (the `Strings` module, `docs/architecture/architecture.md` § System Layer Map). **Critical ★** (decided 2026-12-03, user): required before coding at `workflow: standard`; one of 9 critical ADRs (0001–0008, 0011) |
| **Knowledge Risk** | HIGH — 4.5 live translation preview, 4.6 CSV plural/context columns, 4.7 `OptimizedTranslation.generate()` return type are all post-cutoff (`VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` (4.5 live preview; 4.6 CSV plurals and context columns; 4.7 `OptimizedTranslation.generate()` → `bool`, `ResourceImporterDynamicFont.hinting` default 3), `deprecated-apis.md` (nothing in this domain), `modules/ui.md` (§ Localization-Ready UI), `modules/core-platform.md`, `verification/2026-12-03-p4/report.md` § U13, U14; `verification/2026-12-03-adr-check/report.md` (ADR-0008 V1–V4) |
| **Post-Cutoff APIs Used** | None required. The 4.6 CSV plural/context columns and `tr_n()` are deliberately **not** used in UAT (see Decision §4); `Node.auto_translate_mode` (verified to exist, U14) is set on screen roots |
| **Verification Required** | V1–V4 verified on 4.7.2 (engine-check 2026-12-03); remaining: a debug and a release APK show the same text (P2/P3) |

### Engine APIs used

| API | Used for | Version risk | Verified where |
|---|---|---|---|
| `Object.tr(message: StringName, context: StringName = &"") -> String` | The one production lookup (inside `EngineTextSource`) | LOW (signature unchanged) | `verification/2026-12-03-p4/report.md` U14; `modules/ui.md` § Localization-Ready UI |
| `TranslationServer.set_locale(locale)`, `get_locale()`, `get_loaded_locales()`, `get_translation_object(locale)` | Fix the UAT locale to `en`; find the loaded `Translation` for `has_key` | MEDIUM | report.md U14 (signatures) |
| `Translation.get_message(src_message, context)` | `has_key()` check at startup | MEDIUM | report.md U14 (exists); **verified 4.7.2 (V2)**: a missing key returns `&""` for both `Translation` and `OptimizedTranslation` (adr-check report) |
| `Translation.add_message(...)` | Test fixtures build an in-memory `Translation` (integration tests of `EngineTextSource`) | LOW | report.md U14 |
| `TranslationServer.add_translation()` / `remove_translation()` | Integration-test setup/teardown only | LOW | report.md U14 |
| Project settings `internationalization/locale/translations`, `internationalization/locale/fallback` (`"en"`) | Register the imported file; fallback locale | MEDIUM | report.md U14 |
| `Node.auto_translate_mode` (Inherit / Always / Disabled) | Screen roots set Disabled so text has one path | MEDIUM | report.md U14 (property and modes); `Node.AUTO_TRANSLATE_MODE_DISABLED` (= 2), verified 4.7.2 |
| `ResourceImporterCSVTranslation` (CSV → `.translation`) | Importing `strings.csv` | HIGH (4.6 added plural/context columns) | Class exists: report.md U14. **Verified 4.7.2 (V1)**: first column is the key column whatever its header; `_`-prefixed columns ignored; writes `strings.en.translation` next to the CSV; `compress` is an int option, default 1 (adr-check report). The 4.6 plural/context columns remain **unverified** (not used in UAT) |
| `OptimizedTranslation` | The importer's compressed output (if `compress` is on) | MEDIUM (4.7 `generate()` returns `bool`; not called by us) | breaking-changes.md 4.6→4.7; report.md U14 (class exists) |
| `String.format(values, placeholder)` | Fill `{name}` placeholders | LOW (pre-cutoff API) | **Verified 4.7.2 (V3)**: Dictionary placeholders filled, int values stringified, unknown placeholder left intact (adr-check report) |
| `Font.has_char(char)` | CI glyph-coverage test | LOW (pre-cutoff API) | **Verified 4.7.2 (V4)**: `Font.has_char(char: int) -> bool`; call it on the UAT `FontFile` itself — a font with fallbacks answers for its fallbacks (adr-check report) |
| `ResourceImporterDynamicFont` | Importing the UAT font | MEDIUM (4.7: `hinting` default 3, was 1) | breaking-changes.md 4.6→4.7 |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (`AppRoot` builds `Strings` and injects it through `setup(services)`; no autoload). ADR-0004 (data files live under `assets/data/`; its loaders call `Strings.has_key()` for keys referenced from content, under its dev-stop policy (shipped: logged once, record kept, § 6)) |
| **Enables** | The first UI story (Menus & Screens, Level HUD screen layer, World Map screen, Collection). Gives ADR-0003 and ADR-0005 the message-text contract (a message carries a key and arguments, never text); gives ADR-0010 the key/placeholder rules for army-layer texts |
| **Blocks** | Every story that draws player-facing text: Title, Pause, Win/Lose, confirmation and message boxes, HUD strip and labels, World Map name tags and hints, Collection screen |
| **Ordering Note** | Critical ★ (decided 2026-12-03, user): must be Accepted before coding starts, with the other critical ADRs — not only before the first UI story (Required ADRs #8). V1 needs the editor only, not a phone; the font choice (art bible §7, unwritten) is not a precondition: the glyph test runs against whatever font is current |

## Context

### Problem Statement

Twenty Approved GDDs and four UX specs require that no player-facing text lives in code: the GDD that defines a message owns its key, placeholders and draft wording, the writer owns the final wording, and the HUD and Menus only draw it (Level HUD rule 15, Menus & Screens rule 10). They already name keys (`msg_progress_updated` and its two single-amount variants, `pause_time`, `lose_time`, `win_gold_split`, `trait_baseline_name`, …), placeholders (`{gold}`, `{time}`, `{race}`), a number format (full number, thousands separator) and plural variants (Rope Links' three `slots` strings). Without one decided file, key form, placeholder syntax and validation rule, each UI story would invent its own and Localization (after UAT) would face a rewrite. This must be settled before the first UI story.

### Current State

No code, no strings file, no project translation settings. AD-3 fixes the container (one CSV imported as a `Translation`, `tr()`), and `architecture.md` § Module Ownership names a Foundation `Strings` module exposing `text(key, args)` and the path `assets/data/strings/strings.csv`; § API Boundaries has no entry for it yet.

### Constraints

- AD-2: no autoloads; `Strings` is built by `AppRoot` and injected.
- AD-3: one CSV file, Godot `Translation` import, `tr()`; one language in UAT; Localization adds columns later.
- Coding standards: data-driven, unit-testable with dependency injection; unit tests do no file I/O.
- Engine: the CSV importer's options and file layout on 4.7.2 were checked in the engine check of 2026-12-03 (V1, closes U14); the 4.6 plural/context columns were not (not used in UAT).
- UX: every text laid out with 30% expansion room; one-line overflow shrinks to `min_font_px` 18 then truncates with an ellipsis (presentation rule, not this ADR's).

### Requirements

- Every player-facing string is looked up by key; a missing key never ships silently.
- Placeholders are named, whole sentences are never pieced together, numbers follow Currencies & Economy's counter format.
- Messages crossing services (Save → Screen Flow → Menus) carry a key and arguments, not text.
- Adding a language later is a new CSV column plus a font, not a code change.
- Lookup cost is negligible: text is resolved when a view changes, not per frame.

## Decision

### 1. File and import

- **One file**: `assets/data/strings/strings.csv`, UTF-8, comma-separated, first row a header. Columns: `keys`, `en`, and translator notes in `_notes` **(decided 2026-12-03, user, sub-decision 6)**. The importer takes the first column as the key column whatever its header (our header `keys` is a convention the CI test enforces) and ignores any column whose header starts with `_`; any other extra column would be imported as a locale (verified 4.7.2).
- Godot's CSV importer (options compress=0, delimiter=0 comma, unescape_translations=true) writes `assets/data/strings/strings.en.translation` next to the CSV; that path is listed in `internationalization/locale/translations`; `internationalization/locale/fallback` stays `"en"`.
- **One locale in UAT**: `EngineTextSource` calls `TranslationServer.set_locale("en")` at construction (so `Strings` itself stays engine-free), so the phone's OS language never changes what is drawn.
- Rows are sorted by key within area blocks; a blank line or a `#`-comment row is not used (unverified importer behaviour).

### 2. Keys

**Flat lowercase `snake_case`, area prefix first** — the form every key in the Approved GDDs already has **(decided 2026-12-03, user, sub-decision 1)**. Pattern: `^[a-z][a-z0-9_]*$`, ASCII only, at most 48 characters. Keys the GDDs name are kept verbatim (renaming them would mean editing Approved GDDs).

| Prefix | Area | Examples (GDD-named keys in **bold**) |
|---|---|---|
| `msg_` | One-time message boxes (Save & Progress owns all but `msg_load_failed`, which Screen Flow owns) | **`msg_progress_updated`**, **`msg_progress_updated_gold`**, **`msg_progress_updated_diamonds`**, `msg_restored_backup`, `msg_unreadable`, `msg_newer_version`, `msg_not_saved`, `msg_load_failed` |
| `confirm_` | Confirmation box texts | `confirm_restart`, `confirm_quit`, `confirm_delete` |
| `btn_` | Button labels shared across screens | `btn_continue`, `btn_retry`, `btn_world_map` |
| `title_` | Title screen (tagline, controls list) | `title_tagline`, `title_controls_touch_tie` |
| `pause_` / `win_` / `lose_` | Overlays (Menus & Screens) | **`pause_time`**, **`pause_star_time`**, **`win_star_time`**, **`win_keeps_lost`**, **`win_gold`**, **`win_gold_split`**, **`lose_time`** |
| `hud_` | Level HUD labels, strip hints, capture words | `hud_bar_you`, `hud_hint_armed`, `level_title` (shared, below) |
| `rope_` | Rope Links refusals (owner: Rope Links) | `rope_refuse_slots_one`, `rope_refuse_slots_other`, `rope_refuse_slots_top`, `rope_refuse_reverse` |
| `map_` | World Map hints and labels | `map_hint_locked`, `map_btn_collection` |
| `col_` | Collection & Upgrade screen | `col_status_not_leading`, `col_btn_upgrade` |
| `level_`, `region_`, `race_`, `trait_`, `unit_` | Names referenced from content data | `level_gv_03_name`, `region_gv_name`, `race_beast_name`, **`trait_baseline_name`**, `unit_human_t1_name` |
| `ordinal_` | Ordinal forms (UAT-2, Collection OQ8) | `ordinal_3` = "3rd" |
| `fmt_` | Formatting data, not sentences | `fmt_thousands_sep` = "," |

The owning GDD's system owns each key (Level HUD rule 15); its story adds the row. One key is shared by HUD and Pause: `level_title` = "{region} {order} · {level}" **(decided 2026-12-03, user, sub-decision 7)**.

### 3. Placeholders and numbers

- Placeholders are **named, in braces**: `{gold}`, `{time}`, `{race}`; names are `snake_case`. Positional placeholders and `%s` are forbidden. Square-bracket forms in GDD prose (`[total]`) are draft notation and are written as `{total}` in the file.
- **Whole sentences only**: a string is never assembled from translated fragments; word order belongs to the file. A name inside a sentence is passed as an argument after its own lookup (`Strings.text(&"level_gv_03_name")` → `{level}`).
- **Argument types**: `int` is drawn with `Strings.format_int()` (full number, separator from `fmt_thousands_sep`, never abbreviated: `999999` → "999,999"); `String` is inserted as given. `float` is refused (dev error): times are formatted by Menus & Screens F3 to a `String` first, and are not locale-formatted. Signs belong to the sentence ("+{gold} gold"), never to the number.
- **Zero and variant choice stay with the owner**: semantic variants are separate keys chosen by the owning system per its GDD (Save sends `msg_progress_updated_gold` when diamonds are 0 and raises nothing when both are 0; Rope Links picks `_top` at level 3).

### 4. Plurals and ordinals

- **Count plurals in UAT use suffix keys `<base>_one` / `<base>_other`, selected only by `Strings.text_count(base, n, args)`** (`_one` when `n == 1`) **(decided 2026-12-03, user, sub-decision 4)**. No owner writes `if n == 1` itself, so when Localization switches to the 4.6 CSV plural columns and `tr_n()` (CLDR categories), the change is inside `Strings` and the CSV only.
- **Ordinals** (UAT-2): one key per value the `veteran_every` table can hold, `ordinal_<n>`, read through `Strings.ordinal(n)`; a value with no key is a dev error at load **(decided 2026-12-03, user, sub-decision 5; Collection UX OQ8)**.

### 5. What is data and what is code

| Lives in `strings.csv` | Lives in code | Lives elsewhere |
|---|---|---|
| Every player-facing sentence, label, name, hint, refusal, message; ordinal forms; the thousands separator | Keys only, as `StringName` constants in one `StringKeys` class; the plural selector; `format_int()`; F3 time formatting (Menus) | Content records (JSON, ADR-0004) hold **keys** in their name fields (`name`, `trait.name`, `trait.description`) **(decided 2026-12-03, user, sub-decision 2)**; `.tres` presentation files hold sizes and times, never text; the game logo is art |

Developer-only text (log lines, validation errors, the dev level inspector) is English in code and is not in the CSV. `.tscn` files hold no player-facing literal text: text properties are empty in the scene and set from code; every screen and overlay root sets `auto_translate_mode` to Disabled so a label is never translated twice (one path: `Strings`).

### 6. Validation

- **CI (integration test, reads the file)**: the CSV parses; header is `keys,en` (plus the notes column if kept); every key matches the pattern and is unique; no `en` cell is empty; every `StringKeys` constant has a row; every `{…}` in a cell is a well-formed `snake_case` name and the only braces in it; every `_one` has its `_other`; every character of every `en` cell is in the UAT font (`has_char()` on the UAT `FontFile` itself — a font with fallbacks answers for its fallbacks). Rows no constant or content file references are reported as warnings, not failures.
- **Startup (`AppRoot` step 1, before `DataLoader`)**: `Strings` checks every `StringKeys` constant with `has_key()`; ADR-0004's loaders check every key a content record names. **Development build: a missing key stops loudly**: each missing key is an ERROR `DataFinding` (rule `&"string_key"`, naming the key and its referrer) in the init `DataReport`, and `DataPolicy.conclude()` stops the build the ADR-0004 way (`push_error` every finding, then `DataErrorView`), matching principle 4. **Shipped build: logged once per key; the drawn text is the key itself** **(decided 2026-12-03, user, sub-decision 3)** — never a crash, never a blank button. For a content name, the record is **not** dropped for a missing key.
- **Each call (dev builds only)**: `text()` reports an error when an argument the string needs is missing, when a `{…}` is left after filling, or when an argument is not `int`/`String`; an unused extra argument is a warning.

### 7. Font and glyphs (UAT only)

One dynamic font for all game text (choice belongs to art bible §7, unwritten), imported with `ResourceImporterDynamicFont` (4.7 `hinting` default 3; set it explicitly). UAT coverage is Basic Latin plus the characters the file uses outside it, at least `·` (U+00B7, titles), `…` (U+2026, truncation ellipsis) and `’` (U+2019) if the writer uses curly apostrophes. The CI glyph test enforces it. CJK, RTL shaping and font fallback chains are Localization's, after UAT.

### Architecture Diagram

```
 assets/data/strings/strings.csv ──(editor CSV import, V1)──► strings.en.translation  (verified 4.7.2)
                                                                    │ project setting internationalization/locale/translations
                                                                    ▼
 Platform:     TranslationServer (locale fixed "en")  ◄── tr()
                                                                    ▲
 Foundation:   EngineTextSource (adapter) ─────────────────────────┘     MemoryTextSource (tests)
                      ▲ implements TextSource                                 ▲
               Strings (AppRoot step 1) ── has_key() ◄── DataLoader / content loaders (ADR-0004)
                      │ injected via setup(services)
 Presentation: HudScreenLayer · Menus overlays · WorldMapView · CollectionScreen  ── text(key, args)
                      ▲
 Messages:     SaveService ─ message_raised(id, {text_key, args}) ─► ScreenFlow queue ─► MessageBox ─ text(text_key, args)
```

### Key Interfaces

```gdscript
## Abstract source of text by key. Production: EngineTextSource (tr()); tests: MemoryTextSource.
@abstract
class_name TextSource extends RefCounted
## Returns the text for key in the active locale, or "" if the key has none.
@abstract func lookup(key: StringName) -> String
## True when key has text in the active locale.
@abstract func has_key(key: StringName) -> bool

## Foundation service: the only way player-facing text is obtained. Built by AppRoot (ADR-0002).
class_name Strings extends RefCounted
## source: where text comes from; strict: true in development builds (OS.is_debug_build()).
func _init(source: TextSource, strict: bool) -> void
## Text for key with {name} placeholders filled from args (int -> format_int, String as is).
func text(key: StringName, args: Dictionary = {}) -> String
## Count plural: <base>_one when n == 1, else <base>_other; n is also passed as {n} unless args has it.
func text_count(base: StringName, n: int, args: Dictionary = {}) -> String
## Ordinal form of n from ordinal_<n> (UAT-2).
func ordinal(n: int) -> String
## Full integer with the file's thousands separator, never abbreviated.
func format_int(n: int) -> String
## True when key exists; used by loaders to validate keys named in content.
func has_key(key: StringName) -> bool
## Checks every key in keys; returns the missing ones (startup check of StringKeys).
func missing_keys(keys: Array[StringName]) -> Array[StringName]

## Every key code refers to, as constants (one place; checked at startup and in CI).
class_name StringKeys extends RefCounted
const MSG_PROGRESS_UPDATED: StringName = &"msg_progress_updated"
const MSG_PROGRESS_UPDATED_GOLD: StringName = &"msg_progress_updated_gold"
const MSG_PROGRESS_UPDATED_DIAMONDS: StringName = &"msg_progress_updated_diamonds"
# … one constant per key; static func all() -> Array[StringName]
```

Message payload contract (decided 2026-12-03, user; the same in ADR-0002, ADR-0003, ADR-0005 and ADR-0010): every one-time message is `message_raised(id: StringName, payload: Dictionary)` with payload `{text_key: StringName, args: Dictionary}`, for example `message_raised(&"progress_updated", {text_key: &"msg_progress_updated_gold", args: {gold: 300}})`. The owner picks the key (Save for its messages, ADR-0005; Screen Flow for `load_failed`); `args` holds exactly the placeholders that key uses, as `int` or `String`; Screen Flow queues the payload unchanged; the message box only formats it with `Strings.text(text_key, args)`.

### Implementation Guidelines

- Code **must never** contain player-facing literal text; it refers to keys through `StringKeys` constants only (content keys come from data).
- Views **must** obtain text only through the injected `Strings`; they **must never** call `tr()`, `TranslationServer` or `String.format()` on player text themselves. Only `EngineTextSource` calls `tr()`.
- Views **must** resolve text when what they show changes (screen open, value change), never every frame.
- Placeholders **must** be named `{snake_case}`; strings **must never** be built by concatenating translated fragments.
- Integers shown to the player **must** go through `format_int()`; floats **must never** be passed as arguments.
- Count plurals **must** go through `text_count()`; owners **must never** branch on `n == 1` for wording.
- Every new key **must** be added to `strings.csv` and `StringKeys` (or referenced from content) in the same story; the CI test is blocking.
- Screen and overlay roots **must** set `auto_translate_mode` to Disabled; `.tscn` text properties **must** stay empty.
- Every text **must** be laid out with 30% room (UX rule); the strings themselves carry no layout hints.

## Alternatives Considered

### Alternative 1: Strings in a JSON file read by our own loader
- **Description**: `strings.json` key → text, parsed by `DataLoader`, looked up from a Dictionary.
- **Pros**: Same parse/validate path as other JSON data (ADR-0004); no import step.
- **Cons**: Reimplements locale selection, fallback and plurals that the engine's `Translation` provides; no editor live translation preview (4.5).
- **Estimated Effort**: Slightly lower now, higher at Localization.
- **Rejection Reason**: AD-3 (decided 2026-12-02): Localization later only adds columns to the engine's format.

### Alternative 2: Text in code or in `.tres` resources
- **Description**: Labels set from literals, or text fields on the `menus.tres`-style resources.
- **Pros**: No lookup layer.
- **Cons**: Violates Level HUD rule 15 and Menus & Screens rule 10; a writer cannot change text without code; Localization would be a rewrite.
- **Estimated Effort**: Lowest now, highest later.
- **Rejection Reason**: Contradicts the Approved GDDs and TR-cross-001.

### Alternative 3: Gettext `.po` files
- **Description**: Godot's Gettext support with one `.pot` template and `.po` per language.
- **Pros**: Industry tooling, plural forms, translator context.
- **Cons**: Extra toolchain for a one-language UAT; 4.6 CSV plural/context columns cover the same need.
- **Estimated Effort**: Higher.
- **Rejection Reason**: AD-3 chose one CSV; revisit only if Localization picks a vendor that requires `.po`.

## Consequences

### Positive
- One file the writer edits; Localization adds a column and a font.
- Typos in keys fail at startup in development and in CI, not on a tester's phone.
- `Strings` is unit-testable with `MemoryTextSource`; no global state in tests.
- Message texts across Save → Screen Flow → Menus stay data, so withdrawing or reordering messages never touches wording.

### Negative
- Every new string costs two edits (CSV row and `StringKeys` constant) or a content key.
- UAT plurals use an English-shaped `_one`/`_other` split; Localization must migrate them to CLDR categories (contained in `Strings`).
- A runtime language switch is not supported: views resolve text once; Localization will need a refresh on locale change.
- Shipped builds show a raw key if a content key is ever missing (sub-decision 3).

### Neutral
- Code-set text only: the editor's live translation preview is of little use while scenes hold no text.

## Risks

- **CSV importer differs from the assumed format on 4.7.2** (header name, ignored columns, file names) — retired: V1 run on 4.7.2 (2026-12-03) matched the layout used here; the decision does not depend on the details, only the file layout section would change.
- **`get_message()` on a compressed `OptimizedTranslation` behaves unexpectedly** (for example, cannot report a missing key) — V2; Verified 4.7.2: get_message() returns &"" for a missing key under both settings, so has_key() works either way. Decision: strings.csv.import sets compress=0 (int option, default 1 = OptimizedTranslation) so the imported resource is a plain Translation: exact has_key() (OptimizedTranslation compares 32-bit hashes), and get_message_list() works for tooling (it returns [] with a WARNING on OptimizedTranslation).
- **`StringKeys` drifts from the CSV** — blocking CI test in both directions (missing = failure, unused = warning).
- **The font lacks a glyph the writer uses** (`·`, `…`) — glyph CI test; the test names the character and key.
- **`architecture.md` still shows the old message payload** (§ Data Flow 4 and § Save API: a payload without `text_key`/`args`) — the five ADRs agree on the decided shape (2026-12-03); architecture.md is amended when they are accepted, and stories follow the ADRs.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| level-hud.md | **TR-hud-005** (strings side): rule 15 "Text comes from the UAT-1 strings data file … never from code"; the defining GDD owns key, placeholders and draft wording; AC27 (text rule) | One CSV, owner-named keys, `Strings` the only path; AC27's 70- and 120-character fixtures run through `MemoryTextSource` |
| menus-screens.md | **TR-menus-003** (strings side): rule 10 "Every string on these screens comes from the strings data file … No text is drawn from code"; rule 7 migration text with `{gold}`, `{diamonds}`, counter format, single-amount keys; AC22 | Keys kept verbatim; `{name}` placeholders; `format_int()` gives "999,999"; variant keys chosen by Save; message payload carries `text_key` + `args` |
| save-progress.md | Rule 14: `msg_progress_updated`, `_gold`, `_diamonds`; an amount of 0 is not shown; AC36 | Owner picks the key; payload contract (§ Key Interfaces) |
| screen-flow-scene-manager.md | AC31: Menus receives the key `msg_progress_updated` with 300 and 50 | Screen Flow queues `{text_key, args}` unchanged |
| rope-links.md | Refusal messages: three `slots` strings (singular, plural, top level), owned keys | `rope_refuse_slots_one` / `_other` via `text_count()`, `_top` chosen by Rope Links |
| factions.md | Rules 1, 3, 4: race `name`, trait `name`/`description` are string keys; `trait_baseline_name` | Content holds keys; loaders validate with `has_key()` |
| campaign-level-data.md | Rule 2: level and region `name` strings, shown in titles | `name` holds a key (sub-decision 2); `level_title` format string |
| currencies-economy.md | Counter: full number with thousands separator, never abbreviated; refusal amount "in words from the strings file" | `format_int()` with `fmt_thousands_sep` |
| collection-upgrade-screens.md (+ design/ux/collection.md OQ8) | Rule 18: strings are the strings file's; ordinals from the file per locale | `ordinal_<n>` keys via `ordinal()` (sub-decision 5) |
| world-map-regions.md | TR-worldmap-005 (texts side; assigned to ADR-0004): texts in the strings file; lock hint with `{current}` | Same rules; whole-sentence placeholder |
| all (TR-cross-001, strings clause; assigned to ADR-0002) | "Strings in one strings file (one language in UAT)" | This ADR is the strings half |

## Performance Implications
- **CPU**: One hash lookup and one format per text change; nothing per frame. Startup key check is a few hundred lookups, well under 1 ms (to confirm in P2).
- **Memory**: One `Translation` of a few hundred short strings: tens of KB. One font.
- **Load Time**: The `.translation` is loaded with the project settings; negligible.
- **Network**: None.

## Migration Plan

No existing code. First UI story creates `strings.csv`, `StringKeys`, `Strings`, both `TextSource`s and the CI test. Localization (after UAT) adds locale columns, moves `_one`/`_other` keys to the CSV plural columns inside `Strings.text_count()`, adds `NOTIFICATION_TRANSLATION_CHANGED` refresh in views and a locale-aware `fmt_thousands_sep`.

**Rollback plan**: `Strings` is the only reader; replacing the CSV with JSON (Alternative 1) changes only `EngineTextSource`.

## Validation Criteria

- **V1** (before acceptance — **done 2026-12-03 on 4.7.2**, `verification/2026-12-03-adr-check/report.md`; V2–V4 below likewise verified there, V3/V4 still also run as unit/CI tests): import a three-row `strings.csv` in the 4.7.2 editor; record the header the importer expects, the generated file name(s), the `compress` default, and whether a `_notes` column is ignored, in `docs/engine-reference/godot/` (closes U14).
- **V2**: on 4.7.2, `tr()` and `get_message()` for a missing key, with `compress` on and off; record results.
- **V3**: unit test: `"+{gold} gold".format({"gold": "300"}) == "+300 gold"` and an unknown placeholder left intact.
- **V4**: the glyph test fails on a fixture containing a character the font lacks.
- Unit tests (`tests/unit/strings/`): `text()` fills placeholders; missing argument, leftover brace and float argument are errors in strict mode; `text_count()` picks `_one`/`_other`; `format_int(999999) == "999,999"`; Menus AC22 texts are produced from fixtures.
- Integration test (`tests/integration/strings/`): the CI checks of Decision §6 on the real `strings.csv`.
- A debug and a release APK draw the same Title text (P3/P2).
- We will know this was right if Localization's first extra language needs no change outside `strings.csv`, `Strings` and the font.

## Related

- ADR-0002 (composition root, injection), ADR-0003 (Screen Flow message queue), ADR-0004 (data formats; content key validation), ADR-0005 (Save messages and their keys), ADR-0010 (army-layer texts), ADR-0011 (export includes the imported `.translation`)
- `docs/architecture/architecture.md` § Architecture Decisions AD-3, § Module Ownership (`Strings`), § Unverified claims U14
- `design/gdd/level-hud.md` rule 15, `design/gdd/menus-screens.md` rules 7 and 10, `design/gdd/save-progress.md` rule 14; `design/ux/*.md` § Localization Considerations
- `docs/engine-reference/godot/verification/2026-12-03-p4/report.md` § U14

## Decisions taken (2026-12-03, user)

Every recommendation was accepted (decisions file D0); D3 fixes the message payload and D6 makes this ADR critical.

1. **Key form** — (a) flat `snake_case` with an area prefix, GDD keys kept verbatim.
2. **Content names in JSON** — (a) `name` fields of level/region/race/trait/unit records hold a string key.
3. **Missing key in a shipped build** — (a) draw the key and log once per key.
4. **Plurals in UAT** — (a) `_one`/`_other` keys behind `Strings.text_count()`.
5. **Ordinals (UAT-2)** — (a) one key per value, `ordinal_<n>`.
6. **Translator notes** — (a) a `_notes` column in `strings.csv` (the importer ignores `_`-prefixed columns, verified 4.7.2); (b) a sidecar file only if that changes.
7. **Shared title key** — (a) one `level_title` "{region} {order} · {level}" for the HUD title and Pause.
8. **Message payload (D3, cross-ADR)** — `message_raised(id, {text_key: StringName, args: Dictionary})` for every one-time message (§ Key Interfaces).
9. **Criticality (D6)** — critical ★; 9 critical ADRs in total.
