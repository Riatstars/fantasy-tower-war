# Review Log: Rival AI

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer subagent per GDD, batch review of all 13 UAT-1 GDDs)
Blocking items: 6 | Recommended: 8 (logged; full report lists more)
Summary: Structurally complete with correct worked arithmetic, but the headline stall breaker cannot attack player keeps of 56+ troops (two full sides never fight) and needs ~180 s to reach full strength. Also: cut/retie churn, a self-contradictory F5 sentence, unspecified RNG draw order, and a seed contract that contradicts Campaign Level Data.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rule 8 / F3: stall breaker cannot attack keeps >= 56 troops or within 4 of rival; standoffs possible (contradicts Level State OQ1)
- [BLOCKING] Formulas F4: stall breaker reaches full strength only at ~180 s; inert inside 2–3 min levels
- [BLOCKING] Formulas F5: cut_outgrown and counter case cut and re-tie every think interval
- [BLOCKING] Formulas F5 prose: relieve_ratio 0 sentence contradicts itself
- [BLOCKING] Determinism / AC2 / AC21: candidate iteration and rng() draw order, first interval draw time unspecified
- [BLOCKING] Dependencies: rival_seed fallback and per-attempt seed contradict Campaign Level Data B4/Rule 6; AC22 vs AC21 citation
- [RECOMMENDED] Formulas F1: safe interval floor stated as 1 s and 2 s; warning on wrong quantity
- [RECOMMENDED] Formulas F1: floor is 5 steps not 4; rounding rule unstated
- [RECOMMENDED] Formulas F5: cut_relieved at threat 0 never fires (< vs <=)
- [RECOMMENDED] Core Rule 5: rope_min_age > vs >=; boundary AC missing
- [RECOMMENDED] Formulas F2: enemy_of unused
- [RECOMMENDED] Game Feel: 'only nearly empty keeps get hit' holds only under ~10 troops
- [RECOMMENDED] Formulas: counter case ignores aggro; state intent
- [RECOMMENDED] Dependencies / registry: stale text; think_interval and target_score ranges wrong
Reviewed-Content-Hash: design/gdd/rival-ai.md e0e287ad97d596b9b8d052cda2223f92ac34b7b2
Reviewed-Content-Hash: design/registry/entities.yaml b7664dbf04df5012d7e1f5b7b57847ac142c8b18
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md b9ec7dd07d6d43c3e9abb1208bac711ad23ae758
Reviewed-Content-Hash: design/gdd/systems-index.md 54c5d0974e9b80218fa4082ceb37e11bdc86e243
Reviewed-Content-Hash: design/game-brief.md 7d90b94906b28807d72b86ade5f754d9a7c62b75
Reviewed-Content-Hash: design/gdd/troop-generation.md d2ba2132b296666c69bd0b6d907fd2cefcb86807
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 9975a503dc7d44abe22ef17ff94d0493e64a9c3b
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md de1ed35ff80383c98c2c10d44ca5e85879e374cd
Reviewed-Content-Hash: design/gdd/save-progress.md 3b92d24ced6af243a993988b6efce966e26168eb
Reviewed-Content-Hash: design/gdd/keep-levels.md 433e135e0ec091348cab95776797287a08b45452
Reviewed-Content-Hash: design/gdd/rope-links.md b1365d0079062d78e6df7717049529eed24684ce
Reviewed-Content-Hash: design/gdd/troop-marching-clashes.md 87568f6fda3fd88a5ebb4037f76a1452d059af2f
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 0afcc7e7fd677decb4695e9ce54e31cc2b507482
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 7567d1fa919a440208355e083ec8ce685b34a552
Reviewed-Content-Hash: design/gdd/world-map-regions.md e1b4c51ac0ba108f25b3fcb5d35e6bddbae0aada
Reviewed-Content-Hash: design/gdd/level-hud.md c0946163f4a8610ac9cedcba8d8ad342997ba759
Reviewed-Content-Hash: design/gdd/menus-screens.md 2ff1faab335ff570b4796954f02788d5649c17f0

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer subagent per GDD, batch re-review of all 13 UAT-1 GDDs after the cross-doc cluster fixes)
Blocking items: 3 | Recommended: 11 (logged; full report lists more)
Summary: Draw order and the seed contract are resolved and consistent with Campaign Level Data. Still open: the stall breaker cannot attack player keeps of 56+ troops, and the counter case re-ties ropes cut_outgrown just cut; new: its global divisor knobs have no bad-data rule and the boundary check wrongly says F3 has no division.
Prior verdict resolved: Partly (2 resolved, 2 open, 2 downgraded to recommended by this reviewer)
Findings:
- [BLOCKING] Rule 8 / F3: stall breaker cannot attack keeps >= 56 troops; 'no standoff' false; Level State OQ1 closed on it (prior)
- [BLOCKING] F3 counter case + F5 cut_outgrown: cut and re-tie every think interval (prior)
- [BLOCKING] Boundary check / F3 / F4 vs bad-data policy: dist_scale, stall_time, ai_think_scale, jitter have no clamp or reject; 'F3 has no division' is false
- [RECOMMENDED] F4 ~180 s ramp (downgraded from blocking: decided tuning)
- [RECOMMENDED] F5 relieve_ratio 0 prose (downgraded from blocking)
- [RECOMMENDED] Rule 5 > vs >=; rope age interface; Rule 4 ties take effect on this step
- [RECOMMENDED] F1 floor 5 steps; safe floor 1 s vs 2 s
- [RECOMMENDED] Edge case 'no rival keep' vs States; F2 enemy_of unused
- [RECOMMENDED] Registry think_interval and target_score ranges stale
- [RECOMMENDED] Dependencies stale; Game Feel claim
- [RECOMMENDED] AC3/AC8/AC19/AC21b/AC22 rewrites
Revisions applied 2026-11-22 (user-approved, cross-document round 2): Rule 4 cut and tie timing; anti-churn guards: no re-tie of a rope cut in the same pass, counter case skips an outgrown target (blocker resolved; AC17b); tuning-file knobs clamp at app start and the false 'F3 has no division' line fixed (blocker resolved). Stall-breaker attack gate still open, pending a player decision. Status stays Needs Revision pending the per-document blockers.
Reviewed-Content-Hash: design/gdd/rival-ai.md 8f0066ad441e1b50a073383b5333d6785646140e
Reviewed-Content-Hash: design/registry/entities.yaml 7c078a61a2fe209d71cee39822db4cfe17d257ff
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md b9ec7dd07d6d43c3e9abb1208bac711ad23ae758
Reviewed-Content-Hash: design/gdd/systems-index.md 51f7eff69a32aa0925544e25a07136f03d38cbdc
Reviewed-Content-Hash: design/game-brief.md 7d90b94906b28807d72b86ade5f754d9a7c62b75
Reviewed-Content-Hash: design/gdd/keep-levels.md 433e135e0ec091348cab95776797287a08b45452
Reviewed-Content-Hash: design/gdd/troop-generation.md d2ba2132b296666c69bd0b6d907fd2cefcb86807
Reviewed-Content-Hash: design/gdd/save-progress.md 3b92d24ced6af243a993988b6efce966e26168eb
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md c8b26b4e46cf9a8ba069ffc75f27449a55b95cfb
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md d453343269b2416d6cbd716a7007db31148516c7
Reviewed-Content-Hash: design/gdd/rope-links.md c06a1b8927af3ccfef88c465d044bf401ea36e4a
Reviewed-Content-Hash: design/gdd/troop-marching-clashes.md 04ae0014fd6dd5849c0bfe1429a938a42ff32a0b
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 8da5b7c5570dba901a2a6e35f3df86e916ff7356
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 696e3c5a30618c724a9e8ae08d1de9296edd3f96
Reviewed-Content-Hash: design/gdd/world-map-regions.md e1b4c51ac0ba108f25b3fcb5d35e6bddbae0aada
Reviewed-Content-Hash: design/gdd/level-hud.md c0946163f4a8610ac9cedcba8d8ad342997ba759
Reviewed-Content-Hash: design/gdd/menus-screens.md c20ff536a7a8e07072c2e2602fecb9c1318a740e

