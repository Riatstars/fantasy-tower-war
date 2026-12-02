# UX Spec: Menus & Screens

> **Status**: Approved (`/ux-review` 2026-12-02, second pass; confirmation-box layout revised the same day by user decision; advisory items open in the review report). Ready for `/team-ui`
> **Author**: user + ux-designer
> **Last Updated**: 2026-12-02 (the three blocking fixes of the `/ux-review` of 2026-11-29 applied: the `overlay_closed(kind)` contract, the HUD-clear rule reconciled with the Level HUD spec, the Pause label contrast; not yet re-reviewed)
> **Journey Phase(s)**: unknown (no `design/player-journey.md`); launch, mid-match pause, and the end of every match
> **Platform Target**: Mobile (iOS, Android), touch primary, portrait 720 × 1,280 logical; PC mouse for desktop playtesting only; no gamepad; no hover-only interactions
> **Template**: UX Spec
> **Implements**: `design/gdd/menus-screens.md` (rules 1–13, F1–F5, UI Requirements); also `screen-flow-scene-manager.md` (rules 1, 4, 6, 8–12, UI Requirements), `stars-rewards.md` (rule 8, UI Requirements, Open Question 1), `save-progress.md` (UI Requirements), `faction-collection-unlocks.md` (UI Requirements), `currencies-economy.md` (UI Requirements: counter format), `touch-mouse-input.md` (I1, the controls list), `level-hud.md` (rule 2: the top band and bottom strip)
> **Covers**: Title, Pause, Win, Lose, Confirmation box, Message box, Transition cover. **Reserved only**: the Settings button slots and the Settings frame (Vertical Slice, `design/ux/settings.md`). **Not here**: World Map (`design/ux/world-map.md`), the in-match HUD (`design/ux/level-hud.md`), the Collection (`design/ux/collection.md`).

**How to read the build tags.** Everything untagged is UAT-1. **(UAT-2)** marks what Stars & Rewards and the Collection add. **(VS)** marks Vertical Slice slots that are reserved and not drawn before then.

---

## Purpose & Player Need

These seven screens and overlays are the frame around the match. Each one answers one question the player has at that moment, and should do nothing else:

| Screen / overlay | The player arrives wanting to | Fails if |
|---|---|---|
| **Title** | Get to the war | Start is not the first thing the thumb finds |
| **Pause** | Stop safely, then go back in (or leave on purpose) | Resume is not the obvious move, or the table state can't be read while paused |
| **Win** | Read the reward, then move on | The time, stars and gold can't be read in one glance, or the next fight is more than one tap away |
| **Lose** | Go again | The card reads as a verdict; Retry is not the brightest thing and one tap away (Menus & Screens AC14) |
| **Confirmation** | Be sure, once | A slip destroys a match, a save or a rare currency |
| **Message box** | Know what happened to their progress, then carry on | The text is unclear or the box traps them |
| **Transition cover** | Nothing: it should not be noticed | A screen pops, flashes black or shows half-drawn |

Pillar 3 ("Paint the map, grow the army") sets the order of importance on the Win overlay: the reward is read here first (stars, gold), then shown on the map.

---

## Player Context on Arrival

| Arrives at | From | Mood to design for | Voluntary? |
|---|---|---|---|
| Title | App launch | Calm, wants in. May be a returning player after days | Yes |
| Message box over the Title | Launch, when Save raises a one-time message | Calm, about to be worried. Needs plain words and one clear way on | No (sent by the game) |
| Pause | Mid-match: the Pause button, Back, or the app going to the background | Interrupted or tense. On a return from the background, the player has lost the thread of the match | Either |
| Confirmation (Quit, Restart) | Pause | Decided, or a slip. Design for the slip | Yes |
| Win | 1.5 s (`end_delay`) after the deciding capture | Proud, wired, thumb still on the table | No (sent by the game) |
| Lose | 1.5 s after the last keep fell | Stung. Wants another go before the feeling sets | No |
| Confirmation (Delete progress) | The newer-version message (UAT-1); Settings (VS) | Careful, or confused about what will be lost | Yes |
| Confirmation (Unlock) **(UAT-2)** | The Collection, on an affordable race | Excited, spending a rare currency | Yes |
| Message box over the map or a level | A failed save or a level that failed to load | Mid-flow; the box is an interruption | No |

Two things follow. The result overlays open under a thumb that was just dragging on the table, so their buttons do not act until the overlay fade ends (Screen Flow rule 4). And every destructive choice has its safe answer where the thumb rests.

---

## Navigation Position

- **Title** is the root: (launch) → **Title** → World Map. It is reached again only by Delete progress.
- **Pause, Win, Lose** are overlays on the Level: World Map → Level → **Pause / Win / Lose**.
- **Confirmation** is an overlay that takes the place of whatever asked for it: Pause (Quit, Restart), the newer-version message box or Settings (Delete progress), the Collection (Unlock, UAT-2).
- **Message box** can sit over any screen (Title, World Map, Level, Collection), never over another overlay (Screen Flow rule 1).
- **Transition cover** sits between every two screens.

Exactly one screen is current and at most one overlay is open. When a confirmation opens from Pause, the Pause panel is not drawn beneath it; the dim stays.

---

## Entry & Exit Points

Screen Flow's transitions table is the authority; this is the player's view of it.

| Screen / overlay | Entry source | Trigger | Player carries this context |
|---|---|---|---|
| Title | (app start) | Launch | Nothing; one profile, always continues |
| Title | Confirmation (Delete) | Yes | A fresh profile |
| Pause | Level, `pause_allowed` true | Pause button, Back, Esc, P, app to background | The frozen match, Armed or Running |
| Win | Level | Level State's request, `end_delay` after the deciding step | The result record; from UAT-2 the `win_report()` copy |
| Lose | Level | The same | The result record |
| Confirmation (Quit / Restart) | Pause | Quit or Restart | The cause |
| Confirmation (Delete) | Message box (newer version); Settings over Title or map (VS) | Delete progress | The cause and which of Save's two texts |
| Confirmation (Unlock) (UAT-2) | Collection | Unlock on an affordable race | Race name, price |
| Message box | Any screen with no overlay | A Save event or a load failure, in the order raised | The text; whether it is the newer-version message |
| Cover | Any screen change | Screen Flow | — |

| From | Exit trigger | Destination | Notes |
|---|---|---|---|
| Title | Start | World Map | Back and Esc are ignored on the Title |
| Pause | Resume, Back, Esc, P | Level, match continues | |
| Pause | Restart / Quit | Confirmation | Nothing is lost yet |
| Pause | Settings (VS) | Settings overlay in place of Pause | Slot reserved |
| Win | Next level (shown by F2) | Level (next id) | **One-way:** the frozen table is discarded |
| Win, Lose | World Map, Back, Esc | World Map | One-way. After a region's last level the map plays the conquest |
| Lose | Retry | Level (same id) | One-way |
| Confirmation (Quit) | Yes | World Map | **One-way, destructive:** the match is discarded, nothing recorded |
| Confirmation (Restart) | Yes | Level (same id, initial state) | **One-way, destructive** |
| Confirmation (Delete) | Yes | Title, fresh profile | **One-way, destructive, no undo** |
| Confirmation (Unlock) (UAT-2) | Yes | Collection (its reveal) | **One-way:** diamonds are spent |
| Confirmation (any) | No, Back, Esc | What asked: Pause, the message box, Settings, the Collection | Nothing changes |
| Message box | Continue, Back, Esc | The screen beneath, or the next waiting message | |
| Message box (newer version) | Delete progress | Confirmation (Delete, newer-version text) | No returns to this box |

---

## Layout Specification

Sizes are in logical px on the 720 × 1,280 frame (about 0.09 mm per px on a phone). Type sizes and every style are **provisional** until art bible §7 exists; the rules they must meet are in `design/accessibility-requirements.md` (committed 2026-12-02). Every size here is data (`menus.tres`, Menus & Screens rule 13), not code.

### Shared rules for every panel

| Rule | Value | Source |
|---|---|---|
| Panel width | Pause, Win, Lose: 600 (`panel_max_w`), x 60–660. Confirmation, Message box: 560, x 80–640 | Menus rule 11 |
| Panel position | Centred in the frame, both ways. The one exception is the Confirmation box, which is centred across and placed down the frame by its No button (see Confirmation box; decided 2026-12-02, user) | Menus rules 6, 11 |
| Inner padding | 40 | spec |
| Button, full width | 520 × 96, x 100–620. Hit area = the art, never smaller than 96 × 96 | Touch I1 (96 px ≈ 9 mm) |
| Button gap | At least 16 between hit areas; 20 in a vertical stack | spec |
| Dim | Covers the whole display, including letterbox bars; one dim layer only | Menus edge case |
| **HUD-clear rule** | See below | Menus rule 11 |

