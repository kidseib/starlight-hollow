# Piece 555 guard (D30), Star Seed at the Star Tree. Third person, the
# "Click  plant the Star Seed" pill up. The named target may win only when the
# child is looking at it, inside the pill's own range and in line of sight:
#   1. facing away from the seed: the named target never resolves and a press
#      plants nothing, at any distance inside and outside the pill range;
#   2. a big solid wall between the child and the seed: the named target never
#      resolves and a press plants nothing;
#   3. a small prop in front (the Tree Workshop ornament hook, the D29 case):
#      the named target resolves and one ordinary press plants the seed.
#
#   qa.ps1 -Out build/qa/555/d30-seed -Scenario tools/qa/qa_555_d30_named_front.gd
# On fa478df the facing-away and wall checks fail (the press plants the seed);
# after the 555 fix all checks hold.
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"star-shard\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"

var _wall: StaticBody3D
var _small: StaticBody3D


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _stand(at: Vector3, look: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	_aim_shot_at(look)


func _hook_near(near: Vector3) -> ZapTarget:
	var best: ZapTarget = null
	var best_d := 99.0
	if not is_instance_valid(game.workshop):
		return null
	for hook in game.workshop.hooks:
		var d: float = (hook as Node3D).global_position.distance_to(near)
		if d < best_d:
			best_d = d
			best = hook
	return best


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


func _away_press(tag: String, star: Node3D, seed_target: ZapTarget, d: float, progress) -> void:
	# Stand south of the seed at `d`, looking at the ground behind the child
	# (south, away from the tree).
	var z: float = star.global_position.z + d
	_stand(Vector3(0, 0, z), Vector3(0, game.island._ground_at(0, z + 1.2) + 0.02, z + 1.2))
	await _frames(26)
	var pill: String = game.hud.prompt_text
	var named: ZapTarget = explorer._named_prompt_target()
	print("P555 %s d=%.2f pill='%s' named=%s target_is_seed=%s pt_is_seed=%s" % [
		tag, d, pill, str(named != null), str(explorer.current_target == seed_target),
		str(explorer.prompt_target == seed_target)])
	_check(not explorer.current_target == seed_target, "D30 %s: facing away at %.1f m the seed target does not resolve" % [tag, d])
	_check(named == null, "D30 %s: facing away at %.1f m there is no named target" % [tag, d])
	await _tap(KEY_E)
	await _frames(18)
	_check(not bool(progress.story.get("star-planted", false)), "D30 %s: a press while facing away at %.1f m plants nothing" % [tag, d])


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
	var star: Node3D = game.star_reward
	var seed_target: ZapTarget = null
	if is_instance_valid(star):
		for child in star.get_children():
			if child is ZapTarget:
				seed_target = child
	_check(is_instance_valid(star) and star.visible, "D30: the Star Seed reward shows at the Star Tree")
	_check(seed_target != null, "D30: the plant target exists")
	if not is_instance_valid(star) or seed_target == null:
		_allow_early_exit()
		return
	var seed: Vector3 = star.global_position

	# 1. Facing away, inside and outside the pill range: nothing resolves, no
	# press plants. (Pill shows at 2.0, 2.8 and 3.4 m; gone at 6.0 m.)
	for d in [2.0, 2.8, 3.4]:
		await _away_press("south", star, seed_target, d, progress)
	# North side of the Star Tree, facing away north.
	_stand(Vector3(0, 0, seed.z - 2.0), Vector3(0, game.island._ground_at(0, seed.z - 3.2) + 0.02, seed.z - 3.2))
	await _frames(26)
	_check(explorer._named_prompt_target() == null and explorer.current_target != seed_target, "D30 north: facing away at 2.0 m the seed target does not resolve")
	await _tap(KEY_E)
	await _frames(18)
	_check(not bool(progress.story.get("star-planted", false)), "D30 north: a press while facing away plants nothing")
	# Far away, facing away (6.0 m): pill gone, nothing happens.
	await _away_press("far", star, seed_target, 6.0, progress)

	# 2. Facing the seed but a big solid wall stands between: line of sight is
	# blocked, so the named target does not resolve and a press plants nothing.
	# Stand at 2.6 m south, reticle on the seed, wall 1.2 m in front of the seed.
	_stand(Vector3(0, 0, seed.z + 2.6), Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(26)
	_check(game.hud.prompt_text.contains("plant the Star Seed"), "D30 wall: the plant pill shows in range facing the seed ('%s')" % game.hud.prompt_text)
	_wall = _box_body(Vector3(4.0, 4.0, 0.4), Vector3(seed.x, seed.y + 1.4, seed.z + 1.2), "QA555Wall")
	await _frames(26)
	print("P555 wall hit=%s named=%s target_is_seed=%s pt_is_seed=%s" % [
		str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
		str(explorer._named_prompt_target() != null), str(explorer.current_target == seed_target),
		str(explorer.prompt_target == seed_target)])
	_check(explorer._named_prompt_target() == null, "D30 wall: behind a big solid wall the named target does not resolve")
	_check(explorer.current_target != seed_target, "D30 wall: behind a big solid wall the seed target does not resolve")
	await _tap(KEY_E)
	await _frames(18)
	_check(not bool(progress.story.get("star-planted", false)), "D30 wall: a press through a big solid wall plants nothing")
	_remove(_wall)
	await _frames(8)

	# 2b. Same with a small solid prop (1.0 x 1.4 x 0.4) in the same place: it
	# is small scenery, so the line of sight ignores it and the named target
	# still resolves (the D29 rule), and the press is tested in step 3.
	_small = _box_body(Vector3(1.0, 1.4, 0.4), Vector3(seed.x, seed.y + 1.0, seed.z + 1.2), "QA555SmallProp")
	# 557: small scenery is now an explicit mark (group named_small_scenery).
	_small.add_to_group("named_small_scenery")
	await _frames(26)
	_check(explorer._named_prompt_target() == seed_target and explorer.current_target == seed_target, "D30 small: a small prop in front does not stop the named seed target")
	_remove(_small)
	await _frames(8)

	# 3. The D29 case: the Tree Workshop ornament hook under the centre ray.
	var hook := _hook_near(Vector3(1.65, 1.32, 9.5))
	_check(hook != null, "D30: the Tree Workshop ornament hook is there in front of the Star Tree")
	if hook != null:
		_stand(Vector3(0.9, 0, 12.3), hook.global_position)
		await _frames(26)
		_check(game.hud.prompt_text.contains("plant the Star Seed"), "D30 small: the pill shows at the hook stance ('%s')" % game.hud.prompt_text)
		_check(explorer.aim.get_collider() == hook, "D30 small: the centre ray meets the ornament hook first")
		_check(explorer._named_prompt_target() == seed_target and explorer.current_target == seed_target, "D30 small: with the ornament hook under the ray the plant target resolves")
		await _tap(KEY_E)
		await _frames(24)
		_check(bool(progress.story.get("star-planted", false)), "D30 small: one ordinary press plants the Star Seed")
		_check(progress.island_unlocked("falls"), "D30 small: the plant unlocks the Falls")
	_complete()
