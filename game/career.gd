extends RefCounted

const RANKS := [
	{"name": "Rookie", "xp": 0, "credits": 0},
	{"name": "Courier", "xp": 120, "credits": 30},
	{"name": "Pathfinder", "xp": 300, "credits": 40},
	{"name": "Dispatch Lead", "xp": 570, "credits": 50},
	{"name": "Rooftop Ace", "xp": 960, "credits": 65},
	{"name": "Captain", "xp": 1500, "credits": 85},
	{"name": "Skyline Pro", "xp": 2250, "credits": 110},
	{"name": "Relay Legend", "xp": 3200, "credits": 150},
]

static func rank(xp: int) -> int:
	for index in range(RANKS.size() - 1, 0, -1):
		if xp >= RANKS[index]["xp"]:
			return index
	return 0

static func run_xp(distance: int, packages: int, completed: bool) -> int:
	return floori(distance / 5.0) + packages * 3 + (30 if completed else 0)
