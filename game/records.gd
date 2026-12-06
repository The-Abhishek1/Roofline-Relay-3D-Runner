extends RefCounted

const Daily = preload("res://game/daily.gd")
const Courses = preload("res://game/courses.gd")
const Ghost = preload("res://game/ghost.gd")
const Runners = preload("res://game/runner_profiles.gd")
const Rush = preload("res://game/rush.gd")
const Career = preload("res://game/career.gd")
const Circuit = preload("res://game/circuit.gd")
const Gadgets = preload("res://game/gadgets.gd")
const SeedSprint = preload("res://game/seed_sprint.gd")
const Workshop = preload("res://game/workshop.gd")
const Blackout = preload("res://game/blackout.gd")
const Mastery = preload("res://game/mastery.gd")
const HighStakes = preload("res://game/high_stakes.gd")
const ReverseRelay = preload("res://game/reverse_relay.gd")
const PhaseRun = preload("res://game/phase_run.gd")
const FrontierCourse = preload("res://game/frontier_course.gd")
const WorldTour = preload("res://game/world_tour.gd")
const TourCup = preload("res://game/tour_cup.gd")
const Season = preload("res://game/season.gd")
const SAVE_PATH := "user://scorecards.cfg"
const COURIER := "courier"
const NIGHT_SHIFT := "night_shift"
const SIGNAL_FLARE := "signal_flare"
const GLACIER := "glacier"
const REWARD_OUTFITS := {
	SIGNAL_FLARE: {"name": "Signal Flare", "cost": 100},
	GLACIER: {"name": "Glacier", "cost": 230},
}
const FRAME_LIMITS := [0, 30, 60, 120]
const DEFAULT_SETTINGS := {
	"volume": 100,
	"swipe": 1,
	"frame_limit": 0,
	"low_scenery": false,
	"reduced_motion": false,
}
var config := ConfigFile.new()

func _init() -> void:
	config.load(SAVE_PATH)
	if not config.has_section_key("career", "xp"):
		var starting_xp := 0
		for level in Courses.LEVELS.size():
			starting_xp += course_medal(level) * 15
		config.set_value("career", "xp", starting_xp)
	if not config.has_section_key("career", "last_sprint_day"):
		var day := int(config.get_value("daily", "day", -1))
		if day >= 0 and daily_progress(day)["sprint_score"] > 0:
			config.set_value("career", "last_sprint_day", day)
			config.set_value("career", "sprint_days", 1)

func runner_id() -> String:
	var id: Variant = config.get_value("appearance", "runner", Runners.COURIER)
	return id if id is String and Runners.ROSTER.has(id) else Runners.COURIER

func select_runner(id: String) -> void:
	if Runners.ROSTER.has(id) and id != runner_id():
		config.set_value("appearance", "runner", id)
		_save()

func best(level: int) -> int:
	return maxi(0, int(config.get_value("best", str(level), 0)))

func unlocked(level_count: int) -> int:
	var highest := int(config.get_value("course", "unlocked", 0))
	if level_count > Courses.MASTER_FIRST and highest == Courses.MASTER_FIRST - 1:
		# Older versions capped the unlock index at Apex Relay but recorded its medal.
		if int(config.get_value("course_medals", str(highest), Courses.Medal.NONE)) > Courses.Medal.NONE:
			highest = Courses.MASTER_FIRST
	return clampi(highest, 0, level_count - 1)

func course_medal(level: int) -> int:
	# Earlier saves prove a course was finished when the next one is unlocked.
	var earned := Courses.Medal.BRONZE if level < unlocked(Courses.LEVELS.size()) else Courses.Medal.NONE
	return clampi(int(config.get_value("course_medals", str(level), earned)), earned, Courses.Medal.GOLD)

func fastest_time(level: int) -> int:
	return maxi(0, int(config.get_value("course_times", str(level), 0)))

func master_golds() -> int:
	var golds := 0
	for level in range(Courses.MASTER_FIRST, Courses.LEVELS.size()):
		golds += int(course_medal(level) == Courses.Medal.GOLD)
	return golds

func _award_master_reward() -> void:
	if config.get_value("rewards", "master_gold", false) == true:
		return
	if master_golds() == Courses.LEVELS.size() - Courses.MASTER_FIRST:
		config.set_value("rewards", "master_gold", true)
		config.set_value("rewards", "credits", credits() + Courses.MASTER_REWARD)

func fastest_splits(level: int) -> PackedInt32Array:
	var splits: PackedInt32Array = config.get_value("course_splits", str(level), PackedInt32Array())
	return splits

func course_ghost(level: int) -> Dictionary:
	var stored: Variant = config.get_value("course_ghosts", str(level), {})
	if not stored is Dictionary or stored.get("course") != Courses.replay_signature(level):
		return {}
	return _read_ghost(stored, Courses.finish_distance(level))

