# Gate Check: Systems Design → Technical Setup (re-run)

**Date**: 2026-12-03 (re-run of the 2026-12-02 FAIL; for `production/gate-checks/2026-12-02-technical-setup.md`)
**Checked by**: gate-check skill, run read-only by a subagent. No repo file was written, `set-stage.sh` was not run, and no question was asked (they are listed at the end).
**Settings** (`resolve_config`): review_mode `lean` · workflow `standard` (rigor:standard) · qa.level `standard` · team.size `individual` · project.stage `Systems Design` · system_overrides none · performance.enforce `warn` (default) · testing.strict unset
**Gate file**: `.claude/skills/gate-check/references/gate-technical-setup.md`, `standard` reduction applied (MVP GDDs at the 5 standard sections + Formulas; cross-GDD review report → recommended). No per-system overrides, so no orphan-key check. This gate has no test or performance items.
**Context carried** (`docs/consistency-failures.md`): one entry, Input F6 variable name, Resolved. No recurring pattern in play.
**Baseline commit**: `0342dee` (working tree clean apart from the untracked `design/gdd/production/`).

## Verdict: CONCERNS

All three required items are met. The earlier blocker is cleared: Faction Collection & Unlocks now has a logged APPROVED review. Both directors returned a verdict: Technical Director READY, Producer CONCERNS. Two quality checks are still only partly met and nothing records the user accepting them: Q4 (dependencies bidirectional) and Q6 (no stale references). Q3 has three cross-review follow-ups still open (F3, F6, F9). Precedence FAIL > CONCERNS > NOT ASSESSED > PASS gives **CONCERNS**.

**The stage advances only if the user explicitly accepts the concerns listed below** (Section 6). Until then `project.stage` stays `Systems Design` and `production/stage.txt` (reads `Systems Design`) is not written.

## Required Artifacts: 3 of 3 met

| # | Criterion (standard tier) | Status | Evidence |
|---|---|---|---|
| A1 | Systems index exists, MVP systems enumerated | **Met** | `design/gdd/systems-index.md`: 29 systems; 20 at Priority `MVP` (rows 1–13, 15, 17, 21–24, 27), all with Status `Approved`. Header `:3` now reads "Approved (2026-12-02, user; all 20 MVP GDDs Approved after the … gate re-reviews)". Leftover: the Next Steps box "Review and approve this systems enumeration" (`:275`) is still unticked |
| A2 | All MVP GDDs exist and each passes `/design-review` | **Met** (was Not met) | All 20 exist (`gdd-structure-check.sh`). The last entry in every one of the 20 logs is `## Review — 2026-12-02 (gate re-review) — Verdict: APPROVED`, checked by a grep across `design/gdd/reviews/`. Faction Collection: NEEDS REVISION (2 blocking, fixed) and then APPROVED, `faction-collection-unlocks-review-log.md:34` and `:47`. No latest verdict is MAJOR REVISION NEEDED. Receipt check: for 19 GDDs the hash of the GDD's own file in its receipt matches `git hash-object` of the committed file (the TD checked this). Faction Collection's receipt (`:53–59`) hashes only the docs it names, not its own file. But Save & Progress's gate re-review receipt (`save-progress-review-log.md:288`) records `faction-collection-unlocks.md e2c0cee…`, which equals the committed file, so a 2026-12-02 reviewer read the current text. That read was as a neighbouring document, not as the subject of the review. Minor: see C4 |
| A3 | Cross-GDD review report (recommended at `standard`) | **Met** | `artifact-check.sh --phase systems-design`: `review-all-gdds` PRESENT count=3. Latest: `design/gdd/gdd-cross-review-2026-12-02.md`, `Focus: full` (`:6`), both passes ran |

`artifact-check.sh` NO_CHECK rows (3): `design-system` and `design-review` were checked by hand above (index Status column; review logs). `consistency-check` is optional and not required.

## Quality Checks

