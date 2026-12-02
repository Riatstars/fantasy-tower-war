# Menus & Screens

> **Status**: Approved (lean re-review 2026-11-29; its 7 recommended items applied the same day)
> **Author**: user + Claude
> **Last Updated**: 2026-11-29
> **Last Verified**: 2026-11-29
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Implements Pillar**: 3. Paint the map, grow the army (`design/gdd/game-concept.md` § Pillars): the Win overlay is where a level's reward is read; the Title and Pause keep the player "at the war table" (art bible §2)

## Summary

Menus & Screens draws every screen and overlay that is not the World Map or the Level: the Title, the Pause overlay, the Win and Lose overlays, the confirmation box, the message box and the transition cover (and, from the Vertical Slice, the Settings frame). It owns their layout, buttons and text, reads the result record and the stored best time to fill the Win and Lose overlays, and enables *Next level* from World Map's `is_unlocked`. It owns no flow (Screen Flow decides every move) and no data. It exists so a win is read as a reward and a loss as "again", in the frame register the art bible sets.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` (UAT-1) · Key deps: `Screen Flow & Scene Manager, Level State & Match Flow, Save & Progress, World Map & Regions, Campaign Level Data, Touch & Mouse Input, Stars & Rewards (UAT-2)`

## Overview

Menus & Screens is the frame around the game: the screens and overlays the player passes through between and around matches. Screen Flow & Scene Manager decides which of them is showing and what every button does; this GDD decides what each one looks like, what it says and how its buttons are laid out. In UAT-1 that is seven things: the Title (splash art, the game's name, Start, the controls for this device), the Pause overlay (Resume, Restart, Quit over the dimmed, frozen table), the Win overlay (the level taken, this attempt's time beside the best, *Next level* and *World Map*), the Lose overlay (a forgiving card with *Retry* as the brightest thing on it), the confirmation box (one box, three texts), the message box (one text, *Continue*) and the transition cover that hides every screen change. All of them use the frame register from the art bible: dark wood, parchment, rune dividers, anime splash where a moment is earned, and primary buttons in royal blue edged with gold because moving forward is the player's own move. Every string comes from the strings table so the writer and localization can change them without code. Without this system the game would have rules and a map but no door.

## Detailed Design

### Core Rules

