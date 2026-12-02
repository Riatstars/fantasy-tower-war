# Review Log — Collection & Upgrade Screens

## Review — 2026-11-26 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 4 | Recommended: 11
Summary: The design is sound and agrees with all eight sibling GDDs and the registry (no value conflicts; every worked example recomputed correctly). Four small wording and ownership gaps blocked it: an edge case that contradicted rule 11, no stated home or reset for the map mark's seen list, an ambiguity over what drives the upgrade feedback, and a stale bidirectional check. All four were revised in the same session (the hashes below are of the files as reviewed, before the revision); a re-review decides Approved.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Edge Cases / rule 11: the strength 3 line "No veterans for this unit" contradicted rule 11 and was missing from rule 16's keys
- [BLOCKING] Rule 15 / F3: no stated home for the seen list while the screen is not current, and no mechanism to empty it on Delete progress
- [BLOCKING] Rules 12 and 14 / AC20: unclear whether the pip and flare start from the call's return or from `card_upgraded`
- [BLOCKING] Dependencies: the bidirectional check was stale (Menus & Screens, World Map & Regions) and Touch & Mouse Input did not name this GDD, with no edit listed
- [RECOMMENDED] Visual/Audio: Menus & Screens rule 11 says splash art appears only on the Title and overlays; the reveal is on a screen
- [RECOMMENDED] Visual/Audio: art bible §4 limits a big flare to rise and capture; the upgrade flare is a new Accent Gold use
- [RECOMMENDED] Rules 7 and 8: order of the confirmation's close fade and the reveal; the state between `unlock` ok and the event
- [RECOMMENDED] Rule 8: a stray tap can end the reveal at once; consider a short minimum before a tap counts
- [RECOMMENDED] Rule 11: a Locked card with a kept level above 1 (applied in the revision)
- [RECOMMENDED] Rule 10: Locked unit cards of a `no_price` race read "Unlock the [race] to upgrade"
- [RECOMMENDED] F4: baseline sizes unproven against their content; provisional until the UX spec
- [RECOMMENDED] Acceptance Criteria: no criterion for the strength 3 lines, `unknown`, `active_race()` missing from the row, a backgrounded reveal, rule 16
- [RECOMMENDED] AC22: mixes retained screenshots with a 4-of-5 tester check
- [RECOMMENDED] F5 / registry: `card_shortfall` 0–1,200 is the baseline range only (applied in the revision)
- [RECOMMENDED] systems-index.md: the design-order line listed three of five dependencies (applied in the revision)
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md 8ab10b6dd79138fa9c8c3f9f505a43cc3985974d
Reviewed-Content-Hash: design/registry/entities.yaml 374d59ac9494f8e419b6d663509097ecc792a447
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 8d55046c045d21085de10df663593fcd2e30906a
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 475102cf2e4d05be21f86da6cc2794e6944146c5
Reviewed-Content-Hash: design/gdd/currencies-economy.md eed3049757521021a3a577ab466506bfe2fba049
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 18ace6decf10af0df7576ac8398e874d435b9b87
Reviewed-Content-Hash: design/gdd/menus-screens.md 366484185b44ce4c20a874e29c406e2e131035c5
Reviewed-Content-Hash: design/gdd/factions.md 4bb70bfe8a635475dbfd322e6083875ea33a1e61
Reviewed-Content-Hash: design/gdd/unit-roster-stats.md ab3543c1c3e7ddc8ef085c8829eb582bc2d8c0a1
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md d3ae4904d175082fab9829e7ed90014c2ff6b226
Reviewed-Content-Hash: design/gdd/world-map-regions.md 59b7ad1a2f5dea5db628b991e6aa410af382e962
Reviewed-Content-Hash: design/gdd/game-concept.md 936cf985fc96e306679c0fef7894f898eb4f728c
Reviewed-Content-Hash: design/art/art-bible.md 4f1539e1dd7e942c345b39861830a39fe77ba283

