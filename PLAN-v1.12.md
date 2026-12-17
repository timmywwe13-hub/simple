# Cottage Creek Fishing — v1.12 plan

**Working title: THE LODGE BOARD** (weekly bounties — a reason to log in between events)
Shipped before it: **v1.11.1 "Walk on the Ice"** (in this tree, **not yet committed** — see P0).
Written 2026-12-17, two days before the Frost Fair opens (Dec 19 – Jan 6).

---

## 0. Where we are

| Item | State after v1.11.1 |
|---|---|
| Frost Fair (Dec 19 – Jan 6) | Built, tested (40 harness checks + 2 playtests), deployed to all four Surge mirrors. Opens in 2 days. |
| Ice walking | Pond/river/lake freeze and hold the fisher; boat hauled out; Deep Sea stays liquid. |
| Species | 73 (63 base + 5 feast + 5 fair); Index lists all year, only the bite pool is gated. |
| Calendar | `SeasonDB` holds both events; `SeasonCalendar` screen exists. 2X coin windows still invisible. |
| Dailies | 14 definitions — pond/river/lake/ocean rows only. **No island, no open-water, no snow rows.** |
| Quest board copy | `(FEAST CLOSED)` suffix is keyed to `harvest_season_open()` for **every** token quest — Frost Fair token quests are mislabelled while the Fair runs (`quest_giver.gd:61-65`). |
| Audio | Summer ambience pool + Harvest one-shots only. **Zero winter sound** while the world freezes. |
| Source control | **The whole v1.11 tree is uncommitted.** Last commit is `96cde4e` (v1.10 era). The deployed v1.11.1 build does not exist in git. |

The v1.11 lesson (from its own plan): a calendar needs anchors *and a reason to return between them*. The Fair now
anchors December–January, but **Jan 7 → Nov 21 is still a 10.5-month stretch** whose only recurring goals are the
same 14 dailies and a static quest list. v1.12 gives that stretch a rotating weekly goal, finishes the Fair's
rough edges, and pays down the two defects the Fair shipped with.

---

## 1. Priority order (do top-down, ship what fits)

### P0 — Before any v1.12 work

1. **Commit the v1.11 tree.** Everything from `season_db.gd` to `tests/playtest_ice.gd` is modified/untracked.
   Commit it as-is first (`Release v1.11.1: Walk on the Ice`), re-run `tests/offseason_check.gd` from the clean
   tree to confirm `ALL OK`, and only then start v1.12 on top. The deployed build must exist in source control
   before more work piles on it — this is the single biggest risk in the repo right now.
2. **Fix the quest-board season copy** (`quest_giver.gd:61-65`). Today every `token_reward` quest checks
   `harvest_season_open()` and appends `(FEAST CLOSED)`. Consequences *right now*, during the Fair: the three Fair
   token quests (`fair_catch`, `fair_donate`, `frost_pike_hunt`) all read `(FEAST CLOSED)` while their event is
   running, and when the Fair closes they read as if nothing happened. Fix: read the quest's own `season` field
   through the existing `GameState.season_open(season)` helper (`GameState.gd:1192`) and suffix per event —
   `(FAIR CLOSED)` for frost, `(FEAST CLOSED)` for harvest, nothing while open or unseasoned.
3. **Red test first.** Add the harness checks for #2 to `tests/offseason_check.gd` before the fix so the bug is
   pinned (a frost token quest during a forced-frost session must NOT carry a closed suffix; a harvest token quest
   during a forced-harvest session must not either).

### P1 — Finish the Fair (land before or just after Dec 19)

