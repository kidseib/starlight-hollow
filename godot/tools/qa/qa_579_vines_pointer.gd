# Piece 579 guard (item 2, the pointer to the opening vines):
#   1. On a fresh save at Sunbeam Meadow the opening vines carry a tall golden
#      beam and a ground ring (`opening.vines_beacon`) that is drawn on screen
#      from the spawn: its foot and a point 7 m up the shaft both project inside
#      the frame, and the visible beam spans at least 40 pixels vertically at the
#      spawn camera.
#   2. The HUD task card is up with the vines objective and the edge arrow is
#      visible, and the arrow's target is the vines themselves (within 2 m of
#      `opening.current_position()`), not the floating marker 7.8 m above them.
#   3. The pointer is quiet after the opening step: the beacon is hidden as soon
#      as the rescue is cleared, hidden when the sunbeam is taken, and the card
#      moves on to the next step.
#
#   qa.ps1 -Out build/qa/579/pointer -Scenario tools/qa/qa_579_vines_pointer.gd
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	var hud = game.hud
	var opener = game.opening
	var opener_ok: bool = is_instance_valid(opener)
	var beacon: Node3D = opener.get("vines_beacon") as Node3D if opener_ok else null
	var marker: Node3D = opener.get("marker") as Node3D if opener_ok else null
	_check(opener_ok and is_instance_valid(beacon) and is_instance_valid(marker), "pointer579: the fresh Meadow builds the vines beacon next to the opening marker")
	if not opener_ok:
		_complete()
		return
	var ring: Node3D = beacon.get_node_or_null("VinesRing") if is_instance_valid(beacon) else null
	var meshes := 0
	if is_instance_valid(beacon):
		for child in beacon.get_children():
			if child is MeshInstance3D:
				meshes += 1
	_check(is_instance_valid(beacon) and beacon.is_visible_in_tree() and meshes >= 2 and ring != null, "pointer579: the beacon is visible at the spawn with its beam and ground ring (beacon=%s meshes=%d ring=%s)" % [str(is_instance_valid(beacon)), meshes, str(ring != null)])
	# Face the vines from the spawn spot, stop on them with the reticle on the beam.
	var vines_at: Vector3 = opener.current_position()
	explorer.third_person = true
	explorer.using_whisk = false
	explorer.velocity = Vector3.ZERO
	explorer._apply_view()
	explorer._chase_started = false
	_aim_shot_at(vines_at + Vector3.UP * 3.0)
	await _frames(20)
	_ensure_playing()
	await _frames(4)
	var cam: Camera3D = explorer.camera
	var hud_size := Vector2(hud.size)
	var base_on := false
	var top_on := false
	var span := 0.0
	if is_instance_valid(beacon):
		var base3: Vector3 = beacon.global_position
		var top3: Vector3 = base3 + Vector3.UP * 7.0
		var base_px := cam.unproject_position(base3)
		var top_px := cam.unproject_position(top3)
		base_on = not cam.is_position_behind(base3) and base_px.x >= 0.0 and base_px.x <= hud_size.x and base_px.y >= 0.0 and base_px.y <= hud_size.y
		top_on = not cam.is_position_behind(top3) and top_px.x >= 0.0 and top_px.x <= hud_size.x and top_px.y >= 0.0 and top_px.y <= hud_size.y
		span = base_px.y - top_px.y
		print("P579 pointer spawn cam=%s base_px=%s top_px=%s span=%.1f dist=%.1f hud=%s" % [str(cam.global_position), str(base_px.round()), str(top_px.round()), span, cam.global_position.distance_to(base3), str(hud_size)])
	_check(base_on and top_on, "pointer579: the beam's foot and a point 7 m up the shaft are both on screen from the spawn (base_on=%s top_on=%s)" % [str(base_on), str(top_on)])
	_check(span >= 40.0, "pointer579: the golden beam spans at least 40 px vertically at the spawn (measured %.1f px)" % span)
	await _capture("579-vines-beacon-spawn")
	# 2. Card and edge arrow.
	var target: Vector3 = hud.guide_target
	var gap := Vector2(target.x - vines_at.x, target.z - vines_at.z).length()
	var lift: float = target.y - vines_at.y
	print("P579 pointer card active=%s objective='%s' arrow=%s target=%s vines=%s gap=%.2f lift=%.2f" % [str(hud.guide_active), hud.guide_objective, str(hud.guide_arrow_visible), str(target), str(vines_at), gap, lift])
	_check(hud.guide_active and hud.guide_objective.contains("Free Mossy Puff from the sleepy vines"), "pointer579: the task card names the vines as the first task ('%s')" % hud.guide_objective)
	_check(hud.guide_arrow_visible, "pointer579: the edge arrow is visible at the spawn toward the vines")
	_check(gap <= 2.0 and lift <= 2.5 and lift >= -1.0, "pointer579: the guide arrow targets the vines themselves, not the marker 7.8 m up (gap=%.2f lift=%.2f)" % [gap, lift])
	# 3. Quiet after the rescue and after the sunbeam.
	opener.rescue_ready = true
	opener._update_marker()
	await _frames(6)
	_check(is_instance_valid(beacon) and not beacon.is_visible_in_tree(), "pointer579: the beacon hides as soon as the vines are free (rescue_ready)")
	opener.rescue_ready = false
	opener._update_marker()
	await _frames(4)
	opener.rescue_ready = true
	opener.collect("meadow-sunbeam-mossy")
	await _frames(18)
	_check(is_instance_valid(beacon) and not beacon.is_visible_in_tree(), "pointer579: the beacon stays hidden after the first sunbeam is taken")
	await _frames(20)
	_check(hud.guide_objective.contains("Catch the floating sunbeam"), "pointer579: the card moves on to the next step after the rescue ('%s')" % hud.guide_objective)
	opener.finished = true
	opener._update_marker()
	await _frames(4)
	_check(is_instance_valid(beacon) and not beacon.is_visible_in_tree(), "pointer579: the beacon is hidden when the opening is finished")
	_complete()
