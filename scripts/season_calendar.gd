class_name SeasonCalendar
extends Control

## The season calendar (v1.11).
##
## One screen that answers the three questions the old UI could not: what is
## running now, when does it close, and when does the next one open. It lists
## every row in SeasonDB.ORDER, so adding a third event later is a data change
## rather than another hand-built panel.
##
## Reachable from the main menu's season row and from either event board, so a
## player who only ever opens the Fair can still see when the Feast returns.

const SeasonLib := preload("res://scripts/season_db.gd")
const FrostLib := preload("res://scripts/frost_cards.gd")
const HarvestLib := preload("res://scripts/harvest_cards.gd")

var on_close: Callable
var on_open: Callable


static func open_calendar(layer: Node, close_cb := Callable(), open_cb := Callable()) -> Control:
	var c := SeasonCalendar.new()
	c.on_close = close_cb
	c.on_open = open_cb
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(c)
	return c


## Card scale for a viewport, shared with the layout test.
static func fit_scale(vp: Vector2, card := Vector2(720.0, 430.0)) -> float:
	return clampf(minf((vp.x - 16.0) / card.x, (vp.y - 16.0) / card.y), 0.40, 1.0)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func handle_escape() -> bool:
	_close()
	return true


func _close() -> void:
	if on_close.is_valid():
		on_close.call()
	if is_instance_valid(self):
		queue_free()


func _clear() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()


## Positioned label. UILib.label() takes no rect, and every line on this
## screen is laid out against the 720-wide card, so keep the maths here.
func _line(parent: Control, text: String, size: int, color: Color, x: float, y: float,
		w: float, align := HORIZONTAL_ALIGNMENT_LEFT, wrap := false) -> Label:
	var l := UILib.label(parent, text, size, color, true, align)
	l.position = Vector2(x, y)
	l.size = Vector2(w, float(size) + 8.0)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size = Vector2(w, float(size) * 2.6)
	return l


func _build() -> void:
	_clear()
	var dim := ColorRect.new()
	var dc := UILib.DIM
	dc.a = 0.82
	dim.color = dc
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var vp := get_viewport_rect().size
	var card := Control.new()
	card.size = Vector2(720.0, 430.0)
	add_child(card)
	var sc := fit_scale(vp)
	card.scale = Vector2(sc, sc)
	card.position = (vp - Vector2(720.0, 430.0) * sc) * 0.5

	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_theme_stylebox_override("panel", UILib.sfx_bg())
	card.add_child(bg)
	TownUI.leaf_sprigs(card, Vector2(720.0, 430.0))
	TownUI.ribbon(card, "SEASON CALENDAR", Vector2(18.0, 10.0), 280.0, 40.0)

	var now: Dictionary = Time.get_date_dict_from_system()
	var today := "%s %d, %d" % [SeasonLib._month_name(int(now.get("month", 1))),
			int(now.get("day", 1)), int(now.get("year", 1970))]
	_line(card, "TODAY %s" % today, 13, UILib.SUBTEXT, 440.0, 20.0, 260.0,
			HORIZONTAL_ALIGNMENT_RIGHT)

	var running := GameState.active_season()
	var y := 64.0
	for id in SeasonLib.ORDER:
		var e: Dictionary = SeasonLib.event(id)
		if e.is_empty():
			continue
		y = _panel(card, id, e, y, running == id)

	var note := "EVERY EVENT IS LOCAL TIME - NO TIMEZONE MATHS. AN EVENT THAT OPENS IN DECEMBER STAYS THE SAME EDITION THROUGH JANUARY 6."
	if running == "":
		note = "BETWEEN EVENTS: FISH THE CREEK, FINISH THE ALMANAC, AND KEEP THE ALBUMS - THEY NEVER EXPIRE."
	_line(card, note, 10, UILib.FAINT, 20.0, 366.0, 545.0,
			HORIZONTAL_ALIGNMENT_LEFT, true)

	var close := UILib.button(card, "CLOSE", _close, 15, UILib.PANEL_LIGHT,
			UILib.BUTTON_HOVER, UILib.BUTTON_PRESS, UILib.CREAM, Vector2(110.0, 36.0))
	close.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	close.offset_left = -130.0
	close.offset_right = -20.0
	close.offset_top = -50.0
	close.offset_bottom = -14.0


