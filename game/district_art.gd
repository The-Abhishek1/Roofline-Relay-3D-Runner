extends Node3D

const Shapes = preload("res://game/mesh_shapes.gd")

var _materials: Dictionary
var _train: Node3D
var _train_length := 0.0
var _turbines: Array[Node3D] = []
var _rain: MultiMeshInstance3D
var _drop_offsets := PackedVector3Array()
var _sway := Basis(Vector3.FORWARD, -0.22)
var _low_detail := false

func build(level: int, length: float, materials: Dictionary, low_detail: bool) -> void:
	_materials = materials
	match level:
		1: _build_wind_towers()
		3: _build_train(length)
		4:
			_build_wind_towers()
			_build_rain()
		5: _build_aerial_beacons()
	set_low_detail(low_detail)
	animate(0.0, 0.0)

func set_low_detail(enabled: bool) -> void:
	_low_detail = enabled
	if is_instance_valid(_rain):
		_rain.visible = not enabled

func animate(time: float, distance: float) -> void:
	if is_instance_valid(_train):
		_train.position.z = -fposmod(34.0 + time * 19.0, _train_length + 55.0)
	for index in _turbines.size():
		_turbines[index].rotation.z = index * 0.72 + time * (1.17 + index * 0.18)
	if is_instance_valid(_rain) and not _low_detail:
		_rain.position.z = -distance
		for index in _drop_offsets.size():
			var offset := _drop_offsets[index]
			var phase := fposmod(offset.y + time * (1.39 + (index % 7) * 0.087), 1.0)
			var origin := Vector3(offset.x + phase * 1.42, lerpf(8.3, -0.6, phase), offset.z)
			_rain.multimesh.set_instance_transform(index, Transform3D(_sway, origin))

func _build_train(length: float) -> void:
	_train_length = length
	_train = Node3D.new()
	_train.position = Vector3(-6.05, -0.70, 0.0)
	add_child(_train)
	for car in 3:
		var z := car * 5.0
		_piece(_train, "train_body", Vector3(1.78, 1.63, 4.68), Vector3(0.0, 0.92, z), 0.20)
		_piece(_train, "rail_gold", Vector3(1.82, 0.20, 4.48), Vector3(0.0, 0.49, z), 0.058)
		_piece(_train, "undersuit", Vector3(1.76, 0.49, 4.41), Vector3(0.0, 1.17, z), 0.12)
		for window in [-1.37, 0.0, 1.37]:
			_piece(_train, "district_lamp", Vector3(0.037, 0.30, 0.89),
				Vector3(0.894, 1.18, z + window), 0.012)
		_piece(_train, "rail_gold", Vector3(0.86, 0.23, 0.025), Vector3(0.0, 0.81, z + 2.345), 0.017)

func _build_wind_towers() -> void:
	var locations := [Vector3(-12.0, 3.0, -26.0), Vector3(14.0, 4.2, -48.0),
		Vector3(-16.0, 4.4, -102.0), Vector3(11.8, 3.0, -150.0)]
	for at in locations:
		_piece(self, "district_metal", Vector3(0.40, 9.40, 0.42), at + Vector3(0.0, 4.70, 0.0), 0.095)
		var rotor := Node3D.new()
		rotor.position = at + Vector3(0.0, 9.4, 0.38)
		add_child(rotor)
		_turbines.append(rotor)
		_piece(rotor, "district_lamp", Vector3(0.54, 0.54, 0.30), Vector3.ZERO, 0.16)
		for index in 3:
			var angle := index * TAU / 3.0
			var blade := _piece(rotor, "district_metal", Vector3(0.27, 3.40, 0.13),
				Vector3(-sin(angle), cos(angle), 0.015) * 1.95, 0.065)
			blade.rotation.z = angle + 0.12

func _build_aerial_beacons() -> void:
	for index in 3:
		var x := -10.8 if index % 2 == 0 else 11.1
		var height := 12.0 + index * 2.0
		var z := -31.0 - index * 57.0
		_piece(self, "district_metal", Vector3(2.4, height, 2.27), Vector3(x, height * 0.46, z), 0.31)
		_piece(self, "district_lamp", Vector3(0.16, height - 2.0, 0.12),
			Vector3(x, height * 0.47, z + 1.15), 0.03)
		for tier in 3:
			var y := height * 0.79 + tier * 0.67
			_piece(self, "district_lamp", Vector3(2.67 - tier * 0.28, 0.17, 2.35 - tier * 0.26),
				Vector3(x, y, z), 0.055)

func _build_rain() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.62, 0.84, 0.93, 0.39)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var drop := BoxMesh.new()
	drop.size = Vector3(0.013, 0.23, 0.013)
	var stream := MultiMesh.new()
	stream.transform_format = MultiMesh.TRANSFORM_3D
	stream.mesh = drop
	stream.instance_count = 88
	stream.custom_aabb = AABB(Vector3(-10, -2, -24), Vector3(20, 12, 26))
	var random := RandomNumberGenerator.new()
	random.seed = 39148
	for index in stream.instance_count:
		_drop_offsets.append(Vector3(random.randf_range(-7.7, 6.1), random.randf(), random.randf_range(-23, 1)))
	_rain = MultiMeshInstance3D.new()
	_rain.multimesh = stream
	_rain.material_override = material
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_rain)

func _piece(parent: Node3D, material: String, size: Vector3, at: Vector3, bevel: float) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = Shapes.beveled_box(size, bevel)
	mesh.material_override = _materials[material]
	mesh.position = at
	parent.add_child(mesh)
	return mesh
