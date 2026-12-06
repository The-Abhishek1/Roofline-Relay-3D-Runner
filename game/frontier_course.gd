extends RefCounted

const Courses = preload("res://game/courses.gd")
const Endless = preload("res://game/endless.gd")

enum Route { APPROACH, RIVERBANK, CANOPY }

const SPLIT := 124.0
const MERGE := 304.0
const NOTICE_FROM := 92.0
const ROUTES := [Route.RIVERBANK, Route.CANOPY]
const FINISH_REWARDS := {Route.RIVERBANK: 35, Route.CANOPY: 65}
const APPROACH := [".o.", "Jo.", ".oS", "GoX", "SoJ", "ooS", "*oo", "XoS", "ooo", ".oo", "ooo"]
const BRANCHES := {
	Route.RIVERBANK: ["ooo", "Lo.", "Go.", "oSo", "Lo.", "ooo", "LLL", "ooo", "oGo",
		"Loo", ".o*", "SLo", "o.o", "GoS", "oLo", "ooo", "Joo", "ooo"],
	Route.CANOPY: ["ooo", "o*L", "oLo", "oS*", "JJJ", "ooo", "X*o", "SSS", "ooo",
		"o*X", "Soo", "GGG", "ooo", "L*o", "oSo", "LLL", "ooo", "ooo"],
}
const EXIT := ["ooo", "Go.", "Lo.", ".oS", "o*o", "oLo", "oSo", "Go.", "ooo", "ooo"]
const FINISH := 407.0
const CANOPY_BONUS := 180
const CANOPY_PICKUP_OFFSET := 1000

var route: Route = Route.APPROACH

func lock_route(lane_position: float) -> void:
	if route == Route.APPROACH:
		route = Route.CANOPY if lane_position > Courses.LANE_WIDTH * 0.5 else Route.RIVERBANK

func speed(distance: float) -> float:
	var canopy_pace := 1.15 if route == Route.CANOPY and distance < MERGE else 0.0
	return Endless.START_SPEED + distance * 0.017 + canopy_pace

static func rows(route_id: Route) -> Array[String]:
	var selected := Route.CANOPY if route_id == Route.CANOPY else Route.RIVERBANK
	var result: Array[String] = []
	result.assign(APPROACH + BRANCHES[selected] + EXIT)
	return result

static func merge_row() -> int:
	return APPROACH.size() + BRANCHES[Route.RIVERBANK].size()

static func center(distance: float, route_id: Route) -> Vector2:
	if route_id == Route.APPROACH or distance <= SPLIT or distance >= MERGE:
		return Vector2.ZERO
	var strength := smoothstep(SPLIT, 160.0, distance) * (1.0 - smoothstep(267.0, MERGE, distance))
	var separation := Vector2(-9.4, 0.0) if route_id == Route.RIVERBANK else Vector2(9.4, 4.0)
	return separation * strength

static func pickup_offset(row: int, route_id: Route) -> int:
	return CANOPY_PICKUP_OFFSET if route_id == Route.CANOPY and row >= APPROACH.size() and row < merge_row() else 0

static func path_name(route_id: Route) -> String:
	match route_id:
		Route.RIVERBANK: return "Riverbank"
		Route.CANOPY: return "Canopy"
	return "City approach"
