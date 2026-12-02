# Review Log: World Map & Regions

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer subagent per GDD, batch review of all 13 UAT-1 GDDs)
Blocking items: 6 | Recommended: 10 (logged; full report lists more)
Summary: Structurally complete with clean registry values and a sound derive-never-store design, but the conquest/fog-clear sequencing contradicts F1/F2, multi-region catch-up is inconsistent, Rule 2 relies on a Save change signal that does not exist, and AC10 and AC13 are factually wrong.
Prior verdict resolved: First review
Findings:
- [BLOCKING] States / Core Rules / AC8: Clearing trigger never true under F1/F2 (next region already Open)
- [BLOCKING] Core Rules / AC9: multi-region catch-up clears undefined
- [BLOCKING] Core Rule 2: relies on a Save change signal that does not exist; delete-during-sequence edge case invalid
- [BLOCKING] States / Edge Cases: Settings during a sequence contradictory
- [BLOCKING] Acceptance Criteria AC10: prev(gv-04) is Crossroads, not The Ford
- [BLOCKING] Acceptance Criteria AC13 / Rule 10: node time contradicts Rule 12 banner-only
- [RECOMMENDED] Core Rule 8: locked hint names a nameless node
- [RECOMMENDED] Cross-doc: Save AC21 'centred on map position' conflicts (no scroll)
- [RECOMMENDED] Core Rule 9: set_map_position caller unclear
- [RECOMMENDED] Formulas F2/F3: open(R) redundant; cross-region ordering
- [RECOMMENDED] Formulas F4: out-of-range celebration_time behaviour
- [RECOMMENDED] Dependencies: node input ownership (Touch vs Menus); add to touch-mouse-input.md
- [RECOMMENDED] Core Rules: diamond-on-conquest trigger owner
- [RECOMMENDED] Acceptance Criteria: AC15/AC16 rewrites
- [RECOMMENDED] Open Questions OQ5: node budget at minimum hit size
- [RECOMMENDED] Dependencies: stale Menus & Screens status
Reviewed-Content-Hash: design/gdd/world-map-regions.md e1b4c51ac0ba108f25b3fcb5d35e6bddbae0aada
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
Reviewed-Content-Hash: design/gdd/level-hud.md c0946163f4a8610ac9cedcba8d8ad342997ba759
Reviewed-Content-Hash: design/gdd/menus-screens.md 2ff1faab335ff570b4796954f02788d5649c17f0

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; target unchanged since its last review, cross-document facts re-verified by an independent subagent against the 8 edited GDDs and the registry)
Blocking items: 6 | Recommended: 1 (logged; full report lists more)
Summary: Unchanged; agrees with today's star and plays decisions. All six prior blockers stand, and the new message-box rule extends the Settings-during-sequence gap: a held message now shows over the map just as the conquest sequence starts.
Prior verdict resolved: No (document not revised)
Findings:
- [BLOCKING] States / Rules / AC8: Clearing trigger never true under F1/F2 (prior)
- [BLOCKING] Rules / AC9: multi-region catch-up undefined (prior)
- [BLOCKING] Rule 2: relies on a Save change signal that does not exist (prior)
- [BLOCKING] States / Edge Cases: Settings or a held message box during a sequence (prior, extended)
- [BLOCKING] AC10: prev(gv-04) is gv-03, not The Ford (prior)
- [BLOCKING] AC13 / Rule 10: node showing time contradicts banner-only Rule 12 (prior)
- [RECOMMENDED] Dependencies: Menus & Screens row stale
Reviewed-Content-Hash: design/gdd/world-map-regions.md e1b4c51ac0ba108f25b3fcb5d35e6bddbae0aada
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
Reviewed-Content-Hash: design/gdd/level-hud.md c0946163f4a8610ac9cedcba8d8ad342997ba759
Reviewed-Content-Hash: design/gdd/menus-screens.md c20ff536a7a8e07072c2e2602fecb9c1318a740e

