# Cottage Creek Fishing — v1.11 plan

**Working title: THE FROST FAIR** (winter event, Dec 19 – Jan 6)
Shipped first: **v1.10.1 "The Feast Is Closed"** (bugfix patch, already in this tree — see QA.md).
Written 2026-12-12, the day the Harvest Feast is closed and the next season is winter.

---

## 0. Where we are

| Item | State after v1.10.1 |
|---|---|
| Harvest Feast (Nov 22 – Dec 1) | Closed. Album/trophy read-only, dated `RETURNS NOV 22, 2027` copy everywhere, archive-first board. |
| 68 species | All listed year round; only the 5 Harvest fish are season-gated in the bite pool. |
| Content | 39 quest definitions, 14 daily definitions, 20-card album, Lucky Lily, set lines, Almanac + mastery. |
| Events | Harvest is the **only** seasonal event. 2X coins rolls every 12 h but has no visible calendar. |
| Save | v-build key set stable (`_save_data` 27 keys); `force_harvest` no longer persisted; old saves self-heal. |

The Harvest Feast proved the seasonal pipeline (window gate → palette → content → deadline → archive). The
lesson from December: **a one-event year leaves the game with a closed tab and no reason to come back.** v1.11
should give the calendar two anchors and a visible reason to log in between them.

---

## 1. Priority order (do top-down, ship what fits)

### P0 — Release blockers (must ship in v1.11)

1. **Publish the build.** Done. v1.10.1 was published, then v1.11.0 replaced it on 2026-12-12: all four Surge
   mirrors verified at PCK 2,160,956 bytes / `2C059933…803D38B` / cache tag `ccf-62f2505a277d`, `/reset.html` 200.
   The GitHub Pages mirror still needs the corresponding commit.
2. **QA harness stays out of release exports.** Done in v1.10.1: `export_presets.cfg` now sets
   `exclude_filter="tests/*"` on the Web, Windows and Android presets, so `tests/offseason_check.gd` can never ship
   in `index.pck`.
