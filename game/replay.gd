extends RefCounted

const Courses = preload("res://game/courses.gd")
const Ghost = preload("res://game/ghost.gd")
const Records = preload("res://game/records.gd")
const Runners = preload("res://game/runner_profiles.gd")

const CAMERA_NAMES := ["Chase", "Side", "Overhead"]
const RATES := [1.0, 0.5, 2.0]
const RATE_NAMES := ["1×", "0.5×", "2×"]

var frames: PackedByteArray
var duration: int
var checkpoints := PackedInt32Array()
var arrivals: Dictionary = {}
var pickup_times: Dictionary = {}
var appearance: Dictionary = {}
var time_ms := 0.0
var playing := false
var scrubbing := false
var camera := 0
var rate := 0

func _init(level: int, saved: Dictionary) -> void:
	frames = saved["frames"]
	duration = saved["time"]
	var finish := Courses.finish_distance(level)
	for index in Courses.SPLIT_COUNT:
		checkpoints.append(Ghost.time_at_distance(frames, Courses.split_distance(finish, index)))
	var rows: Array = Courses.LEVELS[level]["rows"]
	for row in rows.size():
		if rows[row] == Courses.SWEEPER_ROW:
			arrivals[row] = Ghost.time_at_distance(frames, Courses.row_distance(row)) * 0.001
	var playback: Dictionary = saved.get("playback", {})
	var runner: Variant = playback.get("runner")
	var outfit: Variant = playback.get("outfit")
	if runner is String and Runners.ROSTER.has(runner):
		appearance["runner"] = runner
	if outfit in [Records.COURIER, Records.NIGHT_SHIFT] or Records.REWARD_OUTFITS.has(outfit):
		appearance["outfit"] = outfit
	pickup_times = _read_pickups(playback.get("pickups"), rows)

func _read_pickups(pairs: Variant, rows: Array) -> Dictionary:
	if not pairs is PackedInt32Array or pairs.size() % 2 != 0 or pairs.size() > rows.size() * 6:
		return {}
	var result: Dictionary = {}
	var previous := 0
	for index in range(0, pairs.size(), 2):
		var stamp: int = pairs[index]
		var id: int = pairs[index + 1]
		if stamp < previous or stamp > duration or id < 0 or id >= rows.size() * 3 or result.has(id):
			return {}
		if rows[floori(id / 3.0)][id % 3] not in ["o", "*", "B"]:
			return {}
		result[id] = stamp
		previous = stamp
	return result

func seek(stamp: float) -> void:
	time_ms = clampf(stamp, 0.0, duration)
	if time_ms >= duration:
		playing = false

func toggle() -> void:
	if time_ms >= duration:
		seek(0.0)
	playing = not playing

func advance(delta: float) -> bool:
	if not playing or scrubbing:
		return false
	seek(time_ms + delta * 1000.0 * float(RATES[rate]))
	return true

func pose() -> Vector4:
	return Ghost.sample(frames, roundi(time_ms))
