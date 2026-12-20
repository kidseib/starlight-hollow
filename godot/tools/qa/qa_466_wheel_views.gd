extends "res://tools/qa/qa_base.gd"

## Piece 466 evidence-only capture: the Falls counting wheel from the child's
## stand (third person and first person), fixed camera, plus the numbered stop
## states (neutral, one fitted, refused, two fitted, repaired) and the mill
## wheel from the landing path. Windowed D3D12 1280x720, HUD hidden, 12 warm
## frames per read. Not guarded and not in the suite.
##
## Run: powershell -File tools/qa/windows/qa.ps1 -Out build/qa/466-work/before \
##   -Scenario tools/qa/qa_466_wheel_views.gd

const STAND_OFFSET := 4.4
const AIM_HEIGHT := 1.15

var _island: Node3D
var _stand_at := Vector3.ZERO
var _aim_at_point := Vector3.ZERO


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	print("V466_ENV adapter=%s api=%s window=%s warm=12 renderer=%s import_dir=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")),
		str(DirAccess.dir_exists_absolute("res://.godot/imported"))])
	if not await _go("falls"):
		_check(false, "the capture travels to Tallybrook Falls")
		return
	await _seconds(1.4)
	_island = game.island
	var quest: IslandQuest = _island.quest
	if quest == null or quest.wheel == null:
		_check(false, "the Falls counting wheel exists")
		return
	var stand: Node3D = quest.target_node
	var landmark: Node3D = _island.landmark
	_stand_at = Vector3(stand.global_position.x, 0.0, stand.global_position.z + STAND_OFFSET)
	_stand_at.y = _island._ground_at(_stand_at.x, _stand_at.z) + 0.12
	_aim_at_point = Vector3(stand.global_position.x, stand.global_position.y + AIM_HEIGHT, stand.global_position.z)
	explorer.reduced_motion = false
	explorer.set_active(true)
	_wheel_nodes("neutral")

	await _shot("wheel-tp", true)
	await _shot("wheel-fp", false)

	quest._on_item_zapped("falls-paddle-one")
	quest._on_target_zapped()
	await _seconds(0.9)
	_wheel_nodes("fit1")
	await _shot("wheel-tp-fit1", true)
	await _shot("wheel-fp-fit1", false)

	# Wrong paddle (three while two is next): the refusal cue lasts 0.9 s in
	# play; the probe extends the jam to 4.0 s so the 0.5 s engine capture delay
	# lands inside the same refusal state (orange frame, cross, wobble).
	quest._on_item_zapped("falls-paddle-three")
	quest._on_target_zapped()
	quest.jam = 4.0
	print("V466_NOTE refused jam extended to 4.0 s for the two refusal stills (play value 0.9 s)")
	await _frames(2)
	await _shot("wheel-tp-refused", true)
	await _shot("wheel-fp-refused", false)
	quest.jam = 0.0
	quest.wheel.show_progress(quest.placed.size())
	await _seconds(0.4)

	quest._on_item_zapped("falls-paddle-two")
	quest._on_target_zapped()
	await _seconds(0.9)
	_wheel_nodes("fit2")
	await _shot("wheel-tp-fit2", true)

	quest._on_item_zapped("falls-paddle-three")
	quest._on_target_zapped()
	await _seconds(0.9)
	_wheel_nodes("complete")
	await _shot("wheel-tp-complete", true)
	await _shot("wheel-fp-complete", false)

	# The mill wheel from the landing path, the same stand as
	# qa_falls_wheel_capture.
	var mill := landmark.global_position + Vector3(0, 0, 7.9)
	var mill_at := Vector3(mill.x, _island._ground_at(mill.x, mill.z) + 0.08, mill.z)
	var mill_aim := landmark.global_position + Vector3(0, 2.15, 0)
	explorer.set_physics_process(false)
	explorer.global_position = mill_at
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer._apply_view()
	var last := Vector3(1e9, 1e9, 1e9)
	for settle in 900:
		_aim_at(mill_aim)
		explorer._update_chase_camera(1.0 / 60.0)
		var now: Vector3 = explorer.camera.global_position
		if now.distance_to(last) < 0.000001:
			break
		last = now
	await _frames(12)
	_aim_at(mill_aim)
	await _frames(12)
	await _capture("mill-tp")
	_print_read("mill-tp", true)
	explorer.set_physics_process(true)
	print("V466_DONE")
	_complete()


func _shot(tag: String, third_person: bool) -> void:
	explorer.velocity = Vector3.ZERO
	if third_person:
		explorer.set_physics_process(false)
		explorer.global_position = _stand_at
		explorer.third_person = true
		explorer._apply_view()
		explorer.camera.make_current()
		# Same fixed-delta chase settle as qa_454_views, so the before and
		# after reads share one camera to the micrometre.
		var last := Vector3(1e9, 1e9, 1e9)
		for settle in 900:
			_aim_at(_aim_at_point)
			explorer._update_chase_camera(1.0 / 60.0)
			var now: Vector3 = explorer.camera.global_position
			if now.distance_to(last) < 0.000001:
				break
			last = now
		await _frames(12)
		_aim_at(_aim_at_point)
		await _frames(12)
	else:
		# First person: let the explorer run a few physics frames so its own
		# camera takes the eye position and collision push, then freeze the
		# body at the same stand for both runs.
		explorer.set_physics_process(true)
		explorer.global_position = _stand_at
		explorer.third_person = false
		explorer._apply_view()
		explorer.camera.make_current()
		await _frames(8)
		explorer.velocity = Vector3.ZERO
		explorer.global_position = _stand_at
		explorer.set_physics_process(false)
		_aim_at(_aim_at_point)
		await _frames(12)
		_aim_at(_aim_at_point)
		await _frames(12)
	await _capture(tag)
	_print_read(tag, third_person)
	explorer.set_physics_process(true)


func _print_read(tag: String, third_person: bool) -> void:
	var cam: Camera3D = explorer.camera
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var objs := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	print("V466_STILL %s tp=%s stand=(%.2f,%.2f,%.2f) aim=(%.2f,%.2f,%.2f) cam=(%.4f,%.4f,%.4f) draws=%d prims=%d objects=%d" % [
		tag, str(third_person), _stand_at.x, _stand_at.y, _stand_at.z,
		_aim_at_point.x, _aim_at_point.y, _aim_at_point.z,
		cam.global_position.x, cam.global_position.y, cam.global_position.z, draws, prims, objs])


func _wheel_nodes(tag: String) -> void:
	var wheel := (game.island.quest as IslandQuest).wheel
	if wheel == null:
		return
	var meshes := 0
	var sprites := 0
	for node in wheel.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi != null and mi.mesh != null:
			meshes += 1
	for node in wheel.find_children("*", "Sprite3D", true, false):
		var sp := node as Sprite3D
		if sp != null and sp.texture != null:
			sprites += 1
	print("V466_WHEEL_RUNTIME %s meshes=%d sprites=%d" % [tag, meshes, sprites])