func _read_ghost(stored: Variant, finish: float) -> Dictionary:
	if not stored is Dictionary or stored.get("format") != Ghost.FORMAT:
		return {}
	var encoded: Variant = stored.get("frames")
	var time: Variant = stored.get("time")
	if not encoded is String or not time is int or encoded.length() > Ghost.MAX_FRAMES * Ghost.STRIDE * 2:
		return {}
	var frames := Marshalls.base64_to_raw(encoded)
	if not Ghost.valid(frames, time, finish):
		return {}
	var playback: Variant = stored.get("playback", {})
	return {"time": time, "frames": frames, "playback": playback if playback is Dictionary else {}}

func endless_best() -> int:
	return maxi(0, int(config.get_value("endless", "score", 0)))

func endless_distance() -> int:
	return maxi(0, int(config.get_value("endless", "distance", 0)))

func record_endless(score: int, distance: int) -> bool:
	var new_best := score > endless_best()
	var farther := distance > endless_distance()
	if new_best:
		config.set_value("endless", "score", score)
	if farther:
		config.set_value("endless", "distance", distance)
	if new_best or farther:
		_save()
	return new_best

func seed_history() -> Array[Dictionary]:
	var history: Array[Dictionary] = []
	var recent: Variant = config.get_value("seed_sprint", "recent", [])
	if not recent is Array:
		return history
	for value in recent.slice(0, SeedSprint.HISTORY_LIMIT):
		if value is String and not SeedSprint.normalize(value).is_empty():
			history.append(seed_record(value))
	return history

func seed_record(code: String) -> Dictionary:
	code = SeedSprint.normalize(code)
	var saved: Variant = config.get_value("seed_records", code, {})
	if not saved is Dictionary:
		saved = {}
	var distance: Variant = saved.get("distance", 0)
	return {
		"code": code,
		"distance": clampi(distance, 0, int(SeedSprint.FINISH)) if distance is int else 0,
		"scores": _course_scores(saved.get("scores", []), SeedSprint.RECORDS_LIMIT),
	}

func seed_ghost(code: String) -> Dictionary:
	return _read_ghost(config.get_value("seed_ghosts", SeedSprint.normalize(code), {}), SeedSprint.FINISH)

func seed_ghost_time(code: String) -> int:
	return seed_ghost(code).get("time", 0)

func workshop_rows() -> Array[String]:
	var code: Variant = config.get_value("workshop", "draft", "")
	var rows: Array[String] = Workshop.decode(code) if code is String else []
	return Workshop.starter_route() if rows.is_empty() else rows

func save_workshop(rows: Array[String]) -> void:
	var code := Workshop.encode(rows)
	if not code.is_empty():
		config.set_value("workshop", "draft", code)
		_save()

func workshop_library() -> Array[Dictionary]:
	var library: Array[Dictionary] = []
	if config.has_section("workshop_library"):
		for code in config.get_section_keys("workshop_library"):
			var course := workshop_course(code)
			if not course.is_empty():
				library.append(course)
	library.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var order: int = a["name"].naturalnocasecmp_to(b["name"])
		return a["code"] < b["code"] if order == 0 else order < 0)
	return library

func workshop_course(code: String) -> Dictionary:
	var name: Variant = config.get_value("workshop_library", code, "")
	if not name is String or name.is_empty() or Workshop.decode(code).is_empty():
		return {}
	return {"code": code, "name": name}

func save_workshop_course(rows: Array[String], name: String) -> String:
	var code := Workshop.encode(rows)
	if code.is_empty():
		return ""
	name = name.replace("\r", " ").replace("\n", " ").replace("\t", " ").strip_edges().left(Workshop.NAME_LIMIT)
	if name.is_empty():
		var existing := workshop_course(code)
		name = existing.get("name", "Course %d" % (workshop_library().size() + 1))
	config.set_value("workshop_library", code, name)
	_save()
	return code

func workshop_race_record(code: String) -> Dictionary:
	var data: Variant = config.get_value("workshop_races", code, {})
	if not data is Dictionary:
		data = {}
	var distance: Variant = data.get("distance", 0)
	return {
		"distance": clampi(distance, 0, int(Workshop.FINISH)) if distance is int else 0,
		"scores": _course_scores(data.get("scores", []), Workshop.RECORDS_LIMIT),
	}

func record_workshop_race(code: String, score: int, distance: int, elapsed_ms: int, completed: bool) -> bool:
	if not config.has_section_key("workshop_library", code):
		return false
	var record := workshop_race_record(code)
	var farther := clampi(distance, 0, int(Workshop.FINISH))
	var is_finish := completed and farther == int(Workshop.FINISH) and score > 0 and elapsed_ms > 0
	if not is_finish and farther <= int(record["distance"]):
		return false
	var scores: Array = record["scores"]
	var personal_best := false
	if is_finish:
		var finish := {"score": score, "time_ms": elapsed_ms}
		personal_best = scores.is_empty() or Circuit.ranks_before(finish, scores[0])
		scores.append(finish)
	config.set_value("workshop_races", code, {
		"distance": maxi(farther, int(record["distance"])),
		"scores": _course_scores(scores, Workshop.RECORDS_LIMIT),
	})
	_save()
	return personal_best