## Review — 2026-11-26 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 9
Summary: Full re-read after the same-day revision. All four prior blocking items are resolved (the strength 3 line, the seen list's home and self-healing drop, the `card_upgraded` trigger, the bidirectional check), and all nine sibling GDDs name this one. No registry conflict in 83 matched lines; every worked example and criterion recomputed correctly. Two new small findings (a wrong `races_visible` boundary sentence, a Locked card at a kept maximum level) join seven carried-over recommended items.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Boundary findings: `races_visible` is 1 at card 320 and margin 40 for every gap (and at margin 32 for gaps above 16), not only at the smallest gap
- [RECOMMENDED] Rule 11: a Locked card at a kept level of `card_level_max` has no next level; say it shows no second line
- [RECOMMENDED] Acceptance Criteria: no criterion for "No veterans for this unit", `unknown`, `active_race()` missing from the row, a backgrounded reveal
- [RECOMMENDED] Visual/Audio: Menus & Screens rule 11 still says splash art appears only on the Title and overlays
- [RECOMMENDED] Visual/Audio: art bible §4 limits a big flare to rise and capture; the upgrade flare is a new Accent Gold use
- [RECOMMENDED] Rules 7 and 8: whether the reveal starts under or after the confirmation's 0.2 s close fade; a short minimum before a tap ends the reveal
- [RECOMMENDED] Rule 10: Locked unit cards of a `no_price` race read "Unlock the [race] to upgrade"
- [RECOMMENDED] AC22: mixes retained screenshots with a 4-of-5 tester check
- [RECOMMENDED] F4: baseline sizes unproven against their content; provisional until the UX spec
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md a9134248426afb16d04659998c4e06224f8e44d8
Reviewed-Content-Hash: design/registry/entities.yaml 8bdfd7c4fbaa89a3d28f1f9c1cd775b62f0225bc
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 8d55046c045d21085de10df663593fcd2e30906a
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 475102cf2e4d05be21f86da6cc2794e6944146c5
Reviewed-Content-Hash: design/gdd/currencies-economy.md eed3049757521021a3a577ab466506bfe2fba049
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md 18ace6decf10af0df7576ac8398e874d435b9b87
Reviewed-Content-Hash: design/gdd/menus-screens.md 366484185b44ce4c20a874e29c406e2e131035c5
Reviewed-Content-Hash: design/gdd/factions.md 4bb70bfe8a635475dbfd322e6083875ea33a1e61
Reviewed-Content-Hash: design/gdd/unit-roster-stats.md ab3543c1c3e7ddc8ef085c8829eb582bc2d8c0a1
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md 05a780ed0f2cae84a413e0a0502e50e4b2a13475
Reviewed-Content-Hash: design/gdd/world-map-regions.md 59b7ad1a2f5dea5db628b991e6aa410af382e962
Reviewed-Content-Hash: design/gdd/game-concept.md 936cf985fc96e306679c0fef7894f898eb4f728c
Reviewed-Content-Hash: design/art/art-bible.md 4f1539e1dd7e942c345b39861830a39fe77ba283

## Review — 2026-11-29 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 1 | Recommended: 13
Prior verdict resolved: n/a (first full pass since the 2026-11-26 cross-GDD flag)
Summary: Session 53, Fable ux-designer agent. Cross-review C4 and S1 resolved; S6 open.
- [BLOCKING] S6: a newly unlocked race is Owned but not leading; its Upgrade buttons are live while only the leading race's cards count in a match, and nothing says so (user decision 2026-11-29: the Owned card shows "Not leading: its cards count when it leads"; fixed)
- [RECOMMENDED] 13 items (stale header and statuses; map wallet-counter question closed by the World Map UX spec; Stars & Rewards and World Map rule 6 missing from tables; the map button hidden during a sequence; Save wording; races_visible boundary sentence; and 7 carried items); all applied 2026-11-29, plus reveal_min_time 0.3 s (user)
Receipt note: stamped right after the review, before the revision.
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md a5f3d0cd30cfb02e62156dbbce92f60f07012c9f
Reviewed-Content-Hash: design/registry/entities.yaml 56f55fcee9ad89bc98d22209db730717ff36170d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-26.md 2fc82b5cef9b1df49a905422e4b1147e4628e88f
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 5918734c168b2dc864898a96c74e8c20ea9d1698
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 0c31360ceea334332ae874c0ef6d394c3ea774d2
Reviewed-Content-Hash: design/gdd/currencies-economy.md d8e3e9ac98217cda1dd46c6faf1e36dd34315680
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md bfc1801b73d360524a93f7f0e995fb88d4b4cdaf
Reviewed-Content-Hash: design/gdd/menus-screens.md d7b82413eb8870b2a3d433b12b045fec171aa09e
Reviewed-Content-Hash: design/gdd/world-map-regions.md 4dddf751d788e862c3a8a64de670594d96221f2d
Reviewed-Content-Hash: design/gdd/save-progress.md 40a7b531da799908f59e8d1d204cd7e495f1cc90
Reviewed-Content-Hash: design/gdd/factions.md 4bb70bfe8a635475dbfd322e6083875ea33a1e61
Reviewed-Content-Hash: design/gdd/unit-roster-stats.md ab3543c1c3e7ddc8ef085c8829eb582bc2d8c0a1
Reviewed-Content-Hash: design/gdd/stars-rewards.md d80bf055100072aca29ff615f7e4b6b478603b0f
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md 05a780ed0f2cae84a413e0a0502e50e4b2a13475
Reviewed-Content-Hash: design/gdd/systems-index.md 0a0d41b3688b630919d0308a782ccfc66b7f398d
Reviewed-Content-Hash: design/ux/world-map.md 95ee778332932bf70c6529a3b5073efceb929a07

## Review — 2026-11-29 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 1 | Recommended: 7
Prior verdict resolved: Yes (S6)
Summary: Re-review (session 53, fresh Fable ux-designer agent). S6 resolved; every worked example recomputes.
- [BLOCKING] Edge case l.213 / rule 8 / Revealing row: a message box raised during the reveal "waits", but Screen Flow holds messages only for overlays and transitions; a failed write on the Yes frame showed on the reveal's first frame (user decision 2026-11-29: message first, the reveal starts when no message box is open; being fixed)
- [RECOMMENDED] 7 items (including this log's missing 2026-11-29 entry, now written)
Receipt note: not stamped; the revision began as soon as the review ended.

## Review — 2026-11-29 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 7
Prior verdict resolved: Yes
Summary: Round-3 re-review (session 53, fresh Fable ux-designer agent). The message-first reveal start (rule 8, Confirming / Revealing rows, edge case l.213, AC30) agrees with Screen Flow rule 1 and the overlay_closed(kind) row; no contradiction with the other GDDs, the UX specs or the registry. Header Status was set to Approved before the stamp. Full report kept in session 53 scratchpad re-reviews-3/collection-upgrade-screens.md.
- [RECOMMENDED] design/ux/collection.md still said a message raised during a reveal waits (l.62, 281, 333, AC l.521) (fixed 2026-11-29 in the spec)
- [RECOMMENDED] Stale lines: l.5 "edits 12 and 13 asked" (both applied); rule 9 sentence; Open Questions 2 and 7
- [RECOMMENDED] overlay_closed(kind) listed in menus-screens.md only as an Audio event after UAT-1 (fixed 2026-11-29: a World Map / Collection row raises it from UAT-1)
- [RECOMMENDED] Rule 8's same-frame test has no named read for "a message box is open or opens on that frame"
- [RECOMMENDED] States table l.71 run-on wording
- [RECOMMENDED] The greyed-tap nudge and the UX spec's fixed durations are not in the rule set
- [RECOMMENDED] Registry reveal_min_time note omits "and no message box is open"
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md ec451668af1d74bf5ebeac3c5e21e8ea7665e75c
Reviewed-Content-Hash: design/registry/entities.yaml 0261a201f418c9adaaac65fc00e617f84accc113
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/reviews/collection-upgrade-screens-review-log.md a4e6e02608f236aeadd7735784649d3d182c568a
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md e245c04b69dd30d6fbfe6bec95968d5a6c5a53cf
Reviewed-Content-Hash: design/gdd/menus-screens.md 5484a5ae98af8d57b8c9b9acf53306a81993fb51
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 6ab7b8e21477181a7eac4e61ffd638166d83ef1d
Reviewed-Content-Hash: design/gdd/factions.md b19544e2d293452df61a1027017d50ede3f85632
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 4f04101b5f71dafb237b31227267aa65cd38b06f
Reviewed-Content-Hash: design/gdd/currencies-economy.md d8c574ef18d353bed4ff1a14f4118ac001d1263a
Reviewed-Content-Hash: design/gdd/save-progress.md f0389c8104bde6a5988abc5cfa148f21dfee7c68
Reviewed-Content-Hash: design/gdd/world-map-regions.md 86129a645f102973ac452e6311950a68a2acf893
Reviewed-Content-Hash: design/gdd/stars-rewards.md 5570b4eb8215591c1e0b9e3d664bac5512e3aaf1
Reviewed-Content-Hash: design/gdd/unit-roster-stats.md ab3543c1c3e7ddc8ef085c8829eb582bc2d8c0a1
Reviewed-Content-Hash: design/gdd/touch-mouse-input.md 639301a91b668d9bf0cbb4e4dfafcb3db95f4ed9
Reviewed-Content-Hash: design/gdd/systems-index.md 7e7553882831aeb20583113d8c6bec71cbd8d9a1
Reviewed-Content-Hash: design/ux/collection.md ae9a749bae6b294f703bbacde97b603b5406b932
Reviewed-Content-Hash: design/ux/menus.md 18e9a7fd1fe695cf61112e70f4f07172283931ea
Reviewed-Content-Hash: design/ux/world-map.md c2069c21dbdc2a23d1eb66bb2c5f19821d1df06e

## Review — 2026-12-02 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: S
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 8
Prior verdict resolved: Yes
Summary: Re-review (session 53, Fable ux-designer) after the 2026-12-02 revision: the unlock reveal starts once the confirmation has closed and no message box is open OR WAITING TO SHOW, asking Screen Flow's read-only message_pending() on overlay_closed(confirmation) and each overlay_closed(message) (rule 8, Confirming / Revealing rows, AC30, Interactions). Recommended items open, including stale restatements.
Receipt note: stamped after all 2026-12-02 edits; the accessibility-alignment and pattern edits that followed this review were checked by a focused verification (session 53 scratchpad re-reviews-4/a11y-verification.md) and the UX spec reviewers.
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md eff7a774bc655cd0486a44372c3e4d9b0fce40ba
Reviewed-Content-Hash: design/registry/entities.yaml 9f9d701b6d13ba81486809843770f5ec154d6aae
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/reviews/collection-upgrade-screens-review-log.md da6e760de3860170af5ce299dfbae9efc8dac5a7
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md b3014d469d9ceaff98433cb097a6af224e5e9b3d
Reviewed-Content-Hash: design/gdd/menus-screens.md 5205f28d14f26c6071881af7c569630e15273d1d
Reviewed-Content-Hash: design/gdd/world-map-regions.md 62628ff15613fd38c1d447be6ae887fc69be51ce
Reviewed-Content-Hash: design/gdd/save-progress.md f0389c8104bde6a5988abc5cfa148f21dfee7c68
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md 6ab7b8e21477181a7eac4e61ffd638166d83ef1d
Reviewed-Content-Hash: design/ux/collection.md 5e5b77dd66d6c3f3376b1872f4fa5a7cc94196c9
Reviewed-Content-Hash: design/ux/menus.md 7f9b3c687b622e353a1855dae09675e63070e3a2
Reviewed-Content-Hash: design/ux/world-map.md 27da00e157144f74dc439366f5b0dd2763187b81

## Revision — 2026-12-02, after /review-all-gdds (no verdict change: Approved)
Edits from design/gdd/gdd-cross-review-2026-12-02.md, all user-approved: the scenario fixes (a queued save error withdrawn after a later successful save; Save rule 10 checks after the last migration step; World Map sequences freeze in background) and mechanical consistency fixes (140 edits), and the Green Vale split (region 1 Green Vale = gv-01-03, region 2 Forest = gv-04-05; 109 edits) where they touch this document. Both changesets were verified by focused Fable checks (verdicts and the three fixes they asked for in that report, "Post-fix verification").
Receipt note: not re-stamped; the file changed after its last review, so the next /design-review runs in full.

## Review — 2026-12-02 (gate re-review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 (fixed) | Recommended: 9 (logged, not applied: user's review-cost rule 2026-12-02)
Prior verdict resolved: Yes
Summary: Full lean re-review for the Systems Design → Technical Setup gate (session 53, Fable reviewer) after the 2026-12-02 changesets (Green Vale split, scenario and consistency fixes, the gate decisions, the playtest-warning resolutions). Later edits from the Screen Flow fix confirmed by an Opus check; receipts re-stamped after them. Full report kept in session 53 scratchpad gate-reviews/collection-upgrade-screens.md.
Reviewed-Content-Hash: design/gdd/collection-upgrade-screens.md 45651eca4bdd3b49a4f78c9fca614916f33208a5
Reviewed-Content-Hash: design/registry/entities.yaml f20897fabc755187e44f01ca4ec1466c697fd6af
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/reviews/collection-upgrade-screens-review-log.md 7ba67b1523bdbfc7b97ebdc8520229cac5c36f70
Reviewed-Content-Hash: design/gdd/screen-flow-scene-manager.md c7a0eef57444cdc9bac83372b76f212de07737ac
Reviewed-Content-Hash: design/gdd/menus-screens.md d0e242bed46696f6cd10a8a1bc5a0fb14558b655
Reviewed-Content-Hash: design/gdd/world-map-regions.md 225c227f76432e163654314316c4caa834520c58
Reviewed-Content-Hash: design/gdd/faction-collection-unlocks.md e2c0ceef80a7be3d2af659f9e2fe15c2afc9904e
Reviewed-Content-Hash: design/gdd/factions.md 30d409927c9f4d80b7c3dad6ed4613d3d4dee3f0
Reviewed-Content-Hash: design/gdd/unit-cards-upgrades.md 8b201bf52c328098651814693a2d26110b68f61f
Reviewed-Content-Hash: design/gdd/currencies-economy.md ca1ece350a16cf98bfaf0e10f774bf17004cb827
Reviewed-Content-Hash: design/gdd/save-progress.md d04e5f6124da0c203ff867d377d0fa9d0cd44ee3
Reviewed-Content-Hash: design/ux/collection.md 36d1b3aab448c608d1eca6326aea343588211bd9
Reviewed-Content-Hash: design/ux/menus.md aca834ec398919df93b08e487bd5408b1dd5f6d9
