extends Node3D

const Shapes = preload("res://game/mesh_shapes.gd")
const Records = preload("res://game/records.gd")
const Runners = preload("res://game/runner_profiles.gd")
const Season = preload("res://game/season.gd")

var body := Node3D.new()
var torso := Node3D.new()
var head: MeshInstance3D
var arms: Array[Node3D] = []
var elbows: Array[Node3D] = []
var legs: Array[Node3D] = []
var knees: Array[Node3D] = []
var _materials: Dictionary
var _lean := 0.0
var _accessories: Node3D
var _runner_id := Runners.COURIER
var _scarf: MeshInstance3D

func build(materials: Dictionary, runner_id: String = Runners.COURIER) -> void:
	_materials = materials
	_runner_id = runner_id
	add_child(body)
	body.add_child(torso)
	torso.position.y = 0.78
	match _runner_id:
		Runners.KITE: _build_kite()
		Runners.FORGE: _build_forge()
		_: _build_courier()
	for side in [-1.0, 1.0]:
		_build_arm(side)
		_build_leg(side)

func _build_courier() -> void:
	_piece(body, "pants", Vector3(0.53, 0.24, 0.34), Vector3(0.0, 0.82, 0.0), 0.060)
	_piece(torso, "jacket", Vector3(0.59, 0.58, 0.39), Vector3(0.0, 0.28, 0.0), 0.115)
	_piece(torso, "jacket_trim", Vector3(0.51, 0.19, 0.30), Vector3(0.0, 0.04, 0.0), 0.050)
	_piece(torso, "undersuit", Vector3(0.27, 0.115, 0.30), Vector3(0.0, 0.58, 0.0), 0.035)
	_piece(torso, "jacket_trim", Vector3(0.037, 0.31, 0.024), Vector3(0.0, 0.27, -0.201), 0.006)
	_piece(torso, "harness", Vector3(0.46, 0.48, 0.22), Vector3(0.0, 0.28, 0.235), 0.055)
	_piece(torso, "backpack", Vector3(0.47, 0.46, 0.16), Vector3(0.0, 0.29, 0.346), 0.071)
	_piece(torso, "harness", Vector3(0.31, 0.19, 0.030), Vector3(0.0, 0.30, 0.425), 0.023)
	for stripe in [-1.0, 0.0, 1.0]:
		var panel := _piece(torso, "helmet", Vector3(0.042, 0.102, 0.019),
			Vector3(stripe * 0.079, 0.30, 0.444), 0.008)
		panel.rotation.z = -0.31
	_piece(torso, "harness", Vector3(0.21, 0.052, 0.080), Vector3(0.0, 0.55, 0.283), 0.013)
	head = _piece(torso, "helmet", Vector3(0.52, 0.43, 0.47), Vector3(0.0, 0.80, -0.015), 0.105)
	_piece(head, "harness", Vector3(0.47, 0.155, 0.47), Vector3(0.0, -0.102, -0.016), 0.043)
	_piece(head, "visor", Vector3(0.49, 0.165, 0.17), Vector3(0.0, 0.005, -0.172), 0.065)
	_piece(head, "visor_glint", Vector3(0.28, 0.025, 0.012), Vector3(0.0, 0.055, -0.260), 0.007)
	_piece(head, "helmet", Vector3(0.41, 0.052, 0.036), Vector3(0.0, 0.001, 0.235), 0.015)
	for side in [-1.0, 1.0]:
		_piece(head, "harness", Vector3(0.068, 0.153, 0.170), Vector3(side * 0.245, -0.015, 0.055), 0.025)
		_piece(head, "visor_glint", Vector3(0.022, 0.046, 0.078), Vector3(side * 0.283, -0.014, 0.057), 0.012)

