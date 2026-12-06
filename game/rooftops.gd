extends Node3D

const Courses = preload("res://game/courses.gd")
const Daily = preload("res://game/daily.gd")
const Endless = preload("res://game/endless.gd")
const Records = preload("res://game/records.gd")
const Courier = preload("res://game/courier.gd")
const Runners = preload("res://game/runner_profiles.gd")
const Shapes = preload("res://game/mesh_shapes.gd")
const CitySky = preload("res://game/city_sky.gdshader")
const ContactShadow = preload("res://game/contact_shadow.gdshader")
const RoofSurface = preload("res://game/roof_surface.gdshader")
const DistrictArt = preload("res://game/district_art.gd")
const Rush = preload("res://game/rush.gd")
const HighStakes = preload("res://game/high_stakes.gd")
const PhaseRun = preload("res://game/phase_run.gd")
const FrontierCourse = preload("res://game/frontier_course.gd")
const ForestTerrain = preload("res://game/forest_terrain.gd")
const ForestPath = preload("res://game/forest_path.gdshader")
const WorldTour = preload("res://game/world_tour.gd")
const TourCup = preload("res://game/tour_cup.gd")
const Season = preload("res://game/season.gd")
const GATE_SIGN_FONT = preload("res://game/ui/Lato-BlackItalic.ttf")

const SCENERY_BATCHES := ["window", "dusk_window", "unlit_window", "facade", "led_sign", "far_city"]
const STREAM_BEHIND := 36.0
const TOUR_SKIES := [
	[Color("#465879"), Color("#e4a08e")], [Color("#2e686b"), Color("#b8baa4")],
	[Color("#52738e"), Color("#f3b36f")], [Color("#665f80"), Color("#f4a384")],
]

const TOUR_DECKS := [
	[Color("#505a71"), Color("#4c596c"), Color("#8374a2")],
	[Color("#647859"), Color("#656552"), Color("#866246")],
	[Color("#c38d5b"), Color("#aa774f"), Color("#ba684b")],
	[Color("#88776f"), Color("#766961"), Color("#a06b5c")],
]

var _materials: Dictionary = {}
var _batches: Dictionary = {}
var _packages: Dictionary = {}
var _package_slots: Dictionary = {}
var _sweepers: Dictionary = {}
var _courier: Courier
var _ghost: Courier
var _runner_id := Runners.COURIER
var _district: DistrictArt
var _district_level := -1
var _night := false
var _sky_material: ShaderMaterial
var _sky_dome: MeshInstance3D
var _contact_shadow: MeshInstance3D
var _track_rows: Array = []
var _sparks: Array[CPUParticles3D] = []
var _next_spark := 0
var _chunk_nodes: Dictionary = {}
var _chunk_rows: Dictionary = {}
var _first_chunk := 0
var _next_chunk := 0
var _endless_seed := 0
var _low_detail := false
var _rush_mode := false
var _blackout_mode := false
var _stakes_mode := false
var _reverse_mode := false
var _headlamp: SpotLight3D
var _overdrive_trail: CPUParticles3D
var _phase_panels: Array[Dictionary] = []
var _forest: ForestTerrain
var _forest_surfaces: Dictionary = {}
var _frontier_route: FrontierCourse.Route = FrontierCourse.Route.APPROACH
var _tour: WorldTour
var _cup_mode := false
var _tour_sky := -1.0

func build(level: int, endless: bool = false, run_seed: int = 0, low_detail: bool = false,
		daily_day: int = -1, runner_id: String = Runners.COURIER, rush: bool = false,
		custom_rows: Array[String] = [], custom_finish: float = 0.0, blackout: bool = false, stakes: bool = false,
		reverse: bool = false, frontier: bool = false, tour: WorldTour = null, cup: bool = false) -> void:
	_tour = tour
	_cup_mode = cup
	_low_detail = low_detail
	_rush_mode = rush
	_blackout_mode = blackout
	_stakes_mode = stakes
	_reverse_mode = reverse
	_endless_seed = run_seed
	_runner_id = runner_id
	_district_level = level if not endless and daily_day < 0 and not frontier else -1
	_night = not frontier and _tour == null and (endless or (daily_day < 0 and level in [2, 5, 8]))
	_create_materials()
	_create_roof_surface()
	var uses_trails := frontier or _tour != null
	var urban_level := 0 if uses_trails else level
	_set_city_palette(urban_level, endless and not uses_trails, daily_day >= 0)
	_create_environment(urban_level, endless and not uses_trails, daily_day >= 0)
	if _tour != null:
		_create_trail_materials()
		_create_tour_materials()
	if frontier:
		_build_frontier()
	elif endless and custom_rows.is_empty():
		stream_endless(0.0)
	else:
		var finish := Daily.FINISH if daily_day >= 0 else Courses.finish_distance(level)
		_track_rows = Daily.rows(daily_day) if daily_day >= 0 else Courses.LEVELS[level]["rows"]
		if not custom_rows.is_empty():
			finish = custom_finish
			_track_rows = custom_rows
		_create_roof(_track_rows, finish)
		if _reverse_mode:
			_finish_gate(0.0, "reverse_gate")
		if daily_day < 0 and custom_rows.is_empty():
			_create_split_gates(finish)
		var city_seed := 1283 + level * 33 if daily_day < 0 else daily_day * 197 + 26
		if not custom_rows.is_empty() and not _reverse_mode:
			city_seed = 1283 + run_seed * 33
		_create_city(city_seed, -19, int(finish) + 106)
		if _district_level in [3, 6]:
			_create_side_rail(finish)
		_box("shadow", Vector3(120.0, 0.2, finish + 240.0), Vector3(0.0, -14.0, -finish * 0.5))
		_draw_batches(self)
		if _district_level in [1, 3, 4, 5, 6, 7, 8]:
			_district = DistrictArt.new()
			add_child(_district)
			var art_level := _district_level - 3 if _district_level >= Courses.MASTER_FIRST else _district_level
			_district.build(art_level, finish, _materials, _low_detail)
	_courier = _create_courier()
	_create_contact_shadow()
	_create_pickup_effects()

func stream_endless(distance: float) -> void:
	var ahead := 155.0 if _low_detail else 230.0
	while (not _cup_mode or _next_chunk < WorldTour.STAGES_PER_LAP) and _chunk_start(_next_chunk) < distance + ahead:
		_build_chunk(_next_chunk)
		_next_chunk += 1
	while _chunk_start(_first_chunk + 1) < distance - STREAM_BEHIND:
		_remove_chunk(_first_chunk)
		_first_chunk += 1

func endless_row(index: int) -> String:
	var count := _chunk_size()
	var chunk := floori(float(index) / count)
	if not _chunk_rows.has(chunk):
		return ""
	return _chunk_rows[chunk][index % count]

func _chunk_start(index: int) -> float:
	return WorldTour.stage_start(index) if _tour != null else Endless.chunk_start(index)

func _chunk_size() -> int:
	return WorldTour.ROWS_PER_STAGE if _tour != null else Endless.ROWS_PER_CHUNK

func _build_chunk(index: int) -> void:
	var chunk := Node3D.new()
	add_child(chunk)
	_chunk_nodes[index] = chunk
	if _tour != null:
		_build_tour_chunk(index, chunk)
		return
	var rows: Array[String]
	if _rush_mode:
		rows = Rush.rows(_endless_seed, index)
	elif _stakes_mode:
		rows = HighStakes.rows(_endless_seed, index)
	else:
		rows = Endless.generate(_endless_seed, index)
	_chunk_rows[index] = rows
	var start := -14.0 if index == 0 else Endless.chunk_start(index)
	var end := Endless.chunk_start(index + 1)
	_create_track(rows, index * Endless.ROWS_PER_CHUNK, start, end, chunk)
	if _rush_mode:
		var gate := maxi(0, ceili((start - Rush.GATE_FIRST) / Rush.GATE_SPACING))
		var distance := Rush.gate_distance(gate)
		if distance < end:
			_finish_gate(distance, "rush_gate")
	elif _stakes_mode:
		for checkpoint in HighStakes.CHECKPOINTS.size():
			var distance: int = HighStakes.CHECKPOINTS[checkpoint]
			if distance >= start and distance < end:
				_bank_gate(chunk, distance, checkpoint + 1)
	_create_supports(int(start + 7.0), int(end))
	_create_city(_endless_seed + index * 17, int(start + 4.0), int(end))
	_box("shadow", Vector3(120.0, 0.2, end - start), Vector3(0.0, -14.0, -(start + end) * 0.5))
	_draw_batches(chunk)

