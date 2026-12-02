# Currencies & Economy

> **Status**: Approved (lean re-review 2026-11-26; see its review log)
> **Author**: the player + Claude (design-system, lean)
> **Last Updated**: 2026-11-25
> **Last Verified**: 2026-11-25
> **Implements Pillar**: 3, Paint the map, grow the army

## Summary

Currencies & Economy is the game's wallet and price list: gold, earned from stars and wins and spent on unit card upgrades, and diamonds, earned by conquering regions and spent on unlocking races. It sets the pace at which the player's army grows, one to two card upgrades per level won and one new race per region, with nothing sold for money in the UAT build. It exists so that every win and every conquest becomes something the player chooses and then sees in their collection.

> **Quick reference** — Layer: `Core` · Priority: `MVP (UAT-2)` · Key deps: `Save & Progress, Campaign Level Data (soft), Factions (soft)`

## Overview

Currencies & Economy defines the two things the player earns between matches and what they are worth. Gold comes from winning levels and pays for unit card upgrades; diamonds come from conquering regions and unlock rare races. The system owns the wallet (how much of each the player holds, how an amount is added or spent, and how the totals are saved) and the table of amounts and prices that sets the pace: what a win pays, what a region pays, what an upgrade or a race costs. Other systems decide when a reward is due (Stars & Rewards) and what a purchase gives (Unit Cards & Upgrades, Faction Collection & Unlocks); they ask this system to add or take the amount. The player never operates this system directly: they see a count rise after a win and fall when a card levels up or a race joins, and the thing bought is what shows the progress (Pillar 3: a reward never shows only as a number). In the UAT build nothing is bought with money, no ad pays out, and neither currency converts into the other. Without this system a win would unlock the next node and nothing else, and the army layer would have nothing to grow with and no pace to grow at.

## Detailed Design

### Core Rules

`economy-designer`, `systems-designer` and `game-designer` not consulted — Lean mode. Review manually before production.