func record_seed_sprint(code: String, score: int, distance: int, elapsed_ms: int, completed: bool,
		replay: PackedByteArray = PackedByteArray()) -> bool:
	code = SeedSprint.normalize(code)
	if code.is_empty():
		return false
	var entry := seed_record(code)
	entry["distance"] = maxi(int(entry["distance"]), clampi(distance, 0, int(SeedSprint.FINISH)))
	var new_best := false
	if completed and distance == int(SeedSprint.FINISH) and elapsed_ms > 0 and score > 0:
		var finish := {"score": score, "time_ms": elapsed_ms}
		var scores: Array = entry["scores"]
		new_best = scores.is_empty() or Circuit.ranks_before(finish, scores[0])
		scores.append(finish)
		entry["scores"] = _course_scores(scores, SeedSprint.RECORDS_LIMIT)
		if not replay.is_empty():
			var ghost_time := seed_ghost_time(code)
			if (ghost_time == 0 or elapsed_ms < ghost_time) and Ghost.valid(replay, elapsed_ms, SeedSprint.FINISH):
				config.set_value("seed_ghosts", code, {
					"format": Ghost.FORMAT, "time": elapsed_ms, "frames": Marshalls.raw_to_base64(replay),
				})
	config.set_value("seed_records", code, {"distance": entry["distance"], "scores": entry["scores"]})
	var recent: Variant = config.get_value("seed_sprint", "recent", [])
	if not recent is Array:
		recent = []
	recent.erase(code)
	recent.push_front(code)
	if recent.size() > SeedSprint.HISTORY_LIMIT:
		recent.resize(SeedSprint.HISTORY_LIMIT)
	config.set_value("seed_sprint", "recent", recent)
	_save()
	return new_best

func _course_scores(entries: Variant, limit: int) -> Array[Dictionary]:
	var scores: Array[Dictionary] = []
	if entries is Array:
		for entry in entries:
			if not entry is Dictionary:
				continue
			var score: Variant = entry.get("score", 0)
			var time_ms: Variant = entry.get("time_ms", 0)
			if score is int and score > 0 and time_ms is int and time_ms > 0:
				scores.append({"score": score, "time_ms": time_ms})
	scores.sort_custom(Circuit.ranks_before)
	if scores.size() > limit:
		scores.resize(limit)
	return scores

func blackout_record() -> Dictionary:
	return {
		"distance": clampi(int(config.get_value("blackout", "distance", 0)), 0, int(Blackout.FINISH)),
		"scores": _course_scores(config.get_value("blackout", "scores", []), Blackout.RECORDS_LIMIT),
	}

func reverse_record(level: int) -> Dictionary:
	var saved: Variant = config.get_value("reverse_relay", str(level), {})
	if not saved is Dictionary:
		saved = {}
	var time: Variant = saved.get("time_ms", 0)
	var medal: Variant = saved.get("medal", 0)
	return {"time_ms": maxi(0, time) if time is int else 0,
		"medal": clampi(medal, Courses.Medal.NONE, Courses.Medal.GOLD) if medal is int else Courses.Medal.NONE}

func record_reverse_finish(level: int, elapsed_ms: int) -> Dictionary:
	var result := {"new_best": false, "credits": 0}
	if elapsed_ms <= 0 or level < 0 or level > unlocked(Courses.LEVELS.size()):
		return result
	var previous := reverse_record(level)
	var medal := ReverseRelay.medal_for_time(level, elapsed_ms)
	var new_best := int(previous["time_ms"]) == 0 or elapsed_ms < int(previous["time_ms"])
	var credits_earned := ReverseRelay.reward(previous["medal"], medal)
	if new_best or credits_earned > 0:
		config.set_value("reverse_relay", str(level), {
			"time_ms": elapsed_ms if new_best else previous["time_ms"],
			"medal": maxi(medal, previous["medal"]),
		})
		if credits_earned > 0:
			config.set_value("rewards", "credits", credits() + credits_earned)
		_save()
	return {"new_best": new_best, "credits": credits_earned}

func record_blackout(score: int, distance: int, elapsed_ms: int, completed: bool) -> bool:
	var record := blackout_record()
	var scores: Array = record["scores"]
	var best := false
	if completed and distance == int(Blackout.FINISH) and elapsed_ms > 0 and score > 0:
		var finish := {"score": score, "time_ms": elapsed_ms}
		best = scores.is_empty() or Circuit.ranks_before(finish, scores[0])
		scores.append(finish)
		config.set_value("blackout", "scores", _course_scores(scores, Blackout.RECORDS_LIMIT))
		config.set_value("blackout", "distance", distance)
		_save()
	elif distance > int(record["distance"]):
		config.set_value("blackout", "distance", mini(distance, int(Blackout.FINISH)))
		_save()
	return best

func phase_record() -> Dictionary:
	return {
		"distance": clampi(int(config.get_value("phase_run", "distance", 0)), 0, PhaseRun.FINISH),
		"goals": clampi(int(config.get_value("phase_run", "goals", 0)), 0, 7),
		"fastest_ms": maxi(0, int(config.get_value("phase_run", "fastest_ms", 0))),
		"scores": _course_scores(config.get_value("phase_run", "scores", []), PhaseRun.RECORDS_LIMIT),
	}

