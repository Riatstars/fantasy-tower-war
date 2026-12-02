# Review Log: Save & Progress

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer session, Opus)
Blocking items: 1 | Recommended: 8
Summary: The write model contradicted itself: synchronous per call in Rule 6 and AC2, batched per frame in one edge case and AC15, and asynchronous in another edge case and AC16. Plays could be double-counted on a win, quits could not be counted, and the one-time messages had no place in Screen Flow's model.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rule 6 / Edge Cases / AC2, AC15, AC16: write model is synchronous, batched and asynchronous at once
- [RECOMMENDED] Interactions: plays double-counted on a win
- [RECOMMENDED] OQ3: quits cannot be counted as written
- [RECOMMENDED] UI Requirements: one-time messages have no place in Screen Flow
- [RECOMMENDED] Core Rule 11: Delete progress confirmation and Settings entry points
- [RECOMMENDED] Edge Cases: Delete progress from Pause leaves an odd profile
- [RECOMMENDED] Edge Cases: newer-version save silently loses a session
- [RECOMMENDED] AC1: first-run flag polarity undefined
- [RECOMMENDED] Core Rule 10: unknown region ids not covered
Revisions applied 2026-11-22 (user-approved): merge in memory plus one synchronous flush() at end of frame, Level State flushes before the result overlay (Rule 6, States, edge cases, AC2, AC8, AC15, AC16, AC20); a win counts the play, record_level_played on a loss only, quits record nothing (OQ3 closed, AC25 added); messages raised as events and shown by Screen Flow's message box (Rule 14); Delete progress only from Title or World Map, then to the Title; newer-version message says progress this session will not be saved and every write is refused; first_run_done false when fresh; unknown region ids kept; .corrupt files capped at 3; size warning in data; Screen Flow listed downstream. Status set to In Review pending re-review.
Reviewed-Content-Hash: design/gdd/save-progress.md 4ef1eafb7b0fb29715768faaffc41ecaabccb7af
Reviewed-Content-Hash: design/registry/entities.yaml 44d26d5a860ebcb7026da6a5ed63411383f134e2
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/troop-generation.md 6bf7dec626b85c6e5fe8ecebc6a4b050d3ce9bc3
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 31f6b9f1371007926448f359f895ad0b85f989d9
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md 4203499bad17d93a7efa8a191d3dbfaf55545e74
Reviewed-Content-Hash: design/gdd/keep-levels.md 78df4bad822fd3f9cbdb4eb60d9c5debcdb0d056
Reviewed-Content-Hash: design/gdd/rope-links.md f6816232d25eee1e737641dd0b6294ade7a6c912
Reviewed-Content-Hash: design/gdd/systems-index.md a57dea8a6c59ab9c163c83673a824f8f37f9dcca
Reviewed-Content-Hash: design/gdd/game-concept.md 9638f7a1f3394f38352472bfc9b57753fccbb83f
Reviewed-Content-Hash: design/game-brief.md 302532346c1d5c9a7fd1778bbd12b7fe277630c2

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer subagent per GDD, batch review of all 13 UAT-1 GDDs)
Blocking items: 3 | Recommended: 8 (logged; full report lists more)
Summary: The prior write-model contradiction is fixed and all 8 recommended items are addressed. New: plays counts losses, which breaks Menus' 'First clear!' label; a failed flush retries every frame; Delete progress would destroy a newer-version file that every write is supposed to protect.
Prior verdict resolved: Yes (prior blocking items resolved)
Findings:
- [BLOCKING] Core Rule 3 / AC25: plays counts losses, breaking best_time_label 'First clear!'; never-beaten best time/stars undefined (0.0 s is legal)
- [BLOCKING] Core Rule 6 vs Edge Cases/AC8: failed flush retries every frame
- [BLOCKING] Core Rules 9/11: Delete progress destroys newer-version file in a read-only session
- [RECOMMENDED] Core Rules 8/10: load vs Campaign id registration order unspecified
- [RECOMMENDED] Detailed Design: settings file write policy and damage handling missing
- [RECOMMENDED] API: record_region_conquered means 'celebrated'; naming
- [RECOMMENDED] Edge Cases: migration write-back failure uncovered
- [RECOMMENDED] Edge Cases: write-failure message never shown without backgrounding
- [RECOMMENDED] AC25: Restart records nothing not stated
- [RECOMMENDED] AC3: independent best stars/time tested one direction only
- [RECOMMENDED] Core Rules: numbering out of order; record_region_conquered idempotence
Reviewed-Content-Hash: design/gdd/save-progress.md 3b92d24ced6af243a993988b6efce966e26168eb
Reviewed-Content-Hash: design/registry/entities.yaml b7664dbf04df5012d7e1f5b7b57847ac142c8b18
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md b9ec7dd07d6d43c3e9abb1208bac711ad23ae758
Reviewed-Content-Hash: design/gdd/systems-index.md 54c5d0974e9b80218fa4082ceb37e11bdc86e243
Reviewed-Content-Hash: design/game-brief.md 7d90b94906b28807d72b86ade5f754d9a7c62b75
Reviewed-Content-Hash: design/gdd/troop-generation.md d2ba2132b296666c69bd0b6d907fd2cefcb86807
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 9975a503dc7d44abe22ef17ff94d0493e64a9c3b
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md de1ed35ff80383c98c2c10d44ca5e85879e374cd
Reviewed-Content-Hash: design/gdd/keep-levels.md 433e135e0ec091348cab95776797287a08b45452
Reviewed-Content-Hash: design/gdd/rope-links.md b1365d0079062d78e6df7717049529eed24684ce
Reviewed-Content-Hash: design/gdd/troop-marching-clashes.md 87568f6fda3fd88a5ebb4037f76a1452d059af2f
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 0afcc7e7fd677decb4695e9ce54e31cc2b507482
Reviewed-Content-Hash: design/gdd/rival-ai.md e0e287ad97d596b9b8d052cda2223f92ac34b7b2
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 7567d1fa919a440208355e083ec8ce685b34a552
Reviewed-Content-Hash: design/gdd/world-map-regions.md e1b4c51ac0ba108f25b3fcb5d35e6bddbae0aada
Reviewed-Content-Hash: design/gdd/level-hud.md c0946163f4a8610ac9cedcba8d8ad342997ba759
Reviewed-Content-Hash: design/gdd/menus-screens.md 2ff1faab335ff570b4796954f02788d5649c17f0

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; target unchanged since its last review, cross-document facts re-verified by an independent subagent against the 8 edited GDDs and the registry)
Blocking items: 5 | Recommended: 2 (logged; full report lists more)
Summary: Plays counting losses is now harmless (Menus F1 no longer reads it), but the other GDDs now assume a failed flush on the deciding step raises the write-failure message, which this GDD never says. Never-beaten best time, per-frame retry and Delete in a read-only session remain; AC21's map centring cannot pass.
Prior verdict resolved: Partly (plays half of blocker 1 resolved by the Clear! decision)
Findings:
- [BLOCKING] Edge Cases / UI: when the write-failure message is raised contradicts Level State rule 6, Screen Flow rule 1/AC23 and Menus (escalated)
- [BLOCKING] Core Rules 3/5 / AC25: best time and stars of a level with only losses undefined; first win must replace the default (prior, reworded)
- [BLOCKING] Core Rule 6 vs Edge Cases/AC8: failed flush retries every frame (prior)
- [BLOCKING] Core Rules 9/11: Delete progress destroys a newer-version file in a read-only session (prior)
- [BLOCKING] AC21: 'map centred on stored position' contradicts World Map rules 1 and 9 (escalated)
- [RECOMMENDED] Interactions: Menus now reads the stored best time; row says only 'draws message boxes'
- [RECOMMENDED] State the purpose of plays (no UAT-1 consumer but World Map AC13)
Reviewed-Content-Hash: design/gdd/save-progress.md 3b92d24ced6af243a993988b6efce966e26168eb
Reviewed-Content-Hash: design/registry/entities.yaml 7c078a61a2fe209d71cee39822db4cfe17d257ff
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md b9ec7dd07d6d43c3e9abb1208bac711ad23ae758
Reviewed-Content-Hash: design/gdd/systems-index.md 51f7eff69a32aa0925544e25a07136f03d38cbdc
Reviewed-Content-Hash: design/game-brief.md 7d90b94906b28807d72b86ade5f754d9a7c62b75
Reviewed-Content-Hash: design/gdd/keep-levels.md 433e135e0ec091348cab95776797287a08b45452
Reviewed-Content-Hash: design/gdd/troop-generation.md d2ba2132b296666c69bd0b6d907fd2cefcb86807
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md c8b26b4e46cf9a8ba069ffc75f27449a55b95cfb
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md d453343269b2416d6cbd716a7007db31148516c7
Reviewed-Content-Hash: design/gdd/rope-links.md c06a1b8927af3ccfef88c465d044bf401ea36e4a
Reviewed-Content-Hash: design/gdd/troop-marching-clashes.md 04ae0014fd6dd5849c0bfe1429a938a42ff32a0b
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 8da5b7c5570dba901a2a6e35f3df86e916ff7356
Reviewed-Content-Hash: design/gdd/rival-ai.md 8f0066ad441e1b50a073383b5333d6785646140e
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 696e3c5a30618c724a9e8ae08d1de9296edd3f96
Reviewed-Content-Hash: design/gdd/world-map-regions.md e1b4c51ac0ba108f25b3fcb5d35e6bddbae0aada
Reviewed-Content-Hash: design/gdd/level-hud.md c0946163f4a8610ac9cedcba8d8ad342997ba759
Reviewed-Content-Hash: design/gdd/menus-screens.md c20ff536a7a8e07072c2e2602fecb9c1318a740e

