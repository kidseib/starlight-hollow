extends "res://tools/qa/qa_base.gd"

## Piece 623d: measure every Meadow FunPass pickup against the game world.
## Evidence probe (not guarded, not in the suite). Windowed run needed for the
## visibility test (it renders two frames per pickup).
##
## Per pickup i = 0..39 it measures:
##   floor   first physics hit straight below the pickup base (floor y, collider
##           name) and the offsets of the orb centre and the pickup foot from it;
##   clear   nearest collider surface to the orb centre (sphere queries in
##           0.05 m steps, all layers) against the orb radius (0.27 small,
##           0.459 big; Scenery.orb_y 0.20/0.34 x 1.35) and the ring radius
##           (0.378 / 0.594; 0.28/0.44 x 1.35);
##   reach   nearest spot where the explorer capsule (r 0.33, height 1.5) stands
##           free on the first floor hit below it, within 1.45 m (the walk-in
##           radius); 0.14 m rings, 24 directions;
##   see     a camera on the route 3.0 m before the pickup's nearest route point
##           at 1.5 m above the floor, fov 70, looking at the orb: frames
##           rendered with the orb visible and hidden; changed pixels inside the
##           orb's projected disc = the part of the orb a player sees.
## It also dumps FunPickupN positions and route_points.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --qa-no-focus-pause --script res://tools/qa/qa_623d_pickups.gd
## Env S623D_TAG: suffix added to every line (e.g. "before").

const VIS := "V623D"
const WALK_RADIUS := 1.45


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	var tag := OS.get_environment("S623D_TAG")
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if game.island.id != "meadow":
		await _go("meadow")
	await _seconds(0.8)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	root.size = Vector2i(1280, 720)
	await _frames(4)
	var island: Node3D = game.island
	var fun: Node = island.get("fun_pass") as Node
	if fun == null:
		print("%s FAIL no fun_pass" % VIS)
		_complete()
		return
	var tree: Node = game.get_tree().current_scene if game.get_tree().current_scene != null else game
	var space: PhysicsDirectSpaceState3D = island.get_world_3d().direct_space_state
	print("%s INFO tag=%s pickups=%d route_points=%d gap=%s" % [VIS, tag, fun.pickups.size(), fun.route_points.size(), str(fun.PICKUP_GAP)])
	for i in fun.route_points.size():
		var rp: Vector3 = fun.route_points[i]
		print("%s ROUTE %d at=(%.4f,%.4f,%.4f)" % [VIS, i, rp.x, rp.y, rp.z])
	var scan := OS.get_environment("S623D_SCAN")
	if not scan.is_empty():
		for spec in scan.split(";"):
			var parts := spec.split(":")
			await _scan(tree, fun, int(parts[0]), float(parts[1]), float(parts[2]), float(parts[3]), space)
		print("%s DONE scan" % VIS)
		_complete()
		return
	for i in fun.pickups.size():
		await _check_pickup(tree, fun, i, space)
	print("%s DONE %d" % [VIS, fun.pickups.size()])
	_complete()


