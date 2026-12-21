# Piece 512 probe: why Mossy Puff at his home cannot be zapped by hand in
# third person (511 D1). Measures, it does not fix: the puff target's layer,
# the aim ray's mask and collider, the raw physics ray, current_target, the
# reticle state and whether the zap handler fires.
#   qa.ps1 -Out build/qa/512-probe1 -Scenario tools/qa/qa_512_mossy_aim.gd
extends "res://tools/qa/qa_base.gd"

var _zaps := [0]
var _puff_zaps := [0]


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to, 0xFFFFF, [explorer.get_rid()])
	query.collide_with_areas = true
	query.collide_with_bodies = true
	return space.intersect_ray(query)


func _report(tag: String) -> void:
	var ex: Explorer = explorer
	var cam: Camera3D = ex.camera
	var fwd: Vector3 = -cam.global_basis.z
	var pt: ZapTarget = game.puff_target
	var col: Object = ex.aim.get_collider()
	var raw := _ray(cam.global_position, cam.global_position + fwd * 30.0)
	var raw_col = raw.get("collider", null)
	var raw_layer := -1
	var raw_class := "-"
	if raw_col != null:
		raw_class = str((raw_col as Object).get_class())
		if raw_col is CollisionObject3D:
			raw_layer = (raw_col as CollisionObject3D).collision_layer
	var raw_dist := cam.global_position.distance_to(raw.get("position", cam.global_position + fwd * 30.0)) if not raw.is_empty() else 30.0
	print("P512 %s | puff_layer=%d bits=%s parent=%s world=%s scale=%s box_vis=%s" % [
		tag, pt.collision_layer, str(pt.collision_layer), str(pt.get_parent().name if pt.get_parent() != null else "-"),
		str(pt.global_position.snapped(Vector3(0.01, 0.01, 0.01))), str(pt.global_transform.basis.get_scale().snapped(Vector3(0.01, 0.01, 0.01))),
		str(pt.get_parent().visible if pt.get_parent() is Node3D else "-"),
	])
	print("P512 %s | aim_mask=%d aim_len=%.2f aim_colliding=%s aim_collider=%s collider_puff=%s aim_point=%s blocked=%s current_target=%s target_puff=%s locked=%s reticle=%s" % [
		tag, ex.aim.collision_mask, ex.aim.target_position.length(), str(ex.aim.is_colliding()), str(col), str(col == pt),
		str(ex.aim_point.snapped(Vector3(0.01, 0.01, 0.01))), str(ex.aim_blocked), str(ex.current_target), str(ex.current_target == pt),
		str(ex.aim_locked), str(game.hud.third_reticle_state()),
	])
	print("P512 %s | cam=%s fwd=%s raw_first=%s raw_layer=%d raw_dist=%.2f | hub_layers=%d | child=%s yaw=%.3f pitch=%.3f | sunbeams=%d rescue_ready=%s" % [
		tag, str(cam.global_position.snapped(Vector3(0.01, 0.01, 0.01))), str(fwd.snapped(Vector3(0.01, 0.01, 0.01))),
		raw_class, raw_layer, raw_dist, game.hub_layers.size(),
		str(ex.global_position.snapped(Vector3(0.01, 0.01, 0.01))), ex.rotation.y, ex.look_pitch,
		game.progress.sunbeam_count(), str(game.opening.rescue_ready),
	])


func _stand_at(x: float, z: float) -> void:
	explorer.global_position = Vector3(x, game.island._ground_at(x, z) + 0.08, z)
	explorer.velocity = Vector3.ZERO