## Revision — 2026-11-22 — after the second review and the cross-GDD review (session my-game-tower-war-7a)
Status after revision: In Review (pending re-review in a fresh session)
Addressed:
- [BLOCKING] Write-failure message timing: Rule 14 raises "could not be saved" at once on the first failed flush of a streak; Screen Flow holds it until no overlay is open (agrees with Level State rule 6, Screen Flow rule 1/AC23, Menus); Edge Cases and UI Requirements rewritten; AC27
- [BLOCKING] Never-beaten best time/stars: stars 0 and time none until the first win; a loss never touches them; first win always sets the time (Rules 3, 5); validation clears time/stars on unbeaten levels (Rule 10); read-only getter `best_time(level_id)` for Menus F1 (Rule 6); AC26
- [BLOCKING] Per-frame retry: end-of-frame flush runs only when a change was reported since the last attempt; retries by next change, explicit flush() or app-to-background (Rule 6, Dirty state row, Edge Cases); AC27
- [BLOCKING] Delete in a read-only session: player decision (2026-11-22) — offered with a newer-version confirmation text; on Yes the session stops being read-only (Rule 11, UI Requirements); AC28
- [BLOCKING] AC21: map position is a highlight (World Map rule 9), not a camera centre; Rule 3 wording aligned
- [RECOMMENDED] Interactions/Dependencies: Menus reads `best_time`; army systems labelled UAT-2
Not addressed (recommended): state the purpose of `plays`
- Follow-up (same day): UAT-1 background retry had no event source; player decision — Save & Progress reads the engine's app-background notification itself in UAT-1 (Interactions, Dependencies, Cross-References, AC22); Mobile Platform Integration takes it over from the Vertical Slice

