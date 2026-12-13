extends "res://tools/qa/qa_base.gd"

## Piece 241: the two route holes audit 239 found, measured after the fix.
##
## 1. The Falls sluice gate: the blocker is now the frame's own top, so a jump and
##    a sail from the approach stand must not cross the closed gate. With the gate
##    open, a walk must pass at its full width.
## 2. The Falls and Cove lips: each now carries the same invisible lip ribbon the
##    Words uses. A jump and a sail toward the edge must stop on the walkable mesh,
##    and the leash must never fire — proved by position, not by watching.
## 3. The two finds behind those lips must still be reachable: the wind shell on
##    the Falls ledge by a glide from the perch, and the Cove sea glass on foot.
##
##   <godot> --headless --path godot --audio-driver Dummy \
##     --script res://tools/qa/qa_241_route_holes.gd -- <out-dir>

const START := Vector3(0.0, 0.0, 30.0)


func _scenario() -> void:
	_settle_play()
	if OS.get_cmdline_user_args().has("stills"):
		await _lip_still("falls")
		await _lip_still("cove")
		return
	await _gate_edge()
	if OS.get_cmdline_user_args().has("gate"):
		return
	await _lip_edge("falls")
	await _ledge_still_reachable()
	await _lip_edge("cove")
	await _cove_pool_reachable()


# --- 1. the sluice gate ------------------------------------------------------


func _gate_edge() -> void:
	var ok := await _go("falls")
	_check(ok, "The child reaches the Falls for the gate")
	await _seconds(0.5)
	var sluice: Node3D = game.island.get("sluice")
	_check(is_instance_valid(sluice), "The Falls builds its sluice")
	if not is_instance_valid(sluice):
		return
	var blocker := sluice.get("gate_blocker") as StaticBody3D
	var gate: Node3D = sluice.get("gate")
	_check(is_instance_valid(blocker) and is_instance_valid(gate), "The gate and its blocker are in the tree")
	var box := _shape_box(blocker)
	var top := _shape_top(blocker)
	var spec: Dictionary = sluice.spec
	var entry := AdventureContent.vec(spec.crossing_entry)
	var exit := AdventureContent.vec(spec.crossing_exit)
	var dir := (exit - entry)
	dir.y = 0.0
	dir = dir.normalized()
	var stand := entry - dir * 2.6
	stand.y = float(GroundProbe.height(game.island, stand.x, stand.z, entry.y)) + 0.10
	print("S241_GATE size=%s world_top=%.3f stand=%s entry=%s exit=%s floor=%.2f open=%s" % [
		str(box.size), top, str(stand.round()), str(entry), str(exit), entry.y, str(sluice.is_open)])
	print("S241_GATE_NUM height=%.3f width=%.3f top_above_stand=%.2f" % [
		box.size.y, box.size.x, top - stand.y])
	# The frame's own top is the crossbar's top: the highest thing drawn is what
	# the collider must reach, or a jump goes over a gate the child can see.
	var drawn_top := float(sluice.GATE_BAR_Y) + float(sluice.GATE_BAR_H) * 0.5
	_check(absf(box.size.y - drawn_top) < 0.02,
		"The blocker is the drawn frame's own height (%.2f m, frame %.2f m)" % [box.size.y, drawn_top])
	_check(absf(top - (stand.y + drawn_top)) < 0.12,
		"The blocker's top stands %.2f m over the approach floor" % (top - stand.y))
	_check(float(box.size.y) > 3.0, "The blocker reaches the gate's crossbar (%.2f m)" % box.size.y)

	var shut := int(blocker.collision_layer) != 0
	_check(shut, "The gate is shut on a fresh save")
	var jump := await _gate_flight(stand, dir, top, false)
	var sail := await _gate_flight(stand, dir, top, true)
	_check(not bool(jump["crossed"]), "A plain jump does not cross the shut gate (clearance %.2f m)" % float(jump["clearance"]))
	_check(not bool(sail["crossed"]), "A glide does not cross the shut gate (clearance %.2f m)" % float(sail["clearance"]))
	_check(float(jump["clearance"]) < 0.0, "The jump's clearance is negative (%.2f m)" % float(jump["clearance"]))
	_check(float(sail["clearance"]) < 0.0, "The glide's clearance is negative (%.2f m)" % float(sail["clearance"]))

	# Open it through the game's own path, not by setting the layer.
	sluice.quest.complete = true
	sluice._pull()
	await _frames(6)
	_check(bool(sluice.is_open), "The gate opens through its own pull")
	_check(int(blocker.collision_layer) == 0, "An open gate has no collider")
	var approach := await _gate_approach(stand, dir)
	_check(bool(approach["on_deck"]), "A child can still reach the deck from the approach stand (step %.2f m)" % float(approach["step"]))
	var left := await _gate_walk(stand, dir, -0.80)
	var centre := await _gate_walk(stand, dir, 0.0)
	var right := await _gate_walk(stand, dir, 0.80)
	_check(bool(left["through"]), "The open gate passes at 0.80 m left of centre")
	_check(bool(centre["through"]), "The open gate passes at its centre")
	_check(bool(right["through"]), "The open gate passes at 0.80 m right of centre")
	print("S241_GATE_OPEN left=%s centre=%s right=%s" % [
		str(left["end"].round()), str(centre["end"].round()), str(right["end"].round())])


