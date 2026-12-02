# Campaign Level Data

> **Status**: Approved (lean re-review 2026-11-29, after the cross-GDD review of 2026-11-26 and two revisions the same day; see its review log)
> **Author**: user + Claude
> **Last Updated**: 2026-11-29 (B5 adopts the World Map UX spec; duplicate criterion ids renumbered; stale references, the `keep_hit_radius` range and the dependency rows corrected)
> **Last Verified**: 2026-11-22
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Implements Pillar**: 3. Paint the map, grow the army (`design/gdd/game-concept.md` § Pillars); its levels are tuned for Pillar 2 (2–3 minutes, one glance)

## Summary

Campaign Level Data is the campaign's content: regions, their levels, and for each level the keeps (position, owner, starting troops), the rival's `think`, `aggro` and seed, whether it waits for the player's first rope, and what comes next. It owns the loader that checks every level against the invariants other systems impose (L1, I2, R3, bounds) before a match is built, so bad data fails loudly rather than breaking a match. UAT-1 ships the five prototype maps in two playable regions, the Green Vale (three levels) and region 2 (two), plus three fog-only region records (r3–r5) with no levels yet (decided 2026-12-02).

> **Quick reference** — Layer: `Feature` · Priority: `MVP` (UAT-1) · Key deps: `Keep Levels, Rival AI, Level State & Match Flow, Touch & Mouse Input (I2), Rope Links (R3)`

## Overview

Campaign Level Data is the content of the campaign: the regions, the levels in each, and for every level the keeps on the table (where they stand, who owns them, how many troops they start with), the rival's two difficulty numbers and seed, whether the level waits for the player's first rope, and which level comes next. It is data, not behaviour: it defines the record that Level State builds a match from, that Rival AI reads its `think` and `aggro` from, and that World Map & Regions draws as nodes. It also owns the loader that checks every level against the invariants other systems impose before a match is built, so a bad layout fails loudly in development and refuses to load in a shipped build rather than breaking a match. In UAT-1 it ships the five maps the prototype was played on, re-checked against those invariants, in two playable regions: the Green Vale holds the first three and region 2 the last two (decided 2026-12-02, so the first conquest comes with levels still ahead). Three fog-only region records (r3–r5) have no levels yet. The player meets this system as the levels themselves: how the board is laid out decides whether a level is a gentle race for neutrals or a knife fight over the middle keep. Without it there is nothing to play.

## Detailed Design

### Core Rules

1. **Shape.** The campaign is a list of **regions**; each region has an ordered set of **levels**, possibly empty (a region with no levels is legal, never unlocks and stays fogged: World Map & Regions F2, decided 2026-11-22); each level is one **level record**. A **region record** holds `id`, `name`, `order` (its 1-based place in the campaign), and two fields World Map & Regions defines (added 2026-11-22): `fog_shape` (the art id of its silhouette under fog) and `banner_anchor` (a map-pixel point where conquest banners gather). It may also hold `rival_race` (optional: a race id string; default `human`), the race the rival plays on this region's levels (Factions, decided 2026-11-25). **Campaign order** is region `order`, then level `order`. Each level's `region_id` and `order` are the one source of truth for membership and sequence (decided 2026-11-22): a region record does not list its levels, and the loader builds each region's level list from the levels that name it. A region that no level names is empty. Ids are short stable strings (`gv` for the Green Vale, `r2` for region 2, `gv-01` … `gv-05` for the five UAT levels; an id's prefix says nothing about its region, which only `region_id` gives: `gv-04` and `gv-05` are region 2's levels, decided 2026-12-02), never renumbered and never reused once shipped: Save & Progress keeps results by id and tolerates ids it no longer knows (its rule 10), so renaming an id orphans every player's result for it.
2. **The level record** is the contract Level State (its rule 1) and Rival AI (its rule 2) consume. Every field is required unless marked optional or reserved; a missing required field, or a value of the wrong type, is a parse failure and the level is Rejected. Types: `id`, `region_id` and `name` are strings; `order` an int ≥ 1; `wait_for_first_rope` a bool; `think` and `aggro` numbers; `seed` an int; keep `id` and `troops` ints, `owner` one of the three words; keep `x`, `y` and `node` `x`, `y` whole logical pixels (ints), as in the prototype; `decor` points numbers; `rival_race` a string; `stars.time` a number. The fields:
   - `id`, `region_id`, `name`, `order` (1-based within the region);
   - `wait_for_first_rope` (bool);
   - `rival`: `think` (s), `aggro` (0–1), `seed` (int);
   - `keeps[]`: `id` (0-based, ascending, unique within the level), `x`, `y` (logical table pixels), `owner` (`player` | `rival` | `neutral`), `troops` (int);
   - `node`: `x`, `y` on the world map image (720 × 1,280 map pixels), where World Map & Regions draws this level's node (added 2026-11-22 from that GDD);
   - `decor` (optional): `river`, a polyline of table points, drawn and nothing else;
   - `rival_race` (optional): a race id that replaces the region's for this level; absent means the region's. An id that names no loaded race is a level-data error in development, naming the region or level and the id; a shipped build plays `human` and logs it (Factions, decided 2026-11-25);
   - `stars` (optional; Stars & Rewards, decided 2026-11-25): `{ time }`, the level's star time in seconds, in whole tenths, above 0. With no block the level has no time goal. A bad value rejects the block, not the level, and is logged. A UAT-1 build has no block, and every win is `win_stars`.
