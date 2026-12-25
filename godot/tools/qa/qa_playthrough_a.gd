# Playthrough A: a fresh player follows the intended adventure using normal
# movement, look, jump and zap input. Starts from a clean isolated save.
extends "res://tools/qa/qa_base.gd"

## 591: generous, named cap for the handoff from the skipped cold open to
## control: 1800 physics frames (30 s at 60 Hz). The measured handoff is about
## 1 s (the covered warm-up); the cap only guards a broken handoff.
const CONTROL_WAIT_FRAMES := 1800


func _ground_at(x: float, z: float) -> Vector3:
	return Vector3(x, game.world.height_at(x, z), z)


func _scenario() -> void:
	await _tap(KEY_ENTER)
	# 591: a player presses Enter to skip the cold open and then waits for
	# control; the game runs its covered warm-up before the explorer becomes
	# active. The old 10-frame snapshot read the game before that handoff
	# (qa_591_start_control records the snapshot and the real handoff). Poll for
	# the state the game really reaches: cinematic ended and explorer active,
	# capped at CONTROL_WAIT_FRAMES = 1800 physics frames (30 s at 60 Hz).
	var waited_frames := 0
	var wait_started := Time.get_ticks_msec()
	while waited_frames < CONTROL_WAIT_FRAMES:
		await physics_frame
		waited_frames += 1
		if not (is_instance_valid(game.cinematic) and game.cinematic.playing) and explorer.active:
			break
	var waited_ms := Time.get_ticks_msec() - wait_started
	print("P591 start enter_to_control_frames=%d waited_ms=%d cap_frames=%d active=%s mouse_mode=%d cinematic_playing=%s entered=%s" % [
		waited_frames, waited_ms, CONTROL_WAIT_FRAMES, str(explorer.active),
		int(Input.mouse_mode), str(is_instance_valid(game.cinematic) and game.cinematic.playing),
		str(game.entered),
	])
	_note("spawn at %s facing %.2f" % [explorer.global_position, explorer.rotation.y])
	_check(explorer.active, "Explorer becomes active after the opening cinematic")
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
		_mouse_move(1.0, 0.0)
		_check(explorer.touch_mode, "Simulated touch look is active in the headless input run")
	elif OS.get_environment("STARLIGHT_QA_FORCE_VISIBLE_MOUSE") == "1":
		# A background native window can still report CAPTURED even when it is
		# asked for a visible mouse. The forced run is valid when Explorer has
		# switched to the injected look chain, which is what this measures.
		_check(explorer.qa_look_input, "Forced-unfocused look uses the injected input chain")
	else:
		_check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "Mouse is captured for looking")
		# 591: prove the captured pointer really turns the view. The first motion
		# after a capture is the pointer jump (dropped by piece 520's grace); the
		# second is an ordinary look through the real captured-pointer path.
		var yaw_before: float = explorer.rotation.y
		_mouse_move(360.0, -40.0)
		await _frames(4)
		_mouse_move(140.0, 0.0)
		await _frames(8)
		var yaw_delta := absf(wrapf(explorer.rotation.y - yaw_before, -PI, PI))
		print("P591 look yaw_before=%.4f yaw_after=%.4f yaw_delta=%.4f px=140 mouse_mode=%d" % [
			yaw_before, explorer.rotation.y, yaw_delta, int(Input.mouse_mode),
		])
		_check(yaw_delta > 0.05, "A real mouse motion turns the view at first control (yaw delta %.4f rad)" % yaw_delta)
	_capture("A00-spawn")

	# Walk with real W input toward the tangled vines.
	var tangle := _ground_at(-7.8, 15.2)
	var arrived := await _walk_to(tangle, 3.0, 40.0)
	_check(arrived, "Walked from the spawn to Mossy's tangled vines")
	_note("at vines: %s" % explorer.global_position)
	_capture("A01-vines")

	# Switch to the Leafwhisk and hold zap to tickle the vines free.
	_key(KEY_Q, true)
	await _frames(2)
	_key(KEY_Q, false)
	await _frames(3)
	_check(explorer.using_whisk, "Q switches to the Leafwhisk")
	# 419: a whisk hold only fills on the nearest vine within 5.8 m of the
	# camera. One 5 s hold from a single stand cleared one vine and left the
	# other two out of reach (docs/qa/256-route-failures.md), so rescue_ready
	# stayed false. Walk to each remaining vine while holding, as a child does;
	# the reach, the rate and the check are unchanged.
	_key(KEY_E, true)
	for attempt in 6:
		if game.opening.tangles.is_empty():
			break
		var next: Node3D = null
		var nearest := INF
		for vine: Node3D in game.opening.tangles:
			if not is_instance_valid(vine):
				continue
			var away := vine.global_position.distance_to(explorer.global_position)
			if away < nearest:
				nearest = away
				next = vine
		if next == null:
			break
		await _walk_to(next.global_position, 1.2, 8.0)
		await _frames(90)
	_key(KEY_E, false)
	await _frames(10)
	_check(game.opening.rescue_ready, "Holding the Leafwhisk near the vines frees Mossy Puff")
	_note("rescue_ready=%s tangles=%d" % [game.opening.rescue_ready, game.opening.tangles.size()])
	_capture("A02-rescued")

	# Zap Mossy Puff to wake the first sunbeam.
	# 589: piece 509 puts the Leafwhisk away when the rescue ends; tap Q only if
	# some build leaves it in hand (588 fixed the same stale tap in the routes).
	_check(not explorer.using_whisk, "The Leafwhisk is put away when the rescue ends")
	if explorer.using_whisk:
		await _tap(KEY_Q)
	# Freeing the vines sends Mossy home, so aim at the creature, not the
	# marker node that stays behind at the old beam point.
	await _frames(150)
	var mossy: Vector3 = game.mossy_creature.global_position + Vector3.UP * 0.68
	await _walk_to(mossy, 3.4, 30.0)
	await _turn_to(mossy, 0.06)
	await _pitch_to(mossy)
	for attempt in 5:
		_key(KEY_E, true)
		await _frames(3)
		_key(KEY_E, false)
		await _frames(20)
		if game.progress.discoveries.has("meadow-sunbeam-mossy"):
			break
		mossy = game.mossy_creature.global_position + Vector3.UP * 0.68
		await _walk_to(mossy, 2.6, 8.0)
		await _turn_to(mossy, 0.04)
		await _pitch_to(mossy)
	_check(game.progress.discoveries.has("meadow-sunbeam-mossy"), "Zapping Mossy Puff wakes the first sunbeam")
	_note("sunbeams=%d" % game.progress.sunbeam_count())
	_capture("A03-first-beam")

	# Jump into the floating sunbeam.
	var trail := _ground_at(5.6, 13.2)
	await _walk_to(trail, 1.4, 40.0)
	await _turn_to(trail, 0.1)
	for attempt in 6:
		await _jump()
		await _frames(30)
		if game.progress.discoveries.has("meadow-sunbeam-trail"):
			break
		await _walk_to(trail, 0.9, 6.0)
	_check(game.progress.discoveries.has("meadow-sunbeam-trail"), "Jumping into the floating sunbeam catches it")
	_note("sunbeams=%d" % game.progress.sunbeam_count())
	_capture("A04-second-beam")

	# Look up and zap the golden bud in the Star Tree.
	var bud := _ground_at(0.0, 4.0)
	await _walk_to(bud + Vector3(0, 0, 5.0), 1.6, 40.0)
	var beam: Node3D = game.opening.beams.get("meadow-sunbeam-root")
	var bud_point: Vector3 = beam.global_position if is_instance_valid(beam) else bud + Vector3.UP * 6.2
	_note("golden bud at %s" % bud_point)
	for attempt in 5:
		await _turn_to(bud_point, 0.04)
		await _pitch_to(bud_point)
		print("BUD try %d pos=%s dist=%.2f pitch=%.2f collider=%s" % [attempt,
			explorer.global_position, explorer.camera.global_position.distance_to(bud_point),
			explorer.camera.rotation.x, str(explorer.aim.get_collider())])
		_key(KEY_E, true)
		await _frames(3)
		_key(KEY_E, false)
		await _frames(20)
		if game.progress.discoveries.has("meadow-sunbeam-root"):
			break
	_check(game.progress.discoveries.has("meadow-sunbeam-root"), "Looking up and zapping the golden bud wakes the third sunbeam")
	_check(game.progress.opening_ready(), "Three sunbeams complete the opening")
	_note("sunbeams=%d opening_ready=%s" % [game.progress.sunbeam_count(), game.progress.opening_ready()])
	_capture("A05-opening-done")

	await _exercise_meadow_practice()

	# Travel through the Grove arch with normal walking.
	var arch: Node3D = null
	for portal in game.island.portals:
		if String(portal.get_meta("destination", "")) == "grove":
			arch = portal
	if arch == null:
		_check(false, "Meadow has an open arch to the grove")
		_complete()
		return
	await _walk_to(arch.global_position, 1.6, 60.0, func() -> bool: return game.island.id != "meadow")
	await _frames(120)
	_check(game.island.id == "grove", "Walking into the grove arch travels to Letterleaf Grove")
	_capture("A07-grove")
	_note("island=%s position=%s" % [game.island.id, explorer.global_position])
	if game.island.id == "grove":
		await _finish_chapter()
	# 591: this older probe predates the completion stamp (piece 401).
	_complete()


