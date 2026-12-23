extends SceneTree


func _initialize() -> void:
	call_deferred("_run_smoke_test")


func _run_smoke_test() -> void:
	var main_scene_path := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	if main_scene_path.is_empty():
		_fail("No main scene is configured in project.godot.")
		return

	# Imported resources only load after `make godot-import`; the project icon is one.
	var icon_path := str(ProjectSettings.get_setting("application/config/icon", ""))
	var icon: Texture2D = null
	if not icon_path.is_empty():
		icon = load(icon_path) as Texture2D
	if icon == null or icon.get_width() == 0:
		_fail("Could not load the imported project icon: " + icon_path)
		return

	var main_scene := load(main_scene_path) as PackedScene
	if main_scene == null:
		_fail("Could not load the configured main scene: " + main_scene_path)
		return

	var instance := main_scene.instantiate()
	root.add_child(instance)
	current_scene = instance
	await process_frame

	if not is_instance_valid(instance) or not instance.is_inside_tree() or not instance.is_node_ready():
		_fail("The configured main scene did not become ready in the scene tree.")
		return

	instance.queue_free()
	await process_frame
	print("RUNTIME_SMOKE_PASS: configured main scene loaded and became ready.")
	quit(0)


func _fail(message: String) -> void:
	push_error("RUNTIME_SMOKE_FAIL: " + message)
	quit(1)
