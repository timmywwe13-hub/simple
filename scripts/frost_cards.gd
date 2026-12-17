class_name FrostCards
extends RefCounted

## The 15-card Frost Fair album (v1.11).
##
## Deliberately the same shape as HarvestCards: a flat id list, rarity odds,
## and cards drawn entirely in code. Fish cards delegate to FishArt, the
## eleven scene cards use the pixel icons at the bottom of this file, and
## anything the Feast already knows how to draw is handed back to
## HarvestCards rather than copied twice.

const CARDS := {
	# --- Fish (5) ---
	"frost_minnow": {"id": "frost_minnow", "name": "Silver Frost Minnow", "rarity": "Common",
		"group": "fish", "art": "fish"},
	"lantern_smeltt": {"id": "lantern_smeltt", "name": "Lantern Smelt", "rarity": "Uncommon",
		"group": "fish", "art": "fish"},
	"glass_perch": {"id": "glass_perch", "name": "Glass Perch", "rarity": "Rare",
		"group": "fish", "art": "fish"},
	"ember_burbot": {"id": "ember_burbot", "name": "Ember Burbot", "rarity": "Epic",
		"group": "fish", "art": "fish"},
	"frost_pike": {"id": "frost_pike", "name": "The Frost Pike", "rarity": "Legendary",
		"group": "fish", "art": "fish"},
	# --- The Fair (5) ---
	"lantern_row": {"id": "lantern_row", "name": "The Lantern Row", "rarity": "Common",
		"group": "fair", "art": "lantern_row"},
	"hot_cider": {"id": "hot_cider", "name": "Hot Cider", "rarity": "Common",
		"group": "fair", "art": "cider"},
	"mistletoe_market": {"id": "mistletoe_market", "name": "Mistletoe Market", "rarity": "Uncommon",
		"group": "fair", "art": "market"},
	"ice_rink": {"id": "ice_rink", "name": "The Ice Rink", "rarity": "Rare",
		"group": "fair", "art": "rink"},
	"frost_arch": {"id": "frost_arch", "name": "The Frost Arch", "rarity": "Epic",
		"group": "fair", "art": "arch"},
	# --- Places (3) ---
	"frozen_pond": {"id": "frozen_pond", "name": "The Frozen Pond", "rarity": "Common",
		"group": "places", "art": "frozen_pond"},
	"first_snow": {"id": "first_snow", "name": "First Snow", "rarity": "Uncommon",
		"group": "places", "art": "first_snow"},
	"long_night": {"id": "long_night", "name": "The Long Night", "rarity": "Rare",
		"group": "places", "art": "long_night"},
	# --- Critters & gear (2) ---
	"snow_hare": {"id": "snow_hare", "name": "Snow Hare", "rarity": "Uncommon",
		"group": "critters", "art": "hare"},
	"brass_bell": {"id": "brass_bell", "name": "The Fair Bell", "rarity": "Rare",
		"group": "critters", "art": "bell"},
}

## Insertion order = the 5x3 album grid order.
const ALL_IDS := [
	"frost_minnow", "lantern_smeltt", "glass_perch", "ember_burbot", "frost_pike",
	"lantern_row", "hot_cider", "mistletoe_market", "ice_rink", "frost_arch",
	"frozen_pond", "first_snow", "long_night", "snow_hare", "brass_bell",
]

const RARITY_ODDS := {
	"Common": 55.0,
	"Uncommon": 28.0,
	"Rare": 13.0,
	"Epic": 3.5,
	"Legendary": 0.5,
}

const GROUPS := 4


static func card(id: String) -> Dictionary:
	return CARDS.get(id, {})


static func ids_of_rarity(rarity: String) -> Array:
	var out: Array = []
	for id in ALL_IDS:
		if String(CARDS[id].get("rarity", "Common")) == rarity:
			out.append(id)
	return out


static func new_ids(owned: Dictionary) -> Array:
	var out: Array = []
	for id in ALL_IDS:
		if int(owned.get(id, 0)) <= 0:
			out.append(id)
	return out


static func group_label(id: String) -> String:
	match String(card(id).get("group", "")):
		"fish": return "FISH"
		"fair": return "THE FAIR"
		"places": return "PLACES"
		"critters": return "CRITTERS & GEAR"
		_: return ""


