extends "res://tools/qa/qa_base.gd"

## Piece 327: 1280x720 stills of the six secrets and a sample of pickups from the
## spot a child first sees them. Run windowed through the normal wrapper:
##
##   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
##     -Scenario tools/qa/qa_327_stills.gd -Out build/qa/327/stills
##
## Each still is saved as `327-find-<name>.png` or `327-pickup-<zone>-<id>.png`,
## with a 520x400 crop centred on the thing as `<shot>-crop.png` and a 960x540
## preview as `previews/<shot>.png`. The log prints one `STILL327` line per shot
## with its image size, actual stand gap, stand point, aim dot and pixels.

const FINDS := [
	{"zone": "meadow", "flag": "find-meadow-rock", "shot": "find-meadow-rock"},
	{"zone": "meadow", "flag": "find-market-stall", "shot": "find-market-stall"},
	{"zone": "words", "flag": "find-words-shade", "shot": "find-words-shade"},
	{"zone": "falls", "flag": "find-falls-wind", "shot": "find-falls-wind"},
	{"zone": "peaks", "flag": "find-peaks-cairn", "shot": "find-peaks-cairn"},
	{"zone": "cove", "flag": "find-cove-pool", "shot": "find-cove-pool"},
]

const PICKUPS := [
	{"zone": "meadow", "id": "FunPickup17", "note": "elevated, was on a prop"},
	{"zone": "meadow", "id": "FunPickup20", "note": "was inside the Falls arch reach"},
	{"zone": "meadow", "id": "FunPickup26", "note": "was inside the Words arch reach"},
	{"zone": "meadow", "id": "FunPickup22", "note": "elevated"},
	{"zone": "meadow", "id": "FunPickup24", "note": "big"},
	{"zone": "meadow", "id": "FunPickup31", "note": "walk-in"},
	{"zone": "grove", "id": "FunPickup0", "note": "near tree; probe prop flag"},
	{"zone": "grove", "id": "FunPickup1", "note": "was behind the wind gate"},
	{"zone": "grove", "id": "FunPickup7", "note": "elevated"},
	{"zone": "grove", "id": "FunPickup12", "note": "big"},
	{"zone": "grove", "id": "FunPickup13", "note": "near low rock; probe prop flag"},
	{"zone": "grove", "id": "FunPickup22", "note": "elevated"},
	{"zone": "grove", "id": "FunPickup25", "note": "near low rock; probe prop flag"},
	{"zone": "words", "id": "FunPickup1", "note": "was station-nudged"},
	{"zone": "words", "id": "FunPickup2", "note": "elevated"},
	{"zone": "words", "id": "FunPickup4", "note": "was station-nudged"},
	{"zone": "words", "id": "FunPickup6", "note": "big"},
	{"zone": "words", "id": "FunPickup11", "note": "walk-in"},
	{"zone": "words", "id": "FunPickup17", "note": "elevated"},
]

const ZONE_ORDER := ["meadow", "falls", "words", "grove", "peaks", "cove"]
const SPOT_GAP := 6.0

var shots := 0


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait_control()
	_ensure_playing()
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	await _seconds(0.4)
	_unlock_all()
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("previews"))
	for zone: String in ZONE_ORDER:
		var ok := await _go(zone)
		_check(ok, "still327 travels to %s" % zone)
		if not ok:
			continue
		await _seconds(0.4)
		await _pause_quiet()
		for entry: Dictionary in FINDS:
			if String(entry.zone) == zone:
				await _shoot_find(entry)
		for entry: Dictionary in PICKUPS:
			if String(entry.zone) == zone:
				await _shoot_pickup(entry)
	print("STILL327_DONE shots=%d" % shots)


