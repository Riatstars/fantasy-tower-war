# Accessibility Requirements

> **Status**: Committed (tier chosen by the user, 2026-12-02; nothing audited yet)
> **Author**: user + ux-designer
> **Last Updated**: 2026-12-02
> **Accessibility Tier Target**: Basic, with extras
> **Platform(s)**: iOS / Android (phone, portrait). A desktop build with mouse and keyboard exists for playtesting and automated tests only
> **External Standards Targeted**:
> - WCAG 2.1 Level AA: Partial. The contrast, use-of-colour and flash criteria are applied as a style (SC 1.4.1, 1.4.3, 1.4.11, 2.3.1); no conformance claim is made
> - AbleGamers CVAA Guidelines: N/A (no voice chat, text chat or other communication feature is designed)
> - Xbox Accessibility Guidelines (XAG): No
> - PlayStation Accessibility (Sony Guidelines): No
> - Apple / Google Accessibility Guidelines: Partial (touch target size; accessible names for the controls listed under Platform Accessibility API Integration)
> **Accessibility Consultant**: None engaged
> **Linked Documents**: `design/gdd/systems-index.md`, `design/ux/interaction-patterns.md` (not yet written), `design/ux/world-map.md`, `design/ux/level-hud.md`, `design/ux/menus.md`, `design/ux/collection.md`, `design/gdd/touch-mouse-input.md`, `design/art/art-bible.md`
> **Template**: Accessibility Requirements

> **Why this document exists**: Per-screen accessibility annotations belong in
> UX specs. This document captures the project-wide accessibility commitments,
> the feature matrix across all systems, the test plan, and the audit history.
> If a feature conflicts with a commitment made here, this document wins:
> change the feature, not the commitment, unless the producer approves a formal
> revision.
>
> **When to update**: After each `/gate-check` pass, after any accessibility
> audit, and whenever a new game system is added to `systems-index.md`.

**How to read this document.** Every commitment has an ID (V = visual, M = motor, C = cognitive, A = auditory, P = platform) and a pass/fail criterion in the Accessibility Test Plan. Sizes are in logical px on the 720 × 1,280 frame (1 logical px is about 0.5 dp on a 360 dp-wide phone, about 0.09 mm). Milestones follow `systems-index.md`: UAT-1, UAT-2, Vertical Slice, Alpha.

Status values used in the tables:

| Status | Meaning |
|---|---|
| Specified | A GDD or UX spec already states the rule and an acceptance criterion; nothing is built or tested yet |
| Partly specified | The rule is stated, but an open item (listed under Open Questions) must close before it can be tested |
| Not Started | Committed here; no GDD or spec designs it yet |
| Out of scope | Excluded by the tier decision; see Known Intentional Limitations |
| N/A | The game has no such feature |

---

## Accessibility Tier Definition

### Tier Definitions

| Tier | Core Commitment | Typical Effort |
|------|----------------|----------------|
| **Basic** | Critical player-facing text is readable at standard resolution. No feature requires color discrimination alone. Volume controls exist for music, SFX, and voice independently. The game is completable without photosensitivity risk. | Low — primarily design constraints |
| **Standard** | All of Basic, plus: full input remapping on all platforms, subtitle support with speaker identification, adjustable text size, at least one colorblind mode, and no timed input that cannot be extended or toggled. | Medium — requires dedicated implementation work |
| **Comprehensive** | All of Standard, plus: screen reader support for menus, mono audio option, difficulty assist modes, HUD element repositioning, reduced motion mode, and visual indicators for all gameplay-critical audio. | High — requires platform API integration and significant UI architecture |
| **Exemplary** | All of Comprehensive, plus: full subtitle customization (font, size, color, background, position), high contrast mode, cognitive load assist tools, tactile/haptic alternatives for all audio-only cues, and external third-party accessibility audit. | Very High — requires dedicated accessibility budget and specialist consultation |

### This Project's Commitment

**Target Tier**: Basic, with extras (decided by the user, 2026-12-02)

**Rationale**: Tower War is a portrait phone game played with one thumb in short sessions, so its largest barriers are small targets, small text and telling owners apart on a small screen in poor light; the Basic tier plus the extras below addresses exactly those. The four UX specs and the Touch & Mouse Input GDD already promise most of the extras (a 24 px text rule, 96 px targets, shape backups for every colour, reduced-motion fallbacks, an adjustable touch radius), so committing to them costs little beyond holding the specs to their word. The project is an indie build that goes to a UAT playtest first, and the Settings and Audio GDDs come after UAT-1, so features that need a settings screen or new rendering paths (remapping, text scaling, a colourblind palette) would be designed before any tester has shown they are needed. The Standard-tier features are therefore deferred, not rejected: they are revisited after the UAT playtest, and the colour and text rules here are written so that adding them later needs no layout change.

**Features explicitly in scope (beyond tier baseline)**:
- **Reduced-motion mode** (V9): every animated element has a still fallback. Already written into the Transitions sections of all four UX specs, as a data flag from day one.
- **Adjustable touch radius** (M3): `touch_radius_setting` raises `keep_touch_radius` up to 120 px (Touch & Mouse Input F1b). The table's keeps are the one target the player must hit under time pressure.
- **The game-wide text rule** (V1, V2): every string is laid out at 24 logical px or larger; only a string that overflows may shrink, to `min_font_px` (18) at the lowest, and then truncates with an ellipsis (decided 2026-11-29).
- **Touch targets of at least 96 logical px** (M1): about 9 mm, from Touch & Mouse Input invariant I1, applied to every button, node and card.
- **WCAG AA-style contrast** (V3, V4, V5): 4.5:1 for body text, 3:1 for large text and for essential UI and graphics.
- **Screen-reader names** (P1): accessible names for icon-only controls and for the elements the UX specs name. This is not full screen-reader support (see Known Intentional Limitations).

**Features explicitly out of scope**:
- **Full input remapping**: this is a touch game with two gestures (drag, swipe or tap); the mouse and keyboard bindings exist for desktop playtesting only.
- **Subtitles**: the game has no voice.
- **Colourblind mode** (a palette swap): a Standard-tier feature; the "never colour alone" rule (V7) is the commitment instead. Revisit after the UAT playtest.
- **Text scaling** (a player-adjustable text size): a Standard-tier feature; the 24 px rule (V1) is the commitment instead. Revisit after the UAT playtest.

