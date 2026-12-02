# Review Log: Menus & Screens

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer subagent per GDD, batch review of all 13 UAT-1 GDDs)
Blocking items: 3 | Recommended: 8 (logged; full report lists more)
Summary: Structurally complete with solid art-bible and Screen Flow alignment and no registry value conflicts. F1 mislabels every win that follows an earlier loss ('New best!' instead of 'First clear!') because Save counts losses in plays; ties also count as 'New best!', and the Win overlay star row contradicts Level State.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formulas F1 / AC1 / AC2: plays counts losses, so a win after a loss shows 'New best!' not 'First clear!'; needs pre-merge was_beaten / previous_best
- [BLOCKING] Formulas F1: tie t = best shows 'New best!'; untestable and misleading
- [BLOCKING] Core Rule 4 / AC6: empty star row contradicts Level State's one-star statement
- [RECOMMENDED] Formulas F3: float tenths formatting; t < 0 guard
- [RECOMMENDED] Core Rules: Pause key as Resume not in Screen Flow
- [RECOMMENDED] Core Rule 11: panel placement not implementable
- [RECOMMENDED] Core Rules: World Map primary when Next level absent
- [RECOMMENDED] UI: min_font_px 18 check vs accessibility and HUD
- [RECOMMENDED] Tuning Knobs: missing; register constants; cover colour vs art bible
- [RECOMMENDED] Dependencies: stale statuses in other GDDs and line 152
- [RECOMMENDED] Acceptance Criteria: AC13/AC14/AC15 rewrites; several rules lack ACs
Reviewed-Content-Hash: design/gdd/menus-screens.md 2ff1faab335ff570b4796954f02788d5649c17f0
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
Reviewed-Content-Hash: design/gdd/rival-ai.md e0e287ad97d596b9b8d052cda2223f92ac34b7b2
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 7567d1fa919a440208355e083ec8ce685b34a552
Reviewed-Content-Hash: design/gdd/world-map-regions.md e1b4c51ac0ba108f25b3fcb5d35e6bddbae0aada
Reviewed-Content-Hash: design/gdd/level-hud.md c0946163f4a8610ac9cedcba8d8ad342997ba759

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer subagent per GDD, batch re-review of all 13 UAT-1 GDDs after the cross-doc cluster fixes)
Blocking items: 2 | Recommended: 9 (logged; full report lists more)
Summary: All three prior blockers are resolved by the single Clear! form and the empty star slot, applied consistently. New: the Win overlay's best time has no stated read path, and the Pause key as Resume contradicts Screen Flow's table.
Prior verdict resolved: Yes (prior blocking items resolved)
Findings:
- [BLOCKING] Rule 12 vs F1 / Interactions: read path for the stored best undefined (never calls Save; not in the record)
- [BLOCKING] Rule 3: Pause key as Resume not in Screen Flow's table (escalated from recommended)
- [RECOMMENDED] Rule 7: load-failure text undefined
- [RECOMMENDED] World Map button primary when Next level absent
- [RECOMMENDED] F3 integer tenths; t < 0 guard
- [RECOMMENDED] Level HUD missing from Dependencies
- [RECOMMENDED] Stale statuses and line 150
- [RECOMMENDED] Coverage claim false (rules 5, 7, 8)
- [RECOMMENDED] Tuning Knobs: register panel_max_w, min_font_px; Hard vs Soft with Level State
- [RECOMMENDED] AC6/AC12/AC13/AC15 rewrites; best_time_label output_range [0,0] meaningless
Revisions applied 2026-11-22 (user-approved, cross-document round 2): Best time read through Save's best_time(level_id) (Rule 12, F1, Save row; blocker resolved); P in Pause now in Screen Flow's table (blocker resolved); F2 hides Next level on a region's last level (AC3, registry); strings data file, Localization after UAT (rule 10, edge case, dependencies). Status stays Needs Revision pending the per-document blockers.
Reviewed-Content-Hash: design/gdd/menus-screens.md c20ff536a7a8e07072c2e2602fecb9c1318a740e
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
Reviewed-Content-Hash: design/gdd/rival-ai.md 8f0066ad441e1b50a073383b5333d6785646140e
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 696e3c5a30618c724a9e8ae08d1de9296edd3f96
Reviewed-Content-Hash: design/gdd/world-map-regions.md e1b4c51ac0ba108f25b3fcb5d35e6bddbae0aada
Reviewed-Content-Hash: design/gdd/level-hud.md c0946163f4a8610ac9cedcba8d8ad342997ba759

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; session my-game-tower-war-39, third pass)
Blocking items: 0 | Recommended: 5
Summary: Both prior blockers are resolved (the best time is read through Save's `best_time(level_id)`; the Pause key as Resume is in Screen Flow's table). Registered values, the D + 90 overlay timing, the dims and the Back and Resume behaviour all agree with Screen Flow, Level State, Save and the art bible. F3's tenths derivation is the one real precision gap.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] F3: define on integer tenths (n = round(t × 10)); the naive float form gives "3:05.2" for 185.3; clamp t below 0; add a 0.3 or 70.1 case
- [RECOMMENDED] Dependencies: Level HUD is missing (rule 11 and Edge Cases constrain the Pause panel against it); Level HUD's own row says "none"
- [RECOMMENDED] Timings and layout: `min_font_px` (18) is used in Edge Cases but is not tabled or registered
- [RECOMMENDED] AC15: "highest-contrast element" is judged by eye; give a measure
- [RECOMMENDED] Edits list: check that item 6 (production/task-list.md) exists, or drop it
Reviewed-Content-Hash: design/gdd/menus-screens.md 05010ff2c1d492878daf78bee5d902fdaf396835
Reviewed-Content-Hash: design/registry/entities.yaml 167b97a34b6523bffa93706905c8f17c8bb70997
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 1f1b7a1eb5fa8a8cad69fa819d6f37b1ab382118
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 278b4a5562e3058864875073434324c5881885aa
Reviewed-Content-Hash: design/gdd/save-progress.md 4fae9c32ae275a32e5f32897582a798247ffe4ac
Reviewed-Content-Hash: design/gdd/world-map-regions.md 2195ae16b3c46c9b0b8a432d9c329c29c266f297
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 9ae28ab7df06f5a9268a3971f228afb17f33cace
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md ae3160009d7bceb2d0857fcdaf7236602ed146c8
Reviewed-Content-Hash: design/gdd/level-hud.md 7cfd316d24c5f36fa273a5aa2d0e3535b4019c93
Reviewed-Content-Hash: design/art/art-bible.md 4f1539e1dd7e942c345b39861830a39fe77ba283