func _remove_chunk(index: int) -> void:
	var chunk: Node3D = _chunk_nodes[index]
	remove_child(chunk)
	chunk.queue_free()
	_chunk_nodes.erase(index)
	_chunk_rows.erase(index)
	var first_id := index * _chunk_size() * 3
	for id in range(first_id, first_id + _chunk_size() * 3):
		_packages.erase(id)
		_package_slots.erase(id)
		if _tour != null:
			_packages.erase(-id - 1)
			_package_slots.erase(-id - 1)

func set_low_detail(enabled: bool) -> void:
	if _low_detail == enabled:
		return
	_low_detail = enabled
	_sky_material.set_shader_parameter("clouds_enabled", not enabled)
	_sky_material.set_shader_parameter("stars_enabled", _night and not enabled)
	_materials["deck"].set_shader_parameter("detail_enabled", not enabled)
	if is_instance_valid(_district):
		_district.set_low_detail(enabled)
	if is_instance_valid(_forest):
		_forest.set_low_detail(enabled)
	for surface in _forest_surfaces.values():
		surface.set_shader_parameter("detail_enabled", not enabled)
	for batch in find_children("*", "MultiMeshInstance3D", true, false):
		if batch.has_meta("scenery_detail"):
			batch.visible = not enabled

func pose(distance: float, lane_position: float, height: float, sliding: bool, stride: float) -> void:
	var center := _tour.path_center(distance) if _tour != null else FrontierCourse.center(distance, _frontier_route)
	_courier.pose(Vector3(lane_position + center.x, height + center.y, -distance), sliding, stride, height)
	if _headlamp != null:
		_headlamp.position = Vector3(lane_position * 0.64, 2.45 + height * 0.27, -distance + 0.6)
	_sky_dome.position = Vector3(center.x, center.y, -distance)
	if _tour != null:
		_update_tour_sky(distance)
	var row := roundi((distance - Courses.FIRST_ROW) / Courses.ROW_SPACING)
	var tiles := ""
	if row >= 0 and absf(distance - Courses.row_distance(row)) < Courses.GAP_HALF_LENGTH:
		tiles = endless_row(row) if _track_rows.is_empty() else (_track_rows[row] if row < _track_rows.size() else "")
	var lane := clampi(roundi(lane_position / Courses.LANE_WIDTH) + 1, 0, 2)
	_contact_shadow.visible = tiles.is_empty() or not Courses.is_gap(tiles[lane])
	_contact_shadow.position = Vector3(lane_position + center.x, center.y + 0.038, -distance + 0.10)
	_contact_shadow.scale = Vector3(1.0, 1.0, 1.0 + (0.46 if sliding else height * 0.22))
	_contact_shadow.material_override.set_shader_parameter("opacity", maxf(0.19, 0.57 - height * 0.22))

func set_headlamp(high: bool, charge: float) -> void:
	_headlamp.spot_range = 50.0 if high else 24.0
	_headlamp.spot_angle = 33.0 if high else 38.0
	_headlamp.light_energy = (13.0 if high else 3.4) * smoothstep(0.0, 21.0, charge)

func set_overdrive_trail(active: bool) -> void:
	if _overdrive_trail == null:
		if not active:
			return
		var sparks := CPUParticles3D.new()
		sparks.emitting = false
		sparks.amount = 24
		sparks.lifetime = 0.38
		sparks.position = Vector3(0.0, 0.78, 0.31)
		sparks.direction = Vector3(0.0, 0.0, 1.0)
		sparks.spread = 22.0
		sparks.gravity = Vector3(0.0, -1.0, 0.0)
		sparks.initial_velocity_min = 4.0
		sparks.initial_velocity_max = 7.0
		sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		sparks.emission_box_extents = Vector3(0.36, 0.18, 0.095)
		var fade := Gradient.new()
		fade.colors = PackedColorArray([Color("#ffeb91"), Color("#fa664100")])
		sparks.color_ramp = fade
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.vertex_color_use_as_albedo = true
		sparks.material_override = material
		sparks.mesh = Shapes.beveled_box(Vector3(0.055, 0.055, 0.24), 0.018)
		sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_courier.add_child(sparks)
		_overdrive_trail = sparks
	if _overdrive_trail.emitting != active:
		_overdrive_trail.emitting = active

func preview_courier(angle: float, time: float) -> void:
	_courier.preview(angle, time)

func update_sweepers(time: float, distance: float, speed: float, boosted_speed: float,
		boost_left: float, arrivals: Dictionary = {}) -> bool:
	var nearby := false
	for row: int in _sweepers:
		var gate: Dictionary = _sweepers[row]
		var range_left := Courses.row_distance(row) - distance
		var gantry: Node3D = gate["gantry"]
		# The chase camera still trails the runner as they pass beneath the frame.
		gantry.visible = range_left >= -1.2
		if not gantry.visible:
			continue
		nearby = nearby or (range_left >= 0.0 and range_left < 28.0)
		var remaining := maxf(range_left, 0.0)
		var boosted_distance := minf(remaining, boosted_speed * boost_left)
		var eta := boosted_distance / boosted_speed + (remaining - boosted_distance) / speed
		var cargo: Node3D = gate["cargo"]
		cargo.position.x = Courses.sweeper_x(row, time)
		var safe_lane := Courses.sweeper_safe_lane(row, arrivals.get(row, time + eta))
		var lights: Array[MeshInstance3D] = gate["lights"]
		for lane in lights.size():
			lights[lane].visible = lane == safe_lane
	return nearby

func set_runner(id: String) -> void:
	if id == _runner_id or not Runners.ROSTER.has(id):
		return
	remove_child(_courier)
	_courier.queue_free()
	_runner_id = id
	_courier = _create_courier()

func create_ghost() -> void:
	_ghost = _create_courier()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.33, 0.90, 1.0, 0.37)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for part: MeshInstance3D in _ghost.find_children("*", "MeshInstance3D", true, false):
		part.material_override = material
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var marker := _part(_ghost, "magnet", Vector3(0.22, 0.22, 0.09), Vector3(0.0, 2.09, 0.0))
	marker.rotation.z = PI * 0.25
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func pose_ghost(sample: Vector4, stride: float, center: Vector2 = Vector2.ZERO) -> void:
	_ghost.pose(Vector3(sample.y + center.x, sample.z + center.y, -sample.x), sample.w > 0.0, stride, sample.z)

func mark_practice_finish(distance: float) -> void:
	_finish_gate(distance, "shield")
	_draw_batches(self)

func _create_contact_shadow() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.53, 1.68)
	var material := ShaderMaterial.new()
	material.shader = ContactShadow
	_contact_shadow = MeshInstance3D.new()
	_contact_shadow.mesh = plane
	_contact_shadow.material_override = material
	_contact_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_contact_shadow)

func animate_packages(time: float, distance: float) -> void:
	if is_instance_valid(_district):
		_district.animate(time, distance)
	for id in _packages:
		var item: Node3D = _packages[id]
		if not _package_slots.has(id) or not item.visible or absf(item.position.z + distance) > 60.0:
			continue
		item.rotation.y = time * 2.5 + float(id) * 0.65
		item.position.y = float(_package_slots[id]) + sin(time * 4.0 + float(id)) * 0.08

