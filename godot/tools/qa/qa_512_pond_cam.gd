# Piece 512: the pond south-rim chase camera (511 D3). Stands the child at the
# spots where the 511 walk stopped at the rim, faces the pond or the bridge,
# prints the camera boom state, what stopped the cast, and saves a frame so the
# leaves in front of the lens can be seen.
#   qa.ps1 -Out build/qa/512-pondcam -Scenario tools/qa/qa_512_pond_cam.gd
extends "res://tools/qa/qa_base.gd"

const SPOTS := [
	["south_face_north", -13.0, 12.5, 0.0, -0.10],
	["south_face_ne", -13.6, 13.3, -0.75, -0.10],
	["south_face_nw", -12.4, 12.0, 0.55, -0.08],
	["bridge_foot", -10.4, 11.6, -0.75, -0.10],
	["approach_se_a", -11.4, 13.4, -0.32, -0.12],
	["approach_se_b", -12.0, 12.6, -0.70, -0.12],
	["approach_se_c", -10.8, 13.6, -0.25, -0.10],
	["approach_se_d", -12.6, 13.8, -0.50, -0.12],
]


func _line_hit(from: Vector3, to: Vector3) -> String:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | 128, [explorer.get_rid()])
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return "-"
	var col = hit.get("collider")
	var label: String = str(col.name) if col is Node else "?"
	if col is Node and (col as Node).get_parent() != null:
		label += "/" + str((col as Node).get_parent().name)
	return "%s@%.2f" % [label, from.distance_to(hit.get("position", to))]


func _near_guard(cam: Vector3) -> Array:
	var names: Array = []
	for body_name in ["ReedCameraOccluder", "PondBridgeCameraOccluder"]:
		var body: Node = game.island.find_child(body_name, true, false) as Node
		if body == null:
			continue
		for shape in body.find_children("*", "CollisionShape3D", true, false):
			var s3 := shape as CollisionShape3D
			var at: Vector3 = s3.global_position
			if at.distance_to(cam) < 6.0:
				var shape_res := s3.shape
				if shape_res is CylinderShape3D:
					names.append("%s(%.1f,%.1f,%.1f r=%.2f h=%.2f)" % [body_name, at.x, at.y, at.z, (shape_res as CylinderShape3D).radius, (shape_res as CylinderShape3D).height])
				elif shape_res is BoxShape3D:
					names.append("%s(%.1f,%.1f,%.1f %s)" % [body_name, at.x, at.y, at.z, str((shape_res as BoxShape3D).size.snapped(Vector3(0.01, 0.01, 0.01)))])
	return names.slice(0, 6)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.4)
	_ensure_playing()
	explorer.set_active(true)
	explorer.third_person = true
	explorer._apply_view()
	game.island.fun_pass.set_process(false)
	await _seconds(0.3)
	for spot in SPOTS:
		var x := float(spot[1])
		var z := float(spot[2])
		explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.08, z)
		explorer.velocity = Vector3.ZERO
		explorer.rotation.y = float(spot[3])
		explorer.look_pitch = float(spot[4])
		explorer._chase_started = false
		await _seconds(0.9)
		await _frames(8)
		var ex: Explorer = explorer
		var cam: Camera3D = ex.camera
		var head: Vector3 = ex.global_position + Vector3(0, 1.45, 0)
		var offset := Basis(Vector3.RIGHT, clampf(ex.look_pitch, -ex.CHASE_ORBIT_LIMIT, ex.CHASE_ORBIT_LIMIT)) * Vector3(ex.CAM_SIDE, ex.CAM_HEIGHT, ex.CAM_DISTANCE)
		var desired: Vector3 = head + Basis(Vector3.UP, ex.rotation.y) * offset
		print("P512CAM %s child=%s cam=%s boom=%.2f/%.2f cam_safe=%.2f head_to_cam_clear=%s head_to_desired_hit=%s" % [
			spot[0], str(ex.global_position.snapped(Vector3(0.01, 0.01, 0.01))), str(cam.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
			cam.global_position.distance_to(head), desired.distance_to(head), ex._cam_safe,
			_line_hit(head, cam.global_position), _line_hit(head, desired),
		])
		print("P512CAM %s guards_near_cam=%s" % [spot[0], str(_near_guard(cam.global_position))])
		var space: PhysicsDirectSpaceState3D = ex.get_world_3d().direct_space_state
		var sphere := SphereShape3D.new()
		sphere.radius = 0.22
		var shape_query := PhysicsShapeQueryParameters3D.new()
		shape_query.shape = sphere
		shape_query.collision_mask = 1 | 128
		shape_query.exclude = [ex.get_rid()]
		shape_query.transform = Transform3D(Basis(), cam.global_position)
		var overlaps := space.intersect_shape(shape_query, 8)
		var names: Array = []
		for o in overlaps:
			var c = o.get("collider")
			names.append("%s/%s" % [str(c.name) if c is Node else "?", str(c.get_parent().name) if c is Node and c.get_parent() != null else "-"])
		print("P512CAM %s sphere_overlaps_at_cam=%s" % [spot[0], str(names)])
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if img != null:
			img.save_png(out_dir.path_join("pondcam_%s.png" % spot[0]))
	_complete()