## Card face. Same furniture as the Feast album (parchment, walnut border,
## rarity ribbon, wax NEW! stamp) so the two collections feel like one game,
## with a cold tint on the uncollected slots.
static func draw_card(ci: CanvasItem, r: Rect2, data: Dictionary, collected := true,
		new_stamp := false, hovered := false, closed_hint := "") -> void:
	if data.is_empty():
		return
	var id := String(data.get("id", ""))
	var rarity := String(data.get("rarity", "Common"))
	var rc := GameTheme.get_rarity_color(rarity)
	var face := GameTheme.PAPER if collected else GameTheme.PAPER.darkened(0.58)
	if r.size.x < 12.0:
		ci.draw_rect(r, face)
		return
	ci.draw_rect(Rect2(r.position + Vector2(2.0, 3.0), r.size), Color(0, 0, 0, 0.28))
	ci.draw_rect(r, face)
	if GameTheme.RARITY_OUTLINE.a > 0.0:
		ci.draw_rect(r, GameTheme.RARITY_OUTLINE, false, 1.0)
	ci.draw_rect(r, GameTheme.WOOD_DARK, false, 3.0 if hovered else 2.0)
	var ribbon := Rect2(r.position + Vector2(1.0, 1.0), Vector2(r.size.x - 2.0, 17.0))
	ci.draw_rect(ribbon, rc if collected else rc.darkened(0.45))
	if r.size.x > 58.0:
		ci.draw_string(ThemeDB.fallback_font, ribbon.position + Vector2(6.0, 13.0),
				rarity.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, GameTheme.INK)
	var art := Rect2(r.position + Vector2(8.0, 23.0), Vector2(r.size.x - 16.0, r.size.y - 50.0))
	ci.draw_rect(art, face.darkened(0.06) if collected else face.darkened(0.14))
	if collected:
		_draw_art(ci, art, data)
		if r.size.x > 48.0:
			var name := String(data.get("name", id)).to_upper()
			var fs := 10
			while fs > 7 and name.length() * fs * 0.72 > r.size.x - 8.0:
				fs -= 1
			ci.draw_string(ThemeDB.fallback_font, r.position + Vector2(4.0, r.size.y - 7.0),
					name, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 8.0, fs, GameTheme.INK)
	else:
		if closed_hint != "":
			var fs2 := 8
			while fs2 > 6 and closed_hint.length() * fs2 * 0.72 > r.size.x - 8.0:
				fs2 -= 1
			ci.draw_string(ThemeDB.fallback_font,
					art.get_center() + Vector2(-r.size.x * 0.46, 3.0), closed_hint,
					HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 4.0, fs2, GameTheme.INK)
		else:
			ci.draw_string(ThemeDB.fallback_font, art.get_center() + Vector2(-8.0, 8.0), "?",
					HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(GameTheme.INK, 0.55))
	if new_stamp and r.size.x > 62.0:
		ci.draw_circle(r.position + Vector2(r.size.x - 22.0, 24.0), 15.0, GameTheme.CRANBERRY)
		ci.draw_string(ThemeDB.fallback_font,
				r.position + Vector2(r.size.x - 35.0, 27.0), "NEW!",
				HORIZONTAL_ALIGNMENT_CENTER, 26.0, 8, GameTheme.CREAM)
	if hovered:
		ci.draw_rect(r.grow(1.0), GameTheme.GOLD, false, 2.0)


static func _draw_art(ci: CanvasItem, r: Rect2, data: Dictionary) -> void:
	var id := String(data.get("id", ""))
	if String(data.get("group", "")) == "fish":
		var fish := FishDB.fish_data(id)
		if not fish.is_empty():
			FishArt.draw_fish(ci, r.grow(-2.0), fish, false, 1.0)
			return
	_draw_icon(ci, r, String(data.get("art", id)))