func _shoot_find(entry: Dictionary) -> void:
	var node := _find_by_flag(String(entry.flag))
	if not is_instance_valid(node):
		_check(false, "still327 find %s stands in %s" % [String(entry.flag), String(entry.zone)])
		return
	var here: Vector3 = node.centre()
	var on_top := bool(node.spec.get("on_top", false))
	var stand := Vector3.ZERO
	if on_top:
		stand = here - _outward(node) * 3.2
		await _stand_at(stand, here + Vector3.UP * 0.25, true)
	else:
		var away := _approach(here)
		stand = here + away * SPOT_GAP
		await _stand_at(stand, here + Vector3.UP * 0.25, false)
	await _pause_quiet()
	_aim_at(here + Vector3.UP * 0.25)
	await _frames(4)
	var shot := "327-%s" % String(entry.shot)
	var gap := Vector2(explorer.global_position.x - here.x, explorer.global_position.z - here.z).length()
	await _record_and_capture(shot, "find", String(entry.flag), here + Vector3.UP * 0.25, gap, explorer.global_position)


func _shoot_pickup(entry: Dictionary) -> void:
	var fun = game.island.get("fun_pass")
	if not is_instance_valid(fun):
		_check(false, "still327 %s has a FunPass layer" % String(entry.zone))
		return
	var item: Dictionary = {}
	for candidate: Dictionary in fun.pickups:
		var node: Node3D = candidate.node
		if is_instance_valid(node) and String(node.name) == String(entry.id):
			item = candidate
			break
	if item.is_empty():
		_check(false, "still327 pickup %s stands in %s" % [String(entry.id), String(entry.zone)])
		return
	var node: Node3D = item.node
	var base: Vector3 = item.base
	var stand := _pickup_stand(fun, item)
	if stand == Vector3.ZERO:
		_check(false, "still327 pickup %s has a first-see stand in %s" % [String(entry.id), String(entry.zone)])
		return
	await _stand_on(stand, base + Vector3.UP * 0.10)
	await _pause_quiet()
	_aim_at(node.global_position)
	await _frames(4)
	var gap := Vector2(stand.x - base.x, stand.z - base.z).length()
	var shot := "327-pickup-%s-%s" % [String(entry.zone), String(entry.id)]
	await _record_and_capture(shot, "pickup", String(entry.id), node.global_position, gap, explorer.global_position)


func _record_and_capture(shot: String, kind: String, id: String, look: Vector3, gap: float, stand: Vector3) -> void:
	var cam := explorer.camera
	var fwd := -cam.global_transform.basis.z
	var to := look - cam.global_position
	var dot := fwd.dot(to.normalized())
	var low: Vector2 = cam.unproject_position(look - Vector3.UP * 0.35)
	var high: Vector2 = cam.unproject_position(look + Vector3.UP * 0.35)
	var px: float = absf(low.y - high.y) * (720.0 / game.hud.size.y)
	await _capture(shot)
	var path := out_dir.path_join(shot + ".png")
	var img := Image.load_from_file(path)
	var size := Vector2i.ZERO
	if img != null:
		size = img.get_size()
		_crop(img, shot, cam, look)
		_preview(img, shot)
	shots += 1
	print("STILL327 name=%s kind=%s id=%s gap=%.2f stand=(%.2f,%.2f,%.2f) aim_dot=%.3f px=%.1f size=%s" % [
		shot, kind, id, gap, stand.x, stand.y, stand.z, dot, px, str(size)])
	_check(size == Vector2i(1280, 720), "still327 %s is 1280x720 (%s)" % [shot, str(size)])
	_check(dot > 0.94, "still327 %s is aimed at the thing (dot %.3f)" % [shot, dot])


func _crop(img: Image, shot: String, cam: Camera3D, look: Vector3) -> void:
	var point: Vector2 = cam.unproject_position(look)
	var ratio: Vector2 = Vector2(img.get_size()) / game.hud.size
	var at := point * ratio
	var w := 520
	var h := 400
	var x := clampi(int(at.x) - w / 2, 0, img.get_width() - w)
	var y := clampi(int(at.y) - h / 2, 0, img.get_height() - h)
	var region := img.get_region(Rect2i(x, y, w, h))
	region.save_png(out_dir.path_join(shot + "-crop.png"))