## Revision — 2026-11-22 (cross-GDD review X6, user-approved)
Stall-breaker attack gate resolved (option B, stall-term score): F3 attack test is now `aggro_eff = 1 or t.troops < troop_cap × aggro_eff²`; attack penalty scaled by `1 − stall_share`; F4 adds `stall_share = min(1, stall_periods / stall_full)` (`stall_full` 4). A full stall (180 s at level 1) makes any player keep in rope range score ≥ 11.7. Removed `ai_min_send`, `attack_margin`, `cut_outgrown` / `cut_margin` and the second anti-churn guard. AC9, AC10, AC15, AC16, AC17b rewritten; AC24 added; Open Question 4 closed; gv-05 balance note added to Open Question 1. Registry: `target_score`, `aggro_eff` revised, `ai_min_send` deprecated. Troop Generation now names `troop_cap` as read by Rival AI. Status In Review, pending re-review.

## Revision — 2026-11-22 (cross-GDD review round 2)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 2): X6 reworked to a hybrid gate: outside a stall the prototype test (k.troops x aggro_eff > t.troops + attack_margin), ai_min_send and cut_outgrown are restored; the stall adds t.troops < (troop_cap + 1) x stall_share, cut_outgrown is suspended while it holds, and a player keep that is both a counter and attack target takes the higher score (H1, H2, P4-W2, P4-W4). Rule 1 adds the shared blocked refusal (H3); rule 10 and Open Question 7 accept the no-feeding asymmetry (H5); AC23 adds a gv-05 readability question (H7); AC19 cites Rope Links F2 (A2); Dependencies merged and statuses updated (A3); defensive slots edge case (A8). AC9, AC10, AC15, AC17b restored and extended, AC17c and AC24 added. Status In Review, pending re-review.