## Revision — 2026-11-22 (cross-GDD review round 2)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 2): UAT-1 newer-version message carries Delete progress (B11; rule 11, UI, AC5 tier tag, AC28); Stars & Rewards labelled UAT-2 (B12); stale provisional lines updated (B17); rules renumbered in order (B18). Status In Review, pending re-review.

## Revision — 2026-11-22 (cross-GDD review round 3)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 3): delete_progress() named as the call Screen Flow (UAT-1) or Settings (Vertical Slice) makes on Yes (R3B2; rule 11, direction rule); a refused write in a read-only session returns success and never raises could not be saved (R3-W3; rule 9, AC12); message-box wording (R3B3); same-frame merge example made realistic (R3B7; Edge, AC15); soft id-validation dependency stated in the direction rule (R3B9). Status In Review, pending re-review.

## Revision — 2026-11-22 (cross-GDD review round 4)
Revisions applied 2026-11-22 (user-approved, cross-GDD review round 4): Screen Flow row is both ways, naming its delete_progress() call (R4B1); on Yes the Title stays with the fresh profile (R4S1). Status In Review, pending re-review.

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; session my-game-tower-war-39, third pass)
Blocking items: 0 | Recommended: 7
Summary: All five prior blockers are resolved and agree with Level State rule 6, Screen Flow rules 1 and 12 with its AC23 and AC26, World Map rule 9 and Menus F1. The record, flush and overlay order, the failure paths and the read-only Delete flow each have a test. Remaining items are a missing state-table row, a merge clarification and bookkeeping; one (Settings file rules) needs a design decision.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] States and Transitions: no read-only state; a reported change would sit in Dirty forever in a newer-version session; the newer-version-backup case is also unspecified
- [RECOMMENDED] Rule 5: say stars keep the maximum and time keeps the minimum independently; add a criterion
- [RECOMMENDED] Rule 2 / Edge Cases: the Settings file has no read, damage or version rules of its own (needs a design decision)
- [RECOMMENDED] AC5: mixes a UAT-1 unit-testable part and a Vertical Slice Settings part; split the tags
- [RECOMMENDED] Dependencies: "Depends on (upstream): None" sits above a table listing Campaign Level Data as Soft
- [RECOMMENDED] Dependencies: "Consistency to fix" is stale (Level State and Menus are already in the index)
- [RECOMMENDED] Rule 3: state the purpose of `plays`
Reviewed-Content-Hash: design/gdd/save-progress.md 4fae9c32ae275a32e5f32897582a798247ffe4ac
Reviewed-Content-Hash: design/registry/entities.yaml 167b97a34b6523bffa93706905c8f17c8bb70997
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 1f1b7a1eb5fa8a8cad69fa819d6f37b1ab382118
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 278b4a5562e3058864875073434324c5881885aa
Reviewed-Content-Hash: design/gdd/world-map-regions.md 2195ae16b3c46c9b0b8a432d9c329c29c266f297
Reviewed-Content-Hash: design/gdd/menus-screens.md 05010ff2c1d492878daf78bee5d902fdaf396835
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 9ae28ab7df06f5a9268a3971f228afb17f33cace
Reviewed-Content-Hash: design/gdd/game-concept.md 5f59d626512352792d034532184266656d283cde
Reviewed-Content-Hash: docs/engine-reference/godot/breaking-changes.md 9b8d8f98f4813a2374bc8e43598bc9b6e2191a3a

