extends Node3D

var line_length := 20
var score: int

func _ready() -> void:
	text_score()
	AudioServer.playback_speed_scale = 1.5

func text_score():
	$CanvasLayer/Label.text = "Score: %s" % score

func _process(delta: float) -> void:
	if Input.is_key_pressed(KEY_A):
		$Camera3D.position.x -= 0.01
	if Input.is_key_pressed(KEY_D):
		$Camera3D.position.x += 0.01
	if Input.is_key_pressed(KEY_S):
		$Camera3D.position.y -= 0.01
	if Input.is_key_pressed(KEY_W):
		$Camera3D.position.y += 0.01

	var viewport := get_viewport()
	var mouse_position := viewport.get_mouse_position()
	var proportion := Vector2.ONE * 0.5 - mouse_position / Vector2(viewport.size)
	$Camera3D.rotation.x = lerpf($Camera3D.rotation.x, proportion.y, 0.1)
	$Camera3D.rotation.y = lerpf($Camera3D.rotation.y, proportion.x, 0.1)

	var mouse_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var point_count: int = $CanvasLayer/Line2D.get_point_count()
	if point_count >= line_length or point_count > 0 and not mouse_pressed:
		$CanvasLayer/Line2D.remove_point(0)
	if mouse_pressed:
		$CanvasLayer/Line2D.add_point(mouse_position)

func _physics_process(delta: float) -> void:
	for mouse_position in $CanvasLayer/Line2D.points:
		var normal: Vector3 = $Camera3D.project_local_ray_normal(mouse_position) * 2
		$Camera3D/RayCast3D.target_position = normal
		$Camera3D/RayCast3D.force_raycast_update()

		var collider: Object = $Camera3D/RayCast3D.get_collider()
		if collider != null and collider.fragment_level == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var angle := randf_range(0, TAU)
			var point: Vector2 = collider.get_texture().get_size() * 0.5
			var offset := Vector2.from_angle(angle) * 1000
			collider.clip(point - offset, point + offset)
			#collider.clip(Vector2(50, 0), Vector2(50, 200))
			#collider.clip(Vector2(-10, 50), Vector2(150, 50))
			score += 1
			text_score()

func _on_timer_timeout() -> void:
	for i in randi_range(1, 3):
		var fruit := preload("res://scene/fruit/rigid_body_3d.tscn").instantiate()
		fruit.set_texture(preload("res://resource/fruit/apple.png"))
		var x := randf_range(-1, 1)
		fruit.position = Vector3(x, -1, 0)
		var force_x := signf(x) * randf_range(0, -100)
		fruit.apply_force(Vector3(force_x, randf_range(200, 250), randf_range(0, 25)))
		fruit.apply_torque(Vector3(randf_range(-100, 100), randf_range(-100, 100), randf_range(-100, 100)))
		fruit.add_to_group("fruit")
		add_child(fruit)
