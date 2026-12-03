# Level HUD

> **Status**: Approved (lean re-review 2026-11-29, after the revision to match `design/ux/level-hud.md` and two fix rounds the same day; see its review log)
> **Author**: user + Claude
> **Last Updated**: 2026-12-02 (rule 13, the Paused row, Visual/Audio and AC30: Pause button hidden and band text in Info White while paused; decided by the user after `/ux-review`. Later the same day, also decided by the user: capture words and "+N" in Info White while paused, the message box case confirmed, capture bursts under the flash cap, `keep_flash_gap` 21 steps (rules 7 and 13, AC30, AC31); not re-reviewed)
> **Last Verified**: 2026-11-26
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Implements Pillar**: 2. A tug-of-war you read at a glance (`design/gdd/game-concept.md` § Pillars)

## Summary

Level HUD is everything the player sees during a match: the table layer (keeps with troop plaques and rope-slot dots, rune ropes in their states, marching pawns, the drag preview, ring, refusal cross and swipe trail, and the small effects the owning GDDs specify) and a screen layer of one top band (level title, three-segment strength bar, Pause button) and one bottom strip (one message line by priority). It is read-only: every value it shows belongs to another system, and it raises only `pause_pressed`. It exists so a level reads in one glance on a phone in portrait.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` (UAT-1) · Key deps: `Keep Levels, Rope Links, Troop Generation, Troop Marching & Clashes, Level State & Match Flow, Touch & Mouse Input, Campaign Level Data, Screen Flow & Scene Manager`

## Overview

Level HUD is everything the player sees during a match. It has two layers. The **table layer** draws the world from the data the gameplay systems publish each frame: keeps with their plaques (troop count and rope-slot dots), the rune ropes in their states, the marching pawns, the drag preview and target ring, the swipe trail, and the small effects the owning GDDs specify (a beat pop, a level-rise flourish, a clash puff, a capture burst). The **screen layer** sits in a thin band at the top and a strip at the bottom: the level title, the three-segment strength bar, the Pause button, and one message line that carries rope refusals, the first-rope hint and, later, tutorial prompts. The HUD owns no gameplay state and changes nothing; it is read-only, and every number it shows is someone else's. Its one design rule is Pillar 2: a level must read in one glance on a phone in portrait, so nothing is drawn that the player does not need to read the tug-of-war, and nothing but plaques sits over the table. Without it the match would be invisible.

## Detailed Design

### Core Rules

1. **Read-only.** The HUD reads published state every frame and raises no gameplay event. Its only outputs are the Pause button (routed to Screen Flow as `pause_pressed`) and, for tools, nothing. A frame with no data change draws the same picture.
2. **Two layers, two coordinate spaces.** The **table layer** is in table pixels (720 × 1,280 logical, Touch & Mouse Input's frame) and scales with the table. The **screen layer** is anchored to the display's safe area: a top band of at most `hud_top_px` (100), a Pause corner at its right (rule 11) and a bottom strip of at most `hud_bottom_px` (60). The top band is a layout budget, not a drawn panel: its tags float over the terrain and take no input. Nothing in the screen layer is ever drawn over a keep's touch circle (invariants H1 and H2, Formulas).
3. **The plaque** (every keep, owned or neutral) is a flat Ink tag at about 85% opacity with clipped corners (art bible §3 UI shape grammar), centred `plaque_offset_px` (36) below the keep's base, height and width from F3 (at least `plaque_min_height_px`, 30, tall). It shows the keep's `troops` (Troop Generation) in Info White, bold, `plaque_font_px` (24, the game-wide text floor, decided 2026-11-29; `design/accessibility-requirements.md` V1. A player text-size setting is a later tier, not committed). The tag's edge carries the owner's colour as data (royal blue and gold, crimson and black, Monster Green for a neutral; art bible §4); nothing else on the tag is coloured.
4. **Slot dots** sit in a row `slot_row_offset_px` (26) below the plaque centre on owned keeps only: `max_ropes[level]` dots (Keep Levels), `slot_spacing_px` (16) apart, drawn as small diamond rune sockets (art bible §3), lit in the owner's rope-rune colour (Heraldic Gold for the player, Crimson for the rival; decided 2026-11-29, user) for each rope the keep holds that is Active or Extending (Rope Links), an empty Ink socket for each free slot. Lit against empty is a shape difference, never colour alone. Neutral keeps show none. The rival's keeps show theirs (the player's decision, Rope Links UI): the player may read the rival's spare capacity.
5. **Plaque moments**, each from an owning GDD's event: a **beat pop** (the number scales up and back over `pop_time`, 0.25 s) and, on owned keeps only, a **"+N"** (the amount gained, in the owner's light colour with an Ink outline, at `plaque_font_px`, starting `beat_num_gap_px` (6) right of the plaque, rising `beat_num_rise_px` (16) and fading over `beat_num_time` (0.5 s); Troop Generation Visual; decided 2026-11-29) on Troop Generation's "keep gained troops"; a **cap glint** (a short highlight sweep across the tag every `glint_period`, 2.5 s, never steady, within the art bible's 25% glow budget) while `troops = troop_cap`; a **level-rise flourish**: the new hollow dot appears on the same step as `level_rose`, with float text "Level L · N ropes" rising `float_rise_px` (30) and fading over `float_time` (1.6 s). A level drop shows no text (Keep Levels Visual/Audio); the lost dot and the storey crumble are enough. A **capture word** ("Taken!", "Lost!" or "Seized"; Troop Marching & Clashes owns the keys and which one applies) floats on `keep_captured` in the captor's light colour, with the same rise and life as the level-rise text. **Float text placement** (UX spec): one float line per keep at a time, a newer one replacing the older, and on one step the capture word beats the level-rise text; a line starts 8 px above the keep sprite's top and is clamped 16 px inside the table's sides; when fewer than `float_min_room_px` (62) lie between the sprite's top and the level's top band limit, it is drawn 20 px under the slot row and fades in place without rising.
6. **Ropes** are drawn from Rope Links' per-rope state: **Extending** grows from the origin pin to the target over `rope_extend_time`; **Active** is a taut line of runes in the owner's colour with a send pulse every `send_interval`; **Fading** sags and fades over `rope_fade_time` from the cut point. Each rope is drawn on its lane (`rope_lane` offset to its right); the player's rope is always on its own right (Rope Links F4). Pins at both keeps take the owner colour. Rival ropes are drawn identically but are never hit-testable (Input decides; the HUD only draws).
7. **Pawns** are drawn from Troop Marching's `pawns()` each frame: a small pixel figure in owner colours at its position on its lane, facing its target, bobbing out of phase, drawn above ropes and below keeps (fixed layers, ADR-0006), so a pawn entering or leaving a keep passes behind it. The figure is the one for the pawn's unit kind (the kind's `id`, Unit Roster & Stats rule 1: three kinds per race, six in the UAT build), drawn at the kind's `size`, which is drawing only and never changes a lane or a hit test. A kind with no figure is drawn as the `human_t1` figure and logged once per kind. A fallen pawn fades over `pawn_fade_time`. A pawn that Troop Marching marks as a veteran (Unit Cards & Upgrades rule 10) is drawn with a veteran mark: a small addition to the figure's silhouette in the owner's trim colour, never a glow, at the same size as its kind, so it still reads in greyscale (rule 14). The clash puff and sparks, the capture flag burst and the arrival flash are drawn as the owning GDDs' Visual/Audio sections specify; Feedback & Juice (after UAT-1) elaborates them without changing what triggers them. **Flash cap** (accessibility requirement V8, decided 2026-12-02): a keep starts a new flash only if at least `keep_flash_gap` (21 match steps, 0.35 s; a whole number of steps on the 60-step clock) has passed since that keep's last flash started; an arrival inside the gap draws no flash, and the plaque number still changes on that step. So no keep flashes more than 3 times in any second (starts at steps 0, 21 and 42), however many ropes deliver to it. The capture flag burst counts as a flash (decided 2026-12-02, user): it does not start within `keep_flash_gap` of that keep's last flash start, and a burst that starts is that keep's flash for the step, so the arrival that caused the capture starts no second one. A capture inside the gap draws no burst; the plaque recolour, the banner change and the capture word still show on that step.
8. **Input feedback**, from Touch & Mouse Input's drag data and Rope Links' legality: each element is drawn on the next rendered frame after its source publishes it, in every match state where table input is accepted (Armed included: Input and the hit-test provider run every frame, only match steps stop). The legality of the previewed tie (the refusal cross) is Rope Links' `tie_legal` for the resolved target, not Input's. The **preview rope** from the origin keep to the resolved target (or the finger), snapping to the target; no preview rope is drawn while Input's `over_origin` is true (Touch & Mouse Input rule 6); the **target ring** on the resolved keep; the **refusal cross** (UI Red, a white-edged X in a parchment ring) over a greyed preview when the tie would be refused; the **swipe trail** behind a cut gesture. All vanish on the next rendered frame after the gesture ends.
9. **The title line**, top-left of the top band: "[Region] [order] · [Level name]" (Campaign Level Data), an Ink tag. No clock and no star-time target during play (decided 2026-11-22, closing Level State Open Question 7; and 2026-11-29, user, closing Stars & Rewards Open Question 1): the match time appears on the result overlays and, from UAT-2, on the Pause panel with the level's star time (Menus & Screens rule 3), never on the HUD.
10. **The strength bar**, in the top band under the title and its labels, left-aligned (x 16–516 at baseline): three segments, player | neutral | rival, widths by F1 (each side's keep `troops` only; the neutral segment is the neutral garrisons). Pawns in flight are not counted (decided 2026-11-22, cross-GDD review H4): sending is free, so counting them would make more ropes look like more strength and swing the bar on every cut; the pawns are on the table for the player to see. Owner colours as data, Monster Green for the neutral segment (art bible §4), an Ink frame, `bar_width_px` (500) by `bar_height_px` (14), with a static centre notch at its mid-point (decided 2026-11-29; closes Open Question 6). "You N" and "Rival N" labels sit on a row directly above the bar's two ends, left-aligned over the left end and right-aligned over the right end (decided 2026-11-29: a 500 px bar and both labels do not fit one row beside the Pause corner), in the owner's light colour on opaque Ink, with a sun cap before "You N" and a crescent cap after "Rival N" (art bible §4, colour-blind table); the neutral segment is unlabelled. It updates every frame with no easing: the glance must be current (decided 2026-11-22: three segments).
11. **The Pause button**, in the Pause corner at the top-right (64 px art; a `pause_hit_px` (96) square hit area at x 616–712, y 0–96, Touch & Mouse Input I1), raises `pause_pressed` to Screen Flow, which opens the Pause overlay (its rule 6). It is hidden while Level State reports `pause_allowed = false` (Ending). The corner is exempt from the top band's per-level shrink and is guarded by its own invariant, H2 (decided 2026-11-29). A mute button is reserved beside it for the Audio GDD (after UAT-1) and is not drawn in UAT-1; a 96 px hit area there would breach H2 on gv-04, so the Audio GDD decides its place (UX spec Open Question 9).
12. **The message strip**, bottom centre, shows at most one line at a time, chosen by priority (F2): a rope refusal (Rope Links' four refusal texts; `self` and `blocked` raise no text) for `strip_time` (2.4 s); then Input's once-per-session cursor hint "Right mouse cuts a rope" (Touch & Mouse Input event `hint_shown("cursor")`, its rule 5) for `strip_time`; then Level State's Armed hint "Tie a rope to begin" for as long as the match is Armed; then, from the Tutorial GDD, tutorial prompts; else nothing. A new refusal replaces the current message and restarts `strip_time`. The strip is an Ink tag sized to its text, never wider than the table minus margins, never two lines.
13. **Match states** (Level State): **Armed** draws everything plus the Armed hint and, after `armed_ghost_delay` (3.0 s) with no press, a ghost drag from the player's keep to its nearest neutral keep (lower id on a tie), hidden while Input's `pointer_active` is true (a press Input accepted on the table; a press on the Pause button or on an overlay button such as Resume never reaches Input, its rule 3, and does not count); the delay is counted in unpaused rendered time, like the strip's timer (no match step runs while Armed), and restarts when `pointer_active` turns false (release or `gesture_cancelled`) while the match is still Armed; a pause only stops the delay and neither hides the ghost nor restarts it (decided 2026-11-29; closes Open Question 4); **Running** draws everything; **Ending** keeps drawing the frozen board (plaques, ropes and pawns stop changing because the data stops), clears the strip and hides the Pause button; while **paused** (Screen Flow's Pause overlay, or the Confirmation box over it) the HUD is drawn beneath the overlay's dim, frozen, with three changes that apply while Screen Flow's pause state is true and Level State's state is Armed or Running (decided 2026-12-02, user, for Pause, its Confirmation and a message box shown over a live level). Under the Win and Lose dims the state is Closed, so none applies there and the labels and any float text keep the owner's light colour: the Pause button is hidden and shown again on Resume or when the box closes, and the strength bar's two labels draw in Info White, like the title and the strip, so every text in the band keeps at least 4.5:1 under the Pause dim (with `pause_dim` at 45%: about 5.8:1 on the labels' opaque tags, about 5.0:1 on the title's and the strip's); the labels return to the owner's light colour on Resume or when the box closes; and a capture word or "+N" frozen on screen draws in Info White with its Ink outline, by the same rule as the labels (about 5.8:1 against the outline; decided 2026-12-02, user), returning to the owner's light colour on Resume or when the box closes. Level-rise text stays Accent Gold (about 5.2:1 under the dim). Apart from that test, the HUD never knows why the board stopped.
14. **Both sides, one HUD.** The rival's keeps, ropes and pawns are drawn by the same rules with its colours and marks. Owner is never conveyed by colour alone: banners (sun vs crescent), rope beads vs chevrons and helm shapes carry it too (art bible §4 colour-blind table), so the HUD stays readable on greyscale and dim screens. A keep is drawn from its `level` (three silhouettes, Keep Levels Visual/Audio) and its owner's race (Factions `race_of(owner)`, fixed for the match). A neutral keep, and a race with no keep art of its own, use the human set. Whether the beast has its own keep silhouettes in the UAT build is Factions Open Question 8. Owner colours and marks never change with the race.
15. **Data.** Every pixel size, offset, time and width in this section is a data-file value (`plaque_font_px`, `bar_width_px`, `strip_time`, …), so the UX spec and the accessibility GDD tune the HUD without code changes. Text comes from the UAT-1 strings data file (one language; the player's decision, 2026-11-22), never from code. **One rule for every player-facing string** (cross-GDD review B3): the strings data file holds the text; the GDD that defines a message (Rope Links' refusals, Touch & Mouse Input's hint, Level State's Armed hint, World Map's node hint) owns its key, its placeholders and its draft wording; the writer owns the final wording; the HUD and Menus & Screens only draw it. Localization, an after-UAT system, will replace that file with its strings table.

### States and Transitions

The HUD has no state machine of its own; it mirrors Level State's and Screen Flow's.

| Match state (Level State) | Table layer | Top band | Strip | Pause button |
|---|---|---|---|---|
| Loading | Not drawn (Screen Flow's transition cover) | — | — | — |
| Armed | Drawn; nothing moves | Title, bar | Armed hint (unless a refusal is showing) | Shown |
| Running | Drawn, live | Title, bar live | By priority (F2) | Shown |
| Ending | Drawn, frozen (data stops) | Title, bar frozen | Cleared | Hidden (`pause_allowed` false) |
| Closed (overlay up) | Drawn beneath the dim | Beneath; labels in the owner's light colour (rule 13) | Cleared | Hidden |
| Paused (Screen Flow overlay) | Drawn beneath the dim, frozen; a capture word or "+N" on screen in Info White (rule 13) | Beneath; title and bar labels in Info White (rule 13) | Kept as it was | Hidden while the overlay is up; shown again on Resume |

The strip's own timer (`strip_time`) counts rendered frames' elapsed time while the game is not paused (Screen Flow's pause state), not match steps (decided 2026-11-22, cross-GDD review B1): a paused game does not expire a message, and a message shown while Armed, when no match step runs, still expires on time.

### Interactions with Other Systems

| System | Direction | What flows | Owner of the interface |
|---|---|---|---|
| Troop Generation | in | `troops`, `owner` per keep; events "keep gained troops" (beat pop) and "keep reached cap" (glint) | Troop Generation |
| Keep Levels | in | `level` per keep (storeys, dot count via `max_ropes[level]`); `level_rose` (flourish), `level_dropped` (crumble, no text) | Keep Levels |
| Rope Links | in | Per-rope state (Extending, Active, Fading), end points, lane, owner; `tie_legal` for the previewed target (the refusal cross); `tie_refused(reason)` for the strip; `rope_tied`, `rope_cut` for the snap effects | Rope Links |
| Troop Marching & Clashes | in | `pawns()` (position, lane, owner, unit, veteran mark); `pawn_clashed`, `keep_hit`, `keep_reinforced`, `keep_captured` for the effects | Troop Marching |
| Unit Cards & Upgrades (UAT-2) | in | Which pawns are veterans, through the mark on `pawns()` | Unit Cards & Upgrades decides; Troop Marching carries it; the HUD draws |
| Unit Roster & Stats (UAT-2) | in | Each kind's `id` and `size`, to pick and scale the pawn figure (rule 7) | Unit Roster & Stats owns the kinds; the HUD draws |
| Factions (UAT-2) | in | The two races of the match, for the keep sprites (rule 14); a pawn's race comes with its kind | Factions owns the races; the HUD draws |
| Touch & Mouse Input | in | Drag feedback, published every frame (pointer, origin, resolved target or none, and `over_origin`: true only while the pointer is over the origin keep during a drag), the swipe trail, `pointer_active` (true from a press Input accepts on the table to its release or cancel; rule 13's ghost), and the event `hint_shown("cursor")` | Touch & Mouse Input |
| Level State & Match Flow | in | State (Armed, Running, Ending, Closed), `pause_allowed`; the Armed hint condition. The clock is not shown | Level State |
| Campaign Level Data | in | Region name, level `order`, level `name` for the title | Campaign Level Data |
| Screen Flow & Scene Manager | out/in | Out: `pause_pressed`. In: the pause state (the HUD is drawn beneath overlays) | Screen Flow (its rules 5, 6) |
| Menus & Screens | out | The overlays are Menus & Screens'; the HUD stops at the overlay's dim. Menus & Screens reads the place of the top band and the bottom strip (`hud_top_px`, `hud_bottom_px`, rule 2) so its Pause panel overlaps neither (its rule 11) | Level HUD owns the bands; Menus & Screens places its panel |
| Feedback & Juice, Audio (after UAT-1) | out | The HUD exposes the same events it draws from, so those systems add particles and sound without new triggers | Those GDDs |
| Tutorial & Onboarding (after UAT) | in | Tutorial prompts for the strip (F2's lowest priority) and highlight requests on a keep or rope | Tutorial |
| Accessibility (Alpha) | in | Within the committed tier (`design/accessibility-requirements.md`, Basic with extras): the reduced-motion flag. Later tier, not committed: overrides for `plaque_font_px` and bar height, a high-contrast mode | Accessibility |
| Strings data file (UAT-1); Localization (after UAT) | in | The strip texts and labels | The data file; Localization when it exists |

## Formulas

### F1. Strength bar segments

The strength_bar formula is defined as:

```
S_player  = Σ troops over player keeps
S_rival   = Σ troops over rival keeps
S_neutral = Σ troops over neutral keeps
total     = S_player + S_neutral + S_rival
raw(side)  = bar_width_px × S_side / total
w_player   = 0 if S_player = 0, else max(1, round_half_up(raw(player)))
w_rival    = 0 if S_rival = 0,  else max(1, round_half_up(raw(rival)))
w_neutral  = bar_width_px − w_player − w_rival
(if total = 0: 167 / 166 / 167 px, all grey)
```

Widths are whole pixels and always sum to `bar_width_px`. If `S_neutral` = 0, `w_rival` is instead `bar_width_px − w_player`, so the remainder never goes negative. If `S_neutral` > 0 and `w_neutral` would be below 1, it is set to 1 and the pixel is taken from the wider of the two other segments.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| troops | int | 0–`troop_cap` (60) per keep | calculated (Troop Generation) | Current garrison; pawns in flight are not counted (rule 10) |
| bar_width_px | int, px | 300–584 (500) | data file | Bar length in table pixels; the bar starts at x 16 and the top band ends at x 600, left of the Pause corner |

**Output Range:** three widths summing to `bar_width_px`; a side at 0 has width 0 and its label reads "0". `total` is 0 only when every keep holds 0 troops, which Campaign Level Data B1 allows at start but warns on; the equal-thirds fallback keeps the bar drawn. The labels show `S_player` and `S_rival` as integers.
**Example:** gv-01 at start: player 10, neutrals 36, rival 10 → raw 89.3 / 321.4 / 89.3 → widths 89 / 322 / 89 px of 500 (neutral takes the remainder); labels "You 10", "Rival 10". Player 1, neutral 2,000, rival 1 → raw 0.25 each side → 1 / 498 / 1 px.

### F2. Message strip priority

The strip_message formula is defined as:

`message = first non-empty of [ refusal (while strip_timer > 0), cursor_hint (once per session, while its timer > 0), armed_hint (while state = Armed), tutorial_prompt (Tutorial GDD), none ]`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| strip_time | float, s | 1–5 (2.4) | data file | How long a refusal or hint stays, counted in unpaused rendered time (States and Transitions), in every match state including Armed |
| refusal | string or none | one of Rope Links' four texts (`slots`, `reverse`, `duplicate`, `not_yours`; `self` and `blocked` raise no text) | calculated (`tie_refused`) | Set on the event; a new one restarts `strip_timer` |
| cursor_hint | string or none | "Right mouse cuts a rope" | calculated (Touch & Mouse Input `hint_shown("cursor")`, raised at most once per session) | Set on the event for `strip_time`; a refusal replaces it |

**Output Range:** zero or one line. A refusal always wins; the Armed hint cannot be hidden by anything but a refusal or the cursor hint, and returns when they expire. `strip_time` under 1 s cannot be read on a phone; the range floor is 1.
**Example:** Armed level, the player's first drag is refused with `self` (no text): the strip keeps "Tie a rope to begin". A `slots` refusal on a Running level shows "Level 1 keep: only 1 rope. Grow it or cut one." for 2.4 s, then nothing.

### F3. Plaque width

The plaque_width formula is defined as:

```
digit_width_px   = round_half_up(plaque_font_px × digit_aspect)
plaque_width_px  = plaque_pad_px + digit_width_px × digits(troops)
plaque_height_px = max(plaque_min_height_px, plaque_font_px + 7)
```

**Variables:** `plaque_min_height_px` (30), `plaque_pad_px` (30), `plaque_font_px` (24; 24–40), `digit_aspect` (0.48: the plaque font's digit advance divided by its size, set from the chosen font; 0.4–0.7), `digits(troops)` (1–2 at UAT-1; `troop_cap` 60 has two digits). All data file; the digit width follows the font size, so raising `plaque_font_px` never overflows the tag.
**Output Range:** at baseline the digit is round(11.52) = 12 px, the plaque 42–54 px wide and 31 px tall; at `plaque_font_px` 30 the digit is 14 px, the plaque 44–58 px wide and 37 px tall; the plaque and its slot row lie within about 68 px below the keep's base and 27 px either side of it, so two keeps' plaques never overlap each other at Campaign Level Data's I2 spacing (≥ 156 px). A keep sprite does not fit the 156 px touch circle (a level 2 keep is 96 px tall and a level 3 castle 124 px, art bible §3): a level 3 castle directly below another keep reaches that keep's slot row when the two are less than about 192 px apart (124 + 68; on gv-05, keeps (360, 380) and (360, 560) are 180 px apart). Plaques and slot runes are therefore drawn above every keep sprite (UX spec draw order), so the count and the slots always read.

### Invariant H1. Screen layer clear of the table

`hud_top_px + keep_hit_radius + keep_hit_lift ≤ min(keep.y) over the level` and `1,280 − hud_bottom_px − keep_hit_radius ≥ max(keep.y)`: no keep's touch circle (centred keep_hit_lift above the keep, Touch & Mouse Input F1) lies under the top band, and no keep's base circle (plaque and slot dots) under the bottom strip. Green Vale: max y 1,110 ≤ 1,280 − 60 − 78 = 1,142 on every level; min y needs ≥ 100 + 78 + 35 = 213, met on gv-01 and gv-02, not on gv-03 (210), gv-04 (200), gv-05 (190), where the loader warns (Campaign Level Data B6) and a shipped build shrinks the top band (97, 87, 77 px), never the table. The band's rows follow the limit (UX spec, Layout Zones): title, labels and bar at 90 px or more; the same three rows compacted at 74–89; no title at 44–73; the bar alone at 18–43. **Invariant H2. Pause corner clear of the table:** no keep's touch circle (centred `keep_hit_lift` above the keep, radius `keep_hit_radius`, the data radius, as H1 and Campaign Level Data B6 use; decided 2026-11-29, user) intersects the Pause hit rectangle (x 616–712, y 0–96), which never shrinks. Green Vale passes at baseline: the nearest circles are gv-04's (4.9 px clear) and gv-03's (5.2 px clear). A breach is a development warning beside Campaign Level Data B6. H1 protects the touch circle, whose top is 113 px above the keep's base; a level 3 castle is 124 px tall (art bible §3), so up to 11 px of its spires may sit under a band tag. That is accepted (decided 2026-11-29, user): it is art, not a touch target.

### Timings (data)

| Value | Baseline | Range | Effect |
|---|---|---|---|
| pop_time | 0.25 s | 0.1–0.5 | Beat pop length |
| glint_period | 2.5 s | 1.5–5 | Cap glint sweep interval (art bible: never steady) |
| float_time | 1.6 s | 1–3 | Level-rise float text and capture word life |
| beat_num_time | 0.5 s | 0.3–1 | Life of the beat's "+N" (rule 5) |
| armed_ghost_delay | 3.0 s | 1–10 | Time with no press while Armed before the ghost drag shows, in unpaused rendered time (rule 13) |
| strip_time | 2.4 s | 1–5 | Message strip hold |
| keep_flash_gap | 21 steps (0.35 s) | 21–60 steps | Fewest match steps between two flash starts on one keep, arrival flashes and capture bursts counted together (rule 7). Never below 21: that is the 3-per-second limit of accessibility requirement V8 on the 60-step clock |

### Boundary check

Worked at the extremes (lens: systems-designer): F1 at `total` 0 falls back to thirds rather than dividing by zero; a side holding every keep at `troop_cap` makes its segment dominate and the neutral band vanish, which is the correct reading; cutting or tying a rope never moves the bar by itself, only troops arriving or leaving keeps do; F3 at three digits (a future `troop_cap` above 99) widens to 66 px, still inside 156; F2 can never show two lines. No feedback loop: the HUD draws and raises only `pause_pressed`.

## Edge Cases

- **If two plaque moments fire on one keep in one step** (a beat pop and a level rise): both play; the float text rises above the pop. If a capture lands on the same step, the capture wins the keep's effect slot (its burst is drawn only if the flash cap allows, rule 7) and the pop and its "+N" are dropped: the owner changed, the number is the new owner's.
- **If a message box opens over an Armed or Running level** (a failed save from the previous match, shown after Retry or Next level, Screen Flow rule 1): the three paused changes of rule 13 apply, as under Pause: the Pause button is hidden, the band text is Info White, and a capture word or "+N" on screen is Info White, until the box closes (decided 2026-12-02, user).
- **If a refusal arrives while another refusal is showing**: the new text replaces the old at once and `strip_time` restarts. Two refusals on one step (impossible from one pointer, possible with the rival's calls, which never reach the strip) would show the player's.
- **If the Armed hint and a refusal compete**: the refusal shows for `strip_time`, then the Armed hint returns if the match is still Armed.
- **If `total` in F1 is 0**: the bar draws three grey thirds and both labels read "0" (a legal but warned level).
- **If a side's strength is above 0 but rounds to less than 1 px**: its segment is drawn at a 1 px minimum so a side with one troop left is still visible.
- **If a side holds no keep but still has pawns in flight**: its segment is 0 px and its label reads "0"; its pawns are drawn on the table and may still recapture a keep (Troop Marching rule 2), at which point the bar shows it again.
- **If more than one preview could be drawn** (two pointers on a multi-touch phone): Input publishes one drag at a time (its rule: a second pointer is ignored while one is active), so the HUD draws one preview. The swipe trail follows the single active pointer.
- **If a keep's plaque would overlap another keep's plaque**: Campaign Level Data's I2 (≥ 156 px spacing) makes this impossible at baseline; at a raised `plaque_font_px` the UX spec (`/ux-design level-hud`) re-checks plaque overlap against F3 for every Green Vale level; no loader bound checks it, since plaque size is a HUD setting, not level data.
- **If a keep's touch circle lies under the top band or bottom strip** (H1 breach): the loader warns in development; a shipped build shrinks that band on that level (`hud_top_px` to `min(keep.y) − keep_hit_radius − keep_hit_lift`, or the bottom strip to `1,280 − max(keep.y) − keep_hit_radius`), never moves a keep. The Pause corner is not part of the band and never shrinks (H2).
- **If a level's top band limit is under 18 px** (a keep at y 113–130, which Campaign Level Data B2 allows): the bar cannot be drawn without covering a touch circle. It is drawn at y 0–18 over the table, touches still pass through it, and the loader warns in development (UX spec, Layout Zones and its Open Question 10).
- **If Accessibility raises `keep_touch_radius` so a keep's touch area overlaps the Pause rectangle** (H2 is checked at the data radius `keep_hit_radius`, so the loader does not warn; at the largest setting this happens on gv-03 and gv-04): a press inside the Pause square goes to Pause, never to the keep (decided 2026-11-29, user; Touch & Mouse Input rule 3). No keep and no button moves.
- **If the title text is too long for the tag** (a long level name or a long locale): the tag grows to `title_max_px` (420) and then the text is scaled down to `min_font_px` (18) and then truncated; it never wraps or overlaps the bar.
- **If the strip text is too long** (a long string, or later a locale that expands): the tag grows to the table width minus margins; then the text scales down to the game-wide overflow floor `min_font_px` (18; decided 2026-11-29, replacing `strip_min_font_px` 16) and is then truncated; never two lines. UAT-1 has one language in its strings data file; when Localization arrives after UAT, its string-freeze check flags any text that would hit the floor.
- **If the display aspect is not 9:16**: the table is letterboxed or pillarboxed (Touch & Mouse Input's scaling); the screen layer anchors to the display's safe area, so on a phone tall enough that the space above the table is at least the band's height and the space below at least the strip's (19.5:9 phones are), the top band and strip sit in the extra space and H1 is trivially met. On a display wider than 9:16 the table is pillarboxed: the band and strip keep their table-relative heights (H1 still governs) and the Pause corner anchors to the table's right edge, not the display's, so it stays beside the bar (UX spec, platform variants).
- **If a notch or system bar covers the top band's area**: the band anchors below the safe-area inset; the table does not move. Mobile Platform Integration (after UAT-1) owns the inset values; UAT-1 tests on a phone without a notch or accepts the overlap as a known defect.
- **If Level State is Ending but the strip has a refusal with time left**: the strip clears at once (rule 13); the result is more important than a stale refusal.
- **If the rival's rope and the player's rope share a keep pair**: both are drawn on their own lanes (Rope Links F4), 16 px apart; the player's is always on its own right, so the two never overlap and the clash point sits visibly between them.
- **If pawn count is high** (the 600 backstop): every pawn is still drawn; the budget is Troop Marching AC-M43's (600 pawns on 30 ropes within 0.5 ms per step) plus the HUD's own draw cost, measured in Technical Setup's phone test. No culling rule is designed here; one is added only if the phone test fails.

## Dependencies

| System | Nature | Direction | What this GDD needs or gives | GDD status |
|---|---|---|---|---|
| Troop Generation | Hard | in | `troops`, `owner`; beat and cap events | Approved |
| Keep Levels | Hard | in | `level`, `max_ropes`; `level_rose`, `level_dropped` | Approved |
| Rope Links | Hard | in | Rope states, ends, lanes; `tie_legal` (preview legality); `tie_refused`; tie and cut events | Approved |
| Troop Marching & Clashes | Hard | in | `pawns()`; clash, hit, reinforce, capture events; `pawn_fade_time` | Approved |
| Unit Cards & Upgrades (UAT-2) | Soft | in | The veteran mark on a pawn, carried by `pawns()` (rule 7) | Approved |
| Unit Roster & Stats (UAT-2) | Soft | in | Each kind's `id` and `size` for the pawn figure (rule 7) | Approved |
| Factions (UAT-2) | Soft | in | The two races of the match, for keep sprites (rule 14) | Approved |
| Touch & Mouse Input | Hard | in | Drag feedback and swipe trail; `pointer_active`; `hint_shown("cursor")` | Approved |
| Level State & Match Flow | Hard | in | State, `pause_allowed`, the Armed condition | Approved |
| Campaign Level Data | Soft | in | Region name, level order and name; its B6 checks H1 and H2 (`pause_hit_px`) | Approved |
| Screen Flow & Scene Manager | Hard | out/in | `pause_pressed` out; pause state in | Approved |
| **Depended on by** | | | | |
| Menus & Screens | Soft | out | The place of the top band and the bottom strip, kept clear by the Pause panel (its rule 11) | Approved |
| Feedback & Juice, Audio (after UAT-1) | Soft | out | The HUD's event hooks and effect slots | Not yet designed |
| Tutorial & Onboarding (after UAT) | Hard | out | Strip prompts and highlight requests | Not yet designed |
| Accessibility (Alpha) | Hard | out | The reduced-motion flag (committed). Size and contrast overrides are a later tier, not committed | Requirements in `design/accessibility-requirements.md`; GDD not yet designed |
| Strings data file (UAT-1); Localization (after UAT) | Soft | in | Strip texts and labels; length limits once Localization exists | Data file in UAT-1; Localization not started |

**Bidirectional check** (re-verified 2026-11-22, cross-GDD review round 2). Troop Generation, Keep Levels, Rope Links, Troop Marching, Touch & Mouse Input, Level State, Campaign Level Data and Screen Flow (which names the HUD's Pause button as a source of `pause_pressed`) all name the Level HUD. Unit Cards & Upgrades (Interactions, Dependencies; added 2026-11-25) names it too, as do Unit Roster & Stats (Interactions, Dependencies: kind `id` and `size`) and Factions (Interactions, Dependencies: the two races for sprites); rows for both added 2026-11-26. Menus & Screens names it (Interactions, Dependencies: the bands its Pause panel keeps clear); row added 2026-11-29.

## Visual/Audio Requirements

*Art-director row applied (lens-specialists), from art bible §1–4; the HUD is the table register.*

**Principles that govern the HUD** (art bible §1, §3, §4):
- **Colour belongs to whoever owns it** (Principle 1): the HUD is Ink and Info White; owner colour appears only as data — the plaque edge, the slot runes, the bar segments, the rope and pawn colours. Neutral is Monster Green (art bible §4); grey (Steel) is for what has no owner: the all-zero bar and a snapped rope. Crimson never frames anything.
- **Silhouette first, face second** (Principle 2): keeps lead (tallest, outlined), ropes second (continuous lines), pawns support (one stream), terrain falls back (§3 hero and supporting shapes). The HUD draws keeps above pawns, pawns above ropes, terrain beneath (fixed layers, ADR-0006) and never puts a tag over a keep's touch circle or on its own keep's body; two exceptions are accepted: up to 11 px of a level 3 spire may sit under a band tag (H1), and a plaque or slot row may cross the spire of a tall keep directly below it (F3).
- **Splash art is the payoff** (Principle 3): nothing on the table is splash; the Win overlay's amber dim is where the register changes (Menus & Screens).
- **UI shape grammar** (§3): Table HUD tags are flat with clipped corners and no ornament; only UI has clipped corners, so a tag never reads as a figure. Slot dots are small runes, not circles.
- **Glow budget** (§2): the send pulse along a rope and the cap glint are the only rhythmic glows, each at most 25% brighter than its base, the glint a short sweep every `glint_period` and never steady. Plaques themselves never glow.
- **Colour-blind marks** (§4): the player's rope has round beads on a solid line, the rival's barbed chevrons on a dashed line; banners sun vs crescent; the refusal cross is UI Red (25° warmer than crimson) as a white-edged X in a parchment ring over a greyed preview. The HUD must stay readable in greyscale (AC18).
- **Text under the Pause dim** (decided 2026-12-02, user): while the Pause overlay or its Confirmation is up, the bar's "You N" and "Rival N" labels draw in Info White instead of the owner's light colour, as the title and the strip already do, so band text keeps at least 4.5:1 under Deep Wood at 45% (about 5.8:1 on opaque Ink; 24 px text is not large text). Owner still reads from the sun and crescent caps and the fixed sides. The Pause button is not drawn while the overlay is up (rule 13). A capture word or "+N" frozen on screen follows the same rule (decided 2026-12-02, user): Info White with its Ink outline while paused, the owner's light colour again on Resume.

**Visual feedback per event:**

| Event (owner) | HUD draws |
|---|---|
| Beat (Troop Generation) | Number pops over `pop_time` and, on owned keeps, "+N" rises beside the plaque for 0.5 s; the beat is never suppressed by combat effects (Troop Generation Game Feel) |
| Cap reached (Troop Generation) | Glint sweep across the tag every `glint_period` while full |
| Level rose (Keep Levels) | New hollow dot on the same step; float text "Level L · N ropes" rising `float_rise_px`, fading over `float_time`; the storey grows (Keep Levels' art) |
| Level dropped (Keep Levels) | Dot removed; crumble about 0.3 s; no text |
| Rope tied / extending / active (Rope Links) | Rune rope grows over `rope_extend_time`; then a send pulse every `send_interval`; pins in owner colour |
| Rope cut (any reason) | Both halves sag and fade over `rope_fade_time` from the cut point with a brief rune scatter; one snap sign for every cause (Rope Links Visual/Audio) |
| Pawn marching / fallen (Troop Marching) | Figure on its lane, bobbing; fallen fades over `pawn_fade_time` with a dust puff and steel sparks (art bible §4: gold means a gain; Troop Marching Visual/Audio) |
| Veteran launched (Unit Cards & Upgrades, carried by Troop Marching) | The veteran variant of its kind's figure: a small silhouette addition in the owner's trim, same size, no glow, kept for the pawn's whole march |
| Keep hit / reinforced / captured (Troop Marching) | Brief flash on the plaque edge, at most one start per `keep_flash_gap` per keep (rule 7); on capture a flag burst in the new owner's colour (it counts as a flash and does not start inside the gap, rule 7), the capture word ("Taken!", "Lost!" or "Seized", 1.6 s, in the captor's light colour) and the plaque recolours on that step |
| Drag, resolved target, refusal, swipe (Input) | Preview rope, target ring, refusal cross, swipe trail |
| Refusal text (Rope Links), hints (Input, Level State) | The strip |

**Audio** (Audio GDD, after UAT-1; listed so the hooks exist): the HUD plays nothing itself. The tie chime, cut snip, refusal "no", level-up chord, capture fanfare and the march thud belong to their owning GDDs and the Audio GDD; the Pause button gets a UI tick.

**Animation and style constraints:** pixel art at the table's logical resolution, no sub-pixel positions for sprites (ropes and the preview may be vector lines); plaque text in the UI font at integer sizes; the top band and strip are screen-space and may use the frame's parchment-free Table HUD style only. A plaque and its slot row lie within about 68 px below the keep's base, and plaques and slot runes are drawn above every keep sprite (F3).

📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:level-hud` for the plaque tag, slot runes, bar frame, strip tag, Pause icon, refusal cross and preview ring. The pawn figures (one per kind) and their veteran variants are `system:unit-roster-stats` and `system:unit-cards-upgrades`; keep silhouettes per race are `system:keep-levels`.