Each of these, and the other features this tier leaves out, has a row under Known Intentional Limitations.

---

## Visual Accessibility

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| **V1.** Minimum laid-out text size | Basic (extra: game-wide rule) | Every screen, overlay and HUD element | Specified | Every string is laid out at 24 logical px or larger in the shipped language. Source: `design/ux/menus.md` Accessibility (type size); `design/gdd/level-hud.md` UI Requirements; `design/gdd/menus-screens.md` tuning row `min_font_px`. Level HUD's `plaque_font_px` is 24. All sizes are provisional until art bible §7 is written (Open Question 3) |
| **V2.** Overflow floor | Basic (extra) | Every one-line text box | Specified | A string that overflows its box (after wrapping, where the box allows more than one line) scales down to `min_font_px` (18; `menus.tres`; registry `min_font_px`) and then truncates with an ellipsis. A string drawn below 24 px is a defect and is reported by key. Source: `design/gdd/menus-screens.md` edge case "If a string exceeds its room"; `design/gdd/level-hud.md` edge cases (title, strip); `design/ux/collection.md` Localization |
| Minimum text size, subtitles | — | — | N/A | No voice, no subtitles |
| **V3.** Text contrast, body text | Basic (extra: AA-style) | All text | Specified | At least 4.5:1 against the surface directly behind it. Computed pairs (art bible §4 hex values): Ink Brown on Parchment about 9.5:1; on Parchment Shade about 6.3:1; Info White on Royal Blue about 5.4:1; on Dark Wood about 10.7:1; Info White on an Ink tag about 16:1 (above 10:1 with the tag at 85% over snow); bar labels in the owner's light colour on opaque Ink about 6.8:1 (blue) and 5.1:1 (crimson). Under the Pause dim (`pause_dim` 45%, never above 47%) the band's text draws in Info White: about 5.8:1 on the labels' opaque tags and 5.0:1 on the title, strip and plaques. A capture word or "+N" frozen on screen while the match is paused also draws in Info White, about 5.8:1 against its Ink outline (decided 2026-12-02, user); level-rise text stays Accent Gold, about 5.2:1. HUD text under the Win and Lose dims is not covered: the result overlay carries the outcome. Text never sits straight on art, a splash or a dim: it always has a plate or tag. Sources: the Accessibility sections of the four UX specs |
| **V4.** Text contrast, large text | Basic (extra: AA-style) | Text laid out at 48 px or larger, or 38 px or larger in bold | Partly specified | At least 3:1. The size threshold is WCAG's 18 pt / 14 pt bold converted to this frame (Open Question 5 confirms it). No text in the specs currently relies on the 3:1 allowance: every computed pair passes 4.5:1 |
| **V5.** Contrast of essential UI and graphics | Basic (extra: AA-style) | Button edges against their panel, icon-only controls, state marks (padlock, banner, pips, slot runes, star looks), the plaque numbers under a dim | Partly specified | At least 3:1 against the adjacent surface. Already stated: Retry against the Lose card at least 3:1 and every keep's plaque number at least 3:1 against the dimmed table (`design/gdd/menus-screens.md` AC15). The remaining icon and mark ratios cannot be computed until the art exists (Open Question 4) |
| Colourblind mode: Protanopia, Deuteranopia, Tritanopia | Standard | — | Out of scope | No palette swap. V7 and the art bible's colourblind table are the commitment. Revisit after the UAT playtest |
| **V7.** Never colour alone | Basic | All UI and gameplay | Specified | Every state or owner that colour marks also differs by shape, position, pattern or text. The audit table below lists each case. Sources: art bible §4 Colourblind safety; `design/gdd/level-hud.md` Game Feel ("the greyscale test is a release criterion") and AC18; the "Accessibility [UI]" criteria of the four UX specs |
| **V10.** Layout on supported displays | Basic | All screens | Specified | On a 19.5:9 phone the frame is letterboxed, nothing is cut off, and every control sits inside the safe area. Sources: the "Aspect" criteria of the four UX specs |
| UI scaling (player-adjustable) | Standard | — | Out of scope | See Known Intentional Limitations |
| High contrast mode | Comprehensive | — | Out of scope | `design/gdd/level-hud.md` and `design/gdd/menus-screens.md` list "high-contrast" overrides as inputs from the Accessibility system; this tier does not commit to them (Open Question 9) |
| Brightness/gamma controls | Basic (template) | — | N/A | Phones set brightness at system level; the game has no dark scenes that hide information. Not provided in-game |
| **V8.** Flash limit | Basic | All screens, all VFX | Partly specified | No element flashes more than 3 times in any one second. World Map, Menus and Collection state that nothing does. On the Level screen, a keep starts at most one flash, an arrival flash or a capture burst, per `keep_flash_gap` (21 match steps, 0.35 s), so at most 3 in any second (`design/gdd/level-hud.md` rule 7; the capture burst counted since 2026-12-02, user). Art bible §2 also limits flares to 0.25 s inside the keep's footprint, at most 25% brighter for rhythmic glows. No photosensitivity warning screen is planned, because the limit holds everywhere |
| **V9.** Reduced-motion mode | Comprehensive (extra) | All UI transitions and table effects | Partly specified | One flag. When it is on, every animated element uses the still fallback in the table below, and nothing moves at rest. Rope extension, the send pulse and the rope cut stay, because they carry state. The flag exists in data from the first build; where the player turns it on (Settings, or the phone's own reduce-motion setting) is not designed (Open Question 2) |
| Subtitles (on/off, speaker, style, SFX captions) | — | — | N/A | No voice. Gameplay sounds are covered by A2 |

### Reduced-Motion Fallbacks (V9)

Taken from the Transitions & Animations section of each UX spec. A new animated element may not ship without a row here or in its spec.

| Screen | Normal motion | With reduced motion on |
|---|---|---|
| World Map | Current node's gold ring pulses | Steady gold glow with four short rays |
| World Map | Locked tap shakes the node | One brief brightening of the node's edge |
| World Map | Node press dips to 0.95 scale | Removed |
| World Map | Conquest sequence sweeps banners and paint | Crossfade between the first and last frames |
| Level HUD | Beat pop on the plaque number; "+N" rises | Number changes on the frame; "+N" fades in place |
| Level HUD | Cap glint sweeps the plaque | A steady notch-shaped gold mark on the plaque's top edge |
| Level HUD | Float texts rise | Fade in place |
| Level HUD | Armed ghost: a ring travels the ghost rope | A static dashed line with the ring resting on the target keep |
| Level HUD | Pawns bob as they march | No bob; they still move |
| Menus | Overlays scale 0.96 to 1.0 as they fade | Fade only |
| Menus | Win sequence: star fill, gold count (UAT-2) | Final state on the first frame |
| Menus | Button press shifts 2 px | Bevel change only |
| Collection | Upgrade flare sweeps the card | A steady gold edge for 0.3 s |
| Collection | Greyed tap scales the "N more" line | Brightening only |
| Collection | Reveal: crest and name plate rise | Fades only |
| Collection | Lead banner drops; scroll glides | No drop; no glide |
| All | Cover fade (0.15 s) and overlay fade (0.2 s) | Kept: a brightness change, not motion |

### Color-as-Only-Indicator Audit

No case below relies on colour alone in the specs as written. "Resolved in spec" means the backup is specified and has an acceptance criterion; it becomes "Verified" when the greyscale screenshot is retained.

| Location | Color Signal | What It Communicates | Non-Color Backup | Status |
|----------|-------------|---------------------|-----------------|--------|
| Level table: keeps, pawns | Royal Blue / Crimson / Monster Green | Owner (player, rival, neutral) | Emblem (sun, crescent, fangs), banner cut, helm shape; neutrals have no ropes, no slot runes and no "+N" (art bible §4) | Resolved in spec |
| Level table: ropes | Blue / crimson rope | Whose rope | Round beads on a solid line against barbed chevrons on a dashed line | Resolved in spec |
| Level HUD: slot runes | Gold / crimson lit, Ink empty | Rope slots used and free | Lit-solid against empty-outline | Resolved in spec |
| Level HUD: strength bar | Blue / green / crimson segments | Who is winning | Sides never swap (player left, rival right); sun and crescent caps; a centre notch; "You N" and "Rival N" labels | Resolved in spec |
| Level HUD: arrival flash on a plaque edge | Flash in the arriving owner's colour | Reinforced or under attack | The plaque number rises or falls on the same step; the arriving pawns' shapes | Resolved in spec. Level HUD GDD Open Question 2 (a stronger threat cue) stays open until the UAT-1 playtest |
| Level HUD: refusal | UI Red cross | The tie is not allowed | The only X in the game, white-edged in a parchment ring, on a greyed preview; the reason as text in the strip | Resolved in spec |
| Level HUD: capture word | The captor's light colour | Who took the keep | The words differ ("Taken!", "Lost!", "Seized"); the flag and emblem change | Resolved in spec |
| Level HUD: full keep | Accent Gold glint | The keep is at its cap | The glint's sweep; in reduced motion, a notch-shaped mark | Resolved in spec |
| Level table: veteran pawn (UAT-2) | Owner's trim | A veteran | A silhouette addition | Resolved in spec |
| World Map: nodes | Dim / lit / blue banner | Locked, Unlocked, Beaten | Locked has no name tag; Unlocked has a name; Beaten carries a banner | Resolved in spec |
| World Map: current node and highlight | Gold ring / outline | Next level; last played | The current ring moves and the highlight is steady; in reduced motion the current node has four rays | Resolved in spec |
| World Map: Collection mark (UAT-2) | Gem colour | Something new can be bought | A diamond-gem shape | Resolved in spec |
| Menus: buttons | Royal Blue / Dark Wood | Primary, secondary | Gold edge and a raised double border on the primary | Resolved in spec |
| Menus: confirmation | Blue No / wood Yes | The safe answer | No is always the upper button, where the button that opened the box was, with the heavier border | Resolved in spec |
| Menus: stars (UAT-2) | Gold / dim | New, held, missed, unavailable | Four shapes: rays, fill, outline, crossed socket; goals told by position and mark | Resolved in spec |
| Menus: Win and Lose | Amber / slate dim | Outcome | Header text, layout and art differ | Resolved in spec |
| Collection: race cards (UAT-2) | Dimmed / full colour | Locked, Owned, Active, selected | Padlock; banner and the word "Leading"; outline and pointer notch | Resolved in spec |
| Collection: buttons (UAT-2) | Blue / Parchment Shade | Enabled, greyed | Raised double border against a flat slab; the "N more" line | Resolved in spec |
| Collection: pips, strength, speed (UAT-2) | Filled / empty | Card level, unit stats | Solid shield against socket outline; solid icon against dash; bar length | Resolved in spec |
| Collection, Win: currencies (UAT-2) | Gold / diamond colour | Which currency | Coin against cut gem, on counters and on every price | Resolved in spec |

---

## Motor Accessibility

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| **M1.** Touch target size | Basic (extra) | Every tappable element on every screen | Specified | At least 96 logical px on the short side (about 9 mm). Keeps: `48 ≤ keep_hit_radius` (Touch & Mouse Input I1; baseline 78, a 156 px circle). Pause button 96 × 96. Map nodes 96 px; Collection button 136 px. Menu buttons at least 96 px high (smallest 480 × 96). Collection: Back 96 × 96, race cards 200 × 192, Unlock and Lead 240 × 96, Upgrade 200 × 96. A breach of I1 stops a development build and clamps in a shipped build (Touch & Mouse Input, edge cases; AC27). Exception (decided 2026-12-03, user): ropes use an 80 px tap band (`cut_tap_radius_touch` 40 px each side, Touch & Mouse Input F2), below 96 px; the nearest of the player's own ropes wins, and a press inside the player's own keep counts as a keep press first |
| **M2.** Target separation | Basic (extra) | Every tappable element | Specified | No two hit areas overlap. Menu buttons are at least 16 px apart (`design/ux/menus.md`, Touch size AC); map nodes keep 104 px spacing and no-node zones (Campaign Level Data B5c to B5e); the Pause square never intersects a keep's touch circle at `keep_hit_radius` (Level HUD H2) |
| **M3.** Adjustable touch radius | Extra | Keeps on the Level table | Partly specified | `keep_touch_radius = max(keep_hit_radius, min(touch_radius_setting, smallest_spacing / 2))` (Touch & Mouse Input F1b). `touch_radius_setting` ranges from `keep_hit_radius` to 120 px and defaults to `keep_hit_radius`. It changes only the touch area, never the keep's rule size. Where a larger area reaches the Pause square, the press goes to Pause (Touch & Mouse Input rule 3; Level HUD AC29). The control that sets it, and where the value is saved, wait for the Settings GDD (Open Question 2) |
| **M4.** One-handed play, simple gestures | Basic (extra) | All screens | Specified | Every action is one finger: tap, drag, or swipe. No multi-touch, no long-press, no held input, no rapid tapping, no timed button press (the Input Method checklists of the four UX specs). Primary buttons sit in the lower two thirds; the far corners (Pause, Settings, Collection's Back) each have a second route through the phone's Back, except Back on iOS (Open Question 7) |
| **M5.** Back has a visible twin | Basic (extra) | Every screen and overlay | Specified | Whatever the phone's Back does, a visible button does the same (`design/gdd/menus-screens.md` AC16); no action is reachable only by a system gesture |
| **M6.** Slips are forgiven | Basic (extra) | All buttons; purchases | Specified | A press that slides off a button and releases outside sends nothing. Destructive or irreversible choices (Quit, Delete progress, a diamond unlock) open a confirmation whose safe answer (No) is the default and sits where the button that led to it was, with Yes clear of that button, so a repeated tap answers No (decided 2026-12-02, user). A double tap on Upgrade buys once (`upgrade_lock_time`) |
| Full input remapping | Standard | — | Out of scope | Touch game with two gestures. See Known Intentional Limitations |
| Input method switching | Standard | — | N/A | One input method on the shipped platform. The desktop build shows the controls list for its device (Touch & Mouse Input, UI Requirements) |
| Hold-to-press alternatives | Standard | — | N/A | The game has no hold input (M4) |
| Rapid input alternatives | Standard | — | N/A | The game has no rapid input (M4) |
| Input timing adjustments | Standard | — | Out of scope | No timed button press exists. The match itself runs in real time against the rival; a slower game speed or an easier rival is a difficulty option, not committed (Known Intentional Limitations) |
| Drag alternative (tap-then-tap tie) | Standard | — | Out of scope, open | Touch & Mouse Input lists it as possible input from the Accessibility system. Not committed in this tier (Open Question 6) |
| Aim assist | Standard | Keep targeting | Specified (by design) | Not a setting: the large keep area and F6 (the nearer keep on the line wins, shown by the ring before release) are always on (Touch & Mouse Input, Game Feel) |
| Auto-sprint, platforming assists | — | — | N/A | No such mechanics |
| HUD element repositioning | Comprehensive | — | Out of scope | See Known Intentional Limitations |

---

## Cognitive Accessibility

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| **C1.** Pause during play | Basic | The Level screen | Specified | The Pause button and the phone's Back pause a Running match; the table is frozen and stays readable under the dim (HUD-clear rule). The one exception is the 1.5 s Ending hold before the result overlay, when the match is already decided and Pause is hidden (`design/ux/level-hud.md`, Ending AC) |
| **C2.** No UI timer the player must beat | Basic (extra) | Menus, Win, Collection, World Map | Specified | No overlay closes on its own with information the player needs. The Win sequence never holds the buttons and can be skipped; the reveal ends on its own and its result stays on screen; the conquest sequence can be skipped by a tap |
| **C3.** Every refusal says why, in text | Basic (extra) | Level strip, Collection, confirmations | Specified | A refused tie shows the cross in place and its reason in the strip for `strip_time` (2.4 s); a greyed purchase always shows "N more"; a destructive confirmation says what is lost. One message at a time on the strip. The strip is under the thumb at the moment of refusal; whether testers read it is a UAT-1 playtest question (`design/ux/level-hud.md` Open Question 6) |
| **C4.** Controls are shown, not remembered | Basic (extra) | Title | Specified | The Title lists the controls for the current device (Touch & Mouse Input, UI Requirements; Menus rule 2). A fuller tutorial belongs to Tutorial & Onboarding (Vertical Slice) |
| Difficulty options | Standard | — | Out of scope | See Known Intentional Limitations |
| Tutorial persistence | Standard | — | Out of scope | C4 covers the controls. A retrievable tutorial is the Tutorial & Onboarding GDD's question |
| Quest / objective clarity | Standard | — | N/A | One objective per level (take every keep). Star goals are shown on Pause and Win from UAT-2 |
| Visual indicators for audio-only information | Standard | All gameplay sounds | Covered by A2 | — |
| Reading time for UI | Standard | Auto-dismissing text | Specified (noted) | Three texts leave on their own: the strip message (2.4 s), the map's lock hint (`hint_time`, 2.0 s) and float texts (1.6 s). Each repeats on demand (tap or drag again) and none is needed to continue. They are shorter than the Standard tier's 5 s; accepted at this tier |
| Cognitive load documentation | Comprehensive | — | Out of scope | Level HUD's one-glance test (its AC19) is the project's check |
| Navigation assists | Standard | — | N/A | The World Map is the navigation; the current node is marked |

---

## Auditory Accessibility

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Subtitles for all spoken dialogue | Basic | — | N/A | The game has no voice. If voice is ever added, this row becomes a Basic-tier requirement |
| **A1.** Independent volume controls | Basic | Music and SFX (no voice bus) | Not Started (Vertical Slice) | Two controls, music and SFX, each able to reach silence without changing the other, saved across launches. The Audio and Settings GDDs come after UAT-1 and own the design (range, default, where the controls sit). UAT-1 and UAT-2 builds are exempt. A mute slot is reserved beside Pause and M is reserved on desktop; `design/ux/level-hud.md` Open Question 9 recommends mute lives on the Pause panel and in Settings |
| **A2.** No information by sound alone | Basic (extra) | Every gameplay and UI sound | Partly specified | The game is fully playable with the sound off: each sound in the audit below has a visual equivalent that appears on the same step. The Audio GDD must keep this for every sound it adds (Open Question 8) |
| Closed captions for SFX | Comprehensive | — | Out of scope | Not needed while A2 holds |
| Mono audio option | Comprehensive | — | Out of scope | No design uses stereo position to carry information; the Audio GDD should keep it so |
| Visual representations for directional audio | Comprehensive | — | N/A | The whole level is in view; there are no off-screen events |
| Hearing aid compatibility mode | Standard | — | Out of scope | A2 makes every cue visual as well |

### Gameplay-Critical SFX Audit

Provisional: the sounds are the hooks named in `design/gdd/level-hud.md` (Visual/Audio, Audio) and `design/gdd/touch-mouse-input.md`; the Audio GDD (Vertical Slice) owns the final list.

| Sound Effect | What It Communicates | Visual Backup | Caption Required | Status |
|-------------|---------------------|--------------|-----------------|--------|
| Tie chime | A rope was tied | The rope draws from origin to target; the far pin lights | No | Resolved in spec |
| Cut snip | A rope was cut | Both halves sag and fade; rune scatter; swipe trail | No | Resolved in spec |
| Refusal "no" | The tie was refused | The cross on the target; the reason in the strip | No | Resolved in spec |
| Level-up chord | A keep rose a level | A new slot socket; the storey builds; "Level L · N ropes" float text | No | Resolved in spec |
| Capture fanfare | A keep changed owner | Flag burst; the capture word; the plaque recolours | No | Resolved in spec |
| March thud | Troops are moving | The pawns themselves; the send pulse on the rope | No | Resolved in spec |
| Pause UI tick | A button was pressed | The button's press state; the overlay opens | No | Resolved in spec |
| Haptic pulse on tie and cut (optional) | Same as the tie and cut sounds | The same visuals | No | Open (Touch & Mouse Input Open Question 4); if added, it must be switchable off |

---

## Platform Accessibility API Integration

| Platform | API / Standard | Features Planned | Status | Notes |
|----------|---------------|-----------------|--------|-------|
| iOS | UIAccessibility / VoiceOver | **P1.** Accessible names for the elements listed below | Not Started (Alpha) | Wiring uses Godot's AccessKit integration (4.5+, per `docs/engine-reference/godot/VERSION.md`) and belongs to the Accessibility system (Alpha). Whether AccessKit reaches VoiceOver on the project's export target must be confirmed against `docs/engine-reference/godot/` before the Alpha story is written (Open Question 10) |
| Android | AccessibilityService / TalkBack | **P1.** The same | Not Started (Alpha) | The same condition |
| PC (Screen Reader) | NVDA / Windows Narrator | None committed | N/A | The desktop build is for playtesting. It may be used to test P1's names if AccessKit exposes them there |
| Xbox, PlayStation 5, Steam | — | None | N/A | Not target platforms |

**P1: the names the specs give.** Each element exposes this text as its accessible name; menu buttons and nodes use the engine's UI controls, so they are focusable by the platform reader.

| Screen | Element | Accessible name |
|---|---|---|
| World Map | Each node | "[level name], [Locked / Unlocked / Beaten], [n] stars"; a Locked node is named by number ("Level 4, Locked") |
| World Map | Settings, Collection buttons | The button's label |
| Level HUD | Pause button (icon only) | Its label |
| Level HUD | Title tag | The level title |
| Level HUD | Strength bar | "You [N], rival [N]" |
| Level HUD | Strip message | Announced once when it appears |
| Menus | Each overlay | Announces its header or text on opening; focus stays inside the open overlay |
| Menus | Each button | Its label |
| Menus | Each star (UAT-2) | "[goal]: new / held / missed / not on this level" |
| Menus | Time line | "Time 1 minute 30.5 seconds, best 1 minute 12 seconds" |
| Collection | Back (icon only) | Its label |
| Collection | Race card | "[race], [Locked, [price] diamonds / Owned / Leading], [selected]" |
| Collection | Counters | "[amount] gold" / "[amount] diamonds" |
| Collection | Unit card | "[unit], [tier], level [n] of 5, speed [percent], strength [n] of 3, [veteran lines]" (the speed and strength icons carry no visible word, so this is their only text) |
| Collection | Buttons | Label and price; when greyed, "[N] more needed" |
| Collection | Reveal | Announces "[race] unlocked" |

The Level table itself (keeps, ropes, pawns) is not read out: a real-time table cannot be read keep by keep (`design/ux/level-hud.md`, Accessibility). See Known Intentional Limitations.

---

## Per-Feature Accessibility Matrix

One row per system in `design/gdd/systems-index.md`. Systems with no screen of their own are addressed through the screen that draws them. "Addressed" means the concern has a requirement here and a rule in a GDD or spec; it does not mean built or tested.

| System | Visual Concerns | Motor Concerns | Cognitive Concerns | Auditory Concerns | Addressed | Notes |
|--------|----------------|---------------|-------------------|------------------|-----------|-------|
| Touch & Mouse Input | Drag preview, ring, cross and trail must not rely on colour (V7) | Keep hit area (M1); adjustable radius (M3); drag is required to tie | What the preview shows is what release does | Tie and cut sounds (A2) | Yes, with Open Question 6 | F1b, I1, F6 |
| Screen Flow & Scene Manager | Cover and overlay fades are brightness only (V9) | Back handling (M5) | Input is locked only during fades of 0.2 s or less | None | Yes | — |
| Level HUD | Text size (V1, V2); tag contrast (V3); owner by shape (V7); flashes (V8); reduced motion (V9) | Pause button 96 px (M1, M2) | One message at a time (C3); pause (C1) | All HUD sounds have visuals (A2) | Yes, with Open Question 1 | `design/ux/level-hud.md` |
| Menus & Screens | Text size and contrast (V1 to V5); star looks by shape (V7); reduced motion (V9) | Button size and spacing (M1, M2); safe defaults (M6) | No timers (C2); one question per box | UI tick (A2) | Yes | `design/ux/menus.md` |
| World Map & Regions | Node states by shape (V7); name tags at 24 px (V1); pulse fallback (V9) | Nodes 96 px, 104 px apart (M1, M2); top-of-map reach for later regions | Current node marked; lock hint says what to do | None designed | Yes, with World Map spec Open Question 7 | `design/ux/world-map.md` |
| Collection & Upgrade Screens (UAT-2) | Card states, pips and currencies by shape (V7); text rule (V1, V2); reduced motion (V9) | Targets (M1); Back in the far corner on iOS | Price always on the control; "N more" (C3); icons-only stats | None designed | Yes, with Open Question 7 | `design/ux/collection.md`; playtest question 11 there |
| Troop Generation, Keep Levels, Rope Links, Troop Marching & Clashes, Level State & Match Flow | Drawn by Level HUD: counts, slot runes, ropes, pawns, capture effects (V7, V8, V9) | Played through Touch & Mouse Input | Real-time pace; refusal reasons in text (C3) | Their sounds are in the SFX audit (A2) | Yes, through Level HUD | No surface of their own |
| Rival AI | None (drawn as the rival's ropes and pawns) | None | Sets the pace of the match; no difficulty option | None | Yes; limitation recorded | Known Intentional Limitations: difficulty options |
| Campaign Level Data | Keep spacing and band limits protect touch areas and text (M2) | Minimum keep spacing (I2) | None | None | Yes | B5c to B5e, B6 |
| Unit Roster & Stats, Factions, Unit Cards & Upgrades, Faction Collection & Unlocks (UAT-2) | Race sprites and veteran marks by silhouette (V7) | None of their own | Drawn by the Collection | None | Yes, through the Collection and Level HUD | — |
| Currencies & Economy, Stars & Rewards (UAT-2) | Coin against gem; star looks (V7); numbers never abbreviated | None | Count-up is display only and skippable (C2) | None | Yes, through Menus and the Collection | — |
| Save & Progress | Message boxes follow Menus' rules | Delete progress is confirmed (M6) | Every message says what happened | None | Yes, through Menus | — |
| Settings (Vertical Slice) | Must follow V1 to V5, V7 | Must follow M1, M2 | Home of the reduced-motion and touch-radius controls | Home of the volume controls (A1) | Not yet: no GDD | Open Question 2 |
| Audio (Vertical Slice) | None | None | None | A1, A2 | Not yet: no GDD | Open Question 8 |
| Feedback & Juice (Vertical Slice) | Flash cap (V8); a reduced-motion fallback for every effect (V9) | Optional haptics, switchable off | Effects must not hide plaque numbers | Every sound paired with a visual (A2) | Not yet: no GDD | Open Question 1 |
| Tutorial & Onboarding (Vertical Slice) | Must follow V1 to V9 | No forced timed gesture | Hints retrievable or repeatable | No audio-only instruction | Not yet: no GDD | Add a row's detail when its GDD is written |
| Mobile Platform Integration (Vertical Slice) | Safe area (V10) | System Back and edge swipes (M5) | None | Audio focus and silent switch | Not yet: no GDD | — |
| God & Goddess Powers, Guardian Castles (Alpha) | New effects must meet V7, V8, V9; the guardian reveal splash must not flash | New targets must meet M1 | New rules must be readable at a glance | New sounds must meet A2 | Not yet: no GDD | These cannot be marked Approved with an unaddressed concern |
| Accessibility (Alpha) | Implements the reduced-motion toggle if Settings does not | Implements `touch_radius_setting` | — | — | This document is its requirements input | Its GDD should cite this file |
| Localization (Alpha) | 30% room; the string-freeze check flags any string that would draw below 24 px (V2) | None | Whole-sentence strings | None | Yes, by the text rule | — |

---

## Accessibility Test Plan

Every [UI] check retains its screenshot in `production/qa/evidence/`, taken on the minimum phone in portrait. "Fail" is any case outside the pass criterion.

| Feature | Test Method | Test Cases | Pass Criteria | Responsible | Status |
|---------|------------|------------|--------------|-------------|--------|
| V1 Text size | Automated view-model test plus screenshots | Every screen and overlay with the shipped strings file (UAT-1 language; UAT-2 language for the Collection) | No string is drawn below 24 logical px | qa-tester | Not Started |
| V2 Overflow floor | Automated, with test strings | A Win header 40% over length; a 70-character and a 120-character strip string; the Collection status line lengthened until it overflows | Each stays on its allowed lines, never draws below 18 px, ends in an ellipsis when cut, and one report line names the key | qa-tester | Not Started |
| V3, V4 Text contrast | Contrast checker on final colour values and on screenshots | Every text and background pair, including tags over snow, and labels, capture words and "+N" under the Pause dim | Body text at least 4.5:1; large text (48 px, or 38 px bold, and larger) at least 3:1; no text sits directly on art, a splash or a dim | ux-designer | Not Started |
| V5 UI and graphic contrast | Contrast checker on screenshots | Primary and secondary button edges; Retry on the Lose card; plaque numbers on the dimmed table; padlock, banner, pips, slot runes, star looks, the Pause and Back glyphs | Each at least 3:1 against the surface next to it; Retry's ratio is the highest of any button on the Lose card (Menus AC15) | ux-designer, art-director | Not Started |
| V7 Never colour alone | Greyscale copies of screenshots, shown to a tester who has not seen the colour version | gv-03 mid-match; the World Map with all five node states; Win and Lose; the four star looks; Collection first visit and Locked `short`; each of the four regions' ground once art exists | The tester names the owner of every keep, rope and pawn, tells every state in the audit table apart, and says which side of the bar is the player's, with no error | qa-tester | Not Started |
| V7 Colour-vision simulation | Protan, deutan and tritan simulation of the same screenshots (art bible §4, Test) | The same set, in the first art pass | No pair in the art bible's "pair at risk" table is confused when its backup cue is visible | art-director | Not Started |
| V8 Flash limit | Frame capture at 60 fps, counted | gv-05 with one keep under four ropes, through that keep's capture; the conquest sequence; the Win sequence; a Collection reveal and upgrade | No element changes between bright and dark more than 3 times in any 1 s window | qa-tester | Not Started |
| V9 Reduced motion | Manual, flag on, compared row by row with the fallback table | World Map at rest and a locked tap; a full match on gv-03; Pause, Win (UAT-2), Lose; a Collection upgrade and reveal | Every row of the fallback table is as written; nothing moves at rest on any screen; ropes, send pulses and cuts still animate | ux-designer | Not Started |
| V10 Layout on supported displays | Screenshots on a 9:16 and a 19.5:9 phone | Every screen | Nothing is cut off; every control is inside the safe area; the frame is letterboxed, never stretched | qa-tester | Not Started |
| M1 Target size | Automated measurement of hit areas | Every tappable element on every screen; `keep_hit_radius` set to 30 in test data | Every hit area is at least 96 logical px on its short side; the bad value stops a development build with an error naming I1 (shipped builds clamp to 48 and log) | qa-tester | Not Started |
| M2 Target separation | Automated measurement | All menu overlays; the shipped map; Pause against keeps on the five Green Vale levels | No two hit areas overlap; menu buttons at least 16 px apart; the Pause rectangle intersects no keep's touch circle at `keep_hit_radius` | qa-tester | Not Started |
| M3 Touch radius | Automated hit tests | Default setting: a press 65 px from a keep's lifted centre and one 95 px away. Setting 120 on a level whose smallest spacing is at least 240: presses 119 px and 121 px away. Setting 120 on a level with a smallest spacing of 200. Setting 120 on gv-04: a press inside the Pause square that is also inside a keep's enlarged area | Default: hit, miss. At 120: hit, miss. At spacing 200 the radius is 100. The Pause press pauses and starts no touch on the table. `keep_hit_radius`, rope rules and loader checks are unchanged by the setting | qa-tester | Not Started |
| M4 One-handed play | Manual, phone held in one hand, thumb only | Launch to a won level, a lost level, a retry, Pause and Quit; from UAT-2 an upgrade and an unlock | Every step is completed with one thumb; no step needs two fingers, a long press or a second hand | qa-tester | Not Started |
| M5, M6 Back and slips | Manual | The phone's Back on every screen and overlay; a press slid off each button type; Quit, Delete progress and Unlock | Back does what the visible button does; a slid-off press sends nothing; each destructive action opens a confirmation where Back answers No | qa-tester | Not Started |
| C1 Pause | Manual | Pause by button and by Back during a Running match on gv-01 and gv-05 | The match freezes on that step; the bar and strip stay visible under the dim; Resume returns to the same state | qa-tester | Not Started |
| C2 No UI timers | Manual, no input for 60 s | Title, Pause, Win, Lose, each confirmation and message box, the Collection | No overlay closes and no choice is made without input; Win buttons act from the frame the fade ends | qa-tester | Not Started |
| C3 Refusals in text | Manual | A refused tie for each refusal reason; a greyed Upgrade and Unlock | Each shows its reason as text ("N more", or the strip line) with no reliance on sound or colour | qa-tester | Not Started |
| A1 Volume controls (Vertical Slice) | Manual | Music to zero with SFX up; SFX to zero with music up; restart the app | Each bus is silent at zero while the other still plays; both values survive a restart | qa-tester | Not Started |
| A2 Sound off | Manual, device muted | A full level from tie to result on gv-03, by a tester new to the level | The tester completes the level and can state, for each event in the SFX audit, what happened, from the screen alone | qa-tester | Not Started |
| P1 Accessible names (Alpha) | Manual with VoiceOver and TalkBack on | Each element in the P1 table | Each announces the listed name; focus does not leave an open overlay; no icon-only control is announced as "button" with no name | ux-designer | Not Started |
| Playtest observation | UAT-1 and UAT-2 playtests | Missed taps on keeps and buttons; whether testers read the strip; whether testers tell owners apart | Recorded per tester; findings feed the post-UAT tier review. Not a pass/fail gate | producer | Not Started |

---

## Known Intentional Limitations

| Feature | Tier Required | Why Not Included | Risk / Impact | Mitigation |
|---------|--------------|-----------------|--------------|------------|
| Full input remapping | Standard | A touch game with two gestures and no buttons to rebind; mouse and keyboard are for desktop playtesting only | Low on phones. Players who use switch access or an external controller cannot play | Simple one-finger gestures (M4); large targets (M1, M3) |
| Subtitles | Basic (when voice exists) | The game has no voice | None today | If voice is added, subtitles become a Basic requirement in this document before the voice ships |
| Colourblind mode (palette swap) | Standard | Deferred until after the UAT playtest; the palette is built so colour is never the only cue | Medium: about 8% of men have a colour-vision deficiency; Royal Blue and Crimson are almost equally bright (art bible §4) | V7 and its greyscale and simulation tests are release criteria; revisit after UAT |
| Player-adjustable text size and UI scaling | Standard | Deferred until after the UAT playtest; needs every layout to reflow | Medium: 24 logical px is about 12 dp, small for low-vision players and for older players | V1 as a floor with no exceptions; 30% layout room already reserved for longer strings; revisit after UAT with playtest findings |
| High contrast mode | Comprehensive / Exemplary | Above the tier | Low to medium | V3 to V5; opaque Ink tags on the table |
| Difficulty options, game speed, extended timing | Standard | Not designed; the rival's pace is level data (Campaign Level Data: think, aggro) | Medium: a real-time game against an AI excludes some players with motor or cognitive disabilities | Pause at any time in a Running match (C1); losing costs only a retry; revisit after UAT with game-designer |
| A way to tie without dragging (tap-then-tap) | Standard | Named as possible by Touch & Mouse Input, not committed here | Medium: players who cannot hold a drag cannot tie | Short drags suffice (the target resolves along the line, F6); Open Question 6 |
| Full screen-reader play | Comprehensive | A real-time table cannot be read keep by keep | High for blind players: menus are named (P1) but the match is not playable by screen reader | P1 names from Alpha; stated honestly in store text if accessibility is described there |
| Tutorial persistence, 5 s reading time | Standard | Above the tier | Low: the three auto-dismissing texts repeat on demand | C3, C4 |
| Mono audio, SFX captions, hearing-aid mode | Standard / Comprehensive | Above the tier | Low while A2 holds: no information is carried by sound alone | A2 |
| HUD element repositioning | Comprehensive | Above the tier; the bands are fixed by level data checks (H1, H2) | Low | The Pause button also answers to the phone's Back |
| In-game brightness control, photosensitivity warning screen | Basic (template rows) | Phones set brightness at system level; V8 holds everywhere, so no warning is planned | Low | V8 and its frame-count test |

---

## Audit History

No accessibility audit has been run. The first is due before the UAT-1 build's stories close (the V and M rows marked UAT-1).

| Date | Auditor | Type | Scope | Findings Summary | Status |
|------|---------|------|-------|-----------------|--------|
| 2026-12-02 | ux-designer | Document review (not an audit) | The four UX specs, Touch & Mouse Input, Level HUD, Menus & Screens, art bible §4, the registry | Tier committed; the specs meet the committed rules on paper; ten open items listed below | Open items tracked under Open Questions |

---

## External Resources

| Resource | URL | Relevance |
|----------|-----|-----------|
| WCAG 2.1 (Web Content Accessibility Guidelines) | https://www.w3.org/TR/WCAG21/ | Source of the contrast ratios (SC 1.4.3, 1.4.11), use of colour (1.4.1) and the three-flashes limit (2.3.1) used here |
| Game Accessibility Guidelines | https://gameaccessibilityguidelines.com | Game-specific checklist by category and cost; reference for the post-UAT tier review |
| AbleGamers Player Panel | https://ablegamers.org/player-panel/ | User testing with disabled players, if the tier is raised after UAT |
| Colour Blindness Simulator (Coblis) | https://www.color-blindness.com/coblis-color-blindness-simulator/ | Free simulator for the V7 protan, deutan and tritan checks |
| Accessible Games Database | https://accessible.games | Research and examples of accessible game design decisions |
| Apple Human Interface Guidelines: Accessibility | https://developer.apple.com/design/human-interface-guidelines/accessibility | Platform guidance for target size and VoiceOver names (M1, P1) |
| Android accessibility for developers | https://developer.android.com/guide/topics/ui/accessibility | Platform guidance for target size and TalkBack names (M1, P1) |

---

## Open Questions

Nothing below adds a feature; each is a gap between this commitment and what the GDDs and specs currently say.

| # | Question | Owner | Deadline | Resolution |
|---|----------|-------|----------|-----------|
| 1 | V8: arrival flashes on a keep under several ropes can exceed 3 per second. Feedback & Juice needs a per-keep cap of 3 edge flashes per second (`design/ux/level-hud.md` Open Question 12). Until then, does the UAT-1 build need a provisional cap in Level HUD data? | Feedback & Juice (technical-artist); Level HUD for the interim | Before the UAT-1 build | Closed 2026-12-02: `keep_flash_gap` 21 match steps (0.35 s) in the Level HUD GDD (rule 7), capture bursts counted |
| 2 | V9, M3, A1: the reduced-motion flag, `touch_radius_setting` and the two volume controls have no player-facing control and no saved location. The specs place reduced motion and the touch radius with "Accessibility (Alpha)"; Settings is Vertical Slice. Which GDD owns each control, does the game also follow the phone's own reduce-motion setting, and in which milestone can a tester first turn each on? | ux-designer (Settings GDD), accessibility-specialist | Settings GDD (Vertical Slice) | Open |
| 3 | V1: art bible §7 (typography, iconography) is not written, so every type size and icon shape in the specs is provisional. §7 must keep 24 logical px as the laid-out minimum | art-director | Before the UAT-1 build | Open |
| 4 | V5: non-text contrast is computed only for Retry, the plaque numbers and the bar labels. Ratios for the padlock, banner, pips, slot runes, star looks and the Pause and Back glyphs wait for the art | art-director, ux-designer | First art pass (`/asset-spec`) | Open |
| 5 | V4: this document sets "large text" at 48 logical px (38 px bold), which is WCAG's physical size on this frame. `design/ux/level-hud.md` calls 24 px bold "large text" for the bar labels; their measured ratios (6.8:1, 5.1:1) pass the 4.5:1 body rule anyway, so nothing fails. Confirm the threshold and correct the spec's wording | accessibility-specialist, ux-designer | `/ux-review` of the Level HUD spec | Wording corrected in the specs and GDDs 2026-12-02; the 48 px / 38 px bold threshold still needs accessibility-specialist's confirmation |
| 6 | Touch & Mouse Input lists two further possible accessibility settings: `drag_threshold` as a player setting and a tap-then-tap way to tie. Neither is in this tier. Decide after UAT whether either joins the scope | user, game-designer | After the UAT-1 playtest | Open |
| 7 | M4: Collection's Back is top-left and iOS has no Back button; the top of the World Map is out of thumb reach once regions 2 to 5 have levels (`design/ux/collection.md` Open Question 7; `design/ux/world-map.md` Open Question 7) | ux-designer | First UAT-2 playtest on iOS; before region 2 content | Open |
| 8 | A1, A2: the Audio GDD does not exist. It must define the music and SFX controls (range, default, persistence, where mute sits) and keep a visual equivalent for every sound it adds; the SFX audit here is provisional until then | audio-director | Audio GDD (Vertical Slice) | Open |
| 9 | `design/gdd/level-hud.md` and `design/gdd/menus-screens.md` list inputs from the Accessibility system that this tier does not commit to (high-contrast mode and dims, text size and button size overrides, bar height). Mark those rows as beyond the committed tier, or remove them | game-designer, ux-designer | Next revision of those GDDs | Closed 2026-12-02: those rows now say "later tier, not committed" |
| 10 | P1: whether Godot 4.7's AccessKit integration exposes accessible names to VoiceOver and TalkBack on the mobile export targets is not confirmed from `docs/engine-reference/godot/`. If it does not, P1 needs another route or a formal revision of this document | godot-specialist, accessibility-specialist | Before the Alpha Accessibility story | Open |
| 11 | The Accessibility sections of the four UX specs still say "No accessibility tier is committed yet" and carry an open question for it. They should cite this document and close that question | ux-designer | With the next `/ux-review` | Closed 2026-12-02: the four specs cite this document and its tier |
| 12 | The registry's note for `min_font_px` describes only the overflow floor; the 24 px laid-out minimum and the 96 px target minimum are not registered as named values (I1 is stated as `48 ≤ keep_hit_radius`; `pause_hit_px` is 96). Register them, or record that the rule lives in this document | game-designer | Next registry pass | Closed 2026-12-02: `text_layout_min_px` 24 and `touch_target_min_px` 96 registered |