func _build_kite() -> void:
	_piece(body, "pants", Vector3(0.46, 0.23, 0.32), Vector3(0.0, 0.82, 0.0), 0.055)
	_piece(torso, "jacket", Vector3(0.50, 0.56, 0.34), Vector3(0.0, 0.27, 0.0), 0.082)
	_piece(torso, "jacket_trim", Vector3(0.43, 0.22, 0.31), Vector3(0.0, 0.06, 0.015), 0.061)
	_piece(torso, "backpack", Vector3(0.34, 0.124, 0.35), Vector3(0.0, 0.557, 0.0), 0.041)
	var strap := _piece(torso, "harness", Vector3(0.064, 0.50, 0.055), Vector3(0.01, 0.29, -0.166), 0.018)
	strap.rotation.z = -0.48
	var satchel := _piece(torso, "harness", Vector3(0.38, 0.31, 0.19), Vector3(0.079, 0.17, 0.223), 0.054)
	satchel.rotation.z = -0.14
	_piece(satchel, "backpack", Vector3(0.31, 0.19, 0.064), Vector3(0.0, 0.048, 0.098), 0.035)
	_piece(satchel, "helmet", Vector3(0.118, 0.050, 0.025), Vector3(0.0, -0.012, 0.136), 0.013)
	_scarf = _piece(torso, "backpack", Vector3(0.13, 0.037, 0.53), Vector3(-0.105, 0.53, 0.365), 0.012)
	head = _piece(torso, "face", Vector3(0.406, 0.365, 0.36), Vector3(0.0, 0.763, -0.005), 0.079)
	_piece(head, "helmet", Vector3(0.47, 0.21, 0.425), Vector3(0.0, 0.110, 0.020), 0.067)
	_piece(head, "helmet", Vector3(0.435, 0.061, 0.27), Vector3(0.0, 0.054, -0.154), 0.023)
	_piece(head, "undersuit", Vector3(0.32, 0.12, 0.054), Vector3(0.0, -0.017, -0.178), 0.026)
	for side in [-1.0, 1.0]:
		_piece(head, "visor_glint", Vector3(0.098, 0.075, 0.014),
			Vector3(side * 0.084, -0.011, -0.211), 0.011)

func _build_forge() -> void:
	_piece(body, "undersuit", Vector3(0.50, 0.22, 0.38), Vector3(0.0, 0.82, 0.0), 0.045)
	_piece(torso, "jacket_trim", Vector3(0.67, 0.48, 0.48), Vector3(0.0, 0.25, 0.0), 0.102)
	_piece(torso, "jacket", Vector3(0.65, 0.36, 0.40), Vector3(0.0, 0.31, -0.088), 0.068)
	_piece(torso, "harness", Vector3(0.28, 0.196, 0.073), Vector3(0.0, 0.30, -0.30), 0.036)
	_piece(torso, "helmet", Vector3(0.092, 0.103, 0.025), Vector3(0.0, 0.30, -0.342), 0.018)
	_piece(torso, "harness", Vector3(0.46, 0.43, 0.19), Vector3(0.0, 0.28, 0.30), 0.048)
	for side in [-1.0, 1.0]:
		_piece(torso, "backpack", Vector3(0.16, 0.40, 0.22), Vector3(side * 0.111, 0.30, 0.410), 0.051)
		_piece(torso, "helmet", Vector3(0.071, 0.24, 0.035), Vector3(side * 0.111, 0.30, 0.53), 0.015)
	head = _piece(torso, "jacket", Vector3(0.50, 0.32, 0.39), Vector3(0.0, 0.687, -0.009), 0.064)
	_piece(head, "undersuit", Vector3(0.424, 0.207, 0.069), Vector3(0.0, 0.006, -0.184), 0.045)
	for side in [-1.0, 1.0]:
		_piece(head, "helmet", Vector3(0.094, 0.053, 0.022),
			Vector3(side * 0.109, 0.032, -0.221), 0.014)
		_piece(head, "backpack", Vector3(0.071, 0.17, 0.17),
			Vector3(side * 0.242, -0.01, 0.034), 0.026)
	_piece(head, "harness", Vector3(0.050, 0.17, 0.055), Vector3(0.164, 0.19, 0.079), 0.014)
	_piece(head, "helmet", Vector3(0.056, 0.063, 0.060), Vector3(0.164, 0.279, 0.079), 0.019)