## Review — 2026-11-29 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; review run on a Fable game-designer agent, session my-game-tower-war-c7)
Blocking items: 1 | Recommended: 10
Summary: Re-review after /review-all-gdds 2026-11-26 (C2) and the reward-chain changeset of 2026-11-29. C2 is resolved: rule 4, rule 12, the Stars row and AC18 match Stars & Rewards' `win_report()` on source, goal order, the four look names, the no-time-goal case, one gold line, no diamond line and the UAT-1 fallback; no new contradiction with Level State, Save, World Map, Currencies or Collection & Upgrade Screens. One shared gap blocked: "a goal this attempt met shown as met" had no look, no rule and no test, and the keeps-lost line was undefined for a held `clean`. Revised the same day (user-approved): four looks only (new F4 star look, F5 reward lines), plus all 10 recommendations; Stars & Rewards wording sent to the session holding it.
Prior verdict resolved: Partly (C2 yes; of the 2026-11-22 recommendations, F3 done in the GDD, task-list moot, Level HUD dependency, `min_font_px` and AC15 still open until this revision)
Findings:
- [BLOCKING] Rule 4 / AC18: "shown as met even when already held" has no fifth look; AC18 expects held-and-met and held-and-not-met to draw the same; keeps-lost line undefined for a held `clean` (fixed: four looks only, F4, F5, AC18 cases)
- [RECOMMENDED] Rule 12 / AC18: the "calls only" list omits Campaign Level Data lookups; "that getter" lost its referent (fixed)
- [RECOMMENDED] Rule 4: when `win_report()` is read, and an empty or absent report (fixed: read once on open, edge cases)
- [RECOMMENDED] Rule 4 / F5: gold line wording, zero cases, number format, `balance_cap`; where `star_time` sits (fixed: F5)
- [RECOMMENDED] Header / Dependencies: stale status and dates; Level HUD, Faction Collection & Unlocks, Collection & Upgrade Screens missing; bidirectional check stale; index row 13 lacks Stars (fixed)
- [RECOMMENDED] Registry: `time_format` still the float form; F3 negative `t`; `min_font_px` not tabled or registered (fixed)
- [RECOMMENDED] Rule 11: splash sentence contradicts the art bible, World Map and Collection (third time logged; fixed)
- [RECOMMENDED] Visual/Audio: star fill and gold count-up have no timing or input rule (fixed: `star_fill_time`, `gold_count_time`, AC19)
- [RECOMMENDED] AC6: second clause loose (fixed)
- [RECOMMENDED] AC15: judged by eye (fixed: contrast ratios)
- [RECOMMENDED] Edge cases: a held `time` on a level that later has no `star_time` (fixed: held wins, F4)
Notes: the target and registry stamps below are rebuilt copies of the bytes as reviewed (the revision was applied after the review; rebuilt menus-screens.md is 36,709 bytes, the reviewed size); the other files are stamped as they stood when this entry was written.
Reviewed-Content-Hash: design/gdd/menus-screens.md f3c59677b533c2f075cd7908b655373c014a7db1
Reviewed-Content-Hash: design/registry/entities.yaml c4d2d81c1a4e6111d3effd55c48073ed30a18838
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/stars-rewards.md d68e02387dd25cb10e59979e6563b80084a01be3
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md ddff5db2a4a6a372b09ea5763d6ac22d992e43b2
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 18ace6decf10af0df7576ac8398e874d435b9b87
Reviewed-Content-Hash: design/gdd/save-progress.md 40a7b531da799908f59e8d1d204cd7e495f1cc90
Reviewed-Content-Hash: design/gdd/world-map-regions.md a783eaa461727bde1c147ff79f06a51390bf1253
Reviewed-Content-Hash: design/gdd/currencies-economy.md d8e3e9ac98217cda1dd46c6faf1e36dd34315680
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md a5f3d0cd30cfb02e62156dbbce92f60f07012c9f
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 5918734c168b2dc864898a96c74e8c20ea9d1698
Reviewed-Content-Hash: design/gdd/campaign-level-data.md bebcb032b99be10cc46b6249f5c71444ed208aca
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md 05a780ed0f2cae84a413e0a0502e50e4b2a13475
Reviewed-Content-Hash: design/gdd/level-hud.md 3dab75f45bb02b94181989b121b60885218cd977
Reviewed-Content-Hash: design/gdd/systems-index.md d26c708e4a7ec78864616a17ac833afbf0ca11e3
Reviewed-Content-Hash: design/gdd/game-concept.md 936cf985fc96e306679c0fef7894f898eb4f728c
Reviewed-Content-Hash: design/art/art-bible.md 4f1539e1dd7e942c345b39861830a39fe77ba283
Reviewed-Content-Hash: design/ux/world-map.md 46ab9a55122dcdc64a7fc56a82ddf63dc6e6cc8c
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-26.md 2fc82b5cef9b1df49a905422e4b1147e4628e88f

