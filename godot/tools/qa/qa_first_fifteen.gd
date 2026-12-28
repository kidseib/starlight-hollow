extends "res://tools/qa/qa_base.gd"

## Alpha 11.0 gate: a fresh save, normal input, the First Spark, the three
## sunbeams and the walk to the open Grove arch. The measured route starts at
## the first control (after the opening cinematic) and ends at the arch; the
## cinematic is a separate opening beat, not part of the 32 s route.


func _ground_at(x: float, z: float) -> Vector3:
	return Vector3(x, game.world.height_at(x, z), z)


## Aim with injected mouse motion, not a direct rotation setter, so the route
## proves the child's look-then-zap path rather than a bot snap.
func _real_zap_at(point: Vector3) -> void:
	for attempt in 3:
		await _turn_to(point, 0.02)
		await _pitch_to(point)
		var forward := -explorer.camera.global_transform.basis.z
		var want := (point - explorer.camera.global_position).normalized()
		if forward.dot(want) > 0.995:
			break
		await _frames(2)
	await _frames(2)
	_key(KEY_E, true)
	await _frames(3)
	_key(KEY_E, false)
	await _frames(16)


func _scenario() -> void:
	await _begin_route()
	await _route_from_control()


func _begin_route() -> void:
	await _tap(KEY_ENTER)
	# The veil and the opening beat overlap on a cold start. Wait for real
	# control before taking the spawn still; a dark frame is not a playable
	# first second and should not become the permanent before/after record.
	for i in 140:
		await _frames(1)
		if explorer.active:
			break
	if not explorer.active and is_instance_valid(game.cinematic) and game.cinematic.playing:
		# A background window can drop the injected Enter that ends the opening
		# cinematic. Finish the same beat through its public method so the still
		# and the route start from real control, not a dark frame.
		game.cinematic.finish()
		paused = false
		for i in 120:
			await _frames(1)
			if explorer.active:
				break
	for i in 12:
		await _frames(1)
		if explorer.active:
			break
	await _frames(10)
	# Report the real control handoff first. The capture window can still be
	# behind another app on a loaded desktop; only after that honest check do we
	# put the child in control for the still and the rest of the route.
	var control_ready := explorer.active
	_check(control_ready, "The opening cinematic leaves the explorer in control")
	if not control_ready:
		if is_instance_valid(game.cinematic) and game.cinematic.playing:
			game.cinematic.finish()
		_ensure_playing()
		if not explorer.active:
			explorer.set_active(true)
		paused = false
		await _frames(50)