## Winter icons. Anything that already exists in the Feast set is delegated,
## so "first_snow" can reuse the frost flake and the bell the lantern.
static func _draw_icon(ci: CanvasItem, r: Rect2, kind: String) -> void:
	match kind:
		"lantern_row":
			var wire := GameTheme.WHEAT.darkened(0.25)
			var y := r.position.y + r.size.y * 0.30
			ci.draw_line(Vector2(r.position.x + r.size.x * 0.10, y),
					Vector2(r.position.x + r.size.x * 0.90, y), wire, 1.5)
			for i in range(4):
				var f := float(i) / 3.0
				var lx := lerpf(r.position.x + r.size.x * 0.14, r.position.x + r.size.x * 0.86, f)
				var ly := y + sin(f * PI) * r.size.y * 0.10
				var c: Color = GameTheme.GOLD if i % 2 == 0 else GameTheme.PUMPKIN
				ci.draw_line(Vector2(lx, y), Vector2(lx, ly), wire, 1.0)
				ci.draw_circle(Vector2(lx, ly + 6.0), 6.0, Color(c.r, c.g, c.b, 0.22))
				ci.draw_rect(Rect2(lx - 3.0, ly + 2.0, 6.0, 8.0), c)
		"cider":
			var cx := r.get_center().x
			var by := r.position.y + r.size.y * 0.86
			var s := minf(r.size.x, r.size.y)
			ci.draw_rect(Rect2(cx - s * 0.16, by - s * 0.38, s * 0.32, s * 0.30), GameTheme.WOOD)
			ci.draw_rect(Rect2(cx - s * 0.12, by - s * 0.44, s * 0.24, s * 0.07),
					GameTheme.WHEAT)
			ci.draw_arc(Vector2(cx + s * 0.18, by - s * 0.26), s * 0.09, -1.4, 1.4, 10,
					GameTheme.WOOD, 3.0)
			for i in range(2):
				ci.draw_circle(Vector2(cx - s * 0.05 + float(i) * s * 0.10,
						by - s * 0.52 - float(i) * s * 0.06), s * 0.04,
						Color(1, 1, 1, 0.35))
		"market":
			var cx := r.get_center().x
			var by := r.position.y + r.size.y * 0.86
			var s := minf(r.size.x, r.size.y)
			ci.draw_rect(Rect2(cx - s * 0.30, by - s * 0.34, s * 0.60, s * 0.28),
					GameTheme.WOOD_DARK)
			for i in range(5):
				var c: Color = GameTheme.CREAM if i % 2 == 0 else GameTheme.CRANBERRY
				ci.draw_rect(Rect2(cx - s * 0.34 + float(i) * s * 0.136, by - s * 0.48,
						s * 0.136, s * 0.13), c)
			ci.draw_rect(Rect2(cx - s * 0.34, by - s * 0.50, s * 0.68, s * 0.04),
					GameTheme.WOOD_DARK)
			for i in range(2):
				ci.draw_circle(Vector2(cx - s * 0.12 + float(i) * s * 0.24, by - s * 0.28),
						s * 0.05, GameTheme.GOLD)
		"rink":
			var cx := r.get_center().x
			var by := r.position.y + r.size.y * 0.82
			var s := minf(r.size.x, r.size.y)
			ci.draw_colored_polygon(PackedVector2Array([
				Vector2(cx - s * 0.40, by - s * 0.10), Vector2(cx + s * 0.36, by - s * 0.16),
				Vector2(cx + s * 0.42, by + s * 0.02), Vector2(cx - s * 0.36, by + s * 0.06)]),
				Color("#cfe8f4"))
			ci.draw_line(Vector2(cx - s * 0.22, by - s * 0.10), Vector2(cx + s * 0.20, by - s * 0.14),
					Color("#f4fbff"), 1.5)
			# two little skaters
			for i in range(2):
				var px := cx - s * 0.12 + float(i) * s * 0.26
				var py := by - s * 0.18
				ci.draw_circle(Vector2(px, py - s * 0.10), s * 0.045, GameTheme.CRANBERRY if i == 0 else GameTheme.WOOD)
				ci.draw_line(Vector2(px, py - s * 0.06), Vector2(px, py + s * 0.02),
						GameTheme.PANEL, 2.0)
		"arch":
			var cx := r.get_center().x
			var by := r.position.y + r.size.y * 0.86
			var s := minf(r.size.x, r.size.y)
			ci.draw_arc(Vector2(cx, by), s * 0.36, PI, TAU, 16, GameTheme.WOOD_DARK, 5.0)
			for i in range(5):
				var a := PI + float(i) * PI / 4.0
				ci.draw_circle(Vector2(cx + cos(a) * s * 0.36, by + sin(a) * s * 0.36),
						s * 0.04, GameTheme.GOLD if i % 2 == 0 else Color("#cfe8f4"))
			ci.draw_rect(Rect2(cx - s * 0.40, by - s * 0.02, s * 0.10, s * 0.06),
					Color("#dfeef8"))
			ci.draw_rect(Rect2(cx + s * 0.30, by - s * 0.02, s * 0.10, s * 0.06),
					Color("#dfeef8"))
		"frozen_pond":
			var cx := r.get_center().x
			var cy := r.position.y + r.size.y * 0.58
			var s := minf(r.size.x, r.size.y)
			ci.draw_circle(Vector2(cx, cy), s * 0.34, Color("#a9cfe2"))
			ci.draw_circle(Vector2(cx, cy), s * 0.30, Color("#cfe8f4"))
			ci.draw_line(Vector2(cx - s * 0.18, cy - s * 0.04), Vector2(cx + s * 0.10, cy + s * 0.06),
					Color("#f4fbff"), 1.5)
			ci.draw_line(Vector2(cx - s * 0.02, cy - s * 0.16), Vector2(cx + s * 0.14, cy - s * 0.02),
					Color("#f4fbff"), 1.5)
			for i in range(6):
				var a := float(i) * TAU / 6.0
				ci.draw_line(Vector2(cx, cy) + Vector2(cos(a), sin(a)) * s * 0.30,
						Vector2(cx, cy) + Vector2(cos(a), sin(a)) * s * 0.36, GameTheme.CREAM, 1.0)
		"first_snow":
			HarvestCards._draw_icon(ci, r, "frost")
		"long_night":
			var cx := r.get_center().x
			var cy := r.position.y + r.size.y * 0.44
			var s := minf(r.size.x, r.size.y)
			ci.draw_circle(Vector2(cx + s * 0.06, cy), s * 0.20, Color("#e8f2fa"))
			ci.draw_circle(Vector2(cx + s * 0.16, cy - s * 0.06), s * 0.18,
					GameTheme.PANEL.darkened(0.1))
			for i in range(5):
				var a := float(i) * 1.7
				var rr := s * 0.30 + float(i % 2) * s * 0.08
				ci.draw_circle(Vector2(cx - s * 0.24 + cos(a) * rr, cy - s * 0.16
						+ sin(a) * rr), 1.8, Color("#f4fbff"))
		"hare":
			var cx := r.get_center().x
			var by := r.position.y + r.size.y * 0.84
			var s := minf(r.size.x, r.size.y)
			ci.draw_circle(Vector2(cx, by - s * 0.16), s * 0.17, Color("#e8eef4"))
			ci.draw_circle(Vector2(cx + s * 0.10, by - s * 0.30), s * 0.10, Color("#f4f8fb"))
			for i in range(2):
				ci.draw_rect(Rect2(cx + s * 0.06 + float(i) * s * 0.07, by - s * 0.52,
						s * 0.05, s * 0.20), Color("#f4f8fb"))
			ci.draw_circle(Vector2(cx + s * 0.19, by - s * 0.30), s * 0.018, GameTheme.INK)
			ci.draw_circle(Vector2(cx - s * 0.14, by - s * 0.10), s * 0.06, Color("#ffffff"))
		"bell":
			HarvestCards._draw_icon(ci, r, "lantern")
		_:
			HarvestCards._draw_icon(ci, r, kind)