## Review — 2026-11-29 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 7
Prior verdict resolved: Yes
Summary: Re-review (session 53, Fable ux-designer agent). The prior blocker (four star looks only, F4, AC19) and the 10 applied items hold; registry values and ranges match; no rule conflict with the nine named GDDs. Full report kept in session 53 scratchpad design-reviews/menus-screens.md.
- [RECOMMENDED] Rule 4 / AC19: when the star fill starts is unstated, and no AC checks star_fill_time or gold_count_time
- [RECOMMENDED] Edits list: add an edit for Screen Flow l.230 / l.233 (applied 2026-11-29 by session 53, user-approved)
- [RECOMMENDED] Level HUD dependency is one-directional (its Interactions row says none; its "Depended on by" omits Menus)
- [RECOMMENDED] Rule 11 "the strength bar's row" vs "the strip" (l.62, 162, 183): neither measurable nor tested
- [RECOMMENDED] Dependencies: stale World Map status; edit 9 not marked applied; Stars & Rewards rows l.75, l.186 omit two lines
- [RECOMMENDED] Registry referenced_by for star_fill_time and gold_count_time lacks stars-rewards.md
- [RECOMMENDED] Currencies & Economy (gold number format) missing from Dependencies and Interactions; no AC for the thousands format
Receipt note: screen-flow-scene-manager.md is stamped after the l.230 / l.233 wording fix this review recommended (applied while it ran); all other files as they stood minutes after the review.
Reviewed-Content-Hash: design/gdd/menus-screens.md d7b82413eb8870b2a3d433b12b045fec171aa09e
Reviewed-Content-Hash: design/registry/entities.yaml 56f55fcee9ad89bc98d22209db730717ff36170d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md bfc1801b73d360524a93f7f0e995fb88d4b4cdaf
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md ddff5db2a4a6a372b09ea5763d6ac22d992e43b2
Reviewed-Content-Hash: design/gdd/save-progress.md 40a7b531da799908f59e8d1d204cd7e495f1cc90
Reviewed-Content-Hash: design/gdd/world-map-regions.md 4dddf751d788e862c3a8a64de670594d96221f2d
Reviewed-Content-Hash: design/gdd/campaign-level-data.md bebcb032b99be10cc46b6249f5c71444ed208aca
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md 05a780ed0f2cae84a413e0a0502e50e4b2a13475
Reviewed-Content-Hash: design/gdd/stars-rewards.md d80bf055100072aca29ff615f7e4b6b478603b0f
Reviewed-Content-Hash: design/gdd/level-hud.md 3dab75f45bb02b94181989b121b60885218cd977
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 5918734c168b2dc864898a96c74e8c20ea9d1698
Reviewed-Content-Hash: design/gdd/currencies-economy.md d8e3e9ac98217cda1dd46c6faf1e36dd34315680
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md a5f3d0cd30cfb02e62156dbbce92f60f07012c9f
Reviewed-Content-Hash: design/gdd/systems-index.md 0a0d41b3688b630919d0308a782ccfc66b7f398d
Reviewed-Content-Hash: design/ux/world-map.md 95ee778332932bf70c6529a3b5073efceb929a07
Reviewed-Content-Hash: design/gdd/reviews/menus-screens-review-log.md af15ca24fcb8bb6a74bdcfbbee6ccf38e36a8a95

