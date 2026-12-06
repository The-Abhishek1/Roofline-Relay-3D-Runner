extends RefCounted

const LANE_WIDTH := 2.35
const FIRST_ROW := 19.0
const ROW_SPACING := 10.0
const GAP_HALF_LENGTH := 1.75
const COURSES_PER_PAGE := 3
const CITY := 0
const EXPERT := 1
const MASTER := 2
const PAGES := ["City", "Expert", "Master"]
const MASTER_FIRST := MASTER * COURSES_PER_PAGE
const MASTER_REWARD := 100
const SWEEPER_ROW := "WWW"
const SWEEPER_PERIOD := 2.64
const SWEEPER_REACH := 1.10
const SWEEPER_HALF_DEPTH := 0.66
const BOOST_SPEED := 3.2
const BOOST_SECONDS := 2.4
const SPLIT_COUNT := 2
const PRACTICE_SECTIONS := 3
const PRACTICE_SLOW_PACE := 0.75

enum Medal { NONE, BRONZE, SILVER, GOLD }
const MEDALS := ["", "Bronze", "Silver", "Gold"]

# A dot is a clear lane. o is a package, J a low rail, S an overhead beam,
# G a gap, and * a gap with a high-value package suspended above it.
# X is a cargo barricade, B a boost strip, and WWW a moving cargo row.
const LEVELS := [
	{
		"name": "The Takeoff",
		"speed": 10.5,
		"silver": 1000,
		"gold": 1250,
		"sky": ["#493854", "#d28d8a"],
		"rows": [
			".o.", "Joo", "oJo", ".So", "o.o", "Go.", "o*o", "SoJ",
			".Jo", "oSG", "Goo", "JoS", "o*o", "GJo", ".o."
		]
	},
	{
		"name": "Crosswind",
		"speed": 12.5,
		"silver": 1300,
		"gold": 1650,
		"sky": ["#343653", "#b77e8c"],
		"rows": [
			".oJ", "GoS", "oJ.", "S*o", "oJG", "GSo", "o*J", "SoG",
			"JSo", "ooG", "GJo", "o*S", "SoJ", "JGo", "oJS", "G*o",
			"oSJ", ".o."
		]
	},
	{
		"name": "Night Express",
		"speed": 14.5,
		"silver": 1520,
		"gold": 1920,
		"sky": ["#262e4d", "#967992"],
		"rows": [
			"oJG", "SoJ", "G*o", "oSG", "JSo", "oGJ", "S*o", "GoS",
			"oJS", "GJo", "J*o", "oSG", "SoJ", "GoS", "JSo", "oGJ",
			"S*o", "GoJ", "oJS", "G*o", "SJo", ".o."
		]
	},
	{
		"name": "Switchyard",
		"speed": 15.5,
		"silver": 1500,
		"gold": 2100,
		"sky": ["#382741", "#d78f80"],
		"buildings": ["#514c60", "#6a4f59"],
		"rows": [
			".o.", "XoJ", "oXB", "oS.", "X*o", "oXJ", "SoX", "J*o",
			"SSS", "ooo", "XBo", "oXG", "JoX", "o*X", "XoS", "JJJ",
			"ooo", "BoX", "XXo", "o*J", "SoX", "Joo", "XoB", "oX*",
			"oSo", ".o."
		]
	},
	{
		"name": "Stormglass",
		"speed": 16.8,
		"silver": 1760,
		"gold": 2260,
		"sky": ["#233748", "#709b98"],
		"buildings": ["#324d61", "#426569"],
		"rows": [
			".o.", "BoX", "XoS", "oX*", "XoJ", "GGG", "ooo", "oBX",
			"SXo", "J*o", "XoS", "oXX", "SSS", "ooo", "JBo", "X*o",
			"oXS", "So*", "ooJ", "JJJ", "ooo", "BoX", "XXo", "oX*",
			"XoG", "GoX", "X*o", "SSS", "ooB", ".o."
		]
	},
	{
		"name": "Apex Relay",
		"speed": 18.0,
		"silver": 1930,
		"gold": 2530,
		"sky": ["#233057", "#756fba"],
		"buildings": ["#40445e", "#51436c"],
		"rows": [
			".o.", "XBo", "oXJ", "S*o", "JoX", "JJJ", "ooB", "XXo",
			"oXS", "X*o", "oJX", "SSS", "ooo", "BoX", "oX*", "XoG",
			"GGG", "ooo", "XBo", "oSX", "J*X", "XoX", "SSS", "ooo",
			"oBX", "Xo*", "ooX", "JJJ", "ooo", "BoX", "XXo", "oX*",
			"XoS", ".o."
		]
	},
	{
		"name": "Freightline",
		"speed": 18.4,
		"silver": 1800,
		"gold": 2240,
		"sky": ["#382840", "#d18d65"],
		"buildings": ["#494961", "#57435c"],
		"rows": [
			".o.", "Xo.", "XoJ", ".oS", "WWW", "ooo", "oB.", "Xo*",
			"oXJ", "SSS", "ooo", "S*o", "XoJ", "WWW", "ooo", "oXG",
			"JoB", "X*o", "oXJ", "GGG", "ooo", "XBo", "oSX", "WWW",
			"ooo", "J*o", "oXJ", "JJJ", "ooo", "BoX", "Xo*", "WWW",
			"ooo", ".o."
		]
	},
	{
		"name": "Glassworks",
		"speed": 19.2,
		"silver": 2000,
		"gold": 2550,
		"sky": ["#1f3750", "#83c1bf"],
		"buildings": ["#3a5d6c", "#455577"],
		"rows": [
			".o.", "BoX", "XoJ", "S*o", "oXJ", "WWW", "ooo", "oXS",
			"J*o", "XoJ", "JJJ", "ooo", "XBo", "oX*", "oGo", "WWW",
			"ooo", "oSJ", "X*o", "Joo", "SSS", "ooo", "BoX", "oX*",
			"XoJ", "GGG", "ooo", "WWW", "ooo", "J*o", "XoS", "BoX",
			"S*o", "XoJ", "WWW", "ooo", ".o."
		]
	},
	{
		"name": "Skyworks",
		"speed": 20.0,
		"silver": 2240,
		"gold": 2780,
		"sky": ["#211944", "#a17faa"],
		"buildings": ["#434569", "#61466d"],
		"rows": [
			".o.", "XBo", "oXJ", "S*o", "JoX", "WWW", "ooo", "oXS",
			"X*o", "oJX", "SSS", "ooo", "BoX", "oX*", "XoG", "WWW",
			"ooo", "XBo", "oSX", "J*X", "XoX", "GGG", "ooo", "WWW",
			"ooo", "oBX", "XoJ", "o*X", "XoS", "JJJ", "ooo", "BoX",
			"XXo", "oX*", "WWW", "ooo", "GGG", "ooo", "J*o", "XoS",
			"WWW", ".o."
		]
	}
]