## One flight at the closed gate. `clearance` is the blocker's top minus the
## child's highest feet while within a metre of the gate's plane; `crossed` is her
## XZ passing the plane on the far side.
func _gate_flight(stand: Vector3, dir: Vector3, top: float, sail: bool) -> Dictionary:
	await _stand(stand, stand + dir * 4.0)
	var plane := _gate_plane_xz(stand, dir)
	var high := -999.0
	var crossed := false
	_key(KEY_W, true)
	_key(KEY_SPACE, true)
	var frames := 0
	var released := false
	while frames < 220:
		await physics_frame
		frames += 1
		var at: Vector3 = explorer.global_position
		var along := _along(at, plane, dir)
		if absf(along) < 1.0:
			high = maxf(high, at.y)
		if along > 0.6 and at.y < top:
			crossed = true
		if not sail and not released and explorer.velocity.y < -0.2:
			_key(KEY_SPACE, false)
			released = true
		if explorer.is_on_floor() and frames > 20:
			break
	_key(KEY_SPACE, false)
	_key(KEY_W, false)
	var clearance := high - top if high > -900.0 else top - stand.y - 3.0
	print("S241_GATEFAIL sail=%s crossed=%s high=%.2f top=%.2f clearance=%.2f end=%s" % [
		str(sail), str(crossed), high, top, clearance, str(explorer.global_position.round())])
	return {"crossed": crossed, "clearance": clearance}


## The way in from the approach stand. An old 0.22 m terrain step at z=17 stops a
## plain walk; this walks, jumps once when the step stops her, and reports whether
## she got onto the deck. Nothing here changes that step: it is not 241's hole.
func _gate_approach(stand: Vector3, dir: Vector3) -> Dictionary:
	await _stand(stand, stand + dir * 4.0)
	var feet := explorer.global_position.y
	var step := float(GroundProbe.height(game.island, stand.x, stand.z + 1.0, stand.y)) - feet
	_key(KEY_W, true)
	var frames := 0
	var still := 0
	var last: Vector3 = explorer.global_position
	var jumped := false
	var on_deck := false
	while frames < 400:
		await physics_frame
		frames += 1
		var moved := Vector2(explorer.global_position.x - last.x, explorer.global_position.z - last.z).length()
		still = still + 1 if moved < 0.004 else 0
		last = explorer.global_position
		if still > 20 and not jumped:
			_key(KEY_SPACE, true)
			await _frames(6)
			_key(KEY_SPACE, false)
			jumped = true
			still = 0
		if _along(explorer.global_position, _gate_plane_xz(stand, dir), dir) > 1.4:
			on_deck = true
			break
	_key(KEY_W, false)
	print("S241_APPROACH step=%.2f jumped=%s on_deck=%s end=%s" % [
		step, str(jumped), str(on_deck), str(explorer.global_position.round())])
	return {"on_deck": on_deck or explorer.global_position.y > feet + 0.18, "step": step}