| # | Criterion | Status | Evidence |
|---|---|---|---|
| Q1 | Required sections present (standard: Overview, Detailed Rules, Edge Cases, Dependencies, Acceptance Criteria; Formulas for numeric rules); no MAJOR REVISION NEEDED | **Met** | `gdd-structure-check.sh`: all 20 have Overview, Detailed Rules, Formulas, Edge Cases, Dependencies and Acceptance Criteria PRESENT, with no PLACEHOLDER line. Player Fantasy is absent in 20 and Tuning Knobs in 18; both are optional at `standard` (advisory only) |
| Q2 | `/review-all-gdds` verdict not FAIL, not NOT ASSESSED, not a focus run | **Met, with caveat** | The report ran FAIL (`:14`). Both blocking items were fixed or decided, and the post-fix verification (`:248`) reads "State after the fixes: CONCERNS. No blocking item is known." Caveat, unchanged: the cross-review read Troop Marching & Clashes by search only, and match-layer Formulas, Edge Cases and ACs are "not assessed in this run" (`:26`, `:31`; F9). Partly offset since then: Troop Marching's own gate re-review was a full match-layer pass that re-derived the formulas (`troop-marching-clashes-review-log.md:164–170`, per the TD), and `architecture.md:16` read its Detailed Design and Formulas in full. Neither is a cross-GDD pass |
| Q3 | All flagged cross-GDD issues resolved or explicitly accepted | **Mostly met (CONCERNS)** (was Not met) | The 5 "needs a user choice" items are decided and applied in the GDDs. W7 is phase −1 (`troop-marching-clashes.md:113`, `touch-mouse-input.md:66`, AC-M46, AC40; `architecture.md` AD-7). W13 is one rule (`currencies-economy.md:254`). W2 is at 1,226 px (`rival-ai.md:282`, `:296`). I1 is one write (`save-progress.md:94`). I2 is `progress_updated` (`save-progress.md:79`). The 9 playtest warnings are resolved; spot-checked: `card_cost` halved (`entities.yaml:665`), `ai_ties_per_pass` 15 (`rival-ai.md:25`, `:32`). F1 is closed by the 20 re-reviews. **Still open, with no recorded acceptance**: F3 (stale Dependencies prose and the Dependency Map; see Q4 and Q6), F6 (Green Vale wording sweep; not re-checked here), and F9 (match-layer depth plus Phase 2's "not re-checked" list). **Record gap**: the report's own "Open list" (`gdd-cross-review-2026-12-02.md:183–205`) still shows W7, W13, W2, I1, I2 as "needs a user choice" and the 9 warnings as open. The decisions are recorded only in the GDDs, commit `0342dee`'s message, `architecture.md` and the gitignored `active.md` |
| Q4 | Dependencies mapped and bidirectionally consistent | **Partly met (CONCERNS)**, unchanged | Gap 1: `currencies-economy.md:57` depends on Unit Roster & Stats, but `unit-roster-stats.md` never names Currencies & Economy (grep "currenc": 0 hits). Gap 2: the index's Dependency Map contradicts its own table. `systems-index.md:139` lists Troop Generation under "Foundation Layer (no dependencies)", while row `:65` gives it Keep Levels and Campaign Level Data. This is F3. Effect is low: `architecture.md:149` and `:207` carry their own layer map and module ownership |
| Q5 | MVP priority tier defined | **Met** | `systems-index.md` "Priority Tiers": MVP = UAT build, UAT-1 13 + UAT-2 7 |
| Q6 | No stale GDD references flagged | **Not met (CONCERNS)**, unchanged | Stale status prose (F3) is still in place and was confirmed by grep. `unit-roster-stats.md:157` reads "pending review" (×3). `unit-cards-upgrades.md:214` reads "pending review". `level-state-match-flow.md:231` reads "the touched GDDs are In Review". `factions.md:167`, `faction-collection-unlocks.md:160`, `screen-flow-scene-manager.md:180` and `rope-links.md:250` carry "pending review" / "In Review" statuses. `currencies-economy.md:158` and `:334` read "in design". Headers and index cells: `faction-collection-unlocks.md:3` still says "Approved (lean re-review 2026-11-26 …)", the very claim the 2026-12-02 review found was never logged, and `:5` still says "Last Updated: 2026-11-25". Index row 24 says the same, and most index Status cells cite pre-2026-12-02 reviews. `architecture.md:761` (open question 7) still calls W13 and W2 "still open in design". These are all record and status leftovers. No stale *design decision* was found: the 20 re-reviews checked the decisions themselves |
| Q7 | (was F1) Approved GDDs edited after their last review | **Met** (was CONCERNS) | All 20 were re-reviewed after the changesets. Receipts match the committed files for 19 own-file hashes (TD's `git hash-object` check); for Faction Collection, see A2 |

## Director Panel Assessment

Panel width for `workflow: standard`: 2 (technical-director, producer). `review_mode: lean`, so the panel runs. Both returned.

**Technical Director: READY** (TD-PHASE-GATE, `technical-director` agent on Opus; was CONCERNS)
- All three steps on its 2026-12-02 minimal path are met or recorded. W7 is decided and written into both GDDs. Faction Collection has a logged APPROVED review. Its concerns 3–5 (phone budgets and the 600-pawn spike, first mobile export, engine-reference gaps) are recorded with owners and the ADRs they feed in `architecture.md:717–749` (P1–P4, U1–U17). `:40` puts every unverified API behind an adapter with a test fake.
- Earlier concerns: 1 W7 closed. 2 match-layer depth changed, risk reduced, F9 formally open (advisory: run a match-layer `/consistency-check` before ADR-0001 is Accepted). 3, 4 and 5 open and recorded as Technical Setup tasks. 6 F1 closed. 7 dependency data still open (F3; low effect). 8 I1 closed (ADR-0005).
- New minor items, none a condition. A: the Faction Collection header is stale and its receipt lacks an own-file hash. B: `architecture.md:761` is stale about W13 and W2; fix it at `/architecture-review`. C: whether the engine delivers a frame's input events before that frame's steps (`troop-marching-clashes.md:124`) is not in U1–U17; add it as U18 under P4 (low risk: the GDD's fallback is one step later). D: the heading "Technical Setup gate prerequisites" (`architecture.md:717`) reads as entry conditions. P1–P4 are Technical Setup work that blocks the Pre-Production gate and ADR acceptance, not this gate.
- Conditions it carries forward to record as accepted:
  - P1–P4 and U18 close before the ADRs that rely on them are Accepted.
  - F9 `/consistency-check` before ADR-0001 is Accepted (advisory).
  - F3 tidy-up (advisory).
  - The parallel-drafting conditions still stand: ADRs that depend on unverified APIs or the spike stay Proposed, and `project.stage` moves only through this gate.

**Producer: CONCERNS** (PR-PHASE-GATE, given in this run)
- Gate scope: every required artifact is present and reviewed. No sprint plan, milestone or epic is expected before Production (none exist: no `production/sprints/`, `milestones/` or `epics/`; 0 blocked stories). `team.size` is `individual`.
- Concern 1: **a hardware dependency is unscheduled.** The "minimum phone" is unnamed (`architecture.md:757`, open question 3, owner producer + user). It blocks P1 (budgets) and P2 (the 600-pawn spike), which in turn gate ADR-0001, ADR-0006 and ADR-0009. P3 (first Android export, no export templates installed, `commands.build` unset) must come before P2. This chain is the critical path of Technical Setup, so name the device first.
- Concern 2: **record debt in the gate's own quality items.** Q4 and Q6 are unchanged from the FAIL run and are not recorded as accepted. The fix is small: one game-designer pass over F3 and F6, about one session, which touches Approved docs and so falls under the user's "ask before touching approved docs" rule. Otherwise the user can accept them as carried risks.
- Concern 3: **the cross-review report's Open list does not record the decisions.** A later `/review-all-gdds` or reader would see W7, W13, W2, I1, I2 as undecided. Either append a "Decisions 2026-12-02 (later)" note or accept that the GDDs and commit `0342dee` are the record.
- Concern 4: **one open design choice feeds an early ADR.** The rope tap band is 80 px against the 96 px M1 target (`accessibility-requirements.md:154`). Changing it changes ADR-0007's hit-test provider contract, so decide it before ADR-0007 is written.
- Concern 5 (housekeeping, unchanged): the untracked `design/gdd/production/session-logs/` (4 files) is still the only `git status` entry. It looks like a misplaced session-log write; tidy or ignore it.
- No deadline is set for UAT-1 or UAT-2, so scope pressure is low. Technical Setup's work is listed and ordered in `architecture.md` (§ Required ADRs, P1–P4, open questions 1–8).

Panel: 2 of 4 (`workflow: standard`, from `rigor:standard`). The Creative and Art perspectives were not consulted. Raise `modes.rigor` to `full` for the complete panel.

## Blockers

None. The verdict is CONCERNS, not FAIL. No check is NOT ASSESSED, and both directors the tier called for returned.

Earlier blockers, checked against the repo:
1. ~~Faction Collection & Unlocks has no passing `/design-review` on record~~ → **cleared**. The log has NEEDS REVISION and then APPROVED on 2026-12-02 (`faction-collection-unlocks-review-log.md:34`, `:47`). Residue: header `:3` and `:5`, and index row 24, still cite the 2026-11-26 claim (C4).
2. ~~NOT ASSESSED: Technical Director did not run~~ → **cleared**. TD-PHASE-GATE returned READY.

## Concerns (the ones to accept, or fix, before the stage moves)

1. **Q4 dependency gaps (F3).** `unit-roster-stats.md` Dependencies lacks Currencies & Economy. The `systems-index.md` Dependency Map (`:133–182`) contradicts its own table. Fix: add the back-reference and rebuild the Dependency Map from the table. Or accept: the architecture takes its module graph from the table and the GDD Dependencies, as the TD advised.
2. **Q6 stale status prose (F3, F6).** The "pending review" / "In Review" / "in design" lines listed in Q6, plus the Green Vale wording sweep (F6, not re-checked here). Fix in one game-designer pass, or accept as record-only.
3. **Q3 remaining follow-up F9 (match-layer cross-GDD depth).** Advisory by both directors: a match-layer `/consistency-check` before ADR-0001 is Accepted.
4. **Faction Collection record residue.** Header `:3` and `:5` and index row 24 still cite the unlogged 2026-11-26 re-review. The 2026-12-02 receipt has no own-file hash; Save's receipt corroborates the current text. Fix the header and index cell to cite the 2026-12-02 entry, and stamp an own-file hash on the next touch.
5. **The cross-review Open list is not updated** with the 2026-12-02 decisions (`gdd-cross-review-2026-12-02.md:183–205`). The same applies to `architecture.md:761` (fix at `/architecture-review`).
6. **Technical Setup's critical path** (TD concerns 3–5, recorded, not conditions of this gate): P1 budgets with the minimum phone named, P3 first Android export, P2 600-pawn spike, and P4 engine checks U1–U17 plus U18 (frame input before that frame's steps). Relabel `architecture.md:717` as Technical Setup tasks that block Pre-Production, not entry prerequisites.
7. **Open user decision feeding ADR-0007**: the 80 px rope tap band against the 96 px M1 target.
8. **Known and user-accepted (listed for the record)**: the registry has no range for `ai_min_send` (`entities.yaml:1245–1253`; the GDD gives 0–60, `rival-ai.md:208`). The recommended items from the 20 re-reviews are logged and deliberately not applied (the user's review-cost rule, 2026-12-02). The behaviour of the "progress updated" box during a resumed sequence is covered by the Screen Flow rule (frozen while `message_pending()`).
9. Housekeeping: untracked `design/gdd/production/session-logs/`. Systems index Next Steps `:275` is unticked.

Minimal path to PASS: (a) fix or explicitly accept items 1–2 (Q4 and Q6) and item 3 (F9). With those accepted rather than fixed, the verdict stays CONCERNS and advances on the user's explicit acceptance. With F3 and F6 fixed and F9 run clean, a re-run could reach PASS, since both directors would then be READY. The producer's concern 1 is a Technical Setup scheduling item and does not stop the stage moving.

## Questions the skill would put to the user (not asked, per the brief)

1. **(Section 6)** Advance to Technical Setup accepting the concerns above, especially Q4, Q6 and F9 as carried risks with the named owners? Answering yes records them under "Accepted Risks" with today's date; then `set-stage.sh` writes `project.stage: Technical Setup` and `production/stage.txt`.
2. Fix F3 and F6 (Dependency Map, the Unit Roster back-reference, stale status prose, the Faction Collection header and index row 24) before advancing, or carry them? These are edits to Approved docs, so under your rule they need your go-ahead.
3. Run the match-layer `/consistency-check` (F9) now, or accept it as advisory before ADR-0001 is Accepted?
4. Which physical phone is the "minimum phone" for P1 and the spike (`architecture.md:757`)?
5. Do you confirm P1–P4 are Technical Setup exit items (blocking Pre-Production and ADR acceptance), not entry prerequisites? If so, rename the heading at `architecture.md:717` and add U18.
6. Rope tap band: keep 80 px as a documented exception to M1's 96 px, or raise it? Decide before ADR-0007.
7. Append the 2026-12-02 decisions to the cross-review report's Open list, or let the GDDs and commit `0342dee` stand as the record?
8. Remove or ignore the untracked `design/gdd/production/session-logs/`?
9. (Collaborative Protocol) "May I write this gate check report to `production/gate-checks/2026-12-02-technical-setup.md`?"

Section 7's next-step menu is for PASS and is not offered. Follow-ups that apply: `/consistency-check` (match layer), a game-designer F3/F6 tidy-up, then `/architecture-review` of `docs/architecture/architecture.md` and `/architecture-decision` for ADR-0001…0007 once in Technical Setup.

## Chain-of-Verification (CONCERNS draft)

1. *Could any concern be raised to a blocker?* No. The gate's required items are all met. Q4 and Q6 are quality checks the previous run also held at CONCERNS. The cross-review's post-fix state records 0 blocking. [TOOL ACTION: grep of the last `## ` heading in all 20 review logs; every one ends in a 2026-12-02 gate re-review APPROVED.]
2. *Does a concern compound over time?* F3 does if ADRs cite the Dependency Map, but `architecture.md` uses its own layer map (`:149`, `:207`). F9 compounds if ADR-0001 is Accepted without it, which is why it is tied to that point.
3. *Did I soften a FAIL into a CONCERN?* I checked the old blocker directly. [TOOL ACTION: re-read `faction-collection-unlocks-review-log.md:30–59`; APPROVED is present. The own-file hash is missing, but `save-progress-review-log.md:288` hashes the current file, confirmed by `git hash-object` = `e2c0cee…`.] The review record now exists, so a FAIL is not warranted.
4. *Unchecked artifacts that could reveal blockers?* I spot-read the W7 phase table (`troop-marching-clashes.md:111–116`), the `card_cost` registry note, `ai_ties_per_pass`, the index MVP rows (all Approved) and `architecture.md:711–763`. F6 (Green Vale wording) was not re-checked; it is listed as open rather than passed.
5. *Do the concerns together block?* No. They are record and status hygiene plus Technical Setup work that is already planned. None changes a contract the architecture consumes (the TD's judgement, confirmed by the 20 re-reviews).

Chain-of-Verification: 5 questions checked (3 by tool), verdict unchanged (CONCERNS).

## User decision — 2026-12-03

The user accepted the CONCERNS above and approved advancing the stage to **Technical Setup** (`bash .claude/scripts/set-stage.sh "Technical Setup"`, run by session 53). Accepted, carried into Technical Setup: stale "pending review" / "In Review" wording in about 8 GDDs and the Faction Collection header / index row 24 (one text-only batch later, no re-reviews); the Unit Roster → Currencies back-reference and the index Dependency Map vs its table; naming the minimum phone (unblocks P1 budgets and the P2 600-pawn spike); the match-layer consistency pass before ADR-0001 is Accepted (F9); the 80 px rope tap band vs M1 96 px before ADR-0007; the registry entry for `ai_min_send` (0-60, in the Rival AI GDD).
