# Branch-only staging probe for iteration 149: places the new player body at the
# Meadow spawn and shoots it from the third-person camera (4 m behind, 1.8 m up)
# that the next turn will use. It is evidence for the model, not game code.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --audio-driver Dummy --script res://tools/qa/qa_player_body_still.gd -- <out-dir>
extends "res://tools/qa/qa_base.gd"

const MODEL := "res://assets/models/player.glb"


func _scenario() -> void:
	await _press_play()
	await _frames(20)
	await _skip_cinematic()
	# The first-view warmup owns the viewport camera for a few seconds after the
	# cold open. Capturing before it lets go photographs the explorer's camera.
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _frames(6)
	# The authored look has sun shadows; Low is the handheld default and turns
	# them off. Use Medium so the body is grounded on the path.
	game.hud.set_quality("medium")
	# Medium also resizes the window; shoot at the game's default 1280x720.
	root.size = Vector2i(1280, 720)

	var packed := load(MODEL) as PackedScene
	_check(packed != null, "the player glb loads")
	if packed == null:
		return
	var body := packed.instantiate()
	root.add_child(body)
	_check(body is Node3D, "the glb instantiates as a node")

	var mesh: MeshInstance3D = null
	var skeleton: Skeleton3D = null
	for child: Node in body.find_children("*", "MeshInstance3D", true, false):
		mesh = child as MeshInstance3D
		break
	for child: Node in body.find_children("*", "Skeleton3D", true, false):
		skeleton = child as Skeleton3D
		break
	_check(mesh != null and mesh.mesh.get_surface_count() == 1, "the body is one mesh with one surface")
	_check(skeleton != null and skeleton.get_bone_count() == 20, "the body carries the 20-bone rig")
	if mesh != null:
		var arrays := mesh.mesh.surface_get_arrays(0)
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var high := 0.0
		for point in positions:
			high = maxf(high, point.y)
		_check(high > 1.55 and high < 1.72, "the body stands about 1.65 m tall (%.2f m)" % high)
		_check(indices.size() / 3 < 6000, "the body stays under 6k triangles (%d)" % (indices.size() / 3))
		print("MESH positions=%d indices=%d" % [positions.size(), indices.size()])
		var bounds: AABB = mesh.mesh.get_aabb()
		_check(absf(bounds.position.y) < 0.005, "the soles sit on the origin (%.3f m)" % bounds.position.y)

	# Stand at the spawn's route start and face the arch, so the camera sits in
	# open meadow. Behind the spawn's own rotation is inside the arch/hillside.
	var ground: float = game.island._ground_at(0.0, 28.0)
	var at := Vector3(0.0, ground + 0.02, 28.0)
	body.global_position = at
	body.rotation.y = PI
	var camera := Camera3D.new()
	camera.fov = 70.0
	camera.far = 310.0
	root.add_child(camera)
	camera.global_position = Vector3(0.0, ground + 1.8, 24.0)
	camera.look_at(at + Vector3(0, 1.05, 0))
	camera.make_current()
	print("STAGE ground=%.2f body=%s camera=%s" % [ground, str(at), str(camera.global_position)])

	# The world is the evidence, not the HUD or the first-person blaster.
	if is_instance_valid(game.hud):
		game.hud.hide()
	if is_instance_valid(explorer.blaster):
		explorer.blaster.hide()
	await _frames(16)
	var live: Camera3D = root.get_camera_3d()
	print("STAGE live_camera=%s mine=%s" % [str(live.global_position) if live else "none", str(camera.global_position)])
	_check(live == camera, "the third-person camera owns the viewport")
	await _capture("engine-back")
	_check(FileAccess.file_exists(out_dir.path_join("engine-back.png")) and root.size == Vector2i(1280, 720), "engine-back is written at 1280x720")
