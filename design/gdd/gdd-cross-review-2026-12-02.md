# Cross-GDD Review Report

Date: 2026-12-02
GDDs Reviewed: 20 of 20 present (coverage is uneven, see "Coverage limits" below)
Not read: none unreadable or empty. Read by grep only in every phase: `troop-marching-clashes.md`. Read in part only: `touch-mouse-input.md`, `keep-levels.md`, `rope-links.md`, `troop-generation.md`, `rival-ai.md`, `unit-roster-stats.md`, `factions.md`.
Focus: full (consistency, design theory, 9 scenarios). The consistency pass was partial by depth, not by phase.
Systems Covered: Troop Generation, Keep Levels, Rope Links, Troop Marching & Clashes, Level State & Match Flow, Rival AI, Campaign Level Data, Touch & Mouse Input, Screen Flow & Scene Manager, Save & Progress, World Map & Regions, Level HUD, Menus & Screens, Currencies & Economy, Stars & Rewards, Unit Roster & Stats, Factions, Unit Cards & Upgrades, Faction Collection & Unlocks, Collection & Upgrade Screens
Pillars: 1. One verb, standing choices · 2. A tug-of-war you read at a glance · 3. Paint the map, grow the army. Anti-pillars: none defined. Player Fantasy: absent (advisory at `standard`).
Workflow tier: standard. Reviewers: three `game-designer` agents, one per phase.
Previous report: `design/gdd/gdd-cross-review-2026-11-26.md` (FAIL, 6 blocking).

## Verdict lines

- **Review as run (findings): FAIL.** 2 blocking items: the pause-dim baseline in Menus & Screens' acceptance criteria (consistency), and the beast unlock arriving only when no unbeaten level is left (design). 0 blocking in the scenarios.
- **State after the fixes: CONCERNS, pending verification.** Both blocking items were fixed or resolved by user decision on 2026-12-02. Open warnings remain (listed under "Open list"). This line is not confirmed until the orchestrator appends the verification results below.

How to read this report: the three phases reviewed the files as they stood before the two changesets. Every `file:line` below is a pre-fix line number and may have shifted. The Status column says what happened afterwards.

### Coverage limits (a clean result does not cover these)

All three phases ran and each returned a report, so no phase is NOT ASSESSED. Depth was uneven:

| Area | Phase 2 (consistency) | Phase 3 (design) | Phase 4 (scenarios) |
|---|---|---|---|
| Reward chain and UI GDDs (Stars, Save, World Map, Menus, Screen Flow, Level HUD) | Read by section | Grep or cited only (Save, Screen Flow not opened) | Read by section |
| Match layer (Troop Generation, Keep Levels, Rope Links, Troop Marching, Level State, Rival AI, Touch Input) | Grep only | Overview and rules of four; Troop Marching, Level State, Touch not opened | Level State read; Touch and Rope Links partial; the rest not read |
| Army layer (Currencies, Unit Roster, Factions, Unit Cards, Faction Collection) | Grep only | Read by section | Read by section or in part |
| Registry `entities.yaml` | 20 named entries | Names, values, ranges by grep | Not consulted |

Not assessed in this run, by name:
- Formulas, Edge Cases and Acceptance Criteria of the seven match-layer GDDs, beyond grep hits.
- Formula arithmetic (2e) was not recomputed. The 2026-11-26 pass recomputed it and no formula value was found changed by grep.
- Pairwise acceptance-criteria fixtures (2f), beyond grep hits.
- The per-step order inside Troop Marching (scenario 1, step 6).
- Settings' layout (no GDD yet).
- Anything that needs a step simulation: first-win times, whether gv-05 is fair, launches per tier. Phase 3's timings are hand arithmetic.
- Phase 2's "not re-checked" list: the `slots` refusal-text owner; Keep Levels OQ4; registration of `tier_band`, `unlock_shortfall`, `collection_reach`; the `referenced_by` lists of `race_unlock_cost`, `region_diamonds`, `balance`; Rival AI's row for Unit Cards; `level-state-match-flow.md:25` "ties and cuts" queued before step 0.

---

## Findings table

IDs carry a phase prefix: P2 consistency, P3 design, P4 scenarios. Status values: **resolved** (fixed in the files), **decided** (user decision made, applied by changeset), **open**. "Changeset" means the 140-edit `changesets/cross-review-fixes.md` unless the split is named; every changeset status is pending verification.