## Revision — 2026-12-02 (no verdict change: Approved)
User decisions 2026-12-02, applied by session 53 and verified (re-reviews-4/a11y-verification.md; Menus spec reviewer): pause_dim 45%% (range 35-47%%); hover: no control has a hover state; overlay_closed(kind) raised from UAT-1 for World Map and Collection, 'open or waiting' via message_pending(); a message box over a live level keeps the HUD rules of Pause; the confirmation box puts No where the opening button was (buttons stacked), lone World Map button secondary; text and contrast rules aligned with design/accessibility-requirements.md.
Receipt note: not re-stamped; the file changed after its last review, so the next /design-review runs in full.

## Revision — 2026-12-02, after /review-all-gdds (no verdict change: Approved)
Edits from design/gdd/gdd-cross-review-2026-12-02.md, all user-approved: the scenario fixes (a queued save error withdrawn after a later successful save; Save rule 10 checks after the last migration step; World Map sequences freeze in background) and mechanical consistency fixes (140 edits), and the Green Vale split (region 1 Green Vale = gv-01-03, region 2 Forest = gv-04-05; 109 edits) where they touch this document. Both changesets were verified by focused Fable checks (verdicts and the three fixes they asked for in that report, "Post-fix verification").
Receipt note: not re-stamped; the file changed after its last review, so the next /design-review runs in full.

## Review — 2026-12-02 (gate re-review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 1 (fixed) | Recommended: 10 (logged, not applied: user's review-cost rule 2026-12-02)
Prior verdict resolved: Yes
Summary: Full lean re-review for the Systems Design → Technical Setup gate (session 53, Fable reviewer) after the 2026-12-02 changesets (Green Vale split, scenario and consistency fixes, the gate decisions, the playtest-warning resolutions). APPROVED after adding AC23 (the raising side of overlay_closed(kind)), confirmed by an Opus check. Full report kept in session 53 scratchpad gate-reviews/menus-screens.md.
Reviewed-Content-Hash: design/gdd/menus-screens.md d0e242bed46696f6cd10a8a1bc5a0fb14558b655
Reviewed-Content-Hash: design/registry/entities.yaml f20897fabc755187e44f01ca4ec1466c697fd6af
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/ux/menus.md aca834ec398919df93b08e487bd5408b1dd5f6d9
Reviewed-Content-Hash: design/ux/interaction-patterns.md f37a8581bbb1d6fc0eb80d278d5dae444a1908d1
Reviewed-Content-Hash: design/ux/level-hud.md 234d5ee400ebbe5bffb5d43d415557b3779ae1a6
Reviewed-Content-Hash: design/accessibility-requirements.md 55dbe25b04a77893c550d674b52cd75bf5fa4674
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md c7a0eef57444cdc9bac83372b76f212de07737ac
Reviewed-Content-Hash: design/gdd/save-progress.md d04e5f6124da0c203ff867d377d0fa9d0cd44ee3
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 9b7f6f4177584eac09b0d7e27d02f7ef558436cc
Reviewed-Content-Hash: design/gdd/world-map-regions.md 225c227f76432e163654314316c4caa834520c58
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 799699289915e7608d6d1fbaa8a9c1031dc0a8de
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md 45651eca4bdd3b49a4f78c9fca614916f33208a5
Reviewed-Content-Hash: design/gdd/level-hud.md 9e4ebb614e36757fe48fcb71554c02fc02ce9cd9
Reviewed-Content-Hash: design/gdd/stars-rewards.md ead4c35d54ffd036992b2f4eaac7d494cbed5144
Reviewed-Content-Hash: design/gdd/systems-index.md c9b75f5a78bf26c4c4dd758f1314263a77f167ef
Reviewed-Content-Hash: design/gdd/reviews/menus-screens-review-log.md df134991a3b5be4e4b51debb614cbf2e2bd90ee0
