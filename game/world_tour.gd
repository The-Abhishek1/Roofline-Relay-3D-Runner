extends RefCounted

const Courses = preload("res://game/courses.gd")
const Endless = preload("res://game/endless.gd")
const FrontierCourse = preload("res://game/frontier_course.gd")

enum Biome { CITY, FOREST, DESERT, VILLAGE }

const BIOMES := ["City", "Forest", "Desert", "Village"]
const INKS := [Color("#9beafe"), Color("#65ffde"), Color("#ffd08b"), Color("#f6ab91")]
const REWARDS := [15, 25, 35, 45]
const ROWS_PER_STAGE := 2 * Endless.ROWS_PER_CHUNK
const STAGE_LENGTH := ROWS_PER_STAGE * Courses.ROW_SPACING
const FIRST_STAGE := Courses.FIRST_ROW - Courses.ROW_SPACING * 0.5
const STAGES_PER_LAP := Biome.VILLAGE + 1
const FORK_NOTICE := 43.0
const ROUTE_NAMES := [["Service Deck", "Skywalk"], ["Riverbank", "Canopy"],
	["Canyon Floor", "Mesa Ridge"], ["Market Lane", "Bell Tower"]]
const HIGH_BONUSES := [110, FrontierCourse.CANOPY_BONUS, 140, 125]
const HIGH_ROWS := {
	Biome.CITY: ["o*o", "JoS", "ooo", "SSS", "o*o", "XoJ", "JJJ", "ooo"],
	Biome.DESERT: ["GGG", "ooo", "Do.", "o*o", "oDo", "ooo", "GGG", "ooo"],
	Biome.VILLAGE: ["VVV", "ooo", "JoV", "o*o", "oVo", "ooo", "GGG", "ooo"],
}

var fork_stage := -1
var fork_route: FrontierCourse.Route = FrontierCourse.Route.APPROACH
var bonus_points := 0
var trails_cleared := 0
var new_best := false
var _cup_course: bool

func _init(cup_course: bool = false) -> void:
	_cup_course = cup_course

func choose_route(distance: float, x: float) -> bool:
	var stage := stage_at(distance)
	if (_cup_course and biome(stage) != Biome.FOREST) or stage == fork_stage or distance < fork_distance(stage):
		return false
	fork_stage = stage
	fork_route = FrontierCourse.Route.CANOPY if x > Courses.LANE_WIDTH * 0.5 else FrontierCourse.Route.RIVERBANK
	return true

func clear_trail(previous: float, distance: float) -> bool:
	if fork_stage < 0:
		return false
	var merge := merge_distance(fork_stage)
	if previous >= merge or distance < merge:
		return false
	trails_cleared += 1
	bonus_points += trail_bonus(fork_stage, fork_route)
	return true

func path_center(distance: float) -> Vector2:
	if stage_at(distance) != fork_stage:
		return Vector2.ZERO
	return trail_center(distance, fork_stage, fork_route)

func pickup_id(row: int, lane: int) -> int:
	var stage := floori(float(row) / ROWS_PER_STAGE)
	var route := fork_route if stage == fork_stage else FrontierCourse.Route.APPROACH
	return package_key(row, lane, route)

func upcoming_stage(distance: float) -> int:
	var stage := stage_at(distance)
	if _cup_course:
		if biome(stage) == Biome.CITY:
			return stage + 1
		return stage if biome(stage) == Biome.FOREST and stage != fork_stage else -1
	return stage if stage != fork_stage else stage + 1

func upcoming_fork(distance: float) -> float:
	var stage := upcoming_stage(distance)
	return fork_distance(stage) if stage >= 0 else -1.0

static func stage_start(stage: int) -> float:
	return FIRST_STAGE + stage * STAGE_LENGTH

static func trail_center(distance: float, stage: int, route: FrontierCourse.Route) -> Vector2:
	if biome(stage) == Biome.FOREST:
		return FrontierCourse.center(distance - fork_origin(stage), route)
	if route == FrontierCourse.Route.APPROACH:
		return Vector2.ZERO
	var fork := fork_distance(stage)
	var merge := merge_distance(stage)
	var blend := smoothstep(fork, fork + 22.0, distance) * (1.0 - smoothstep(merge - 22.0, merge, distance))
	var height := 3.6 if biome(stage) == Biome.CITY else 2.6
	return (Vector2(6.3, height) if route == FrontierCourse.Route.CANOPY else Vector2(-6.3, 0.0)) * blend