3. **The table** is 720 × 1,280 logical pixels, portrait (Touch & Mouse Input owns the table and its scaling to the screen). Every position in a record is in those units. Keep order (`id`) matters: Troop Marching resolves arrivals keep by keep in ascending id (its rule 11) and Rival AI breaks ties by lower id, so authors keep ids stable within a level too.
4. **Starting troops are per keep**, including the player's and the rival's. The prototype's single `player_start` (10) and per-map `rival` number are written into each keep's `troops`; the baseline keeps those values. A keep's starting level follows from its troops by Keep Levels F1 (`rise_level`), with no history (its rule 8): a neutral with 16 troops starts at level 2.
5. **The first-rope wait** (decided 2026-11-22; closes Level State Open Question 2): `wait_for_first_rope` is true on the first level of the game (`gv-01`) and false everywhere else. It is a field, not a rule, so a tutorial level may set it later. The prototype's `ai_grace` (60 s before the rival may attack on map 1) is not carried: `game-concept.md` replaces it with this first-rope rule.
6. **The rival's seed is fixed per level** (decided 2026-11-22; closes Rival AI Open Question 2): `rival.seed` is a constant in the record, so every attempt at a level meets the same rival given the same player actions. A level with no rival keep still carries a `rival` block (unused).
7. **Sequence.** `next(level)` is the loaded level with the next higher `order` in the same region, else the lowest-order loaded level of the next region in campaign order (rule 1) that has loaded levels (an empty region is skipped), else none. Only loaded levels count: a level a shipped build drops at campaign load (Rejected, rule 8, or dropped by B3 or B7) is not in the sequence, so `next()` skips it to the next playable level and the skip is logged; an order gap is skipped the same way (decided 2026-11-22). World Map & Regions derives which nodes are unlocked from Save & Progress results and this sequence; this GDD never stores progress. World Map's first level (its F1 `first_of_campaign` and F2 `first(R)`) is the lowest-order loaded level, the start of this sequence, so a dropped order-1 level moves the start to the next loaded level (decided 2026-11-26; World Map & Regions AC23). A region is complete (World Map & Regions' Conquered, its rule 4 and F2) when every loaded level in it is beaten; a region with no loaded levels is never complete.
8. **The loader validates every record before Level State builds a match**, against invariants other systems impose (Formulas: L1, I2, R3, B1–B4, B7, B8, and Troop Marching's M2 and M3). M2 is the same inequality as R3 (`ceil(L / (v × s)) + 1 ≤ pawns_per_rope_max` holds exactly when `s ≥ L / ((pawns_per_rope_max − 1) × v)`, 40 and 39 at baseline), so the loader checks it once and a breach names both R3 and M2; M3 (`speed_min × send_interval ≥ pawn_min_spacing × size_max`) is checked per level with them. Every check runs at campaign load (app start): B3, B5 and B7 once over the whole campaign, and the per-level checks (L1, I2, R3 with M2, M3, B1, B2, B4, B6, B8) for every level. Each build request validates its level again; a shipped build gets the same answer, and this is what lets a development build hot-reload a file. A development build stops with an error naming the level id, the rule and the offending values. A shipped build drops a level that fails at campaign load from the campaign and logs it, so it has no node and `next()` skips it (rule 7, decided 2026-11-22); Screen Flow's load-failure rule (its rule 11) covers a level that still fails when its match is built (an unreadable file), and the case where nothing playable survives campaign load. A level that fails validation is never built, so no match can start from bad data. **Policy for bad data** (decided 2026-11-22; one rule for every GDD): a level record, and every check that compares a level with tuning (L1, I2, R3, B1–B4, B7, B8, Troop Marching M2 and M3), is Rejected in a shipped build, never clamped. Global tuning constants that do not depend on a level (Touch & Mouse Input I1, I3, I4; Rope Links R1, R2, R4; Troop Marching M1, M4–M7; Keep Levels K1–K4; Troop Generation I1–I3; the knobs in Rival AI's tuning file) are checked once at app start by their owners and, in a shipped build, clamped to the nearest valid value and logged, so the game still runs. There are two runtime adjustments, and neither changes level data: Touch & Mouse Input's touch radius `keep_touch_radius` (its F1b), which never changes `keep_hit_radius` or any check here (Edge Cases), and B6's HUD band shrink in a shipped build (Level HUD H1).
9. **Registration.** At app start the loader registers with Save & Progress the set of known level ids and region ids, loaded ones only: a level or region dropped at campaign load is not registered, so a stored result for it is kept and ignored like a removed id (Save rule 10; the registration is the "lookup it registers" of Save's Dependencies section), and offers World Map the region and level sequence. It never reads or writes the progress file.
10. **Decor has no effect on play.** The river polyline is drawn by the Level scene behind the keeps; ropes and pawns cross it freely, as in the prototype. Anything that affects play is a keep.
11. **Content ships as data files**, one per level plus one per region, in the format the architecture decides (an ADR); the GDD fixes the fields and ranges, not the syntax. Development builds reload a level file on change without a restart (tools item).
12. **UAT-1 content: two playable regions** (the player's decision, 2026-12-02, cross-GDD review B1; until then one region held all five). The five prototype maps ship in their played order across two regions (Content below). The Green Vale, `gv`, `order` 1, holds the first three (`gv-01` … `gv-03`). Region 2, `r2`, `order` 2, placeholder `name` "Forest", holds the last two: `gv-04` is its `order` 1 and `gv-05` its `order` 2. The split puts the first conquest, and from UAT-2 its diamonds and the first race unlock, after the third level, with two unbeaten levels ahead (Currencies & Economy F4, F6). The two levels keep their ids (rule 1). Regions 3–5 ship as region records with an `id` (`r3` … `r5`), a placeholder `name`, `order` 3–5, their `fog_shape` and `banner_anchor`, and no level naming them (decided 2026-11-22), so World Map & Regions draws their fog from data (its rule 13). Every region id is permanent once shipped (rule 1): later builds add levels that name these regions rather than replacing the records. The split is made before the first UAT-1 build because it cannot be made after one. The difficulty ramp across the five levels is data: `think` 3.0 → 1.4, `aggro` 0.3 → 1.0, rival keeps 1 → 3 with 10 → 18 troops, keeps 7 → 11. UAT-2 and later add regions by adding files; no rule here changes.
13. **No level needs a rare race or an upgrade** (Factions, decided 2026-11-25; card level decided 2026-11-29). Every level is authored and tested to be winnable with the `human` race at unit card level 1; none may require a `diamonds` race or a card upgrade. The proof is a recorded win of each level played that way (AC21).

### Content: Region 1, the Green Vale (`gv`), and Region 2, the Forest (`r2`)

Measured on the prototype's layouts (`prototypes/tower-war/config.js` MAPS); table 720 × 1,280; `keep_hit_radius` 78; `pawn_speed` 110; `pawns_per_rope_max` 40. Player keep 10 troops on every level.

| Region · order | Id | Name | Keeps (P / R / N) | Rival troops each | Neutral troops (sum) | Neutrals starting level 2 | `think` | `aggro` | Wait | Tightest pair | Longest pair | R3 needs `send_interval` ≥ |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `gv` · 1 | gv-01 | First Field | 7 (1 / 1 / 5) | 10 | 36 | none | 3.0 | 0.3 | yes | 262 px | 810 px | 0.189 s |
| `gv` · 2 | gv-02 | The Ford | 8 (1 / 1 / 6) | 15 | 68 | 2 (the two 16s) | 2.4 | 0.6 | no | 206 px | 932 px | 0.217 s |
| `gv` · 3 | gv-03 | Crossroads | 9 (1 / 2 / 6) | 14 | 73 | 1 (the 25) | 2.0 | 0.75 | no | 226 px | 919 px | 0.214 s |
| `r2` · 1 | gv-04 | Twin Hills | 10 (1 / 2 / 7) | 16 | 86 | 1 (the 20) | 1.7 | 0.85 | no | 220 px | 914 px | 0.213 s |
| `r2` · 2 | gv-05 | The Last Keep | 11 (1 / 3 / 7) | 18 | 94 | 3 (16, 16, 24) | 1.4 | 1.0 | no | 180 px | 920 px | 0.214 s |

Region records (decided 2026-12-02):

| Id | Name | `order` | Levels |
|---|---|---|---|
| `gv` | Green Vale | 1 | gv-01, gv-02, gv-03 |
| `r2` | Forest (placeholder) | 2 | gv-04, gv-05 |
| `r3`, `r4`, `r5` | placeholders | 3, 4, 5 | none |

Elsewhere in this GDD a note that reads "Green Vale:" followed by five values (F1, F2, F3, B2, B6, B8 and the criteria that cite them) means these five levels in campaign order, gv-01 … gv-05, whichever region each is in.

Rival keeps of 15 troops or more also start at level 2 (F3): gv-02's, gv-04's and gv-05's. Every level passes I2 (≥ 156 px), R3 (0.6 ≥ 0.217) and L1. The keep coordinates are the prototype's and are reproduced in the data files, not here; the river polylines on gv-02, gv-04 and gv-05 are decor. `rival.seed` values are assigned when the files are written (any fixed integers). The `node` positions have no prototype source (`config.js` holds keeps only): they are content, authored with the map art of the Green Vale and region 2 (art-director and level-designer, before the UAT-1 build; gv-04 and gv-05 sit in region 2's area); until then the files carry placeholder positions, and at every stage the shipped files raise no B5 warning (AC1). The level names and region 2's name are placeholders until the writer passes over both regions.

### States and Transitions

This system has no runtime behaviour of its own; a record passes through the loader once at campaign load (app start) and again on every build request (rule 8).

| State | Meaning | Enter when | Leave when |
|---|---|---|---|
| On disk | The data file as authored | Shipped or saved by the author | Campaign load, or a start, Retry, Next level or Restart request naming its id → Parsing |
| Parsing | Read and typed; unknown fields ignored, missing required fields are a failure | Campaign load or a request | Parsed → Validating; a parse failure → Rejected |
| Validating | Per level: L1, I2, R3 (with M2), M3, B1, B2, B4, B6, B8; over the whole campaign, at campaign load only: B3, B5 (warnings), B7 (rule 8) | Parsed | All pass → Valid; any fails → Rejected. B5 and B6 are warnings and never reject |
| Valid | Handed to Level State, which builds the match | Checks pass | Level State's Loading state takes over |
| Rejected | Not built; the error is logged with level id, rule and values | A failure | Development: the build stops. Shipped, at campaign load: dropped from the campaign, no node, skipped by `next()` (rule 7). Shipped, on a request: Screen Flow's load failure |

A record is re-parsed and re-validated on every request (a Retry included): validation is cheap (a few dozen pairwise distances) and it is what lets a development build hot-reload a level file.

### Interactions with Other Systems

| System | Direction | What flows | Owner of the interface |
|---|---|---|---|
| Level State & Match Flow | out | The validated level record (its rule 1): keeps, `wait_for_first_rope`, the rival block; the L1 guarantee | Level State defines the record it needs; this GDD fills and validates it |
| Rival AI | out | `rival.think`, `rival.aggro`, `rival.seed`, the rival's starting keeps (its rule 2) | Rival AI defines the fields and ranges |
| Keep Levels | out | Starting `troops` per keep, from which it derives the starting level (its rule 8, F1) | Keep Levels |
| Touch & Mouse Input | in (a rule) | Invariant I2: every keep pair at least `2 × keep_hit_radius` apart (its F5) | Touch & Mouse Input owns the rule; this GDD enforces it at load |
| Rope Links | in (a rule) | Invariant R3: `send_interval ≥ longest_rope / (speed_min × (pawns_per_rope_max − 1))` per level (its F5, R3) | Rope Links owns the rule; this GDD enforces it at load |
| Troop Generation | in (a bound) | `troop_cap` bounds starting troops (B1) | Troop Generation |
| Save & Progress | out | The set of known level ids and region ids, registered at app start (its rule 10) | Save & Progress validates; this GDD supplies |
| World Map & Regions | out | Regions, levels, their order and names (loaded levels only: one dropped at campaign load has no node, rule 7); `next(level)`; the level record's `node` (rule 2) and the region record's `fog_shape` and `banner_anchor` (rule 1), fields World Map & Regions defines. B5 warns on node spacing, the two no-node corners and name-tag overlap, with the sizes of the World Map UX spec (`design/ux/world-map.md`) | World Map draws and derives unlocks |
| Screen Flow & Scene Manager | out | A load failure when a level's match cannot be built (an unreadable file), and "nothing playable" when nothing survives campaign load (Edge Cases), for its load-failure rule (its rule 11); a level Rejected at campaign load never reaches it (rule 7) | Screen Flow |
| Stars & Rewards (UAT-2) | out | The `stars` block per level, `{ time }` (rule 2) | Stars & Rewards defines it; this GDD stores and checks it |
| Factions (UAT-2) | in/out | In: the loaded race ids, to check `rival_race`. Out: `rival_race` per region and per level (rules 1, 2) | Factions owns the races; this GDD owns the field |
| Currencies & Economy (UAT-2) | out | Level and region ids, each level's region, region `order` and the level counts, for its reward lookups | Currencies & Economy owns the amounts |
| Tutorial & Onboarding (after UAT) | out | May add tutorial levels or set `wait_for_first_rope` and `aggro` 0 on them: all data | Tutorial |
| Guardian Castles (Alpha) | out | A region's last level may carry a guardian block (data) | Guardian Castles |
| Level HUD | in/out | In: `hud_top_px`, `hud_bottom_px`, `pause_hit_px` and invariants H1 and H2, which this GDD checks as B6. Out: region name, level `name` and `order` for the title line | Level HUD owns H1 and the band sizes; this GDD checks them at load |
| Menus & Screens | out | Level `name` and `order` for the result overlays | Menus & Screens |
| Troop Marching & Clashes | in (rules) | Invariants M2 and M3, checked per level with R3 (rule 8); `speed_min` (its F8); keep id order for its arrival rule (its rule 11) | Troop Marching owns the rules; this GDD enforces them at load |
| Unit Roster & Stats (UAT-2) | in | `speed_min` of the races a level can launch, for R3 and M2 (its rule 11; its floor U2, 55 px/s) | Unit Roster & Stats supplies; this GDD enforces |
| Faction Collection & Unlocks (UAT-2) | out | The loaded regions, their `order` and which have levels (its C1) | Faction Collection & Unlocks reads |

## Formulas

This system defines no gameplay rate or curve of its own; its formulas are the measurements the loader makes and the invariants it enforces. The difficulty ramp (rule 12) is authored data, listed in Content, not a formula.

### F1. Longest rope and invariant R3

The longest_rope formula is defined as:

`longest_rope(level) = max over keep pairs (i < j) of dist(k_i, k_j)`, and R3 holds when `send_interval ≥ longest_rope / (speed_min × (pawns_per_rope_max − 1))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| dist(k_i, k_j) | float, px | 156–1,226 | calculated | Centre distance of a keep pair on the 720 × 1,280 table, at baseline `keep_hit_radius` r 78 and `keep_hit_lift` 35: the minimum is I2's 2r, the maximum the diagonal of the box B2 leaves for keep centres, √((720 − 2r)² + (1,280 − 2r − keep_hit_lift)²) |
| send_interval | float, s | 0.3–2 (0.6) | data file (Rope Links) | Seconds between pawns on one rope |
| speed_min | float, px/s | ≥ 1 (110 at UAT-1: `pawn_speed`) | data file (Troop Marching F8; from UAT-2 supplied by Unit Roster & Stats rule 11, floor U2 55 px/s) | The slowest unit the level can launch |
| pawns_per_rope_max | int | 10–100 (40) | data file (Rope Links) | Most sent pawns one rope may carry |

**Output Range:** `longest_rope` 810–932 px on the Green Vale. The ceiling for any level is the diagonal of the box B2 leaves for keep centres, √((720 − 2r)² + (1,280 − 2r − keep_hit_lift)²) with r = `keep_hit_radius`: 1,226 px at baseline (a 564 × 1,089 px box), 1,308 px at Touch & Mouse Input's I1 floor r 48. (The full table diagonal, 1,470 px, cannot occur: a keep on a corner breaks B2.) Rope Links, Troop Marching & Clashes, Rival AI, Unit Roster & Stats and the registry quote 1,258 px, the ceiling before B2's lift (2026-11-22); it stays a safe upper bound, so their checks and numbers hold (Level State AC10 uses 1,226 px). R3's bound at baseline: 0.189–0.217 s on the Green Vale, 0.286 s at 1,226 px; `send_interval` 0.6 passes every possible level at `speed_min` 110, and so does the `send_interval` minimum 0.3, so R3 cannot fail on UAT-1 data at the baseline radius. From UAT-2 a slow unit lowers `speed_min` and raises the bound: at `speed_min` 50 the 1,226 px rope needs 0.629 s, which 0.6 fails, so a slow race on a big map is caught at load (on the conservative 1,258 px bound the same case needs 0.645 s); `speed_min` 55 needs 0.572 s and passes.
**Example:** gv-02: the player keep (180, 1080) and the rival keep (540, 220) are 932 px apart; 932 / (110 × 39) = 0.217 ≤ 0.6, passes.

### F2. Tightest spacing and invariant I2

The min_spacing formula is defined as:

`min_spacing(level) = min over keep pairs (i < j) of dist(k_i, k_j)`, and I2 holds when `min_spacing ≥ 2 × keep_hit_radius`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| keep_hit_radius | float, px | 48–90 (78; above 90 the Green Vale fails I2, Touch & Mouse Input F1) | data file (Touch & Mouse Input) | The keep's rule radius; the baseline touch circle, centred `keep_hit_lift` above the keep (Touch & Mouse Input F1) |

**Output Range:** the bound is 156 px at baseline. Green Vale: 262, 206, 226, 220 and 180 px, all pass; gv-05 has 24 px to spare. At `keep_hit_radius` 90 the bound is 180 and gv-05 passes exactly; at 91 it fails, so raising the radius in the data file is a content check, not a free knob; the accessibility setting never changes `keep_hit_radius`, only Touch & Mouse Input's `keep_touch_radius` (Edge Cases).
**Example:** gv-05: keeps 9 (360, 560) and 10 (360, 380) are 180 px apart; 2 × 78 = 156 ≤ 180.

### F3. Starting level

The start_level formula is defined as:

`start_level(keep) = rise_level(keep.troops)` (Keep Levels F1: 3 if ≥ `lv3_at`, 2 if ≥ `lv2_at`, else 1), with the thresholds of the keep's owner (Factions `effective_thresholds`, added 2026-11-25): the player's active race for a player keep, the level's `rival_race` for a rival keep, the baseline for a neutral

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| keep.troops | int | 0–`troop_cap` (60) | data file (this GDD) | Starting troops |
| lv2_at, lv3_at | int | 15, 35 at baseline and for `human`; 12, 40 for `beast` | data file (Keep Levels; race offsets from Factions) | The level thresholds of the keep's owner |

**Output Range:** 1–3. Green Vale: every player keep starts at level 1 (10 troops). Rival keeps of 15 or more start at level 2: gv-02's one (15), gv-04's two (16) and gv-05's three (18); gv-01's (10) and gv-03's two (14) start at level 1. Seven neutrals start at level 2 (16, 16, 25, 20, 16, 16, 24); none at level 3. The `rival_race` of the Green Vale and of region 2 is `human` (decided 2026-11-25 and 2026-12-02), so these counts are unchanged. Under a `beast` rival a rival keep starting with 12 to 14 troops starts at level 2. A player keep starts with 10 troops, level 1 under either race.
**Balance note** (decided 2026-11-22: intended). A level 2 rival keep holds 2 rope slots from step 0, so the rival opens with more slots than the player's 1: gv-02 2, gv-03 2 (two level 1 keeps), gv-04 4 and gv-05 6 at step 0. gv-03's two 14-troop keeps reach 15 on the first beat (2.5 s), before the rival's first pass, so the rival's slots at its first pass are 1 / 2 / 4 / 4 / 6 across gv-01 … gv-05. It is part of the Green Vale ramp with `think` and `aggro`; the player catches up by taking the level 2 neutrals. Playtest question for UAT-1: does gv-05's 6-slot opening read as a hard final level or as unfair? A neutral at level 2 or 3 holds more rope slots once captured, which is the reward for taking the big ones; it is authored by giving it ≥ 15 or ≥ 35 troops, never by a level field.
**Example:** gv-03's centre neutral, 25 troops: 25 ≥ 15 and < 35 → level 2.

### F4. Sequence

The next formula is defined as:

`next(level) = the loaded level with the next higher order in level.region, else the lowest-order loaded level of the next region after level.region (in campaign order) that has at least one loaded level, else none`

**Variables:** `order` (int, 1–N, data file), regions in campaign order (data file).
**Output Range:** one level or none. UAT-1: gv-01 → gv-02 → gv-03 → gv-04 → gv-05 → none. The step from gv-03 to gv-04 crosses from the Green Vale into region 2; regions r3–r5 have no levels yet and are skipped. A dropped level, or a gap in the orders, is skipped: with gv-03 Rejected, `next(gv-02)` is gv-04 (rule 7).
**Example:** `next(gv-03)` = gv-04.
**Use by Menus & Screens:** `next()` crosses into the next region, but the Win overlay offers *Next level* only when `next(level)` is in the same region (Menus & Screens F2, decided 2026-11-22), so a region's last level always returns to the World Map, which plays the conquest sequence. In the shipped data that is gv-03 (the Green Vale) and gv-05 (region 2).

### F5. Rival reach

The rival_reach formula is defined as:

`rival_reach(level) = the set of keeps k with owner = rival at step 0 for which blocking_keep(k, p) = none for at least one keep p with owner = player at step 0` (Rope Links F6)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| k, p | keep | the level's keeps | data file (this GDD) | A rival start keep and a player start keep |
| blocking_keep | keep or none | | calculated (Rope Links F6) | The nearest keep in the way of k → p; it reads `align_tolerance` (5°) and `keep_hit_radius` (78) |

**Output Range:** a set of 0 to (rival start keeps) keep ids; empty when the level has no rival keep or no player keep in reach. `blocking_keep` reads positions only, never owners or troops, so the set holds for the whole match: a rival start keep outside it can never rope the player's start keep, whatever its troops, `aggro` or the stall breaker (Rival AI rule 8: "along any rope `tie_legal` allows"). It is a measurement of the loaded data, not runtime code; a development build logs each level's set at campaign load as an observation, never a warning.

| Level | Rival start keeps | `rival_reach` | The keep in the way | Angle between the two bearings | The set changes when `align_tolerance` is below |
|---|---|---|---|---|---|
| gv-01 | 1 | none | 4 (360, 660), on the line | 0° | never |
| gv-02 | 1 | none | 4 (360, 760) | 4.28° | 4.28° |
| gv-03 | 1, 2 | 1, 2 | none (the nearest candidates are over 12° and over 78 px off the line) | — | never, for 0–15° |
| gv-04 | 1, 2 | none | 5 (250, 720) and 6 (470, 720) | 2.39° | 2.39° |
| gv-05 | 1, 2, 3 | none | 10 (360, 380) for keep 1; 6 (360, 900) for keeps 2 and 3 | 0° and 4.94° | 4.94° |

Keep ids follow the prototype's order (`config.js` MAPS). The angles are hand arithmetic (2026-12-02); AC22's check is the authority.
**Example:** gv-05, k = keep 2 (140, 300), p = keep 0 (360, 1110): the bearing to p is 74.81° and to keep 6 (360, 900) 69.87°, 4.94° apart (≤ 5°); keep 6 is 55 px off the line (≤ 78) and nearer than p, so `blocking_keep` = keep 6 and keep 2 is not in the set.
**Why it is recorded** (cross-GDD review W2, 2026-12-02): on gv-05 the set is empty by 0.06° of `align_tolerance`, a Rope Links value tuned for drag feel. At 4.9° keeps 2 and 3 could rope the player's 10-troop start keep on their second pass, which is a different level from the one tested. `align_tolerance` and `keep_hit_radius` are therefore content checks, not free knobs: a change to either, or to a keep position, that alters a set in the table fails AC22, and the level is then re-authored or the table is changed on purpose with a new recorded win (AC21).

### Bounds B1–B8 (checked with L1, I2 and R3 at load)

- **B1.** `0 ≤ keep.troops ≤ troop_cap` (60) for every keep. A player keep at 0 is legal (it is captured by the first enemy pawn) but is a development warning.
- **B2.** `keep_hit_radius ≤ x ≤ 720 − keep_hit_radius` and `keep_hit_radius + keep_hit_lift ≤ y ≤ 1,280 − keep_hit_radius`: at the top the touch circle, centred `keep_hit_lift` above the keep (Touch & Mouse Input F1), lies on the table; at the bottom the circle of `keep_hit_radius` around the keep's base, which holds its plaque and slot dots (Level HUD rules 3–4), lies on it (decided 2026-11-22: both circles). At baseline (r 78, lift 35): x 78–642, y 113–1,202. Green Vale extremes: x 130–590, y 190–1,110, all inside. The box for keep centres is 564 × 1,089 px, so `longest_rope`'s ceiling is 1,226 px (F1).
- **B3.** Keep ids are 0 … N−1 with no gaps; level ids and region ids are unique across the campaign and share one namespace (a level may not take a region's id); every `region_id` names a region; level `order` within each region is 1 … N with no gaps or repeats, and region `order` is 1 … M likewise. An order gap is a development error only: a shipped build skips it (Edge Cases). The keep-id check is per level; the id, `region_id` and order checks run once over the whole campaign (rule 8).
- **B4.** `0.5 ≤ rival.think ≤ 10`, `0 ≤ rival.aggro ≤ 1`, `rival.seed` an integer and required: a record without it is a parse failure and is Rejected, since Rival AI has no fallback seed (Rival AI F1, F4 ranges; its rule 3).
- **B5** (development warnings, never a rejection; added 2026-11-22 from World Map & Regions; spacing, corners and name tags adopted 2026-11-29 from the World Map UX spec, `design/ux/world-map.md` § Layout Zones, § Component Inventory). Checked once at campaign load over every loaded level, in map pixels. Each breach is its own warning naming the level id or ids, the sub-check and the values. The map still works if any fails, so none rejects and a shipped build draws every node. The sizes below are keys of the `world_map` UI data file, which the World Map UX spec owns (`design/ux/world-map.md` § Layout Zones for the corners, § Component Inventory and its closing paragraph for the node and tag sizes); the loader reads them from that file, and the numbers here are its baseline (registry: `node_min_spacing`, `settings_no_node_x_min`, `settings_no_node_y_max`, `collection_no_node_x_min`, `collection_no_node_y_min`, `node_art_size`, `star_row_height`, `tag_top_offset`, `tag_width`, `tag_lines`, `tag_line_height`). World Map & Regions rule 14 does not list them yet (edit 14 below).
  - **B5a.** `0 ≤ node.x ≤ 720` and `0 ≤ node.y ≤ 1,280`: the node lies within the map image.
  - **B5b.** Not a loader check (decided 2026-11-29). Whether a node sits inside its own region's area is checked by eye in the art pass when the map art is made: the region record has no area the loader could test (`fog_shape` is an art id). Revisited 2026-12-02, when region 2 got gv-04 and gv-05: it stays an art-pass check.
  - **B5c.** No two node centres, in the same region or not, are closer than `node_min_spacing` (104 px: the 96 px tap circle plus an 8 px gap). Exactly 104 passes.
  - **B5d.** No node centre lies in the Settings corner (`node.x ≥ settings_no_node_x_min` and `node.y ≤ settings_no_node_y_max`, 552 and 168: the button's hit area x 608–704, y 16–112, plus 56 px for a node's 48 px tap radius and an 8 px gap) or in the Collection corner (`node.x ≥ collection_no_node_x_min` and `node.y ≥ collection_no_node_y_min`, 512 and 1,072: hit area x 568–704, y 1,128–1,264, plus 56 px). The four bounds are stored keys, not computed by the loader; the UX spec keeps them in step with the button sizes. Both are reserved from UAT-1, so no node moves when the buttons ship.
  - **B5e.** No two levels' name-tag boxes overlap. Every level's box is the same size, whatever its name (decided 2026-11-29: a fixed conservative box, no text measurement): `tag_width` 180 px wide, centred on `node.x`, and `tag_lines` × `tag_line_height` tall (2 × 30 px = 60 px; 24 px type at a 30 px line height, a data value, provisional until art bible §7). Its top edge is `node.y + tag_top_offset` (68): half the node art (`node_art_size` 80 px, so 40), a 4 px gap, the 20 px held-star row (`star_row_height`) and a 4 px gap. The star row's space is reserved from UAT-1, so the box does not move when stars ship in UAT-2. The box spans x `node.x − 90` to `node.x + 90` and y `node.y + 68` to `node.y + 128`; two boxes overlap when their nodes are less than 180 px apart in x and less than 60 px apart in y. Boxes that only touch pass. It follows that two nodes pass only when they are at least 180 px apart across or at least 60 px apart down: two nodes side by side at the 104 px minimum of B5c warn (a consequence of the box, not a further rule). Whether a name fits two lines is a strings check, not this bound.
- **B6 = Level HUD invariants H1 and H2** (development warnings; H1 added 2026-11-22, H2 2026-11-29). No keep's touch circle (centred `keep_hit_lift` above the keep) lies under the HUD's top band, and no keep's base circle (its plaque and slot dots) under the bottom strip: `min(keep.y) ≥ hud_top_px + keep_hit_radius + keep_hit_lift` (213 at baseline) and `max(keep.y) ≤ 1,280 − hud_bottom_px − keep_hit_radius` (1,142). Green Vale: max y 1,110 passes on every level; min y warns on gv-03 (210), gv-04 (200) and gv-05 (190) (decided 2026-11-22: the top bound measures the real touch circle, lift included). A shipped build shrinks the breached band on that level, the top band to `min(keep.y) − keep_hit_radius − keep_hit_lift` (97, 87 and 77 px on gv-03/04/05) or the bottom strip to `1,280 − max(keep.y) − keep_hit_radius`, and never moves a keep. **B6 also checks Level HUD invariant H2** (development warning; added 2026-11-29): no keep's touch circle (centred `keep_hit_lift` above the keep) intersects the Pause hit rectangle (x 616–712, y 0–96, `pause_hit_px` 96). The loader checks H2 at the data radius `keep_hit_radius`, never at `keep_touch_radius` (decided 2026-11-29, user): it is the only radius known at load. If the accessibility setting later raises `keep_touch_radius` into the Pause square, a press inside the square goes to Pause (Level HUD's edge case on a touch circle over the Pause corner; Level HUD owns it). A breach is a distance from the circle's centre to the rectangle below `keep_hit_radius`; a circle that only touches it passes. Green Vale passes on every level (smallest clearance 4.9 px, gv-04; AC9d). The Pause corner never shrinks (Level HUD rule 11), so a shipped build changes nothing on an H2 breach; the warning is the author's signal to move the keep.
- **B7** (region records; added 2026-11-22). `id`, `name`, `order` (int ≥ 1), `fog_shape` (string art id) and `banner_anchor` (int x, y) are required, and `banner_anchor` lies within the 720 × 1,280 map image. A development build stops naming the region and the field; a shipped build drops that region and every level naming it, logs it, and continues (as for B3).
- **B8** (keeps per level; added 2026-11-22). A level has at most `keeps_max` keeps (15, data file). Rope Links F5 (15 keeps × 3 ropes, about 945 sent pawns), Troop Marching F9 and the performance criteria (Rope Links AC31) assume it. A level with more is Rejected naming B8 and the count. Green Vale: 7–11 keeps, pass.
- **L1** (Level State): at least one keep with `owner = player` and at least one with `owner ≠ player`.

### Boundary check

Worked at the extremes (lens: systems-designer): a two-keep level (one player, one rival, at opposite corners of the B2 box, 1,226 px apart) passes L1, B2 and I2 and is the hardest R3 case; a one-keep level fails L1; a level with every neutral at 60 troops is legal and starts every neutral at level 3; `send_interval` at its minimum 0.3 fails R3 only above 1,287 px at `speed_min` 110, which no level reaches at the baseline radius (1,226 px) but one can at `keep_hit_radius` 55 or less with the baseline lift (1,308 px at r 48 needs 0.305 s); no Green Vale level is affected. No formula here divides by a data value except F1's `speed_min × (pawns_per_rope_max − 1)`, which Rope Links' own range (`pawns_per_rope_max ≥ 10`) and Troop Marching's (`speed ≥ 1`) keep above zero. No feedback loop: this system reads data and judges it.

## Edge Cases

- **If a level fails any invariant in a development build**: the build stops at load with one error naming the level id, the rule (L1, I2, R3, M2, M3, B1–B4, B7, B8; B5 and B6 as warnings) and the values (for I2 and R3 the two keep ids and the distance). Several failures are all reported before stopping, so an author fixes a level in one pass.
- **If a level fails in a shipped build**: it is Rejected, not clamped. If it fails at campaign load, it is dropped from the campaign and logged: it has no node and `next()` skips it to the next playable level (rule 7), so one bad level cannot block the rest of its region (decided 2026-11-22). If it fails when its match is built (an unreadable file), Screen Flow returns to the World Map with its load-failure message and nothing is recorded (its rule 11). Clamping a layout would silently ship a different level from the one tested. *(Touch & Mouse Input's touch radius is not a clamp of level data: it changes only `keep_touch_radius`, never `keep_hit_radius`, which every check here uses; see the runtime-raise edge case below. Global tuning constants are clamped at app start instead, rule 8.)*
- **If a record has a field the loader does not know**: ignored and logged once (a newer authoring tool, or a UAT-2 field like `stars` read by a UAT-1 build). A missing required field is a parse failure.
- **If two levels or two regions share an id, a level takes a region's id, two levels in a region or two regions share an `order`, or a level names a region that does not exist** (B3): the campaign fails to load at app start in development; a shipped build keeps the first and drops the second (first means the lower file path in sorted order, across level and region files alike; file enumeration order is never relied on; a dropped region takes every level naming it with it), drops the orphan level, logs each, and continues, so one bad file cannot take down the campaign. Every dropped level is skipped by `next()` (rule 7), and an order gap a drop leaves is skipped too (the gap case below).
- **If a level has no rival keep**: legal (L1 needs only one non-player keep). Rival AI is Waiting all match (its edge case); the level is a race against neutrals. The `rival` block is still required and B4 still applies.
- **If a level has no neutral keep**: legal; a pure duel. The rival's F3 then scores only own keeps and player keeps.
- **If the player keep starts at 0 troops** (B1 allows it): a development warning, because the first rival pawn captures it; legal for a tutorial that wants to teach defence in the first seconds.
- **If a keep's `troops` exceeds `troop_cap`** (B1): rejected, not clamped: a 100-troop guardian is a Keep Levels / Guardian Castles question, not a typo to forgive.
- **If `wait_for_first_rope` is true on a level with no player keep**: L1 already rejects it; the flag is never reached.
- **If an id is removed in a content update**: Save & Progress keeps the orphaned result untouched and ignored (its rule 10); the registered id set simply no longer contains it. Never reuse the id for a different level.
- **If a level order has a gap** (orders 1, 2, 4), authored or left by a dropped level: a development build reports B3 and stops. A shipped build keeps every level and logs the gap; `next()` follows the orders that are present (rule 7), so it goes from order 2 to order 4 (decided 2026-11-22). A gap in region order is handled the same way: campaign order skips the missing number and no region is dropped.
- **If nothing playable survives campaign load** (for example `gv` and `r2` both fail B7 in UAT-1, which drops every level; if only `gv` fails, region 2's two levels survive and gv-04 becomes the first level of the campaign, rule 7): a development build stops; a shipped build loads no campaign, logs it, and Screen Flow shows its load-failure message instead of opening the World Map (its rule 11, the nothing-playable case; decided 2026-11-22), so the player never sees an empty map.
- **If the accessibility setting raises the touch radius at runtime**: nothing here changes. `keep_hit_radius`, which I2, B2, B6 and `longest_rope` use, stays the data value; Touch & Mouse Input lowers its own `keep_touch_radius` per level where the setting would overlap touch areas (its F1b). A level is never Rejected for it. B6's H2 check is not run again either: a raised touch circle that reaches the Pause square is Level HUD's edge case, where a press inside the square goes to Pause (decided 2026-11-29).
- **If a river polyline crosses a keep**: nothing happens; decor has no collision (rule 10). Authors keep rivers clear of keeps for readability, which is an art-pass check, not an invariant.
- **If no later region has levels** (UAT-1: r3–r5 are empty): `next(gv-05)` is none; the Win overlay offers World Map only (Screen Flow rule 10) and World Map shows region 2 conquered.

## Dependencies

| System | Nature | Direction | What this GDD needs or gives | GDD status |
|---|---|---|---|---|
| Keep Levels | Hard | in/out | In: F1 `rise_level`, `lv2_at`, `lv3_at` (F3). Out: starting `troops` per keep | Approved |
| Touch & Mouse Input | Hard (a rule) | in | Invariant I2, `keep_hit_radius` and `keep_hit_lift`; the 720 × 1,280 table | Approved |
| Rope Links | Hard (a rule) | in | Invariant R3, `send_interval`, `pawns_per_rope_max` | Approved |
| Troop Marching & Clashes | Soft | in | `speed_min` (`pawn_speed` at UAT-1) for R3; invariants M2 and M3, checked per level; keep id order matters to its arrival rule | Approved |
| Troop Generation | Soft (a bound) | in | `troop_cap` for B1 | Approved |
| Level State & Match Flow | Hard | out | The validated record; L1 | Approved |
| Rival AI | Hard | out | `rival.think`, `rival.aggro`, `rival.seed`; B4 ranges | Approved |
| Save & Progress | Hard | out | Known level and region ids, registered at app start | Approved |
| Screen Flow & Scene Manager | Soft | out | Load failure for its rule 11 | Approved |
| Level HUD | Soft | in | `hud_top_px`, `hud_bottom_px`, `pause_hit_px` and invariants H1 and H2, checked as B6 | Approved |
| Unit Roster & Stats (UAT-2) | Soft | in | `speed_min` of the races a level can launch, for R3 and M2 | Approved |
| **Depended on by** | | | | |
| World Map & Regions | Hard | out | Regions (with `fog_shape` and `banner_anchor`, empty ones included), levels, order, names, `next`; each level record's `node`; the B5 warnings, with the sizes of its UX spec (`design/ux/world-map.md`) | Approved |
| Level HUD, Menus & Screens | Soft | out | Level `name`, `order` (Level HUD also the region name) | Approved |
| Faction Collection & Unlocks (UAT-2) | Soft | out | The loaded regions, their `order` and which have levels (its C1) | Approved |
| Stars & Rewards (UAT-2) | Soft | out | The `stars` block, `{ time }` | Approved |
| Factions (UAT-2) | Soft | in/out | `rival_race` per region and level; the loaded race ids | Approved |
| Currencies & Economy (UAT-2) | Soft | out | Ids, region `order`, level counts | Approved |
| Tutorial & Onboarding (after UAT) | Soft | out | Tutorial levels as data | Not yet designed |
| Guardian Castles (Alpha) | Soft | out | A guardian block on a region's last level | Not yet designed |

**Bidirectional check** (re-checked 2026-11-29, lean /design-review; statuses above are the systems index's that day). Every system above that has a GDD names Campaign Level Data: Keep Levels, Touch & Mouse Input, Rope Links, Troop Marching & Clashes (its Dependencies, soft), Troop Generation (`troop_cap` for B1), Level State & Match Flow, Rival AI, Save & Progress, World Map & Regions, Level HUD (its B6 checks H1), Menus & Screens, Unit Roster & Stats (`speed_min`), Stars & Rewards, Factions, Currencies & Economy and Faction Collection & Unlocks. Screen Flow names the campaign-load case in its rule 11. `systems-index.md` row 10 lists this system's dependencies (edit 10 below).

## Visual/Audio Requirements

Optional for a Progression system; stated briefly. The record carries no art: keeps, ropes and pawns are drawn by their own systems in the owner's colour, and the table background and the river are the Level scene's (art bible §1: ownership reads before charm). Two requirements follow from the data: **a level must read in one glance on a phone in portrait** (Pillar 2), which caps keeps at about 11 per level (gv-05) until a bigger table is designed, and **a region needs a palette and a name** for the World Map, which World Map & Regions and the art bible's regions section decide. No asset spec follows from this GDD. `art-director` not consulted — Lean mode.

## Game Feel

Optional for a Progression system; one target. **A level should last 2–3 minutes and end decisively** (Pillar 2; concept AC for level 1: 5 of 5 first-time testers win within 3 minutes). The ramp in Content was tuned to that over two prototype rounds (`prototypes/tower-war/REPORT.md`); the Godot build re-measures it in UAT-1 with Level State's `time` per win. A level whose median first-win time across testers is over 4 minutes (240 s) or under 90 seconds, or that fails AC23's attempts test, is re-authored (AC23), not re-tuned through global knobs, so one level never bends the rules for the rest.

## UI Requirements

None of its own. It supplies the Level HUD with the level `name` and `order` ("Green Vale 3 · Crossroads" for gv-03 and "Forest 1 · Twin Hills" for gv-04: the region's name and the order within that region, Level HUD rule 9), the Win and Lose overlays with the same, and World Map & Regions with the region and level list. A development-only level inspector (list levels, show validation results, reload a file) is a tools item for Technical Setup, not a player UI. No UX flag: this system contributes text to screens other GDDs own.

## Cross-References

| This GDD relies on | In | What it relies on |
|---|---|---|
| Level State & Match Flow | Core Rule 1, L1, Open Question 2 | The record fields it builds from; the one-player-one-other invariant; which levels wait |
| Rival AI | Core Rules 2, 3; F1, F4 ranges; Open Question 2 | `think`, `aggro`, `seed` and their bounds (B4); fixed seed per level |
| Keep Levels | Rule 8, F1 | Starting level from starting troops |
| Touch & Mouse Input | F1, F1b, F5, I2, its I2 edge case | Spacing bound, `keep_hit_radius` and `keep_hit_lift`; a breach is Rejected and nothing is clamped; F1b changes only `keep_touch_radius` |
| Rope Links | F5, R3, AC27 | Longest-rope bound |
| Troop Marching & Clashes | Rule 11, F8 (`speed_min`), M2, M3, AC-M40, AC-M41 | Keep id order; the slowest unit; the two invariants checked here |
| Save & Progress | Rule 10, Dependencies | Known-id registration |
| Screen Flow & Scene Manager | Rule 11 | Load failure handling |
| game-concept.md | § World map, § Decisions (UAT-1 / UAT-2) | Regions open in sequence; UAT-1 ships two regions with levels (decided 2026-12-02) |
| prototypes/tower-war/config.js | MAPS | The five layouts and their rival numbers |
| Unit Roster & Stats | Rule 11, U2 | `speed_min` from UAT-2 and its 55 px/s floor |
| Level HUD | H1, H2, rule 11, F3, `hud_top_px`, `hud_bottom_px`, `pause_hit_px`; its edge case on a touch circle over the Pause corner | The bands and the Pause square B6 checks; the plaque digit size of AC20 |
| design/ux/world-map.md | § Layout Zones, § Component Inventory, § Localization | B5c–B5e: 104 px spacing, the two no-node corners, the fixed name-tag box; the `world_map` UI data file and its keys |

**Edits other documents need as a result of this GDD** (1–5 applied 2026-11-22; 6–12 added 2026-11-29: 8, 9, 10 and 12 applied that day, 6, 7 and 11 are their owners' to apply; 13–16 added 2026-11-29 after the lean re-review: 15 and 16 applied that day, 13 and 14 are their owners' to apply):
1. `level-state-match-flow.md`: close Open Question 2 (only `gv-01` waits).
2. `rival-ai.md`: close Open Question 2 (seed fixed per level).
3. `touch-mouse-input.md`: its Cross-References line 263 asked this GDD to list I2; satisfied (F2). Add that the loader rejects, so its per-level touch-radius reduction (F1b) runs only when the accessibility setting raises the radius.
4. `systems-index.md`: row 10 → Designed with the GDD link; add Save & Progress and Troop Marching & Clashes (soft) to Depends On; progress tracker.
5. `design/registry/entities.yaml`: register `longest_rope` and `min_spacing` (formulas); add this GDD to `referenced_by` of `keep_hit_radius`, `send_interval`, `pawns_per_rope_max`, `lv2_at`, `lv3_at`, `troop_cap`, `pawn_speed`.
6. `touch-mouse-input.md` (its I2 edge case), `rope-links.md` (its R3 edge case) and `level-state-match-flow.md` (its L1 paragraph): a shipped build drops a breaching level at campaign load, with no node (rule 8); Screen Flow's load-failure box is only for a level that fails when its match is built and for the nothing-playable case.
7. `rival-ai.md` (F3 `dist` row, AC13, AC24): 1,258 px is the safe upper bound, not the longest legal rope (1,226 px at baseline, F1). **Applied 2026-12-02.**
8. `world-map-regions.md` (its edge case on a node in another region's area, its edit 1): B5 no longer checks the region area (B5b, an art-pass check); it warns on map bounds, spacing, the two corners and name-tag overlap.
9. `design/registry/entities.yaml`: `min_spacing` ceiling 1,226; add `rope-links.md` and `troop-marching-clashes.md` to `referenced_by` of `keeps_max`.
10. `systems-index.md` row 10: add Troop Generation (soft: `troop_cap`), Level HUD (soft: band sizes for B6) and Unit Roster & Stats (soft, UAT-2: `speed_min`).
11. `troop-generation.md`: its start-troops range is 1–60 while B1 allows 0 (a warning); its Dependencies row calls this link Hard, this GDD Soft.
12. `design/ux/world-map.md`: the name-tag and held-star rows state the fixed 68 px offset and the reserved star row; its Open Question 6 closes.
13. `level-hud.md`: H2 is checked by the loader at `keep_hit_radius`, not `keep_touch_radius`, and a press inside the Pause square goes to Pause when a raised touch circle reaches it (an edge case Level HUD owns; decided 2026-11-29); its Interactions and Dependencies rows for this GDD name H2 and `pause_hit_px` beside H1.
14. `world-map-regions.md`: rule 14 names the `world_map` UI data file and lists the node, name-tag and no-node-corner keys B5 reads; its own edit 1 still describes B5 as the region-area check (see edit 8).
15. `design/registry/entities.yaml`: register the eleven `world_map` keys B5 reads (source `design/ux/world-map.md`); add this GDD to `referenced_by` of `pause_hit_px`.
16. `design/ux/world-map.md`: its Component Inventory closing paragraph names the `world_map` keys.
17. The Green Vale split (2026-12-02; rule 12): `world-map-regions.md` (rule 13, its criteria's baseline, AC10, AC15, AC16, AC22, AC24), `design/ux/world-map.md` (wireframe, variants, criteria), `currencies-economy.md` (F3, F4, E4, E5, the pace check, AC11, AC13, AC14, AC25, AC26), `stars-rewards.md` (UAT totals, AC27), `faction-collection-unlocks.md` (F2), `menus-screens.md` (F2 example, AC3, AC4, AC13), `level-hud.md` (AC15), `factions.md` (region 2's rival), `design/registry/entities.yaml`.

## Acceptance Criteria

Baseline data: `keep_hit_radius` 78, `send_interval` 0.6, `pawn_speed` 110 (= `speed_min` at UAT-1), `pawns_per_rope_max` 40, `troop_cap` 60, `lv2_at` 15, `lv3_at` 35. Tags: **[Logic]** automated test in `tests/unit/` against an in-memory record; **[Integration: X]** in `tests/integration/`; **[Content]** a check run over the shipped data files in CI; **[Visual]** retained screenshot in `production/qa/evidence/`; **[Playtest]** a retained play record in `production/qa/evidence/`. `qa-lead` lens applied: every rule, formula and bound has a criterion; boundaries are AC4, AC6, AC8, AC9, AC9b, AC9c, AC9d, AC11, AC11b, AC13.

- **AC1 [Content] (rule 12, Content)**: GIVEN the shipped files, THEN there are exactly 5 levels with ids gv-01 … gv-05: gv-01, gv-02 and gv-03 name region `gv` with orders 1, 2 and 3, and gv-04 and gv-05 name region `r2` with orders 1 and 2; their keep counts are 7, 8, 9, 10, 11; there are five region records, `gv`, `r2`, `r3`, `r4` and `r5` with orders 1–5, and no level names `r3`, `r4` or `r5`; every level passes L1, I2, R3, B1–B4 and B8, and every region record passes B7; campaign load raises no B5 warning, and its only B6 warnings are the top-band ones on gv-03, gv-04 and gv-05.
- **AC2 [Content] (rule 4, F3)**: GIVEN the shipped files, THEN the player keep of every level has 10 troops; the keeps with `start_level` 2 are exactly gv-02's rival keep (15) and its two 16-troop neutrals, gv-03's 25, gv-04's two rival keeps (16) and its 20, and gv-05's three rival keeps (18) and its 16, 16 and 24; no keep has `start_level` 3.
- **AC3 [Content] (rules 5, 6)**: GIVEN the shipped files, THEN `wait_for_first_rope` is true on gv-01 only, and every level's `rival.seed` is an integer that does not change between two loads.
- **AC4 [Logic] (F2, I2 boundary)**: GIVEN a record with two keeps 156 px apart, THEN it validates; GIVEN 155 px, THEN it is Rejected naming I2, the two keep ids and 155.
- **AC5 [Logic] (F1, R3)**: GIVEN a record whose longest pair is 1,226 px (opposite corners of the B2 box at baseline, (78, 113) and (642, 1,202)) and `send_interval` 0.3, THEN it validates at `speed_min` 110 (needs 0.286); GIVEN `speed_min` 100, THEN Rejected naming R3, M2 and 0.314 (these two cases are Rope Links AC27); GIVEN `send_interval` 0.6, THEN it validates. Both corner keeps also breach B6, so each case raises B6 warnings for both bands; they do not reject.
- **AC6 [Logic] (F1 boundary, `speed_min`)**: GIVEN the same 1,226 px record, `send_interval` 0.6 and `speed_min` 50, THEN Rejected naming R3, M2 and 0.629 (Troop Marching AC-M40: 42 pawns against 40); GIVEN `speed_min` 55, THEN it validates (needs 0.572).
- **AC7 [Logic] (L1)**: GIVEN a record with no player keep, THEN Rejected naming L1; GIVEN one where every keep is the player's, THEN Rejected naming L1; GIVEN one player keep and one neutral, THEN it validates.
- **AC8 [Logic] (B1 boundary)**: GIVEN a keep with 60 troops, THEN it validates; GIVEN 61, THEN Rejected naming B1; GIVEN a player keep with 0, THEN it validates with one warning.
- **AC9 [Logic] (B2)**: GIVEN a keep at x 77, THEN Rejected naming B2; GIVEN x 78 and y 1,202, THEN it validates (with a B6 bottom-strip warning); GIVEN y 1,203, THEN Rejected naming B2; GIVEN y 112, THEN Rejected naming B2; GIVEN y 113, THEN it validates (with a B6 top-band warning).
- **AC9b [Logic] (B6)**: GIVEN gv-05 (min y 190, max y 1,110), THEN it validates with one B6 warning naming the top band, and a shipped build draws a 77 px top band on that level; GIVEN a level with min y 213 and max y 1,142, THEN no B6 warning; GIVEN a keep at y 1,143, THEN a B6 warning naming the bottom strip, which a shipped build shrinks to 59 px.
- **AC9c [Logic] (B5)**: GIVEN two nodes 104 px apart, THEN no B5c warning; GIVEN 103 px, THEN one B5c warning naming both level ids and 103. GIVEN a node at (552, 168), THEN a B5d warning naming the Settings corner; GIVEN (551, 168) or (552, 169), THEN none. GIVEN a node at (512, 1,072), THEN a B5d warning naming the Collection corner; GIVEN (511, 1,072) or (512, 1,071), THEN none. GIVEN nodes at (200, 400) and (379, 400), THEN one B5e warning naming both ids; GIVEN (200, 400) and (380, 400), THEN none; GIVEN (200, 400) and (300, 459), THEN one B5e warning; GIVEN (200, 400) and (300, 460), THEN none. GIVEN a node at (730, 400), THEN a B5a warning. GIVEN `node_min_spacing` changed to 120 in the data file, THEN two nodes 110 px apart warn with no code change. In every case the level loads and has a node in both builds, and a build request for it raises no B5 warning (B5 runs at campaign load only).
- **AC9d [Logic] (B6, H2)**: GIVEN the five Green Vale levels at baseline, THEN none raises an H2 warning (the smallest clearance is 4.9 px, gv-04's keep at (570, 200)); GIVEN a keep at (640, 150), THEN an H2 warning naming the keep id and the Pause rectangle; GIVEN a keep at (538, 131), whose touch circle only touches the rectangle (78 px from it), THEN no H2 warning; GIVEN (539, 131), THEN one. GIVEN the accessibility setting raised with the data file unchanged, THEN the H2 result is the same (the check uses `keep_hit_radius`). In every case the level loads in both builds, and a shipped build draws the Pause square at 96 px (Level HUD AC25). All three test keeps also raise the H1 top-band warning (their y is below 213).
- **AC10 [Logic] (B3)**: GIVEN keep ids 0, 1, 3, THEN Rejected naming B3; GIVEN two levels with id gv-02, THEN the campaign load reports B3 and, in a shipped build, keeps the one with the lower file path and drops the other; GIVEN gv levels with orders 1, 2, 4, THEN B3 is reported and a shipped build keeps all three, logs the gap, and `next()` of order 2 is order 4; GIVEN a level with id r2, THEN B3 is reported (one namespace) and a shipped build keeps the file with the lower path and drops the other, a dropped region taking every level that names it; GIVEN two gv levels with `order` 2, THEN B3 is reported and a shipped build keeps the one with the lower file path, drops the other and logs it; GIVEN two regions with `order` 2, THEN B3 is reported and a shipped build keeps the one with the lower file path; GIVEN region orders 1, 2, 4, THEN a shipped build keeps all three regions and campaign order runs 1, 2, 4.
- **AC11 [Logic] (B4)**: GIVEN `rival.think` 0.4 or `rival.aggro` 1.1, THEN Rejected naming B4; GIVEN 0.5 and 1.0, THEN it validates.
- **AC11b [Logic] (B8)**: GIVEN a level with 15 keeps, THEN it validates; GIVEN 16, THEN Rejected naming B8 and 16.
- **AC12 [Logic] (rule 8, several failures)**: GIVEN a record breaching I2 and B1 at once, THEN the development error lists both before stopping.
- **AC13 [Logic] (F4 boundary)**: GIVEN the shipped files, THEN `next(gv-02)` is gv-03, `next(gv-03)` is gv-04 (region 2's lowest-order loaded level), `next(gv-04)` is gv-05 and `next(gv-05)` is none, and the campaign loads with five region records (no level names r3–r5); GIVEN a fixture where r3 has a level, THEN `next(gv-05)` is that level; GIVEN a fixture where gv-04 is dropped, THEN `next(gv-03)` is gv-05.
- **AC14 [Logic] (rule 2, parsing)**: GIVEN a record with an extra field `weather`, THEN it validates and one log line names the ignored field; GIVEN a record missing `keeps`, THEN it is a parse failure, not a validation failure.
- **AC14b [Logic] (rules 1, 2: `rival_race`; added 2026-11-25)**: GIVEN a region with `rival_race` `beast` and a level that sets none, THEN the level's rival race is `beast`; GIVEN the level sets `human`, THEN it is `human`; GIVEN neither sets one, THEN it is `human`; GIVEN `rival_race` `orc` (no such race), THEN a development build reports a level-data error naming the region or level and `orc`, and a shipped build plays `human` and logs it.
- **AC14c [Logic] (F3 with races; added 2026-11-25)**: GIVEN a rival keep with 13 troops, THEN it starts at level 1 under a `human` rival and at level 2 under a `beast` rival; GIVEN a neutral keep with 13 troops in the same level, THEN it starts at level 1.
- **AC14d [Logic] (rule 2: `stars`; added 2026-11-25)**: GIVEN `stars: { time: 45.0 }`, THEN the level loads with a star time of 45.0; GIVEN `time` 0, −1 or 45.05, THEN the level loads with no time goal and one log line names the block; GIVEN no `stars` block, THEN the level loads with no time goal and nothing is logged.
- **AC14e [Logic] (rule 2, types)**: GIVEN a keep with `x` 130.5, or `order` "2" as a string, THEN it is a parse failure and the level is Rejected; GIVEN a record without `decor`, THEN it validates.
- **AC14f [Logic] (B7)**: GIVEN a region record missing `fog_shape`, or with `banner_anchor` (800, 100), THEN a development build stops naming the region and the field, and a shipped build drops the region and every level naming it with one log line each.
- **AC14g [Logic] (B7, nothing playable)**: GIVEN a shipped build of a fixture campaign whose only region with levels, `gv`, fails B7, THEN no campaign loads, one log line names `gv`, and opening the World Map shows Screen Flow's load-failure message instead.
- **AC15 [Integration: Level State & Match Flow, World Map & Regions] (rules 7, 8)**: GIVEN a shipped build whose gv-03 file breaches I2, THEN at campaign load gv-03 is dropped with one log line, World Map draws no gv-03 node, `next(gv-02)` is gv-04, and `gv` is Conquered when gv-01 and gv-02 are beaten (a dropped gv-01 is World Map & Regions AC23: gv-02 becomes the first level); GIVEN a level whose file cannot be read when its match is built, THEN no match is built, Screen Flow shows its load-failure message over the World Map and Save & Progress records nothing.
- **AC16 [Integration: Save & Progress] (rule 9)**: GIVEN app start with the shipped files, THEN Save & Progress's known-id set is {gv, r2, r3, r4, r5, gv-01 … gv-05}, and a progress file naming gv-07 loads with that entry kept and ignored (Save AC13); GIVEN a shipped build that drops gv-03 at campaign load, THEN the set lacks gv-03 and a stored gv-03 result is kept and ignored.
- **AC17 [Integration: Rival AI, Keep Levels] (rules 2, 4)**: GIVEN gv-05 is built, THEN Rival AI reads `think` 1.4 and `aggro` 1.0, and keeps 1, 2 and 3 (the rival's, 18 troops) and 7, 8 and 9 (neutrals 16, 16, 24) start at level 2 with the rest at level 1, so at step 0 the rival has 6 free rope slots and the player 1.
- **AC18 [Integration: Level State] (rule 5)**: GIVEN gv-01 is built, THEN Level State is Armed; GIVEN gv-02, THEN it is Running at once.
- **AC19 [Integration: level files] (rule 11, hot reload, development only)**: GIVEN a development build with gv-02 loaded, WHEN its file's `rival.think` changes on disk and the level is restarted, THEN the new value is in effect with no rebuild.
- **AC20 [Visual] (Content, Pillar 2)**: retained screenshots of all five shipped levels (gv-01 … gv-05) at match start on the minimum phone in portrait, each showing every keep with its plaque digits at the Level HUD F3 size (a 12 logical px digit width at baseline, `plaque_font_px` 24) and no keep sprite or plaque drawn over another keep's sprite or plaque.
- **AC21 [Playtest] (rule 13)**: GIVEN the shipped levels, THEN `production/qa/evidence/` holds, for each level id, one play record of a win naming the level id, the build, the player's race (`human`), the level of every unit card (all 1), the match time, the attempt number, the player's launches per unit tier and the result (win). From UAT-2 a second record per level is held, made on the UAT-2 build (widened 2026-12-02: the rival's level 2 keeps send riders from step 0 there, and Stars & Rewards takes its first `star_time` from these records).
- **AC22 [Content] (F5)**: GIVEN the shipped files and the shipped tuning (`align_tolerance` 5, `keep_hit_radius` 78), THEN `rival_reach` is empty on gv-01, gv-02, gv-04 and gv-05 and is keeps 1 and 2 on gv-03. GIVEN a fixture copy of gv-05 with `align_tolerance` 4.9, THEN its `rival_reach` is keeps 2 and 3 and the check fails naming gv-05, the two keeps and both values.
- **AC23 [Playtest] (rule 12, Game Feel: the ramp after gv-01; closes Open Question 7)**: GIVEN the UAT-1 playtest with at least 5 testers per level, each new to that level, the `human` race and Level State's `time` per win, THEN for gv-02 and gv-03 at least 4 of 5 testers win within 3 attempts, for gv-04 and gv-05 at least 4 of 5 win within 5 attempts, and each level's median first-win time is between 90 s and 240 s. A level that fails is re-authored in its own data (`think`, `aggro`, starting troops) and measured again; no global knob moves for it (Game Feel). GIVEN the UAT-2 playtest, THEN the same holds on the UAT-2 build with every unit card at the level the tester chose, and the median time from first launch to the first win of gv-03 (the first conquest, which pays for the beast) is at most 20 minutes. Attempts and times are recorded per tester and level in `production/qa/evidence/`.

**Coverage check.** Rules 1–13 each have a criterion (rule 7 is AC13 and AC15, and its dropped first level is World Map & Regions AC23; rule 13 is AC21; rule 10 has none because decor has no behaviour to test; its absence of effect is implied by every gameplay test running with rivers present); F1–F4 and L1, B1–B4 each have a typical and a boundary case; `rival_race` is AC14b, F3 by race AC14c and the `stars` block AC14d; the rule 2 types are AC14e, B7 is AC14f and the nothing-playable case AC14g; B5 is AC9c, B6 is AC9b (H1) and AC9d (H2; also Level HUD AC25) and B8 AC11b; M2 is checked with R3 (AC5, AC6; Troop Marching AC-M40) and M3 is Troop Marching AC-M41; F5 is AC22; the ramp of rule 12 is AC23; cross-system: AC15–AC18.

## Open Questions

| # | Question | Owner | Resolve by |
|---|----------|-------|------------|
| 1 | Level and region names are prototype placeholders ("First Field", "The Ford"; region 2 is "Forest" since 2026-12-02); the Green Vale and region 2 each need a writer's pass and a region palette | writer, art-director | Before UAT-1 build |
| 2 | Closed (2026-11-22): `node {x, y}` per level and `fog_shape`, `banner_anchor` per region, defined by World Map & Regions rule 1 and carried here (rules 1, 2; bound B5) | — | — |
| 3 | The data file format (JSON, Godot `.tres`, or a custom resource) and the editor tooling for authoring layouts | technical-director | Technical Setup (ADR) |
| 4 | Whether later regions reuse the 720 × 1,280 table or some levels get a scrolling table; this GDD assumes one fixed table (region 2 does: it holds two prototype maps, 2026-12-02) | game-designer, technical-director | Before region 3 |
| 5 | ~~Per-level star time thresholds (the reserved `stars` block)~~ Answered 2026-11-25 (Stars & Rewards): one star time per level, `stars.time` (rule 2) | Stars & Rewards | Closed |
| 6 | Whether the five Green Vale levels need re-tuning after the Godot build changes feel (Game Feel: 2–3 minutes per level) | game-designer | After UAT-1 |
| 7 | Closed (2026-12-02, user; cross-GDD review W1): AC23 is the criterion (4 of 5 testers within 3 attempts on gv-02 and gv-03, within 5 on gv-04 and gv-05; median first-win time 90–240 s). Pillar 2's 2–3 minutes is the target a level is authored to; 90 s to 4 min is the band outside which it is re-authored | — | — |
| 8 | Closed (2026-11-29): B5 adopts the World Map UX spec's 104 px node spacing, its two no-node corners and a fixed name-tag box (B5c–B5e, AC9c). The region-area check left the loader for the art pass (B5b) | — | — |