func collect(row: int, lane: int) -> void:
	var id := _tour.pickup_id(row, lane) if _tour != null else row * 3 + lane + FrontierCourse.pickup_offset(row, _frontier_route)
	if _packages.has(id):
		var marker: Node3D = _packages[id]
		marker.hide()
		if not _low_detail:
			var spark := _sparks[_next_spark]
			_next_spark = (_next_spark + 1) % _sparks.size()
			spark.position = marker.position + Vector3.UP * 0.1
			spark.color = marker.get_meta("spark_color", Color("#ffe5a3"))
			spark.restart()
			spark.emitting = true

func update_replay_pickups(time_ms: float, pickup_times: Dictionary) -> void:
	for id in pickup_times:
		var marker: Node3D = _packages.get(id)
		if is_instance_valid(marker):
			marker.visible = time_ms < pickup_times[id]

func _create_pickup_effects() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	for index in 4:
		var sparks := CPUParticles3D.new()
		sparks.amount = 9
		sparks.one_shot = true
		sparks.emitting = false
		sparks.lifetime = 0.27
		sparks.explosiveness = 1.0
		sparks.spread = 90.0
		sparks.gravity = Vector3(0.0, -3.2, 1.1)
		sparks.initial_velocity_min = 2.7
		sparks.initial_velocity_max = 5.2
		sparks.mesh = Shapes.beveled_box(Vector3(0.075, 0.075, 0.075), 0.018)
		sparks.material_override = material
		add_child(sparks)
		_sparks.append(sparks)

func set_outfit(id: String) -> void:
	var colors: Array = Runners.ROSTER[_runner_id]["colors"]
	match id:
		Records.NIGHT_SHIFT: colors = ["#4f92a7", "#9a80c5", "#7cf5df"]
		Records.SIGNAL_FLARE: colors = ["#a94370", "#eab170", "#ffce75"]
		Records.GLACIER: colors = ["#6987d1", "#576783", "#e1f4ff"]
		Season.SKYLINE: colors = ["#433f94", "#4ba3be", "#a4f7ff"]
		Season.SCOUT: colors = ["#a34e32", "#c99a61", "#ffcb83"]
		Season.LANTERN: colors = ["#285b53", "#d4a756", "#b6ffbc"]
	var jacket: StandardMaterial3D = _materials["jacket"]
	var pack: StandardMaterial3D = _materials["backpack"]
	var helmet: StandardMaterial3D = _materials["helmet"]
	jacket.albedo_color = Color(colors[0])
	_materials["jacket_trim"].albedo_color = jacket.albedo_color.darkened(0.41)
	pack.albedo_color = Color(colors[1])
	helmet.albedo_color = Color(colors[2])
	helmet.emission = helmet.albedo_color
	_courier.set_outfit(id)

func _create_materials() -> void:
	_material("concrete", Color("#323c51"))
	_material("edges", Color("#738293"))
	_material("paint", Color("#7e91a4"))
	_material("deck_seam", Color("#1c2536"))
	_material("peach", Color("#ffa67c"), 0.17)
	_material("shadow", Color("#211e36"))
	_material("mint", Color("#e3fa83"), 0.24)
	_material("cyan", Color("#71e6dc"), 0.16)
	_material("cream", Color("#f4d0ae"), 0.1)
	_material("jacket", Color("#ea6d4b"))
	_material("jacket_trim", Color("#80433d"))
	_material("pants", Color("#3a4760"))
	_material("harness", Color("#232d41"))
	_material("undersuit", Color("#131e30"))
	_material("visor", Color("#1b3e57"))
	_material("visor_glint", Color("#83dade"), 0.34)
	_material("face", Color("#b57953"))
	_material("backpack", Color("#f8b45d"))
	_material("helmet", Color("#e3fa83"), 0.24)
	_material("left_city", Color("#66566d"))
	_material("right_city", Color("#70556a"))
	_material("tower", Color("#49415c"))
	_material("far_city", Color("#49415c"))
	_material("window", Color("#f3a46e"), 0.21)
	_material("dusk_window", Color("#79b1cf"), 0.14)
	_material("unlit_window", Color("#26364d"))
	_material("facade", Color("#424e64"))
	_material("led_sign", Color("#fb91b6"), 0.49)
	_material("shield", Color("#c399ff"), 0.34)
	_material("magnet", Color("#60f8ec"), 0.30)
	_material("crate", Color("#564066"))
	_material("crate_stripe", Color("#f297cc"), 0.42)
	_material("boost", Color("#fff192"), 0.82)
	_material("checkpoint", Color("#9dc3fe"), 0.34)
	_material("district_metal", Color("#677888"))
	_material("district_lamp", Color("#cf9afc") if _district_level in [5, 8] else Color("#a6eef9"), 0.61)
	_material("rail_gold", Color("#efac64"), 0.28)
	_material("train_body", Color("#6b4541"))
	_material("rush_gate", Color("#65ffde"), 0.85)
	_material("sweeper_case", Color("#624340"))
	_material("sweeper_beacon", Color("#ffb05f"), 0.77)
	_material("sweeper_path", Color("#9cff87"), 0.71)
	if _blackout_mode:
		_material("battery", Color("#ffbc54"), 1.12)
	if _stakes_mode:
		_material("bank_gate", Color("#ffd37b"), 0.92)
	if _reverse_mode:
		_material("reverse_gate", Color("#c8a7ff"), 0.90)

func _create_roof_surface() -> void:
	var surface := ShaderMaterial.new()
	surface.shader = RoofSurface
	var color := Color("#2a3547")
	if _district_level in [4, 7]:
		color = Color("#263c46")
	elif _district_level in [5, 8]:
		color = Color("#282741")
	surface.set_shader_parameter("surface_color", color)
	surface.set_shader_parameter("wet", _district_level in [4, 7])
	surface.set_shader_parameter("detail_enabled", not _low_detail)
	_materials["deck"] = surface

func _set_city_palette(level: int, endless: bool, daily: bool) -> void:
	var colors := ["#46516d", "#574a60"] if _is_daytime(level, endless, daily) else ["#344862", "#494361"]
	if not endless and not daily and Courses.LEVELS[level].has("buildings"):
		colors = Courses.LEVELS[level]["buildings"]
	_materials["left_city"].albedo_color = Color(colors[0])
	_materials["right_city"].albedo_color = Color(colors[1])
	_materials["tower"].albedo_color = Color(colors[0]).darkened(0.25)
	_materials["far_city"].albedo_color = Color(colors[1]).darkened(0.12)

func _is_daytime(level: int, endless: bool, daily: bool) -> bool:
	return daily or (not endless and level in [0, 1, 3, 6, 7])

func _material(id: String, color: Color, light: float = 0.0) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	if light > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = light
	_materials[id] = material