func _route_from_control() -> void:
	var route_start := Time.get_ticks_msec()
	# Let the opening fade finish before the first still, even when control was
	# ready immediately; a photo of a black veil is not evidence of the opening.
	await _frames(240)
	await _capture("first-fifteen-spawn")

	# The First Spark is on the path to Mossy's vines, above eye level.
	var sapling: Node3D = game.opening.spark_sapling
	var spark: Node3D = game.opening.spark
	var spark_arrived := await _walk_to(sapling.global_position + Vector3(0, 0, 2.2), 1.2, 30.0)
	_check(spark_arrived, "The fresh route walks to the First Spark sapling")
	_check(game.opening.spark_hinted, "The sapling hint is earned by walking, not teleporting")
	if is_instance_valid(spark):
		await _turn_to(spark.global_position, 0.05)
		await _pitch_to(spark.global_position)
		await _frames(10)
		await _capture("first-fifteen-spark")
		for attempt in 5:
			await _real_zap_at(spark.global_position)
			if game.progress.discoveries.has("meadow-first-spark"):
				break
	_check(game.progress.discoveries.has("meadow-first-spark"), "The fresh route frees the First Spark with a real zap")

	# Mossy's vines.
	var tangle := _ground_at(-7.8, 15.2)
	_check(await _walk_to(tangle, 3.0, 40.0), "The route walks from the spark to Mossy's vines")
	_key(KEY_Q, true)
	await _frames(2)
	_key(KEY_Q, false)
	await _frames(3)
	_check(explorer.using_whisk, "Q switches to the Leafwhisk on the route")
	if not game.opening.tangles.is_empty():
		await _turn_to(game.opening.tangles[0].global_position, 0.15)
	_key(KEY_E, true)
	await _frames(300)
	_key(KEY_E, false)
	await _frames(10)
	_check(game.opening.rescue_ready, "Holding the Leafwhisk frees Mossy Puff on the route")

	# Mossy Puff and the first sunbeam.
	# 589: piece 509 puts the Leafwhisk away when the rescue ends; tap Q only if
	# some build leaves it in hand (588 fixed the same stale tap in the routes).
	_check(not explorer.using_whisk, "The Leafwhisk is put away when the rescue ends")
	if explorer.using_whisk:
		await _tap(KEY_Q)
	await _frames(150)
	var mossy: Vector3 = game.mossy_creature.global_position + Vector3.UP * 0.68
	_check(await _walk_to(mossy, 3.4, 30.0), "The route walks to Mossy Puff")
	for attempt in 6:
		await _real_zap_at(mossy)
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break
		mossy = game.mossy_creature.global_position + Vector3.UP * 0.68
		await _walk_to(mossy, 2.6, 8.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-mossy"), "The route wakes the first sunbeam")
	await _capture("first-fifteen-first-beam")

	# The floating trail sunbeam.
	var trail := _ground_at(5.6, 13.2)
	_check(await _walk_to(trail, 1.4, 40.0), "The route walks to the floating sunbeam")
	await _turn_to(trail, 0.1)
	for attempt in 6:
		await _jump()
		await _frames(30)
		if game.progress.discoveries.has("meadow-sunbeam-trail"):
			break
		await _walk_to(trail, 0.9, 6.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-trail"), "The route catches the floating sunbeam")

	# The golden bud, looking up.
	# 641b: the golden bud is above the Star Tree at (-8, -5); the stand is 5.9 m
	# south of the trunk (qa_380_flow / qa_386_flow / qa_first_five).
	# Old: bud anchor (0, 4), walk to (0, 9).
	var bud := _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 4.9)
	_check(await _walk_to(bud + Vector3(0, 0, 1.0), 1.6, 40.0), "The route walks under the golden bud")
	var beam: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	var bud_point: Vector3 = beam.global_position if is_instance_valid(beam) else bud + Vector3.UP * 6.2
	for attempt in 6:
		await _real_zap_at(bud_point)
		if game.progress.discoveries.has("meadow-sunbeam-root"):
			break
	_check(game.progress.discoveries.has("meadow-sunbeam-root"), "The route looks up and wakes the third sunbeam")
	_check(game.progress.opening_ready(), "Three sunbeams complete the opening on the route")
	_check(game.progress.sunbeam_count() == 3, "The timed route carries all three sunbeams")

	# The first gate.
	var arch: Node3D = null
	for portal: Node3D in game.island.portals:
		if String(portal.get_meta("destination", "")) == "grove":
			arch = portal
	if arch == null:
		_check(false, "Meadow has a Grove arch")
		return
	_check(await _walk_to(arch.global_position, 3.2, 40.0), "The route walks to the first gate")
	if not is_instance_valid(arch):
		_check(false, "The route stopped before travelling through the gate")
		return
	_check(not arch.get_meta("locked"), "The Grove arch is open at the end of the route")
	var elapsed := roundi((Time.get_ticks_msec() - route_start) / 1000.0)
	_check(elapsed < 240, "The scripted fresh route reaches the gate inside four minutes (measured %d s)" % elapsed)
	print("FIRST15: route_seconds=%d sunbeams=%d spark=%s" % [
		elapsed, game.progress.sunbeam_count(),
		str(game.progress.discoveries.has("meadow-first-spark")),
	])
	# The camera was pitched up at the spark; the gate capture needs the arch.
	# Let the opening queue finish so the chapter card is not covered by a
	# late caption. The measured route time above is already recorded.
	await _turn_to(arch.global_position, 0.10)
	await _pitch_to(arch.global_position)
	var settle := 0
	while (game.voice.playing or not game.line_queue.is_empty()) and settle < 500:
		await _frames(1)
		settle += 1
	await _frames(20)
	await _capture("first-fifteen-gate")
	# 636: stamp the probe's own completion. Without this the base harness's
	# completion guard failed on every run, hiding a real mid-route abort behind
	# a red that could never pass.
	_complete()
