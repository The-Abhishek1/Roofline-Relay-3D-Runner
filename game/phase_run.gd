extends RefCounted

const Courses = preload("res://game/courses.gd")
const Endless = preload("res://game/endless.gd")

const FINISH := 485
const TRACK_SEED := 28173
const CYAN_TILE := "C"
const AMBER_TILE := "A"
const GATES := {
	4: "CCC", 7: "oAC", 10: "AAA", 13: "CoA", 16: "CCC", 19: "Aoo", 22: "AAA",
	26: "CCo", 29: "CCC", 32: "oAA", 35: "AAA", 39: "CAC", 42: "CCC", 45: "AAA",
}
const BASE_POINTS := 90
const CHAIN_GOAL := 6
const REWARDS := [35, 45, 70]
const RECORDS_LIMIT := 5

var active := CYAN_TILE
var passed := 0
var chain := 0
var best_chain := 0
var points := 0
var _gate_rows := GATES.keys()
var _gate_index := 0
var _matched := false

func other_phase() -> String:
	return AMBER_TILE if active == CYAN_TILE else CYAN_TILE

func toggle() -> void:
	active = other_phase()

func next_gate() -> int:
	return _gate_rows[_gate_index] if _gate_index < _gate_rows.size() else -1

func match_panel(tile: String) -> bool:
	if tile != active:
		return false
	_matched = true
	return true

func finish_gate() -> int:
	_gate_index += 1
	if not _matched:
		chain = 0
		return 0
	_matched = false
	passed += 1
	chain += 1
	best_chain = maxi(best_chain, chain)
	var earned := BASE_POINTS * multiplier()
	points += earned
	return earned

func multiplier() -> int:
	return Endless.multiplier(chain)

func clear_goals() -> int:
	var goals := 1
	if best_chain >= CHAIN_GOAL:
		goals |= 2
	if passed == GATES.size():
		goals |= 4
	return goals

static func is_panel(tile: String) -> bool:
	return tile == CYAN_TILE or tile == AMBER_TILE

static func label(tile: String) -> String:
	return "Cyan" if tile == CYAN_TILE else "Amber"

static func ink(tile: String) -> Color:
	return Color("#8eeaff") if tile == CYAN_TILE else Color("#ffc368")

static func rows() -> Array[String]:
	var count := floori((FINISH - Courses.FIRST_ROW) / Courses.ROW_SPACING) + 1
	var layout: Array[String] = []
	for chunk in ceili(float(count) / Endless.ROWS_PER_CHUNK):
		layout.append_array(Endless.generate(TRACK_SEED, chunk, false))
	layout.resize(count)
	for row in GATES:
		layout[row] = GATES[row]
	layout[count - 1] = "ooo"
	return layout