func _check_pickup(tree: Node, fun: Node, i: int, space: PhysicsDirectSpaceState3D) -> void:
	var item: Dictionary = fun.pickups[i]
	var node: Node3D = item.node
	var base: Vector3 = item.base
	var big := bool(item.big)
	var orb_r := 0.34 if big else 0.20
	var ring_r := 0.44 if big else 0.28
	var terrain: float = float(fun._ground_at(base.x, base.z))
	# `base` (item.base = node.position) is the orb centre at rest: ground +
	# 0.88 standing, ground + 1.60 elevated, ground + 0.43 crouch.
	var foot_gap: float = (base.y - 0.88) - terrain
	# 1) floor: first physics hit below the base.
	var down := PhysicsRayQueryParameters3D.create(Vector3(base.x, base.y + 3.0, base.z), Vector3(base.x, base.y - 6.0, base.z))
	down.collision_mask = 1 | 4 | 8 | 16
	var fh: Dictionary = space.intersect_ray(down)
	var floor_y := terrain
	var floor_col := "none"
	if not fh.is_empty():
		floor_y = float(fh.position.y)
		var c: Node = fh["collider"] as Node
		floor_col = String(c.name) if c != null else "?"
	# 2) clear: nearest collider surface to the orb centre, and who it is.
	var surf := 9.0
	var who := ""
	var hit_at := 0.0
	for step in 13:
		var rad := 0.05 + 0.05 * float(step)
		var sph := SphereShape3D.new()
		sph.radius = rad
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sph
		q.transform = Transform3D(Basis(), base)
		# Layer 1 = the explorer's walking mask (world structure and terrain).
		# Layer 2 holds the zap targets (the pickup's own ZapTarget is a
		# StaticBody3D box at the orb centre) and is not a walking obstacle.
		q.collision_mask = 1
		var hits: Array = space.intersect_shape(q, 8)
		if not hits.is_empty():
			surf = rad
			var names: Array = []
			for h in hits:
				var hc: Node = h["collider"] as Node
				if hc != null:
					names.append(String(hc.name))
			who = ",".join(names)
			break
	# 3) reach: nearest free standing spot within 1.45 m.
	var best := 1.0e9
	var best_at := Vector3.ZERO
	for ring in 11:
		var rad := 0.0 if ring == 0 else float(ring) * 0.14
		var n := 1 if ring == 0 else 24
		for a in n:
			var ang := TAU * float(a) / 24.0
			var px := base.x + cos(ang) * rad
			var pz := base.z + sin(ang) * rad
			var spot := _stand_spot(space, px, pz, base.y - 1.2)
			if spot.y > 1.0e8:
				continue
			var d := Vector2(px - base.x, pz - base.z).length()
			if d < best:
				best = d
				best_at = spot
	# 4) see: render from the route.
	var eye := _route_eye(space, fun, i, 3.0, terrain)
	var vis := await _see(tree, node, eye, orb_r, i, "back3")
	# A pickup the 3 m approach cannot show is re-checked closer on the route.
	var near1 := -1.0
	var near2 := -1.0
	if float(vis[2]) < 25.0:
		var e1 := _route_eye(space, fun, i, 1.5, terrain)
		near1 = float((await _see(tree, node, e1, orb_r, i, "back1p5"))[2])
		var e2 := _route_eye(space, fun, i, 0.6, terrain)
		near2 = float((await _see(tree, node, e2, orb_r, i, "back0p6"))[2])
	print("%s P %d %s base=(%.3f,%.3f,%.3f) above=%.3f foot_gap=%.3f floor=%.3f floor_col=%s big=%s orb_r=%.2f ring_r=%.2f walk=%s crouch=%s surf=%.2f who=[%s] reach=%.2f reach_at=(%.2f,%.2f,%.2f) eye=(%.2f,%.2f,%.2f) dist_eye=%.2f seen=%d orb_px=%d pct=%.1f near1=%.1f near2=%.1f" % [
		VIS, i, String(node.name), base.x, base.y, base.z, base.y - floor_y, foot_gap, floor_y, floor_col,
		str(big), orb_r, ring_r, str(bool(item.walk_in)), str(bool(item.get("crouch_only", false))),
		surf, who, best, best_at.x, best_at.y, best_at.z, eye.x, eye.y, eye.z, eye.distance_to(base),
		int(vis[0]), int(vis[1]), float(vis[2]), near1, near2])


