extends SceneTree
## Renders the splash screen and the icon from the game itself: the boar and
## the sow on the trail, with the game's name. Needs a renderer (not
## --headless): godot --path . --fixed-fps 60 --resolution 1280x720 --script res://tools/make_splash.gd


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(1)
	var world: Node3D = load("res://scenes/main.tscn").instantiate()
	root.add_child(world)
	await _frames(5)
	var boar: Node3D = world.get_node("Boar")
	var sow: Node3D = world.get_node("Sow")
	boar.set_physics_process(false)
	sow.set_physics_process(false)
	# Both face the camera, a little turned towards each other, she behind.
	boar.global_position = Vector3(-0.7, 0.03, 2.0)
	boar.rotation.y = deg_to_rad(155.0)
	sow.global_position = Vector3(1.3, 0.03, 0.6)
	sow.rotation.y = deg_to_rad(205.0)
	world.get_node("Interface").visible = false
	var camera := Camera3D.new()
	camera.fov = 40.0
	root.add_child(camera)
	camera.global_position = Vector3(0.1, 1.25, 6.4)
	camera.look_at(Vector3(0.2, 0.95, 1.5))
	camera.make_current()

	var layer := CanvasLayer.new()
	root.add_child(layer)
	var title := _label("Boar Life", 118, Color(1.0, 0.86, 0.45), 26.0)
	var subtitle := _label("a wild boar's wood", 34, Color(0.95, 0.93, 0.85), 168.0)
	layer.add_child(title)
	layer.add_child(subtitle)
	await _frames(30)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://assets/splash/splash.png")

	# The icon: the boar's head, no text.
	layer.visible = false
	sow.visible = false
	camera.fov = 28.0
	camera.global_position = Vector3(-0.1, 1.1, 5.0)
	camera.look_at(Vector3(-0.55, 0.72, 2.3))
	await _frames(5)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var side := image.get_height()
	var icon := image.get_region(Rect2i((image.get_width() - side) / 2, 0, side, side))
	icon.resize(256, 256, Image.INTERPOLATE_LANCZOS)
	icon.save_png("res://assets/splash/icon.png")
	quit()


func _label(text: String, size: int, color: Color, top: float) -> Label:
	var label := Label.new()
	var settings := LabelSettings.new()
	settings.font_size = size
	settings.font_color = color
	settings.outline_size = maxi(size / 8, 6)
	settings.outline_color = Color(0.08, 0.05, 0.03, 0.95)
	label.label_settings = settings
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(0.0, top)
	label.size = Vector2(1280.0, size * 1.4)
	return label


func _frames(count: int) -> void:
	for frame in range(count):
		await process_frame