## Revision — 2026-11-22 — after its review and the cross-GDD review (session my-game-tower-war-7a)
Status after revision: In Review (pending re-review in a fresh session)
Addressed:
- [BLOCKING] Clearing trigger: `region_after(R)` (next region with levels); clear plays after R's sequence when it exists; that region is drawn fogged until its clear (rule 7, States table, AC8)
- [BLOCKING] Multi-region catch-up: one pending region at a time in campaign order, sequence then clear then Deriving; a tap skips only the sequence playing (rule 7, Edge Cases, AC9)
- [BLOCKING] Save change signal: rule 2 re-derives on open and after the map's own records only; Delete progress goes to the Title (Edge Cases, AC14); AC20
- [BLOCKING] Settings / held message box during a sequence: player decision (2026-11-22) — a sequence starts only when no overlay or box is open; Settings button (Vertical Slice) hidden while Celebrating or Clearing (rule 6, Edge Cases, States table); AC19
- [BLOCKING] AC10: hint reads "Beat Crossroads first" (prev(gv-04) = gv-03)
- [BLOCKING] AC13 / rule 10: map shows no time; best time is on the Win overlay; AC13 checks Save's stored best time
- [CROSS-REVIEW G-B3] linear unlocking makes "last level beaten" and F2 "all beaten" agree; F2 decides on edited files (rule 4)
- [CROSS-REVIEW SB10 part / S1-W6] `first_of_campaign` is calculated, not a data field; `is_unlocked` is a pure query usable without the map screen
Not addressed (recommended): Dependencies Menus & Screens row; regions 2–5 region records (Campaign Level Data, other session)

## Revision — 2026-11-22 (cross-GDD review round 2)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 2): rule 6 stale "or a result arrives" clause removed (B13); conquest record made after the fog clear so a failed write cannot interrupt it (P4-W3; AC6, AC7, AC9, AC11, new AC21); regions 2-5 are Campaign Level Data records with empty level lists (B23); "More to come" mark on the first level-less region after a Conquered one and "Would you play region 2?" in AC16 (H6; rule 13, AC15, new AC22, OQ1 closed); node hint and mark texts in the strings file (B3); statuses (B17). Status In Review, pending re-review.

## Revision — 2026-11-22 (cross-GDD review round 3)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 3): States table records the conquest after the fog clear (blocker R3B1); set_map_position on return waits until Idle so no write happens during a sequence (R3-W2; rule 9, AC12); kill edge case covers the fog clear (R3B7). Status In Review, pending re-review.

## Revision — 2026-11-22 (cross-GDD review round 4)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 4): the return highlight comes from the return payload at once and only the write waits for Idle (R4B2; rule 9, AC12). Status In Review, pending re-review.

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; session my-game-tower-war-39, third pass)
Blocking items: 0 | Recommended: 5
Summary: All three prior blockers are resolved (a sequence starts only when no overlay is open, the AC10 hint text, AC13 against rule 12). F1 to F4, the sequence, fog-clear and record ordering, and the return-highlight rule agree with Save, Screen Flow, Campaign Level Data and Menus. Session 7a's pending change (region records drop their level list, regions get an order field) will reword lines 40, 151 and 166 and was treated as expected, not a defect.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Rule 8 / AC10: the locked-node hint names `prev`, which can itself be Locked and nameless; name the current node or the first unbeaten level instead (needs a UX choice)
- [RECOMMENDED] Dependencies: the bidirectional-check text is stale (Campaign Level Data already carries the fields; the Menus & Screens row exists)
- [RECOMMENDED] Edge Cases line 147: two bullets are merged into one line (missing line break)
- [RECOMMENDED] Rule 13 / F2 / Edge Cases: pending 7a change to region records and the region `order` field (lines 40, 151, 166; F2 and rule 7 wording)
- [RECOMMENDED] Rule 13: when the "More to come" mark appears relative to the conquest sequence is unstated
Reviewed-Content-Hash: design/gdd/world-map-regions.md 2195ae16b3c46c9b0b8a432d9c329c29c266f297
Reviewed-Content-Hash: design/registry/entities.yaml 167b97a34b6523bffa93706905c8f17c8bb70997
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 9ae28ab7df06f5a9268a3971f228afb17f33cace
Reviewed-Content-Hash: design/gdd/save-progress.md 4fae9c32ae275a32e5f32897582a798247ffe4ac
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 1f1b7a1eb5fa8a8cad69fa819d6f37b1ab382118
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 278b4a5562e3058864875073434324c5881885aa
Reviewed-Content-Hash: design/gdd/menus-screens.md 05010ff2c1d492878daf78bee5d902fdaf396835
Reviewed-Content-Hash: design/gdd/game-concept.md 5f59d626512352792d034532184266656d283cde
Reviewed-Content-Hash: design/art/art-bible.md 4f1539e1dd7e942c345b39861830a39fe77ba283

