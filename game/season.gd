extends RefCounted

const Daily = preload("res://game/daily.gd")

const FIRST_DAY := 20787
const DAYS := 28
const SKYLINE := "skyline_kit"
const SCOUT := "dune_scout"
const LANTERN := "lantern_runner"
const REWARDS := [
	{"id": SKYLINE, "name": "Skyline Kit", "xp": 250, "credits": 25, "color": Color("#8cedff")},
	{"id": SCOUT, "name": "Dune Scout", "xp": 950, "credits": 50, "color": Color("#ffc57f")},
	{"id": LANTERN, "name": "Lantern Runner", "xp": 2200, "credits": 80, "color": Color("#b6ffbc")},
]
const MAX_XP := 2200

static func id_for(day: int) -> int:
	return maxi(0, floori(float(day - FIRST_DAY) / DAYS))

static func ends_on(id: int) -> String:
	return Daily.date_label(FIRST_DAY + (id + 1) * DAYS)

static func run_xp(packages: int, trails: int, cup_finished: bool) -> int:
	return packages * 3 + trails * 40 + (180 if cup_finished else 0)