## One event row: window, status, album progress and an OPEN button.
func _panel(card: Control, id: String, e: Dictionary, y: float, is_running: bool) -> float:
	var h := 138.0
	var box := Control.new()
	box.position = Vector2(20.0, y)
	box.size = Vector2(680.0, h)
	card.add_child(box)
	# season_open() honours the session-only force_* dev flags; the calendar
	# must agree with the board those flags open, or it would read CLOSED
	# while the Fair is plainly running.
	var opened: bool = GameState.season_open(id)
	var real_window := SeasonLib.open(id)
	var accent := UILib.GOLD if is_running else UILib.PANEL_LIGHT
	box.draw.connect(func() -> void:
		box.draw_rect(Rect2(Vector2.ZERO, box.size), UILib.PANEL)
		box.draw_rect(Rect2(Vector2.ZERO, Vector2(box.size.x, 3.0)), accent)
		if not opened:
			box.draw_rect(Rect2(Vector2.ZERO, box.size), Color(0.0, 0.0, 0.0, 0.25))
	)

	var name_c := UILib.CREAM if opened else UILib.FAINT
	_line(box, String(e.get("name", id)).to_upper(), 20, name_c, 14.0, 10.0, 380.0)
	_line(box, SeasonLib.window_text(id), 13, UILib.WHEAT, 14.0, 36.0, 300.0)

	var status := ""
	var status_c := UILib.GOLD
	if opened and not real_window:
		status = "%s - DEV OVERRIDE" % String(e.get("short", id))
		status_c = UILib.SUBTEXT
	elif opened:
		var left: int = SeasonLib.days_left(id)
		if left <= 1:
			status = "%s - CLOSES TONIGHT" % String(e.get("short", id))
			status_c = UILib.EMBER
		else:
			status = "%s - %d DAYS LEFT" % [String(e.get("short", id)), left]
			status_c = UILib.EMBER if left <= 3 else UILib.GOLD
	else:
		status = "OPENS %s" % SeasonLib.start_text_dated(id)
	_line(box, status, 14, status_c, 300.0, 10.0, 366.0, HORIZONTAL_ALIGNMENT_RIGHT)

	# Album progress + prize state. A closed event still shows its album: the
	# collection is permanent, only the packs pause.
	var total := HarvestLib.ALL_IDS.size() if id == "harvest" else FrostLib.ALL_IDS.size()
	var owned: int = GameState.harvest_owned_count() if id == "harvest" \
			else GameState.frost_owned_count()
	var album:= GameState.harvest if id == "harvest" else GameState.frost
	var boat_claimed := bool(album.get("boat_claimed", false))
	_line(box, "ALBUM %d / %d" % [owned, total], 14, UILib.CREAM, 14.0, 62.0, 200.0)
	_line(box, "TOKENS %d" % int(album.get("tokens", 0)), 13, UILib.WHEAT, 210.0, 63.0, 160.0)
	var prize := "TROPHY WON" if boat_claimed else "TROPHY: FINISH THE ALBUM"
	_line(box, prize, 12, UILib.GOLD if boat_claimed else UILib.FAINT, 370.0, 63.0, 280.0)

	var bar := Control.new()
	bar.position = Vector2(14.0, 88.0)
	bar.size = Vector2(400.0, 14.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bar)
	bar.draw.connect(func() -> void:
		var trough := Rect2(0.0, 3.0, 400.0, 8.0)
		bar.draw_rect(trough, UILib.HUSK)
		var f := clampf(float(owned) / float(maxi(1, total)), 0.0, 1.0)
		bar.draw_rect(Rect2(trough.position, Vector2(400.0 * f, 8.0)),
				Color("#9ccfe0") if id == "frost" else UILib.WHEAT)
	)

	_line(box, String(e.get("blurb", "")), 12, UILib.SUBTEXT, 14.0, 108.0, 480.0)

	var label := "OPEN" if opened else "CLOSED"
	if opened:
		label = "OPEN %s" % String(e.get("tab", "BOARD"))
	var b := UILib.button(box, label, _open_event.bind(id), 14,
			UILib.LEAF if opened else UILib.PANEL_LIGHT,
			UILib.LEAF.lightened(0.12), UILib.LEAF.darkened(0.25),
			UILib.CREAM, Vector2(140.0, 38.0))
	b.position = Vector2(524.0, 96.0)
	b.disabled = not opened or not on_open.is_valid()
	return y + h + 12.0


func _open_event(id: String) -> void:
	if not on_open.is_valid():
		return
	GameState.play_sound("ui")
	var cb := on_open
	# No on_close here: the caller is about to open another overlay, and
	# running the "back to menu" callback first would flash the menu behind it.
	queue_free()
	cb.call(id)
