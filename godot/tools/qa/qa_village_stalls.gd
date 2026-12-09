extends "res://tools/qa/qa_base.gd"

## The Meadow village stalls, proved from the child's walked line.
##
## Every number comes from world/village_stalls.gd, the single owner of the set:
## four stalls (one special, one lit), eight props, and the cloth colours the
## world applies at build time. The probe walks the main path past the row by
## input, records every position the child takes, and prints the true nearest
## distance and clearance for each stall. Then it shoots the row from 12 m, 8 m
## and 4 m on that walked line and the special stall straight on, and samples
## frame time three times while the row is in view.

const LINE_START := Vector3(1.30, 0, 20.6)
const LINE_END_Z := 7.2
const EYE := 1.45
const BODY := 0.55
const SUNK_MAX := 0.30

var world: MeadowWorld


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(1.5)
	var found := root.find_children("*", "MeadowWorld", true, false)
	world = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		print("STALLS no world")
		return

	var stalls := game.get_tree().get_nodes_in_group("village_stall")
	var props := game.get_tree().get_nodes_in_group("village_prop")
	print("STALLS nodes=%d props=%d expected=%d expected_props=%d" % [
		stalls.size(), props.size(), VillageStalls.count(), VillageStalls.prop_count()])
	_check(stalls.size() == VillageStalls.count(),
		"The world builds every stall the owner lists (%d/%d)" % [stalls.size(), VillageStalls.count()])
	_check(props.size() == VillageStalls.prop_count(),
		"The world sets down every prop the owner lists (%d/%d)" % [props.size(), VillageStalls.prop_count()])

	var specials := 0
	var lits := 0
	var floating := 0
	var sunk := 0
	for node in stalls:
		var stall := node as Node3D
		if bool(stall.get_meta("special", false)):
			specials += 1
		if bool(stall.get_meta("lit", false)):
			lits += 1
		var p3 := stall.global_position
		var gap := p3.y - world.height_at(p3.x, p3.z)
		if gap > 0.02:
			floating += 1
		if gap < -SUNK_MAX:
			sunk += 1
		print("STALL %s at=%s gap=%.2f special=%s lit=%s" % [
			stall.name, str(p3.round()), gap, str(stall.get_meta("special", false)),
			str(stall.get_meta("lit", false))])
	_check(specials == VillageStalls.special_count(),
		"Exactly one stall is the special (%d/%d)" % [specials, VillageStalls.special_count()])
	_check(lits == VillageStalls.lit_count(),
		"The lit count matches the owner (%d/%d)" % [lits, VillageStalls.lit_count()])
	_check(floating == 0, "No stall floats over the ground (%d)" % floating)
	_check(sunk == 0, "No stall is sunk deeper than %.2f m (%d)" % [SUNK_MAX, sunk])

	# Walk the main path past the whole row, by input, and keep every position.
	var start := Vector3(LINE_START.x, world.height_at(LINE_START.x, LINE_START.z) + 0.05, LINE_START.z)
	game.explorer.global_position = start
	game.explorer.velocity = Vector3.ZERO
	game.explorer.rotation.y = atan2(-(1.1 - start.x), -(start.z - 2.0))
	if game.explorer.camera:
		game.explorer.camera.rotation.x = -0.05
	await _frames(10)
	var walked: Array[Vector2] = []
	var slow_run := 0
	var worst_slow := 0
	Input.action_press("forward")
	for i in 720:
		await physics_frame
		var p: Vector3 = game.explorer.global_position
		walked.append(Vector2(p.x, p.z))
		var speed := Vector2(game.explorer.velocity.x, game.explorer.velocity.z).length()
		if walked.size() > 40 and speed < 0.25:
			slow_run += 1
			worst_slow = maxi(worst_slow, slow_run)
		else:
			slow_run = 0
		if p.z < LINE_END_Z:
			break
	Input.action_release("forward")
	var end: Vector3 = game.explorer.global_position
	print("STALLS walk end=%s samples=%d longest_slow_run=%d" % [str(end.round()), walked.size(), worst_slow])
	_check(walked.size() > 60, "The child walked the row (%d samples)" % walked.size())
	_check(end.z < LINE_END_Z + 0.4, "The walk reached the south end of the row (z %.1f)" % end.z)
	_check(worst_slow < 22,
		"The child never stalled against the row (longest slow run %d frames)" % worst_slow)

	# True nearest distance from the walked line to each stall's footing.
	var min_clear := 99.0
	var nearest_at := ""
	for node in stalls:
		var stall := node as Node3D
		var centre := Vector2(stall.global_position.x, stall.global_position.z)
		var reach: float = VillageStalls.reach(VillageStalls.STALLS[stalls.find(node)])
		var nearest := 99.0
		for s in walked:
			nearest = minf(nearest, s.distance_to(centre))
		var clear: float = nearest - reach
		min_clear = minf(min_clear, clear)
		if clear == min_clear:
			nearest_at = stall.name
		print("STALL %s centre_dist=%.2f footprint_reach=%.2f clearance=%.2f" % [
			stall.name, nearest, reach, clear])
	print("STALLS min_clearance=%.2f nearest=%s body=%.2f" % [min_clear, nearest_at, BODY])
	_check(min_clear >= BODY,
		"No stall comes within the child's body radius of the walked line (min %.2f m)" % min_clear)

	# Frame time while the row is in view, three samples of 90 frames.
	var total := 0.0
	var worst := 0.0
	var over := 0
	var frames := 0
	for spot: Vector3 in [Vector3(2.0, 0, 17.4), Vector3(2.0, 0, 14.6), Vector3(2.0, 0, 11.6)]:
		var eye := Vector3(spot.x, world.height_at(spot.x, spot.z) + EYE, spot.z)
		await _stand_at(Vector3(spot.x, 0, spot.z), Vector3(4.6, 0, spot.z - 2.0))
		await _frames(20)
		var last := Time.get_ticks_usec()
		var sample := 0.0
		var sample_worst := 0.0
		for f in 90:
			await physics_frame
			var now := Time.get_ticks_usec()
			var ms := (now - last) / 1000.0
			last = now
			sample += ms
			sample_worst = maxf(sample_worst, ms)
			total += ms
			frames += 1
			worst = maxf(worst, ms)
			if ms > 22.2:
				over += 1
		print("STALLS frame z=%.0f avg=%.2f worst=%.2f" % [spot.z, sample / 90.0, sample_worst])
	print("STALLS frames=%d avg=%.2f worst=%.2f over22=%d" % [frames, total / maxf(frames, 1), worst, over])

	# Stills from the walked line at 12, 8 and 4 m, and the special straight on.
	# Stills from the child's own camera on the walked line. A free camera is not
	# enough: _capture puts the child back in control, so the shot must be what he
	# sees standing there.
	var north := Vector3(1.1, 0, 17.35)
	for pair in [[12.0, "stalls-12m"], [8.0, "stalls-8m"], [4.0, "stalls-4m"]]:
		var d: float = pair[0]
		var z := north.z + d - 1.0
		var x: float = 1.2 + 0.06 * d
		await _stand_at(Vector3(x, 0, z), Vector3(4.6, 0, 13.6))
		await _capture(pair[1])
	var special := Vector3(4.45, 0, 9.35)
	await _stand_at(Vector3(1.85, 0, 9.55), special)
	await _capture("stalls-special")


func _stand_at(at: Vector3, look: Vector3) -> void:
	var eye_y := world.height_at(at.x, at.z) + 0.05
	game.explorer.global_position = Vector3(at.x, eye_y, at.z)
	game.explorer.velocity = Vector3.ZERO
	game.explorer.rotation.y = atan2(-(look.x - at.x), -(look.z - at.z))
	if game.explorer.camera:
		game.explorer.camera.rotation.x = -0.06
	await _frames(14)