## Diagnostic: candidate positions along the route for pickup `index`, from
## `s0` to `s1` metres (negative = back toward route_points[index - 1]).
func _scan(tree: Node, fun: Node, index: int, s0: float, s1: float, step: float, space: PhysicsDirectSpaceState3D) -> void:
	var orig: Vector3 = fun.pickups[index].base
	var s := s0
	while s <= s1 + 0.0001:
		var r: Vector3 = _route_at(fun, index, s)
		var gx := r.x + 0.35
		var gz := r.z
		var terr: float = float(fun._ground_at(gx, gz))
		var base := Vector3(gx, terr + 0.88, gz)
		var down := PhysicsRayQueryParameters3D.create(Vector3(gx, base.y + 3.0, gz), Vector3(gx, base.y - 6.0, gz))
		down.collision_mask = 1 | 4 | 8 | 16
		var fh: Dictionary = space.intersect_ray(down)
		var floor_y := float(fh.position.y) if not fh.is_empty() else terr
		var fcol := String((fh["collider"] as Node).name) if not fh.is_empty() and fh["collider"] != null else "none"
		var surf := 9.0
		var who := ""
		for st in 13:
			var rad := 0.05 + 0.05 * float(st)
			var sph := SphereShape3D.new()
			sph.radius = rad
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = sph
			q.transform = Transform3D(Basis(), base)
			q.collision_mask = 1
			var hits: Array = space.intersect_shape(q, 8)
			if not hits.is_empty():
				surf = rad
				var names: Array = []
				for h in hits:
					var hc: Node = h["collider"] as Node
					if hc != null:
						names.append(String(hc.name))
				who = ",".join(names)
				break
		var best := 1.0e9
		for ring in 11:
			var rr := 0.0 if ring == 0 else float(ring) * 0.14
			var n := 1 if ring == 0 else 24
			for a in n:
				var ang := TAU * float(a) / 24.0
				var spot := _stand_spot(space, gx + cos(ang) * rr, gz + sin(ang) * rr, base.y - 1.2)
				if spot.y > 1.0e8:
					continue
				best = minf(best, rr)
		var eye: Vector3 = _route_eye_at(space, fun, base, 3.0, terr)
		var vis: Array = await _see_marker(tree, base, eye)
		print("%s SCAN idx=%d s=%.2f base=(%.3f,%.3f,%.3f) gap=%.3f floor_col=%s surf=%.2f who=[%s] reach=%.2f eye=(%.2f,%.2f,%.2f) pct=%.1f orig_d=%.2f" % [
			VIS, index, s, base.x, base.y, base.z, base.y - floor_y, fcol, surf, who, best, eye.x, eye.y, eye.z, float(vis[2]),
			Vector2(base.x - orig.x, base.z - orig.z).length()])
		s += step


## Visibility of a gold orb-sized marker sphere (radius 0.20, the small pickup
## orb) standing at `at`, seen from `eye`.
func _see_marker(tree: Node, at: Vector3, eye: Vector3) -> Array:
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = eye
	cam.look_at(at, Vector3.UP)
	cam.make_current()
	var marker := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.20
	mesh.height = 0.40
	mesh.radial_segments = 16
	mesh.rings = 8
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("#ffe58c")
	mesh.material = mat
	marker.mesh = mesh
	tree.add_child(marker)
	marker.global_position = at
	await _frames(4)
	await RenderingServer.frame_post_draw
	var sp: Vector2 = cam.unproject_position(at)
	var rad: float = cam.unproject_position(at + cam.global_transform.basis.x * 0.20).distance_to(sp)
	var img_a: Image = root.get_texture().get_image()
	marker.visible = false
	await _frames(3)
	await RenderingServer.frame_post_draw
	var img_b: Image = root.get_texture().get_image()
	marker.queue_free()
	cam.queue_free()
	await _frames(1)
	var vs: Vector2 = root.get_visible_rect().size
	var k: float = float(img_a.get_width()) / maxf(vs.x, 1.0)
	sp *= k
	rad *= k
	var w := int(maxf(20.0, rad * 1.35 + 8.0))
	var x0 := clampi(int(sp.x) - w, 0, img_a.get_width() - 1)
	var y0 := clampi(int(sp.y) - w, 0, img_a.get_height() - 1)
	var x1 := clampi(int(sp.x) + w, 0, img_a.get_width() - 1)
	var y1 := clampi(int(sp.y) + w, 0, img_a.get_height() - 1)
	var seen := 0
	var r2 := (rad * 1.30) * (rad * 1.30)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var dx := float(x) - sp.x
			var dy := float(y) - sp.y
			if dx * dx + dy * dy > r2:
				continue
			var ca := img_a.get_pixel(x, y)
			var cb := img_b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.10:
				seen += 1
	var area := PI * rad * rad
	return [seen, int(area), minf(100.0, 100.0 * float(seen) / maxf(area, 1.0))]