## Review — 2026-11-29 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; session my-game-tower-war-20, after the 2026-11-29 reward-chain changeset)
Blocking items: 2 | Recommended: 11
Summary: The cross review's C1 (`add_currency` owner) and C5 (the four named blocks, migration order, held-goals load rule, Delete text) are resolved and every cited rule number in the other GDDs is correct. Two contract gaps remain that four UAT-2 GDDs lean on: nothing tells the block owners that Delete progress reset the profile, and the GDD does not say whether a reported block is replaced or merged, while rule 5 ("only Delete lowers anything") contradicts the load corrections of rule 10.
Prior verdict resolved: Yes (the prior verdict was APPROVED; the GDD changed on 2026-11-29)
Findings:
- [BLOCKING] Rule 11 / Interactions direction rule: `delete_progress()` starts a fresh profile, Save calls no system and raises no reset event, yet Currencies AC23, Unit Cards AC24, Faction Collection AC17 and Stars rule 9 need their working copies emptied
- [BLOCKING] Rules 5, 6, 10: how a reported named block is stored (replace or merge) is not stated; "only Delete lowers anything" contradicts rule 10's rewrite of best stars and Currencies rule 12's lowered totals; `active` keeps the last value, not the highest
- [RECOMMENDED] Rule 10: "best stars is rewritten" names no actor (it must be Save at load)
- [RECOMMENDED] Rule 10: a beaten level with no held goal ends at 0 stars while beaten (Stars & Rewards rule 9 owns the choice)
- [RECOMMENDED] Rule 9: fix one order for the four UAT-2 steps and the schema version they end at
- [RECOMMENDED] Rule 8: level data and economy data must be loaded before migration (the Stars & Rewards step reads them and runs once)
- [RECOMMENDED] Rule 6: the block call and its getter have no names
- [RECOMMENDED] States and Transitions: still no read-only state (carried from 2026-11-22)
- [RECOMMENDED] Header, Dependencies, Cross-References: stale statuses (Approved 2026-11-22; "Stars & Rewards has no GDD yet"; Campaign Level Data "In Review"; "Consistency to fix")
- [RECOMMENDED] Cross-References: no rows for Currencies & Economy, Unit Cards & Upgrades, Faction Collection & Unlocks or the cited Stars & Rewards rules; the Screen Flow downstream row omits `delete_progress()`
- [RECOMMENDED] Acceptance Criteria: AC5 and AC28 do not check that the four blocks are gone after a delete
- [RECOMMENDED] Registry: `held_stars` does not list save-progress.md in `referenced_by`
- [RECOMMENDED] Carried from 2026-11-22, still open: stars and time merged independently; Settings file rules; AC5 tag split; "None" above the upstream table; purpose of `plays`
Reviewed-Content-Hash: design/gdd/save-progress.md 24493996d32a40106aac49888ca8763ebf821e1f
Reviewed-Content-Hash: design/registry/entities.yaml 5b2da14477235f6fbf1b299655efde7af8c8e7ca
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/currencies-economy.md db1ccc74161da4e08f48ea7c3f11efd65be17e91
Reviewed-Content-Hash: design/gdd/stars-rewards.md 3949ac93f29c444d49ae639673273575b226efa5
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 475102cf2e4d05be21f86da6cc2794e6944146c5
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 834bc4ca54b3bf3a008b1bae3ee7f0f1b073730f
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md ddff5db2a4a6a372b09ea5763d6ac22d992e43b2
Reviewed-Content-Hash: design/gdd/world-map-regions.md 182fe9dbde888ce2044545a767046634ba89ee35
Reviewed-Content-Hash: design/gdd/menus-screens.md f3c59677b533c2f075cd7908b655373c014a7db1
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 18ace6decf10af0df7576ac8398e874d435b9b87

