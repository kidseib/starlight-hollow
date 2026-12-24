# Piece 579 guard (item 1, aiming on quest objects):
#   1. Mossy Puff, once the vines are free: the pill is `Click  zap Mossy Puff`
#      and the named target is Puff's target. A click 18 degrees to Puff's side
#      (the centre ray hits the ground beside him, the reticle is not on him)
#      still lands on the Click pill, and the reticle reads clear. Back turned,
#      the pill asks to turn and the named target does not resolve; a press does
#      not zap him.
#   2. The Star Seed in the sky: the reticle is 12 degrees above the seed so the
#      centre ray hits nothing, but the pill still says Click (named rules pass:
#      reach, child 60 degrees, camera 30 degrees, clear line of sight). The aim
#      must resolve to the seed and the reticle read clear, and one press plants.
#   3. With a solid slab between the camera and the seed the pill says
#      `Find a clear view of the Star Seed`, the named target is null and a
#      press plants nothing: the named rules stay truthful.
#
#   qa.ps1 -Out build/qa/579/aim -Scenario tools/qa/qa_579_aim_quest_objects.gd
extends "res://tools/qa/qa_base.gd"

var _puff_zaps := [0]


func _clear_pending() -> void:
	explorer.pending_zap = false
	explorer.zap_buffer = 0.0


func _place_at(at: Vector3, yaw: float, pitch: float) -> void:
	_clear_pending()
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer.rotation.y = yaw
	explorer.look_pitch = pitch
	explorer._apply_view()
	explorer._chase_started = false


func _stand(at: Vector3, look: Vector3) -> void:
	_clear_pending()
	explorer.global_position = Vector3(at.x, game.island._ground_at(at.x, at.z) + 0.05, at.z)
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.using_whisk = false
	explorer._apply_view()
	explorer._chase_started = false
	_aim_shot_at(look)


## Wait out the one-time control hint (it shares the pill band) so a still shows
## the Click pill, not the hint.
func _wait_hint() -> void:
	for i in 700:
		if game.hud.hint_text.is_empty():
			return
		await _frames(1)


func _tap_zap() -> void:
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(12)


