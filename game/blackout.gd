extends RefCounted

const Courses = preload("res://game/courses.gd")
const Endless = preload("res://game/endless.gd")

const FINISH := 420.0
const TRACK_SEED := 1927
const MAX_CHARGE := 100.0
const START_CHARGE := 50.0
const LOW_DRAIN := 3.25
const HIGH_DRAIN := 7.0
const CELL_CHARGE := 22.0
const CELL_POINTS := 100
const RECORDS_LIMIT := 5

var charge := START_CHARGE
var high_beam := false
var cells := 0

func tick(delta: float) -> bool:
	var drain := HIGH_DRAIN if high_beam else LOW_DRAIN
	charge = maxf(0.0, charge - drain * delta)
	return charge > 0.0

func collect_cell() -> void:
	charge = minf(MAX_CHARGE, charge + CELL_CHARGE)
	cells += 1

func reserve_bonus() -> int:
	return floori(charge) * 4

static func rows() -> Array[String]:
	var count := floori((FINISH - Courses.FIRST_ROW) / Courses.ROW_SPACING) + 1
	var layout: Array[String] = []
	for chunk in ceili(float(count) / Endless.ROWS_PER_CHUNK):
		layout.append_array(Endless.generate(TRACK_SEED, chunk, false))
	layout.resize(count)
	for index in range(4, count - 2, 8):
		var row := layout[index]
		var pickup := row.find("o") if index % 16 == 4 else row.rfind("o")
		layout[index] = row.left(pickup) + "E" + row.substr(pickup + 1)
	layout[count - 2] = "ooo"
	layout[count - 1] = "ooo"
	return layout
