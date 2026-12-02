# Screen Flow & Scene Manager

> **Status**: Approved (polish pass re-reviewed 2026-11-25, lean /design-review; see its review log)
> **Author**: user + Claude
> **Last Updated**: 2026-12-02 (rule 1: `save_recovered` withdraws a waiting write-failure message, `message_withdrawn`; rule 7: a screen with a timed moment handles the background itself; AC4's level id; AC30; decided by the user after `/review-all-gdds`, not re-reviewed)
> **Last Verified**: 2026-11-22
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Implements Pillar**: 3. Paint the map, grow the army (`design/gdd/game-concept.md` § Pillars)

## Summary

Screen Flow & Scene Manager decides which screen the app shows (Title, World Map, Level, and the Pause, result, confirmation, Settings and message-box overlays), which moves between them are legal, and what the phone's Back button and background events do. Other systems ask it to move and it carries the level id and the match result with each move. It exists so no screen or match system has to know how to reach the others, and so the phone's own behaviour is handled in one place.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `Touch & Mouse Input (soft)`

## Overview

Screen Flow & Scene Manager is the navigation spine of the app. It decides which screen is showing
(title, world map, a level being played, pause, win and lose results, and later settings and the
collection screens), which moves between screens are legal, and what data travels with each move:
which level to start, and which result a finished level hands to the results screen. It also decides
how the app answers events from the phone, such as the back button or the app going to the
background. The player never touches it directly; every button on every other screen asks it to
move.

It owns the list of screens, the single "current screen" state and the legal transitions. It does not
own what is drawn on a screen (Menus & Screens, World Map & Regions, Level HUD), the rules of a
match (Level State & Match Flow), or what is stored between sessions (Save & Progress). Without it
each of those systems would have to know about the others to move between them, and the phone's
back button and background events would have no single place to be handled.

## Detailed Design

### Core Rules

1. There are two kinds of display. A **screen** replaces the previous one: Title, World Map, Level
   and, from UAT-2, the Collection (Collection & Upgrade Screens: one screen, decided 2026-11-26; its unlock confirmation sits over the Collection). An **overlay** sits on top of the
   current screen: Pause, Win result, Lose result and the confirmation box sit on the Level and freeze
   it; **Settings** (Vertical Slice) opens over the Title or the World Map, or in place of Pause with the
   Level still frozen (the player's decision, 2026-11-22); a **message box** (one text, a Continue
   button; the newer-version message also has Delete progress, rule 12) can sit over any screen. Exactly one screen is current at any time and at most one overlay is
   open. A message waits, in the order raised, while another overlay is open, while a transition is in
   progress and while Level State's `pause_allowed` is false (its Ending state); it shows as soon as the
   current screen has no overlay and no transition is running. A message raised in Ending (a failed
   flush on the deciding step) therefore shows after the result overlay closes, over the next screen,
   and never pauses the end delay (decided 2026-11-22). **A waiting "could not be saved" message is withdrawn when the write succeeds** (decided 2026-12-02): on Save & Progress' `save_recovered` event (its rule 14) Screen Flow removes that message from the queue if its box has not begun to open, and raises `message_withdrawn`; a box that is already open is left for the player to close. No other message is ever withdrawn. Screen Flow answers one read-only query about this queue, `message_pending()`: true while a message box is open or at least one message is waiting to show, false otherwise; a box counts as open until its close fade ends, so on the frame Menus & Screens raises `overlay_closed(message)` the answer is false unless another message is waiting (added 2026-12-02). A withdrawn message stops counting on the frame it is withdrawn: when `message_withdrawn` is raised the answer is already false unless a box is open or another message is waiting. The Collection asks it before it starts its unlock reveal (Interactions; Collection & Upgrade Screens rule 8).
2. Every other system moves the app by *asking* Screen Flow to go somewhere, with a payload. Screen
   Flow accepts the request only if the move is in the transitions table below. An illegal request is
   ignored and logged; development builds stop with an error naming both screens.
3. Payloads are carried, never computed here. To the Level: the level id chosen on the World Map. To
   a result overlay: the result record from Level State & Match Flow, `{outcome, level_id, stars,
   time}` (its rule 5).
4. One transition at a time. While a screen change, or an overlay's open or close fade (`overlay_fade`, 0.2 s), is in progress all input is ignored and further
   requests are rejected (Screen Flow calls `lock()`); input comes back (`unlock()`) when the new screen or overlay is ready, so a double tap or P twice cannot open and close Pause within one fade (decided 2026-11-22; Menus & Screens already assumes this). A result overlay's `unlock()` (rule 6, Interactions) is the one at the end of its fade.
5. Overlays pause the game. While any overlay is open the match does not advance (no generation, no
   marching). Screen Flow raises the pause state; Level State & Match Flow obeys it.
6. Back (Android Back button, iOS back swipe, Esc on a computer):
   - in the Level with no overlay: opens Pause;
   - in Pause: resumes the match (the Pause key, `pause_pressed`, also resumes);
   - in a Win or Lose overlay: goes to the World Map;
   - in the confirmation box: answers No;
   - in Settings: closes it (back to where it was opened);
   - in a message box: Continue;
   - in the Collection (UAT-2): goes to the World Map; during its unlock reveal, Back is ignored for the reveal's first `reveal_min_time` (0.3 s) and after that ends the reveal instead, never leaving the screen (Collection & Upgrade Screens rule 8);
   - on the World Map and on the Title: ignored.

   While Level State reports `pause_allowed` false (its Ending, from the deciding step until the result
   overlay opens), none of the above happens in the Level: Back, the Pause button, `pause_pressed` and the
   app going to the background open nothing.
7. When the app goes to the background during a Level with no overlay (and `pause_allowed` true), Screen Flow opens Pause. On
   return the player is still in Pause and resumes by choice. On other screens Screen Flow does nothing and sends no event; a screen with a timed moment of its own reads the engine's background notification itself (decided 2026-12-02): the World Map freezes a conquest sequence or fog clear and resumes it on return (World Map & Regions rule 11), and the Collection freezes its unlock reveal and resumes it on return in the same way (Collection & Upgrade Screens rule 8 and Edge Cases; changed 2026-12-02, it used to end the reveal). If the
   phone ends the app, the unfinished match is lost (matches are not saved) and the next start is a
   normal launch.
8. **Quit** and **Restart** are both offered in Pause and both end the current match, so both ask for
   confirmation (one confirmation box, different text). Confirming Quit tells Level State
   `match_quit`, so it tears the match down, and goes to the World Map; no result, no stars and no
   play are recorded (quits do not count, the player's decision). Confirming Restart starts the same level again from its initial
   state: Screen Flow sends Level State `start(level_id)` with the same id, as Retry does, and Next level sends the next id; there is no separate restart event, and none of the three records a play (Level State rule 8, decided 2026-11-22). Declining returns to Pause.
9. The app always starts on the Title; Save & Progress' one-time messages, if any, show over it first,
   one at a time. The Title's Start button goes to the World Map. The current screen is not saved
   between sessions.
10. When a match ends, Level State & Match Flow asks Screen Flow to open the Win or Lose overlay with
    the result record, after Level State's own end delay. Win offers *Next level* (when one exists in the same
    region and is unlocked, Menus & Screens F2) and *World Map*; Lose offers *Retry* and *World Map*. After the last level of a region,
    a win goes to the World Map, which shows the conquered region (World Map & Regions owns that view).
11. Loading a screen is hidden by the transition. If loading fails, the transition returns to the
    previous screen (the World Map if that was a Level) and a message box shows the error over it; the
    failure is logged. If nothing playable survives campaign load (Campaign Level Data validates every level at campaign load, and a shipped build drops each failing one), a request to open the World Map shows the load-failure message box instead of an empty map, over the screen the request came from (the Title), and the failure is logged (decided 2026-11-22).
12. **Messages.** Save & Progress raises its one-time messages as events and Screen Flow shows each as a
    message box (Save never calls Screen Flow). From UAT-2 one of them carries numbers (decided 2026-12-02): `progress_updated(gold, diamonds)`, raised once after an old save's migration (Save & Progress rule 14). Screen Flow queues it like any other message, passes its text key and the two amounts to Menus & Screens unchanged, and never withdraws it (rule 1); it has Continue only. **Delete progress** is offered in Settings only when
    Settings was opened over the Title or the World Map; on its confirmation's Yes (the confirmation is Screen Flow's box, so Settings is already closed), Screen Flow calls Save &
    Progress's `delete_progress()` and the app goes to the Title with a fresh profile. UAT-1 has no Settings, so the newer-version message box carries a second button,
    **Delete progress**, beside Continue: it opens the same Delete confirmation with Save & Progress'
    newer-version text; Yes calls Save & Progress's `delete_progress()` and the Title stays, with the fresh profile (the message box was over the Title), No returns to the message box (Save & Progress
    rule 11, decided 2026-11-22). From the Vertical Slice the message keeps the button.

