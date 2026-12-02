# Cross-GDD Review Report

Date: 2026-11-26
GDDs Reviewed: 20 of 20 present
Not read: none whole-file skipped. Section gaps: the army-layer pass did not open `rope-links.md` and only grepped `campaign-level-data.md`, `troop-generation.md`, `screen-flow-scene-manager.md`, `touch-mouse-input.md` and `rival-ai.md`; UAT-1 acceptance criteria were not read against the army layer; some rule numbers cited from UAT-1 GDDs into army GDDs were not verified. See each pass's Coverage in the appendices.
Focus: full (consistency in two passes, army layer and match layer; design theory; 6 scenarios)
Systems Covered: Troop Generation, Keep Levels, Rope Links, Troop Marching & Clashes, Level State & Match Flow, Rival AI, Campaign Level Data, Touch & Mouse Input, Screen Flow & Scene Manager, Save & Progress, World Map & Regions, Level HUD, Menus & Screens, Currencies & Economy, Stars & Rewards, Unit Roster & Stats, Factions, Unit Cards & Upgrades, Faction Collection & Unlocks, Collection & Upgrade Screens
Pillars: 1. One verb, standing choices · 2. A tug-of-war you read at a glance · 3. Paint the map, grow the army. Anti-pillars: none defined (the pillar tests serve as them). Player Fantasy: absent in all 20 (advisory at `standard`).
Reviewers: three `game-designer` agents (Fable). Every blocking item was spot-checked against the files by the main session.

---

### Consistency Issues

#### Blocking (must resolve before architecture begins)

🔴 **C1. Who receives `add_currency`.** `save-progress.md:44` (rule 6), `:74`, `:137` list `add_currency` as a call Save receives; `currencies-economy.md:30` (rule 6) makes it the wallet's call, and its edit 1 (`:280`) asks Save to drop it. Unapplied. Options: apply the edit to Save; or move the call to Save and rewrite Currencies rules 6, 8, 13.

🔴 **C2. Win overlay contract.** `stars-rewards.md:46` (rule 8), `:218` need `win_report()`, three star looks (met / new / held), a `star_time` line, a keeps-lost line and a gold line. `menus-screens.md:27` (rule 4: empty star row), `:35` (rule 12: "calls nothing else except World Map's `is_unlocked`") and `:61` (adds gold **and diamond** lines) contradict it; diamonds show only in the conquest sequence (`stars-rewards.md:219`, `currencies-economy.md:311`). Stars edit 6 unapplied. Options: apply edit 6 and amend Menus rules 4, 12 and row 61; or Level State carries the report in the result record so rule 12 stands.

🔴 **C3. Conquest diamonds hook has no owner.** `stars-rewards.md:45` (rule 7) adds `region_diamonds` "before that record is flushed" and has World Map read `region_reward(region_id)`; mechanism left to an ADR (OQ7, `:279`). `world-map-regions.md:33` (rule 6), AC6 `:228`: `record_region_conquered` then `flush()` with nothing between; `save-progress.md:68`: Save never calls another system. `region_reward` appears in neither World Map nor Save; World Map's sequence has no diamond line (OQ6 open). Stars edits 4, 5 unapplied. Options: Save raises an event on a first-time record; or World Map calls Stars & Rewards before its record. Either way add the diamond line and `region_reward` to World Map.

🔴 **C4. The Collection mark is asked before the diamonds exist** (found independently by the army-layer and design passes). `collection-upgrade-screens.md:57` (rule 15) and `world-map-regions.md:75` ask `collection_badge()` "when its conquest sequence ends (the moment diamonds arrive)"; the grant happens at the record, which follows the next region's fog clear (`world-map-regions.md:33`, `:51`). With a later region the ask answers no and is not repeated until the map is next shown; in the UAT build the same-frame order is unstated. Note: the single-document review of Collection & Upgrade Screens approved earlier the same day missed this. Options: ask after the record (on Deriving); or ask on `currency_changed(diamonds)`.

🔴 **C5. Two save blocks are missing from Save & Progress.** `faction-collection-unlocks.md:27`, `:226` (edit 3) and `stars-rewards.md:47`, `:194` (edit 4) each need a named block and a migration step; Stars also needs "held goals win over best stars" on load. `save-progress.md:77` names only Currencies, Unit Cards and Faction Collection as block owners; no held-goals block, no load rule (rule 10 `:48` silent); Delete text `:167` incomplete. Options: add both blocks and the load rule to Save; or state that each owner's validation runs after Save's own.

🔴 **C6. "First level" means "order 1" in World Map but "lowest loaded order" in Campaign Level Data.** `world-map-regions.md:97` (F1 `first_of_campaign`), `:113` (F2 `first(R)`), `:88`; `campaign-level-data.md:38` (rule 7: only loaded levels count; a dropped level is skipped), `:175`. If a shipped build drops gv-01 or any region's order-1 level, no node unlocks and the region never reads Open. CLD AC15 tests only a dropped gv-03. Options: (a) World Map defines both as the lowest-order loaded level and adds an AC for a dropped gv-01; (b) CLD treats a dropped order-1 level as nothing playable for that region; (c) CLD exposes `first(region)` / `first_of_campaign()` and World Map cites them.

#### Warnings (should resolve, but won't block)

⚠️ **Unapplied cross-document edits.** Unit Roster's edits to Troop Marching (OQ1–3 open, `troop-marching-clashes.md:422–424`, rule 3 `:44`), Keep Levels (OQ4 `:317`), Campaign Level Data (`speed_min` still "Troop Marching F8", `:109`, `:235`), Troop Generation (no UAT-2 F4 note); `unit_power`, `tier_band`, `speed_exponent`, `tier_target`, `band_width` unregistered (`entities.yaml:790`). Faction Collection: no CLD row; `unlock_shortfall`, `collection_reach` unregistered; missing from `referenced_by` of `race_unlock_cost`, `region_diamonds`, `balance`. Unit Cards: Stars still lists it "Not designed" (`stars-rewards.md:185`); no Rival AI row. Currencies: World Map OQ6 open.

⚠️ **"Not applied" claims now false.** `factions.md:233` (items 1, 2, 10, 11 are applied); `stars-rewards.md:187` (Troop Marching names it, `:96`); `currencies-economy.md:283` (applied, `campaign-level-data.md:89`).

⚠️ **Stale status text (all 20 were Approved at review time), about 60 places.** Header lines of currencies-economy, stars-rewards, factions, faction-collection-unlocks, collection-upgrade-screens; Dependencies tables in every army GDD and in troop-marching (`:288`, `:299`), keep-levels (`:183`, `:192`, `:249`), troop-generation (`:194`, `:202`, `:259`), world-map (`:165–175`), menus (`:141–149`), level-state (`:175–188`), campaign-level-data (`:194–208`), level-hud (`:179`), save-progress (`:120`, `:146`, `:175`), screen-flow (`:178`, `:204`, `:241`), rival-ai (`:215–224`); `systems-index.md:81`, `:253–255`, `:265–267`; registry `last_updated: 2026-11-22` (`entities.yaml:57`).

⚠️ **Stale or wrong references.** `stars-rewards.md:32`, `:231` cite CLD "rule 3" for the `stars` block (it is rule 2). `campaign-level-data.md:112`, `:256` cite a 0.645 s / 0.6 case in Rope Links AC27 that does not exist (`rope-links.md:382`). `campaign-level-data.md:233` cites a Touch shipped-build fallback that no longer exists (`touch-mouse-input.md:258`). `keep-levels.md:191` `keep_captured(keep, new_owner)` vs `troop-marching-clashes.md:57` (three arguments). `level-hud.md:61`, `:176` read rope age from Rope Links; `rope-links.md:77` gives age only to Rival AI. `troop-generation.md:294` "accepted on clock step 0" vs `level-state-match-flow.md:25` (accepted on a frame; counts agree). `screen-flow-scene-manager.md:263` "level id 3" (ids are strings). `factions.md:35`, `:215` reference a level start panel no GDD defines (OQ9).