func _cname(col: Object) -> String:
	if col == null:
		return "none"
	if col is Node:
		return str(col.name)
	return str(col)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	_clear_pending()
	var progress = game.progress
	var hud = game.hud
	var opener = game.opening
	var opener_ok: bool = is_instance_valid(opener) and is_instance_valid(game.puff_target) \
			and is_instance_valid(game.mossy_creature)
	_check(opener_ok, "aim579: the fresh Meadow has the opening, Mossy Puff and his target")
	if not opener_ok:
		_complete()
		return
	# --- 1. Mossy Puff, real post-rescue state (the way _on_rescue_cleared sets it).
	game.island.fun_pass.set_process(false)
	game.mossy_at_home = true
	game.mossy_creature.place(game.mossy_home)
	game.puff_target.zapped.connect(func() -> void: _puff_zaps[0] += 1)
	opener.rescue_ready = true
	opener._update_marker()
	game._on_rescue_cleared()
	await _frames(14)
	_clear_pending()
	var home: Vector3 = game.mossy_creature.global_position
	# West of Puff's home: 3.2 m away and clear of the floating trail sunbeam at
	# (5.6, 13.2), which the opening collects for free if the child stands on it.
	var spot := Vector3(home.x - 3.2, 0.0, home.z)
	# 1a. Reticle on Puff.
	_stand(spot, home + Vector3(0, 0.8, 0))
	await _frames(16)
	var puff_front: String = hud.prompt_text
	print("P579 puff front pill='%s' named=%s ray=%s reticle=%s" % [puff_front, str(explorer._named_prompt_target() == game.puff_target), _cname(explorer.aim.get_collider()), hud.third_reticle_state()])
	_check(puff_front.begins_with("Click") and puff_front.contains("zap Mossy Puff"), "aim579 puff front: the pill names the click ('%s')" % puff_front)
	_check(explorer._named_prompt_target() == game.puff_target, "aim579 puff front: the named target resolves to Puff")
	_check(hud.third_reticle_state() == "clear", "aim579 puff front: the reticle reads clear under the Click pill (%s)" % hud.third_reticle_state())
	# 1b. Back to Puff, still alive: the pill asks to turn and the named target does not resolve.
	_place_at(spot, PI * 0.5, -0.10)
	await _frames(26)
	var puff_back: String = hud.prompt_text
	var back_zaps: int = _puff_zaps[0]
	print("P579 puff back pill='%s' named=%s" % [puff_back, str(explorer._named_prompt_target() != null)])
	_check(puff_back.begins_with("↻") and puff_back.contains("Turn to Mossy Puff") and puff_back.contains("then Click: zap Mossy Puff"), "aim579 puff back: back to Puff the pill asks to turn first ('%s')" % puff_back)
	_check(explorer._named_prompt_target() == null, "aim579 puff back: the named target does not resolve with Puff behind the child")
	await _tap_zap()
	_check(_puff_zaps[0] == back_zaps, "aim579 puff back: a press with the back to Puff zaps nothing")
	# 1c. Reticle high above Puff from 5 m (18 degrees off his body from the camera,
	# inside the 30 degree camera rule and well inside the 60 degree child rule):
	# the centre ray and the old head-line cone both fly over his box.
	var side_spot := Vector3(home.x - 5.0, 0.0, home.z)
	_stand(side_spot, home + Vector3(0, 3.6, 0))
	await _frames(16)
	var puff_side: String = hud.prompt_text
	var side_block: bool = explorer.aim_blocked
	var side_reticle: String = hud.third_reticle_state()
	print("P579 puff side pill='%s' named=%s ray=%s blocked=%s reticle=%s target_is_puff=%s" % [puff_side, str(explorer._named_prompt_target() == game.puff_target), _cname(explorer.aim.get_collider()), str(side_block), side_reticle, str(explorer.current_target == game.puff_target)])
	_check(puff_side.begins_with("Click") and puff_side.contains("zap Mossy Puff"), "aim579 puff side: just above Puff the pill still says Click ('%s')" % puff_side)
	_check(explorer.aim.get_collider() != game.puff_target, "aim579 puff side: the centre ray does not touch Puff's box (ray=%s)" % _cname(explorer.aim.get_collider()))
	_check(explorer.current_target == game.puff_target and not explorer.aim_blocked and side_reticle == "clear", "aim579 puff side: the named target wins the aim and the reticle reads clear (target=%s blocked=%s reticle=%s)" % [str(explorer.current_target == game.puff_target), str(explorer.aim_blocked), side_reticle])
	await _wait_hint()
	await _capture("579-puff-near-miss")
	await _tap_zap()
	print("P579 puff side press zaps=%d" % _puff_zaps[0])
	_check(_puff_zaps[0] == 1 and progress.discoveries.has("meadow-sunbeam-mossy"), "aim579 puff side: one press just above Puff zaps him (zaps=%d)" % _puff_zaps[0])
	# --- 2. Star Seed: the reticle is in the sky above the seed.
	# The two Meadow finds near the path are already found (as in the 571 fixture),
	# so their find prompt does not take the pill band at the Star Tree.
	progress.discoveries["meadow-teacup"] = true
	progress.discoveries["meadow-first-spark"] = true
	progress.story["star-shard"] = true
	game._update_star_reward()
	await _frames(12)
	var star: Node3D = game.star_reward
	var seed_target: ZapTarget = game.star_target
	var seed_ok: bool = is_instance_valid(star) and star.visible and is_instance_valid(seed_target)
	_check(seed_ok, "aim579 seed: the Star Seed reward and its target show once the shard is carried")
	if not seed_ok:
		_complete()
		return
	var seed: Vector3 = star.global_position
	var seed_spot := Vector3(seed.x, 0.0, seed.z + 2.6)
	_place_at(seed_spot, 0.0, 0.12)
	await _frames(26)
	# 3. Truthful block: a solid slab between the camera and the seed.
	var slab := StaticBody3D.new()
	slab.name = "Aim579Slab"
	slab.collision_layer = 1
	slab.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 7.0, 0.4)
	shape.shape = box
	slab.add_child(shape)
	game.add_child(slab)
	var cam_at: Vector3 = explorer.camera.global_position
	# Between the child and the seed, so the chase camera (behind the child) does
	# not pull in front of it.
	slab.global_position = Vector3(seed.x, seed.y + 2.0, seed.z + 1.3)
	await _frames(26)
	var space := explorer.get_world_3d().direct_space_state
	var los_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(cam_at, seed_target.global_position, 3, [explorer.get_rid()]))
	print("P579 slab cam=%s slab=%s seed_target=%s los_hit=%s" % [str(cam_at.round()), str(slab.global_position.round()), str(seed_target.global_position.round()), _cname(los_hit.get("collider", null))])
	print("P579 slab block='%s' los=%s paused=%s frames_since=%d pos=%s mossy=%s active=%s pill='%s'" % [explorer.named_click_block(seed_target, star.position, 3.6), str(explorer._named_line_of_sight(seed_target)), str(game.get_tree().paused), Engine.get_process_frames() - explorer.prompt_target_frame, str(explorer.global_position.round()), str(game.mossy_creature.global_position.round()), str(explorer.active), hud.prompt_text])
	var seed_blocked_pill: String = hud.prompt_text
	var seed_blocked_named = explorer._named_prompt_target()
	print("P579 seed slab pill='%s' named=%s ray=%s blocked=%s press_zaps=%s" % [seed_blocked_pill, str(seed_blocked_named == seed_target), _cname(explorer.aim.get_collider()), str(explorer.aim_blocked), str(progress.story.get("star-planted", false))])
	_check(seed_blocked_pill.begins_with("↻") and seed_blocked_pill.contains("Find a clear view of the Star Seed"), "aim579 seed slab: a solid slab turns the pill into Find a clear view ('%s')" % seed_blocked_pill)
	_check(seed_blocked_named == null, "aim579 seed slab: the named target does not resolve through the slab")
	await _tap_zap()
	_check(not bool(progress.story.get("star-planted", false)) and explorer._named_prompt_target() == null, "aim579 seed slab: a press through the slab plants nothing")
	# The 545 press window keeps an off-target press for 0.30 s; drop it so it
	# cannot fire at the seed when the slab is removed.
	_clear_pending()
	await _seconds(0.5)
	slab.queue_free()
	await _frames(26)
	# 2. Open sky above the seed.
	var sky_ray = explorer.aim.get_collider()
	var seed_sky: String = hud.prompt_text
	var sky_reticle: String = hud.third_reticle_state()
	print("P579 seed sky pill='%s' named=%s ray=%s target_is_seed=%s reticle=%s" % [seed_sky, str(explorer._named_prompt_target() == seed_target), _cname(sky_ray), str(explorer.current_target == seed_target), sky_reticle])
	_check(seed_sky.begins_with("Click") and seed_sky.contains("plant the Star Seed"), "aim579 seed sky: 12 degrees above the seed the pill still says Click ('%s')" % seed_sky)
	_check(sky_ray != seed_target, "aim579 seed sky: the centre ray does not touch the seed (ray=%s)" % _cname(sky_ray))
	_check(explorer.current_target == seed_target and not explorer.aim_blocked, "aim579 seed sky: the named target wins the aim with the ray in the sky (target_is_seed=%s blocked=%s)" % [str(explorer.current_target == seed_target), str(explorer.aim_blocked)])
	_check(sky_reticle == "clear", "aim579 seed sky: the reticle reads clear under the Click pill (%s)" % sky_reticle)
	await _wait_hint()
	await _capture("579-seed-sky")
	await _tap_zap()
	print("P579 seed sky press planted=%s" % str(progress.story.get("star-planted", false)))
	_check(bool(progress.story.get("star-planted", false)), "aim579 seed sky: one press with the ray in the sky plants the seed")
	_complete()
