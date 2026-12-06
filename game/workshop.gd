extends RefCounted

const SeedSprint = preload("res://game/seed_sprint.gd")

const ROW_COUNT := 12
const LANES := 3
const FINISH := 145.0
const SPEED := 14.0
const NAME_LIMIT := 24
const RECORDS_LIMIT := 5
const TILES := ".o*JSGHB"
const PREFIX := "W1"
const CODE_LENGTH := ROW_COUNT * 2 + 2

static func starter_route() -> Array[String]:
	return [".o.", "Jo.", ".So", "o*.", "G.o", "oJo", "oHB", "S.o", ".oG", "oSo", "*oJ", "ooo"]

static func encode(rows: Array[String]) -> String:
	if rows.size() != ROW_COUNT:
		return ""
	var payload := ""
	var check := 17
	for row in rows:
		if row.length() != LANES:
			return ""
		var value := 0
		for tile in row:
			var digit := TILES.find(tile)
			if digit < 0:
				return ""
			value = (value << 3) | digit
		payload += _digits(value)
		check = (check * 31 + value) & 1023
	payload += _digits(check)
	var code := PREFIX
	for offset in range(0, payload.length(), 5):
		code += "-" + payload.substr(offset, 5)
	return code

static func decode(code: String) -> Array[String]:
	var compact := code.to_upper().replace("-", "").replace(" ", "").replace("\n", "").replace("\r", "").replace("\t", "")
	if not compact.begins_with(PREFIX) or compact.length() != PREFIX.length() + CODE_LENGTH:
		return []
	var payload := compact.substr(PREFIX.length()).replace("O", "0").replace("I", "1").replace("L", "1")
	var rows: Array[String] = []
	var check := 17
	for offset in range(0, CODE_LENGTH - 2, 2):
		var value := _value(payload, offset)
		if value < 0 or value >= 512:
			return []
		rows.append(TILES[value >> 6] + TILES[(value >> 3) & 7] + TILES[value & 7])
		check = (check * 31 + value) & 1023
	return rows if check == _value(payload, CODE_LENGTH - 2) else []

static func _digits(value: int) -> String:
	return SeedSprint.ALPHABET[value >> 5] + SeedSprint.ALPHABET[value & 31]

static func _value(payload: String, offset: int) -> int:
	var high := SeedSprint.ALPHABET.find(payload[offset])
	var low := SeedSprint.ALPHABET.find(payload[offset + 1])
	return (high << 5) | low if high >= 0 and low >= 0 else -1