func set_outfit(id: String) -> void:
	if is_instance_valid(_accessories):
		torso.remove_child(_accessories)
		_accessories.queue_free()
	_accessories = Node3D.new()
	torso.add_child(_accessories)
	match id:
		Records.NIGHT_SHIFT:
			_piece(_accessories, "harness", Vector3(0.075, 0.41, 0.08), Vector3(0.193, 0.62, 0.39), 0.020)
			_piece(_accessories, "visor_glint", Vector3(0.053, 0.079, 0.057),
				Vector3(0.193, 0.829, 0.39), 0.015)
			_piece(_accessories, "visor_glint", Vector3(0.17, 0.051, 0.032),
				Vector3(0.0, 0.47, -0.202), 0.012)
		Records.SIGNAL_FLARE:
			_piece(_accessories, "backpack", Vector3(0.146, 0.40, 0.143),
				Vector3(0.277, 0.31, 0.34), 0.050)
			_piece(_accessories, "harness", Vector3(0.15, 0.076, 0.146),
				Vector3(0.277, 0.36, 0.34), 0.016)
			var strap := _piece(_accessories, "backpack", Vector3(0.068, 0.42, 0.028),
				Vector3(-0.013, 0.27, -0.209), 0.011)
			strap.rotation.z = -0.62
		Records.GLACIER:
			for side in [-1.0, 1.0]:
				_piece(_accessories, "visor_glint", Vector3(0.094, 0.35, 0.157),
					Vector3(side * 0.211, 0.28, 0.403), 0.034)
				_piece(_accessories, "backpack", Vector3(0.15, 0.105, 0.19),
					Vector3(side * 0.285, 0.515, -0.02), 0.036)
		Season.SKYLINE:
			for side in [-1.0, 1.0]:
				var fin := _piece(_accessories, "backpack", Vector3(0.11, 0.49, 0.16),
					Vector3(side * 0.28, 0.46, 0.39), 0.035)
				fin.rotation.z = -side * 0.36
				_piece(fin, "helmet", Vector3(0.058, 0.38, 0.032), Vector3(0.0, 0.025, 0.088), 0.012)
		Season.SCOUT:
			var roll := _piece(_accessories, "backpack", Vector3(0.51, 0.17, 0.21), Vector3(0.0, 0.58, 0.39), 0.052)
			for side in [-1.0, 1.0]:
				_piece(roll, "harness", Vector3(0.065, 0.18, 0.22), Vector3(side * 0.16, 0.0, 0.0), 0.023)
				_piece(_accessories, "helmet", Vector3(0.16, 0.14, 0.26), Vector3(side * 0.31, 0.48, 0.03), 0.035)
		Season.LANTERN:
			_piece(_accessories, "harness", Vector3(0.33, 0.40, 0.12), Vector3(0.0, 0.30, 0.48), 0.038)
			_piece(_accessories, "helmet", Vector3(0.27, 0.27, 0.12), Vector3(0.0, 0.30, 0.53), 0.040)
			for y in [0.21, 0.39]:
				_piece(_accessories, "backpack", Vector3(0.34, 0.044, 0.15), Vector3(0.0, y, 0.55), 0.012)

func _build_arm(side: float) -> void:
	var arm := Node3D.new()
	var elbow := Node3D.new()
	arm.position = Vector3(side * 0.335, 0.47, 0.0)
	torso.add_child(arm)
	elbow.position = Vector3(0.0, -0.254, 0.0)
	arm.add_child(elbow)
	if _runner_id == Runners.FORGE:
		arm.position.x = side * 0.40
		_piece(arm, "jacket", Vector3(0.305, 0.275, 0.320), Vector3(0.0, -0.055, 0.0), 0.054)
		_piece(elbow, "harness", Vector3(0.23, 0.24, 0.23), Vector3(0.0, -0.1, 0.0), 0.048)
	else:
		var width := 0.193 if _runner_id == Runners.KITE else 0.24
		_piece(arm, "jacket", Vector3(width, 0.30, 0.26), Vector3(0.0, -0.086, 0.0), 0.067)
	_piece(arm, "jacket_trim", Vector3(0.060, 0.15, 0.18),
		Vector3(side * 0.104, -0.049, 0.013), 0.020)
	_piece(elbow, "jacket", Vector3(0.173, 0.245, 0.18), Vector3(0.0, -0.087, 0.0), 0.047)
	_piece(elbow, "undersuit", Vector3(0.15, 0.14, 0.16), Vector3(0.0, -0.235, 0.005), 0.039)
	arms.append(arm)
	elbows.append(elbow)