### Blocking

| ID | Severity | Finding | Where | Status |
|---|---|---|---|---|
| P2-B1 | BLOCKING | Pause dim baseline in Menus & Screens' AC is 55%, outside the knob's 35–47% range and below 4.5:1 for the HUD band text | `menus-screens.md:282` against `:148`, `:26`; `design/art/art-bible.md:191`; `design/accessibility-requirements.md:84`; `level-hud.md:36` | **resolved**: now "45 / 45 / 60% (pause / win / lose)" |
| P3-B1 | BLOCKING | The beast is affordable only at the Green Vale conquest, when no unbeaten level is left; the UAT-2 build cannot answer "does a new race pull the player on?" (Pillar 3; prior G2, raised) | `currencies-economy.md:194` (E5 at 50 ≤ 50), `:204`; Campaign Level Data rule 12 | **decided**: the Green Vale is split (decision D-A below), 109-edit split changeset |

### Consistency warnings (Phase 2)

| ID | Finding | Where | Status |
|---|---|---|---|
| P2-W1 | `keep_captured` written with two arguments; the owner defines three | `keep-levels.md:191` against `troop-marching-clashes.md:60` | resolved (changeset) |
| P2-W2 | Rival AI calls 1,258 px the longest legal rope; it is 1,226 px. AC13 and AC24 fixtures cannot exist in a valid level | `rival-ai.md:123`, `:141`, `:282`, `:296` against `campaign-level-data.md:116` | wording resolved (changeset: 1,258 relabelled as the safe upper bound). **open**: restating F3's range and the AC13 / AC24 fixtures at 1,226 px |
| P2-W3 | "level id 3"; ids are strings such as `gv-03` | `screen-flow-scene-manager.md:264` | resolved (changeset) |
| P2-W4 | `pawns()` field list lacks the veteran mark the HUD reads | `troop-marching-clashes.md:60` against `level-hud.md:62`, `:63`, `:184` | resolved (changeset) |
| P2-W5 | Leftover "level start panel" lines after the earlier fix | `factions.md:217`, `:288` | resolved (changeset) |
| P2-W6 | Level HUD lists rope age as an input; Rope Links gives it to Rival AI only, and no HUD rule uses it | `level-hud.md:61` against `rope-links.md:76`, `:267` | resolved (changeset) |
| P2-W7 | Input's per-step work is not placed in the per-step order | `touch-mouse-input.md:66`; `troop-marching-clashes.md` phase table | **open** (needs a choice) |
| P2-W8 | Registry lag: `last_updated` behind a 2026-12-02 entry; `arrival_flash_time` and `pause_dim` unregistered | `entities.yaml:57`, `:1377`; `troop-marching-clashes.md:262` | resolved (changeset) |
| P2-W9 | Stale status text: 3 header lines and 59 Dependencies-table cells in 13 GDDs | for example `currencies-economy.md:3`, `factions.md:3`, `menus-screens.md:180` | resolved for headers and cells (changeset). **open**: statuses in Dependencies prose in 8 GDDs (follow-up F3) |
| P2-W10 | `systems-index.md` Depends On gaps, header date, closed questions still listed | rows 1, 3, 5, 6, 7, 8, 17; `:5`; `:253–255` | resolved (changeset). **open**: the Dependency Map section `:133–182` (follow-up F3) |
| P2-W11 | The relay hand-over omits the veteran mark | `troop-marching-clashes.md:44` against `rope-links.md:45`, `:49` | resolved (changeset) |
| P2-W12 | AC26 says the first rope is "accepted on clock step 0"; it is accepted on a frame | `troop-generation.md:294` against `level-state-match-flow.md:25` | resolved (changeset) |
| P2-W13 | Two different farming mitigations | `stars-rewards.md:173` against `currencies-economy.md:252` | **open** (needs a choice) |
| P2-W14 | Registry drift: `card_power_gain`, `unit_power`, `min_font_px` `referenced_by` | `entities.yaml:795`, `:809`, `:1333–1335` | resolved (changeset) |
| P2-W15 | Relay, clash loss and `size` still marked "default, pending OQ" | `troop-marching-clashes.md:44`, `:48`, `:68` | resolved (changeset) |

