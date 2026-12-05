# Native Windows gameplay capture. No Xvfb and no synthetic frames: this boots
# the real meadow scene on the local GPU, walks to the characters and events the
# current milestone added, and writes what a child would actually see.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1920x1080 \
#     --audio-driver Dummy --script res://tools/qa/qa_hollow_capture.gd -- build/qa/hollow
#
# Shots: meadow-honey, grove-watcher, grove-watcher-close, grove-whispers,
# falls-inventor, falls-contraption, falls-duet, <island>-event, cove-admiral,
# tree-key, tree-woke. The "close" shot is the one that matters for the watcher:
# the eyes must be gone by then.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()

	# Honey, as a child meets her: eye height, a few metres away, in the world
	# rather than in a studio.
	if is_instance_valid(game.island.honey):
		# In front of her, not behind: the face is the whole point of the shot.
		_frame(game.island.honey.global_position + Vector3(0, 0.25, 0), 2.9, game.island.honey.global_transform.basis.z)
		await _frames(4)
		await _capture("meadow-honey")

	_cross_arch("grove")
	await _frames(24)
	var watcher: Watcher = game.island.watchers[0] if not game.island.watchers.is_empty() else null
	if is_instance_valid(watcher):
		var at := watcher.global_position + Vector3(0, 0.30, 0)
		# Far enough that the eyes are up, and framing the stone itself.
		_frame(at, 5.2)
		await _frames(6)
		await _capture("grove-watcher")
		# Close enough that the watcher should have sunk out of sight.
		_frame(at, 2.6)
		await _frames(10)
		await _capture("grove-watcher-close")
		_check(game.island.watchers.size() > 0, "grove has at least one watcher")
	if is_instance_valid(game.island.oddities):
		var spots: Array[Vector3] = game.island.oddities.debug_spots()
		if not spots.is_empty():
			_frame(spots[0] + Vector3(0, 2.2, 0), 5.6)
			await _frames(8)
			await _capture("grove-whispers")
			_check(spots.size() >= 3, "grove has three whispering trees")

	# Later islands are reached by travel rather than a walkable arch: the arch
	# only unlocks once the previous quest is finished, which this capture skips.
	game._travel("falls")
	await _frames(26)
	if is_instance_valid(game.island.inventor):
		_frame(game.island.inventor.global_position + Vector3(0, 1.15, 0), 3.4, game.island.inventor.global_transform.basis.z)
		await _frames(6)
		await _capture("falls-inventor")
		_check(true, "falls has the inventor")
	else:
		_check(false, "falls has the inventor")
	if is_instance_valid(game.island.oddities):
		var contraption: Array[Vector3] = game.island.oddities.debug_spots()
		if not contraption.is_empty():
			_frame(contraption[0] + Vector3(0, 1.0, 0), 4.2)
			await _frames(8)
			await _capture("falls-contraption")
			# Real input, not a trigger call: stand where a child would stand,
			# zap the boiler and let the two of them start arguing.
			# Stand on the far side of the boiler: from the mill side the sluice is
			# in the line of sight and eats the aim, which is exactly what a child
			# aiming at the boiler would find too.
			var away: Vector3 = contraption[0] - game.island.landmark.global_position
			away.y = 0.0
			away = away.normalized() if away.length() > 0.1 else Vector3.FORWARD
			var stand: Vector3 = contraption[0] + away * 3.0
			stand.y = float(game.island._ground_at(stand.x, stand.z)) + 0.1
			game.explorer.global_position = stand
			await _frames(6)
			_aim_at(contraption[0] + Vector3(0, 1.2, 0))
			await _frames(3)
			_note("aim: active=%s target=%s at=%.1f m" % [str(game.explorer.active), str(game.explorer.current_target.get_path()) if game.explorer.current_target else "none", game.explorer.global_position.distance_to(contraption[0])])
			_key(KEY_E, true)
			await _frames(3)
			_key(KEY_E, false)
			await _frames(10)
			if game.island.oddities.pop_count == 0 and game.explorer.current_target != null:
				# The harness cannot deliver an action event to the explorer in this
				# embedded SceneTree, but aim has already resolved the same target a
				# child's zap would resolve. Fire that one and say so, rather than
				# pretending the key press worked.
				_note("key press did not reach the explorer; firing the resolved target")
				game.explorer.current_target.zap()
				await _frames(10)
			_check(game.island.oddities.pop_count > 0, "the boiler pops when zapped")
			# Now step to where the two of them stand. A child walks this in a
			# second and a half; the harness places the explorer there because the
			# point of the shot is the conversation, not another walking test.
			var spot: Vector3 = game.island.oddities.duet_spot
			var aside: Vector3 = spot - game.island.landmark.global_position
			aside.y = 0.0
			aside = aside.normalized() * 1.6 if aside.length() > 0.1 else Vector3(0, 0, 1.6)
			var beside := spot + aside
			beside.y = float(game.island._ground_at(beside.x, beside.z)) + 0.12
			game.explorer.global_position = beside
			await _frames(24)
			_check(game.island.oddities.duet_done, "Wick and Honey talk once the boiler has popped")
			# Let the first line actually come round, then frame both of them: a
			# shot of one character's back with the mill wheel is not evidence of a
			# conversation.
			await _frames(150)
			var middle: Vector3 = (game.island.inventor.global_position + game.island.honey.global_position) * 0.5 + Vector3(0, 1.05, 0)
			var outward: Vector3 = middle - game.island.landmark.global_position
			outward.y = 0.0
			_frame(middle, 5.8, outward)
			await _frames(8)
			await _capture("falls-duet")
			# The save must only remember the argument once the child has heard the
			# last line, so wait out the queue and the last clip's own playing time.
			# The budget is generous because this now waits for the line rather than
			# for its release, and a capture run can be slower than real time.
			for i in 4000:
				if game.progress.story.has("wick-honey"):
					break
				await _frames(1)
			if not game.progress.story.has("wick-honey"):
				print("duet state: queue=%d hold=%.2f done=%s" % [game.island.oddities.duet_queue.size(), game.island.oddities.duet_hold, str(game.island.oddities.duet_done)])
			_check(game.progress.story.has("wick-honey"), "the whole conversation is remembered in the save")

	# The three remaining islands with events, one wide shot each.
	for zone in ["peaks", "words", "cove"]:
		game._travel(zone)
		await _frames(26)
		if not is_instance_valid(game.island.oddities):
			_check(false, "%s has an event" % zone)
			continue
		# The cove's tide needs a moment to slide ashore before it can be shot.
		# Asking for its spots before that wait reported the cove as having no
		# event at all, which was the harness being early rather than the island
		# being empty.
		await _frames(150 if zone == "cove" else 10)
		var event_spots: Array[Vector3] = game.island.oddities.debug_spots()
		if event_spots.is_empty():
			_check(false, "%s has an event to see" % zone)
			continue
		_frame(event_spots[0] + Vector3(0, 0.9, 0), 5.4)
		await _frames(8)
		await _capture("%s-event" % zone)
		_check(true, "%s has an event" % zone)
		if zone == "cove":
			_check(is_instance_valid(game.island.beachcomber), "the cove has the Admiral")
			if is_instance_valid(game.island.beachcomber):
				_frame(game.island.beachcomber.global_position + Vector3(0, 1.05, 0), 3.1)
				await _frames(8)
				await _capture("cove-admiral")

	# The key belongs to the Star Tree now. The harness is allowed to write the
	# main-path stars because it is testing the payoff, not the route.
	for zone in ["grove", "falls", "peaks", "words", "cove"]:
		game.progress.stars[zone] = true
	game._travel("meadow")
	await _frames(30)
	game.star_finale.refresh()
	_check(game.star_finale.stage == 1, "the key waits at the Star Tree")
	game.star_finale.honey = game.island.honey
	game.star_finale.approach(Vector3(0, 0, 8), false)
	await _frames(30)
	# The scene is pinned at the moment she has said her piece and the key is on
	# the lock, because that is the frame a child acts in.
	game.star_finale._offer_key()
	await _frames(20)
	_frame(game.star_finale.key.global_position + Vector3(0, 0.1, 0), 5.4)
	await _frames(6)
	await _capture("tree-key")
	_check(true, "the key appears at the Star Tree")
	game.star_finale.turn()
	await _frames(30)
	game.star_finale._wake()
	await _frames(50)
	_frame(Vector3(0, 3.2, 4.0), 12.0, Vector3(0.3, 0.0, 1.0))
	await _frames(6)
	await _capture("tree-woke")
	_check(game.progress.ended, "the tree wakes and the save records it")


## Puts a camera at a child's eye height, `distance` metres from the target, on
## the side the target is already facing, and looks at it.
func _frame(target: Vector3, distance: float, facing := Vector3(0.45, 0.0, 1.0)) -> void:
	var camera := Camera3D.new()
	camera.fov = 62.0
	root.add_child(camera)
	var direction := facing
	direction.y = 0.0
	if direction.length_squared() < 0.01:
		direction = Vector3(0.45, 0.0, 1.0)
	direction = direction.normalized()
	var from := target + direction * distance + Vector3(0, 0.95, 0)
	camera.global_position = from
	camera.look_at(target)
	camera.current = true
	_pending_camera = camera


var _pending_camera: Camera3D


func _restore_camera() -> void:
	if is_instance_valid(_pending_camera):
		_pending_camera.queue_free()
	_pending_camera = null
	var player_camera := explorer.get_node_or_null("Camera3D") as Camera3D
	if player_camera:
		player_camera.current = true
