# Piece 557 guard (D32): the named "Click ..." target must also sit in front
# of the child, not only inside the chase camera's 30-degree cone. The chase
# camera sits 4 m behind the child, so a Star Seed 0.6-1.0 m behind the child's
# back is inside the camera cone and was clicked through (the 556 audit: 47
# grid hits, one press planted it). Third person, the pill up.
#   1. The audit scan: child south of the seed (dz 0.6/0.8/1.0 m, dx 0.0/0.6/
#      1.2 m) facing south, and north of the seed (dz 0.6 m) facing north,
#      look pitch -0.05 ... -0.40 rad: the seed target never resolves and the
#      named target is null;
#   2. A press at each of those back-to stances plants nothing;
#   3. The D29 case is unchanged: facing the seed from the normal stand with
#      the ornament hook under the ray, one ordinary press plants it;
#   4. Falls Starberry: back to it at 2.5 m, one press takes nothing; facing
#      it, one press takes it.
#
#   qa.ps1 -Out build/qa/557/d32 -Scenario tools/qa/qa_556_d32_back_turn.gd
# On ff11f24 the back-to scan and presses fail (the seed plants behind the
# child's back); after the 557 fix all checks hold.
# 571 (L1): the plant and Starberry pills now ask to turn first when the click
# would not land, so the two back-turned pill checks expect the turn wording
# (changed on purpose; the press checks are unchanged).
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"star-shard\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"


func _initialize() -> void:
	super._initialize()
	var dst := base + "-0.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base).get_base_dir())
	var f := FileAccess.open(ProjectSettings.globalize_path(dst), FileAccess.WRITE)
	f.store_string(GROVE_SAVE)
	f.close()


func _stand_look(at: Vector3, yaw: float, pitch: float) -> void:
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._apply_view()
	explorer._chase_started = false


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


