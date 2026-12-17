class_name SeasonDB
extends RefCounted

## Event calendar (v1.11).
##
## Before this file the Harvest Feast was two bare month compares inside
## GameState ("month == 11 and day >= 22, or month == 12 and day == 1"). That
## shape cannot express a window that ends in January, cannot answer "when is
## the next one", and hid a real bug: on Dec 2 the closed copy said
## "RETURNS NOV 22" with no year.
##
## Every event is one row here. All date maths goes through `open()` /
## `next_start()`, both of which take an optional `now` dictionary so the
## rollover can be tested without waiting for New Year.

const EVENTS := {
	"harvest": {
		"id": "harvest",
		"name": "THE HARVEST FEAST",
		"short": "HARVEST FEAST",
		"tab": "FEAST",
		"start_month": 11, "start_day": 22,
		"end_month": 12, "end_day": 1,
		"album": "harvest",
		"blurb": "A long table, warm plates and five autumn fish.",
	},
	"frost": {
		"id": "frost",
		"name": "THE FROST FAIR",
		"short": "FROST FAIR",
		"tab": "FAIR",
		"start_month": 12, "start_day": 19,
		"end_month": 1, "end_day": 6,
		"album": "frost",
		"blurb": "Lanterns on the ice, a market of warm stalls and the Frost Queen.",
	},
}

const ORDER := ["harvest", "frost"]


static func event(id: String) -> Dictionary:
	return EVENTS.get(id, {})


static func has(id: String) -> bool:
	return EVENTS.has(id)


## The event running right now, or "" between events.
static func active_id(now := {}) -> String:
	for id in ORDER:
		if open(id, now):
			return id
	return ""


## True while `id` is inside its window. A window that ends in a later year
## (Dec 19 -> Jan 6) is checked against both this year's edition and last
## year's, so January belongs to the Fair that opened in December.
static func open(id: String, now := {}) -> bool:
	if not EVENTS.has(id):
		return false
	var d := _now(now)
	var y := int(d.get("year", 1970))
	return _inside(id, y, d) or _inside(id, y - 1, d)


static func _inside(id: String, edition_year: int, d: Dictionary) -> bool:
	var w := _window(id, edition_year)
	if w.is_empty():
		return false
	return _key(d) >= _key(w["start"]) and _key(d) <= _key(w["end"])


## Inclusive window for one edition. `end` rolls into the next year when the
## event straddles New Year (that is why this is not a month compare).
static func _window(id: String, edition_year: int) -> Dictionary:
	var e: Dictionary = EVENTS.get(id, {})
	if e.is_empty():
		return {}
	var sm := int(e["start_month"])
	var em := int(e["end_month"])
	var end_year := edition_year + (1 if em < sm else 0)
	return {
		"start": {"year": edition_year, "month": sm, "day": int(e["start_day"])},
		"end": {"year": end_year, "month": em, "day": int(e["end_day"])},
	}


## First day the event is open again, as a date dict. While it runs this is
## today's edition (the caller usually wants `next_start` + a year).
static func next_start(id: String, now := {}) -> Dictionary:
	var d := _now(now)
	var y := int(d.get("year", 1970))
	# Walk forward until the window actually starts after today. Two editions
	# are enough for every window in the table, the loop just keeps the
	# function honest if a longer event is ever added.
	for i in range(3):
		var w: Dictionary = _window(id, y + i)
		if w.is_empty():
			return {}
		if _key(w["start"]) > _key(d):
			return w["start"]
	return {}


## "DEC 19" / "NOV 22" - the copy for a start date.
static func start_text(id: String, now := {}) -> String:
	var s: Dictionary = next_start(id, now)
	if s.is_empty():
		var e: Dictionary = EVENTS.get(id, {})
		return "%s %d" % [_month_name(int(e.get("start_month", 1))), int(e.get("start_day", 1))]
	return "%s %d" % [_month_name(int(s["month"])), int(s["day"])]


## "DEC 19" - the copy for a start date in a specific year.
static func start_text_for(id: String, year: int) -> String:
	var e: Dictionary = EVENTS.get(id, {})
	if e.is_empty():
		return ""
	return "%s %d" % [_month_name(int(e["start_month"])), int(e["start_day"])]


## "DEC 19 - JAN 6" - the window, for the calendar and changelog.
static func window_text(id: String) -> String:
	var e: Dictionary = EVENTS.get(id, {})
	if e.is_empty():
		return ""
	return "%s %d - %s %d" % [_month_name(int(e["start_month"])), int(e["start_day"]),
			_month_name(int(e["end_month"])), int(e["end_day"])]


