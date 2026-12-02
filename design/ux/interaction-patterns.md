# Interaction Pattern Library

> **Status**: Draft (written 2026-12-02 from the four approved UX specs; standards decided by the user 2026-12-02)
> **Author**: user + ux-designer
> **Last Updated**: 2026-12-02
> **Version**: 1.1
> **Engine**: Godot 4.7
> **UI Framework**: Godot Control nodes
> **Related Documents**:
> - `design/art/art-bible.md` — §3 UI shape grammar, §4 UI palette and colourblind safety (§7, type and iconography, is not written yet)
> - `design/accessibility-requirements.md` — not written yet; no accessibility tier is committed (see Open Questions)
> - `design/ux/world-map.md`, `design/ux/level-hud.md`, `design/ux/menus.md`, `design/ux/collection.md` — the four screen specs these patterns were extracted from
> - `design/gdd/menus-screens.md`, `design/gdd/touch-mouse-input.md`, `design/gdd/screen-flow-scene-manager.md` — the rules the patterns rest on
> - `design/registry/entities.yaml` — the named values cited here
>
> **Template**: Interaction Pattern Library

> **Why this document exists**: Every UI screen spec should be able to say
> "uses Button (Primary) pattern" rather than re-specifying press states,
> timing, Back behaviour and screen-reader names from scratch. This library is
> the single source of truth for reusable interaction behaviours. When a screen
> spec references a pattern name, the programmer looks it up here. When the
> behaviour changes, it changes here and applies everywhere.
>
> This is a living document. Patterns are added as new screens are designed.
> Do not design a new interaction without checking here first.
>
> **Status definitions**:
> - **Draft**: Interaction specified but not yet implemented or validated
> - **Stable**: Implemented, tested, and validated in at least one shipped screen
> - **Deprecated**: Being phased out; do not use in new screens

---

## Overview

This library holds 37 patterns, all **Draft** (nothing is implemented yet). Every one was extracted from the four UX specs and the GDDs behind them; nothing here is a new design. Where two specs describe the same pattern differently, the library does not pick: the difference is listed under **Inconsistencies found** in Gaps & Patterns Needed, with spec and line, for its owner to settle. The eleven found in version 1.0 were settled by the user on 2026-12-02; they stay in that table, marked Resolved, and the entries below carry the decisions.

The game has two UI registers (art bible §3). **Frame UI** (menus, overlays, map, Collection, transition cover) is dark wood, parchment panels with rolled edges and rune dividers. **Table HUD** (the Level screen) is flat Ink tags with clipped corners and no ornament. A pattern belongs to one register; do not mix them on one element.

### Game-Wide Rules

These apply to every pattern below and are not repeated in each entry.

| # | Rule | Source |
|---|---|---|
| G1 | **Frame.** Everything lays out in a portrait frame of 720 × 1,280 logical px, inside the display's safe area. Off 9:16 the frame is letterboxed or pillarboxed with a Deep Wood fill; dims, the transition cover and the reveal cover the bars too. Nothing scrolls or zooms unless its pattern says so | Menus & Screens rule 11; Touch & Mouse Input rule 2 |
| G2 | **Text size.** Every string is laid out at 24 px or larger. A box laid out for more than one line wraps first. A string that still overflows shrinks, to `min_font_px` (18) at the lowest, and then truncates, always ending in an ellipsis ("…") (decided 2026-12-02, user). A string drawn below 24 px is a defect to fix in the text or the layout, and is reported (decided by the user, 2026-11-29) | `menus-screens.md` Timings table; `menus.md` Accessibility |
| G3 | **Touch size.** Every touch target is at least 96 logical px on its short side (about 9 mm), and targets do not overlap | Touch & Mouse Input I1 |
| G4 | **No hover-only interaction.** Touch is the primary input, so nothing may be learned or done only by hovering. There are no tooltips, and no control has a mouse-hover effect of any kind: hover never carries information (decided 2026-12-02, user) | `menus-screens.md` edge cases |
| G5 | **UI controls take the press first.** A press inside a UI control's rectangle belongs to that control and never starts a table gesture, whatever a keep's touch radius is | Touch & Mouse Input rule 3 |
| G6 | **One pointer.** The first press is the active pointer; a second finger is ignored while it is down. Right mouse button and scroll wheel are ignored outside the Level, except the wheel on the Collection's scroll column | Touch & Mouse Input rule 1 |
| G7 | **Inputs supported.** Touch (primary) and mouse (desktop playtesting). No gamepad and no keyboard navigation, so no pattern has a keyboard-focus state. Esc is Back; P is the Pause button. The Level has a keyboard fallback for desktop and tests only | Touch & Mouse Input rules 11, 12 |
| G8 | **Colour is never the only cue.** Every state also differs by shape, position, an icon or text. Crimson is never used on a frame or a button; a short balance is greyed, never red | Art bible §4; Collection GDD |
| G9 | **Reduced motion.** A data flag from day one (Accessibility, Alpha). Each pattern states its fallback. Nothing flashes more than 3 times a second | The four specs, Transitions |
| G10 | **Screen reader.** Each interactive element and each state-carrying element exposes a name. Wiring uses Godot's AccessKit support (4.5+, `docs/engine-reference/godot/VERSION.md`) and belongs to Accessibility (Alpha) | The four specs, Accessibility |
| G11 | **Text and numbers come from data.** Every string comes from the strings data file with 30% room; sentences with a placeholder are one whole string, never pieced together. Every size and timing is a data value, never hardcoded | Menus & Screens rules 10, 13 |
| G12 | **One press look.** Every Frame UI control that can be pressed (buttons, icon buttons, Map Nodes, Race Cards) shows the same press look on the press frame, over `press_time`: the Light Wood bevel, a 2 px dip and a scale to 0.95. It is undone on release, cancel or slide-off. Back shows it on the control it stands for. Under reduced motion: the bevel only, no dip and no scale. A greyed Priced Button shows no press look (Disabled-Button Nudge) | Decided 2026-12-02 (user); `press_time` is Menus & Screens' |