func record_phase(run: PhaseRun, score: int, distance: int, elapsed_ms: int, completed: bool) -> Dictionary:
	var record := phase_record()
	var result := {"new_best": false, "credits": 0}
	var finish := completed and distance == PhaseRun.FINISH and elapsed_ms > 0 and score > 0
	var farther := distance > int(record["distance"])
	if farther:
		config.set_value("phase_run", "distance", mini(distance, PhaseRun.FINISH))
	if finish:
		var scores: Array = record["scores"]
		var entry := {"score": score, "time_ms": elapsed_ms}
		result["new_best"] = scores.is_empty() or Circuit.ranks_before(entry, scores[0])
		scores.append(entry)
		config.set_value("phase_run", "scores", _course_scores(scores, PhaseRun.RECORDS_LIMIT))
		var fastest: int = record["fastest_ms"]
		if fastest == 0 or elapsed_ms < fastest:
			config.set_value("phase_run", "fastest_ms", elapsed_ms)
		var achieved := run.clear_goals()
		var new_goals := achieved & ~int(record["goals"])
		if new_goals != 0:
			var credits_earned := 0
			for index in PhaseRun.REWARDS.size():
				if (new_goals & (1 << index)) != 0:
					credits_earned += int(PhaseRun.REWARDS[index])
			config.set_value("phase_run", "goals", int(record["goals"]) | achieved)
			config.set_value("rewards", "credits", credits() + credits_earned)
			result["credits"] = credits_earned
	if farther or finish:
		_save()
	return result

func stakes_record() -> Dictionary:
	return {
		"distance": clampi(int(config.get_value("high_stakes", "distance", 0)), 0, HighStakes.CHECKPOINTS[-1]),
		"banked": clampi(int(config.get_value("high_stakes", "banked", 0)), 0, HighStakes.CHECKPOINTS.size()),
		"scores": _course_scores(config.get_value("high_stakes", "scores", []), HighStakes.RECORDS_LIMIT),
	}

func frontier_record(route: FrontierCourse.Route) -> Dictionary:
	var saved: Variant = config.get_value("frontier", str(route), {})
	if not saved is Dictionary:
		saved = {}
	return {"score": maxi(0, int(saved.get("score", 0))), "time_ms": maxi(0, int(saved.get("time_ms", 0)))}

func record_frontier_finish(route: FrontierCourse.Route, score: int, time_ms: int) -> Dictionary:
	var result := {"new_best": false, "credits": 0}
	if route not in FrontierCourse.ROUTES or score <= 0 or time_ms <= 0:
		return result
	var previous := frontier_record(route)
	var first := int(previous["time_ms"]) == 0
	var faster := first or time_ms < int(previous["time_ms"])
	var better := score > int(previous["score"])
	if faster or better:
		config.set_value("frontier", str(route), {
			"score": maxi(score, previous["score"]), "time_ms": time_ms if faster else previous["time_ms"],
		})
		if first:
			result["credits"] = FrontierCourse.FINISH_REWARDS[route]
			config.set_value("rewards", "credits", credits() + int(result["credits"]))
		_save()
	result["new_best"] = faster or better
	return result

func tour_record() -> Dictionary:
	return {
		"score": maxi(0, int(config.get_value("world_tour", "score", 0))),
		"distance": maxi(0, int(config.get_value("world_tour", "distance", 0))),
		"cleared": clampi(int(config.get_value("world_tour", "cleared", 0)), 0, WorldTour.REWARDS.size()),
	}

func record_tour(score: int, distance: int, stages_cleared: int) -> Dictionary:
	var previous := tour_record()
	var cleared := clampi(stages_cleared, 0, WorldTour.REWARDS.size())
	var credits_earned := 0
	for stage in range(previous["cleared"], cleared):
		credits_earned += int(WorldTour.REWARDS[stage])
	var new_best := score > int(previous["score"])
	if new_best or distance > int(previous["distance"]) or credits_earned > 0:
		config.set_value("world_tour", "score", maxi(previous["score"], score))
		config.set_value("world_tour", "distance", maxi(previous["distance"], distance))
		if credits_earned > 0:
			config.set_value("world_tour", "cleared", cleared)
			config.set_value("rewards", "credits", credits() + credits_earned)
		_save()
	return {"new_best": new_best, "credits": credits_earned}

func current_tour_week() -> int:
	return Circuit.week_start(current_day())

func tour_cup_scores(week: int) -> Array[Dictionary]:
	return _course_scores(config.get_value("tour_cup_scores", str(week), []), Circuit.RECORDS_LIMIT)

func tour_cup_ghost(week: int) -> Dictionary:
	var stored: Variant = config.get_value("tour_cup_ghosts", str(week), {})
	if not stored is Dictionary or stored.get("rules") != TourCup.RULES:
		return {}
	var ghost := _read_ghost(stored, TourCup.FINISH)
	if ghost.is_empty() or ghost["playback"].get("trail") not in FrontierCourse.ROUTES:
		return {}
	return ghost

