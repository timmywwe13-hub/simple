class_name FishDB
extends RefCounted

## All fish data + regional fish tables. All static.

static var REGIONS := ["pond", "river", "lake", "ocean", "island"]
static var REGION_DISPLAY := {
	"pond": "Pond",
	"river": "River",
	"lake": "Lake",
	"ocean": "Deep Sea",
	"open": "Open Water",
	"open_kelp": "Kelp Shelf",
	"open_trench": "Midnight Trench",
	"island": "Coconut Isle",
}
static var REGION_UNLOCK_COST := {
	"pond": 0,
	"river": 120,
	"lake": 400,
	"ocean": 900,
	"island": 0,
}

static var FISH := {
	"minnow": {
		"id": "minnow", "name": "Minnow", "rarity": "Common", "region": "pond",
		"shape": "minnow", "pattern": "plain",
		"palette": {"body": "#8fb7c4", "belly": "#cfe8f2", "fin": "#5f7a8a", "eye": "#141d27"},
		"weight_kg": [0.02, 0.06], "coin": 4, "catch_rate": 1.0,
		"desc": "A tiny, shy fish of the shallows.",
	},
	"sunfish": {
		"id": "sunfish", "name": "Sunfish", "rarity": "Common", "region": "pond",
		"shape": "round", "pattern": "bands",
		"palette": {"body": "#e8a85c", "belly": "#f5d7a0", "fin": "#c16a3d", "eye": "#141d27"},
		"weight_kg": [0.1, 0.3], "coin": 9, "catch_rate": 0.9,
		"desc": "Round and golden, likes warm ponds.",
	},
	"trout": {
		"id": "trout", "name": "River Trout", "rarity": "Uncommon", "region": "river",
		"shape": "long", "pattern": "spots",
		"palette": {"body": "#7aa07a", "belly": "#cfe3c9", "fin": "#4d6b4d", "eye": "#141d27"},
		"weight_kg": [0.4, 1.2], "coin": 26, "catch_rate": 0.7,
		"desc": "Speckled silver of the running water.",
	},
	"perch": {
		"id": "perch", "name": "Perch", "rarity": "Uncommon", "region": "river",
		"shape": "minnow", "pattern": "stripes",
		"palette": {"body": "#d96c5c", "belly": "#f2bca6", "fin": "#a33e2e", "eye": "#141d27"},
		"weight_kg": [0.2, 0.6], "coin": 18, "catch_rate": 0.75,
		"desc": "Striped bandit of the river bend.",
	},
	"bass": {
		"id": "bass", "name": "Largemouth Bass", "rarity": "Rare", "region": "lake",
		"shape": "long", "pattern": "plain",
		"palette": {"body": "#3e6b54", "belly": "#9fd4ad", "fin": "#2a4a3c", "eye": "#141d27"},
		"weight_kg": [1.0, 3.5], "coin": 65, "catch_rate": 0.45,
		"desc": "A strong fighter from the deep lake.",
	},
	"catfish": {
		"id": "catfish", "name": "Whisker Catfish", "rarity": "Rare", "region": "lake",
		"shape": "eel", "pattern": "plain",
		"palette": {"body": "#5c5450", "belly": "#a8a098", "fin": "#3b3532", "eye": "#141d27"},
		"features": ["whiskers"],
		"weight_kg": [1.5, 5.0], "coin": 75, "catch_rate": 0.4,
		"desc": "Bottom-dweller with long whiskers.",
	},
	"salmon": {
		"id": "salmon", "name": "Salmon", "rarity": "Epic", "region": "river",
		"shape": "long", "pattern": "plain",
		"palette": {"body": "#d95f45", "belly": "#f2b191", "fin": "#a33d27", "eye": "#141d27"},
		"weight_kg": [2.5, 6.0], "coin": 110, "catch_rate": 0.22,
		"desc": "Brilliant red, runs the river in autumn.",
	},
	"arowana": {
		"id": "arowana", "name": "Golden Arowana", "rarity": "Epic", "region": "lake",
		"shape": "eel", "pattern": "sparkle",
		"palette": {"body": "#f2d36a", "belly": "#fbeecf", "fin": "#d9a52e", "eye": "#141d27"},
		"features": ["whiskers"],
		"weight_kg": [3.0, 7.0], "coin": 140, "catch_rate": 0.2,
		"desc": "Shimmering dragon-fish of still waters.",
	},
	"lanternfish": {
		"id": "lanternfish", "name": "Lanternfish", "rarity": "Legendary", "region": "ocean",
		"shape": "glow", "pattern": "glow",
		"palette": {"body": "#2c3e50", "belly": "#4a7a8f", "fin": "#1a222c", "eye": "#ffe08a"},
		"features": ["lantern", "big_eye"],
		"weight_kg": [0.3, 0.8], "coin": 260, "catch_rate": 0.08,
		"desc": "Glowing light from the midnight zone.",
	},
	"marlin": {
		"id": "marlin", "name": "Marlin", "rarity": "Legendary", "region": "ocean",
		"shape": "long", "pattern": "plain",
		"palette": {"body": "#1f4e5c", "belly": "#7fc7d9", "fin": "#0f2a36", "eye": "#141d27"},
		"features": ["bill"],
		"weight_kg": [40.0, 120.0], "coin": 650, "catch_rate": 0.05,
		"desc": "King of the deep sea. A true trophy.",
	},
	# --- Open Water: reached by sailing past the edge of a spot in a boat ---
	"mackerel": {
		"id": "mackerel", "name": "Mackerel", "rarity": "Common", "region": "open",
		"shape": "minnow", "pattern": "stripes",
		"palette": {"body": "#4f8fb0", "belly": "#cfe8f2", "fin": "#2f627a", "eye": "#141d27"},
		"weight_kg": [0.5, 2.0], "coin": 30, "catch_rate": 1.0,
		"desc": "Fast silver streak of the open water.",
	},
	"flyingfish": {
		"id": "flyingfish", "name": "Flying Fish", "rarity": "Common", "region": "open",
		"shape": "minnow", "pattern": "plain",
		"palette": {"body": "#7fb6d9", "belly": "#d8eefb", "fin": "#4f86b0", "eye": "#141d27"},
		"weight_kg": [0.2, 0.8], "coin": 26, "catch_rate": 0.9,
		"desc": "Glides over the waves to escape trouble.",
	},
	"mola": {
		"id": "mola", "name": "Ocean Sunfish", "rarity": "Uncommon", "region": "open",
		"shape": "round", "pattern": "bands",
		"palette": {"body": "#93a9b8", "belly": "#dfe9ee", "fin": "#5d7280", "eye": "#141d27"},
		"weight_kg": [20.0, 80.0], "coin": 110, "catch_rate": 0.6,
		"desc": "A giant drifting sunbather.",
	},
	"mahi": {
		"id": "mahi", "name": "Mahi Mahi", "rarity": "Uncommon", "region": "open",
		"shape": "long", "pattern": "sparkle",
		"palette": {"body": "#3fae8f", "belly": "#f2d36a", "fin": "#2a7a63", "eye": "#141d27"},
		"weight_kg": [3.0, 12.0], "coin": 95, "catch_rate": 0.55,
		"desc": "Neon colors of the warm current.",
	},
	"bluefin": {
		"id": "bluefin", "name": "Bluefin Tuna", "rarity": "Rare", "region": "open",
		"shape": "long", "pattern": "plain",
		"palette": {"body": "#2c4c6e", "belly": "#a8c8e0", "fin": "#16293e", "eye": "#141d27"},
		"weight_kg": [40.0, 150.0], "coin": 280, "catch_rate": 0.3,
		"desc": "A torpedo of muscle and silver.",
	},
	"swordfish": {
		"id": "swordfish", "name": "Swordfish", "rarity": "Rare", "region": "open",
		"shape": "long", "pattern": "plain",
		"palette": {"body": "#35566e", "belly": "#b8d2e2", "fin": "#1c3140", "eye": "#141d27"},
		"features": ["bill"],
		"weight_kg": [50.0, 200.0], "coin": 320, "catch_rate": 0.25,
		"desc": "Its bill parts the waves like a blade.",
	},
	"coelacanth": {
		"id": "coelacanth", "name": "Coelacanth", "rarity": "Legendary", "region": "open",
		"shape": "eel", "pattern": "sparkle",
		"palette": {"body": "#3a4a7a", "belly": "#7a8ac0", "fin": "#222c4c", "eye": "#ffe08a"},
		"weight_kg": [40.0, 90.0], "coin": 800, "catch_rate": 0.04,
		"desc": "A living fossil from another age.",
	},
	# --- Open Water zones: reached by sailing east past the first open sea ---
	"kelp_bass": {
		"id": "kelp_bass", "name": "Kelp Bass", "rarity": "Common", "region": "open", "zone": "kelp",
		"shape": "long", "pattern": "stripes",
		"palette": {"body": "#6f8f3f", "belly": "#d8e6a8", "fin": "#4e6a2c", "eye": "#141d27"},
		"weight_kg": [0.5, 2.5], "coin": 42, "catch_rate": 0.85,
		"desc": "Hides in the golden kelp and strikes at anything shiny.",
	},
	"garibaldi": {
		"id": "garibaldi", "name": "Garibaldi", "rarity": "Uncommon", "region": "open", "zone": "kelp",
		"shape": "round", "pattern": "plain",
		"palette": {"body": "#f08a24", "belly": "#ffd08a", "fin": "#c25a12", "eye": "#141d27"},
		"weight_kg": [0.4, 2.0], "coin": 115, "catch_rate": 0.5,
		"desc": "A fearless orange spark in the green kelp forest.",
	},
	"sheephead": {
		"id": "sheephead", "name": "Sheephead", "rarity": "Rare", "region": "open", "zone": "kelp",
		"shape": "long", "pattern": "spots",
		"palette": {"body": "#8a7a80", "belly": "#e0d4c8", "fin": "#5f5058", "eye": "#141d27"},
		"features": ["fangs"],
		"weight_kg": [2.0, 9.0], "coin": 240, "catch_rate": 0.2,
		"desc": "A reef bruiser with a sheepshead grin and crushing teeth.",
	},
	"sunset_wrasse": {
		"id": "sunset_wrasse", "name": "Sunset Wrasse", "rarity": "Epic", "region": "open", "zone": "kelp",
		"shape": "round", "pattern": "bands",
		"palette": {"body": "#8f4f9a", "belly": "#f2b05e", "fin": "#5e3268", "eye": "#ffe08a"},
		"features": ["crest"],
		"weight_kg": [1.0, 5.0], "coin": 460, "catch_rate": 0.075,
		"desc": "Its scales shift from violet to sunset gold in the shallows.",
	},
	"gulper_eel": {
		"id": "gulper_eel", "name": "Gulper Eel", "rarity": "Rare", "region": "open", "zone": "trench",
		"shape": "eel", "pattern": "plain",
		"palette": {"body": "#2a2438", "belly": "#6a5a7a", "fin": "#171222", "eye": "#f2c14e"},
		"features": ["fangs", "big_mouth"],
		"weight_kg": [3.0, 12.0], "coin": 330, "catch_rate": 0.18,
		"desc": "A ribbon of black water with a mouth like a trapdoor.",
	},
	"vampire_squid": {
		"id": "vampire_squid", "name": "Vampire Squid", "rarity": "Epic", "region": "open", "zone": "trench",
		"shape": "deep", "pattern": "glow",
		"palette": {"body": "#5a1f32", "belly": "#b04a5e", "fin": "#32101e", "eye": "#ffe08a"},
		"features": ["big_eye", "fangs", "glow"],
		"weight_kg": [2.0, 8.0], "coin": 620, "catch_rate": 0.06,
		"desc": "A crimson deep-sea hunter that glows before it strikes.",
	},
	"abyssal_angler": {
		"id": "abyssal_angler", "name": "Abyssal Angler", "rarity": "Legendary", "region": "open", "zone": "trench",
		"shape": "deep", "pattern": "plain",
		"palette": {"body": "#141a2e", "belly": "#3a4a66", "fin": "#0a0e1a", "eye": "#ffe45c"},
		"features": ["lantern", "fangs", "big_mouth"],
		"weight_kg": [5.0, 20.0], "coin": 1250, "catch_rate": 0.012,
		"desc": "The trench's own lantern. Its light is the last thing most fish see.",
	},
	# --- 20 new species: pond, river, lake, deep sea and open water ---
	"bluegill": {
		"id": "bluegill", "name": "Bluegill", "rarity": "Common", "region": "pond",
		"shape": "round", "pattern": "checker",
		"palette": {"body": "#4f9c8e", "belly": "#f2b06a", "fin": "#2f6e62", "eye": "#141d27"},
		"weight_kg": [0.2, 0.7], "coin": 12, "catch_rate": 0.85,
		"desc": "A scrappy pond favorite with jade flanks.",
	},
	"koi": {
		"id": "koi", "name": "Golden Koi", "rarity": "Uncommon", "region": "pond",
		"shape": "long", "pattern": "sparkle",
		"palette": {"body": "#f2b64b", "belly": "#fdf0d0", "fin": "#e2853a", "eye": "#141d27"},
		"features": ["whiskers"],
		"weight_kg": [1.0, 4.0], "coin": 55, "catch_rate": 0.5,
		"desc": "A living jewel, treasured for a thousand years.",
	},
	"carp": {
		"id": "carp", "name": "Dusky Carp", "rarity": "Uncommon", "region": "pond",
		"shape": "long", "pattern": "bands",
		"palette": {"body": "#8a6b3f", "belly": "#d9bd8a", "fin": "#5c4526", "eye": "#141d27"},
		"features": ["whiskers"],
		"weight_kg": [2.0, 8.0], "coin": 60, "catch_rate": 0.48,
		"desc": "Old, broad, and wise to every trick.",
	},
	"puddle_puffer": {
		"id": "puddle_puffer", "name": "Puddle Puffer", "rarity": "Rare", "region": "pond",
		"shape": "puffer", "pattern": "spots",
		"palette": {"body": "#e8c94f", "belly": "#fdf3c2", "fin": "#b8932c", "eye": "#141d27"},
		"features": ["spikes", "big_eye"],
		"weight_kg": [0.4, 1.2], "coin": 90, "catch_rate": 0.3,
		"desc": "Inflates to twice its size when startled.",
	},
	"darter": {
		"id": "darter", "name": "Rainbow Darter", "rarity": "Common", "region": "river",
		"shape": "minnow", "pattern": "stripes",
		"palette": {"body": "#4fa8a0", "belly": "#f2a6b8", "fin": "#e2763a", "eye": "#141d27"},
		"weight_kg": [0.05, 0.15], "coin": 14, "catch_rate": 0.9,
		"desc": "A darting jewel of the riffles.",
	},
	"emerald_eel": {
		"id": "emerald_eel", "name": "Emerald Eel", "rarity": "Uncommon", "region": "river",
		"shape": "eel", "pattern": "glow_veins",
		"palette": {"body": "#2f8a5c", "belly": "#8fd9a8", "fin": "#1c5c3c", "eye": "#ffe08a"},
		"weight_kg": [1.0, 3.0], "coin": 70, "catch_rate": 0.45,
		"desc": "Slides through stone gaps at dusk.",
	},
	"pike": {
		"id": "pike", "name": "Northern Pike", "rarity": "Rare", "region": "river",
		"shape": "long", "pattern": "plain",
		"palette": {"body": "#5c7a3f", "belly": "#cfe0a0", "fin": "#3d5426", "eye": "#141d27"},
		"features": ["fangs"],
		"weight_kg": [3.0, 12.0], "coin": 150, "catch_rate": 0.28,
		"desc": "An ambush predator with a toothy grin.",
	},
	"crimson_gar": {
		"id": "crimson_gar", "name": "Crimson Gar", "rarity": "Rare", "region": "river",
		"shape": "shark", "pattern": "checker",
		"palette": {"body": "#b0403a", "belly": "#e89a86", "fin": "#7c2721", "eye": "#141d27"},
		"features": ["bill"],
		"weight_kg": [2.0, 9.0], "coin": 160, "catch_rate": 0.25,
		"desc": "Armored in red, patient as a floating log.",
	},
	"kelp_grouper": {
		"id": "kelp_grouper", "name": "Kelp Grouper", "rarity": "Uncommon", "region": "lake",
		"shape": "round", "pattern": "bands",
		"palette": {"body": "#4f6b45", "belly": "#b8c98f", "fin": "#33472c", "eye": "#141d27"},
		"weight_kg": [2.0, 7.0], "coin": 85, "catch_rate": 0.5,
		"desc": "Lurks in the kelp beds, all mouth and patience.",
	},
	"tiger_muskie": {
		"id": "tiger_muskie", "name": "Tiger Muskie", "rarity": "Rare", "region": "lake",
		"shape": "long", "pattern": "stripes",
		"palette": {"body": "#7a7a3f", "belly": "#e8d98f", "fin": "#4f4f26", "eye": "#141d27"},
		"features": ["fangs"],
		"weight_kg": [5.0, 18.0], "coin": 200, "catch_rate": 0.25,
		"desc": "The striped phantom of the weedy bays.",
	},
	"sturgeon": {
		"id": "sturgeon", "name": "Lake Sturgeon", "rarity": "Rare", "region": "lake",
		"shape": "long", "pattern": "scales",
		"palette": {"body": "#5a6672", "belly": "#c2ccd6", "fin": "#39424c", "eye": "#141d27"},
		"features": ["spikes", "whiskers"],
		"weight_kg": [20.0, 90.0], "coin": 320, "catch_rate": 0.2,
		"desc": "An armored relic older than the lake itself.",
	},
	"opaline_cichlid": {
		"id": "opaline_cichlid", "name": "Opaline Cichlid", "rarity": "Epic", "region": "lake",
		"shape": "round", "pattern": "sparkle",
		"palette": {"body": "#d98fc2", "belly": "#8fe0d4", "fin": "#9a5cb8", "eye": "#141d27"},
		"features": ["crest", "big_eye"],
		"weight_kg": [0.8, 2.2], "coin": 240, "catch_rate": 0.12,
		"desc": "Shimmers like a cut opal in the shallows.",
	},
	"hammerhead": {
		"id": "hammerhead", "name": "Hammerhead Shark", "rarity": "Rare", "region": "ocean",
		"shape": "shark", "pattern": "plain",
		"palette": {"body": "#4a6b7c", "belly": "#c2d8e2", "fin": "#2c4551", "eye": "#141d27"},
		"features": ["hammer", "spikes"],
		"weight_kg": [60.0, 200.0], "coin": 420, "catch_rate": 0.16,
		"desc": "Its strange head sweeps the deep for prey.",
	},
	"manta": {
		"id": "manta", "name": "Manta Ray", "rarity": "Rare", "region": "ocean",
		"shape": "ray", "pattern": "plain",
		"palette": {"body": "#2c4c66", "belly": "#dfeaf2", "fin": "#1a2f42", "eye": "#141d27"},
		"features": ["wings"],
		"weight_kg": [80.0, 300.0], "coin": 450, "catch_rate": 0.15,
		"desc": "A gliding giant that flies through the blue.",
	},
	"deep_angler": {
		"id": "deep_angler", "name": "Deep Sea Angler", "rarity": "Epic", "region": "ocean",
		"shape": "deep", "pattern": "glow",
		"palette": {"body": "#2a2438", "belly": "#4c3f62", "fin": "#171224", "eye": "#ffe08a"},
		"features": ["lantern", "fangs"],
		"weight_kg": [2.0, 9.0], "coin": 380, "catch_rate": 0.1,
		"desc": "It carries its own lantern into the dark.",
	},
	"viperfish": {
		"id": "viperfish", "name": "Viperfish", "rarity": "Epic", "region": "ocean",
		"shape": "shark", "pattern": "glow_veins",
		"palette": {"body": "#39424f", "belly": "#7c8fa8", "fin": "#222a36", "eye": "#ffe08a"},
		"features": ["fangs", "big_eye"],
		"weight_kg": [1.0, 3.5], "coin": 360, "catch_rate": 0.1,
		"desc": "Needle fangs in the midnight zone.",
	},
	"goblin_shark": {
		"id": "goblin_shark", "name": "Goblin Shark", "rarity": "Epic", "region": "ocean",
		"shape": "shark", "pattern": "speckle",
		"palette": {"body": "#b07c86", "belly": "#e8c6c9", "fin": "#7c4f5c", "eye": "#141d27"},
		"features": ["bill", "fangs"],
		"weight_kg": [40.0, 120.0], "coin": 520, "catch_rate": 0.08,
		"desc": "A living fossil with a phantom snout.",
	},
	"oarfish": {
		"id": "oarfish", "name": "Giant Oarfish", "rarity": "Legendary", "region": "ocean",
		"shape": "ribbon", "pattern": "sparkle",
		"palette": {"body": "#c9ccd6", "belly": "#f2f3f8", "fin": "#c23c4c", "eye": "#141d27"},
		"features": ["crest", "streamer"],
		"weight_kg": [30.0, 150.0], "coin": 900, "catch_rate": 0.035,
		"desc": "The sea serpent itself, draped in silver.",
	},
	"wahoo": {
		"id": "wahoo", "name": "Wahoo", "rarity": "Uncommon", "region": "open",
		"shape": "shark", "pattern": "stripes",
		"palette": {"body": "#3f8aa8", "belly": "#cfe8f2", "fin": "#2a5f78", "eye": "#141d27"},
		"weight_kg": [8.0, 30.0], "coin": 180, "catch_rate": 0.5,
		"desc": "A striped torpedo that hunts at full speed.",
	},
	"sailfish": {
		"id": "sailfish", "name": "Sailfish", "rarity": "Legendary", "region": "open",
		"shape": "long", "pattern": "plain",
		"palette": {"body": "#2c4c8a", "belly": "#a8c8e8", "fin": "#1c3160", "eye": "#141d27"},
		"features": ["sail", "bill"],
		"weight_kg": [30.0, 90.0], "coin": 950, "catch_rate": 0.035,
		"desc": "Its sail rises like a banner over the waves.",
	},
	# --- The monster: roams every water, and it bites back when you pull it in ---
	"volt_serpent": {
		"id": "volt_serpent", "name": "Volt Serpent", "rarity": "Legendary", "region": "open",
		"anywhere": true, "monster": true,
		"shape": "serpent", "pattern": "lightning",
		"palette": {"body": "#241c42", "belly": "#4fd7f2", "fin": "#38e0ff", "eye": "#ffe45c"},
		"features": ["big_eye", "fangs", "spikes", "glow"],
		"weight_kg": [12.0, 45.0], "coin": 1200, "catch_rate": 0.09,
		"desc": "A living lightning bolt. It bites back - and it is fast.",
	},
	# --- Weather fish: they only bite in their own weather (see fish_pool) ---
	"rain_dace": {
		"id": "rain_dace", "name": "Rain Dace", "rarity": "Common", "region": "pond",
		"weather": "rain",
		"shape": "minnow", "pattern": "sparkle",
		"palette": {"body": "#6f9fc9", "belly": "#d2e8f6", "fin": "#4a76a8", "eye": "#141d27"},
		"weight_kg": [0.1, 0.4], "coin": 22, "catch_rate": 0.5,
		"desc": "Dances at the surface when the rain falls.",
	},
	"rainbow_trout": {
		"id": "rainbow_trout", "name": "Rainbow Trout", "rarity": "Uncommon", "region": "river",
		"weather": "rain",
		"shape": "long", "pattern": "sparkle",
		"palette": {"body": "#7fb0c9", "belly": "#f2c6d8", "fin": "#5f86b0", "eye": "#141d27"},
		"weight_kg": [0.5, 2.2], "coin": 65, "catch_rate": 0.45,
		"desc": "Its colors shine brightest under the rain.",
	},
	"thunder_pike": {
		"id": "thunder_pike", "name": "Thunder Pike", "rarity": "Epic", "region": "lake",
		"weather": "storm",
		"shape": "long", "pattern": "lightning",
		"palette": {"body": "#3c4a66", "belly": "#a8c8e0", "fin": "#25324a", "eye": "#ffe08a"},
		"features": ["fangs", "spikes"],
		"weight_kg": [4.0, 15.0], "coin": 340, "catch_rate": 0.35,
		"desc": "Only hunts while the thunder rolls.",
	},
	"storm_herring": {
		"id": "storm_herring", "name": "Storm Herring", "rarity": "Rare", "region": "open",
		"weather": "storm",
		"shape": "minnow", "pattern": "glow_veins",
		"palette": {"body": "#4a6b8a", "belly": "#bfe4f2", "fin": "#2f4a66", "eye": "#141d27"},
		"weight_kg": [1.0, 4.0], "coin": 190, "catch_rate": 0.4,
		"desc": "Rides the storm swell in silver shoals.",
	},
	# --- Day / night specialists: they only bite at their own hour ---
	"sunrise_bream": {
		"id": "sunrise_bream", "name": "Sunrise Bream", "rarity": "Uncommon", "region": "pond",
		"time": "day",
		"shape": "round", "pattern": "bands",
		"palette": {"body": "#e89a63", "belly": "#f7d9a8", "fin": "#c56a4a", "eye": "#141d27"},
		"features": ["crest"],
		"weight_kg": [0.2, 0.8], "coin": 34, "catch_rate": 0.5,
		"desc": "Glows pink at first light, then hides for the day.",
	},
	"dawn_gar": {
		"id": "dawn_gar", "name": "Dawn Gar", "rarity": "Rare", "region": "lake",
		"time": "day",
		"shape": "long", "pattern": "speckle",
		"palette": {"body": "#7d9a72", "belly": "#e0ecc8", "fin": "#4d6b4d", "eye": "#d9b04c"},
		"features": ["fangs"],
		"weight_kg": [2.0, 8.0], "coin": 140, "catch_rate": 0.3,
		"desc": "Patrols the reeds while the sun is up.",
	},
	"moonfin_eel": {
		"id": "moonfin_eel", "name": "Moonfin Eel", "rarity": "Rare", "region": "river",
		"time": "night",
		"shape": "eel", "pattern": "glow_veins",
		"palette": {"body": "#273b58", "belly": "#9fc8d8", "fin": "#1c2c46", "eye": "#e6f4ff"},
		"features": ["lantern"],
		"weight_kg": [0.8, 3.5], "coin": 120, "catch_rate": 0.35,
		"desc": "A silver ribbon that only rises after moonrise.",
	},
	"ghost_carp": {
		"id": "ghost_carp", "name": "Ghost Carp", "rarity": "Epic", "region": "lake",
		"time": "night",
		"shape": "round", "pattern": "scales",
		"palette": {"body": "#c8d8e8", "belly": "#f2f7ff", "fin": "#8fa8c0", "eye": "#dfe9f5"},
		"features": ["glow", "streamer"],
		"weight_kg": [3.0, 12.0], "coin": 320, "catch_rate": 0.18,
		"desc": "A pale shape under the moon - blink and it is gone.",
	},
	"mist_herring": {
		"id": "mist_herring", "name": "Mist Herring", "rarity": "Rare", "region": "ocean",
		"weather": "rain",
		"shape": "minnow", "pattern": "sparkle",
		"palette": {"body": "#8fb0c8", "belly": "#e8f4ff", "fin": "#5f86a8", "eye": "#141d27"},
		"features": ["streamer"],
		"weight_kg": [0.4, 1.8], "coin": 160, "catch_rate": 0.4,
		"desc": "Schools in the grey rain-mist above the reef.",
	},
	"thunderhead_grouper": {
		"id": "thunderhead_grouper", "name": "Thunderhead Grouper", "rarity": "Epic", "region": "ocean",
		"weather": "storm",
		"shape": "round", "pattern": "storm",
		"palette": {"body": "#3d3560", "belly": "#b9bfd8", "fin": "#241f3a", "eye": "#ffe08a", "bolt": "#ffd447"},
		"features": ["spikes", "fangs", "big_mouth"],
		"weight_kg": [8.0, 30.0], "coin": 380, "catch_rate": 0.3,
		"desc": "Hides under the storm and hits like a wave.",
	},
	# --- Coconut Isle: a small tropical shore with its own fish ---
	"palm_sardine": {
		"id": "palm_sardine", "name": "Palm Sardine", "rarity": "Common", "region": "island",
		"shape": "minnow", "pattern": "bands",
		"palette": {"body": "#b8c8c8", "belly": "#f2f4e0", "fin": "#7f9eaa", "eye": "#141d27"},
		"bait_only": true,
		"weight_kg": [0.05, 0.2], "coin": 14, "catch_rate": 1.0,
		"desc": "A quick little silver flash under the palms.",
	},
	"coconut_crabfin": {
		"id": "coconut_crabfin", "name": "Coconut Crabfin", "rarity": "Uncommon", "region": "island",
		"shape": "round", "pattern": "spots",
		"palette": {"body": "#a96b3f", "belly": "#ead7af", "fin": "#73432c", "eye": "#f2d36b"},
		"features": ["spikes"],
		"weight_kg": [0.3, 1.2], "coin": 42, "catch_rate": 0.7,
		"desc": "A fish with a shell like a cracked coconut.",
	},
	"lagoon_parrot": {
		"id": "lagoon_parrot", "name": "Lagoon Parrotfish", "rarity": "Rare", "region": "island",
		"shape": "round", "pattern": "scales",
		"palette": {"body": "#3fa7a0", "belly": "#d5f0c4", "fin": "#e8848c", "eye": "#ffe08a"},
		"bait_only": true,
		"weight_kg": [1.0, 4.0], "coin": 150, "catch_rate": 0.45,
		"desc": "Its bright beak crunches the island reef.",
	},
	"isle_electric_ray": {
		"id": "isle_electric_ray", "name": "Isle Electric Ray", "rarity": "Epic", "region": "island",
		"shape": "ray", "pattern": "lightning",
		"palette": {"body": "#bd9160", "belly": "#f6e6c0", "fin": "#8a6339", "eye": "#ffe45c", "bolt": "#6fe7ff"},
		"features": ["glow", "whip_tail", "wings"],
		"bait_only": true,
		"weight_kg": [4.0, 14.0], "coin": 330, "catch_rate": 0.25,
		"desc": "It sleeps in the sand and wakes with a crackle.",
	},
	"treasure_grouper": {
		"id": "treasure_grouper", "name": "Treasure Grouper", "rarity": "Legendary", "region": "island",
		"shape": "round", "pattern": "checker",
		"palette": {"body": "#c08a32", "belly": "#fff0b8", "fin": "#7c5422", "eye": "#ffe45c"},
		"features": ["spikes", "big_eye"],
		"bait_only": true,
		"weight_kg": [12.0, 35.0], "coin": 720, "catch_rate": 0.1,
		"desc": "The island's old hoard, swimming in gold.",
	},
	# --- Angler Almanac species (v1.10). Six fish became sixty-eight. ---
	"amber_dace": {
		"id": "amber_dace", "name": "Amber Dace", "rarity": "Common", "region": "river",
		"shape": "minnow", "pattern": "plain", "time": "day",
		"palette": {"body": "#d9a24a", "belly": "#f6dfa8", "fin": "#a8742a", "eye": "#241a10"},
		"weight_kg": [0.10, 0.35], "coin": 22, "catch_rate": 0.95,
		"desc": "A sunlit amber dart that only rises in daylight.",
	},
	"moon_tench": {
		"id": "moon_tench", "name": "Moonlit Tench", "rarity": "Rare", "region": "lake",
		"shape": "long", "pattern": "bands", "time": "night",
		"palette": {"body": "#4f6b5a", "belly": "#c8d8b8", "fin": "#2f4638", "eye": "#dfe8c8"},
		"features": ["whiskers"],
		"weight_kg": [1.2, 3.2], "coin": 130, "catch_rate": 0.4,
		"desc": "A patient lake bottom-feeder that wakes under the moon.",
	},
	"gale_smelt": {
		"id": "gale_smelt", "name": "Gale Smelt", "rarity": "Uncommon", "region": "ocean",
		"shape": "minnow", "pattern": "stripes", "weather": "storm",
		"palette": {"body": "#8fa8b8", "belly": "#e4eef2", "fin": "#53697a", "eye": "#101820"},
		"weight_kg": [0.2, 0.9], "coin": 60, "catch_rate": 0.7,
		"desc": "Silver and storm-tossed. Only bites in a thunderstorm.",
	},
	# --- Harvest Feast seasonal species (v1.9). Only bite while the event
	# window is open; fish_pool() filters them by `season`. ---
	"pumpkinseed": {
		"id": "pumpkinseed", "name": "Pumpkinseed Sunny", "rarity": "Common", "region": "pond",
		"shape": "round", "pattern": "spots", "season": "harvest",
		"palette": {"body": "#e08a3c", "belly": "#f6d08a", "fin": "#b5622a", "eye": "#2a1a12"},
		"weight_kg": [0.15, 0.5], "coin": 30, "catch_rate": 1.0,
		"desc": "Round, speckled and glowing like a little pumpkin.",
	},
	"cranberry_darter": {
		"id": "cranberry_darter", "name": "Cranberry Darter", "rarity": "Uncommon", "region": "river",
		"shape": "minnow", "pattern": "stripes", "season": "harvest",
		"palette": {"body": "#9c3d54", "belly": "#e8a0a8", "fin": "#6d2438", "eye": "#2a1a12"},
		"weight_kg": [0.1, 0.4], "coin": 48, "catch_rate": 0.7,
		"desc": "A cranberry-red dart of the autumn current.",
	},
	"maple_koi": {
		"id": "maple_koi", "name": "Maple Leaf Koi", "rarity": "Rare", "region": "lake",
		"shape": "round", "pattern": "scales", "season": "harvest",
		"palette": {"body": "#b5562a", "belly": "#f0b45a", "fin": "#e08a3c", "eye": "#2a1a12"},
		"features": ["streamer"],
		"weight_kg": [0.8, 2.8], "coin": 130, "catch_rate": 0.4,
		"desc": "Rust-to-gold scales and fins like drifting streamers.",
	},
	"wattle_grouper": {
		"id": "wattle_grouper", "name": "Wattle Grouper", "rarity": "Epic", "region": "ocean",
		"shape": "round", "pattern": "speckle", "season": "harvest",
		"palette": {"body": "#a86432", "belly": "#e8c08a", "fin": "#6d3f24", "eye": "#f2c14e"},
		"features": ["fangs", "big_mouth"],
		"weight_kg": [4.0, 14.0], "coin": 280, "catch_rate": 0.22,
		"desc": "A copper deep-sea bruiser with a jaw full of fangs.",
	},
	"grand_tom": {
		"id": "grand_tom", "name": "The Grand Tom", "rarity": "Legendary", "region": "ocean",
		"shape": "round", "pattern": "bands", "season": "harvest",
		"anywhere": true, "time": "night",
		"palette": {"body": "#8a5a2a", "belly": "#d9a15a", "fin": "#c9532b", "eye": "#f2b03c"},
		"features": ["wings", "spikes"],
		"weight_kg": [6.0, 18.0], "coin": 700, "catch_rate": 0.05,
		"desc": "A bronze-and-umber legend that fans its tail in the dark.",
	},
	# --- Frost Fair seasonal species (v1.11). Same rule as the Feast: they
	# stay in the Index all year and only enter the bite pool while the
	# Fair runs, so the winter tables are not a separate fish book. ---
	"frost_minnow": {
		"id": "frost_minnow", "name": "Silver Frost Minnow", "rarity": "Common", "region": "pond",
		"shape": "minnow", "pattern": "plain", "season": "frost",
		"palette": {"body": "#a9c4d8", "belly": "#e6f2fa", "fin": "#7d9bb2", "eye": "#1b2733"},
		"weight_kg": [0.02, 0.08], "coin": 26, "catch_rate": 1.0,
		"desc": "A pale sliver that shelters under the first skin of ice.",
	},
	"lantern_smeltt": {
		"id": "lantern_smeltt", "name": "Lantern Smelt", "rarity": "Uncommon", "region": "river",
		"shape": "minnow", "pattern": "spots", "season": "frost",
		"palette": {"body": "#d9a95a", "belly": "#f7e6bc", "fin": "#b07a3c", "eye": "#2a2018"},
		"weight_kg": [0.08, 0.3], "coin": 52, "catch_rate": 0.7,
		"desc": "Drawn to the lantern light strung along the frozen bank.",
	},
	"glass_perch": {
		"id": "glass_perch", "name": "Glass Perch", "rarity": "Rare", "region": "lake",
		"shape": "round", "pattern": "scales", "season": "frost",
		"palette": {"body": "#8fc7c2", "belly": "#e2f6f2", "fin": "#5f9a9a", "eye": "#163038"},
		"weight_kg": [0.6, 2.2], "coin": 140, "catch_rate": 0.4,
		"features": ["streamer"],
		"desc": "Almost transparent under the ice; its scales catch the fair lights.",
	},
	"ember_burbot": {
		"id": "ember_burbot", "name": "Ember Burbot", "rarity": "Epic", "region": "ocean",
		"shape": "round", "pattern": "speckle", "season": "frost",
		"palette": {"body": "#8a5a4a", "belly": "#e0b090", "fin": "#5f3a30", "eye": "#f2c14e"},
		"weight_kg": [3.0, 11.0], "coin": 300, "catch_rate": 0.22,
		"features": ["fangs", "big_mouth"],
		"desc": "A warm-blooded bottom feeder that glows faintly in the trench dark.",
	},
	"frost_pike": {
		"id": "frost_pike", "name": "The Frost Pike", "rarity": "Legendary", "region": "lake",
		"shape": "minnow", "pattern": "bands", "season": "frost",
		"anywhere": true, "time": "night",
		"palette": {"body": "#4f7f9c", "belly": "#cfe6f2", "fin": "#8fc7e0", "eye": "#e8f6ff"},
		"features": ["spikes", "streamer"],
		"weight_kg": [5.0, 16.0], "coin": 720, "catch_rate": 0.05,
		"desc": "The Fair's legend: a long blue pike that only hunts under the ice at night.",
	},
}

