extends RefCounted


## A tapered tube along `points`; `reference` must never run along the tube. UV.x runs 0 to 1 along it.
static func tapered_tube(mesh: ArrayMesh, points: PackedVector3Array, radii: PackedFloat32Array, ring_segments: int,
		reference: Vector3) -> void:
	var ring_size := ring_segments + 1
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	vertices.resize(points.size() * ring_size)
	normals.resize(vertices.size())
	uvs.resize(vertices.size())
	var last := points.size() - 1
	for i in points.size():
		var tangent := (points[mini(i + 1, last)] - points[maxi(i - 1, 0)]).normalized()
		var side := tangent.cross(reference).normalized()
		var lift := tangent.cross(side).normalized()
		var along := float(i) / maxi(last, 1)
		for s in ring_size:
			var angle := TAU * s / ring_segments
			var outward := side * cos(angle) + lift * sin(angle)
			var k := i * ring_size + s
			vertices[k] = points[i] + outward * radii[i]
			normals[k] = outward
			uvs[k] = Vector2(along, 0.0)
	indices.resize(last * ring_segments * 6)
	var n := 0
	for i in last:
		for s in ring_segments:
			var a := i * ring_size + s
			var c := a + ring_size
			for corner in [a, a + 1, c, a + 1, c + 1, c]:
				indices[n] = corner
				n += 1
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