func record_tour_cup(week: int, score: int, time_ms: int, trail: FrontierCourse.Route,
		frames: PackedByteArray) -> Dictionary:
	var result := {"rank": 0, "faster": false, "credits": 0}
	var current_week := current_tour_week()
	if week < current_week - Circuit.WEEK_DAYS or week > current_week or week != Circuit.week_start(week):
		return result
	if score <= 0 or time_ms <= 0 or trail not in FrontierCourse.ROUTES or not Ghost.valid(frames, time_ms, TourCup.FINISH):
		return result
	var key := str(week)
	var scores := tour_cup_scores(week)
	var finish := {"score": score, "time_ms": time_ms}
	var rank := 1
	for existing in scores:
		if not Circuit.ranks_before(finish, existing):
			rank += 1
	if rank <= Circuit.RECORDS_LIMIT:
		scores.insert(rank - 1, finish)
		if scores.size() > Circuit.RECORDS_LIMIT:
			scores.resize(Circuit.RECORDS_LIMIT)
		config.set_value("tour_cup_scores", key, scores)
		result["rank"] = rank
	var previous_time: int = tour_cup_ghost(week).get("time", 0)
	if previous_time == 0 or time_ms < previous_time:
		config.set_value("tour_cup_ghosts", key, {
			"format": Ghost.FORMAT, "rules": TourCup.RULES, "time": time_ms,
			"frames": Marshalls.raw_to_base64(frames), "playback": {"trail": trail},
		})
		result["faster"] = true
	if config.get_value("tour_cup_claimed", key, false) != true:
		config.set_value("tour_cup_claimed", key, true)
		config.set_value("rewards", "credits", credits() + TourCup.REWARD)
		result["credits"] = TourCup.REWARD
	for section in ["tour_cup_scores", "tour_cup_ghosts", "tour_cup_claimed"]:
		if config.has_section(section):
			for old_week in config.get_section_keys(section):
				if int(old_week) < current_week - Circuit.WEEK_DAYS:
					config.erase_section_key(section, old_week)
	_save()
	return result

func record_stakes(distance: int, score: int = 0, elapsed_ms: int = 0) -> Dictionary:
	var record := stakes_record()
	var result := {"new_best": false, "credits": 0}
	var reached := HighStakes.CHECKPOINTS.find(distance) + 1
	var banked := reached > 0 and score > 0 and elapsed_ms > 0
	var new_distance := distance > int(record["distance"])
	if banked:
		var scores: Array = record["scores"]
		var finish := {"score": score, "time_ms": elapsed_ms}
		result["new_best"] = scores.is_empty() or Circuit.ranks_before(finish, scores[0])
		scores.append(finish)
		config.set_value("high_stakes", "scores", _course_scores(scores, HighStakes.RECORDS_LIMIT))
		if reached > int(record["banked"]):
			var earned := HighStakes.reward(record["banked"], reached)
			result["credits"] = earned
			config.set_value("high_stakes", "banked", reached)
			config.set_value("rewards", "credits", credits() + earned)
	if new_distance:
		config.set_value("high_stakes", "distance", mini(distance, HighStakes.CHECKPOINTS[-1]))
	if banked or new_distance:
		_save()
	return result

func rush_distance() -> int:
	return maxi(0, int(config.get_value("rush", "distance", 0)))

func rush_best_chain() -> int:
	return maxi(0, int(config.get_value("rush", "chain", 0)))

func rush_scores() -> Array[Dictionary]:
	var scores: Array[Dictionary] = []
	var saved: Variant = config.get_value("rush", "scorecards", [])
	if saved is Array:
		for entry in saved:
			if entry is Dictionary:
				var score := int(entry.get("score", 0))
				if score > 0:
					scores.append({"score": score, "distance": maxi(0, int(entry.get("distance", 0))),
						"chain": maxi(0, int(entry.get("chain", 0)))})
	scores.sort_custom(_higher_rush_score)
	if scores.size() > Rush.SCORECARD_LIMIT:
		scores.resize(Rush.SCORECARD_LIMIT)
	return scores

func _higher_rush_score(a: Dictionary, b: Dictionary) -> bool:
	if a["score"] != b["score"]:
		return int(a["score"]) > int(b["score"])
	if a["distance"] != b["distance"]:
		return int(a["distance"]) > int(b["distance"])
	return int(a["chain"]) > int(b["chain"])

func record_rush(score: int, distance: int, chain: int) -> Dictionary:
	var distance_before := rush_distance()
	var earned := 0
	for milestone in Rush.MILESTONES:
		if int(milestone["distance"]) > distance_before and int(milestone["distance"]) <= distance:
			earned += int(milestone["credits"])
	var scores := rush_scores()
	var new_best := score > 0 and (scores.is_empty() or score > int(scores[0]["score"]))
	if score > 0:
		scores.append({"score": score, "distance": distance, "chain": chain})
		scores.sort_custom(_higher_rush_score)
		if scores.size() > Rush.SCORECARD_LIMIT:
			scores.resize(Rush.SCORECARD_LIMIT)
		config.set_value("rush", "scorecards", scores)
		config.set_value("rush", "distance", maxi(distance_before, distance))
		config.set_value("rush", "chain", maxi(rush_best_chain(), chain))
		if earned > 0:
			config.set_value("rewards", "credits", credits() + earned)
		_save()
	return {"new_best": new_best, "credits": earned}