## Revision — 2026-11-29 — after the lean review of the same day (session my-game-tower-war-20)
Status after revision: In Review (pending re-review in a fresh session). User-approved.
Addressed:
- [BLOCKING] Reset signal (user's decision): `delete_progress()` raises the event `profile_reset` before it returns, never at launch; the four block owners listen and re-read their block (rule 11, direction rule, Interactions and Depended-on-by rows); AC31
- [BLOCKING] Block storage (user's decision): a named block is replaced as reported, never merged; `report_block(name, data)` and `block(name)` named (rule 6); rule 5 covers Save's own fields and names rule 10's load corrections as the exception; AC30
- [RECOMMENDED] Rule 10: Save itself rewrites best stars at load by counting the goals; owners run their own block checks when they read
- [RECOMMENDED] States: Read-only row added; a newer file leads to it
- [RECOMMENDED] Rule 8: level data and economy data load before the profile
- [RECOMMENDED] Header, Dependencies and Cross-References statuses brought up to date; four Cross-References rows added (Stars & Rewards block, Currencies & Economy, Unit Cards & Upgrades, Faction Collection & Unlocks); Screen Flow downstream row names `delete_progress()`
Not addressed: the order of the four UAT-2 migration steps and the final schema version (architecture; Faction Collection & Unlocks Open Question 7); a beaten level with no held goal reading 0 stars (Stars & Rewards rule 9); the registry's `held_stars` referenced_by; the five items carried from 2026-11-22
Follow-on wording sent to the sessions holding Currencies & Economy, Unit Cards & Upgrades, Faction Collection & Unlocks and Stars & Rewards (not applied here). The file is now about 41.9 KB, over the 40 KB whole-read bar: read it by section.

## Review — 2026-11-29 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; re-review of the same day's revision, fresh session)
Blocking items: 1 | Recommended: 9
Summary: Both prior blockers are resolved: `profile_reset` (rule 11, AC31) and "a block is replaced, not merged" (rules 5 and 6, AC30) agree with the four UAT-2 owners. One new contract gap: rule 9 calls a migration step a function on a copy, while Stars & Rewards' step pays through the live wallet's `add_currency` before any owner has read its block, so where the one-time grant lands, and what a failed step leaves behind, is undefined.
Prior verdict resolved: Yes
Findings:
- [BLOCKING] Rule 9 / direction rule / Edge Cases (migration fails halfway): how a migration step pays into the wallet is undefined (pure function on the copy vs `add_currency` on a wallet that has not read its block); a failed step could lose or double the grant; owner-written steps are an unnamed exception to "calls no system"
- [RECOMMENDED] Rule 10: "a held goal on a level that is not beaten is cleared" names no actor, while Save only reads inside the block
- [RECOMMENDED] Edge Cases (Delete, locked file): with no later change nothing is written and the old progress loads again
- [RECOMMENDED] Rule 11 / States / AC28: "a fresh profile is written" contradicts Fresh ("nothing on disk yet")
- [RECOMMENDED] Rule 9: order of the four UAT-2 steps and the final schema version still open (Faction Collection OQ7; Currencies AC22 leans on it)
- [RECOMMENDED] Rule 6: call list omits `record_level_played` and `set_first_run_done`
- [RECOMMENDED] Rule 10: a block name the build does not know is not covered
- [RECOMMENDED] Carried from 2026-11-22: stars and time merged independently; Settings file rules; AC5 tag split; "None" above the upstream table; purpose of `plays`
- [RECOMMENDED] Edge Cases l.108: `save_size_warning_kb` has no home (no Tuning Knobs, no registry entry)
- [RECOMMENDED] Other docs: Unit Cards l.65 and AC23 and Currencies l.260 still say Save "merges" a block; four owners list Save as "Approved"
Reviewed-Content-Hash: design/gdd/save-progress.md 8d41166c9bef65f0842a197cb14e974434ebad2e
Reviewed-Content-Hash: design/registry/entities.yaml c4d2d81c1a4e6111d3effd55c48073ed30a18838
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/currencies-economy.md d8e3e9ac98217cda1dd46c6faf1e36dd34315680
Reviewed-Content-Hash: design/gdd/stars-rewards.md d68e02387dd25cb10e59979e6563b80084a01be3
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 0c31360ceea334332ae874c0ef6d394c3ea774d2
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 5918734c168b2dc864898a96c74e8c20ea9d1698
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md ddff5db2a4a6a372b09ea5763d6ac22d992e43b2
Reviewed-Content-Hash: design/gdd/world-map-regions.md 182fe9dbde888ce2044545a767046634ba89ee35
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 18ace6decf10af0df7576ac8398e874d435b9b87
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md a5f3d0cd30cfb02e62156dbbce92f60f07012c9f
Reviewed-Content-Hash: design/gdd/systems-index.md 90e726ced7827d6616c2b6daf423e35d890e86e3

## Revision — 2026-11-29 — after the second lean review of the same day
Status after revision: In Review (pending re-review in a fresh session). User-approved.
Addressed:
- [BLOCKING] Migration steps (user's decision): a step is a pure function on the copy of the file, calls no live system and raises no event; the Stars & Rewards step adds its grants to the copy's `wallet` block itself and never calls `add_currency`; owners read their blocks only after the load ends; a failed step throws the copy away (rules 6 and 9, direction rule, Edge Cases); AC32
- [RECOMMENDED] Rule 10 (user's decision): Save never changes a block; its count ignores goals on a level that is not beaten; Stars & Rewards clears them when it reads its block; AC29 reworded
- [RECOMMENDED] Delete (user's decision): if a file could not be deleted the profile is Dirty and the end-of-frame flush overwrites it; otherwise Fresh with nothing on disk (rule 11, States, Edge Cases, AC28); AC33
- [RECOMMENDED] Rule 6 call list completed; rule 10 keeps a block with an unknown name untouched (AC30)
Not addressed: the order of the four UAT-2 steps and the final schema version (architecture); the five items carried from 2026-11-22; `save_size_warning_kb`'s home; the other documents' wording
Follow-on wording owed to other sessions (not applied here): Stars & Rewards rule 10 and its Currencies row (l.73), and Currencies & Economy l.53: the migration step writes the totals into the `wallet` block of the file copy and does not call `add_currency`; Stars & Rewards rule 9: it clears goals on a level that is not beaten when it reads its block and reports the block again; Unit Cards l.65, AC23 and Currencies l.260: "merge" becomes "stores the block as reported".

## Review — 2026-11-29 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 9
Prior verdict resolved: Yes
Summary: Re-review (session 53, fresh Fable game-designer agent) after the revision for the unknown-goal-name blocker (user decision 2026-11-29: Stars & Rewards registers goal names via register_goal_names(names, beaten_goal); Save counts only registered names). Resolved on both sides (Save rule 10, AC29; Stars rule 9, Interactions, Dependencies, AC25, AC28); no new contradiction. Full report kept in session 53 scratchpad re-reviews/save-progress.md.
- [RECOMMENDED] Rules 9-10: the order of migration and the rule 10 checks is unstated (Stars AC18 depends on checks after the last migration step)
- [RECOMMENDED] Rule 10: a late or missing register_goal_names call skips the check silently (no log line)
- [RECOMMENDED] Rule 11, Edge Cases l.112, AC33: "the old progress cannot load again" is untrue when only the backup could not be deleted
- [RECOMMENDED] ACs: "a corrected load is Dirty and written" and another of today's changes have no criterion
- [RECOMMENDED] Rule 2: an older-version settings file is not covered
- [RECOMMENDED] stars-rewards.md rule 9 / AC25: an unknown goal name can be lost at the next report (block replaced as reported)
- [RECOMMENDED] screen-flow-scene-manager.md l.144, l.187 name only the UAT-1 delete_progress() path
- [RECOMMENDED] Stale "Save & Progress Approved/In Review" wording in Currencies l.260, Unit Cards l.220, Faction Collection l.166 (now correct: Approved)
- [RECOMMENDED] Carried: order of the four UAT-2 migration steps and final schema version (OQ7)
Receipt note: stamped minutes after the review read the files.
Reviewed-Content-Hash: design/gdd/save-progress.md 0c02e71c3e6fca0610d011c969921bdbb6cf87f5
Reviewed-Content-Hash: design/registry/entities.yaml 95d5d43822560063cbd3f1890dbc810b1318eb53
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/stars-rewards.md 5570b4eb8215591c1e0b9e3d664bac5512e3aaf1
Reviewed-Content-Hash: design/gdd/currencies-economy.md d180527fe2b12a5cc229f0554256dac8ea8bc109
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 4f04101b5f71dafb237b31227267aa65cd38b06f
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 5918734c168b2dc864898a96c74e8c20ea9d1698
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 037bf6a3e84efd4efef5a25e9dc0a8607f4b0084
Reviewed-Content-Hash: design/gdd/world-map-regions.md 86129a645f102973ac452e6311950a68a2acf893
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 53aeba11277857758149ef485b060b3644faf295
Reviewed-Content-Hash: design/gdd/systems-index.md 728f8603d77630ccff86e0901f1907759ddc8671

## Revision — 2026-12-02, after /review-all-gdds (no verdict change: Approved)
Edits from design/gdd/gdd-cross-review-2026-12-02.md, all user-approved: the scenario fixes (a queued save error withdrawn after a later successful save; Save rule 10 checks after the last migration step; World Map sequences freeze in background) and mechanical consistency fixes (140 edits), and the Green Vale split (region 1 Green Vale = gv-01-03, region 2 Forest = gv-04-05; 109 edits) where they touch this document. Both changesets were verified by focused Fable checks (verdicts and the three fixes they asked for in that report, "Post-fix verification").
Receipt note: not re-stamped; the file changed after its last review, so the next /design-review runs in full.

## Review — 2026-12-02 (gate re-review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 (fixed) | Recommended: 8 (logged, not applied: user's review-cost rule 2026-12-02)
Prior verdict resolved: Yes
Summary: Full lean re-review for the Systems Design → Technical Setup gate (session 53, Fable reviewer) after the 2026-12-02 changesets (Green Vale split, scenario and consistency fixes, the gate decisions, the playtest-warning resolutions).  Full report kept in session 53 scratchpad gate-reviews/save-progress.md.
Reviewed-Content-Hash: design/gdd/save-progress.md d04e5f6124da0c203ff867d377d0fa9d0cd44ee3
Reviewed-Content-Hash: design/registry/entities.yaml f20897fabc755187e44f01ca4ec1466c697fd6af
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/stars-rewards.md ead4c35d54ffd036992b2f4eaac7d494cbed5144
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 5821dc153147026cbc72bb250a8fa6f6e5d9124c
Reviewed-Content-Hash: design/gdd/world-map-regions.md 511b93218048dde140424f3c66a80388bb204b6e
Reviewed-Content-Hash: design/gdd/menus-screens.md e9dd835a49b3b0fc1a974a11f43bd1a517099e39
Reviewed-Content-Hash: design/gdd/currencies-economy.md ca1ece350a16cf98bfaf0e10f774bf17004cb827
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 799699289915e7608d6d1fbaa8a9c1031dc0a8de
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 8b201bf52c328098651814693a2d26110b68f61f
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md e2c0ceef80a7be3d2af659f9e2fe15c2afc9904e
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 26c36ee1ddf5afc2910f81089d4eb878ac67c97a
Reviewed-Content-Hash: design/gdd/systems-index.md c9b75f5a78bf26c4c4dd758f1314263a77f167ef
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-02.md 6d588084b96679424e212eea9764e7dfc7063997