func _create_environment(level: int, endless: bool, daily: bool) -> void:
	var top := Color(Courses.LEVELS[level]["sky"][0])
	var horizon := Color(Courses.LEVELS[level]["sky"][1])
	if _reverse_mode:
		top = top.lerp(Color("#171d4a"), 0.55)
		horizon = horizon.lerp(Color("#a487df"), 0.53)
	elif _blackout_mode:
		top = Color("#050b1c")
		horizon = Color("#253653")
	elif _stakes_mode:
		top = Color("#221934")
		horizon = Color("#b37151")
	elif _rush_mode:
		top = Color("#2d1f43")
		horizon = Color("#a55f79")
	elif endless:
		top = Color("#172148")
		horizon = Color("#756ba5")
	elif daily:
		top = Color("#233856")
		horizon = Color("#df9277")
	elif _district_level == 4:
		top = Color("#183342")
		horizon = Color("#719d9d")
	elif _district_level == 5:
		top = Color("#171a4b")
		horizon = Color("#605c9e")
	_sky_material = ShaderMaterial.new()
	_sky_material.shader = CitySky
	_sky_material.set_shader_parameter("zenith", top.darkened(0.12))
	_sky_material.set_shader_parameter("horizon", horizon)
	var warm := _is_daytime(level, endless, daily)
	_sky_material.set_shader_parameter("sun_color", Color("#ffe0a9") if warm else Color("#c4d3fa"))
	_sky_material.set_shader_parameter("sun_direction", Vector3(0.37 if warm else -0.36, 0.12 if warm else 0.20, -1.0))
	_sky_material.set_shader_parameter("clouds_enabled", not _low_detail)
	_sky_material.set_shader_parameter("stars_enabled", _night and not _low_detail)
	var dome := SphereMesh.new()
	dome.radius = 90.0
	dome.height = 180.0
	dome.radial_segments = 28
	dome.rings = 14
	_sky_dome = MeshInstance3D.new()
	_sky_dome.mesh = dome
	_sky_dome.material_override = _sky_material
	_sky_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sky_dome)
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = horizon
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	environment.ambient_light_color = Color("#d6e4ff")
	environment.ambient_light_energy = 0.27 if _blackout_mode else 0.66
	environment.fog_enabled = true
	environment.fog_light_color = horizon.lerp(top, 0.48)
	environment.fog_density = 0.008
	environment.fog_sky_affect = 0.04
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-43, -29, 0)
	sun.light_color = Color("#ffce9c") if warm else Color("#c6cfff")
	sun.light_energy = 0.34 if _blackout_mode else 1.08
	add_child(sun)
	if _blackout_mode:
		_headlamp = SpotLight3D.new()
		_headlamp.rotation_degrees.x = -13.0
		_headlamp.light_color = Color("#e4efff")
		_headlamp.spot_attenuation = 0.65
		_headlamp.spot_angle_attenuation = 1.25
		add_child(_headlamp)

func _create_roof(rows: Array, finish: float) -> void:
	_create_track(rows, 0, -14.0, finish + 16.0, self)
	_create_supports(-14, int(finish) + 25)
	_finish_gate(finish, "reverse_gate" if _reverse_mode else "mint")

func set_frontier_route(route: FrontierCourse.Route) -> void:
	_frontier_route = route
	_track_rows = FrontierCourse.rows(route)

func set_tour_route() -> void:
	_chunk_rows[_tour.fork_stage] = _tour_rows(_tour.fork_stage, _tour.fork_route)

func _tour_rows(stage: int, route: FrontierCourse.Route = FrontierCourse.Route.RIVERBANK) -> Array[String]:
	if _cup_mode:
		return TourCup.rows(_endless_seed, stage, route)
	return WorldTour.fork_layout(_endless_seed, stage, route)

func _update_tour_sky(distance: float) -> void:
	var stage := WorldTour.stage_at(distance)
	var start := WorldTour.stage_start(stage)
	var blend := 1.0 if stage == 0 else smoothstep(start, start + 36.0, distance)
	var key := stage + blend
	if key == _tour_sky:
		return
	_tour_sky = key
	var previous: Array = TOUR_SKIES[WorldTour.biome(stage - 1)]
	var current: Array = TOUR_SKIES[WorldTour.biome(stage)]
	_sky_material.set_shader_parameter("zenith", previous[0].lerp(current[0], blend))
	_sky_material.set_shader_parameter("horizon", previous[1].lerp(current[1], blend))

func _build_tour_chunk(index: int, chunk: Node3D) -> void:
	var biome := WorldTour.biome(index)
	var rows := _tour_rows(index)
	var first := index * WorldTour.ROWS_PER_STAGE
	var start := _chunk_start(index) if index > 0 else -14.0
	var end := _chunk_start(index + 1)
	_chunk_rows[index] = rows
	if not _cup_mode or biome == WorldTour.Biome.FOREST:
		_build_tour_fork(index, chunk, rows, start, end)
	elif biome == WorldTour.Biome.CITY:
		_create_track(rows, first, start, end, chunk)
	else:
		var color := Color("#c38d5b") if biome == WorldTour.Biome.DESERT else Color("#88776f")
		var track_end := end + 13.0 if biome == WorldTour.Biome.VILLAGE else end
		_frontier_section(rows, first, start, track_end, FrontierCourse.Route.APPROACH, color, chunk)
	match biome:
		WorldTour.Biome.CITY:
			_create_supports(int(start), int(end))
			_create_city(_endless_seed + index * 17, int(start), int(end) - 10, 0.0 if _cup_mode else 6.5)
			_box("shadow", Vector3(120.0, 0.2, end - start), Vector3(0.0, -14.0, -(start + end) / 2.0))
		WorldTour.Biome.FOREST:
			var forest := ForestTerrain.new()
			chunk.add_child(forest)
			forest.build(_low_detail, int(start), int(end), WorldTour.fork_origin(index))
		WorldTour.Biome.DESERT, WorldTour.Biome.VILLAGE:
			var track_end := end + 13.0 if _cup_mode and biome == WorldTour.Biome.VILLAGE else end
			_create_tour_scenery(index, start, track_end, biome == WorldTour.Biome.DESERT)
			_frontier_sign(0.0, start + 2.0, WorldTour.BIOMES[biome].to_upper(), "canopy_mark", chunk)
			if _cup_mode and biome == WorldTour.Biome.VILLAGE:
				_finish_gate(end, "canopy_mark")
				_frontier_sign(0.0, end - 0.55, "CUP FINISH", "canopy_mark", chunk)
	_draw_batches(chunk)

func _build_tour_fork(stage: int, chunk: Node3D, rows: Array[String], start: float, end: float) -> void:
	var fork := WorldTour.fork_distance(stage)
	var merge := WorldTour.merge_distance(stage)
	var first := stage * WorldTour.ROWS_PER_STAGE
	var from := WorldTour.fork_row(stage)
	var to := WorldTour.merge_row(stage)
	var canopy := _tour_rows(stage, FrontierCourse.Route.CANOPY)
	var palette: Array = TOUR_DECKS[WorldTour.biome(stage)]
	_frontier_section(rows.slice(0, from), first, start, fork, FrontierCourse.Route.APPROACH, palette[0], chunk)
	_frontier_section(rows.slice(from, to), first + from, fork, merge,
		FrontierCourse.Route.RIVERBANK, palette[1], chunk, stage)
	_frontier_section(canopy.slice(from, to), first + from, fork, merge,
		FrontierCourse.Route.CANOPY, palette[2], chunk, stage)
	_frontier_section(rows.slice(to), first + to, merge, end, FrontierCourse.Route.APPROACH, palette[0], chunk)
	var left := WorldTour.trail_name(stage, FrontierCourse.Route.RIVERBANK)
	var right := WorldTour.trail_name(stage, FrontierCourse.Route.CANOPY)
	_frontier_sign(-1.83, fork - 13.0, "← " + left.to_upper(), "river_mark", chunk)
	_frontier_sign(1.83, fork - 13.0, right.to_upper() + " →", "canopy_mark", chunk)

func _create_tour_materials() -> void:
	_material("dune", Color("#b27345"))
	_material("sandstone", Color("#aa5639"))
	_material("sandstone_lip", Color("#dd9365"))
	_material("cactus", Color("#52785a"))
	_material("village_ground", Color("#646646"))
	_material("village_wall", Color("#e0ab76"))
	_material("village_roof", Color("#9e4637"))
	_material("village_shutter", Color("#426b73"))
	_material("awning_canvas", Color("#f6ba72"))