func current_circuit_week() -> int:
	return maxi(Circuit.week_start(current_day()), int(config.get_value("circuit", "latest_finish", -1)))

func circuit_scores(week: int) -> Array[Dictionary]:
	var scores: Array[Dictionary] = []
	var saved: Variant = config.get_value("circuit_scores", str(week), [])
	if saved is Array:
		for entry in saved:
			if entry is Dictionary and int(entry.get("score", 0)) > 0 and int(entry.get("time_ms", 0)) > 0:
				scores.append({"score": int(entry["score"]), "time_ms": int(entry["time_ms"])})
	scores.sort_custom(Circuit.ranks_before)
	if scores.size() > Circuit.RECORDS_LIMIT:
		scores.resize(Circuit.RECORDS_LIMIT)
	return scores

func record_circuit(circuit: Circuit) -> Dictionary:
	if not circuit.cleared() or circuit.score <= 0 or circuit.time_ms <= 0:
		return {"new_best": false, "credits": 0}
	var week := circuit.week
	var latest := int(config.get_value("circuit", "latest_finish", -1))
	if week < latest - Circuit.WEEK_DAYS:
		return {"new_best": false, "credits": 0}
	var scores := circuit_scores(week)
	var finish := {"score": circuit.score, "time_ms": circuit.time_ms}
	var new_best := scores.is_empty() or Circuit.ranks_before(finish, scores[0])
	var earned := Circuit.FIRST_FINISH_REWARD if scores.is_empty() and week > latest else 0
	scores.append(finish)
	scores.sort_custom(Circuit.ranks_before)
	if scores.size() > Circuit.RECORDS_LIMIT:
		scores.resize(Circuit.RECORDS_LIMIT)
	latest = maxi(latest, week)
	config.set_value("circuit", "latest_finish", latest)
	config.set_value("circuit_scores", str(week), scores)
	for key in config.get_section_keys("circuit_scores"):
		if int(key) < latest - Circuit.WEEK_DAYS:
			config.erase_section_key("circuit_scores", key)
	if earned > 0:
		config.set_value("rewards", "credits", credits() + earned)
	_save()
	return {"new_best": new_best, "credits": earned}

func settings() -> Dictionary:
	var options := DEFAULT_SETTINGS.duplicate()
	for key in options:
		options[key] = config.get_value("settings", key, options[key])
	options["volume"] = clampi(int(options["volume"]), 0, 100)
	options["swipe"] = clampi(int(options["swipe"]), 0, 2)
	if int(options["frame_limit"]) in FRAME_LIMITS:
		options["frame_limit"] = int(options["frame_limit"])
	else:
		options["frame_limit"] = 0
	options["low_scenery"] = options["low_scenery"] == true
	options["reduced_motion"] = options["reduced_motion"] == true
	return options

func save_settings(options: Dictionary) -> void:
	for key in DEFAULT_SETTINGS:
		config.set_value("settings", key, options[key])
	_save()

func credits() -> int:
	return maxi(0, int(config.get_value("rewards", "credits", 0)))

func owns_gadget(id: String) -> bool:
	return Gadgets.CATALOG.has(id) and (Gadgets.CATALOG[id]["cost"] == 0
		or config.get_value("gadget_unlocks", id, false) == true)

func equipped_gadget() -> String:
	var id: Variant = config.get_value("gadgets", "equipped", Gadgets.SHIELD)
	if id is String and (id == Gadgets.NONE or owns_gadget(id)):
		return id
	return Gadgets.SHIELD

func equip_gadget(id: String) -> void:
	if id != equipped_gadget() and (id == Gadgets.NONE or owns_gadget(id)):
		config.set_value("gadgets", "equipped", id)
		_save()

func buy_gadget(id: String) -> bool:
	if not Gadgets.CATALOG.has(id) or owns_gadget(id):
		return false
	var cost: int = Gadgets.CATALOG[id]["cost"]
	var balance := credits()
	if balance < cost:
		return false
	config.set_value("gadget_unlocks", id, true)
	config.set_value("gadgets", "equipped", id)
	config.set_value("rewards", "credits", balance - cost)
	_save()
	return true

func gadget_level(id: String) -> int:
	if not owns_gadget(id):
		return 0
	var saved: Variant = config.get_value("gadget_levels", id, 1)
	return clampi(saved, 1, Gadgets.MAX_LEVEL) if saved is int else 1

func upgrade_gadget(id: String, expected_level: int) -> bool:
	var level := gadget_level(id)
	if level == 0 or level == Gadgets.MAX_LEVEL or level != expected_level:
		return false
	var cost := Gadgets.upgrade_price(id, level)
	var balance := credits()
	if balance < cost:
		return false
	config.set_value("gadget_levels", id, level + 1)
	config.set_value("rewards", "credits", balance - cost)
	_save()
	return true

