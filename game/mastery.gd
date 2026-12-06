extends RefCounted

const Courses = preload("res://game/courses.gd")
const TITLES := ["Package Collector", "Air Courier", "Stunt Specialist"]
const COUNT := 3
const ALL := (1 << COUNT) - 1

var packages := 0
var air_packages := 0
var vaults := 0
var slides := 0
var gap_jumps := 0

func record_stunt(tile: String) -> void:
	match tile:
		"J": vaults += 1
		"S": slides += 1
		"G", "*": gap_jumps += 1

func values() -> Array[int]:
	return [packages, air_packages, vaults + slides + gap_jumps]

static func targets(level: int) -> Array[int]:
	var rows: Array = Courses.LEVELS[level]["rows"]
	var lime_packages := 0
	for row: String in rows:
		lime_packages += row.count("*")
	return [ceili(rows.size() * 0.58), ceili(lime_packages * 0.5), ceili(rows.size() * 0.22)]

static func goal_reward(level: int, goal: int) -> int:
	return 25 + 10 * Courses.page(level) + 5 * goal

static func earned_mask(level: int, progress: Array[int]) -> int:
	var goals := targets(level)
	var mask := 0
	for goal in COUNT:
		if progress[goal] >= goals[goal]:
			mask |= 1 << goal
	return mask

static func count(mask: int) -> int:
	var earned := 0
	for goal in COUNT:
		earned += int((mask & (1 << goal)) != 0)
	return earned
