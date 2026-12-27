extends "res://tools/qa/qa_base.gd"

## Piece 637: a walker from the Words arrival to the sky lantern payoff, on foot
## with real forward input. Reports the seconds, the final gap to the lantern
## heart (DEST), the smallest rim gap seen on the walk, and then pushes at the
## rim from the payoff point to show the child cannot leave the play area there.
##
## The Grove half of the opening (taking the wick) is walked with real input by
## qa_opening_loop; this probe starts at Words arrival with the wick in the save
## so it measures the Words half alone. It sets the story flag, never a
## position: the child starts where the arch drops them.


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _poly_inside(p: Vector2, rim: PackedVector2Array) -> bool:
	var inside := false
	var j := rim.size() - 1
	for i in rim.size():
		var a := rim[i]
		var b := rim[j]
		if ((a.y > p.y) != (b.y > p.y)) and p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x:
			inside = not inside
		j = i
	return inside


func _poly_gap(p: Vector2, rim: PackedVector2Array) -> float:
	var nearest := 999.0
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		nearest = minf(nearest, p.distance_to(q))
	return nearest


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	# The wick comes from the Grove storybook. qa_opening_loop walks that leg;
	# here it is already in the save, so Words arrival is the start line.
	game.progress.story["star-wick"] = true
	game.progress.story.erase("star-lantern-lit")
	game.progress.write()
	if not await _travel_to("words"):
		_check(false, "the probe travels to Words")
		return
	_check(game.island.id == "words" and game.star_lantern.carrying, "the child arrives in Words carrying the star wick")
	var rim: PackedVector2Array = game.island.rim_outline
	var dest: Vector2 = game.star_lantern.DEST
	var sky: Vector3 = game.star_lantern.SKY
	var target := Vector3(dest.x, game.island._ground_at(dest.x, dest.y), dest.y)
	var arrival := explorer.global_position
	var start_m := Vector2(arrival.x, arrival.z)
	var t0 := Time.get_ticks_msec()
	var watch := {"min_gap": 999.0, "outside": 0, "samples": 0}
	var sampler := func() -> bool:
		var p := Vector2(explorer.global_position.x, explorer.global_position.z)
		watch["samples"] = int(watch["samples"]) + 1
		watch["min_gap"] = minf(float(watch["min_gap"]), _poly_gap(p, rim))
		if not _poly_inside(p, rim):
			watch["outside"] = int(watch["outside"]) + 1
		return false
	var ok := await _walk_to(target, 1.6, 90.0, sampler)
	var secs := (Time.get_ticks_msec() - t0) / 1000.0
	await _frames(12)
	var end_pos := explorer.global_position
	var end_m := Vector2(end_pos.x, end_pos.z)
	var gap := end_m.distance_to(dest)
	var lit: bool = game.progress.story.get("star-lantern-lit", false)
	var plinth_pos: Vector3 = game.star_lantern.plinth.global_position if is_instance_valid(game.star_lantern.plinth) else Vector3.ZERO
	print("WALK637 arrival=%s dest=%s target=%s seconds=%.1f end=%s final_gap=%.2f polyline_m=%.1f min_rim_gap=%.2f outside=%d of %d lit=%s plinth=%s sky=%s rim_walls=%s" % [
		str(arrival.round()), str(dest), str(target.round()), secs, str(end_pos.round()), gap,
		(start_m.distance_to(end_m)), float(watch["min_gap"]), int(watch["outside"]), int(watch["samples"]),
		str(lit), str(plinth_pos.round()), str(sky), str(game.island.get("rim_walls"))])
	_check(ok, "the walker reaches the payoff point on foot from Words arrival (%.1f s)" % secs)
	_check(lit, "the sky lantern lights on the walk without a button (gap %.2f m)" % gap)
	_check(gap < 5.0, "the final gap to the lantern heart is inside the 5.0 m reach (%.2f m)" % gap)
	_check(int(watch["outside"]) == 0, "the walker never leaves the rim (min rim gap %.2f m over %d samples)" % [float(watch["min_gap"]), int(watch["samples"])])
	_check(plinth_pos.distance_to(Vector3(dest.x, game.island._ground_at(dest.x, dest.y), dest.y)) < 0.6, "the Words plinth stands at the payoff point (%s)" % str(plinth_pos.round()))
	_check(_poly_inside(Vector2(plinth_pos.x, plinth_pos.z), rim), "the Words plinth is inside the playable rim")
	var plinth_gap := _poly_gap(Vector2(plinth_pos.x, plinth_pos.z), rim)
	print("PLINTH637 at=%s rim_gap=%.2f dest_rim_gap=%.2f d_old=%.2f" % [str(plinth_pos.round()), plinth_gap, _poly_gap(dest, rim), dest.distance_to(Vector2(-38.0, -38.0))])
	_check(plinth_gap >= 2.6, "the plinth base (2.65 m) sits inside the rim (gap %.2f m)" % plinth_gap)
	# Push test at the payoff point: hold W toward the old lantern ground point
	# (-38, -38), over the rim, for 2.5 s. The rim wall must hold the child.
	await _turn_to(Vector3(-38.0, end_pos.y, -38.0), 0.05)
	var plinth_y := target.y
	_key(KEY_W, true)
	var push := {"min_gap": 999.0, "outside": 0, "min_y": 999.0, "floor": 0, "frames": 0}
	for i in 150:
		await physics_frame
		var p := Vector2(explorer.global_position.x, explorer.global_position.z)
		push["min_gap"] = minf(float(push["min_gap"]), _poly_gap(p, rim))
		push["min_y"] = minf(float(push["min_y"]), explorer.global_position.y)
		push["frames"] = int(push["frames"]) + 1
		if explorer.is_on_floor():
			push["floor"] = int(push["floor"]) + 1
		if not _poly_inside(p, rim):
			push["outside"] = int(push["outside"]) + 1
	_key(KEY_W, false)
	await _frames(6)
	var pushed := explorer.global_position
	var pushed_gap := _poly_gap(Vector2(pushed.x, pushed.z), rim)
	print("PUSH637 held_toward=(-38,-38) for=2.5s end=%s plinth_y=%.2f rim_gap=%.2f min_rim_gap=%.2f outside=%d min_y=%.2f floor_frames=%d/%d end_on_floor=%s lit=%s" % [
		str(pushed.round()), plinth_y, pushed_gap, float(push["min_gap"]), int(push["outside"]), float(push["min_y"]), int(push["floor"]), int(push["frames"]), str(explorer.is_on_floor()), str(lit)])
	_check(int(push["outside"]) == 0 and pushed_gap > 0.25, "pushing at the rim from the payoff point cannot leave the play area (rim gap %.2f m, never outside)" % pushed_gap)
	_check(float(push["min_y"]) > plinth_y - 1.0 and int(push["floor"]) > 0, "the child stays at plateau height and on the floor while pushing at the rim (min y %.2f vs plinth %.2f, floor %d/%d)" % [float(push["min_y"]), plinth_y, int(push["floor"]), int(push["frames"])])
	_check(int(game.island.get("rim_walls")) == 1, "the Words rim wall is still in place")
	_check(absf(sky.x + 38.0) < 0.01 and absf(sky.z + 38.0) < 0.01 and absf(sky.y - 34.0) < 0.01, "the sky lantern stays where the eye expects it (%s)" % str(sky))
	_complete()