func career_xp() -> int:
	return maxi(0, int(config.get_value("career", "xp", 0)))

func career_badges() -> Array[Dictionary]:
	var golds := [0, 0, 0]
	for level in Courses.LEVELS.size():
		if course_medal(level) == Courses.Medal.GOLD:
			golds[Courses.page(level)] += 1
	return [
		{"name": "City Gold", "description": "Gold on each City course", "value": golds[Courses.CITY], "goal": 3},
		{"name": "Expert Gold", "description": "Gold on each Expert course", "value": golds[Courses.EXPERT], "goal": 3},
		{"name": "Master Gold", "description": "Gold on each Master course", "value": golds[Courses.MASTER], "goal": 3},
		{"name": "Long Haul", "description": "Reach 750 m in Endless", "value": endless_distance(), "goal": 750},
		{"name": "Stunt Specialist", "description": "Chain 8 stunts in Rush", "value": rush_best_chain(), "goal": 8},
		{"name": "Daily Regular", "description": "Finish Sprint on 3 UTC dates",
			"value": int(config.get_value("career", "sprint_days", 0)), "goal": 3},
	]

func _advance_career(xp: int, sprint_day: int) -> bool:
	var changed := false
	if xp > 0:
		var before := career_xp()
		var after := before + xp
		config.set_value("career", "xp", after)
		var earned := 0
		for index in range(Career.rank(before) + 1, Career.rank(after) + 1):
			earned += int(Career.RANKS[index]["credits"])
		if earned > 0:
			config.set_value("rewards", "credits", credits() + earned)
		changed = true
	if sprint_day > int(config.get_value("career", "last_sprint_day", -1)):
		config.set_value("career", "last_sprint_day", sprint_day)
		config.set_value("career", "sprint_days", int(config.get_value("career", "sprint_days", 0)) + 1)
		changed = true
	return changed

func current_day() -> int:
	return maxi(Daily.utc_day(), int(config.get_value("daily", "day", 0)))

func daily_progress(day: int) -> Dictionary:
	var progress := {"packages": 0, "distance": 0, "deliveries": 0, "sprint_score": 0}
	if day == int(config.get_value("daily", "day", -1)):
		for key in progress:
			progress[key] = maxi(0, int(config.get_value("daily", key, 0)))
	return progress

func record_progress(day: int, packages: int, distance: int, delivered: bool,
		sprint_score: int = 0, xp: int = 0) -> int:
	var before := credits()
	var career_changed := _advance_career(xp, day if sprint_score > 0 else -1)
	var daily_changed := false
	if day >= int(config.get_value("daily", "day", -1)):
		daily_changed = _apply_daily_progress(day, packages, distance, delivered, sprint_score)
	if career_changed or daily_changed:
		_save()
	return credits() - before

func _apply_daily_progress(day: int, packages: int, distance: int, delivered: bool, sprint_score: int) -> bool:
	var progress := daily_progress(day)
	var earned := Daily.SPRINT_REWARD if progress["sprint_score"] == 0 and sprint_score > 0 else 0
	var changes := {"packages": packages, "distance": distance, "deliveries": int(delivered)}
	var changed := sprint_score > int(progress["sprint_score"])
	progress["sprint_score"] = maxi(progress["sprint_score"], sprint_score)
	for goal in Daily.goals(day):
		var key: String = goal["key"]
		var before: int = progress[key]
		var target: int = goal["target"]
		var after := maxi(before, changes[key]) if key == "distance" else before + int(changes[key])
		progress[key] = mini(target, after)
		changed = changed or int(progress[key]) != before
		if before < target and after >= target:
			earned += int(goal["reward"])
	if changed:
		config.set_value("daily", "day", day)
		for key in progress:
			config.set_value("daily", key, progress[key])
		if earned > 0:
			config.set_value("rewards", "credits", credits() + earned)
	return changed

func owns_reward_outfit(id: String) -> bool:
	return REWARD_OUTFITS.has(id) and config.get_value("reward_outfits", id, false) == true

func season_progress() -> Dictionary:
	var id := Season.id_for(current_day())
	var previous: int = int(config.get_value("season", "id", -1))
	id = maxi(id, previous)
	var xp := clampi(int(config.get_value("season", "xp", 0)), 0, Season.MAX_XP) if id == previous else 0
	var gear := PackedStringArray()
	for reward: Dictionary in Season.REWARDS:
		if owns_season_outfit(reward["id"]):
			gear.append(reward["id"])
	return {"id": id, "xp": xp, "gear": gear}