func _try(tag: String, at: Vector3) -> void:
	_aim_shot_at(at)
	await _seconds(0.7)
	await _frames(8)
	_report(tag)
	_zaps[0] = 0
	_puff_zaps[0] = 0
	explorer.pending_zap = true
	await _frames(3)
	await _seconds(0.4)
	print("P512 %s ZAP fired=%d puff_zapped=%d sunbeams=%d saved=%s reticle=%s" % [
		tag, _zaps[0], _puff_zaps[0], game.progress.sunbeam_count(),
		str(game.progress.discoveries.has("meadow-sunbeam-mossy")), str(game.hud.third_reticle_state()),
	])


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
	explorer.zap_fired.connect(func() -> void: _zaps[0] += 1)
	game.puff_target.zapped.connect(func() -> void: _puff_zaps[0] += 1)
	game.island.fun_pass.set_process(false)
	_report("loadin")
	var mossy = game.mossy_creature
	print("P512 loadin mossy_at=%s home=%s mood=%d puffs=%d" % [
		str(mossy.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		str(game.mossy_home.snapped(Vector3(0.01, 0.01, 0.01))), mossy.mood, _puffs(),
	])

	# A. Mossy held by the vines (the target the rescue uses), 4.5 m out.
	var vines: Vector3 = mossy.global_position
	_stand_at(vines.x, vines.z + 4.5)
	await _frames(3)
	await _try("vines_centre", vines + Vector3(0, 0.7, 0))

	# B. Rescue through the real Leafwhisk hold path (no ray), as opening_smoke.
	explorer.using_whisk = true
	explorer.zap_finger = 0
	for tangle in game.opening.tangles.duplicate():
		explorer.global_position = tangle.global_position + Vector3(0.0, -1.4, -2.2)
		explorer.rotation.y = 0.0
		explorer.camera.rotation.x = 0.0
		for i in 16:
			game.opening.tick(0.1)
	explorer.zap_finger = -1
	explorer.using_whisk = false
	print("P512 rescue rescue_ready=%s layer_now=%d story=%s" % [str(game.opening.rescue_ready), game.puff_target.collision_layer, str(game.progress.story.keys())])
	_report("after_rescue")
	print("P512 guide_at_rescue current_pos=%s marker=%s mossy=%s guide_target=%s objective=%s prompt=%s reticle_arrow=%s" % [
		str(game.opening.current_position().snapped(Vector3(0.01, 0.01, 0.01))), str(game.opening.marker.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		str(game.mossy_creature.global_position.snapped(Vector3(0.01, 0.01, 0.01))), str(game.hud.guide_target.snapped(Vector3(0.01, 0.01, 0.01))),
		game.hud.guide_objective, game.hud.guide_prompt, str(game.hud.guide_arrow_visible),
	])

	# C. Wait for Mossy to reach home (2.8 s tween), then measure from three
	# stand spots around his home where a player walks up to him.
	await _seconds(4.2)
	_report("home_settled")
	var home: Vector3 = mossy.global_position
	print("P512 home mossy_at=%s home_expected=%s at_home=%s mood=%d parent=%s parent_global=%s to_local(home)=%s" % [
		str(home.snapped(Vector3(0.01, 0.01, 0.01))), str(game.mossy_home.snapped(Vector3(0.01, 0.01, 0.01))),
		str(game.mossy_at_home), mossy.mood,
		str(mossy.get_parent().name), str((mossy.get_parent() as Node3D).global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		str((mossy.get_parent() as Node3D).to_local(game.mossy_home).snapped(Vector3(0.01, 0.01, 0.01))),
	])
	print("P512 guide_at_home current_pos=%s marker=%s mossy=%s guide_target=%s objective=%s prompt=%s reticle_arrow=%s" % [
		str(game.opening.current_position().snapped(Vector3(0.01, 0.01, 0.01))), str(game.opening.marker.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		str(mossy.global_position.snapped(Vector3(0.01, 0.01, 0.01))), str(game.hud.guide_target.snapped(Vector3(0.01, 0.01, 0.01))),
		game.hud.guide_objective, game.hud.guide_prompt, str(game.hud.guide_arrow_visible),
	])
	# C1. A grid of stand spots around where Mossy actually went (east of the
	# pond, by the bridge foot and the rim leaves): report only.
	for spot in [[-10.4, 11.6], [-9.2, 12.2], [-8.4, 11.4], [-9.6, 13.0], [-8.0, 12.4], [-11.0, 13.2], [-8.6, 13.4], [-12.2, 11.8]]:
		_stand_at(float(spot[0]), float(spot[1]))
		await _frames(3)
		_aim_shot_at(home + Vector3(0, 0.45, 0))
		await _seconds(0.6)
		await _frames(8)
		_report("grid_%s_%s" % [str(spot[0]), str(spot[1])])

	# C1b. The pond south-east rim, where the 511 walk stood when the reticle
	# stayed hollow: report the aim state and which visuals hold the camera.
	for spot in [[-13.0, 12.6], [-12.4, 12.0], [-11.8, 12.6], [-13.6, 13.4], [-12.8, 13.6], [-11.2, 12.8], [-12.6, 14.2], [-14.2, 12.4]]:
		_stand_at(float(spot[0]), float(spot[1]))
		await _frames(3)
		_aim_shot_at(home + Vector3(0, 0.45, 0))
		await _seconds(0.7)
		await _frames(8)
		_report("rim_%s_%s" % [str(spot[0]), str(spot[1])])
		print("P512 rim_%s_%s visuals_at_cam=%s" % [str(spot[0]), str(spot[1]), str(_visuals_at(explorer.camera.global_position))])
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		if shot != null:
			shot.save_png(out_dir.path_join("rim_%s_%s.png" % [str(spot[0]), str(spot[1])]))

	# C2. Open grass around his home: zap.
	for spot in [[0.0, 4.0], [-3.0, 2.6], [3.2, 2.8], [-2.0, -2.8]]:
		_stand_at(home.x + float(spot[0]), home.z + float(spot[1]))
		await _frames(3)
		await _try("home_spot_%s_%s" % [str(spot[0]), str(spot[1])], home + Vector3(0, 0.45, 0))
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break

	print("P512 guide_after_zap current_pos=%s marker=%s guide_target=%s objective=%s step=%s prompt=%s reticle_arrow=%s" % [
		str(game.opening.current_position().snapped(Vector3(0.01, 0.01, 0.01))), str(game.opening.marker.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		str(game.hud.guide_target.snapped(Vector3(0.01, 0.01, 0.01))), game.hud.guide_objective, game.hud.guide_step, game.hud.guide_prompt, str(game.hud.guide_arrow_visible),
	])

	# E. The 512 candidate home: put the creature on mossy_home (4.6, y, 9.4)
	# the way a reload does and aim from three approach spots by the Star Tree.
	mossy.place(game.mossy_home)
	await _seconds(0.5)
	print("P512 at_true_home mossy_at=%s target_world=%s" % [str(mossy.global_position.snapped(Vector3(0.01, 0.01, 0.01))), str(game.puff_target.global_position.snapped(Vector3(0.01, 0.01, 0.01)))])
	for spot in [[0.0, 4.0], [-3.0, 2.6], [3.2, 2.8], [-2.0, -2.8]]:
		var at_home: Vector3 = game.mossy_home
		_stand_at(at_home.x + float(spot[0]), at_home.z + float(spot[1]))
		await _frames(3)
		await _try("true_home_%s_%s" % [str(spot[0]), str(spot[1])], at_home + Vector3(0, 0.45, 0))
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break

	# D. Does the hub sweep change the layer? Call it the way _enter_zone does.
	_report("before_hub_sweep")
	game._set_hub_active(true)
	await _frames(3)
	_report("after_hub_sweep_true")
	game._set_hub_active(false)
	await _frames(3)
	_report("after_hub_sweep_false")
	game._set_hub_active(true)
	await _frames(3)
	_report("after_hub_sweep_true2")
	_complete()


func _visuals_at(point: Vector3) -> Array:
	var names: Array = []
	for node in game.island.find_children("*", "VisualInstance3D", true, false):
		var v := node as VisualInstance3D
		if v is MultiMeshInstance3D or v is MeshInstance3D:
			var box: AABB = v.global_transform * v.get_aabb()
			if box.has_point(point):
				var chain: Array = []
				var p: Node = v
				for depth in 3:
					if p == null:
						break
					chain.append(p.name)
					p = p.get_parent()
				var mesh_path := "-"
				var mesh := v.get("mesh") as Mesh
				if mesh != null:
					mesh_path = mesh.resource_path.get_file()
				var scene_path := str(v.scene_file_path).get_file() if v.scene_file_path != "" else "-"
				names.append("%s/%s/%s:%s:%s:%.1fx%.1fx%.1f" % [chain[0] if chain.size() > 0 else "-", chain[1] if chain.size() > 1 else "-", chain[2] if chain.size() > 2 else "-", mesh_path, scene_path, box.size.x, box.size.y, box.size.z])
	return names.slice(0, 8)


func _puffs() -> int:
	var n := 0
	for node in game.island.find_children("*", "StaticBody3D", true, false):
		if node is ZapTarget and (node as ZapTarget) != game.puff_target and (node as ZapTarget) != game.opening.spark_target:
			n += 1
	return n
