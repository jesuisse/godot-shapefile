extends Resource

## Simplify polygon by reducing the number of points.
## epsilon gives the maximum perpendicular distance a point can have from the direct
## line between start and end in order to be kept. Higher values of epsilon lead to
## less points remaining. Start with values around 0.5 - 2 If you're unsure about the
## effect.
static func douglas_peucker(points: PackedVector2Array, epsilon: float) -> PackedVector2Array:
	if points.size() < 3:
		return points.duplicate()

	var start_point: Vector2 = points[0]
	var end_point: Vector2 = points[points.size() - 1]

	var max_dist := 0.0
	var index := 0

	for i in range(1, points.size() - 1):
		var dist := _perpendicular_distance(points[i], start_point, end_point)
		if dist > max_dist:
			max_dist = dist
			index = i

	if max_dist > epsilon:
		var left := douglas_peucker(points.slice(0, index + 1), epsilon)
		var right := douglas_peucker(points.slice(index, points.size()), epsilon)

		var result := PackedVector2Array()
		result.append_array(left.slice(0, left.size() - 1))
		result.append_array(right)
		return result
	else:
		return PackedVector2Array([start_point, end_point])

## Helper function for douglas_peucker
static func _perpendicular_distance(p: Vector2, start: Vector2, end: Vector2) -> float:
	var line := end - start
	var length_sq := line.length_squared()

	if length_sq == 0.0:
		return p.distance_to(start)

	var t := ((p - start).dot(line)) / length_sq
	t = clamp(t, 0.0, 1.0)

	var projection := start + line * t
	return p.distance_to(projection)


static func polygon_to_mesh_instance2d(points: PackedVector2Array) -> MeshInstance2D:
	# Triangulate polygon
	var indices := Geometry2D.triangulate_polygon(points)
	if indices.is_empty():
		push_error("Could not triangulate polygon")
		return null

	# Prepare ArrayMesh
	var mesh := ArrayMesh.new()

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_INDEX] = indices

	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	# Create MeshInstance2D
	var mi := MeshInstance2D.new()
	mi.mesh = mesh
	return mi

static func polyline_to_mesh_instance2d(points: PackedVector2Array, width: float) -> MeshInstance2D:
	if points.size() < 2:
		return null

	var half_w := width * 0.5
	var verts := PackedVector2Array()
	var indices := PackedInt32Array()

	var idx := 0

	for i in range(points.size() - 1):
		var p1 := points[i]
		var p2 := points[i + 1]

		var dir := (p2 - p1).normalized()
		var normal := Vector2(-dir.y, dir.x) * half_w

		# Vier Eckpunkte des extrudierten Segments
		var v1 := p1 + normal
		var v2 := p1 - normal
		var v3 := p2 + normal
		var v4 := p2 - normal

		verts.append_array([v1, v2, v3, v4])

		# Zwei Dreiecke
		indices.append_array([
			idx, idx + 1, idx + 2,
			idx + 2, idx + 1, idx + 3
		])

		idx += 4

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_INDEX] = indices

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var mi := MeshInstance2D.new()
	mi.mesh = mesh
	return mi