Phase 2 info: I3 (`world-map-regions.md:50`, Celebrating row omits `message_pending()`) resolved by the changeset; I2 (`systems-index.md:126`, `:268` Alpha count) resolved by the changeset; I1, I4, I5 (`design/ux/interaction-patterns.md:1128`, `design/ux/world-map.md:248`, `design/accessibility-requirements.md:93`) open, see follow-up F4.

### Design warnings (Phase 3)

| ID | Prior | Finding | Where | Status |
|---|---|---|---|---|
| P3-W1 | new | gv-02 to gv-05 difficulty is proved by one win by anyone; the biggest step is gv-01 to gv-02 | Campaign Level Data AC21 (`:308`) | **open** (playtest) |
| P3-W2 | new | gv-05's rival reach to the player's home hangs on `align_tolerance` by 0.06° | Rope Links F6; gv-05 keep positions | **open** (playtest) |
| P3-W3 | new | Rival ties land together: "readable, not reactive" holds per keep, not per board (Pillar 2) | Rival AI rule 6, Game Feel | **open** (playtest) |
| P3-W4 | G1 | The shipped campaign pays about 14% of its gold sink | `currencies-economy.md:208` | **open** (playtest). After the split: 16.5%, by the split changeset's hand arithmetic |
| P3-W5 | G4 | UAT-2 units change the pace everything was calibrated on (Pillar 2) | `unit-roster-stats.md:128`; `unit-cards-upgrades.md:18` | **open** (playtest) |
| P3-W6 | G3 | Card buy order has a computable best answer (summon first) | `unit-cards-upgrades.md:157`; `currencies-economy.md:214` | **open** (playtest) |
| P3-W7 | G6 | Replay farming targets the easiest level, gv-01 | `currencies-economy.md:98`, `:252` | **open** (playtest). Eased by the split: region 2 replays pay 15 against 10 |
| P3-W8 | G8 | Table-reading load of the army layer is unpriced (Pillar 2) | Level HUD AC19 | **open** (playtest) |
| P3-W9 | G9 | "Every rope is a trade" is stated and false (Pillar 1) | `keep-levels.md:27–28` | **open** |

Phase 3 info, all open and none blocking: I1 human against beast not strictly ordered (prior G10); I2 no anti-pillars; I3 no Player Fantasy sections; I4 replay gold is a number only; I5 cut, feeding and retarget are not taught in UAT-1; I6 the stall breaker opens at 180 s, the top of Pillar 2's band.

### Scenario findings (Phase 4)

Scenarios walked: 9
1. Fresh install to the first win · 2. gv-05 win with a failed flush and a pending conquest · 3. Pause, Restart, Yes · 4. A migrated UAT-1 save in UAT-2 · 5. Unlock a race with exactly enough diamonds and a failed write · 6. App to background mid-drag and during the conquest sequence · 7. Delete progress and `profile_reset` · 8. Failed flush, then a successful background retry · 9. A message box over a live Level

Blockers: none in the scenarios walked. Scope limit: the in-match steps of scenario 1 and Settings' layout were not assessed.

| ID | Severity | Finding | Where | Status |
|---|---|---|---|---|
| P4-W1 | WARNING | A queued "could not be saved" message still shows after a later write succeeded (scenario 8) | `save-progress.md:52`, `:80`; `screen-flow-scene-manager.md:41–46` | **decided** (D-B), changeset |
| P4-W2 | WARNING | Nothing sets best stars after the `stars` migration step; the order of validation and migration is unstated (scenario 4) | `stars-rewards.md:48`, `:263`; `save-progress.md:46`, `:48`, `:58`, `:224`; `world-map-regions.md:39` | **decided** (D-C), changeset |
| P4-W3 | WARNING | No rule for the conquest sequence when the app goes to the background (scenario 6) | `world-map-regions.md:147`; `collection-upgrade-screens.md:212` | **decided** (D-D), changeset |
| P4-W4 | INFO (downgraded) | Level State's match build does not name Unit Cards | `level-state-match-flow.md:24`; `unit-cards-upgrades.md:60–70` | open (F4) |
| P4-I1 | INFO | Two writes on the conquest record frame | `world-map-regions.md:33`, `:36` | **open** (needs a choice) |
| P4-I2 | INFO | Migration gold and diamonds arrive with no on-screen moment | scenario 4 | **open** (needs a choice) |
| P4-I3 | INFO | Schema numbers and step order for the four UAT-2 steps | `save-progress.md:266` | open, already tracked as Save OQ7 |
| P4-I4–I8 | INFO | Reveal due but not started on background; the Collection's unnamed waiting state; strip clear on Restart in the UX spec only; "where from" after a failed Restart; node tap as a message-box source | `collection-upgrade-screens.md:70–71`, `:212`; `design/ux/level-hud.md:56`; `screen-flow-scene-manager.md:86–87`; `level-hud.md:157` | open (F4) |

