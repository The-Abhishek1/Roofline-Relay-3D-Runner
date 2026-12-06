extends RefCounted

const Courses = preload("res://game/courses.gd")
const Endless = preload("res://game/endless.gd")

const CHECKPOINTS := [150, 320, 510, 720]
const REWARDS := [25, 35, 50, 70]
const RECORDS_LIMIT := 5
const REQUIRED_STUNTS := {
	21: "JJJ", 26: "SSS", 36: "GGG", 43: "SSS", 46: "JJJ",
	54: "GGG", 59: "SSS", 64: "GGG", 68: "JJJ",
}

var checkpoint := 0

func target() -> int:
	return CHECKPOINTS[checkpoint]

func multiplier() -> int:
	return checkpoint + 1

func can_push_on() -> bool:
	return multiplier() < CHECKPOINTS.size()

func progress(distance: float) -> float:
	var start: int = 0 if checkpoint == 0 else CHECKPOINTS[checkpoint - 1]
	return clampf((distance - start) / (target() - start), 0.0, 1.0)

static func speed(distance: float) -> float:
	return minf(Endless.START_SPEED + distance * 0.0175, 24.0)

static func reward(previous: int, reached: int) -> int:
	var total := 0
	for index in range(previous, reached):
		total += int(REWARDS[index])
	return total

static func rows(run_seed: int, chunk: int) -> Array[String]:
	var layout := Endless.generate(run_seed, chunk, false)
	var first := chunk * Endless.ROWS_PER_CHUNK
	for index in REQUIRED_STUNTS:
		if index >= first and index < first + layout.size():
			layout[index - first] = REQUIRED_STUNTS[index]
	for distance: int in CHECKPOINTS:
		var checkpoint_row := floori((distance - Courses.FIRST_ROW) / Courses.ROW_SPACING)
		for index in [checkpoint_row - 1, checkpoint_row]:
			if index >= first and index < first + layout.size():
				layout[index - first] = "ooo"
	return layout
