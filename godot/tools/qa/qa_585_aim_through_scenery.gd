# Piece 585 stills and guard (windowed 1200x690, Meadow Star Seed):
#   1. an unmarked 1.0 m cube sits on the camera-to-seed line: the named target
#      does not resolve, the pill does not say Click, and one press plants
#      nothing. Still: 585-unmarked-cube-no-pickup.png.
#   2. a marked 1.4 m small prop (group "named_small_scenery") in the same
#      place is ignored: the named seed target resolves, the pill says
#      `Click  plant the Star Seed`, and one press plants. Still:
#      585-marked-prop-click.png.
#   qa.ps1 -Out build/qa/585/stills-run -Scenario tools/qa/qa_585_aim_through_scenery.gd
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"star-shard\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _clear_pending() -> void:
	explorer.pending_zap = false
	explorer.zap_buffer = 0.0


func _stand(at: Vector3, look: Vector3) -> void:
	_clear_pending()
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	_aim_shot_at(look)


func _box_body(size: Vector3, at: Vector3, body_name: String, marked: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#b07a4a") if marked else Color("#8d99a6")
	mat.roughness = 0.85
	mesh.material_override = mat
	body.add_child(mesh)
	game.add_child(body)
	body.global_position = at
	if marked:
		body.add_to_group("named_small_scenery")
	return body


func _remove(body: Node) -> void:
	if is_instance_valid(body):
		body.queue_free()


func _tap_zap() -> void:
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(18)


func _wait_hint() -> void:
	for i in 700:
		if game.hud.hint_text.is_empty():
			return
		await _frames(1)


func _los_point_z(target_pos: Vector3, z_plane: float) -> Vector3:
	var cam: Vector3 = explorer.camera.global_position
	var t: float = (z_plane - cam.z) / (target_pos.z - cam.z)
	return Vector3(lerp(cam.x, target_pos.x, t), lerp(cam.y, target_pos.y, t), z_plane)


func _scenario() -> void:
	DisplayServer.window_set_size(Vector2i(1200, 690))
	for i in 120:
		if root.size == Vector2i(1200, 690):
			break
		await process_frame
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.7)
	_ensure_playing()
	await _frames(8)
	_clear_pending()
	var progress = game.progress
	var star: Node3D = game.star_reward
	var seed_target: ZapTarget = null
	if is_instance_valid(star):
		for child in star.get_children():
			if child is ZapTarget:
				seed_target = child
	var ok: bool = is_instance_valid(star) and is_instance_valid(seed_target)
	_check(ok, "585 stills: the Star Seed reward and its plant target show")
	if not ok:
		_complete()
		return
	var seed: Vector3 = star.global_position
	_stand(Vector3(0, 0, seed.z + 2.6), Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(26)
	var seed_spot := _los_point_z(seed_target.global_position, seed.z + 0.8)

	# 1. Unmarked 1.0 m cube on the camera-to-seed line, press does nothing.
	var cube := _box_body(Vector3(1.0, 1.0, 1.0), seed_spot, "QA585Cube10", false)
	await _frames(26)
	var cube_hit: bool = explorer.aim.get_collider() == cube
	var cube_named = explorer._named_prompt_target()
	var cube_pill: String = game.hud.prompt_text
	print("P585STILL unmarked hit=%s named=%s pill='%s'" % [str(cube_hit), str(cube_named != null), cube_pill])
	_check(cube_hit, "585 stills: the unmarked cube takes the centre ray first")
	_check(cube_named == null, "585 stills: the named seed target does not resolve through the unmarked cube")
	_check(not cube_pill.begins_with("Click"), "585 stills: the pill does not say Click through the unmarked cube ('%s')" % cube_pill)
	await _tap_zap()
	var planted_cube: bool = bool(progress.story.get("star-planted", false))
	await _wait_hint()
	await _capture("585-unmarked-cube-no-pickup")
	print("P585STILL unmarked press planted=%s pill='%s'" % [str(planted_cube), game.hud.prompt_text])
	_check(not planted_cube and not progress.stars.has("grove"), "585 stills: one press through the unmarked cube plants nothing and earns no star")
	_remove(cube)
	await _frames(12)
	_clear_pending()

	# 2. Marked 1.4 m small prop in the same place: the Click pill shows.
	var marked := _box_body(Vector3(1.4, 1.4, 0.4), seed_spot, "QA585MarkedSmall", true)
	await _frames(26)
	var marked_hit: bool = explorer.aim.get_collider() == marked
	var marked_named: bool = explorer._named_prompt_target() == seed_target
	var marked_pill: String = game.hud.prompt_text
	print("P585STILL marked hit=%s named=%s pill='%s' target=%s" % [str(marked_hit), str(marked_named), marked_pill, str(explorer.current_target == seed_target)])
	_check(marked_hit, "585 stills: the marked prop takes the centre ray first")
	_check(marked_named and explorer.current_target == seed_target, "585 stills: the named seed target resolves through the marked small prop")
	_check(marked_pill.begins_with("Click") and marked_pill.contains("plant the Star Seed"), "585 stills: the pill says Click for the marked prop ('%s')" % marked_pill)
	await _wait_hint()
	await _capture("585-marked-prop-click")
	await _tap_zap()
	var planted_marked: bool = bool(progress.story.get("star-planted", false))
	print("P585STILL marked press planted=%s" % str(planted_marked))
	_check(planted_marked and progress.stars.has("grove"), "585 stills: one press with the marked prop in front plants the Star Seed")
	_remove(marked)
	_complete()