---

## User decisions, 2026-12-02

**D-A. Split the Green Vale (resolves P3-B1).** Applied as a 109-edit changeset: `C:\Users\APC\AppData\Local\Temp\claude\769facaef1a866d2\125691c5-57a6-4067-806b-324027298c75\scratchpad\changesets\green-vale-split.md`.

| Point | Decision |
|---|---|
| Regions | Region 1 Green Vale = gv-01, gv-02, gv-03. Region 2 "Forest" = gv-04, gv-05 |
| Ids | Kept: `r2`, `gv-04`, `gv-05`. The `gv-` prefix no longer matches the region |
| Diamonds | `region_diamonds` 50 + 50; one race costs 50. 50 are left unspent in the UAT build, deliberately |
| Gold | Region 2 star gold 150, win gold 15 (the by-order table stands) |
| Builds | The split ships in UAT-1, with region 2's fog clear |
| Old saves | Pre-split saves use the existing catch-up, no migration step (World Map AC27) |
| Rival | Region 2's rival race is human |
| B5b | Stays an art-pass check |

Effect, from the changeset's hand arithmetic (no simulation): the beast is affordable after gv-03 with 2 levels unbeaten; gold in once 1,550 → 1,860; diamonds in 50 → 100, out 50; E5 becomes 50 ≤ 100.

**D-B. Stale save message (P4-W1).** A queued "could not be saved" message is withdrawn after a later successful save. Two new events: Save & Progress' `save_recovered` and Screen Flow's `message_withdrawn`.

**D-C. Migration order (P4-W2).** Save's rule 10 checks run after the last migration step. The Stars & Rewards migration step sets best stars itself.

**D-D. Background during a sequence (P4-W3).** World Map sequences freeze in the background and resume on return. The Collection's reveal keeps "ends on return"; the two splash moments differ on purpose.

**D-E. Pause dim (P2-B1).** Menus & Screens' AC baseline reads 45 / 45 / 60%.

**Mechanical warnings.** Fixed in a 140-edit changeset: `C:\Users\APC\AppData\Local\Temp\claude\769facaef1a866d2\125691c5-57a6-4067-806b-324027298c75\scratchpad\changesets\cross-review-fixes.md`. Its "skipped, needs a choice" list stays open and is carried in the open list below.

---

## Before and after: 2026-11-26 against 2026-12-02