## Review — 2026-11-29 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; session 73's World Map review, after the 2026-11-26 cross-GDD review and the UAT-2 changesets)
Blocking items: 1 | Recommended: 9
Summary: The cross-review's three blockers against this GDD (C3 score_conquest before the record, C4 collection_badge after the record, C6 first loaded level) are resolved and agree with Stars & Rewards, Collection & Upgrade Screens, Campaign Level Data and the registry. One new blocker: the UAT-2 Collection button had no rule during Celebrating or Clearing. All 10 items were revised the same day (user-approved); the user decided the lock hint names the current node and that there is no level start panel. Re-review pending.
Prior verdict resolved: Yes (prior APPROVED; its 3 open recommended items, hint target, merged bullets, More to come timing, are now fixed)
Findings:
- [BLOCKING] Rules 6, 11, States, AC19: the Collection button during a sequence was unspecified (fixed: hidden while Celebrating or Clearing, as Settings)
- [RECOMMENDED] Rule 12: "not a retro-fit" contradicted the Stars & Rewards migration (fixed)
- [RECOMMENDED] Rule 6 / Visual: a Conquered region waiting for its sequence had no stated look (fixed: drawn Open with banners)
- [RECOMMENDED] Rule 8: Factions' "level start panel" does not exist (fixed: none, decided; Open Question 7)
- [RECOMMENDED] Rule 8 / AC10: the hint named prev, which can be Locked and nameless (fixed: names the current node)
- [RECOMMENDED] Rule 13 / AC22: when the "More to come" mark appears was unstated (fixed: when the sequence has ended)
- [RECOMMENDED] Dependencies: Stars & Rewards and Collection & Upgrade Screens listed only as dependents; stale statuses and bidirectional text (fixed)
- [RECOMMENDED] Header: Status and Last Updated stale (fixed)
- [RECOMMENDED] Edge Cases: two bullets merged on one line (fixed)
- [RECOMMENDED] AC9: catch-up did not assert each region's score_conquest (fixed)
Receipt note: design/gdd/world-map-regions.md is not stamped. It was revised after this review and the reviewed bytes were never committed, so the next /design-review must run in full.
Reviewed-Content-Hash: design/registry/entities.yaml 56f55fcee9ad89bc98d22209db730717ff36170d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/save-progress.md 40a7b531da799908f59e8d1d204cd7e495f1cc90
Reviewed-Content-Hash: design/gdd/campaign-level-data.md bebcb032b99be10cc46b6249f5c71444ed208aca
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 18ace6decf10af0df7576ac8398e874d435b9b87
Reviewed-Content-Hash: design/gdd/stars-rewards.md d68e02387dd25cb10e59979e6563b80084a01be3
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md a5f3d0cd30cfb02e62156dbbce92f60f07012c9f
Reviewed-Content-Hash: design/gdd/menus-screens.md d7b82413eb8870b2a3d433b12b045fec171aa09e
Reviewed-Content-Hash: design/gdd/factions.md 4bb70bfe8a635475dbfd322e6083875ea33a1e61
Reviewed-Content-Hash: design/gdd/game-concept.md 936cf985fc96e306679c0fef7894f898eb4f728c
Reviewed-Content-Hash: design/gdd/systems-index.md 0a0d41b3688b630919d0308a782ccfc66b7f398d
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-26.md 2fc82b5cef9b1df49a905422e4b1147e4628e88f
Reviewed-Content-Hash: design/ux/world-map.md 46ab9a55122dcdc64a7fc56a82ddf63dc6e6cc8c

## Review — 2026-11-29 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 8
Prior verdict resolved: Yes
Summary: Re-review (session 53, Fable game-designer agent). The prior blocker (the Collection button during a sequence) and all 9 applied items hold; no registry or cross-document conflict. Full report kept in session 53 scratchpad design-reviews/world-map-regions.md.
- [RECOMMENDED] AC15: one screenshot asks for the splash final frame and the "More to come" mark together, which rule 13 / AC22 forbid; split into two
- [RECOMMENDED] Dependencies l.174: Menus & Screens status stale
- [RECOMMENDED] Cross-References edit 6 (l.223): the UX spec edits are now applied
- [RECOMMENDED] Rules 6, 13: when the conquered look is painted relative to the sequence's end is unstated
- [RECOMMENDED] Rule 13: "first region with no levels that follows a Conquered region" is ambiguous once region 2 has levels
- [RECOMMENDED] Interactions l.70: the Screen Flow row omits arrival from the Collection
- [RECOMMENDED] Edits list: Screen Flow l.161 names only Settings as hidden during a sequence; Stars & Rewards l.214 "stars first appear on the Win overlay" is untrue for a migrated save
- [RECOMMENDED] Whether the buttons are drawn while the map waits in Deriving under a message box (suggest: drawn only in Idle)
Receipt note: stamped when this entry was written, minutes after the review read the files; design/ux/world-map.md was edited (matched to this GDD) before the review started.
Reviewed-Content-Hash: design/gdd/world-map-regions.md 4dddf751d788e862c3a8a64de670594d96221f2d
Reviewed-Content-Hash: design/registry/entities.yaml 56f55fcee9ad89bc98d22209db730717ff36170d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/save-progress.md 40a7b531da799908f59e8d1d204cd7e495f1cc90
Reviewed-Content-Hash: design/gdd/campaign-level-data.md bebcb032b99be10cc46b6249f5c71444ed208aca
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md bfc1801b73d360524a93f7f0e995fb88d4b4cdaf
Reviewed-Content-Hash: design/gdd/stars-rewards.md d80bf055100072aca29ff615f7e4b6b478603b0f
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md a5f3d0cd30cfb02e62156dbbce92f60f07012c9f
Reviewed-Content-Hash: design/gdd/menus-screens.md d7b82413eb8870b2a3d433b12b045fec171aa09e
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md 05a780ed0f2cae84a413e0a0502e50e4b2a13475
Reviewed-Content-Hash: design/gdd/factions.md 4bb70bfe8a635475dbfd322e6083875ea33a1e61
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 5918734c168b2dc864898a96c74e8c20ea9d1698
Reviewed-Content-Hash: design/gdd/systems-index.md 0a0d41b3688b630919d0308a782ccfc66b7f398d
Reviewed-Content-Hash: design/ux/world-map.md 95ee778332932bf70c6529a3b5073efceb929a07