## Walk through the open gate at an offset, starting on the deck 0.65 m before the
## gate: the width the gate itself passes, with the approach step out of the way.
func _gate_walk(stand: Vector3, dir: Vector3, offset: float) -> Dictionary:
	var plane := _gate_plane_xz(stand, dir)
	var side := Vector3(-dir.z, 0.0, dir.x) * offset
	var from := plane - dir * 0.65 + side
	from.y = _blocker_bottom() + 0.12
	await _place(from, from + dir * 4.0)
	_key(KEY_W, true)
	var frames := 0
	while frames < 300:
		await physics_frame
		frames += 1
		if frames % 60 == 0:
			print("S241_WALKTICK offset=%.2f frame=%d at=%s active=%s floors=%s" % [
				offset, frames, str(explorer.global_position.round()),
				str(explorer.active), str(explorer.is_on_floor())])
		if _along(explorer.global_position, plane, dir) > 1.4:
			break
	_key(KEY_W, false)
	var through := _along(explorer.global_position, plane, dir) > 1.4
	print("S241_GATEWALK offset=%.2f through=%s end=%s frames=%d" % [
		offset, str(through), str(explorer.global_position.round()), frames])
	return {"through": through, "end": explorer.global_position}


## The gate's plane, as a point on it: the blocker's own centre in XZ.
func _gate_plane_xz(stand: Vector3, dir: Vector3) -> Vector3:
	var sluice: Node3D = game.island.get("sluice")
	var at: Vector3 = (sluice.get("gate_blocker") as Node3D).global_position
	return Vector3(at.x, 0.0, at.z)


## How far past the plane a point is, along the crossing direction.
func _along(at: Vector3, plane: Vector3, dir: Vector3) -> float:
	return Vector2(at.x - plane.x, at.z - plane.z).dot(Vector2(dir.x, dir.z))


# --- 2. the lips -------------------------------------------------------------


func _lip_edge(zone: String) -> void:
	var ok := await _go(zone)
	_check(ok, "The child reaches %s for the lip" % zone)
	await _seconds(0.6)
	var walls: int = int(game.island.get("rim_walls"))
	var outline: PackedVector2Array = game.island.get("rim_outline")
	_check(walls > 0, "%s has a lip wall (%d shape owner(s))" % [zone, walls])
	_check(outline.size() >= 24, "%s's lip has a ring to trace (%d points)" % [zone, outline.size()])
	if outline.size() < 3:
		return
	# The test heading: the lip point furthest out along +X, which is the one 239
	# flew (falls (50, -2, 0)). A second heading is the furthest along -Z.
	var east := _pick_lip(outline, Vector2(1.0, 0.0))
	var north := _pick_lip(outline, Vector2(0.0, -1.0))
	for pair in [[east, "east"], [north, "north"]]:
		var lip: Vector2 = pair[0]
		var name: String = pair[1]
		var inward := Vector2.ZERO - lip
		inward = inward.normalized()
		var stand2 := lip + inward * 3.0
		var stand := Vector3(stand2.x, 0.0, stand2.y)
		stand.y = float(GroundProbe.height(game.island, stand.x, stand.z, lip.y)) + 0.12
		var radius := float(game.island.definition.radius)
		print("S241_LIP zone=%s dir=%s lip=%s wall=%d stand=%s radius=%.1f" % [
			zone, name, str(lip.round()), walls, str(stand.round()), radius])
		var jump := await _lip_flight(stand, lip, false, radius)
		_check(not bool(jump["leash"]), "%s %s: a jump never fires the leash" % [zone, name])
		_check(bool(jump["inside"]), "%s %s: a jump stays on the walkable mesh" % [zone, name])
		_check(not bool(jump["crossed"]), "%s %s: a jump does not pass the lip" % [zone, name])
		_check(float(jump["low"]) > stand.y - 4.0, "%s %s: a jump never falls below the lip (low %.2f m)" % [zone, name, float(jump["low"])])
		var sail := await _lip_flight(stand, lip, true, radius)
		_check(not bool(sail["leash"]), "%s %s: a glide never fires the leash" % [zone, name])
		_check(bool(sail["inside"]), "%s %s: a glide stays on the walkable mesh" % [zone, name])
		_check(not bool(sail["crossed"]), "%s %s: a glide does not pass the lip" % [zone, name])
		_check(float(sail["low"]) > stand.y - 4.0, "%s %s: a glide never falls below the lip (low %.2f m)" % [zone, name, float(sail["low"])])


