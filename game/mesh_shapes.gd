extends RefCounted

static var _beveled_boxes: Dictionary = {}

static func beveled_box(size: Vector3, bevel: float) -> ArrayMesh:
	var key := Vector4(size.x, size.y, size.z, bevel)
	if _beveled_boxes.has(key):
		return _beveled_boxes[key]
	var outer := size * 0.5
	var inner := outer - Vector3.ONE * minf(bevel, minf(outer.x, minf(outer.y, outer.z)) * 0.8)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for direction in [-1.0, 1.0]:
			var normal := Vector3.ZERO
			normal[axis] = direction
			var face: Array[Vector3] = []
			for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var point := Vector3.ZERO
				point[axis] = direction * outer[axis]
				point[u] = corner.x * inner[u]
				point[v] = corner.y * inner[v]
				face.append(point)
			_face(surface, face, normal)
		for a in [-1.0, 1.0]:
			for b in [-1.0, 1.0]:
				var edge: Array[Vector3] = []
				for corner in [Vector2(-1, 0), Vector2(-1, 1), Vector2(1, 1), Vector2(1, 0)]:
					var point := Vector3.ZERO
					point[axis] = corner.x * inner[axis]
					point[u] = a * lerpf(outer[u], inner[u], corner.y)
					point[v] = b * lerpf(inner[v], outer[v], corner.y)
					edge.append(point)
				var normal := Vector3.ZERO
				normal[u] = a
				normal[v] = b
				_face(surface, edge, normal.normalized())
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				var signs := Vector3(x, y, z)
				var corner: Array[Vector3] = [
					signs * Vector3(outer.x, inner.y, inner.z),
					signs * Vector3(inner.x, outer.y, inner.z),
					signs * Vector3(inner.x, inner.y, outer.z),
				]
				_face(surface, corner, signs.normalized())
	var mesh := surface.commit()
	_beveled_boxes[key] = mesh
	return mesh

static func _face(surface: SurfaceTool, points: Array[Vector3], normal: Vector3) -> void:
	for index in range(1, points.size() - 1):
		var a := points[0]
		var b := points[index]
		var c := points[index + 1]
		if (b - a).cross(c - a).dot(normal) > 0.0:
			var swap := b
			b = c
			c = swap
		for point in [a, b, c]:
			surface.set_normal(normal)
			surface.add_vertex(point)
