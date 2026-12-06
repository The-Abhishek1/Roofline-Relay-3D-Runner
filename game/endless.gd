extends RefCounted

const Courses = preload("res://game/courses.gd")

const ROWS_PER_CHUNK := 10
const STAGE_LENGTH := 180.0
const START_SPEED := 11.5
const MAX_SPEED := 22.0
const MAGNET_DURATION := 7.0

static func chunk_start(chunk: int) -> float:
	return Courses.row_distance(chunk * ROWS_PER_CHUNK) - Courses.ROW_SPACING * 0.5

static func stage(distance: float) -> int:
	return int(distance / STAGE_LENGTH) + 1

static func speed(distance: float) -> float:
	return minf(START_SPEED + distance * 0.021, MAX_SPEED)

static func generate(run_seed: int, chunk: int, powerups: bool = true) -> Array[String]:
	var random := RandomNumberGenerator.new()
	random.seed = run_seed + chunk * 174761
	var rows: Array[String] = []
	var clear_lane := 1
	for offset in ROWS_PER_CHUNK:
		var row_index := chunk * ROWS_PER_CHUNK + offset
		var distance := Courses.row_distance(row_index)
		var difficulty := clampf(distance / 680.0, 0.0, 1.0)
		if offset > 0 and offset < ROWS_PER_CHUNK - 1:
			clear_lane = clampi(clear_lane + random.randi_range(-1, 1), 0, 2)
		else:
			# Center exits and entrances keep the safe route connected across chunks.
			clear_lane = 1
		var row := ""
		for lane in 3:
			if lane == clear_lane:
				row += _pickup(row_index) if powerups else "o"
			elif row_index == 0:
				row += "."
			elif random.randf() < lerpf(0.55, 0.98, difficulty):
				row += ["J", "S", "G", "*"][random.randi_range(0, 3)]
			else:
				row += "o" if random.randf() < 0.70 else "."
		rows.append(row)
	return rows

static func _pickup(row: int) -> String:
	if row % 8 == 3:
		return "H" if (row % 16) == 3 else "M"
	return "o"

static func multiplier(streak: int) -> int:
	return mini(1 + floori(maxi(streak - 1, 0) / 3.0), 3)