static func fish_data(fish_id: String) -> Dictionary:
	return FISH.get(fish_id, {})

static func fish_by_region(region: String, season := "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for fid in FISH.keys():
		var f: Dictionary = FISH[fid]
		if f.get("region") != region:
			continue
		if not _season_match(f, season):
			continue
		out.append(f)
	return out

## Every species in the book, seasonal ones included, year round. The Fish
## Index and its completion bar read this so the collection never shrinks on
## Dec 2 and jumps back to 68 on Nov 22 (the Almanac's 204 mastery points
## already assume all 68). Only the fishing pool is season-gated.
static func all_ids(_season := "") -> Array:
	var out: Array = []
	for fid in FISH.keys():
		out.append(fid)
	return out

## Ids that can actually bite right now. Keep this for spawn tables; anything
## that counts the *collection* wants all_ids().
static func season_ids(season := "") -> Array:
	var out: Array = []
	for fid in FISH.keys():
		if _season_match(FISH[fid], season):
			out.append(fid)
	return out

## Everything the player can currently catch: seasonal species only while
## their season is running. Fishing pools use this; the Index does not.
static func available_ids(season := "") -> Array:
	return season_ids(season)

static func _season_match(f: Dictionary, season: String) -> bool:
	var need := String(f.get("season", ""))
	if need == "":
		return true
	return need == season

## Everything that can bite at a spot: the region's own table plus the
## roaming monsters (fish flagged "anywhere"), filtered by the weather and
## the hour. A fish with a "weather" tag only bites in that weather; one
## with a "time" tag only bites by day or by night.
static func fish_pool(region: String, weather := "", night := false, season := "",
		zone := "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var base_region := "open" if region == "open" or region.begins_with("open_") else region
	for f in fish_by_region(base_region, season):
		var fish_zone := String(f.get("zone", ""))
		# Zone-specific fish only appear in their own open-water zone. Fish
		# without a zone (and roaming monsters) appear in every zone.
		if zone != "" and fish_zone != "" and fish_zone != zone:
			continue
		if zone == "" and fish_zone != "":
			continue
		out.append(f)
	for fid in FISH.keys():
		var roaming: Dictionary = FISH[fid]
		if bool(roaming.get("anywhere", false)) and _season_match(roaming, season) \
				and not out.has(roaming):
			out.append(roaming)
	var filtered: Array[Dictionary] = []
	for f in out:
		var need := String(f.get("weather", ""))
		if need != "" and need != weather:
			continue
		var need_time := String(f.get("time", ""))
		if need_time == "night" and not night:
			continue
		if need_time == "day" and night:
			continue
		filtered.append(f)
	return filtered
