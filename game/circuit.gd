extends RefCounted

const Courses = preload("res://game/courses.gd")

const WEEK_DAYS := 7
const RECORDS_LIMIT := 5
const FIRST_FINISH_REWARD := 90

var week: int
var levels: PackedInt32Array
var legs: Array[Dictionary] = []
var score := 0
var time_ms := 0
var xp := 0
var credits := 0

func _init(start_week: int) -> void:
	week = start_week
	levels = lineup(week)

static func week_start(day: int) -> int:
	# The Unix epoch began on Thursday, three days after Monday.
	return day - posmod(day + 3, WEEK_DAYS)

static func lineup(start_week: int) -> PackedInt32Array:
	# Advance through all 27 combinations while changing every tier each week.
	var rotation := posmod(floori((start_week - 4) / 7.0) * 13, 27)
	return PackedInt32Array([rotation % 3, 3 + floori(rotation / 3.0) % 3, 6 + floori(rotation / 9.0)])

static func target(start_week: int, medal: String) -> int:
	var points := 0
	for level in lineup(start_week):
		points += int(Courses.LEVELS[level][medal])
	return points

static func medal(start_week: int, points: int) -> String:
	if points >= target(start_week, "gold"):
		return "Gold"
	if points >= target(start_week, "silver"):
		return "Silver"
	return "Bronze"

static func ranks_before(a: Dictionary, b: Dictionary) -> bool:
	if a["score"] != b["score"]:
		return int(a["score"]) > int(b["score"])
	return int(a["time_ms"]) < int(b["time_ms"])

func add_leg(completed: bool, leg_score: int, elapsed_ms: int) -> void:
	legs.append({"completed": completed, "score": leg_score, "time_ms": elapsed_ms})
	score += leg_score
	time_ms += elapsed_ms

func cleared() -> bool:
	return legs.size() == levels.size() and legs.back()["completed"]

func can_continue() -> bool:
	return not legs.is_empty() and legs.size() < levels.size() and legs.back()["completed"]