## Game Feel

- **One glance.** Pillar 2's test: a rule, effect or number that makes the table harder to read in one glance is cut or moved off the table. The HUD's whole table layer is plaques (needed), ropes and pawns (the game) and the preview (the verb); everything else is in the two bands. The playtest check: a first-time tester, shown a frozen mid-level screenshot for two seconds, can say who is winning and which keep is in danger (AC19).
- **Current, never late.** Plaques and the bar update on the frame the data changes; no easing on numbers. A troop count that lags a capture by half a second reads as a bug.
- **Feedback for every action, in place.** A tie draws from the finger; a refusal shows its cross where the finger is and its reason in the strip; a cut leaves a trail and a snap. The player never has to look away from the keep they are acting on to learn what happened.
- **Owner at a glance, not by colour alone.** Beads vs chevrons, sun vs crescent, round vs spiked helms: the greyscale test is a release criterion, not a nice-to-have.
- **Reference feel:** Galcon's number-on-every-planet readability and Mushroom Wars 2's one-bar "who is winning", on a phone in portrait.

## UI Requirements

The HUD is itself the UI of the Level screen. Elements and their owners of content:

| Element | Where | Content from | Notes |
|---|---|---|---|
| Plaque | Under every keep (table layer) | Troop Generation, Keep Levels, Rope Links | Count, slot dots, owner edge |
| Title line | Top band, left | Campaign Level Data | "[Region] [order] · [Name]"; no clock |
| Strength bar | Top band, under the title | Troop Generation | Three segments, a centre notch, two labels above its ends with sun and crescent caps; keep troops only |
| Pause button | Pause corner, top-right (96 px hit area, exempt from the band shrink, H2) | Screen Flow | Hidden in Ending; a mute slot reserved beside it |
| Message strip | Bottom strip, centre | Rope Links, Input, Level State, Tutorial | One line, priority F2 |
| Preview, ring, cross, trail | Table layer | Touch & Mouse Input | Transient |