func _route_at(fun: Node, i: int, s: float) -> Vector3:
	var pts: Array = fun.route_points
	var cur: Vector3 = pts[i]
	if s >= 0.0:
		var need := s
		var k := i
		while need > 0.0 and k < pts.size() - 1:
			var nxt: Vector3 = pts[k + 1]
			var seg := Vector2(nxt.x - cur.x, nxt.z - cur.z).length()
			if seg >= need and seg > 0.001:
				return cur.lerp(nxt, need / seg)
			need -= seg
			cur = nxt
			k += 1
		return cur
	var need2 := -s
	var k2 := i
	while need2 > 0.0 and k2 > 0:
		var prev: Vector3 = pts[k2 - 1]
		var seg2 := Vector2(cur.x - prev.x, cur.z - prev.z).length()
		if seg2 >= need2 and seg2 > 0.001:
			return cur.lerp(prev, need2 / seg2)
		need2 -= seg2
		cur = prev
		k2 -= 1
	return cur


func _stand_spot(space: PhysicsDirectSpaceState3D, px: float, pz: float, ref_y: float) -> Vector3:
	# First floor hit below the point, then the explorer capsule free there.
	var down := PhysicsRayQueryParameters3D.create(Vector3(px, ref_y + 2.5, pz), Vector3(px, ref_y - 6.0, pz))
	down.collision_mask = 1 | 4 | 8 | 16
	var fh: Dictionary = space.intersect_ray(down)
	if fh.is_empty():
		return Vector3(0.0, 1.0e9, 0.0)
	var feet: Vector3 = fh.position
	var rid: RID = fh["rid"] as RID
	var excl: Array[RID] = [rid]
	for h in [0.36, 1.10]:
		var sph := SphereShape3D.new()
		sph.radius = 0.33
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sph
		q.transform = Transform3D(Basis(), feet + Vector3(0.0, h, 0.0))
		q.collision_mask = 0xFFFFFFFF
		q.exclude = excl
		if not space.intersect_shape(q, 4).is_empty():
			return Vector3(0.0, 1.0e9, 0.0)
	return feet


func _route_eye(space: PhysicsDirectSpaceState3D, fun: Node, i: int, back: float, terrain: float) -> Vector3:
	return _route_eye_at(space, fun, fun.pickups[i].base, back, terrain)


func _route_eye_at(space: PhysicsDirectSpaceState3D, fun: Node, target: Vector3, back: float, terrain: float) -> Vector3:
	# Nearest point on the route polyline to the pickup base, then walk back
	# `back` metres along the polyline from there, and stand 1.5 m above the floor.
	var pts: Array = fun.route_points
	var best_d := 1.0e9
	var best_p := Vector3.ZERO
	var best_seg := 0
	var best_t := 0.0
	for k in range(pts.size() - 1):
		var a: Vector3 = pts[k]
		var b: Vector3 = pts[k + 1]
		var ab := Vector2(b.x - a.x, b.z - a.z)
		var len2 := ab.length_squared()
		if len2 < 0.0001:
			continue
		var t := clampf(Vector2(target.x - a.x, target.z - a.z).dot(ab) / len2, 0.0, 1.0)
		var p := a.lerp(b, t)
		var d := Vector2(p.x - target.x, p.z - target.z).length()
		if d < best_d:
			best_d = d
			best_p = p
			best_seg = k
			best_t = t
	# Walk back along the polyline.
	var at := best_p
	var need := back
	var k := best_seg
	var cur := best_p
	var prev_node: Vector3 = pts[k]
	if best_t < 0.0001 and k > 0:
		k -= 1
		prev_node = pts[k]
	var seg := Vector2(cur.x - prev_node.x, cur.z - prev_node.z).length()
	while need > 0.0:
		if seg >= need and seg > 0.001:
			at = cur.lerp(prev_node, need / seg)
			break
		need -= seg
		cur = prev_node
		at = cur
		if k <= 0:
			# Off the start: continue straight along the first leg direction.
			var dir := Vector2(pts[1].x - pts[0].x, pts[1].z - pts[0].z)
			if dir.length() > 0.001:
				dir = dir.normalized()
				at = Vector3(cur.x - dir.x * need, cur.y, cur.z - dir.y * need)
			break
		k -= 1
		prev_node = pts[k]
		seg = Vector2(cur.x - prev_node.x, cur.z - prev_node.z).length()
	var down := PhysicsRayQueryParameters3D.create(Vector3(at.x, at.y + 3.0, at.z), Vector3(at.x, at.y - 6.0, at.z))
	down.collision_mask = 1 | 4 | 8 | 16
	var fh: Dictionary = space.intersect_ray(down)
	var fy := float(fh.position.y) if not fh.is_empty() else terrain
	return Vector3(at.x, fy + 1.5, at.z)


