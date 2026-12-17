class_name FrostFair
extends Interactable

## The Frost Fair board (v1.11).
##
## The Fair reuses the Harvest Table's town stall (same node, same slot) and
## its own overlay rather than bolting a second mode onto the Feast board:
## the two events have different albums, different copy and different prize
## hulls, and keeping the boards apart means a Fair bug can never lock a
## player out of their Harvest trophy.

const Cards := preload("res://scripts/frost_cards.gd")


func art_height() -> float:
	return 160.0


func prompt_label() -> String:
	return "FROST FAIR"


func interact() -> void:
	if town == null:
		return
	var b := open_board(town.ui_layer, func() -> void:
		if is_instance_valid(town):
			town.close_panel()
	, func() -> void:
		if is_instance_valid(town):
			# Register the calendar as the active panel so the player stays
			# frozen in place; open_panel() also frees the Fair board.
			var cal := SeasonCalendar.open_calendar(town.ui_layer, town.close_panel)
			town.open_panel(cal)
	)
	town.open_panel(b)


static func open_board(layer: Node, on_close := Callable(),
		on_calendar := Callable()) -> Control:
	var b := Board.new()
	b.on_close = on_close
	b.on_calendar = on_calendar
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(b)
	return b


## Board scale for a viewport, shared with the layout test so the 640x360
## case is checked against the same numbers the game uses.
static func fit_scale(vp: Vector2, card := Vector2(900.0, 560.0)) -> float:
	return clampf(minf((vp.x - 20.0) / card.x, (vp.y - 20.0) / card.y), 0.42, 1.0)


