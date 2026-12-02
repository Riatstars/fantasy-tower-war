# Review Log — Stars & Rewards

## Review — 2026-11-29 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 8
Summary: Full review after the 2026-11-29 reward-chain changeset. The three cross-review blockers that touched this GDD (C2 Win overlay contract, C3 conquest-diamond hook, C5 save block) are resolved and agree with Menus & Screens, World Map & Regions, Save & Progress and Currencies & Economy as they stand. No registry conflicts (12 names searched); every worked example and acceptance-criteria amount recomputed correctly. The recommended items are load-time repair for a beaten level with no held goals, the timing of one log line, unnamed state signals, two migration edge cases and stale status text.
Prior verdict resolved: Yes (Needs Revision from /review-all-gdds 2026-11-26: C2, C3, C5; no earlier entry in this log, which this review creates)
Findings:
- [RECOMMENDED] Rule 9 / Edge Cases: a beaten level with no held goals has best stars rewritten to 0 and is paid the `win` star gold again; on load a beaten level should always hold `win`, repaired with no gold
- [RECOMMENDED] Rule 4 / AC8: the no-`stars`-block log line is "once per load" in the rule and at the win in AC8; Campaign Level Data AC14d logs nothing; say which system logs and when
- [RECOMMENDED] States and Transitions: Tracking to Idle on a loss or quit, and Scored to Idle on the return to the World Map, have no signal in Interactions; `score_win` outside Tracking with no scored match is undefined
- [RECOMMENDED] Rule 10 / Edge Cases: no case for a beaten level with no `star_time`, or for a beaten level whose id this build does not know
- [RECOMMENDED] Rule 8: `held` in the win report should say "held before this win" (Menus rule 4 and AC20 assume it)
- [RECOMMENDED] Header, Dependencies, Cross-References: stale text in about 12 places (Status "In Design"; Campaign Level Data "rule 3" is rule 2; dependency statuses; the bidirectional check; edits 1, 2, 3, 8 not marked applied)
- [RECOMMENDED] AC22 / UI Requirements: button positions cite Menus AC13 in one place and AC6 in two; confirm each (on a second read both are right: AC13 is the screenshot set, AC6 the no-move rule)
- [RECOMMENDED] Acceptance Criteria: no criterion for an unknown goal name in the block, the cap case showing the full amount, the same keep lost twice, or the migration with no stored time
Reviewed-Content-Hash: design/gdd/stars-rewards.md 3949ac93f29c444d49ae639673273575b226efa5
Reviewed-Content-Hash: design/registry/entities.yaml 5b2da14477235f6fbf1b299655efde7af8c8e7ca
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md ddff5db2a4a6a372b09ea5763d6ac22d992e43b2
Reviewed-Content-Hash: design/gdd/save-progress.md 24493996d32a40106aac49888ca8763ebf821e1f
Reviewed-Content-Hash: design/gdd/world-map-regions.md 182fe9dbde888ce2044545a767046634ba89ee35
Reviewed-Content-Hash: design/gdd/menus-screens.md f3c59677b533c2f075cd7908b655373c014a7db1
Reviewed-Content-Hash: design/gdd/currencies-economy.md db1ccc74161da4e08f48ea7c3f11efd65be17e91
Reviewed-Content-Hash: design/gdd/troop-marching-clashes.md 0c3e54851a4da9ed59b5bb51815cde2a7a074b41
Reviewed-Content-Hash: design/gdd/campaign-level-data.md bebcb032b99be10cc46b6249f5c71444ed208aca

Post-review revision (2026-11-29, user-approved): 7 of the 8 recommended items applied to stars-rewards.md after this review (rule 9 `win` repair on load; rule 4 log timing with AC8b; states table without loss/quit signals; migration edge cases; `held` wording; stale statuses and references; AC4 clause, AC25-AC27, AC24 stub note). The AC22 / AC6 citation item needed no edit. The receipt above is for the file as reviewed, so the next check reads CHANGED.
Second post-review edit (2026-11-29, user-approved): wording matched to save-progress.md as revised the same day by session 20: rule 5 and the Save row use `report_block('stars', ...)` / `block('stars')`; rule 9 says the block is stored as reported, Save makes the best-stars comparison at load, a beaten level counts as holding `win` there, and `profile_reset` clears the goals and the win report; rule 10 notes level and economy data load before the profile.

## Revision — 2026-12-02, after /review-all-gdds (no verdict change: Approved)
Edits from design/gdd/gdd-cross-review-2026-12-02.md, all user-approved: the scenario fixes (a queued save error withdrawn after a later successful save; Save rule 10 checks after the last migration step; World Map sequences freeze in background) and mechanical consistency fixes (140 edits), and the Green Vale split (region 1 Green Vale = gv-01-03, region 2 Forest = gv-04-05; 109 edits) where they touch this document. Both changesets were verified by focused Fable checks (verdicts and the three fixes they asked for in that report, "Post-fix verification").
Receipt note: not re-stamped; the file changed after its last review, so the next /design-review runs in full.

## Review — 2026-12-02 (gate re-review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode)
Blocking items: 0 (fixed) | Recommended: 7 (logged, not applied: user's review-cost rule 2026-12-02)
Prior verdict resolved: Yes
Summary: Full lean re-review for the Systems Design → Technical Setup gate (session 53, Fable reviewer) after the 2026-12-02 changesets (Green Vale split, scenario and consistency fixes, the gate decisions, the playtest-warning resolutions).  Full report kept in session 53 scratchpad gate-reviews/stars-rewards.md.
Reviewed-Content-Hash: design/gdd/stars-rewards.md ead4c35d54ffd036992b2f4eaac7d494cbed5144
Reviewed-Content-Hash: design/registry/entities.yaml f20897fabc755187e44f01ca4ec1466c697fd6af
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md c1afa55116b1c2f752e01f9d6deb637beae8e7a9
Reviewed-Content-Hash: design/gdd/save-progress.md d04e5f6124da0c203ff867d377d0fa9d0cd44ee3
Reviewed-Content-Hash: design/gdd/world-map-regions.md 511b93218048dde140424f3c66a80388bb204b6e
Reviewed-Content-Hash: design/gdd/currencies-economy.md ca1ece350a16cf98bfaf0e10f774bf17004cb827
Reviewed-Content-Hash: design/gdd/campaign-level-data.md 3b16d692a382316e9ab587f8c4ee2f70e26ad6a4
Reviewed-Content-Hash: design/gdd/level-state-match-flow.md 26c36ee1ddf5afc2910f81089d4eb878ac67c97a
Reviewed-Content-Hash: design/gdd/menus-screens.md e9dd835a49b3b0fc1a974a11f43bd1a517099e39
Reviewed-Content-Hash: design/gdd/unit-roster-stats.md 7944dd19d590bfba884bceb2a986e934ab104be9
Reviewed-Content-Hash: design/gdd/game-concept.md 936cf985fc96e306679c0fef7894f898eb4f728c
Reviewed-Content-Hash: design/gdd/systems-index.md c9b75f5a78bf26c4c4dd758f1314263a77f167ef