static func page(level: int) -> int:
	return floori(float(level) / COURSES_PER_PAGE)

static func sweeper_x(row: int, time: float) -> float:
	var phase := row * 0.89
	return sin(time * TAU / SWEEPER_PERIOD + phase) * LANE_WIDTH

static func sweeper_blocks(row: int, time: float, x: float) -> bool:
	return absf(x - sweeper_x(row, time)) < SWEEPER_REACH

static func sweeper_safe_lane(row: int, arrival: float) -> int:
	return 0 if sweeper_x(row, arrival) >= 0.0 else 2

static func row_distance(row: int) -> float:
	return FIRST_ROW + ROW_SPACING * row

static func finish_distance(level: int) -> float:
	return row_distance(LEVELS[level]["rows"].size() - 1) + 13.0

static func split_distance(finish: float, index: int) -> float:
	return finish * (index + 1) / (SPLIT_COUNT + 1)

static func practice_first_row(level: int, section: int) -> int:
	return floori(float(LEVELS[level]["rows"].size()) * section / PRACTICE_SECTIONS)

static func practice_start(level: int, section: int) -> float:
	# Leave space after the preceding hazard and enough runway for the first jump.
	return 0.0 if section == 0 else row_distance(practice_first_row(level, section)) - 7.4

static func practice_finish(level: int, section: int) -> float:
	if section == PRACTICE_SECTIONS - 1:
		return finish_distance(level)
	return row_distance(practice_first_row(level, section + 1)) - ROW_SPACING * 0.5

static func replay_signature(level: int) -> String:
	var course: Dictionary = LEVELS[level]
	var signature := "%s|%f|%f|%f|%f" % ["".join(course["rows"]), course["speed"], finish_distance(level),
		BOOST_SPEED, BOOST_SECONDS]
	if SWEEPER_ROW in course["rows"]:
		signature += "|sweeper1|%f|%f|%f" % [SWEEPER_PERIOD, SWEEPER_REACH, SWEEPER_HALF_DEPTH]
	return signature.sha256_text()

static func time_label(milliseconds: int) -> String:
	return "%.2f s" % (milliseconds / 1000.0)

static func medal(level: int, score: int, revived: bool) -> int:
	if score >= int(LEVELS[level]["gold"]) and not revived:
		return Medal.GOLD
	if score >= int(LEVELS[level]["silver"]):
		return Medal.SILVER
	return Medal.BRONZE

static func lane_x(lane: int) -> float:
	return (lane - 1) * LANE_WIDTH

static func is_gap(tile: String) -> bool:
	return tile == "G" or tile == "*"

static func is_clear(tile: String) -> bool:
	return tile in [".", "o", "H", "M", "B"]