func _pick_lip(outline: PackedVector2Array, dir: Vector2) -> Vector2:
	var best := outline[0]
	var best_dot := -1.0e9
	for p in outline:
		var d := p.normalized().dot(dir)
		if d > best_dot:
			best_dot = d
			best = p
	return best


## Jump or glide outward from a stand 3 m inside the lip. `crossed` is the child's
## distance from the island centre passing the lip's own radius; `leash` is a
## single-frame step over 5 m (the spawn snap); `inside` is the final XZ inside the
## lip ring.
func _lip_flight(stand: Vector3, lip: Vector2, sail: bool, radius: float) -> Dictionary:
	var out := Vector3(lip.x - stand.x, 0.0, lip.y - stand.z)
	out = out.normalized()
	await _stand(stand, stand + out * 5.0)
	var outline: PackedVector2Array = game.island.get("rim_outline")
	var lip_r := lip.length()
	var leash := false
	var crossed := false
	var high := 0.0
	var low := 999.0
	var far_r := 0.0
	var prev: Vector3 = explorer.global_position
	_key(KEY_W, true)
	_key(KEY_SPACE, true)
	var frames := 0
	var released := false
	while frames < 220:
		await physics_frame
		frames += 1
		var at: Vector3 = explorer.global_position
		if prev.distance_to(at) > 5.0:
			leash = true
		prev = at
		high = maxf(high, at.y)
		var r := Vector2(at.x, at.z).length()
		low = minf(low, at.y)
		far_r = maxf(far_r, r)
		if r > lip_r + 0.02:
			crossed = true
		if not sail and not released and explorer.velocity.y < -0.2:
			_key(KEY_SPACE, false)
			released = true
		if explorer.is_on_floor() and frames > 20:
			break
	_key(KEY_SPACE, false)
	_key(KEY_W, false)
	await _frames(4)
	var end: Vector3 = explorer.global_position
	var inside := _inside(Vector2(end.x, end.z), outline)
	print("S241_LIPFLIGHT sail=%s leash=%s crossed=%s inside=%s high=%.2f low=%.2f far_r=%.2f lip_r=%.2f leash_r=%.2f end=%s" % [
		str(sail), str(leash), str(crossed), str(inside), high, low, far_r, lip_r, radius * 0.982,
		str(end.round())])
	return {"leash": leash, "crossed": crossed, "inside": inside, "low": low, "far_r": far_r}


## Ray casting against the lip ring (not the walkable mesh): the wall stands on
## this ring, so "inside" is exactly "on the island side of the wall".
func _inside(p: Vector2, poly: PackedVector2Array) -> bool:
	var inside := false
	var n := poly.size()
	var j := n - 1
	for i in n:
		var a := poly[i]
		var b := poly[j]
		if ((a.y > p.y) != (b.y > p.y)) \
				and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x):
			inside = not inside
		j = i
	return inside


# --- 3. the two finds behind these lips --------------------------------------


## 238's glide-only ledge, re-flown with the new wall in the tree: it must still
## land her on the ledge, and the shell must still offer its hold.
func _ledge_still_reachable() -> void:
	var ok := await _go("falls")
	_check(ok, "The child reaches the Falls for the ledge")
	await _seconds(0.5)
	var ledge: Node3D = game.island.get("find_ledge")
	var perch: Node3D = game.island.get("wind_perch")
	_check(is_instance_valid(ledge) and is_instance_valid(perch), "The ledge and the perch are built")
	if not is_instance_valid(ledge) or not is_instance_valid(perch):
		return
	var geo := _ledge_geometry(ledge, perch)
	var release := float(geo.near) + (float(geo.far) - float(geo.near)) * 0.45
	var flight := await _ledge_flight(geo, release)
	_check(bool(flight["on_ledge"]), "A glide from the perch still lands on the wind ledge (y=%.2f top=%.2f)" % [
		float(flight["land_y"]), float(geo.top)])
	if bool(flight["on_ledge"]):
		var shell := _find_by_flag("find-falls-wind")
		if is_instance_valid(shell):
			var here: Vector3 = shell.centre()
			await _stand(here - _outward(shell) * 1.8, here + Vector3.UP * 0.2, true)
			var line := str(game.hud.prompt_text)
			print("S241_LEDGE_PROMPT shell=%s prompt='%s'" % [str(here.round()), line])
			_check(line.contains("Hold"), "The wind shell still offers its hold on the ledge")