func _create_tour_scenery(index: int, start: float, end: float, desert: bool) -> void:
	var ground := "dune" if desert else "village_ground"
	_box(ground, Vector3(170.0, 0.6, end - start), Vector3(0.0, -2.95, -(start + end) / 2.0))
	var random := RandomNumberGenerator.new()
	random.seed = _endless_seed ^ (index * 607)
	for distance in range(int(start) + 8, int(end) - 7, 9):
		var z := -float(distance)
		var split := not _cup_mode and distance >= WorldTour.fork_distance(index) and distance <= WorldTour.merge_distance(index)
		var clearance := 6.1 if split else 0.0
		for side: float in [-1.0, 1.0]:
			if desert:
				var x := side * random.randf_range(12.0 + clearance, 34.0 + clearance)
				var size := random.randf_range(0.7, 1.4)
				_box("sandstone", Vector3(9.0, 5.2, 7.0) * size, Vector3(x, -2.64 + 2.6 * size, z))
				_box("sandstone_lip", Vector3(8.2, 0.8, 6.6) * size, Vector3(x, -2.64 + 4.4 * size, z))
				_box("sandstone", Vector3(5.2, 4.5, 4.8) * size, Vector3(x, -2.64 + 7.1 * size, z))
				var cactus := Vector3(side * random.randf_range(4.9 + clearance, 9.0 + clearance), -1.5, z)
				_box("cactus", Vector3(0.35, 2.3, 0.36), cactus)
				_box("cactus", Vector3(0.98, 0.24, 0.29), cactus + Vector3(side * 0.30, 0.2, 0.0))
				_box("cactus", Vector3(0.25, 0.73, 0.30), cactus + Vector3(side * 0.67, 0.55, 0.0))
			else:
				var x := side * random.randf_range(7.0 + clearance, 14.0 + clearance)
				var height := random.randf_range(4.6, 7.0)
				var top := height - 2.64
				_box("village_wall", Vector3(5.2, height, 5.1), Vector3(x, top - height / 2.0, z))
				for roof_step in 3:
					_box("village_roof", Vector3(6.1 - roof_step * 1.7, 0.45, 5.7), Vector3(x, top + roof_step * 0.43, z))
				for window_x in [x - 1.4, x + 1.4]:
					_box("village_shutter", Vector3(1.16, 1.35, 0.15), Vector3(window_x, top - 1.57, z + 2.6))
					_box("awning_canvas", Vector3(0.74, 0.86, 0.1), Vector3(window_x, top - 1.48, z + 2.7))
				_box("forest_post", Vector3(0.15, 2.35, 0.15), Vector3(side * (4.38 + clearance), -0.8, z))
				_box("canopy_mark", Vector3(0.33, 0.44, 0.33), Vector3(side * (4.38 + clearance), 0.51, z))

func _sandstone_block(x: float, distance: float, height: float) -> void:
	var at := Vector3(x, height, -distance)
	_box("sandstone", Vector3(2.15, 1.65, 0.92), at + Vector3(0.0, 0.825, 0.0))
	_box("sandstone_lip", Vector3(1.85, 0.30, 1.04), at + Vector3(0.0, 1.54, 0.02))
	_box("sandstone", Vector3(1.05, 0.50, 0.71), at + Vector3(0.36, 1.85, 0.04))

func _awning(x: float, distance: float, height: float) -> void:
	var at := Vector3(x, height, -distance)
	for side: float in [-1.0, 1.0]:
		_box("forest_post", Vector3(0.10, 1.38, 0.21), at + Vector3(side * 1.07, 0.69, 0.0))
	for strip in 7:
		var cloth := "awning_canvas" if strip % 2 == 0 else "village_roof"
		var across := (strip - 3) * 0.32
		_box(cloth, Vector3(0.32, 0.20, 1.22), at + Vector3(across, 1.28, 0.0))
		_box(cloth, Vector3(0.32, 0.23, 0.12), at + Vector3(across, 1.14, 0.61))

func _create_trail_materials() -> void:
	_material("forest_post", Color("#594636"))
	_material("forest_leaf", Color("#66975c"))
	_material("forest_bark_end", Color("#b68555"))
	_material("river_mark", Color("#83e5e1"), 0.26)
	_material("canopy_mark", Color("#f7d58a"), 0.28)

func _build_frontier() -> void:
	_track_rows = FrontierCourse.rows(FrontierCourse.Route.APPROACH)
	_create_trail_materials()
	_create_track(FrontierCourse.APPROACH, 0, -14.0, FrontierCourse.SPLIT, self)
	_create_supports(-14, 120)
	_create_city(1283, -20, 105)
	var approach := FrontierCourse.APPROACH.size()
	_frontier_section(FrontierCourse.BRANCHES[FrontierCourse.Route.RIVERBANK], approach,
		FrontierCourse.SPLIT, FrontierCourse.MERGE, FrontierCourse.Route.RIVERBANK, Color("#656552"))
	_frontier_section(FrontierCourse.BRANCHES[FrontierCourse.Route.CANOPY], approach,
		FrontierCourse.SPLIT, FrontierCourse.MERGE, FrontierCourse.Route.CANOPY, Color("#866246"))
	_frontier_section(FrontierCourse.EXIT, FrontierCourse.merge_row(), FrontierCourse.MERGE,
		FrontierCourse.FINISH + 16.0, FrontierCourse.Route.APPROACH, Color("#647859"))
	_frontier_sign(-1.83, 111.0, "← RIVERBANK", "river_mark")
	_frontier_sign(1.83, 111.0, "CANOPY →", "canopy_mark")
	_finish_gate(FrontierCourse.FINISH, "mint")
	_draw_batches(self)
	_forest = ForestTerrain.new()
	add_child(_forest)
	_forest.build(_low_detail)

func _frontier_section(rows: Array, first_row: int, start: float, end: float,
		route: FrontierCourse.Route, color: Color, parent: Node3D = null, stage: int = -1) -> void:
	var owner_node := self if parent == null else parent
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for lane in 3:
		var strip_start := start
		for index in rows.size():
			var row := first_row + index
			var distance := Courses.row_distance(row)
			var tile: String = rows[index][lane]
			var center := _section_center(distance, route, stage)
			var x := Courses.lane_x(lane) + center.x
			if Courses.is_gap(tile):
				_frontier_strip(surface, lane, strip_start, distance - Courses.GAP_HALF_LENGTH, route, stage)
				strip_start = distance + Courses.GAP_HALF_LENGTH
				for edge in [-1.0, 1.0]:
					var at: float = distance + edge * (Courses.GAP_HALF_LENGTH + 0.10)
					var lip := _section_center(at, route, stage)
					_box("canopy_mark", Vector3(1.98, 0.045, 0.16), Vector3(lip.x + Courses.lane_x(lane), lip.y + 0.01, -at))
			match tile:
				"J": _rail(x, distance, center.y)
				"S": _beam(x, distance, center.y)
				"X": _cargo_barricade(x, distance, center.y)
				"L": _fallen_log(Vector3(x, center.y, -distance), owner_node)
				"D": _sandstone_block(x, distance, center.y)
				"V": _awning(x, distance, center.y)
				"o", "*", "B":
					var offset := FrontierCourse.pickup_offset(row, route)
					if _tour != null:
						offset = WorldTour.package_key(row, lane, route) - (row * 3 + lane)
					if tile == "B":
						_boost_strip(row, lane, owner_node, center, offset)
					else:
						_package(row, lane, tile, owner_node, center, offset)
		_frontier_strip(surface, lane, strip_start, end, route, stage)
	var track := MeshInstance3D.new()
	track.mesh = surface.commit()
	var key := Vector2i(color.to_rgba32(), int(route == FrontierCourse.Route.CANOPY))
	var material: ShaderMaterial = _forest_surfaces.get(key)
	if material == null:
		material = ShaderMaterial.new()
		material.shader = ForestPath
		material.set_shader_parameter("surface_color", color)
		material.set_shader_parameter("timber", route == FrontierCourse.Route.CANOPY)
		material.set_shader_parameter("detail_enabled", not _low_detail)
		_forest_surfaces[key] = material
	track.material_override = material
	owner_node.add_child(track)
	var marker := "canopy_mark" if route == FrontierCourse.Route.CANOPY else "river_mark"
	for distance in range(int(start + 4.0), int(end - 3.0), 8):
		var center := _section_center(distance, route, stage)
		for side in [-1.0, 1.0]:
			var x: float = center.x + side * 3.51
			_box("forest_post", Vector3(0.16, center.y + 2.7, 0.19), Vector3(x, center.y * 0.5 - 0.95, -float(distance)))
			_box(marker, Vector3(0.15, 0.15, 0.16), Vector3(x, center.y + 0.43, -float(distance)))

