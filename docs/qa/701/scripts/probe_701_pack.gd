extends "res://tools/qa/qa_base.gd"

## Piece 701 build proof FROM INSIDE THE EXPORTED PACK (engine --main-pack on the
## exported StarlightHollow.exe, mode=main-pack): version string, Grove stand ring
## geometry, moved Grove frame tree instance + collider, and the build stills
## (hold chase lit, fresh-arrival facing, 21.8 m path eye; noon and night).
## Env: STARLIGHT_QA_701_STILLS = stills folder. Prints lines tagged PACK701.

const HOURS := ["green-noon", "night"]
const ELBOW := Vector3(18.0, 0.0, 12.0)
const TREE_NODE := "ScatterTrees_CommonTree_1"
const TREE_IDX := 7
const TREE_NEW := Vector2(10.355, 27.257)
const TREE_OLD := Vector2(8.80, 26.00)

var stand = null
var stills_dir := ""
var arrival_pos := Vector3.ZERO
var arrival_yaw := 0.0
var arrival_pitch := 0.0
var fresh_cam := Vector3.ZERO


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_701_STILLS")
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("PACK701 pack project_binary=%s project_godot=%s template=%s version_setting=%s engine=%s" % [
		str(FileAccess.file_exists("res://project.binary")), str(FileAccess.file_exists("res://project.godot")),
		str(OS.has_feature("template")), vs, str(Engine.get_version_info().get("string", "?"))])
	_check(packed, "Probe runs from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.123", "Pack project version string is godot-alpha.11.123 (%s)" % vs)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game._load_island("grove")
	await _wait_island("grove")
	_force_play()
	game.hud.visible = false
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	if stand == null:
		_check(false, "Grove roll stand present in the pack")
		_complete()
		return
	_stand_facts()
	_tree_facts()
	# Fresh arrival pose and camera (no _place / teleport).
	for i in 34:
		await physics_frame
	arrival_pos = explorer.global_position
	arrival_yaw = explorer.rotation.y
	arrival_pitch = explorer.look_pitch
	fresh_cam = explorer.camera.global_position
	var vps: Vector2 = root.get_visible_rect().size
	print("PACK701 window image=%dx%d visible_rect=%.0fx%.0f display=%s child=(%.3f,%.3f,%.3f) yaw=%.4f pitch=%.4f cam=(%.3f,%.3f,%.3f) third_person=%s" % [
		root.get_texture().get_width(), root.get_texture().get_height(), vps.x, vps.y,
		DisplayServer.get_name(), arrival_pos.x, arrival_pos.y, arrival_pos.z, arrival_yaw, arrival_pitch,
		fresh_cam.x, fresh_cam.y, fresh_cam.z, str(explorer.third_person)])
	# --- unlit views: arrival facing (noon = the fresh camera itself) and 21.8 m path eye.
	for hour in HOURS:
		await _hour(hour)
		await _arrival_shot(hour, "unlit", hour == "green-noon")
		await _path_eye_shot(hour, "unlit")
	# --- real W push from 2.5 m behind the ball seats the stone and lights the ring.
	game.island.hour.apply_hour("green-noon", false)
	await _seconds(0.3)
	var start: Vector3 = stand.ball_pos() - stand.dir * 2.5
	await _place(start.x, start.z, atan2(-stand.dir.x, -stand.dir.z))
	await _seconds(0.3)
	var t0 := Time.get_ticks_msec()
	_key(KEY_W, true)
	while not bool(stand.lit) and Time.get_ticks_msec() - t0 < 12000:
		await physics_frame
	_key(KEY_W, false)
	var lit_ms := Time.get_ticks_msec() - t0
	await _seconds(0.6)
	_check(bool(stand.lit) and bool(stand.homed), "Real W push seats the stone in the pack and lights the ring (%d ms)" % lit_ms)
	print("PACK701 push lit_ms=%d s=%.3f homed=%s lit=%s ring_scale=%.3f emission=%s energy=%.2f" % [
		lit_ms, float(stand.s), str(stand.homed), str(stand.lit), float(stand.ring_mesh.scale.x),
		str(stand.gold_mat.emission_enabled), float(stand.gold_mat.emission_energy_multiplier)])
	# --- lit views: arrival facing, 21.8 m path eye, hold chase, noon and night.
	for hour in HOURS:
		await _hour(hour)
		await _arrival_shot(hour, "lit", false)
		await _path_eye_shot(hour, "lit")
		await _hold_chase_shot(hour)
	_complete()