3. **Winter is the real "not Thanksgiving anymore" content.** Today the world is in the Juniper palette with
   nothing marking December. At minimum: a December set-piece in Town (see P1 #1).

### P1 — The winter event: The Frost Fair

4. **`SeasonTheme.WINTER_TABLE`** — one more token table (the code comment already anticipates this). Suggested
   tokens: near-black spruce panels (`#1b2a2e`), frost `PANEL_LIGHT` (`#3c5560`), silver-blue `GOLD`
   (`#bfe0ea`), ice `WHEAT` (`#eaf4f8`), berry `CRANBERRY` (`#b23a48`), snow `GRASS` (`#e6eef2`), slate
   `MOUNTAIN_*`, low grey-blue sky. Keep rarity colours, fish art and hit targets untouched — the same rule the
   autumn pass used.
5. **`GameState` calendar holds both seasons.** Refactor the Harvest gate into a small
   `Season`/`EventDB` struct: `id`, `open_from`/`open_to` (month/day, crossing months allowed), `palette`,
   `bonus`, `boom_species`, `tab`. Harvest becomes one row; Frost Fair another. This kills the copy-paste
   `_calendar_harvest_open()` pattern before a third event exists.
6. **Frost Fair window + content** (Dec 19 00:00 – Jan 6 23:59 local, i.e. two weeks):
   - **Mistletoe Market** walk-up in Town: donate **warm goods** (cocoa, mittens knitted from Critter cards,
     firewood) for Frost tokens. Reuse the long-table machinery (stage goal, token HUD row, donate tab).
   - **12-card winter album** (Pine, Feast, Places, Critters): Hickory Smoke Trout, Frostbitten Pike,
     Lantern Perch, The Yule Sturgeon (legendary, night + snow). Pack model identical to Harvest (3 cards, no
     dupes in a pack, guaranteed new until complete, hard pity, spares pay tokens) so no new meta-system.
   - **Ice-fishing spot**: a 7th spot on the frozen pond edge, unlocked by the event, using a tip-up minigame
     variant of the existing timing bar.
   - **Completion reward**: **The Frost Queen** hull (juniper-and-silver livery, speed 270, value +50%, snow-night
     rare bites +35%) — strictly the Harvest Queen's peer so neither invalidates the other.
   - **4–6 new quests** tagged `season: "winter"`, token-paying; the v1.10.1 payout/visibility rules
     (`visible_quests`, `_pay_closed_season_quests`) already cover any tagged season.
7. **Archive rules reuse v1.10.1 exactly**: closed = album-first board, `FROST FAIR ARCHIVE` ribbon, dated
   `RETURNS DEC 19, <year>` copy, `[WINTER - NEXT DEC]` tags in the Index, auto-payout of finished quests,
   daily x2/hot pools exclude winter fish outside the window.
8. **Snow weather** (new `weather` value `"snow"`): light snow particles in every world region during the
   window, snow on roofs/awnings in Town, snow-fish pool (species with `weather: "snow"`), and the existing
   rain/storm forecast row extended. Snow should be a **probability** in December, not always-on, so the town
   can still show a clear frosty day.

### P2 — Calendar and retention (why players come back in January)

9. **Event calendar screen** (new menu row "SEASONS" or a tab in Almanac): a 12-month strip with the Harvest
   (Nov 22 – Dec 1) and Frost Fair (Dec 19 – Jan 6) windows, the next one highlighted with a days-left counter,
   the 2X coin windows, and `CLOSED` archives. This is the single screen that makes "not Thanksgiving anymore"
   legible in-game.
10. **Winter dailies**: `AlmanacDB.DAILY_DEFS` currently has region rows for pond/river/lake/ocean only — add
   **island** and **open-water zone** rows (identified gap, not a bug), plus a "catch in the snow" row during
   the window.
11. **Long-tail goal between events**: a **Lodge board** (weekly bounty: 3 fish from a rotating species list, pays
   coins + a mastery nudge). Cheap to build on the quest system; fills the 10-month gap March–November.

### P3 — Feel, polish, and the debt list

12. **Menu/board naming**: `FEAST & ALBUM` and `HARVEST FEAST` labels are now archives half the year. Rename the
   menu row to follow the open/next season ("FROST FAIR" in Dec, "SEASONS" otherwise) and let the board title
   carry the archive ribbon.
13. **Harvest Lantern between events**: currently the 40-token winter-ish lantern is only purchasable during
    the feast. Make it (and any token gear) purchasable during the *any* open season, or convert to coins for
    non-token players.
14. **Save hygiene**: move `harvest` into an `events` dictionary keyed by event id with a per-event `save_version`;
    write a migration for v1.10.1 saves and a test fixture for it (round-trip + "no medal coins duplicated").
15. **Accessibility / touch**: confirm new panels at 844x390 (the QA matrix's touch size) and that the frozen
    pond tap target is ≥ 44 px; keep the hidden-but-scrollable scrollbars documented in QA notes.
16. **Sound**: snow ambience loop + a Frost Fair chime; `GameState.play_sound` keys are already data-driven.

### P4 — Content that can wait

14. Rare "New Year's Eve" one-night spawn (Dec 31 20:00 – Jan 1 02:00 local) — a firework-lit kraken-ish fish.
15. Critter knitting minigame tie-in for the Mistletoe Market (card → mitten resource).
16. Photo mode / plaque sharing (the trophy plaque art is already reusable).

---

## 2. Technical plan

### 2.1 Event model (do this first, it unblocks everything)

```gdscript
# scripts/season_db.gd  (new)
class_name SeasonDB
const EVENTS := [
    {
        "id": "harvest", "title": "THE HARVEST FEAST", "palette": "harvest",
        "opens": {"month": 11, "day": 22}, "closes": {"month": 12, "day": 1},
        "returns": "NOV 22", "fish_tag": "harvest",
    },
    {
        "id": "winter", "title": "THE FROST FAIR", "palette": "winter",
        "opens": {"month": 12, "day": 19}, "closes": {"month": 1, "day": 6},
        "returns": "DEC 19", "fish_tag": "winter",
    },
]
```

- `SeasonDB.open_now()` / `next_open()` / `deadline_text()` replace `harvest_*` date helpers. Keep thin
  `GameState.harvest_*` wrappers for one release so no call site breaks, then delete them.
- Window maths must handle year rollover (Dec 19 → Jan 6) — the exact class of bug the Harvest gate avoided by
  staying inside one year. Unit-test both sides of midnight, both sides of New Year, and DST switches.
- `_season_id()` becomes `SeasonDB.open_id()`; `FishDB.all_ids()` keeps ignoring it (v1.10.1 rule).

### 2.2 Save migration

- `events: { "harvest": {...}, "winter": {...} }`, each with `save_version`.
- Migration table: `v1.10.1 → v1.11` moves `harvest` verbatim, creates default `winter`.
- **Never** persist dev overrides (`force_harvest`, `force_winter`) — add a single
  `dev_override_event: String` that is session-only, replacing the boolean.
- Test fixtures: a real v1.10.0 save (with `force_harvest: true`), a v1.10.1 save, an empty save.

### 2.3 Art & audio budget

| Asset | Approach |
|---|---|
| Frost palette | `SeasonTheme` table (reuses every existing token) |
| Snow | particle canvas layer, two depths, wind offset; stock in `world` and `town` |
| Frost booms | `FishDB` entries with `weather: "snow"` + `season: "winter"` (pattern already exists for 5 Harvest fish) |
| Mistletoe Market | reuse long-table geometry + one new gift-stall sprite sheet |
| Frost Queen | `boat` renderer variant of the Harvest Queen (flags/sail colours + frost livery) |
| 12 cards | 6 procedural (reuse Harvest card frames) + 6 hand-drawn faces |
| Album/trophy plaque | reuse `HarvestCards.draw_trophy`, parameterise title/year (`"THE FROST QUEEN"`, `"WINTER <year>"`) |

### 2.4 Test plan (extend `tests/offseason_check.gd`)

- `tests/calendar_check.gd`: open/close boundaries for both events (±1 s), year rollover, DST.
- `tests/save_migration_check.gd`: v1.10.0 → v1.11 round-trip, no duplicate payouts, no dev override persisted.
- `tests/fishdb_check.gd`: 68 + winter species count, seasonal tagging, bite pool excludes closed-season fish,
  daily x2/hot picks never point at an unreachable species.
- Keep every check `AUTO_SAVE = false` so a harness run can never corrupt a player save.
- Browser: replay the closed-feast screens, then temporarily set the machine clock (or a `--event winter`
  debug flag) for the open-Frost screenshots; PCK hash + cache tag recorded in QA.md each build.

---

## 3. Decisions (no reply received, so defaults were taken and are now shipped)

1. **Frost Fair dates** — **Dec 19 – Jan 6** (holiday break), not Dec 1 – Jan 6. It leaves a two-week "between
   events" window after the Feast, which the new calendar makes legible instead of empty, and it keeps the Feast's
   post-close archive week from overlapping a second token economy.
2. **Boat balance** — **peer, not power creep.** The Frost Queen is speed 250 / value +40% / open-water rare +30%
   (the Harvest Queen is 260 / +45% / +35%), with a warm-cabin night-bite perk instead of a straight upgrade. Both
   remain award-only and neither invalidates the other.
3. **Ice fishing** — **no new 7th spot.** The Fair freezes the existing regions and puts the five winter fish in the
   existing pond/river/lake/ocean tables. Reason: a seventh walk-up would crowd the town row on 844x390, and a
   purchase-gated spot would make the event unplayable on day one. The plan's tip-up minigame is deferred, not
   rejected: it needs its own read on the touch cast loop.
4. **Deploy** — **published on explicit go-ahead (2026-12-12).** v1.11.0 is live on the four versioned Surge
   mirrors and byte-verified there; the GitHub Pages mirror stays on v1.10.1 until the build commit is pushed.

## 4. Definition of done for v1.11

- [x] Both events open and close on time without a restart (calendar checks cover Dec 18/19, Jan 1/7 and edition year).
- [x] Palette reverts and archives in the same frame the window closes; every closed string is dated.
- [x] 73 species always in the Index; only the bite pool is gated (63 base pool while closed).
- [x] Finished seasonal quests always pay out, at the close or at next load (v1.10.1 rule reused).
- [x] v1.10.1 save loads with zero duplication and no dev override.
- [x] Harness re-run; layout fit checked at 960x540, 640x360 and 400x300. A 1280x800 browser pass is still owed.
- [x] `tests/` excluded from the export; `/reset.html` clears the new cache tag (tag re-stamped by the patch script).
- [x] Deployed to the four Surge mirrors and re-verified there (PCK hash, cache tag, `/reset.html`).

## 5. What actually shipped in v1.11.0 (2026-12-12)

**Built**

- `scripts/season_db.gd` — both events as data; year-rollover windows; `edition_year()` walks back so January
  belongs to the December edition; dated start/deadline copy.
- `scripts/season_theme.gd` `WINTER_TABLE` + `scripts/region_art.gd` `stylize_winter()` for all eight regions.
- `scripts/FishDB.gd` five winter species (73 total); `scripts/almanac_db.gd` mastery max derived from the book
  (219), not hardcoded.
- `scripts/frost_cards.gd` — 15 cards (5 fish + 10 fair/place/critter), own code-drawn faces, frost trophy plaque.
- `GameState` — Frost economy mirrors the Feast: tokens, staged Lantern Ice donations, free daily pack, 20-token
  packs, spare refunds, one-shot Frost Queen award, save merge over `FROST_DEFAULTS`, frost quests
  (`fair_catch`, `fair_donate`, `frost_pike_hunt`) with `season_catch`/`season_donate` kinds.
- `scripts/frost_fair.gd` — FAIR / ALBUM / TROPHY board with pack flip reveal and award overlay.
- `scripts/harvest_table.gd` — one stall for both events, winter awning/icicles/lanterns/fir, season-aware sign.
- `scripts/season_calendar.gd` — both events, status, album/tokens/trophy, OPEN button; menu + Fair board.
- `main.gd` — snow weather/particles, frost palette boot, season-neutral Index tags and filter, menu row naming,
  calendar wiring.
- `tests/offseason_check.gd` — 30 checks (from 12), all passing, exit 0.

**Deliberately deferred to v1.12**

- Ice-fishing (tip-up) minigame and a seventh spot.
- Mistletoe Market as its own walk-up with warm-goods resources (the Fair reuses the stall instead).
- Per-event save dictionary / migration table (`frost` is a sibling key merged over defaults this release).
- Winter daily rows (`island`, open-water, "catch in the snow"), the Lodge board, snow ambience and Fair chime.
- Event-aware quest board copy beyond the existing `(FEAST CLOSED)` rule; the Fair's three quests are plain.
- A browser pass on the open-Fair screens at 1280x800 and 844x390, and a real clock-crossing run at New Year.
