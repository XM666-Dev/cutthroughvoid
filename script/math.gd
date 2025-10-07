static var polygon := [
	Vector2(100, 100),
	Vector2(200, 100),
	Vector2(200, 200),
	Vector2(100, 200)
]

static var cut_line_start := Vector2(150, 50)
static var cut_line_end := Vector2(150, 250)

static func cut_polygon(polygon: PackedVector2Array, line_start: Vector2, line_end: Vector2) -> Array[PackedVector2Array]:
	var new_polygons: Array[PackedVector2Array]
	var intersect_points: PackedVector2Array
	var left_polygon: PackedVector2Array
	var right_polygon: PackedVector2Array

	for i in polygon.size():
		var current_point := polygon[i]
		var next_point := polygon[(i + 1) % polygon.size()]

		# 将当前点添加到左多边形或右多边形
		if is_left_of_line(current_point, line_start, line_end):
			left_polygon.append(current_point)
		else:
			right_polygon.append(current_point)

		# 检查当前边是否与切割线相交
		var intersect_point: Variant = Geometry2D.segment_intersects_segment(current_point, next_point, line_start, line_end)
		if intersect_point != null:
			intersect_points.append(intersect_point)
			left_polygon.append(intersect_point)
			right_polygon.append(intersect_point)

	new_polygons.append(left_polygon)
	new_polygons.append(right_polygon)

	return new_polygons

static func is_left_of_line(point: Vector2, line_start: Vector2, line_end: Vector2) -> bool:
	return (line_end.x - line_start.x) * (point.y - line_start.y) - (line_end.y - line_start.y) * (point.x - line_start.x) > 0

static func get_intersection(p1: Vector2, p2: Vector2, p3: Vector2, p4: Vector2) -> Variant:
	var denom := (p4.y - p3.y) * (p2.x - p1.x) - (p4.x - p3.x) * (p2.y - p1.y)
	if abs(denom) < 0.00001:
		return null

	var ua := ((p4.x - p3.x) * (p1.y - p3.y) - (p4.y - p3.y) * (p1.x - p3.x)) / denom
	var ub := ((p2.x - p1.x) * (p1.y - p3.y) - (p2.y - p1.y) * (p1.x - p3.x)) / denom

	if ua >= 0 and ua <= 1 and ub >= 0 and ub <= 1:
		return Vector2(p1.x + ua * (p2.x - p1.x), p1.y + ua * (p2.y - p1.y))
	return null