static func stage_at(distance: float) -> int:
	return maxi(0, floori((distance - stage_start(0)) / STAGE_LENGTH))

static func biome(stage: int) -> int:
	return posmod(stage, BIOMES.size())

static func fork_distance(stage: int) -> float:
	return stage_start(stage) + fork_row(stage) * Courses.ROW_SPACING

static func fork_row(stage: int) -> int:
	return 1 if biome(stage) == Biome.FOREST else 6

static func merge_row(stage: int) -> int:
	return ROWS_PER_STAGE - (1 if biome(stage) == Biome.FOREST else 2)

static func merge_distance(stage: int) -> float:
	return stage_start(stage) + merge_row(stage) * Courses.ROW_SPACING

static func trail_name(stage: int, route: FrontierCourse.Route) -> String:
	return ROUTE_NAMES[biome(stage)][int(route == FrontierCourse.Route.CANOPY)]

static func trail_bonus(stage: int, route: FrontierCourse.Route) -> int:
	return HIGH_BONUSES[biome(stage)] if route == FrontierCourse.Route.CANOPY else 0

static func fork_origin(stage: int) -> float:
	return fork_distance(stage) - FrontierCourse.SPLIT

static func package_key(row: int, lane: int, route: FrontierCourse.Route) -> int:
	var base := row * 3 + lane
	var local := posmod(row, ROWS_PER_STAGE)
	var stage := floori(float(row) / ROWS_PER_STAGE)
	return -base - 1 if route == FrontierCourse.Route.CANOPY and local >= fork_row(stage) and local < merge_row(stage) else base

static func fork_layout(seed_value: int, stage: int, route: FrontierCourse.Route) -> Array[String]:
	var layout := rows(seed_value, stage, route)
	var world := biome(stage)
	if world == Biome.FOREST:
		return layout
	if route == FrontierCourse.Route.CANOPY:
		var high_rows: Array = HIGH_ROWS[world]
		for index in high_rows.size():
			layout[index + 8] = high_rows[index]
	for index in [5, 6, 7, 16, 17]:
		layout[index] = "ooo"
	return layout

static func rows(seed_value: int, stage: int, route: FrontierCourse.Route = FrontierCourse.Route.RIVERBANK) -> Array[String]:
	var result: Array[String] = []
	var world := biome(stage)
	if world == Biome.FOREST:
		result.append("ooo")
		var branch: Array = FrontierCourse.BRANCHES[FrontierCourse.Route.CANOPY if route == FrontierCourse.Route.CANOPY
			else FrontierCourse.Route.RIVERBANK]
		@warning_ignore("integer_division")
		var mirrored := ((seed_value ^ (stage / BIOMES.size())) & 1) != 0
		for row: String in branch:
			result.append(row[2] + row[1] + row[0] if mirrored else row)
		result.append("ooo")
		return result
	for chunk in range(stage * 2, stage * 2 + 2):
		result.append_array(Endless.generate(seed_value, chunk, false))
	if world == Biome.DESERT:
		for row in range(1, result.size() - 1):
			if row % 3 != 0:
				result[row] = result[row].replace("J", "D")
	elif world == Biome.VILLAGE:
		for row in range(1, result.size() - 1):
			result[row] = result[row].replace("S", "V")
	if stage == 0:
		for row in FrontierCourse.APPROACH.size():
			result[row] = FrontierCourse.APPROACH[row]
		for row in range(FrontierCourse.APPROACH.size(), result.size()):
			result[row] = result[row][0] + "o" + result[row][2]
	if world == Biome.DESERT:
		result[8] = "GGG"
	elif world == Biome.VILLAGE:
		result[8] = "VVV"
	if stage >= BIOMES.size():
		result[15] = "VVV" if world == Biome.VILLAGE else ("JJJ" if world == Biome.CITY else "GGG")
	if world == Biome.CITY:
		result[17] = "ooo"
	result[0] = "ooo" if stage > 0 else ".o."
	result[18] = "ooo"
	result[19] = "ooo"
	return result