1. **Two currencies.** `gold` and `diamonds`. Each is a whole number and is never negative. Stars are not a currency: they are a record and are never spent (Stars & Rewards).
2. **What each buys in the UAT build.** Gold buys unit card upgrades and nothing else. Diamonds unlock `diamonds` races (Factions rule 1) and nothing else. God power upgrades are a second gold sink after UAT; the split is decided then (systems index, 2026-11-22).
3. **Where each comes from in the UAT build.** Gold: `star_gold` once for each goal of each level the first time it is held, and `win_gold` for every win, the first and every replay (the player's decision, 2026-11-25; Stars & Rewards rule 6). Diamonds: `region_diamonds` once per region, when it is first recorded as conquered (the player's decision, 2026-11-22). A loss or a quit pays nothing. There is no other source: no purchase, no ad, no daily gift.
4. **No conversion.** Gold never becomes diamonds and diamonds never become gold. Each currency paces one kind of progress: gold paces card levels by levels won, diamonds pace races by regions conquered. Replay gold is the one source with no limit, so a conversion would let replays buy races.
5. **The wallet is four totals** (the player's decision, 2026-11-25): `gold_earned`, `gold_spent`, `diamonds_earned`, `diamonds_spent`. Each only ever rises in play. That is this GDD's rule: Save & Progress stores the block as reported (its rule 6). The one exception is the load check of rule 12, which may lower a total. What the player holds is `balance(currency)` = earned − spent (F1); the balance is never stored.
6. **Adding.** `add_currency(currency, amount)` adds `amount` to that currency's earned total and returns ok. `amount` must be a whole number of 1 or more and `currency` must be `gold` or `diamonds`; otherwise nothing changes, the call is logged and returns refused. Only the systems in rule 3 call it.
7. **Spending.** `spend_currency(currency, amount)` is all or nothing. If `amount` is a whole number of 1 or more and `balance(currency)` ≥ `amount`, it adds `amount` to the spent total and returns ok. Otherwise nothing changes and it returns refused with a reason: `short` (the balance is too low) or `invalid` (a bad amount or currency, logged). There is no partial spend and no debt. `can_afford(currency, amount)` answers the same test and changes nothing.
8. **Balance cap.** A balance never passes `balance_cap` (999,999). An add that would pass it adds only the part that fits; the rest is lost and logged, and the call still returns ok. The cap exists so the counter has a fixed width (six digits) and the totals stay far inside whole-number range; the campaign's whole gold income must stay below it (invariant E4).
9. **A purchase is one write.** The buyer (Unit Cards & Upgrades, Faction Collection & Unlocks) calls `spend_currency` and, on ok, applies what was bought in the same frame. Save & Progress writes once at the end of that frame (its rule 6), so the spend and the thing bought are saved together or not at all. A buyer never applies a purchase before the spend returns ok, and never spends for something it then refuses.
10. **No refunds, no selling.** A purchase is final. Nothing bought can be sold back, and no card level or race is ever taken away to return its price. Delete progress is the only reset (rule 14).
11. **Amounts and prices are data, owned here.** One economy data file holds `region_star_gold`, `replay_percent`, `region_diamonds`, `card_cost`, `tier_cost_percent`, `race_cost` and `balance_cap` (Formulas). Other systems read the amounts by name through lookups: `star_gold(level_id)`, `win_gold(level_id)`, `region_diamonds(region_id)`, `card_upgrade_cost(card, to_level)` and `race_unlock_cost(race_id)`. No other GDD and no code states one of these numbers. The loader checks the invariants in Formulas (E1–E5) when the game starts. It checks all five, in the order E3, E1, E2, E4, E5, and reports every breach, one line each, naming the invariant; it does not stop at the first. In development a breach is an error naming the invariant. In a shipped build any breach replaces the **whole table** with the baseline and is logged, naming the invariant. No single value is repaired: E2, E4 and E5 compare several values, so none of them is "the failing one". The baseline is the set of defaults in Formulas, shipped as a read-only copy of the data file and never typed into code. A `race_cost` entry for a race the baseline does not price is kept when it is a whole number from 1 to 1,000. The checks then run once more: if the baseline still fails E4 or E5 against the loaded campaign and races, that is logged and the game starts anyway (a race the campaign cannot pay for stays out of reach until the data is fixed).
12. **Saved block.** The wallet is one named block, `wallet`, holding the four totals (Save & Progress rule 3). This GDD adds one migration step that creates the block with four zeros; it runs before Stars & Rewards' step, which pays an old save its star gold and region diamonds into the block (Stars & Rewards rule 10). The amounts that step reports for Save & Progress' one-time "Your progress was updated" message are the amounts actually added to this block's earned totals, after `balance_cap` (rule 8), so the message never promises more than the counters show (Stars & Rewards rule 10; Save & Progress rule 14; decided 2026-12-02). This GDD's own step adds nothing and reports nothing. On load each total must be a whole number of 0 or more; a spent total above its earned total is lowered to the earned total (balance 0), and an earned total that would put the balance above `balance_cap` is lowered to spent + `balance_cap`. Both are logged and neither is treated as damage (Save & Progress rule 10).
13. **Change event.** After every add or spend that returns ok and changes a total (an add at the cap changes nothing and raises nothing), the wallet raises `currency_changed(currency, balance, delta)`, with `delta` positive for an add and negative for a spend. Screens listen to it; the wallet draws nothing and plays nothing.
14. **Delete progress and read-only sessions.** `delete_progress()` gives a fresh profile, so all four totals are 0. The wallet listens to Save & Progress' `profile_reset` (its rule 11) and reads its block again. No `currency_changed` is raised for a reset: a screen that shows a balance reads it when it opens. In a session where Save & Progress refuses to write (a save from a newer version, its rule 9) the wallet works in memory and nothing is kept.
15. **Not this system's.** When a reward is due, which goals a win met and how a gain is shown belong to Stars & Rewards and the screens. What a card level gives and what owning a race means belong to Unit Cards & Upgrades and Faction Collection & Unlocks. This system answers two questions only: how much, and can the player pay.
16. **After the UAT build.** Purchases with money, rewarded ads and god power upgrades each add a source or a sink. Each one amends rules 2 and 3 in this GDD before it ships; none may break rule 4 without the player's decision.

### States and Transitions

None. The wallet is four numbers with no modes; every call is answered from the totals as they stand. Whether a buy button looks affordable or short is derived each time from `can_afford` and is never a stored state.

### Interactions with Other Systems

**Direction rule.** The wallet calls Save & Progress and nothing else. Every other system calls the wallet or listens to `currency_changed`; the wallet never calls a buyer or a screen.

| System | Direction | Data | Interface owner |
|--------|-----------|------|-----------------|
| Save & Progress | both | Out: the `wallet` block (four totals), reported on every change and written by Save's flush; one migration step. In: the block on load | Save & Progress owns the file and the flush and stores the block as reported (its rule 6); this GDD owns the block's shape, its only-rise rule and its validation |
| Stars & Rewards | in | Reads `star_gold(level_id)`, `win_gold(level_id)`, `region_diamonds(region_id)`. Calls `add_currency(gold, …)` inside `score_win` and `add_currency(diamonds, …)` inside `score_conquest`, which World Map & Regions calls immediately before a region's first conquest record; its migration step does not call `add_currency`: it adds an old save's star gold and region diamonds to the totals in the file copy's `wallet` block itself, by this GDD's amounts and `balance_cap` (Save & Progress rule 9) | Stars & Rewards decides when and how often; this GDD owns the amounts and the wallet |
| Unit Cards & Upgrades | in | Reads `card_upgrade_cost(card, to_level)`; calls `can_afford` and `spend_currency(gold, cost)` | This GDD owns the cost and the spend; Unit Cards & Upgrades owns card levels and what they give |
| Faction Collection & Unlocks (no GDD yet, provisional) | in | Reads `race_unlock_cost(race_id)`; calls `can_afford` and `spend_currency(diamonds, cost)` | This GDD owns the price and the spend; Faction Collection & Unlocks owns the purchase flow and the owned set |
| Factions | in (data) | The race records: which races are `diamonds` races and their `order`, used to check that every such race has a price (E5) | Factions owns the records; this GDD owns the price |
| Unit Roster & Stats | in (data) | Each unit kind's id and tier, for a card's cost (F5) | Unit Roster & Stats owns the kinds; this GDD owns the cost |
| Campaign Level Data | in (data) | Level ids and region ids for the lookups; the count of levels and regions for the income totals (F3, F4) | Campaign Level Data owns the ids; this GDD owns the amounts |
| Collection & Upgrade Screens (designed 2026-11-26) | out | `balance(currency)`, `currency_changed`, the cost lookups, `can_afford` for button states | That GDD owns the layout; this GDD owns the numbers |
| World Map & Regions, Menus & Screens | out | `balance(currency)` and `currency_changed` for any counter they show; the gains shown on the Win overlay and in the conquest sequence come from Stars & Rewards | The screens own what they draw |
| God & Goddess Powers (after UAT) | in | A second gold sink through `spend_currency` | Decided when that GDD is written |

## Formulas

`systems-designer` lens applied, with its cost checks (Lean mode, Section D). All amounts are whole numbers and all arithmetic is whole-number arithmetic. Every value marked *data file* lives in the economy data file (rule 11); its Range column is the safe range.

### F1. Balance

The balance formula is defined as:

`balance(currency) = earned(currency) − spent(currency)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| earned | int | 0 to spent + `balance_cap` | calculated (saved total) | Everything `add_currency` has added to this currency |
| spent | int | 0 to earned | calculated (saved total) | Everything `spend_currency` has taken from this currency |
| balance_cap | int | 9,999–999,999; default 999,999 | data file | The highest balance a currency may reach (rule 8) |

**Output Range:** 0 to `balance_cap`. It cannot be negative: a spend is refused unless `balance ≥ amount` (rule 7), and a loaded file with spent above earned is corrected to balance 0 (rule 12). It cannot pass the cap: an add is cut to `balance_cap − balance` (rule 8).
**Example:** gold earned 1,050, gold spent 900 → balance 150. A spend of 200 is refused as `short`; a spend of 100 leaves 50.

### F2. Gold for a star and for a win

The star_gold and win_gold formulas are defined as:

`star_gold(level_id) = region_star_gold[order of the level's region]`

`win_gold(level_id) = floor(star_gold(level_id) × replay_percent / 100)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| region_star_gold | int, one per region `order` | 0–2,000 each, never lower than the region before; default 100, 150, 200, 250, 300 for orders 1–5 | data file | Gold for each goal first held on a level of that region (the player's decision, 2026-11-25: rising by region) |
| replay_percent | int | 0–10; default 10 | data file | The share of a star's gold that every win pays, in percent |

**Output Range:** `star_gold` 0 to 2,000; `win_gold` 0 to 200. Defaults: `star_gold` 100 / 150 / 200 / 250 / 300 and `win_gold` 10 / 15 / 20 / 25 / 30 in regions 1 to 5. With `replay_percent` 0 there is no replay gold; with `star_gold` under 10, `win_gold` floors to 0. A region whose `order` has no entry uses the last entry in the table, logged.
**Why it rises:** card costs double per level (F5), so a flat income would slow upgrades to about one per three levels late in the campaign. A level of a later region also pays more on replay than one of an earlier region (15 against 10 in the UAT build), so the furthest region the player has reached is the best one to replay in. Inside one region every level pays the same `win_gold`, so there the quickest level is the best to replay: a region 2 win out-earns a gv-01 win per minute only when it takes less than 1.5 times as long (revised 2026-12-02, cross-GDD review G6; the measurement is AC28).
**Example:** gv-03 is in the Green Vale (`order` 1): `star_gold` = 100, `win_gold` = floor(100 × 10 / 100) = 10. A level of region 3: 200 and 20.

### F3. Gold income

The level_gold_max formula is defined as:

`level_gold_max(level_id) = 3 × star_gold(level_id) + win_gold(level_id)`

`region_gold_max(region_id) = sum of level_gold_max over the region's loaded levels`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| star_gold | int | 0–2,000 | calculated (F2) | Gold per goal first held |
| win_gold | int | 0–200 | calculated (F2) | Gold per win |
| loaded levels | list | 0–N per region | data file (Campaign Level Data) | The levels a region ships with |

**Output Range:** `level_gold_max` is the most a level pays once: a first win that meets all three goals (Stars & Rewards' `win_payout` at its maximum). 0 to 6,200; Green Vale 310, region 2 465. After that the level pays `win_gold` per win, without limit. This is a design check, not runtime code.
**Example:** Green Vale, 3 levels: 3 × 310 = 930 (900 star gold, paid once, and 30 from the three first wins). Region 2, 2 levels: 2 × 465 = 930 (900 and 30). The UAT build: 1,860.

**Campaign totals** (regions 1 and 2 as shipped since 2026-12-02; regions 3–5 have no levels yet, and 5 levels each is assumed and provisional):

| Region `order` | `star_gold` | `level_gold_max` | `region_gold_max` | Running total |
|---|---|---|---|---|
| 1 (Green Vale, 3 levels) | 100 | 310 | 930 | 930 |
| 2 (2 levels) | 150 | 465 | 930 | 1,860 |
| 3 | 200 | 620 | 3,100 | 4,960 |
| 4 | 250 | 775 | 3,875 | 8,835 |
| 5 | 300 | 930 | 4,650 | 13,485 |

### F4. Diamond income

The diamonds_available formula is defined as:

`diamonds_available = region_diamonds × regions_with_levels`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| region_diamonds | int | 1–1,000; default 50 | data file | Diamonds for a region's first conquest; one value for every region (the player's decision, 2026-11-22: a fixed reward). `region_diamonds(region_id)` returns it |
| regions_with_levels | int | 0–5 | calculated (Campaign Level Data) | The number of regions with at least one loaded level; only such a region can be conquered (World Map & Regions F2) |

**Output Range:** 0 to 5,000. UAT build (the Green Vale and region 2 hold levels, 2026-12-02): 100. All five regions: 250. A design check, not runtime code.
**Example:** two regions with levels → 2 × 50 = 100.

### F5. Card upgrade cost

The card_upgrade_cost formula is defined as:

`card_upgrade_cost(card, to_level) = floor(card_cost[to_level] × tier_cost_percent[tier of card] / 100)`

`card_total_cost(card) = sum of card_upgrade_cost(card, 2 … card_level_max)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| card_cost | int, one per `to_level` | 1–100,000 each, never lower than the level before; default 50, 100, 200, 400 for levels 2–5 | data file | Gold to raise a tier 1 card to `to_level` (the player's decision, 2026-12-02, cross-GDD review G1: halved from 100, 200, 400, 800 so that more of the card sink is reachable in the UAT build; one to two upgrades per level won, where 2026-11-25 said about one). The defaults double from 50 |
| tier_cost_percent | int, one per tier | 50–300 each, never lower than the tier before; default 100, 125, 150 for tiers 1–3 | data file | How much a card of that tier costs against the table, in percent (the player's decisions, 2026-11-25: cost rises with tier; rider +25%, summon +50%) |
| to_level | int | 2–`card_level_max` | calculated (Unit Cards & Upgrades) | The level the card would reach; a card starts at level 1 |
| card_level_max | int | 5 | data file (Unit Cards & Upgrades, in design) | The highest card level (the player's decision in that GDD, 2026-11-25) |
| card | id | a unit kind, such as `human_t1` | data file (Unit Roster & Stats) | The card's id is its unit kind's id; the kind's tier (1–3) picks the percent |

**Output Range:** 50 to 600 with the defaults; at the ends of the ranges 0 (a cost of 1 at 50%) to 300,000. A cost that works out below 1 is an error (E3): a free upgrade is not a purchase. A `to_level` below 2 or above `card_level_max`, one with no entry in the table, or a card that is not a loaded unit kind has no price: the lookup returns none and the buyer offers no purchase.

| Card tier | To level 2 | 3 | 4 | 5 | `card_total_cost` |
|---|---|---|---|---|---|
| 1, soldier | 50 | 100 | 200 | 400 | 750 |
| 2, rider | 62 | 125 | 250 | 500 | 937 |
| 3, summon | 75 | 150 | 300 | 600 | 1,125 |

**Example:** the human rider card (`human_t2`) at level 2 going to level 3: floor(100 × 125 / 100) = 125. The same card from level 1 to level 2: floor(50 × 125 / 100) = floor(62.5) = 62. One race's three cards to the top: 750 + 937 + 1,125 = 2,812 gold; the six UAT cards: 5,624; fifteen cards at five races: 14,060.

### F6. Race unlock cost

The race_unlock_cost formula is defined as:

`race_unlock_cost(race_id) = race_cost[race_id]`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| race_cost | int, one per `diamonds` race | 1–1,000 each; default `beast` 50 | data file | Diamonds to unlock that race (the player's decision, 2026-11-25: the beast costs one region) |
| race_id | id | a `diamonds` race | data file (Factions) | A `starter` race has no price |

**Output Range:** 1 to 1,000. A `starter` race, or an id that is not a loaded race, has no price: the lookup returns none. The elf, the spirit and the dragon get a price when they are added as data (Factions rule 2); E5 must hold when they are.
**Example:** `race_unlock_cost(beast)` = 50. Conquering the Green Vale pays 50, so the beast can be unlocked after the UAT build's third level, with region 2's two levels still unbeaten (decided 2026-12-02, cross-GDD review B1; this answers Factions Open Question 6). Region 2 pays 50 more, which no race in the UAT build costs.

### Invariants

The loader checks these at game start (rule 11).

- **E1, the farm guard.** `win_gold(level) ≤ star_gold(level) / 10` for every level, so 30 replay wins pay no more than one level's three stars (Stars & Rewards F4, `replay_ratio ≥ 30`). It holds by construction while `replay_percent ≤ 10`. A `replay_percent` above 10 also breaches E3 (its range); E1 stays its own check in case that range is ever widened.
- **E2, the first upgrade.** `star_gold(first level) + win_gold(first level) ≥` the cheapest `card_upgrade_cost` (a tier 1 card to level 2): a first win with only the win goal buys one upgrade. Defaults: 110 ≥ 50.
- **E3, whole and ordered.** Every amount and price is a whole number inside its range; every `card_upgrade_cost` is 1 or more; `region_star_gold`, `card_cost` and `tier_cost_percent` never fall from one entry to the next.
- **E4, under the cap.** The sum of `region_gold_max` over the campaign is at most `balance_cap / 2`, `diamonds_available ≤ balance_cap`, and no single cost is above `balance_cap`. Defaults: 13,485 ≤ 499,999 (the provisional campaign of F3; 1,860 as shipped).
- **E5, every race can be earned.** Every loaded `diamonds` race has a `race_cost`, and the sum of those costs is at most `diamonds_available`. Nothing is sold for money in the UAT build, so a race the campaign cannot pay for would stay locked for ever. Defaults: 50 ≤ 100 (two regions with levels, one `diamonds` race).

### Pace check: the UAT build (the Green Vale and region 2)

Five levels (three at 100 / 10, two at 150 / 15; revised 2026-12-02), human cards only (three cards), default values. Every upgrade bought is the cheapest one open.

| Result on every level | Gold earned | Bought | Left | Upgrades |
|---|---|---|---|---|
| Win goal only (1 star) | 3 × 110 + 2 × 165 = 660 | three cards to level 2 (50 + 62 + 75 = 187) and to level 3 (100 + 125 + 150 = 375) | 98 | 6 |
| Two goals (2 stars) | 3 × 210 + 2 × 315 = 1,260 | three cards to level 3 (187 + 375), soldier and rider to level 4 (200 + 250) | 248 | 8 |
| All goals (3 stars) | 3 × 310 + 2 × 465 = 1,860 | three cards to level 4 (187 + 375 + 750), soldier to level 5 (400) | 148 | 10 |

Six to ten upgrades in five levels: one to two per level won, the target since the costs were halved (2026-12-02, cross-GDD review G1; it was four to seven). **The first conquest** comes after gv-03, with 330, 630 or 930 gold earned so far. It pays 50 diamonds, which unlocks the beast; its three cards then open at 50, 62 and 75 (187). Region 2's two levels pay 330, 630 or 930 more, so a player who takes the beast can open all three of its cards from region 2's gold at any result, and one first win of gv-04 at two stars (315) pays for all three. **The second conquest** pays 50 diamonds that no UAT race costs: they stay in the wallet (decided 2026-12-02).

**What the UAT build funds** (2026-12-02). The two shipped regions pay 1,860 gold at most. That is 165% of levels 2 and 3 on the six UAT cards (1,124), 71% of levels 2 to 4 on them (2,624), 66% of one race's three cards to the top (2,812) and 33% of all six to the top (5,624; it was 16.5% of 11,250 before the costs were halved). At two stars on every level (1,260) the four shares are 112%, 48%, 45% and 22%; at one star (660) they are 59%, 25%, 23% and 12%. A three-star player lacks 952 gold to max one race, which is 64 region 2 replay wins, and 3,764 to max all six cards, 251 wins.

**Later regions** (provisional, 5 levels each in regions 3–5): through region 4 the campaign would pay 8,835, and the full campaign 13,485 against 14,060 for fifteen cards. At the halved costs star gold alone pays 96% of every card at five races, so "a player cannot max every card" holds only by 575 gold and the choice of what to upgrade no longer stays alive to the end by price alone. The costs of later content, or the second gold sink planned after UAT (rule 2), must restore it (Open Question 9). The UAT build is not affected.

### Loops and choices

- **The growth loop is intended.** Stronger cards win levels faster and cleaner, which earns the time and no-keep-lost stars, which pay more gold. Three things damp it: each goal pays once per level, so star gold is finite; a card's cost grows eightfold from its first upgrade to its last while a star's gold only triples from region 1 to region 5; and card stats stop at Unit Roster & Stats' bounds (U2–U4).
- **Replay farming is bounded, not removed.** `win_gold` is the one unlimited source. At about 2 minutes a win, E1 makes an hour of replays worth one level's three stars. Against prices it is worth more since the costs were halved: five Green Vale replay wins (50 gold) buy the cheapest upgrade. At `replay_percent` 5 a win pays 5 in the Green Vale and 7 in region 2, E2 still holds (105 ≥ 50) and the UAT build's once-only gold is 1,829 (AC28 decides whether that change is made).
- **Which card is the best buy depends on how the player's keeps stand.** Doubling costs push the player to raise cards evenly. Per launch the three cards cost the same per troop gained (Unit Cards & Upgrades, "What this GDD asks of the cost table"), but a keep launches its own level's kind on every rope it holds: with every slot sending, 100 soldiers a minute at level 1, 200 riders at level 2 and 300 summons at level 3. Per 100 gold at card level 2 that is 16.7, 32.3 and 50.0 extra troops per keep-minute, so the summon card wins unless the player's keeps spend more than three times as long at level 1 as at level 3 (revised 2026-12-02, cross-GDD review G3; this replaces "the cheapest upgrade is usually the best buy"). Whether the choice is live is measured by Unit Cards & Upgrades AC36; `tier_cost_percent` is the price lever if one card dominates (Open Question 2).
- **Every source has a sink and every sink a source.** Gold: stars and wins in, card upgrades out. Diamonds: regions in, races out. With two regions and one rare race the diamond economy is a single purchase in the UAT build, made with two levels still unbeaten; the second region's 50 diamonds have no sink until another race ships (accepted 2026-12-02). It becomes a choice of order when more races ship.

## Edge Cases

`systems-designer` not consulted — Lean mode. Review manually before production.

**Calls**
- **If `add_currency` or `spend_currency` gets an amount of 0, a negative amount, a fraction or an unknown currency**: nothing changes, the call is logged and returns refused (`invalid` for a spend); no `currency_changed` is raised.
- **If a spend asks for more than the balance**: refused as `short`; nothing changes and no event is raised. The buyer shows why (UI Requirements).
- **If a spend asks for exactly the balance**: ok; the balance is 0.
- **If two purchases are asked in the same frame** (a double tap): each `spend_currency` is answered in order from the totals as they then stand. The second is refused as `short` when the first left too little. When the balance covers both, both are spent; whether the second purchase is still valid (the card is now at its top level, the race is now owned) is the buyer's check before it spends (rule 9).
- **If an add would pass `balance_cap`**: only the part that fits is added, the rest is lost and logged, and `currency_changed` carries the amount really added. When nothing fits (the balance is at the cap) the call returns ok and no event is raised. At default values the cap cannot be reached by star gold (13,485 at most) and replay gold would need over 30,000 wins.

**Saving**
- **If the app closes after a spend and before the frame's flush**: neither the spend nor the purchase was written. On the next launch the currency is back and the purchase is not there (rule 9).
- **If the flush fails** (storage full): the wallet and the purchase stay in memory and Save & Progress retries both in one later write (its rule 7); they are never written apart.
- **If the backup file is loaded instead of the live file**: totals and purchases come from the same older file, so they agree with each other. The player loses the last changes of both together.
- **If a loaded file has a spent total above its earned total**: the spent total is lowered to the earned total, so the balance is 0, and it is logged. Nothing bought is taken away.
- **If a loaded file has a total that is negative or not a whole number**: a negative total becomes 0 and a fraction is rounded down; logged, then the check above applies.
- **If the file is at the current version but has no `wallet` block**: the block is created with four zeros and logged. Nothing is paid again: the goals already held and the regions already conquered stay paid in Stars & Rewards' eyes, so the player keeps what was bought and starts from a balance of 0.
- **If an old save is migrated**: this GDD's step creates the block with zeros; Stars & Rewards' step then pays star gold and region diamonds for what the save already holds (its rule 10). If the steps ran in the other order the grants would have no block to land in, so the order is fixed by the schema version numbers.
- **If progress is deleted**: all four totals are 0 in the fresh profile. No event is raised; a counter reads `balance` when its screen opens.
- **If the session is read-only** (a save from a newer version): adds and spends work in memory for the session and are gone at the next launch, like every other change (Save & Progress rule 9).
- **If the player edits the save file by hand**: they get the totals they typed, inside the load checks above. This is accepted for an offline build that sells nothing; it is reviewed before the store build (Open Question 4).

**Data and updates**
- **If a price rises or falls in an update**: nothing already bought is charged again or refunded. The saved totals stand and the new price applies to the next purchase.
- **If `region_star_gold` or `region_diamonds` changes in an update**: nothing already paid is topped up or taken back. Goals first held after the update pay the new amount.
- **If the economy data file fails any of E1–E5**: an error in development; in a shipped build the whole table is replaced by the baseline and it is logged (rule 11). If the baseline still fails E4 or E5 against the loaded content, that is logged too and play continues.
- **If a region's `order` has no entry in `region_star_gold`**: the last entry is used and it is logged (F2).
- **If a `diamonds` race has no `race_cost`**: an error in development (E5). In a shipped build the table is replaced by the baseline (rule 11); if the race has no price there either, `race_unlock_cost` returns none, the race cannot be bought and stays locked, and it is logged.
- **If the lookup is asked for a level, region, race or card level that is not loaded**: it returns none. A caller treats none as "no reward" or "no purchase" and never as 0.

**Play**
- **If a win pays gold and a conquest pays diamonds from the same level**: they are two adds at two moments (the win is scored in the match; the conquest is recorded after the map's conquest sequence), each written by its own flush. If the app closes between them, the map shows the sequence on the next open and the diamonds are paid then (World Map & Regions rule 6).
- **If every card is at its top level**: gold still arrives and has nothing to buy until a new race or a later sink exists. The counter stays visible.
- **If every `diamonds` race is owned**: any diamonds left stay in the wallet. In the UAT build the two regions pay 100 and the beast costs 50, so 50 diamonds stay in the wallet once both regions are conquered (decided 2026-12-02). The counter keeps showing them.
- **Degenerate strategy, replay farming**: a level can be replayed for `win_gold` without limit. It is accepted and bounded by E1 (30 replay wins for one level's three stars). The furthest region reached pays the most; inside a region every level pays the same, so the quickest one (gv-01 in the Green Vale: 7 keeps, 36 neutral troops, a rival that cannot attack at its first pass) is the best to farm, and farming it practises nothing (corrected 2026-12-02, cross-GDD review G6). If the playtest fails AC28, `replay_percent` goes from 10 to 5 (0 turns replay gold off). This is the one anti-farming mitigation in the design (decided 2026-12-02; cross-GDD review W13): `win_gold` has no switch of its own because it is derived from `replay_percent` (F2), and Stars & Rewards states no mitigation and points here (its Edge Cases; its Open Question 3 is closed).

## Dependencies

### Depends on (upstream)

| System | Hard / Soft | Direction | What this system needs | Status |
|--------|-------------|-----------|------------------------|--------|
| Save & Progress | Hard | both | Storage for the `wallet` block (stored as reported), the end-of-frame flush, one migration step, Delete progress and `profile_reset` | Approved; it already expects this block (its rules 3 and 9) |
| Campaign Level Data | Soft (data) | in | Level and region ids, each level's region and the region's `order`; the counts behind F3 and F4 | Approved. Without it the lookups return none |
| Factions | Soft (data) | in | Which loaded races are `diamonds` races (E5) | Approved |
| Unit Roster & Stats | Soft (data) | in | Each unit kind's id and tier, which pick a card's `tier_cost_percent` (F5) | Approved |

### Depended on by (downstream)

| System | Hard / Soft | Direction | What it needs from this system | Status |
|--------|-------------|-----------|--------------------------------|--------|
| Stars & Rewards | Hard | in | `add_currency`; `star_gold`, `win_gold`, `region_diamonds`; E1 | Approved; amounts sent 2026-11-25 |
| Unit Cards & Upgrades | Hard | in | `card_upgrade_cost`, `can_afford`, `spend_currency(gold, …)` | Approved (5 card levels, cost by level and tier, card id = unit kind id) |
| Faction Collection & Unlocks | Hard | in | `race_unlock_cost`, `can_afford`, `spend_currency(diamonds, …)` | Approved |
| Collection & Upgrade Screens | Hard | out | `balance`, `currency_changed`, the cost lookups | Approved |
| World Map & Regions, Menus & Screens | Soft | out | `balance` and `currency_changed` for a counter, if they show one | Approved; no counter in UAT-1 |
| God & Goddess Powers | Soft | in | A gold sink | After UAT |

### Consistency to fix

Edits other documents need. None is applied by this GDD; each goes to the session that owns the file. Edits 1 and 7 were applied 2026-11-29 after the cross-GDD review.

1. `save-progress.md` (applied 2026-11-29), rule 6 and the Stars & Rewards rows (Interactions, Depended on by): `add_currency` is the wallet's call (this GDD, rule 6), not a call Save & Progress receives. Save receives the `wallet` block. Its "Currencies & Economy … own named block and a schema migration step" rows stay as they are.
2. `factions.md`, rule 11: the race's price is this GDD's (`race_unlock_cost`); the purchase and the owned set stay Faction Collection & Unlocks'. Its Open Question 6 is answered: yes, the beast costs 50 and the Green Vale pays 50.
3. `stars-rewards.md`: the amounts are no longer placeholders (Green Vale 100 / 10, `region_diamonds` 50; `star_gold` rises by region); its `add_currency` row belongs under Currencies & Economy; its Open Question 2 is answered.
4. `campaign-level-data.md`, Interactions: add a row for this system (out: ids, the level's region, region `order`, level counts).
5. `systems-index.md`: row 15 also depends on Campaign Level Data (soft) and Factions (soft); the Currencies & Economy risk row and the two closed diamond questions can cite this GDD.
6. `game-concept.md`: "amounts provisional" (§3 World map) and the first open question (diamonds per region, the price of a rare race) are answered: 50 and 50.
7. `world-map-regions.md` (applied 2026-11-29), Open Question 6: the diamond reward is `region_diamonds` (50); where it is shown stays Stars & Rewards' (its `conquest_reward(region)`, drawn in World Map's conquest sequence).
8. `unit-roster-stats.md`, the edge case on a card upgrade past U2–U4: there is no refund (rule 10); the upgrade is refused before any gold is spent.

## Visual/Audio Requirements

`art-director` and `audio-director` not consulted — Lean mode. Review manually before production.

The wallet draws nothing and plays nothing; it raises `currency_changed` and the screens answer. What they must respect:

- **A gain uses Accent Gold; a spend does not.** Accent Gold means "a gain just happened" (art bible §4). A rising gold or diamond count may flare in it, briefly. A spend is not a gain: the count falls plainly and the flare goes to the thing bought (the card that levelled up, the race that joined), which is where Pillar 3 says progress shows.
- **The coin and the gem are icons, not owner colours.** At rest the gold coin must not read as the player's Heraldic Gold trim (which always touches blue) or as an Accent Gold flare (which always moves). The diamond gem must not be royal blue (the player's colour), crimson or monster green, and must not look like a slot dot, which is already drawn as a small diamond rune socket. Both icon designs are the art director's (Open Question 6).
- **Never a sales look.** No pulsing price, no glow on a buy button, no banner over the counter: "gold stays a reward and not a sales pitch" (art bible §2).
- **Audio** arrives with the Audio GDD (after UAT). It will need three cues: a gain, a purchase, and a soft refusal that is not a buzzer.

## Game Feel

- **A gain is watched.** The count rises to its new value in view of the player instead of jumping, so the reward is seen arriving. The screen that shows it owns the timing.
- **A purchase is instant and certain.** The spend and its result happen on the frame of the tap: the count falls, the thing bought changes, and nothing waits on a spinner. A purchase never half-happens (rule 9).
- **Short is known before the tap.** A price the player cannot pay looks unaffordable before they touch it. How much is missing is always shown beside it (the "N more" line), not only after a tap; a tap on the disabled button nudges that line once and never opens a shop: nothing is for sale (decided 2026-11-29, `design/ux/collection.md`).
- **Nothing is ever taken back.** No tax, no decay, no loss on defeat, no refund to regret. A balance only falls when the player chooses to spend it.

## UI Requirements

The layouts are Collection & Upgrade Screens' and the Win overlay's; this GDD fixes what they show about currency.

- **Where a counter shows.** Both balances show wherever a currency can be spent (the collection and upgrade screens). A gain shows where it is earned: the gold line on the Win overlay and the diamonds in the conquest sequence, both filled by Stars & Rewards. No currency shows on the table during a match (Pillar 2).
- **A counter is an icon and a number.** The number is the full balance with a thousands separator (15,500, not 15.5K), six digits at most (`balance_cap`). The icon's shape tells the currency; colour alone never does.
- **A price is always shown before a purchase**, as the currency icon and the cost from the lookup, on the control that buys. An unaffordable price has its own look, from `can_afford`.
- **A refused purchase says why**: the amount missing (cost − balance), in words from the strings file. A refusal is not an error box.
- **A diamond purchase asks once.** A purchase is final (rule 10) and diamonds are rare, so unlocking a race confirms before it spends. A gold upgrade is small and frequent and does not confirm. Both are provisional until the buyers' GDDs are written.
- **Counters follow the event.** A visible counter updates from `currency_changed`; it never keeps its own copy of the balance.

> **📌 UX Flag — Currencies & Economy**: this system has UI requirements. Run `/ux-design` for the collection and upgrade screens before writing epics; stories that touch the UI should cite `design/ux/[screen].md`, not this GDD.

## Cross-References

| This Document References | Target GDD | Specific Element | Nature |
|--------------------------|-----------|------------------|--------|
| Storage (the block is stored as reported), flush, migration, validation, Delete progress | `save-progress.md` | Rules 3, 5, 6, 7, 9, 10, 11 | Storage contract |
| When gold and diamonds are paid; the goals; the old-save re-score | `stars-rewards.md` | Rules 6, 7, 10; F3 `win_payout`; F4 `replay_ratio` | Caller of `add_currency`; reader of the amounts |
| Which races are bought with diamonds | `factions.md` | Rules 1, 2, 11; Open Question 6 | Data read; price owned here |
| Level and region ids, region `order`, level counts | `campaign-level-data.md` | Rules 1, 12; the content table (the Green Vale and region 2) | Data read |
| A region with no levels cannot be conquered; the conquest record | `world-map-regions.md` | F2; rule 6; Open Question 6 | Rule this GDD relies on |
| Card upgrades stop at the stat bounds | `unit-roster-stats.md` | Rule 10; U2–U4 | Limit on the gold sink |
| Rewards never show only as a number; a level lasts 2–3 minutes | `game-concept.md` | Pillars 2 and 3; Decisions (diamonds) | Design constraint |
| The two golds; no sales look | `design/art/art-bible.md` | §2 Defeat note; §4 Accent Gold and Heraldic Gold | Visual constraint |
| Card levels and what they give | `unit-cards-upgrades.md` (in design, session bb) | `card_level_max`; the buyer of F5 | Provisional |
| The race purchase and the owned set | Faction Collection & Unlocks (no GDD yet) | The buyer of F6 | Provisional |

## Acceptance Criteria

`qa-lead` lens applied (Lean mode, Section H). "Default data" is the economy data file with the values in Formulas; criteria that need other values use a fixture file, not numbers typed into the test. [Logic] criteria are automated unit tests; [Integration] criteria run with Save & Progress (and Stars & Rewards where named); [Config] is a check of the shipped data file.

**The wallet**
- **AC1 [Logic] (rules 1, 5; F1)**: GIVEN a fresh profile, THEN `gold_earned`, `gold_spent`, `diamonds_earned` and `diamonds_spent` are 0 and both balances are 0.
- **AC2 [Logic] (rules 6, 13)**: GIVEN a fresh profile, WHEN `add_currency(gold, 110)` is called, THEN it returns ok, `gold_earned` is 110, the gold balance is 110, the diamond totals are unchanged, and exactly one `currency_changed(gold, 110, +110)` is raised.
- **AC3 [Logic] (rule 6)**: GIVEN a gold balance of 110, WHEN `add_currency` is called with an amount of 0, −5 or 2.5, or with the currency `silver`, THEN each call returns refused, no total changes, each is logged and no event is raised.
- **AC4 [Logic] (rule 7; F1)**: GIVEN gold earned 1,050 and spent 900, WHEN `spend_currency(gold, 200)` is called, THEN it returns refused with `short`, no total changes and no event is raised; WHEN `spend_currency(gold, 100)` is called, THEN it returns ok, `gold_spent` is 1,000, the balance is 50 and `currency_changed(gold, 50, −100)` is raised.
- **AC5 [Logic] (rule 7, boundary)**: GIVEN a gold balance of 100, THEN `can_afford(gold, 100)` is true and `can_afford(gold, 101)` is false, and neither call changes a total; WHEN `spend_currency(gold, 100)` is called, THEN it returns ok and the balance is 0; WHEN `spend_currency(gold, 1)` follows, THEN it returns refused with `short`.
- **AC6 [Logic] (rule 7)**: GIVEN any balance, WHEN `spend_currency` is called with an amount of 0, −1 or 1.5, or with an unknown currency, THEN it returns refused with `invalid`, no total changes and the call is logged.
- **AC7 [Logic] (rule 8; F1 cap)**: GIVEN a fixture `balance_cap` of 9,999 and a gold balance of 9,949, WHEN `add_currency(gold, 100)` is called, THEN it returns ok, the balance is 9,999, the event's delta is +50 and the lost 50 is logged; WHEN `add_currency(gold, 10)` follows, THEN it returns ok, the balance stays 9,999 and no event is raised.
- **AC8 [Logic] (rule 4)**: GIVEN gold balance 500 and diamond balance 0, WHEN `spend_currency(diamonds, 1)` is called, THEN it returns refused with `short` and the gold balance is still 500; and the wallet's public calls are exactly `add_currency`, `spend_currency`, `can_afford`, `balance` and the five lookups (no call takes one currency and gives the other).
- **AC9 [Logic] (rules 5, 10)**: GIVEN the fixed call list in the test fixture (valid and invalid adds and spends on both currencies), WHEN the calls run in order, THEN no saved total is ever lower after a call than before it, and no balance is ever negative or above `balance_cap`.
- **AC10 [Logic] (double tap)**: GIVEN a gold balance of 150, WHEN `spend_currency(gold, 100)` is called twice in one frame, THEN the first returns ok, the second returns refused with `short`, and the balance is 50.

**Amounts and prices**
- **AC11 [Logic] (rule 11; F2)**: GIVEN default data, THEN `star_gold` is 100 and `win_gold` is 10 for each of gv-01 to gv-03, and 150 and 15 for gv-04 and gv-05 (region 2); and for a fixture level in a region of `order` 3, 4 and 5 they are 200 / 20, 250 / 25 and 300 / 30.
- **AC12 [Logic] (F2 boundaries)**: GIVEN `replay_percent` 0, THEN `win_gold` is 0 for every level; GIVEN `region_star_gold` of 5 for `order` 1, `card_cost[2]` of 5 (so E2 holds: 5 + 0 ≥ 5) and `replay_percent` 10, THEN `win_gold(gv-01)` is 0; GIVEN a fixture region of `order` 6 and the five default entries, THEN its levels' `star_gold` is 300 and the missing entry is logged.
- **AC13 [Logic] (F3)**: GIVEN default data and the shipped levels, THEN `level_gold_max` is 310 for each of gv-01 to gv-03 and `region_gold_max(gv)` is 930; it is 465 for gv-04 and gv-05 and `region_gold_max(r2)` is 930.
- **AC14 [Logic] (F4, F6)**: GIVEN default data and the shipped campaign (the Green Vale and region 2 holding levels), THEN `region_diamonds(gv)` and `region_diamonds(r2)` are 50, `diamonds_available` is 100, `race_unlock_cost(beast)` is 50, and `race_unlock_cost(human)` and `race_unlock_cost` of an unknown id return none.
- **AC15 [Logic] (F5)**: GIVEN default data and `card_level_max` 5, THEN `card_upgrade_cost` for `to_level` 2, 3, 4 and 5 is 50, 100, 200 and 400 for `human_t1` (sum 750), 62, 125, 250 and 500 for `human_t2` (sum 937; 62 is floor(62.5)) and 75, 150, 300 and 600 for `human_t3` (sum 1,125); the beast's three cards cost the same as the human card of their tier; and `to_level` 1, `to_level` 6 and an unknown card id return none.
- **AC16 [Config] (E1–E5)**: GIVEN the shipped economy data file and the shipped campaign and race data, WHEN the game starts, THEN E1 to E5 all hold and no economy check is logged.
- **AC17 [Logic] (E1–E5, each failing)**: GIVEN a fixture with `replay_percent` 11 (E3 and E1), or `card_cost` 120, 120, 200, 400 (E2: 110 < 120; level 3 is raised with level 2 so that E3 still holds), or `card_cost` 100 then 90, or `tier_cost_percent` 100, 90, 150 (E3), or `balance_cap` 9,999 against a 15,500 campaign (E4), or `race_cost[beast]` 60 or absent with one region holding levels (E5), WHEN the loader runs in a development build, THEN it reports an error naming each breached invariant; WHEN it runs as a shipped build, THEN for each fixture every value in the table equals the baseline (`region_star_gold` 100 / 150 / 200 / 250 / 300, `replay_percent` 10, `region_diamonds` 50, `card_cost` 50 / 100 / 200 / 400, `tier_cost_percent` 100 / 125 / 150, `race_cost[beast]` 50, `balance_cap` 999,999), one log line per breached invariant names it (two for the `replay_percent` fixture, E3 then E1; one for each of the others), and E1 to E5 hold afterwards.
- **AC17b [Logic] (rule 11, a baseline that cannot hold)**: GIVEN a fixture with a second `diamonds` race `elf` priced 50, `replay_percent` 11 and one region holding levels, WHEN the loader runs as a shipped build, THEN the table is the baseline with `race_cost[elf]` 50 kept, the E3 and E1 breaches and the remaining E5 breach (100 > 50) are each logged, and the game starts; GIVEN a `diamonds` race with no `race_cost` and none in the baseline, THEN `race_unlock_cost` of that race returns none.
- **AC18 [Logic] (a price change)**: GIVEN a saved profile with gold earned 500 and spent 300, WHEN it is loaded with a fixture where `card_cost[3]` is 200 instead of 100, THEN the totals are unchanged, the balance is 200 and `card_upgrade_cost(human_t1, 3)` is 200.

**Saving**
- **AC19 [Integration] (rules 5, 12)**: GIVEN a fresh profile, WHEN 310 gold is added, 100 gold is spent and 50 diamonds are added, the frame ends and the app is relaunched, THEN the totals are 310 / 100 / 50 / 0 and the balances are 210 gold and 50 diamonds.
- **AC20 [Integration] (rule 9)**: GIVEN a gold balance of 100 and a stub buyer holding a card at level 1, WHEN the buyer spends 100 and sets the card to level 2 in one frame and the frame ends, THEN one file write holds both `gold_spent` 100 and the card at level 2; GIVEN the same start, WHEN the process is stopped after the spend and before the end of the frame and the app is relaunched, THEN the gold balance is 100 and the card is at level 1.
- **AC21 [Logic] (rule 12, load checks)**: GIVEN a file with `gold_earned` 100 and `gold_spent` 250, WHEN it loads, THEN `gold_spent` is 100, the balance is 0 and the change is logged; GIVEN `diamonds_earned` −5, THEN it loads as 0; GIVEN `gold_earned` 2,000,000 and `gold_spent` 0, THEN `gold_earned` loads as 999,999. None of the three is treated as a damaged file.
- **AC22 [Integration] (rule 12, migration)**: GIVEN a UAT-1 save with gv-01 beaten and no `wallet` block, WHEN it is loaded by a build with this GDD's migration step and Stars & Rewards' step stubbed out, THEN the file is written back with a `wallet` block of four zeros and every level result unchanged; and the step's version number is lower than the Stars & Rewards step's.
- **AC23 [Integration] (rule 14)**: GIVEN gold earned 500 and spent 200, WHEN `delete_progress()` is confirmed, THEN all four totals are 0 in memory and in the next file written; GIVEN a read-only session, WHEN `add_currency(gold, 100)` is called, THEN the balance is 100 in memory and the file on disk is unchanged after the frame ends.

**With the rest of the game**
- **AC24 [Integration] (rule 3; E2; Stars & Rewards)**: GIVEN a fresh profile and default data, WHEN gv-01 is won for the first time meeting only the win goal, THEN the gold balance is 110 and `can_afford(gold, card_upgrade_cost(human_t1, 2))` is true; WHEN gv-01 is won again with no new goal, THEN the balance rises by exactly 10; WHEN gv-01 is lost or quit, THEN no total changes.
- **AC25 [Integration] (rule 3; F4, F6; Stars & Rewards)**: GIVEN default data and every Green Vale level beaten, WHEN the region's conquest is recorded for the first time, THEN the diamond balance is 50 and `can_afford(diamonds, race_unlock_cost(beast))` is true; WHEN the app is relaunched and the map is opened again, THEN the diamond balance is still 50. GIVEN the beast then unlocked (balance 0) and region 2's two levels beaten, WHEN region 2's conquest is recorded for the first time, THEN the diamond balance is 50 and `diamonds_earned` is 100.
- **AC26 [Integration] (pace check)**: GIVEN default data and a scripted profile that wins gv-01 to gv-05 once each meeting two goals, THEN gold earned is 630 after gv-03 and 1,260 after gv-05; WHEN it buys level 2 and level 3 on the three human cards, THEN six spends return ok and the balance is 698; WHEN it then buys level 4 on `human_t1` (200) and on `human_t2` (250), THEN both spends return ok and the balance is 248; WHEN it then asks for level 4 on `human_t3` (300), THEN the spend returns refused with `short`. GIVEN the same profile meeting all three goals on every level (1,860 gold), WHEN it buys levels 2, 3 and 4 on the three human cards and level 5 on `human_t1`, THEN ten spends return ok and the balance is 148.
- **AC27 [Review] (rule 2)**: In the code, `spend_currency(gold, …)` is called only by Unit Cards & Upgrades and `spend_currency(diamonds, …)` only by Faction Collection & Unlocks; `add_currency` is called only by Stars & Rewards. Checked at code review, not by a test.
- **AC28 [Playtest] (replay farming; Open Question 7)**: GIVEN the UAT-2 playtest's play records of at least 5 testers, WHEN the replay wins each tester made before their first gv-05 win are counted by level, THEN the median tester has at most 5 replay wins on levels of a region earlier than the furthest region they had reached at the time. A fail sets `replay_percent` to 5 in the data file and repeats the count at the next playtest. The count of replay wins per level is recorded either way.

**Coverage check.** Rules 1 and 3–14 and formulas F1–F6 with E1–E5 have criteria above; rule 2 is a review check (AC27); rules 15 and 16 state scope and have none. The edge cases on closing mid-purchase, load checks, a missing table entry, a price change and a double tap are AC20, AC21, AC12, AC18 and AC10. Two edge cases have no criterion here because another GDD owns the behaviour: the old-save re-score (Stars & Rewards) and the conquest paid on the next open (World Map & Regions). The criteria for what the screens show are the screens' GDDs' to write.

## Open Questions

| # | Question | Owner | Target |
|---|----------|-------|--------|
| 1 | How many levels regions 3–5 hold (region 2 holds 2 since 2026-12-02). The campaign totals in F3 assume 5 each | Campaign Level Data, level-designer | When UAT-2 content is planned; re-run `/balance-check` then |
| 2 | Whether one card is always the best buy. Per launch the three cost the same per troop gained; per keep-minute the summon card gains three times the soldier's (Loops and choices), so the answer depends on how long keeps stand at each level. Measured by Unit Cards & Upgrades AC36 (pass: the best tier's veterans per 100 gold are at most 2.0 times the worst's). `tier_cost_percent` (100 / 125 / 150) is the lever | economy-designer | First UAT-2 playtest |
| 3 | The prices of the elf, the spirit and the dragon. E5 caps their sum at what the regions pay | This GDD, with Factions | When each race is added as data |
| 4 | Hand-edited save files give free currency. Accepted offline with nothing sold | security-engineer | Before the store build |
| 5 | Sources and sinks after UAT: purchases, rewarded ads, a revive paid in gems, god power upgrades and the gold split | This GDD (amended), economy-designer | Store build planning |
| 6 | The coin and gem icons: colours that are neither of the two golds at rest nor the player's blue, and a gem that is not a slot dot | art-director | Art bible §5 onward, then `/asset-spec` |
| 7 | Whether `replay_percent` 10 is the right trickle, or farming replaces progress. Measured by AC28 (a median of more than 5 replay wins in an earlier region before gv-05 fails it); the remedy is `replay_percent` 5 and no other (decided 2026-12-02) | Playtest | UAT-2 |
| 9 | At the halved `card_cost` (2026-12-02) the provisional full campaign pays 13,485 gold against 14,060 for fifteen cards, 96%. What keeps the upgrade choice alive in regions 3–5: a longer `card_cost` table, a higher `card_level_max`, or the god power sink (rule 2)? | economy-designer | When region 3's content is planned |
| 8 | ~~Whether the World Map shows the two counters, or only the collection screens do~~ Closed 2026-11-29 by `design/ux/world-map.md`: no wallet counters on the map; the Collection screen shows both (Collection & Upgrade Screens rule 13) | World Map & Regions UX spec | Closed |
