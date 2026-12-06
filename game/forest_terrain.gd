extends Node3D

const FrontierCourse = preload("res://game/frontier_course.gd")

var _decor: MultiMeshInstance3D

func build(low_detail: bool, start: int = 103, end: int = 440, origin: float = 0.0) -> void:
	var ground_start := start - 10 if origin == 0.0 else start
	var ground_end := end + 13 if origin == 0.0 else end
	_box(Vector3(170.0, 0.7, ground_end - ground_start),
		Vector3(0.0, -2.7, -(ground_start + ground_end) * 0.5), Color("#354b32"))
	_river(maxi(start, int(origin) + 105), mini(end, int(origin) + 351), origin)
	var random := RandomNumberGenerator.new()
	random.seed = 17329 + int(origin)
	var trunks: Array[Transform3D] = []
	var leaves: Array[Transform3D] = []
	var shades: Array[Color] = []
	var rocks: Array[Transform3D] = []
	var rock_shades: Array[Color] = []
	for distance in range(start, end, 7):
		var local := distance - origin
		var left := FrontierCourse.center(local, FrontierCourse.Route.RIVERBANK).x
		var right := FrontierCourse.center(local, FrontierCourse.Route.CANOPY).x
		for spot in [left - 5.2, left - 16.3, right + 5.8, right + 13.9, right + 29.0]:
			var position_on_ground := Vector3(spot + random.randf_range(-0.45, 0.45), -2.34,
				-float(distance) + random.randf_range(-2.5, 2.5))
			_pine(position_on_ground, random, trunks, leaves, shades)
		if local >= 157 and local <= 268:
			_pine(Vector3(random.randf_range(-2.0, 2.0), -2.34, -float(distance)), random, trunks, leaves, shades)
		for side in [-1.0, 1.0]:
			var x: float = left - 4.9 if side < 0.0 else right + 4.6
			var size := random.randf_range(0.45, 1.30)
			rocks.append(_instance(Vector3(x, -2.04, -float(distance) + 2.1), Vector3(1.5, 0.61, 0.93) * size, random.randf() * TAU))
			rock_shades.append(Color("#80936e").lerp(Color("#4a5e52"), random.randf()))
	var trunk := CylinderMesh.new()
	trunk.radial_segments = 6
	trunk.rings = 0
	trunk.height = 1.0
	trunk.top_radius = 0.36
	trunk.bottom_radius = 0.50
	_batch(trunk, trunks, Color("#654638"))
	var crown := CylinderMesh.new()
	crown.radial_segments = 7
	crown.rings = 0
	crown.height = 1.0
	crown.top_radius = 0.12
	crown.bottom_radius = 1.0
	_batch(crown, leaves, Color.WHITE, shades)
	var rock := SphereMesh.new()
	rock.radial_segments = 6
	rock.rings = 3
	_decor = _batch(rock, rocks, Color.WHITE, rock_shades)
	_decor.set_meta("scenery_detail", true)
	set_low_detail(low_detail)

func set_low_detail(enabled: bool) -> void:
	_decor.visible = not enabled

func _pine(at: Vector3, random: RandomNumberGenerator, trunks: Array[Transform3D],
		leaves: Array[Transform3D], shades: Array[Color]) -> void:
	var height := random.randf_range(6.0, 12.8)
	var width := height * random.randf_range(0.18, 0.23)
	var turn := random.randf() * TAU
	var needle := Color("#173d31").lerp(Color("#507a48"), random.randf())
	trunks.append(_instance(at + Vector3.UP * height * 0.29, Vector3(0.60, height * 0.58, 0.60), turn))
	for tier in 3:
		var span := width * (1.0 - tier * 0.18)
		leaves.append(_instance(at + Vector3.UP * height * (0.53 + tier * 0.15),
			Vector3(span, height * 0.47, span), turn + tier * 0.31))
		shades.append(needle.lightened(tier * 0.09))

func _river(start: int, end: int, origin: float) -> void:
	var water := SurfaceTool.new()
	water.begin(Mesh.PRIMITIVE_TRIANGLES)
	var foam: Array[Transform3D] = []
	for distance in range(start, end, 4):
		var to := mini(distance + 4, end)
		var across := FrontierCourse.center(distance - origin, FrontierCourse.Route.RIVERBANK).x - 8.7
		var next := FrontierCourse.center(to - origin, FrontierCourse.Route.RIVERBANK).x - 8.7
		var a := Vector3(across - 3.6, -1.86, -float(distance))
		var b := Vector3(across + 3.6, -1.86, -float(distance))
		var c := Vector3(next - 3.6, -1.86, -float(to))
		var d := Vector3(next + 3.6, -1.86, -float(to))
		for point in [a, c, b, b, c, d]:
			water.set_normal(Vector3.UP)
			water.add_vertex(point)
		var drift := sin(distance * 2.77) * 2.5
		foam.append(_instance(Vector3(across + drift, -1.845, -float(distance) - 0.35),
			Vector3(0.42, 0.016, 1.18 + absf(drift) * 0.49), 0.06))
	var river := MeshInstance3D.new()
	river.mesh = water.commit()
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color("#26878d")
	surface.roughness = 0.32
	surface.cull_mode = BaseMaterial3D.CULL_DISABLED
	river.material_override = surface
	add_child(river)
	_batch(BoxMesh.new(), foam, Color("#8cd5c8"))

func _instance(at: Vector3, size: Vector3, turn: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, turn).scaled(size), at)

func _batch(mesh: Mesh, transforms: Array[Transform3D], tint: Color,
		colors: Array[Color] = []) -> MultiMeshInstance3D:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = not colors.is_empty()
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for index in transforms.size():
		batch.set_instance_transform(index, transforms[index])
		if batch.use_colors:
			batch.set_instance_color(index, colors[index])
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.vertex_color_use_as_albedo = batch.use_colors
	var art := MultiMeshInstance3D.new()
	art.multimesh = batch
	art.material_override = material
	art.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(art)
	return art

func _box(size: Vector3, at: Vector3, tint: Color) -> void:
	var shape := BoxMesh.new()
	shape.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.material_override = material
	part.position = at
	add_child(part)