## Revision — 2026-11-22 (cross-GDD review round 3)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 3): re-captures (a keep that changed owner less than stall_time before) no longer reset the stall breaker, via last_flip(keep) (R3H2; rule 8, F4, AC20); cut_outgrown exempts counter ropes, so the second churn guard holds by construction (R3A1; rule 5, F5, Edge, AC15, AC17b); the big-keep slot lock is accepted and documented (R3H1; Edge, AC15); the full-stall guarantee names the ai_min_send and blocked filters (R3A4/R3H4; rule 8, AC9); 15/30/45 or fewer wording (R3-I1); blocking_keep cited as Rope Links F6 (R3A7); AC4 counts frames while Armed (R3A9). Status In Review, pending re-review.

## Revision — 2026-11-22 (cross-GDD review round 4)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 4): defend case requires threat >= relieve_ratio x troops, so a relieved rope is not re-tied on the next pass (R3A5; F3, AC17c); guarantee sentence names the ai_min_send and blocked filters (R3A4); F4 output range wording covers a first capture (R4A4); the slow stall loophole is accepted and documented (R4H1, R4A3; rule 8, Game Feel, AC20 boundary at 45 s, Open Question 8). Status In Review, pending re-review.

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; session my-game-tower-war-39, third pass)
Blocking items: 0 | Recommended: 8
Summary: Both prior blockers are resolved (clamp-at-app-start bad-data policy; hybrid stall gate). Stall-gate thresholds, the X6 guarantee (7.3 / 11.7) and AC1, AC2, AC6, AC9, AC13, AC15, AC16 and AC24 all recompute. One registry range was stale and was fixed by session 7a; after this review the F1 Output Range gained one sentence stating the 3,600-step maximum (user-approved), so the stamped hash includes that edit.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] F5 / AC14: rope `age` has no provider; agreed with 7a that Rope Links records the tie step and exposes age
- [RECOMMENDED] Registry think_interval range was [4, 2160]; the maximum is 3,600 steps (fixed in the registry by 7a; F1 sentence added)
- [RECOMMENDED] Boundary check and Edge Cases: the X6 safe-range check hardcodes 0.8 (stall_boost × stall_full at baseline only)
- [RECOMMENDED] F2: `enemy_of` text covers player and neutral keeps, which nothing reads; trim to rival keeps
- [RECOMMENDED] Safe floor for the think interval is stated three ways (1 s, 2 s, think under 1 s)
- [RECOMMENDED] AC19 "sends its first pawn from S" vs rule 4 "sends nothing on this step"
- [RECOMMENDED] Cross-References: Level State "Core Rules 2, 4, 9, 11" cites rule 9 (Quit); likely rule 1
- [RECOMMENDED] No performance note (add a budget line)
Reviewed-Content-Hash: design/gdd/rival-ai.md af05107644367237afaf937104b63bc600160cb1
Reviewed-Content-Hash: design/registry/entities.yaml 167b97a34b6523bffa93706905c8f17c8bb70997
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/rope-links.md 7b5d310afb0be438c29a5e751b897a9e25afbf6a
Reviewed-Content-Hash: design/gdd/troop-marching-clashes.md a07a7f4075c2cd1f812e6e1c181dda20600171a3
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 278b4a5562e3058864875073434324c5881885aa
Reviewed-Content-Hash: design/gdd/troop-generation.md d6b7a6dcaa86139d694f9ec483d0d3d2e4c04d5e
Reviewed-Content-Hash: design/gdd/keep-levels.md 3ca233dfd0a4a7dae40864251feb45ad8d925fd5
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 9ae28ab7df06f5a9268a3971f228afb17f33cace
Reviewed-Content-Hash: design/gdd/game-concept.md 5f59d626512352792d034532184266656d283cde

