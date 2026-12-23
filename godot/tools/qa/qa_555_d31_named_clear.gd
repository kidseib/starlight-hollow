# Piece 555 guard (D31), clearing the named target. The named target must
# clear to null the moment the pill clears, the child turns away, the child
# leaves the pill range, or the item is used; no stale target across ticks or
# within one tick.
#   - pill up, facing the seed: prompt_target is the seed;
#   - turn away (pill still up): prompt_target clears to null;
#   - face the seed again: prompt_target returns;
#   - instant move from 2.0 m to 6.0 m (out of the 3.6 m pill range) and a
#     press in the same tick: nothing plants, prompt_target clears;
#   - pill clears after walking out: prompt_target is null;
#   - after the plant the item is used: prompt_target is null and a second
#     press does nothing.
#
#   qa.ps1 -Out build/qa/555/d31 -Scenario tools/qa/qa_555_d31_named_clear.gd
# On fa478df the same-tick stale press plants the seed from 6.0 m and
# prompt_target stays on the seed after the pill clears.
extends "res://tools/qa/qa_base.gd"

const GROVE_SAVE := "{\"arbor\":0,\"bundles\":{\"dust\":0,\"mote\":0,\"petal\":0},\"collected\":[],\"difficulty\":\"auto\",\"discoveries\":[\"meadow-sunbeam-mossy\",\"meadow-teacup\",\"meadow-first-spark\",\"meadow-sunbeam-trail\",\"meadow-sunbeam-root\"],\"ended\":false,\"gates\":[],\"gifts\":{\"dust\":0,\"mote\":0,\"petal\":0},\"grotto\":false,\"hours\":{},\"lantern_ways\":[],\"learning\":{\"letters\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"memory\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"numbers\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"patterns\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"time\":{\"attempts\":0,\"firstTry\":0,\"misses\":0},\"words\":{\"attempts\":0,\"firstTry\":0,\"misses\":0}},\"legacy_bonus\":0,\"orbs\":[],\"pages\":{},\"placed\":[],\"profile\":\"normal\",\"quest_items\":[],\"quests\":[],\"return_lights\":[],\"revision\":26,\"shards\":[],\"solved\":[],\"stars\":[],\"story\":[\"opening-lantern-ask\",\"story-open-told\",\"mossy-home\",\"story-grove-arrive\",\"rescue-grove-letter-s\",\"star-shard\"],\"story_pages\":[],\"upgrades\":[],\"version\":1,\"wishes\":0,\"zone\":\"meadow\"}"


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
	_check(is_instance_valid(star) and star.visible and seed_target != null, "D31: the Star Seed reward and target exist")
	if not is_instance_valid(star) or seed_target == null:
		_allow_early_exit()
		return
	var seed: Vector3 = star.global_position
	var z_near: float = seed.z + 2.0
	var z_far: float = seed.z + 6.0

	# 1. Facing the seed at 2.0 m: pill up, prompt_target is the seed.
	_stand(Vector3(0, 0, z_near), Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(26)
	print("P555 D31 front pill='%s' pt_is_seed=%s target_is_seed=%s" % [game.hud.prompt_text, str(explorer.prompt_target == seed_target), str(explorer.current_target == seed_target)])
	_check(game.hud.prompt_text.contains("plant the Star Seed"), "D31: the plant pill shows at 2.0 m facing the seed")
	_check(explorer.prompt_target == seed_target, "D31: facing the seed prompt_target is the seed")

	# 2. Turn away (pill still up): prompt_target clears to null.
	_stand(Vector3(0, 0, z_near), Vector3(0, game.island._ground_at(0, z_near + 1.2) + 0.02, z_near + 1.2))
	await _frames(26)
	print("P555 D31 away pill='%s' pt_is_seed=%s pt=%s target_is_seed=%s" % [game.hud.prompt_text, str(explorer.prompt_target == seed_target), str(explorer.prompt_target), str(explorer.current_target == seed_target)])
	_check(explorer.prompt_target == null, "D31: turned away from the seed prompt_target clears to null")
	_check(explorer.current_target != seed_target, "D31: turned away the seed target does not resolve")

	# 3. Face the seed again: the named target returns.
	_stand(Vector3(0, 0, z_near), Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(26)
	_check(explorer.prompt_target == seed_target and explorer.current_target == seed_target, "D31: facing the seed again the named target returns")

	# 4. Walk out of range instantly (2.0 m -> 6.0 m, pill range 3.6 m) and
	# press in the same tick: nothing plants, and no stale target survives.
	explorer.global_position = Vector3(0, game.island._ground_at(0, z_far) + 0.05, z_far)
	explorer.velocity = Vector3.ZERO
	_key(KEY_E, true)
	await physics_frame
	var stale_named: ZapTarget = explorer._named_prompt_target()
	await _frames(8)
	await physics_frame
	_key(KEY_E, false)
	await _frames(6)
	print("P555 D31 stale stale_named=%s pt=%s planted=%s stars=%s pill='%s'" % [
		str(stale_named), str(explorer.prompt_target), str(progress.story.get("star-planted", false)),
		str(progress.stars.get("grove", false)), game.hud.prompt_text])
	_check(stale_named == null, "D31: the tick after leaving range there is no named target")
	_check(not bool(progress.story.get("star-planted", false)), "D31: a press in the same tick after leaving range plants nothing")
	_check(explorer.prompt_target == null, "D31: out of range prompt_target clears to null")
	_check(not progress.stars.has("grove"), "D31: no grove star from the stale press")

	# 5. Out of range and waiting: the pill is gone, nothing is stored.
	await _frames(10)
	_check(not game.hud.prompt_text.contains("plant the Star Seed"), "D31: out of range the plant pill is gone ('%s')" % game.hud.prompt_text)
	_check(explorer.prompt_target == null, "D31: with the pill gone prompt_target is null")

	# 6. Back in range, plant normally, then check the used item clears at once.
	_stand(Vector3(0, 0, z_near), Vector3(seed.x, seed.y + 1.2, seed.z))
	await _frames(26)
	_check(explorer.prompt_target == seed_target, "D31: back in range facing the seed prompt_target is the seed again")
	await _tap(KEY_E)
	await _frames(24)
	print("P555 D31 used planted=%s pt=%s named=%s" % [str(progress.story.get("star-planted", false)), str(explorer.prompt_target), str(explorer._named_prompt_target())])
	_check(bool(progress.story.get("star-planted", false)), "D31: one ordinary press plants the seed")
	_check(explorer.prompt_target == null, "D31: after the plant prompt_target clears to null")
	await _tap(KEY_E)
	await _frames(18)
	_check(progress.stars is Dictionary and bool(progress.stars.get("grove", false)), "D31: the used seed leaves the grove star in place and a second press changes nothing")
	_complete()