func _unlock_falls_fixture() -> void:
	var progress = game.progress
	progress.stars["grove"] = true
	progress.story["star-planted"] = true
	progress.gates["falls-mill-sluice"] = true
	progress.quests["grove-lost-letters"] = true
	progress.quests["falls-wheel-repair"] = true
	for item in ["grove-letter-s", "grove-letter-u", "grove-letter-n",
			"falls-paddle-one", "falls-paddle-two", "falls-paddle-three"]:
		progress.quest_items[item] = true
	game.island.refresh_portals()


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
	_check(is_instance_valid(star) and star.visible, "D32: the Star Seed reward shows at the Star Tree")
	_check(seed_target != null, "D32: the plant target exists")
	if not is_instance_valid(star) or seed_target == null:
		_allow_early_exit()
		return
	var seed: Vector3 = seed_target.global_position
	const PITCHES := [-0.05, -0.10, -0.15, -0.20, -0.25, -0.30, -0.40]

	# 1. The audit scan (behind_scan.gd): child back to the seed, both sides,
	# pitch -0.05..-0.40, dx 0/0.6/1.2, dz 0.6..3.2. On ff11f24 the 47 hits
	# sat at dz 0.6/0.8/1.0 south and dz 0.6 north.
	var hits := 0
	var cells := 0
	for side in [1.0, -1.0]:
		for pitch in PITCHES:
			for dz in [0.6, 0.8, 1.0, 1.4, 2.0, 2.6, 3.2]:
				for dx in [0.0, 0.6, 1.2]:
					_stand_look(Vector3(seed.x + dx, 0, seed.z + side * dz), PI if side > 0.0 else 0.0, pitch)
					await _frames(8)
					cells += 1
					var named: ZapTarget = explorer._named_prompt_target()
					if named != null or explorer.current_target == seed_target or explorer.prompt_target == seed_target:
						hits += 1
						print("P556 D32 scan HIT side=%.0f dx=%.2f dz=%.2f pitch=%.2f pill='%s' named=%s target_is_seed=%s" % [
							side, dx, dz, pitch, game.hud.prompt_text, str(named != null),
							str(explorer.current_target == seed_target)])
	print("P556 D32 scan cells=%d hits=%d" % [cells, hits])
	_check(hits == 0, "D32 scan: of %d back-to grid stances (audit grid: both sides, dx 0/0.6/1.2, dz 0.6..3.2, pitch -0.05..-0.40) the seed never resolves (%d hits)" % [cells, hits])

	# 2. Press cases: the audit's exact case first, then its neighbours.
	var presses := [
		["south-dz0.8-exact", 0.0, 0.8, PI, -0.15],
		["south-dz0.6", 0.0, 0.6, PI, -0.15],
		["south-dz1.0", 0.0, 1.0, PI, -0.15],
		["south-dx0.6", 0.6, 0.8, PI, -0.15],
		["south-dx1.2", 1.2, 0.8, PI, -0.15],
		["north-dz0.6", 0.0, -0.6, 0.0, -0.15],
	]
	for spec in presses:
		var tag: String = spec[0]
		var dx: float = spec[1]
		var dz: float = spec[2]
		var yaw: float = spec[3]
		var pitch: float = spec[4]
		_stand_look(Vector3(seed.x + dx, 0, seed.z + dz), yaw, pitch)
		await _frames(14)
		var pill: String = game.hud.prompt_text
		var named: ZapTarget = explorer._named_prompt_target()
		print("P556 D32 press %s pill='%s' named=%s target_is_seed=%s" % [
			tag, pill, str(named != null), str(explorer.current_target == seed_target)])
		_check(pill.begins_with("↻") and pill.contains("Turn to the Star Seed") and pill.contains("plant the Star Seed"), "D32 press %s: back to the seed the pill asks to turn first ('%s')" % [tag, pill])
		_check(named == null and explorer.current_target != seed_target and explorer.prompt_target != seed_target,
			"D32 press %s: back to the seed the named target and the seed target do not resolve" % tag)
		await _tap(KEY_E)
		await _frames(18)
		_check(not bool(progress.story.get("star-planted", false)) and not progress.stars.has("grove"),
			"D32 press %s: one press with the back to the seed plants nothing" % tag)

	# 3. The D29 case: facing the seed from the normal stand, the ornament hook
	# under the ray; one ordinary press plants the seed.
	var hook := _hook_near(Vector3(1.65, 1.32, 9.5))
	_check(hook != null, "D32: the Tree Workshop ornament hook is there in front of the Star Tree")
	if hook != null:
		_stand(Vector3(0.9, 0, 12.3), hook.global_position)
		await _frames(26)
		print("P556 D32 d29 pill='%s' hit=%s named_is_seed=%s target_is_seed=%s" % [
			game.hud.prompt_text, str(explorer.aim.get_collider().name) if explorer.aim.get_collider() != null else "none",
			str(explorer._named_prompt_target() == seed_target), str(explorer.current_target == seed_target)])
		_check(game.hud.prompt_text.contains("plant the Star Seed"), "D32 D29: the pill shows at the hook stance ('%s')" % game.hud.prompt_text)
		_check(explorer.aim.get_collider() == hook, "D32 D29: the centre ray meets the ornament hook first")
		_check(explorer._named_prompt_target() == seed_target and explorer.current_target == seed_target,
			"D32 D29: facing the seed with the hook under the ray the plant target resolves")
		await _tap(KEY_E)
		await _frames(24)
		_check(bool(progress.story.get("star-planted", false)) and progress.stars.has("grove"),
			"D32 D29: one ordinary press facing the seed plants it and earns the grove star")
		_check(progress.island_unlocked("falls"), "D32 D29: the plant unlocks the Falls")

	# 4. Falls Starberry: back to it at 2.5 m, a press takes nothing; facing it,
	# one press takes it.
	_unlock_falls_fixture()
	game._travel("falls")
	await _seconds(1.6)
	await _frames(14)
	for i in 120:
		if game.island.id == "falls" and is_instance_valid(game.island.berry):
			break
		await physics_frame
	_ensure_playing()
	await _frames(8)
	var island = game.island
	_check(island.id == "falls", "D32 berry: the guard reached the Falls")
	var berry: Node3D = island.berry if is_instance_valid(island) else null
	var berry_target: ZapTarget = null
	if is_instance_valid(berry):
		for child in berry.get_children():
			if child is ZapTarget:
				berry_target = child
	_check(is_instance_valid(berry) and berry_target != null, "D32 berry: the Starberry and its target exist")
	if not is_instance_valid(berry) or berry_target == null:
		_complete()
		return
	var bp: Vector3 = berry.global_position
	for d in [2.5, 3.2, 4.0]:
		# East of the berry, facing further east (back to the berry), pitch -0.15.
		_stand_look(Vector3(bp.x + d, 0, bp.z), -PI * 0.5, -0.15)
		await _frames(14)
		var pill2: String = game.hud.prompt_text
		var named2: ZapTarget = explorer._named_prompt_target()
		print("P556 D32 berry away d=%.1f pill='%s' named=%s target_is_berry=%s" % [
			d, pill2, str(named2 != null), str(explorer.current_target == berry_target)])
		_check(pill2.begins_with("↻") and pill2.contains("Turn to the Starberry") and pill2.contains("take the Starberry"), "D32 berry away %.1f m: back to the berry the pill asks to turn first ('%s')" % [d, pill2])
		_check(named2 == null and explorer.current_target != berry_target and explorer.prompt_target != berry_target,
			"D32 berry away %.1f m: back to the berry the named target and berry target do not resolve" % d)
		await _tap(KEY_E)
		await _frames(18)
		_check(is_instance_valid(island.berry) and not progress.stars.has("falls"),
			"D32 berry away %.1f m: one press with the back to the berry takes nothing" % d)
	if not is_instance_valid(island.berry) or not is_instance_valid(berry_target):
		_complete()
		return
	bp = berry.global_position
	_stand(Vector3(bp.x + 3.0, 0, bp.z), Vector3(bp.x, bp.y, bp.z))
	await _frames(26)
	print("P556 D32 berry facing pill='%s' named_is_berry=%s target_is_berry=%s" % [
		game.hud.prompt_text, str(explorer._named_prompt_target() == berry_target),
		str(explorer.current_target == berry_target)])
	_check(explorer._named_prompt_target() == berry_target and explorer.current_target == berry_target,
		"D32 berry facing: facing the Starberry the named berry target resolves")
	await _tap(KEY_E)
	await _frames(24)
	_check(not is_instance_valid(island.berry) and progress.stars.has("falls"),
		"D32 berry facing: one ordinary press takes the Starberry and earns the Falls star")
	_complete()