## Revision — 2026-12-02, after /review-all-gdds (no verdict change: Approved)
Edits from design/gdd/gdd-cross-review-2026-12-02.md, all user-approved: the scenario fixes (a queued save error withdrawn after a later successful save; Save rule 10 checks after the last migration step; World Map sequences freeze in background) and mechanical consistency fixes (140 edits), and the Green Vale split (region 1 Green Vale = gv-01-03, region 2 Forest = gv-04-05; 109 edits) where they touch this document. Both changesets were verified by focused Fable checks (verdicts and the three fixes they asked for in that report, "Post-fix verification").
Receipt note: not re-stamped; the file changed after its last review, so the next /design-review runs in full.

## Review — 2026-12-02 (gate re-review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 2 (fixed) | Recommended: 9 (logged, not applied: user's review-cost rule 2026-12-02)
Prior verdict resolved: Yes
Summary: Full lean re-review for the Systems Design → Technical Setup gate (session 53, Opus reviewer) after the 2026-12-02 changesets (Green Vale split, scenario and consistency fixes, the gate decisions, the playtest-warning resolutions). APPROVED after the AC13 fixture (exactly 1,226 px) and the ai_min_send range 0-60 (user decision 2026-12-02; registry entry deferred), confirmed by an Opus check. Full report kept in session 53 scratchpad gate-reviews/rival-ai.md.
Reviewed-Content-Hash: design/gdd/rival-ai.md ec6cfe8b859b85df010224228054d52c3d40e42f
Reviewed-Content-Hash: design/gdd/reviews/rival-ai-review-log.md aea3b01e637a5be0d4732174c9cdcf44922bf25f
Reviewed-Content-Hash: design/registry/entities.yaml f20897fabc755187e44f01ca4ec1466c697fd6af
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 799699289915e7608d6d1fbaa8a9c1031dc0a8de
Reviewed-Content-Hash: design/gdd/rope-links.md 3c196303951bfe876d4d499e592b8dcdd00bb12a
Reviewed-Content-Hash: design/gdd/troop-marching-clashes.md c4ad9c1fa80b3697cb0231cd006e24f6592ff5ff
Reviewed-Content-Hash: design/gdd/keep-levels.md 78becb34f7b0a22a0e1c30c7b7231c30a2983241
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 9b7f6f4177584eac09b0d7e27d02f7ef558436cc
Reviewed-Content-Hash: design/gdd/troop-generation.md 03e7c415500e4d24732c8fbc39df78e172536739
Reviewed-Content-Hash: design/gdd/game-concept.md 936cf985fc96e306679c0fef7894f898eb4f728c
Reviewed-Content-Hash: design/gdd/systems-index.md c9b75f5a78bf26c4c4dd758f1314263a77f167ef
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-02.md 6d588084b96679424e212eea9764e7dfc7063997