**HUD-clear rule (measurable).** For Pause, Win, Lose, and any Confirmation or Message box drawn over the Level: the panel's rectangle lies inside y 116 to 1,204. That is Level HUD's top band (0 to `hud_top_px`, 100) and bottom strip (1,280 − `hud_bottom_px`, 60, so 1,220 to 1,280), each with a 16 px margin. Level HUD's band edges (y 100 and y 1,220) and these panel bounds (y 116 and y 1,204) are one rule, the bands plus a 16 px gap, stated the same way in `design/ux/level-hud.md` (decided 2026-12-02, user). The baseline band values are used even on levels where the HUD shrinks its band (gv-03 to gv-05), so the rule is the same on every level. The tallest panel here is the Win panel, 764 px (y 258–1,022). Opening or closing an overlay moves and resizes no HUD element: the strength bar row has the same rectangle on the frame before the overlay opens and on every frame while it is open. The dim covers the band (it is drawn beneath the dim, as Level HUD rule 13 says); the panel never does. This protects both things the GDD names: the strength bar's row and the strip. Checked against `design/ux/level-hud.md` (Open Question 5, closed 2026-12-02). Its top band is three stacked rows whose lowest pixel is y 90 (Default), 74 (Compact), 44 (No title) or 18 (Bar only); its Pause corner's hit area is x 616–712, y 0–96; its strip tag is y 1,228–1,272. All lie outside y 116–1,204, so the rule holds on every band variant.

**What stays visible beneath each overlay** (always dimmed, never covered by a panel):

| Overlay | Title tag | Bar labels | Strength bar | Pause button | Bottom strip |
|---|---|---|---|---|---|
| Pause; a Confirmation from Pause | Yes | Yes, drawn in Info White (see Pause) | Yes | **Hidden** while the overlay is open (decided 2026-12-02, user; Level HUD GDD AC10 shows it again on Resume) | Yes: its message is kept and its timer stops |
| Win, Lose | Yes | Yes | Yes | Hidden since the deciding step | Empty: the HUD cleared it on the deciding step |
| A message box over a live level (a failed save shown after Retry or Next level) | Yes | Yes, drawn in Info White, as under Pause | Yes | **Hidden** until the box closes (Level HUD GDD rule 13, edge case; decided 2026-12-02) | Yes: as under Pause |

Hiding the Pause button moves and resizes nothing else. These coordinates are for a 9:16 display. Taller than 9:16, the HUD's bands anchor to the safe area and sit in the letterbox outside the frame; with a notch the band starts below the safe-area inset. The test therefore compares each panel's rectangle with the HUD's drawn band and strip rectangles plus 16 px, and uses 116 and 1,204 only on a 9:16 display.

### Title

```
 0                                             720
 +------------------------------------------------+ 0
 |                                    [ ⚙ ]  <- S |   Settings slot (VS), hit 608-704 x 16-112
 |                                                |
 |        ####  T O W E R   W A R  ####           |   N: name, x 60-660, y 140-340
 |                                                |
 |      ~ Rope your keeps. Take the table. ~      |   G: tagline ribbon, y 356-404
 |                                                |
 |                                                |
 |          (heroes-and-gods splash:              |   A: splash, full frame, cropped from its
 |           faces and figures here)              |      centre, never stretched
 |                                                |
 |                                                |
 |   ,----------------------------------------.   |
 |   |  (drag)   Drag to tie                  |   |   L: controls list, x 80-640, y 780-940
 |   |  (swipe)  Swipe or tap a rope to cut   |   |      (touch variant shown)
 |   `----------------------------------------'   |
 |                                                |
 |          +========================+            |
 |          ||        START         ||            |   B: Start, x 160-560, y 980-1100 (primary)
 |          +========================+            |
 |                                                |
 |                    v0.1.0                      |   V: version, y 1228-1256
 +------------------------------------------------+ 1280
```

| Zone | Area | Contents | Rule |
|---|---|---|---|
| **A: Splash** | Full frame | Heroes-and-gods splash | Cropped from its centre off 9:16; faces kept inside y 420–760, clear of N and L |
| **S: Settings corner** | Hit x 608–704, y 16–112 | Settings button (VS) | The same corner as the World Map spec. Empty before the Vertical Slice; nothing else may use it |
| **N: Name** | x 60–660, y 140–340 | The game's name, gold-edged letters | Art, not text: a localized logo is an asset swap |
| **G: Tagline** | x 80–640, y 356–404 | One line, 28 px, on a parchment ribbon | Text never sits straight on the splash |
| **L: Controls list** | x 80–640, y 780–940 | Two rows for this device, each an icon and a line, 28 px | Parchment panel. Touch & Mouse Input owns the wording and which variant |
| **B: Start** | x 160–560, y 980–1,100 (400 × 120) | Start, primary | In the thumb's arc for either hand. The largest button in the game |
| **V: Version** | x 160–560, y 1,228–1,256 | Version string, 24 px | On a Deep Wood plate; not interactive |

**No "Continue at Green Vale 3" line under Start** (decided 2026-11-29, user; closes Menus & Screens Open Question 5). The Title shows the same single Start to a fresh and a returning player (its AC8), and the map's outline and pulse already answer "where was I" one tap later. Revisit when region 2 has content.

### Pause

```
 +------------------------------------------------+ 0
 | [Green Vale 3 · Crossroads]          (pause    |   HUD top band, 0-100: three stacked rows,
 | You 42                  Rival 31      button   |   drawn beneath the dim, never covered by the
 | [===========|====|===========]        hidden)  |   panel; labels in Info White while Pause is open
 |- - - - - - - - - - - - - - - - - - - - - - - - | 116  panel limit
 |   (frozen table under Deep Wood dim, 45%)      |
 |   ,--------------------------------------.     | 310
 |   |              PAUSED           [ ⚙ ]  |     |   "Paused" 48 px, y 350-422; Settings slot (VS),
 |   |     Green Vale 3 · Crossroads        |     |   hit x 556-652, y 318-414; title 28 px, y 430-470
 |   |            Time 1:05.3               |     |   P: time slot, y 478-550            [UAT-2]
 |   |          Star time 1:20.0            |     |      two 36 px rows, 28 px type
 |   |   ------------- ᚱ -------------      |     |   rune divider, y 562-586
 |   |   +==============================+   |     |
 |   |   ||          RESUME            ||   |     |   y 610-706 (primary)
 |   |   +==============================+   |     |
 |   |   [           RESTART            ]   |     |   y 726-822
 |   |   [            QUIT              ]   |     |   y 842-938
 |   `--------------------------------------'     | 970
 |   (frozen table)                               |
 |- - - - - - - - - - - - - - - - - - - - - - - - | 1204 panel limit
 |          (message strip, kept as it was)       |   HUD bottom strip, 1220-1280
 +------------------------------------------------+ 1280
```

Panel 600 × 660, x 60–660, y 310–970, the same in every build. "Paused" is centred and at most 360 px wide, so the Settings slot's corner stays clear in every build.

**The time slot P (UAT-2).** Decided 2026-11-29 (user, with the Level HUD decisions; answers Stars & Rewards Open Question 1): the `time` goal is readable in Pause and nowhere on the HUD. The slot shows two lines:

| Line | Shown when | Draft text |
|---|---|---|
| Elapsed time | Always (UAT-2) | "Time 1:05.3": the match time so far, in F3's format. It does not change while paused. While the match is Armed it reads "Time 0:00.0" |
| Star time | The level has a `star_time` | "Star time 1:20.0", the same wording as the Win overlay's line. Not drawn on a level with no `time` goal; the elapsed line stays in the upper row |

