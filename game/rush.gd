extends RefCounted

const Endless = preload("res://game/endless.gd")

const START_TIME := 16.0
const MAX_TIME := 24.0
const GATE_TIME := 4.0
const GATE_FIRST := 104.0
const GATE_SPACING := 120.0
const STUNT_TIME := 0.75
const CHAIN_TIME := 1.50
const CHAIN_WINDOW := 4.5
const SCORECARD_LIMIT := 5
const MILESTONES := [
	{"distance": 250, "credits": 25},
	{"distance": 600, "credits": 50},
	{"distance": 1000, "credits": 75},
]

var time_left := START_TIME
var gates := 0
var chain := 0
var longest_chain := 0
var stunts := 0
var points := 0
var _chain_left := 0.0

static func speed(distance: float) -> float:
	return minf(14.2 + distance * 0.021, Endless.MAX_SPEED)

static func rows(run_seed: int, chunk: int) -> Array[String]:
	if chunk == 0:
		return [".o.", "Jo.", "ooS", ".oJ", "JJJ", "ooo", "SoJ", "ooG", "SSS", ".o."]
	var tiles := Endless.generate(run_seed, chunk, false)
	# Keep regular rooftops between full-width stunt obstacles so runners can recover.
	var patterns := ["JJJ", "SSS", "GGG"]
	tiles[4] = patterns[chunk % patterns.size()]
	tiles[8] = patterns[(chunk + 1) % patterns.size()]
	return tiles

static func gate_distance(index: int) -> float:
	return GATE_FIRST + index * GATE_SPACING

static func next_milestone(distance: int) -> Dictionary:
	for milestone in MILESTONES:
		if distance < int(milestone["distance"]):
			return milestone
	return {}

func tick(delta: float) -> bool:
	time_left = maxf(0.0, time_left - delta)
	_chain_left = maxf(0.0, _chain_left - delta)
	if _chain_left <= 0.0:
		chain = 0
	return time_left > 0.0

func cross_gates(distance: float) -> float:
	var previous := time_left
	while distance >= gate_distance(gates):
		gates += 1
		_add_time(GATE_TIME)
	return time_left - previous

func clear_stunt() -> float:
	stunts += 1
	chain += 1
	longest_chain = maxi(longest_chain, chain)
	_chain_left = CHAIN_WINDOW
	points += 70 * multiplier()
	var bonus := CHAIN_TIME if chain % 3 == 0 else 0.0
	return _add_time(STUNT_TIME + bonus)

func multiplier() -> int:
	return mini(4, 1 + floori(maxi(0, chain - 1) * 0.5))

func chain_progress() -> float:
	return _chain_left / CHAIN_WINDOW

func _add_time(seconds: float) -> float:
	var previous := time_left
	time_left = minf(MAX_TIME, time_left + seconds)
	return time_left - previous
