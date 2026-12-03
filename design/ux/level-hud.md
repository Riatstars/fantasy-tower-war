# UX Spec: Level HUD

> **Status**: Approved (`/ux-review` 2026-12-02, second pass; advisory items open in the review report). Ready for `/team-ui`
> **Author**: user + ux-designer
> **Last Updated**: 2026-12-02 (after `/ux-review`: the Pause button is hidden while paused, and the band's text draws in Info White under the Pause dim, both decided by the user; local review fixes). 2026-11-29: six layout and behaviour decisions made by the user; the game-wide text rule applied: 24 px laid out, 18 px on overflow
> **Journey Phase(s)**: unknown (no `design/player-journey.md`); the match itself, from the first rope to the deciding step
> **Platform Target**: Mobile (iOS, Android), touch primary, portrait 720 × 1,280 logical; PC mouse and the keyboard fallback for desktop playtesting and tests only; no gamepad; no hover-only interactions
> **Template**: UX Spec (with the HUD mode's hierarchy tiers, visual budget and message queue rules folded in)
> **Implements**: `design/gdd/level-hud.md` (rules 1–15, F1–F3, H1, H2, UI Requirements, Open Questions 1, 4, 6); closes the UX flags of `troop-generation.md`, `keep-levels.md`, `rope-links.md`, `troop-marching-clashes.md` and `touch-mouse-input.md` for their HUD elements; also `level-state-match-flow.md` (UI Requirements), `screen-flow-scene-manager.md` (rules 4–7), `campaign-level-data.md` (B2, B6), `stars-rewards.md` (Open Question 1)

---

## Purpose & Player Need

The Level HUD is the match. The player arrives wanting to **read the tug-of-war in one glance and act on it with one thumb**. The screen serves four needs, in this order:

1. **Show who holds what, and how strongly.** Every keep carries its troop count and its rope slots, in place. This is Pillar 2's test: a first-time tester shown a frozen screenshot for two seconds can say who is winning and which keep is in danger (Level HUD AC19).
2. **Answer every touch where the finger is.** A drag draws a rope from the finger; a refused tie shows its cross on the target; a cut leaves a trail. The player never looks away from the keep they are acting on to learn what happened.
3. **Say who is ahead, once, at the top.** One three-segment bar; no clock, no score, no second number.
4. **Say why, in one line, at the bottom.** A refusal's reason or a hint, never two lines, never a panel.

Without this screen the match is invisible. If it is cluttered, Pillar 2 fails; if a plaque lags a capture, it reads as a bug.

**HUD philosophy:** minimal but present. Everything the player needs for a decision is always visible on the table; everything else is one line in a band, or absent. Nothing but plaques sits over the table.

---

## Player Context on Arrival

| Arrives from | Mood to design for | What the HUD must do first |
|---|---|---|
| World Map (node tap), first time ever (gv-01, Armed) | Curious, unsure of the verb | Hold still. Nothing moves until the first rope; the strip says "Tie a rope to begin" and, after 3 s with no press, a ghost drag shows the gesture |
| World Map (node tap), later levels | Ready, a little tense: the rival acts at once | Be fully drawn behind the cover so the first frame is readable; no intro, no countdown |
| Lose overlay → Retry | Stung, wants another go now | The same board, instantly; no message carried over from the lost match (on gv-01 the Armed hint, and after 3 s the ghost, show again) |
| Win overlay → Next level | Rolling, confident | The title tag is the only thing that says "new level"; the board does the rest |
| Pause → Resume | Interrupted, re-orienting | The board exactly as it was, the strip message kept with its time left |
| Pause → Restart → Yes | Deliberate reset | As Retry |

Sessions are short and one-handed. The player's keep sits low on the table (y 1,060–1,110 on every Green Vale level), so the thumb works from the bottom up and the hand often covers the lower fifth of the screen (Open Question 6).

---

## Navigation Position

Title → World Map → **Level**. The Level is a top-level screen (Screen Flow rule 1); the HUD is everything drawn on it. Four overlays sit over it and freeze it: Pause, Confirmation (from Pause), Win and Lose. The HUD stops at the overlay's dim: the overlays are `design/ux/menus.md`.

---

## Entry & Exit Points

| Entry source | Trigger | Player carries this context |
|---|---|---|
| World Map | Tap an Unlocked or Beaten node | The level id. A fresh match: Armed on a level with `wait_for_first_rope` (gv-01), Running otherwise |
| Win overlay | Next level | The next level id; a fresh match |
| Lose overlay | Retry | The same level id; a fresh match |
| Pause → Confirmation (Restart) | Yes | The same level id; a fresh match. The strip holds no message from the old match (it belonged to that match); on gv-01 the Armed hint shows again |
| Pause overlay | Resume, Back, P | The same match, unfrozen. The strip keeps its message and its remaining time (GDD AC4) |

| Exit destination | Trigger | Notes |
|---|---|---|
| Pause overlay | Pause button, phone Back, Esc, P, app to background | Only while `pause_allowed` is true. The HUD is frozen beneath a Deep Wood dim |
| Win or Lose overlay | Level State asks for it, `end_delay` (1.5 s) after the deciding step | Not a player action. The board is frozen from the deciding step; the strip is cleared and the Pause button hidden for the whole delay |
| World Map | Pause → Quit → Yes; Win or Lose → World Map | The HUD is discarded with the match |
| World Map with a message box | The level failed to load | The HUD is never shown: the cover returns to the map (Screen Flow rule 11) |

---

## Layout Specification

Sizes are in logical px on the 720 × 1,280 table frame (about 0.09 mm per px on a phone). The **table layer** is in table pixels and scales with the table; the **screen layer** (top band, Pause corner, bottom strip) anchors to the display's safe area (GDD rule 2). On a 9:16 display the two coincide, and every coordinate below is given for that case. Exact styles are provisional until art bible §7 exists; the rules they must meet are in `design/accessibility-requirements.md` (committed 2026-12-02). Every size here is a data-file value (GDD rule 15), named in backticks where the GDD or the registry already names it.

**Text rule** (game-wide, decided by the user, 2026-11-29): text is laid out at 24 px or more; only a string that would overflow its limit may shrink, down to `min_font_px` (18), before it truncates; truncated text always ends in an ellipsis, "…" (decided 2026-12-02, user).

**Decided by the user, 2026-11-29:**

| Topic | Decision |
|---|---|
| Top band layout | Stacked rows: the title, then the two labels above the bar's ends, then the 500 px bar. A 500 px bar with both labels needs about 727 px on one row and only 584 px lie left of the Pause corner |
| Pause button on shrunk bands | It keeps its 96 px hit area in the corner, exempt from the band shrink, guarded by a new check, H2 |
| The `time` star goal during play (UAT-2) | Nothing on the HUD. The Pause panel shows the elapsed time and the star time (`design/ux/menus.md`); this answers Stars & Rewards Open Question 1 |
| Armed hint (GDD Open Question 4) | The text, plus a ghost drag after 3 s with no press |
| Strength bar mid-point (GDD Open Question 6) | A static centre notch |
| The beat's "+N" | Drawn beside the plaque on owned keeps |

### ASCII Wireframe

gv-03 "Crossroads", mid-match, default top band (band limit 97 px on this level).

```
 0                                                 720
 +----------------------------------------------------+ 0
 | [Green Vale 3 · Crossroads]              +------+  |   title tag, y 8-40
 | (sun) You 41              Rival 52 (cres)|  ||  |  |   labels, y 44-70       K: Pause, art 64,
 | [#######:.........|.........:#########]  +------+  |   bar 500 x 14, y 74-88    hit 616-712 x 0-96
 |- - - - - - - - - - - - - - - - - - - - - - - - - - | 100  top band limit (97 on gv-03)
 |    /R\                                    /R\      |
 |   [ 22 ]  rival keep (130,210)           [ 30 ]    |   plaque 36 px under the base
 |    <> <>  slot runes                      <> <>    |   slot row 26 px under the plaque
 |      \                                             |
 |       v v v  rival rope (dashed, chevrons)         |
 |                    /N\                             |
 |                   [ 12 ]   neutral: no slot runes  |
 |                                                    |
 |   /N\              /P\                 /N\         |
 |  [ 10 ]           [ 31 ] +2           [ 10 ]       |   "+N" beside the plaque
 |                    <*><*>                          |   <*> lit, <> empty
 |                    o  "Level 2 · 2 ropes"          |   float text above the keep
 |                    o   (rises 30 px, 1.6 s)        |
 |                    o   player rope (solid, beads)  |
 |    /N\             o                 /N\           |
 |   [  8 ]           o          (X)<- [  8 ]         |   refusal cross on the resolved target
 |                    o        . '      ring          |   preview rope, greyed
 |                    o    . '                        |
 |                   /P\ '   <- finger                |
 |                  [ 18 ]   player keep (360,1100)   |
 |                    <*>                             |   lowest slot row ends near y 1,177
 |- - - - - - - - - - - - - - - - - - - - - - - - - - | 1220 bottom strip limit
 |     [ Level 1 keep: only 1 rope. Grow it or cut one. ]  |   strip tag, y 1,228-1,272
 +----------------------------------------------------+ 1280
```

Keep positions are the level data's (the prototype's layouts); counts and ropes are illustrative.

### Layout Zones

| Zone | Area (logical px, inside the safe area) | Contents | Rule |
|---|---|---|---|
| **P: Play area** | The full table, 720 × 1,280 | Terrain, keeps, plaques, slot runes, ropes, pawns, the preview, ring, cross and trail, float text | Keep centres obey Campaign Level Data B2 (x 78–642, y 113–1,202) and B6 = H1 (y 213–1,142 at baseline). Letterboxed or pillarboxed off 9:16; never scrolls or zooms |
| **T: Top band** | x 16–600, y 0 to the level's band limit (`hud_top_px` 100, less on a level that breaches H1: 97, 87, 77 on gv-03/04/05) | Title tag, the two bar labels, the strength bar | A layout budget, not a drawn panel: three separate Ink tags float over the terrain. Nothing in it is drawn below the band limit, so it never covers a keep's touch circle (H1). Not interactive: touches pass through to the table |
| **K: Pause corner** | Hit area x 616–712, y 0–96; art x 632–696, y 12–76 | The Pause button | **Exempt from the band shrink** (decided 2026-11-29). New check **H2**: no keep's touch circle (centre `keep_hit_lift` above the keep, radius `keep_hit_radius`, the data radius; decided 2026-11-29, user) may intersect this rectangle. Green Vale passes at baseline: nearest are gv-04 (4.9 px clear) and gv-03 (5.2 px clear) |
| **B: Bottom strip** | y 1,220–1,280 (`hud_bottom_px` 60); the tag at y 1,228–1,272, centred on x 360, at most 688 px wide | The message strip | One tag, one line. Not interactive. Shrinks per level if a keep's base circle would enter it (GDD H1); no Green Vale level does (max y 1,110 against 1,142) |
| **(reserved) Mute slot** | Left of K: hit x 520–616, y 0–96 | Nothing in UAT-1 (GDD rule 11) | Reserved, not validated: at a 96 px hit area it fails H2 on gv-04 (Open Question 9) |

**Top band rows** (decided 2026-11-29: stacked). The title sits on row 1, the labels on row 2 directly above the bar's two ends, the bar on row 3, left-aligned at x 16–516. This keeps `bar_width_px` at the GDD's 500 (and its AC1, AC21 numbers) and gives every troop the most pixels.

| Variant | Used when the level's band limit is | Title tag | Labels row | Bar (frame) | Lowest pixel |
|---|---|---|---|---|---|
| **Default** | ≥ 90 px (gv-01, gv-02, gv-03) | y 8–40 | y 44–70 | y 72–90 (bar y 74–88) | 90 |
| **Compact** | 74–89 px (gv-04 at 87, gv-05 at 77) | y 2–30 | y 30–56 | y 56–74 (bar y 58–72) | 74 |
| **No title** | 44–73 px | Hidden (the Pause panel carries it) | y 0–26 | y 26–44 | 44 |
| **Bar only** | 18–43 px | Hidden | Hidden; the end caps stay | y 0–18 | 18 |
| Below 18 px | A level-data defect | — | — | Drawn at y 0–18 over the table | Development warning; Open Question 10 |

The drop order (title, then labels, never the bar) is the information hierarchy below. No type shrinks to make a variant fit.

**Which limit picks the variant.** The variant is chosen from the *effective* limit: the level's band limit plus the height of the letterbox space above the table (0 on a 9:16 display). So gv-05 uses Compact on a 9:16 display (77), and Default on any display with 13 px or more above the table (an 18:9 phone has 80 px, a 19.5:9 phone 140 px).

### Component Inventory

| Component | Zone | Type | Content | Interactive | Pattern |
|---|---|---|---|---|---|
| Keep sprite | P | Art, above ropes and pawns | One of three silhouettes by `level` (64 / 96 / 124 px tall, art bible §3), in the owner's colours and marks; from UAT-2 by the owner's race | Via Input's hit test (a 78 px circle centred 35 px above the base), not the HUD | — |
| Plaque | P | Table HUD tag | Ink tag at 85%, clipped corners, centred `plaque_offset_px` (36) below the base; `troops` in Info White bold at `plaque_font_px` (**24**, the text rule; the GDD and the registry now say 24); by F3 42–54 px wide and 31 px tall; the owner's colour on its edge only | No | New: *table tag* |
| Slot runes | P | Icon row | `max_ropes[level]` diamond rune sockets, `slot_row_offset_px` (26) below the plaque centre, `slot_spacing_px` (16) apart; **lit and solid** when a rope is Active or Extending, **empty outline** when free. Owned keeps only (the player's and the rival's). Lit colour: the owner's rope-rune colour, Heraldic Gold for the player and Crimson for the rival; empty sockets in Ink (decided 2026-11-29) | No | New: *slot row* |
| Rope | P | Line of runes | Player: round beads on a solid line. Rival: barbed chevrons on a dashed line. Extending, Active (send pulse) and Fading (sag, grey) per Rope Links. Each on its own lane, 16 px apart | The player's ropes via Input's hit test; the rival's never | — |
| Pawn | P | Small figure | Owner colours and helm shape, on its lane, bobbing; from UAT-2 one figure per unit kind and a veteran mark | No | — |
| Preview rope | P | Transient line | From the origin keep to the finger, snapping to the resolved target; Info White. Not drawn while `over_origin` is true | No | New: *drag preview* |
| Target ring | P | Transient ring | A 4 px Info White ring with an Ink edge, 156 px across, centred on the resolved target's touch circle | No | Part of *drag preview* |
| Refusal cross | P | Transient icon | UI Red X with a white edge in a parchment ring, 56 px across, centred on the resolved target's touch circle, over a greyed preview. The only X in the game | No | Part of *drag preview* |
| Swipe trail | P | Transient line | A thin Info White trail behind the pointer, fading within 0.25 s | No | New: *swipe trail* |
| Beat number "+N" | P | Float text | "+1", "+2" or "+3" in the owner's light colour with an Ink outline, like the capture word (Troop Generation Visual; the outline added 2026-12-02 for contrast on the ground), at `plaque_font_px`, starting 6 px right of the plaque, rising 16 px over 0.5 s, on owned keeps only (decided 2026-11-29; Troop Generation Visual) | No | *Float text* |
| Level-rise text | P | Float text | "Level L · N ropes", 24 px bold, Accent Gold with an Ink outline; starts 8 px above the sprite's top, rises `float_rise_px` (30) over `float_time` (1.6 s). No text on a drop | No | New: *float text* |
| Capture word | P | Float text | "Taken!", "Lost!" or "Seized", 24 px bold in the captor's light colour with an Ink outline, same anchor and life as the level-rise text (Troop Marching UI Requirements) | No | *Float text* |
| Armed ghost | P | Looping hint | A dashed Info White ghost rope at 50% from the player's keep to its nearest neutral keep (lower id on a tie), with a 40 px touch ring travelling along it (decided 2026-11-29) | No | New: *ghost gesture* |
| Title tag | T | Table HUD tag | "[Region] [order] · [Name]", 24 px, Info White on Ink; grows to `title_max_px` (420), then the text shrinks to `min_font_px` (18), then truncates with an ellipsis; one line | No | *Table tag* |
| Bar labels | T | Text with a cap icon | Left: a 20 px sun cap, then "You N", left-aligned at x 16. Right: "Rival N", then a 20 px crescent cap, right-aligned at x 516. 24 px bold in the owner's light colour on an opaque Ink tag. The neutral segment has no label | No | — |
| Strength bar | T | Three-segment bar | `bar_width_px` (500) × `bar_height_px` (14) in a 2 px Ink frame at x 16–516; player, neutral, rival by F1; no easing. A static **centre notch** at x 266 (decided 2026-11-29) | No | New: *tug bar* |
| Pause button | K | Icon button | 64 px Ink tag with clipped corners and a two-bar Info White glyph; 96 px hit area | Yes, while `pause_allowed` | Table HUD button |
| Message strip | B | Table HUD tag | One line, 24 px, Info White on Ink, 44 px tall, sized to its text plus 16 px padding each side, at most 688 px wide; then the text shrinks to `min_font_px` (18), then truncates with an ellipsis | No | New: *message strip* |

Draw order, bottom to top: terrain and decor; ropes; pawns; keeps (fixed layers, ADR-0006: a pawn entering or leaving a keep passes behind it); plaques and slot runes; effects; float text; preview, ring, cross and trail; the Armed ghost; then the screen layer.

**Float text rules** (the GDDs give the rise and the life, not the place). One float line per keep at a time: a newer one replaces the older, and on one step a capture word beats level-rise text (the GDD lets the capture burst win the keep's effect slot). The line is clamped 16 px inside the frame's left and right edges. If fewer than 62 px lie between the sprite's top and the level's band limit, the line is instead drawn 20 px under the slot row and fades in place without rising, so it never enters the top band and never crosses the keep's own plaque. There it may cross the sprite of a keep directly below (gv-05's centre column); float text is drawn above every sprite (draw order), so it still reads.

### Information Hierarchy

| Rank | Information | How it reads | Tier | Always visible? |
|---|---|---|---|---|
| 1 | Who owns each keep and how many troops it holds | Sprite colours and marks; the plaque number | MUST KEEP | Yes |
| 2 | Where troops are flowing | Ropes and pawn streams | MUST KEEP | Yes |
| 3 | The answer to my touch | Preview, ring, cross, trail | MUST KEEP | During a gesture |
| 4 | Rope capacity, mine and the rival's | Slot runes; the silhouette | MUST KEEP | Yes, on owned keeps |
| 5 | Who is ahead overall | The strength bar | MUST KEEP | Yes |
| 6 | Why a tie was refused; what to do first | The strip | SHOULD KEEP | For `strip_time`, or while Armed |
| 7 | The exact totals | "You N", "Rival N" | SHOULD KEEP | Yes; hidden only in the Bar-only variant (the caps and segments carry it) |
| 8 | How to pause | The Pause button | SHOULD KEEP | Yes while `pause_allowed`; phone Back also pauses |
| 9 | Which level this is | The title tag | CAN HIDE | Yes; hidden in the No-title variant (the Pause panel carries it) |
| — | Clock, star-time target, `keeps_lost`, incoming-pawn counts, a level number on the keep | — | ALWAYS HIDE | Never (GDD rule 9; decided 2026-11-29; Stars & Rewards rule 3; Troop Marching UI; Keep Levels UI) |

**Visual budget.** The screen layer shows at most 5 elements (title, two labels, bar, Pause) plus the strip, and covers at most 13% of the frame (a 100 px band and a 60 px strip of 1,280). The table layer adds, per keep, at most one plaque, one slot row, one float line and one "+N". Ranks 1–5 are never dropped; the drop order under a shrunk band is rank 9, then 7.

---

## States & Variants

### Match states (the HUD mirrors Level State and Screen Flow; it has no state machine)

| State | Table layer | Top band | Strip | Pause button | Table input |
|---|---|---|---|---|---|
| **Loading** | Not drawn: behind the transition cover | — | — | — | Locked |
| **Armed** (gv-01) | Drawn, nothing moves; the preview works; the Armed ghost after `armed_ghost_delay` | Title, labels, bar at the starting values | "Tie a rope to begin" unless a refusal or the cursor hint shows | Shown | Ties |
| **Running** | Live | Live, no easing | By priority (F2) | Shown | Ties and cuts |
| **Ending** (`end_delay`, 1.5 s) | Frozen as it was on the deciding step, pawns included; running effects finish, none start | Frozen | Cleared on the deciding step | Hidden on the deciding step | Locked; a gesture in progress is cancelled and its preview vanishes |
| **Closed** (Win or Lose overlay up) | Beneath the overlay's dim | Beneath | Cleared | Hidden | Locked |
| **Paused** (Pause, a Confirmation from it, or a message box over a live level: Screen Flow's pause state true while Level State is Armed or Running; GDD rule 13) | Frozen beneath a Deep Wood dim. A capture word or "+N" frozen on screen draws in Info White with its Ink outline while the match is paused, by the same rule as the bar labels (about 5.8:1 against the outline; in an owner's light colour it would be about 3.0:1 or 2.4:1), and returns to the owner's light colour on Resume or when the box closes (decided 2026-12-02, user). Level-rise text stays Accent Gold (about 5.2:1 under the dim) | Beneath the dim. The title and both bar labels draw in Info White while the Pause dim is up, so they keep at least 4.5:1 under it (about 5.8:1 on their opaque tags with `pause_dim` at 45%; the title and strip about 5.0:1; decided 2026-12-02, user); the labels return to the owner's light colour on Resume | Kept as it was (already Info White); its timer stops | Hidden while the overlay is up; shown again on Resume (decided 2026-12-02, user; GDD AC10; `design/ux/menus.md`, Pause) | Locked |

### Transient messages and float text (queue rules)

| Message | Trigger | Where | Lasts | At most | Priority and queue |
|---|---|---|---|---|---|
| Rope refusal (4 reasons, 6 strings) | `tie_refused` with `slots`, `reverse`, `duplicate` or `not_yours` | Strip | `strip_time` (2.4 s) | 1 | Highest. A new one replaces the old and restarts the timer. Never queued. `self` and `blocked` raise no text |
| Cursor hint "Right mouse cuts a rope" | `hint_shown("cursor")`, once per app launch, desktop only | Strip | `strip_time` | 1 | Second. A refusal replaces it and it does not come back |
| Armed hint "Tie a rope to begin" | State is Armed | Strip | While Armed | 1 | Third. Returns when a higher message expires |
| Tutorial prompt (after UAT) | Tutorial | Strip | Tutorial's | 1 | Lowest |
| Level-rise text, capture word, "+N" | `level_rose`, `keep_captured`, a beat | At the keep | 1.6 s, 1.6 s, 0.5 s | One float line per keep, plus one "+N" | Capture word beats level-rise text on the same step; a newer line replaces an older one. Never queued: a late float text would lie about when it happened |

Timers count unpaused rendered time, not match steps (GDD States and Transitions), so a message shown while Armed still expires and a pause never spends it.

### Board variants

| Variant | Trigger | What the HUD shows |
|---|---|---|
| **Keep at the cap** | `troops = troop_cap` (60) | A glint sweep across the plaque every `glint_period` (2.5 s), never steady |
| **A side with no keep, pawns still marching** | — | Its segment is 0 px and its label reads "0"; its pawns are still drawn. No loss is shown (Troop Marching UI) |
| **Every keep at 0** | A warned level | Three grey thirds (167 / 166 / 167); both labels "0" |
| **A side under 1 px** | Tiny share | Its segment is drawn 1 px wide |
| **Opposite ropes on one pair** | Both sides rope the same two keeps | Two lanes 16 px apart, the player's on its own right; the clash point sits between them |
| **Capture and beat on one step** | — | The capture burst and word win; the pop and "+N" are dropped; the plaque recolours on that step |
| **Shrunk top band** | The level breaches H1 (gv-03, gv-04, gv-05) | The band variant from the table above. The Pause corner does not move or shrink |
| **Long title or strip text** | A long name or a later locale | The tag grows to its limit, then the text shrinks to 18 px, then truncates with an ellipsis; never two lines (Accessibility, Localization) |

### Build variants

| Build | What's added |
|---|---|
| **UAT-1** | Everything above. One pawn figure per owner (the `human_t1` soldier); human keep silhouettes for every owner. No mute button |
| **UAT-2** | One pawn figure per unit kind at the kind's `size` (drawing only); the **veteran mark**, a small silhouette addition in the owner's trim, same size, no glow; keep sprites by the owner's race (a neutral keep and a race with no art use the human set). **Nothing for stars** (decided 2026-11-29): no clock, no star-time target, no keeps-lost count. The Pause panel shows the elapsed time and the level's star time instead (`design/ux/menus.md`) |
| **Vertical Slice** | The mute button, if Audio keeps it on the HUD (Open Question 9); Settings is reached from Pause, not the HUD |
| **After UAT** | Tutorial prompts in the strip and highlight requests on a keep or rope; Accessibility overrides for `plaque_font_px`, bar height and high contrast |

### Error, loading and platform variants

| Variant | Trigger | What changes |
|---|---|---|
| **Loading** | — | None of its own: the cover stays up until the first frame is fully drawn; no spinner, no partly drawn board |
| **Load failure** | The level cannot be built | The HUD is never shown; Screen Flow returns to the World Map with its message box |
| **Message during Ending** | A failed flush on the deciding step | Nothing on the HUD: Screen Flow holds the message until the result overlay has closed (its rule 1) |
| **Unknown pawn kind** (UAT-2) | A kind with no figure | Drawn as `human_t1`, logged once per kind |
| **Taller than 9:16** | Most phones | The table is letterboxed with a Deep Wood fill; the top band, Pause corner and strip anchor to the safe area and sit in the extra space, so the band uses the Default variant on every level |
| **Wider than 9:16** | Tablets, desktop windows | The table is pillarboxed; the band and strip keep their table-relative heights (H1 still governs); the Pause corner anchors to the table's right edge, not the display's, so it stays beside the bar |
| **Notch or system bar** | Real phones | The band anchors below the safe-area inset. UAT-1 accepts overlap as a known defect (GDD Open Question 3) |
| **Desktop (mouse, keyboard)** | PC playtesting | The same states; no hover states; the cursor never changes. The cursor hint may show once per launch |

---

## Interaction Map

Inputs covered: touch (primary), mouse and the keyboard fallback (desktop playtesting and tests). The HUD owns one control, the Pause button. Every table gesture is Touch & Mouse Input's; the rows below state the feedback the HUD draws for it.

| Component | Action | Touch | Mouse | Immediate feedback (HUD) | Outcome |
|---|---|---|---|---|---|
| Pause button | Tap | Press and release inside the 96 px area | Left click | On press: the tag's edge turns Info White for `press_time` (0.08 s) | `pause_pressed` → Screen Flow opens Pause. Spec dependency: `design/ux/menus.md` (Pause) |
| Pause button | Press, slide off, release outside | — | — | The press state is undone | Nothing. The press never starts a table gesture (Input rule 3) |
| Own keep | Drag (tie) | Press on the keep, move ≥ `drag_threshold` | Left drag | Next rendered frame: the preview rope from the keep to the finger. Over a keep: the rope snaps to the resolved target and the ring appears on it (on the nearer keep when F6 redirects) | On release over a keep: `tie_released`; the rope extends from the step of the release |
| Own keep | Drag over a target Rope Links would refuse | Same | Same | The preview greys and the refusal cross shows on the target, before release | On release: no rope; the strip shows the reason (none for `self`) |
| Own keep | Drag back over the origin | Same | Same | The preview rope is not drawn (`over_origin`) | Release ties nothing |
| Own keep | Drag, release over empty space | Same | Same | The preview vanishes on the next rendered frame | No tie, no message |
| Own rope | Tap (cut) | Tap within the rope's touch radius | Right click | The rope parts at its middle, sags and fades over `rope_fade_time` with a rune scatter | `cut_tapped` |
| Empty space, a rope, a keep that is not the player's | Swipe (cut) | Press and move ≥ `drag_threshold` | Right drag | The trail follows the pointer; each rope crossed parts at the crossing point | `cut_swiped` per rope |
| Rope or empty space | Left press (desktop) | — | Left click or drag | Once per launch: the strip shows "Right mouse cuts a rope" | Nothing else |
| Rival or neutral keep | Tap | Tap | Left click | None | Nothing |
| Plaque, slot runes, title, labels, bar, strip, float text | Tap | Any | Any | None | Passes through to the table beneath; the screen layer's tags take no input |
| Any gesture | Cancelled (lock, origin captured, OS cancel) | — | — | Preview, ring, cross and trail vanish on the next rendered frame | `gesture_cancelled` |
| Second finger | Press while one is down | Ignored | — | None | One preview only |
| Keyboard (desktop, tests) | Tab, arrows, Space or Enter, X | — | — | With a keep and a target selected: the same preview and ring as a drag | The same tie and cut events. A selected keep with no target has no cue yet (Open Question 11) |
| Phone Back, Esc, P | Press | Back | Esc, P | The Pause button shows its press state: Back shows the press look of the control it stands for on every screen (decided 2026-12-02, user) | Pause opens while `pause_allowed`; ignored in Ending |
| App to background | — | — | — | — | Pause opens while `pause_allowed` |

**Haptics:** none in UAT-1. Touch & Mouse Input reserves a very short tick on a tie and a cut (its Open Question 4); the HUD plays nothing itself.

---

## Data Requirements

| Data | Source system | Read / Write | Notes |
|---|---|---|---|
| `troops`, `owner` per keep; "keep gained troops (keep, amount)", "keep reached cap" | Troop Generation | Read, every frame; events | Plaque, bar (F1), beat pop, "+N", glint |
| `level`, `max_ropes[level]`; `level_rose`, `level_dropped` | Keep Levels | Read; events | Silhouette, slot count, level-rise text |
| Rope states, end points, lane, owner, age; `tie_legal(origin, target)`; `tie_refused(reason)`; `rope_tied`, `rope_cut` | Rope Links | Read, every frame; events | Ropes, lit slots, the cross, the strip |
| `pawns()` (position, lane, owner, unit kind, veteran mark); `pawn_clashed`, `keep_hit`, `keep_reinforced`, `keep_captured` | Troop Marching & Clashes | Read, every frame; events | Pawns, flashes, capture burst and word |
| Drag feedback (pointer, origin, resolved target, `over_origin`), swipe trail, `pointer_active`, `hint_shown("cursor")` | Touch & Mouse Input | Read, every rendered frame, Armed included | Preview, ring, trail, cursor hint, the Armed ghost |
| State (Armed, Running, Ending, Closed), `pause_allowed` | Level State & Match Flow | Read | Strip, Pause button, the Armed ghost |
| Region name, level `order`, level `name`; keep positions; the level's band limits (B6) | Campaign Level Data | Read at build | Title; the top band variant; the H2 check |
| Pause state | Screen Flow & Scene Manager | Read | Strip timer; frozen beneath overlays; with Level State's state (Armed or Running), the paused changes of GDD rule 13 (Pause button hidden, band text Info White); not under Win and Lose (state Closed) |
| Unit kind `id`, `size` (UAT-2) | Unit Roster & Stats | Read | Pawn figure |
| `race_of(owner)` (UAT-2) | Factions | Read at build | Keep sprite set |
| Strip texts, labels, float texts | UAT-1 strings data file | Read | Keys owned by the defining GDDs (GDD rule 15) |
| Sizes, offsets, timings | The HUD's UI data file | Read | Existing: `plaque_font_px`, `plaque_offset_px`, `slot_row_offset_px`, `slot_spacing_px`, `bar_width_px`, `bar_height_px`, `hud_top_px`, `hud_bottom_px`, `title_max_px`, `strip_time`, `pop_time`, `glint_period`, `float_time`, `float_rise_px`; `min_font_px` (18, game-wide; replaces `strip_min_font_px`). Named by the GDD since 2026-11-29: `pause_hit_px` (96), `armed_ghost_delay` (3.0 s), `beat_num_gap_px` (6), `beat_num_rise_px` (16), `beat_num_time` (0.5 s), `float_min_room_px` (62). Still to be named in the data file: the band variants' row positions, the Pause art size, the notch size |

The table layer is real-time: it reads published state every frame and a frame with no data change draws the same picture. The HUD owns no game state and writes to nothing. **Architecture flag:** drawing up to 600 pawns and 45 ropes each frame is a draw-budget question (GDD Open Question 5, Technical Setup's phone test), not this spec's.

---

## Events Fired

| Player action or moment | Event fired | Payload | Persistent state? |
|---|---|---|---|
| Tap the Pause button | `pause_pressed` | none | No |
| Everything else on the HUD | none, on purpose | — | No |

The HUD is read-only (GDD rule 1). Ties, cuts and gesture events are Touch & Mouse Input's; refusals are Rope Links'. Audio and Feedback & Juice (after UAT-1) listen to the same owner events the HUD draws from, so the HUD needs no events of its own. One playtest question would need an event the HUD does not raise today: how often is a tie refused per level, and for which reason? `tie_refused(reason)` already exists (Rope Links) and analytics can count it there.

---

## Transitions & Animations

| Moment | Animation | Duration (data) |
|---|---|---|
| **Enter** the Level | Screen Flow's cover fades out over a fully drawn board | `cover_fade` (0.15 s) |
| **Exit** to the World Map or a new match | The cover fades in; input is locked | `cover_fade` |
| Pause, Win, Lose over the Level | Screen Flow's overlay fade; the HUD is frozen beneath the dim | `overlay_fade` (0.2 s) |
| Beat | The plaque number scales 1.0 → 1.25 → 1.0; "+N" rises 16 px and fades | `pop_time` (0.25 s); 0.5 s |
| Cap | A highlight sweeps across the plaque, at most 25% brighter | Every `glint_period` (2.5 s) |
| Level rise | The new empty socket appears on the same step; the storey builds (about 0.4 s, Keep Levels' art); the text rises 30 px and fades | `float_time` (1.6 s) |
| Level drop | The socket vanishes; a crumble, about 0.3 s; no text | — |
| Capture | Flag burst in the new owner's colour; the plaque edge recolours on that step; the capture word rises and fades. The burst counts as a flash (decided 2026-12-02, user): it does not start within `keep_flash_gap` of that keep's last flash start, and when it starts it is that keep's flash for the step. The recolour, the banner change and the word always show | Burst ≤ 0.6 s; word 1.6 s; `keep_flash_gap` (21 steps) |
| Hit, reinforce | A flash on the plaque edge in the arriving pawn's owner colour. A keep starts a new flash only when `keep_flash_gap` (21 match steps, 0.35 s) has passed since its last flash or capture burst started; an arrival inside the gap draws no flash and the number still changes on that step | `arrival_flash_time` (≤ 0.25 s); `keep_flash_gap` (21 steps, 0.35 s) |
| Rope tied | The line draws from origin to target; the far pin lights | `rope_extend_time` (0.2 s) |
| Rope active | A pulse travels the rope on each send | Every `send_interval` (0.6 s) |
| Rope cut | Both halves sag and fade to grey from the cut point; a rune scatter | `rope_fade_time` (0.9 s) |
| Pawn fallen | Fades with a dust puff and steel sparks | `pawn_fade_time` |
| Preview, ring, cross | Appear and vanish with no fade: the next rendered frame | — |
| Swipe trail | Fades behind the pointer | 0.25 s |
| Strip message | Fades in 0.1 s; fades out 0.2 s at the end of its time; a replacement swaps with no fade | `strip_time` (2.4 s) |
| Armed ghost | After 3.0 s with no press while Armed: the touch ring travels the ghost rope in 1.2 s, rests 0.8 s, repeats. Hides while Input's `pointer_active` is true (a table press; Pause, Resume and other buttons do not count); the delay restarts on release or cancel if the match is still Armed; a pause only stops it | `armed_ghost_delay` (3.0 s) |
| Strength bar, plaque numbers | **No animation, no easing**: the value on screen is the value now | — |
| Pause button | Appears and hides with no fade (it hides on the deciding step, and while Pause or Confirmation is up) | — |
| Bar labels, capture words and "+N" while paused | Switch to Info White on the frame the Pause overlay (or a message box over a live level) opens and back to the owner's light colour on Resume or when the box closes, with no fade (decided 2026-12-02, user) | — |

**Reduced motion** (Accessibility, Alpha; a data flag from day one): the beat pop and "+N" rise are removed (the number still changes on the frame; "+N" fades in place); the cap glint becomes a steady notch-shaped gold mark on the plaque's top edge; float texts fade in place without rising; the Armed ghost becomes a static dashed line with the ring resting on the target keep; pawns stop bobbing but still move. Rope extension, the send pulse and the cut stay: they carry state. Nothing on this screen flashes more than 3 times a second: a keep under several ropes starts at most one flash, an edge flash or a capture burst, per `keep_flash_gap` (21 match steps, 0.35 s), so at most 3 in any second (GDD rule 7; accessibility requirement V8). Feedback & Juice may restyle the flash and the burst and may not remove the gap.

---

## Input Method Completeness Checklist

No gamepad (Platform Target), so its block is dropped.

**Touch**
- [x] All touch targets at least 96 logical px on the short side (Touch I1): the Pause button is 96 px; keeps are 156 px circles (Input's)
- [x] Swipe gestures don't conflict with system swipes: a cut swipe starts inside the table; the bottom strip keeps 60 px clear above the system gesture edge, and the iOS back swipe goes to Screen Flow as Back (Input rule 13)
- [x] Every table action works one-handed in portrait. The Pause button is top-right, out of thumb reach on purpose (no accidental pause); the phone's Back pauses too
- [x] Long-press: none. A held press on an own keep that never moves `drag_threshold` does nothing on release

**Mouse** (desktop playtesting)
- [x] Hover states: none, by design
- [x] Hit targets: Pause 96 px
- [x] Right-click: cuts (Input rule 5); the once-per-launch hint teaches it
- [x] Scroll wheel: ignored; the table never scrolls or zooms

**Keyboard** (desktop playtesting and automated tests; never required on a phone)
- [x] P pauses and resumes; Esc is Back; M is reserved for mute (Vertical Slice)
- [x] Tab, arrows, Space or Enter and X drive ties and cuts with the same preview and ring (Input rule 12)
- [ ] A selected origin keep with no target chosen has no visible cue (Open Question 11)

---

## Accessibility

The committed tier is **Basic, with extras** (`design/accessibility-requirements.md`, decided by the user, 2026-12-02). This spec meets that document's requirements as follows (V1–V3, V7–V9, M1–M3, P1); where the two differ, that document wins:

- **Text contrast:** Info White `#F7F3E8` on an Ink `#1A1216` tag is about **16:1** on solid Ink, and stays above 10:1 with the tag at 85% over the lightest ground (snow). The bar labels use the owner's light colour, which is weaker (about 6.8:1 for blue, 5.1:1 for crimson on solid Ink), so **the label tags are opaque Ink**, not 85%; both pass the 4.5:1 that 24 px text needs (24 logical px is about 12 dp, so it is not large text; large text starts at 48 px, or 38 px bold).
- **Text contrast while paused** (decided 2026-12-02, user): under the Pause dim (Deep Wood at 45%) the owner's light colours would fall to about 3.0:1 (player) and 2.4:1 (rival), below the 4.5:1 that 24 px text needs, so while Pause, its Confirmation or a message box over a live level is up the bar labels draw in Info White, like the title and the strip. Under that dim, Info White is about **5.8:1** on the labels' opaque Ink tags and about **5.0:1** on an 85% tag (title, strip, plaques) over Green Vale, 4.8:1 over snow. At the earlier 55% dim these were 4.3:1 and 3.8:1, which is why `pause_dim` is 45% and may not exceed 47% (Menus & Screens' range for `pause_dim`, 35–47%; art bible §4) (changed 2026-12-02). Owner is still read from the sun and crescent caps and the fixed sides, never from the label colour. The same rule covers float text on the table (decided 2026-12-02, user): a capture word or "+N" frozen on screen while the match is paused draws in Info White with its Ink outline (about 5.8:1 against the outline) and returns to the owner's light colour on Resume; who took the keep is still read from the word itself and the banner. Level-rise text stays Accent Gold (about 5.2:1 under the dim). The Win and Lose dims are not covered by this rule (the result overlay carries the outcome).
- **Type size:** every text on the Level screen is laid out at 24 logical px or more, the plaque number and "+N" included (`plaque_font_px` 24). Only a title or strip string that would overflow shrinks, to 18 px at the lowest, and then truncates with an ellipsis (the game-wide rule, 2026-11-29). No UAT-1 string overflows (Localization).
- **Never colour alone:** owners differ by emblem (sun, crescent, fangs), banner cut, helm shape and rope pattern (beads on a solid line against chevrons on a dashed line). Slot runes are lit-solid or empty-outline. The bar's ends carry sun and crescent caps and the sides never swap (player left, rival right); the centre notch is a shape. The refusal cross is the only X in the game, on a greyed rope, with its reason in text. The veteran mark is a silhouette change. A full keep's glint has a shape fallback in reduced motion.
- **Motion:** the reduced-motion fallbacks are under Transitions & Animations. Numbers never tween.
- **Screen reader:** a real-time table cannot be read out keep by keep, so the baseline is modest: the Pause button exposes its label; the title tag exposes the level title; the bar exposes one line, "You [N], rival [N]"; each strip message is announced once when it appears. Wiring uses Godot's AccessKit support (4.5+, per `docs/engine-reference/godot/VERSION.md`) and belongs to Accessibility (Alpha).
- **Touch:** the Pause button is 96 px (about 9 mm) and never overlaps a keep's touch circle (H2). Accessibility's larger touch radius (`touch_radius_setting`, up to 120 px) can reach the Pause corner on gv-03 and gv-04; a press inside the Pause square goes to Pause there, never to the keep (Input rule 3; decided 2026-11-29, user). H2 itself is checked at the data radius `keep_hit_radius`, so the loader does not warn (Open Question 8, closed). A tap-then-tap way to tie is outside the committed tier (`design/accessibility-requirements.md`, Known Intentional Limitations; revisited after UAT).
- **Cognitive load:** one message at a time; no timers shown; nothing in the bands competes with the table for attention at rest (the bar moves only when troops do).

---

## Localization Considerations

All text comes from the strings data file with **30% room** (the project rule). Widths assume about 12 px per character at 24 px regular and 13 px bold (estimates until the font is chosen). Elements where 40% expansion could break the layout are marked **HIGH PRIORITY**:

| Element | Limit | Rule | Priority |
|---|---|---|---|
| Strip: `slots` refusal ("Level 2 keep: only 2 ropes. Grow it or cut one.", 47 characters) | 688 px, 1 line | About 596 px in English, so it fits at 24 px; at +30% it needs about 765 px and shrinks to about 21 px, above the 18 px floor. Whole-sentence strings with `{level}` and `{count}` placeholders, three plural forms already split (Rope Links). The writer keeps every strip string at 50 characters or fewer | **HIGH**: the only UAT string within 15% of its limit |
| Title "[Region] [order] · [Name]" | `title_max_px` 420, 1 line | "Green Vale 3 · Crossroads" is about 300 px. One format string with three placeholders so the order can change. Region and level names stay at 28 characters combined | **HIGH** |
| Bar labels "You N", "Rival N" | Each at most 230 px (so the two never meet above a 500 px bar), 1 line | One string per side with an `{n}` placeholder. If a locale's word does not fit, the label drops the word and shows the cap and the number | Medium |
| Level-rise text "Level L · N ropes" | 300 px, 1 line | One string per plural form; clamped inside the frame | Medium |
| Capture words | 160 px, 1 line | Three single strings | Low |
| Plaque, "+N", bar numbers | 1–3 digits | Plain integers; no grouping needed below 1,000 | Low |

No dates and no right-to-left layout work in the UAT builds. RTL would mirror the title and the Pause corner but **not** the bar: player-left, rival-right is a spatial convention, not reading order.

---

## Acceptance Criteria

Evidence: **[UI]** items need a retained screenshot in `production/qa/evidence/`, on the minimum phone in portrait. These add to the GDD's AC1–AC29; they do not replace them.

- [ ] **Performance:** on gv-05 with test data of 300 pawns and 20 ropes, the HUD's draw holds 60 fps on the minimum phone, and the board is fully drawn before the cover fades (no partly drawn frame).
- [ ] **Navigation:** tapping the Pause button on a Running level opens the Pause overlay after one overlay fade, with the board frozen beneath it; Resume returns to the same board with the strip message and its remaining time unchanged.
- [ ] **Top band, default [UI]:** on gv-01 (9:16 display), the title tag lies in y 8–40, the labels in y 44–70 above the bar's two ends, the bar frame in y 72–90 at x 16–516 with its notch at x 266, and nothing in the band is drawn below y 100.
- [ ] **Top band, compact [UI]:** on gv-05 (9:16 display; a taller phone shows the Default variant, see Aspect) nothing in the top band is drawn below y 77, and the title, both labels and the bar are all present at 24 px type; a press at (360, 80), inside the top rival keep's touch circle, reaches the table.
- [ ] **Pause corner (H2):** on each of the five Green Vale levels, the Pause hit rectangle (x 616–712, y 0–96) intersects no keep's touch circle; pressing at (620, 92) on gv-04 pauses, and pressing at (600, 100) starts a touch on the table, not a pause.
- [ ] **Bottom strip [UI]:** a `slots` refusal on gv-01 shows "Level 1 keep: only 1 rope. Grow it or cut one." on one line at 24 px inside y 1,228–1,272, and the player keep's slot row at (360, 1060) is fully visible above it.
- [ ] **Empty state [UI]:** gv-01 on arrival shows 7 plaques, slot runes on the two owned keeps only, the bar at 89 / 322 / 89 px with "You 10" and "Rival 10", the Armed hint in the strip, and nothing moving.
- [ ] **Armed ghost [UI]:** on gv-01, 3.0 s after arrival with no press, a ghost rope and travelling ring show from the player keep to the neutral at (170, 880); it hides on the frame of any press on the table, a tap on the Pause button does not restart its delay, and it does not show on gv-02.
- [ ] **Beat number [UI]:** on a beat, a player keep at level 2 shows "+2" to the right of its plaque for 0.5 s; a neutral keep never shows one.
- [ ] **Refusal in place [UI]:** dragging from a level 1 player keep that already holds 1 rope onto another keep shows the greyed preview and the cross on the target before release; on release no rope is drawn and the strip shows the `slots` text for 2.4 s.
- [ ] **Float text placement [UI]:** when the rival keep at (360, 190) on gv-05 rises a level, its level-rise text is drawn under its slot row, does not rise, and no part of it enters the top band; when the player keep at (360, 1110) rises, its text rises 30 px above the sprite.
- [ ] **Ending [UI]:** on the deciding step the strip is empty and the Pause button is not drawn; the board, bar and pawns stay as they were for 1.5 s until the result overlay opens; Back during that time does nothing.
- [ ] **Message queue:** two refusals 1 s apart show the second text at once for a full 2.4 s; on desktop, the cursor hint raised while the Armed hint shows replaces it and the Armed hint returns after 2.4 s (no refusal with text can come from player input while Armed, so a texted refusal over the Armed hint is checked only with an injected `tie_refused`); at no time are two lines drawn.
- [ ] **Touch-through:** a drag that starts on the player's keep and passes under the title tag, the bar or the strip keeps its preview; a press on the bar itself never opens anything.
- [ ] **Accessibility [UI]:** in a greyscale screenshot of gv-03 mid-match, a tester names the owner of every keep, rope and pawn, tells a lit slot rune from an empty one, and says which side of the bar is the player's. With reduced motion on, no plaque number scales, no float text moves, and a full keep shows its steady gold mark.
- [ ] **Paused HUD [UI]:** with the Pause overlay open on gv-03 mid-match, the Pause button is not drawn, the title, "You N" and "Rival N" are drawn in Info White, and each measures at least 4.5:1 against its tag in the screenshot (about 5.8:1 expected for the labels and 5.0:1 for the title); with the match paused while a capture word and a "+N" are on screen, both are drawn in Info White and measure at least 4.5:1 against their Ink outline; after Resume the Pause button is drawn again and the two labels are back in their owner's light colours.
- [ ] **Flash cap:** on gv-05 with four ropes delivering to one keep, a 60 fps capture of 5 s shows no two flash starts on that keep (edge flashes and the capture burst counted together) less than 21 match steps (0.35 s) apart and no more than 3 in any 1 s window, while the plaque number changes on every arrival step; when that keep is captured inside the gap, no burst is drawn and the capture word and the plaque recolour still show on that step.
- [ ] **Type floor:** with the UAT-1 strings file, no text on the Level screen is drawn below 24 px on any Green Vale level; a 70-character test string in the strip is drawn on one line at 18 px or more inside the 688 px limit, and a 120-character one at 18 px, truncated with an ellipsis.
- [ ] **Aspect:** on a 19.5:9 phone the table is letterboxed, the top band and strip sit in the extra space inside the safe area, the Default band variant is used on gv-05, and nothing is cut off.
- [ ] **UAT-2 [UI]:** a match with a human player and a beast rival shows each keep in its owner's race sprites, a veteran pawn that differs from a plain one by shape in greyscale, and no clock, star or keeps-lost readout anywhere on the Level screen.

---

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | No player journey map: the arrival moods above are assumed | ux-designer, user | Pre-Production gate (still open at the `/ux-review` of 2026-11-29) |
| 2 | Closed (2026-12-02, user): the tier is Basic, with extras; `design/accessibility-requirements.md` | — | — |
| 3 | Closed (2026-11-29): the game-wide text rule sets `plaque_font_px` to 24 and the overflow floor to `min_font_px` 18. The Level HUD GDD (rule 3, F3, AC5, the strip floor) and the registry now carry it (applied 2026-11-29) | — | — |
| 4 | Art bible §7 (type, iconography) isn't written: the Pause glyph, the notch and the float-text styles are provisional | art-director | Before the UAT-1 build |
| 5 | Closed (2026-11-29, user): accepted. An L3 castle sprite is 124 px tall, 11 px more than the touch circle's top (113 px above the base) that H1 protects, so up to 11 px of its spires may sit under a band tag (8 px under the bar on gv-05). It is art, not a touch target | — | — |
| 6 | The strip sits at the bottom, where a one-handed thumb and palm cover it at the moment a tie is refused. Playtest question: do testers read the refusal reason? If not, the reason moves beside the cross | ux-designer, UAT-1 playtest | UAT-1 playtest |
| 7 | Closed (2026-11-29): the Level HUD GDD adopted the float-text placement rules (its rule 5, AC26) | — | — |
| 8 | Closed (2026-11-29, user): Campaign Level Data B6 checks H2 at the data radius `keep_hit_radius`. If Accessibility's larger `keep_touch_radius` makes a keep's touch area overlap the Pause square, a press inside the square goes to Pause, never to the keep (Touch & Mouse Input rule 3; GDD edge case and AC29) | — | — |
| 9 | The reserved mute slot (x 520–616) fails H2 on gv-04 at a 96 px hit area. Recommend mute lives on the Pause panel and in Settings, not on the HUD | Audio, ux-designer | Audio GDD |
| 10 | A level whose band limit is under 18 px cannot show the bar without covering a touch circle. Recommend Campaign Level Data treat it as a development error, not a warning | Campaign Level Data | CLD review |
| 11 | Keyboard fallback: a selected origin keep with no target has no drawn cue (Input publishes drag feedback only for a pair). Desktop and tests only | Touch & Mouse Input | Before automated UI tests |
| 12 | Closed (2026-12-02): the Level HUD GDD caps edge flashes and capture bursts with `keep_flash_gap` (21 match steps, 0.35 s, per keep; its rule 7). Feedback & Juice inherits the gap | — | — |
| 13 | Closed (2026-12-02): `design/ux/menus.md` exists and answers this (Pause panel y 310–970 inside its HUD-clear limits y 116–1,204, which are this spec's band edges (y 100 and y 1,220) plus a 16 px gap: one rule, stated the same way in both specs (decided 2026-12-02, user); level title and the UAT-2 time lines on the panel). Still open on that spec's side: its Pause wireframe draws the labels on the bar's row, not stacked (its Open Question 5). Original text: for `/ux-design menus`, the Pause panel must stay inside y 100–1,220 so the bar row and the strip stay readable (Menus & Screens rule 11 and its Pause edge case); from UAT-2 it carries a line with the elapsed time and the level's star time (decided 2026-11-29), which needs Level State's running clock as a read; the icon set's Pause glyph is shared | ux-designer | Pre-Production |
| 14 | Eight new patterns for the interaction pattern library: table tag, slot row, drag preview, swipe trail, float text, ghost gesture, tug bar, message strip | ux-designer (`/ux-design patterns`) | Pre-Production |
| 15 | GDD Open Question 2 (a threat cue on a troop count) stays open: nothing is added here until AC19 is played | game-designer | After UAT-1 playtest |
| 16 | Closed (2026-11-29, user): lit slot runes take the owner's rope-rune colour (Heraldic Gold for the player, Crimson for the rival); empty sockets are Ink | — | — |

---

## GDD Conflicts Found (spec input; a changeset for the GDDs is drafted separately)

**Status (2026-12-02):** the Level HUD GDD was revised on 2026-11-29 to match this spec, and the art bible now gives a 31 px plaque, so rows 1–10 are resolved and their line numbers point at the text as it was before that revision. Row 11 is resolved for Rope Links and Keep Levels; `troop-generation.md` (Visual/Audio) still says there is no art bible.

| # | Conflict | Where | What this spec does |
|---|---|---|---|
| 1 | A 500 px bar with end labels, a title and a Pause button are all placed in one 100 px band; they do not fit one row at 24 px type | `level-hud.md:33`, `level-hud.md:34` | Stacked rows (decided 2026-11-29) |
| 2 | The Pause button must meet the 96 px touch minimum, but the top band shrinks to 87 and 77 px on gv-04 and gv-05 | `level-hud.md:248` against `level-hud.md:136`; `touch-mouse-input.md:206` | The corner is exempt; H2 (decided 2026-11-29) |
| 3 | Capture words "Taken!", "Lost!", "Seized" float for 1.6 s per Troop Marching; the Level HUD GDD's capture row draws no word | `troop-marching-clashes.md:321`, `:340` against `level-hud.md:217` | Draws the words |
| 4 | A rising "+N" on every beat per Troop Generation; the Level HUD GDD draws only the number pop | `troop-generation.md:226` against `level-hud.md:28` | Draws "+N" (decided 2026-11-29) |
| 5 | Neutral is "neutral grey" on the plaque edge and bar in the Level HUD GDD; Monster Green in the art bible and Keep Levels | `level-hud.md:26`, `:33` against `art-bible.md:140`, `keep-levels.md:218` | Names no neutral colour; the art bible is the palette's owner |
| 6 | Plaque height: 28 px in the art bible, at least 30 px in F3 (31 px at the 24 px font) | `art-bible.md:91` against `level-hud.md:131` | Uses F3 |
| 7 | Slot dots are "small gold runes" on every owned keep, the rival's included; the art bible keeps Heraldic Gold touching blue only and makes slot runes owner-colour data | `level-hud.md:27` against `art-bible.md:146`, `:187` | Open Question 16 |
| 8 | H1 protects the touch circle (113 px above the base); the L3 castle sprite is 124 px tall | `level-hud.md:136` against `art-bible.md:84` | Open Question 5 |
| 9 | Minimum type: plaque 23 px and strip floor 16 px in the Level HUD GDD; 18 px floor in Menus & Screens; 24 px in the World Map spec | `level-hud.md:26`, `:163`; `menus-screens.md:145`; `design/ux/world-map.md:300` | The game-wide rule: 24 laid out, 18 on overflow |
| 10 | The art bible puts sun and crescent caps at the bar's ends; the Level HUD GDD's bar has labels only | `art-bible.md:200` against `level-hud.md:33` | Draws both |
| 11 | Rope Links and Keep Levels still say "No art bible yet" | `rope-links.md:281`, `keep-levels.md:214` | Uses the art bible |