func _exercise_meadow_practice() -> void:
	# Solve the meadow shape station with real zaps.
	await _frames(20)
	var lesson: ShapeLesson = game.station.lesson
	var right: int = lesson.choices.find(lesson.answer)
	var pad: Node3D = game.station.pad_nodes[right]
	await _walk_to(pad.global_position + Vector3(0, 0, 4.2), 1.6, 40.0)
	await _turn_to(pad.global_position, 0.05)
	await _pitch_to(pad.global_position)
	for attempt in 4:
		_key(KEY_E, true)
		await _frames(3)
		_key(KEY_E, false)
		await _frames(20)
		if game.station.solved:
			break
	_check(game.station.solved, "Zapping the right shape solves the meadow lesson")
	_capture("A06-shape-solved")


func _finish_chapter() -> void:
	var quest: IslandQuest = game.island.quest
	var story: GroveStory = game.island.grove_story
	for id: String in ["grove-letter-s", "grove-letter-u", "grove-letter-n"]:
		var entry: Dictionary = story.entries[id]
		if id == "grove-letter-s":
			var point: Vector3 = entry.node.global_position + Vector3.UP * 0.9
			await _walk_to(point + Vector3(0, 0, 3.6), 0.85, 38.0)
			await _tap(KEY_Q)
			await _aim_and_use(point)
			await _tap(KEY_Q)
		else:
			var spring := id == "grove-letter-n"
			var control: Node3D = entry["spring" if spring else "treadle"]
			await _walk_to(control.global_position, 0.30, 38.0)
			if spring:
				await _jump()
				# 419: the old fixed 65-frame wait ended while the player was still
				# in the air in the headless fixed-fps run (the letter was carried
				# at frame 73 after the jump). Wait, bounded, until the game
				# carries the letter; the spring and the check are unchanged.
				for i in 240:
					if quest.carrying == id:
						break
					await physics_frame
		# 423: check every letter, including grove-letter-s, after the branch.
		_check(quest.carrying == id and entry.done, "Rescued and carried " + id)
		if quest.carrying != id:
			return
		if id == "grove-letter-n":
			# Return along the public aisle beside the closed Seed gate.
			await _walk_to(Vector3(5.6, 0, 12), 0.8, 30.0)
			await _walk_to(Vector3(5.6, 0, 20), 0.8, 30.0)
		await _walk_to(quest.target_node.global_position + Vector3(0, 0, 5), 0.9, 38.0)
		await _aim_and_use(quest.target_node.global_position + Vector3.UP * 1.10)
		_check(quest.placed.has(id), "Returned the letter to the Sun Arch")
	_check(quest.complete and story.is_waiting_for_star(), "S-U-N opens the Star Seed glade")
	if not quest.complete:
		return
	await _walk_to(story.star.global_position + Vector3(0, 0, 3.2), 0.8, 38.0)
	await _aim_and_use(story.star.global_position)
	_check(game.progress.story.get("star-shard", false), "Collected the Star Seed")
	for portal: Node3D in game.island.portals:
		if portal.get_meta("destination", "") == "meadow":
			await _walk_to(portal.global_position, 0.7, 55.0, func() -> bool: return game.island.id == "meadow")
			break
	await _frames(25)
	_check(game.island.id == "meadow", "Returned to the Meadow through its normal arch")
	if game.island.id != "meadow" or not is_instance_valid(game.star_reward):
		return
	var reward_point: Vector3 = game.star_reward.global_position + Vector3.UP * 1.25
	await _walk_to(reward_point + Vector3(0, 0, 3.6), 1.0, 38.0)
	await _aim_and_use(reward_point)
	await _frames(125)
	_check(game.progress.story.get("star-planted", false), "The planted Seed restores the Star Tree")
	for portal: Node3D in game.island.portals:
		if portal.get_meta("destination", "") == "falls":
			_check(not portal.get_meta("locked", true), "The adventure opens Tallybrook Falls")
	_capture("A08-return-of-light")