Contrast pairs used by the patterns (computed in `menus.md` and `level-hud.md` from the art bible's hex values): Ink Brown on Parchment about 9.5:1; Ink Brown on Parchment Shade about 6.3:1; Info White on a Royal Blue button about 5.4:1; Info White on Dark Wood about 10.7:1; Info White on an Ink tag about 16:1 (above 10:1 at 85% opacity over snow). Text never sits straight on art, a splash or a dim: it always has a plate, tag or panel.

### How to Use This Library

**If you are designing a screen**: Browse the Pattern Catalog Index below before
inventing new interactions. When a pattern fits, reference it by name in the
screen spec (for example "the confirm button uses Button (Primary)"). When
none fits, propose a new one and document it here alongside or before the
screen spec that introduces it.

**If you are implementing a screen**: When a screen spec says "use [PatternName]
pattern," find it in this document for the complete specification. The
accessibility line of each entry is not negotiable.

**If you are reviewing a screen spec**: Verify that all interactive elements
reference a pattern from this library or include their own full interaction
specification. "Standard button" or "the usual way" is not a valid reference.

**If you are updating a pattern**: Changing a pattern affects every screen that
uses it. Before changing, audit all usages (search the screen specs for the
pattern name), get approval from the ux-designer, and update this document
before or with any implementation change.

---

## Pattern Catalog

Patterns are grouped by where they live: shared input and navigation rules, Frame UI controls, modal layers, World Map, Collection, rewards, and the Table HUD. "Also called" lists the name a spec's component inventory uses, so a search for either finds the entry.

### Pattern Catalog Index

> Add a row here every time a new pattern is added to this document.
> The "Used In" column is the usages audit trail.

| # | Pattern Name | Category | Description | Used In (Screens) | Also called | Status |
|---|---|---|---|---|---|---|
| 1 | Tap | Input | Press inside, release inside; a slide-off cancels | All | — | Draft |
| 2 | Back / Esc | Navigation | What the phone's Back and Esc do on each screen | All | — | Draft |
| 3 | Input Lock | Navigation | Input ignored during a transition or overlay fade | All | — | Draft |
| 4 | Skip Tap | Input | A press ends a timed moment; its release is consumed | World Map, Win, Collection | — | Draft |
| 5 | Button (Primary) | Input | The way forward. Royal Blue, gold edge | Title, Pause, Win, Lose, Confirmation, Message, Collection | Frame UI button | Draft |
| 6 | Button (Secondary) | Input | Alternative action. Dark Wood slab | Pause, Win, Lose, Confirmation, Message | Frame UI button | Draft |
| 7 | Icon Button (Frame) | Input | Icon-only wood control | World Map, Title, Pause, Collection | Frame UI button | Draft |
| 8 | Priced Button | Input | A button that carries its price; greyed when short | Collection | priced button, shortfall line | Draft |
| 9 | Disabled-Button Nudge | Feedback | A tap on a greyed button nudges its "N more" line | Collection | greyed tap | Draft |
| 10 | Table HUD Button | Input | The one control on the Level: Pause | Level HUD | — | Draft |
| 11 | Modal Panel | Modal | Dimmed, centred parchment panel that blocks what is beneath | Pause, Win, Lose, Confirmation, Message | — | Draft |
| 12 | Confirmation Box | Modal | Yes / No with the safe answer as default | Pause, Title, Collection | safe-default confirmation | Draft |
| 13 | Message Box | Modal | One text, Continue | Any screen without an overlay | — | Draft |
| 14 | Result Overlay | Modal | Win and Lose panels over the frozen table | Level | — | Draft |
| 15 | Transition Cover | Navigation | Full-display cover hiding every screen change | All | — | Draft |
| 16 | Map Node | Game-Specific | A level on the map: Locked, Unlocked, Beaten | World Map | — | Draft |
| 17 | Attention Pulse | Feedback | The one moving ring that says "next" | World Map | current-node pulse | Draft |
| 18 | Pointer Tag | Feedback | Transient tag pointing at what was tapped | World Map | lock hint tag | Draft |
| 19 | Attention Badge | Feedback | A still mark on a button: something new is inside | World Map | Collection mark | Draft |
| 20 | Inert Marker | Data Display | Art and text that takes no input | World Map | "More to come" mark | Draft |
| 21 | Race Card | Input | Selectable card; selecting never buys or leads | Collection | selectable card | Draft |
| 22 | Scroll Row with Peek | Layout | Sideways row cued by a peeking card and chevron; the scroll column | Collection | card row with peek | Draft |
| 23 | Unit Card | Data Display | One unit: figure, stats, pips, one action slot | Collection | — | Draft |
| 24 | Wallet Counter | Data Display | Currency icon and full balance | Collection | — | Draft |
| 25 | Stat Bar / Stat Icons | Data Display | Speed as a bar, strength as icons, no words | Collection | — | Draft |
| 26 | Level Pips | Data Display | Filled and empty places for a card's level | Collection | — | Draft |
| 27 | Payoff Reveal | Feedback | Full-screen splash after an unlock | Collection | reveal splash | Draft |
| 28 | Star Row | Data Display | Three goal stars in four looks | Win, World Map | held stars | Draft |
| 29 | Count-Up Line | Feedback | A reward number rising to its total | Win | gold count-up | Draft |
| 30 | Table Tag | Data Display | Flat Ink tag with clipped corners | Level HUD | plaque, title tag | Draft |
| 31 | Slot Row | Data Display | Rune sockets, lit or empty, per rope slot | Level HUD | slot runes | Draft |
| 32 | Drag Preview | Feedback | Preview rope, target ring, refusal cross | Level HUD | — | Draft |
| 33 | Swipe Trail | Feedback | Fading trail behind a cut swipe | Level HUD | — | Draft |
| 34 | Float Text | Feedback | Short text rising from a keep | Level HUD | "+N", capture word | Draft |
| 35 | Ghost Gesture | Onboarding | A looping ghost drag that teaches the first tie | Level HUD | Armed ghost | Draft |
| 36 | Tug Bar | Data Display | Three-segment strength bar, never eased | Level HUD | strength bar | Draft |
| 37 | Message Strip | Feedback | One-line message at the bottom of the Level | Level HUD | — | Draft |

---

## Patterns

Each entry gives: where it is used, anatomy, states, behaviour and timing, input, accessibility, and do / don't. Timings cite the registry name (`design/registry/entities.yaml`) where one exists; a raw number means no registry name exists yet (see Gaps). Game-wide rules G1–G12 apply to every entry.

### Shared Input and Navigation Patterns

---

#### Tap

**Category**: Input
**Status**: Draft
**Used In**: every interactive element. `world-map.md` Interaction Map; `menus.md` Interaction Map; `level-hud.md` Interaction Map (Pause button); `collection.md` Interaction Map.

**Anatomy**: a hit area (at least 96 px on its short side, G3) around the art. The hit area may be larger than the art, never smaller.

**Behaviour**:

| Action | Result |
|---|---|
| Press inside, release inside | The press state shows on the press frame; the action is sent on release, on that frame |
| Press inside, slide off, release outside | The press state is undone; nothing is sent (a cancelled tap) |
| Held press, released inside | The press state stays while held; the same as one tap. There is no long-press action and no hold-to-repeat anywhere |
| Two controls pressed on the same frame | One press state; Screen Flow's first request wins |
| Second finger while one is down | Ignored (G6) |
| Press during an Input Lock | Nothing, and no press state |

**Input**: touch: as above. Mouse: left click is a tap; right click and wheel are ignored outside the Level (G6).

**Accessibility**: 96 px minimum; the slide-off cancel is the undo for a mis-press, so it must work on every tappable element.

**Do**: send the action on release. **Don't**: act on press (the exception is Skip Tap), add a long-press meaning, or give any element a double-tap meaning.

---

#### Back / Esc

**Category**: Navigation
**Status**: Draft
**Used In**: all screens. Screen Flow & Scene Manager rule 6 (authority); `menus.md` Interaction Map; `world-map.md` Interaction Map; `collection.md` Interaction Map; `level-hud.md` Interaction Map.

**Behaviour**: Back is the Android Back button, the iOS back swipe, and Esc on a computer. It has the same weight as tapping the on-screen control it stands for, with no extra delay.

| Where | Back does | Visible control that does the same |
|---|---|---|
| Title, World Map | Ignored | — |
| Level, no overlay, `pause_allowed` true | Opens Pause | Pause button |
| Level in Ending (`pause_allowed` false) | Ignored | — |
| Pause | Resume (P also resumes) | Resume |
| Win, Lose | World Map | World Map |
| Confirmation Box | No | No |
| Message Box | Continue | Continue |
| Settings (Vertical Slice) | Closes it | Close |
| Collection, Browsing | World Map | Back control |
| Collection, Revealing | Ignored for `reveal_min_time`, then ends the reveal; never leaves the screen | — (a tap does the same) |
| During any transition or overlay fade | Ignored | — |

When Back stands for a button, that button shows its press state (`menus.md` Interaction Map; `collection.md` Interaction Map). On the Level, Back shows the Pause button's press state too, as it opens Pause (decided 2026-12-02, user).

**Accessibility**: every screen or overlay with a Back action shows a visible control that does the same thing, so nothing depends on the phone's Back (Menus & Screens rule 9, AC16). iOS has no Back button: reach for a top-left Back control is `collection.md` Open Question 7.

**Do**: define Back for every new screen in its spec and add a row here. **Don't**: use Back for a destructive answer, or let Back leave a screen during a timed moment.

---

#### Input Lock

**Category**: Navigation
**Status**: Draft
**Used In**: all screens. Screen Flow rule 4; Touch & Mouse Input rule 10; `menus.md` States (Opening, Closing); `collection.md` Interaction Map.

**Behaviour**: one transition at a time. While a screen change (`cover_fade` each way) or an overlay's open or close fade (`overlay_fade`) runs, all input is ignored and further requests are rejected. Buttons are drawn but a press does nothing and shows no press state. Input returns on the frame the fade ends. A pointer already down when the lock lifts is ignored until it is released, so a finger held through a transition cannot act on the next screen. The lock also cancels any table gesture in progress, and it holds through the Level's Ending.

**States**: Locked / Unlocked. There is no visual for the lock itself: no spinner, no greyed controls.

**Accessibility**: the lock lasts at most `overlay_fade` or two `cover_fade`s; a double tap never fires twice. No disabled look is shown, so nothing reads as broken.

**Do**: rely on the lock instead of debouncing each button. **Don't**: show a disabled style during a fade, or queue a press made during the lock.

---

#### Skip Tap

**Category**: Input
**Status**: Draft
**Used In**: World Map conquest sequence and fog clear (`world-map.md` Interaction Map); Win overlay star fill and gold count (`menus.md` Interaction Map, Transitions); Collection reveal (`collection.md` Interaction Map).

**Behaviour**: a **press** (not a release) anywhere in the skip area jumps the moment to its final frame on that frame. The same touch's release is consumed, so the skip can never land on a control that has just become live underneath. Nothing else happens: the skip sends no request.

| Use | Skip area | When a press counts | After the skip |
|---|---|---|---|
| Conquest sequence, fog clear | The whole frame | From the first press, with no guard time. Intentional (decided 2026-12-02, user): only the reveal has a guard, because it follows the tap on Yes | The final frame; the rest of the chain runs |
| Win fill and count | Anywhere outside the overlay's buttons | From the frame the overlay fade ends | All new stars full, the gold line in its final form. Buttons act throughout and never wait |
| Payoff Reveal | The whole display | After `reveal_min_time` | The reveal fades to the screen |

**Input**: touch press; mouse left button down. Back skips only the reveal (Back / Esc).

**Accessibility**: a skippable moment never withholds anything: its result is on screen or already saved before it plays. No "tap to continue" text is drawn (decided 2026-11-29 for the reveal). With reduced motion the Win overlay draws its final state from the first frame, so there is nothing to skip.

**Do**: consume the release. **Don't**: make a moment the player must wait through, or let the skip press also press a button.

---

### Frame UI Controls

---

#### Button (Primary)

**Category**: Input
**Status**: Draft
**Used In**: Start (Title), Resume (Pause), Next level (Win), Retry (Lose), No (Confirmation Box), Continue (Message Box): `menus.md` Component Inventory and layouts. Unlock, Lead, Upgrade when enabled: `collection.md` Component Inventory. Menus & Screens rule 9.

**When to Use**: the way forward, or the safe answer. At most one per panel or card. **When NOT to Use**: a destructive answer (Yes is never primary), or a second action on the same panel.

**Anatomy**: a wood slab with a Royal Blue `#2B59D9` face, a Heraldic Gold edge and a raised double border; an Info White label at 32 px. Full-width size 520 × 96; Start is 400 × 120; the boxes' buttons (Yes, No, Continue, Delete progress) are 480 × 96. The hit area is the art, never under 96 × 96, with at least 16 px between hit areas (20 in a vertical stack).

**States**:

| State | Visual | Notes |
|---|---|---|
| Default | As above. Nothing pulses or glows at rest | — |
| Pressed | The press look (G12): Light Wood bevel, a 2 px dip and a 0.95 scale, on the press frame, held at least `press_time` | Shown even if a transition starts on the same frame |
| Hover (mouse) | None: no hover effect (G4) | — |
| Disabled | Not a state of this pattern. A button that cannot act is hidden (Next level) or becomes the greyed slab of Priced Button | — |
| Locked (fade) | Drawn as Default; a press shows nothing | Input Lock |
| Hidden | Its slot stays as plain parchment; other buttons never move into it | Win overlay, F2 |

**Behaviour and timing**: Tap. The request goes to Screen Flow on release, on that frame.

**Input**: touch, mouse left click. Back shows this button's press state where it stands for it (Back / Esc).

**Accessibility**: differs from Secondary by the gold edge and the raised double border, not only blue against wood (greyscale check, `menus.md` AC). Label contrast about 5.4:1. Retry needs 3:1 or better against the Lose card face (Menus AC15). Reduced motion: the bevel change stays; the 2 px dip and the 0.95 scale are removed (G12). Screen reader: the label.

**Do**: keep the same button in the same place on every panel of its kind. **Don't**: use Crimson, animate it at rest, or put a destructive action on it.

---

#### Button (Secondary)

**Category**: Input
**Status**: Draft
**Used In**: Restart, Quit (Pause), World Map (Win, Lose), Yes (Confirmation Box), Delete progress (Message Box): `menus.md` Component Inventory.

**When to Use**: an alternative, a way out, or the destructive answer. **When NOT to Use**: the action the panel exists for.

**Anatomy**: a Dark Wood `#4A3226` slab with a Light Wood bevel, no gold edge; an Info White label at 32 px. Sizes, gaps and hit areas as Button (Primary).

**States**: as Button (Primary): Default; Pressed (the press look, G12, at least `press_time`); no hover effect (G4); no Disabled state; Locked during a fade.

**Behaviour, input**: as Button (Primary).

**Accessibility**: label contrast about 10.7:1. Told from Primary by shape (flat edge against the raised gold double border). A destructive Secondary is never the default, and never sits where the thumb was for the button that led to it: on a Confirmation Box, No takes that place and Yes starts 20 px below it. Screen reader: the label.

**Lone World Map**: when Next level is hidden, World Map keeps this style (decided 2026-12-02; `menus.md` Open Question 7, closed). A button never changes style with what is beside it.

**Do**: say what will be lost in the text beside a destructive Secondary. **Don't**: make it brighter than the Primary beside it.

---

#### Icon Button (Frame)

**Category**: Input
**Status**: Draft
**Used In**: Settings button (Vertical Slice) on the World Map, Title and Pause: `world-map.md` Component Inventory, `menus.md` Component Inventory. Collection button (UAT-2): `world-map.md` Component Inventory. Back control: `collection.md` Component Inventory.

**Anatomy**:

| Button | Art | Hit area | Look |
|---|---|---|---|
| Settings | 72 px | 96 × 96 | Dark wood frame with a gear |
| Back control | 72 px | 96 × 96 | A left chevron on a Dark Wood slab (secondary) |
| Collection | 120 px | 136 × 136 | Wood medallion with a crest and the "Collection" label; may carry an Attention Badge |

**States**: Default; Pressed (the press look, G12); no hover effect (G4); Hidden (the World Map's two buttons are drawn only in Idle: not during a sequence, nor while a pending sequence waits under a Message Box). No Disabled state.

**Behaviour and timing**: Tap; `press_time`.

**Accessibility**: an icon alone is allowed only for the three shapes above; the Collection button also carries its word. Screen reader: "Settings", "Back", "Collection". Corner buttons reserve a no-node zone on the map so no other target overlaps them (`world-map.md` Layout Zones).

**Do**: keep each in its fixed corner on every screen that has it. **Don't**: add a new icon-only button without a screen-reader name and a shape that survives greyscale.

---

#### Priced Button

**Category**: Input
**Status**: Draft
**Used In**: Unlock (race panel) and Upgrade (unit card): `collection.md` Component Inventory, Race panel variants, Unit card variants.

**When to Use**: any control that spends a currency. The price sits on the control that buys (Currencies & Economy).

**Anatomy**: a button 240 × 96 (Unlock) or 200 × 96 (Upgrade): the label at 28 px over the currency icon and the price at 24 px. Under or beside it, a one-line **shortfall line** at 24 px ("N more"), empty when the price can be paid.

**States**:

| State | Visual | Shortfall line |
|---|---|---|
| Enabled | Button (Primary) | Empty |
| Pressed | Button (Primary) press state, `press_time` | Empty |
| Greyed (short) | A flat Parchment Shade slab, Ink Brown text, no gold edge, no raised border; the price stays readable. Never red | "N more" |
| Locked after a buy | Looks Enabled; ignores taps for `upgrade_lock_time`. No disabled look during the lock | — |
| No button | The slot holds something else: empty, "Leading" with the banner, the "Max" plaque, or a locked line | Its own text ("Not available yet", etc.) |

**Behaviour**: Tap. Upgrade calls once per tap, with the result drawn in the frame of the tap. Unlock opens the Confirmation Box first: the irreversible diamond purchase is two taps in two different places. A refused purchase shows no error box and nothing red: the slot is redrawn from its state, which now says why. A tap on the greyed state is Disabled-Button Nudge.

**Accessibility**: greyed differs from enabled by shape and edge, plus the shortfall line, not colour alone. Greyed text contrast about 6.3:1. Coin against cut gem tells the currency by shape. Screen reader: the label and price; when greyed, "[N] more needed". Full amounts with a thousands separator, never abbreviated.

**Do**: always say how much is missing. **Don't**: hide the price when short, pulse or glow a buy button (never a sales look), or add hold-to-repeat.

---

#### Disabled-Button Nudge

**Category**: Feedback
**Status**: Draft
**Used In**: a tap on a greyed Unlock or Upgrade: `collection.md` Interaction Map and Transitions (decided 2026-11-29, user).

**Behaviour and timing**: the greyed button shows **no press state**. Its "N more" line brightens and scales 1.0 → 1.08 → 1.0 once, over 0.2 s (no registry name). Nothing is called and the balance is unchanged. The event `short_tapped` is raised for playtest analysis.

**States**: At rest (the line is always visible, so the shortfall is known before the tap) / Nudging.

**Input**: touch tap, mouse left click, on the greyed button's normal hit area.

**Accessibility**: the nudge acknowledges the tap and puts the eye on the reason. It is not a shake and not red, so it never reads as a punishment. Reduced motion: a brightening with no scale. The reason is already in text, so the nudge carries no information of its own.

**Do**: use it wherever a control is visible but cannot act and its reason is on screen. **Don't**: use it without a visible reason line, stack repeats, play an error sound, or open an error box.

---

#### Table HUD Button

**Category**: Input
**Status**: Draft
**Used In**: the Pause button, the only control on the Level: `level-hud.md` Layout Zones (K), Component Inventory, Interaction Map.

**Anatomy**: a 64 px Ink tag with clipped corners and a two-bar Info White glyph, in a 96 × 96 hit area in the top-right corner (x 616–712, y 0–96). Table HUD register: no wood, no bevel.

**States**:

| State | Visual |
|---|---|
| Default | As above |
| Pressed | The tag's edge turns Info White for `press_time` |
| Hover (mouse) | None, by design |
| Hidden | Not drawn from the deciding step (Ending) onward; appears and hides with no fade |
| Hidden under an overlay | Not drawn while Pause, a Confirmation Box or a Message Box is up over the Level; shown again on Resume (`menus.md` HUD-clear rule; decided 2026-12-02, user) |

**Behaviour**: Tap raises `pause_pressed`; Screen Flow opens Pause. A press inside the square always goes to Pause, never to a keep, even when Accessibility's larger touch radius overlaps it (G5). A press that slides off never starts a table gesture. The corner is exempt from the top band's shrink, and no keep's touch circle may intersect it (check H2).

**Input**: touch, mouse left click. Back, Esc and P also pause; the app going to the background pauses too.

**Accessibility**: out of thumb reach on purpose (no accidental pause); the phone's Back covers it. Glyph contrast about 16:1. Screen reader: "Pause".

**Do**: keep the Level to this one control. **Don't**: add a second HUD button without an H2 check: the reserved mute slot fails it on gv-04 (`level-hud.md` Open Question 9).

---

### Modal Layer Patterns

---

#### Modal Panel

**Category**: Modal
**Status**: Draft
**Used In**: Pause, Win, Lose, Confirmation Box, Message Box: `menus.md` Shared rules for every panel, Presentation states, Component Inventory.

**Anatomy**: one dim over the whole display (letterbox bars included), and a parchment panel with rolled edges, centred both ways (the Confirmation Box is centred across and placed by its No button), at most `panel_max_w` wide (boxes 560), with 40 px inner padding and a rune divider above its buttons. Dims: Deep Wood about 45% (Pause, boxes), amber about 45% (Win), slate about 60% (Lose). One dim layer only.

**States**:

| State | Visual | Input |
|---|---|---|
| Opening | Dim and panel fade in together; the panel scales 0.96 → 1.0 over `overlay_fade`. No bounce, no overshoot | Input Lock |
| Open | Steady | Full, from the frame the fade ends |
| Closing | The pressed button keeps its press state for `press_time`; panel and dim fade out over `overlay_fade` | Input Lock |
| Panel swap | Pause ↔ Confirmation, Message ↔ Confirmation: the dim holds steady; only the panels fade out and in, `overlay_fade` each | Input Lock |

**Behaviour**: blocks everything beneath; the match does not advance while any overlay is open. **A tap on the dim, the panel, its text or its art does nothing: no overlay closes on an outside tap.** Over the Level the panel obeys the HUD-clear rule, so the strength bar row and the message strip stay readable under the dim. On a 9:16 display the panel lies inside y 116 to 1,204: the HUD's band edges (y 100 and y 1,220) plus a 16 px gap. This is one rule, stated the same way in `menus.md` and `level-hud.md` (decided 2026-12-02, user). Opening or closing an overlay moves no HUD element.

**Input**: only the panel's buttons, and Back as the button it stands for.

**Accessibility**: text never sits on the dim. Reduced motion: fade with no scale. Screen reader: the header or text is announced on opening, and reading stays inside the open overlay. One question per panel.

**Do**: reserve a slot's height in every build so buttons never move. **Don't**: close on an outside tap, stack two dims, or draw a Message Box over another overlay.

---

#### Confirmation Box

**Category**: Modal
**Status**: Draft
**Used In**: Quit and Restart (over the Level, in place of Pause), Delete progress (over the Title in UAT-1), Unlock (over the Collection, UAT-2): `menus.md` Confirmation box; `collection.md` Interaction Map. Menus & Screens rule 6; Screen Flow UI Requirements.

**Anatomy**: a Modal Panel 560 wide whose height follows its text (2 to 8 lines of 36 px at 28 px, left-aligned). **No** above, Button (Primary), the default. **Yes** 20 px below it, Button (Secondary). Both 480 × 96. The two never swap places. **Placement** (decided 2026-12-02, user): No takes the rows of the button that opened the box, so the box is not centred down the frame; the text sits above No and the box grows upward. Across, the box is centred and shifts sideways only as far as needed for No to cover the opener (Unlock: 64 px right), never closer than 16 px to the frame's edge. Yes starts 20 px below the opener's bottom edge, so it is never under it. Coordinates per cause: `menus.md` Confirmation box.

**States**: Modal Panel's Opening, Open, Closing. Long text: the box grows upward to at most 8 lines; No and Yes do not move.

**Behaviour**: Yes sends the cause's request, once. No, Back and Esc close the box and return to what was beneath (Pause, the Message Box, the Collection) with nothing changed. Nothing destructive is ever one tap away, and a repeated tap on the button that opened the box answers No (or lands on the panel), never Yes. For Unlock, a refusal after Yes closes the box and redraws the panel, with no error box.

**Input**: Tap on Yes or No; Back / Esc = No.

**Accessibility**: the safe answer is told by position (always the upper button, where the opener was), by its heavier border, and by being Back, not only by colour. Every destructive text says what is lost. Screen reader: the text on opening, then "Yes", "No".

**Do**: one question per box, with the consequence in the text. **Don't**: make Yes primary or default, swap the order, put Yes on the opener's rows, or add a third button.

---

#### Message Box

**Category**: Modal
**Status**: Draft
**Used In**: Save & Progress' messages and the load-failure error, over the Title, World Map or Collection: `menus.md` Message box; `world-map.md` Error variants; `collection.md` Error variants. Menus & Screens rule 7.

**Anatomy**: a Modal Panel 560 wide; text of 1 to 6 lines at 28 px; **Continue** (Button (Primary), full width) always the upper button. The newer-version message alone adds **Delete progress** (Button (Secondary)) 20 px below it.

**States**: Modal Panel's states. Queue: several messages show one after another, each a full close and open, so the player sees the text changed.

**Behaviour**: Continue or Back closes it and shows what is beneath, or the next waiting message. Delete progress opens the Confirmation Box; No returns to this box. A message raised during the Level's Ending, a transition, or while another overlay is open waits, and shows over the next screen that has no overlay. It waits behind an open Confirmation Box, and shows before a Payoff Reveal starts. Input beneath is blocked until it closes.

**Input**: Tap; Back / Esc = Continue.

**Accessibility**: Continue is in the same place in every message. Screen reader: the text on opening.

**Do**: use it for things the player must know and can do nothing about but continue. **Don't**: use it for a refused purchase or a refused tie (those redraw state or use the Message Strip), and never draw it over another overlay.

---

#### Result Overlay

**Category**: Modal
**Status**: Draft
**Used In**: Win and Lose over the frozen Level: `menus.md` Win, Lose, Win overlay variants, Transitions. Menus & Screens rules 4, 5.

**Anatomy**: a Modal Panel 600 wide with a one-line header (40 px), the time line, fixed slots, a rune divider, and two buttons in fixed rows: a Button (Primary) above (Next level, Retry) and World Map (Button (Secondary)) below. Win adds the Star Row slot and the reward slot with its Count-Up Line (UAT-2), under an amber dim. Lose is a short weathered card with a furled blue banner under a slate dim: a header, one number, two buttons; no best time, no stars, no gold.

**States**: Modal Panel's states, plus on Win a **reveal** from the frame the fade ends (Star Row fill, then Count-Up Line). Variants: slots empty in UAT-1; Next level hidden on a region's last level or when the next level is locked (World Map stays in its own lower row).

**Behaviour and timing**: the buttons act from the frame the overlay fade ends and **never wait** for the fill or the count. A Skip Tap outside the buttons ends the reveal. Buttons never move: not between builds, not with the number of reward lines, not during the fill. The overlay reads its data once, when it opens.

**Input**: Tap on its buttons; Back / Esc = World Map.

**Accessibility**: Win and Lose differ by header, layout and art, not only amber against slate. No timer the player must beat. Reduced motion: the final state is drawn from the first frame. Screen reader: the header on opening; the time line as "Time 1 minute 30.5 seconds, best 1 minute 12 seconds".

**Do**: make the way forward the brightest thing on the card. **Don't**: hold the buttons for an animation, shame a loss (no accent gold, no missed-star display on Lose), or let a lone button jump to another button's row.

---

#### Transition Cover

**Category**: Navigation
**Status**: Draft
**Used In**: every screen change: `menus.md` Transition cover, Transitions; `world-map.md`, `level-hud.md`, `collection.md` Transitions (Enter, Exit). Menus & Screens rule 8; Screen Flow Game Feel.

**Anatomy**: one full-display panel, letterbox bars included: Deep Wood `#2E1F18` with a parchment and rune motif. Never black or white. No text, no spinner, no progress bar in UAT-1. No interactive part.

**States**: Fading in (`cover_fade`) / Opaque (held while the next screen is prepared) / Fading out (`cover_fade`). Input Lock throughout.

**Behaviour**: the new screen is fully drawn beneath before the cover fades out, so no screen ever shows a spinner or a partly drawn frame. This is the only loading state in the game. A load that fails returns the cover to the previous screen, where a Message Box shows.

**Accessibility**: the fade stays in reduced motion: it is a brightness change, not motion, and not a flash. A cover held long enough to notice is a performance defect of the screen being loaded, not a reason to add a spinner (`menus.md` Open Question 9).

**Do**: draw everything behind the cover. **Don't**: give a screen its own loading state, or put text on the cover.

---

### World Map Patterns

---

#### Map Node

**Category**: Game-Specific
**Status**: Draft
**Used In**: every level on the map: `world-map.md` Component Inventory, Interaction Map, Transitions.

**Anatomy**: art `node_art_size` across, in a tap circle 96 px across centred on the node; centres at least `node_min_spacing` apart. Under the art: a 20 px Star Row (UAT-2; the space is reserved from UAT-1), then a parchment name tag in Ink Brown in a fixed box (180 px wide, 2 lines). May carry the Attention Pulse (the current node) and a steady highlight outline (the node the player came from: a 4 px Info White ring with a dark edge).

**States**:

| State | Visual | Tap |
|---|---|---|
| Locked | Dim, no name tag | One shake (±6 px, 3 swings, 0.25 s, never stacked) and a Pointer Tag for `hint_time` |
| Unlocked | Lit, named | Opens the level |
| Beaten | Blue banner, named | Opens the level (replay); keeps its banner whatever the result |
| Pressed | The press look (G12), over `press_time`; undone on release or cancel | — |
| Not interactive | Outside Idle (a sequence playing, a Message Box open) nodes ignore input | — |
| Not drawn | A level that failed to load has no node | — |

**Behaviour**: Tap. An open tap stores the map position, then Screen Flow opens the level; there is no start panel. A tap elsewhere works at once while a hint shows. Fog, the map art and name tags take no input.

**Input**: touch, mouse left click. Back is ignored on the map. No hover state.

**Accessibility**: every state differs by shape (dim and nameless; lit and named; banner), not colour. The current node's ring moves while the highlight's is steady. Reduced motion: the press look keeps its bevel only (G12), and the shake becomes one brief brightening of the node's edge. Screen reader: "[level name], [Locked / Unlocked / Beaten], [n] stars"; a Locked node is announced by number ("Level 4, Locked") because it shows no name.

**Do**: keep tap circles at 96 px even when the map is scaled down. **Don't**: place a node centre in a corner button's no-node zone, or answer a locked tap with an error sound or a box.

---

#### Attention Pulse

**Category**: Feedback
**Status**: Draft
**Used In**: the current node: `world-map.md` Component Inventory, Information Hierarchy, Transitions.

**Anatomy**: an Accent Gold ring around the node art.

**States**: Pulsing (scale 1.0 → 1.15 → 1.0, ease in-out, 1.2 s per cycle, repeating; no registry name) / Absent (no current node: a conquered region in UAT-1, or every level beaten).

**Behaviour**: it is the **only motion on the screen at rest**, so the eye goes there first. At most one per screen. Not interactive: the tap belongs to the node.

**Accessibility**: reduced motion: a steady gold glow with **four short rays**, so it still differs by shape from the highlight's plain ring. Slower than 3 flashes a second by a wide margin. No screen-reader name of its own (the node's state carries it).

**Do**: use it for the single next thing to do. **Don't**: add a second looping animation to a screen that has one, or use it on a buy button.

---

#### Pointer Tag

**Category**: Feedback
**Status**: Draft
**Used In**: the lock hint on a tapped Locked node: `world-map.md` Layout Zones (T), Component Inventory, Interaction Map.

**Anatomy**: a parchment tag with Ink Brown text, at most 440 px wide, with a pointer to the element it explains. It floats 72 px above the tapped node's centre, flips below when its top would leave the safe area or enter the Settings corner, and stays 16 px inside the frame edges.

**States**: Hidden / Shown for `hint_time` (fades in 0.1 s, out 0.2 s) / Moved (a new locked tap moves the tag and restarts its timer).

**Behaviour**: at most one at a time. **Taps pass through it** to whatever is beneath, so it never blocks the next action.

**Input**: none of its own. It needs no dismissal.

**Accessibility**: text on parchment, about 9.5:1. One whole-sentence string with a `{current}` placeholder ("Beat [current name] first"). It appears only after a tap, never on hover (G4). The text is one line and follows G2 on overflow. Screen reader: announced once when it appears.

**Do**: say what to do next, not only "locked". **Don't**: make it a tap target, show two at once, or use it for information that must stay on screen.

---

#### Attention Badge

**Category**: Feedback
**Status**: Draft
**Used In**: the Collection mark on the World Map's Collection button (UAT-2): `world-map.md` Component Inventory, Transitions.

**Anatomy**: a 28 px diamond-gem shape with a Heraldic Gold edge at the button's top-right.

**States**: Hidden (`collection_badge()` is no) / Appearing (pops in with one scale bounce over 0.3 s, no registry name) / Shown (still).

**Behaviour**: read on each map show and right after each conquest record. It does **not loop**, so the Attention Pulse stays the only motion at rest. Not interactive: the tap belongs to the button. It clears when the Collection is opened (the seen list is memory only, so it returns after a restart: `collection.md` Open Question 4).

**Accessibility**: a shape, not colour alone. No number on it. Screen reader: folded into the button's name (for example "Collection, something new"); the wording is not set in the specs (see Gaps).

**Do**: use one badge shape for "something new inside". **Don't**: loop it, stack counts on it, or badge more than one button per screen.

---

#### Inert Marker

**Category**: Data Display
**Status**: Draft
**Used In**: the "More to come" mark on the next fogged region: `world-map.md` Component Inventory, Interaction Map.

**Anatomy**: art plus one strings line (at most 300 px, 2 lines), lettered inside the mark's own art panel, at the region's `banner_anchor`.

**States**: Shown (once the previous region's sequence has ended or been skipped) / Hidden.

**Behaviour**: a tap does nothing: no press state, no sound, no event. It must not look like a button: no slab, no bevel, no gold edge.

**Accessibility**: text on its own plate. Screen reader: its text, as plain text, not as a button.

**Do**: use it to answer "what next?" where nothing can be done yet. **Don't**: give it any button-like shape, or any response to a tap.

---

### Collection Patterns

---

#### Race Card

**Category**: Input
**Status**: Draft
**Used In**: the race row: `collection.md` Layout Zones (R), Race card looks, Interaction Map.

**Anatomy**: a card 200 × 192 (the whole card is the hit area): a 96 px crest, the name on a parchment plate (24 px, 1 line), and a state row (padlock, gem icon and price when Locked). The leading banner (40 × 56) hangs over the top-left corner of the Active race.

**States**:

| State | Visual |
|---|---|
| Locked | Dimmed art (the crest still readable), padlock, gem icon and price. The name plate and price are not dimmed |
| Locked, no price | Dimmed, padlock only |
| Owned | Full colour, empty state row |
| Active | Full colour, the leading banner |
| Selected (exactly one, on top of any look) | A 4 px Info White outline with a dark edge, plus a 24 px pointer notch under the card pointing at the race panel |
| Pressed | The press look (G12), over `press_time`; bevel only under reduced motion |

**Behaviour**: Tap **selects and does nothing else**: nothing is saved or spent, and the led race does not change (only the Lead button does that). On release the outline and pointer move in that frame; the panel and unit cards swap with a 0.1 s crossfade and the scroll column returns to the top. A tap on the selected card only dips. In a scrolling row, a drag past the threshold cancels the press (Scroll Row with Peek).

**Input**: touch, mouse left click.

**Accessibility**: padlock (Locked), banner (Active), neither (Owned); selection by outline and notch. All survive greyscale. Screen reader: "[race], [Locked, [price] diamonds / Owned / Leading], [selected]".

**Do**: keep a card's place fixed when races are added (left-aligned from the margin). **Don't**: let selection buy, lead or save anything.

---

#### Scroll Row with Peek

**Category**: Layout
**Status**: Draft
**Used In**: the race row past `races_visible` cards, and the Collection's lower scroll column: `collection.md` Layout Zones, Component Inventory (race row, row chevron, scroll shade), Interaction Map. Not reachable in the UAT build (two races).

**Anatomy**: **Row**: cards left-aligned from the margin; when there are more than `races_visible`, the next card peeks 36 px past the last full one, with a small chevron at whichever edge has cards beyond it. **Column**: the race panel and unit cards scroll as one column when taller than the safe height, with a 24 px Deep Wood shade at the bottom edge while content lies below it.

**States**: Fits (no scroll, no chevron, no shade; a drag does nothing) / Overflows (peek, chevron or shade shown) / Scrolling / At an end (hard stop).

**Behaviour**: the content follows the finger, with a short glide on release and hard stops: no overscroll bounce. A drag of `drag_threshold` or more cancels any press under it and scrolls, so a drag that starts on a button never buys (the same threshold as a table drag; decided 2026-12-02, user). On opening, the row is scrolled so the selected card is fully in view. The column's offset returns to 0 when the selected race changes. The top bar and the row never scroll vertically.

**Input**: touch drag. Mouse: left-drag; the wheel scrolls the column only (the row scrolls by drag only). The chevron and shade take no input.

**Accessibility**: the peek and chevron are shape cues that more exists; nothing is revealed by hover. Reduced motion: the glide is removed. The row's drag starts 24 px from the screen edge; whether that clears the iOS edge swipe is `collection.md` Open Question 6.

**Do**: show part of the next item whenever content continues. **Don't**: page-snap, bounce, or hide the only copy of an action below the fold without a shade.

---

#### Unit Card

**Category**: Data Display
**Status**: Draft
**Used In**: three cards per race: `collection.md` Layout Zones (U), Unit card variants.

**Anatomy**: a wood-framed parchment card 672 × 212: the figure; unit name (bold) and tier name; Stat Bar / Stat Icons; Level Pips; the veteran mark with up to two veteran lines; and **one action slot** on the right that holds a Priced Button (Upgrade), a "Max" plaque, or a locked line, with a shortfall line under it.

**States**:

| State | Slot | Card |
|---|---|---|
| Upgradable, affordable | Upgrade, enabled | Full colour |
| Upgradable, short | Upgrade, greyed, "N more" | Full colour |
| Maxed | "Max" plaque (not a button) | No "Next level" line |
| Locked | "Unlock the [race name] to upgrade", or "Not available yet" | Dimmed, the figure still readable; pips show the level it would have |
| Just upgraded | The new pip fills on the frame of the tap; an Accent Gold flare sweeps the card once over `upgrade_flare_time`, steady, no bounce | — |

**Behaviour**: only the card's button is interactive; the figure, text, pips and plaque take no input. The same slot holds the action on every card.

**Accessibility**: one primary action per card. Reduced motion: the flare becomes a steady gold edge for the same time, with no sweep. Screen reader: "[unit], [tier], level [n] of 5, speed [percent], strength [n] of 3, [veteran lines]".

**Do**: update everything the upgrade changes in the frame of the tap. **Don't**: add an element without raising `unit_card_h` first (4 px of spare height), or make the card itself tappable.

---

#### Wallet Counter

**Category**: Data Display
**Status**: Draft
**Used In**: gold and diamonds in the Collection's top bar: `collection.md` Layout Zones (B), Component Inventory, Transitions. Not shown on the World Map (decided 2026-11-29).

**Anatomy**: a 32 px currency icon (coin; cut gem), an 8 px gap, and the full number right-aligned at 24 px in tabular digits, with a thousands separator, at most six digits.

**States**: At rest / After a spend: the number changes to its new value on that frame and falls plainly, with no flare and no count-down (a spend is not a gain).

**Behaviour**: redrawn only from `currency_changed`. A tap does nothing.

**Accessibility**: the two currencies differ by icon shape, not colour. Tabular digits so the width never jumps. Info White on Dark Wood, about 10.7:1. Screen reader: "[amount] gold" / "[amount] diamonds".

**Do**: show the full amount. **Don't**: abbreviate ("1.3K"), animate a spend, or make the counter a shop button.

---

#### Stat Bar / Stat Icons

**Category**: Data Display
**Status**: Draft
**Used In**: speed and strength on a Unit Card: `collection.md` Component Inventory, Layout decisions.

**Anatomy**: **Speed**: a 24 px icon (provisional: a marching boot) and a 120 × 12 bar filled to `speed_bar`. **Strength**: `strength_icons_max` places of 24 px; a filled place is a solid icon, an empty one a short dash. No word beside either (decided 2026-11-29, user).

**States**: static. They change only when the unit shown changes.

**Behaviour**: no input.

**Accessibility**: bar length and solid-against-dash are shape cues. Because no word is drawn, the screen-reader name is their only text: "speed [percent]", "strength [n] of 3". Whether players read them without words is a UAT-2 playtest question (`collection.md` Open Question 11); if not, the words are added and the card grows.

**Do**: use the same icon for the same stat everywhere. **Don't**: use colour to show better or worse.

---

#### Level Pips

**Category**: Data Display
**Status**: Draft
**Used In**: a Unit Card's level: `collection.md` Component Inventory, Unit card variants.

**Anatomy**: `card_level_max` places of 24 px with 6 px between. Filled: a solid shield shape. Empty: a socket outline.

**States**: Static / Filling: on an upgrade the new pip fills on the frame of the tap (the Unit Card's flare is the celebration, not the pip).

**Behaviour**: no input. A Locked card's pips show the level it would have.

**Accessibility**: solid against outline, not colour. Screen reader: "level [n] of 5", as part of the Unit Card's name.

**Do**: always draw every place, so the maximum is visible. **Don't**: replace them with a bare number.

---

#### Payoff Reveal

**Category**: Feedback
**Status**: Draft
**Used In**: after a race unlock: `collection.md` reveal wireframe, Screen states, Interaction Map, Transitions. Collection GDD rule 8; Screen Flow rule 6.

**Anatomy**: the full display, bars included, above everything: splash art in the Victory register, a 120 px crest, and the race's name at 48 px on a name plate. **No button, no counters, no "tap to continue" text.**

**States**:

| State | Visual | Input |
|---|---|---|
| Waiting | Not shown until the Confirmation Box has finished closing **and** no Message Box is open; a message raised on that frame shows first | — |
| Starting | The splash fades in over 0.2 s while the crest and name plate rise 24 px into place | Ignored for `reveal_min_time`, so the tap on Yes or a stray second tap cannot skip it |
| Playing | Steady, up to `reveal_time` in all | A Skip Tap or Back ends it |
| Ending | Fades out over 0.2 s to the screen, where the result is already drawn | The ending press's release is consumed |

**Behaviour**: ends on its own after `reveal_time`. Nothing is written while it plays (the unlock was saved before it started). If the app is backgrounded during it, it freezes on its frame and resumes from that frame on return, as the World Map's conquest sequence does; neither `reveal_time` nor `reveal_min_time` counts the time away (changed 2026-12-02). Back never leaves the screen during it.

**Accessibility**: it costs nothing to miss: the result is on the screen underneath. The 0.2 s fade is not a flash. Reduced motion: fades only, no rise. Screen reader: "[race] unlocked".

**Do**: keep splash for moments that reward (art bible Principle 3). **Don't**: gate anything behind it, cover it with a box, or play it behind one.

---

### Reward Patterns

---

#### Star Row

**Category**: Data Display
**Status**: Draft
**Used In**: the Win overlay at 88 px (`menus.md` Win, The four star looks, Transitions); the World Map's held stars at 20 px under each node (`world-map.md` Component Inventory). UAT-2.

**Anatomy**: three stars in the fixed order `win`, `time`, `clean`, each with its own goal mark. Position tells the goals apart, so a slot never closes up.

**States (the four looks)**:

| Look | Shape cue | Motion |
|---|---|---|
| new | Filled star with its goal mark, plus a ring of short rays that stays | Fills over `star_fill_time`; the only look that moves |
| held | Filled star with its goal mark, no rays | None; filled from the first frame |
| missed | Empty star outline with its goal mark in outline | None |
| unavailable | The slot keeps its place and shows a small empty rune socket crossed by one bar; no star outline | None |

**Behaviour and timing**: on the Win overlay, new stars start as empty sockets and fill in row order, one after another, the first starting on the frame the overlay fade ends: the k-th fills from T0 + (k − 1) × `star_fill_time`. A Skip Tap fills all at once. The fill uses Accent Gold; once full, a star settles to a colour that does not move. On the map the stars are static. On the map, on Beaten nodes only, each slot takes the same look at 20 px: a held goal filled, a goal not held as an outline, and the `time` slot of a level with no `time` goal as the crossed socket, never an outline. The row's slot is plain parchment in UAT-1 (no outline, no placeholder star).

**Input**: none.

**Accessibility**: the four looks differ by shape (rays, fill, outline, socket) and survive greyscale; the three goal marks must survive at 20 px. Reduced motion: final looks from the first frame. Screen reader: "[goal]: new / held / missed / not on this level".

**Do**: keep the order and positions fixed everywhere. **Don't**: draw an unavailable star as missed, close a gap, or add a fifth look.

---

#### Count-Up Line

**Category**: Feedback
**Status**: Draft
**Used In**: the gold line on the Win overlay (UAT-2): `menus.md` Win (reward slot), Transitions (The Win sequence).

**Anatomy**: one line at 28 px in a 44 px row, with the currency's icon at 32 px. The row's height is reserved, so nothing below it moves.

**States**: Waiting ("+0 gold") / Counting (the total only, in whole gold, easing out) / Final (the total; or the split form "+110 gold (100 stars + 10 win)" when both parts are above 0) / Absent (a total of 0 draws no line and nothing counts).

**Behaviour and timing**: the count starts when the last new star is full (at the overlay fade's end when none is new) and reaches the final value `gold_count_time` later, ending exactly on the total. While it counts, only the total is shown; the split appears when the count ends, so the line never shows a sum that does not add up. A Skip Tap jumps to Final. **The count is display only**: the gold is already in the wallet before the overlay opens, and the count must never be wired to the grant.

**Input**: none of its own.

**Accessibility**: the icon's shape tells the currency. Full amounts with a thousands separator. Reduced motion: the final form from the first frame. It never holds the buttons.

**Do**: count gains only. **Don't**: count down a spend (see Wallet Counter), or delay a button until the count ends.

---

### Table HUD Patterns

---

#### Table Tag

**Category**: Data Display
**Status**: Draft
**Used In**: the keep plaque, the title tag, the bar labels' tags, the message strip's tag: `level-hud.md` Component Inventory. Art bible §3 (Table HUD shape grammar), §4.

**Anatomy**: a flat Ink `#1A1216` tag at about 85% opacity with clipped corners and no ornament, carrying Info White text at 24 px or more. Only UI uses clipped corners, so a tag never reads as a figure. Owner colour appears only as data: on a plaque, on its edge only. The bar labels' tags are opaque Ink, because the owner's light colour is weaker text.

**States** (plaque): Default / Beat (the number scales 1.0 → 1.25 → 1.0 over `pop_time`) / Arrival (an edge flash in the arriving pawn's owner colour, `arrival_flash_time`; at most one flash start per keep per `keep_flash_gap`, 21 match steps, with a capture burst counted as a flash) / Captured (the edge recolours on that step) / At the cap (a glint sweep every `glint_period`, at most 25% brighter, never steady). The number itself never tweens: the value on screen is the value now.

**Behaviour**: **not interactive: touches pass through to the table beneath.** A tag is never drawn where it would cover a keep's touch circle (check H1). The title tag grows to `title_max_px`, then follows G2; one line.

**Accessibility**: about 16:1 on solid Ink and above 10:1 at 85% over snow. Reduced motion: no pop; the cap glint becomes a steady notch-shaped gold mark on the plaque's top edge. Edge flashes and capture bursts together are capped by `keep_flash_gap` (21 match steps, 0.35 s, per keep), so no keep flashes more than 3 times in any second (Level HUD GDD rule 7; decided 2026-12-02, user). Screen reader: the title tag exposes the level title; plaques are not read out one by one.

**Do**: keep tags flat and plain. **Don't**: make a tag tappable, fill it with owner colour, or ease a number.

---

#### Slot Row

**Category**: Data Display
**Status**: Draft
**Used In**: rope slots under each owned keep's plaque: `level-hud.md` Component Inventory, Transitions.

**Anatomy**: one diamond rune socket per rope slot (`max_ropes[level]`), `slot_spacing_px` apart, `slot_row_offset_px` below the plaque centre. Owned keeps only (the player's and the rival's); neutral keeps have none.

**States**: Empty (an outline socket in Ink: a rope waiting to be tied) / Lit (solid, in the owner's rope-rune colour: Heraldic Gold for the player, Crimson for the rival) while a rope is Active or Extending / Added (a new empty socket appears on the step the keep rises) / Removed (the socket vanishes on a level drop).

**Behaviour**: not interactive; touches pass through.

**Accessibility**: lit-solid against empty-outline is a shape cue, checked in greyscale. Owners are told apart by the keep's emblem and rope pattern, not the rune colour. No screen-reader name (a real-time table is not read out keep by keep).

**Do**: show capacity for both sides. **Don't**: use dots or numbers in place of the sockets, or draw them on neutral keeps.

---

#### Drag Preview

**Category**: Feedback
**Status**: Draft
**Used In**: the answer to a tie drag: `level-hud.md` Component Inventory (preview rope, target ring, refusal cross), Interaction Map. Touch & Mouse Input rule 6.

**Anatomy**: a **preview rope** in Info White from the origin keep to the finger; a **target ring** (4 px Info White with an Ink edge, 156 px across) on the resolved target's touch circle; a **refusal cross** (a UI Red X with a white edge in a parchment ring, 56 px) on the target, over a greyed preview. The refusal cross is the only X in the game.

**States**:

| State | Visual |
|---|---|
| No drag | Nothing |
| Dragging over empty space | The preview rope follows the finger |
| Over a legal target | The rope snaps to the resolved target and the ring appears on it (on the nearer keep when the line is blocked) |
| Over a refused target | The preview greys and the cross shows on the target, **before release** |
| Over the origin (`over_origin`) | No preview rope; a release ties nothing |
| Cancelled or released | Preview, ring and cross vanish on the next rendered frame |

**Behaviour and timing**: starts once the press has moved `drag_threshold`. Everything appears and vanishes with no fade, on the next rendered frame, in every match state including Armed. The preview always shows the rope a release would tie. On release over a refused target, the reason shows in the Message Strip (none for `self` and `blocked`).

**Input**: touch drag from an own keep; mouse left-drag. The keyboard fallback (desktop and tests) draws the same preview and ring; a selected origin with no target has no cue yet (`level-hud.md` Open Question 11).

**Accessibility**: refusal is told by the X shape, its white edge and parchment ring, the greyed rope, and the reason in text, never by red alone. The preview carries state, so it stays in reduced motion. A tap-then-tap way to tie is Accessibility's question.

**Do**: answer the touch before release. **Don't**: use an X anywhere else, or fade the preview in.

---

#### Swipe Trail

**Category**: Feedback
**Status**: Draft
**Used In**: a cut swipe: `level-hud.md` Component Inventory, Interaction Map. Touch & Mouse Input rule 7.

**Anatomy**: a thin Info White trail behind the pointer.

**States**: Hidden / Following (from a press on empty space, a rope, or a keep that is not the player's, once it has moved `drag_threshold`) / Fading (within 0.25 s, no registry name).

**Behaviour**: each rope the swipe crosses parts at the crossing point, sags and fades over `rope_fade_time` with a rune scatter. A rope is cut once per swipe. A cancel removes the trail on the next rendered frame.

**Input**: touch swipe. Mouse: right-drag (right click cuts by tap); a left press on a rope or empty space shows the once-per-launch hint "Right mouse cuts a rope" in the Message Strip.

**Accessibility**: Info White is the colour of the player's own touch (art bible §4). The trail is feedback only: the cut itself is shown by the rope parting. A swipe starts inside the table, clear of the system gesture edge.

**Do**: keep it thin and brief. **Don't**: leave it on screen, or use it for anything but a cut.

---

#### Float Text

**Category**: Feedback
**Status**: Draft
**Used In**: level-rise text, capture words and the beat's "+N": `level-hud.md` Component Inventory, Float text rules, Transient messages.

**Anatomy**: 24 px bold text with an Ink outline, at a keep.

| Kind | Text | Colour | Motion |
|---|---|---|---|
| Level rise | "Level L · N ropes" | Accent Gold | From 8 px above the sprite, rises `float_rise_px` over `float_time` and fades. No text on a drop |
| Capture word | "Taken!", "Lost!", "Seized" | The captor's light colour | The same anchor and life |
| Beat number | "+1" to "+3" | The owner's light colour | From 6 px right of the plaque, rises 16 px over 0.5 s. Owned keeps only |

**States**: Hidden / Rising and fading / Replaced / Paused (frozen in place; a capture word or "+N" draws in Info White while the match is paused and returns to the owner's light colour on Resume; level-rise text stays Accent Gold; decided 2026-12-02, user).

**Behaviour**: one float line per keep at a time, plus one "+N". A newer line replaces an older one; on one step a capture word beats level-rise text. **Never queued**: a late float text would lie about when it happened. The line is clamped 16 px inside the frame's sides. If fewer than 62 px lie between the sprite's top and the level's band limit, it is drawn 20 px under the slot row and fades in place, so it never enters the top band.

**Input**: none; touches pass through.

**Accessibility**: every gain also has a shape (a new socket, a banner pop), so the text is never the only cue. Reduced motion: fades in place without rising. 24 px bold is not large text (large text starts at 48 px, or 38 px bold), so it needs 4.5:1, measured against its Ink outline. Under the Pause dim the owner's light colours fall to about 3.0:1 and 2.4:1, which is why a capture word or "+N" draws in Info White while paused (about 5.8:1); Accent Gold stays about 5.2:1.

**Do**: tie each line to the keep it happened at. **Don't**: queue, stack, or use it for anything the player must read to continue.

---

#### Ghost Gesture

**Category**: Onboarding
**Status**: Draft
**Used In**: the Armed hint on the first level: `level-hud.md` Component Inventory (Armed ghost), Transitions (decided 2026-11-29, user).

**Anatomy**: a dashed Info White ghost rope at 50% from the player's keep to its nearest neutral keep, with a 40 px touch ring travelling along it. It accompanies the text hint "Tie a rope to begin" in the Message Strip.

**States**: Waiting (`armed_ghost_delay` with no press while Armed) / Looping (the ring travels the rope in 1.2 s, rests 0.8 s, repeats) / Hidden while `pointer_active` is true / Gone once the match leaves Armed.

**Behaviour**: any press on the table hides it on that frame; the delay restarts on release or cancel if the match is still Armed. A press on a UI control (Pause, Resume) does not count and does not restart the delay; a pause only stops the timer. It shows only where the level starts Armed (gv-01).

**Input**: none; it never blocks the gesture it teaches.

**Accessibility**: the text hint is always there too, so the ghost is not the only teaching. Reduced motion: a static dashed line with the ring resting on the target keep.

**Do**: show the real gesture on the real board. **Don't**: block input while it plays, or repeat it once the player has pressed.

---

#### Tug Bar

**Category**: Data Display
**Status**: Draft
**Used In**: the strength bar in the Level's top band: `level-hud.md` Layout Zones (T), Component Inventory, Board variants.

**Anatomy**: a bar `bar_width_px` × `bar_height_px` in a 2 px Ink frame with three segments: player (left), neutral, rival (right). A static centre notch. A sun cap and "You N" above the left end, "Rival N" and a crescent cap above the right; the neutral segment has no label.

**States**: Live (**no animation, no easing**: the widths are the values now) / Frozen (Ending, and beneath a dim) / Every keep at 0 (three grey thirds, both labels "0") / A side under 1 px (drawn 1 px wide) / Bar only (a shrunk band hides the labels; the caps and segments carry it).

**Behaviour**: not interactive; touches pass through. Under a shrunk top band the title drops first, then the labels, never the bar. It stays on screen, dimmed, under Pause (Modal Panel's HUD-clear rule).

**Accessibility**: the sides never swap (player left, rival right, also under right-to-left), the ends carry sun and crescent caps, and the notch is a shape, so the bar reads in greyscale. Labels are 24 px bold on opaque Ink. Screen reader: one line, "You [N], rival [N]".

**Do**: let it move only when troops do. **Don't**: ease it, add a clock or star target beside it, or mirror it.

---

#### Message Strip

**Category**: Feedback
**Status**: Draft
**Used In**: the Level's bottom strip: `level-hud.md` Layout Zones (B), Transient messages, Transitions.

**Anatomy**: one Table Tag, 44 px tall, centred, sized to its text plus 16 px padding each side, at most 688 px wide; one line at 24 px, then G2.

**States**: Empty / Showing (fades in 0.1 s; fades out 0.2 s at the end of its time) / Replaced (a new message swaps in with no fade) / Paused (the text is kept and its timer stops) / Cleared (on the deciding step).

**Behaviour and timing**: at most one line, by priority, never queued:

| Priority | Message | Lasts |
|---|---|---|
| 1 | Rope refusal | `strip_time`; a new refusal replaces the old and restarts the timer |
| 2 | Cursor hint, once per app launch, desktop only | `strip_time`; a refusal replaces it and it does not come back |
| 3 | Armed hint | While Armed; returns when a higher message expires |
| 4 | Tutorial prompt (after UAT) | The tutorial's |

Timers count unpaused rendered time, not match steps. Not interactive: touches pass through, and it needs no dismissal.

**Accessibility**: Info White on Ink. One message at a time. A refusal is also shown in place by the Drag Preview's cross, so the strip is not the only cue. Screen reader: each message is announced once when it appears. A thumb may cover the strip at the moment of a refusal (`level-hud.md` Open Question 6, a playtest question).

**Do**: say what to do, not only what failed ("Grow it or cut one."). **Don't**: stack two lines, queue messages, or use it for anything that needs an answer (that is a Message Box).

---

## Animation Standards

> These values apply to all patterns in this library. A name in backticks is a
> registry or data-file key; change the value there, never here. The frame is
> "steady, crafted": nothing bounces or overshoots except the Attention Badge's
> single pop.

| Animation | Duration | Easing / shape | Notes |
|---|---|---|---|
| Press look (buttons, icon buttons, Map Node, Race Card) | `press_time` (minimum) | Bevel change, 2 px dip, scale to 0.95 | G12. Shown on the press frame |
| Table HUD Button press | `press_time` | Edge turns Info White | — |
| Press look undone | On release, cancel or slide-off | Springs back | G12 |
| Screen change | `cover_fade` each way | Fade | Input Lock throughout |
| Overlay open / close | `overlay_fade` | Fade; panel scale 0.96 → 1.0 | No bounce |
| Panel swap under a held dim | `overlay_fade` each | Fade | The dim does not move |
| Attention Pulse | 1.2 s per cycle | Scale 1.0 → 1.15 → 1.0, ease in-out | The only loop at rest. No registry name |
| Locked-node shake | 0.25 s | ±6 px, 3 swings | Never stacked. No registry name |
| Pointer Tag | `hint_time` | In 0.1 s, out 0.2 s | — |
| Attention Badge pop | 0.3 s | One scale bounce, then still | No registry name |
| Disabled-Button Nudge | 0.2 s | Scale 1.0 → 1.08 → 1.0, once | No registry name |
| Race selected | 0.1 s | Crossfade of panel and cards | Outline moves in one frame |
| Upgrade flare | `upgrade_flare_time` | One steady sweep | Accent Gold |
| Payoff Reveal | `reveal_time`; input ignored for `reveal_min_time` | 0.2 s fades; 24 px rise | — |
| Star fill | `star_fill_time` per new star | Fill | From the overlay fade's end |
| Count-Up Line | `gold_count_time` | Whole numbers, ease out | Display only |
| Conquest sequence, fog clear | `celebration_time`, `fog_clear_time` | Sweep; roll back | Skip Tap |
| Plaque beat pop | `pop_time` | Scale 1.0 → 1.25 → 1.0 | Level HUD data key |
| Float Text | `float_time`, `float_rise_px` | Rise and fade | "+N": 16 px over 0.5 s |
| Cap glint | Every `glint_period` | Sweep, at most 25% brighter | — |
| Message Strip | `strip_time` | In 0.1 s, out 0.2 s; a replacement swaps with no fade | Unpaused rendered time |
| Swipe Trail | 0.25 s | Fade | No registry name |
| Ghost Gesture | After `armed_ghost_delay`: 1.2 s travel, 0.8 s rest | Loop | Armed only |
| Drag Preview, Tug Bar, plaque numbers | 0 | None | State, never eased |

**Motion reduction overrides** (a data flag from day one; Accessibility, Alpha). This game states a fallback per pattern rather than one blanket rule:

| Pattern | Fallback |
|---|---|
| The press look (buttons, icon buttons, Map Node, Race Card) | The bevel change stays; the 2 px dip and the 0.95 scale are removed |
| Modal Panel | Fade with no scale |
| Transition Cover | Unchanged (a brightness change, not motion) |
| Map Node | The shake becomes one brief brightening of the node's edge |
| Attention Pulse | A steady gold glow with four short rays |
| Conquest sequence | Crossfade between its first and last frames |
| Star Row, Count-Up Line | The final state from the first frame |
| Disabled-Button Nudge | A brightening with no scale |
| Unit Card flare | A steady gold edge for `upgrade_flare_time` |
| Payoff Reveal | Fades only |
| Scroll Row with Peek | No glide |
| Table Tag | No pop; the glint becomes a steady notch-shaped gold mark |
| Float Text | Fades in place |
| Ghost Gesture | A static dashed line with the ring on the target |
| Drag Preview, rope extension, send pulse, cut | Unchanged: they carry state |
| Lead banner drop | No drop |

---

## Sound Standards

> The Audio GDD is not written (after UAT-1), so this table records only what the
> specs and GDDs already name. Sound categories and assets belong to the Audio
> GDD; do not fill the gaps here.

| Interaction Event | Sound (as named in the source) | Source |
|---|---|---|
| Any button press (`button_pressed`) | A UI tick | Menus & Screens Visual/Audio |
| Overlay opens (`overlay_opened(kind)`) | A soft wood thunk | Menus & Screens Visual/Audio |
| Win overlay | The Win fanfare | Menus & Screens Visual/Audio |
| Lose overlay | A hushed sting | Menus & Screens Visual/Audio |
| A new star starts filling (`win_star_filled`, proposed) | One sound per new star | `menus.md` Events Fired; Stars & Rewards |
| Title | The music bed starts with the splash | Menus & Screens Visual/Audio |
| Map Node tap, locked tap, conquest, fog clear | Events only (`node_tapped`, `node_locked_tapped`, `region_conquered_shown`, `fog_cleared`); no sound named | `world-map.md` Events Fired |
| Collection actions | Events only (`race_selected`, `unlock_asked`, `card_upgraded`, `short_tapped`, `reveal_ended`); no sound named | `collection.md` Events Fired |
| Ties, cuts, refusals on the table | Owner events (`tie_refused`, `rope_tied`, `rope_cut`); the HUD raises none | `level-hud.md` Events Fired |

Constraints the patterns place on Audio: the Disabled-Button Nudge and a locked Map Node tap must not sound like an error; the Inert Marker and every pass-through tag are silent.

**Haptics**: none in the UAT builds. Mobile Platform Integration (Vertical Slice) may add a light tick on a button press, a node tap, an upgrade and each new star, and a stronger one when a Payoff Reveal starts.

---

## Gaps & Patterns Needed

### Inconsistencies found (all Resolved, decided 2026-12-02, user)

The "What differs" and "Where" columns record what version 1.0 found; the line numbers are as of that version. The specs were brought into line with each resolution.

| # | Pattern | What differs | Where | Resolution |
|---|---|---|---|---|
| I1 | Buttons (hover) | The World Map and Level HUD say there are no hover states, by design; Menus and the Collection allow an "optional slight brightening" on a button. The World Map's Settings and Collection buttons are the same Frame UI buttons | `world-map.md:193`, `world-map.md:282`, `level-hud.md:250`, `level-hud.md:352` against `menus.md:447`, `menus.md:552`, `collection.md:366`, `collection.md:446` | **Resolved** (decided 2026-12-02): no mouse-hover effect on any control; hover never carries information (G4) |
| I2 | Buttons (press state) | Menus: Light Wood bevel and the face 2 px down. World Map (Collection and Settings buttons): Light Wood bevel only | `menus.md:437`, `menus.md:498` against `world-map.md:209` | **Resolved** (decided 2026-12-02): one press look everywhere, the bevel plus a 2 px dip and a 0.95 scale over `press_time` (G12) |
| I3 | Press dip (Map Node, Race Card) | The node dip is 0.95 scale over a raw 0.08 s that does not cite `press_time`; the Race Card says "press dip" with no scale or time. The World Map removes the dip in reduced motion; the Collection's reduced-motion list does not mention it | `world-map.md:203`, `world-map.md:268`, `world-map.md:273` against `collection.md:347`, `collection.md:413` | **Resolved** (decided 2026-12-02): the Map Node and the Race Card use the same press look over `press_time`; under reduced motion, the bevel only (G12) |
| I4 | Game-wide text rule (G2) | The World Map's name tag "wraps, never shrinks below 24 px" and its hint "wraps to 2 lines rather than shrink", where the game-wide rule shrinks to `min_font_px` then truncates. The same hint is "one line" in the World Map's own inventory | `world-map.md:314`, `world-map.md:315`, `world-map.md:127` against `menus.md:572`, `menus.md:590`, `collection.md:481` | **Resolved** (decided 2026-12-02): already fixed in `world-map.md`: the name tag wraps to 2 lines and then follows G2; the hint is one line and follows G2 |
| I5 | Truncation mark (G2) | Menus and the Collection truncate "with an ellipsis"; the Level HUD and the World Map say "truncates" with no mark named | `menus.md:590`, `collection.md:464` against `level-hud.md:72`, `level-hud.md:163`, `level-hud.md:167`, `world-map.md:316` | **Resolved** (decided 2026-12-02): truncated text always ends in an ellipsis, "…" (G2) |
| I6 | Star Row (empty slots at 20 px) | The World Map draws empty held-star slots "as outlines"; Menus defines *missed* as an outline with its goal mark and *unavailable* as a crossed socket with no star outline. Already raised as `menus.md` Open Question 6 | `world-map.md:182` against `menus.md:345`, `menus.md:346`, `menus.md:661` | **Resolved** (decided 2026-12-02): already fixed in `world-map.md`: each 20 px slot takes the Win overlay's look, and an unavailable `time` slot is the crossed socket |
| I7 | Scroll Row with Peek (drag distance) | The Collection cancels a press and scrolls after a raw "16 px"; the registry's `drag_threshold` is 14 px (Touch & Mouse Input, defined for the Level) | `collection.md:349`, `collection.md:358` against `design/registry/entities.yaml:1043` | **Resolved** (decided 2026-12-02): the Collection's scrolls start at `drag_threshold` (14 px) |
| I8 | Touch size (G3) | Three specs' checklists test against "at least 44 × 44"; the Collection's tests against 96. Every measured target meets 96, so only the stated bar differs | `world-map.md:288`, `menus.md:558`, `level-hud.md:346` against `collection.md:452` | **Resolved** (decided 2026-12-02): every spec's checklist tests against the 96 px touch minimum, not 44 px (G3) |
| I9 | Modal Panel (HUD-clear limits) | Menus keeps panels inside y 116–1,204 (the bands plus a 16 px margin); the Level HUD asks for y 100–1,220. Compatible, but two different limits are written down | `menus.md:116` against `level-hud.md:436` | **Resolved** (decided 2026-12-02): the same rule. The HUD's band edges are y 100 and y 1,220; panels keep a 16 px gap from them, so y 116 to 1,204. Both specs state it |
| I10 | Skip Tap (guard time) | The reveal ignores input for `reveal_min_time`; the conquest sequence and fog clear accept a skip press from their first frame, with no guard stated | `collection.md:362` against `world-map.md:208` | **Resolved** (decided 2026-12-02): intentional. The conquest sequence skips on the first press; the reveal ignores taps for `reveal_min_time` |
| I11 | Back / Esc (press state) | On Menus' overlays and in the Collection, Back shows the press state of the button it stands for; on the Level, Back opens Pause with "none on the HUD" | `menus.md:444`, `collection.md:361` against `level-hud.md:274` | **Resolved** (decided 2026-12-02): Back shows the press look of the control it stands for on every screen, the Level's Pause button included |

### Values with no registry name

These timings and sizes are raw numbers in the specs. The specs say every size and timing is data (`world_map`, `menus.tres`, `collection.tres`, the HUD's data file), but no key is named, so the library cannot cite one: the Attention Pulse cycle (1.2 s) and scale; the locked-node shake (±6 px, 0.25 s); the press look's dip and scale (2 px, 0.95; its time is `press_time`); the Pointer Tag and Message Strip fades (0.1 s in, 0.2 s out); the Attention Badge pop (0.3 s); the Disabled-Button Nudge (1.08, 0.2 s); the race-select crossfade (0.1 s); the Lead banner drop (0.15 s); the reveal's fades and rise (0.2 s, 24 px); the Swipe Trail fade (0.25 s); the Ghost Gesture's travel and rest (1.2 s, 0.8 s); the "+N" rise and life (16 px, 0.5 s); the row peek (36 px); the touch minimum itself (96 px, stated only as Touch & Mouse Input bound I1). `pop_time`, `glint_period`, `float_time`, `float_rise_px`, `arrival_flash_time`, `fog_clear_time` and `title_max_px` are named in the GDDs or specs but were not found in `design/registry/entities.yaml`.

### Patterns from the template that this game does not use

Removed on purpose, because no spec uses them: Toggle, Slider, Dropdown / Select, List Item, Grid Item, Toast / Notification, Tooltip (ruled out by G4), Progress Bar, Input Field, Tab Bar, Inventory Slot, Ability / Skill Icon, Health / Resource Bar, Dialogue Box, Context Action Prompt, Damage Number, Focus Management (no keyboard or gamepad navigation, G7), Loading State (replaced by Transition Cover), Empty State and Error State (covered per screen by the specs' variants, the Message Box and the Priced Button's refusal rule). Button (Destructive) is not a separate style here: a destructive action is a Button (Secondary) that always leads to, or sits inside, a Confirmation Box.

### Patterns needed (not yet specified anywhere)

| Need | Why | Owner |
|---|---|---|
| Settings controls (toggles, sliders, the Settings frame and its Close) | `design/ux/settings.md` is not written; only the frame's contract and three reserved slots exist | ux-designer (Vertical Slice) |
| Tutorial prompt and highlight request | Reserved in the Message Strip's priority list (after UAT); no design | ux-designer, game-designer |
| Attention Badge screen-reader wording | The specs give the button's label only | ux-designer, Accessibility |
| Conquest sequence and fog clear as a pattern | Described in `world-map.md` as one screen's moment; listed here only through Skip Tap. Promote it if a second screen gains a sequence | ux-designer |
| Keyboard cue for a selected keep with no target | Desktop and tests only (`level-hud.md` Open Question 11) | Touch & Mouse Input |
| Mute control placement | The reserved HUD slot fails H2 (`level-hud.md` Open Question 9) | Audio, ux-designer |

---

## Open Questions

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| Settle inconsistencies I1–I11 above and update the specs and this library together | ux-designer, user | Before `/ux-review` of the four specs | Resolved 2026-12-02 (user); see Inconsistencies found |
| The Table HUD Button (Pause) shows its press by an Info White edge, because Table HUD tags have no bevel (art bible §3). Does it also take G12's 2 px dip and 0.95 scale? | ux-designer, art-director | Before the Level HUD story | Unresolved |
| How G12's bevel is drawn on a Map Node and a Race Card, whose art is not a wood slab | art-director | `/asset-spec` | Unresolved |
| `design/gdd/menus-screens.md` (edge case, desktop) still says hover states are optional; G4 now says there are none | game-designer | With the next Menus & Screens edit | Unresolved |
| No accessibility tier is committed and `design/accessibility-requirements.md` does not exist. The per-pattern accessibility lines are a WCAG AA-style baseline taken from the specs, not an audited standard | user (`/ux-design accessibility`), accessibility-specialist | Pre-Production gate | Unresolved |
| Art bible §7 (type, iconography) is not written: every type size, icon shape (gear, chevron, padlock, boot, shield pip, goal marks, Pause glyph) and button style here is provisional | art-director | Before the UAT-1 build | Unresolved |
| Do Godot 4.7's AccessKit hooks announce a transient element (Pointer Tag, Message Strip message, Payoff Reveal) without moving focus? Verify against `docs/engine-reference/godot/` | ux-designer, godot-specialist | Before Accessibility (Alpha) | Unresolved |
| Should the raw timings listed under "Values with no registry name" get registry names, so patterns can cite them? | ux-designer, systems-designer | Before the first UI story | Unresolved |
| The lone World Map button's style when Next level is hidden (`menus.md` Open Question 7) | game-designer, user | Before the Win overlay story | Resolved 2026-12-02: Button (Secondary) |
| Is a top-left Back control reachable enough on iOS, which has no Back button (`collection.md` Open Question 7)? | ux-designer | First UAT-2 playtest on iOS | Unresolved |
| Do testers read a refusal reason in the Message Strip under their thumb (`level-hud.md` Open Question 6), and read speed and strength from icons alone (`collection.md` Open Question 11)? | ux-designer | UAT-1 and UAT-2 playtests | Unresolved |
| The Audio GDD is not written: the Sound Standards table lists only sounds already named | audio-director | Audio GDD | Unresolved |