### States and Transitions

| From | Trigger | To |
|------|---------|----|
| (app start) | Launch | Title (pending one-time messages show over it, one at a time) |
| Title | Tap Start | World Map |
| World Map | Tap an unlocked level node | Level (payload: level id) |
| World Map | Collection button (UAT-2) | Collection |
| Collection | Its Back control, Back | World Map (during its unlock reveal, Back is ignored for `reveal_min_time`, then ends the reveal instead) |
| Collection | Unlock on a race the player can afford | Confirmation overlay (Unlock), over the Collection |
| Confirmation (Unlock) | Yes | Collection (the Collection calls Faction Collection & Unlocks' `unlock`; the reveal is the Collection's own) |
| Confirmation (Unlock) | No, Back | Collection |
| Title, World Map | Settings button (Vertical Slice) | Settings overlay |
| Pause | Settings (Vertical Slice) | Settings overlay in place of Pause (Level stays frozen) |
| Settings | Close, Back | What it was opened over: Title, World Map or Pause |
| Settings (opened over Title or World Map) | Delete progress | Confirmation overlay (Delete) |
| Confirmation (Delete) | Yes | Title (Save & Progress has reset the profile) |
| Confirmation (Delete) | No, Back | Settings overlay |
| Any screen | A message is raised (Save & Progress event, load failure) | Message box overlay (waits behind an open overlay, a transition or Level State's Ending: Rule 1) |
| Message box | Continue, Back | The display beneath (the next waiting message, if any) |
| Message box (newer version) | Delete progress | Confirmation (Delete progress, newer-version text): Yes → Save & Progress's `delete_progress()`; the Title stays, with the fresh profile; No or Back → the message box again |
| Level (`pause_allowed` true) | Pause button, Back, `pause_pressed`, app to background | Pause overlay |
| Pause | Resume, Back, `pause_pressed` | Level (match continues) |
| Pause | Quit or Restart | Confirmation overlay |
| Confirmation | Yes (Quit) | World Map (Level State receives `match_quit`) |
| Confirmation | Yes (Restart) | Level (same level id, initial state) |
| Confirmation | No, Back | Pause overlay |
| Level | Level State asks for the Win overlay | Win overlay (payload: result) |
| Level | Level State asks for the Lose overlay | Lose overlay (payload: result) |
| Win overlay | Next level | Level (next level id) |
| Win overlay, Lose overlay | World Map, Back | World Map |
| Lose overlay | Retry | Level (same level id, initial state) |

Any trigger not in this table is ignored. While a transition is in progress every trigger is ignored (Core Rule 4). The Collection rows were added 2026-11-26 from Collection & Upgrade Screens (UAT-2, not Alpha as first written here).

### Interactions with Other Systems

| System | Direction | Data | Interface owner |
|--------|-----------|------|-----------------|
| Level State & Match Flow | both | Out (events Level State listens to; Screen Flow calls nothing on it): the pause state (match frozen or running), `start(level_id)` (a level chosen on the World Map, Restart, Retry and Next level alike; rule 8), `match_quit` (Quit confirmed: tear the match down, record nothing). In: the request to open the Win or Lose overlay with the result record `{outcome, level_id, stars, time}`; `pause_allowed` (false during Level State's Ending state, from the deciding step until the overlay is requested: Pause, Back and the app going to the background open nothing then, and Screen Flow calls Touch & Mouse Input's `lock()` on the deciding step and `unlock()` when the result overlay opens, so the overlay's buttons, Back and Esc work while the table stays inert because Level State is Closed and refuses ties and cuts; decided 2026-11-22). Pause is allowed while a level is Armed (waiting for the first rope); resuming returns to Armed (added 2026-11-22 from that GDD) | Screen Flow owns the pause state and the transitions; Level State owns the result record |
| World Map & Regions | in/out | In: "open this level" (level id), "return to the map". Out: where the player came from | World Map & Regions |
| Menus & Screens | both | Draws every screen and overlay; its buttons send requests. Screen Flow raises which screen or overlay to show, and Menus & Screens draws it | Menus & Screens draws; Screen Flow decides |
| Mobile Platform Integration | in | Back event, app to background and foreground events. Screen Flow sends nothing back. In UAT-1, before that GDD exists, Screen Flow reads the engine's own back-request and application pause / focus-out notifications directly; Mobile Platform Integration takes that glue over from the Vertical Slice (decided 2026-11-22) | Mobile Platform Integration reports events; Screen Flow decides what they mean |
| Touch & Mouse Input | both | In: `back_pressed` (Esc, treated as Back) and `pause_pressed` (P, treated as the Pause button). Out: input lock during transitions; which screen is current, so input is routed to it | Touch & Mouse Input |
| Level HUD | in | `pause_pressed` from the HUD's Pause button (its rule 11), the same event as Input's P key; the HUD hides the button while Level State reports `pause_allowed` false (added 2026-11-22) | Level HUD raises; Screen Flow acts |
| Audio | out | "Screen changed" and "overlay opened" events so music can change | Screen Flow raises, Audio reacts |
| World Map & Regions, Collection & Upgrade Screens | (through Menus & Screens) | The moment an overlay, the confirmation box or a message box has finished closing (added 2026-11-29): Menus & Screens raises `overlay_closed(kind)` on the frame its `overlay_fade` close ends (Menus & Screens Interactions, Visual/Audio). The World Map starts a waiting conquest sequence on it (its rule 6); the Collection starts the unlock reveal on it once no message box is open or waiting to show (its rule 8). Read by the screens: `message_pending()` (rule 1), true while a message box is open or queued; the Collection asks it on `overlay_closed(confirmation)` and on each `overlay_closed(message)`; the World Map asks it when it derives and on each `overlay_closed(kind)` before it starts a waiting sequence (its rule 6) (added 2026-12-02). Raised by Screen Flow: `message_withdrawn` (rule 1), when it drops a waiting write-failure message; the World Map asks `message_pending()` again on it, because a withdrawal during the transition onto the map is followed by no `overlay_closed` (decided 2026-12-02). The Collection needs no listener: a message can wait there only behind its confirmation box, and it already asks on `overlay_closed(confirmation)` | Menus & Screens raises; Screen Flow owns the fade timing; the screens react |
| Settings, Collection & Upgrade Screens | out | Settings' entries are in the table; its GDD adds its contents. The Collection's entries (UAT-2) are in the table; it asks for the confirmation box for an unlock | Their own GDDs |
| Save & Progress | both | In: one-time message events (restored from backup, could not be read, newer version, could not be saved, and from UAT-2 `progress_updated(gold, diamonds)` with its text key), each shown as a message box; `save_recovered`, on which a "could not be saved" message still waiting to show is withdrawn (rule 1); the Delete progress confirmation is Screen Flow's box. Out: on Yes in the UAT-1 newer-version confirmation, Screen Flow calls Save's `delete_progress()` (its one write, the direction-rule exception, rule 12). Progress is written by Level State and Stars & Rewards before the result overlay opens; Screen Flow records nothing else | Save & Progress raises and deletes; Screen Flow shows and calls `delete_progress()` |

## Formulas

None. This system defines no numeric rule: its rules are about which screen follows which, and in what order. Transition durations are presentation targets (see Game Feel), not balance values.

## Edge Cases

`systems-designer` not consulted — Lean mode. Review manually before production.

- **If two taps request different moves on the same frame**: the first request in processing order wins; the rest are ignored, because the first starts a transition and Core Rule 4 locks input.
- **If a request arrives while a transition is in progress**: it is ignored (not queued), so a double tap on *Next level* starts one level, not two.
- **If Back is pressed during a transition**: ignored.
- **If the app goes to the background while a transition into the Level is in progress**: the transition finishes, and Pause opens as soon as the Level is ready, before the match advances a step.
- **If the app goes to the background on the Title, World Map, Settings or an overlay**: nothing changes; if a Pause is already open it stays open. A conquest sequence or fog clear playing on the World Map is frozen and resumed by the World Map itself (its rule 11; decided 2026-12-02), an unlock reveal playing in the Collection is frozen and resumed by the Collection (its Edge Cases; decided 2026-12-02), and Save & Progress may retry a failed write (its Interactions); Screen Flow's current screen and overlay do not change.
- **If the phone shows a system dialog or call that takes focus without sending a background event**: Mobile Platform Integration reports it as a background event; Screen Flow treats it the same way (Core Rule 7). Until that GDD exists this is a provisional contract.
- **If the match ends on the same step as a Back or background event**: that step is the deciding step, so `pause_allowed` is already false and Pause does not open; the result overlay is requested after Level State's end delay.
- **If World Map & Regions is playing a conquest or fog-clear sequence**: Settings (Vertical Slice) and the Collection button (UAT-2) are not offered on the map until the last sequence has ended and the map is Idle (World Map & Regions rule 6: both buttons are drawn only in Idle), so no overlay opens over a sequence and the map is not left during one; no message can be raised while a sequence plays, because World Map writes nothing then and Save's background retry runs only while the sequence is frozen; the one message that retry can raise is `progress_updated`, when it is the first write to succeed after a failed write-back (Save & Progress rule 14), and a sequence or reveal that was frozen then stays frozen on return while `message_pending()` is true and resumes on the frame the last box closes (World Map & Regions rule 11; Collection & Upgrade Screens Edge Cases; decided 2026-12-02) (World Map & Regions rules 6 and 9: it records after the fog clear, and it reports its map position either with that record, before the record's flush, or once Idle when no region is pending; revised 2026-12-02), and World Map starts a sequence only when no overlay is open and `message_pending()` is false (its rule 6).
- **If Level State asks for a result overlay twice**: the second report is ignored; the first overlay stays.
- **If *Next level* is requested but there is no next level, it is in another region, or it is locked** (a stale or forged request): ignored and logged; the button is not shown in that case.
- **If a screen is requested that does not exist in this build** (for example Settings before Vertical Slice): ignored and logged, and a development build stops as for Rule 2; no button should offer it.
- **If loading a Level fails**: the app returns to the previous screen (the World Map if that was a Level, a failed Restart) and a message box shows the error. The failure is logged. No result and no stars are recorded.
- **If Quit is confirmed**: Level State receives `match_quit` and discards the match with no result, no stars, no rewards and no play counted; progress already earned on earlier levels is untouched.
- **If the player presses Back in Settings**: it closes and returns to what it was opened over (Title, World Map or Pause).
- **If two messages are raised together** (for example a restored backup and a write failure): they show one after the other, in the order raised.
- **If a write succeeds while a "could not be saved" message is still waiting** (for example the app-to-background retry while the Win overlay is open; Save & Progress rule 14): the message is withdrawn and never shows; `message_pending()` no longer counts it and `message_withdrawn` is raised, so the World Map does not hold a conquest sequence for it (its rule 6). If its box is already open, it stays until Continue or Back. Other waiting messages keep their order.
- **If the screen rotates or its size changes**: the game is portrait only; layout is the job of Menus & Screens and Mobile Platform Integration, not of Screen Flow.
- **If a desktop player presses Esc**: it is the same as Back.

**Open, owned by other GDDs** (not decided here):
- Exactly which phone events Mobile Platform Integration reports as "background": Mobile Platform Integration.
- ~~Whether *Next level* may skip the World Map after the last level of a region~~ Closed (2026-11-22): no. A win on a region's last level returns to the World Map, which plays the conquest sequence and then clears the next region's fog (World Map & Regions rules 6–7); rule 10 above stands.

## Dependencies

Every system here that has a GDD (Touch & Mouse Input, Save & Progress, Level State & Match Flow, World Map & Regions, Menus & Screens) was checked in the 2026-11-22 cross-GDD review. Mobile Platform Integration, Audio and Settings have no GDD yet, so their contracts are provisional. Faction Collection & Unlocks (2026-11-25) and Collection & Upgrade Screens (2026-11-26, pending review) have GDDs.

**Direction rule.** Screen Flow never calls another system, with two exceptions: it calls Touch & Mouse Input's `lock()` and `unlock()` (rule 4; Touch & Mouse Input rule 10), which Input provides for this, and, on Yes in a Delete progress confirmation, Save & Progress's `delete_progress()` (rule 12: the UAT-1 newer-version message's entry and, from the Vertical Slice, the Settings entry; Screen Flow makes the call in both, decided 2026-11-22). Everything else it tells another system is an event that system listens to: `start(level_id)`, `match_quit` and the pause state for Level State, the current screen or overlay for Menus & Screens. Other systems call it (requests, with a payload) or send it events, and it answers by changing the current screen and raising the pause state. That keeps it a foundation with no upstream dependency and avoids a cycle with Level State & Match Flow: Level State asks Screen Flow to open the Win or Lose overlay and reads its pause state, rather than Screen Flow querying Level State.

### Depends on (upstream)

| System | Kind | What this system needs | Status |
|--------|------|------------------------|--------|
| Touch & Mouse Input | Soft | A way to lock input during a transition and to route input to the current screen; `back_pressed`, `pause_pressed` | Checked: its Rules 9, 10, 12 provide them |
| Save & Progress | Soft | One-time message events and `save_recovered`; `delete_progress()`, called on Yes in the newer-version Delete confirmation (rule 12) | Checked: its Rules 8, 9, 11 and UI Requirements |
| Level HUD | Soft | `pause_pressed` from the HUD's Pause button (its rule 11), the same event as Input's P key | Checked: its rule 11; Interactions here |

### Depended on by (downstream)

| System | Kind | What it takes from this system |
|--------|------|-------------------------------|
| Level State & Match Flow | Hard | The pause state; the ability to open the Win and Lose overlays with a result; `start(level_id)` for every start of a level (rule 8) |
| World Map & Regions | Hard | Opening a Level from a node; returning to the map |
| Menus & Screens | Hard | Which screen or overlay to show; its buttons send requests |
| Mobile Platform Integration | Soft (from the Vertical Slice) | Handlers for Back and background events; in UAT-1 Screen Flow uses the engine's notifications directly (Interactions) |
| Audio | Soft | "Screen changed" and "overlay opened" events |
| Settings (Vertical Slice) | Soft | An entry in the transitions table |
| Faction Collection & Unlocks, Collection & Upgrade Screens (UAT-2) | Soft | Entries in the transitions table |

### Consistency to fix

- None open for UAT-1. When Audio, Settings, Faction Collection & Unlocks and Collection & Upgrade Screens get GDDs, list Screen Flow in their dependencies and add them to `systems-index.md`. Screen Flow's own index row lists Touch & Mouse Input and Save & Progress; Level HUD (soft: `pause_pressed`) is to be added there (2026-11-22 polish pass).
- Each downstream GDD must list Screen Flow as a dependency and use only the requests and events defined here.

## Visual/Audio Requirements

A short note only, since this is a Core system and the screens themselves belong to Menus & Screens, World Map & Regions and Level HUD.

- A screen change is covered by a brief fade, so loading is never visible and screens never "pop". The cover uses the game's own dark wood-and-parchment palette, not a plain black or white flash.
- Overlays (Pause, Win, Lose, Confirmation) dim the frozen Level behind them rather than hiding it, so the player keeps the sense of place.
- Audio changes on screen changes are triggered by the events in Interactions; which music plays where is the Audio GDD's choice.

## Game Feel

The player's tap on a button must feel answered at once, even when the next screen takes time to prepare.

- **Tap response**: the button reacts on the frame of the tap (a press state); the transition starts on the same frame.
- **Transition length**: `cover_fade` (data, Screen Flow's; baseline 0.15 s each way, range 0.1–0.3): fade out, then fade in, with input locked during both. A feel value to tune in the first playable, not a balance value.
- **Overlay open and close**: `overlay_fade` (data, Screen Flow's; baseline 0.2 s, range 0.1–0.4) fade and slight scale; the Level stays frozen throughout. Menus & Screens draws the overlays with this value and does not restate it.
- **No dead time**: after a transition the new screen accepts input on the first visible frame. A screen that needs longer to load keeps the cover up instead of showing an unresponsive screen.
- **Back**: Back on a phone has the same weight as tapping the on-screen button it stands for, with no extra delay.

## UI Requirements

Screen Flow draws almost nothing itself; Menus & Screens draws every screen and overlay. What this system needs from the UI:

- **Transition cover**: one full-screen cover used for every screen change (Visual/Audio).
- **Confirmation box**: one box used for Quit, Restart, Delete progress and, from UAT-2, a race Unlock (asked for by Collection & Upgrade Screens), with two buttons (Yes, No) and a text line that differs (for example "Leave this match? Its progress will be lost.", "Restart this level? Its progress will be lost.", Save & Progress' delete text and Faction Collection & Unlocks' "Unlock the [race name] for [price] diamonds? This cannot be undone."). The No button is the default and matches Back.
- **Message box**: one text and a Continue button (the newer-version message also has Delete progress, rule 12), over any screen; used for Save & Progress' messages and the load-failure error (Core Rules 11, 12).
- **Settings overlay** (Vertical Slice): its contents belong to the Settings GDD; Delete progress is hidden when it was opened from Pause.
- **Result overlays**: show the result record's times (this attempt's and, on a win, the stored best) and, from UAT-2, its stars and reward lines, which the Win overlay reads from Stars & Rewards' `win_report()`, not from the result record (Menus & Screens rule 4, F4, F5; the star row is an empty slot in UAT-1, decided 2026-11-22); their buttons are the ones in Core Rule 10, with *Next level* shown by Menus & Screens F2. Restart's confirmation (Core Rule 8) was confirmed kept on 2026-11-22.
- **Back affordance**: every screen with a Back action shows a visible Back control as well, so the behaviour does not depend on the phone's own Back.
- **Touch targets**: every button here is a large touch target (at least 96 logical px on the short side, `design/accessibility-requirements.md` M1).

> **UX Flag — Screen Flow & Scene Manager**: This system has UI requirements. In Pre-Production, run `/ux-design` to create a UX spec for each screen and overlay (confirmation, error, results) before writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not this GDD directly.

## Cross-References

Touch & Mouse Input and Save & Progress exist and are checked; the other entries are provisional until each GDD exists.

| This GDD uses | Owned by | Item |
|---------------|----------|------|
| Result record `{outcome, level_id, stars, time}` | Level State & Match Flow | The payload of the Win and Lose overlays (Rules 3, 10; AC5) |
| Pause state and "match step counter" | Level State & Match Flow | The match obeys Screen Flow's pause (Rule 5; AC7) |
| Level nodes, region order, conquered-region view | World Map & Regions | What a node tap and a last-level win lead to (Rules 3, 10) |
| Screens and overlays drawn | Menus & Screens | The buttons that send requests; confirmation and message boxes |
| Back and background events | Mobile Platform Integration | Rules 6, 7; AC9, AC18 |
| Input lock and routing; `back_pressed`, `pause_pressed` | Touch & Mouse Input | Rules 4, 6; the table |
| One-time messages; the Delete progress action | Save & Progress | Rules 9, 12; the table |
| "Screen changed" and "overlay opened" events | Audio | AC20 |

## Acceptance Criteria

Section D defines no formulas, so the criteria come from Sections C and E alone. Tags: **[Logic]** automated unit test; **[Integration]** automated test with the named system; **[Visual]** screenshot or playtest; **[Device]** measured on the target phone.

**Core rules**

- **AC1 [Logic] (Rule 1)**: GIVEN the app has launched, WHEN a seeded random walk of 1,000 legal moves over the transitions table runs, THEN after every move exactly one screen is current and at most one overlay is open.
- **AC2 [Logic] (Rule 9)**: GIVEN a fresh launch, with or without saved progress, THEN the current screen is the Title; WHEN Start is tapped, THEN the current screen is the World Map.
- **AC3 [Logic] (Rule 2)**: GIVEN the World Map is current, WHEN a request to open the Win overlay arrives, THEN the current screen is unchanged, a log entry is written, and a development build stops with an error naming both screens.
- **AC4 [Logic] (Rule 3)**: GIVEN the World Map, WHEN the node for `gv-03` (Unlocked) is tapped, THEN the Level starts with level id `gv-03`.
- **AC5 [Integration: Level State & Match Flow] (Rules 3, 10)**: GIVEN a won match with result R, WHEN Level State asks for the Win overlay, THEN the overlay opens carrying exactly R's outcome, level id, stars and time (the four fields of Level State rule 5).
- **AC6 [Logic] (Rule 4)**: GIVEN a transition in progress, WHEN a second request and a Back event arrive, THEN both are ignored and the destination is unchanged; WHEN the transition finishes, THEN the new screen accepts input. A double tap on *Next level* starts exactly one Level.
- **AC7 [Integration: Level State & Match Flow] (Rule 5)**: GIVEN a running match, WHEN Pause opens and 5 s pass, THEN the match's step counter has not advanced; WHEN the match resumes, THEN it advances from the same value.
- **AC8 [Logic] (Rule 6, table-driven)**: GIVEN each of Level with no overlay, Pause, Win overlay, Lose overlay, Confirmation (Quit), Settings over Pause, a message box, World Map and Title, WHEN Back is pressed, THEN the result is respectively: Pause opens; the match resumes; the World Map; the World Map; the confirmation answers No and Pause shows; Pause shows; the box closes; nothing; nothing.
- **AC9 [Integration: Mobile Platform Integration] (Rule 7)**: GIVEN a running Level with no overlay, WHEN the app goes to the background and returns, THEN Pause is open on return and the match step counter has not advanced.
- **AC10 [Logic] (Rule 7)**: GIVEN the World Map, WHEN the app goes to the background and returns, THEN the World Map is still current and no overlay is open, and Screen Flow raised no event (a conquest sequence playing at that moment is frozen and resumed by the World Map itself, its AC26).
- **AC11 [Logic] (Rule 8)**: GIVEN Pause, WHEN Quit is tapped, THEN the confirmation opens and the screen is unchanged; WHEN Yes is tapped, THEN Level State receives `match_quit` once, the World Map is current, and no result, no stars and no play are recorded. GIVEN Restart and Yes, THEN the same level id starts from its initial state. GIVEN either and No, THEN Pause is shown again.
- **AC12 [Logic] (Rule 10)**: GIVEN a Win overlay on a level that is not the last in its region, THEN it offers *Next level* and *World Map*; on the last level it offers *World Map* only and leads to the World Map conquered view (checked in World Map & Regions). A Lose overlay offers *Retry* and *World Map*.
- **AC13 [Logic] (Rule 11)**: GIVEN a Level that fails to load, THEN the previous screen is current with a message box naming the error, and the failure is logged; if the previous screen was a Level (a failed Restart) the World Map is current; no result and no stars are recorded.

**Edge cases**

- **AC14 [Logic]**: GIVEN a match that ends on the same step a Back event arrives, THEN the Win or Lose overlay is shown and Pause is not.
- **AC15 [Logic]**: GIVEN Level State asks for a result overlay twice, THEN one overlay shows and it carries the first record.
- **AC16 [Logic]**: GIVEN a *Next level* request for a locked or missing level, THEN it is ignored and logged.
- **AC17 [Logic]**: GIVEN a request for a screen that does not exist in the build (Settings in an MVP build), THEN it is ignored and logged, and a development build stops with an error naming it.
- **AC18 [Integration: Mobile Platform Integration]**: GIVEN the app goes to the background during a transition into a Level, THEN when the Level is ready Pause is visible and the match step counter is 0.
- **AC19 [Logic]**: GIVEN a desktop build in a Level, WHEN Esc is pressed (`back_pressed`) or P (`pause_pressed`), THEN Pause opens, as for Back.
- **AC23 [Logic] (Rules 1, 9, 12)**: GIVEN a launch with two Save & Progress messages raised, THEN the Title is current with the first message box over it; Continue shows the second; Continue again leaves the Title with no overlay. GIVEN a message raised while Pause is open, THEN it shows after Pause closes. GIVEN Save's write-failure message raised on a deciding step, THEN no message box shows during Ending or over the Win overlay, the overlay is requested on the same step as without the message, and the box shows over the World Map once the overlay is left (or over the next Level, before its first step runs, after Retry or Next level).
- **AC24 [Logic] (Rules 1, 12; Vertical Slice)**: GIVEN Settings opened from Pause, THEN the Level stays frozen, Delete progress is not offered, and Close returns to Pause. GIVEN Settings opened over the World Map, WHEN Delete progress and Yes are tapped, THEN the Title is current; WHEN No is tapped instead, THEN Settings shows again.
- **AC25 [Integration: Level State & Match Flow, Touch & Mouse Input] (Rules 6, 7; lock)**: GIVEN a match in Ending, THEN `lock()` was called on the deciding step and Back, Esc, P and the app going to the background open nothing; WHEN the Win overlay opens, THEN `unlock()` has been called and Esc goes to the World Map; GIVEN Pause open, WHEN P is pressed, THEN the match resumes.
- **AC26 [Logic] (Rule 12; UAT-1 read-only delete)**: GIVEN the newer-version message box over the Title in a UAT-1 build, THEN it shows Continue and Delete progress; WHEN Delete progress is chosen, THEN the Delete confirmation opens with Save & Progress' newer-version text; WHEN No or Back, THEN the message box shows again; WHEN Yes, THEN `delete_progress()` is called once and the Title is current with no overlay (Save & Progress AC28 checks the files).
- **AC27 [Logic] (Rule 4, overlay fade)**: GIVEN Pause opening (`overlay_fade` 0.2 s), WHEN P is pressed 0.1 s into the fade, THEN nothing happens and Pause finishes opening; WHEN P is pressed at 0.25 s, THEN the match resumes.
- **AC28 [Logic] (Rule 8, start)**: GIVEN a confirmed Restart, a Retry or a Next level, THEN Level State receives exactly one `start(level_id)` (the same id for Restart and Retry, the next id for Next level), no other start event, and no play, result or star is recorded by the discard.
- **AC29 [Logic] (Rule 11, empty campaign)**: GIVEN a shipped build whose campaign load drops every level (none passes validation), WHEN Start is tapped on the Title, THEN no World Map opens, the load-failure message box shows over the Title, and the failure is logged once.
- **AC30 [Integration: Save & Progress] (Rule 1, a withdrawn message)**: GIVEN Save's write-failure message raised on a deciding step and waiting behind the Win overlay, WHEN Save raises `save_recovered` (a test double standing for the background retry succeeding), THEN `message_pending()` is false on that frame, `message_withdrawn` is raised once, and no message box shows when the overlay is left for the World Map. GIVEN the write-failure box already open, WHEN `save_recovered` is raised, THEN the box stays open, `message_withdrawn` is not raised, and the box closes only on Continue or Back. GIVEN a "restored from a backup" message and a write-failure message both waiting, WHEN `save_recovered` is raised, THEN only the first still shows.
- **AC31 [Integration: Save & Progress, Menus & Screens] (rules 1, 12; progress was updated, UAT-2)**: GIVEN Save raises `progress_updated(300, 50)` during launch, THEN one message box shows over the Title before Start can be tapped, Menus & Screens receives the key `msg_progress_updated` with 300 and 50, and Continue or Back closes it; GIVEN "restored from a backup" was raised before it, THEN the two boxes show in that order, each a full close and open; GIVEN it is waiting to show and `save_recovered` is raised, THEN it is not withdrawn and `message_pending()` stays true; GIVEN it is raised while the Win overlay is open (a write-back that failed and a later write that succeeded), THEN it shows over the next screen that has no overlay.

**Cross-system, visual and device**

- **AC20 [Integration: Audio]**: GIVEN an overlay opens, THEN Audio receives exactly one "overlay opened" event naming it; GIVEN a screen change, THEN one "screen changed" event naming the new screen.
- **AC21 [Visual]**: Retained screenshots in `production/qa/evidence/` show the Title, World Map, Level, Pause, Confirmation, Win and Lose in their correct states (drawn by Menus & Screens).
- **AC22 [Device]**: On the mid-range Android target, Title to World Map and World Map to Level each reach an input-ready screen within 0.6 s of the tap (target to confirm; Open Question 8).

**Coverage check:** every core rule (1–12) has at least one criterion; each state-changing edge case has its own; boundary behaviour (double tap, Back during transition, background at transition) is covered by AC6, AC14, AC18, AC27 (fade); the empty-campaign case by AC29; a withdrawn message by AC30; the progress-updated message by AC31. No formula exists to cover.

## Open Questions

| # | Question | Owner | Resolve by |
|---|----------|-------|------------|
| 1 | Transition style (fade, wipe or a themed wipe) and the 0.15 s / 0.15 s timing | ux-designer, art-director | Vertical Slice art pass |
| 2 | Back on the World Map and Title does nothing (decided). Do the Android store guidelines expect an "Exit game?" prompt on Title? | Mobile Platform Integration | Before the store build |
| 3 | Closed (2026-11-22): Settings is an overlay opened from the Title, the World Map or Pause (Core Rule 1) | — | — |
| 4 | ~~After the last level of a region, may *Next level* continue straight into the next region, or must the World Map show the conquered region first?~~ Closed (2026-11-22): the World Map shows it first (World Map & Regions rules 4 and 7; rule 10 here) | World Map & Regions | Closed |
| 5 | An unfinished match is lost if the phone ends the app (matches are not saved). Reconsider if playtests show frustration | game-designer | After the first mobile playtest |
| 6 | Are two taps (Pause then Restart, plus its confirmation) too heavy for retrying a level? | game-designer | First playable |
| 7 | How screens and overlays are implemented in Godot (one manager, scene swap against instancing) is an architecture decision, not a design one | technical-director | Technical Setup: `/architecture-decision` |
| 8 | The 0.6 s input-ready target (AC22) has not been measured on a phone | gameplay-programmer | Mobile Platform Integration (Vertical Slice) |
| 9 | The engine's back request, Android's quit-on-Back default and project setting, any iOS back-swipe event, and the background / focus-out notification Screen Flow reads directly in UAT-1 (Interactions, rules 6 and 7) are not covered by `docs/engine-reference/godot/` (NOT SOURCEABLE); verify each against Godot 4.7 | godot-specialist, technical-director | Technical Setup (deferred from the 2026-11-22 polish pass) |
