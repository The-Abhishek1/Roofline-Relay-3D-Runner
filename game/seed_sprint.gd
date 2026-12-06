extends RefCounted

const Courses = preload("res://game/courses.gd")
const Endless = preload("res://game/endless.gd")

const ALPHABET := "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
const SEED_COUNT := 33554432
const FINISH := 540.0
const AIR_BOOST_SECONDS := 2.1
const RECORDS_LIMIT := 5
const HISTORY_LIMIT := 12

static func new_code() -> String:
	return code_for(randi_range(0, SEED_COUNT - 1))

static func code_for(seed_value: int) -> String:
	var value := posmod(seed_value, SEED_COUNT)
	var payload := ""
	for index in 5:
		payload = ALPHABET[value & 31] + payload
		value >>= 5
	return _formatted(payload + ALPHABET[_check_digit(payload)])

static func normalize(value: String) -> String:
	var compact := value.to_upper().replace("-", "").replace(" ", "").replace("\n", "").replace("\r", "").replace("\t", "")
	compact = compact.replace("O", "0").replace("I", "1").replace("L", "1")
	if compact.length() != 6:
		return ""
	for character in compact:
		if not ALPHABET.contains(character):
			return ""
	if compact[5] != ALPHABET[_check_digit(compact.left(5))]:
		return ""
	return _formatted(compact)

static func seed_for(code: String) -> int:
	var normalized := normalize(code)
	if normalized.is_empty():
		return -1
	var compact := normalized.replace("-", "")
	var value := 0
	for index in 5:
		value = (value << 5) + ALPHABET.find(compact[index])
	return value

static func rows(seed_value: int) -> Array[String]:
	var count := floori((FINISH - Courses.FIRST_ROW) / Courses.ROW_SPACING) + 1
	var route: Array[String] = []
	for chunk in ceili(float(count) / Endless.ROWS_PER_CHUNK):
		route.append_array(Endless.generate(seed_value, chunk))
	route.resize(count)
	route[count - 2] = "ooo"
	route[count - 1] = "ooo"
	return route

static func _formatted(compact: String) -> String:
	return compact.left(3) + "-" + compact.substr(3)

static func _check_digit(payload: String) -> int:
	var check := 19
	for index in payload.length():
		check += ALPHABET.find(payload[index]) * (index * 2 + 1)
	return check & 31