4. **Winter daily rows** (`almanac_db.gd` `DAILY_DEFS`). Add three rows using kinds the engine already supports:
   - `region_island` — `catch 4 fish at Coconut Isle` (`region_catch` / `island`; the `islander` quest already
     proves the target works). Note the isle's fish only bite with bait, so keep the need low (4).
   - `region_open` — `catch 4 fish in Open Water` (`region_catch` / `open`; same target as the `open_water` quest).
   - `snow_4` — `catch 4 fish in the snow` (`catch_weather` / `snow` — the `target == wet` branch at
     `GameState.gd:2605` already matches it). **Must be season-gated:** snow only rolls during the Fair
     (`main.gd:_roll_weather`, line 954), so an ungated snow row is uncompletable Jan–Nov.
   - **Picker gating:** add an optional `"requires_season": "frost"` field to the def and let
     `AlmanacLib.pick_daily_ids()` skip rows whose season is closed (pass the open-season list from
     `GameState.ensure_daily()`). Precedent: `_catchable_ids()` already keeps daily x2/hot picks off
     unreachable fish — this is the same rule for challenge rows.
   - **Save-safe by construction:** progress is keyed by id and `ensure_daily()` only re-rolls when the day
     changes, so an in-progress board today keeps its old ids; new rows enter the pool tomorrow. (Adding rows
     changes `DAILY_DEFS.size()`, which shifts the deterministic picks from the next day on — expected, harmless.)
5. **Winter audio** (`GameState._bake_sfx` + the region ambience pool). The table is data-driven; add:
   - `amb_wind` — long low noise bed (wave 3, ~70 Hz-ish smoothing, 0.8 s, quiet).
   - `amb_crack` — short ice crack (wave 2 click + noise tail).
   - `fair_chime` — two-tone bell (wave 4 variant) for the Fair board / pack reveal.
   - Extend `_tick_ambience`'s pool so frozen regions draw from a winter subset while `frost_season_open()`,
     and play `fair_chime` on the Fair board open and pack reveal instead of the plain `bell`.
   - Respect `reduce_motion`-era rule: audio is never gated by visual settings (already true — keep it).
6. **Browser pass on the open-Fair screens** — the debt v1.11 explicitly owed: 1280x800 and 844x390 on the live
   mirror (or a local export) with `1219`, covering the Fair board, album grid, Lantern Ice tab, calendar and the
   frozen-lake hint. Record shots + PCK fingerprint in `QA.md`.
7. **New-Year clock-crossing run** — `SeasonDB` functions all take a `now` dict, so the harness can prove the
   Jan 6 → Jan 7 close and the edition-year flip without touching the machine clock; do one live run across a
   forced date if the Fair is still open at release time.

### P2 — Fill the year: the Lodge Board (the flagship)

A weekly bounty board so March–November has a rotating goal. Built entirely on existing machinery.

