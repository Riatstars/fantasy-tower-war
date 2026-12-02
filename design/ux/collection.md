# UX Spec: Collection

> **Status**: Approved (`/ux-review` 2026-12-02, second pass; advisory items open in the review report). Ready for `/team-ui`
> **Author**: user + ux-designer
> **Last Updated**: 2026-11-29 (first draft from the Collection & Upgrade Screens GDD as revised 2026-11-29; six layout and feedback decisions and the reveal's message-box rule decided by the user the same day)
> **Journey Phase(s)**: unknown (no `design/player-journey.md`); between levels, from UAT-2
> **Platform Target**: Mobile (iOS, Android), touch primary, portrait 720 × 1,280 logical; PC mouse for desktop playtesting only; no gamepad; no hover-only interactions
> **Template**: UX Spec
> **Implements**: `design/gdd/collection-upgrade-screens.md` (rules 1–18, F1–F5, UI Requirements); also the UI Requirements of `faction-collection-unlocks.md`, `unit-cards-upgrades.md`, `currencies-economy.md`, `factions.md` and `unit-roster-stats.md`; `screen-flow-scene-manager.md` (rules 1, 4, 6); `menus-screens.md` (rules 6, 9, 10, 11); `touch-mouse-input.md` (I1)

---

## Purpose & Player Need

The Collection is where the player **spends what the map paid them and sees their army grow**. They arrive wanting one of three things, in this order of frequency:

1. **Upgrade a unit card with gold.** One tap, no question, and the card changes on that frame. This is the habit.
2. **Unlock a race with diamonds.** One deliberate purchase, asked once, answered with full-screen splash art. This is the event.
3. **Choose which owned race leads.** One free tap, undone by the same tap on another race.

It is also the only place both balances are shown (no wallet counters on the map), and the place a locked race is advertised: its trait, its three units and what their cards would do can all be read before a diamond is spent.

Without this screen Pillar 3's rewards would be numbers with nowhere to go. If it is slow, confusing or punishing, gold stops feeling like a reward and the "one more region" pull loses its second half.

---

## Player Context on Arrival

The player always arrives **from the World Map, by choice**, never mid-match and never sent by the game.

| Arrives when | Mood to design for | What the screen must do first |
|---|---|---|
| After a win, with new gold | Pleased, wants to spend | Open on the race they lead, its three cards and their prices in view, the gold counter top-right |
| After conquering a region, having seen the mark on the Collection button | Curious, expecting something new | Show the affordable race plainly: its card in the row with padlock and price. The player selects it; the Unlock button is then primary and enabled |
| After a loss | Stung, looking for an edge | Show what an upgrade gives ("A veteran every 12th") and exactly how much gold is missing; never an error, never red |
| First visit (UAT-2 start) | Exploring | Read without help: one race selected, one locked race visible, every price shown |

Sessions are short and one-handed. Every action is one or two taps from arrival; the lower two-thirds of the screen (the unit cards) is the thumb zone and holds the most frequent action.

---

## Navigation Position

Title → World Map → **Collection**. A top-level screen (Screen Flow rule 1), reachable only from the map's Collection button while the map is Idle, and returning only to the map. It cannot be reached from a Level or from any overlay. One overlay opens over it: the confirmation box (Unlock). A message box can also appear over it (a failed write).

---

## Entry & Exit Points

| Entry source | Trigger | Player carries this context |
|---|---|---|
| World Map (Idle) | Tap the Collection button | Nothing is passed. The screen selects `active_race()`; every race that answers `ok` is added to the seen list on opening, so the map's mark is off on return |
| Confirmation box (Unlock) | No, Back | Back to Browsing, nothing changed |
| Confirmation box (Unlock) | Yes | `unlock(race)` was called once; on ok the reveal follows the box's close fade (and any message box, see States); on a refusal Browsing, the panel redrawn |
| Message box | Continue, Back | Back to Browsing, or to a reveal that was waiting for it; the screen underneath is unchanged |

| Exit destination | Trigger | Notes |
|---|---|---|
| World Map | The Back control, the phone's Back, Esc, in Browsing | Nothing to save: selection is forgotten; purchases and the led race were saved when made |
| Confirmation box (Unlock) | Tap an enabled Unlock | An overlay; the Collection stays drawn beneath |
| Reveal (in-screen state) | `race_unlocked` while this screen is current | Not an exit: Back here ends the reveal and stays on the Collection |
| Message box | Save raises "could not be saved" | An overlay; waits behind an open confirmation. A message that is open or waiting to show on the frame a reveal would start shows first, and the reveal starts when the last one closes. Nothing writes during a playing reveal, so no message is raised while one plays |

There is no one-way exit. The only irreversible actions on the screen are the two purchases (an unlock, an upgrade): nothing is refunded (Currencies & Economy rule 10).

---

## Layout Specification

Sizes are in logical px on the 720 × 1,280 frame (about 0.09 mm per px on a phone). The region sizes are the GDD's F4 baselines (`top_bar_h` 96, `race_row_h` 216, `race_panel_h` 200, `unit_card_h` 212, `gap` 12, `margin` 24, `race_card_w` 200); this spec confirms each region holds its content at those values (GDD rule 3 asked for that proof), so **no F4 baseline changes**. The unit card has 4 px of spare height: any added element needs `unit_card_h` raised first. Type sizes and every style are provisional until art bible §7 exists; the rules they must meet are in `design/accessibility-requirements.md` (committed 2026-12-02). Every size is data (`collection.tres`, GDD rule 18).

### ASCII Wireframe: Browsing (the human selected and Active; the beast Locked)

```
 0                                                720
 +--------------------------------------------------+ 0
 | [ < ]  Collection          (o) 100      <> 30    |   B: top bar 0-96. Back hit 24-120 x 0-96
 +--------------------------------------------------+ 96
 | +=============+  +-------------+                  |   R: race row 108-324
 | ||[banner]   ||  |             |                  |      cards 200 x 192 at y 120-312
 | ||  (crest)  ||  |   (crest)   |                  |      x 24-224, 236-436, 448-648
 | ||   Human   ||  |    Beast    |                  |      double edge = selected
 | ||           ||  |   [#] <> 50 |                  |      [banner] = leading marker
 | +======v======+  +-------------+                  |      [#] = padlock, <> = gem, v = pointer
 +--------------------------------------------------+ 324
 | ,----------------------------------------------. |   P: race panel 336-536
 | | Human                        ,-------------. | |      name 28 px
 | | [trait name]                 | [banner]    | | |      action slot 240 x 96 (x 444-684)
 | | [trait description, up to    |  Leading    | | |      here: marker + "Leading", no button
 | |  two lines]                  `-------------' | |
 | |                               [status line]  | |      status line: full width, 1 line
 | `----------------------------------------------' | 536
 | ,----------------------------------------------. |   U1: unit card 548-760 (soldier)
 | | ,------.  Swordsman           +============+ | |      figure 132 x 188
 | | |      |  Soldier             ||  Upgrade  || | |      Upgrade 200 x 96 (x 484-684), primary
 | | | fig  |  >> [=====----] # -- -- +(o) 100==+ | |      >> + bar = speed; # = strength icons
 | | |      |  @ @ o o o                          | |      @ = filled pip, o = empty pip
 | | |      |  [v] A veteran every 12th           | |      [v] = veteran mark
 | | `------'      Next level: every 9th          | |
 | `----------------------------------------------' | 760
 | ,----------------------------------------------. |   U2: unit card 772-984 (rider)
 | | ,------.  Lancer              [  Upgrade   ] | |      greyed: flat slab, no gold edge
 | | | fig  |  Rider               [  (o) 125   ] | |
 | | |      |  >> [========-] # -- --   25 more   | |      "N more" under the button
 | | |      |  @ @ o o o                          | |
 | | |      |  [v] A veteran every 10th           | |
 | | `------'      Next level: every 8th          | |
 | `----------------------------------------------' | 984
 | ,----------------------------------------------. |   U3: unit card 996-1,208 (summon)
 | | ,------.  Giant                  ,-------.   | |      Maxed: a "Max" plaque, not a button
 | | | fig  |  Summon                 |  Max  |   | |
 | | |      |  >> [=====----] ## --   `-------'   | |
 | | |      |  @ @ @ @ @                          | |
 | | `------'  [v] A veteran every 3rd            | |      no second line when Maxed
 | `----------------------------------------------' | 1208
 |                                                  |   72 px spare at a full 1,280 safe height
 +--------------------------------------------------+ 1280
```

Unit names in the wireframes are placeholders (unit names are keyed by kind id; the writer owns them). Prices follow the GDD's baseline data.

### ASCII Wireframe: race panel and unit-card slot variants

```
 Locked, can_unlock ok (beast, 50 diamonds held)      Locked, short (30 held)
 ,----------------------------------------------.     ,----------------------------------------------.
 | Beast                        +=============+ |     | Beast                        [   Unlock    ] |
 | Early riders                 ||  Unlock   || |     | Early riders                 [    <> 50    ] |
 | Keeps reach level 2 at 12    ||   <> 50   || |     | Keeps reach level 2 at 12    (flat, greyed)  |
 | troops and level 3 at 40     +=============+ |     | troops and level 3 at 40                     |
 |                                              |     |                                     20 more  |
 `----------------------------------------------'     `----------------------------------------------'

 Owned, not leading                                    Locked, no_price
 ,----------------------------------------------.     ,----------------------------------------------.
 | Beast                        +=============+ |     | Beast                                        |
 | Early riders                 ||   Lead    || |     | Early riders                  (empty slot)   |
 | Keeps reach level 2 at 12    +=============+ |     | Keeps reach level 2 at 12                    |
 | troops and level 3 at 40                     |     | troops and level 3 at 40                     |
 |   Not leading: its cards count when it leads |     |                            Not available yet |
 `----------------------------------------------'     `----------------------------------------------'

 Unit card of a Locked race                            Unit card of a no_price race
 | ,------.  Wolf pack           Unlock the     |     | ,------.  Wolf pack                          |
 | | fig  |  Soldier             Beast to       |     | | fig  |  Soldier          Not available yet |
 | | dim  |  >> [======---] # -- -- upgrade     |     | | dim  |  >> [======---] # -- --             |
 | |      |  @ o o o o                          |     | |      |  @ o o o o                          |
 | |      |  [v] No veterans yet                |     | |      |  [v] No veterans yet                |
 | `------'      Next level: every 12th         |     | `------'      Next level: every 12th         |
```

### ASCII Wireframe: the reveal (Revealing)

```
 +--------------------------------------------------+ 0
 |                                                  |   V: the full display, letterbox bars included,
 |                                                  |      above the top bar and everything else
 |            S P L A S H   A R T                   |      Victory register (warm, golden hour)
 |          (the race, full screen)                 |
 |                                                  |
 |                                                  |
 |                  ( crest )                       |   crest 120 px, centred, y 880-1,000
 |         ,--------------------------.             |   name plate x 110-610, y 1,012-1,092
 |         |          Beast           |             |   race name, 48 px, 1 line
 |         `--------------------------'             |
 |                                                  |   no button, no counters, no hint text
 +--------------------------------------------------+ 1280
```

The reveal carries no "tap to continue" text: it ends on its own after `reveal_time`, and a tap after `reveal_min_time` ends it sooner (decided 2026-11-29, user).

The confirmation box is not redrawn here: it is `design/ux/menus.md` § Confirmation box, cause Unlock (No, primary and default, on the rows of the Unlock button; Yes, secondary, 20 px below it; Deep Wood 45% dim over the Collection). The box is 560 wide and shifts 64 px right of centre (x 144–704) so that No (x 184–664) covers the Unlock button (x 444–684) but for its last 20 px. Its text at baseline is 2 lines at 28 px, so the box is 396 px tall: y 204–600 when the column is not scrolled, with No at y 348–444 and Yes at y 464–560. When the column is scrolled the box follows the button, inside the frame with a 16 px margin (decided 2026-12-02, user).

### Layout Zones

| Zone | Area (logical px, inside the safe area) | Contents | Rule |
|---|---|---|---|
| **B: Top bar** | y 0–96, full width | Back, the title, the gold counter, the diamond counter | Fixed; never scrolls. Anchored to the safe area's top |
| **R: Race row** | y 108–324; cards clip to x 24–696 | One race card per entry of `collection()`, in order, left-aligned from the margin | Fixed vertically. Scrolls sideways only when there are more than `races_visible` (3) cards |
| **P: Race panel** | y 336–536, x 24–696 | The selected race's name, trait name, trait description, action slot, status line | Scrolls with zone U when `content_height` is more than the safe height |
| **U: Unit cards** | y 548–1,208, x 24–696; three cards of 212 with 12 between | Soldier, rider, summon of the selected race | Scrolls with zone P. At a safe height of 1,280 nothing scrolls (1,208 ≤ 1,280) |
| **V: Reveal layer** | The full display | Splash art, crest, the race's name | Only in Revealing; covers B, R, P and U |
| **Scroll area** | y 336 to the safe area's bottom | P and U as one column | The only vertical scroll. Scroll offset returns to 0 whenever the selected race changes |

Positions inside a region, relative to its inner box (12 px padding on every side):

| Region | Element | Box (x, y from the inner box's top-left; w × h) | Type |
|---|---|---|---|
| Top bar | Back | Hit x 24–120, y 0–96 on the frame; art 72 px centred | — |
| Top bar | Title | x 132–388 (256 wide), 1 line | 32 px |
| Top bar | Gold counter | x 400–542: coin icon 32, 8 gap, number right-aligned | 24 px, tabular digits |
| Top bar | Diamond counter | x 554–696: gem icon 32, 8 gap, number right-aligned | 24 px, tabular digits |
| Race card (200 × 192) | Crest | 96 × 96, centred, y 12–108 | — |
| Race card | Name | 176 × 30, centred, y 114–144, 1 line, on a parchment plate | 24 px |
| Race card | State row | 176 × 32, y 150–182. Locked: padlock 28, gem icon 24, price. `no_price`: padlock only. Owned: empty. Active: empty (the banner is the cue) | 24 px |
| Race card | Leading marker | A banner 40 × 56 hanging over the card's top-left corner | — |
| Race card | Selected look | 4 px Info White outline with a dark edge, plus a 24 px pointer notch under the card's centre (in the row's bottom padding), pointing at the panel | — |
| Race panel (inner 648 × 176) | Race name | 0, 0; 392 × 36; 1 line | 28 px |
| Race panel | Trait name | 0, 40; 392 × 30; 1 line | 24 px |
| Race panel | Trait description | 0, 72; 392 × 60; 2 lines of 30 | 24 px |
| Race panel | Action slot | 408, 0; 240 × 96 | Label 28 px over icon and price 24 px; "Lead" alone 32 px |
| Race panel | Status line | 0, 140; 648 × 30; 1 line, right-aligned so it ends under the slot | 24 px |
| Unit card (inner 648 × 188) | Figure | 0, 0; 132 × 188 | — |
| Unit card | Unit name | 144, 0; 292 × 30; 1 line | 24 px, bold |
| Unit card | Tier name | 144, 34; 292 × 30; 1 line | 24 px |
| Unit card | Stats row | 144, 68; height 24: speed icon 24, bar 120 × 12, 16 gap, `strength_icons_max` icon places of 24 with 4 between | — |
| Unit card | Pips | 144, 96; height 24: `card_level_max` pips of 24 with 6 between (144 wide at 5) | — |
| Unit card | Veteran mark | 144, 126; 28 × 28 | — |
| Unit card | Veteran lines | 180, 124; 468 × 60; 2 lines of 30, running under the action slot | 24 px |
| Unit card | Action slot | 448, 0; 200 × 96: the Upgrade button, the "Max" plaque, or (Locked) the top of the locked line | Label 28 px over icon and cost 24 px; "Max" 32 px |
| Unit card | Slot line | 448, 96; 200 × 28; 1 line, centred: "N more" | 24 px |
| Unit card | Locked line | 448, 0; 200 × 124; up to 4 lines of 30, centred | 24 px |

### Component Inventory

| Component | Zone | Type | Content | Interactive | Pattern |
|---|---|---|---|---|---|
| Back control | B | Icon button, secondary | 72 px art (a left chevron on a Dark Wood slab), 96 px hit | Yes, in Browsing | Frame UI button (Menus) |
| Title | B | Text | "Collection" | No | — |
| Currency counter (×2) | B | Icon and number | Coin and gold balance; cut gem and diamond balance; full number with a thousands separator, at most six digits | No (a tap does nothing) | New: *wallet counter* |
| Race card | R | Tap target, 200 × 192 | Crest, name, state row; three looks (Locked, Owned, Active) and a selected look on top of any of them | Yes: selects, and nothing else | New: *selectable card* |
| Race row | R | Horizontal list | The cards; scrolls sideways past `races_visible` | Drag, only when it overflows | New: *card row with peek* |
| Race panel | P | Parchment panel | Name, trait name, trait description | No | — |
| Unlock button | P | Primary button when enabled; flat greyed slab when short | "Unlock", the gem icon and the price, on the button (Currencies: the price sits on the control that buys) | Yes | Frame UI button; New: *priced button* |
| Lead button | P | Primary button | "Lead" | Yes | Frame UI button |
| Leading marker | P, R | Icon | A banner in the player's blue with a Heraldic Gold edge; in the panel's slot it sits beside "Leading" | No | — |
| Status line | P | Text, 1 line | "N more"; "Not leading: its cards count when it leads"; "Not available yet"; empty when Active or when Unlock is enabled | No | New: *shortfall line* (shared with the unit card's slot line) |
| Unit card | U | Wood-framed parchment card, 672 × 212 | Figure, name, tier, speed bar, strength icons, pips, veteran mark, veteran lines, action slot | Only its button | New: *unit card* |
| Speed bar | U | Icon and bar | A speed icon (provisional: a marching boot) and a bar filled to `speed_bar` (F1). No word beside it | No | New: *stat bar* |
| Strength icons | U | Icon row | `strength_icons_max` places; `strength_icons` filled (F2). Filled is a solid icon, empty a short dash. No word beside them | No | New: *stat icons* |
| Level pips | U | Icon row | `card_level_max` places. Filled: a solid shield shape. Empty: a socket outline | No | New: *level pips* |
| Veteran mark | U | Icon, 28 px | As it appears on the table (Unit Cards & Upgrades) | No | Shared with the Level HUD |
| Veteran lines | U | Text, up to 2 lines | Built from `veteran_every` (GDD rule 11) | No | — |
| Upgrade button | U | Primary button when enabled; flat greyed slab when short | "Upgrade", the coin icon and the next level's cost | Yes | *Priced button* |
| "Max" plaque | U | Label on an inset plaque | "Max" | No | — |
| Locked line | U | Text | "Unlock the [race name] to upgrade" or "Not available yet" | No | — |
| Scroll shade | Scroll area | A soft Deep Wood shade, 24 px, at the bottom edge | Drawn only while content lies below the edge | No | Part of *card row with peek* |
| Row chevron | R | A small chevron at the row's right or left edge | Drawn only while cards lie past that edge | No (the row is dragged) | Part of *card row with peek* |
| Reveal | V | Full-screen moment | Splash art, crest, name plate | A tap or Back ends it after `reveal_min_time` | New: *payoff reveal* |
| Confirmation box | Overlay | Menus' box, cause Unlock | Faction Collection & Unlocks' text | Yes | *Safe-default confirmation* (Menus) |

Nine new patterns are flagged for the interaction pattern library: wallet counter, selectable card, card row with peek, priced button, shortfall line, unit card, stat bar / stat icons (one entry), level pips, payoff reveal.

**The greyed button.** A short Unlock or Upgrade is a flat Parchment Shade slab with Ink Brown text and no gold edge and no raised border: it differs from the enabled button by shape and edge, not only by colour, and its price stays readable (6.3:1). It is never red (GDD Visual/Audio).

**Layout decisions** (all decided 2026-11-29, user):

- **Speed and strength are shown by icon alone**, with no word beside them. The GDD's string list (rule 16) has no "Speed" or "Strength" key and the card has no spare line at 24 px. Each icon is exposed to the screen reader by name, and UAT-2 asks testers "which of these units is faster?" as a playtest question.
- **The race row is left-aligned from the margin**, so with the UAT build's two races the right third of the row is empty. A card never changes place when a race is added.
- **Past `races_visible` cards the row scrolls sideways**, cued by the next card peeking 36 px past the third (672 − 3 × 200 − 2 × 12 − 12 = 36) and a small chevron on that edge. This closes Collection & Upgrade Screens' Open Question 7. Not reachable in the UAT build (two races).
- **A race with an empty trait (the human) shows a baseline trait name and one description line.** Factions supplies the name's string key (draft wording "Standard keeps"); the description is built from the baseline thresholds like any other ("Keeps reach level 2 at 15 troops and level 3 at 35"), so the beast's description has something to be compared with.

### Information Hierarchy

| Rank | Information | How it reads | Always visible? |
|---|---|---|---|
| 1 | What I can do now | The primary buttons (Royal Blue face, gold edge): any enabled Upgrade, Unlock or Lead. They are the only blue-and-gold controls on the screen | Yes, when any action is available |
| 2 | What I hold | The two counters, top-right, in the fixed top bar | Yes |
| 3 | Whose army I am looking at, and who leads | The selected card's outline and pointer; the leading banner | Yes |
| 4 | What each card is and gives | Figure, name, pips, veteran lines | Yes (below the fold only on phones with large insets) |
| 5 | What is missing | The greyed button with its price and the "N more" line | Whenever a price cannot be paid |
| 6 | What the race is | Trait name and description | Yes |
| 7 | How a unit compares | Speed bar and strength icons | Yes |

Accent Gold appears nowhere at rest (GDD Visual/Audio), so the upgrade flare is the only gold motion and reads as "a gain just happened".

---

## States & Variants

### Screen states (GDD, States and Transitions)

| State | What the player sees | Input |
|---|---|---|
| **Opening** | Nothing distinct: the screen is read and fully drawn behind Screen Flow's transition cover | Ignored |
| **Browsing** | The screen at rest | Full |
| **Confirming** | The confirmation box over the dimmed Collection | Only Yes, No, Back |
| **Revealing** | Zone V over everything | Nothing for `reveal_min_time` (0.3 s); then any tap or Back ends it |
| **Closing** | The cover fading in | Ignored |

**When the reveal starts** (decided 2026-11-29, user): once `race_unlocked` has arrived, the confirmation box has finished closing **and no message box is open or waiting to show** ("or waiting" added 2026-12-02). A message that is open, or that Screen Flow is holding behind the confirmation (for example "could not be saved" for the unlock's own write, raised at the end of the Yes frame and shown once the confirmation has closed, Screen Flow rule 1), shows first; the reveal starts on the frame the last such box has closed. The screen asks Screen Flow's read-only `message_pending()` on `overlay_closed(confirmation)` and on each `overlay_closed(message)`, and starts the reveal on the first of those where it answers false. It also asks on `race_unlocked` itself when no confirmation box is open or closing (the event arrived after the box had closed, or with no box at all: GDD rule 8 and its edge case): if the answer is false the reveal starts at once, on that frame; if it is true the reveal waits for `overlay_closed(message)` as above. Nothing writes during a playing reveal (the unlock was saved before it started, and no control acts while it plays), so no message can be raised while one plays (GDD edge case; Screen Flow rule 1). So the splash art is never covered by a box and never plays behind one.

### Race card looks

| Look | Trigger | Card |
|---|---|---|
| Locked | State Locked, a price exists | Dimmed art (the crest still readable), padlock, gem icon and price in the state row |
| Locked, no price | `can_unlock` = `no_price` | Dimmed, padlock only |
| Owned | State Owned | Full colour, empty state row |
| Active | State Active | Full colour, the leading banner on the top-left corner |
| Selected | The selected race (exactly one) | The white outline and the pointer notch, added to any look above |

### Race panel variants (GDD rule 6)

| Race state | `can_unlock` | Action slot | Status line |
|---|---|---|---|
| Locked | `ok` | Unlock, enabled, with gem and price | Empty |
| Locked | `short` | Unlock, greyed, with gem and price | "N more" (`unlock_shortfall`) |
| Locked | `no_price` | Empty | "Not available yet" |
| Owned | `owned` | Lead (primary) | "Not leading: its cards count when it leads" |
| Active | `owned` | The banner and "Leading" | Empty |
| Any | `unknown` | Empty; one log line (development builds stop) | Empty |

### Unit card variants (GDD rules 10, 11)

| Card state | Slot | Slot line | Veteran lines |
|---|---|---|---|
| Upgradable, affordable | Upgrade, enabled, coin and cost | Empty | Current and "Next level" |
| Upgradable, short | Upgrade, greyed, coin and cost | "N more" (F5) | Current and "Next level" |
| Maxed | "Max" plaque | Empty | Current only |
| Locked (race Locked with a price) | "Unlock the [race name] to upgrade" | — | Level 1 (or the kept level) and the next |
| Locked (`no_price`) | "Not available yet" | — | The same |
| Base strength 3 | As its state says | As its state says | The single line "No veterans for this unit" |

A Locked unit card is dimmed with its figure still readable; its pips show the level it would have (GDD rule 11).

### Progress and data variants

| Variant | Trigger | What changes |
|---|---|---|
| **First visit** | Fresh UAT-2 profile | The human selected and Active, three cards at level 1 ("No veterans yet"), the beast Locked with its price; with 0 gold all three Upgrade buttons greyed with "50 more", "62 more", "75 more" |
| **One race only** (the nearest thing to an empty state) | `collection()` returns only the human | One card, selected and Active; no padlock anywhere; the screen works |
| **Everything bought** | Every race owned, every card Maxed | No primary button on the screen except Lead on a non-leading race; counters stay |
| **More races than fit** | More than `races_visible` | The row scrolls, with the peek and chevron; on opening it is scrolled so the selected card is fully in view |
| **Tall content** | `content_height` above the safe height | Zones P and U scroll as one column; the scroll shade shows at the bottom edge while content is hidden |
| **Read-only session** | Save refuses to write (newer save) | No visible change here: purchases work in memory. The warning was given by Save's message box at launch |

### Error, loading and platform variants

| Variant | Trigger | What changes |
|---|---|---|
| **Refused purchase** | `unlock` or `upgrade_card` refuses | No error box, nothing red, nothing shakes. The slot is redrawn from its state, which now says why ("N more") |
| **Message over the screen** | "Could not be saved" (Save rule 14) | Screen Flow's message box over the Collection. It waits behind an open confirmation. A message that is open or waiting to show on the frame a reveal would start shows first, and the reveal starts when the last one closes. Nothing writes during a playing reveal, so no message is raised while one plays |
| **Loading** | — | None of its own; everything is drawn behind the cover. No spinner |
| **Backgrounded reveal** | The app leaves during Revealing | The reveal freezes on its frame. On return it goes on from the same frame, still in Revealing; neither `reveal_time` nor `reveal_min_time` has counted the time away, and a tap or Back ends it as usual (GDD Edge Cases and AC29; changed 2026-12-02, like the World Map's sequences) |
| **Not 9:16** | Taller or wider displays | The frame is letterboxed or pillarboxed with Deep Wood; the top bar anchors to the safe area's top; the reveal and the dim cover the bars too |
| **Desktop (mouse)** | PC playtesting | The same states; a click is a tap; the wheel scrolls the lower column; no hover effect on any control |

---

## Interaction Map

Inputs covered: touch (primary) and mouse (desktop playtesting). No gamepad and no keyboard navigation; Esc acts as Back. Button press behaviour is Menus & Screens' (press state on the press frame, held at least `press_time`, the request sent on release inside).

| Component | Action | Touch | Mouse | Immediate feedback | Outcome |
|---|---|---|---|---|---|
| Race card (not selected) | Tap | Press and release inside its 200 × 192 area | Left click | Menus' press look (bevel, a 2 px dip and a 0.95 scale, over `press_time`); on release the outline and pointer move to it in that frame | That race is selected: zones P and U show it and the lower column scrolls to the top. Nothing is saved or spent, and the led race does not change |
| Race card (selected) | Tap | Same | Same | The press look only | Nothing |
| Race row | Drag sideways | A drag of `drag_threshold` (14 px, Touch & Mouse Input) or more cancels the press and scrolls | Left-drag | The row follows the finger | Scrolls, only when the row overflows; otherwise nothing |
| Unlock (enabled) | Tap | Press and release inside 240 × 96 | Left click | Press state | Screen Flow opens the confirmation box (Unlock). `unlock` is not called yet. Spec dependency: `design/ux/menus.md` § Confirmation box |
| Confirmation: Yes | Tap | — | — | Menus' press state | `unlock(race)` once. ok: the box closes, then the reveal. Refusal: the box closes, the panel is redrawn |
| Confirmation: No, Back, Esc | Tap / press | — | Esc | No shows its press state | The box closes; Browsing; nothing changed |
| Lead | Tap | Press and release inside 240 × 96 | Left click | Press state; on `active_race_changed` the banner moves to this race's card and the slot becomes "Leading", in that frame | `set_active(race)` once; no confirmation, no cost |
| Upgrade (enabled) | Tap | Press and release inside 200 × 96 | Left click | Press state; on `card_upgraded` the new pip fills, the flare starts, the cost and veteran lines update; on `currency_changed` the counter falls. All in the frame of the tap | `upgrade_card(card_id)` once. That button ignores taps for `upgrade_lock_time` (0.3 s); it shows no disabled look during the lock |
| Unlock or Upgrade (greyed) | Tap | Same areas | Same | No press state. The "N more" line brightens and scales to 1.08 and back over 0.2 s, once | Nothing is called (decided 2026-11-29, user; see below) |
| Any button | Press, slide off, release outside | — | — | The press state is undone | Nothing |
| Any button | Long press | Held, released inside | Held click | The press state stays | Same as one tap: there is no hold-to-repeat (GDD rule 12) |
| Lower column (P and U) | Drag up or down | A drag of `drag_threshold` (14 px) or more cancels any press and scrolls | Left-drag, or the wheel | The column follows; it stops at its ends with no overscroll bounce | Scrolls, only when the content is taller than the safe area |
| Counters, title, panel text, figures, pips, stat bar, "Max", the scroll shade, the row chevron | Tap | Any | Any | None | Nothing |
| Back control | Tap | Press and release inside 96 × 96 | Left click | Press state | Browsing: Screen Flow → World Map. Spec dependency: `design/ux/world-map.md` |
| Phone Back, Esc | Press | Back | Esc | Browsing: the Back control shows its press state | Browsing: World Map. Confirming: No. Revealing: ignored for the first `reveal_min_time`, then ends the reveal; never leaves the screen |
| Reveal | Tap anywhere | **Press** ends it; the same touch's release is consumed | Left button down | The reveal fades to the screen | Browsing, the race still selected, now Owned, Lead primary. Ignored in the first `reveal_min_time`; this guard is intentional and the reveal's alone (decided 2026-12-02, user: the World Map's conquest sequence skips on the first press). The consumed release means the ending tap can never land on Lead or Upgrade underneath |
| Anything | During Opening, Closing or an overlay fade | Any | Any | None | Nothing (Screen Flow rule 4) |
| Right mouse button | Click | — | Right click | None | Ignored |
| Multi-touch | A second finger | Ignored while the first is down | — | — | Only the first touch counts |
| Hover | — | — | Pointer over a button | None: no control has a hover effect (decided 2026-12-02, user) | Nothing |

**A tap on a greyed Unlock or Upgrade nudges its "N more" line and does nothing else** (decided 2026-11-29, user). The line is always visible, so short is known before the tap; the nudge acknowledges the tap and puts the eye on the reason. It is not a shake and not red, so "never a punishment" holds.

**Haptics:** none in UAT-2. Mobile Platform Integration (Vertical Slice) may add a light tick on an upgrade and a stronger one when the reveal starts.

---

## Events Fired

| Player action or moment | Event fired | Payload | Persistent state? |
|---|---|---|---|
| The screen reaches Browsing | `collection_opened` | Active race id; whether the map's mark was showing | No (the seen list is memory only) |
| Tap an unselected race card | `race_selected` | Race id, its state | No |
| Tap an enabled Unlock | `unlock_asked` | Race id, price | No |
| Confirmation: Yes | none of its own; Faction Collection & Unlocks raises `race_unlocked` | Race id | **Yes:** the diamond spend (Currencies) and `collection.unlocked` (Faction Collection & Unlocks), saved together before the reveal starts |
| Confirmation: No or Back | `unlock_declined` | Race id | No |
| The reveal ends | `reveal_ended` | Race id, ended by (time, tap, Back), seconds shown (time in the background is not counted; a backgrounded reveal freezes and does not end, changed 2026-12-02) | No |
| Tap Lead | none of its own; `active_race_changed` | Race id | **Yes:** `collection.active` (Faction Collection & Unlocks) |
| Tap an enabled Upgrade | none of its own; `card_upgraded` and `currency_changed` | Card id, new level | **Yes:** the gold spend and the card level, saved in the same frame (Currencies rule 9) |
| Tap a greyed Unlock or Upgrade | `short_tapped` | Race or card id, the shortfall | No |
| Back in Browsing | `collection_closed` | Seconds open; counts of upgrades and unlocks made | No |
| Tap on anything inert; a scroll | none, on purpose | — | No |

Every write flagged **Yes** belongs to the system named; the screen calls and never writes (GDD rule 1). **Architecture flag:** the three calls change economy and progress, so their ordering with Save's end-of-frame write is the owners' (Currencies rule 9), not this spec's. The screen's own events are for Audio (Vertical Slice) and for the UAT-2 playtest questions: do testers open the Collection when the mark shows, do they tap Lead before upgrading a new race, do they tap greyed buttons, and how long do they watch the reveal?

---

## Transitions & Animations

| Moment | Animation | Duration (data) |
|---|---|---|
| **Enter** | Screen Flow's cover fades out over the fully drawn screen | `cover_fade` (0.15 s) |
| **Exit** to the World Map | The cover fades in; input ignored | `cover_fade` |
| Confirmation box opens and closes | Screen Flow's overlay fade; the Collection stays drawn and frozen beneath | `overlay_fade` (0.2 s) |
| Button and race card press | Menus' press state (Light Wood bevel, the face 2 px down and scaled to 0.95) | `press_time` (0.08 s) |
| Race selected | The outline and pointer move in one frame; panel and unit cards swap content with a 0.1 s crossfade; the column's scroll returns to 0 | 0.1 s |
| Lead | The banner leaves the old card and appears on the new one in the same frame; the banner settles with one 0.15 s drop, no bounce | 0.15 s |
| Upgrade | The new pip fills on the frame of the tap; an Accent Gold flare sweeps the card once, steady, no bounce; the cost and veteran lines change on that frame | `upgrade_flare_time` (0.3 s) |
| Counter after a spend | The number changes to its new value on the frame; it falls plainly, with no flare (Currencies: a spend is not a gain) | 0 |
| Greyed tap | The "N more" line brightens and scales 1.0 → 1.08 → 1.0, once | 0.2 s |
| **Reveal starts** | After the confirmation's close fade has ended and with no message box open or waiting to show: the splash fades in over 0.2 s while the crest and name plate rise 24 px into place | Inside `reveal_time` (2.0 s) |
| **Reveal ends** | The splash fades out over 0.2 s to the screen, where the race's card is already Owned | 0.2 s, after `reveal_time` or a tap |
| Scroll | Follows the finger; a short glide on release; hard stops, no bounce | — |

Nothing loops at rest on this screen: no pulsing price, no glow on a buy button (Currencies: never a sales look).

**Reduced motion** (Accessibility, Alpha; a data flag from day one): the upgrade flare becomes a 0.3 s steady gold edge on the card with no sweep; the greyed-tap nudge becomes a brightening with no scale; the reveal's rise is removed (fades only); the Lead banner appears with no drop; the scroll glide is removed; a press on a button or a race card keeps its bevel change, with no dip and no scale. Nothing here flashes more than 3 times a second, and the reveal's fade-in takes 0.2 s, so it is not a flash.

---

## Data Requirements

| Data | Source system | Read / Write | Notes |
|---|---|---|---|
| `collection()`: race ids in order, state, price, `can_unlock` | Faction Collection & Unlocks | Read on open and on `race_unlocked` / `active_race_changed` | The one read the row needs |
| `can_unlock(race)`, `unlock_shortfall(race)` | Faction Collection & Unlocks | Read | Drives the action slot and "N more" |
| `active_race()` | Faction Collection & Unlocks | Read on open | Sets the selection |
| `unlock(race)`, `set_active(race)` | Faction Collection & Unlocks | Write (calls) | After Yes; on Lead |
| Card kind, race, tier, level, state; `veteran_every` at the level and the next | Unit Cards & Upgrades | Read | — |
| `upgrade_card(card_id)` | Unit Cards & Upgrades | Write (a call) | One per tap |
| `balance(currency)`, `card_upgrade_cost`, `race_unlock_cost`, `can_afford` | Currencies & Economy | Read | Counters read on open, then only from `currency_changed` |
| Race name, crest, trait name, trait description | Factions | Read | The description is built from data values. The human's empty trait uses Factions' baseline trait name key |
| Kind id, tier, `speed`, `strength`; U2, U3 | Unit Roster & Stats | Read | F1, F2; the strength 3 test for the veteran lines |
| Unit names (keyed by kind id), tier names, every label | Strings data file | Read | GDD rule 16 |
| Splash art per `diamonds` race | Art assets | Read | GDD Open Question 5 (one per race, or a shared frame with the crest) |
| Sizes, timings, `speed_bar_max`, `strength_icons_max` | `collection.tres` | Read | GDD rule 18 |
| The confirmation box, `press_time`, `min_font_px` | Menus & Screens (`menus.tres`) | Read | — |
| Back, the input lock, the two transitions, `message_pending()` (a message box is open or waiting to show) | Screen Flow | Read / request | The last one gates the reveal's start, asked on Menus & Screens' `overlay_closed(kind)` for `confirmation` and `message` (Screen Flow rule 1; added 2026-12-02) |
| The seen list, `collection_badge()` | This system, outside the screen's scene | Write on open; read by the World Map | Memory only, lives for the app run (GDD rule 15) |

The four events (`currency_changed`, `card_upgraded`, `race_unlocked`, `active_race_changed`) are the only real-time inputs; each redraws what it affects in the frame it arrives. The screen keeps no copy of a balance, a level or the owned set; its only state is the selection, the scroll offsets and whether a reveal is due or playing. **Architecture flag:** `collection_badge()` and the seen list must outlive the Collection scene and answer while the World Map is current; where they live is an ADR question, not this spec's. The screen does not listen to `profile_reset`: it is never open when a delete runs.

---

## Input Method Completeness Checklist

Keyboard and gamepad are not supported (Platform Target), so their blocks are dropped. Esc is defined: it is Back.

**Mouse** (desktop playtesting)
- [x] Hover states: none, by design; hover never carries information (Interaction Map; decided 2026-12-02, user)
- [x] Hit targets: Back 96 × 96, race cards 200 × 192, Unlock and Lead 240 × 96, Upgrade 200 × 96
- [x] Right-click: ignored
- [x] Scroll wheel: scrolls the lower column when it overflows; otherwise ignored. The race row scrolls by drag only

**Touch**
- [x] All touch targets at least 96 px on the short side (Touch I1); the nearest two (Upgrade buttons on adjacent cards) are 128 px apart
- [x] Swipes don't conflict with system swipes: the system Back swipe is Back; the row's sideways drag starts inside the row, 24 px from the screen edge. Whether that margin is enough against the iOS edge swipe once the row can scroll is Open Question 6
- [x] Every action works one-handed in portrait: Upgrade buttons sit on the right at y 560–1,092. Back at the top-left is the far corner; the phone's Back and the Android gesture cover it. iOS reach for Back is Open Question 7
- [x] Long-press: none; a held press released inside is one tap

---

## Accessibility

The committed tier is **Basic, with extras** (`design/accessibility-requirements.md`, decided by the user, 2026-12-02). This spec meets that document's requirements as follows (V1–V3, V5, V7–V9, M1, M2, M6, C2, C3, P1); where the two differ, that document wins.

- **Text contrast** (from the art bible's hex values, as computed in `design/ux/menus.md`): Ink Brown `#3B2A20` on Parchment `#E6D6B0` about 9.5:1; on Parchment Shade `#C4AE84` (the greyed button) about 6.3:1; Info White `#F7F3E8` on a Royal Blue button `#2B59D9` about 5.4:1; on Dark Wood `#4A3226` (the top bar) about 10.7:1. All pass 4.5:1. Text never sits straight on art: race names sit on a plate, and the reveal's name on its plate. A dimmed Locked card dims the art, not the name plate or the price.
- **Type size** (game-wide rule, decided 2026-11-29): every string is laid out at 24 logical px or larger. Sizes used: 48 (reveal name), 32 (title, "Lead", "Max"), 28 (race name in the panel, button labels), 24 (everything else). Only a string that would overflow its box may shrink, down to `min_font_px` (18), before it truncates with an ellipsis; a string drawn below 24 is a defect to fix in the text or the layout. Provisional until art bible §7.
- **Never colour alone.**
  - Race card looks: padlock (Locked), banner (Active), neither (Owned); the selected card has an outline and a pointer notch.
  - Enabled and greyed buttons: raised double border with a gold edge against a flat slab, plus the "N more" line.
  - Pips: solid shield against socket outline. Strength: solid icon against dash. Speed: bar length.
  - Currencies: coin against cut gem, on the counters and on every price.
  - Leading: the banner and the word "Leading".
- **Motion:** reduced-motion fallbacks are under Transitions. Nothing loops or blinks. The reveal is the only timed moment and it costs nothing to miss: it ends on its own and the result is on the screen.
- **Time limits:** none the player must beat. `upgrade_lock_time` only ignores a second tap.
- **Screen reader** (wiring belongs to Accessibility, Alpha; Godot's AccessKit support, 4.5+, per `docs/engine-reference/godot/VERSION.md`): each race card exposes "[race], [Locked, [price] diamonds / Owned / Leading], [selected]"; each counter "[amount] gold" / "[amount] diamonds"; each unit card "[unit], [tier], level [n] of 5, speed [percent], strength [n] of 3, [veteran lines]" (the speed and strength icons carry no visible word, so these names are their only text); each button its label and price, and when greyed "[N] more needed". The reveal announces "[race] unlocked".
- **Touch:** every target is at least 96 px (about 9 mm) on its short side. The irreversible diamond purchase is two taps in two different places (Unlock in the panel, Yes 116 px lower on the box); a second tap on the spot where Unlock was answers No (decided 2026-12-02, user); the gold purchase is one tap by design (GDD rule 12) and protected from a double tap by `upgrade_lock_time`.
- **Cognitive:** one primary action per card; a price is always on the control that buys; a short balance always says how much is missing; the same slot holds the action for every race and every card.

---

## Localization Considerations

All text comes from the strings data file, with **30% room** (the project rule). Elements where 40% expansion could break the layout are marked **HIGH PRIORITY**. Overflow rule (game-wide): lay out at 24 px or larger; a box laid out for more than one line wraps first; a string that still overflows scales down to `min_font_px` (18), then truncates with an ellipsis; a string that draws below 24 is reported.

| Element | Limit | Rule | Priority |
|---|---|---|---|
| Status line "Not leading: its cards count when it leads" | 648 px, 1 line, 24 px (about 480 px in English) | One whole-sentence string. +30% is about 624 px and fits; +40% is about 672 px and overflows | **HIGH**: the longest one-line string on the screen |
| Unit-card locked line "Unlock the [race name] to upgrade" | 200 px wide, up to 4 lines of 30 | One sentence with a `{race}` placeholder, never pieced together. 2 lines in English | **HIGH**: a long race name in a long sentence |
| Trait description | 392 px, 2 lines, 24 px (about 68 characters) | One sentence per trait kind with number placeholders (`{lv2}`, `{lv3}`). English is about 50 characters; +40% is about 70 | **HIGH** |
| Veteran lines "A veteran every {n}th", "Next level: every {n}th" | 468 px, 1 line each | Whole sentences with `{n}`. Ordinals ("12th", "3rd") come from the strings file, per locale, never from code: the file holds the locale's ordinal form for each value the `veteran_every` table can hold, and the line's `{n}` is filled with that form, not with digits plus "th". The baseline table reaches 3 (the summon at level 5), which must read "every 3rd". How the file holds the forms (one key per value, or a rule per locale) is Open Question 8 | **HIGH**: ordinal grammar differs by language |
| "No veterans for this unit" | 468 px, 1 line | — | Medium |
| Race name on a card | 176 px, 1 line, 24 px (about 14 characters) | Scales, then truncates | **HIGH** for long race names |
| Race name in the panel | 392 px, 1 line, 28 px | — | Low |
| Trait name (the human's baseline name included) | 392 px, 1 line | — | Low |
| Unit name, tier name | 292 px, 1 line each | — | Medium |
| "Unlock", "Upgrade" on a button | 216 px of label room at 28 px (about 13 characters) | One line | **HIGH**: "Upgrade" is long in German and French |
| "Lead" | 216 px at 32 px | One line | Medium |
| "Leading" beside the banner | 176 px at 28 px | One line | Medium |
| "N more" under a button | 200 px, 1 line; the longest at baseline is "600 more" since the costs were halved (2026-12-02); "1,200 more" is about 120 px and stays the reserve | One string with `{n}` | Medium |
| "Max" | 176 px | — | Low |
| Title "Collection" | 256 px at 32 px (English about 170 px) | Scales, then truncates | Medium |
| Counters | 98 px of digits at 24 px | "999,999" always fits; tabular digits so the width never jumps | Low |
| Confirmation text | Menus' box: 480 px wide, 2 to 8 lines at 28 px | One sentence with `{race}` and `{price}` (owned by Faction Collection & Unlocks) | Medium |
| Reveal name | 500 px, 1 line, 48 px | Scales, then truncates | Low |

**Numbers.** Balances and prices use Currencies & Economy's format: the full number with a thousands separator, never abbreviated. In the UAT builds the separator is a comma; Localization supplies the locale's after UAT. No dates. Right-to-left would mirror Back, the counters, the row's direction and the card columns; that belongs to Localization after UAT.

---

## Acceptance Criteria

Evidence: **[UI]** items need a retained screenshot (or capture) in `production/qa/evidence/`, on the minimum phone in portrait. Baseline data as in the GDD's criteria: the human and the beast, the beast at 50 diamonds. These add to the GDD's AC1–AC29; they do not replace them.

- [ ] **Performance:** with five races and fifteen cards of test data, the screen's read-and-draw takes under 16 ms on the minimum phone, so it is fully drawn before the cover fades; selecting another race redraws within one frame.
- [ ] **Navigation:** from the World Map in Idle, the Collection button opens the Collection after one cover fade; the Back control, the phone's Back and Esc each return to the map from Browsing.
- [ ] **Core purpose [UI]:** with 150 gold, the human soldier at level 1 and the rider at level 2, one tap on the soldier's Upgrade shows, in the first frame after the tap, 2 filled pips, a cost of 100, a gold counter of 100 and the rider's button greyed with "25 more"; the flare is over by 0.3 s.
- [ ] **Layout [UI]:** at a 1,280 safe height the four regions sit at y 0–96, 108–324, 336–536 and 548–1,208 with nothing scrolling; the two race cards sit at x 24–224 and 236–436; every element in the positions table sits inside its box, and no text is drawn below 24 px in the UAT-2 language.
- [ ] **First visit [UI]:** a fresh UAT-2 profile shows the human selected (outline and pointer) and Active (banner), its panel with the baseline trait name and the built description "Keeps reach level 2 at 15 troops and level 3 at 35", three cards with 1 filled pip and "No veterans yet", all three Upgrade buttons greyed with "50 more", "62 more" and "75 more", and the beast Locked with a padlock and "50".
- [ ] **One race:** with only the human in data, the screen opens with one card, selected and Active, and no padlock or price anywhere.
- [ ] **Race card tap:** tapping the Owned beast's card selects it and `active_race()` is still the human; only the Lead button changes the led race.
- [ ] **Race panel variants [UI]:** one screenshot each of Locked `ok`, Locked `short` ("20 more" at 30 diamonds), Locked `no_price` ("Not available yet", empty slot), Owned ("Lead" and "Not leading: its cards count when it leads" on one line) and Active ("Leading", no button, empty status line).
- [ ] **Unlock flow [UI]:** tapping Unlock at 50 diamonds opens Menus' confirmation box with No as the primary button on the rows of the Unlock button and Yes 20 px below it; a second tap on the same spot answers No and spends nothing; Yes closes it and the reveal's first frame appears only after the box's close fade has ended; the diamond counter under it reads 0.
- [ ] **Reveal and a message box:** with Save set to fail the unlock's write, Yes closes the confirmation, the "could not be saved" box shows with no reveal behind it, and the reveal starts on the frame the box has closed after Continue and then runs its full `reveal_time`. With Save writing normally, no message box opens at any point while a reveal plays. With `race_unlocked` raised by a test double while the Collection is current and no box is open or waiting, the reveal starts on that frame (GDD AC7).
- [ ] **Reveal input [UI]:** a tap or Back 0.1 s into the reveal does nothing; a tap at 0.5 s ends it and does not press Lead or any Upgrade button underneath; Back at 0.5 s ends it and the Collection stays current; with no input it ends at 2.0 s. The reveal shows splash, crest and name and no other text.
- [ ] **After the reveal [UI]:** the beast is selected, its card Owned in full colour with no padlock, Lead is primary with the not-leading line under it, and its Upgrade buttons respond to a tap.
- [ ] **Refusal:** with `unlock` set to return `short`, Yes closes the box and shows no reveal, no error box and nothing red; the panel reads "N more".
- [ ] **Greyed tap:** tapping a greyed Upgrade or Unlock calls nothing, shows no press state and nudges its "N more" line once; the balance is unchanged.
- [ ] **Double tap:** two taps on an enabled Upgrade 0.1 s apart buy one level; the button shows no disabled look during the 0.3 s lock.
- [ ] **Scroll:** at a safe height of 1,180 the lower column scrolls by 28 px, the top bar and race row stay still, the scroll shade shows while content is hidden, and a drag that starts on an Upgrade button and moves `drag_threshold` (14 px) or more scrolls without buying.
- [ ] **Race row overflow [UI]:** with five races of test data, three cards show in full, the fourth peeks 36 px with a chevron on that edge, and a sideways drag brings the others into view.
- [ ] **Touch size:** Back, every race card, Unlock, Lead and every Upgrade measure at least 96 logical px in both directions and none overlap.
- [ ] **Long text [UI]:** with the status line's string lengthened by 30% it still draws on one line at 24 px; with a string lengthened until it overflows, it scales no lower than 18 px, then ends in an ellipsis, and one report line names the key.
- [ ] **Accessibility [UI]:** in greyscale copies of the first-visit and Locked `short` screenshots, the race card states, the selected card, enabled against greyed buttons, filled against empty pips and the two currencies can each be told apart (with the GDD's AC22b). With reduced motion on, an upgrade shows a steady gold edge with no sweep and the reveal only fades.
- [ ] **Error state:** with Save set to fail its next write, an upgrade still shows its pip and the "could not be saved" box appears over the Collection; input is blocked until Continue.
- [ ] **Aspect:** on a 19.5:9 phone the frame is letterboxed with Deep Wood, the top bar sits inside the safe area, and the reveal and the confirmation's dim cover the bars.

---

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | No player journey map; confirm the arrival moods above | ux-designer, user | Before `/ux-review` |
| 2 | Closed (2026-12-02, user): the tier is Basic, with extras; `design/accessibility-requirements.md` | — | — |
| 3 | Art bible §7 isn't written: every type size, the icon shapes (boot, shield pip, padlock, banner) and the greyed-button style are provisional | art-director | Before the UAT-2 build |
| 4 | GDD Open Question 1: the map mark returns after every restart until the Collection is opened. Reminder or nag? | ux-designer, Save & Progress | First UAT-2 playtest |
| 5 | GDD Open Questions 5 and 8: one splash per race or a shared frame; whether the upgrade flare is a big or a small flare (`upgrade_flare_time`) | art-director | `/asset-spec system:collection-upgrade-screens` |
| 6 | The race row's sideways drag against the iOS edge-swipe Back, once the row can scroll | ux-designer, Mobile Platform Integration | When a fourth race is added |
| 7 | Back sits top-left, the far corner for a right thumb, and iOS has no Back button. Is the edge swipe enough, or does the screen need a second Back at the bottom? | ux-designer | First UAT-2 playtest on iOS |
| 8 | "A veteran every Nth" takes its ordinal from the strings file per locale (Localization). Still open: how the file holds the forms, one key per value or a rule per locale. Reachable at baseline: the summon at level 5 is 3 ("3rd") | writer, ui-programmer, Localization | Before the unit-card story |
| 9 | The unit card has 4 px of spare height at `unit_card_h` 212; any added element needs the baseline raised and GDD AC18's numbers updated | ux-designer, Collection GDD | When a card element is added |
| 10 | Nine new patterns for the interaction pattern library (Component Inventory) | ux-designer (`/ux-design patterns`) | Pre-Production |
| 11 | Playtest question added by this spec: with icons only, can testers say which unit is faster and which is stronger? If not, add the two words and raise `unit_card_h` | ux-designer | First UAT-2 playtest |
| 12 | The final wording of the human's baseline trait name (draft "Standard keeps") | writer, Factions | Strings pass for UAT-2 |

### Decided 2026-11-29 (user)

| Decision | Outcome |
|---|---|
| A tap on a greyed Unlock or Upgrade | Nudges the "N more" line once; nothing else |
| Speed and strength | Icons only, with screen-reader names and playtest question 11 |
| Race row with fewer cards than fit | Left-aligned |
| More races than fit | Sideways scroll with a 36 px peek and a chevron (closes Collection GDD Open Question 7) |
| The human's empty trait | A baseline trait name (a Factions string key) and a built description |
| The reveal | No "tap to continue" text |
| When the reveal starts | After the confirmation box has closed and with no message box open or waiting to show (Screen Flow's `message_pending()`; sharpened 2026-12-02); such a message shows first |

### GDD follow-ups this spec depends on

| Document | Follow-up | State |
|---|---|---|
| `faction-collection-unlocks.md` (rule 8, UI Requirements) | A card tap only selects; Lead and Unlock are buttons in the race panel; no level start panel | Applied 2026-11-29 |
| `currencies-economy.md` (Game Feel) | The "N more" line is always shown; a tap on the disabled button nudges it | Applied 2026-11-29 |
| `factions.md` (rule 3, UI Requirements) | The human's baseline trait name key and built description; no level start panel | Applied 2026-11-29 |
| `screen-flow-scene-manager.md` (rule 6, transitions table) | Back during a reveal is ignored for `reveal_min_time`, then ends it | Applied 2026-11-29 |
| `design/ux/world-map.md` (Localization) | The Collection button's label shrinks to `min_font_px` 18, not 20 | Applied 2026-11-29 |
| `collection-upgrade-screens.md` (edge case, long text) | "Wraps, then shrinks" against Menus' "scales to `min_font_px`, then truncates": state that only a box laid out for more than one line wraps first | Applied 2026-11-29 |
| `collection-upgrade-screens.md` (rule 8, States, AC30) | The reveal also waits for a message box that is open or waiting to show, read from `message_pending()` | Applied 2026-11-29; "or waiting" and the read 2026-12-02 |
| `screen-flow-scene-manager.md` (rule 1, Interactions) | The read-only `message_pending()`: true while a message box is open or queued | Applied 2026-12-02 |
