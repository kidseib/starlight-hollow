# Visual QA: Return of the light (Alpha 9.1 beat 6).
#
#   tools/qa/qa_run.sh tools/qa/qa_return_of_light.gd build/qa/shots/return
#
# Starts from a mid-campaign state (three sunbeams collected, the grove Star
# shard carried) because the beat only exists after the Grove is finished, then
# plants the star with real input and captures the tree before, during and after
# the restoration. The state injection is diagnostic only; the interaction
# itself is the same one a player performs.
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _skip_cinematic()
	for beam in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
		game.progress.discoveries[beam] = true
	game.progress.story["star-shard"] = true
	game.progress.story["mossy-home"] = true
	game.progress.write()
	game._update_tree()
	game._update_star_reward()
	await _frames(8)
	_check(is_instance_valid(game.star_reward) and game.star_reward.visible,
		"The golden star waits at the Star Tree")
	_check(game.progress.sunbeam_count() == 3, "Three sunbeams are lit before planting")

	var star: Node3D = game.star_reward
	var star_point := star.global_position + Vector3(0, 1.25, 0)
	await _walk_to(Vector3(0, 0, 13.5), 1.6, 40.0)
	await _turn_to(star_point, 0.08)
	await _pitch_to(star_point)
	await _frames(6)
	_capture("R01-before-planting")

	await _zap_at(star_point)
	await _seconds(0.5)
	_capture("R02-planting")
	await _seconds(2.4)
	_capture("R03-just-after")

	_check(game.progress.story.get("star-planted", false), "Zapping the star plants it")
	_check(game.progress.stars.has("grove"), "Planting lights the grove socket")
	_check(game.tree_light.light_energy >= 3.9, "The tree light stays bright")
	var lit := 0
	for branch in game.tree_branches:
		if branch.visible:
			lit += 1
	_check(lit == game.tree_branches.size(), "Every branch of the Star Tree is lit")
	_check(is_instance_valid(game.tree_top_star) and game.tree_top_star.visible,
		"The star at the top of the tree shows")
	_check(is_instance_valid(game.restore_canopy) and game.restore_canopy.visible,
		"New foliage unfolds on the crown")
	_check(game.tree_unfold > 0.5, "The foliage unfolds over time")
	_check(not star.visible, "The carried star flies home and disappears")

	var falls_locked := true
	for portal: Node3D in game.island.portals:
		if portal.get_meta("destination") == "falls":
			falls_locked = bool(portal.get_meta("locked"))
	_check(not falls_locked, "The path to Tallybrook Falls is awake")

	# Step back for a composed view of the restored tree, the way a child turns
	# around after the celebration.
	await _walk_to(Vector3(0, 0, 18.0), 2.0, 20.0)
	var crown := Vector3(0, 5.2, 4.0)
	await _turn_to(crown, 0.08)
	await _pitch_to(crown)
	await _frames(8)
	_capture("R04-restored-tree")