func _aim_and_use(point: Vector3) -> void:
	# 591: since 491 the third-person shot travels along the chase camera's
	# centre ray, not the old head ray. Aim the shot the way the game aims it,
	# then let the chase boom snap before the real use press (the Cove shell-two
	# pickup missed with the old head-ray aim; cove-shell-one happened to land).
	_aim_shot_at(point)
	await _frames(3)
	await _tap(KEY_E)
	await _frames(16)


# DisplayServerHeadless cannot capture a pointer. Inject the shipping touch
# look and use controls for this additional run; graphical A still uses mouse.
func _mouse_move(dx: float, dy: float) -> void:
	if DisplayServer.get_name() != "headless":
		super._mouse_move(dx, dy)
		return
	var point := root.get_visible_rect().size * Vector2(0.6, 0.33)
	_touch_for_test(10, point, true)
	var event := InputEventScreenDrag.new()
	event.index = 10
	event.position = point
	event.relative = Vector2(dx, dy) * (0.0027 / 0.005)
	root.push_input(event, true)
	_touch_for_test(10, point, false)


func _key(code: Key, pressed: bool) -> void:
	if code == KEY_E and DisplayServer.get_name() == "headless":
		_touch_for_test(11, explorer.controls().zap, pressed)
	else:
		super._key(code, pressed)


func _touch_for_test(index: int, point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = pressed
	root.push_input(event, true)