func _frontier_strip(surface: SurfaceTool, lane: int, start: float, end: float,
		route: FrontierCourse.Route, stage: int) -> void:
	# Subdivide the strip so the road follows the same curve as the courier.
	var steps := maxi(1, ceili((end - start) / 2.25))
	var x := Courses.lane_x(lane)
	for step in steps:
		var from := lerpf(start, end, float(step) / steps)
		var to := lerpf(start, end, float(step + 1) / steps)
		var first := _section_center(from, route, stage)
		var last := _section_center(to, route, stage)
		var a := Vector3(first.x + x - 1.16, first.y, -from)
		var b := Vector3(first.x + x + 1.16, first.y, -from)
		var c := Vector3(last.x + x - 1.16, last.y, -to)
		var d := Vector3(last.x + x + 1.16, last.y, -to)
		_strip_face(surface, a, c, b, d, Vector3.UP)
		var lower := Vector3.DOWN * 0.31
		if lane == 0:
			_strip_face(surface, a, a + lower, c, c + lower, Vector3.LEFT)
		elif lane == 2:
			_strip_face(surface, b, d, b + lower, d + lower, Vector3.RIGHT)

func _section_center(distance: float, route: FrontierCourse.Route, stage: int) -> Vector2:
	if stage >= 0:
		return WorldTour.trail_center(distance, stage, route)
	return FrontierCourse.center(distance, route)