⚠️ **Duplicate AC ids.** `campaign-level-data.md:268–270` and `:271–273` both define AC14b, AC14c, AC14d; the coverage check `:281` resolves to two each.

⚠️ **Range and ownership restatements.** `campaign-level-data.md:124` `keep_hit_radius` 48–120 vs owner `touch-mouse-input.md:120` and `rope-links.md:184` 48–90. `rival-ai.md:123`, `:141` and registry `loss_test` notes (`entities.yaml:291`) call 1,258 px the longest legal rope (true maximum 1,226, `campaign-level-data.md:112`); Rival AI AC13/AC24 fixtures at 1,258 px cannot exist in a valid level. `slots` refusal text claimed by Rope Links (`:308`), attributed to Keep Levels (`rope-links.md:322`), restated in `keep-levels.md:241` and `level-hud.md:38`.

⚠️ **Contract fields missing on the owner's side.** `level-hud.md:62` reads a veteran mark from `pawns()`; `troop-marching-clashes.md:60` (rule 15) has none. `troop-marching-clashes.md:44` says a relayed pawn keeps strength and mark; `rope-links.md:45`, `:49` pass unit, `hp` and relay count only. `campaign-level-data.md:163` reads `hud_top_px` / `hud_bottom_px` but lists Level HUD as "out" only (`:92`, `:205`).

⚠️ **Input per-step order unplaced.** `touch-mouse-input.md:64`, `:66` (step work, none while Armed) vs `troop-marching-clashes.md:113` (phase 0) and `rope-links.md:358` (AC12): a swipe cut lands on step S or S+1 depending on the implementer. `level-hud.md:31` shows the swipe trail while Armed, but it is published only on steps. `level-state-match-flow.md:25` queues "ties and cuts" before step 0, but no cuttable rope exists then (`:63`).

⚠️ **Log expectation for a level with no `stars` block.** `stars-rewards.md:32`, AC8 `:250` expect one log line; `campaign-level-data.md:270` (AC14d) expects none. Say which loader logs.

⚠️ **Dependency gaps (2a).** `systems-index.md` row 1 omits Campaign Level Data and Factions; row 3 shows "—" against the Rope Links provider; row 5 omits Troop Marching; row 6 omits Level State (hard both ways, not under Circular Dependencies `:229`); row 7 omits Touch; row 8 omits Stars & Rewards and Factions; row 10 omits Troop Generation. GDD side: Touch's "Depended on by" lacks Troop Marching; Rope Links' lacks Level State (`tie_legal`); Troop Generation's lacks Campaign Level Data (B1 `troop_cap`).

⚠️ **Registry drift.** `card_power_gain` (`entities.yaml:776`) lacks the strength-3 clause added to `unit-cards-upgrades.md:106`.

⚠️ **Two farming mitigations.** `stars-rewards.md:171` (`win_gold` to 0 on a fully starred level; "the fastest level" is farmed) vs `currencies-economy.md:252` (`replay_percent` down; "the furthest level won pays the most"). See G6.

---

### Game Design Issues

#### Blocking
None. No pillar test is broken, no strategy provably removes the rope choice, and no required purchase is unreachable.

#### Warnings

⚠️ **G1 [3d] The shipped campaign pays about 14% of its own gold sink.** Once-only gold in the one playable region is 1,550 (Currencies F3, `:117–127`; CLD rule 12 `:43`: r2–r5 have no levels); maxing six cards costs 11,250 (human alone 5,625, F5 `:169`). The remaining 9,700 is 970 replay wins at 10 gold (about 32 h at 2 min). The pace argument "10,850 through region 4 against 11,250" (`:208`) counts regions that have no levels. Options: scale `card_cost` to shipped content, raise `replay_percent`, or accept that UAT-2 tests card levels 2–3 only.

⚠️ **G2 [3a, 3d] The beast arrives after the content ends.** Diamonds 50 in, 50 out (E5 at equality, `:194`), granted only on clearing all five levels, so the beast is playable on replays only; its first three upgrades cost 375 (38 replay wins) with 25 gold left from the 3-star pace check (`:204`). Options: diamonds mid-region, lower `race_cost`, or r2 levels in UAT-2.

⚠️ **G3 [3c] Card buy order has a computable best answer, opposite to the economy's assumption.** `currencies-economy.md:214` calls the soldier "the one most keeps send"; `unit-cards-upgrades.md:157` says no card is the better buy. Sending is free (Troop Generation rule 5), so keeps sit at level 3: estimated extra troops per 100 gold at card level 2 are about 35 / 42 / 122 (soldier / rider / summon), or 35 / 21 / 41 with one rope per keep. Summon-first wins. Estimate, not a simulation; `tier_cost_percent` and the `veteran_every` rows are the levers.

⚠️ **G4 [3e, Pillar 2] UAT-2 tier units change the pace everything was calibrated on.** A level 3 rope delivers 3.33 troops/s, not 1.67 (`unit-roster-stats.md:128`); Troop Generation F4's capture example drops from about 55–59 s to about 16.5 s. Green Vale layouts, the `think` / `aggro` ramp, the 120.0 s `star_time` from UAT-1 playtests (`stars-rewards.md:145`) and Pillar 2's 2–3 minutes are still at strength-1 pace. `unit-cards-upgrades.md:18` ("a player who buys nothing plays exactly the UAT-1 match") is false once riders and summons exist.

⚠️ **G5 [3e] No rule says a level must be winnable at card level 1.** CLD rule 13 (`:44`) guards only against needing a rare race; the rival has no card levels (Unit Cards rule 13), so upgrades are pure advantage up to +25%. No hard dead end exists (every beaten level is replayable). Option: add the content rule, or a rival card level per region.

⚠️ **G6 [3c] Replay farming targets the easiest level.** `win_gold` is per region, so all Green Vale levels pay 10; gv-01 (7 keeps, 36 neutral troops, `aggro` 0.3) is optimal. `currencies-economy.md:98`, `:252` claim farming practises the hardest level; that holds only across regions.

⚠️ **G7 [3b, 3g] Two of three star goals cannot be read while pursued.** No clock (Level HUD rule 9), no `keeps_lost` count (Stars rule 3), `star_time` not shown before the level (Stars OQ1). An open decision between Pillar 2 and the reward loop.

⚠️ **G8 [3f, Pillar 2] Unpriced table-reading load.** The same plaque number means different levels by owner (12–14 is level 2 for the beast, level 1 for others, Factions `:31`, `:135`); pawn count no longer equals strength, which Troop Marching `:31` assumes; three speeds on one rope (Unit Roster OQ4); the strength bar ignores pawns (Level HUD rule 10). Run the Pillar 2 glance test in the UAT-2 playtest.

⚠️ **G9 [3c] "Every rope is a trade" is false.** `keep-levels.md:27` vs Troop Generation rule 5 and Rope Links rule 5 (sending is free): filling every slot is always right; the choice is target and retarget. Pillar 1 survives on target choice.

⚠️ **G10 [3c] Human vs beast is not strictly ordered.** The beast's second rope 7.5 s sooner vs its third 2.5 s later, 92 px/s summons, drop point 35 (Factions `:118`, `:130`); speed does not change troops per second on a rope (Unit Roster `:81`). Already a Factions playtest question (`:136`).

---

### Cross-System Scenario Issues

Scenarios walked: 6
S1 first win of a region's last level with a new time star · S2 upgrade, change race, start a level · S3 same-step capture, tie, arrival, threshold and win · S4 background or kill at awkward moments, then Delete progress · S5 UAT-1 save on the UAT-2 build · S6 unlock the beast and upgrade its cards without leading it