## ---------------------------------------------------------------------------
## The board overlay
## ---------------------------------------------------------------------------
class Board extends Control:
	const CARD_W := 900.0
	const CARD_H := 560.0
	const COLS := 5

	var on_close: Callable
	var on_calendar: Callable
	var tab := "fair"
	var card: Control
	var content: Control
	var selected_card := ""
	var hovered_card := ""
	var status_text := ""
	var reveal: Dictionary = {}
	var reveal_t := 0.0
	var reveal_overlay: Control
	var award_overlay: Control
	var award_t := 0.0
	var album_art: Control
	var album_name: Label
	var album_rarity: Label
	var album_desc: Label
	var album_group: Label
	var donate_list: ItemList

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		selected_card = String(Cards.ALL_IDS[0])
		# Off-season the Fair is read-only, so open on the album (or the
		# trophy, if it was won) instead of a locked pack screen. The chime
		# is for the live Fair only - the archive stays quiet (v1.12).
		if not GameState.frost_season_open():
			tab = "trophy" if bool(GameState.frost.get("boat_claimed", false)) else "album"
		else:
			GameState.play_sound("fair_chime")
		_build()

	func _process(dt: float) -> void:
		if not reveal.is_empty():
			reveal_t = 1.0 if GameState.reduce_motion() else minf(1.0, reveal_t + dt * 1.35)
			if is_instance_valid(reveal_overlay):
				reveal_overlay.queue_redraw()
		if is_instance_valid(award_overlay):
			award_t = 1.0 if GameState.reduce_motion() else minf(1.0, award_t + dt * 2.2)
			award_overlay.queue_redraw()

	## ESC backs out one step (award -> reveal -> board), never dumping the
	## player out mid-animation.
	func handle_escape() -> bool:
		if is_instance_valid(award_overlay):
			_close_award()
			return true
		if is_instance_valid(reveal_overlay):
			_close_reveal()
			return true
		# Base board: ESC closes it, mirroring the CLOSE button, so touch and
		# keyboard players leave the Fair the same way.
		if is_instance_valid(self):
			_close()
		return true

	func _close() -> void:
		if on_close.is_valid():
			on_close.call()
		if is_instance_valid(self):
			queue_free()

	func _clear(node: Node) -> void:
		for c in node.get_children():
			node.remove_child(c)
			c.queue_free()

	func _build() -> void:
		reveal_overlay = null
		award_overlay = null
		_clear(self)
		var dim := ColorRect.new()
		var dc := UILib.DIM
		dc.a = 0.80
		dim.color = dc
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(dim)
		card = Control.new()
		card.size = Vector2(CARD_W, CARD_H)
		add_child(card)
		var vp := get_viewport_rect().size
		var sc := FrostFair.fit_scale(vp)
		card.scale = Vector2(sc, sc)
		card.position = (vp - Vector2(CARD_W, CARD_H) * sc) * 0.5
		var bg := Panel.new()
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.add_theme_stylebox_override("panel", UILib.sfx_bg())
		card.add_child(bg)
		# A single cold rule instead of the Feast's wheat band, so the two
		# boards are recognisably different places at a glance.
		var rule := ColorRect.new()
		rule.color = Color("#9ccfe0")
		rule.position = Vector2(14.0, 3.0)
		rule.size = Vector2(CARD_W - 28.0, 1.0)
		card.add_child(rule)
		TownUI.leaf_sprigs(card, Vector2(CARD_W, CARD_H))
		var ribbon_text := "THE FROST FAIR" if GameState.frost_season_open() \
				else "FROST FAIR ARCHIVE"
		TownUI.ribbon(card, ribbon_text, Vector2(18.0, 10.0), 400.0, 42.0)
		var tok := UILib.label(card, "TOKENS %d" % GameState.frost_tokens(), 20,
				UILib.GOLD, true, HORIZONTAL_ALIGNMENT_RIGHT)
		tok.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		tok.offset_left = -330.0
		tok.offset_right = -24.0
		tok.offset_top = 18.0
		tok.offset_bottom = 48.0
		var tabs := HBoxContainer.new()
		tabs.position = Vector2(20.0, 60.0)
		tabs.add_theme_constant_override("separation", 8)
		card.add_child(tabs)
		var closed := not GameState.frost_season_open()
		_add_tab(tabs, "ALBUM" if closed else "FAIR", "album" if closed else "fair")
		_add_tab(tabs, "FAIR" if closed else "ALBUM", "fair" if closed else "album")
		if bool(GameState.frost.get("boat_claimed", false)):
			_add_tab(tabs, "TROPHY", "trophy")
		if on_calendar.is_valid():
			var cal := UILib.button(card, "CALENDAR", func() -> void:
				var cb := on_calendar
				if is_instance_valid(self):
					queue_free()
				if cb.is_valid():
					cb.call()
			, 13, UILib.PANEL_LIGHT, UILib.BUTTON_HOVER, UILib.BUTTON_PRESS,
					UILib.CREAM, Vector2(110.0, 34.0))
			cal.position = Vector2(CARD_W - 424.0, 60.0)
		var close := UILib.button(card, "CLOSE", _close, 15, UILib.PANEL_LIGHT,
				UILib.BUTTON_HOVER, UILib.BUTTON_PRESS, UILib.CREAM, Vector2(110.0, 36.0))
		close.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		close.offset_left = -130.0
		close.offset_right = -20.0
		close.offset_top = -50.0
		close.offset_bottom = -14.0
		content = Control.new()
		content.position = Vector2(20.0, 104.0)
		content.size = Vector2(CARD_W - 40.0, CARD_H - 104.0 - 60.0)
		card.add_child(content)
		match tab:
			"fair": _build_fair()
			"album": _build_album()
			"trophy": _build_trophy()
			"donate": _build_donate()

	func _add_tab(parent: Control, text: String, id: String) -> void:
		var active := tab == id
		var b := UILib.button(parent, text, _set_tab.bind(id), 14,
				UILib.GOLD if active else UILib.PANEL_LIGHT,
				UILib.BUTTON_HOVER, UILib.BUTTON_PRESS,
				UILib.INK if active else UILib.CREAM, Vector2(128.0, 34.0))
		b.custom_minimum_size = Vector2(128.0, 34.0)

	func _set_tab(id: String) -> void:
		tab = id
		status_text = ""
		GameState.play_sound("ui")
		_build()

	func _lab(parent: Control, text: String, size: int, color: Color,
			pos: Vector2, width := -1.0) -> Label:
		var l := UILib.label(parent, text, size, color, true, HORIZONTAL_ALIGNMENT_LEFT)
		l.position = pos
		if width > 0.0:
			l.size = Vector2(width, float(size) + 8.0)
		return l

	func _bar(parent: Control, pos: Vector2, size: Vector2, filled: int, total: int,
			markers: bool) -> void:
		var bar := Control.new()
		bar.position = pos
		bar.size = size
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(bar)
		bar.draw.connect(func() -> void:
			var trough := Rect2(2.0, size.y * 0.25, size.x - 4.0, size.y * 0.5)
			bar.draw_rect(trough, UILib.HUSK)
			var f := clampf(float(filled) / float(maxi(1, total)), 0.0, 1.0)
			bar.draw_rect(Rect2(trough.position, Vector2(trough.size.x * f, trough.size.y)),
					Color("#9ccfe0"))
			if markers:
				for i in range(5, total + 1, 5):
					var x := trough.position.x + trough.size.x * float(i) / float(total)
					bar.draw_rect(Rect2(x - 2.0, trough.position.y - 3.0, 4.0,
							trough.size.y + 6.0), Color("#e8f6ff"))
			bar.draw_colored_polygon(PackedVector2Array([
				Vector2(trough.end.x + 1.0, trough.position.y + 1.0),
				Vector2(trough.end.x + 8.0, trough.position.y + trough.size.y * 0.5),
				Vector2(trough.end.x + 1.0, trough.end.y - 1.0)]), Color("#cfe8f4"))
		)

	func _build_fair() -> void:
		var closed := not GameState.frost_season_open()
		var deadline_c := UILib.EMBER if GameState.frost_final_days() else UILib.GOLD
		if closed:
			deadline_c = UILib.FAINT
		_lab(content, GameState.frost_deadline_text(), 16, deadline_c, Vector2(0.0, 0.0), 520.0)
		var stage := GameState.frost_stage()
		_lab(content, "THE LANTERN ICE - STAGE %d / %d" % [stage, GameState.FROST_STAGES.size()],
				22, UILib.CREAM, Vector2(0.0, 28.0))
		_lab(content, "DONATED %d FISH" % int(GameState.frost.get("donated", 0)), 14,
				UILib.SUBTEXT, Vector2(520.0, 32.0), 300.0)
		var next := GameState.frost_next_stage_donation()
		var stage_txt := "NEXT STAGE AT %d DONATIONS" % next
		if next < 0:
			stage_txt = "FULL FAIR - DONATIONS STILL PAY TOKENS"
		_lab(content, stage_txt, 13, UILib.WHEAT, Vector2(520.0, 50.0), 320.0)
		_bar(content, Vector2(0.0, 66.0), Vector2(820.0, 18.0),
				int(GameState.frost.get("donated", 0)),
				int(GameState.FROST_STAGES[GameState.FROST_STAGES.size() - 1]), false)
		if closed:
			_lab(content, "The Fair has closed for the season - the ice keeps its record. Packs return on %s."
					% GameState.frost_returns_text(), 13, UILib.SUBTEXT, Vector2(0.0, 94.0), 820.0)
		else:
			_lab(content, "One free pack every Fair day, or 20 tokens each. Packs open immediately - nothing can sit unopened when the ice melts.",
					13, UILib.SUBTEXT, Vector2(0.0, 94.0), 820.0)
		var free_ok := GameState.frost_free_pack_available() and not closed
		var free_label := "FREE PACK"
		if closed:
			free_label = "FAIR CLOSED"
		elif not free_ok:
			free_label = "FREE PACK USED"
		var free_b := UILib.button(content, free_label, _on_free_pack, 16,
				UILib.LEAF, UILib.LEAF.lightened(0.12), UILib.LEAF.darkened(0.25),
				UILib.CREAM, Vector2(190.0, 46.0))
		free_b.position = Vector2(0.0, 132.0)
		free_b.disabled = not free_ok
		var buy_label := "OPEN PACK - %d TOKENS" % GameState.FROST_PACK_COST
		if closed:
			buy_label = "PACKS CLOSED"
		var buy_b := UILib.button(content, buy_label, _on_buy_pack, 16,
				Color("#5f8fa8"), Color("#7fa8bc"), Color("#3f6a80"),
				UILib.CREAM, Vector2(300.0, 46.0))
		buy_b.position = Vector2(202.0, 132.0)
		buy_b.disabled = closed or GameState.frost_tokens() < GameState.FROST_PACK_COST
		var donate_b := UILib.button(content, "DONATE A FISH", _on_donate_tab, 16,
				UILib.PANEL_LIGHT, UILib.BUTTON_HOVER, UILib.BUTTON_PRESS,
				UILib.CREAM, Vector2(200.0, 46.0))
		donate_b.position = Vector2(514.0, 132.0)
		donate_b.disabled = closed or GameState.inventory.is_empty()
		_lab(content, "ODDS PER CARD - COMMON 55%  UNCOMMON 28%  RARE 13%  EPIC 3.5%  LEGENDARY 0.5%",
				13, UILib.WHEAT, Vector2(0.0, 192.0), 820.0)
		_lab(content, "ALBUM %d / %d   -   SPARES %d   -   PACKS OPENED %d" % [
				GameState.frost_owned_count(), Cards.ALL_IDS.size(),
				GameState.frost_spares_count(), int(GameState.frost.get("packs_opened", 0))],
				15, UILib.CREAM, Vector2(0.0, 218.0), 820.0)
		if bool(GameState.frost.get("completed", false)):
			_lab(content, "ALBUM COMPLETE - THE FROST QUEEN IS IN YOUR FLEET. THE TROPHY TAB HAS HER PLAQUE.",
					14, UILib.GOLD, Vector2(0.0, 246.0), 820.0)
		elif GameState.frost_cards_left() == 1:
			_lab(content, "ONE CARD LEFT - A PACK IS GUARANTEED TO FINISH THE SET.",
					14, UILib.GOLD, Vector2(0.0, 246.0), 820.0)
		if closed:
			_lab(content, "THE FAIR IS CLOSED UNTIL %s." % GameState.frost_returns_text(),
					14, UILib.EMBER, Vector2(0.0, 276.0), 820.0)
		if status_text != "":
			_lab(content, status_text, 14, UILib.GOLD, Vector2(0.0, 306.0), 820.0)

	func _on_free_pack() -> void:
		_open_reveal(GameState.frost_claim_free_pack())

	func _on_buy_pack() -> void:
		_open_reveal(GameState.frost_buy_pack())

	func _on_donate_tab() -> void:
		tab = "donate"
		_build()

	func _build_donate() -> void:
		var closed := not GameState.frost_season_open()
		_lab(content, "LAY A FISH ON THE ICE", 22, UILib.CREAM, Vector2(0.0, 0.0))
		var hint := "Every donation pays tokens and lights another lantern. Stage %d hands out a bonus pack and %d tokens." \
				% [GameState.FROST_STAGES.size(), GameState.FROST_STAGE_BONUS]
		if GameState.frost_stage() >= GameState.FROST_STAGES.size():
			hint = "THE ICE IS FULL - DONATIONS STILL PAY TOKENS, SO THE ALBUM IS NEVER STRANDED."
		_lab(content, hint, 13, UILib.SUBTEXT, Vector2(0.0, 30.0), 820.0)
		donate_list = ItemList.new()
		donate_list.position = Vector2(0.0, 58.0)
		donate_list.size = Vector2(500.0, 210.0)
		donate_list.add_theme_font_size_override("font_size", 14)
		content.add_child(donate_list)
		UILib.style_item_list(donate_list)
		if GameState.inventory.is_empty():
			donate_list.add_item("BUCKET EMPTY - CATCH SOMETHING FIRST")
			donate_list.set_item_disabled(0, true)
		else:
			for i in range(GameState.inventory.size()):
				var item: Dictionary = GameState.inventory[i]
				var fid := String(item.get("fish_id", ""))
				var tok := GameState.frost_donation_tokens(fid, float(item.get("weight", 0.0)))
				donate_list.add_item("%s  %.2f KG  -  %d TOKENS" % [
						String(FishDB.fish_data(fid).get("name", fid)),
						float(item.get("weight", 0.0)), tok])
				donate_list.set_item_custom_fg_color(i,
						GameTheme.get_rarity_color(String(FishDB.fish_data(fid).get("rarity", "Common"))))
		var donate := UILib.button(content, "DONATE SELECTED", _on_donate_selected, 16,
				Color("#5f8fa8"), Color("#7fa8bc"), Color("#3f6a80"),
				UILib.CREAM, Vector2(200.0, 46.0))
		donate.position = Vector2(520.0, 58.0)
		donate.disabled = closed or GameState.inventory.is_empty()
		var back := UILib.button(content, "BACK TO FAIR", _set_tab.bind("fair"), 16,
				UILib.PANEL_LIGHT, UILib.BUTTON_HOVER, UILib.BUTTON_PRESS,
				UILib.CREAM, Vector2(200.0, 46.0))
		back.position = Vector2(520.0, 114.0)
		if status_text != "":
			_lab(content, status_text, 14, UILib.GOLD, Vector2(520.0, 178.0), 300.0)

	func _on_donate_selected() -> void:
		if donate_list == null:
			return
		var sel := donate_list.get_selected_items()
		if sel.is_empty():
			status_text = "SELECT A FISH FIRST."
			_build()
			return
		var res := GameState.donate_to_frost(int(sel[0]))
		if not bool(res.get("ok", false)):
			status_text = "CAN'T DONATE THAT RIGHT NOW."
			GameState.play_sound("buzz")
			_build()
			return
		status_text = "DONATED FOR %d TOKENS - STAGE %d" % [int(res.get("tokens", 0)),
				int(res.get("stage", 0))]
		if int(res.get("stage_bonus", 0)) > 0:
			status_text += "  +%d FOR THE FULL ICE" % int(res.get("stage_bonus", 0))
		GameState.play_sound("bell")
		if bool(res.get("bonus_pack", false)):
			var pack := GameState.frost_open_pack(0)
			pack["stage_bonus"] = int(res.get("stage_bonus", 0))
			tab = "fair"
			_build()
			_open_reveal(pack)
			return
		_build()

	func _build_album() -> void:
		var closed := not GameState.frost_season_open()
		_lab(content, "ALBUM %d / %d" % [GameState.frost_owned_count(), Cards.ALL_IDS.size()],
				22, UILib.CREAM, Vector2(0.0, 0.0))
		var spares := UILib.pill(content, "SPARES %d" % GameState.frost_spares_count(),
				Color("#5f8fa8"), 13, UILib.CREAM)
		spares.position = Vector2(180.0, 4.0)
		spares.size = Vector2(110.0, 24.0)
		var pill_c := UILib.PUMPKIN
		if closed:
			pill_c = UILib.FAINT
		elif GameState.frost_final_days():
			pill_c = UILib.EMBER
		var deadline_pill := UILib.pill(content, GameState.frost_deadline_text(), pill_c, 13,
				UILib.CREAM)
		deadline_pill.position = Vector2(300.0, 4.0)
		deadline_pill.size = Vector2(230.0, 24.0)
		_bar(content, Vector2(0.0, 30.0), Vector2(820.0, 16.0),
				GameState.frost_owned_count(), Cards.ALL_IDS.size(), true)
		var grid := GridContainer.new()
		grid.columns = COLS
		grid.position = Vector2(0.0, 58.0)
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		content.add_child(grid)
		for i in range(Cards.ALL_IDS.size()):
			var cid := String(Cards.ALL_IDS[i])
			var slot := Control.new()
			slot.custom_minimum_size = Vector2(64.0, 78.0)
			slot.size = Vector2(64.0, 78.0)
			slot.mouse_filter = Control.MOUSE_FILTER_STOP
			slot.tooltip_text = String(Cards.card(cid).get("name", cid))
			grid.add_child(slot)
			slot.draw.connect(func() -> void:
				var owned := GameState.frost_has_card(cid)
				Cards.draw_card(slot, Rect2(Vector2.ZERO, slot.size), Cards.card(cid),
						owned, false, hovered_card == cid,
						"" if GameState.frost_season_open() else GameState.frost_returns_text())
			)
			slot.mouse_entered.connect(func() -> void:
				hovered_card = cid
				selected_card = cid
				_update_album_detail()
				slot.queue_redraw()
			)
			slot.mouse_exited.connect(func() -> void:
				if hovered_card == cid:
					hovered_card = ""
				slot.queue_redraw()
			)
			slot.gui_input.connect(func(ev: InputEvent) -> void:
				var mb := ev as InputEventMouseButton
				if mb != null and mb.pressed:
					selected_card = cid
					_update_album_detail()
					GameState.play_sound("ui")
			)
		var detail := Control.new()
		detail.position = Vector2(370.0, 58.0)
		detail.size = Vector2(450.0, 290.0)
		content.add_child(detail)
		album_art = Control.new()
		album_art.position = Vector2(0.0, 0.0)
		album_art.size = Vector2(150.0, 210.0)
		album_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		detail.add_child(album_art)
		album_art.draw.connect(func() -> void:
			Cards.draw_card(album_art, Rect2(Vector2.ZERO, album_art.size),
					Cards.card(selected_card), GameState.frost_has_card(selected_card),
					false, false, "" if GameState.frost_season_open()
					else GameState.frost_returns_text())
		)
		album_name = _lab(detail, "", 20, UILib.CREAM, Vector2(164.0, 0.0), 286.0)
		album_rarity = _lab(detail, "", 13, UILib.GOLD, Vector2(164.0, 30.0), 286.0)
		album_group = _lab(detail, "", 12, UILib.SUBTEXT, Vector2(164.0, 52.0), 286.0)
		album_desc = _lab(detail, "", 13, UILib.SUBTEXT, Vector2(164.0, 76.0), 286.0)
		album_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		album_desc.size = Vector2(286.0, 120.0)
		album_desc.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		if bool(GameState.frost.get("boat_claimed", false)):
			_lab(detail, "TROPHY - THE FROST QUEEN", 13, UILib.GOLD,
					Vector2(164.0, 210.0), 286.0)
		_update_album_detail()

	func _update_album_detail() -> void:
		if album_name == null:
			return
		var owned := GameState.frost_has_card(selected_card)
		var d := Cards.card(selected_card)
		var rarity := String(d.get("rarity", "Common"))
		if owned:
			album_name.text = String(d.get("name", selected_card)).to_upper()
			album_rarity.text = rarity.to_upper()
			album_rarity.add_theme_color_override("font_color",
					GameTheme.get_rarity_color(rarity))
			album_group.text = Cards.group_label(selected_card)
			if String(d.get("group", "")) == "fish":
				album_desc.text = String(FishDB.fish_data(selected_card).get("desc",
						"A Frost Fair collectible."))
			else:
				album_desc.text = "A Frost Fair collectible card."
		else:
			album_name.text = "???"
			album_rarity.text = rarity.to_upper()
			album_rarity.add_theme_color_override("font_color", UILib.FAINT)
			album_group.text = Cards.group_label(selected_card)
			if not GameState.frost_season_open():
				album_desc.text = "Not collected yet. Packs are closed until %s." \
						% GameState.frost_returns_text()
			else:
				album_desc.text = "Not collected yet. Open a pack for a guaranteed new card."
		if album_art != null:
			album_art.queue_redraw()

	func _build_trophy() -> void:
		var art := Control.new()
		art.position = Vector2(220.0, 0.0)
		art.size = Vector2(380.0, 260.0)
		content.add_child(art)
		art.draw.connect(func() -> void:
			Cards.draw_trophy(art, Rect2(Vector2.ZERO, art.size), GameState.frost_year())
		)
		_lab(content, "THE FROST QUEEN", 24, UILib.GOLD, Vector2(0.0, 276.0), 820.0)
		var trophy_desc := _lab(content,
				"Awarded automatically at %d / %d cards.\nThe Fair's flagship: speed 250, value +40%%, open-water rare bites +30%%, and a warm cabin at night.\nSaved as a normal owned boat, so she is sailable from any dock."
				% [Cards.ALL_IDS.size(), Cards.ALL_IDS.size()],
				14, UILib.SUBTEXT, Vector2(0.0, 306.0), 820.0)
		trophy_desc.size = Vector2(820.0, 72.0)
		trophy_desc.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	func _open_reveal(res: Dictionary) -> void:
		if String(res.get("error", "")) == "closed":
			status_text = "PACKS ARE CLOSED UNTIL %s." % GameState.frost_returns_text()
			tab = "fair"
			_build()
			return
		if String(res.get("error", "")) == "tokens":
			status_text = "NOT ENOUGH TOKENS - YOU NEED %d." % GameState.FROST_PACK_COST
			GameState.play_sound("buzz")
			_build()
			return
		if String(res.get("error", "")) == "daily_used":
			status_text = "THE FREE PACK IS ALREADY CLAIMED TODAY."
			_build()
			return
		reveal = res
		reveal_t = 1.0 if GameState.reduce_motion() else 0.0
		status_text = ""
		_build_reveal()

	func _build_reveal() -> void:
		if is_instance_valid(reveal_overlay):
			reveal_overlay.queue_free()
		reveal_overlay = Control.new()
		reveal_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		reveal_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
		card.add_child(reveal_overlay)
		reveal_overlay.gui_input.connect(func(ev: InputEvent) -> void:
			var mb := ev as InputEventMouseButton
			if mb != null and mb.pressed:
				_close_reveal()
		)
		reveal_overlay.draw.connect(func() -> void:
			_draw_reveal()
		)
		# The Fair's own chime, not the Feast's leaf rustle this panel was
		# modelled on (v1.12).
		GameState.play_sound("fair_chime")

	func _draw_reveal() -> void:
		var o := reveal_overlay
		if o == null:
			return
		o.draw_rect(Rect2(Vector2.ZERO, Vector2(CARD_W, CARD_H)), Color(UILib.DIM, 0.88))
		PixFont.draw_text_centered(o, CARD_W * 0.5, 46.0, "THE PACK OPENS", UILib.GOLD, 4, 1)
		var cards: Array = reveal.get("cards", [])
		var cw := 170.0
		var ch := 238.0
		var gap := 26.0
		var total := float(cards.size()) * cw + float(maxi(0, cards.size() - 1)) * gap
		var x0 := (CARD_W - total) * 0.5
		var new_ids: Array = reveal.get("new_ids", [])
		for i in range(cards.size()):
			var data: Dictionary = cards[i]
			var t := clampf(reveal_t * 1.55 - float(i) * 0.18, 0.0, 1.0)
			var flip := 1.0
			if not GameState.reduce_motion():
				flip = maxf(0.03, absf(cos((1.0 - t) * PI * 0.5)))
			var pos := Vector2(x0 + float(i) * (cw + gap) + (1.0 - flip) * cw * 0.5, 128.0)
			var r := Rect2(pos, Vector2(maxf(4.0, cw * flip), ch))
			if flip > 0.40:
				var rc := GameTheme.get_rarity_color(String(data.get("rarity", "Common")))
				rc.a = 0.20 * flip
				o.draw_circle(r.get_center(), cw * 0.62, rc)
			if flip > 0.08:
				Cards.draw_card(o, r, data, true, new_ids.has(String(data.get("id", ""))),
						false, "")
			else:
				o.draw_rect(r, UILib.PAPER)
		if reveal_t >= 1.0:
			var gains: Array[String] = []
			if int(reveal.get("stage_bonus", 0)) > 0:
				gains.append("+%d TOKENS FOR THE FULL ICE" % int(reveal.get("stage_bonus", 0)))
			if int(reveal.get("refund", 0)) > 0:
				gains.append("+%d TOKENS FROM SPARES" % int(reveal.get("refund", 0)))
			var line := "CLICK TO CONTINUE"
			if not gains.is_empty():
				line = "   -   ".join(PackedStringArray(gains)) + "   -   CLICK TO CONTINUE"
			PixFont.draw_text_centered(o, CARD_W * 0.5, CARD_H - 54.0, line, UILib.CREAM, 2, 1)
		if bool(reveal.get("completed", false)):
			PixFont.draw_text_centered(o, CARD_W * 0.5, CARD_H - 84.0,
					"ALBUM COMPLETE!", UILib.GOLD, 3, 1)

	func _close_reveal() -> void:
		var awarded := bool(reveal.get("awarded", false))
		reveal = {}
		reveal_t = 0.0
		reveal_overlay = null
		_build()
		if awarded:
			_show_award()

	func _show_award() -> void:
		award_t = 1.0 if GameState.reduce_motion() else 0.0
		award_overlay = Control.new()
		award_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		award_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
		card.add_child(award_overlay)
		var go := UILib.button(award_overlay, "SET SAIL", _close_award, 18,
				UILib.LEAF, UILib.LEAF.lightened(0.12), UILib.LEAF.darkened(0.25),
				UILib.CREAM, Vector2(220.0, 48.0))
		go.set_anchors_preset(Control.PRESET_CENTER)
		go.offset_left = -110.0
		go.offset_top = 200.0
		go.offset_right = 110.0
		go.offset_bottom = 248.0
		award_overlay.draw.connect(func() -> void:
			award_overlay.draw_rect(Rect2(Vector2.ZERO, Vector2(CARD_W, CARD_H)),
					Color(UILib.DIM, 0.90))
			var slide := (1.0 - award_t) * 60.0
			var r := Rect2((CARD_W - 420.0) * 0.5, 60.0 + slide, 420.0, 280.0)
			Cards.draw_trophy(award_overlay, r, GameState.frost_year())
			PixFont.draw_text_centered(award_overlay, CARD_W * 0.5, 24.0 + slide,
					"%d / %d - THE ALBUM IS COMPLETE" % [Cards.ALL_IDS.size(), Cards.ALL_IDS.size()],
					UILib.GOLD, 3, 1)
			PixFont.draw_text_centered(award_overlay, CARD_W * 0.5, 362.0,
					"THE FROST QUEEN JOINS YOUR FLEET", UILib.CREAM, 2, 1)
			PixFont.draw_text_centered(award_overlay, CARD_W * 0.5, 388.0,
					"SPEED 250   VALUE +40%   OPEN-WATER RARE +30%", UILib.WHEAT, 2, 1)
		)
		GameState.play_sound("fanfare")

	func _close_award() -> void:
		if is_instance_valid(award_overlay):
			award_overlay.queue_free()
		award_overlay = null
		_build()