func _build_leg(side: float) -> void:
	var leg := Node3D.new()
	var knee := Node3D.new()
	leg.position = Vector3(side * 0.146, 0.782, 0.0)
	body.add_child(leg)
	knee.position.y = -0.382
	leg.add_child(knee)
	_piece(leg, "pants", Vector3(0.257, 0.406, 0.270), Vector3(0.0, -0.162, 0.0), 0.052)
	_piece(knee, "pants", Vector3(0.20, 0.316, 0.223), Vector3(0.0, -0.127, 0.01), 0.052)
	_piece(knee, "harness", Vector3(0.177, 0.145, 0.080), Vector3(0.0, -0.031, -0.105), 0.025)
	_piece(knee, "undersuit", Vector3(0.236, 0.139, 0.350), Vector3(0.0, -0.317, -0.075), 0.045)
	_piece(knee, "helmet", Vector3(0.234, 0.054, 0.356), Vector3(0.0, -0.376, -0.077), 0.018)
	if _runner_id == Runners.FORGE:
		_piece(knee, "jacket", Vector3(0.245, 0.235, 0.116), Vector3(0.0, -0.16, -0.118), 0.030)
	legs.append(leg)
	knees.append(knee)

func pose(at: Vector3, sliding: bool, stride: float, height: float = -1.0) -> void:
	_lean = lerpf(_lean, clampf((at.x - position.x) * 1.80, -0.38, 0.38), 0.34)
	position = at
	rotation.y = -_lean * 0.48
	var running := absf(stride) > 0.01
	var air := (height if height >= 0.0 else at.y) > 0.075
	if _runner_id == Runners.KITE:
		stride *= 1.09
	elif _runner_id == Runners.FORGE:
		stride *= 0.88
	var gait := sin(stride) if running and not air and not sliding else 0.0
	body.position.y = -0.40 if sliding else absf(gait) * 0.052
	body.scale.y = 0.88 if sliding else 1.0
	body.rotation.z = _lean
	torso.rotation = Vector3(0.57 if sliding else (-0.22 if air else (-0.11 if running else 0.0)),
		gait * 0.11, gait * 0.039)
	head.rotation.x = -torso.rotation.x * 0.5
	if is_instance_valid(_scarf):
		_scarf.rotation.x = 0.28 + sin(stride * 1.9) * 0.13 if running else 0.80
		_scarf.rotation.y = _lean * 0.68 + gait * 0.12
	for index in legs.size():
		var opposite := 1.0 if index == 0 else -1.0
		var swing := gait * opposite
		legs[index].rotation.x = 0.96 if sliding else (0.60 * opposite if air else swing * 0.73)
		knees[index].rotation.x = -0.65 if sliding else (-0.88 if air else -0.08 - maxf(-swing, 0.0) * 0.89)
		arms[index].rotation.x = 0.46 if sliding else (-0.51 * opposite if air else -swing * 0.67)
		elbows[index].rotation.x = 0.62 if running else 0.28

func preview(angle: float, time: float) -> void:
	pose(Vector3.ZERO, false, 0.0)
	rotation.y = angle
	body.position.y = sin(time * 2.1) * 0.017
	head.rotation.y = sin(time * 1.35) * 0.09

func _piece(parent: Node3D, material: String, size: Vector3, at: Vector3, bevel: float) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = Shapes.beveled_box(size, bevel)
	piece.material_override = _materials[material]
	piece.position = at
	parent.add_child(piece)
	return piece