| Measure | 2026-11-26 | 2026-12-02 as run | 2026-12-02 after fixes (pending verification) |
|---|---|---|---|
| Verdict | FAIL | FAIL | CONCERNS |
| Consistency blocking | 6 (C1–C6) | 1 (P2-B1) | 0 |
| Consistency warnings | 12 groups | 15 (13 carried, 2 new) | 3 open (W7, W13, W2's fixtures), plus prose leftovers of W9 and W10 |
| Design blocking | 0 | 1 (P3-B1, prior G2 raised) | 0 |
| Design warnings | 10 (G1–G10) | 9 (6 carried, 3 new) | 9 open, for playtest |
| Scenarios walked | 6 | 9 | 9 |
| Scenario blockers | 1 (S1) | 0 | 0 |
| Scenario warnings | 3 | 3 (all new) | 0 open |
| Scenario info | 5 | 9 | 2 need a choice (I1, I2); the rest follow-ups |

Prior items, one by one:

| Prior item | State on 2026-12-02 |
|---|---|
| C1 `add_currency` owner | Resolved (`save-progress.md:44`; `currencies-economy.md:30`) |
| C2 Win overlay contract | Resolved (`menus-screens.md:27`, `:35`; `stars-rewards.md:46`) |
| C3 conquest diamonds hook | Resolved (`score_conquest`, `stars-rewards.md:45`; `world-map-regions.md:33`) |
| C4 Collection mark timing | Resolved (`world-map-regions.md:33`, `:76`; `collection-upgrade-screens.md:57`) |
| C5 save blocks | Resolved (`save-progress.md:41`, `:48`, `:49`) |
| C6 "first level" | Resolved (`world-map-regions.md:27`, `:98`) |
| S1 blocker (grant and mark order) | Resolved with C3 and C4; scenario 2 completes |
| S6/S2 gold spent on a non-led race | Not re-reported; scenario 5 reads a "not leading" line on the panel |
| S1 Win overlay unspecified | Resolved with C2 |
| S5 migrated time goal against the placeholder `star_time` | Not re-reported; the cause (G4) is open |
| G1 gold sink | Open (P3-W4) |
| G2 beast after the content ends | Raised to blocking (P3-B1), then decided: the split |
| G3 buy order | Open (P3-W6) |
| G4 UAT-2 pace | Open (P3-W5) |
| G5 winnable at card level 1 | Resolved (Campaign Level Data rule 13, AC21); residual gap is P3-W1 |
| G6 farming on gv-01 | Open (P3-W7), eased by the split |
| G7 star goals unreadable | Resolved by the user decision of 2026-11-29 (Pause shows elapsed time and `star_time`) |
| G8 table-reading load | Open (P3-W8) |
| G9 "every rope is a trade" | Open (P3-W9) |
| G10 human against beast | Open, info |
| Prior consistency warnings | 10 resolved before this run; the rest carried as P2-W1 to W15 above |

---

## Open list, with owners

### Needs a user choice (skipped by the fixes changeset)

| Item | The choice | Suggested owner to draft options |
|---|---|---|
| P2-W7 | Where Input's per-step work sits: a "phase −1", or inside phase 0 | game-designer, with lead-programmer for feasibility |
| P2-W13 | Which farming mitigation stays: `win_gold` to 0 on a fully starred level, or `replay_percent` down | economy-designer |
| P2-W2 | Whether to restate Rival AI's F3 range and the AC13 / AC24 fixtures at 1,226 px | systems-designer |
| P4-I1 | Report `set_map_position` before the conquest flush (one write) or after it (two) | game-designer, with lead-programmer |
| P4-I2 | Whether migration grants get an on-screen moment | ux-designer |

### Left open for playtest (design warnings)

| Item | Question for the playtest | Owner |
|---|---|---|
| G1 (P3-W4) | Is the gold sink acceptable at about 16.5% funded, or does `card_cost` scale to shipped content? | economy-designer |
| G3 (P3-W6) | Do players find summon-first, and does it flatten the card choice? | economy-designer |
| G4 (P3-W5) | Do `star_time`, the `think` / `aggro` ramp and the 2–3 minute match hold at UAT-2 pace? | systems-designer |
| G6 (P3-W7) | Do players farm gv-01, or does region 2's 15 gold pull them forward? | economy-designer |
| G8 (P3-W8) | Does the two-second glance test pass on a UAT-2 board? | ux-designer |
| G9 (P3-W9) | Text fix to `keep-levels.md:27–28`; confirm Pillar 1 holds on target choice | game-designer |
| P3-W1 | Attempts and first-win time per level for gv-02 to gv-05 | level-designer |
| P3-W2 | gv-05 at `align_tolerance` 5° and just under it; record which rival keeps can rope the player's start | level-designer |
| P3-W3 | "Could you say what the rival just did?" on gv-04 and gv-05; a cap on ties per pass if not | game-designer |

### Follow-ups created by the fixes

| ID | Item | Owner |
|---|---|---|
| F1 | Lean re-review of each Approved GDD the two changesets edited, and their `Last Updated` lines (left unset in the seven shared files) | game-designer through `/design-review` |
| F2 | Forest becomes UAT-1 art scope (ground palette, splash, map area); Info White contrast over the Forest floor is unmeasured; node placement is provisional until the map art | art-director; ux-designer |
| F3 | Stale statuses in Dependencies prose in 8 GDDs; `systems-index.md` Dependency Map `:133–182` | game-designer |
| F4 | Info items not drafted: P2-I1, I4, I5; P4-W4, I4–I8; `design/ux/interaction-patterns.md:1102` | ux-designer; game-designer |
| F5 | UX specs do not yet state decisions D-B and D-D (`design/ux/world-map.md`, `design/ux/menus.md`) | ux-designer |
| F6 | Wording sweep: places that say "Green Vale" for the five shipped levels (split changeset, section 15) | game-designer |
| F7 | Accepted and recorded, no action: 50 diamonds with no sink in the UAT build | none |
| F8 | Mobile Platform Integration, when written, lists the World Map's background and foreground hand-over | game-designer |
| F9 | Phase 2's "not re-checked" list and the match-layer depth gap (see Coverage limits) | next `/review-all-gdds` or `/consistency-check` |

---

## GDDs Flagged for Revision

| GDD | Reason | Type | Priority |
|-----|--------|------|----------|
| menus-screens.md | P2-B1 pause dim baseline | Consistency | Blocking, resolved |
| campaign-level-data.md, world-map-regions.md, currencies-economy.md, stars-rewards.md, faction-collection-unlocks.md | P3-B1, the split | Design Theory | Blocking, decided |
| save-progress.md, screen-flow-scene-manager.md, world-map-regions.md, stars-rewards.md | P4-W1, W2, W3 | Scenario | Warning, decided |
| touch-mouse-input.md, troop-marching-clashes.md | P2-W7 per-step order | Consistency | Warning, open |
| rival-ai.md | P2-W2 fixtures at 1,226 px | Consistency | Warning, open |
| stars-rewards.md, currencies-economy.md | P2-W13 farming mitigation; G1, G6 | Consistency / Design Theory | Warning, open |
| unit-cards-upgrades.md, unit-roster-stats.md | G3, G4 | Design Theory | Warning, open (playtest) |
| keep-levels.md | G9 text | Design Theory | Warning, open |
| level-hud.md | G8 glance test on a UAT-2 board | Design Theory | Warning, open (playtest) |

---

## Post-fix verification

Two focused verifications (Fable agents, session 53, 2026-12-02) read every changed passage against the rest of its GDD and the docs it names.

- **Fixes changeset (140 edits, 20 files):** 19 consistent; 1 blocking item, fixed: Save & Progress cited World Map "AC25" for the pre-split save, now AC27. The save_recovered → message_withdrawn → message_pending() chain has an owner, a listener and a criterion on both sides (Save AC34, Screen Flow AC30, World Map AC25); the migration order and the background freeze agree across the GDDs; no AC id collides. Status-cell edits were checked by the absence of the old strings.
- **Green Vale split (109 edits, 14 files):** 12 consistent; 2 blocking items, fixed: Faction Collection F2's `diamonds_available` (50 → 100 in the UAT build) and Stars & Rewards' AC fixture (region 2's 150 / 15 added, so AC27's 250 gold computes). Six optional wording fixes from the same report were applied. Checks (a)–(e) pass: no leftover five-level Green Vale, gv-05-as-last or r2-without-levels wording; UAT-2 totals re-derive (gold 1,860; diamonds 100, one 50-diamond race); ACs that tapped gv-04 as Locked now work with gv-04 under fog; Next level hidden on gv-03 everywhere.
- **Revisit triggers fired by the split, decided by the user 2026-12-02:** the Title keeps no "Continue at" line; the rival stays at unit card level 1 in both UAT regions (revisit with region 3).
- **Registry:** 134 entries, `registry.sh validate` clean.

**State after the fixes: CONCERNS.** No blocking item is known. Open: W7 (where Input's per-step work sits), W13 (which farming mitigation stays), W2 (the 1,226 px fixtures), phase-4 I1 and I2, and the design warnings left for playtest (G1, G3, G4, G6, G8, G9; phase-3 W1–W3). Troop Marching & Clashes was read by search only in every phase, so its match-layer formulas and criteria are not covered by this review.

## Phase 7 handoff

The verdict as run is FAIL, so by `7-handoff.md` neither `/create-architecture` nor `/gate-check` is offered on it. Once verification confirms the after-fix state (CONCERNS, both passes run), the options are:

- **Run `/create-architecture`** (recommended once verification is clean). `7-handoff.md` offers it on PASS or CONCERNS.
- **Run `/gate-check`** for the Pre-Production gate. `7-handoff.md` lists it for a PASS verdict only; on CONCERNS it is the user's call, and the gate will weigh the open list itself.
- Run `/design-review` on the edited Approved GDDs (follow-up F1) before either.
- Decide the five "needs a user choice" items; W7 (per-step order) is the one architecture will ask about first.
- Run `/design-system settings`: the next Not Started system in `systems-index.md` (row 14, Vertical Slice).
- Stop here.
