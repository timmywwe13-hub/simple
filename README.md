# Cottage Creek Fishing

A simple, polished 2D fishing game with a collection-and-progression loop, built in **Godot 4.7** (GDScript, Canvas 2D rendering, no external assets).

**Play in your browser** (v1.12.0 - winter's work): [cottage-creek-fishing-v110.surge.sh](https://cottage-creek-fishing-v110.surge.sh/) · [cottage-creek-v110.surge.sh](https://cottage-creek-v110.surge.sh/) · [cottagecreek-v110.surge.sh](https://cottagecreek-v110.surge.sh/) · [creekfishing-v110.surge.sh](https://creekfishing-v110.surge.sh/)
**GitHub Pages mirror:** [timmywwe13-hub.github.io/simple/build/web](https://timmywwe13-hub.github.io/simple/build/web/)
**Seeing an old cached build?** Open [reset.html](https://cottage-creek-fishing-v110.surge.sh/reset.html) once, then reload the game.

## How to run

1. Open **Godot 4.x** and click **Import** → select this folder (`simple2/`) → choose `project.godot`.
2. Press **Play** (or `F5`). The game boots to the main menu.
3. Alternatively, run a quick headless check: `godot --headless --path . --quit-after 60`.

To rebuild the browser version after changing scripts:

```bash
godot --headless --path . --export-release Web build/web/index.html
```

## Controls

| Action | Key / Mouse |
|---|---|
| Start game (menu) | `SPACE`, `Enter`, or left-click "START FISHING" |
| Aim cast | Move mouse |
| Cast / hook / reel | `SPACE` or left-click |
| Walk along the bank | `A` / `D` (or arrows) |
| Take out / put away fishing rod | `R` |
| Board / land boat | `B` |
| Sail the boat (while aboard) | `A` / `D` (or left/right arrows) |
| Reach Open Water | sail past the east edge of the water in the boat |
| Sail deeper | sail east again at the edge for the Kelp Shelf, then the Midnight Trench |
| Return from Open Water | sail west at the edge, zone by zone, back to shore |
| Visit Coconut Isle | sail east from the Deep Sea shore |
| Leave Coconut Isle | walk west off the end of the beach |
| Take out / put away the axe (island) | `G` |
| Chop a palm / craft (island) | `E` or click near a palm; `Escape` opens the shop |
| Switch fishing spot | `1`–`4` |
| Open the Fish Index | `I` (from the menu or right on the water) |
| Set / collect a set line (bank) | `P` (or the touch `LINE` button) |
| Open the Angler Almanac | menu or pause button `ALMANAC` |
| Pause / back | `Escape` (pauses while fishing; closes menus) |
| Stats and sound | menu button `STATS & SOUND` |
| Settings | menu or pause button `SETTINGS`, or `F11` for fullscreen |
| What's New / patch notes | menu or pause button `WHAT'S NEW`, `U` in Town |
| Play the Lucky Lily (Town) | walk to the riverboat and press `E` |
| Harvest Feast / Frost Fair board (Town) | walk to the long table and press `E`; also the menu's season row (`HARVEST FEAST` / `FROST FAIR` / `SEASON & ALBUM`) |
| Season calendar | the same menu row between events, or `CALENDAR` on the Fair board |
| Cycle fishing spots (gamepad) | shoulder buttons |
| Everything else (gamepad) | left stick / D-pad, `A`/`X`, `B` to pause/back |
| Quit | close window |

**On touchscreens** (phones/tablets) the game switches to a thumb-stick and
context buttons: an analog stick with a dead zone for walking and sailing,
tap the water to aim, and a large action button that becomes CAST / HOOK /
REEL / HOLD / CHOP. Only the buttons you need right now stay on screen
(rod, boat, axe, line, spots `1`–`4`, index and menu), sized for thumbs and inset for notches and rounded corners. Multi-touch works: walk with the
left thumb while fishing with the right. Set **TOUCH UI** to `ON` to use the
controls on a desktop, or `OFF` to hide them on a tablet; `AUTO` follows the
device.

### Developer codes (typed on the number row, in Town or at the water)

| Code | What it does |
|---|---|
| `2222` | Unlock everything: coins, gear, boats, all regions, the full Index, the 20-card Feast album + The Harvest Queen, and 999 Fair tokens. **It no longer changes the season** - the world keeps whatever the real calendar says |
| `1219` | Toggle **the Frost Fair** off-season (Dec 19 is its start date). The winter palette comes in and the pond, river and lake freeze solid so you can walk on the ice |
| `1122` | Toggle **the Harvest Feast** off-season (Nov 22). Autumn palette, open packs, the autumn world |

Only one event can be forced at a time, the flags live in the running session
only and are never written to the save, so a cheated save opens on the real
calendar the next launch.

## Gameplay loop

1. **Cast** — aim with the mouse, press `SPACE`/click to cast the bobber.
2. **Wait for a bite** — a `!` indicator flashes over the bobber with a bite sound. Click quickly to hook.
3. **Reel** — each hooked fish rolls 50/50 between two minigames. Timing bar: the green is set once when the fish is hooked, covers 40% of the bar and gets 4% wider per rod tier (the gold centre is a perfect catch for +15%). Tug-of-war: hold `SPACE` to reel in and keep the tension marker inside the slowly drifting green band.
4. **Catch popup** — fish name, weight, rarity, coin value, plus a `NEW SPECIES!` badge on first catch and tags for perfect / daily / hot-demand bonuses.
5. **Sell / Index** — open the Fish Index (`I`, also mid-fishing: collection log with silhouettes until caught, plus region and uncaught filters) or the Tackle Shop (sell all fish for coins).
6. **Upgrade** — buy better rods (faster tug reeling and a 4% wider green window), lines (fewer escapes), bait (attracts rarer fish), lanterns (faster night bites), and bigger buckets (more inventory).
7. **Progress** — unlock the River, Lake, and Deep Sea regions by coins; each has its own fish table. Day/night, weather, daily catches and daily market demand change which fish are worth chasing.
8. **Coconut Isle** — sail east from the Deep Sea to a tropical beach. Buy the axe in the shop, chop the palms for coconuts (each palm regrows in 20 minutes, with a timer over the stump), then spend the coconuts in **Coconut Isle Crafting** to build rods 25% better than every shop rod. The isle's own fish only bite with bait.
9. **The Lucky Lily** — walk to the toy-coin riverboat in Town and press `E`. Pick a stake from 10 to 500 coins, then call **Skipper's Coin**, pick a **Pearl Shell**, or spin the **Lucky Catch** reel. Every payout includes the returned stake; the ledger tracks your session and lifetime results.
10. **The Harvest Feast (Nov 22 – Dec 1)** — the whole world turns autumn and the town's long table opens. Catch the five seasonal fish, donate fish to grow the table through four stages, and spend Feast tokens on 3-card packs. A free pack lands every event day. Collect all 20 cards to be awarded **The Harvest Queen**, a gilded hull with the Sea Trawler's stats. Packs and earning close on Dec 1 at 23:59; the album, spares, trophy and boat stay forever, and a 19/20 near-miss finishes next November.
11. **The Frost Fair (Dec 19 – Jan 6)** — the same pitch re-dresses for winter: ice-blue awning, icicles, post lanterns and a fir. The creek freezes over (all regions get a winter palette, snow weather and snowfall), **the pond, river and lake turn to blue ice you can walk out onto**, five winter fish bite only during the Fair, and a 15-card album trades in Fair tokens. Donate fish to light **the Lantern Ice** through four stages for bonus packs. Finish 15/15 for **The Frost Queen** (speed 250, +40% value, rare bites +30%, warm cabin). January 6 closes packs; the album and trophy stay forever. No ice-fishing spot is gated behind a purchase: the Fair is playable on day one. The **Season Calendar** lists both events, their windows and countdowns.
12. **Species mastery** — every species counts toward Bronze (5 catches), Silver (15) and Gold (40). Each medal pays once (25 / 100 / 300 coins), and each Gold species adds +0.5% to every sale up to +15%. Your Angler Rank totals 219 mastery points across 73 species: Novice, Apprentice, Angler, Veteran, Master, Legend.
13. **Daily challenges and set lines** — the Quest Board in Town carries three daily challenges with streak-scaled payouts and a 150-coin completion bonus. Buy a Willow (300), Braided (800) or Trotline Rack (1,600) and press `P` on a bank to leave a line for eight minutes; collect one fish when the bell rings. Lines never break your catch streak.
14. **The Angler's Almanac** — a full-screen reference from the menu or pause screen: rank progress, all 73 species and their medals, today's board, lifetime records and three rotating field notes.

**Gambling is toy-coins only.** The Lucky Lily never takes real money, never sells chips and cannot be topped up with a purchase. Its fixed odds carry a house edge, and casino coins are kept separate from fish sales and the 2X coin event.

## Settings

Open **SETTINGS** from the start menu or the pause menu:

- **Music / SFX** volume sliders (separate audio buses). The mute button still works independently.
- **Fullscreen** toggle, also `F11`; the choice is restored on the next launch.
- **Reduce motion** — disables screen shake, hurt flashes and lightning strobes while keeping the sounds.
- **Touch UI** — `AUTO` (show on touch devices), `ON`, or `OFF`.
- **Quality** — `AUTO`, `LOW`, `MEDIUM` or `HIGH`; controls ambient fish, particles, mist and spray.
- **Reset progress** — two clicks to confirm; keeps your settings but clears coins, fish, gear and unlocks.

Settings are saved with your progress and old saves pick up the defaults.

## Save system

Progress (coins, inventory, fish index, gear, unlocked regions, quests,
settings, and the selected Lucky Lily stake) auto-saves to `user://save.json` and resumes on restart. Saves
are debounced (at most once a second) and written atomically: a temp file
with a checksum, then the old save is kept as `save.bak`. A corrupt or
truncated save falls back to the backup instead of wiping progress, and
travel/quit/focus-loss flush immediately. In the browser, `user://` lives
in IndexedDB.

## Project structure

```
res://main.tscn          # Main scene (Node2D)
res://scripts/main.gd    # Game loop: cast/bite/reel, rendering, UI screens
res://scripts/GameState.gd # Save/load, inventory, index, gear, quests, mastery, dailies, lines, audio SFX
res://scripts/almanac_db.gd # Mastery thresholds, rank titles, daily table, field notes
res://scripts/casino_db.gd # Lucky Lily fixed odds, payouts and reel stops
res://scripts/casino.gd    # Lucky Lily riverboat art and toy-coin panel
res://scripts/FishDB.gd  # All fish data + regional tables
res://scripts/ShopDB.gd  # Rods / lines / baits / buckets data
res://scripts/GameTheme.gd # Cottagecore color palette + rarity tiers
res://scripts/season_theme.gd # Seasonal palette token tables (autumn + winter UI)
res://scripts/season_db.gd  # Event calendar: Nov 22-Dec 1 feast, Dec 19-Jan 6 fair, year rollover
res://scripts/season_calendar.gd # Calendar/hub screen, reachable from the menu and the Fair
res://scripts/harvest_cards.gd # 20-card Harvest album data + code-drawn card art
res://scripts/frost_cards.gd # 15-card Frost Fair album data + code-drawn card art
res://scripts/harvest_table.gd # Town stall (both seasons), FEAST board, pack reveals
res://scripts/frost_fair.gd # Frost Fair board: FAIR/ALBUM/TROPHY, Lantern Ice donations
res://scripts/region_art.gd # Per-place palettes, props, music/ambience keys
res://scripts/ui_lib.gd  # Tiny code-only UI toolkit
res://scripts/touch_controls.gd # On-screen touch controls for phones/tablets
res://scripts/fish_art.gd # Procedural pixel-ish fish drawing (shared)
res://tests/offseason_check.gd # Headless closed-season regression (run manually, excluded from exports)
```

## Updates (v1.12.0)

- **Fair quests name their own Fair** — the quest board used to tag every token quest with `(FEAST CLOSED)` by checking the Harvest season, so the Frost Fair's own quests wore that tag while the Fair was running and never wore it once it closed. Each token quest now reads its own event's season: Fair quests show `(FAIR CLOSED)` only when the Fair is closed.
- **Three new daily challenges** — the board now reaches Coconut Isle (`CATCH 4 FISH AT COCONUT ISLE`), Open Water (`CATCH 4 FISH IN OPEN WATER`) and, only while the Fair runs, the snow (`CATCH 4 FISH IN THE SNOW`). The snow challenge is offered only while snow can actually fall, so it can never become an impossible chore. The board grows from 14 to 17 definitions.
- **Winter sounds** — during the Fair the frozen pond, river and lake trade their frogs and loons for wind over the ice and the occasional crack. The Fair board chimes when you open it, and a pack reveal plays the Fair chime instead of borrowing the Harvest's leaf rustle.

## Updates (v1.11.1)

- **The admin code no longer changes the season** — typing `2222` used to force the Harvest Feast on, so the world went autumn the moment the code was accepted and the winter Fair could never be seen. It still hands over every unlock; only the calendar override moved out
- **`1219` / `1122` dev codes** — toggle the Frost Fair and the Harvest Feast off-season (the digits are the days they open). One at a time, session-only, never saved, and they work in Town as well as at the water
- **You can walk on the frozen lake** — while the Fair runs the pond, river and lake are a blue ice slab with a snow crust, cracks and trapped bubbles. Walk east past the end of the bank and the fisher steps out onto it; the feet, the rod tip, the shadow and the line all follow the ice surface
- **Ice fishing** — casting drops a chipped hole under the bobber (the aim shows where it will land), footsteps kick up snow instead of dust, and the lily pads, ducks, loons, rowboat and river whitewater stay away until the thaw
- **The boat is hauled out** — `B` on a frozen spot says so and points at the Deep Sea, which never freezes, so the open-water route and Coconut Isle stay reachable all winter
- **Frozen copy** — the arrival banner and the spot message read `FROZEN SOLID - WALK EAST ONTO THE ICE`, the HUD hint switches to the ice, and a mid-session melt (calendar or dev code) walks the fisher back to the bank

## Updates (v1.11.0)

- **The Frost Fair** - a second event, **Dec 19 to Jan 6**, freezes the creek: winter palettes for all eight regions, snow on the banks, snow/squall weather, snowflake particles and a slightly slower bite in snow. January belongs to the Fair that opened in December, including the album year on the trophy
- **A 15-card winter album** - five winter fish plus lanterns, cider, the mistletoe market, the rink, the frost arch, a frozen pond, the first snow, the long night, a snow hare and a brass bell. One free pack per Fair day or 20 tokens; spares refund tokens; a 5x3 grid so the Fair is not a copy of the Feast layout
- **The Lantern Ice** - donate fish to light four stages of lanterns. Each stage pays a bonus pack and tokens, and a finished ice still pays tokens so a late album is never stranded
- **The Frost Queen** - finish 15/15 and the winter flagship is awarded automatically: speed 250, value +40%, open-water rare bites +30%, and a warm cabin that quickens night bites. She ties the Harvest Queen rather than power-creeping her, and is never for sale
- **Five winter species** - Frost Minnow, Lantern Smelt, Glass Perch, Ember Burbot and the Legendary Frost Pike join the book: **73 species**, **219** mastery points, all listed year round with a return date when their event is closed
- **One stall, two events** - the town pitch re-dresses for winter (ice-blue awning, icicles, post lanterns, a lantern crate, a fir) and the mounted sign reads `FROST FAIR`. No new walk-up crowds the town row, and no ice-fishing spot is locked behind a purchase
- **Season Calendar** - a new screen (menu season row between events, or `CALENDAR` on the Fair board) lists both events with windows, live countdown, album progress, trophy state and an `OPEN` button
- **Menu copy follows the calendar** - the row reads `HARVEST FEAST`, `FROST FAIR` or `SEASON & ALBUM`; the Index tags closed seasonal fish with their next start, and the `FROST` filter appears only while the Fair runs
- **Save-safe** - a v1.10 save opens with an empty winter album, and `force_harvest` / `force_frost` remain session-only dev flags
- **Tests** - `tests/offseason_check.gd` grew from 12 to 30 checks: both windows, the Jan 1 rollover, edition year, closed pools, the 15-card album, closed-pack refusal, the one-shot trophy and the derived mastery maximum. v1.11.1 adds 10 more (40 total) for the admin code and the season dev codes, plus a windowed playtest harness in `tests/playtest_ice.gd`

## Updates (v1.10.1)

- **The feast closes on time** - the `2222` admin unlock used to save its "force the feast on" flag, so a cheated save kept the Harvest Feast running (autumn palette, open packs, a frozen 10-day countdown) long after Dec 1. The flag is now session-only and older saves are rewritten without it
- **68 species, all year** - the Fish Index and its completion bar now always count all **68** species, so the collection stops dropping to 63 the day the feast closes. Harvest fish stay listed and tagged `CLOSED UNTIL NOV 22, 2027`
- **No stranded quests** - a Harvest quest you finished but never turned in pays out automatically at the close instead of waiting until next November
- **Real dates** - closed-season copy reads `NOV 22, 2027` (not a bare `NOV 22` that looks like next week) and the Queen's plaque prints the year the album was finished instead of a hardcoded `AUTUMN 2025`
- **Archive polish** - after the close the board opens on your ALBUM (or TROPHY), reads `HARVEST FEAST ARCHIVE`, and the free-pack button says `FEAST CLOSED` rather than claiming you already used it. Daily x2 and hot-market picks only ever choose catchable fish, and the HUD shortcut note says `1-2 SPOTS` on a fresh save
- **Honest daily numbers** - the Quest Board and Almanac preview each daily at what it actually pays (streak + 2X event), and the all-three **150-coin** bonus now doubles with the 2X window instead of being added raw
- **Touch fixes** - the thumb-stick reaches open water, the open-water zones and Coconut Isle at the screen edge exactly like `A`/`D`; the portrait rotate warning now swallows taps instead of letting them press START or buy something behind it; a held stick is released when the device turns. Touch prompts say `TAP HOOK`, `TAP TALK` and `LINE / IDX / MENU` instead of `SPACE`, `E`, `P` and `ESC`
- **Smaller fixes** - a maxed axe shows a disabled `MAX` row in both shops instead of a live `OWNED` button that answered "not enough coins", Reset Progress cancels an in-flight cast/reel so the fresh save cannot resume the old hook, and the start-menu 2X strip is no longer drawn under the panel at 960x540 and below

## Updates (v1.10)

- **The Angler Almanac** - a new full-screen reference from the menu or pause screen: rank progress, all **68 species** with their medals, today's daily board, lifetime records and three daily field notes
- **Species mastery** - Bronze (5), Silver (15) and Gold (40) per species pay 25 / 100 / 300 coins once each. Gold species add +0.5% to every fish sale, capped at +15%
- **Angler Rank** - 204 mastery points climb **Novice, Apprentice, Angler, Veteran, Master and Legend**. Your rank, medal counts and sale bonus appear on the main menu, Stats, the Index and the Almanac
- **Daily Challenge Board** - three challenges a day at the Quest Board, with payouts scaled by your completion streak and a **150-coin** bonus for finishing all three. The Town HUD tracks `DAILIES n/3`
- **Set Lines** - Willow (300), Braided (800) and Trotline Rack (1,600) hold 1, 2 or 3 passive lines. Press `P` on a pond, river, lake or Deep Sea bank, then come back in **8 minutes**; a bell and a READY timer float over the line. A full bucket leaves the fish waiting, and lines never break your catch streak
- **Three new fish and eight new quests** - **Amber Dace** (river, day), **Moonlit Tench** (lake, night) and **Gale Smelt** (Deep Sea, storm), plus quests for line-setting, mastery medals, daily streaks and the new species
- **Quality of life** - selling a whole bucket counts every fish toward sell quests and dailies, the old weather quest is renamed **Rain Chaser**, and the Index and Stats now show medals and the Gold sale bonus

## Updates (v1.9.2)

- **The table keeps paying** - donations no longer stop at the 120-token daily soft cap, so maxing the table can't leave the album without a way to buy packs
- **The completion reward now actually triggers** - the stage-4 check compared the new stage against itself, so it never fired; reaching FULL FEAST now hands out its bonus pack plus **60 tokens**, and a table that was already full pays that bonus on the next donation
- **Clearer donate tab** - the listed token value matches what a donation pays (seasonal fish included), the board says a full table still pays, and the completion payout appears on the pack reveal

## Updates (v1.9.1)

- **The Harvest Queen, upgraded** - the event hull is now the best boat in the creek: **speed 260**, **fish value +45%**, and **open-water rare/epic/legendary fish bite 35% more often**. She wears a striped festival canopy, twin lanterns, a pumpkin prow and a trail of golden leaves
- **More open water** - the open sea is a three-zone voyage: **Open Water → Kelp Shelf → Midnight Trench**. Sail east at the edge to go deeper and west to return, with a distinct palette, landmarks and fishing pool in each zone
- **Seven new open-water fish** - Kelp Bass, Garibaldi, Sheephead and Sunset Wrasse in the kelp; Gulper Eel, Vampire Squid and the legendary Abyssal Angler in the trench
- **Admin unlock** - `2222` now completes the **entire Fish Index including seasonal fish**, completes the album, awards and equips The Harvest Queen, and opens the trophy tab
- **Town + HUD polish** - nearest-only interaction prompts, more Quest Giver spacing, clearer harvest-token HUD spacing, and a clean boat/bait readout while sailing

## Updates (v1.9)

- **The Harvest Feast** - a seasonal event from **Nov 22 00:00 to Dec 1 23:59 local time**. The season gate is one explicit range check (it straddles the month change), `2222` forces it on for testing, and the whole palette applies at boot and reverts when the window closes
- **Autumn everywhere** - a single `SeasonTheme` token table re-skins the start menu, pause, settings, stats, What's New, Fish Index, both shops, Fish Market, Boat Dealer, Quest Board, Lucky Lily and the new feast board. Chestnut panels, walnut borders, wheat top highlights, notched ribbon titles, umber buttons with amber focus rings, leaf corner sprigs, dotted wheat separators, parchment card faces and wax-stamp `NEW!` stamps. Rarity colours, fish art, water, sky, text sizes and hit targets are untouched
- **World dressing** - per-region autumn palette overrides crossfade in on load, with drifting leaves, pumpkins, corn bundles, straw bales, a lit Deep Sea quay lantern, heavier cabin smoke and dusk about two in-game hours earlier
- **The long table** - a sixth Town walk-up with four growth stages. Donate fish for tokens; completing the table hands out a bonus pack
- **20-card album** - Fish, Feast, Places and Critters. Packs open immediately (never stranded at close), 3 cards each, no dupes inside a pack, guaranteed new card until complete, hard pity at six packs, duplicates pay 5 tokens as `SPARES`, and The Grand Tom card is also granted on the legendary catch
- **The Harvest Queen** - awarded automatically at 20/20, the best hull in the creek (speed 260, value +45%, open-water rare bites +35%), award-only, saved as a normal owned boat, with a gilded autumn renderer and festival canopy
- **Five seasonal fish + three quests** - Pumpkinseed Sunny, Cranberry Darter, Maple Leaf Koi, Wattle Grouper and The Grand Tom (night, anywhere). A Full Plate, Potluck and The Grand Tom pay tokens. The Harvest Lantern is 40 tokens and draws rarer night fish
- **Deadline clarity** - album header, countdown pill, HUD chip warning in the final three days, `CARDS CLOSE TONIGHT` on Dec 1, then a permanent read-only album with dated `RETURNS NOV 22, <year>` slots and a dated `PACKS CLOSED UNTIL` line
- **Web rebuild** - the v1.9 Web export replaces `build/web/`

## Updates (v1.8.1)

- **50/50 minigame pick** - every hooked fish now rolls between the timing bar and the tug-of-war, regardless of species or rarity
- **Fairer timing green** - the target now picks one spot per fish instead of jumping every pass, covers 40% of the bar, and each rod tier makes it 4% wider (40 / 44 / 48 / 52 / 56%)
- **Moving tug green** - the tug band starts at 44% width and drifts slowly across the bar, so follow it with the tension marker. Better rods and lines widen it
- **Rod shop stats** - rod cards now show `GREEN %` instead of the old precision number

## Updates (v1.8)

- **The Lucky Lily** - a toy-coin riverboat in Town with three games: Skipper's Coin (48% pays 2X), Pearl Shells (30% pays 3X) and the 12-stop Lucky Catch reel (5% jackpot at 5X). Stakes of 10, 25, 50, 100, 250 or 500 coins, a persistent selected stake, short reveals that can be skipped with Reduce Motion, and a ledger for session and lifetime wagered/returned/net/biggest win
- **Toy coins only** - no real money, no chip purchases and no top-ups. Casino payouts bypass the 2X coin event and never count as fish sales, so the only way in is coins earned by fishing
- **Two new quests** - win any wager for **Lucky Lily** and win 300 coins for **High Roller**
- **Town layout** - five walk-ups now share the waterfront and scale down slightly on narrow windows so the riverboat, market, store, boat dealer and quest board all fit

## Updates (v1.7)

- **Every place looks like itself** - each region has its own sky, water, banks, treeline and set pieces, and the palette crossfades over ~0.8s when you change spots. The Pond has lilies, reeds, willows, ducks and dragonflies; the River has current streaks, a gravel bar, birches, a plank bridge and white water; the Lake has a dock, rowboat, island cabin with chimney smoke, mist and loons; the Deep Sea has swells, a stone quay, lighthouse, gulls and a sailboat. Spot changes show an arrival banner with the place's name and tagline
- **Settings** - music/SFX sliders, fullscreen (`F11`), reduce motion, touch UI Auto/On/Off, quality and a confirmed reset progress, from the menu or pause menu. Saved with your game; old saves gain the defaults
- **Save safety** - atomic temp-file writes with a checksum, a `.bak` fallback when the main save is corrupt, debounced autosave (once a second max) and an on-screen `SAVED` toast. Travel, quit and focus-loss flush immediately, so a browser tab close no longer loses a catch
- **Rod timing** - higher rods reel faster but the green target is smaller and jumps to a new spot every pass, so holding a click on one spot no longer works. The shop now shows `PRECISION: 0-4` per rod (superseded in v1.8.1: the green is picked once per fish and gets wider with each rod tier)
- **Touch overhaul** - analog thumb-stick, safe-area insets, large touch targets, context-only buttons, a portrait rotate overlay, touch HUD hints and an aim reticle. The small buttons no longer cover the water while you fish
- **Fish Index 2.0** - pick any species (hover, click, tap or arrow keys) for a detail pane with art, rarity, description, where/when it bites, personal best, catch count and per-region completion
- **Fish art polish** - tapered, shaded bodies with a lighter belly and dorsal sheen, flared forked tails, fin rays, gills, lateral lines, glinting eyes and cleaner pattern work. Bills, whiskers and streamers fit inside the card, and tails are no longer hidden behind the body
- **Distinct legendary/epic fish** - the Thunderhead Grouper is a purple storm fish with cloud banks and one huge bolt; the Isle Electric Ray is sand-coloured with cyan electricity, swept wings and a whip tail
- **Volt Serpent redesign** - the legendary sea serpent gets its own renderer: a long sinuous body, a jawed head with a slit eye, fangs and a forked tongue, a spined dorsal crest, an electric forked tail and lightning that crosses its body
- **Juice and audio** - splash rings at the bobber, coins that fly to the HUD on a sale, a catch card that scales in, scene fades on travel, region ambience (fireflies, gulls, spray, loons) and procedural music that crossfades per place and time of day
- **Distribution** - Windows and Android presets, and the web build is an installable PWA with icons, an offline page and a landscape orientation

## Updates (v1.6)

- **2x coin event (12 hours)** - every coin you earn is doubled: fish sold at the Tackle Shop and Fish Market, plus quest rewards. The window starts on your first launch of this update and is saved, so it keeps counting down between sessions. The HUD, start screen, Town, market, quest board and catch popup all show the doubled values and the time left
- **Smoother walking** - the fisher and the Town walker now ease into a walk and ease back to a stop, alternate their feet with a proper foot lift, swing their arms, bob on each step and kick up small dust puffs. Both characters finally have a soft ground shadow
- **Facing fixed** - the Town walker turns to face the direction of travel, and the fisher's head/eye follows the walk instead of always staring right
- **What's New screen** - a proper patch-notes panel with the current update, reachable from the main menu, the pause menu, or `U` in Town. The menu shows a `WHAT'S NEW!` badge until the notes have been read once (saved with your progress)
- **Walking bug fixes** - the Town walker can no longer wander off-screen, drift behind buildings, or get teleported back to the middle of town when the browser window resizes. Casting now plants the feet instead of freezing mid-stride
- **Other fixes** - opening the Fish Index no longer risks starting a cast with the same click; selling an empty bucket explains itself instead of paying 0 coins; the General Store's region-pass and stat rows are correctly indented; the Fisher Market and quest board show the event-boosted payouts

## Updates (v1.5)

- **6 new fish (48 species total)** - Sunrise Bream and Dawn Gar bite only by day, Moonfin Eel and Ghost Carp only at night, and Mist Herring / Thunderhead Grouper only in rain or storms. Fish pools now filter by hour as well as weather
- **Lantern gear** - No Lantern, Oil Lamp and Storm Lantern; better lanterns speed up night bites and make rare night fish more likely. Equipped lanterns cast a warm light around the fisher after dark
- **New gear tiers** - Carbon Rod (3.2x reel, 56% green), Fluorocarbon Line (94% keep) and Deck Cooler (72 fish)
- **Moon Bait and Storm Bait** - Moon Bait boosts night rarity odds; Storm Bait boosts fish in rain and thunderstorms
- **Perfect catches** - hit the gold centre of the timing bar for a 15% value bonus (the tug-of-war can earn one too)
- **Catch streaks** - land fish back to back for up to +20% sale value; an escape or monster shock resets the streak
- **Daily catch & hot demand** - one species pays double each real day, and two species are in demand for +30%. Both rotate by date and are shown in the HUD and Fish Market
- **Weather forecast** - the HUD shows the next front and how long until it arrives
- **Stats screen** - lifetime catches, coins earned, fish sold, perfect catches, streaks, biggest fish, species completion and today's daily/hot fish
- **Fish Index filters** - cycle region filters and hide already-caught species
- **Pause menu** - ESC now pauses instead of dropping an active cast; resume, toggle sound or return to the menu
- **Persistent sound setting** - mute is saved with the rest of the progress
- **4 new quests (25 total)** - night catches, bad-weather catches, perfect catches and a 6-catch streak
- **Fixes** - town shops keep their scroll position after buying or claiming, the General Store can switch owned bait for free, bucket capacity reads shop data, and catch/market values include all bonuses

## Updates (v1.4)

- **Volt Serpent & weather (42 species at the time)** - a roaming Legendary Volt Serpent can bite in any water; 95% of the time it goes in the bucket to keep and sell, but 5% of the time it shocks you for 20 coins and escapes. Rain and thunderstorms now roll in on a timer with slanted rain, splashes, lightning and thunder, faster bites, and weather-only fish (Rain Dace in the rain; Rainbow Trout, Thunder Pike and Storm Herring in the wet weather). The HUD shows the current weather
- **20 new fish (42 species at the time)** - Bluegill, Golden Koi, Dusky Carp, Puddle Puffer, Rainbow Darter, Emerald Eel, Northern Pike, Crimson Gar, Kelp Grouper, Tiger Muskie, Lake Sturgeon, Opaline Cichlid, Hammerhead Shark, Manta Ray, Deep Sea Angler, Viperfish, Goblin Shark, Giant Oarfish, Wahoo and Sailfish, plus the weather/roaming additions above, across all five waters. New body shapes (puffer, shark, ray, deep-sea, ribbon, serpent), new patterns (checker, speckle, scales, glow veins, lightning) and species features (whiskers, bills, sails, spikes, fangs, lanterns, wings, crests, streamers, hammerhead bar) make every fish read as itself - including whiskers on the catfish and arowana, a bill on the marlin and swordfish, and a lantern on the lanternfish
- **Bait is now a real consumable** - buy bait packs (Worm / Minnow / Glow) at the Tackle Shop or the General Store; each pack holds several casts and every cast uses one. Rare fish barely bite without it (their odds are cut hard when fishing bare) and matching bait boosts them instead, so rare fish means a trip to the shop. The HUD shows the equipped bait and casts left
- **15 new quests (21 total)** - bait shopping, baited casts, night catches, a 15 kg trophy, Rare/Epic/Legendary hunts, per-region catch quests (River, Lake, Deep Sea, Open Water), 10/25-species discovery, and sales milestones; claim them all at the Quest Board in Town. Fixed: quest progress for string targets (rarity/region) used to compare against the wrong number, so some quests completed instantly
- **Rare fish fight harder** - Rare / Epic / Legendary catches shrink the green timing zone and the safe tension band a little, and reel tension builds faster
- **Gear swaps are free** - owned rods, lines and buckets can be re-equipped from the shop without re-buying them; owned bait can also be switched for free, and only runs out charge by charge
- **Fishing feel fixes** - green-zone clicks now count if the marker was in the green a frame earlier (input latency no longer eats a good press), and clicking in the green during the big-fish tug acts as a short pump so taps land fish like holding does
- **Shop scroll fixed** - buying near the bottom of the Tackle Shop no longer snaps the list back to the top

## Bug fixes (v1.3)

- **Mobile support**: on phones/tablets the game shows on-screen touch controls - a movement pad, a big CAST/HOOK/REEL/HOLD button, and small buttons for rod, boat, fishing spots `1`–`4`, the Fish Index and the menu. Tap the water to aim and cast; multi-touch works (walk with the left thumb, fish with the right). The buttons feed the normal input actions so the rest of the game is unchanged
- **Fish Index in-game**: press `I` (or the INDEX button) while fishing to open the collection log; BACK returns to the water instead of the start menu
- **Hold minigame fixed**: the big-fish tug-of-war used to fail within half a second whether you held the button or not (tension moved ~1.0/s against a ±0.15 band with an instant fail at the ends). Tension now drifts slowly, the green band is wider (and better lines widen it - the line upgrade finally matters in the fight), the landing progress survives short missteps, and the fish only escapes after the line has been fully slack or fully strained for a moment straight
- **Boats float on the water**: the hull now rides the surface with water lapping at the waterline instead of drifting through the middle of the water (sailing is `A`/`D` along the surface)
- **Fish economy balanced**: catches used to pay twice (once at catch time, again at sale) and heavy fish paid absurd amounts (a marlin was worth ~30,000 coins). A fish now pays its listed value once - scaled 85–130% by where its weight falls inside the species' range - and species values were re-tiered; the Fish Market premium (+15%) and boat bonuses still apply when selling

## Bug fixes (v1.2)

- **All runtime errors fixed** (a full playthrough now runs clean):
  - Tackle Shop rebuilt its rows with double-parented widgets (a flood of `already has a parent` errors on every shop open/refresh)
  - Tunnel travel freed the scene inside `_process`/physics callbacks (`previously freed` errors and `Removing a CollisionObject node during a physics callback`); the scene swap is now deferred to idle time
- **Town round-trip fixed**: returning from the Town now resumes fishing directly instead of showing the start screen again
- **Boats are usable**: press `B` on the shore to board your equipped boat and sail with `WASD`; better boats move faster (their ShopDB `speed` stat) and raise Fish Market payouts; press `B` near the shore to land
- **Open Water section**: sail past the east edge of any fishing spot to load a new body of open sea with its own fish for the index (Mackerel, Flying Fish, Ocean Sunfish, Mahi Mahi, Bluefin Tuna, Swordfish, and a Legendary Coelacanth - 17 species total); sail west to return
- **Boats redrawn**: real hulls with rising bow/stern, plank lines, seats and a water shadow - log raft, wood rowboat, cream skiff, red trawler with wheelhouse - and the fisher stands *inside* behind the gunwale
- **Rods look different**: Twig Rod is a crooked dark stick, Willow Rod a smooth tan blank, Bamboo Rod golden with segment bands, Reed Rod a slim pale composite - each with its own reel color (held or stowed on your back)
- **Fishing rod toggle**: press `R` to take the rod out or put it away (it rides on your back while stowed)
- **Ambient fish**: smaller and deeper, and shadowed at night (no more giant striped blobs at the surface)
- **Menu**: `SPACE`/`Enter` starts the game even without hovering a button
- **Deep Sea gate**: pressing `4` without a seaworthy boat now explains that the Boat Dealer sells one
- **Exit leak fixed**: the audio SFX are baked into cached `AudioStreamWAV` clips instead of an `AudioStreamGenerator`, so no `ObjectDB` instance leaks at exit
- **HUD overlap fixed**: the coins panel no longer hides behind the bucket panel (moved to top-right), and the equipped boat is shown
- **Screen fills the window**: the game opens maximized with `stretch/aspect="expand"`, so there are no more black borders - on wider screens you simply see more of the water

## Bug fixes (v1.1)

- **Click-to-start fixed**: Menu now responds to `SPACE`, `Enter`, and mouse click (not just button signals)
- **Audio crash fixed**: `AudioStreamPlayer.get_stream_playback()` now called after `play()` initializes playback
- **Unused parameter warnings**: `update_bait(_dt)`, `_update_world(_dt)` prefixes added
- **Variable shadowing fixed**: `size` → `view_size`, `name` → `fish_name_val`, `seed` → `fish_seed`
- **Removed unused variable**: `y` in `_refresh_shop()`
- **ItemList color fix**: `set_item_custom_color` → `set_item_custom_fg_color` (correct Godot 4 API)

## Features implemented

- **Fish index** — scrollable grid; silhouettes (`???`) until caught; shows name, rarity, size range, personal-best weight, and collection % per region.
- **Rarity tiers** — Common/Uncommon/Rare/Epic/Legendary with distinct colors, catch rates, and weights. Rarier fish appear in deeper regions / at night.
- **4 fishing spots** — Pond, River, Lake, Deep Sea, unlocked by coins.
- **Boats** — buy at the Boat Dealer in Town; board with `B` and sail the water (raft, rowboat, skiff, trawler; faster speed + better payouts).
- **Rod toggle** — `R` equips / stows the fishing rod.
- **Shop/upgrades** — rods, lines, bait, bigger buckets.
- **Save/load** — `user://save.json`.
- **Progression goals** — region completion %, quests (First Catch, Rare Find, Collector).
- **Polish** — idle bobber bob, water ripple particles, day/night cycle, bite `!` indicator, screen-shake/flash on rare catches, procedural WebAudio beep SFX, cottagecore color palette, all art drawn procedurally (no external assets).

## Desktop, mobile and web builds

`export_presets.cfg` contains three presets:

- **Web** - outputs to `build/web/` (PWA enabled: manifest, icons, service worker and offline page).
- **Windows Desktop** - `build/windows/CottageCreekFishing.exe` (requires the Windows export templates).
- **Android** - `build/android/CottageCreekFishing.apk` (requires the Android SDK, the Android export templates, and a release keystore in the Godot editor's Android settings).

```bash
godot --headless --path . --export-release Web build/web/index.html
godot --headless --path . --export-release "Windows Desktop" build/windows/CottageCreekFishing.exe
godot --headless --path . --export-release Android build/android/CottageCreekFishing.apk
```

## Web deploy (GitHub Pages + Surge + Netlify)

The browser build lives in **`build/web/`** and is committed to the repo. That
folder is the only artifact every host serves — there is no other hosting
config, Worker, or backend.

Rebuild it after changing scripts, scenes, or assets:

```bash
./scripts/export-web.sh
# or, on any machine with Godot 4.7.x + Web export templates:
godot --headless --path . --export-release Web build/web/index.html
```

The script also copies the favicon (`fishing.svg`) and keeps Netlify's
`_headers` file in place. Commit `build/web/` with your change.

### GitHub Pages

The repo root `index.html` redirects to `build/web/`, and `.nojekyll` keeps
GitHub from filtering the export. Pages serves whatever is committed, so:

```bash
git add -A && git commit -m "Rebuild web export" && git push
```

Live at <https://timmywwe13-hub.github.io/simple/build/web/>.

### Surge

The same committed build is mirrored on four current Surge subdomains (the
`-v110` tag names the v1.11 line; patches ride the same four domains):

- <https://cottage-creek-fishing-v110.surge.sh/>
- <https://cottage-creek-v110.surge.sh/>
- <https://cottagecreek-v110.surge.sh/>
- <https://creekfishing-v110.surge.sh/>

The older non-versioned subdomains (`cottage-creek-fishing.surge.sh` and the
three mirrors) belong to a different Surge account and still serve a previous
build; they cannot be updated from this account.

Authenticate once with `npx surge login`, then publish after a rebuild:

```bash
npx surge build/web https://cottage-creek-fishing-v110.surge.sh
npx surge build/web https://cottage-creek-v110.surge.sh
npx surge build/web https://cottagecreek-v110.surge.sh
npx surge build/web https://creekfishing-v110.surge.sh
```

For CI, set `SURGE_TOKEN` instead of logging in interactively. Surge writes a
`build/web/CNAME` file on deploy; it is ignored so the four domains stay
independent. The exporter also patches the generated service worker so a new
build activates immediately and evicts the old cache. If a browser is still
stuck on an older copy, open `/reset.html` on any mirror or close every game
tab and reload.

### Netlify

`netlify.toml` publishes `build/web` and sets no-cache headers for the wasm,
pck, js, and index.html so players get a fresh build after a deploy.

- **Fastest:** drag the `build/web` folder onto <https://app.netlify.com/drop>.
- **CLI:** `npx netlify-cli deploy --dir=build/web --prod`.
- **Git:** connect the repo in Netlify; it publishes `build/web` on every push.

Saves work in the browser via `user://` (persisted in IndexedDB), so no
database, account system, or server is needed.
