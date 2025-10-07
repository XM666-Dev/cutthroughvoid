extends RigidBody3D

const Math := preload("res://script/math.gd")

var fragment_level: int

func get_texture() -> Texture2D:
	return $Sprite3D/SubViewport/Polygon2D.texture

func set_texture(texture: Texture2D) -> void:
	$Sprite3D/SubViewport/Polygon2D.texture = texture

func clip(from: Vector2, to: Vector2) -> void:
	var fruits: Array[Node]
	var polygon_2d: PackedVector2Array = $Sprite3D/SubViewport/Polygon2D.polygon
	var polygons := Math.cut_polygon(polygon_2d, from, to)
	for polygon in polygons:
		var fruit := preload("res://scene/fruit/rigid_body_3d.tscn").instantiate()
		fruit.fragment_level = fragment_level + 1
		var texture := get_texture()
		fruit.set_texture(texture)
		var origin := Vector2(INF, INF)
		var end := Vector2(-INF, -INF)
		polygon = Geometry2D.convex_hull(polygon)
		for point in polygon:
			origin = origin.min(point)
			end = end.max(point)
		var size := end - origin
		fruit.get_node("Sprite3D/SubViewport").size = size
		fruit.get_node("Sprite3D/SubViewport/Polygon2D").polygon = polygon * Transform2D(0, origin)
		fruit.get_node("Sprite3D/SubViewport/Polygon2D").uv = polygon
		fruit.transform = transform
		#.translated_local(Vector3(offset.x, offset.y, 0) * $Sprite3D.pixel_size)
		#var offset := origin.lerp(end, 0.5)
		#fruit.position += quaternion * (Vector3(offset.x, offset.y, 0) * $Sprite3D.pixel_size)
		#fruit.freeze = true
		fruit.apply_force(Vector3(randf_range(-100, 100), randf_range(-100, 100), randf_range(-100, 100)))
		fruit.apply_torque(Vector3(randf_range(-100, 100), randf_range(-100, 100), randf_range(-100, 100)))
		fruits.push_back(fruit)
		$"..".add_child(fruit)
	for fruit in fruits:
		for other_fruit in fruits:
			fruit.add_collision_exception_with(other_fruit)
	$"..".remove_child(self)

func _ready() -> void:
	if fragment_level > 0: return
	var texture := get_texture()
	var size := texture.get_size()
	var bit_map := BitMap.new()
	bit_map.create_from_image_alpha(texture.get_image())
	var polygons := bit_map.opaque_to_polygons(Rect2i(Vector2i(), size))
	var polygon_2d: PackedVector2Array
	var polygons_2d: Array[PackedInt32Array]
	for polygon in polygons:
		var count := polygon_2d.size()
		polygons_2d.push_back(PackedInt32Array(range(count, count + polygon.size())))
		polygon_2d.append_array(polygon)
	var polygon_3d := Transform2D(0, Vector2.ONE * $Sprite3D.pixel_size, 0, size * -0.5 * $Sprite3D.pixel_size) * Geometry2D.convex_hull(polygon_2d)
	$CollisionPolygon3D.polygon = polygon_3d
	$Sprite3D/SubViewport.size = size
	$Sprite3D/SubViewport/Polygon2D.polygon = polygon_2d
	$Sprite3D/SubViewport/Polygon2D.polygons = polygons_2d
	$Sprite3D/SubViewport/Polygon2D.uv = polygon_2d
	rotate(Vector3.UP, deg_to_rad(randf_range(-30, 30)))
	rotate(Vector3.LEFT, deg_to_rad(randf_range(-30, 30)))

func _physics_process(delta: float) -> void:
	if position.y < -1:
		var tween := create_tween()
		tween.tween_property($Sprite3D, "modulate", Color(0, 0, 0, 0), 1)
		tween.tween_callback(free)
