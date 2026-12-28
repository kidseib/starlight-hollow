# Piece 553 guard (D29): with the Star Seed carried, in the default third-person
# view at the Star Tree, the "Click  plant the Star Seed" pill shows and the
# plant target resolves even when the centre ray meets a nearer clickable (a
# Tree Workshop ornament hook) or is stopped by scenery behind the seed. One
# ordinary press then plants the seed, earns the grove star and unlocks the
# Falls.
#
# Not to be confused with the pendant: the five round boards in front of the
# Star Tree are the Tree Workshop's ornament hooks (tree_workshop.gd), each a
# ZapTarget. Standing south of the tree and looking a little down put a hook
# under the centre ray, so the press zapped the hook and never reached the
# Star Seed (D29 in docs/qa/552-grove-prompts.md).
#
#   qa.ps1 -Out build/qa/553/d29 -Scenario tools/qa/qa_553_d29_star_seed.gd
# On 8af6afa the aim checks fail (the ray gives a hook, or nothing when the
# scenery blocks it); after the 553 fix all checks hold.
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"star-shard\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


## Stand on the south path at `at` and point the third-person reticle at
## `look`: the same stance the 552 hand walk used at the Star Tree.
func _stand(at: Vector3, look: Vector3) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	_aim_shot_at(look)


## The Tree Workshop ornament hook nearest `near` (the row of five round boards
## in front of the Star Tree trunk).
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


func _hit_name() -> String:
	var col := explorer.aim.get_collider() as Node
	if col == null:
		return "none"
	var parent := col.get_parent()
	var script_name := "-"
	if parent != null and parent.get_script() != null:
		script_name = str(parent.get_script().resource_path.get_file())
	return "%s/%s (layer %d)" % [str(col.name), script_name, (col as CollisionObject3D).collision_layer]


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	await _frames(8)
	var hud = game.hud
	var progress = game.progress
	var star: Node3D = game.star_reward
	var seed_target: ZapTarget = null
	if is_instance_valid(star):
		for child in star.get_children():
			if child is ZapTarget:
				seed_target = child
	_check(is_instance_valid(star) and star.visible, "D29: with the Star Seed carried the seed reward shows at the Star Tree")
	_check(seed_target != null and seed_target is ZapTarget, "D29: the plant target exists")
	_check(explorer.third_person, "D29: the guard stands in the default third-person view")
	_check(not progress.story.has("star-planted"), "D29: the seed is not planted at the start")
	_check(not progress.island_unlocked("falls"), "D29: the Falls are locked at the start")
	if not is_instance_valid(star) or seed_target == null:
		_allow_early_exit()
		return

	# 1. Reticle on the second workshop ornament hook from the middle: the hook
	# stands in front of the Star Seed on the south side of the trunk, so the
	# centre ray meets the hook, not the seed.
	# 624b: the Tree Workshop hook row moved with the Star Tree z 9.5 -> 10.9
	# (623b) and the Star Seed moved z 9.6 -> 11.0 (624b); the stand and aim
	# points below moved +1.4 m with them, same distances and angles as 11.108.
	# 641b: the Star Tree moved from (0, 5.4) to (-8, -5), shift (-8, -10.4).
	# The Tree Workshop hook row (STAR_TREE_Z + 5.5), the Star Seed and both
	# stands moved with it; the near point, the two stands and the aim point
	# below are the old values plus that shift, so every distance and angle
	# stays the same.
	var hook := _hook_near(Vector3(-6.35, 1.32, 0.5))
	_check(hook != null, "D29: the Tree Workshop ornament hook is there in front of the Star Tree")
	if hook != null:
		_stand(Vector3(-7.1, 0, 3.3), hook.global_position)
		await _frames(26)
		print("P553_D29 a target=%s hit=%s hook=%s prompt='%s'" % [str(explorer.current_target.name) if explorer.current_target != null else "null", _hit_name(), str(hook.name), str(hud.prompt_text)])
		_check(hud.prompt_text.contains("plant the Star Seed"), "D29: the pill shows at 2.8 m from the seed ('%s')" % hud.prompt_text)
		_check(explorer.aim.get_collider() == hook, "D29: the centre ray meets the workshop hook first (hit=%s)" % _hit_name())
		_check(explorer.current_target == seed_target, "D29: with the workshop hook under the ray the plant target resolves (current=%s, hit=%s)" % [str(explorer.current_target.name) if explorer.current_target != null else "null", _hit_name()])

	# 2. Reticle on the ground a pace in front of the seed: a plain solid stops
	# the ray short of the seed. In third person the named plant still resolves.
	# 624b: stand 2.5 m and aim point 0.9 m south of the seed (was z 12.1 and
	# 10.5 for the seed at z 9.6; now 13.5 and 11.9 for the seed at z 11.0).
	# 641b: the same two points plus the tree shift (-8, -10.4): (-8, 3.1)
	# and (-8, 1.5).
	_stand(Vector3(-8, 0, 3.1), Vector3(-8, game.island._ground_at(-8, 1.5) + 0.02, 1.5))
	await _frames(26)
	print("P553_D29 b target=%s hit=%s blocked=%s gap=%.2f prompt='%s'" % [str(explorer.current_target.name) if explorer.current_target != null else "null", _hit_name(), str(explorer.aim_blocked), explorer.position.distance_to(star.global_position), str(hud.prompt_text)])
	_check(hud.prompt_text.contains("plant the Star Seed"), "D29: the pill still shows with the reticle on the ground in front ('%s')" % hud.prompt_text)
	_check(explorer.aim.get_collider() != null and not (explorer.aim.get_collider() is ZapTarget), "D29: the centre ray is stopped by plain scenery (hit=%s)" % _hit_name())
	_check(explorer.current_target == seed_target and not explorer.aim_blocked, "D29: with scenery stopping the ray the plant target still resolves (current=%s, hit=%s, blocked=%s)" % [str(explorer.current_target.name) if explorer.current_target != null else "null", _hit_name(), str(explorer.aim_blocked)])

	# 3. Back to the hook stance and one ordinary press: the seed plants.
	if hook != null:
		_stand(Vector3(-7.1, 0, 3.3), hook.global_position)
		await _frames(26)
	await _tap(KEY_E)
	await _frames(24)
	print("P553_D29 press current=%s planted=%s stars=%s unlocked=%s" % [str(explorer.current_target.name) if explorer.current_target != null else "null", str(progress.story.get("star-planted", false)), str(progress.stars.get("grove", false)) if progress.stars is Dictionary else "n/a", str(progress.island_unlocked("falls"))])
	_check(bool(progress.story.get("star-planted", false)), "D29: one ordinary press plants the Star Seed (story['star-planted'])")
	_check(progress.stars is Dictionary and bool(progress.stars.get("grove", false)), "D29: the press earns the grove star (stars['grove'])")
	_check(progress.island_unlocked("falls"), "D29: the plant completes story-grove-complete and unlocks the Falls")
	_check(explorer.current_target != seed_target, "D29: after the plant the seed target no longer resolves (current=%s)" % (str(explorer.current_target.name) if explorer.current_target != null else "null"))
	_check(not star.visible, "D29: the seed reward leaves the world after the plant")
	await _seconds(0.55)
	_check(not hud.prompt_text.contains("plant the Star Seed"), "D29: the plant pill clears after the prompt hold ('%s')" % hud.prompt_text)
	_complete()
