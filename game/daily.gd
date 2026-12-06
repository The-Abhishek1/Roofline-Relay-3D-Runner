extends RefCounted

const Endless = preload("res://game/endless.gd")

const DAY_SECONDS := 86400
const FINISH := 360.0
const ROW_COUNT := 34
const SPRINT_REWARD := 60
const SILVER_SCORE := 2000
const GOLD_SCORE := 2850

static func utc_day() -> int:
	return floori(Time.get_unix_time_from_system() / DAY_SECONDS)

static func date_label(day: int) -> String:
	return Time.get_date_string_from_unix_time(day * DAY_SECONDS)

static func goals(day: int) -> Array[Dictionary]:
	return [
		{"key": "packages", "title": "Collect packages in any mode", "target": [18, 22, 26][day % 3], "reward": 30},
		{"key": "distance", "title": "Go the distance in one Endless run", "target": [180, 210, 240][day % 3], "reward": 35},
		{"key": "deliveries", "title": "Finish a course or Daily Sprint", "target": 1, "reward": 25},
	]

static func rows(day: int) -> Array[String]:
	var result: Array[String] = []
	for chunk in ceili(float(ROW_COUNT) / Endless.ROWS_PER_CHUNK):
		result.append_array(Endless.generate(91373 + day * 8849, chunk, false))
	result.resize(ROW_COUNT)
	for gate in 4:
		var row := 5 + gate * 8
		result[row] = "JJJ" if (gate + day) % 2 == 0 else "SSS"
		result[row + 1] = "ooo"
	return result

static func medal(score: int) -> String:
	if score >= GOLD_SCORE:
		return "Gold"
	if score >= SILVER_SCORE:
		return "Silver"
	return "Bronze" if score > 0 else "No medal yet"
