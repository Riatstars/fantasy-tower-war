# UX Spec: World Map

> **Status**: Approved (`/ux-review` 2026-12-02, second pass; advisory items open in the review report). Ready for `/team-ui`
> **Author**: user + ux-designer
> **Last Updated**: 2026-12-02 (/ux-review fixes: lock-hint and name-tag text follow the game-wide text rule, hint-tag geometry 68 px with a 72 px pointer tip, held-star looks on Beaten nodes only, wiring and link updates); 2026-11-29 (matched to the revised World Map GDD)
> **Journey Phase(s)**: unknown (no `design/player-journey.md`); between levels, from first open to region conquest
> **Platform Target**: Mobile (iOS, Android), touch primary, portrait 720 × 1,280 logical; PC mouse for desktop playtesting only; no gamepad; no hover-only interactions
> **Template**: UX Spec
> **Implements**: `design/gdd/world-map-regions.md` (rules 1–14, UI Requirements); also `stars-rewards.md` (UI Requirements), `collection-upgrade-screens.md` (rule 15), `touch-mouse-input.md` (I1)

---

## Purpose & Player Need

The World Map is where the player stands between levels. They arrive wanting to **see what changed and pick the next fight**. The screen serves three needs, in this order:

1. **Show progress as paint.** Every win must show on the map within a second of it appearing: a new banner, a node that lights, a pulse that has moved on. This is Pillar 3's test: a reward must appear on the map or in the collection, never only as a number.
2. **Point at the next fight.** The pulsing current node answers "what now?" without a word of text. One tap starts the level.
3. **Pull toward the fog.** Fogged regions and the "More to come" mark make the player ask what lies beyond. UAT-1 tests this with AC16 of the World Map GDD.

Without this screen, a win would be a number and the campaign a list. If the screen is slow or unclear, the "one more region" pull fails, and that pull is the brief's kill test.

---

## Player Context on Arrival

The player first sees the map seconds after launch: Title → Start → map, with gv-01 lit and everything else dim or fogged. After that they arrive almost always **straight out of a level**, in one of three moods:

| Arrives from | Mood to design for | What the map must do first |
|---|---|---|
| A win (Win overlay → World Map; on a region's last level it is the only button) | Proud, a little wired | Show the change: the new banner, the next node pulsing. On a region's last level, play the conquest sequence before anything else |
| A loss (Lose overlay → World Map) | Stung, wants another go | Open on the level just lost, highlighted, so a replay is one tap away. Feel like "again", not "where was I" |
| A quit (Pause → Quit → Yes) | Neutral, maybe interrupted | The same: the quit level highlighted |
| Title (Start) or the Collection (Back, UAT-2) | Calm, browsing | The last node touched highlighted, the current node pulsing |

Every arrival is voluntary: even after a region's last level, the player taps *World Map* on the Win overlay, which then offers no other button (Menus & Screens F2), and the map plays the conquest sequence first. Sessions are short and phone-sized, so the design assumes one hand and a glance.

---

## Navigation Position

The map is the game's **hub**: Title → **World Map** → Level. Every play loop passes through it, so it is the most-visited screen after the table. It is a top-level screen (Screen Flow rule 1), not an overlay. You can't go back from it: Back is ignored here (Screen Flow rule 6), and nothing leads to the Title. Settings (Vertical Slice) opens over it, and the Collection (UAT-2) branches off it and only returns to it.

---

## Entry & Exit Points

| Entry source | Trigger | Player carries this context |
|---|---|---|
| Title | Tap Start | No "from" level: highlight = stored map position, else the current node |
| Win overlay | *World Map* or Back; also the only button after a region's last level | The level just won (the highlight); a conquest may be pending, so the sequence plays first |
| Lose overlay | *World Map* or Back | The level just lost (the highlight) |
| Pause → Confirmation (Quit) | Yes | The level quit (the highlight); no result was recorded |
| Collection (UAT-2) | Its Back control, the phone's Back, Esc | No "from" level; the Collection mark is checked again on arrival |
| Settings overlay (Vertical Slice) | Close, Back | The map state is kept underneath; nothing is re-derived |
| Level that failed to load | Screen Flow returns to the previous screen | The load-failure message box shows over the map (Screen Flow rule 11) |

| Exit destination | Trigger | Notes |
|---|---|---|
| Level | Tap an Unlocked or Beaten node (Idle only) | `set_map_position(level)` is called first. The level opens with nothing in between: there is no start panel (GDD rule 8, decided 2026-11-29; the rival-race request is World Map GDD Open Question 7) |
| Collection (UAT-2) | Collection button | The button hides while a sequence plays, as Settings does (GDD rule 6, decided 2026-11-29) |
| Settings overlay (Vertical Slice) | Settings button | Hidden while Celebrating or Clearing |
| Title | Delete progress (from Settings) → Yes | The only one-way exit: the profile resets, and the next map open shows a fresh map |
| Message box | Save raises "could not be saved", or another message | An overlay over the map; a pending sequence waits until it closes |

---

## Layout Specification

Sizes are in logical px on the 720 × 1,280 frame (about 0.09 mm per px on a phone). Layout decided by the user, 2026-11-29: split corners for the two buttons, no wallet counters on the map (closes Currencies & Economy OQ8 and Collection & Upgrade Screens OQ3), the locked-node hint as a tag by the node. Type size and exact styles are provisional until art bible §7 exists; the rules they must meet are in `design/accessibility-requirements.md` (committed 2026-12-02).

### ASCII Wireframe

```
 0                                             720
 +------------------------------------------------+ 0
 |                                    [ ⚙ ]  <- S |   Settings (VS), hit 608-704 x 16-112
 |                                     no-node    |
 |     ~ ~ ~ fog r5 ~ ~ ~                         |
 |                    ~ ~ fog r4 ~ ~              |
 |   ~ ~ fog r3 ~ ~                               |
 |     [ More to come ]                           |   at r3's banner_anchor, once r2's sequence has ended or been skipped
 |                                                |      (drawn here for its position only: r2 is not conquered in this frame)
 |   ===== FOREST (region 2, placeholder) =====   |   clear once the Green Vale's sequence and r2's fog clear have played
 |           ,------------------.                 |
 |           | Beat Twin Hills  |                 |   T: the hint tag, above a tapped locked node
 |           `--------v---------'                 |      (names the current node, gv-04)
 |               (o) gv-05                        |   Locked: dim, nameless
 |                               (@) gv-04        |   @ = current node, gold pulse
 |                               Twin Hills       |
 |   ===== GREEN VALE (region 1) =====            |   conquered: blue and gold
 |            [#] gv-03                           |   [#] = Beaten: blue banner
 |             ***  Crossroads                    |   *** = held stars (UAT-2)
 |  [#] gv-02                                     |
 |   ***  The Ford                                |
 |                                                |
 |        [#] gv-01 ((outline))                   |   outline = the node the player came from
 |         ***  First Field                       |   (names: Campaign Level Data placeholders)
 |                                    no-node     |
 |                                  [COLLECTION◆] |   C: Collection (UAT-2), hit 568-704 x 1128-1264
 +------------------------------------------------+ 1280
```

The level names, region 2's name and the node positions in the wireframe are placeholders. Real positions come from the level data: the Green Vale's three nodes sit in its area and gv-04 and gv-05 in region 2's (Campaign Level Data rule 12, decided 2026-12-02). On a fresh map region 2 is fog and draws neither node.

### Layout Zones

| Zone | Area (logical px, inside the safe area) | Contents | Rule |
|---|---|---|---|
| **M: Map** | The full frame, 720 × 1,280 | The map image, regions, fog, nodes, the "More to come" mark | Letterboxed or pillarboxed on screens that aren't 9:16; never scrolls or zooms |
| **S: Settings corner** | Top-right; button hit area x 608–704, y 16–112 | Settings button (Vertical Slice) | **No node centre** at x ≥ 552 and y ≤ 168 (the hit area plus 56 px, so a node's 48 px tap radius and an 8 px gap stay clear) |
| **C: Collection corner** | Bottom-right; button hit area x 568–704, y 1,128–1,264 | Collection button and its mark (UAT-2) | **No node centre** at x ≥ 512 and y ≥ 1,072. Reserved from UAT-1, so UAT-2 needs no node moved |
| **T: Hint tag** | Its pointer tip sits 72 px above the tapped node's centre, with its body above that. Pointer and body are 68 px tall together (a 12 px pointer and a 56 px body: one 30 px line with 13 px of padding above and below), so its top edge is 140 px above the centre. It flips below, mirrored (pointer tip 72 px below the centre, bottom edge 140 px below), when its top edge would leave the safe area or any part of it would enter zone S (decided 2026-12-02, user) | The locked-node hint | Kept 16 px inside the frame edges horizontally and clear of zones S and C |
| **Q: Sequence layer** | The full frame, above everything | The conquest sequence and the fog clear | Only in Celebrating and Clearing; zones S and C are hidden then |

### Component Inventory

| Component | Zone | Type | Content | Interactive | Pattern |
|---|---|---|---|---|---|
| Map image | M | Static art | The whole campaign; region areas | No | — |
| Fog shape | M | Art overlay per region | Flat cool fog over `fog_shape`, no detail | No (a tap does nothing) | — |
| "More to come" mark | M | Art and text, at the region's `banner_anchor` | The mark plus one strings line. Drawn only when every region that has levels is Conquered, on the first region with no levels after the last of them, and only once that region's sequence has ended or been skipped (GDD rule 13) | No | New: *inert marker* |
| Level node | M | Tap target | Art 80 px across; tap circle 96 px across, centred on `node` with no `keep_hit_lift`; node centres at least 104 px apart. Locked: dim, nameless. Unlocked: lit, named. Beaten: blue banner, named | Yes, in Idle | New: *map node* |
| Node name tag | M | Text label | Parchment tag in Ink Brown, 24 px type (provisional), in a fixed box 180 px wide and 2 lines tall (30 px line height, a data value, provisional: 60 px), centred on the node. Its top edge is 68 px below the node's centre: the art's bottom edge (40 px), a 4 px gap, the 20 px held-star row and a 4 px gap. The offset is the same in UAT-1, when the star row is empty, so no tag moves when stars ship (decided 2026-11-29) | No (the tap circle only) | — |
| Held stars (UAT-2) | M | 3 icons, 20 px each | Win, time and clean, in a fixed order, in a 20 px row between the node art and its name tag: 4 px below the art, 4 px above the tag. The row's space is reserved from UAT-1 and stays empty until UAT-2 | No | Shared with the Win overlay's star row |
| Current-node pulse | M | Animated ring | Accent gold, scales 1.0 → 1.15 → 1.0 over 1.2 s, repeating | No | New: *attention pulse* |
| Highlight outline | M | Steady ring | 4 px Info White ring with a dark edge, around the node art | No | — |
| Lock hint tag | T | Transient tag | "Beat [current name] first" on parchment (the current node's name, GDD rule 8), one line, at most 440 px wide and 68 px tall with its pointer (zone T) | No (taps pass through to the map) | New: *pointer tag* |
| Settings button | S | Icon button | 72 px art, 96 px hit; dark wood frame with a gear | Yes, in Idle (Vertical Slice) | Frame UI button |
| Collection button | C | Icon button | 120 px art, 136 px hit; wood medallion with a crest and the "Collection" label | Yes, in Idle (UAT-2) | Frame UI button |
| Collection mark | C | Badge | A 28 px diamond-gem shape at the button's top-right, Heraldic Gold edge. Shape, not colour alone | No | New: *attention badge* |
| Conquest sequence | Q | Full-screen moment | Region splash, banners sweeping in, the region name; from UAT-2 the diamond line, drawn when `conquest_reward(region)` is 1 or more, read when the sequence starts (World Map GDD rule 6, 2026-11-29) | A tap skips it | — |
| Fog clear | Q | Full-screen moment | The next region's fog lifting; its nodes appear dim, the first one lighting last | A tap skips it | — |

All the sizes above are data (a `world_map` UI data file, GDD rule 14), not code. The five new patterns are flagged for the interaction pattern library. The 104 px node spacing, the two no-node corners and the fixed name-tag box (its 30 px line height included, as data) are this spec's input to Campaign Level Data bound B5 (B5c–B5e, adopted 2026-11-29; its Open Question 8 is closed). The keys B5 reads from the `world_map` file, with their baselines (registered in `design/registry/entities.yaml`, added 2026-11-29): `node_min_spacing` 104; `settings_no_node_x_min` 552 and `settings_no_node_y_max` 168; `collection_no_node_x_min` 512 and `collection_no_node_y_min` 1,072; `node_art_size` 80; `star_row_height` 20; `tag_top_offset` 68; `tag_width` 180; `tag_lines` 2; `tag_line_height` 30. The four corner keys are stored, and are changed with the button hit areas they follow. World Map GDD rule 14 does not list these keys yet (Campaign Level Data edit 14).

### Information Hierarchy

| Rank | Information | How it reads | Always visible? |
|---|---|---|---|
| 1 | The current node, the next fight | Accent-gold pulse, the only motion on the map at rest | Yes, while any level is unbeaten |
| 2 | What changed since the last visit | A new blue banner, a node lit, the steady outline on the node the player came from | Yes |
| 3 | Owned territory against fog | Blue and gold on conquered regions; flat cool fog elsewhere; the "More to come" mark | Yes |
| 4 | Node details | The name on Unlocked and Beaten nodes; held stars under the banner (UAT-2) | Yes |
| 5 | Secondary controls | The Collection button and its mark (UAT-2); the Settings button (Vertical Slice) | In Idle only: not during a sequence, nor while a pending sequence waits under a message box |
| 6 | Why a node is locked | The "Beat [current name] first" tag | Only after a tap, for `hint_time` |

Rank 1 is the only element that moves while the map is at rest, so the eye goes there first. No counters appear on the map: the wallet lives on the Collection screen.

---

## States & Variants

### Screen states (World Map GDD, States and Transitions)

| State | What the player sees | Input |
|---|---|---|
| **Deriving** | Nothing distinct. It takes under a frame and happens behind Screen Flow's fading transition cover. If a message box is open or waiting to show (Screen Flow's `message_pending()`) and a region is pending, the map waits here under the box, drawn with the waiting region Open (see the note under this table) and without the Settings and Collection buttons, which are drawn only in Idle (GDD rule 6) | Nodes ignored |
| **Celebrating** | Zone Q: the conquest sequence for region R. Zones S and C hidden | A tap skips to the final frame |
| **Clearing** | Zone Q: `region_after(R)`'s fog lifting; its nodes appear dim, the first lighting last. Zones S and C hidden | A tap skips to the end |
| **Idle** | The map at rest: one pulse, one outline, buttons shown | Full |
| Idle + **hint** | The lock hint tag shows over the tapped Locked node for `hint_time`, and the node shakes once | Full; a tap elsewhere works at once, and a new locked tap moves the tag and restarts its timer |

**A region waiting for its celebration** (Conquered, not yet celebrated) is drawn **Open**, with all its nodes showing Beaten banners. The conquered paint (blue and gold across the area) arrives with its sequence, so the payoff isn't spent before the sequence plays (GDD rule 6, decided 2026-11-29). A region after it that is waiting for its fog clear stays fogged (GDD rule 7).

### Progress variants

| Variant | Trigger | What the map shows |
|---|---|---|
| **Fresh** (empty state) | No results | gv-01 lit and named, pulsing, with the outline stacked on it; gv-02 and gv-03 dim and nameless; r2–r5 plain fog (gv-04 and gv-05 are not drawn under r2's fog); no "More to come" |
| **Mid-region** | Some levels beaten | Banners on the beaten nodes; the pulse on the next one; the outline on the node the player came from |
| **Region conquered** | Every level in the region beaten and celebrated | The region painted blue and gold, banners on every node. After the Green Vale, region 2's fog has cleared and the pulse is on gv-04. After region 2, the last region with levels in the UAT builds, there is **no pulse anywhere** (no current node), and "More to come" on r3 answers "what next?" |
| **All beaten** (later builds) | Every level beaten | No pulse; the outline on the last node touched. Every node is replayable |
| **Replay** | Tap a Beaten node | Same as Unlocked: it opens the level. The node keeps its banner whatever the result |
| **Dropped level** (shipped build) | A level failed to load | No node is drawn for it; `next` skips it. If the dropped level is the region's first, the lowest loaded level counts as first (GDD F1, F2) |
| **Edited file** | A Beaten level whose `prev` is unbeaten | Drawn Beaten and tappable; nothing is repaired |

### Build variants

| Build | What's added |
|---|---|
| **UAT-1** | No buttons. Zones S and C are empty, but nodes keep out of them |
| **UAT-2** | Collection button, with the mark when `collection_badge()` is yes; held stars under banners, on Beaten nodes only (0–3; each slot takes the Win overlay's look at 20 px: a held goal filled, a goal not held as an outline, and the `time` slot of a level with no `time` goal as the crossed socket, never an outline: `design/ux/menus.md`, decided 2026-11-29); the diamond line in the conquest sequence when `conquest_reward(region)` ≥ 1 |
| **Vertical Slice** | Settings button |

### Error, loading and platform variants

| Variant | Trigger | What changes |
|---|---|---|
| **Message over the map** | "Could not be saved" (Save rule 14), or a level that failed to load (Screen Flow rule 11) | A Screen Flow message box over the map. Map input is blocked until it closes; a pending sequence starts on the frame the last such box has closed (`message_pending()` false; GDD rule 6), and until then the two buttons are not drawn (they are drawn only in Idle) |
| **Loading** | — | None of its own. Everything is drawn behind the transition cover, so the map never shows a spinner or a partly drawn state |
| **Nothing playable** | No level survived campaign load | The map is never shown: Screen Flow shows the load-failure message over the Title instead |
| **Not 9:16** | Taller or wider screens | The map is letterboxed or pillarboxed with a Deep Wood fill; buttons anchor to the safe area. The tap circles scale with the map but never drop below 96 logical px |
| **Desktop (mouse)** | PC playtesting | The same states. No hover states, because nothing may rely on hover. A click is a tap |

---

## Interaction Map

Inputs covered: touch (primary) and mouse (desktop playtesting). No gamepad and no keyboard navigation; Esc acts as Back, and Back is ignored on the map. No control on the map takes keyboard focus, so Enter, Space and Tab do nothing (Touch & Mouse Input rule 11).

| Component | Action | Touch | Mouse | Immediate feedback | Outcome |
|---|---|---|---|---|---|
| Unlocked or Beaten node | Tap | Press inside the 96 px circle, release inside it | Left click | On press: the game-wide press look (the bevel, a 2 px dip and a 0.95 scale, over `press_time`; `design/ux/interaction-patterns.md` G12). On release: it springs back | `set_map_position(level)`, then Screen Flow opens the level. Spec dependency: none, the Level is the table |
| Locked node | Tap | Same | Same | One shake (±6 px, 0.25 s, never stacked) and the hint tag | Idle; the hint shows for `hint_time` |
| Any node | Press, slide off, release outside its circle | — | — | The press dip is undone | Nothing (a cancelled tap) |
| Fog, "More to come", the map art, the name tags | Tap | Any | Any | None | Nothing |
| Hint tag | Tap | Passes through to whatever is under it | Same | — | As for what is under it |
| Conquest sequence, fog clear | Tap anywhere | **Press** skips; the same touch's release is consumed | Left button down | Jumps to the final frame | The rest of the GDD rule 6 / 11 chain. The consumed release means a skip can never land on a node that has just become live. The skip works from the sequence's first press, with no guard time: intentional (decided 2026-12-02, user), unlike the Collection's reveal, which ignores taps for `reveal_min_time` |
| Collection button (UAT-2) | Tap | Press and release inside its 136 px area | Left click | Press: the game-wide press look (Light Wood bevel, a 2 px dip and a 0.95 scale, over `press_time`) | Screen Flow → Collection. Spec dependency: `design/ux/collection.md` |
| Settings button (VS) | Tap | Same, 96 px area | Same | Same | Screen Flow → Settings overlay. Spec dependency: `design/ux/settings.md` (not yet written) |
| Phone Back, Esc | Press | — | Esc | None | Ignored (Screen Flow rule 6) |
| Right mouse button | Click | — | Right click | None | Ignored. Right click cuts ropes only on the table |
| Multi-touch | A second finger while the first is down | Ignored | — | — | Only the first touch counts |
| Anywhere | Scroll wheel | — | Wheel | None | Ignored; the map never scrolls or zooms |
| Any node | Long press | Held press, released inside the circle | Held click | The press dip stays while held | Same as a tap; released outside the circle, the tap is cancelled |

**Haptics:** none in UAT-1. Mobile Platform Integration (Vertical Slice) may add a light tick on a node tap.

---

## Data Requirements

| Data | Source system | Read / Write | Notes |
|---|---|---|---|
| Regions, levels, order, names, `next()` | Campaign Level Data | Read | Loaded levels only |
| `node`, `fog_shape`, `banner_anchor` | Campaign Level Data (fields the World Map GDD defines) | Read | Content data |
| Per-level `beaten` | Save & Progress | Read | Node states are derived on every open, never stored (GDD rule 2) |
| Celebrated-region set | Save & Progress | Read; written via `record_region_conquered` + `flush()` | GDD rule 6 |
| Stored map position | Save & Progress | Read; written via `set_map_position` | On a return: deferred until Idle, or reported with the first conquest record, before its `flush()`, when a region is pending, so one write carries both (GDD rules 6 and 9; 2026-12-02) |
| "Where from" level id | Screen Flow (return payload) | Read | Sets the highlight from the first frame |
| `held_stars` per level (UAT-2) | Stars & Rewards | Read | 0–3 |
| `conquest_reward(region)` (UAT-2) | Stars & Rewards | Read, when the sequence starts | Draws the diamond line when ≥ 1 |
| `score_conquest(region)` (UAT-2) | Stars & Rewards | Write (a call) | Called immediately before the record |
| `collection_badge()` (UAT-2) | Collection & Upgrade Screens | Read on each map show, and right after each conquest record | GDD rule 6, Collection rule 15 |
| Hint and "More to come" text | UAT-1 strings data file | Read | — |
| Sizes, timings, pulse and outline styles | `world_map` UI data file | Read | GDD rule 14; F4 timings |

Nothing on the map is real-time: it reads its data on open and after each record it makes. The screen owns no game state. Its only state is which sequence is playing, which is gone when the map is left. **Wiring (UAT-2):** World Map calls `score_conquest(region)` immediately before `record_region_conquered(region)`, then `flush()` (Stars & Rewards rule 7; its Open Question 7 closed 2026-11-26, no ADR needed).

---

## Events Fired

| Player action or moment | Event fired | Payload | Persistent state? |
|---|---|---|---|
| Tap an Unlocked or Beaten node | `node_tapped` | level id, node state (Unlocked or Beaten) | **Yes:** `set_map_position(level)` (Save) |
| Tap a Locked node | `node_locked_tapped` | level id, current level id | No |
| The conquest sequence ends or is skipped | `region_conquered_shown` | region id, skipped (bool), diamonds shown (UAT-2) | **Yes:** `score_conquest` (UAT-2, Stars & Rewards), then `record_region_conquered`, the deferred `set_map_position(level)` if this visit is a return from a level and it has not been reported yet, and `flush()` (Save): one write (GDD rules 6 and 9). When a fog clear follows, these calls are made after it |
| The fog clear ends or is skipped | `fog_cleared` | region id, skipped (bool) | No (the record above follows it) |
| The map reaches Idle after a return from a level | none of its own | — | **Yes** when no region was pending: the deferred `set_map_position(level)` (GDD rule 9). **No** after a conquest: the position went into the record's write |
| Collection or Settings tap | none from this screen | — | Screen Flow's own events |
| Tap on fog, art or a name tag; Back; Esc | none, on purpose | — | No |

Every write flagged **Yes** is defined by the GDD (rules 6 and 9). The spec adds no write of its own. These four events feed Audio and Feedback & Juice. The `skipped` flag is the only extra data, and it answers a playtest question: do testers skip the conquest sequence?

---

## Transitions & Animations

| Moment | Animation | Duration (data) |
|---|---|---|
| **Enter** the map | Screen Flow's transition cover fades out over the map, which is fully drawn underneath | `cover_fade` (Screen Flow) |
| **Exit** to a Level or the Collection | The cover fades in; input is ignored while it does (Screen Flow rule 4) | `cover_fade` |
| Overlay over the map (Settings, message box) | Screen Flow's overlay fade; the map stays drawn and frozen beneath | `overlay_fade` (Screen Flow) |
| Current node | Accent-gold ring, scale 1.0 → 1.15 → 1.0, ease in-out, repeating | 1.2 s per cycle |
| Highlight outline | Steady, no motion | — |
| Locked tap | Shake ±6 px, 3 swings; the hint tag fades in 0.1 s and out 0.2 s | 0.25 s shake; `hint_time` |
| Node and button press | The game-wide press look: the bevel, a 2 px dip and a 0.95 scale; springs back on release or cancel | `press_time` (Menus & Screens) |
| Conquest sequence | The region splash fades in; banners sweep across the region left to right; the region name banner drops in; from UAT-2, the diamonds fly to the region's `banner_anchor` with the amount line; the conquered paint washes across the region | `celebration_time` (3.0 s) |
| Fog clear | Fog rolls back from the conquered region's side; the nodes appear dim, the first one lights and starts pulsing last | `fog_clear_time` (1.5 s) |
| Collection mark appears | Pops in with one scale bounce, then stays still (no loop, so the pulse remains the only motion at rest) | 0.3 s |

**Reduced motion** (Accessibility, Alpha; a data flag from day one): the pulse becomes a steady gold glow, the shake becomes one brief brightening of the node's edge, the press look keeps its bevel only (no dip, no scale), the conquest sequence crossfades between its first and last frames instead of sweeping, the fog clear crossfades from the fogged region to its cleared state over `fog_clear_time` with no roll-back (its nodes dim and the first one lit on the last frame), and the Collection mark fades in over 0.3 s with no scale bounce. Nothing on this screen flashes more than 3 times a second.

---

## Input Method Completeness Checklist

Keyboard and gamepad are not supported (Platform Target), so their blocks are dropped. Esc is still defined: it is ignored on the map, as Back is.

**Mouse** (desktop playtesting)
- [x] Hover states: none, by design (no hover-only interactions; States, Desktop row)
- [x] Hit targets: nodes 96 px, Settings 96 px, Collection 136 px, all at or above the 96 px touch minimum (Touch I1)
- [x] Right-click: ignored (Interaction Map)
- [x] Scroll wheel: ignored; the map never scrolls or zooms (Interaction Map)

**Touch**
- [x] All touch targets at least 96 logical px on the short side (Touch I1): the smallest is 96 px
- [x] Swipe gestures don't conflict with system swipes: the map uses no swipes, and the system Back swipe is ignored like Back
- [x] Every action works one-handed in portrait. The Green Vale's three nodes sit in the lower third and region 2's two in the middle band, none above y 500 (provisional until the map art; checked in the art pass), and Collection is at the thumb. Top-of-map reach for regions 3–5 is Open Question 7
- [x] Long-press: none. A held press released inside the circle is a tap, and released outside it is cancelled (Interaction Map)

---

## Accessibility

The committed tier is **Basic, with extras** (`design/accessibility-requirements.md`, decided by the user, 2026-12-02). This spec meets that document's requirements as follows (V1–V3, V7–V9, M1, M2, P1); where the two differ, that document wins:

- **Text contrast:** Ink Brown `#3B2A20` on Parchment `#E6D6B0` is about **9.5:1** (AA needs 4.5:1). Every map text sits on a parchment tag, never straight on the art.
- **Type size:** every string is laid out at 24 logical px or larger (about 12 dp on a 360 dp-wide phone); only a string that would overflow its box may shrink, down to `min_font_px` (18), before it truncates with an ellipsis ("…"), and a string drawn below 24 px is a defect (the game-wide text rule, decided 2026-11-29). Provisional until art bible §7.
- **Never colour alone:** every node state also differs by shape. Locked is dim with no name tag; Unlocked is lit with a name; Beaten carries a banner. The current node's ring moves while the highlight's is steady. In reduced motion, the current node's steady glow gets **four short rays** so it still differs from the highlight's plain ring. The Collection mark is a diamond-gem shape. The held stars are told apart by position and their own marks (Stars & Rewards).
- **Motion:** the reduced-motion fallbacks are under Transitions & Animations; nothing flashes more than 3 times a second.
- **Screen reader:** each node exposes a name, "[level name], [Locked / Unlocked / Beaten], [n] stars", and each button its label, for the platform screen reader. Wiring uses Godot's AccessKit support (4.5+, per `docs/engine-reference/godot/VERSION.md`) and belongs to Accessibility (Alpha). Locked nodes are announced by number ("Level 4, Locked") because they show no name.
- **Touch:** every target is at least 96 px (about 9 mm), and targets never overlap (104 px spacing and the no-node zones).

---

## Localization Considerations

All text comes from the strings data file, with **30% room** (the project rule in Menus & Screens and Level HUD). Elements where 40% expansion could break the layout are marked **HIGH PRIORITY**:

| Element | Limit | Rule | Priority |
|---|---|---|---|
| Node name tag | A fixed box 180 px wide and 2 lines at 24 px type (30 px line height: 60 px), top edge 68 px below the node's centre | Laid out at 24 px and wraps to 2 lines. A name that still overflows shrinks to `min_font_px` (18) at the smallest, then truncates with an ellipsis, and is reported (the game-wide text rule, decided 2026-11-29); the box never grows, so B5e's fixed box holds. A name drawn below 24 px is a defect fixed in the strings pass (the loader does not measure text). Campaign Level Data B5e warns in development when two levels' tag boxes overlap: node centres less than 180 px apart across and less than 60 px apart down | **HIGH**: two nodes at the 104 px minimum spacing overlap their tags unless they are at least 60 px apart vertically |
| Lock hint "Beat [current name] first" | 1 line, at most 440 px | One whole-sentence string with a `{current}` placeholder (the current level's name, GDD rule 8 / F3), never pieced together, so word order can change. Laid out at 24 px on one line; a string that overflows the 440 px shrinks to `min_font_px` (18) at the smallest, then truncates with an ellipsis and is reported (the game-wide text rule, decided 2026-11-29) | **HIGH** |
| Collection button label | 136 px wide, 1 line | Laid out at 24 px; a string that overflows shrinks to `min_font_px` (18) at the smallest, then truncates with an ellipsis (the game-wide text rule, decided 2026-11-29) | **HIGH** |
| "More to come" mark | At most 300 px, 2 lines | Lettered inside the mark's art panel | Medium |
| Region name in the conquest sequence | At most 600 px, 1 line | Banner art stretches horizontally | Medium |
| Diamond amount (UAT-2) | Up to 4 digits | Locale-aware number formatting | Low |

No dates and no right-to-left layout work in the UAT builds. RTL would mirror the button corners, which belongs to Localization after UAT.

---

## Acceptance Criteria

Evidence: **[UI]** items need a retained screenshot in `production/qa/evidence/`, on the minimum phone in portrait.

- [ ] **Performance:** with 50 levels of test data, the map's derive-and-draw takes under 16 ms on the minimum phone (the figure is provisional until Technical Setup names that phone), so the map is fully drawn before the transition cover fades and never shows a partly drawn frame.
- [ ] **Navigation:** tapping an Unlocked node opens that level after one cover fade. From that level, Quit → Yes returns to the map with that node outlined from the first visible frame.
- [ ] **Navigation (UAT-2):** the Collection button opens the Collection, and its Back returns to the map. Back and Esc on the map do nothing.
- [ ] **Empty state [UI]:** a fresh profile shows gv-01 lit, named, pulsing and outlined; gv-02 and gv-03 dim with no names; r2–r5 as plain fog with no nodes; no "More to come"; no buttons in UAT-1.
- [ ] **Core purpose [UI]:** after beating gv-02 and returning, within 1 s of the cover clearing, gv-02 shows a banner and the outline, gv-03 is lit, named and pulsing, and nothing else on the map moves.
- [ ] **Locked tap:** with gv-01 beaten (so gv-02, The Ford, is the current node), tapping gv-03 shakes it once and shows "Beat The Ford first" above it for 2.0 s; a tap on gv-02 during that time opens gv-02 at once. A tap on region 2's fog, where gv-04 will appear, does nothing.
- [ ] **Hint placement:** a Locked node with its centre within 140 px of the safe area's top shows its hint below it, fully on screen and clear of the Settings corner.
- [ ] **Conquest [UI]:** beating gv-03 returns to the map and plays the Green Vale's sequence, then region 2's fog clear. A tap 0.5 s in jumps to the sequence's final frame, a second tap ends the clear, and neither opens a node; afterwards gv is painted blue and gold, r2 is clear with gv-04 lit, named and pulsing and gv-05 dim, and no "More to come" shows. Beating gv-05 plays region 2's sequence with no fog clear; afterwards gv and r2 are painted, nothing pulses, and "More to come" shows on r3 only. The Settings and Collection buttons are not drawn while either plays.
- [ ] **Diamond line (UAT-2) [UI]:** the first conquest of gv shows a diamond line with the amount `conquest_reward(gv)` returns. A replayed sequence (app killed before the record) shows it again, and the wallet gains it only once.
- [ ] **Collection mark (UAT-2) [UI]:** with an affordable, unseen race, the button shows the gem mark right after the conquest record, and it does not loop. With none, there is no mark.
- [ ] **Error state:** with Save set to fail its next write, the "could not be saved" box appears over the map only after the sequence (and its fog clear) has ended, and map input is blocked until Continue.
- [ ] **Touch size:** every node tap circle measures at least 96 logical px across and none overlap; tapping 46 px from a node's centre opens it, and tapping 50 px away does not.
- [ ] **Name tags [UI]:** every tag's top edge is 68 px below its node's centre in both the UAT-1 and the UAT-2 build; in UAT-2 the held stars sit in the 20 px row between the art and the tag; no two tags overlap on the shipped map, and Campaign Level Data B5e reports no warning for the shipped data.
- [ ] **Accessibility [UI]:** in a greyscale screenshot, Locked, Unlocked, Beaten, current and highlighted nodes can each be told apart. With reduced motion on, nothing on the map moves at rest and the current node shows its four rays.
- [ ] **Aspect:** on a 19.5:9 phone the map is letterboxed with Deep Wood and the button corners sit inside the safe area, with nothing cut off.

---

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | No player journey map: author one from `.claude/docs/templates/player-journey.md` to confirm the arrival moods above | ux-designer, user | Before `/ux-review` |
| 2 | Closed (2026-12-02, user): the tier is Basic, with extras; `design/accessibility-requirements.md` | — | — |
| 3 | Art bible §7 (type, iconography) isn't written: the 24 px type and the ring styles are provisional | art-director | Before the UAT-1 build |
| 4 | Closed (2026-11-29): no start panel; a node tap opens the level (World Map GDD rule 8). The rival-race request moved to World Map GDD Open Question 7 | — | — |
| 5 | Closed (2026-11-29): the World Map GDD now states the Collection button hides during sequences and that a waiting region is drawn Open (rule 6, AC19) | — | — |
| 6 | Closed (2026-11-29): Campaign Level Data B5 adopts the 104 px spacing, the no-node zones and the name-tag overlap warning as B5c–B5e, with a fixed tag box (180 px × 2 lines, top edge 68 px below the node's centre). The region-area check left the loader for the art pass | — | — |
| 7 | One-handed reach for nodes near the top once regions 3–5 have levels (with GDD OQ5, readability of a fixed map). Region 2's two nodes are placed in the middle band (the Touch checklist, 2026-12-02) | game-designer | Before region 3 content |
| 8 | Linked spec not yet written: `design/ux/settings.md`. `design/ux/collection.md` and `design/ux/menus.md` exist; the held-star icons are shared with the Win overlay's star row (`design/ux/menus.md`) | ux-designer | Pre-Production |
| 9 | Five new patterns for the interaction pattern library: map node, attention pulse, pointer tag, attention badge, inert marker | ux-designer (`/ux-design patterns`) | Pre-Production |