Touch targets: the Pause button's hit area is 96 px square (Touch & Mouse Input's I1 minimum, about 9 mm) on every level, including those whose top band shrinks (H2); nothing else in the HUD is tappable (the table's keeps and ropes are Input's hit-test, not the HUD's). All text is laid out at 24 px or more (game-wide rule, decided 2026-11-29: only a string that would overflow may shrink, down to `min_font_px` 18, before it truncates) and comes from the UAT-1 strings data file, laid out with room for 30% expansion so Localization (after UAT) needs no layout change.

> **📌 UX Flag — Level HUD**: this system has UI requirements. In Phase 4 (Pre-Production), run `/ux-design level-hud` to create its UX spec (layout, sizes, states, accessibility floor) before writing epics. Stories that reference the HUD should cite `design/ux/level-hud.md`, not this GDD directly. This single spec also closes the UX flags Troop Generation, Keep Levels, Rope Links, Troop Marching & Clashes and Touch & Mouse Input raised for their HUD elements. Note this in the systems index for this system.

## Cross-References

| This GDD relies on | In | What it relies on |
|---|---|---|
| Troop Generation | Rules 1, 4, 6; UI Requirements; AC24 | `troops`, cap, beat event; plaque font 24 px (23 in the prototype); the strength bar sums |
| Keep Levels | Rules 9, 11; Visual/Audio; UI; AC20 | `level_rose` / `level_dropped`; slot dots; float text; no text on a drop |
| Rope Links | Rules 4, 7, 13; F4; Visual/Audio; UI; AC29 | Rope states and lanes; refusal texts; the one snap sign; rival ropes visible |
| Troop Marching & Clashes | Visual/Audio; AC-M43 | `pawns()`; pawn and clash drawing; the pawn budget |
| Touch & Mouse Input | Rule 6; Visual/Audio; UI; I1 | Drag feedback, trail; the preview states; touch minimum |
| Level State & Match Flow | Rules 2, 10; Interactions; Open Question 7 | Armed hint, `pause_allowed`; no clock (closed here) |
| Campaign Level Data | Rule 2; Content | Names and order |
| Screen Flow & Scene Manager | Rules 5, 6 | Overlays freeze the screen; `pause_pressed` |
| Menus & Screens | Rules 3, 11; AC20, AC21 | The Pause panel stays clear of the top band and the bottom strip; from UAT-2 it carries the elapsed time and the star time the HUD does not show |
| Stars & Rewards | Open Question 1 (closed 2026-11-29) | The `time` goal is read in Pause only |
| design/art/art-bible.md | §1 Principles 1–3, §2 glow budget, §3 UI shape grammar, §4 UI palette and colour-blind table | The HUD's register |

**Edits other documents need as a result of this GDD** (1–5 applied 2026-11-22; H1 is Campaign Level Data's B6):
1. `level-state-match-flow.md`: close Open Question 7 (no clock during play; time on the result overlays only).
2. `screen-flow-scene-manager.md`: note that the Level HUD's Pause button is a source of `pause_pressed` beside Input's P key.
3. `systems-index.md`: row 12 → Designed with the GDD link and the UX flag; add Troop Generation, Troop Marching & Clashes, Campaign Level Data (soft) and Screen Flow to Depends On.
4. `campaign-level-data.md`: add invariant H1 (no keep's touch circle under the HUD bands) as its warning B6.
5. `design/registry/entities.yaml`: register `strength_bar` and `strip_message` (formulas) and `plaque_font_px` 23, `hud_top_px` 100, `hud_bottom_px` 60, `strip_time` 2.4 (constants; the accessibility and tutorial GDDs will cite them). `plaque_font_px` is 24 since 2026-11-29 (edit 6).
6. `design/registry/entities.yaml` (2026-11-29): `plaque_font_px` 24 and `plaque_width` at the new font; register `pause_hit_px` 96 and `armed_ghost_delay` 3.0; this GDD added to `referenced_by` of `min_font_px`.
7. `campaign-level-data.md` (2026-11-29): B6 also checks H2, at `keep_hit_radius`.
8. `touch-mouse-input.md` (2026-11-29): rule 3 says a press inside a UI control's rectangle (the Pause square) goes to the control before any keep hit test, at any `keep_touch_radius`.

## Acceptance Criteria

Baseline data: table 720 × 1,280; `plaque_font_px` 24; `bar_width_px` 500; `strip_time` 2.4 s; `pop_time` 0.25 s; `float_time` 1.6 s; `glint_period` 2.5 s; `hud_top_px` 100; `hud_bottom_px` 60; `keep_hit_radius` 78. Tags: **[Logic]** automated test in `tests/unit/` against the HUD's view model (the values it would draw), **[Integration: X]** in `tests/integration/`, **[UI]** retained screenshot in `production/qa/evidence/`, **[Playtest]** observed in UAT. `qa-lead` lens applied: every rule and formula has a criterion; boundaries are AC2, AC6, AC9.

- **AC1 [Logic] (F1)**: GIVEN gv-01 at start (player 10, neutrals 36, rival 10), THEN the bar widths are 89, 322 and 89 px and the labels read "You 10" and "Rival 10"; GIVEN 4 player pawns of strength 1 in flight, THEN `S_player` is still 10; GIVEN the player then cuts every rope, THEN the bar does not change on that step.
- **AC2 [Logic] (F1 boundary)**: GIVEN every keep at 0 troops, THEN three equal grey segments and both labels "0"; GIVEN the rival at 1 troop against a player at 599, THEN the rival segment is at least 1 px wide.
- **AC3 [Logic] (F2)**: GIVEN an Armed level, THEN the strip reads "Tie a rope to begin"; WHEN the first drag is refused with `self`, THEN the strip still reads the Armed hint. GIVEN a Running level where a level 1 keep holds 1 rope, WHEN a `slots` refusal arrives, THEN the strip reads "Level 1 keep: only 1 rope. Grow it or cut one." for 2.4 s and then is empty; WHEN a second refusal arrives after 1 s, THEN the new text shows and the timer restarts.
- **AC4 [Logic] (F2, pause)**: GIVEN a refusal showing with 1.0 s left, WHEN the game is paused for 10 s and resumed, THEN the refusal still shows for 1.0 s.
- **AC4b [Logic] (rule 12, `blocked`)**: GIVEN Rope Links refuses a tie with `blocked` (possible only from a direct call; Input redirects a player drag to the nearer keep), THEN the strip shows no text and keeps its current message.
- **AC5 [Logic] (F3, rule 3)**: GIVEN a keep with 7 troops, THEN the plaque is 42 px wide and 31 px tall; GIVEN 60, THEN 54 px wide; GIVEN `plaque_font_px` raised to 30 in the data file, THEN with no code change the digit width is 14 px and the plaque for 60 troops is 58 px wide and 37 px tall, with the number drawn at 30 px inside it.
- **AC6 [Logic] (rule 4 boundary)**: GIVEN a neutral keep, THEN no slot dots; GIVEN a player keep at level 3 holding 2 ropes (one Extending), THEN three dots, two filled; GIVEN a rival keep at level 2 holding 0, THEN two hollow dots.
- **AC7 [Logic] (rule 5)**: GIVEN `level_rose(k, 1, 2)` on step S, THEN on S the plaque shows two dots and the float text "Level 2 · 2 ropes" starts; GIVEN `level_dropped`, THEN no float text.
- **AC8 [Logic] (rule 5)**: GIVEN a keep at `troop_cap`, THEN a glint sweep starts every 150 steps and lasts under 150 steps; GIVEN 59 troops, THEN none.
- **AC9 [Logic] (H1 boundary)**: GIVEN the five shipped levels (gv-01 … gv-05), THEN H1 holds on gv-01 and gv-02 and warns on gv-03, gv-04 and gv-05, whose shipped top bands are 97, 87 and 77 px; max y 1,110 ≤ 1,142 on all five; GIVEN a level with a keep at y 150, THEN the loader warns and the shipped band shrinks to 37 px on that level.
- **AC10 [Logic] (rule 13)**: GIVEN Level State enters Ending with a refusal showing, THEN the strip is empty on that step and the Pause button is hidden; GIVEN the match resumes from Pause, THEN the button is shown again.
- **AC11 [Integration: Rope Links] (rule 6)**: GIVEN a rope tied at step 0, THEN the drawn rope reaches the target at step 12 (`rope_extend_time` 0.2 s), pulses every 36 steps, and after a cut at step 1,200 is gone from the draw list at step 1,254 (`rope_fade_time` 0.9 s).
- **AC12 [Integration: Touch & Mouse Input] (rule 8)**: GIVEN a drag from a player keep resolved to a neutral, THEN the preview and the target ring are drawn on the next rendered frame after Input publishes the drag, on a Running and on an Armed level alike; GIVEN Rope Links' `tie_legal` refuses the target, THEN the preview is greyed and the UI-Red cross is drawn; GIVEN the gesture ends, THEN both vanish on the next rendered frame; GIVEN a drag that returns over its origin keep (Input's `over_origin` true), THEN no preview rope is drawn, and when the pointer leaves the origin over empty space the rope is drawn to the finger again.
- **AC13 [Integration: Troop Marching & Clashes] (rule 7)**: GIVEN `pawns()` returns 300 pawns, THEN 300 figures are drawn on their lanes, and a pawn that fell at step S is drawn fading until step S + 54 and not after.
- **AC14 [Integration: Screen Flow] (rule 11)**: GIVEN Running, WHEN the Pause button is tapped, THEN Screen Flow receives `pause_pressed` and the Pause overlay opens with the HUD frozen beneath its dim.
- **AC15 [Integration: Campaign Level Data] (rule 9)**: GIVEN gv-03 is built, THEN the title reads "Green Vale 3 · Crossroads" and no clock is drawn anywhere on the Level screen; GIVEN gv-04 is built, THEN the title reads "Forest 1 · Twin Hills" (its own region's name and its order within that region, not 4).
- **AC16 [Integration: Troop Generation] (rule 5)**: GIVEN a beat adds 2 troops to a keep under attack losing 1 per second, THEN the pop plays on the beat step regardless of the hit flashes (Troop Generation AC24).
- **AC17 [UI] (rules 2–12)**: retained screenshots on the minimum phone in portrait of gv-01 Armed (hint showing), gv-03 mid-match (two sides' ropes on lanes, pawns, a full keep glinting, the bar moved), a refusal moment (cross and strip), and Ending (frozen board, empty strip, no Pause button). Every plaque number is legible at arm's length (tester-confirmed).
- **AC18 [UI] (rule 14)**: the mid-match screenshot converted to greyscale still lets a tester name the owner of every keep, rope and pawn from shape alone; the screenshot includes a veteran pawn, and the tester tells it from a plain pawn of its kind by shape.
- **AC19 [Playtest] (Game Feel)**: 5 first-time UAT testers each see a frozen mid-level screenshot for two seconds and are asked who is winning and which keep is in most danger; 4 of 5 correct on both passes.
- **AC20 [Logic] (rule 15)**: GIVEN `strip_time`, `bar_width_px` and `hud_top_px` changed in the data file, THEN the HUD uses the new values with no code change; GIVEN a strip string changed in the UAT-1 strings data file, THEN the new text shows.
- **AC21 [Logic] (F1 rounding)**: GIVEN player 10, neutral 36, rival 10 and nothing marching, THEN the widths are 89 / 322 / 89 px; GIVEN player 1, neutral 2,000, rival 1, THEN 1 / 498 / 1 px; GIVEN player 3, neutral 0, rival 1 (raw 375 / 0 / 125), THEN 375 / 0 / 125 px with the rival taking `bar_width_px − w_player`; in every case the three widths sum to `bar_width_px`.
- **AC22 [Integration: Touch & Mouse Input] (F2, rule 12)**: GIVEN a Running level on a computer, WHEN Input raises `hint_shown("cursor")`, THEN the strip shows "Right mouse cuts a rope" for 2.4 s and then falls to the next priority; WHEN a refusal arrives while the hint shows, THEN the refusal replaces it; GIVEN an Armed level (no match step runs), WHEN the hint event arrives, THEN it shows over the Armed hint and, 2.4 s of unpaused rendered time later with the level still Armed, the Armed hint returns. (No refusal with text can come from player input while Armed, so the cursor hint is the case that proves the timer runs in Armed; an injected `tie_refused` test double may cover a texted refusal.)
- **AC23 [Logic] (rule 7, kinds and veterans)**: GIVEN `pawns()` returns a `human_t1`, a `beast_t2` (`size` from Unit Roster & Stats) and a veteran `human_t1`, THEN the view model holds the soldier figure, the beast rider figure at its kind's `size`, and the veteran variant of the soldier at the same size as the plain one; GIVEN a pawn whose kind has no figure, THEN the `human_t1` figure is drawn and one log line names the kind.
- **AC24 [Logic] (rule 14, keeps by race)**: GIVEN a match with a human player and a beast rival, THEN each keep's sprite key is its level and its owner's race, a neutral keep's is the human set, and a keep captured by the other side takes the new owner's race on that step.
- **AC25 [Logic] (H2, rule 11)**: GIVEN the five shipped levels (gv-01 … gv-05) at baseline, THEN no keep's touch circle intersects the Pause hit rectangle (x 616–712, y 0–96), the smallest clearance being 4.9 px on gv-04; GIVEN gv-05, whose top band is 77 px, THEN the Pause hit area is still 96 px square; GIVEN a level with a keep at (640, 150), THEN the loader warns naming H2.
- **AC26 [Logic] (rule 5, "+N" and capture word)**: GIVEN a beat that adds 2 troops to a player keep, THEN the view model holds a "+2" for 0.5 s beside that plaque; GIVEN a beat on a neutral keep, THEN none; GIVEN `keep_captured` and `level_rose` on one keep on one step, THEN the view model holds the capture word and no level-rise text for that keep; GIVEN a level rise on gv-05's keep at (360, 190), THEN its text is placed under the slot row with a rise of 0.
- **AC27 [Logic] (text rule)**: GIVEN the UAT-1 strings file, THEN every title, label, strip and float text is laid out at 24 px or more on every shipped level (gv-01 … gv-05, so both title forms: "Green Vale 3 · Crossroads" and "Forest 1 · Twin Hills"); GIVEN a 70-character strip string, THEN it is drawn on one line at 18 px or more inside the 688 px limit; GIVEN a 120-character strip string, THEN it is drawn on one line at 18 px and truncated.
- **AC28 [Logic] (rule 13, Armed ghost)**: GIVEN gv-01 Armed and no press for 3.0 s of unpaused rendered time, THEN the view model holds a ghost drag from keep 0 (360, 1060) to keep 2 (170, 880), which is exactly as far as keep 3 (550, 880) and has the lower id; GIVEN 2.0 s with no press, a tap on the Pause button, 10 s paused and a tap on Resume, THEN the ghost shows 1.0 s after the Resume (neither tap reaches Input, so `pointer_active` stays false); GIVEN `pointer_active` turns true, THEN the ghost is hidden on that frame; GIVEN it turns false (release or `gesture_cancelled`) with the match still Armed, THEN the ghost shows again 3.0 s later; GIVEN the first tie is accepted, THEN it is not shown again in that match; GIVEN gv-02 (never Armed), THEN none.
- **AC29 [Logic] (edge case, raised touch radius)**: GIVEN `touch_radius_setting` 120, so gv-04's `keep_touch_radius` is 110 (half its smallest spacing, 220 px), and the keep (570, 200) owned by the player in the fixture, WHEN a press lands at (620, 92), 88.5 px from that keep's touch centre, THEN `pause_pressed` is raised and neither a drag nor a swipe starts; the loader raises no H2 warning, since H2 is measured at `keep_hit_radius`.
- **AC30 [Logic] (rule 13, paused)**: GIVEN a Running level, WHEN Screen Flow opens the Pause overlay, THEN the view model holds the Pause button as hidden and the title and both bar labels with the Info White text colour; WHEN the Confirmation box replaces the Pause panel, THEN the same; WHEN the match resumes, THEN the button is shown and the two labels hold their owner's light colours again. GIVEN the Win or the Lose overlay is open (state Closed), THEN both labels hold their owner's light colours and the Pause button stays hidden; GIVEN a message box opens over a Running level, THEN the button is hidden and the labels are Info White, as under Pause. GIVEN a capture word and a "+2" on screen on the frame Pause opens, THEN the view model holds both with the Info White text colour while paused and with their owner's light colours again after Resume; GIVEN the same two under the Win overlay (state Closed), THEN both keep their owner's light colours. **[UI]**: in the retained Pause screenshot the three texts measure at least 4.5:1 against their tags.
- **AC31 [Logic] (rule 7, flash cap)**: GIVEN `keep_flash_gap` 21 and a keep that receives arrivals at match steps 0, 6, 12, 21, 30 and 42, THEN flashes start at steps 0, 21 and 42 only, and the plaque number changes at all six steps; GIVEN a flash that started at step 0 and a capture of that keep at step 10, THEN no capture burst starts, and the capture word and the plaque recolour are held on step 10; GIVEN instead a capture at step 21 and an arrival at step 30, THEN the burst starts at step 21, no arrival flash starts at step 21 or at step 30, and the next flash may start at step 42; GIVEN `keep_flash_gap` 12 in the data file, THEN a development build stops with an error naming the value (a shipped build clamps to 21 and logs).
- **AC32 [Playtest] (Game Feel, Pillar 2: the glance on a UAT-2 board; cross-GDD review G8, 2026-12-02)**: GIVEN two frozen mid-level screenshots from the UAT-2 build, one with a `human` player and one with a `beast` player, each showing keeps at levels 1, 2 and 3 on both sides, pawns of all three unit kinds on ropes and at least two veterans, and 5 testers who have won gv-03 on that build, WHEN each tester sees each screenshot for two seconds and is asked who is winning and which keep is in most danger, THEN for each screenshot at least 4 of 5 are correct on both. Both screenshots are retained in `production/qa/evidence/`. A fail applies Pillar 2's test to the army layer (the veteran mark, the three kinds' looks, plaque numbers that mean different levels by owner): which of them is cut or moved off the table is decided by ux-designer and art-director, and the criterion is run again.

**Coverage check.** Rules 1–15 each have a criterion (rule 7: AC13, AC23; rule 13: AC10, AC28, AC30; rule 14: AC18, AC24) (rule 1's read-only nature is AC14's "only `pause_pressed`" plus the view-model tests never mutating state); F1–F3, H1 and H2 (AC25) each have a typical and a boundary case (F1 rounding: AC21; F2 cursor hint: AC22); cross-system: AC11–AC16, AC22. Visual and feel criteria carry the required retained-screenshot and playtest forms.

## Open Questions

| # | Question | Owner | Resolve by |
|---|----------|-------|------------|
| 1 | Closed (2026-11-29): `design/ux/level-hud.md` sets them; the title, the labels and the bar are separate tags on stacked rows (rule 10) | — | — |
| 2 | Whether a troop count should colour-shift or shake when a keep is under heavy threat (`incoming` high), or whether the hit flash is enough; Pillar 2 says add nothing unless the glance needs it | game-designer, art-director | After UAT-1 playtest (AC19) |
| 3 | Notch and system-bar insets on real phones; UAT-1 accepts overlap as a known defect | Mobile Platform Integration | After UAT-1 |
| 4 | Closed (2026-11-29): text plus a ghost drag after `armed_ghost_delay` (3.0 s) with no press (rule 13) | — | — |
| 5 | Pawn draw budget on the minimum phone at 600 pawns; a culling or batching rule only if the test fails | performance-analyst | Technical Setup phone test |
| 6 | Closed in part (2026-11-29): a static centre notch (rule 10). Whether keep troops alone read right stays with AC19 | ux-designer | After UAT-1 playtest (AC19) |