1. **Scope.** This GDD draws the Title, Pause, Win, Lose, Confirmation, Message box and the transition cover, and from the Vertical Slice the Settings frame (its contents are the Settings GDD's). The World Map screen is World Map & Regions'; the Level screen is Level HUD's; the UAT-2 Collection screens are their own GDD. Screen Flow owns every transition, payload and Back rule; this GDD never decides where a button goes, only how it looks and what it says. It owns no data: results come from Level State's record and Save & Progress, names from Campaign Level Data, unlock state from World Map.
2. **The Title**: the heroes-and-gods splash (art bible §2) as the background; the game's name; a one-line tagline (placeholder "Rope your keeps. Take the table.", the prototype's; the writer owns it); the **Start** button (primary) going to the World Map (Screen Flow rule 9); the **controls list** for the current device (Touch & Mouse Input UI: touch — drag to tie, swipe or tap a rope to cut; computer — left-drag to tie, right-click or right-drag to cut); a small version string; a Settings button slot (Vertical Slice). There is no New game / Continue choice: one profile exists (Save & Progress), and Start always continues. Save's one-time messages show over the Title before anything else (Screen Flow rules 9, 12).
3. **The Pause overlay**: the Level frozen beneath a Deep Wood dim at about 45% (art bible §4; lowered from 55% on 2026-12-02 so the band's text keeps 4.5:1 under it); a parchment panel with "Paused" and the level's title ("Green Vale 3 · Crossroads", Campaign Level Data); from UAT-2 two time lines in a fixed slot under the level's title (decided 2026-11-29: the `time` goal is readable only in Pause, never on the HUD; closes Stars & Rewards Open Question 1): the match's elapsed time, "Time {time}" (key `pause_time`; Level State's read-only `elapsed_time()`, "Time 0:00.0" while Armed), and, when the level has a `star_time`, "Star time {time}" (key `pause_star_time`), both in F3's format and read once when Pause opens; the slot is empty in UAT-1 and keeps its height in every build, so the buttons never move; buttons **Resume** (primary), **Restart**, **Quit**; a Settings slot (Vertical Slice). The panel does not repeat the strength bar's numbers (decided 2026-11-29: the bar stays visible under the dim). Back and the Pause key both act as Resume (Screen Flow rule 6). Restart and Quit open the confirmation (rule 6 below; Restart keeps its confirmation, decided 2026-11-22).
4. **The Win overlay**: the frozen table beneath a warm amber dim at about 45% so the conquered table shows through (art bible §2 Victory, §4); a header naming the level as taken ("Crossroads taken!"; the writer owns the form); **"Clear!"** above **this attempt's time** and the **best time**, as F1 ("Clear!" then "1:30.5 · best 1:12.0"; the same on every win, decided 2026-11-22: no "First clear!" or "New best!" variants); a **star row** in a fixed slot, filled from Stars & Rewards' read-only `win_report()` (its rule 8 and UI Requirements; decided 2026-11-26): three stars in the fixed order `win`, `time`, `clean`, each in one of four looks chosen by F4: *new* (first held by this win), *held* (held before this win, whatever this attempt did), *missed* or *unavailable* (the `time` star on a level with no `time` goal; never drawn as missed). There is no fifth look: what this attempt did is read from the lines under the time line (decided 2026-11-29): a **star time line** with the level's `star_time`, a **keeps-lost line** when the `clean` star draws missed, and a **gold line** (all three F5). There is no diamond line: diamonds show only in World Map's conquest sequence. The four star looks are Stars & Rewards' (its Visual/Audio) and the placement is the UX spec's. In a build without Stars & Rewards (UAT-1) the slot is empty and no gold line is drawn (decided 2026-11-22: the slot keeps the layout stable), so filling it never moves the buttons. The overlay reads `win_report()` once, when it opens, and draws from that copy until it closes (Stars & Rewards drops the report on the next `start(level_id)`, which *Next level* sends while the overlay is closing). The report is absent when the view model is given no Stars & Rewards provider (a UAT-1 build); an absent or empty report draws as UAT-1. From UAT-2 the stars held before this win are drawn filled from the overlay's first frame; the new stars fill one by one in row order (`star_fill_time` each), the first starting on the frame the overlay fade ends; then the gold line counts up (`gold_count_time`), starting on the frame the last new star is full, or on the frame the overlay fade ends when no star is new; the buttons act from the end of the overlay fade and never wait for either, and a tap elsewhere on the overlay jumps both to their end. Buttons **Next level** (primary, shown only when F2 is true) and **World Map** (secondary, also when it is the only button; decided 2026-12-02). Back acts as World Map (Screen Flow table). After a region's last level there is no *Next level* and the map plays the conquest (World Map rule 6).
5. **The Lose overlay**: a cool slate dim at about 60%, low contrast, no accent gold (art bible §2 Defeat: "regroup and go again, never shame"); a furled blue banner on a weathered card; a short header ("The keep fell."; writer); this attempt's time, drawn as "Time {time}" in F3's format (key `lose_time`, owned here; the writer owns the wording), shown and never stored (Level State rule 5); buttons **Retry** (primary, in blue and gold, the brightest thing on the card) and **World Map**. Back acts as World Map. The brief's revive (a rewarded ad or gems) is after UAT and would add one button here (Open Question 3).
6. **The confirmation box**: one parchment box used for Quit, Restart, Delete progress and, from UAT-2, a race unlock (Screen Flow UI), with a text line per cause — Quit: "Leave this match? Its progress will be lost."; Restart: "Restart this level? Its progress will be lost."; Delete progress: Save & Progress' text; Unlock: Faction Collection & Unlocks' text, "Unlock the [race name] for [price] diamonds? This cannot be undone.", asked by Collection & Upgrade Screens (its rule 7) — and two buttons, **Yes** and **No**. **No is the default and matches Back**; No is drawn primary (the safe move is the forward move here), Yes in plain Dark Wood. The box is placed so that No sits where the button that opened it was (Restart, Quit, Delete progress, Unlock) and Yes sits clear of that button, below No, so a repeated tap answers No (decided 2026-12-02; coordinates in `design/ux/menus.md`, Confirmation box). Nothing destructive is ever one tap away.
7. **The message box**: one text and a **Continue** button, over any screen (Screen Flow rules 11, 12). The newer-version message also has a **Delete progress** button (secondary), which opens the Delete confirmation (rule 6) with Save & Progress' newer-version text (its rule 11; UAT-1 has no Settings, decided 2026-11-22). Texts come from Save & Progress ("Your progress was restored from a backup.", "Your progress could not be read and has been reset.", "This save is from a newer version of the game. Progress this session will not be saved.", the write-failure text "Progress could not be saved. Check free space on your device.", and from UAT-2 the migration text "Your progress was updated: +{gold} gold, +{diamonds} diamonds") and the load-failure error. **The migration text carries two numbers** (decided 2026-12-02): Save & Progress owns its key `msg_progress_updated` and its placeholders `{gold}` and `{diamonds}` (its rule 14), Screen Flow passes the key and the two amounts, and this GDD fills them in as whole numbers in the format the gold and diamond counters use. An amount of 0 is never drawn: Save & Progress sends a single-amount key instead (`msg_progress_updated_gold`, `msg_progress_updated_diamonds`) and sends nothing when both are 0. The box has one Continue button and the same layout as the other messages; the longest case (two six-digit amounts) must fit the box's 1 to 6 lines at 28 px with the 30% room of rule 10. Several messages show one after another (Screen Flow's queue). A message raised during Level State's Ending, while an overlay is open or during a transition waits, and shows over the next screen that has no overlay (Screen Flow rule 1), so a message box is never drawn over another overlay.
8. **The transition cover**: one full-screen cover in dark wood and parchment, never black or white (Screen Flow Visual/Audio), faded in and out at Screen Flow's timings (about 0.15 s each). It carries no text or spinner in UAT-1; Screen Flow keeps it up while a screen loads.
9. **Buttons.** Primary buttons are Royal Blue edged in Heraldic Gold; secondary buttons Dark Wood with a Light Wood bevel and a pressed state; Crimson is never a button colour (art bible §4). A button shows its press state on the frame of the tap (Screen Flow Game Feel). Every button is at least the touch minimum Touch & Mouse Input sets (about 9 mm: 96 logical px on the short side, `design/accessibility-requirements.md` M1). Every screen or overlay with a Back action shows a visible control for it (Screen Flow UI), so nothing depends on the phone's Back.
10. **Text.** Every string on these screens comes from the strings data file (one plain file, one language in UAT-1; Localization is an after-UAT system, decided 2026-11-22) with room for 30% expansion kept for it; the strings data file holds the text; the GDD that defines a message owns its key, placeholders and draft wording; the writer owns the final wording; this GDD and Level HUD only draw it (Level HUD rule 15). The placeholders above are marked as such in the table. Times use F3's format. No text is drawn from code.
11. **Layout.** Everything lays out inside the 720 × 1,280 portrait frame and respects the display's safe area. Overlay panels are centred (the confirmation box is centred across only: down the frame it is placed by its No button, rule 6), at most `panel_max_w` (600) px wide, and on Pause the panel's rectangle never overlaps Level HUD's top band (the strength bar, `hud_top_px`) or its bottom strip (`hud_bottom_px`), as Level HUD draws them on that level, so the player may read the state they paused in. Of the screens this GDD draws, only the Title and the Win overlay carry splash art (art bible Principle 3); the World Map's conquest sequence and the Collection's reveal are the other splash moments, owned by their GDDs.
12. **Read, never write.** The Win and Lose overlays read the result record Level State passes and the stored best time Save already merged, through Save's read-only getter `best_time(level_id)` (Level State rule 6 records before the overlay). From UAT-2 the Win overlay also reads Stars & Rewards' read-only `win_report()` (rule 4; decided 2026-11-26), which describes the win Level State has just scored. This GDD never writes to any system. Of Save & Progress, Stars & Rewards, World Map and Level State it calls only three read-only getters: `best_time(level_id)`, `win_report()` and `is_unlocked` (F2). From UAT-2 the Pause panel also reads a fourth, Level State's read-only `elapsed_time()` (its F3), once when Pause opens (rule 3; decided 2026-11-29). Campaign Level Data lookups (names, `next`, `region`, and from UAT-2 `stars.time` for the Pause panel) and the strings file are data reads.
13. **Data.** Dims, panel width (`panel_max_w`), `press_time`, `star_fill_time`, `gold_count_time`, `min_font_px` and button sizes are data (`menus.tres`); the fade times are Screen Flow's (`overlay_fade`, `cover_fade`, its Game Feel); strings are the table's. Nothing is hardcoded.

### States and Transitions

This GDD has no state machine; Screen Flow's table is the authority. Each screen or overlay here has only a **presentation state**:

| Screen / overlay | Opening | Open | Closing |
|---|---|---|---|
| Title | Behind the cover's fade-in | Interactive; messages may sit on top | Cover fades out on Start |
| Pause, Win, Lose, Confirmation, Message box | Fade and slight scale, about 0.2 s (Screen Flow) | Interactive; the screen beneath is frozen and dimmed | Reverse fade, about 0.2 s |
| Transition cover | Fade in about 0.15 s | Opaque; held while loading | Fade out about 0.15 s |

During Opening and Closing, buttons are drawn but Screen Flow has input locked (its rule 4), so a double tap never fires twice. A button's press state lasts `press_time` (0.08 s) and is shown even if the transition starts on the same frame.

### Interactions with Other Systems

| System | Direction | What flows | Owner of the interface |
|---|---|---|---|
| Screen Flow & Scene Manager | both | In: which screen or overlay to show, with its payload (level id, result record, confirmation cause, message text, "where from"); the pause and lock state. Out: button taps as the requests Screen Flow's table names (Start, Resume, Restart, Quit, Yes, No, Continue, Next level, World Map, Retry) | Screen Flow owns the flow; this GDD draws |
| Level State & Match Flow | in | The result record `{outcome, level_id, stars, time}` carried by Screen Flow to the Win or Lose overlay | Level State |
| Save & Progress | in | The stored best time for the level, read with `best_time(level_id)` (for F1; a time, or none for a level never won); the one-time message texts, from UAT-2 with the key and the two amounts of the "progress was updated" message (rule 7); the Delete-progress confirmation text | Save & Progress |
| World Map & Regions | in | `is_unlocked(next(level))` for the *Next level* button (F2) | World Map |
| Campaign Level Data | in | Level name, region name and order for the Pause and result headers; `next(level)` | Campaign Level Data |
| Touch & Mouse Input | in | Taps on buttons (through Screen Flow's routing); the controls list text per device; the touch minimum | Touch & Mouse Input |
| Settings (Vertical Slice) | out | The Settings frame (panel, Close, Back) around the Settings GDD's contents; Delete progress hidden when opened from Pause | Settings owns contents |
| Stars & Rewards (UAT-2) | in | `win_report()`, read-only, read once when the Win overlay opens, for its star row, star time line, keeps-lost line and gold line (rule 4, F4, F5). No diamond line: diamonds show in World Map's conquest sequence | Stars & Rewards owns the report; this GDD draws |
| Currencies & Economy (UAT-2) | in | The number format of the gold line (the full amount with a thousands separator, its UI Requirements); no call: the amounts come from `win_report()` | Currencies & Economy owns the format |
| Level HUD | in | The place of the top band and the bottom strip (`hud_top_px`, `hud_bottom_px`), which the Pause panel never overlaps (rule 11, edge case) | Level HUD |
| Faction Collection & Unlocks (UAT-2) | in | The race-unlock confirmation text (rule 6) | Faction Collection & Unlocks |
| Collection & Upgrade Screens (UAT-2) | out | The confirmation box for a race unlock (rule 6), button styles and `press_time` | Collection & Upgrade Screens asks; this GDD draws |
| World Map & Regions, Collection & Upgrade Screens | out | `overlay_closed(kind)`, raised from UAT-1 on the frame an overlay, the confirmation box or a message box finishes its `overlay_fade` close; `kind` is `pause`, `win`, `lose`, `settings`, `confirmation` or `message` (added 2026-11-29). The World Map starts a waiting conquest sequence on it (its rule 6); the Collection starts the unlock reveal on it once no message box is open or waiting to show (Screen Flow's `message_pending()`; its rule 8; UAT-2); the World Map likewise asks `message_pending()` before a waiting sequence (its rule 6). Named in Screen Flow's Interactions table | This GDD raises; the screens react |
| Audio (after UAT-1) | out | Events: `button_pressed`, `overlay_opened(kind)`, `overlay_closed(kind)` (the last also raised from UAT-1 for the World Map and the Collection, row above) | Audio |
| Strings data file | in | Every string on these screens (one plain file, one language in UAT-1) | The writer; Localization takes it over after UAT |
| Accessibility (Alpha) | in | Within the committed tier (`design/accessibility-requirements.md`, Basic with extras): the reduced-motion flag. Later tier, not committed: button size and text size overrides, high-contrast dims | Accessibility |
| Tutorial & Onboarding (after UAT) | in | May add a first-run panel over the Title | Tutorial |

## Formulas

### F1. Win time line

The best_time_label formula is defined as, with `t` this attempt's time and `best` the level's stored best time after Save's merge (which happens before the overlay opens):

```
title = "Clear!"
line  = format(t) + " · best " + format(best)
```

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t | float, s | ≥ 0.0, to 0.1 | calculated (Level State F3, in the result record) | This attempt's time |
| best | float, s | ≥ 0.0 | calculated (Save & Progress `best_time(level_id)`, merged) | The level's best stored time; never none here, because the first win sets it before the overlay opens |

**Output Range:** one fixed title and one line. Because Save keeps the better time (its rule 5), after the merge `best ≤ t` always holds; on a first clear, a new record or a tie, `best = t` and both times read the same. No label depends on `plays` or on the best before the merge (decided 2026-11-22), so a win after a loss reads like any other win. A loss never reaches F1 (no best is shown on the Lose overlay).
**Example:** stored best 72.0, this win 90.5 → "Clear!" / "1:30.5 · best 1:12.0"; this win 70.0 → `best` becomes 70.0, "Clear!" / "1:10.0 · best 1:10.0"; a first clear in 95.0 → "Clear!" / "1:35.0 · best 1:35.0".

### F2. Next level enabled

The next_level_enabled formula is defined as:

`show_next = next(level) ≠ none ∧ region(next(level)) = region(level) ∧ is_unlocked(next(level))`

**Variables:** `next(level)` (Campaign Level Data F4, which crosses into the next region); `region(level)` (Campaign Level Data); `is_unlocked` (World Map & Regions F1, evaluated after this result is recorded).
**Output Range:** true or false. After a win, `next(level)`'s `prev` is this level, now beaten, so `is_unlocked` is true whenever `next` exists: the button is hidden on a region's last level, even when `next` points into the next region (decided 2026-11-22), so a region's last win always returns to the World Map, which plays the conquest sequence (World Map rule 6); in UAT-1 gv-03's `next` is gv-04 in region 2, so the button is hidden there (2026-12-02), and gv-05 has no `next` at all. The World Map call is kept rather than assumed so a reordered campaign cannot show a button to a locked level (Screen Flow's "stale or forged request" edge case).
**Example:** win on gv-02 → `next` gv-03, same region, unlocked → *Next level* shown. Win on gv-03 → `next` gv-04, in region 2 → hidden. Win on gv-05 → `next` none → hidden; *World Map* is the only button.

### F3. Time format

The time_format formula is defined as:

`n = round(t × 10)` (whole tenths; exact, because Level State gives t = time_tenths / 10, so this recovers the integer even if the save file stores 60.299999…)

`format(t) = (n div 600) + ":" + two-digit ((n mod 600) div 10) + "." + (n mod 10)`

**Variables:** `t` (float, s, to 0.1); `n` (int, whole tenths, ≥ 0). **Output Range:** "0:00.0" upward; a 3-minute level reads "3:00.0". `t` < 0 or not a number is a programming error: it is logged once and formatted as 0 ("0:00.0"). **Example:** 90.5 → "1:30.5"; 72.0 → "1:12.0"; 60.3 → "1:00.3".

### F4. Star look (UAT-2)

The star_look formula gives each of the three stars (`win`, `time`, `clean`, in that order) one look from the copy of `win_report()` read when the overlay opens. The first row that matches wins:

| # | When | Look |
|---|------|------|
| 1 | the goal is *new* (first held by this win) | new |
| 2 | the goal is *held* (held before this win), met this attempt or not | held |
| 3 | the goal is `time` and the level's `star_time` is none | unavailable |
| 4 | otherwise (the goal is not held) | missed |

**Variables:** the report's per-goal *new* and *held* flags and its `star_time` (Stars & Rewards rule 8). The report's *met this attempt* flag changes no look (decided 2026-11-29: four looks only). **Output Range:** one of four looks per star; `win` is always *new* or *held* after a win. Row 2 before row 3 means a `time` goal held before a level lost its `star_time` draws *held* (Stars & Rewards keeps held goals when level data changes). **Example:** AC18's first report → `win` held, `time` held, `clean` new.

### F5. Reward lines (UAT-2)

Under F1's line, from the same report copy:

| Line | Shown when | Draft text (writer owns; keys owned here) |
|------|-----------|------------|
| Star time | `star_time` ≠ none | "Star time " + format(`star_time`) (F3); key `win_star_time` |
| Keeps lost | the `clean` star draws *missed* (F4) | "Keeps lost: [n]" with `n` = `keeps_lost`; key `win_keeps_lost` |
| Gold | `total` > 0 | both parts > 0: "+[total] gold ([star] stars + [win] win)", key `win_gold_split`; one part > 0: "+[total] gold", key `win_gold` |

**Variables:** `star_time` (s, whole tenths, or none); `keeps_lost` (int ≥ 0); `star` and `win` (int gold ≥ 0, the report's star gold and win gold); `total = star + win`. Numbers use Currencies & Economy's counter format (full amount, thousands separator). **Output Range:** 0 to 3 lines. A *missed* `clean` after a win means this attempt lost a keep, so the keeps-lost line always shows `n` ≥ 1; a `clean` held from an earlier win draws *held* and shows no keeps-lost line, whatever `keeps_lost` is. The gold line shows the full amount earned, even when `balance_cap` cut the add (Stars & Rewards edge case). **Example:** star 100, win 10 → "+110 gold (100 stars + 10 win)"; a replay that earns no new goal, win 10 → "+10 gold"; total 0 → no gold line.

### Timings and layout (data)

| Value | Baseline | Range | Owner |
|---|---|---|---|
| overlay_fade | 0.2 s | 0.1–0.4 | Screen Flow (its Game Feel); read here, not restated as data |
| cover_fade | 0.15 s (each way) | 0.1–0.3 | Screen Flow (its Game Feel); read here, not restated as data |
| press_time | 0.08 s | 0.05–0.15 | this GDD (`menus.tres`) |
| panel_max_w | 600 px | 480–680 | this GDD (`menus.tres`, rule 11) |
| star_fill_time | 0.25 s per new star | 0.1–0.5 | this GDD (`menus.tres`, rule 4; UAT-2) |
| gold_count_time | 0.6 s | 0.3–1.0 | this GDD (`menus.tres`, rule 4; UAT-2) |
| min_font_px | 18 px | 16–24 | this GDD (`menus.tres`). The overflow floor only: every string is laid out at 24 px or larger, and a string that exceeds its room scales down to this value before it truncates (game-wide rule, decided 2026-11-29; `design/ux/menus.md` Accessibility). A string that draws below 24 px is a defect to fix in the text or the layout |
| win_dim / lose_dim / pause_dim | 45% / 60% / 45% | ±10 points; `pause_dim` 35–47% only | art bible §4. Above 47% the Level HUD's band text falls below 4.5:1 under the Pause dim (`design/accessibility-requirements.md` V3) |

### Boundary check

Worked at the extremes (lens: systems-designer): F1 on a first clear shows `best = t`; `t` 0.0 (one step) formats "0:00.0"; a time over an hour formats "60:00.0" and beyond (no cap, matching Level State's no-timeout rule); F2 is false on a one-level campaign; F3 on a negative `t` logs and reads "0:00.0"; F4 on a report with no goal held but `win` cannot happen after a win (`win` is new or held); F5 on a total of 0 draws no gold line. No division except F3's integer `div` and `mod`; no loop.

## Edge Cases

- **If the Win overlay opens and Save's `flush()` had failed**: the result is merged in memory (Save AC8), so F1 still has `best`; the overlay shows it. Save's write-failure message, raised on the deciding step, waits through Ending and the overlay and shows over the next screen (Screen Flow rule 1).
- **If `is_unlocked(next(level))` is false after a win** (a reordered campaign, an edited file): *Next level* is hidden and *World Map* is the only button; nothing is logged here (World Map's rule handles the data).
- **If the level name is missing or too long**: the header falls back to "[Region] [order]"; text scales down to `min_font_px` (18) before truncating with an ellipsis; never two lines in the header.
- **If a message is raised while an overlay is open or during Ending**: Screen Flow holds it until no overlay is open (its rule 1), so this GDD never draws a message box over another overlay and only one dim layer is ever drawn.
- **If the player taps Yes and No on the confirmation on the same frame** (two fingers): Screen Flow's first-request-wins rule applies; the box draws one press state.
- **If the device is a desktop with a mouse**: the controls list on the Title reads the computer variant; Esc acts as Back (Screen Flow); no control has a hover state (the mouse is for desktop playtesting; game-wide pattern standard, decided 2026-12-02, `design/ux/interaction-patterns.md`).
- **If the display is not 9:16**: panels centre in the safe area; the Title splash is cropped from its centre, never stretched; the controls list and Start stay inside the safe area.
- **If a string exceeds its room** (in UAT-1 the one-language strings data file; after UAT another locale): the text scales to `min_font_px` and then truncates with an ellipsis; a string drawn below its laid-out size of 24 px or more is reported as a defect (decided 2026-11-29); after UAT, Localization's string-freeze check flags it before ship.
- **If the Pause overlay opens while the strip shows a refusal**: the HUD keeps it (Level HUD edge case); the Pause panel overlaps neither the strip nor the top band (rule 11).
- **If the app is backgrounded on the Title**: nothing changes (Screen Flow rule 7); the splash resumes.
- **If a result overlay is requested for a level with no stored result** (impossible after Level State rule 6, but the view model must not crash): `best` reads `t` and F1 shows "Clear!" / "t · best t".
- **If the player wins a region's last level (gv-03 and gv-05 in UAT-1)**: the Win overlay shows no *Next level* and its header is unchanged; the conquest celebration is the map's, not the overlay's. After gv-03 the map then clears region 2's fog; after gv-05 nothing follows, because no later region has levels.
- **If Settings (Vertical Slice) is opened from Pause**: the frame hides Delete progress (Save rule 11); the frame's Close returns to Pause (Screen Flow table).
- **If a UAT-2 build's `win_report()` is empty or absent when the Win overlay opens** (impossible after Level State's `score_win`, but the view model must not crash): the slot draws as in UAT-1, with no star and no reward line; nothing is logged here.
- **If Stars & Rewards drops or replaces the report while the Win overlay is still drawn** (*Next level* sends `start(level_id)` as the overlay closes): the overlay keeps the copy it read on opening, so the drawn row and lines never change.
- **If a grant was cut by `balance_cap`**: the gold line shows the full amount earned, as the report gives it (F5; Stars & Rewards edge case); the wallet's counters elsewhere show what was actually added.
- **If a level held its `time` goal and a later update removed its `star_time`**: the `time` star draws *held* (F4 row 2 before row 3) and no star time line is shown.

## Dependencies

| System | Nature | Direction | What this GDD needs or gives | GDD status |
|---|---|---|---|---|
| Screen Flow & Scene Manager | Hard | both | Which screen to show and its payload; button taps as its named requests | Approved |
| Level State & Match Flow | Hard | in | The result record | Approved |
| Save & Progress | Hard | in | Best time; message texts; delete text | Approved |
| World Map & Regions | Soft | in | `is_unlocked` for F2 | Approved |
| Campaign Level Data | Soft | in | Names, order, `next`, `region` | Approved |
| Touch & Mouse Input | Soft | in | Controls list text; touch minimum | Approved |
| Stars & Rewards (UAT-2) | Hard | in | `win_report()` for the Win overlay's star row, star time line, keeps-lost line and gold line (F4, F5) | Approved |
| Level HUD | Soft | in | The place of the top band and the bottom strip, kept clear by the Pause panel | Approved |
| Faction Collection & Unlocks (UAT-2) | Soft | in | The race-unlock confirmation text | Approved |
| Currencies & Economy (UAT-2) | Soft | in | The number format of the gold line (F5) | Approved |
| **Depended on by** | | | | |
| Collection & Upgrade Screens (UAT-2) | Hard | out | The confirmation box for a race unlock; button styles; `press_time` | Approved |
| Settings (Vertical Slice) | Hard | out | The Settings frame | Not yet designed |
| Tutorial & Onboarding (after UAT) | Soft | out | A first-run panel over the Title | Not yet designed |
| Accessibility (Alpha); Localization (after UAT) | Soft | out | Size hooks; the strings data file and its 30% room, which Localization takes over | Not yet designed |

**Bidirectional check.** Screen Flow names Menus & Screens throughout (UI Requirements, AC21). Save & Progress names it (Interactions: "Draws the message boxes"). Level State names it (UI Requirements, Interactions). World Map names it (Interactions, Dependencies, `is_unlocked`). Campaign Level Data names it (Interactions: name and order). Touch & Mouse Input names it (Interactions, Dependencies: the controls list and the touch minimum). Stars & Rewards names it (rule 8, Dependencies: `win_report()`). Faction Collection & Unlocks names it (Dependencies; its edit 8, the unlock text). Collection & Upgrade Screens names it (the confirmation box, `press_time`). Level HUD names it (Interactions and "Depended on by": the overlays are Menus & Screens', and its bands are kept clear by the Pause panel). Currencies & Economy names it (Interactions, Dependencies: the gain shown on the Win overlay). `systems-index.md` row 13 lists all ten this GDD depends on (re-checked 2026-11-29).

## Visual/Audio Requirements

*Art-director row applied (lens-specialists), from art bible §1–4; these screens are the frame register.*

**Principles that govern the frame** (§1, §3, §4):
- **Splash art is the payoff** (Principle 3): the Title's heroes-and-gods splash and the Win overlay's amber light are the two splash moments this GDD owns; Pause, Lose, the confirmation and the message box are plain frame UI. The register test: splash only where it rewards or frames conquest.
- **Colour belongs to whoever owns it** (Principle 1): the frame is warm and low in saturation (Dark Wood `#4A3226`, Parchment `#E6D6B0`, Ink Brown text); saturation appears only on primary buttons (Royal Blue edged Heraldic Gold) and in the player's blue banner on the Lose card. Crimson never frames or buttons.
- **Frame UI shape grammar** (§3): dark wood frames, parchment panels with rolled edges, rune dividers; buttons are wood slabs with a bevel. Clipped corners belong to the Table HUD, not here.
- **Overlay dims** (§4): Pause Deep Wood at about 45%; Win warm amber `#3A2408` at about 45% so the conquered table shows through; Lose cool slate `#18202E` at about 60%.

**Mood per screen** (§2):

| Screen | Mood row | Light | What is drawn |
|---|---|---|---|
| Title | Pause, menus, Title: "safe and in control, at the war table" | A bright splash | Heroes-and-gods splash, the name in gold-edged letters, parchment controls list, blue Start |
| Pause | same | Lamplit wood, low contrast | Deep Wood dim, parchment panel, three wood buttons, Resume in blue |
| Win | Victory: "triumph and generosity" | Warm amber dim; golden-hour | The taken level's name, times in Ink Brown, an empty star row slot (UAT-1; from UAT-2 the star row and the reward lines of F5), Next level in blue and gold; the frozen table glows through |
| Lose | Defeat: "regroup and go again, never shame" | Cool slate dim, no accent gold | A furled blue banner on a weathered card, a short line, Retry in blue and gold as the brightest thing, World Map in wood |
| Confirmation, Message | Pause row | Lamplit | A small parchment box; No or Continue in blue, Yes in wood |
| Cover | — | Dark wood and parchment, never black | A full-screen panel; no text in UAT-1 |

**Animation constraints:** overlays fade and scale slightly over `overlay_fade`; nothing bounces or overshoots (the frame is "steady, crafted"). From UAT-2 the Win overlay fills its new stars one by one over `star_fill_time` each, starting on the frame the overlay fade ends, then counts the gold line up over `gold_count_time` (§2 Victory row); neither ever holds the buttons, and a tap elsewhere on the overlay jumps both to their end (rule 4). In UAT-1 the slot is static. Text is the UI font at integer sizes.

**Audio** (Audio GDD, after UAT-1): a UI tick on every button, a soft wood thunk on overlay open, the Win fanfare and the Lose's hushed sting belong to the Audio GDD; the Title's music bed starts with the splash. Events raised: `button_pressed`, `overlay_opened(kind)`, `overlay_closed(kind)`.

📌 **Asset Spec** — after the art bible is approved, run `/asset-spec system:menus-screens` for the Title splash, the wood and parchment panel set, primary and secondary buttons, the Lose card and banner, the cover, and the icon set (Pause, Back, Settings).

## Game Feel

- **Answered at once.** A button shows its press on the tap frame and the transition starts the same frame (Screen Flow Game Feel). No screen here ever feels like it is thinking.
- **A loss is "again", not a verdict.** The Lose card is brief, cool and forgiving; Retry is the brightest thing on it and one tap away; the time is shown so the player sees how close it was. Playtest question (AC14): after a loss, do testers tap Retry without reading, or stop?
- **A win is read, then kept.** The Win overlay holds the frozen table in warm light long enough to read the time and the best; *Next level* is primary because moving forward is the player's own move (art bible §4). The reward itself (stars, gold) arrives in UAT-2; the slot is already there so it lands without a relayout.
- **Nothing destructive in one tap.** Quit, Restart and Delete progress each pass a box whose default is No. The cost is one extra tap on a deliberate action; the benefit is never losing a 2-minute level to a slip.
- **At the war table.** The Title and Pause are cosy and steady: the player should feel they can put the phone down here. No timers, no pulsing calls to action except the pulse World Map owns on its current node.

## UI Requirements

| Screen / overlay | Elements | Buttons (Screen Flow's requests) | Back shows as |
|---|---|---|---|
| Title | Splash, name, tagline, controls list (per device), version | Start (primary); Settings slot (VS) | — (Back ignored here) |
| Pause | Dim, panel, "Paused", level title; from UAT-2 the elapsed time and the level's star time (rule 3; the slot is empty in UAT-1) | Resume (primary), Restart, Quit; Settings slot (VS) | Resume |
| Win | Amber dim, header, "Clear!", this time · best (F1); from UAT-2 the star row (F4) and the star time, keeps-lost and gold lines (F5) from `win_report()` (rule 4; the slot is empty in UAT-1) | Next level (primary, F2), World Map | World Map |
| Lose | Slate dim, banner card, header, this time ("Time {time}", key `lose_time`) | Retry (primary), World Map | World Map |
| Confirmation | Box, one text line per cause | No (primary, default), Yes | No |
| Message box | Box, one text | Continue (primary); on the newer-version message also Delete progress (secondary) | Continue |
| Cover | Full-screen panel | — | — |
| Settings frame (VS) | Panel, Close | Close; contents by Settings | Close |

Every button meets the touch minimum (about 9 mm: 96 logical px, `design/accessibility-requirements.md` M1). All text from the strings table with 30% room; the placeholders this GDD names (tagline, Win and Lose headers) are flagged for the writer.

> **📌 UX Flag — Menus & Screens**: this system has UI requirements. In Phase 4 (Pre-Production), run `/ux-design menus` (Title, Pause, Win, Lose, Confirmation, Message box, cover) to create the UX spec before writing epics. Stories that reference these screens should cite `design/ux/menus.md`, not this GDD directly. Note this in the systems index for this system.

## Cross-References

| This GDD relies on | In | What it relies on |
|---|---|---|
| Screen Flow & Scene Manager | Rules 4, 6, 8–12; transitions table; Game Feel; UI Requirements; AC21 | Every button's destination; the box texts; fade timings; Back affordance; the cover |
| Level State & Match Flow | Rules 5, 6; UI Requirements; Open Question 4 | The result record; recorded before the overlay; best time shown (closed here) |
| Save & Progress | Rules 5, 11, 14; edge cases | Merge keeps the better time; delete text; the four message texts |
| World Map & Regions | Interactions (`is_unlocked`); Open Question 4 | F2; best time on the overlay (closed here) |
| Campaign Level Data | Rule 2; F4 | Names, order, `next` |
| Touch & Mouse Input | UI Requirements | The controls list per device; the touch minimum |
| Stars & Rewards | Rule 8; Visual/Audio; Game Feel; UI Requirements; edge cases (`balance_cap`, `star_time` changed); AC20 | `win_report()`; the four star looks; the fill then the count-up; what the Win overlay shows about stars and gold |
| Currencies & Economy | UI Requirements (counters) | The number format of the gold line |
| Faction Collection & Unlocks | Dependencies; its edit 8 | The race-unlock confirmation text |
| Level HUD | Rule 2 (`hud_top_px`, `hud_bottom_px`); edge cases (the strip kept on Pause) | Where the top band and the bottom strip sit, so the Pause panel avoids both |
| design/art/art-bible.md | §1 Principles 1 and 3; §2 Title, Pause, Victory, Defeat rows; §3 Frame UI grammar; §4 UI palette and dims | The frame register |
| prototypes/tower-war/index.html | title, panel, button | The tagline and layout the UAT-1 screens start from |

**Edits other documents need as a result of this GDD** (1–7 applied 2026-11-22):
1. `level-state-match-flow.md`: close Open Question 4 (the Win overlay shows the best time beside this attempt's; F1 here).
2. `world-map-regions.md`: close Open Question 4 (best time is on the Win overlay, not the map, in UAT-1).
3. `screen-flow-scene-manager.md`: UI Requirements line "Result overlays show the result record's stars and times" → stars from UAT-2 (the row is an empty slot in UAT-1); note Restart's confirmation is confirmed kept (its rule 8 stands; the task-list question is closed).
4. `touch-mouse-input.md`: name Menus & Screens as the owner of the Title's controls list.
5. `systems-index.md`: row 13 → Designed with the GDD link and the UX flag; add World Map & Regions, Campaign Level Data and Touch & Mouse Input (soft) to Depends On; progress tracker (UAT-1 13/13).
6. `production/task-list.md`: close the Restart two-step question (kept).
7. `design/registry/entities.yaml`: register `best_time_label` and `next_level_enabled` (formulas).
8. `design/registry/entities.yaml` (2026-11-29): `time_format` on whole tenths (F3); register `star_look` (F4) and the constants `star_fill_time`, `gold_count_time`, `min_font_px`.
9. `stars-rewards.md` (applied 2026-11-29): rule 8 says the *met this attempt* flag changes no look (F4); the "replay meets fewer goals" edge case and the Win overlay UI line read this attempt from the F5 lines; "gold lines" becomes "gold line". Its Interactions and Dependencies rows for this GDD name all four parts (star row, star time line, keeps-lost line, gold line).
10. `screen-flow-scene-manager.md` (applied 2026-11-29): UI Requirements, the confirmation box line names the UAT-2 race unlock as a fourth cause; the result overlays line says the Win overlay's stars and reward lines are read from `win_report()`, not from the result record (rule 4, F4, F5).
11. `level-hud.md` (2026-11-29): Interactions row for this GDD and a "Depended on by" row: this GDD reads the place of the top band and the bottom strip so the Pause panel overlaps neither (rule 11).
12. `design/registry/entities.yaml` (2026-11-29): `stars-rewards.md` added to `referenced_by` of `star_fill_time` and `gold_count_time` (its Game Feel restates both); this GDD added to `referenced_by` of `hud_top_px` and `hud_bottom_px`.
13. `systems-index.md` (2026-11-29): row 13 Depends On reads "Level HUD (soft: top band and strip place)" and adds Currencies & Economy (soft, UAT-2: gold line number format).

## Acceptance Criteria

Baseline data: the shipped campaign (the Green Vale, gv-01 … gv-03, and region 2, gv-04 and gv-05); `overlay_fade` 0.2 s; `press_time` 0.08 s; dims 45 / 45 / 60% (pause / win / lose; `pause_dim` 45%, never above 47%). Tags: **[Logic]** automated test in `tests/unit/` against the screen view models (texts, which buttons are shown, their styles); **[Integration: X]** in `tests/integration/`; **[UI]** retained screenshot in `production/qa/evidence/`; **[Playtest]** observed in UAT. `qa-lead` lens applied: every rule and formula has a criterion; boundaries are AC2, AC4, AC6.

- **AC1 [Logic] (F1)**: GIVEN a win on gv-03 with time 90.5 and stored best 72.0, THEN the Win overlay shows "Clear!" and the line "1:30.5 · best 1:12.0"; GIVEN time 70.0 (so best becomes 70.0), THEN "Clear!" and "1:10.0 · best 1:10.0".
- **AC2 [Logic] (F1 boundary)**: GIVEN a first clear in 95.0, or a win after earlier losses (plays > 1, never beaten before), THEN "Clear!" and "1:35.0 · best 1:35.0", and no "First clear!" or "New best!" text appears in any case; GIVEN time 0.0, THEN the time reads "0:00.0".
- **AC3 [Logic] (F2)**: GIVEN a win on gv-02, THEN *Next level* is shown and primary and *World Map* is shown; GIVEN a win on gv-04, THEN the same (its `next`, gv-05, is in its region); GIVEN a win on gv-05, THEN only *World Map* is shown; GIVEN a win on gv-03, the Green Vale's last level (whose `next` is gv-04, region 2's first level, unlocked), THEN only *World Map* is shown.
- **AC4 [Logic] (F2 boundary)**: GIVEN a win on gv-02 but `is_unlocked(gv-03)` returns false, THEN *Next level* is hidden.
- **AC5 [Logic] (F3)**: GIVEN 72.0 → "1:12.0"; 185.3 → "3:05.3"; 3,600.0 → "60:00.0".
- **AC6 [Logic] (rule 4 boundary)**: GIVEN any win in a build without Stars & Rewards (UAT-1), THEN the star row slot is present in the layout and draws no star and no reward line; GIVEN a `win_report()` with `win` and `time` held and `clean` missed, THEN the row draws three stars (held, held, missed) and every button's position equals its position in the UAT-1 case; GIVEN a UAT-2 build whose `win_report()` is empty or absent, THEN the slot draws as in the UAT-1 case.
- **AC7 [Logic] (rule 6)**: GIVEN the confirmation opens for Quit, THEN its text is "Leave this match? Its progress will be lost.", No is primary and default, Yes is plain; GIVEN Restart, THEN "Restart this level? Its progress will be lost."; GIVEN Delete progress, THEN Save & Progress' text.
- **AC8 [Logic] (rule 2)**: GIVEN a touch device, THEN the Title's controls list reads the touch variant; GIVEN a mouse, THEN the computer variant; GIVEN a fresh install and a returning player, THEN the Title shows the same single Start button.
- **AC9 [Logic] (rule 7)**: GIVEN Save raises "restored from backup", THEN a message box with that text and one *Continue* button shows over the Title before Start can be tapped.
- **AC9b [Logic] (rule 7, newer version)**: GIVEN Save raises the newer-version message, THEN the box shows Continue (primary) and Delete progress (secondary); WHEN Delete progress is tapped, THEN the confirmation shows Save & Progress' newer-version text with No as default.
- **AC10 [Logic] (rules 10, 13)**: GIVEN the tagline string changed in the strings table and `pause_dim` changed in the data file, THEN both take effect with no code change.
- **AC11 [Integration: Screen Flow] (rules 3, 9)**: GIVEN Pause open, WHEN Resume is tapped, THEN the press state shows on that frame and the overlay is closed within `overlay_fade`; WHEN Back is pressed, THEN the same as Resume.
- **AC12 [Integration: Screen Flow, Level State] (rule 4)**: GIVEN a win with deciding step D, THEN the Win overlay opens on step D + 90 with the record's time and the frozen table visible beneath an amber dim.
- **AC13 [UI] (rules 2–8)**: retained screenshots on the minimum phone of the Title (touch controls), Pause over a mid-match table, Win on gv-02 (both buttons, empty star slot, time and best), Win on gv-03 and on gv-05 (World Map only), Lose, the Quit confirmation, and a message box over the Title. Every button at or above the touch minimum (measured).
- **AC14 [Playtest] (Game Feel)**: after each loss in UAT-1, note whether the tester taps Retry within 3 s; 4 of 5 testers doing so on their first loss passes. Also ask: "Did the loss screen feel fair?"
- **AC15 [UI] (Visual/Audio)**: in the Lose screenshot, Retry's contrast ratio against the card (relative luminance) is at least 3:1 and higher than any other button's against the card, and Retry is the only saturated element on the card (text is excluded: Ink Brown on parchment is about 9.5:1 by design and must stay at 4.5:1 or better); in the Win screenshot, every keep's plaque number has a contrast ratio of at least 4.5:1 against its dimmed tag (about 5.0:1 computed; a 24 px number is not large text).
- **AC17 [Logic] (F3)**: GIVEN t 60.3, 0.1, 599.9, 90.5 and 180.0, THEN format gives "1:00.3", "0:00.1", "9:59.9", "1:30.5" and "3:00.0"; GIVEN t 60.299999999999997, THEN "1:00.3"; GIVEN t −1.0, THEN "0:00.0" and one log line.
- **AC16 [Logic] (rule 9)**: GIVEN every screen and overlay with a Back action, THEN a visible control performs the same action (Resume, World Map, No, Continue, Close), enumerated against Screen Flow's Back table (its AC8).
- **AC18 [Logic] (rules 4, 12; F4, F5; UAT-2)**: GIVEN a `win_report()` marking `win` held and met this attempt, `time` held and not met this attempt, `clean` new, `keeps_lost` 0, star gold 100, win gold 10 and total 110 (Stars & Rewards AC20), with `star_time` 120.0, THEN the row draws `win` held, `time` held and `clean` new in that order, the `win` and `time` stars have identical looks, the star time line reads "2:00.0" (F3), no keeps-lost line is drawn, the gold line's values are total 110 with the split 100 and 10 shown, and no diamond line is drawn. GIVEN `clean` neither held nor new and `keeps_lost` 2, THEN `clean` draws missed and the keeps-lost line shows 2. GIVEN `clean` held from an earlier win and `keeps_lost` 3, THEN `clean` draws held and no keeps-lost line is drawn. GIVEN `star_time` none and `time` not held, THEN `time` draws unavailable, not missed, and no star time line is drawn; GIVEN `star_time` none and `time` held, THEN `time` draws held. GIVEN star gold 0 and win gold 10, THEN the gold line's total is 10 with no split; GIVEN a total of 0, THEN no gold line is drawn. GIVEN star gold 1,200 and win gold 120, THEN the gold line's numbers read "1,320", "1,200" and "120" (Currencies & Economy's counter format). In every case the buttons are where AC6 has them, and of Save & Progress, Stars & Rewards, World Map and Level State the view model calls only `best_time(level_id)`, `win_report()` and `is_unlocked`.
- **AC19 [Logic] (rule 4 timing; UAT-2)**: GIVEN a Win overlay with two new stars, WHEN *Next level* is tapped on the first frame after the overlay fade, while the fill is running, THEN the request is sent on that frame; GIVEN the same overlay with a gold line and no input, THEN no new star has started filling before the frame the overlay fade ends, the second new star is full 2 × `star_fill_time` after it, and the gold line shows its final value `gold_count_time` after that; GIVEN the fill running, WHEN the overlay is tapped outside its buttons, THEN the row and the gold line show their final state on that frame; GIVEN the overlay drawn from its report copy, WHEN Stars & Rewards' report is dropped by a `start(level_id)` while the overlay closes, THEN the drawn row and lines do not change.
- **AC20 [Logic] (rule 11)**: GIVEN the Pause overlay in the 720 × 1,280 frame with `hud_top_px` 100 and `hud_bottom_px` 60 and the longest level title in the data, THEN the panel's rectangle lies between y 100 and y 1,220 and is at most `panel_max_w` wide; GIVEN `hud_top_px` changed to 120 in the data file, THEN the rectangle lies below y 120.
- **AC21 [Logic] (rules 3, 12; UAT-2)**: GIVEN Pause opened when Level State's `elapsed_time()` is 65.3 on a level with `star_time` 80.0, THEN the panel shows "Time 1:05.3" and "Star time 1:20.0" and the buttons are where the UAT-1 case has them; GIVEN a level with no `star_time`, THEN only the elapsed line is drawn; GIVEN Pause opened while Armed, THEN "Time 0:00.0"; GIVEN a UAT-1 build, THEN the slot draws nothing; in every case the panel draws no strength number.
- **AC22 [Logic] (rule 7; the progress-updated message, UAT-2)**: GIVEN a message box opened with the key `msg_progress_updated` and the amounts 300 and 50, THEN its text is "Your progress was updated: +300 gold, +50 diamonds" and it has one *Continue* button and no second button; GIVEN the key `msg_progress_updated_gold` and 300, THEN the text is "Your progress was updated: +300 gold" and names no diamonds; GIVEN the amounts 999,999 and 999,999, THEN the text fits the box without truncation at 28 px. The wording is read from the strings data file, not from code (rule 10).
- **AC23 [Logic] (Interactions, `overlay_closed(kind)`; from UAT-1)**: GIVEN a listener on `overlay_closed` and Pause open, WHEN Resume is tapped, THEN nothing is raised on the frame of the tap and `overlay_closed(pause)` is raised exactly once, on the frame the `overlay_fade` close ends; GIVEN a message box open over the World Map, WHEN Continue is tapped, THEN `overlay_closed(message)` is raised exactly once, on the frame its close fade ends; GIVEN two messages waiting, THEN it is raised once for each box, each on the frame that box's close fade ends; GIVEN the Quit confirmation open, WHEN No is tapped, THEN `overlay_closed(confirmation)` is raised exactly once, on the frame its close fade ends. In every case `kind` is one of the six names in the Interactions table, and nothing is raised while the overlay is still open or fading.

**Coverage check.** Rules 1–13 each have a criterion (rule 1's scope is AC13's enumeration; rule 11's layout is AC13, AC6 and AC20; rule 12 read-only is implicit in the view-model tests never calling Save or Level State, and its three getters are AC18; rule 4's UAT-2 star row and lines are AC18, its read-once copy and animation timing AC19); F1–F5 each have a typical and a boundary case (F4 and F5 in AC18, F3's negative time in AC17); cross-system: AC9, AC11, AC12; the progress-updated message is AC22; the `overlay_closed(kind)` event the World Map and the Collection wait for is AC23.

## Open Questions

| # | Question | Owner | Resolve by |
|---|----------|-------|------------|
| 1 | The Title tagline and the Win and Lose headers are placeholders; the writer's pass over all frame strings | writer | Before the UAT-1 build |
| 2 | Exact panel sizes, button sizes and positions, the Title's layout and the cover's look | ux-designer (`/ux-design menus`), art-director (`/asset-spec`) | Pre-Production |
| 3 | The revive on a loss (a rewarded ad or gems, the brief's provisional idea) adds a button to the Lose overlay and a state to Level State | Store build | After UAT |
| 4 | Closed (2026-11-29, user): no. The Pause panel never covers the HUD's top band, so the bar and its labels stay readable under the dim (`design/ux/menus.md`) | — | — |
| 5 | Closed (2026-11-29, user): no line; the map's highlight is enough. Revisited 2026-12-02 after the Green Vale split gave region 2 levels: still no line (user) (`design/ux/menus.md`) | — | — |
| 6 | Settings frame contents and the Vertical Slice Settings GDD | Settings | Vertical Slice |