#### Blockers
🔴 **S1 — World Map, Stars & Rewards, Save & Progress, Collection & Upgrade Screens.** Step: conquest sequence → diamonds → map mark. The grant trigger has no owner (C3) and the mark is asked before the grant (C4); the mark is missing at the build's main reward moment.

#### Warnings
⚠️ **S6/S2 — Collection & Upgrade Screens, Faction Collection & Unlocks, Unit Cards & Upgrades.** After the reveal the beast stays selected, not led (CUS rule 8, FCU rule 8), and its Upgrade buttons are live; only the active race's cards are read at match build (Unit Cards rule 14) and there is no race indicator on a node tap. A player can spend gold with no effect and no message. Options: prompt Lead in the reveal, or mark non-led cards "not leading".

⚠️ **S1 — Menus & Screens, Stars & Rewards.** The UAT-2 Win overlay is not specified in its owning GDD (C2). The fixed button position is the one consistent part.

⚠️ **S5 — Stars & Rewards migration.** The time goal is granted permanently from UAT-1 best times against the shipped `star_time` (120.0 placeholder), set at strength-1 pace (G4). A migrated tester arrives with 500–1,000 gold, 50 diamonds if Green Vale was celebrated, and no clean star.

#### Info
ℹ️ **S1** otherwise clean: deciding step → `score_win` → `record_level_result` → one flush; Next level hidden on gv-05; no double pay on a kill.
ℹ️ **S2** races and card levels freeze at match build; the Collection is unreachable from a Level or overlay; same race on both sides is legal.
ℹ️ **S3** fully ordered by the per-step table (`troop-marching-clashes.md:111–121`); a capture beats a threshold crossing; a player keep lost and retaken in one step costs the clean star; the just-tied rope vanishes with no strip message.
ℹ️ **S4** kills on the Win overlay, in the conquest sequence and during the reveal are safe; backgrounding during the conquest sequence has no rule (harmless); the in-memory reset after Delete progress is left to architecture.
ℹ️ **S5** no double pay; stars appear on nodes retroactively (against World Map rule 12's "not a retro-fit"); gold arrives with no moment and no map counter.

---

### GDDs Flagged for Revision

| GDD | Reason | Type | Priority |
|-----|--------|------|----------|
| save-progress.md | C1 `add_currency`; C3 hook; C5 two missing blocks and the held-goals load rule | Consistency | Blocking |
| menus-screens.md | C2 Win overlay rules 4, 12 and the diamond line | Consistency | Blocking |
| world-map-regions.md | C3 diamond line and `region_reward`; C4 when to ask; C6 "first" | Consistency | Blocking |
| stars-rewards.md | C2, C3, C5 counterparts; rule-number shift | Consistency | Blocking |
| collection-upgrade-screens.md | C4 rule 15 timing; S6 non-led cards | Consistency / Scenario | Blocking |
| campaign-level-data.md | C6 counterpart; duplicate AC14b–d; stale refs and range | Consistency | Blocking |
| currencies-economy.md | G1 pace check counts empty regions; stale status | Design Theory | Warning |
| unit-cards-upgrades.md, unit-roster-stats.md | G3 buy order; G4 pace and the "exactly UAT-1" claim | Design Theory | Warning |
| rival-ai, rope-links, troop-marching-clashes, level-hud, touch-mouse-input, keep-levels, troop-generation, screen-flow-scene-manager, factions, faction-collection-unlocks | Stale references, contract fields, stale status | Consistency | Warning |

---

### Verdict: FAIL

Six blocking consistency issues, concentrated on the reward chain (wallet, Win overlay, conquest diamonds, map mark, save blocks) plus the "first level" definition. No design-theory blocker; ten design warnings, led by the gold-sink and pace findings.

### If FAIL — required actions before re-running:
1. Save & Progress: drop `add_currency` as a received call (C1); add the `collection` and held-goals blocks, their migration steps and the "held goals win over best stars" load rule (C5).
2. Menus & Screens: amend rules 4 and 12 and the Stars row at `:61` to the `win_report()` contract, with no diamond line (C2).
3. Choose the conquest-diamond trigger and write it into World Map, Save & Progress and Stars & Rewards; add the diamond line and `region_reward` to World Map (C3).
4. Collection & Upgrade Screens rule 15 and World Map `:75`: ask `collection_badge()` after the record or on `currency_changed(diamonds)` (C4).
5. World Map F1/F2 and Campaign Level Data rule 7: one definition of the first level, with an AC for a dropped order-1 level (C6).

---

## Appendices — the three passes' full reports

Reproduced as returned by the reviewers (line numbers are as of 2026-11-26, before any revision).

### Appendix A. Consistency, army layer and seams

### Cross-GDD review, Phase 2: army layer (UAT-2) and its seams — 2026-11-26

Read-only review. The run was cut short by a turn limit; see "Not checked" under Coverage.

#### Coverage

**Read in full (all sections except Visual/Audio and Game Feel where noted):**
- `currencies-economy.md` (1–288, 305–389), `stars-rewards.md` (1–200, 214–280), `unit-roster-stats.md` (1–172, 194–257), `unit-cards-upgrades.md` (whole), `factions.md` (1–187, 207–289), `faction-collection-unlocks.md` (1–175, 195–274), `collection-upgrade-screens.md` (whole).
- `save-progress.md` 1–190; `world-map-regions.md` 24–77, 160–199 plus grep; `menus-screens.md` 16–63 plus grep; `level-state-match-flow.md` 22–35, 205–239 plus grep; `troop-marching-clashes.md` 40–101, 284–305, 414–433; `keep-levels.md` rule 10, K1–K4 plus grep; `level-hud.md` rules 7–14 plus grep; `systems-index.md` whole.
- `entities.yaml`: lines 562–931 and 1395–1592 (all army-layer formulas and constants), plus 16 named UAT-1 constants.

**Grep only (matching lines, not surrounding text):** `campaign-level-data.md`, `troop-generation.md`, `screen-flow-scene-manager.md`, `touch-mouse-input.md`, `rival-ai.md`.

**Not checked:**
- `rope-links.md` (not opened); `rival-ai.md` rule 11 and `threat` formula text; Screen Flow rules 1, 4, 6 as full text.
- `gdd-cross-review-2026-11-22.md` not opened, so findings are not de-duplicated against it (it predates all seven army GDDs).
- 2a: back-references into Rope Links and Rival AI rule text. 2c: Cross-References rows pointing at Rope Links (F2, rule 14), Rival AI (rule 11, F2), Troop Generation (F4, I3), art bible, game-concept. 2f: UAT-1 acceptance criteria were not read except World Map AC6/AC21 and Menus AC6. Tuning Knobs sections (none exist in the army GDDs; unit-cards OQ8 defers one).

#### Blocking

**B1. Who receives `add_currency` (ownership, 2d).**
- `currencies-economy.md:30` (rule 6) defines `add_currency` as the wallet's call; `:280` (edit 1): "`add_currency` is the wallet's call … not a call Save & Progress receives."
- `save-progress.md:44` (rule 6): "every owning system reports its change (`record_level_result`, … later `add_currency` and the rest)"; `:74` and `:137`: Stars & Rewards "later gold and diamonds through `add_currency`".
- Two documents each claim the interface. Edit 1 was never applied. Options: apply the edit to Save rule 6 and both rows; or move the call to Save and rewrite Currencies rules 6, 8, 13.

**B2. Win overlay contract: Menus & Screens does not have what Stars & Rewards says it has.**
- `stars-rewards.md:46` (rule 8), `:75`, `:218`: the overlay reads `win_report()`, shows three named stars (met / new / held), `star_time`, a keeps-lost line and a gold line; diamonds show in the conquest sequence (`:219`). `:187` claims Menus "already names" this.
- `menus-screens.md:27` (rule 4): "a star row slot that is empty in UAT-1"; `:35` (rule 12): "calls nothing else except World Map's `is_unlocked`"; `:61`: Stars & Rewards "adds gold and diamond lines" to the Win overlay; AC6 `:238` tests only "2 stars draw in the same slot". `win_report` appears nowhere in the file (grep count 0).
- Conflicts: Menus forbids the call Stars requires; Menus puts a diamond line on the Win overlay, Stars and `currencies-economy.md:311` put diamonds in the conquest sequence only. Stars edit 6 (`:196`) is unapplied. Options: apply edit 6 and amend Menus rule 12 and row 61; or have Level State carry the report in the result record so rule 12 stands.

**B3. Conquest diamonds: the trigger and the display are not defined in the documents that own them.**
- `stars-rewards.md:45` (rule 7): diamonds are added on the first `record_region_conquered` "before that record is flushed", and "World Map reads it with `region_reward(region_id)`" to show the amount inside the sequence. Its OQ7 (`:279`) leaves the mechanism to an ADR.
- `world-map-regions.md:33` (rule 6) and AC6 `:228`: "`record_region_conquered(gv)` and `flush()` are called once, in that order" with nothing between. `save-progress.md:68`: "Save & Progress never calls another system." `region_reward` appears in no UAT-1 document; World Map's sequence (`:182`) lists no diamond line and its OQ6 (`:257`) is still open.
- A programmer gets a required hook between two back-to-back calls, with no owner, and a sequence that shows no reward. Stars edits 4 and 5 (`:194–195`) are unapplied. Options: Save raises an event on a first-time record; or World Map calls Stars & Rewards before its own record; either way add the diamond line and `region_reward` to World Map.

**B4. The Collection mark is asked before the diamonds exist.**
- `collection-upgrade-screens.md:57` (rule 15): the map asks `collection_badge()` "when its conquest sequence ends (the moment diamonds arrive)"; mirrored at `world-map-regions.md:75`.
- `world-map-regions.md:33` and `:51`: the record (and so the grant, `stars-rewards.md:45`) happens only after the next region's fog clear when one exists.
- With any region after the first holding levels, the ask at sequence end answers "no" and is not repeated until the map is next shown. In the UAT build (no fog clear) the order of "ask" and "record" within the frame is unstated. Options: ask after the record (on Deriving); or ask on `currency_changed(diamonds)`.

**B5. Faction Collection's and Stars & Rewards' save blocks are not in Save & Progress.**
- `faction-collection-unlocks.md:27`, `:226` (edit 3) and `stars-rewards.md:47`, `:194` (edit 4) each need a named block and a migration step; Stars also has Save's best stars rewritten from held goals on load.
- `save-progress.md:41` (rule 3) lists "currencies … unit cards, unlocked races, the selected race" generically; `:77` names only Currencies, Unit Cards and Faction Collection as block owners. No held-goals block, no rule for "held goals win over best stars" (Save rule 10 `:48` is silent), and its Delete text (`:167`) says only "Stars and conquered regions will be lost".
- Options: add both blocks and the load rule to Save; or state in Save that each owner's validation runs after its own.

#### Warnings

**W1. Unapplied edits (target checked, change absent).**
- `unit-roster-stats.md:214–218`: Troop Marching OQ1–3 still open (`troop-marching-clashes.md:422–424`; rule 3 `:44` still says "default, pending OQ 3"); Keep Levels OQ4 still open (`keep-levels.md:317`); Campaign Level Data still sources `speed_min` from "Troop Marching F8" (`campaign-level-data.md:109`, `:235`); no UAT-2 note under Troop Generation F4; `unit_power`, `tier_band`, `speed_exponent`, `tier_target`, `band_width` are not in the registry (`entities.yaml:790` says "not yet registered").
- `faction-collection-unlocks.md:228–229`: Campaign Level Data has no row for it (grep count 0); `unlock_shortfall` and `collection_reach` are not registered, nor is it in `referenced_by` of `race_unlock_cost`, `region_diamonds`, `balance`.
- `unit-cards-upgrades.md:279`, `:282`: Stars & Rewards still lists it "Not designed" (`stars-rewards.md:185`); Rival AI has no row for it.
- `currencies-economy.md:286`: World Map OQ6 still open.

**W2. "Not applied" claims that are now false.** `factions.md:233` says items 1, 2, 10, 11 are not applied; they are (`campaign-level-data.md:32`, `:44`, `:133`; `keep-levels.md:48`; `level-state-match-flow.md:24`; `level-hud.md:37`). `stars-rewards.md:187` says Troop Marching does not name it; it does (`troop-marching-clashes.md:96`). `currencies-economy.md:283` (edit 4) is applied (`campaign-level-data.md:89`).

**W3. Stale status text (all 20 are Approved).**
- `currencies-economy.md`: 3 "In Design"; 55, 333 "no GDD yet"; 262, 269, 270, 271 ("Not started: provisional"), 272, 332.
- `stars-rewards.md`: 3; 182, 236 "In Design"; 185 "Not designed".
- `factions.md`: 3 "In Review"; 174, 175; 180–183 "Designed, pending review".
- `faction-collection-unlocks.md`: 3 "Designed (pending review)"; 164, 165, 169, 171, 172.
- `collection-upgrade-screens.md`: 3 "In Review".
- `unit-roster-stats.md`: 157, 163, 165, 169. `unit-cards-upgrades.md`: 214, 218, 219, 223, 224, 225.
- Seams: `troop-marching-clashes.md:288` ("have none yet", contradicting its own `:298`), `:299`; `keep-levels.md:183`, `:192`, `:249`; `troop-generation.md:194`, `:202`, `:259`; `world-map-regions.md:171`, `:173`; `menus-screens.md:149`; `level-state-match-flow.md:187–188`; `campaign-level-data.md:206–208`; `level-hud.md:179`; `save-progress.md:120`, `:175`; `screen-flow-scene-manager.md:178`; `rival-ai.md:224`.
- `systems-index.md:17` (row 17 "Currencies & Economy (provisional: amounts)"), `:265–267` (progress tracker), `:253–255` (two open questions Factions closed).

**W4. Shifted rule number.** `stars-rewards.md:32` and `:231` cite the `stars` block as Campaign Level Data "rule 3"; it is rule 2 (`campaign-level-data.md:33`, `:87`, AC14d `:270`).

**W5. Level start panel does not exist.** `factions.md:35` (rule 10) and `:215` refer to "a level's start panel (the panel World Map & Regions and Menus & Screens own)"; `world-map-regions.md:35` (rule 8) opens the level directly on a node tap, and "start panel" appears in no other GDD. It is framed as a request (OQ9), so no rule breaks.

**W6. Log expectation for a level with no `stars` block.** `stars-rewards.md:32` and AC8 `:250`: "one log line names the level". `campaign-level-data.md:270` (AC14d): "nothing is logged". Different loaders, same fixture; say which system logs.

**W7. Registry drift.** `entities.yaml:776` `card_power_gain` lacks the strength-3 clause added to `unit-cards-upgrades.md:106` on 2026-11-26 (`revised: ""`).

**W8. Two different farming mitigations.** `stars-rewards.md:171`: `win_gold` goes to 0 on a level with three held goals, and "the fastest level" is farmed. `currencies-economy.md:252`: `replay_percent` goes down, and "the furthest level won pays the most".

#### Checked and clean

- **2a.** Level State, Keep Levels, Troop Generation, Troop Marching, Level HUD, Campaign Level Data, Screen Flow, Touch Input, World Map (Collection row) and Menus rule 6 each name the army GDDs that depend on them. Gaps are B2, B5, W1.
- **2b.** Consistent: gold is granted inside `score_win` before `record_level_result` and one flush (`stars-rewards.md:33–40` = `level-state-match-flow.md:28–29`); migration order wallet then Stars; Delete progress resets wallet, cards, collection and held goals together; read-only sessions; veterans (strength + 1, at a send only, relay not counted, rival never) across Unit Cards, Unit Roster, Troop Marching rule 3 and Level HUD rule 7; trait thresholds and drop points (beast 12 / 40, 7 / 35) across Factions, Keep Levels rule 10 and Campaign F3; races frozen at match build; counters on the Collection only (map counters an open UX question in both docs).
- **2c.** Verified targets: Troop Marching rules 3, 7, 10, 12, 16, 17, 18; Keep Levels rules 2, 3, 5, 7, 10, K1–K4; Save rules 3, 5, 6, 7, 9, 10, 11; Menus rules 6, 9, 10, 11; World Map rules 6, 7, 12; Touch I1; Currencies OQ8. One shift found (W4).
- **2d.** Registry `source:` matches the claimed owner for all 40 army entries read. One conflict (B1).
- **2e.** Recomputed, all matching the documents: campaign gold 1,550 / 3,875 / 6,975 / 10,850 / 15,500; card totals 1,500 / 1,875 / 2,250, one race 5,625, six cards 11,250, fifteen 28,125. UAT build once-only gold 1,550 covers 13.8% of the six cards; the remaining 9,700 is 970 replay wins at 10 gold. Diamonds 50 against a beast price of 50 (E5 holds at equality); 250 over five regions against three unpriced races. `card_power_gain` and `upgraded_power` tables correct; maxed-card gold per troop 7,500 / 7,500 / 6,750. `time_to_l3` 60.0 and 62.5 s, range 47.5–80. R3: 1,258 / (0.6 × 39) = 53.8 ≤ U2 floor 55. Veteran summon strength 3 sits inside U3 and M4.
- **2f.** Fixtures agree: 110 / 210 / 310 per first win, 1,050 for five two-goal wins, 300 gold for the old-save case, 50 diamonds once, double-tap outcomes (wallet AC10, cards AC7, screen AC12), costs in screen AC10 and AC13. Registry values match every restatement read. One mismatch (W6).

### Appendix B. Consistency, match and campaign layer

### Cross-GDD Consistency (Phase 2) — the 13 UAT-1 match and campaign GDDs

Date: 2026-11-26. Read-only review; no project file was edited. All paths are under `design/gdd/` unless stated.

#### Coverage

Read first: `gdd-cross-review-2026-11-22.md` (whole).

In each of the 13 GDDs I read Detailed Design (Core Rules, States, Interactions), Formulas, Edge Cases, Dependencies, Cross-References and Acceptance Criteria: troop-generation, keep-levels, rope-links, troop-marching-clashes (including Tuning knobs), level-state-match-flow, rival-ai, campaign-level-data, touch-mouse-input, screen-flow-scene-manager, save-progress, world-map-regions, level-hud, menus-screens.

Also read: `design/registry/entities.yaml` lines 1–470 (formulas up to `region_state`) and 877–1395 (constants `troop_cap` to `keeps_max`); `systems-index.md` rows 1–29 and Circular Dependencies.

Not read:
- Visual/Audio, Game Feel and Open Questions sections, except Level State's and Rope Links'.
- UI Requirements sections, except Level State's, Rope Links', Touch & Mouse Input's, Level HUD's and Keep Levels'.
- The seven army-layer GDDs. Rule numbers cited into them (for example "Unit Cards & Upgrades rule 10", "Factions rule 8") were not verified.
- Registry formula entries 466–876.
- The review logs.

#### Blocking

**B1. "First level" means "order 1" in World Map but "lowest loaded order" in Campaign Level Data.**
- `world-map-regions.md:97` (F1): "`first_of_campaign(L)` … L is order 1 of the first region in campaign order"; `:113` (F2): "`first(R)` (the order-1 level, data file)"; `:88`: "`unlocked(L) = beaten(L) ∨ first_of_campaign(L) ∨ beaten(prev(L))`".
- `campaign-level-data.md:38` (rule 7): "Only loaded levels count: a level a shipped build drops at campaign load … is not in the sequence, so `next()` skips it … an order gap is skipped the same way"; `:175`: "one bad level cannot block the rest of its region".
- Conflict: if a shipped build drops gv-01 (or any region's order-1 level), no level satisfies `first_of_campaign` and `prev(gv-02)` is none. F1 then leaves every node Locked and F2 never reads the region Open. Campaign Level Data says the campaign stays playable. Campaign Level Data AC15 tests only a dropped gv-03.
- Options:
  - (a) World Map defines `first_of_campaign` and `first(R)` as the lowest-order loaded level, i.e. `prev(L) = none`, and adds an AC for a dropped gv-01.
  - (b) Campaign Level Data treats a dropped order-1 level as "nothing playable" for that region.
  - (c) Campaign Level Data exposes `first(region)` and `first_of_campaign()`, and World Map cites them.

#### Warnings

**W1. `keep_hit_lift` not carried into every restatement of the longest rope.**
- `rival-ai.md:123`: "`dist(k, t)` … 1–1,258 (the maximum is the longest legal rope at baseline, Campaign Level Data F1)"; `:141`: "The furthest legal target (1,258 px at baseline…)".
- `campaign-level-data.md:112`: "1,226 px at baseline … Rope Links, Level State and the registry quote 1,258 px, the ceiling before B2's lift".
- Registry `loss_test` notes (`entities.yaml:291`): "the 1258 px longest legal rope".
- Rival AI is not on Campaign Level Data's list of documents that quote the safe bound, and it calls 1,258 the legal maximum. Its AC13 and AC24 fixtures at 1,258 px cannot exist in a valid level. Behaviour is unaffected (the bound is conservative).
- Options: reword to "safe upper bound, true maximum 1,226"; or move the fixtures to 1,226 px (d = 49.0).

**W2. Stale or wrong cross-references (the target exists but says something else).**
- `campaign-level-data.md:112`: "Rope Links AC27 gives 0.645 s on the conservative 1,258 px"; `:256` (AC5): "GIVEN `send_interval` 0.6, THEN it validates (Rope Links AC27)". `rope-links.md:382` (AC27) is "1,226 px … `send_interval` 0.3 and `speed_min` 100 … (needs ≥ 0.314) … at `speed_min` 110 it loads (needs 0.286)". It has no 0.645 and no 0.6 case.
- `campaign-level-data.md:233`: "Touch & Mouse Input F5, I2, its edge case — … the shipped-build fallback". `touch-mouse-input.md:258` now says "Nothing is clamped"; no fallback remains.
- `keep-levels.md:191`: "`keep_captured(keep, new_owner)`" against `troop-marching-clashes.md:57`: "`keep_captured(keep, old_owner, new_owner)`".
- `level-hud.md:61`: Rope Links gives "end points, lane, owner, age" (and `:176` "ages"). `rope-links.md:77` (its HUD row) is "Each rope's state, end points and lane"; age goes only to Rival AI (`:76`).
- `troop-generation.md:294` (AC26): "first rope is accepted on clock step 0" against `level-state-match-flow.md:25`: "accepted on a frame, not on a step … The next step is step 0". The step counts agree (149 / `clock_steps` 150).
- `screen-flow-scene-manager.md:263` (AC4): "level id 3"; ids are strings such as `gv-03` (`campaign-level-data.md:24`).

**W3. Duplicate AC ids in Campaign Level Data.**
- `campaign-level-data.md:268–270` and `:271–273` both define AC14b, AC14c and AC14d (`rival_race` / F3 races / `stars` against types / B7 / nothing playable).
- The coverage check at `:281` ("B7 and the rule 2 types are AC14b and AC14c, the nothing-playable case AC14d") resolves to two criteria each.
- Option: renumber the 2026-11-25 additions.

**W4. Range and ownership restatements that differ from the owner.**
- `keep_hit_radius` range: `campaign-level-data.md:124` "48–120 (78)" against the owner `touch-mouse-input.md:120` "48–90 (baseline 78 …)" and `rope-links.md:184` "48–90". 120 is `keep_touch_radius`'s ceiling (`touch-mouse-input.md:121`).
- `slots` refusal text: `rope-links.md:322` lists "refusal text for `slots`" as owned by Keep Levels; `rope-links.md:308` says "this GDD owns each key and draft wording"; `level-hud.md:38` says "Rope Links' refusals"; `keep-levels.md:241` restates all three strings.
- Option: name one owner and have the other documents cite it.

**W5. Input's per-step work is not placed in the per-step order, and the swipe trail stops while Armed.**
- `touch-mouse-input.md:66`: "Every step: it runs the swipe test … emits its `cut_swiped` events … publishes the swipe trail"; `:64`: "No step runs while Armed".
- `troop-marching-clashes.md:113` (phase 0): "ties and cuts … received since the last step".
- `rope-links.md:358` (AC12): "WHEN `cut_swiped` … arrives, THEN on that step the rope is Cutting".
- No document says whether Input's step group runs before phase 0 of the same step, so a swipe cut lands on step S or S+1 depending on the implementer.
- `level-hud.md:31` says input feedback, "the swipe trail" included, is drawn "in every match state where table input is accepted (Armed included …)", but the trail is published only on steps.
- Related: `level-state-match-flow.md:25` queues "every tie and cut received after it and before step 0", yet the first rope is only "created in step 0's phase 0" (`:63`), so no cuttable rope exists and no cut can be received.
- Options: add a "phase −1: Input step work" row to the table; publish the trail per rendered frame; drop "and cut" from the Armed rule.

**W6. Hook fields missing on the owner's side of a contract.**
- Veteran mark: `level-hud.md:62` reads "`pawns()` (position, lane, owner, unit, veteran mark)"; `troop-marching-clashes.md:60` (rule 15) defines "`pawns()` (position, lane, owner, unit)".
- Relay: `troop-marching-clashes.md:44` says a relayed pawn "keeps its strength and mark"; `rope-links.md:45` and `:49` say a relay passes "its unit, `hp` and relay count" only.
- B6 inputs: `campaign-level-data.md:163` reads `hud_top_px` and `hud_bottom_px`, but its Interactions (`:92`) and Dependencies (`:205`) list Level HUD as "out" only (name, order).

**W7. Missing back-references and `systems-index.md` Depends On gaps (2a).**
- Row 6 Rope Links omits Level State & Match Flow (`rope-links.md:258`, Hard). The pair is hard in both directions and is not under Circular Dependencies (`systems-index.md:229`).
- Row 1 Troop Generation omits Campaign Level Data (`troop-generation.md:201`, Hard data) and Factions.
- Row 3 Touch & Mouse Input shows "—" against `touch-mouse-input.md:275` (Rope Links provider, Hard at runtime).
- Row 5 Keep Levels omits Troop Marching (`keep-levels.md:191`).
- Row 7 Troop Marching omits Touch & Mouse Input (`troop-marching-clashes.md:297`).
- Row 10 Campaign Level Data omits Troop Generation (`campaign-level-data.md:198`).
- Row 8 Level State omits Stars & Rewards and Factions (`level-state-match-flow.md:187–188`).
- GDD side: Touch's "Depended on by" (`touch-mouse-input.md:280–290`) lacks Troop Marching; Rope Links' (`rope-links.md:264–273`) lacks Level State (`tie_legal`); Troop Generation's (`troop-generation.md:206–215`) lacks Campaign Level Data (B1 `troop_cap`).

**W8. Stale status notes.**
- The index marks all 13 Approved. Dependencies tables still say "In Review" in level-state (`:175–186`), rival-ai (`:215–220`), campaign-level-data (`:194–205`), world-map (`:165–170`) and menus (`:141–146`).
- "Not yet designed" for Stars & Rewards at `menus-screens.md:149` and `world-map-regions.md:171`.
- `save-progress.md:120`: "Stars & Rewards … have no GDD yet"; `:146`: "add them when those GDDs are written".
- `screen-flow-scene-manager.md:241`: "Touch & Mouse Input and Save & Progress exist …; the other entries are provisional"; `:204`: "When … Collection & Upgrade Screens get GDDs".
- `world-map-regions.md:175`: Campaign Level Data "must gain the three fields" (done).
- `entities.yaml:57`: `last_updated: 2026-11-22`, with entries dated 11-25 and 11-26.

#### Checked and clean

- **2a.** Every Interactions and Dependencies pair among the 13 is named back somewhere in the partner document, apart from W6 and W7. The Level HUD, Menus, Rival AI, World Map and Screen Flow index rows match their GDDs.
- **2b.**
  - Phase order 0 / 1 / 1b / 2 / 3 / 4 / 5 / 6 / 7 is stated compatibly in troop-marching (`:111–121`), troop-generation rule 3, keep-levels rule 4, rope-links rule 8 and F3, level-state rule 3 and rival-ai rule 4.
  - Cutting, Fading and slot counting agree across rope-links, rival-ai rule 4, level-hud rules 4 and 6, and Touch rule 8.
  - Capture (owner, troops 1, timer 0, level 1, outgoing ropes cut with `capture`, no `level_dropped`) agrees in TM AC-M16, TG AC8 and AC21, KL AC12 and RL AC15.
  - Armed ties agree: LS AC4b, RL AC32e and AC32f.
  - Pause, Ending, lock and unlock agree across level-state, screen-flow, level-hud, Touch and menus.
  - The save chain (deciding-step flush, then overlay, then `best_time`, then the map deriving) agrees.
  - Back behaviour per screen agrees: SF rule 6 against Menus rules 3–7 and Touch AC25.
  - *Next level* same-region rule agrees: SF rule 10, Menus F2, CLD F4.
  - The known lead is fixed: World Map no longer says "empty level list" (`:40`, `:151`: "no … level names it").
- **2c.** Rule and AC numbers cited between the 13 exist and say what is claimed, apart from W2. About 60 were checked, including Save rules 4–6, 10, 11 and 14, SF rules 1, 4–8 and 10–12, HUD rules 3, 4, 8, 9, 11 and 15, RL AC7, AC27 and AC30, TM AC-M35, M36 and M43, Save AC8, AC13 and AC20–22, and World Map rules 4, 6, 7, 9 and 13.
- **2d.** The registry `source:` matches the claiming GDD for every constant I compared, and no restated value differs: 78, 35, 60, 2.5, 1/2/3, 15, 35, 5, 0.6, 8, 0.2, 0.3, 0.9, 110, 40, 6, 1.5, 1, 1.8, 6, 45, 0.2, 4, 100, 60, 2.4, 600, 15. Only W4 stands.
- **2e.** Recomputed:
  - Fill from 10 troops: 5 + 10 + 9 beats = 60.0 s (level 2 at 12.5 s, level 3 at 37.5 s).
  - R1: 0.6 < 2.5/3 = 0.833.
  - Spacing: 110 × 0.6 = 66 px.
  - B2 box 564 × 1,089 gives a 1,226.4 px diagonal (pre-lift 1,257.6; at r 48, 1,307.5 and 1,338.4).
  - Marches: 156 px → 86; 300 → 164; 1,226 → 669; 1,258 → 687.
  - R3: 810 / 4,290 = 0.189; 932 → 0.217; 1,226 → 0.286; 1,258 → 0.293. `speed_min` 50 → 0.629; 55 → 0.572; 100 → 0.314.
  - F5: 21 and 20 pawns; at 0.3 s, 40 and 39.
  - Think: 3.0 × 1.8 → 259–389 steps (rng 0.25 → 292); 1.4 → 2.02–3.02 s. `think` and `aggro` sit inside B4.
  - H1 and B6: 213 and 1,142; bands 97 / 87 / 77 px.
  - Time: 5,431 steps → 90.5; 3,610 → 60.2; 5,433 → 90.6. Menus F3 `round(t × 10)` recovers the tenths, and `stars.time` is in whole tenths.
- **2f.** No AC pair demands different results for one fixture.
  - First beat: TG AC26 "step 149" equals LS AC3, AC5 and AC24 "`clock_steps` 150".
  - Capture at step 3,541: TG AC15 equals TM AC-M32.
  - Ring: RL AC22 equals TM AC-M29.
  - Overlay at D+90: LS AC15 equals Menus AC12.
  - HUD AC1 (89 / 322 / 89) matches Campaign Level Data's gv-01 content.
  - HUD AC9 equals Campaign Level Data AC9b.
  - World Map AC10 "Crossroads" matches Campaign Level Data's gv-03.

### Appendix C. Design holism and scenarios

### Cross-GDD Review — Phase 3 (Design Holism) and Phase 4 (Scenarios)

Date: 2026-11-26. Read-only review; no project file edited.

#### 1. Coverage

**Coverage:** `game-concept.md` whole. `systems-index.md` lines 1–135. Registry `entities.yaml`: formulas from `win_test` to `card_shortfall`, constants from `lv2_at` to `speed_bar_max`. For all 20 GDDs: header, Summary, Overview, Core Rules, and Interactions. Formulas and Edge Cases were read for the 7 army-layer GDDs and for Campaign Level Data, Rival AI, Level State, Keep Levels, Troop Generation, World Map and Menus. Not read: Acceptance Criteria (except Stars & Rewards), most Visual/Audio sections, Touch & Mouse Input formulas, Level HUD formulas, Troop Marching F1–F9, Screen Flow after line 176. No `assets/data/` file was read: every number below is the GDDs' or registry's design value, and no simulation was run.

**Pillars:** 1. One verb, standing choices. 2. A tug-of-war you read at a glance. 3. Paint the map, grow the army.

**Anti-pillars:** none defined. `game-concept.md` has only the three pillar tests (lines 28–38); the 2026-11-22 review treated those tests as the anti-pillars.

**Player Fantasy section:** absent in all 20 GDDs (advisory at `standard`). Troop Marching has a "What the player should feel" paragraph (lines 30–34). Game Feel sections and the "Implements Pillar" line were used instead.

#### 2. Game Design Issues

##### Blocking

None. No pillar test is broken outright, no strategy provably removes the rope choice, and no required purchase is unreachable.

##### Warnings

**W1 [3d] The shipped campaign pays 14% of its own gold sink.**
- Once-only gold in the one playable region is 1,550 (`currencies-economy.md` F3, lines 117–127; Campaign Level Data rule 12, line 43: r2–r5 have no levels).
- Maxing the six shipped cards costs 11,250; human alone costs 5,625 (C&E F5, line 169).
- The remaining 9,700 comes only from `win_gold` at 10 per win: 970 replay wins, about 32 hours at 2 minutes each. Human alone needs 408 wins, about 13.6 hours.
- The pace argument "10,850 through region 4 against 11,250" (line 208) rests on regions that do not exist.
- Options: scale `card_cost` to shipped content, raise `replay_percent`, or accept that UAT-2 tests only card levels 2–3.

**W2 [3a, 3d] The beast arrives after the content ends.**
- Diamonds are 50 in and 50 out with zero slack (E5 "50 ≤ 50", line 194).
- The 50 arrives only on conquering all five levels, so the beast can only be used on replays.
- By then star gold is spent: the 3-star pace check leaves 25 gold (line 204). The beast's first three upgrades cost 375, which is 38 replay wins.
- Factions' claim that "the same level plays differently under a different banner" is only testable by grinding.
- Options: grant diamonds mid-region, lower `race_cost`, or add r2 levels to UAT-2.

**W3 [3c] Card buy order has a computable best answer, and it is the opposite of the one the economy assumes.**
- C&E line 214 calls the soldier "the one most keeps send". Unit Cards line 157 says "no card is the better buy per launch".
- Sending is free (Troop Generation rule 5), so keeps sit at level 3. A 10-troop starting keep spends 12.5 s at level 1, 25 s at level 2, then the rest at level 3 (Troop Generation F3), with 1, 2 and 3 slots.
- Over 150 s with full slots that is about 21 soldier, 83 rider and 562 summon launches.
- My nine-keep estimate (one capture every 18 s, unfed) gives about 420, 520 and 1,460.
- Extra troops per 100 gold at card level 2 are then about 35 (soldier), 42 (rider) and 122 (summon). With one rope per keep they are about 35, 21 and 41.
- Summon-first wins in both cases. E2's "first upgrade" (soldier to level 2, line 191) adds roughly 2 troops per keep-life.
- This is an estimate, not a simulation. `tier_cost_percent` or the `veteran_every` rows are the levers.

**W4 [3e, Pillar 2] UAT-2 tier units change the pace everything was calibrated on.**
- A level 3 rope now delivers 3.33 troops/s instead of 1.67 (`unit-roster-stats.md` line 128).
- Troop Generation F4's example (a 40-troop level 3 keep under one rope) drops from about 55 s to about 16.5 s by my arithmetic: 11/2.13 + 20/2.53 + 10/2.93.
- Still at strength-1 pace: the Green Vale layouts, the `think`/`aggro` ramp, the 120.0 s `star_time` default "from UAT-1 playtest times" (`stars-rewards.md` line 145), and Pillar 2's 2–3 minutes.
- `unit-cards-upgrades.md` line 18 says a player who buys nothing "plays exactly the UAT-1 match". That is not true once riders and summons exist.
- The owners list re-runs as open questions. Nothing blocks `star_time` being set from UAT-1 data.

**W5 [3e] No rule says a level must be winnable at card level 1.**
- Campaign Level Data rule 13 (line 44) protects only against needing a rare race.
- The rival has no card levels (Unit Cards rule 13), so player upgrades are pure advantage, up to +25%.
- A stuck player's only catch-up is 10 gold per replay of an earlier level.
- No hard dead-end exists: any beaten level is replayable, and gv-01 has a 5/5 first-attempt acceptance criterion.
- Option: add the content rule, or a rival card level per region (Unit Cards open question).

**W6 [3c] Replay farming targets the easiest level, not the hardest.**
- `win_gold` is per region, so all five Green Vale levels pay 10 (C&E F2).
- C&E lines 98 and 252 claim "the furthest level won pays the most, so farming also practises the hardest level". That holds only across regions.
- In the shipped build gv-01 is optimal: 7 keeps, 36 neutral troops, `aggro` 0.3.
- Stars & Rewards line 171 already says "the fastest level". E1 bounds the rate (30 wins for one level's stars), and the cards' speed-up is capped at 25%.

**W7 [3b, 3g] Two of three star goals cannot be read while they are pursued.**
- No clock is shown (Level HUD rule 9), no `keeps_lost` count is shown (Stars rule 3), and `star_time` is not shown before the level (Stars open question 1).
- The player learns the target only on the Win overlay, after the attempt.
- This sits against Troop Marching's "the player sees why a rope worked".
- It is an open decision between Pillar 2 (nothing extra on the table) and the reward loop.

**W8 [3f, Pillar 2] The army layer adds table-reading load that is not priced.**
- The same plaque number means different levels by owner: 12–14 is level 2 for beast, level 1 for human and neutral (Factions lines 31, 135).
- Pawn count no longer equals strength (1, 2 or 3 with a veteran summon), yet "the position of the scuffle shows who is winning without a number" (Troop Marching line 31) assumes it does.
- Three kinds at 92–172 px/s pass through each other on one rope (Unit Roster open question 4).
- The strength bar ignores pawns (Level HUD rule 10).
- Each item is defensible alone. Together they need the Pillar 2 glance test in the UAT-2 playtest.

**W9 [3c] "Every rope is a trade" is not true in the combined rules.**
- Keep Levels line 27 says pouring troops out slows growth.
- Troop Generation rule 5 and Rope Links rule 5 make sending free.
- So "fill every slot" is always right, and the choice is target and retarget only.
- An allied feed rope (+1.67/s against 0.4 generation) with relay is close to a free upgrade over a direct attack, and the rival never does it (Rival AI rule 10, accepted).
- Pillar 1 survives on target choice. Flagged so the claim is not relied on.

**W10 [3c] Human against beast is not strictly ordered.**
- Beast gets its second rope 7.5 s sooner on every keep, has 132 px/s soldiers, and the same strength per launch.
- It pays with a third rope 2.5 s later, 92 px/s summons, and a level 3 drop point of 35 instead of 30 (Factions lines 118, 130).
- Speed does not change troops per second on a rope (Unit Roster line 81), so the trait carries almost all of the difference and favours the opening.
- Factions line 136 already lists the stacking as a playtest question. No rule is broken.

#### 3. Scenario Issues

**Scenarios walked:** S1 last-level first win with a new time star. S2 upgrade, change race, start a level. S3 same-step capture, tie, arrival, threshold and win. S4 background or kill at awkward moments, then Delete progress. S5 UAT-1 save on a UAT-2 build. S6 (added) unlock the beast and upgrade its cards without leading it.

##### Blockers

**SB1 — S1: World Map, Stars & Rewards, Save, Collection screens. Step: conquest sequence → diamonds → map mark.**

The grant order is undefined across three GDDs.
- World Map records the conquest after the sequence and its fog clear (rule 6, line 33; state table lines 50–51).
- Stars & Rewards adds diamonds "before that record is flushed" (rule 7, line 45). How it hears of the record is open (its open question 7, line 279), and Save "never calls another system" (line 68).
- World Map reads `collection_badge()` "when the conquest sequence ends" (line 75). The Collection GDD calls that "the moment diamonds arrive" (rule 15, line 57).

Failure mode: if the badge is read at sequence end and the grant lands at the record, the answer is `short`. Nothing re-asks until the map is next shown, so the mark is missing at the build's main reward moment.
- In the UAT build this is an unspecified same-frame order.
- With a following region, a 1.5 s fog clear sits between the two, and the miss is certain.

Options: read the badge after the record, or on `currency_changed`. Also fix the trigger (a World Map call or a Save event) in the GDDs, not only in an ADR.

##### Warnings

**SW1 — S6/S2: Collection screens, Faction Collection, Unit Cards. Step: after the reveal.**
- The beast stays selected and owned, Lead is not automatic (Collection rule 8; Faction Collection rule 8), and its Upgrade buttons are live.
- Only the active race's cards are read at match build (Unit Cards rule 14).
- There is no race indicator on node tap (Factions rule 10: no start panel).
- A player can spend scarce gold on beast cards and then play as human with no effect and no message.
- Options: prompt Lead in the reveal, or mark non-led cards "not leading".

**SW2 — S1: Menus and Stars. Step: Win overlay.**
- Menus rule 4 (line 27) still specifies an empty star row and one fixed "Clear!" line. Rule 12 says it calls nothing but `is_unlocked`.
- Stars & Rewards needs `win_report()`, three star looks, a `star_time` line, a keeps-lost line and a gold line (lines 218, 196).
- The UAT-2 Win overlay is therefore not specified in its owning GDD. The fixed button position (hidden Next level, World Map only) is the one consistent part.

**SW3 — S5: Stars migration. Step: re-score.**
- The `time` goal is granted from UAT-1 best times against whatever `star_time` ships (120.0 placeholder), and it is permanent (rule 10; edge case line 165).
- Those times were set at strength-1 pace (see W4).
- A migrated tester arrives with 500–1,000 gold, 50 diamonds if Green Vale was celebrated, and no `clean` star.

##### Info

- **S1 (clean otherwise):** deciding step → `score_win` → `record_level_result` → one flush (Level State rule 6). Next level is hidden on gv-05 (Menus F2). Gold is 110–310. Diamonds are never lost or doubled on a kill (Stars rule 7).
- **S2:** races and card levels freeze at match build (Factions rule 9; Unit Cards rule 12). The Collection is unreachable from a Level or overlay (Collection rule 2), so a running or paused match cannot change. Same race on both sides is legal, and only the player launches veterans.
- **S3:** fully ordered by the per-step table (Troop Marching lines 111–121).
  - A tie applies in phase 0. A capture in phase 5 cuts that rope and resets the level to 1 with no `level_dropped`. The capture beats a threshold crossing (Keep Levels edge case, line 165).
  - The win test sees only the final state. A player keep lost and retaken in the same step still counts as `keeps_lost` 1, so no `clean` star (Stars line 156).
  - Residual: the just-tied rope disappears with no strip message.
- **S4:**
  - Mid-match kill records nothing.
  - A kill on the Win overlay is safe: the result was flushed on the deciding step.
  - A kill during the conquest sequence replays it and pays the diamonds then.
  - The unlock is saved before the reveal.
  - Backgrounding during the conquest sequence has no rule (Screen Flow rule 7: "nothing happens"). This is harmless.
  - Delete progress exists only on the newer-version message in the UAT build (Save rule 11). Each army GDD states its reset. Save calls no one, so the in-memory reset path is left to architecture.
- **S5:**
  - The migration order is fixed for wallet then stars. Collection and cards can run in any order.
  - There is no double pay.
  - Stars appear on nodes retroactively, against World Map rule 12's "not a retro-fit".
  - Gold arrives with no moment and no map counter (C&E open question 8), so only the Collection mark tells the story.

#### 4. Checked and clean

- **3a:** one dominant loop. Map conquest gates everything; stars feed gold, gold feeds cards, diamonds feed races. Advancing always pays at least as much as replaying. The loop ends after five levels (W1, W2).
- **3b:** in-match active-decision systems: 1 (Rope Links: tie target, cut), plus the hidden star goals. Four systems are read-only inputs. Up to 33 slots on gv-05 (11 keeps × 3 ropes). Between matches: 4 decisions (node or replay, lead, card, unlock). Neither count is above 4.
- **3c:** the rival cannot be stalled for gain (stall breaker opens fully at 180 s; the accepted loophole wins nothing). Replay ratio is 30 in every region. No race is strictly better.
- **3d:**
  - Gold in: 1,550 once, plus 10 per win.
  - Gold out: 11,250.
  - Diamonds: 50 in, 50 out.
  - `balance_cap` 999,999 needs about 99,800 replay wins.
  - The growth loop is bounded by the 25% cap and finite star gold.
  - After maxing, gold has no sink until Powers (acknowledged).
- **3e:** `think` goes 3.0 → 1.4, `aggro` 0.3 → 1.0, rival slots 1 → 6 at first pass, against at most 7 upgrades in the region. Cards cannot trivialise Green Vale. No later curve exists to judge.
- **3f:** Pillar 1: Rope Links, Touch & Mouse Input. Pillar 2: Troop Generation, Keep Levels, Troop Marching, Level State, Rival AI, Level HUD. Pillar 3: the other 12. None serves no pillar. No second in-match verb. Every reward reaches the map or the Collection.
- **3g:** no direct conflict. Collection, Lose overlay and wallet are consistently non-punishing. The only friction is "quick, punchy" against the W1 grind.
- **S1–S6:** as above. One blocker (SB1), three warnings.