func _strip_face(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
	for point in [a, b, c, c, b, d]:
		surface.set_normal(normal)
		surface.add_vertex(point)

func _fallen_log(at: Vector3, parent: Node3D) -> void:
	var trunk := CylinderMesh.new()
	trunk.height = 2.04
	trunk.top_radius = 0.29
	trunk.bottom_radius = 0.35
	trunk.radial_segments = 8
	trunk.rings = 0
	var timber := MeshInstance3D.new()
	timber.mesh = trunk
	timber.material_override = _materials["forest_post"]
	timber.position = at + Vector3.UP * 0.35
	timber.rotation.z = PI * 0.5
	parent.add_child(timber)
	_box("forest_leaf", Vector3(1.66, 0.10, 0.25), at + Vector3(0.08, 0.67, 0.02))
	for side in [-1.0, 1.0]:
		_box("forest_bark_end", Vector3(0.07, 0.27, 0.24), at + Vector3(side * 1.03, 0.35, 0.0))

func _frontier_sign(x: float, distance: float, value: String, ink: String, parent: Node3D = null) -> void:
	var z := -distance
	for side in [-1.0, 1.0]:
		_box("forest_post", Vector3(0.14, 3.55, 0.24), Vector3(x + side * 1.57, 1.77, z))
	_box("shadow", Vector3(3.53, 0.71, 0.25), Vector3(x, 3.59, z))
	_box(ink, Vector3(3.29, 0.06, 0.04), Vector3(x, 3.25, z + 0.14))
	var sign := Label3D.new()
	sign.text = value
	sign.position = Vector3(x, 3.59, z + 0.14)
	sign.font = GATE_SIGN_FONT
	sign.font_size = 62
	sign.pixel_size = 0.0063
	sign.modulate = _materials[ink].albedo_color
	sign.outline_size = 0
	(self if parent == null else parent).add_child(sign)

func _create_side_rail(finish: float) -> void:
	var center := -finish * 0.5
	_box("tower", Vector3(2.45, 0.35, finish + 20.0), Vector3(-6.05, -0.88, center))
	for x in [-6.75, -5.35]:
		_box("district_metal", Vector3(0.075, 0.085, finish + 20.0), Vector3(x, -0.65, center))
	for distance in range(-9, int(finish) + 10, 12):
		_box("tower", Vector3(0.8, 9.0, 0.8), Vector3(-6.05, -5.37, -distance))
		_box("rail_gold", Vector3(0.075, 0.14, 1.1), Vector3(-4.82, -0.85, -distance + 1.0))

func _finish_gate(finish: float, accent: String) -> void:
	for lane in 3:
		var x := Courses.lane_x(lane)
		for band in 4:
			_box(accent, Vector3(2.18, 0.04, 0.23),
				Vector3(x, 0.03, -finish + (band - 1.5) * 0.40))
	for x in [-3.66, 3.66]:
		_box("shadow", Vector3(0.28, 3.6, 0.39), Vector3(x, 1.7, -finish))
		_box(accent, Vector3(0.20, 3.1, 0.08), Vector3(x, 1.78, -finish + 0.22))
	_box("shadow", Vector3(7.55, 0.62, 0.5), Vector3(0.0, 3.5, -finish))
	_box(accent, Vector3(6.98, 0.12, 0.07), Vector3(0.0, 3.55, -finish + 0.27))

func _bank_gate(chunk: Node3D, distance: float, multiplier: int) -> void:
	_finish_gate(distance, "bank_gate")
	_box("shadow", Vector3(4.0, 0.68, 0.35), Vector3(0.0, 4.0, -distance))
	var sign := Label3D.new()
	sign.text = "BANK  ×%d" % multiplier
	sign.position = Vector3(0.0, 4.0, -distance + 0.19)
	sign.font = GATE_SIGN_FONT
	sign.font_size = 64
	sign.pixel_size = 0.010
	sign.modulate = Color("#ffe8ad")
	sign.outline_size = 0
	chunk.add_child(sign)

func _create_split_gates(finish: float) -> void:
	for index in Courses.SPLIT_COUNT:
		var z := -Courses.split_distance(finish, index)
		for x in [-3.73, 3.73]:
			_box("shadow", Vector3(0.18, 4.55, 0.35), Vector3(x, 2.15, z))
			_box("checkpoint", Vector3(0.067, 4.15, 0.04), Vector3(x, 2.20, z + 0.20))
		_box("shadow", Vector3(7.62, 0.40, 0.38), Vector3(0.0, 4.33, z))
		for x in [-2.43, 0.0, 2.43]:
			_box("checkpoint", Vector3(1.48, 0.12, 0.05), Vector3(x, 4.33, z + 0.215))

func _create_track(rows: Array, first_row: int, start: float, end: float, parent: Node3D) -> void:
	for lane in 3:
		var x := Courses.lane_x(lane)
		var strip_start := start
		for offset in rows.size():
			var row := first_row + offset
			var tile: String = rows[offset][lane]
			var distance := Courses.row_distance(row)
			if lane == 0 and rows[offset] == Courses.SWEEPER_ROW:
				_create_sweeper(row, parent)
			if Courses.is_gap(tile):
				_deck(x, strip_start, distance - Courses.GAP_HALF_LENGTH)
				strip_start = distance + Courses.GAP_HALF_LENGTH
				for edge in [-1.0, 1.0]:
					_box("peach", Vector3(1.98, 0.07, 0.18),
						Vector3(x, 0.015, -(distance + edge * (Courses.GAP_HALF_LENGTH + 0.09))))
			elif tile == "J":
				_rail(x, distance)
			elif tile == "S":
				_beam(x, distance)
			elif tile == "X":
				_cargo_barricade(x, distance)
			elif tile == "B":
				_boost_strip(row, lane, parent)
			if tile in ["o", "*", "H", "M", "E"]:
				_package(row, lane, tile, parent)
		_deck(x, strip_start, end)

func _create_supports(start: int, end: int) -> void:
	for distance in range(start, end, 23):
		_box("tower", Vector3(7.45, 13.0, 17.9), Vector3(0.0, -8.5, -distance))
		_box("edges", Vector3(7.65, 0.32, 18.2), Vector3(0.0, -2.0, -distance))
		for x in [-3.69, 3.69]:
			_box("facade", Vector3(0.14, 0.68, 16.5), Vector3(x, -0.83, -distance))
			_box("checkpoint", Vector3(0.09, 0.075, 7.4), Vector3(x, -0.39, -distance))

func _deck(x: float, start: float, end: float) -> void:
	var length := end - start
	var z := -(start + end) * 0.5
	_box("concrete", Vector3(2.32, 0.70, length), Vector3(x, -0.37, z))
	_box("deck", Vector3(2.16, 0.045, length), Vector3(x, -0.014, z))
	for side in [-1.0, 1.0]:
		_box("deck_seam", Vector3(0.094, 0.024, length), Vector3(x + side * 1.06, 0.018, z))
		_box("edges", Vector3(0.019, 0.025, length), Vector3(x + side * 1.01, 0.019, z))
	var stripe := ceilf((start + 1.1) / 3.8) * 3.8
	while stripe < end - 0.75:
		_box("paint", Vector3(0.25, 0.024, 0.28), Vector3(x, 0.025, -stripe))
		if posmod(roundi(stripe / 3.8), 3) == 0:
			_box("deck_seam", Vector3(1.94, 0.021, 0.036), Vector3(x, 0.017, -stripe))
		stripe += 3.8

func _rail(x: float, distance: float, base: float = 0.0) -> void:
	var z := -distance
	_box("shadow", Vector3(2.0, 0.61, 0.46), Vector3(x, base + 0.33, z))
	_box("peach", Vector3(2.07, 0.17, 0.53), Vector3(x, base + 0.65, z))
	for offset in [-0.66, 0.0, 0.66]:
		_box("peach", Vector3(0.21, 0.25, 0.04), Vector3(x + offset, base + 0.33, z + 0.24))

func _beam(x: float, distance: float, base: float = 0.0) -> void:
	var z := -distance
	for side in [-1.0, 1.0]:
		_box("shadow", Vector3(0.16, 1.85, 0.30), Vector3(x + side * 0.98, base + 0.93, z))
	_box("shadow", Vector3(2.09, 0.46, 0.48), Vector3(x, base + 1.42, z))
	_box("cyan", Vector3(1.94, 0.085, 0.06), Vector3(x, base + 1.48, z + 0.25))
	_box("cyan", Vector3(1.94, 0.085, 0.06), Vector3(x, base + 1.30, z + 0.25))

func _cargo_barricade(x: float, distance: float, base: float = 0.0) -> void:
	var z := -distance
	_box("shadow", Vector3(2.07, 1.00, 1.2), Vector3(x, base + 0.48, z))
	_box("crate", Vector3(1.98, 0.94, 1.13), Vector3(x, base + 1.43, z))
	_box("shadow", Vector3(1.70, 0.65, 0.07), Vector3(x, base + 1.43, z + 0.58))
	for shift in [-0.61, 0.0, 0.61]:
		_box("crate_stripe", Vector3(0.31, 0.34, 0.08), Vector3(x + shift, base + 1.42, z + 0.63))
	_box("crate_stripe", Vector3(1.75, 0.065, 0.08), Vector3(x, base + 0.36, z + 0.62))

func _create_sweeper(row: int, parent: Node3D) -> void:
	var gantry := Node3D.new()
	gantry.position.z = -Courses.row_distance(row)
	parent.add_child(gantry)
	for x in [-3.71, 3.71]:
		_part(gantry, "tower", Vector3(0.31, 4.37, 0.47), Vector3(x, 2.17, 0.0))
		_part(gantry, "sweeper_beacon", Vector3(0.13, 0.48, 0.07), Vector3(x, 3.65, 0.26))
	_part(gantry, "tower", Vector3(7.70, 0.27, 0.51), Vector3(0.0, 4.16, 0.0))
	for x in [-2.35, 0.0, 2.35]:
		_part(gantry, "sweeper_beacon", Vector3(0.62, 0.071, 0.066), Vector3(x, 4.16, 0.27))
	var cargo := Node3D.new()
	gantry.add_child(cargo)
	_part(cargo, "sweeper_case", Vector3(1.52, 2.41, 1.02), Vector3(0.0, 1.25, 0.0), 0.12)
	_part(cargo, "shadow", Vector3(1.13, 1.72, 0.083), Vector3(0.0, 1.25, 0.53), 0.064)
	for height in [0.65, 1.27, 1.90]:
		_part(cargo, "sweeper_beacon", Vector3(0.78, 0.106, 0.067), Vector3(0.0, height, 0.58), 0.024)
	_part(cargo, "tower", Vector3(0.18, 1.64, 0.19), Vector3(0.0, 3.24, 0.0))
	var lights: Array[MeshInstance3D] = []
	for lane in 3:
		var marker := _part(gantry, "sweeper_path", Vector3(1.34, 0.032, 0.38),
			Vector3(Courses.lane_x(lane), 0.04, 2.0), 0.025)
		lights.append(marker)
	_sweepers[row] = {"gantry": gantry, "cargo": cargo, "lights": lights}

func install_phase_gates() -> void:
	for tile in [PhaseRun.CYAN_TILE, PhaseRun.AMBER_TILE]:
		var color := PhaseRun.ink(tile)
		_material("phase_edge_" + tile, color, 0.70)
		_material("phase_panel_" + tile, color.darkened(0.69), 0.22)
	for row: int in PhaseRun.GATES:
		var gate := Node3D.new()
		gate.position.z = -Courses.row_distance(row)
		add_child(gate)
		var layout: String = PhaseRun.GATES[row]
		for lane in 3:
			var tile := layout[lane]
			if not PhaseRun.is_panel(tile):
				continue
			var portal := Node3D.new()
			portal.position.x = Courses.lane_x(lane)
			gate.add_child(portal)
			var edge := "phase_edge_" + tile
			for side in [-1.0, 1.0]:
				_part(portal, "shadow", Vector3(0.16, 3.2, 0.29), Vector3(side * 1.02, 1.60, 0.0))
				_part(portal, edge, Vector3(0.075, 2.65, 0.04), Vector3(side * 1.02, 1.53, 0.17))
			_part(portal, "shadow", Vector3(2.16, 0.51, 0.33), Vector3(0.0, 3.04, 0.0))
			_part(portal, edge, Vector3(1.74, 0.041, 0.19), Vector3(0.0, 0.026, 0.40))
			var barrier := Node3D.new()
			portal.add_child(barrier)
			_part(barrier, "phase_panel_" + tile, Vector3(1.89, 2.66, 0.095), Vector3(0.0, 1.36, 0.0))
			for height in [0.37, 0.88, 1.39, 1.90, 2.41]:
				_part(barrier, edge, Vector3(1.86, 0.055, 0.022), Vector3(0.0, height, 0.062))
			var sign := Label3D.new()
			sign.font = GATE_SIGN_FONT
			sign.font_size = 52
			sign.pixel_size = 0.0061
			sign.visibility_range_end = 55.0
			sign.position = Vector3(0.0, 3.03, 0.18)
			sign.outline_size = 0
			sign.modulate = PhaseRun.ink(tile)
			portal.add_child(sign)
			_phase_panels.append({"tile": tile, "barrier": barrier, "sign": sign})
	set_phase(PhaseRun.CYAN_TILE)

func set_phase(active: String) -> void:
	for panel in _phase_panels:
		var open := active == str(panel["tile"])
		panel["barrier"].visible = not open
		var name := PhaseRun.label(panel["tile"]).to_upper()
		panel["sign"].text = "%s %s" % [name, "OPEN" if open else "LOCKED"]

func _boost_strip(row: int, lane: int, parent: Node3D, center: Vector2 = Vector2.ZERO,
		id_offset: int = 0) -> void:
	var marker := Node3D.new()
	marker.position = Vector3(Courses.lane_x(lane) + center.x, center.y, -Courses.row_distance(row))
	parent.add_child(marker)
	_part(marker, "shadow", Vector3(1.90, 0.045, 2.06), Vector3(0.0, 0.06, 0.0))
	for z in [-0.59, 0.0, 0.59]:
		for side in [-1.0, 1.0]:
			var arrow := _part(marker, "boost", Vector3(0.66, 0.035, 0.12),
				Vector3(side * 0.23, 0.096, z + 0.15))
			arrow.rotation.y = -side * 0.60
	_packages[row * 3 + lane + id_offset] = marker

func _package(row: int, lane: int, tile: String, parent: Node3D, center: Vector2 = Vector2.ZERO,
		id_offset: int = 0) -> void:
	var id := row * 3 + lane + id_offset
	var marker := Node3D.new()
	var height := center.y + (1.55 if tile == "*" else 0.72)
	marker.position = Vector3(Courses.lane_x(lane) + center.x, height, -Courses.row_distance(row))
	parent.add_child(marker)
	if tile == "H":
		marker.set_meta("spark_color", Color("#d9aaff"))
		var shield := _part(marker, "shield", Vector3(0.63, 0.63, 0.23), Vector3.ZERO)
		shield.rotation.z = PI * 0.25
		_part(shield, "shadow", Vector3(0.34, 0.34, 0.05), Vector3(0.0, 0.0, 0.13))
		_part(shield, "shadow", Vector3(0.34, 0.34, 0.05), Vector3(0.0, 0.0, -0.13))
	elif tile == "M":
		marker.set_meta("spark_color", Color("#87fff0"))
		for side in [-1.0, 1.0]:
			_part(marker, "magnet", Vector3(0.15, 0.62, 0.22), Vector3(side * 0.28, 0.0, 0.0))
			_part(marker, "cream", Vector3(0.15, 0.13, 0.24), Vector3(side * 0.28, 0.26, 0.0))
		_part(marker, "magnet", Vector3(0.68, 0.19, 0.22), Vector3(0.0, -0.24, 0.0))
	elif tile == "E":
		marker.set_meta("spark_color", Color("#ffbc54"))
		_part(marker, "battery", Vector3(0.55, 0.67, 0.29), Vector3.ZERO, 0.045)
		_part(marker, "shadow", Vector3(0.38, 0.49, 0.30), Vector3.ZERO, 0.03)
		_part(marker, "battery", Vector3(0.24, 0.11, 0.21), Vector3(0.0, 0.38, 0.0), 0.02)
		for y in [-0.15, 0.0, 0.15]:
			_part(marker, "battery", Vector3(0.25, 0.075, 0.35), Vector3(0.0, y, 0.0), 0.016)
	else:
		var premium := tile == "*"
		var shell := _part(marker, "mint" if premium else "cream",
			Vector3(0.50, 0.37, 0.43), Vector3.ZERO, 0.076)
		marker.set_meta("spark_color", Color("#e3ff8e") if premium else Color("#ffe5a3"))
		shell.rotation.z = PI * 0.14
		_part(shell, "shadow", Vector3(0.13, 0.376, 0.437), Vector3.ZERO, 0.018)
		_part(shell, "boost" if premium else "peach", Vector3(0.082, 0.078, 0.026),
			Vector3(0.0, 0.03, 0.226), 0.012)
	_packages[id] = marker
	_package_slots[id] = height

func _create_city(seed_value: int, start: int, end: int, clearance: float = 0.0) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	for side in [-1.0, 1.0]:
		var walls := "left_city" if side < 0.0 else "right_city"
		for distance in range(start, end, 9):
			var width := random.randf_range(4.3, 8.9)
			var depth := random.randf_range(5.7, 8.0)
			var height := random.randf_range(8.0, 23.0)
			var edge := 12.7 if _district_level in [3, 6] and side < 0.0 else 9.0
			var x: float = side * random.randf_range(edge + clearance, 18.0 + clearance)
			var z := -float(distance)
			var top := -13.5 + height
			_box(walls, Vector3(width, height, depth), Vector3(x, top - height * 0.5, z))
			_box("tower", Vector3(width + 0.32, 0.28, depth + 0.30), Vector3(x, top, z))
			var setback := random.randf_range(0.45, 0.76)
			var crown := random.randf_range(0.75, 2.25)
			_box(walls, Vector3(width * setback, crown, depth * setback), Vector3(x, top + crown * 0.5, z))
			_box("facade", Vector3(width * setback + 0.16, 0.16, depth * setback + 0.16),
				Vector3(x, top + crown, z))
			var lit := "window" if random.randf() < 0.6 else "dusk_window"
			for floor_index in 5:
				var y := top - 0.93 - 1.19 * floor_index
				for column in [-1.0, 0.0, 1.0]:
					var glazing := lit if random.randf() < 0.72 else "unlit_window"
					_box(glazing, Vector3(width * 0.14, 0.38, 0.045),
						Vector3(x + column * width * 0.25, y, z + depth * 0.5 + 0.04))
					_box(glazing, Vector3(0.050, 0.38, depth * 0.14),
						Vector3(x - side * (width * 0.5 + 0.025), y, z + column * depth * 0.25))
				if floor_index % 2 == 0:
					_box("facade", Vector3(width + 0.032, 0.072, depth + 0.032), Vector3(x, y - 0.34, z))
			if random.randf() < 0.28:
				var sign_x: float = x - side * width * 0.5
				_box("tower", Vector3(0.13, 2.2, 0.63), Vector3(sign_x, top - 2.20, z + 0.7))
				for line in 4:
					_box("led_sign", Vector3(0.085, 0.075, 0.47),
						Vector3(sign_x - side * 0.085, top - 1.69 - line * 0.30, z + 0.70))
			_box("tower", Vector3(0.95, 0.50, 0.74), Vector3(x - side * width * 0.34, top + 0.31, z + 0.53))
			if random.randf() < 0.4:
				_box("tower", Vector3(0.12, 2.63, 0.12), Vector3(x, top + crown + 1.29, z))
				_box("led_sign", Vector3(0.19, 0.17, 0.19), Vector3(x, top + crown + 2.63, z))
		for distance in range(start - 3, end + 19, 15):
			var height := random.randf_range(13.0, 38.0)
			var x: float = side * random.randf_range(22.0, 42.0)
			_box("far_city", Vector3(10.0, height, 11.5), Vector3(x, height * 0.5 - 12.5, -float(distance)))


func _create_courier() -> Courier:
	var courier := Courier.new()
	add_child(courier)
	courier.build(_materials, _runner_id)
	return courier

func _part(parent: Node3D, id: String, size: Vector3, position_in_parent: Vector3,
		bevel: float = 0.0) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	if bevel > 0.0:
		part.mesh = Shapes.beveled_box(size, bevel)
	else:
		var cube := BoxMesh.new()
		cube.size = size
		part.mesh = cube
	part.material_override = _materials[id]
	part.position = position_in_parent
	parent.add_child(part)
	return part

func _box(id: String, size: Vector3, position_in_world: Vector3) -> void:
	if not _batches.has(id):
		_batches[id] = []
	_batches[id].append(Transform3D(Basis.from_scale(size), position_in_world))

func _draw_batches(parent: Node3D) -> void:
	for id in _batches:
		var batch: Array = _batches[id]
		var instanced := MultiMesh.new()
		instanced.transform_format = MultiMesh.TRANSFORM_3D
		var cube := BoxMesh.new()
		cube.size = Vector3.ONE
		instanced.mesh = cube
		instanced.instance_count = batch.size()
		for index in batch.size():
			instanced.set_instance_transform(index, batch[index])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = instanced
		instance.material_override = _materials[id]
		if id in SCENERY_BATCHES:
			instance.set_meta("scenery_detail", true)
			instance.visible = not _low_detail
		parent.add_child(instance)
	_batches.clear()