func _short(hour: String) -> String:
	return "noon" if hour == "green-noon" else hour


func _stand_facts() -> void:
	var tm: TorusMesh = stand.ring_mesh.mesh as TorusMesh
	var rc: Vector3 = stand.ring_at
	print("PACK701 stand site ring_at=(%.3f,%.4f,%.3f) constants RING_R=%.2f RING_TUBE=%.2f RING_Y=%.2f HOLD_EXTRA=%.2f torus inner=%.3f outer=%.3f rings=%d segments=%d mesh_pos=%s mesh_world=(%.3f,%.4f,%.3f) faces=%d" % [
		rc.x, rc.y, rc.z, float(stand.RING_R), float(stand.RING_TUBE), float(stand.RING_Y), float(stand.HOLD_EXTRA),
		float(tm.inner_radius), float(tm.outer_radius), tm.rings, tm.ring_segments, str(stand.ring_mesh.position),
		stand.ring_mesh.global_position.x, stand.ring_mesh.global_position.y, stand.ring_mesh.global_position.z,
		tm.get_faces().size() / 3])
	_check(absf(float(stand.RING_R) - 0.92) < 0.0001 and absf(float(stand.RING_TUBE) - 0.28) < 0.0001 and absf(float(stand.RING_Y) - 1.74) < 0.0001,
		"Pack stand constants RING_R %.2f / RING_TUBE %.2f / RING_Y %.2f" % [float(stand.RING_R), float(stand.RING_TUBE), float(stand.RING_Y)])
	_check(absf(float(tm.inner_radius) - 0.64) < 0.0001 and absf(float(tm.outer_radius) - 0.92) < 0.0001,
		"Pack torus inner %.3f / outer %.3f" % [float(tm.inner_radius), float(tm.outer_radius)])
	_check(absf(float(stand.ring_mesh.position.y) - 1.74) < 0.0001 and tm.get_faces().size() / 3 == 384,
		"Pack ring mesh sits at local y %.2f with %d faces" % [float(stand.ring_mesh.position.y), tm.get_faces().size() / 3])


func _tree_facts() -> void:
	var node := game.island.find_child(TREE_NODE, true, false) as MultiMeshInstance3D
	_check(node != null, "Grove tree node %s present in the pack" % TREE_NODE)
	if node == null or node.multimesh == null:
		return
	var raw: Transform3D = node.multimesh.get_instance_transform(TREE_IDX)
	var itr: Transform3D = node.global_transform * raw
	var o: Vector3 = itr.origin
	var sc: Vector3 = itr.basis.get_scale()
	var node_sc: Vector3 = node.global_transform.basis.get_scale()
	print("PACK701 tree node=%s instances=%d idx=%d raw_origin=(%.3f,%.4f,%.3f) world_origin=(%.3f,%.4f,%.3f) world_scale=%.3f node_scale=%.3f expected=(%.3f,%.3f)" % [
		node.name, node.multimesh.instance_count, TREE_IDX, raw.origin.x, raw.origin.y, raw.origin.z,
		o.x, o.y, o.z, sc.y, node_sc.y, TREE_NEW.x, TREE_NEW.y])
	if DisplayServer.get_name() == "headless" and raw == Transform3D.IDENTITY:
		# A headless run does not fill the MultiMesh instance buffers; the render
		# instance is checked by the windowed run on the same pack, the trunk
		# collider (a StaticBody3D) is checked here in both modes.
		print("PACK701 tree headless multimesh instance buffer empty (raw identity); render transform checked in the windowed run")
	else:
		_check(Vector2(o.x, o.z).distance_to(TREE_NEW) < 0.01 and absf(sc.y - 155.0) < 0.01,
			"Pack moved Grove tree idx %d at (%.3f, %.3f), world instance scale %.1f (node scale %.3f)" % [TREE_IDX, o.x, o.z, sc.y, node_sc.y])
	var near_new := 0
	var near_old := 0
	for n in game.island.find_children("*", "StaticBody3D", true, false):
		var sb := n as StaticBody3D
		if sb.global_position.distance_to(Vector3(TREE_NEW.x, sb.global_position.y, TREE_NEW.y)) < 0.3:
			near_new += 1
		if sb.global_position.distance_to(Vector3(TREE_OLD.x, sb.global_position.y, TREE_OLD.y)) < 0.3:
			near_old += 1
	print("PACK701 tree colliders new_origin=%d old_origin=%d" % [near_new, near_old])
	_check(near_new == 1 and near_old == 0, "Pack tree collider moved with the tree (new %d, old %d)" % [near_new, near_old])


