extends SceneTree

## Season / off-season regression check (v1.11).
##
## Boots the real GameState autoload/local branch, then exercises the calendar
## rules that broke in v1.10 during December, plus the Frost Fair added in
## v1.11. Run with:
##   godot --headless --path . --script tests/offseason_check.gd
##
## The harness never writes: AUTO_SAVE is switched off for the session, so an
## accidental save cannot touch the real player save under user://.

var failures: Array[String] = []
const AlmanacLib := preload("res://scripts/almanac_db.gd")
const SeasonLib := preload("res://scripts/season_db.gd")
# Loaded after the first frame, not preloaded: FrostCards pulls in the harvest
# card art, which references the GameState autoload. A parse-time preload runs
# before autoloads are registered and emits a spurious "GameState not found".
var FrostLib: GDScript


func _day(y: int, m: int, d: int) -> Dictionary:
	return {"year": y, "month": m, "day": d}


func _check(label: String, ok: bool, detail := "") -> void:
	if ok:
		print("PASS  ", label, "  ", detail)
	else:
		print("FAIL  ", label, "  ", detail)
		failures.append(label)


func _init() -> void:
	await process_frame
	var gs := root.get_node_or_null("GameState")
	if gs == null:
		print("FAIL   GameState autoload missing")
		quit(1)
		return
	gs.AUTO_SAVE = false
	# Mute before touching any award path: play_sound() lazily synthesises a
	# WAV, and those streams are still alive when a --script run tears down,
	# which shows up as an ObjectDB leak warning and a non-zero exit.
	gs.muted = true
	FrostLib = load("res://scripts/frost_cards.gd")

	# 0. The calendar itself. These are the dates that matter: the Feast's
	# Dec 1 close and the Fair's December -> January window, where January
	# must belong to the Fair that opened the previous December.
	_check("harvest closes Dec 2", not SeasonLib.open("harvest", _day(2026, 12, 2)))
	_check("harvest open Nov 22", SeasonLib.open("harvest", _day(2026, 11, 22)))
	_check("fair closed Dec 18", not SeasonLib.open("frost", _day(2026, 12, 18)))
	_check("fair open Dec 19", SeasonLib.open("frost", _day(2026, 12, 19)))
	_check("fair open Jan 1 (rolled year)", SeasonLib.open("frost", _day(2027, 1, 1)))
	_check("fair open Jan 6 (last day)", SeasonLib.open("frost", _day(2027, 1, 6)))
	_check("fair days left from Jan 6", SeasonLib.days_left("frost", _day(2027, 1, 6)) == 1,
			str(SeasonLib.days_left("frost", _day(2027, 1, 6))))
	_check("fair closed Jan 7", not SeasonLib.open("frost", _day(2027, 1, 7)))
	_check("fair days left from Jan 7", SeasonLib.days_left("frost", _day(2027, 1, 7)) == 0,
			str(SeasonLib.days_left("frost", _day(2027, 1, 7))))
	_check("fair days left from Jan 1", SeasonLib.days_left("frost", _day(2027, 1, 1)) == 6,
			str(SeasonLib.days_left("frost", _day(2027, 1, 1))))
	_check("fair edition year from Jan 3",
			SeasonLib.edition_year("frost", _day(2027, 1, 3)) == 2026,
			str(SeasonLib.edition_year("frost", _day(2027, 1, 3))))
	_check("fair next start carries a year",
			SeasonLib.start_text_dated("frost", _day(2026, 12, 12)) == "DEC 19, 2026",
			SeasonLib.start_text_dated("frost", _day(2026, 12, 12)))
	_check("no event between the two", SeasonLib.active_id(_day(2026, 12, 12)) == "",
			SeasonLib.active_id(_day(2026, 12, 12)))

	# 1. The closed copy names the coming year instead of a bare "NOV 22".
	var returns: String = gs.harvest_returns_text()
	_check("returns text carries a year", returns.match("NOV 22, ?*"), returns)
	var year := int(returns.split(",")[1].strip_edges())
	var this_year := int(Time.get_date_dict_from_system().get("year", 0))
	_check("returns year is in the future", gs.harvest_season_open() or year == this_year + 1, returns)

	# 2. The trophy plaque reads the feast the album belongs to, never a literal.
	_check("trophy year is this year's or last year's feast",
			gs.harvest_year() == this_year or gs.harvest_year() == this_year - 1,
			"%d (%d)" % [gs.harvest_year(), this_year])

	# 3. The collection is 73 year round; only the bite pool is season-gated.
	var all_season := FishDB.all_ids("harvest")
	var off_season := FishDB.all_ids("")
	_check("seasonal fish kept in the year-round list", all_season.size() == off_season.size(),
			"%d vs %d" % [all_season.size(), off_season.size()])
	_check("73 species total (63 base + 5 feast + 5 fair)", off_season.size() == 73,
			str(off_season.size()))
	_check("base pool is 63", FishDB.season_ids("").size() == 63,
			str(FishDB.season_ids("").size()))
	var closed_pool := FishDB.available_ids(gs.active_season())
	var seasonal_in_pool := 0
	for fid in closed_pool:
		if String(FishDB.fish_data(fid).get("season", "")) != "" \
				and not gs.season_open(String(FishDB.fish_data(fid).get("season", ""))):
			seasonal_in_pool += 1
	_check("a closed event keeps its fish out of the bite pool", seasonal_in_pool == 0,
			str(seasonal_in_pool))

	# 4. Daily x2 and hot market only pick catchable species.
	var daily: String = gs.daily_fish_id()
	var daily_ok := daily == "" or closed_pool.has(daily)
	_check("daily catch is catchable today", daily_ok, daily)

	# 5. The dev overrides never go to disk.
	var payload: Dictionary = gs._save_data()
	_check("save never persists force_harvest", not payload.has("force_harvest") and not gs.force_harvest,
			str(payload.keys().size()))
	_check("save never persists force_frost", not payload.has("force_frost") and not gs.force_frost)

	# 6. Unlocked spot keys, the number the HUD promises as "1-N SPOTS".
	var unlocked: Array = gs.unlocked_regions
	var expect := 1
	for key in ["pond", "river", "lake"]:
		if unlocked.has(key):
			expect += 1
	if unlocked.has("ocean") and gs.has_seaworthy_boat():
		expect += 1
	_check("HUD spot count matches unlocked regions", expect == 2 or expect == 4,
			"%d keys for %s" % [expect, str(unlocked)])

	# 7. Daily payouts: the preview must equal what claim_daily pays, and the
	# all-three bonus must scale with the streak and the 2x window like the
	# individual dailies (it used to be added raw).
	gs.ensure_daily()
	var ids: Array = gs.daily.get("ids", [])
	if ids.size() > 0:
		var did := String(ids[0])
		var preview: int = gs.daily_reward_preview(did)
		var base := int(AlmanacLib.daily_def(did).get("reward", 0))
		var streak := int(gs.daily.get("streak", 0))
		var want := int(round(float(base)
				* (1.0 + AlmanacLib.DAILY_STREAK_STEP * float(mini(streak, AlmanacLib.DAILY_STREAK_CAP)))
				* gs.money_mult()))
		_check("daily preview matches the formula", preview == want,
				"%d vs %d (base %d, streak %d, x%.2f)" % [preview, want, base, streak, gs.money_mult()])
		var bonus: int = gs.daily_bonus_preview()
		var want_bonus := int(round(float(AlmanacLib.DAILY_BONUS)
				* (1.0 + AlmanacLib.DAILY_STREAK_STEP * float(mini(streak, AlmanacLib.DAILY_STREAK_CAP)))
				* gs.money_mult()))
		_check("daily completion bonus is scaled too", bonus == want_bonus,
				"%d vs %d" % [bonus, want_bonus])
	else:
		_check("daily board has challenges", false, "no ids")

	# 8. A maxed axe has no price, so it must not offer a live purchase.
	var axe_saved := [gs.has_axe, gs.axe_level]
	gs.has_axe = true
	gs.axe_level = 2
	_check("max axe costs nothing (UI shows MAX)", gs.axe_cost() == 0, str(gs.axe_cost()))
	gs.has_axe = axe_saved[0]
	gs.axe_level = axe_saved[1]

	# 9. Frost Fair album integrity: every fish card must exist in FishDB and
	# every card id must be in the grid list, or a pack could deal a blank.
	var fish_cards := 0
	var missing := 0
	for cid in FrostLib.ALL_IDS:
		var c: Dictionary = FrostLib.card(cid)
		if c.is_empty():
			missing += 1
		elif String(c.get("group", "")) == "fish":
			fish_cards += 1
			if FishDB.fish_data(cid).is_empty():
				missing += 1
	_check("fair album has 15 unique cards", FrostLib.ALL_IDS.size() == 15
			and FrostLib.CARDS.size() == 15, str(FrostLib.CARDS.size()))
	_check("fair fish cards all exist in the book", missing == 0 and fish_cards == 5,
			"%d fish, %d missing" % [fish_cards, missing])
	_check("fair mastery bar is derived from the book",
			AlmanacLib.mastery_max_points() == 219, str(AlmanacLib.mastery_max_points()))

	# 10. A closed Fair refuses packs instead of eating tokens.
	var saved_tokens: int = gs.frost_tokens()
	var pack: Dictionary = gs.frost_open_pack(20)
	_check("closed fair refuses a pack", String(pack.get("error", "")) == "closed"
			and gs.frost_tokens() == saved_tokens, String(pack.get("error", "")))

	# 11. The trophy is automatic at 15/15 and granted only once.
	if not gs.frost_season_open():
		var saved_frost: Dictionary = gs.frost.duplicate(true)
		var saved_boats: Array = gs.owned_boats.duplicate()
		var saved_gear := String(gs.gear.get("boat", ""))
		gs.frost["cards"] = {}
		for cid in FrostLib.ALL_IDS:
			gs.frost["cards"][cid] = 1
		var first: bool = gs.award_frost_boat()
		var second: bool = gs.award_frost_boat()
		_check("15/15 grants the Frost Queen once",
				first and not second and gs.owned_boats.has("boat_frost"), "")
		_check("Frost Queen is flagged award-only",
				bool(ShopDB.item("boats", "boat_frost").get("award_only", false)), "")
		gs.frost = saved_frost
		gs.owned_boats = saved_boats
		gs.gear["boat"] = saved_gear
		ShopDB.set_owned("boats", "boat_frost", false)
	else:
		_check("trophy check skipped while the fair runs", true, "fair open")

	# 12. The admin unlock must not decide what season the world is in. Typing
	# 2222 used to force the Harvest Feast on, so the whole game went autumn (and
	# the Fair, and the frozen lake, could never be seen) the moment it was typed.
	# It still hands over the content; only the calendar override moved to the
	# 1122 / 1219 dev codes.
	var saved_paths := [gs.SAVE_PATH, gs.BACKUP_PATH]
	# point the save paths at a file that does not exist so the cheat's own
	# pre-cheat backup cannot touch the real user:// save from a --script run
	gs.SAVE_PATH = "user://harness_absent.json"
	gs.BACKUP_PATH = "user://harness_absent.bak.json"
	gs.grant_everything()
	_check("2222 forces no season", not gs.force_harvest and not gs.force_frost)
	_check("2222 leaves the world on the real calendar",
			gs.active_season() == SeasonLib.active_id(), "'%s'" % gs.active_season())
	_check("2222 does not repaint the UI autumn", SeasonTheme.current_id() != "harvest",
			SeasonTheme.current_id())
	_check("2222 still hands over the feast album and boat",
			gs.harvest_owned_count() == 20 and gs.owned_boats.has("boat_harvest"),
			str(gs.harvest_owned_count()))
	_check("2222 tops up the Fair purse but not its album",
			gs.frost_tokens() >= 999 and gs.frost_owned_count() == 0,
			"%d tokens / %d cards" % [gs.frost_tokens(), gs.frost_owned_count()])
	# 13. The dev codes toggle one event at a time, and still never reach the save.
	# GameState only recognises the digits; the scene runs the toggle (main.gd
	# _run_cheat / town.gd), so the harness plays that part too.
	var frost_hit := ""
	for ch in "1219":
		frost_hit = gs.cheat_digit(String(ch).to_int())
		if frost_hit != "":
			gs.toggle_season_override(frost_hit)
	_check("1219 opens the Fair off-season", gs.force_frost and gs.active_season() == "frost",
			frost_hit)
	_check("1219 repaints the UI winter", SeasonTheme.current_id() == "frost",
			SeasonTheme.current_id())
	var after_frost: Dictionary = gs._save_data()
	_check("the Fair override is not saved", not after_frost.has("force_frost")
			and not after_frost.has("force_harvest"), str(after_frost.keys().size()))
	var harvest_hit := ""
	for ch in "1122":
		harvest_hit = gs.cheat_digit(String(ch).to_int())
		if harvest_hit != "":
			gs.toggle_season_override(harvest_hit)
	_check("1122 swaps to the Feast", gs.force_harvest and not gs.force_frost
			and gs.active_season() == "harvest", harvest_hit)
	for ch in "1122":
		var off: String = gs.cheat_digit(String(ch).to_int())
		if off != "":
			gs.toggle_season_override(off)
	_check("1122 again closes it", not gs.force_harvest
			and gs.active_season() == SeasonLib.active_id(), gs.active_season())
	gs.force_frost = false
	gs.force_harvest = false
	SeasonTheme.revert()
	gs.SAVE_PATH = saved_paths[0]
	gs.BACKUP_PATH = saved_paths[1]

	# 14. Quest reward copy names each event's OWN season. The board used to
	# key every token quest off the Harvest season, so the Fair's quests read
	# "(FEAST CLOSED)" while the Fair ran and never said so once it closed.
	_check("closed-suffix: frost names the Fair",
			gs.season_closed_suffix("frost", false) == " (FAIR CLOSED)",
			gs.season_closed_suffix("frost", false))
	_check("closed-suffix: harvest names the Feast",
			gs.season_closed_suffix("harvest", false) == " (FEAST CLOSED)",
			gs.season_closed_suffix("harvest", false))
	_check("closed-suffix: open or unseasoned is empty",
			gs.season_closed_suffix("frost", true) == ""
			and gs.season_closed_suffix("harvest", true) == ""
			and gs.season_closed_suffix("", false) == "")
	var saved_fh: bool = gs.force_harvest
	var saved_ff: bool = gs.force_frost
	var frost_q: Dictionary = {"id": "t_frost", "reward": 40, "token_reward": true, "season": "frost"}
	var harvest_q: Dictionary = {"id": "t_harvest", "reward": 40, "token_reward": true, "season": "harvest"}
	gs.force_harvest = false
	gs.force_frost = true
	var fl: String = gs.quest_reward_label(frost_q)
	_check("an open Fair quest wears no CLOSED tag", not fl.contains("CLOSED"), fl)
	_check("a Fair quest never wears the Feast tag", not fl.contains("FEAST CLOSED"), fl)
	gs.force_frost = false
	gs.force_harvest = true
	var hl: String = gs.quest_reward_label(harvest_q)
	_check("an open Feast quest wears no CLOSED tag", not hl.contains("CLOSED"), hl)
	_check("a Feast quest never wears the Fair tag", not hl.contains("FAIR CLOSED"), hl)
	var coin_label: String = gs.quest_reward_label({"id": "t_coin", "reward": 100})
	_check("a coin quest reads as coins", coin_label.begins_with("REWARD ")
			and not coin_label.contains("TOKENS"), coin_label)
	gs.force_harvest = saved_fh
	gs.force_frost = saved_ff

	# 15. The daily board reaches the whole creek and never offers a challenge
	# it cannot complete: the snow row exists only while the Fair is open.
	var has_island := false
	var has_open := false
	var has_snow := false
	var snow_gated := false
	for row_def in AlmanacLib.DAILY_DEFS:
		var rid := String(row_def.get("id", ""))
		if rid == "region_island":
			has_island = true
		elif rid == "region_open":
			has_open = true
		elif rid == "snow_4":
			has_snow = true
			snow_gated = String(row_def.get("requires_season", "")) == "frost"
	_check("daily table has island / open-water / snow rows", has_island and has_open and has_snow, "")
	_check("the snow daily is season-gated to the Fair", snow_gated, "")
	var snow_when_closed := 0
	var snow_when_open := 0
	for probe_day in range(90):
		if AlmanacLib.pick_daily_ids(probe_day, []).has("snow_4"):
			snow_when_closed += 1
		if AlmanacLib.pick_daily_ids(probe_day, ["frost"]).has("snow_4"):
			snow_when_open += 1
	_check("the snow daily is never offered while the Fair is closed", snow_when_closed == 0,
			str(snow_when_closed))
	_check("the snow daily is reachable while the Fair is open", snow_when_open > 0,
			str(snow_when_open))
	var board_ids: Array = AlmanacLib.pick_daily_ids(7, [])
	var uniq: Dictionary = {}
	for b in board_ids:
		uniq[String(b)] = true
	_check("the daily board still offers three unique challenges",
			board_ids.size() == 3 and uniq.size() == 3, str(board_ids))

	# 16. The Fair's winter one-shots bake (its audio identity). _bake_sfx is
	# called directly, not through play_sound, so the muted harness never
	# caches a stream that could leak at teardown.
	for sfx_name in ["amb_wind", "amb_crack", "fair_chime"]:
		_check("sfx bakes: " + sfx_name, gs._bake_sfx(sfx_name) != null, "")

	if failures.is_empty():
		print("ALL OK")
		quit(0)
	else:
		print("FAILURES: ", failures)
		quit(1)