## Trophy plaque for the Frost Queen, matching the Feast plaque's furniture.
## `year` is always supplied by the caller (GameState.frost_year()) - this
## script deliberately touches no autoload, so it can be compiled headlessly
## by the test harness.
static func draw_trophy(ci: CanvasItem, r: Rect2, year := 0) -> void:
	ci.draw_rect(Rect2(r.position + Vector2(3.0, 4.0), r.size), Color(0, 0, 0, 0.30))
	ci.draw_rect(r, GameTheme.WOOD_DARK)
	ci.draw_rect(r.grow(-4.0), GameTheme.PANEL)
	ci.draw_rect(r.grow(-7.0), Color("#9ccfe0").darkened(0.25), false, 2.0)
	var cx := r.get_center().x
	var by := r.get_center().y + r.size.y * 0.24
	# pale hull with a frosted sail
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(cx - r.size.x * 0.22, by - 8.0), Vector2(cx + r.size.x * 0.22, by - 8.0),
		Vector2(cx + r.size.x * 0.14, by + 6.0), Vector2(cx - r.size.x * 0.14, by + 6.0),
	]), Color("#dfeef8"))
	ci.draw_rect(Rect2(cx - r.size.x * 0.22, by - 10.0, r.size.x * 0.44, 4.0),
			Color("#9ccfe0"))
	ci.draw_line(Vector2(cx, by - 12.0), Vector2(cx, by - r.size.y * 0.30),
			GameTheme.WOOD_DARK, 2.0)
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(cx + 2.0, by - r.size.y * 0.30), Vector2(cx + r.size.x * 0.14, by - r.size.y * 0.20),
		Vector2(cx + 2.0, by - r.size.y * 0.12)]), Color("#e8f6ff"))
	for i in range(5):
		var a := float(i) * TAU / 5.0 - 0.4
		ci.draw_circle(Vector2(cx + cos(a) * r.size.x * 0.16,
				by - r.size.y * 0.10 + sin(a) * r.size.y * 0.10), 3.0, Color("#9ccfe0"))
	ci.draw_string(ThemeDB.fallback_font, Vector2(r.position.x, r.position.y + 22.0),
			"THE FROST QUEEN", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, Color("#cfe8f4"))
	ci.draw_string(ThemeDB.fallback_font, Vector2(r.position.x, r.position.y + 38.0),
			"WINTER %d" % (year if year > 0
					else int(Time.get_date_dict_from_system().get("year", 1970))),
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 10, GameTheme.WHEAT)