## Revision — 2026-12-02 (no verdict change: Approved)
World Map rule 6, the Deriving row and AC19: a waiting conquest sequence also waits for a message box that is waiting to show (Screen Flow's message_pending(); two held messages: starts after the second). Confirmed by the Screen Flow re-reviewer (session 53, 2026-12-02): stays APPROVED. Also from the UX spec review: the HUD/Menus HUD-clear numbers and pattern standards in the World Map spec.
Receipt note: not re-stamped; the file changed after its last review, so the next /design-review runs in full.

## Revision — 2026-12-02, after /review-all-gdds (no verdict change: Approved)
Edits from design/gdd/gdd-cross-review-2026-12-02.md, all user-approved: the scenario fixes (a queued save error withdrawn after a later successful save; Save rule 10 checks after the last migration step; World Map sequences freeze in background) and mechanical consistency fixes (140 edits), and the Green Vale split (region 1 Green Vale = gv-01-03, region 2 Forest = gv-04-05; 109 edits) where they touch this document. Both changesets were verified by focused Fable checks (verdicts and the three fixes they asked for in that report, "Post-fix verification").
Receipt note: not re-stamped; the file changed after its last review, so the next /design-review runs in full.

## Review — 2026-12-02 (gate re-review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 (fixed) | Recommended: 12 (logged, not applied: user's review-cost rule 2026-12-02)
Prior verdict resolved: Yes
Summary: Full lean re-review for the Systems Design → Technical Setup gate (session 53, Fable reviewer) after the 2026-12-02 changesets (Green Vale split, scenario and consistency fixes, the gate decisions, the playtest-warning resolutions). A later one-line edit from the Screen Flow fix (a frozen moment stays frozen while message_pending() is true) was confirmed by an Opus check; receipts re-stamped after it. Full report kept in session 53 scratchpad gate-reviews/world-map-regions.md.
Reviewed-Content-Hash: design/gdd/world-map-regions.md 225c227f76432e163654314316c4caa834520c58
Reviewed-Content-Hash: design/registry/entities.yaml f20897fabc755187e44f01ca4ec1466c697fd6af
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/save-progress.md d04e5f6124da0c203ff867d377d0fa9d0cd44ee3
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 799699289915e7608d6d1fbaa8a9c1031dc0a8de
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md c7a0eef57444cdc9bac83372b76f212de07737ac
Reviewed-Content-Hash: design/gdd/stars-rewards.md ead4c35d54ffd036992b2f4eaac7d494cbed5144
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md 45651eca4bdd3b49a4f78c9fca614916f33208a5
Reviewed-Content-Hash: design/gdd/menus-screens.md d0e242bed46696f6cd10a8a1bc5a0fb14558b655
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 9b7f6f4177584eac09b0d7e27d02f7ef558436cc
Reviewed-Content-Hash: design/gdd/currencies-economy.md ca1ece350a16cf98bfaf0e10f774bf17004cb827
Reviewed-Content-Hash: design/gdd/systems-index.md c9b75f5a78bf26c4c4dd758f1314263a77f167ef
Reviewed-Content-Hash: design/gdd/game-concept.md 936cf985fc96e306679c0fef7894f898eb4f728c
Reviewed-Content-Hash: design/ux/world-map.md a38e3ce62dd962cf544175db500c30391d91646e