func _preview(img: Image, shot: String) -> void:
	var small: Image = img.duplicate()
	small.resize(960, 540, Image.INTERPOLATE_BILINEAR)
	small.save_png(out_dir.path_join("previews").path_join(shot + ".png"))


func _find_by_flag(flag: String) -> Node3D:
	for node in root.get_tree().get_nodes_in_group("found_secret"):
		if is_instance_valid(node) and node.is_inside_tree() and str(node.flag) == flag:
			return node
	return null


func _approach(here: Vector3, radius := 5.5) -> Vector3:
	var best := Vector3(0.0, 0.0, 1.0)
	var best_score := 1.0e9
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var p := here + dir * radius
		var ground := float(GroundProbe.height(game.island, p.x, p.z, here.y))
		var slope := absf(ground - here.y)
		var to_middle := Vector2(p.x, p.z).distance_to(Vector2(0.0, 14.0))
		var score := slope * 3.0 + to_middle * 0.04
		if score < best_score:
			best_score = score
			best = dir
	return best


func _stand_at(spot: Vector3, look: Vector3, on_top := false) -> void:
	var place := spot
	if on_top:
		place.y = spot.y + 0.10
	else:
		place.y = float(GroundProbe.height(game.island, spot.x, spot.z, spot.y)) + 0.10
	explorer.global_position = place
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.5)
	await _frames(6)


func _stand_on(spot: Vector3, look: Vector3) -> void:
	var g := float(GroundProbe.height(game.island, spot.x, spot.z, spot.y))
	explorer.global_position = Vector3(spot.x, g + 0.10, spot.z)
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.5)
	await _frames(6)


func _pickup_stand(fun, item: Dictionary) -> Vector3:
	var base: Vector3 = item.base
	var ground := float(fun._ground_at(base.x, base.z))
	var rp: Array = fun.route_points
	var nearest := 0
	var best_d := 1.0e9
	for i: int in rp.size():
		var p: Vector3 = rp[i]
		var d := Vector2(p.x - base.x, p.z - base.z).length()
		if d < best_d:
			best_d = d
			nearest = i
	# Approach direction from the previous route point: the child sees the
	# pickup while walking in this direction, so the still stands behind it.
	var approach := Vector3(0.0, 0.0, -1.0)
	if rp.size() >= 2:
		var a: Vector3 = rp[maxi(nearest - 1, 0)]
		var b: Vector3 = rp[nearest]
		var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
		if flat.length() > 0.1:
			approach = flat.normalized()
	var candidates: Array = []
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		for radius: float in [3.4, 2.8, 4.0]:
			var spot := base + dir * radius
			var g := float(GroundProbe.height(game.island, spot.x, spot.z, -9999.0))
			if g < -9000.0 or absf(g - ground) > 1.4:
				continue
			if absf(float(fun._ground_at(spot.x, spot.z)) - g) > 0.35:
				continue
			var blocked := false
			for portal in game.island.portals:
				if Vector3(spot.x, g, spot.z).distance_to(portal.global_position) < 2.7:
					blocked = true
					break
			if blocked:
				continue
			if not _clear_line(Vector3(spot.x, g + 1.42, spot.z), base + Vector3.UP * 0.05):
				continue
			var toward := Vector3(base.x - spot.x, 0.0, base.z - spot.z).normalized()
			var cam_like := Vector3(spot.x, g + 2.0, spot.z) - toward * 2.6
			if not _clear_line(cam_like, base + Vector3.UP * 0.05):
				continue
			var align := dir.dot(-approach)
			var score := align * 2.0 - absf(g - ground) * 0.4 - absf(radius - 3.4) * 0.2
			candidates.append({"stand": Vector3(spot.x, g, spot.z), "score": score})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.score) > float(b.score))
	# The third-person camera sits behind the child: reject stands where a
	# non-solid prop (gate, mushroom, board) hides the orb from that camera.
	for cand: Dictionary in candidates:
		var spot: Vector3 = cand.stand
		var toward := Vector3(base.x - spot.x, 0.0, base.z - spot.z).normalized()
		var eye := Vector3(spot.x, spot.y + 1.42, spot.z)
		var cam_like := Vector3(spot.x, spot.y + 2.0, spot.z) - toward * 2.6
		var look := base + Vector3.UP * 0.05
		if _mesh_hit(eye, look) or _mesh_hit(cam_like, look):
			continue
		return spot
	if not candidates.is_empty():
		return candidates[0].stand
	var away := _approach(base)
	var spot2 := base + away * 3.4
	var g2 := float(GroundProbe.height(game.island, spot2.x, spot2.z, ground))
	return Vector3(spot2.x, g2, spot2.z)


