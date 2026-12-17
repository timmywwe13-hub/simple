extends SceneTree

## Windowed playtest harness (v1.11.1; never exported - tests/* is excluded by
## every export preset). Boots the real main scene in a normal renderer, drives
## it with simulated keyboard input exactly like a player (start, type the
## cheat/dev codes, hold D, cast, switch spots, then Town), and writes numbered
## screenshots so each behaviour can be inspected instead of assumed.
##
##   godot --path . --script tests/playtest_ice.gd
##
## Needs a display, so it is not part of the headless CI check. Shots go to the
## OS temp folder (nothing is written inside the repo), and AUTO_SAVE is off so
## the player save under user:// is never touched. Exits 0 when every check
## passes, 1 on the first failure, 2 if the run wedges.

var SHOTS := ""

var game: Node2D
var log_lines: Array[String] = []
var failures := 0


func _init() -> void:
	root.title = "CCF Playtest"
	root.mode = Window.MODE_WINDOWED
	# CCF_SHOT_SIZE=440x390 re-runs the whole playtest at the smallest phone
	# layout QA cares about (the checks are all relative to view_size)
	var size_env := OS.get_environment("CCF_SHOT_SIZE")
	if size_env.count("x") == 1:
		var parts := size_env.split("x")
		if parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
			root.size = Vector2i(parts[0].to_int(), parts[1].to_int())
	else:
		root.size = Vector2i(1280, 800)
	root.visible = true
	SHOTS = OS.get_temp_dir().replace("\\", "/") + "/ccf_ice_playtest"
	DirAccess.make_dir_recursive_absolute(SHOTS)
	_boot()


func _boot() -> void:
	# autoloads are only attached after the first frame of a --script run
	await process_frame
	var gs := root.get_node("GameState")
	# never write the player's real save from a playtest
	gs.AUTO_SAVE = false
	gs.muted = true
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	_watchdog()
	_run(gs)


## A stuck harness must never leave a window open on the desktop.
func _watchdog() -> void:
	await create_timer(220.0).timeout
	print("FAIL  watchdog: the playtest never finished")
	quit(2)


func _frames(n: int) -> void:
	for i in range(n):
		await process_frame
		# a focus-out pause is an artefact of the harness window, not the game
		if game != null and game.state == 9:
			game._resume_game()


func _shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := "%s/%s.png" % [SHOTS, label]
	img.save_png(path)
	print("SHOT ", label, " -> ", path)