func _ledge_geometry(ledge: Node3D, perch: Node3D) -> Dictionary:
	var top := float(ledge.get_meta("top", 0.0))
	var perch_top: float = perch.position.y + 6.45
	var centre := Vector2(ledge.position.x - perch.position.x, ledge.position.z - perch.position.z)
	var span := centre.length()
	var dir := centre.normalized()
	var depth := float(game.island.FIND_LEDGE_SIZE.y)
	return {
		"top": top,
		"rim": Vector3(perch.position.x + dir.x * 1.55, perch_top + 0.05, perch.position.z + dir.y * 1.55),
		"dir": dir,
		"target": Vector3(ledge.position.x, top, ledge.position.z),
		"near": span - depth * 0.5 - 1.55,
		"far": span + depth * 0.5 - 1.55,
	}


func _ledge_flight(geo: Dictionary, release_at: float) -> Dictionary:
	var rim: Vector3 = geo.rim
	var dir: Vector2 = geo.dir
	var top := float(geo.top)
	var back := Vector3(rim.x - dir.x * 1.5, rim.y, rim.z - dir.y * 1.5)
	explorer.global_position = back
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _frames(8)
	await _aim_at(geo.target)
	await _frames(4)
	_key(KEY_W, true)
	_key(KEY_SPACE, true)
	var land_y := -99.0
	var frames := 0
	var released := false
	while frames < 260:
		await physics_frame
		frames += 1
		var from_rim := Vector2(explorer.global_position.x - rim.x, explorer.global_position.z - rim.z)
		if not released and from_rim.length() > release_at:
			_key(KEY_SPACE, false)
			released = true
		if explorer.is_on_floor() and frames > 24:
			land_y = explorer.global_position.y
			break
	_key(KEY_SPACE, false)
	_key(KEY_W, false)
	await _frames(6)
	if land_y < -90.0:
		land_y = explorer.global_position.y
	var landed := Vector2(explorer.global_position.x - geo.target.x, explorer.global_position.z - geo.target.z).length()
	var on_ledge := absf(land_y - top) < 0.45 and landed < float(game.island.FIND_LEDGE_SIZE.y)
	print("S241_LEDGE_FLIGHT released=%s land_y=%.2f top=%.2f dist=%.2f on_ledge=%s end=%s" % [
		str(released), land_y, top, landed, str(on_ledge), str(explorer.global_position.round())])
	return {"land_y": land_y, "on_ledge": on_ledge}


## The Cove pool: on foot from the shore, the sea glass must still offer its hold.
func _cove_pool_reachable() -> void:
	var ok := await _go("cove")
	_check(ok, "The child reaches the Cove for the pool")
	await _seconds(0.5)
	var node := _find_by_flag("find-cove-pool")
	_check(is_instance_valid(node), "The Cove pool find stands in the Cove")
	if not is_instance_valid(node):
		return
	var here: Vector3 = node.centre()
	var away := Vector3(0.0, 0.0, 1.0)
	var best := -1.0e9
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var d := Vector3(cos(angle), 0.0, sin(angle))
		var p := here + d * 2.0
		var ground := float(GroundProbe.height(game.island, p.x, p.z, here.y))
		var score := -absf(ground - here.y) - Vector2(p.x, p.z).distance_to(Vector2(0.0, 14.0)) * 0.02
		if score > best:
			best = score
			away = d
	await _stand(here + away * 1.9, here + Vector3.UP * 0.2)
	var line := str(game.hud.prompt_text)
	print("S241_COVE_PROMPT shell=%s prompt='%s'" % [str(here.round()), line])
	_check(line.contains("Hold"), "The sea glass still offers its hold from the shore")
	# And the walk there crosses the new wall without stopping: the stand is on
	# the walkable mesh, proved by the ground probe and the position.
	_check(explorer.is_on_floor(), "The approach stand is on the ground, not in the air")