func _mesh_hit(eye: Vector3, target: Vector3) -> bool:
	var dir := target - eye
	var dist := dir.length()
	if dist < 0.01:
		return false
	var norm := dir / dist
	for mnode in root.find_children("*", "MeshInstance3D", true, false):
		if not (mnode is MeshInstance3D) or mnode.mesh == null or not mnode.is_visible_in_tree():
			continue
		if mnode == explorer or explorer.is_ancestor_of(mnode):
			continue
		var path := str(mnode.get_path())
		if path.contains("sky") or path.contains("Node86") or path.contains("FunPickup"):
			continue
		var box: AABB = mnode.global_transform * mnode.mesh.get_aabb()
		box = box.grow(0.02)
		var tmin := 0.0
		var tmax := dist
		var miss := false
		for axis in 3:
			var o: float = eye[axis]
			var d: float = norm[axis]
			var bmin: float = box.position[axis]
			var bmax: float = box.position[axis] + box.size[axis]
			if absf(d) < 1.0e-6:
				if o < bmin or o > bmax:
					miss = true
					break
			else:
				var t1 := (bmin - o) / d
				var t2 := (bmax - o) / d
				if t1 > t2:
					var tmp := t1
					t1 = t2
					t2 = tmp
				tmin = maxf(tmin, t1)
				tmax = minf(tmax, t2)
				if tmin > tmax:
					miss = true
					break
		if miss:
			continue
		var xform: Transform3D = mnode.global_transform
		var faces: PackedVector3Array = mnode.mesh.get_faces()
		var n := faces.size() / 3
		for fi in n:
			var a := xform * faces[fi * 3]
			var b := xform * faces[fi * 3 + 1]
			var c := xform * faces[fi * 3 + 2]
			var hit = Geometry3D.ray_intersects_triangle(eye, norm, a, b, c)
			if hit != null:
				var hp: Vector3 = hit
				var t := eye.distance_to(hp)
				if t > 0.05 and t < dist - 0.20:
					return true
	return false


func _clear_line(eye: Vector3, target: Vector3) -> bool:
	var space: PhysicsDirectSpaceState3D = game.island.get_world_3d().direct_space_state
	if space == null:
		return true
	# All solid layers except 2 (pickup zap-target spheres).
	var query := PhysicsRayQueryParameters3D.create(eye, target, 0xFFFFFFFD)
	query.exclude = [explorer.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	return eye.distance_to(hit.position) >= eye.distance_to(target) - 0.20


func _outward(node: Node3D) -> Vector3:
	var perch: Node3D = game.island.get("wind_perch")
	if not is_instance_valid(perch):
		return Vector3(1.0, 0.0, 0.0)
	var here: Vector3 = node.centre()
	return Vector3(here.x - perch.position.x, 0.0, here.z - perch.position.z).normalized()


func _pause_quiet() -> void:
	for i in 400:
		if not game.hud.caption_card.visible and float(game.hud.caption_time) <= 0.0:
			break
		await _frames(1)
	await _frames(3)
