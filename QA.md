# Cottage Creek Fishing v1.12.0 - QA Matrix

Build: Godot 4.7.2. Version `1.12.0` / `WINTER'S WORK` (on top of `1.11.1` / `WALK ON THE ICE`).

## v1.12.0 - WINTER'S WORK (release record)

Shipped 2026-12-17 on top of v1.11.1. Scope is the P0/P1 slice of the v1.12 plan
(`PLAN-v1.12.md`); the Lodge Board (P2) is deferred to a follow-up.

**What changed**

- Quest board: token quests now name their OWN event when it is closed. The old
  code keyed every token quest off `harvest_season_open()`, so the Frost Fair's
  quests read `(FEAST CLOSED)` while the Fair ran. Fixed via the new
  `GameState.quest_reward_label()` / `season_closed_suffix()`.
- Dailies: three new rows - `region_island`, `region_open`, and a season-gated
  `snow_4` (`requires_season: frost`). `AlmanacDB.pick_daily_ids()` now takes
  `open_seasons` and skips closed-season rows, so the snow challenge is never
  offered when snow cannot fall. The board grows 14 -> 17.
- Audio: `amb_wind` / `amb_crack` / `fair_chime` one-shots; the frozen regions
  (pond/river/lake) draw a winter ambience pool during the Fair; the Fair board
  chimes on open and its pack reveal plays `fair_chime` (was the Feast's `leaf`).

**Verification (this release)**

- `tests/offseason_check.gd`: **59 checks, all PASS, exit 0** (was 40 in v1.11.1;
  +19 for the quest copy, daily gating, snow reachability, the Jan 6/7 close
  boundary and the winter sfx bake). `AUTO_SAVE = false`, muted.
- Headless full boot (`--quit-after 90`): exit 0, zero errors/warnings.
- All edited scripts parse clean (QuestGiver, FrostFair, GameState, AlmanacDB and
  Changelog registered as global classes during the export).
- Web export rebuilt from the v1.12.0 source; `tests/` stays excluded
  (preset `exclude_filter="tests/*"`).

**Export fingerprint (v1.12.0)**

- `index.pck`: 2,170,908 bytes
- SHA-256: `35FF301121B48C680E233154AF4FA192DBF6EF73F741A5A15488D9FABA85F042`
- PWA cache tag: `ccf-723c4f39363d`
- Rebuilt with Godot 4.7.2 (`--export-release Web`) + `patch_web_build.py` +
  favicon + `_headers`.

**Live endpoints (v1.12.0, deployed 2026-12-17)**

All four `-v110` Surge mirrors and the GitHub Pages mirror return the same
`index.pck` (2,170,908 bytes, SHA-256 `35FF3011…F042`), the `ccf-723c4f39363d`
cache tag, and a working `/reset.html` (HTTP 200). Each was byte-verified after
upload by downloading the served PCK and re-hashing it:

- https://cottage-creek-fishing-v110.surge.sh
- https://cottage-creek-v110.surge.sh
- https://cottagecreek-v110.surge.sh
- https://creekfishing-v110.surge.sh
- https://timmywwe13-hub.github.io/simple/build/web/ (GitHub Pages, rebuilt from the push)

**Still owed**

- The full browser QA matrix (plan P1 #6) on the open-Fair screens at 1280x800
  and 844x390 is a post-deploy pass; the v1.11.1 matrix below is the last full one.

## v1.11.1 matrix (previous release, kept for history)

Checked on 2026-12-12 (between events) with **two full windowed playtests** and one **live browser pass** on the
published Surge mirror: `godot --path . --script
tests/playtest_ice.gd` boots the real `main.tscn`, drives it with simulated keyboard input exactly like a
player (start, type the codes, hold `D`, cast, switch spots), and writes screenshots. Both runs ended
`FAILURES=0` with zero script errors or warnings. Rows marked *harness* are the headless
`tests/offseason_check.gd` checks (now **40**), rows marked *playtest* come from those two runs.

| # | Area | Case and expected result | Result | Evidence |
|---|---|---|---|---|
| 1 | Admin code | Typing `2222` unlocks everything but **does not change the season**: `active_season()` stays on the real calendar, `force_harvest` / `force_frost` stay false and the UI palette stays `default` - no more autumn world from the cheat. | PASS | harness: `2222 forces no season`, `leaves the world on the real calendar`, `does not repaint the UI autumn`; playtest shots `01_before_cheat` / `02_after_2222` |
| 2 | Admin content | The cheat still hands over the content: 999,999 coins, every region, the 20-card Feast album, The Harvest Queen, and 999 Fair tokens with the Fair album left empty so packs can be played for real. | PASS | harness: `still hands over the feast album and boat`, `tops up the Fair purse but not its album`; playtest `2222 unlocks coins` |
| 3 | Session only | Neither `force_harvest` nor `force_frost` appears in `_save_data()` before or after a forced event, so a cheated session cannot leak into the next launch. | PASS | harness: `the Fair override is not saved`, `save never persists force_*` |
| 4 | Dev codes | `1219` opens the Frost Fair off-season (Dec 19), `1122` opens the Harvest Feast (Nov 22); only one runs at a time, and typing the same code again closes it back to the calendar. | PASS | harness: `1219 opens the Fair off-season`, `1122 swaps to the Feast`, `1122 again closes it`; playtest shots `03_frozen` / `09_harvest` |
| 5 | Frozen water | While the Fair runs, the pond, river and lake read as a blue ice slab (snow crust, pale body, cracks, bubbles, dark underside) at both ends of the clock; the Deep Sea, open water and Coconut Isle stay liquid. | PASS | playtest shots `03b_frozen_day`, `07_lake_ice_walk`; `main.gd _draw_ice` |
| 6 | Walking on ice | Holding `D` walks the fisher past the end of the bank onto the sheet: `fisher_x > bank_w`, `_stand_y()` lands on `_ice_y()` (not `bank_top`), the `on_ice` notice fires once, and the footfalls puff snow. | PASS | playtest: `the fisher walked past the end of the bank`, `the feet dropped onto the ice surface`, `on_ice notice fired`, `the lake feet are on the ice` |
| 7 | Ice fishing | Casting from the ice starts normally, and the bobber lands in a chipped hole drawn through the sheet (the aim shows the hole before the cast). The cast resolves back to the world. | PASS | playtest: `cast started from the ice`, `the catch resolved back to the world`; shot `05_cast_on_ice` |
| 8 | Boat on ice | `B` on a frozen spot refuses to board and says the boat is hauled out / points at the Deep Sea; the moored hull is not drawn on the ice. After the melt, `B` boards again. | PASS | playtest: `boarding is refused on ice`, `the boat boards again once open`; shot `06_boat_refused` |
| 9 | Melt | Closing the Fair mid-session melts the sheet, walks the fisher back inside the bank (`_stand_y()` == `bank_top`), reverts the palette to `default`, and restores the normal spot tagline. | PASS | playtest: `the water is open again`, `the fisher is back within the bank`, `the feet are back on the bank`; shot `08_melted` |
| 10 | Copy | The arrival banner and the spot-change message read `FROZEN SOLID - WALK EAST ONTO THE ICE` for the three bank spots, and the world hint becomes `D WALK EAST ONTO THE ICE ...`. | PASS | playtest: `the lake banner reads frozen`; shots `03_frozen`, `07_lake_ice_walk` |
| 11 | Town | The same dev codes work in Town: the toast confirms `DEV OVERRIDE - FROST FAIR OPEN (SESSION ONLY)`, the stall re-dresses with the ice awning and the `FROST FAIR` sign, and a second typing closes it. | PASS | playtest: `town honours the Fair code`, `town toast confirms the override`, `town can close it again`; shot `11_town_fair` |
| 12 | Version | `config/version` and What's New both read `1.11.1` / `WALK ON THE ICE`, and the six new notes render inside the scrolling panel. | PASS | playtest: `the build reports 1.11.1`; shot `02b_whats_new` |
| 13 | Regression | All **40** headless harness checks pass with `ALL OK` / exit 0, and both playtests finish `FAILURES=0` with no `SCRIPT ERROR`, `ERROR` or `WARNING` lines. | PASS | `tests/offseason_check.gd`, `tests/playtest_ice.gd` |
| 14 | Save safety | Both harnesses set `AUTO_SAVE = false`; the headless run additionally points `SAVE_PATH` / `BACKUP_PATH` at absent files so the cheat's pre-cheat backup cannot touch the real `user://` save. | PASS | `tests/*` headers |
| 15 | **Live browser** | The published build was played in a real browser tab on `cottage-creek-fishing-v110.surge.sh` (Godot 4.7.2 WebGL2, single-threaded): the menu boots, `2222` prints `CHEAT ACCEPTED - everything unlocked` and the pond **stays green** (ducks, lilies, boat in the water, default palette), then `1219` prints `DEV OVERRIDE - THE FROST FAIR OPEN` and the same spot becomes a blue ice sheet the fisher walks out onto, with the `D WALK EAST ONTO THE ICE ...` hint and the hole under the bobber. `/reset.html` returns 200. | PASS | live tab screenshots + browser console log (2026-12-12, served pck `84CF8A66…63B1DBC9`) |

## v1.11.0 matrix (previous release, kept for history)

Checked on 2026-12-12, i.e. between events: the Harvest Feast closed Dec 1 and the Frost Fair opens Dec 19.
The Fair was exercised through the session-only `force_frost` dev flag and injected calendar dates, never by moving
the machine clock back. **No browser pass was run for this version**; rows marked *harness* are covered by
`tests/offseason_check.gd`, rows marked *code* by audit, and rows marked *visual* need one fresh browser check
before publishing.

| # | Area | Case and expected result | Result | Evidence |
|---|---|---|---|---|
| 1 | Boot | Cold headless boot to the menu with no script/parse errors; `config/version` and What's New both read `1.11.0` / `THE FROST FAIR`. | PASS | `--headless --quit-after 60` clean; `project.godot`, `changelog.gd` |
| 2 | Calendar | Feast open Nov 22, closed Dec 2. Fair closed Dec 18, open Dec 19, **open Jan 1**, closed Jan 7. January resolves to the edition that opened the previous December. | PASS | harness: 10 calendar checks |
| 3 | Edition year | On Jan 3 the Fair is still the 2026 edition, `days_left` is 6 and the trophy reads `WINTER 2026` (not next December's 2027). | PASS | harness: `fair edition year from Jan 3`, `fair days left from Jan 1` |
| 4 | Closed copy | `frost_returns_text()` carries a dated start (`DEC 19, 2026`); the board, Index tags and calendar never print a bare `DEC 19` mid-December. | PASS | harness; `season_db.gd start_text_dated` |
| 5 | Winter world | All eight regions get a winter palette, snow on banks, snow/squall weather, snowflake particles and an earlier dusk; `reduce_motion` drops snow like leaves. | PASS (code) | `region_art.gd stylize_winter`, `season_theme.gd WINTER_TABLE`, `main.gd` snow branches |
| 6 | Species | 73 species total (63 base + 5 feast + 5 fair), 219 mastery points, and a **closed** event keeps its fish out of the bite pool. | PASS | harness: 73 / 63 / 219 / `seasonal_in_pool == 0` |
| 7 | Winter fish | Frost Minnow (pond), Lantern Smelt (river), Glass Perch (lake), Ember Burbot (ocean) and Frost Pike (lake, night, Legendary) are in the book, only bite during the Fair, and every Fair fish card exists in `FishDB`. | PASS | harness: `fair fish cards all exist in the book` |
| 8 | Fair board | Opens on FAIR, builds FREE PACK / `OPEN PACK - 20 TOKENS` / DONATE A FISH / CLOSE, and the donation tab builds on an empty bucket (the old `inventory[-1]` case) and returns via BACK TO FAIR. | PASS | interaction smoke (temporary harness), `frost_fair.gd` |
| 9 | Closed Fair | Packs are refused without spending tokens (`error == "closed"`); the board opens on ALBUM (or TROPHY), reads `FROST FAIR ARCHIVE`, and donation is disabled. | PASS | harness: `closed fair refuses a pack`; code audit |
| 10 | Trophy | 15/15 grants the Frost Queen exactly once, is flagged `award_only`, and cannot be bought before it is won. | PASS | harness: `15/15 grants the Frost Queen once`, `flagged award-only` |
| 11 | Album data | 15 unique Fair cards in a 5x3 grid (the Feast is 5x4/20), every id resolves, five of them are fish. | PASS | harness: `fair album has 15 unique cards` |
| 12 | Town stall | The same pitch re-dresses for winter (ice awning, icicles, post lanterns, lantern crate, fir), the sign reads `FROST FAIR`, and the menu row reads `FROST FAIR` while it runs. | PASS (code) / visual | `harvest_table.gd _draw_stall/_draw_produce`, `main.gd _season_row_label` |
| 13 | Calendar screen | Lists both events with window, live status, album count, tokens, trophy state and an OPEN button; between events the menu season row opens it directly. | PASS | interaction smoke; `season_calendar.gd` |
| 14 | Layout | Calendar and Fair card fit 960x540, 640x360 and 400x300 without clipping (fit-scale asserted, controls built at each size). | PASS | temporary layout smoke; `fit_scale()` helpers |
| 15 | Index | The `FROST` filter appears only while the Fair runs, seasonal tags name the event and its next start, and a stale closed filter is dropped on open. | PASS (code) | `main.gd _cycle_index_region/_refresh_index` |
| 16 | Old saves | A v1.10 save loads with an empty winter album merged over defaults; `force_harvest`/`force_frost` are never written. | PASS | harness: `save never persists force_*` |
| 17 | Regression | All 30 harness checks pass and the process exits 0 (no `ObjectDB` leak, no non-zero teardown). | PASS | `ALL OK`, `exit=0` |
| 18 | Save safety | The harness never writes the live save (`AUTO_SAVE=false`, muted audio); a polluted test save was repaired during development and re-verified (`frost cards 0`, no `boat_frost`). | PASS | `before/after` repair probe; `save.bak` retained |

## v1.10.1 matrix (previous release, kept for history)

| # | Area | Case and expected result | Result | Evidence |
|---|---|---|---|---|
| 1 | Boot | Cold boot to the main menu at 1280x800; canvas fills the page and START FISHING responds. | PASS | `qa_menu.png`, Edge `qa_edge.png` |
| 2 | Version | What's New reads `V1.10.1 - THE FEAST IS CLOSED` above the `1.10` entry, and the 2X banner is read from the live clock instead of the hardcoded "HAS ENDED" text. | PASS | What's New screenshot; `changelog.gd` |
| 3 | Off-season flag | The `2222` admin unlock is session-only. Reloading a cheated save no longer restores `force_harvest`, so the autumn palette, open packs and the frozen countdown are gone after the next launch. | PASS | `tests/offseason_check.gd` ("save never persists force_harvest"); menu screenshot shows the Juniper palette |
| 4 | Collection size | Fish Index, Stats and the Almanac all report **68** species after the close (was 63 in the Index while the Almanac said 68). The 5 Harvest fish stay listed and tagged `HARVEST FEAST - CLOSED UNTIL NOV 22, 2027`. | PASS | `tests/offseason_check.gd` (68 vs 68, 68 total); Index screenshot |
| 5 | Deadline copy | No screen still says a bare "RETURNS NOV 22" that reads like next week: the board, the archive tabs, the reward card, the Stats line and the quest-board hint all print `NOV 22, 2027`. | PASS | `tests/offseason_check.gd` ("returns text carries a year"); board screenshot |
| 6 | Harvest board | Opens on ALBUM (or TROPHY once the boat is claimed) after the close, ribbon reads HARVEST FEAST ARCHIVE, the free-pack button says `FEAST CLOSED`, the buy button says `PACKS CLOSED` and donating is refused. | PASS | `qa_harvest_closed.png` |
| 7 | Quests | A finished-but-unclaimed Harvest quest pays out automatically at load instead of waiting until November; unfinished ones drop off the board; token quests show `(FEAST CLOSED)`. | PASS | `tests/offseason_check.gd` ("closed-season quests already settled on load") |
| 8 | Trophy year | The Harvest Queen plaque prints the year the album was finished (`AUTUMN 2026`) instead of the hardcoded `AUTUMN 2025`. | PASS | `tests/offseason_check.gd`; `harvest_cards.gd` |
| 9 | Daily picks | The daily x2 fish and the two hot-market fish only ever pick catchable species, so a closed feast cannot pin them on a Harvest fish. | PASS | `GameState._catchable_ids()`; hot-market screenshot |
| 10 | HUD keys | The fishing HUD says `1-2 SPOTS` on a save that owns the pond and the isle (it promised `1-4`). The menu footer uses the same count. | PASS | `tests/offseason_check.gd` ("HUD spot count matches unlocked regions"); HUD screenshot |
| 11 | Almanac | Rank header, 68-species grid, legend, daily board, records, field notes and wheel scrolling all work with the feast closed. | PASS | `qa_alm_final.png`, `qa_alm_scroll.png` |
| 12 | Angler Rank | Derived points total 204 at 68 Gold species; titles are Novice 0, Apprentice 20, Angler 50, Veteran 90, Master 130, Legend 170. | PASS | Stats and Almanac `LEGEND - 204 PTS` screenshots |
| 13 | Mastery | Bronze/Silver/Gold at 5/15/40 catches, paying 25/100/300 once; a first catch at 40 pays the full cascade. | PASS | Headless smoke |
| 14 | Mastery bonus | Each Gold species adds +0.5% to sales, capped at +15%; applied after perfect and before the event/money multiplier. | PASS | Stats `GOLD SALE BONUS +15.0%`; code audit |
| 15 | Old saves | A save without mastery/daily/set-line fields loads with defaults and no retroactive medal payout; a save that still stores `force_harvest` loads clean and is rewritten without it. | PASS | `tests/offseason_check.gd`; headless boot |
| 16 | Species | Fish Index holds 68 species; Amber Dace (river/day), Moonlit Tench (lake/night) and Gale Smelt (ocean/storm) are present and catchable. | PASS | `FishDB.gd`; smoke count 68 |
| 17 | Quests | Eight v1.10 quests are registered; 39 total definitions; progress and claim paths still work. | PASS | `GameState.gd`; quest board screenshots |
| 18 | Daily board | Exactly 3 of 14 definitions are chosen per local day; claim, streak-scaled payout, third-claim +150 bonus and forward-only rollover work. | PASS | `qa_board4.png`, `qa_board4_scroll.png` |
| 19 | Set Lines | `P` (desktop) and `LINE` (touch) place one line per bank spot, show an 8:00 timer, and reject open water, Coconut Isle, boats and duplicates; a ready line pays on collect. | PASS | `qa_mobile_line_set.png`, `qa_mobile_line3.png` |
| 20 | HUD desktop | Bucket, weather, daily, boat, bait and the shortcut band (`1-2 SPOTS`, `P LINE - I INDEX - ESC PAUSE`) fit at 1280x800. | PASS | `qa_mobile_line3.png`, `qa_edge_mobile.png` |
| 21 | HUD touch | At 844x390 the six actions `ROD BOAT AXE LINE IDX MENU` sit in one row above CAST; guidance text clears the row. | PASS | `qa_mobile_line3.png`, `qa_edge_mobile.png` |
| 22 | Touch cast | Tap water to aim/cast; the action button changes CAST/HOOK/REEL/HOLD; multi-touch works. | PASS | `qa_mobile_world3.png`, `qa_catch.png` |
| 23 | Portrait | A 390x844 portrait viewport shows the rotate-device overlay and readable subtitle without clipping. | PASS | `qa_portrait_final.png` |
| 24 | Pause | Escape pause shows RESUME, SETTINGS, WHAT'S NEW, ALMANAC, MAIN MENU at 420x468; ALMANAC opens, back returns to pause, main menu releases pause. | PASS | `qa_pause.png` |
| 25 | Menu | Eight buttons plus the rank line fit the panel; START/INDEX/SHOP/HARVEST/STATS/SETTINGS/WHAT'S NEW/ALMANAC hit targets verified. | PASS | `qa_menu.png`, click tests |
| 26 | Save/reload | Cheat then reload keeps mastery, rank, 68 Gold, coins and set lines; a second load does not duplicate medal coins or re-open the feast. | PASS | `qa_save_runtime.png`, `qa_save_after2.png` |
| 27 | Cache reset | `/reset.html` clears the PWA/service-worker cache; a reload picks up the new PCK. | PASS | HTTP checks; PWA reload |
| 28 | Browsers | Chromium 158 (Chrome engine) and Edge 158 desktop + 844x390 touch pass with no console/page errors. | PASS | `qa_edge.png`, `qa_edge_mobile.png`, console logs |

## v1.10.1 follow-up fixes (post-audit)

| # | Area | Case and expected result | Result | Evidence |
|---|---|---|---|---|
| 29 | Touch boat edges | With touch UI on, holding the thumb-stick east/west at the edge enters open water, changes open-water zones, reaches Coconut Isle and exits back to the pond, exactly like A/D. | PASS | `main.gd _update_world` reads `_move_x()`; headless boot clean |
| 30 | Portrait overlay | In portrait the rotate warning swallows every tap (no menu row, shop row or START fires behind it) and a held stick is released on the rotation, so the player does not drift after rotating back. | PASS | `touch_controls.gd` (`blocks_click` true in portrait, full-rect STOP control, `_release_all()` on rotation) |
| 31 | Daily payouts | The Quest Board and Almanac show the real payout (streak + 2X included) for each daily and for the all-three bonus, and claiming pays exactly the preview; the +150 completion bonus now doubles with the 2X window. | PASS | `tests/offseason_check.gd` ("daily preview matches the formula", "daily completion bonus is scaled too") |
| 32 | Max axe | A fully upgraded axe shows a disabled `MAX` row in both the Tackle Shop and the Town store instead of a live `OWNED` button that answers with "not enough coins". | PASS | `tests/offseason_check.gd` ("max axe costs nothing"); `main.gd`, `store.gd` |
| 33 | Touch prompts | Touch prompts name the on-screen controls (`TAP TALK`, `TAP HOOK`, `LINE - IDX - MENU BUTTONS`, `OPEN MENU > TACKLE SHOP`) instead of keys a phone does not have. | PASS | `interactable.gd`, `main.gd` |
| 34 | Reset progress | Resetting from Settings cancels an in-flight cast/bite/reel and drops the pause restore point, so the fresh save cannot resume a pre-reset hook. | PASS | `main.gd _on_reset_progress` |
| 35 | Menu banner | At 960x540, 844x390 and 640x360 the 2X strip is reserved above the panel and stays readable instead of being painted under it. | PASS | `main.gd _menu_banner_h()`; geometry checked at all three sizes |
| 36 | Stats completion | Stats reads `0 / 68 (0%)`, not `0 / 63`, with the feast closed, and the Fish Index detail's per-region completion counts all species in that region (the Index already listed 68). | PASS | Code audit (`SPECIES n / 68`, per-region detail counts all species); served build verified by PCK hash `AB75AF3F…`. The canvas screenshot in this session kept repainting a stale frame, so this row is backed by code + headless reads, not a fresh screenshot. |

## Automated checks

`godot --headless --path . --script tests/offseason_check.gd` boots the real `GameState` autoload and runs **40**
checks: both event windows and the January rollover, edition year and dated copy, 73-species/63-pool counts, the
closed-season bite pool, daily previews = payouts, scaled completion bonus, max-axe price, no persisted dev
overrides, the 15-card Fair album and its FishDB links, the derived mastery maximum (219), closed-pack refusal and
the one-shot award-only Frost Queen. v1.11.1 adds the admin-code block: `2222` unlocks without touching the
season, `1219` / `1122` toggle one event at a time, and neither override is ever written. It exits **0** with
`ALL OK`, and sets `AUTO_SAVE = false` plus `muted = true` so it can never write the player save or leak
synthesized audio streams at teardown.

`godot --path . --script tests/playtest_ice.gd` is the **windowed playtest** (needs a display, so it is not part of
CI): it instantiates `main.tscn`, sends real key events through `Input.parse_input_event`, waits for the bite/reel
to resolve, switches spots, then swaps in `town.tscn`, and writes numbered PNGs next to a `PASS`/`FAIL` line per
behaviour. Shots go to a temp folder, not the repo. Run it twice before publishing; both v1.11.1 passes finished
`FAILURES=0`.

`exclude_filter="tests/*"` keeps the harness out of every export preset: the shipped PCK was checked and does not
contain `offseason_check.gd`.

## Export fingerprint (v1.11.1)

- `index.pck`: 2,168,620 bytes
- SHA-256: `84CF8A66ABC791B0B7F7BACB813328C087A5EA7F82AB1671AEF7E77863B1DBC9`
- Re-exported from the v1.11.1 source with `./scripts/export-web.sh` (export + `patch_web_build.py` + favicon +
  `_headers`); PWA cache tag **`ccf-030f0ba1abc1`**, now live on all four mirrors.
- The PCK contains `frost_fair.gd`, `season_db.gd` and the v1.11.1 ice code; it does not contain `tests/`
  (`exclude_filter="tests/*"`, verified by searching the packed file for both harness names - 0 hits).

## Export fingerprint (v1.11.0)

- `index.pck`: 2,160,956 bytes
- SHA-256: `2C059933A75543A66508A922FF53608A98E6FC73545159AEE2113997D803D38B`
- PWA cache tag: `ccf-62f2505a277d`
- QA artifacts were kept outside the Godot project, so they are not packed into the PCK.
- The PCK contains `frost_fair.gd` and `season_db.gd`; it does not contain `tests/`.

## Notes

- Tests were run headless against the source project. **No browser session was run for v1.11.0**; the verified
  export was published to all four Surge mirrors on 2026-12-12 and byte-checked there. The GitHub Pages mirror
  still serves v1.10.1 until the commit is pushed.
- v1.11.1 was verified with two windowed playtests (real input, 36 checks, `FAILURES=0`) plus the 40-check headless
  harness, then republished to the same four Surge mirrors and byte-checked by SHA-256. Unlike v1.11.0, it also got
  a **live browser pass** on `cottage-creek-fishing-v110.surge.sh` (row 15): the cheat leaves the season alone and the
  lake freezes and holds the fisher, running from the served wasm, not from source.
- The 8-minute set-line wait was verified from the live countdown in v1.10; the ready/collect/full-bucket branches
  were exercised by the deterministic harness rather than by waiting eight real minutes.
- The v1.10 matrix below is unchanged; every v1.11 check either passes or is explicitly marked *code/visual*.

## Live endpoints (v1.11.1, deployed 2026-12-12)

All four return HTTP 200, the same `index.pck` (2,168,620 bytes, SHA-256 `84CF8A66…63B1DBC9`), the same
`ccf-030f0ba1abc1` cache tag, the `CCF_PWA_UPDATE` worker hook in `index.html`, and a working `/reset.html`.
Each was byte-verified after upload by downloading the served `index.pck` and re-hashing it:

- <https://cottage-creek-fishing-v110.surge.sh>
- <https://cottage-creek-v110.surge.sh>
- <https://cottagecreek-v110.surge.sh>
- <https://creekfishing-v110.surge.sh>
- GitHub Pages mirror (still v1.10.1 until this commit is pushed): <https://timmywwe13-hub.github.io/simple/build/web/>

The `-v110` tag names the v1.11 line, so patch releases (1.11.1) republish to the same four domains instead of
minting a new one; the non-versioned subdomains belong to a different account and still serve an older build.

## Live endpoints (v1.11.0, deployed 2026-12-12)

All four return HTTP 200, the same `index.pck` (2,160,956 bytes, SHA-256 `2C059933…803D38B`), the same
`ccf-62f2505a277d` cache tag, and a working `/reset.html`. Each was byte-verified after upload with `curl` and
`Get-FileHash`:

- <https://cottage-creek-fishing-v110.surge.sh>
- <https://cottage-creek-v110.surge.sh>
- <https://cottagecreek-v110.surge.sh>
- <https://creekfishing-v110.surge.sh>
- GitHub Pages mirror (still v1.10.1): <https://timmywwe13-hub.github.io/simple/build/web/>

Publish with `npx surge ./build/web <domain>`; Surge writes a `build/web/CNAME` file that the repo ignores so the
four mirrors stay independent. After a deploy, hard-open `/reset.html` once if a browser still shows the old build.
