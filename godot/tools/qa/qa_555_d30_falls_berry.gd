# Piece 555 guard (D30), Falls Starberry. Third person, the
# "Click  take the Starberry" pill up. The same three answers as the seed:
#   1. facing away from the berry: the named target never resolves and a press
#      takes nothing, at any distance inside and outside the pill range;
#   2. a big solid wall between the child and the berry: the named target never
#      resolves and a press takes nothing;
#   3. a small prop in front of the berry: the named target resolves and one
#      ordinary press takes the Starberry.
#
#   qa.ps1 -Out build/qa/555/d30-berry -Scenario tools/qa/qa_555_d30_falls_berry.gd
# On fa478df the facing-away and wall checks fail (one press takes the berry);
# after the 555 fix all checks hold.
extends "res://tools/qa/qa_base.gd"

const FALLS_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[\"falls-mill-sluice\"],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[\"grove-letter-s\",\"grove-letter-u\",\"grove-letter-n\",\"falls-paddle-one\",\"falls-paddle-two\",\"falls-paddle-three\"],\"quests\":[\"grove-lost-letters\",\"falls-wheel-repair\"],\"return_lights\":[],\"revision\":83,\"shards\":[],\"solved\":[],\"stars\":[\"grove\"],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"rescue-grove-letter-u\",\"rescue-grove-letter-n\",\"star-shard\",\"star-planted\",\"story-falls-arrive\",\"wick-honey\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"falls\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(FALLS_SAVE)
	f.close()


func _stand(at: Vector3, look: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	_aim_shot_at(look)


func _box_body(size: Vector3, at: Vector3, body_name: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	game.add_child(body)
	body.global_position = at
	return body


func _remove(body: StaticBody3D) -> void:
	if is_instance_valid(body):
		body.queue_free()


func _away_press(tag: String, d: float, progress, island) -> void:
	if not is_instance_valid(island.berry):
		return
	var bp: Vector3 = island.berry.global_position
	var berry_target: ZapTarget = null
	for child in island.berry.get_children():
		if child is ZapTarget:
			berry_target = child
	# Stand east of the berry at `d`, looking further east (away from it).
	var x: float = bp.x + d
	_stand(Vector3(x, 0, bp.z), Vector3(x + 1.2, game.island._ground_at(x + 1.2, bp.z) + 0.02, bp.z))
	await _frames(26)
	if not is_instance_valid(island.berry):
		return
	var named: ZapTarget = explorer._named_prompt_target()
	print("P555 %s d=%.2f pill='%s' named=%s target_is_berry=%s pt_is_berry=%s" % [
		tag, d, game.hud.prompt_text, str(named != null), str(explorer.current_target == berry_target),
		str(explorer.prompt_target == berry_target)])
	_check(not explorer.current_target == berry_target, "D30 berry %s: facing away at %.1f m the berry target does not resolve" % [tag, d])
	_check(named == null, "D30 berry %s: facing away at %.1f m there is no named target" % [tag, d])
	await _tap(KEY_E)
	await _frames(18)
	_check(is_instance_valid(island.berry) and not progress.stars.has("falls"), "D30 berry %s: a press while facing away at %.1f m takes nothing" % [tag, d])


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	var progress = game.progress
	var island = game.island
	var berry: Node3D = island.berry
	var berry_target: ZapTarget = null
	if is_instance_valid(berry):
		for child in berry.get_children():
			if child is ZapTarget:
				berry_target = child
	_check(island.id == "falls", "D30 berry: the fixture boots at the Falls")
	_check(is_instance_valid(berry) and berry_target != null, "D30 berry: the Starberry and its target exist")
	if not is_instance_valid(berry) or berry_target == null:
		_allow_early_exit()
		return
	var bp: Vector3 = berry.global_position

	# 1. Facing away: pill up at 2.5, 3.2 and 4.0 m, gone at 5.5 m; nothing
	# resolves and no press takes the berry.
	for d in [2.5, 3.2, 4.0]:
		await _away_press("east", d, progress, island)
	await _away_press("far", 5.5, progress, island)
	if not is_instance_valid(island.berry) or not is_instance_valid(berry_target):
		_complete()
		return

	# 2. Facing the berry at 3.0 m east, a big solid wall between (1.2 m west of
	# the child, halfway to the berry): line of sight blocked, nothing resolves.
	bp = berry.global_position
	var x3: float = bp.x + 3.0
	_stand(Vector3(x3, 0, bp.z), Vector3(bp.x, bp.y, bp.z))
	await _frames(26)
	_check(game.hud.prompt_text.contains("take the Starberry"), "D30 berry wall: the berry pill shows in range facing it ('%s')" % game.hud.prompt_text)
	var wall := _box_body(Vector3(0.4, 4.0, 4.0), Vector3(bp.x + 1.6, bp.y + 0.9, bp.z), "QA555BerryWall")
	await _frames(26)
	print("P555 berry wall hit=%s named=%s target_is_berry=%s pt_is_berry=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer._named_prompt_target() != null), str(explorer.current_target == berry_target),
		str(explorer.prompt_target == berry_target)])
	_check(explorer._named_prompt_target() == null, "D30 berry wall: behind a big solid wall the named target does not resolve")
	_check(explorer.current_target != berry_target, "D30 berry wall: behind a big solid wall the berry target does not resolve")
	await _tap(KEY_E)
	await _frames(18)
	_check(is_instance_valid(island.berry) and not progress.stars.has("falls"), "D30 berry wall: a press through a big solid wall takes nothing")
	_remove(wall)
	await _frames(8)

	# 3. A small solid prop (1.0 x 1.4 x 0.4) in the same spot: small scenery,
	# ignored by the line of sight, so the named berry target resolves and one
	# ordinary press takes the Starberry.
	var small := _box_body(Vector3(0.4, 1.4, 1.0), Vector3(bp.x + 1.6, bp.y + 0.9, bp.z), "QA555BerrySmall")
	# 557: small scenery is now an explicit mark (group named_small_scenery).
	small.add_to_group("named_small_scenery")
	await _frames(26)
	_check(explorer.aim.get_collider() == small, "D30 berry small: the centre ray meets the small prop first (hit=%s)" % (str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none"))
	_check(explorer._named_prompt_target() == berry_target and explorer.current_target == berry_target, "D30 berry small: with a small prop in front the berry target resolves")
	await _tap(KEY_E)
	await _frames(24)
	_check(not is_instance_valid(island.berry), "D30 berry small: one ordinary press takes the Starberry")
	_check(progress.stars.has("falls"), "D30 berry small: the berry earns the Falls star")
	_complete()