func _key(k: int, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.pressed = down
	Input.parse_input_event(ev)


func _tap(k: int, hold := 3) -> void:
	_key(k, true)
	await _frames(hold)
	_key(k, false)
	await _frames(hold)


func _hold(k: int, frames: int) -> void:
	_key(k, true)
	await _frames(frames)
	_key(k, false)
	await _frames(4)


func _type(digits: Array[int]) -> void:
	for d in digits:
		await _tap(d, 3)


func _check(label: String, ok: bool, detail := "") -> void:
	if ok:
		print("PASS  ", label, "  ", detail)
	else:
		print("FAIL  ", label, "  ", detail)
		failures += 1


func _state_name() -> String:
	match game.state:
		0: return "MENU"
		1: return "WORLD"
		2: return "CAST"
		3: return "BITE"
		4: return "REEL"
		5: return "CAUGHT"
		9: return "PAUSED"
		_: return "STATE_%d" % game.state


## Wait for the cast to resolve (hook it, hold the reel, close the catch card)
## so the next step starts from WORLD like a real player would.
func _finish_cast() -> void:
	# BITE starts the moment the bobber lands; the fish only bites after its
	# own delay, so wait for `hooked` (the strike window) rather than the state
	for i in range(700):
		if game.hooked or game.state != 3:
			break
		await _frames(1)
	if game.hooked:
		await _tap(KEY_SPACE, 2)
	for i in range(900):
		if game.state != 4:
			break
		_key(KEY_SPACE, true)
		await _frames(1)
	_key(KEY_SPACE, false)
	for i in range(600):
		if game.state == 5:
			await _tap(KEY_SPACE, 3)
		if game.state == 1:
			break
		await _frames(1)
	print("DIAG finish_cast ended in ", _state_name(), " hooked=", game.hooked)


func _run(gs) -> void:
	await _frames(30)
	if game.state == 9:
		game._resume_game()
	await _tap(KEY_ENTER, 3)
	await _frames(40)
	_check("start fishing reached the world", game.state == 1, _state_name())
	await _shot("01_before_cheat")
	print("DIAG season=", gs.active_season(), " theme=", SeasonTheme.current_id(),
			" region=", game.region, " bank_w=", game.bank_w, " water_line=", game.water_line,
			" fisher_x=", game.fisher_x)

	# --- 1. the admin code must NOT re-skin the world autumn ---------------
	await _type([KEY_2, KEY_2, KEY_2, KEY_2])
	await _frames(50)
	_check("2222 unlocks coins", gs.coins >= 999999, str(gs.coins))
	_check("2222 leaves the calendar alone", gs.active_season() == "", "season='%s'" % gs.active_season())
	_check("2222 forces no season", not gs.force_harvest and not gs.force_frost)
	_check("2222 keeps the default palette", SeasonTheme.current_id() == "default",
			SeasonTheme.current_id())
	_check("2222 still hands over the feast album", gs.harvest_owned_count() == 20
			and gs.harvest_season_open() == false,
			"album=%d open=%s" % [gs.harvest_owned_count(), gs.harvest_season_open()])
	_check("2222 tops up the Fair purse", gs.frost_tokens() >= 999, str(gs.frost_tokens()))
	_check("2222 does not persist overrides", not gs._save_data().has("force_harvest")
			and not gs._save_data().has("force_frost"))
	await _shot("02_after_2222")

	# the What's New screen must render the 1.11.1 notes (the in-game copy of
	# this fix) without the panel overflowing
	# loaded at runtime, not preloaded: changelog.gd touches the GameState
	# autoload, and a parse-time reference from a --script run compiles it
	# before autoloads exist (see the same note in offseason_check.gd)
	var clib = load("res://scripts/changelog.gd")
	_check("the build reports 1.11.1", String(clib.VERSION) == "1.11.1", String(clib.VERSION))
	game._on_updates()
	await _frames(20)
	await _shot("02b_whats_new")
	game.hide_all_ui()
	game.state = 1
	await _frames(10)

	# --- 2. the winter dev code freezes the water -------------------------
	await _type([KEY_1, KEY_2, KEY_1, KEY_9])
	await _frames(90)
	_check("1219 opens the Fair", gs.frost_season_open() and gs.active_season() == "frost")
	_check("1219 is session only", not gs._save_data().has("force_frost"))
	_check("1219 re-skins the UI", SeasonTheme.current_id() == "frost", SeasonTheme.current_id())
	_check("the lake/pond reads as frozen", game._ice_here(), "region=%s" % game.region)
	await _shot("03_frozen")
	# and the same sheet in daylight, so the winter palette is checked at both
	# ends of the clock
	game.day_time = 0.5
	await _frames(20)
	await _shot("03b_frozen_day")
	print("DIAG ice_y=", game._ice_y(), " water_line=", game.water_line,
			" bank_w=", game.bank_w, " walk_max=", game._walk_max_x(),
			" stand_y=", game._stand_y(), " bank_top=", game.bank_top)

	# --- 3. walk east onto the ice ---------------------------------------
	await _hold(KEY_D, 90)
	await _shot("04_walked_on_ice")
	print("DIAG after walk fisher_x=", game.fisher_x, " stand_y=", game._stand_y(),
			" bank_top=", game.bank_top, " ice_y=", game._ice_y(), " on_ice=", game.on_ice)
	_check("the fisher walked past the end of the bank",
			game.fisher_x > game.bank_w + 40.0, "fisher_x=%.1f bank_w=%.1f" % [game.fisher_x, game.bank_w])
	_check("the feet dropped onto the ice surface",
			absf(game._stand_y() - game._ice_y()) < 2.0, "stand_y=%.1f ice_y=%.1f" % [game._stand_y(), game._ice_y()])
	_check("on_ice notice fired", game.on_ice)

	# --- 4. cast through a hole while standing on the ice ----------------
	await _tap(KEY_SPACE, 3)
	await _frames(60)
	_check("cast started from the ice", game.state in [2, 3], _state_name())
	await _shot("05_cast_on_ice")
	print("DIAG bobber=", game.bobber_pos, " water_line=", game.water_line)
	await _finish_cast()
	_check("the catch resolved back to the world", game.state == 1, _state_name())
	# --- 5. the boat is hauled out on a frozen spot ---------------------
	await _tap(KEY_B, 3)
	await _frames(20)
	_check("boarding is refused on ice", not game.in_boat, game.msg_text)
	await _shot("06_boat_refused")

	# --- 6. the lake, the spot the player asked about -------------------
	await _tap(KEY_3, 4)
	await _frames(80)
	if game.region == "lake":
		_check("the lake freezes", game._ice_here(), "region=%s" % game.region)
		_check("the lake banner reads frozen", "FROZEN" in game.arrival_sub, game.arrival_sub)
		await _hold(KEY_D, 90)
		await _shot("07_lake_ice_walk")
		_check("walkable on the lake", game.fisher_x > game.bank_w + 30.0,
				"fisher_x=%.1f bank_w=%.1f" % [game.fisher_x, game.bank_w])
		_check("the lake feet are on the ice", absf(game._stand_y() - game._ice_y()) < 2.0,
				"stand_y=%.1f ice_y=%.1f" % [game._stand_y(), game._ice_y()])
	else:
		_check("lake spot reachable", false, "region=" + game.region)

	# --- 7. melt it back -----------------------------------------------
	await _type([KEY_1, KEY_2, KEY_1, KEY_9])
	await _frames(90)
	_check("1219 again closes the Fair", not gs.frost_season_open(), gs.active_season())
	_check("the water is open again", not game._ice_here())
	_check("the palette reverted", SeasonTheme.current_id() == "default", SeasonTheme.current_id())
	_check("the fisher is back within the bank",
			game.fisher_x <= game.bank_w - 39.0, "fisher_x=%.1f bank_w=%.1f" % [game.fisher_x, game.bank_w])
	_check("the feet are back on the bank", absf(game._stand_y() - game.bank_top) < 0.5,
			"stand_y=%.1f bank_top=%.1f" % [game._stand_y(), game.bank_top])
	await _tap(KEY_B, 3)
	await _frames(30)
	_check("the boat boards again once open", game.in_boat, game.msg_text)
	await _tap(KEY_B, 3)
	await _frames(20)
	await _shot("08_melted")

	# --- 8. the autumn dev code still works ----------------------------
	await _type([KEY_1, KEY_1, KEY_2, KEY_2])
	await _frames(90)
	_check("1122 opens the Feast", gs.harvest_season_open() and SeasonTheme.current_id() == "harvest")
	_check("the Fair is not forced too", not gs.force_frost)
	await _shot("09_harvest")
	_check("harvest does not freeze", not game._ice_here())
	await _type([KEY_1, KEY_1, KEY_2, KEY_2])
	await _frames(60)
	_check("1122 again closes the Feast", not gs.harvest_season_open())

	print("FAILURES=", failures)
	await _shot("10_final")

	# --- 9. Town: the same dev code must re-dress the market ------------
	game.queue_free()
	game = null
	await _frames(6)
	var town = load("res://town.tscn").instantiate()
	root.add_child(town)
	await _frames(60)
	await _type([KEY_1, KEY_2, KEY_1, KEY_9])
	await _frames(80)
	_check("town honours the Fair code", gs.frost_season_open()
			and SeasonTheme.current_id() == "frost", SeasonTheme.current_id())
	if town != null and is_instance_valid(town):
		_check("town toast confirms the override", "FROST FAIR" in String(town.toast_text),
				String(town.toast_text))
	await _shot("11_town_fair")
	await _type([KEY_1, KEY_2, KEY_1, KEY_9])
	await _frames(60)
	_check("town can close it again", not gs.frost_season_open())
	print("FAILURES=", failures)
	quit(0 if failures == 0 else 1)