The slot is empty parchment in UAT-1, and its height is kept in every build, so Resume, Restart and Quit never move (the same rule as the Win overlay's slots). The two lines are plain text in Ink Brown: no colour, mark or warning tells the player the star time has passed. They compare the two numbers, as on the Win overlay.

**The Pause panel does not repeat the strength numbers** (decided 2026-11-29, user; closes Menus & Screens Open Question 4). The HUD-clear rule keeps the real bar and its "You N / Rival N" labels on screen, dimmed, in the place the player already looks for them. In their owner colours the labels would fall to about 3.0:1 (player) and 2.4:1 (rival) against their Ink tag under the 45% dim (computed from the art bible's values, not measured), below the 4.5:1 that 24 px text needs. So while Pause or a Confirmation from Pause is open, the HUD draws the two label texts in Info White, about 5.8:1 under the dim (decided 2026-12-02, user; the Level HUD GDD and spec carry the rule). The sun and crescent caps and the fixed sides still say whose number is whose. The colour changes on the frame the overlay opens and returns on the frame it closes; no label moves or resizes. The acceptance criteria check the measured ratio.

### Win

```
 +------------------------------------------------+ 0
 | (HUD top band beneath the amber dim, 45%)      |
 |- - - - - - - - - - - - - - - - - - - - - - - - | 116
 |   (conquered table glowing through)            |
 |   ,--------------------------------------.     | 258
 |   |          Crossroads taken!           |     |   H: header, 40 px, 1 line, y 298-362
 |   |                                      |     |
 |   |         (★)     (★)     (☆)          |     |   R: star row slot, y 374-478    [UAT-2]
 |   |         win     time    clean        |     |      88 px stars, centres x 248 / 360 / 472
 |   |                                      |     |      (the words name the goals: marks, not text)
 |   |               Clear!                 |     |   C: "Clear!" 32 px, y 490-538
 |   |        1:30.5 · best 1:12.0          |     |   T: time line (F1), 36 px, y 538-590
 |   |         Star time 1:20.0             |     |   W: reward slot, y 598-714      [UAT-2]
 |   |          Keeps lost: 2               |     |      star time, keeps lost, gold (F5),
 |   |   (o) +110 gold (100 stars + 10 win) |     |      packed upward, fixed order
 |   |   ------------- ᚱ -------------      |     |   divider, y 730-754
 |   |   +==============================+   |     |
 |   |   ||        NEXT LEVEL          ||   |     |   y 770-866 (primary; shown by F2)
 |   |   +==============================+   |     |
 |   |   [          WORLD MAP           ]   |     |   y 886-982
 |   `--------------------------------------'     | 1022
 |- - - - - - - - - - - - - - - - - - - - - - - - | 1204
 +------------------------------------------------+ 1280
```

Panel 600 × 764, x 60–660, y 258–1,022, the same in every build and for every report.

| Zone | Area (y) | Contents | Rule |
|---|---|---|---|
| **H: Header** | 298–362 | "[Level name] taken!" | One line, never two (GDD edge case). Falls back to "[Region] [order]" |
| **R: Star row slot** (UAT-2) | 374–478 | Three stars, 88 px, fixed order `win`, `time`, `clean`, each with its goal mark | **Empty in UAT-1** and for an absent or empty report: plain parchment, no outline, no placeholder star |
| **C: Clear** | 490–538 | "Clear!" | The same on every win |
| **T: Time line** | 538–590 | "1:30.5 · best 1:12.0" (F1, F3) | Tabular digits, so the line does not shift between wins |
| **W: Reward slot** (UAT-2) | 598–714 | 0 to 3 lines: star time (36 px row, 28 px type), keeps lost (36 px row, 28 px type), gold (44 px row, 28 px type, with Currencies' gold icon at 32 px) | Lines pack upward in the fixed order, so the star time is always directly under the time line it is compared with. **Empty in UAT-1** |
| **Buttons** | 770–866, 886–982 | Next level (primary), World Map | **Never move:** not between builds, not with the number of reward lines, not during the fill |

When F2 hides *Next level* (a region's last level, or a locked next level), *World Map* stays in its own lower slot and the upper slot is plain parchment. The lower button never jumps to where the thumb expects *Next level*. The lone *World Map* keeps its secondary style, as the Result Overlay pattern has it (`design/ux/interaction-patterns.md`): a button never changes style with what is beside it (Open Question 7, closed 2026-12-02).

**Splash.** The Win overlay is a splash moment (art bible Principle 3). Where the art sits (behind the header, around the panel) is the art director's; it may not enter the zones above or cover the top band.

### Lose

```
 +------------------------------------------------+ 0
 | (HUD top band beneath the slate dim, 60%)      |
 |- - - - - - - - - - - - - - - - - - - - - - - - | 116
 |   ,--------------------------------------.     | 344
 |   |          (furled blue banner)        |     |   banner art, y 384-504
 |   |            The keep fell.            |     |   header, 40 px, y 516-580
 |   |             Time 1:30.5              |     |   this attempt's time, 32 px, y 580-628
 |   |   ------------- ᚱ -------------      |     |   divider, y 644-668
 |   |   +==============================+   |     |
 |   |   ||           RETRY            ||   |     |   y 684-780 (primary, the brightest thing)
 |   |   +==============================+   |     |
 |   |   [          WORLD MAP           ]   |     |   y 800-896
 |   `--------------------------------------'     | 936
 |- - - - - - - - - - - - - - - - - - - - - - - - | 1204
 +------------------------------------------------+ 1280
```

Panel (the weathered card) 600 × 592, x 60–660, y 344–936. No best time, no stars, no gold, no accent gold. The card is short on purpose: a header, one number, two buttons. The time reads "Time {time}" (draft; key `lose_time`, Open Question 4). A revive button (after UAT, GDD Open Question 3) would take a third row under World Map; the panel has 268 px of room below it inside the HUD-clear limit.

**Constraint for the art director.** Menus & Screens AC15 needs Retry at 3:1 or better against the card. Royal Blue base `#2B59D9` against Parchment `#E6D6B0` is about 4.1:1; against Parchment Shade `#C4AE84` it is about 2.7:1, which fails. So the card face around the buttons must be no darker than relative luminance 0.48; the weathering belongs to its edges.

### Confirmation box

```
          ,----------------------------------.        x 80-640, centred across; placed by its No button
          |  Leave this match?               |        text block x 120-600, 28 px, left-aligned,
          |  Its progress will be lost.      |        2 to 8 lines of 36 px; the box grows upward
          |  +============================+  |
          |  ||           NO             ||  |        No: x 120-600, 96 tall (primary, default, = Back),
          |  +============================+  |        on the rows of the button that opened the box
          |  [           YES            ]  |        Yes: x 120-600, 96 tall (secondary, Dark Wood),
          `----------------------------------'        20 below No
```

Height = 40 + lines × 36 + 32 + 96 + 20 + 96 + 40: 396 for the Quit, Restart and Unlock texts (2 lines), 432 for Save's newer-version Delete text (3 lines), 468 for its full Delete text (4 lines), 612 at the 8-line limit.

**Placement: No sits where the button that opened the box was** (decided 2026-12-02, user; closes Open Question 21). A repeated tap on the same spot lands on No, never on Yes.

- **Down the frame:** No takes the rows of the button that opened the box (the opener). The text sits above No and Yes sits 20 px below it, so a longer text grows the box upward and neither button moves.
- **Across:** the box is centred (x 80–640). It shifts sideways only when the opener is not inside No's columns, by the least amount that covers as much of the opener as it can, and never closer than 16 px to the frame's edge.
- **Yes is never under the opener:** its top edge is 20 px below the opener's bottom edge.
- **Limits:** the box stays inside the frame with a 16 px margin and, over the Level, inside the HUD-clear limits. If a limit would be passed, the box moves by the least amount needed. A layout that would need to move the box up by more than 20 px (so that Yes would reach the opener's rows) is a defect of the screen that owns the opener, and a test checks it.

| Cause | Opener (hit area) | No | Yes | Box |
|---|---|---|---|---|
| Restart | x 100–620, y 726–822 | x 120–600, y 726–822 | x 120–600, y 842–938 | x 80–640, y 582–978 |
| Quit | x 100–620, y 842–938 | x 120–600, y 842–938 | x 120–600, y 958–1,054 | x 80–640, y 698–1,094 |
| Delete progress, from the newer-version message (3 lines) | x 120–600, about y 720–816 | The opener's rectangle | 20 px below No, about y 836–932 | x 80–640, about y 540–972 |
| Delete progress, from Settings (VS) | Set by `design/ux/settings.md` | On the opener's rows | 20 px below No | That spec must place its button so the limits above hold |
| Unlock (UAT-2) | x 444–684, y 348–444 with the Collection not scrolled | x 184–664, on the opener's rows | 20 px below No | x 144–704 (shifted 64 px right); y 204–600 when not scrolled |

Restart and Quit are 520 wide and No is 480 wide, so a repeated tap in the outer 20 px of either side lands on the panel and does nothing; the same holds for the last 20 px of Unlock. With the 8-line text the Restart box reaches up to y 366 and the Quit box to y 482, both inside the HUD-clear limits. One box, four causes:

| Cause | Text (owner) | Drawn over | Dim |
|---|---|---|---|
| Quit | "Leave this match? Its progress will be lost." (Menus & Screens) | The Level, in place of the Pause panel | Pause dim, unchanged |
| Restart | "Restart this level? Its progress will be lost." (Menus & Screens) | The same | The same |
| Delete progress | "Delete all progress? Stars, conquered regions, gold, diamonds, card upgrades and unlocked races will be lost. Settings are kept." or, in a read-only session, "This save is from a newer version of the game. Delete it and all progress? Settings are kept." (Save & Progress) | The Title (UAT-1, in place of the message box); the Title or map (VS) | Deep Wood 45% |
| Unlock **(UAT-2)** | "Unlock the [race name] for [price] diamonds? This cannot be undone." (Faction Collection & Unlocks) | The Collection | Deep Wood 45% |

No is the upper button and is primary for all four causes (Menus rule 6). Yes is below it in plain Dark Wood. The two never swap places. No answers a repeated tap, and Back.

### Message box

```
          ,----------------------------------.        x 80-640, centred
          |  This save is from a newer       |        text block x 120-600, 28 px, 1 to 6 lines
          |  version of the game. Progress   |
          |  this session will not be saved. |
          |  +============================+  |
          |  ||        CONTINUE          ||  |        x 120-600, 96 tall (primary, = Back)
          |  +============================+  |
          |  [      DELETE PROGRESS       ]  |        newer-version message only (secondary),
          `----------------------------------'        20 below Continue
```

Height = 40 + lines × 36 + 32 + 96 + 40 (280 for two lines); the newer-version box adds 116 for its second button. Continue is always the upper button, so it is in the same place in every message. Several messages show one after another; each is a full close and open, so the player sees that the text changed.

### Transition cover

A single full-display panel (letterbox bars included): Deep Wood `#2E1F18` with a parchment and rune motif, never black or white. No text, no spinner, no progress bar in UAT-1. It has no interactive part. If a load holds the cover for long enough to notice, that is a performance defect for the screen being loaded, not a reason to add a spinner (Open Question 9 sets the threshold to watch).

### Settings frame (Vertical Slice): reserved

Not designed here (`design/ux/settings.md`). This spec reserves three things so nothing has to move later: the Title's corner S; the Pause panel's top-right slot; and the frame's contract from the GDD (a panel at most `panel_max_w` wide inside the HUD-clear limits when opened from Pause, a visible Close that Back stands for, Delete progress hidden when opened from Pause).

### Component Inventory

| Component | Used on | Type | Content | Interactive | Pattern |
|---|---|---|---|---|---|
| Primary button | All | Wood slab, Royal Blue face, Heraldic Gold edge, Info White label 32 px | Start, Resume, Next level, Retry, No, Continue | Yes | Button (Primary) |
| Secondary button | Pause, Win, Lose, Confirmation, Message | Dark Wood slab, Light Wood bevel, Info White label 32 px | Restart, Quit, World Map, Yes, Delete progress | Yes | Button (Secondary) |
| Parchment panel | Pause, Win, Confirmation, Message, Title list | Panel with rolled edges | — | No (a tap on it does nothing, or skips the Win fill) | Modal Panel |
| Dim | Pause, Win, Lose, Confirmation, Message | Full-display tint | Deep Wood 45% / amber 45% / slate 60% | No. A tap on the dim never closes anything | Part of Modal Panel |
| Rune divider | Panels | Ornament | — | No | — |
| Level title | Pause | Text, 28 px | "[Region] [order] · [Name]" | No | Same string form as the HUD title line |
| Pause time lines (UAT-2) | Pause | Text, 28 px, tabular digits | Elapsed time; the level's star time | No | — |
| Header | Win, Lose | Text, 40 px, one line | Writer's strings | No | — |
| Time line | Win, Lose | Text, 36 px / 32 px, tabular digits | F1, F3 | No | — |
| Star (UAT-2) | Win | Icon, 88 px, four looks, one goal mark each | F4 | No | Star Row (shared with the World Map's held stars, 20 px there) |
| Reward line (UAT-2) | Win | Text, 28 px; the gold line carries Currencies' gold icon | F5 | No | Count-Up Line (gold) |
| Lose card and banner | Lose | Art panel | Furled blue banner | No | — |
| Controls list | Title | Two icon-and-text rows | Touch & Mouse Input's strings | No | — |
| Name, tagline, version | Title | Art; text 28 px; text 24 px | — | No | — |
| Settings slot (VS) | Title, Pause | Icon button, 72 px art, 96 px hit | Gear | Reserved | Icon Button (Frame) |
| Confirmation box | — | Panel, text, Yes and No | Four causes | Yes | Confirmation Box |
| Message box | — | Panel, text, Continue (and Delete progress) | Save's texts, load failure | Yes | Message Box |
| Transition cover | — | Full-display panel | — | No | Transition Cover |

Every pattern named in this table is specified in `design/ux/interaction-patterns.md`. The Win and Lose overlays as a whole are its Result Overlay. Taps, Back, the input lock and the Win skip follow its Tap, Back / Esc, Input Lock and Skip Tap.

### The four star looks (UAT-2)

Stars & Rewards owns the looks and the art director owns the drawing. This spec fixes what each look must let the player tell apart, with colour removed:

| Look (F4) | Shape cue | Motion |
|---|---|---|
| **new** | Filled star with its goal mark, plus a ring of short rays that stays after the fill | Fills over `star_fill_time`; the only look that moves |
| **held** | Filled star with its goal mark, no rays | None; drawn filled from the first frame |
| **missed** | Empty star outline with its goal mark in outline | None |
| **unavailable** | The slot keeps its place and shows a small empty rune socket crossed by one bar: no star outline at all | None |

**An unavailable `time` star keeps its slot** (decided 2026-11-29, user; settles Stars & Rewards' "absent or struck"). The three stars are told apart by position (win, time, clean), so removing the middle one and closing the gap would move `clean` to where `time` usually is. A struck star outline risks reading as "missed" at a glance. A socket with no star shape keeps the positions and cannot be mistaken for a star not earned. The same answer should hold for the World Map's 20 px held stars (Open Question 6).

Goal marks (which small shape means win, time or clean) are the art director's; this spec only requires three different marks that survive at 20 px on the map.

### Information Hierarchy

| Screen | 1st | 2nd | 3rd | Found, not shown |
|---|---|---|---|---|
| Title | Start | The game's name and splash | Controls for this device | Tagline, version |
| Pause | Resume | "Paused" and the level title | Restart, Quit | The table and bar under the dim; from UAT-2 the two time lines |
| Win | The header and, from UAT-2, the new stars | This time against the best | Next level; from UAT-2 the gold line | World Map; star time and keeps lost (they explain a missed star) |
| Lose | Retry | The header | This attempt's time | World Map |
| Confirmation | The question | No | Yes | — |
| Message box | The text | Continue | Delete progress (newer version only) | — |

On the Win overlay the eye goes top to bottom in the order the reward is told: what you took, what you earned, how fast, what it paid, what next.

---

## States & Variants

### Presentation states (every overlay)

| State | What the player sees | Input |
|---|---|---|
| **Opening** | Dim and panel fade in with a slight scale, over `overlay_fade` (0.2 s). Buttons are drawn | Locked (Screen Flow rule 4). A press does nothing and shows no press state |
| **Open** | Steady | Full, from the frame the fade ends |
| **Closing** | The pressed button keeps its press state for `press_time` (0.08 s); panel and dim fade out | Locked |

The Title has no Opening of its own: it is drawn behind the cover.

### Win overlay variants

| Variant | Trigger | What changes |
|---|---|---|
| **UAT-1** | No Stars & Rewards provider | Slots R and W are plain parchment. Header, "Clear!", time line, buttons |
| **First clear** | `best = t` | The time line reads "1:35.0 · best 1:35.0". No special label (decided 2026-11-22) |
| **Last level of a region** | F2 false | *World Map* only, in its own slot |
| **Next level locked** | `is_unlocked` false | The same as above |
| **UAT-2, new stars** | 1 to 3 goals *new* | Those stars fill one by one, then the gold line counts (see Transitions) |
| **UAT-2, replay, nothing new** | No goal *new* | All stars drawn in their final looks at once; the gold line ("+10 gold") still counts up |
| **UAT-2, no `time` goal** | `star_time` none and `time` not held | The `time` slot draws *unavailable*; no star time line |
| **UAT-2, missed `clean`** | `clean` draws *missed* | The keeps-lost line shows, n ≥ 1 |
| **UAT-2, no gold** | `total` = 0 | No gold line; nothing counts |
| **UAT-2, empty or absent report** | Should not happen | Drawn as UAT-1; no error shown |
| **Long or missing level name** | — | Header scales down, then truncates; or falls back to "[Region] [order]" |
| **Time of an hour or more** | — | "60:00.0 · best 60:00.0" still fits the time line at 36 px (20 characters) |

### Pause variants

| Variant | Trigger | What changes |
|---|---|---|
| **UAT-1** | — | The time slot is plain parchment |
| **UAT-2** | — | "Time [elapsed]" and, under it, "Star time [t]" |
| **UAT-2, no `time` goal** | The level has no `star_time` | Only the elapsed line |
| **Armed** | Paused before the first rope | The same panel; from UAT-2 "Time 0:00.0". The HUD's Armed hint stays on the strip |
| **A refusal on the strip** | — | The strip keeps its text beneath the dim; the panel does not reach it |
| **After backgrounding** | The app returned | The same panel; the player resumes by choice |

### Other variants

| Variant | Trigger | What changes |
|---|---|---|
| **Title, message waiting** | Save raised a launch message | The message box opens over the Title as soon as the cover clears; Start cannot be reached first |
| **Title, nothing playable** | No level survived campaign load | Start shows the load-failure message box over the Title instead of an empty map |
| **Title, desktop** | A mouse is the device | The controls list reads "Left-drag to tie" / "Right-click or right-drag to cut" |
| **Confirmation, long text** | Delete progress; a long locale | The box grows upward from its No button to at most 8 lines; No and Yes do not move |
| **Message queue** | Several messages | One box at a time, in the order raised |
| **Loading** | A screen is being prepared | The cover stays up. No screen here has a spinner or a partly drawn state |
| **Error** | A level fails to load | The cover returns to the previous screen; a message box shows over it |
| **Not 9:16** | Taller or wider displays | Panels stay centred in the frame; dims and the cover fill the display; the Title splash crops from its centre; Start, the list and the Settings corner stay inside the safe area |
| **Reduced motion** | Accessibility flag | See Transitions |

### Build variants

| Build | What's added here |
|---|---|
| **UAT-1** | Title, Pause, Win (empty slots), Lose, Confirmation (Quit, Restart, Delete from the newer-version message), Message box, Cover |
| **UAT-2** | Win: star row, star time, keeps-lost and gold lines, the fill and the count. Pause: the elapsed time and star time lines. Confirmation: the Unlock cause, over the Collection |
| **Vertical Slice** | Settings buttons on the Title and Pause; the Settings frame; Delete progress also from Settings |

---

## Interaction Map

Inputs covered: touch (primary) and mouse (desktop playtesting). No gamepad and no keyboard navigation. Esc acts as Back; P acts as the Pause button.

| Component | Action | Touch | Mouse | Immediate feedback | Outcome |
|---|---|---|---|---|---|
| Any button | Tap | Press inside, release inside | Left click | Press state (Light Wood bevel, the face 2 px down and scaled to 0.95; the one press look used on every control, decided 2026-12-02, user) on the press frame, held at least `press_time` | The request in the table below, sent on release, on that frame |
| Any button | Press, slide off, release outside | — | — | The press state is undone | Nothing (a cancelled tap) |
| Any button | Long press | Held, released inside | Held click | The press state stays | Same as a tap |
| Any button | During Opening or Closing | Any | Any | None | Nothing (input locked) |
| Two buttons | Pressed on the same frame | Two fingers | — | One press state | Screen Flow's first request wins |
| Dim, panel, text, art | Tap | Any | Any | None | Nothing. No overlay closes on an outside tap |
| Win overlay, anywhere outside its buttons (UAT-2) | Tap while the fill or the count runs | **Press** | Left button down | Stars and the gold line jump to their final state on that frame | Nothing else. The same touch's release is consumed, so a skip can never land on a button |
| Phone Back, Esc | Press | Back | Esc | The matching button shows its press state | Title: ignored. Pause: Resume. Win, Lose: World Map. Confirmation: No. Message box: Continue |
| P | Press | — | P | As Resume | Pause: Resume |
| Right mouse button, scroll wheel | Any | — | Any | None | Ignored on every screen here |
| Hover | — | — | Pointer over a button | None: no control has a hover effect (decided 2026-12-02, user) | Nothing |
| Multi-touch | A second finger | Ignored while the first is down | — | — | Only the first touch counts |

Requests sent (Screen Flow owns every destination):

| Button | On | Request | Target spec |
|---|---|---|---|
| Start | Title | Start | `design/ux/world-map.md` |
| Resume | Pause | Resume | `design/ux/level-hud.md` |
| Restart, Quit | Pause | Restart, Quit | This spec (Confirmation) |
| Next level, Retry | Win, Lose | Next level, Retry | `design/ux/level-hud.md` |
| World Map | Win, Lose | World Map | `design/ux/world-map.md` |
| Yes, No | Confirmation | Yes, No | By cause (Entry & Exit) |
| Continue | Message box | Continue | The screen beneath |
| Delete progress | Message box (newer version) | Delete progress | This spec (Confirmation) |
| Settings (VS) | Title, Pause | Settings | `design/ux/settings.md` (not yet written) |

**Buttons never wait.** On the Win overlay the buttons act from the frame the fade ends, whether or not the fill or the count has finished (Menus rule 4).

**Haptics:** none in UAT-1. Mobile Platform Integration (Vertical Slice) may add a light tick on a button press and one per new star.

---

## Events Fired

| Player action or moment | Event fired | Payload | Persistent state? |
|---|---|---|---|
| Any button press | `button_pressed` | button id, screen or overlay kind | No |
| An overlay finishes opening | `overlay_opened(kind)` | kind: `pause`, `win`, `lose`, `settings` (VS), `confirmation` or `message` (the GDD's names); *proposed by this spec:* for `confirmation`, the cause | No |
| An overlay, the confirmation box or a message box finishes its `overlay_fade` close | `overlay_closed(kind)`, **raised from UAT-1** on the frame the close fade ends, never on the button press (decided 2026-11-29, user; Menus & Screens Interactions) | kind: the same six values; *proposed by this spec:* the button or Back that closed it, and seconds open | No. The World Map starts a waiting conquest sequence on it (its rule 6) and the Collection starts its unlock reveal on it (its rule 8, UAT-2), so this is a contract between screens, not only an Audio hook |
| Start | Screen Flow's request | — | No |
| Yes on Quit or Restart | Screen Flow's request | cause | **Destructive, not a write:** the match is discarded; nothing is recorded |
| Yes on Delete progress | Screen Flow's request | cause | **Yes:** Screen Flow calls Save's `delete_progress()` |
| Yes on Unlock (UAT-2) | Screen Flow's request | cause | **Yes:** the Collection calls `unlock`, which spends diamonds |
| Next level, Retry | Screen Flow's request | — | No (`start(level_id)` records nothing) |
| Skip tap on the Win overlay (UAT-2) | *proposed:* `win_fill_skipped` | seconds since fade end | No |
| A new star starts filling (UAT-2) | *proposed:* `win_star_filled` | goal | No (for Audio: one sound per new star, Stars & Rewards) |
| Tap on dim, panel or art; Back on the Title | none, on purpose | — | No |

This spec and these screens write nothing (Menus rule 12). The two **Yes** rows are writes made by other systems after the player's confirmation; they are flagged for the architecture team. The two *proposed* events and the `overlay_closed` payload are additions for Audio and for two playtest questions: do testers tap Retry within 3 s (AC14), and do they skip the star fill (Open Question 12).

---

## Transitions & Animations

| Moment | Animation | Duration (data) |
|---|---|---|
| Screen change | The cover fades in, the new screen is drawn beneath, the cover fades out. Input locked throughout | `cover_fade` 0.15 s each way (Screen Flow) |
| Overlay opens | Dim and panel fade in together; the panel scales 0.96 → 1.0. No bounce, no overshoot | `overlay_fade` 0.2 s |
| Overlay closes | The reverse | `overlay_fade` |
| Pause ↔ Confirmation; Message box ↔ Confirmation | The dim holds steady at its value; only the panels fade out and in. The table never brightens between them | `overlay_fade` each |
| Button press | Light Wood bevel, the face 2 px down and scaled to 0.95 | `press_time` 0.08 s minimum |
| **Star fill (UAT-2)** | See below | `star_fill_time` 0.25 s per new star |
| **Gold count (UAT-2)** | See below | `gold_count_time` 0.6 s |
| Title | The splash is still. No pulsing Start, no timers | — |
| Pause | Nothing moves after the fade; the elapsed time is frozen | — |
| Lose | Nothing moves after the fade | — |

**The Win sequence (UAT-2).** Let T0 be the frame the overlay fade ends, n the number of *new* stars (0 to 3).

1. From the first frame of the fade, *held*, *missed* and *unavailable* stars are drawn in their final looks. *New* stars are drawn as empty sockets. The star time and keeps-lost lines are drawn. The gold line is drawn reading "+0 gold".
2. **The first new star starts filling at T0**, not when the overlay opens (decided 2026-11-29, user; Menus & Screens rule 4). New stars fill in row order, one after another: the k-th new star fills from T0 + (k − 1) × `star_fill_time` to T0 + k × `star_fill_time`. The whole reveal plays at full opacity while input is live, so the skip tap always works (Screen Flow rule 4 locks input until T0).
3. The gold count starts when the last new star is full, at T0 + n × `star_fill_time` (at T0 when n = 0), and reaches the final value `gold_count_time` later. The number rises in whole gold, easing out, and ends exactly on `total`.
4. **While it counts, the gold line shows the total only** ("+37 gold", key `win_gold`). When the count ends, a line with both parts above 0 changes to the split form ("+110 gold (100 stars + 10 win)", key `win_gold_split`) (decided 2026-11-29, user). A running total next to a finished sum would show a line that does not add up. The row's height is reserved, so nothing below it moves.
5. A skip tap, at any point after T0, draws the final state on that frame: all new stars full with their rays, the gold line in its final form.
6. The longest sequence is 3 × 0.25 + 0.6 = 1.35 s after T0. The buttons act from T0 throughout.

The star fill uses Accent Gold, the game's "a gain just happened" colour (art bible §4); once full, a star settles to a colour that does not move.

**Reduced motion** (Accessibility, Alpha; a data flag from day one): overlays fade with no scale; the Win overlay draws its final state from the first frame (no fill, no count, the split shown at once); the button press keeps its bevel change but not its 2 px dip or its 0.95 scale. The cover fade stays: it is a brightness change of 0.15 s, not motion. Nothing on these screens flashes: the star fill is a small-area fill that happens at most three times, and no element blinks or loops.

---

## Data Requirements

| Data | Source system | Read / Write | Notes |
|---|---|---|---|
| Which screen or overlay, its payload, the lock and pause state | Screen Flow | Read | Confirmation cause; message text; "where from" |
| Result record `{outcome, level_id, stars, time}` | Level State, carried by Screen Flow | Read | `time` for F1 and the Lose card. The record's `stars` number is not drawn |
| `best_time(level_id)` | Save & Progress | Read (getter) | Already merged; never none after a win. If it is none all the same, `best` reads this attempt's time and the line shows "t · best t" (Menus & Screens edge case) |
| `is_unlocked(next(level))` | World Map & Regions | Read (getter) | F2 |
| `win_report()` (UAT-2) | Stars & Rewards | Read (getter), **once, when the overlay opens**; the overlay draws from its copy | Per-goal *new* and *held*; `star_time`; `keeps_lost`; star gold, win gold, total |
| The match's elapsed time (UAT-2) | Level State | Read, once, when Pause opens | For the Pause time slot, through the read-only getter `elapsed_time()` (Level State rule 5, F3). The clock does not run while paused; it reads 0.0 before the first tie |
| The level's `star_time` (UAT-2) | Campaign Level Data (`stars.time`) | Read | For the Pause time slot; none on a level with no `time` goal |
| Level name, region name, order, `next`, `region` | Campaign Level Data | Read | Header, Pause title, F2 |
| Message texts; both Delete texts | Save & Progress (keys), strings file | Read | |
| Unlock text, race name, price (UAT-2) | Faction Collection & Unlocks, via the Collection's request | Read | |
| Controls list text and device variant | Touch & Mouse Input | Read | |
| Number format (UAT-2) | Currencies & Economy (a convention, no call) | Read | Full amount, thousands separator |
| Gold icon (UAT-2) | Currencies & Economy / Collection & Upgrade Screens | Read | The same icon as the wallet counter |
| `hud_top_px`, `hud_bottom_px` | Level HUD data | Read | The HUD-clear rule, checked against baseline values |
| Sizes, dims, `press_time`, `star_fill_time`, `gold_count_time`, `min_font_px`, `panel_max_w` | `menus.tres` | Read | Menus rule 13 |
| `overlay_fade`, `cover_fade` | Screen Flow data | Read | Not restated in `menus.tres` |
| Version string | Build | Read | |
| All other text | Strings data file | Read | No text from code |

Nothing here is real-time: every overlay reads its data once, when it opens. These screens own no game state. Their only state is presentation (which state of Opening, Open, Closing; how far the Win sequence has run), gone when the overlay closes. The gold shown is already in the wallet before the overlay opens; the count-up is display only and must never be wired to the grant. **One architecture flag:** from UAT-2 the Pause panel's elapsed time is a direct read of Level State by these screens (`elapsed_time()`, Menus & Screens rule 12), not a payload carried by Screen Flow.

---

## Input Method Completeness Checklist

Keyboard navigation and gamepad are not supported (Platform Target), so their blocks are dropped. Esc and P are still defined, in the Interaction Map.

**Mouse** (desktop playtesting)
- [x] Hover states: none, by design; hover never carries information (Interaction Map; decided 2026-12-02, user)
- [x] Hit targets: every button at least 96 px on its short side, the touch minimum (Touch I1)
- [x] Right-click: ignored (Interaction Map)
- [x] Scroll wheel: ignored; nothing here scrolls (the Confirmation grows instead)

**Touch**
- [x] All touch targets at least 96 logical px on the short side (Touch I1): the narrowest button is Start (400 × 120); Yes and No are 480 × 96; the reserved Settings slot is 96 × 96
- [x] Swipe gestures don't conflict with system swipes: no swipes are used; the system Back swipe is Back
- [x] Every action works one-handed in portrait: every button sits between y 600 and y 1,100, except No and Yes of the Unlock confirmation, which sit on and just below the Unlock button the thumb has just tapped. The reserved Settings corner on the Title (y 16–112) is the one stretch target, as on the World Map
- [x] Long-press: none; a held press released inside is a tap (Interaction Map)
- [x] Modal behaviour: an overlay blocks everything beneath it; an outside tap does nothing (Interaction Map)
- [x] Back: defined for every screen and overlay, and each has a visible button that does the same thing (Menus AC16)

---

## Accessibility

The committed tier is **Basic, with extras** (`design/accessibility-requirements.md`, decided by the user, 2026-12-02). This spec meets that document's requirements as follows (V1–V5, V7–V9, M1, M2, M5, M6, C2, P1); where the two differ, that document wins.

- **Text contrast** (computed from the art bible's hex values): Ink Brown `#3B2A20` on Parchment `#E6D6B0` about **9.5:1**; on Parchment Shade `#C4AE84` about **6.3:1**; Info White `#F7F3E8` on a Royal Blue button `#2B59D9` about **5.4:1**; on a Dark Wood button `#4A3226` about **10.7:1**. All pass 4.5:1. Text never sits straight on the splash or on a dim: the tagline, controls list and version each have a plate.
- **Type size: two values, two jobs** (game-wide rule, decided 2026-11-29, user). **24 logical px** (about 12 dp on a 360 dp-wide phone) is the smallest size any text is laid out at; every string must fit at 24 or larger in the UAT-1 language. `min_font_px` (**18**, the registry's value) is only the floor a string that overflows may scale down to before it truncates with an ellipsis ("…"), and a string that reaches it is a defect to fix in the text or the layout, not a normal state. Sizes used: 48 (Paused), 40 (headers), 36 (Win time line), 32 (button labels, "Clear!", the Lose time), 28 (body, reward lines, Pause time lines, list, tagline, Pause title), 24 (version). All provisional until art bible §7.
- **Never colour alone.**
  - Primary and secondary buttons differ by the gold edge and a raised double border, not only by blue against wood.
  - On the Confirmation, the safe answer is also told by position (No is always the upper button, where the button that opened the box was) and by its heavier border.
  - The four star looks differ by shape (rays, fill, outline, socket), and the three goals by position and mark (Layout, the four star looks).
  - Win and Lose differ by header, layout and art, not only by amber against slate.
  - The gold line carries the currency's icon; its shape tells the currency (Currencies & Economy).
  - The Pause time lines carry no colour meaning at all.
- **Motion:** reduced-motion fallbacks are under Transitions. Nothing flashes, loops or blinks. No screen has a timer the player must beat: the Win sequence never holds the buttons.
- **Screen reader** (wiring belongs to Accessibility, Alpha; Godot's AccessKit support, 4.5+): each overlay announces its header or text on opening. Each button exposes its label. Each star exposes "[goal]: new / held / missed / not on this level". The time line reads as "Time 1 minute 30.5 seconds, best 1 minute 12 seconds". Focus stays inside the open overlay.
- **Touch:** every target is at least 96 px (about 9 mm) on its short side and 16 px from its neighbour. Destructive choices are never the default and never primary. On every confirmation, No sits on the rows of the button that opened it and Yes starts 20 px below that button's bottom edge (Confirmation box, Placement; decided 2026-12-02, user). A repeated tap on Restart, Quit, Delete progress or Unlock therefore answers No, or lands on the panel and does nothing; it can never reach Yes. The input lock across the fades (2 × `overlay_fade`, 0.4 s, when one panel replaces another) is a second guard, not the only one. This is requirement M6.
- **Reading the paused state:** the strength bar and its labels stay on screen under the Pause dim (HUD-clear rule). The label texts draw in Info White while Pause is open (about 5.8:1 under the 45% dim, computed; 24 px text needs 4.5:1), checked for contrast in the acceptance criteria.
- **Cognitive:** one question per box; every destructive text says what is lost; the same buttons are in the same order on every box of its kind (the safe or forward button above, the other below).

---

## Localization Considerations

All text comes from the strings data file, with **30% room** (the project rule). Elements where 40% expansion could break the layout are marked **HIGH PRIORITY**. Overflow rule for one-line elements: scale down to `min_font_px` (18), then truncate with an ellipsis; a string that scales below 24 is reported (Accessibility, type size).

| Element | Limit | Rule | Priority |
|---|---|---|---|
| Win header "[name] taken!" | 520 px, 1 line, 40 px type (about 24 characters) | One whole-sentence string with a `{level}` placeholder. Never two lines. Falls back to "[Region] [order]" | **HIGH**: a long level name plus a long verb form |
| Pause level title | 520 px, 1 line, 28 px | "{region} {order} · {level}" as one string | **HIGH** |
| Pause time lines (UAT-2) | 520 px, 1 line each, 28 px | "Time {time}" and "Star time {time}", each one string with one placeholder | Medium |
| Time line "{time} · best {best}" | 520 px, 1 line, 36 px | One string with two placeholders, so "best" can move. Digits are F3's and are not localized | Medium |
| Gold line (UAT-2) | 520 px, 1 line, 28 px | Two keys (`win_gold`, `win_gold_split`), whole sentences with `{total}`, `{star}`, `{win}`. Six-digit amounts with the split fit at 20 px and above | **HIGH**: the longest line on the overlay |
| Star time, keeps-lost lines (UAT-2) | 520 px, 1 line, 28 px | Keys `win_star_time`, `win_keeps_lost`, each with one placeholder | Medium |
| Lose time | 520 px, 1 line, 32 px | "Time {time}", key `lose_time` (draft) | Low |
| Button labels | Full-width buttons: 472 px of label room at 32 px. Box buttons (Yes, No, Continue, Delete progress): 432 px | One line. All have room for over 40% | Low |
| "Delete progress" button | 472 px at 32 px | One line | Medium |
| Confirmation text | 480 px wide, 2 to 8 lines at 28 px | Wraps; the box grows. Save's Delete text is 4 lines in English and about 6 at +40% | **HIGH**: the longest text here. More than 8 lines is a string-freeze failure |
| Unlock text (UAT-2) | The same | One sentence with `{race}` and `{price}`; never pieced together | Medium |
| Message box text | 480 px wide, 1 to 6 lines | Wraps | Medium |
| Controls list rows | 440 px of text per row at 28 px; each row may wrap to 2 lines | The list panel grows upward, away from Start, to y 720 at most | **HIGH** |
| Tagline | 520 px, 1 line, 28 px | Scales, then truncates | Medium |
| "Paused", "Clear!", Lose header | 360 / 520 / 520 px | One line | Low |
| The game's name | — | Art; a localized logo is an asset swap | Low |

**Numbers.** Gold amounts use Currencies & Economy's counter format: the full amount with a thousands separator, never abbreviated ("+1,320 gold (1,200 stars + 120 win)", not "1.3K"). In the UAT builds the separator is a comma; after UAT, Localization supplies the locale's separator. Times use F3 everywhere and are not locale-formatted. No dates appear. Right-to-left would mirror the Settings corners; No and Yes are stacked and do not mirror. That belongs to Localization after UAT.

---

## Acceptance Criteria

Evidence: **[UI]** items need a retained screenshot in `production/qa/evidence/`, on the minimum phone in portrait. Untagged items are checked by a tester or by a test on the screen view models. These add to Menus & Screens AC1–AC19; they do not replace them.

**UAT-1**

- [ ] **Performance:** a result overlay's first frame is drawn within one frame (16 ms) of Screen Flow's request, and its buttons accept input `overlay_fade` (0.2 s) after that, to within one frame. No screen change shows a black, white or partly drawn frame.
- [ ] **Navigation:** from a fresh launch, Start opens the World Map after one cover fade. In a level, the Pause button opens Pause; Resume, Back and Esc each return to the running match. On Win and Lose, Back does what *World Map* does.
- [ ] **Title [UI]:** the touch build shows the name, the tagline, the two touch control rows, Start (400 × 120, x 160–560, y 980–1,100) and the version; no Settings button; nothing under Start but the version. The desktop build shows the computer control rows.
- [ ] **HUD-clear rule:** for Pause, Win, Lose and the Quit confirmation, on gv-01 and on gv-05, the panel's rectangle has top ≥ 116 and bottom ≤ 1,204 (view-model test against `hud_top_px` 100 and `hud_bottom_px` 60). The strength bar row's rectangle is equal on the frame before Pause opens and on any frame while it is open.
- [ ] **Pause [UI]:** over a mid-match gv-03, the whole top band (title line, strength bar, both labels) and the bottom strip are visible outside the panel, the Pause button is not drawn, and the "You N" and "Rival N" labels, drawn in Info White while Pause is open, measure at least 4.5:1 against their tag under the dim, as does the title against its tag. The panel (y 310–970) shows "Paused", "Green Vale 3 · Crossroads", an empty time slot, then Resume (primary, y 610–706), Restart and Quit, in that order. No strength numbers are drawn on the panel.
- [ ] **Win, UAT-1 [UI]:** on gv-02 the panel is at y 258–1,022 with the header, "Clear!", the time line, an empty star slot and an empty reward slot, *Next level* at y 770–866 and *World Map* at y 886–982. On gv-03 and on gv-05 (each the last level of its region) *World Map* is alone, still at y 886–982 and still in the secondary style.
- [ ] **Lose [UI]:** the card shows the banner, the header, "Time [t]" and Retry above World Map; no best time, no star, no gold-coloured element other than Retry's edge. Retry measures at least 3:1 against the card face around it (Menus AC15).
- [ ] **Confirmation [UI]:** the Quit box shows its text, then No in the primary style at y 842–938 (where Quit was) and Yes in Dark Wood at y 958–1,054. The Restart box has No at y 726–822 and Yes at y 842–938. Back answers No. With Save's four-line Delete text (a test fixture in UAT-1) the box grows upward, No and Yes stay where they are, and the whole box is on screen.
- [ ] **Repeat tap answers No:** for Restart, Quit and the message box's Delete progress (and Unlock in UAT-2), a second tap at the point of the first, made while the panels fade, does nothing and shows no press state; the first tap accepted at that point after the fade answers No, or lands on the panel and does nothing. In no case does it answer Yes. View-model test: for every cause, Yes's hit area does not intersect the opener's hit area, and No's hit area covers the opener's rows.
- [ ] **Error and message state [UI]:** with Save set to raise the newer-version message, the box opens over the Title before Start can be tapped, with Continue above Delete progress. Delete progress opens the confirmation with the newer-version text; No returns to the message box. With two messages raised, the second box opens only after the first is closed.
- [ ] **Input lock:** a tap on *Next level* 0.1 s after the Win overlay starts opening does nothing and shows no press state; a tap on the first frame after the fade sends the request on that frame. A tap on the dim or the panel closes nothing on any overlay.
- [ ] **Touch size:** every button measures at least 96 logical px on its short side, with at least 16 px between any two hit areas. A press that slides off a button and releases outside sends nothing.
- [ ] **Text size:** in the UAT-1 language, no string on these screens is drawn below 24 px. A test string 40% longer than the Win header scales down, never wraps to two lines, never draws below 18 px, and truncates with an ellipsis.
- [ ] **Accessibility [UI]:** in greyscale screenshots, the primary button can be told from the secondary on every screen, and Win can be told from Lose. No text sits directly on the splash or the dim.
- [ ] **Aspect [UI]:** on a 19.5:9 phone the dims and the cover fill the display, the panels are centred in the frame, the Title splash is cropped and not stretched, and Start, the controls list and the Settings corner are inside the safe area.

**UAT-2**

- [ ] **Pause time lines [UI]:** paused 65.3 s into a level whose `star_time` is 80.0, the panel reads "Time 1:05.3" with "Star time 1:20.0" under it, and Resume, Restart and Quit are where the UAT-1 screenshot has them. The elapsed line does not change while paused. On a level with no `star_time` only the elapsed line shows. Paused while Armed, it reads "Time 0:00.0". The HUD shows no clock in any of these.
- [ ] **Stars in place [UI]:** with `win` held, `time` held and `clean` missed, the row shows three stars at centres x 248, 360 and 472, and every button is where the UAT-1 screenshot has it (compare the two screenshots).
- [ ] **Four looks [UI]:** one screenshot each, after the fill, of a report with a *new*, a *held* and a *missed* star, and of a level with no `star_time`. In greyscale, the four looks can be told apart, and the unavailable slot shows a crossed socket with no star outline and leaves `clean` in the third position.
- [ ] **Fill start (`star_fill_time`):** with two new stars and a gold line, and no input: at the frame the fade ends (T0) both new stars are empty; the first is full at T0 + 0.25 s and the second at T0 + 0.50 s; held stars are full from the overlay's first frame. With `star_fill_time` set to 0.5 in the data file, the second is full at T0 + 1.0 s with no code change. (All to within one frame.)
- [ ] **Gold count (`gold_count_time`):** in the same case the gold line reads "+0 gold" until T0 + 0.50 s, shows only whole numbers in the total-only form while it rises, and reads its final split form at T0 + 1.10 s. With no new star, the count starts at T0 and ends at T0 + 0.6 s.
- [ ] **Skip:** a press outside the buttons at T0 + 0.1 s draws every new star full and the gold line in its final form on that frame; releasing that touch over *Next level* does not send a request.
- [ ] **Buttons never wait:** *World Map* tapped at T0, with the fill running, sends its request on that frame.
- [ ] **Gold format [UI]:** star gold 1,200 and win gold 120 read "+1,320 gold (1,200 stars + 120 win)" on one line at 24 px or larger. Star gold 0 and win gold 10 read "+10 gold". A total of 0 draws no gold line and nothing counts.
- [ ] **Reward lines:** with `star_time` 120.0 the star time line sits directly under the time line and reads "Star time 2:00.0". With `clean` missed and `keeps_lost` 2, "Keeps lost: 2" sits under it. With no `star_time`, the keeps-lost line moves up to sit directly under the time line.
- [ ] **Reduced motion:** with the flag on, the Win overlay's first frame already shows every star in its final look and the gold line in its final form, and the panel fades with no scale.
- [ ] **Unlock confirmation [UI]:** over the Collection, the box reads "Unlock the [race name] for [price] diamonds? This cannot be undone." with No as primary on the rows of the Unlock button and Yes 20 px below it; Back answers No, a second tap on the spot where Unlock was tapped answers No, and no diamonds are spent.

---

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | No player journey map: author one to confirm the arrival moods | ux-designer, user | Before `/ux-review` |
| 2 | Closed (2026-12-02, user): the tier is Basic, with extras; `design/accessibility-requirements.md` | — | — |
| 3 | Art bible §7 (type, iconography) isn't written: every type size, the star looks, the goal marks and the button styles are provisional | art-director | Before the UAT-1 build |
| 4 | Closed (2026-11-29, user): the Menus & Screens GDD now owns the keys `lose_time` ("Time {time}", rule 5) and `pause_time`, `pause_star_time` (rule 3). The writer's pass over the wording is its Open Question 1 | — | — |
| 5 | Closed (2026-12-02, user, after `/ux-review`): reconciled with `design/ux/level-hud.md`. The stacked rows, the Pause corner and the strip all lie outside the panel limits; the Pause button is hidden while Pause is open and under Win and Lose; the bar labels draw in Info White while Pause is open; the notch and letterbox case is stated in the HUD-clear rule | — | — |
| 6 | Closed (2026-12-02): `design/ux/world-map.md` (Build variants, UAT-2) now draws each 20 px slot in this spec's looks, with the crossed socket for a level with no `time` goal | — | — |
| 7 | Closed (2026-12-02): the lone *World Map* keeps its secondary style, as the Result Overlay pattern has it; Menus & Screens rule 4 states it | — | — |
| 8 | Closed (2026-11-29, user): Menus & Screens AC15 now reads "higher than any other button's", with Retry the only saturated element and text excluded | — | — |
| 9 | How long may the cover stay up before it needs a sign of life (a slow level load on the minimum phone)? None is designed; measure first | ui-programmer, ux-designer | First phone build |
| 10 | In UAT-1 the Win panel has 220 px of empty parchment (the two slots) and the Pause panel 72 px. Whether art fills them with an ornament that UAT-2 replaces, without drawing a star, a reward line or a time | art-director | `/asset-spec` |
| 11 | Closed (2026-12-02): the six patterns are in `design/ux/interaction-patterns.md` (Modal Panel, Confirmation Box, Message Box, Star Row, Count-Up Line, Transition Cover) and the Component Inventory cites them by name | — | — |
| 12 | The proposed events (`win_fill_skipped`, `win_star_filled`) and the `overlay_closed` payload need the Menus & Screens GDD's and Audio's agreement | game-designer, audio-director | Before the UAT-2 Win story |
| 13 | Linked spec not yet written: `design/ux/settings.md` (`design/ux/level-hud.md` and `design/ux/collection.md` are on disk) | ux-designer | Pre-Production |
| 14 | Closed (2026-11-29, user): Level State's read-only `elapsed_time()` (its rule 5, F3, AC29) supplies the Pause panel's elapsed time; Menus & Screens rule 12 and AC21 name it | — | — |
| 15 | Closed (2026-11-29, user): the Pause panel does not repeat the strength numbers (Menus & Screens Open Question 4) | — | — |
| 16 | Closed (2026-11-29, user): no "Continue at" line on the Title (Menus & Screens Open Question 5) | — | — |
| 17 | Closed (2026-11-29, user): the star fill starts when the overlay fade ends; the gold line counts the total, then shows the split | — | — |
| 18 | Closed (2026-11-29, user): 24 px laid-out minimum, `min_font_px` 18 as the overflow floor only (game-wide) | — | — |
| 19 | Closed (2026-11-29, user): the unavailable `time` star keeps its slot as an empty crossed socket | — | — |
| 20 | Closed (2026-11-29, user): from UAT-2 the Pause panel shows the elapsed time and the level's star time (Stars & Rewards Open Question 1) | — | — |
| 21 | Closed (2026-12-02, user): the confirmation box is placed so that No sits where the button that opened it was, with Yes 20 px below; a repeated tap answers No (Confirmation box, Placement) | — | — |
| 22 | Does the Pause ↔ Confirmation swap raise `overlay_closed(pause)` and `overlay_opened(confirmation)`, or nothing until the last panel closes? Audio would play a close and an open sound on every Quit tap | game-designer, audio-director | With Open Question 12 |
| 23 | The gold line's six-digit split form fits only at about 20 px, below the 24 px laid-out minimum. State the largest amount that fits at 24 px and what the line does above it (for example, drop to the total-only form) | ux-designer, user | Before the UAT-2 Win story |

### GDD follow-ups this spec depends on

All applied on 2026-11-29 (user-approved changesets):

| # | Where | What |
|---|---|---|
| 1 | `menus-screens.md` AC15 | "Higher than any other button's"; text excluded |
| 2 | `menus-screens.md` rule 5, UI Requirements | The Lose card's time: "Time {time}", key `lose_time` |
| 3 | `menus-screens.md` rule 7 | Save's message texts quoted with their full stops |
| 4 | `menus-screens.md` Timings table (`min_font_px`) and its edge case | The two-value rule: 24 px laid out, 18 px the overflow floor |
| 5 | `menus-screens.md` rules 3 and 12, UI Requirements, AC21, Open Questions 4 and 5 | The UAT-2 Pause time lines and their data read; the two questions closed |
| 6 | `stars-rewards.md` Visual/Audio; Open Question 1 | The crossed socket; the time goal is read in Pause |
| 7 | `level-state-match-flow.md` rule 5, F3, Interactions, Dependencies, UI Requirements, AC29 | The read-only `elapsed_time()` |
