# Studio sheet of Honey's faces. The in-game camera is five metres away, so the
# question this answers is "does the expression read at that distance", not "is
# the mesh clean". Each face is held for half a second so the blend settles.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 640x640 \
#     --audio-driver Dummy --script res://tools/qa/qa_honey_faces.gd -- <outdir>
extends SceneTree

const FACES := ["casual", "cool", "smug", "mischief", "suspicious", "spooked", "deadpan", "curious"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out_dir := "res://build/qa/honey"
	if OS.get_cmdline_user_args().size() > 0:
		out_dir = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out_dir)

	var stage := Node3D.new()
	root.add_child(stage)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#cfd8dc")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#f4f1ea")
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	stage.add_child(world_env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-30, 26, 0)
	key.light_energy = 1.35
	key.light_color = Color("#fff3dd")
	stage.add_child(key)

	var honey := Honey.new()
	stage.add_child(honey)
	honey.scale = Vector3(1.0, 1.0, 1.0)
	honey.position = Vector3(0, 0, 0)
	honey.set_process(false)

	var camera := Camera3D.new()
	camera.fov = 30.0
	camera.position = Vector3(0.30, 0.40, 1.55)
	stage.add_child(camera)
	camera.look_at(Vector3(0, 0.26, 0))
	camera.current = true
	for frame in 6:
		await process_frame

	for face in FACES:
		honey.face_name = face
		honey.face_time = 99.0
		honey.emote = ""
		for frame in 14:
			honey._pose_face()
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := out_dir.path_join("honey-%s.png" % face)
		image.save_png(path)
		print("HONEY face=%s file=%s size=%d" % [face, path, image.get_width()])
	quit(0)
