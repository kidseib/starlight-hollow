extends "res://tools/qa/qa_base.gd"

## The Words rim, walked outward at 16 headings.
##
## The defect this proves closed: a child walked off the south rim, fell about
## 12 m and was snapped back by the leash in `meadow.gd`
## (`OPENING_LOOP_FALL island=words from=(-3,-12,57) to=(0,0,32) step=25.08`).
## The island now carries one invisible wall just inside its walkable outline.
##
## A heading passes only if the child's feet never leave the ground and no frame
## takes a rescue-sized step. The walk starts 3 m inside the rim and drives out
## 8 m past it, so every heading crosses the old edge. The probe also prints how
## many headings actually reached the rim, so a heading stopped by a tree cannot
## be mistaken for a wall that works.

const HEADINGS := 16
const WALK_SECONDS := 2.6
const RESCUE_STEP := 5.0

var rim := PackedVector2Array()
var centre := Vector2.ZERO
var leash := 0.0


func _scenario() -> void:
	await _wait_playing()
	_check(explorer.active, "The world is playing")
	game._travel("words")
	await _seconds(1.5)
	await _frames(60)
	if not is_instance_valid(game.island) or game.island.id != "words":
		_check(false, "The probe reached the Words island")
		return
	rim = game.island.rim_outline
	leash = float(game.island.definition.radius) * 0.982
	_check(rim.size() >= 3, "The Words island carries a rim ring (%d points, %d walls)" % [rim.size(), int(game.island.rim_walls)])
	if rim.size() < 3:
		return
	for p in rim:
		centre += p
	centre /= float(rim.size())
	var far := 0.0
	for p in rim:
		far = maxf(far, p.distance_to(centre))
	print("RIM island=%s points=%d walls=%d centre=%s rim_radius=%.2f leash=%.2f" % [
		game.island.id, rim.size(), int(game.island.rim_walls), str(centre.round()), far, leash,
	])

	var stayed := 0
	var reached := 0
	var blocked := 0
	var fell := 0
	var rescues := 0
	var worst := 0.0
	for i in HEADINGS:
		var angle := TAU * float(i) / float(HEADINGS)
		var dir := Vector2(cos(angle), sin(angle))
		var edge := _rim_along(dir)
		if edge == Vector2.INF:
			print("RIM_HEADING i=%d deg=%.1f no_edge" % [i, rad_to_deg(angle)])
			continue
		var start := edge - dir * 3.0
		if start.length() > leash - 1.0:
			start = dir * (leash - 1.0)
		var ground := GroundProbe.height(game.island, start.x, start.y)
		if not is_finite(ground):
			ground = 0.0
		explorer.global_position = Vector3(start.x, ground + 0.06, start.y)
		explorer.velocity = Vector3.ZERO
		await _frames(5)
		var aim := Vector3(edge.x + dir.x * 8.0, ground + 1.2, edge.y + dir.y * 8.0)
		await _turn_to(aim, 0.08)
		var min_y := 1.0e9
		var prev: Vector3 = explorer.global_position
		var step_max := 0.0
		_key(KEY_W, true)
		for f in int(WALK_SECONDS * 60.0):
			# Re-assert the heading every frame: one write can be lost to a late
			# input event, and a heading that turns is not a heading.
			if DisplayServer.get_name() == "headless":
				explorer.rotation.y = _yaw_to(aim)
			await physics_frame
			var p: Vector3 = explorer.global_position
			min_y = minf(min_y, p.y)
			step_max = maxf(step_max, Vector2(p.x - prev.x, p.z - prev.z).length())
			prev = p
			if not Input.is_action_pressed("forward"):
				Input.action_press("forward")
			if p.y < -6.0:
				break
		_key(KEY_W, false)
		Input.action_release("forward")
		await _frames(4)
		var end: Vector3 = explorer.global_position
		var walked := Vector2(end.x - start.x, end.z - start.y).length()
		# Distance to the nearest rim segment, not to one radial point: a child
		# pressed on the wall slides along it, and a radial gap would read that
		# slide as room to walk.
		var gap := _rim_gap(Vector2(end.x, end.z))
		var drop := min_y - ground
		worst = minf(worst, drop)
		var safe := drop > -4.0 and step_max < RESCUE_STEP
		if safe:
			stayed += 1
		if step_max >= RESCUE_STEP:
			rescues += 1
		if drop <= -4.0:
			fell += 1
		if walked < 0.4:
			blocked += 1
		if gap <= 1.0:
			reached += 1
		print("RIM_HEADING i=%d deg=%.1f start=%s edge_r=%.1f end=%s walked=%.2f gap=%.2f min_y=%.2f step=%.2f safe=%s" % [
			i, rad_to_deg(angle), str(start.round()), edge.length(), str(end.round()), walked, gap, min_y, step_max, str(safe),
		])
		_check(safe, "Heading %d (%.0f deg): the child stays on the island (%.2f m drop, %.2f m max step)" % [i, rad_to_deg(angle), -drop, step_max])
	print("RIM_RESULT headings=%d stayed=%d reached_rim=%d blocked=%d fell=%d rescued=%d worst_drop=%.2f" % [
		HEADINGS, stayed, reached, blocked, fell, rescues, worst,
	])
	_check(stayed == HEADINGS, "All %d headings stay on the island" % HEADINGS)
	_check(rescues == 0, "No heading enters the fall rescue")
	_check(fell == 0, "No heading leaves the ground")
	_complete()


## Headless delivers an injected mouse step a frame late, so the harness fallback
## applies the same turn twice: four headings ran the wrong way in the first run.
## Windowed runs keep the real look chain; a headless run aims the camera directly,
## which is the aim these checks judge.
func _turn_to(target: Vector3, tolerance := 0.06) -> void:
	if DisplayServer.get_name() != "headless":
		await super._turn_to(target, tolerance)
		return
	explorer.rotation.y = _yaw_to(target)
	await physics_frame


func _wait_playing() -> void:
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)


## Where a ray from the centre meets the rim ring, in the heading's direction.
## Shortest distance from a point to the rim ring.
func _rim_gap(point: Vector2) -> float:
	var best := 1.0e9
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var e := b - a
		var t := clampf((point - a).dot(e) / maxf(e.length_squared(), 1.0e-6), 0.0, 1.0)
		best = minf(best, point.distance_to(a + e * t))
	return best


func _rim_along(dir: Vector2) -> Vector2:
	var best := -1.0
	var found := Vector2.INF
	for i in rim.size():
		var a := rim[i]
		var b := rim[(i + 1) % rim.size()]
		var e := b - a
		var den := dir.x * e.y - dir.y * e.x
		if absf(den) < 1.0e-6:
			continue
		var d := a - centre
		var t := (d.x * e.y - d.y * e.x) / den
		var u := (d.x * dir.y - d.y * dir.x) / den
		if t > 0.0 and u >= 0.0 and u <= 1.0 and t > best:
			best = t
			found = centre + dir * t
	return found