func record_season_xp(id: int, amount: int) -> int:
	var progress := season_progress()
	if amount <= 0 or id != progress["id"]:
		return 0
	var before: int = progress["xp"]
	var after := mini(before + amount, Season.MAX_XP)
	if before == after:
		return 0
	var earned := 0
	for reward: Dictionary in Season.REWARDS:
		if before < reward["xp"] and after >= reward["xp"]:
			if owns_season_outfit(reward["id"]):
				earned += int(reward["credits"])
			else:
				config.set_value("season_gear", reward["id"], true)
	config.set_value("season", "id", id)
	config.set_value("season", "xp", after)
	if earned > 0:
		config.set_value("rewards", "credits", credits() + earned)
	_save()
	return after - before

func owns_season_outfit(id: String) -> bool:
	return id in [Season.SKYLINE, Season.SCOUT, Season.LANTERN] and config.get_value("season_gear", id, false) == true

func buy_reward_outfit(id: String) -> bool:
	if not REWARD_OUTFITS.has(id) or owns_reward_outfit(id):
		return false
	var balance := credits()
	var cost: int = REWARD_OUTFITS[id]["cost"]
	if balance < cost:
		return false
	config.set_value("rewards", "credits", balance - cost)
	config.set_value("reward_outfits", id, true)
	equip(id)
	return true

func owns_night_shift(use_play: bool = false) -> bool:
	var section := "play_outfits" if use_play else "test_outfits"
	return config.get_value(section, NIGHT_SHIFT, false) == true

func outfit(use_play: bool = false) -> String:
	var id: String = config.get_value("outfit", "equipped", COURIER)
	if (id == NIGHT_SHIFT and owns_night_shift(use_play)) or owns_reward_outfit(id) or owns_season_outfit(id):
		return id
	return COURIER

func grant_test_outfit() -> void:
	config.set_value("test_outfits", NIGHT_SHIFT, true)
	equip(NIGHT_SHIFT)

func set_play_ownership(owned: bool, equip_purchase: bool) -> void:
	if owns_night_shift(true) == owned and not equip_purchase:
		return
	config.set_value("play_outfits", NIGHT_SHIFT, owned)
	if owned and equip_purchase:
		config.set_value("outfit", "equipped", NIGHT_SHIFT)
	_save()

func equip(id: String, use_play: bool = false) -> void:
	if id == COURIER or (id == NIGHT_SHIFT and owns_night_shift(use_play)) or owns_reward_outfit(id) or owns_season_outfit(id):
		config.set_value("outfit", "equipped", id)
		_save()

func mastery_mask(level: int) -> int:
	var saved: Variant = config.get_value("course_mastery", str(level), 0)
	return saved & Mastery.ALL if saved is int and saved >= 0 else 0

func record(level: int, score: int, completed: bool, level_count: int, revived: bool = false,
		elapsed_ms: int = 0, splits: PackedInt32Array = PackedInt32Array(),
		replay: PackedByteArray = PackedByteArray(), playback: Dictionary = {}, mastery: Mastery = null) -> bool:
	var new_best := score > best(level)
	if new_best:
		config.set_value("best", str(level), score)
	if completed:
		var medal := Courses.medal(level, score, revived)
		if medal > course_medal(level):
			config.set_value("course_medals", str(level), medal)
			if level >= Courses.MASTER_FIRST and medal == Courses.Medal.GOLD:
				_award_master_reward()
		var previous_time := fastest_time(level)
		if not revived and elapsed_ms > 0 and (previous_time == 0 or elapsed_ms < previous_time):
			config.set_value("course_times", str(level), elapsed_ms)
			config.set_value("course_splits", str(level), splits.duplicate())
		if not revived and not replay.is_empty():
			_record_ghost(level, elapsed_ms, replay, playback)
		if not revived and mastery != null:
			_award_mastery(level, mastery)
		var next_unlocked := mini(level + 1, level_count - 1)
		if next_unlocked > unlocked(level_count):
			config.set_value("course", "unlocked", next_unlocked)
	_save()
	return new_best

func _award_mastery(level: int, run: Mastery) -> void:
	var earned := Mastery.earned_mask(level, run.values())
	var saved := mastery_mask(level)
	var reward := 0
	for goal in Mastery.COUNT:
		var bit := 1 << goal
		if (earned & bit) != 0 and (saved & bit) == 0:
			reward += Mastery.goal_reward(level, goal)
	if reward > 0:
		config.set_value("course_mastery", str(level), saved | earned)
		config.set_value("rewards", "credits", credits() + reward)

func _record_ghost(level: int, elapsed_ms: int, replay: PackedByteArray, playback: Dictionary) -> void:
	var previous: int = course_ghost(level).get("time", 0)
	if previous > 0 and previous <= elapsed_ms:
		return
	if Ghost.valid(replay, elapsed_ms, Courses.finish_distance(level)):
		config.set_value("course_ghosts", str(level), {
			"format": Ghost.FORMAT, "course": Courses.replay_signature(level),
			"time": elapsed_ms, "frames": Marshalls.raw_to_base64(replay),
			"playback": playback,
		})

func _save() -> void:
	var temporary_path := SAVE_PATH + ".tmp"
	var error := config.save(temporary_path)
	if error == OK:
		error = DirAccess.rename_absolute(temporary_path, SAVE_PATH)
	if error != OK:
		push_warning("Could not save player data: %s" % error_string(error))
