extends RefCounted

const Courses = preload("res://game/courses.gd")

const MAX_MOMENTUM := 4
const SPEED_PER_LEVEL := 0.80
const REWARDS := [0, 15, 20, 35]
const GOLD_PACE_BONUS := [2.05, 1.55, 1.20]

var momentum := 0
var _picked_up := false

func collect_package() -> void:
	if not _picked_up:
		momentum = mini(momentum + 1, MAX_MOMENTUM)
		_picked_up = true

func leave_row() -> void:
	if not _picked_up:
		momentum = 0
	_picked_up = false

func speed_bonus() -> float:
	return momentum * SPEED_PER_LEVEL

static func rows(level: int) -> Array[String]:
	var forward: Array = Courses.LEVELS[level]["rows"]
	var backwards: Array[String] = []
	for index in range(forward.size() - 1, -1, -1):
		var row: String = forward[index]
		backwards.append(row[2] + row[1] + row[0])
	return backwards

static func target_time(level: int, medal: int) -> int:
	var pace: float = Courses.LEVELS[level]["speed"]
	pace += GOLD_PACE_BONUS[Courses.page(level)] if medal == Courses.Medal.GOLD else 0.65
	return ceili(100.0 * Courses.finish_distance(level) / pace) * 10

static func medal_for_time(level: int, elapsed_ms: int) -> int:
	if elapsed_ms <= 0:
		return Courses.Medal.NONE
	if elapsed_ms <= target_time(level, Courses.Medal.GOLD):
		return Courses.Medal.GOLD
	if elapsed_ms <= target_time(level, Courses.Medal.SILVER):
		return Courses.Medal.SILVER
	return Courses.Medal.BRONZE

static func reward(previous: int, earned: int) -> int:
	var total := 0
	for medal in range(previous + 1, earned + 1):
		total += int(REWARDS[medal])
	return total