## "DEC 19, 2026" - a dated start, so December copy never reads as nine days
## away the way "NOV 22" did in v1.10.
static func start_text_dated(id: String, now := {}) -> String:
	var s: Dictionary = next_start(id, now)
	if s.is_empty():
		return start_text(id, now)
	return "%s %d, %d" % [_month_name(int(s["month"])), int(s["day"]), int(s["year"])]


static func _month_name(m: int) -> String:
	const NAMES := ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
			"JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	return String(NAMES[clampi(m - 1, 0, 11)])


## The edition of `id` that is running on `d`, or the most recent one that
## already ended (so trophy/album copy never points at next year's).
##
## This is the one place the "started in December, ends in January" case is
## resolved: on Jan 3 the current calendar year's frost window has not
## started yet, so looking up `_window(id, 2027)` would answer with a window
## eleven months away. Walking back from the current year fixes that.
static func _edition_for(id: String, d: Dictionary) -> Dictionary:
	var y := int(d.get("year", 1970))
	for i in range(3):
		var w: Dictionary = _window(id, y - i)
		if not w.is_empty() and _key(w["start"]) <= _key(d):
			return w
	return {}


## Whole days left including today, or 0 when closed.
static func days_left(id: String, now := {}) -> int:
	if not open(id, now):
		return 0
	var d := _now(now)
	var w: Dictionary = _edition_for(id, d)
	if w.is_empty():
		return 0
	return maxi(1, _days_between(d, w["end"]) + 1)


static func final_days(id: String, now := {}) -> bool:
	return open(id, now) and days_left(id, now) <= 3


## Seconds until 23:59:59 on the last day, built from the calendar date and
## the time of day so it never depends on the local UTC offset.
static func seconds_left(id: String, now := {}) -> int:
	if not open(id, now):
		return 0
	var d := _now(now)
	var w: Dictionary = _edition_for(id, d)
	if w.is_empty():
		return 0
	var t := Time.get_time_dict_from_system()
	var left_today := 86399 - (int(t.get("hour", 0)) * 3600 + int(t.get("minute", 0)) * 60
			+ int(t.get("second", 0)))
	return maxi(0, _days_between(d, w["end"]) * 86400 + left_today)


static func time_text(id: String) -> String:
	var left := seconds_left(id)
	if left <= 0:
		return "CLOSED"
	if left < 86400:
		return "%d:%02d:%02d" % [left / 3600, (left / 60) % 60, left % 60]
	return "%dd %02dh" % [left / 86400, (left % 86400) / 3600]


## "CARDS CLOSE IN 6d" / "CARDS CLOSE TONIGHT".
static func deadline_text(id: String) -> String:
	if not open(id):
		return "%s OPENS %s" % [String(EVENTS.get(id, {}).get("short", "EVENT")),
				start_text_dated(id)]
	if days_left(id) <= 1:
		return "CARDS CLOSE TONIGHT"
	return "CARDS CLOSE IN %dd" % days_left(id)


## Year of the edition an album/trophy belongs to: the one running now, or
## the most recent one that already ended.
static func edition_year(id: String, now := {}) -> int:
	var w: Dictionary = _edition_for(id, _now(now))
	if w.is_empty():
		return int(_now(now).get("year", 1970)) - 1
	return int(w["start"].get("year", 1970))


static func _now(now: Dictionary) -> Dictionary:
	if not now.is_empty():
		return now
	return Time.get_date_dict_from_system()


## Sortable (year, month, day) tuple. Plain ints, so no Dictionary ordering
## surprises and no timezone involved.
static func _key(d: Dictionary) -> int:
	return int(d.get("year", 1970)) * 10000 + int(d.get("month", 1)) * 100 + int(d.get("day", 1))


static func _days_between(a: Dictionary, b: Dictionary) -> int:
	var ta: float = Time.get_unix_time_from_datetime_dict({
		"year": int(a.get("year", 1970)), "month": int(a.get("month", 1)),
		"day": int(a.get("day", 1)), "hour": 12})
	var tb: float = Time.get_unix_time_from_datetime_dict({
		"year": int(b.get("year", 1970)), "month": int(b.get("month", 1)),
		"day": int(b.get("day", 1)), "hour": 12})
	return int(round((tb - ta) / 86400.0))
