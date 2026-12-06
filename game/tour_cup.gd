extends RefCounted

const Circuit = preload("res://game/circuit.gd")
const Daily = preload("res://game/daily.gd")
const FrontierCourse = preload("res://game/frontier_course.gd")
const WorldTour = preload("res://game/world_tour.gd")

const FINISH := WorldTour.FIRST_STAGE + WorldTour.STAGE_LENGTH * WorldTour.STAGES_PER_LAP
const REWARD := 60
const RULES := 1
const PAD_ROWS := [[4, 12], [6, 13], [3, 12], [4, 12]]

var week: int
var rival: Dictionary
var splits := PackedInt32Array()
var rank := 0
var faster := false
var online: Dictionary = {}

func _init(start_week: int, ghost: Dictionary = {}) -> void:
	week = start_week
	rival = ghost

static func seed_for(week_start: int) -> int:
	return week_start * 39217 + 216893

static func week_label(week_start: int) -> String:
	return "%s to %s UTC" % [Daily.date_label(week_start), Daily.date_label(week_start + Circuit.WEEK_DAYS - 1)]

static func rows(seed_value: int, stage: int, route: FrontierCourse.Route) -> Array[String]:
	var layout := WorldTour.rows(seed_value, stage, route)
	for index: int in PAD_ROWS[stage]:
		var row := layout[index]
		# Keep a package lane open when installing a pad, even on the faster route.
		var package_lane := row.find("o")
		var lane := posmod(package_lane + 1 + ((seed_value ^ stage ^ index) & 1), 3)
		layout[index] = row.left(lane) + "B" + row.substr(lane + 1)
	return layout