8. **Data** — new `scripts/lodge_db.gd` (mirrors `AlmanacDB`'s shape):
   - `pick_bounties(week_key)` — three species, deterministic salted-hash pick with linear probing (same pattern
     as `pick_daily_ids`, salts e.g. 301-303), drawn from `GameState._catchable_ids()` so closed-season fish are
     never a bounty. Guarantee at least one Uncommon+ and one Rare per week so the board reads as a challenge.
   - Reward scales by rarity of the bounty species (suggested: Common 80 / Uncommon 140 / Rare 220 / Epic 320 /
     Legendary 500), all-three bonus +250. Coins only — **no new currency, no tokens.**
9. **State** — a `lodge` dict saved as a sibling of `daily` in `_save_data()` / the load merge:
   `{"week": int, "ids": [], "progress": {}, "claimed": []}`. `week = day_index() / 7` (integer divide — local
   time, rolls forward only, same convention as `ensure_daily()`; a clock that jumps back keeps the board).
   `ensure_lodge()` mirrors `ensure_daily()` including the forward-only guard. Old saves merge over defaults.
10. **Progress** — piggyback the existing catch pipeline: where daily progress is credited, also credit the lodge
    when the caught id is in `lodge.ids` (a bounty is *catch this species once*). No new quest kind needed;
    mastery counts naturally because any catch counts.
11. **UI** — a `LODGE BOUNTIES` section on the Quest Board (`quest_giver.gd`), below the dailies: week header with
    days left, three rows (species name in its rarity colour, progress, CLAIM), and the all-three bonus line.
    Reuse `TownUI.row` / `row_button`, the bell + toast flow, and the honest-preview pattern (`daily_reward_preview`
    equivalent showing the 2X-boosted payout). **Not** a seventh walk-up — the town row already crowds at 844x390
    (the v1.11 plan's own warning about the Mistletoe Market applies identically here).
12. **Almanac + stats** — a `bounties_completed` lifetime stat, shown in Stats and the Almanac records, plus one
    or two field notes ("THE LODGE BOARD ROLLS OVER ON MONDAY'S CLOCK — THREE FISH, ALL WEEK."). The retention
    loop becomes: dailies (day) → lodge (week) → events (season). Day, week, season.

### P3 — Polish, ship what fits

13. **Calendar shows the 2X window.** `SeasonCalendar` lists events only; add a row for the rolling 2X coin
    event with its live countdown (`GameState.event_time_text()` already exists). Closes v1.11 plan item P2 #9.
14. **New Year's Eve spawn — deadline-sensitive.** The v1.11 P4 idea (a firework-lit legendary that bites
    Dec 31 20:00 – Jan 1 02:00 local) is cheap on the existing date-window + species machinery, but **if it does
    not ship by Dec 31 it slips a full year.** Build it only if P0–P2 are done by ~Dec 28; otherwise defer with
    this note attached. It also belongs to the "anchors" theme: a third calendar moment between the two events.
15. **Version + docs.** `project.godot` `config/version` → `1.12.0`, `changelog.gd` entry (title + items),
    README "Updates (v1.12)" section, QA matrix rows, export fingerprint.

---

## 2. Technical plan

### 2.1 Quest copy fix (P0 #2)

```gdscript
# quest_giver.gd, replacing lines 61-65
if bool(q.get("token_reward", false)):
    reward_txt = "REWARD %d TOKENS" % GameState.quest_reward(q)
    var qs := String(q.get("season", ""))
    if qs != "" and not GameState.season_open(qs):
        reward_txt += " (FAIR CLOSED)" if qs == "frost" else " (FEAST CLOSED)"
```

Also audit the other `(FEAST CLOSED)`-style strings for the same harvest-only assumption
(`grep -n "harvest_season_open" scripts/` — the Fair board and Index tags are already season-neutral per
v1.11, the quest board is the holdout).

### 2.2 Daily rows + picker gating (P1 #4)

```gdscript
# almanac_db.gd — three new rows in DAILY_DEFS
{"id": "region_island", "kind": "region_catch", "target": "island", "need": 4,
    "reward": 130, "label": "CATCH 4 FISH AT COCONUT ISLE"},
{"id": "region_open", "kind": "region_catch", "target": "open", "need": 4,
    "reward": 130, "label": "CATCH 4 FISH IN OPEN WATER"},
{"id": "snow_4", "kind": "catch_weather", "target": "snow", "need": 4,
    "reward": 140, "label": "CATCH 4 FISH IN THE SNOW", "requires_season": "frost"},
```

`pick_daily_ids(day_key, open_seasons := [])` skips defs whose `requires_season` is set and not in
`open_seasons`; `GameState.ensure_daily()` passes `[]` when both events are closed, `["frost"]` during the Fair.
Linear probing already handles the smaller pool.

### 2.3 Lodge board (P2)

| Piece | File | Shape |
|---|---|---|
| Bounty picker + rewards | `scripts/lodge_db.gd` (new) | static, pure data + deterministic picker, `AUTO_SAVE`-free like AlmanacDB |
| `ensure_lodge()` / progress / claim | `scripts/GameState.gd` | mirrors the `daily` block: defaults const, save key `lodge`, forward-only week roll, credit in the catch handler, `lodge_reward_preview(id)` incl. 2X |
| Quest Board section | `scripts/quest_giver.gd` | `_add_lodge_section(body)` under `_add_daily_section`, same row/button/toast flow |
| Almanac/Stats lines | `scripts/main.gd` | `bounties_completed` stat row + field notes via `almanac_db.gd` |
| Harness checks | `tests/offseason_check.gd` | determinism, week rollover, closed-season exclusion, save round-trip |

Week key: `day_index() / 7`. Not ISO-week — the game's convention is "local epoch day, forward only", and a
Monday-aligned key would need timezone maths the daily board deliberately avoids. Copy says `WEEK n` +
`RESETS IN %dd`, not a weekday name.

### 2.4 Test plan (extend `tests/offseason_check.gd`, keep `AUTO_SAVE = false`)

- Quest copy: frost token quest during forced-frost → no suffix; during a forced-harvest session → `(FAIR CLOSED)`;
  harvest token quest mirrored. (P0 #3.)
- Dailies: `pick_daily_ids` never returns `snow_4` when frost is closed; returns it in the pool when open;
  island/open rows pickable year-round; an old save's in-day board survives the row addition.
- Lodge: same `week_key` → same three ids (determinism); `week+1` → re-roll; a bounty id is never a
  closed-season fish; claim pays the previewed amount incl. the 2X window; a save round-trip keeps progress and
  claimed set; forward-only guard on a clock jump back.
- Audio: `play_sound("amb_wind")` / `("fair_chime")` bake non-null (cheap smoke, matches the existing style).
- Layout: Quest Board with the lodge section fits 960x540, 640x360 and 400x300 (the v1.11 fit-scale pattern).

### 2.5 Release mechanics

1. Commit v1.11.1 first (P0 #1), tag it.
2. v1.12 work lands as its own commits; harness green at every step.
3. Rebuild with `./scripts/export-web.sh`; record the PCK size/SHA-256 + cache tag in `QA.md`.
4. Deploy to the four Surge mirrors **on explicit go-ahead** (the v1.11 precedent), then byte-verify each;
   push the GitHub Pages mirror commit that has been owed since v1.11.0.

---

## 3. Decisions (defaults taken; flag any before work starts)

1. **Lodge lives on the Quest Board**, not as a walk-up or an Almanac tab — it is a "things to do" hub feature,
   the town row cannot take a seventh building at 844x390, and the Almanac is a reference, not a board.
2. **Weekly, not monthly.** A monthly board is 1/4 of the engagement and collides with nothing; weekly matches
   the day/week/season rhythm and the "come back Monday" hook.
3. **Coins only, rarity-scaled.** Tokens stay event-scoped (both events' rule: tokens never convert); a weekly
   token bounty would strand value between events — the exact problem v1.12 is solving.
4. **Snow dailies are season-gated** via `requires_season` rather than swapped in dynamically — one table, the
   picker filters, no second DAILY table to keep in sync.
5. **Per-event save dictionary stays deferred.** Lodge adds a `lodge` sibling key consistent with `daily`; the
   migration-table work (v1.11 P3 #14) is still the right shape but is not player-facing — it stays a v1.13
   candidate, to land before any *third* event.
6. **No tip-up minigame, no Mistletoe Market walk-up.** Both deferred again with reasons intact (touch-cast read;
   town crowding).

## 4. Definition of done for v1.12

- [ ] v1.11.1 committed and tagged; harness green from the clean tree.
- [ ] Frost token quests never wear `(FEAST CLOSED)`; both events' suffixes proven by harness.
- [ ] Dailies can issue island / open-water / (in-season) snow challenges; none is ever uncompletable.
- [ ] Winter regions sound like winter; the Fair board has its chime.
- [ ] Lodge board: three weekly bounties, honest previews, claim + bonus, forward-only week roll, save round-trip,
      Almanac/Stats line.
- [ ] Browser pass on open-Fair screens at 1280x800 and 844x390; results in `QA.md`.
- [ ] Harness extended and `ALL OK`; `tests/` still excluded from exports.
- [ ] Version 1.12.0 in `project.godot` + What's New; README/QA updated; export fingerprint recorded.
- [ ] Deployed on go-ahead, byte-verified; Pages mirror finally current.

## 5. Still deferred (v1.13 candidates)

- Tip-up ice-fishing minigame + a seventh frozen spot (needs its own touch-cast read).
- Mistletoe Market as its own walk-up with warm-goods resources.
- Per-event save dictionary + migration fixtures (must land before a third event).
- New Year's Eve spawn — **only if built by ~Dec 28 or it slips a year** (see P3 #14).
- Photo mode / plaque sharing; Critter-knitting tie-in.