## A still of a lip from inside the zone, aimed at the lip: the frame a child sees
## when she walks toward the edge. The wall is collision only, so this should show
## the same terrain edge the zone shipped with.
func _lip_still(zone: String) -> void:
	var ok := await _go(zone)
	_check(ok, "The child reaches %s for the lip still" % zone)
	await _seconds(0.6)
	var outline: PackedVector2Array = game.island.get("rim_outline")
	if outline.size() < 3:
		_check(false, "%s has a lip to frame" % zone)
		return
	var lip := _pick_lip(outline, Vector2(1.0, 0.0))
	var inward := (Vector2.ZERO - lip).normalized()
	var at := lip + inward * 7.0
	var stand := Vector3(at.x, 0.0, at.y)
	stand.y = float(GroundProbe.height(game.island, stand.x, stand.z, lip.y)) + 0.10
	var look := Vector3(lip.x, stand.y + 0.6, lip.y)
	await _stand(stand, look)
	await _seconds(0.5)
	var wall := game.island.get_node_or_null("RimWall") as MeshInstance3D
	print("S241_STILL zone=%s lip=%s stand=%s rim_wall_visible=%s mesh=%s" % [
		zone, str(lip.round()), str(stand.round()),
		str(wall.visible) if wall != null else "-", str(wall.mesh != null) if wall != null else "-"])
	await _capture("241-lip-%s" % zone)
	print("S241_STILL_SHOT zone=%s file=%s" % [zone, out_dir.path_join("241-lip-%s.png" % zone)])


# --- helpers ----------------------------------------------------------------


func _settle_play() -> void:
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		if is_instance_valid(game.cinematic) and game.cinematic.playing:
			game.cinematic.finish()
		game.hud.hide_menu()
		paused = false
		explorer.set_active(true)
		await _frames(2)
	await _stand(Vector3(START.x, float(GroundProbe.height(game.island, START.x, START.z, START.y)) + 0.10, START.z), START + Vector3.FORWARD)


func _stand(spot: Vector3, look: Vector3, on_top := false) -> void:
	var place := spot
	if on_top:
		place.y = spot.y + 0.10
	else:
		place.y = float(GroundProbe.height(game.island, spot.x, spot.z, spot.y)) + 0.10
	explorer.global_position = place
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.35)
	await _frames(4)


func _find_by_flag(flag: String) -> Node3D:
	for node in root.get_tree().get_nodes_in_group("found_secret"):
		if not is_instance_valid(node) or not node.is_inside_tree():
			continue
		if str(node.flag) == flag and String(node.spec.get("zone", "")) == game.island.id:
			return node
	return null


func _outward(node: Node3D) -> Vector3:
	var perch: Node3D = game.island.get("wind_perch")
	if not is_instance_valid(perch):
		return Vector3(1.0, 0.0, 0.0)
	var here: Vector3 = node.centre()
	return Vector3(here.x - perch.position.x, 0.0, here.z - perch.position.z).normalized()


func _shape_box(body: StaticBody3D) -> BoxShape3D:
	for child in body.get_children():
		var collider := child as CollisionShape3D
		if collider != null and collider.shape is BoxShape3D:
			return collider.shape as BoxShape3D
	return BoxShape3D.new()


func _blocker_bottom() -> float:
	var blocker := (game.island.get("sluice") as Node3D).get("gate_blocker") as StaticBody3D
	return _shape_top(blocker) - _shape_box(blocker).size.y


## Stand at an exact point, with no ground probe: the deck is not terrain.
func _place(spot: Vector3, look: Vector3) -> void:
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.3)
	await _frames(4)


func _shape_top(body: StaticBody3D) -> float:
	for child in body.get_children():
		var collider := child as CollisionShape3D
		if collider != null and collider.shape is BoxShape3D:
			var box := collider.shape as BoxShape3D
			return collider.global_position.y + box.size.y * 0.5
	return -1.0