func _see(tree: Node, node: Node3D, eye: Vector3, orb_r: float, index: int, tag: String) -> Array:
	# Returns [seen_px, orb_disc_px, pct].
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = eye
	cam.look_at(node.global_position, Vector3.UP)
	cam.make_current()
	await _frames(4)
	await RenderingServer.frame_post_draw
	var live: Vector3 = node.global_position
	var sp: Vector2 = cam.unproject_position(live)
	var rad: float = cam.unproject_position(live + cam.global_transform.basis.x * orb_r).distance_to(sp)
	var img_a: Image = root.get_texture().get_image()
	# The window texture is 1280x720 while the camera's viewport may be the
	# project's base size (e.g. 1152x648): map viewport coordinates to pixels.
	var vs: Vector2 = cam.get_viewport().get_visible_rect().size
	var k: float = float(img_a.get_width()) / maxf(vs.x, 1.0)
	sp *= k
	rad *= k
	var still := index >= 0 and OS.get_environment("S623D_STILLS").split(",").has(str(index)) and tag == "back3"
	if still and index >= 0:
		img_a.save_png(out_dir.path_join("pickup%02d_a.png" % index))
	if index >= 0 and OS.get_environment("S623D_STILLS2").split(",").has(str(index)):
		img_a.save_png(out_dir.path_join("pickup%02d_%s.png" % [index, tag]))
	node.visible = false
	await _frames(3)
	await RenderingServer.frame_post_draw
	var img_b: Image = root.get_texture().get_image()
	if still:
		img_b.save_png(out_dir.path_join("pickup%02d_b.png" % index))
		print("%s STILL %d sp=(%.1f,%.1f) rad=%.1f live=(%.3f,%.3f,%.3f)" % [VIS, index, sp.x, sp.y, rad, live.x, live.y, live.z])
	node.visible = true
	cam.queue_free()
	await _frames(1)
	var w := int(maxf(24.0, rad * 1.35 + 8.0))
	var x0 := clampi(int(sp.x) - w, 0, img_a.get_width() - 1)
	var y0 := clampi(int(sp.y) - w, 0, img_a.get_height() - 1)
	var x1 := clampi(int(sp.x) + w, 0, img_a.get_width() - 1)
	var y1 := clampi(int(sp.y) + w, 0, img_a.get_height() - 1)
	var seen := 0
	var r2 := (rad * 1.30) * (rad * 1.30)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var dx := float(x) - sp.x
			var dy := float(y) - sp.y
			if dx * dx + dy * dy > r2:
				continue
			var ca := img_a.get_pixel(x, y)
			var cb := img_b.get_pixel(x, y)
			if absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b) > 0.10:
				seen += 1
	# The orb bobs between the two frames, so the changed pixels are the orb
	# at A plus the orb at B (about twice its disc); the visible fraction is
	# seen / (2 * disc), capped at 100.
	var area := PI * rad * rad
	return [seen, int(area), minf(100.0, 100.0 * float(seen) / maxf(2.0 * area, 1.0))]
