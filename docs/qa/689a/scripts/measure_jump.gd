extends "res://tools/qa/qa_base.gd"

## Piece 689a: measured jump arc from the take-off ledge with W held, for
## several jump-hold lengths. Samples every physics frame: t, forward travel
## from the jump point (local -x is not used; forward across the gap is local
## -Z), height above the ledge top, vy, forward speed, gliding.
## JUMP689 hold=<frames> ... lines; the chain geometry is built from these.

const HOLDS := [1, 2, 3, 4, 5, 6, 8, 10, 12, 16, 20, 24, 28, 32, 40, 48, 60, 90, 200, 1000]


func _scenario() -> void:
	await _skip_cinematic()
	explorer.set_active(true)
	await _seconds(0.5)
	game._load_island("grove")
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "grove" and explorer.active \
				and not bool(game.travel_queued) and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	var gap: Node3D = root.get_tree().get_first_node_in_group("glide_gaps")
	if gap == null:
		print("JUMP689 no gap")
		_complete()
		return
	for hold in HOLDS:
		explorer.set_active(true)
		explorer.velocity = Vector3.ZERO
		explorer.gliding = false
		explorer.glide_hinted = true
		var start: Vector3 = gap.to_world(Vector3(0.0, gap.TOP + 0.06, gap.take_edge_z + 1.0))
		explorer.global_position = start
		explorer.rotation.y = gap.rotation.y
		explorer.look_pitch = -0.1
		explorer._chase_started = false
		for i in 30:
			await physics_frame
		_key(KEY_W, true)
		for i in 6:
			await physics_frame
		var t0 := Time.get_ticks_usec()
		var jump_local: Vector3 = gap.global_transform.affine_inverse() * explorer.global_position
		_key(KEY_SPACE, true)
		var samples: Array[String] = []
		var released := false
		var opened := false
		var air := 0
		for f in 300:
			await physics_frame
			if f >= hold and not released:
				released = true
				_key(KEY_SPACE, false)
			var t := (Time.get_ticks_usec() - t0) / 1000000.0
			var lp: Vector3 = gap.global_transform.affine_inverse() * explorer.global_position
			var v: Vector3 = explorer.velocity
			var g: bool = explorer.gliding
			if g:
				opened = true
			var fwd := jump_local.z - lp.z
			samples.append("%.3f:%.2f:%.2f:%.1f:%d" % [t, fwd, lp.y - gap.TOP, v.y, 1 if g else 0])
			if not explorer.is_on_floor():
				air += 1
			if f > 3 and air > 4 and explorer.is_on_floor():
				print("JUMP689 hold=%d opened=%s t=%.3f fwd=%.2f" % [hold, str(opened), t, fwd])
				break
		_key(KEY_W, false)
		_key(KEY_SPACE, false)
		print("JUMP689ARC hold=%d %s" % [hold, " ".join(samples)])
		for i in 20:
			await physics_frame
	print("JUMP689DONE")
	_complete()