func _hour(hour: String) -> void:
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.6)


func _place(x: float, z: float, yaw: float, pitch: float = -0.10) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.06, z)
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._chase_started = false
	await _frames(14)


func _arrival_shot(hour: String, state: String, fresh: bool) -> void:
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	if not fresh:
		await _place(arrival_pos.x, arrival_pos.z, arrival_yaw, arrival_pitch)
		for i in 34:
			await physics_frame
	game.hud.visible = false
	var cam: Camera3D = explorer.camera
	print("PACK701 view arrival state=%s hour=%s fresh=%s child=(%.2f,%.2f,%.2f) yaw=%.3f pitch=%.3f cam=(%.3f,%.3f,%.3f) cam_dist_ring=%.1f third_person=%s" % [
		state, hour, str(fresh), explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
		explorer.rotation.y, explorer.look_pitch, cam.global_position.x, cam.global_position.y, cam.global_position.z,
		cam.global_position.distance_to(stand.ring_mesh.global_position), str(explorer.third_person)])
	await _still("701-build-arrival-%s-%s.png" % [state, _short(hour)])


func _path_eye_shot(hour: String, state: String) -> void:
	if explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var to_elbow := Vector2(ELBOW.x - stand.ring_at.x, ELBOW.z - stand.ring_at.z).normalized()
	var px := float(stand.ring_at.x) + to_elbow.x * 21.8
	var pz := float(stand.ring_at.z) + to_elbow.y * 21.8
	await _place(px, pz, atan2(-(stand.ring_at.x - px), -(stand.ring_at.z - pz)), -0.10)
	_aim_at(stand.ring_mesh.global_position)
	for i in 34:
		await physics_frame
	_aim_at(stand.ring_mesh.global_position)
	await _frames(6)
	game.hud.visible = false
	var cam: Camera3D = explorer.camera
	print("PACK701 view path21_8_eye state=%s hour=%s child=(%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_dist_ring=%.2f fov=%.1f" % [
		state, hour, explorer.global_position.x, explorer.global_position.z,
		cam.global_position.x, cam.global_position.y, cam.global_position.z,
		cam.global_position.distance_to(stand.ring_mesh.global_position), cam.fov])
	await _still("701-build-path21_8-%s-%s.png" % [state, _short(hour)])


func _hold_chase_shot(hour: String) -> void:
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var back: Vector3 = stand.ring_at - stand.dir * 1.2
	await _place(back.x, back.z, atan2(-stand.dir.x, -stand.dir.z), -0.12)
	_aim_shot_at(stand.ring_mesh.global_position)
	await _seconds(0.5)
	game.hud.visible = false
	var p: Vector3 = explorer.global_position
	var cam: Camera3D = explorer.camera
	print("PACK701 view hold_chase state=lit hour=%s child=(%.2f,%.2f,%.2f) flat=%.3f cam=(%.2f,%.2f,%.2f) cam_dist_ring=%.2f ring_scale=%.2f" % [
		hour, p.x, p.y, p.z, Vector2(p.x - stand.ring_at.x, p.z - stand.ring_at.z).length(),
		cam.global_position.x, cam.global_position.y, cam.global_position.z,
		cam.global_position.distance_to(stand.ring_mesh.global_position), float(stand.ring_mesh.scale.x)])
	await _still("701-build-hold-chase-lit-%s.png" % _short(hour))


func _still(name_text: String) -> void:
	if stills_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var code := img.save_png(stills_dir.path_join(name_text))
	_check(code == OK, "Still saved %s (%dx%d)" % [name_text, img.get_width(), img.get_height()])


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_force_play()
	game.hud.visible = false


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)
