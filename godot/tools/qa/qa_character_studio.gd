# Studio portraits of the creature sculpts: neutral backdrop, three-quarter key
# light, fixed framing. The in-game captures show lighting and UI; this shows
# whether the silhouette and face actually hold up.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 900x900 \
#     --script res://tools/qa/qa_character_studio.gd -- build/qa/characters
extends SceneTree

const KINDS := ["mossy", "guardian", "letterling"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out_dir := "res://build/qa/characters"
	if OS.get_cmdline_user_args().size() > 0:
		out_dir = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out_dir)

	var stage := Node3D.new()
	root.add_child(stage)

	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#cfd8dc")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#f2f4f7")
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	stage.add_child(environment)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38, 34, 0)
	key.light_energy = 1.5
	key.light_color = Color("#fff3dd")
	stage.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, -122, 0)
	fill.light_energy = 0.45
	fill.light_color = Color("#dce8ff")
	stage.add_child(fill)

	var camera := Camera3D.new()
	camera.fov = 32.0
	camera.position = Vector3(1.05, 1.02, 2.35)
	stage.add_child(camera)
	camera.look_at(Vector3(0, 0.62, 0))
	camera.current = true
	# Framing is set per creature below.

	# A soft ground disc so the feet have contact instead of floating.
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 2.6
	floor_mesh.bottom_radius = 2.6
	floor_mesh.height = 0.04
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.position = Vector3(0, -0.02, 0)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("#b9c6bd")
	floor_material.roughness = 0.95
	floor_node.material_override = floor_material
	stage.add_child(floor_node)

	for kind in KINDS:
		var creature := StorybookCreature.new()
		stage.add_child(creature)
		creature.setup(kind)
		creature.place(Vector3(0, 0.0, 0))
		creature.set_mood(StorybookCreature.Mood.HAPPY)
		# The rig applies scale_factor itself; scaling again here would frame the
		# creature at twice its size and put the camera inside the guardian.
		var height := creature.scale_factor * 1.06
		camera.position = Vector3(0.95 * height, 0.58 * height + 0.30, 2.15 * height)
		camera.look_at(Vector3(0, 0.55 * height, 0))
		for frame in 12:
			await process_frame
		var bounds := AABB()
		if creature.body:
			bounds = creature.body.global_transform * creature.body.get_aabb()
		print("STUDIO %s height=%.2f scale=%.2f body=%s faces=%d bounds=%.2f x %.2f x %.2f at y=%.2f" % [
			kind, height, creature.scale.x, str(creature.body.name) if creature.body else "none",
			creature.eyes.size(), bounds.size.x, bounds.size.y, bounds.size.z, bounds.position.y,
		])
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := "%s/studio-%s.png" % [out_dir, kind]
		image.save_png(path)
		print("STUDIO %s -> %s" % [kind, path])
		creature.queue_free()
		await process_frame
	quit(0)
