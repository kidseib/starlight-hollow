extends "res://tools/qa/qa_base.gd"

## Piece 625 evidence capture: 1920x1050 stills for the look pass (170-06 boot
## camera, 170-09 bridge view, Cove plate close-up, Cove arch from the worn path
## at 1.5 m, arrival spawn, Hollow crown at 7.5 m and 5.6 m) plus a diagnostic
## that names what covers given 170-06 pixels. Evidence only; not guarded, not
## in the suite.
##
## Run: godot --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
##   --path godot --script res://tools/qa/qa_625_stills.gd -- <out dir>
## Prefix: env S625_PREFIX (default "625").
## Shots: env S625_SHOTS (comma list of 17006,spawn,covepath,coveclose,bridge,
##   crown,crownclose; default all). Env S625_DIAG=1 prints projections and
##   pixel cover hits. Env S625_PIXELS="x,y;x,y;..." overrides 170-06 pixels.

const W := 1920
const H := 1050
const DEFAULT_PIXELS := "940,400;1160,380;985,380;977,365;1080,352;950,428"


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	var prefix := OS.get_environment("S625_PREFIX")
	if prefix.is_empty():
		prefix = "625"
	var shots := OS.get_environment("S625_SHOTS")
	if shots.is_empty():
		shots = "17006,spawn,covepath,coveclose,bridge,crown,crownclose"
	var want := shots.split(",")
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
	var tree: Node = game.get_tree().current_scene if game.get_tree().current_scene != null else game
	if want.has("17006"):
		await _shot_17006(prefix)
	if want.has("spawn"):
		await _shot_spawn(prefix)
	if want.has("covepath"):
		await _shot_arch(tree, prefix, Vector2(-20.4, 2.0), Vector3(-31.2, 4.63, -6.3), 76.0, "cove-arch-path")
	if want.has("coveclose"):
		await _shot_cove_close(tree, prefix)
	if want.has("bridge"):
		await _shot_bridge(tree, prefix)
	if want.has("crown") or want.has("crownclose"):
		await _shot_crowns(tree, prefix, want)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	print("V625_DONE")
	_complete()


func _w2(cam: Camera3D, wp: Vector3) -> Vector2:
	var s: Vector2 = cam.unproject_position(wp)
	return Vector2(s.x * W / 1185.0, s.y * H / 648.0)


func _screen_pt(cam: Camera3D, wp: Vector3) -> Vector2:
	var vp: Vector2i = root.get_visible_rect().size
	var s: Vector2 = cam.unproject_position(wp)
	return Vector2(s.x * W / float(vp.x), s.y * H / float(vp.y))


func _shot_17006(name: String) -> void:
	root.size = Vector2i(W, H)
	await _frames(4)
	explorer.set_active(true)
	explorer.global_position = Vector3(21.0, 0.0, 2.0)
	await _seconds(0.6)
	var hub_middle := Vector3.ZERO
	var hub_at: Vector3 = explorer.global_position
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = atan2(-(hub_middle.x - hub_at.x), -(hub_middle.z - hub_at.z))
	explorer.third_person = true
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(6)
	if OS.get_environment("S625_DIAG") == "1":
		_diag_17006(explorer.camera)
	await _capture(name + "-170-06")
	print("V625_STILL %s-170-06 window=%s cam=(%.5f,%.5f,%.5f) child=(%.4f,%.4f,%.4f) fov=%.1f yaw=%.4f" % [
		name, str(root.size), explorer.camera.global_position.x, explorer.camera.global_position.y,
		explorer.camera.global_position.z, explorer.global_position.x, explorer.global_position.y,
		explorer.global_position.z, explorer.camera.fov, explorer.rotation.y])


func _diag_17006(cam: Camera3D) -> void:
	# Plates, for reference.
	for a in game.island.portals:
		if String(a.get_meta("destination", "")) in ["cove", "grove"]:
			var pl: MeshInstance3D = a.get_meta("title_plate", null) as MeshInstance3D
			if pl != null:
				var c: Vector3 = pl.global_position
				var r: Vector3 = cam.global_transform.basis.x
				var u: Vector3 = cam.global_transform.basis.y
				var p0 := _w2(cam, c)
				var rx: float = absf(_w2(cam, c + r * 5.63).x - p0.x)
				var ry: float = absf(_w2(cam, c + u * 3.16).y - p0.y)
				print("V625_PL %s at=(%.3f,%.3f,%.3f) box=[%.1f..%.1f, %.1f..%.1f]" % [
					String(a.get_meta("destination")), c.x, c.y, c.z, p0.x - rx, p0.x + rx, p0.y - ry, p0.y + ry])
	# Named groups: bridge gate, crest, threshold, pines, market spire, sun gate.
	for g in ["bridge_arch", "bridge_crest", "bridge_threshold"]:
		for n in get_nodes_in_group(g):
			if n is Node3D and (n as Node3D).is_visible_in_tree():
				var wp: Vector3 = (n as Node3D).global_position
				var sp := _w2(cam, wp)
				if sp.x > 550.0 and sp.x < 1500.0 and sp.y > 0.0 and sp.y < 650.0:
					print("V625_GRP %s %s at=(%.2f,%.2f,%.2f) screen=(%.1f,%.1f) dist=%.1f" % [
						g, String(n.get_path()), wp.x, wp.y, wp.z, sp.x, sp.y,
						cam.global_position.distance_to(wp)])
	# Pines: every MeshInstance3D whose path holds Pine.
	var stack: Array = [game.world]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if cur is MeshInstance3D and String(cur.get_path()).contains("Pine"):
			var n3 := cur as Node3D
			if n3.is_visible_in_tree():
				var wp: Vector3 = n3.global_position
				if cam.global_position.distance_to(wp) < 70.0:
					var sp := _w2(cam, wp)
					if sp.x > 600.0 and sp.x < 1500.0 and sp.y > 250.0 and sp.y < 520.0:
						print("V625_PINE %s at=(%.2f,%.2f,%.2f) screen=(%.1f,%.1f) dist=%.1f" % [
							String(n3.get_path()), wp.x, wp.y, wp.z, sp.x, sp.y,
							cam.global_position.distance_to(wp)])
	# Pixel cover: which visible mesh AABB boxes contain the pixel.
	var pixels := OS.get_environment("S625_PIXELS")
	if pixels.is_empty():
		pixels = DEFAULT_PIXELS
	for pair in pixels.split(";"):
		var parts := pair.split(",")
		if parts.size() < 2:
			continue
		var px := float(parts[0])
		var py := float(parts[1])
		print("V625_PIXEL (%.0f,%.0f)" % [px, py])
		_ray_hit(cam, px, py)
		var st2: Array = [game.world]
		while not st2.is_empty():
			var cur: Node = st2.pop_back()
			for ch in cur.get_children():
				st2.append(ch)
			if not (cur is MeshInstance3D or cur is MultiMeshInstance3D):
				continue
			var n3 := cur as Node3D
			if n3 == game.world or not n3.is_visible_in_tree():
				continue
			var box: AABB = n3.global_transform * (cur as VisualInstance3D).get_aabb()
			var x0 := 1e9
			var x1 := -1e9
			var y0 := 1e9
			var y1 := -1e9
			var behind := 0
			for i in 8:
				var p := Vector3(box.end.x if (i & 1) != 0 else box.position.x,
					box.end.y if (i & 2) != 0 else box.position.y,
					box.end.z if (i & 4) != 0 else box.position.z)
				if cam.is_position_behind(p):
					behind += 1
				var s := _w2(cam, p)
				x0 = minf(x0, s.x)
				x1 = maxf(x1, s.x)
				y0 = minf(y0, s.y)
				y1 = maxf(y1, s.y)
			if behind == 8:
				continue
			if px >= x0 and px <= x1 and py >= y0 and py <= y1:
				var d: float = cam.global_position.distance_to(box.get_center())
				var size: float = box.size.length()
				if d < 75.0 and size < 45.0:
					print("V625_HIT %s [%s] at=(%.2f,%.2f,%.2f) size=%.1f d=%.1f box=[%.0f..%.0f,%.0f..%.0f]" % [
						String(n3.get_path()), cur.get_class(), box.get_center().x, box.get_center().y,
						box.get_center().z, size, d, x0, x1, y0, y1])


func _ray_hit(cam: Camera3D, px: float, py: float) -> void:
	var best_all := 1e9
	var best_all_path := ""
	var best_all_pos := Vector3.ZERO
	var cands: Dictionary = {}
	for ox in [-2.0, 0.0, 2.0]:
		for oy in [-2.0, 0.0, 2.0]:
			var r: Array = _ray_hit_one(cam, px + ox, py + oy)
			if float(r[0]) < best_all:
				best_all = float(r[0])
				best_all_path = String(r[1])
				best_all_pos = r[3]
			for c in r[2]:
				cands[String(c)] = true
	var cl: Array = cands.keys()
	cl.sort()
	print("V625_RAYHIT t=%.2f at=(%.2f,%.2f,%.2f) %s cands=%s" % [best_all, best_all_pos.x, best_all_pos.y, best_all_pos.z, best_all_path, str(cl.slice(0, 8))])


func _ray_hit_one(cam: Camera3D, px: float, py: float) -> Array:
	var vp_size: Vector2 = root.get_visible_rect().size
	var vp_pt := Vector2(px * vp_size.x / float(W), py * vp_size.y / float(H))
	var origin: Vector3 = cam.global_position
	var dir: Vector3 = cam.project_ray_normal(vp_pt)
	var best_t := 1e9
	var best_path := ""
	var best_world := Vector3.ZERO
	var cand: Array = []
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if not (cur is MeshInstance3D):
			continue
		var mi := cur as MeshInstance3D
		if mi == game.world or mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var xf: Transform3D = mi.global_transform
		var inv: Transform3D = xf.affine_inverse()
		var o: Vector3 = inv * origin
		var d: Vector3 = inv.basis * dir
		var box: AABB = mi.get_aabb()
		var t0 := 0.0
		var t1 := best_t
		var miss := false
		for axis in 3:
			var od: float = o[axis]
			var dd: float = d[axis]
			var mn: float = box.position[axis]
			var mx: float = box.end[axis]
			if absf(dd) < 1e-9:
				if od < mn or od > mx:
					miss = true
					break
				continue
			var ta: float = (mn - od) / dd
			var tb: float = (mx - od) / dd
			if ta > tb:
				var tmp := ta
				ta = tb
				tb = tmp
			t0 = maxf(t0, ta)
			t1 = minf(t1, tb)
			if t0 > t1:
				miss = true
				break
		if miss or t1 > 70.0:
			continue
		if cand.size() < 12:
			cand.append(String(mi.get_path()))
		var faces: PackedVector3Array = mi.mesh.get_faces()
		for i in range(0, faces.size(), 3):
			var hit: Variant = Geometry3D.ray_intersects_triangle(o, d, faces[i], faces[i + 1], faces[i + 2])
			if hit == null:
				continue
			var hp: Vector3 = hit
			var t: float = (hp - o).length() / maxf(d.length(), 1e-9)
			if t < best_t:
				best_t = t
				best_path = String(mi.get_path())
				best_world = xf * hp
	return [best_t, best_path, cand, best_world]


func _shot_spawn(name: String) -> void:
	root.size = Vector2i(W, H)
	await _frames(4)
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, float(game.world.height_at(0.0, 30.0)) + 0.12, 30.0)
	explorer.rotation.y = 0.0
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	await _seconds(0.8)
	explorer.camera.make_current()
	await _frames(6)
	await _capture(name + "-arrival-spawn")
	print("V625_STILL %s-arrival-spawn cam=(%.5f,%.5f,%.5f) child=(%.4f,%.4f,%.4f) fov=%.1f" % [
		name, explorer.camera.global_position.x, explorer.camera.global_position.y,
		explorer.camera.global_position.z, explorer.global_position.x, explorer.global_position.y,
		explorer.global_position.z, explorer.camera.fov])


func _shot_arch(tree: Node, name: String, at: Vector2, target: Vector3, fov: float, key: String) -> void:
	root.size = Vector2i(W, H)
	await _frames(4)
	var eye := Vector3(at.x, float(game.world.height_at(at.x, at.y)) + 1.5, at.y)
	await _shot(tree, eye, target, "%s-%s" % [name, key], fov)


func _cove_plate_pos() -> Vector3:
	for arch: Node in game.island.portals:
		if String(arch.get_meta("destination")) == "cove":
			return (arch.get_meta("title_plate") as MeshInstance3D).global_position
	return Vector3(-33.1, 6.5, 2.2)


func _shot_cove_close(tree: Node, name: String) -> void:
	# The 621a/622-sign-cove-plate close-up: eye 4.5 m east, 11 m south of the
	# plate, 1.5 m above ground, looking at the plate 0.4 m below its centre.
	root.size = Vector2i(W, H)
	await _frames(4)
	var cove_c := _cove_plate_pos()
	var ex := cove_c.x + 4.5
	var ez := cove_c.z + 11.0
	var eye := Vector3(ex, float(game.world.height_at(ex, ez)) + 1.5, ez)
	var target := cove_c + Vector3(0, -0.4, 0)
	if OS.get_environment("S625_DIAG") == "1":
		_cove_cam = Camera3D.new()
		_cove_cam.fov = 60.0
		_cove_cam.near = 0.05
		_cove_cam.far = 600.0
		tree.add_child(_cove_cam)
		_cove_cam.global_position = eye
		_cove_cam.look_at(target, Vector3.UP)
		_cove_cam.make_current()
		await _frames(3)
		_diag_cove_close(_cove_cam, cove_c)
		if OS.get_environment("S625_SCAN") != "":
			for sx in [1150.0, 1154.0, 1158.0, 1160.0, 1162.0, 1164.0, 1166.0, 1170.0, 1176.0]:
				print("V625_SCANX (%.0f,380)" % sx)
				_ray_hit(_cove_cam, sx, 380.0)
		_cove_cam.queue_free()
		await _frames(1)
	await _shot(tree, eye, target, "%s-sign-cove-plate" % name, 60.0)
	print("V625_STILL %s-sign-cove-plate eye=(%.3f,%.3f,%.3f) target=(%.3f,%.3f,%.3f)" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z])


var _cove_cam: Camera3D


func _diag_cove_close(cam: Camera3D, cove_c: Vector3) -> void:
	for pair in String(OS.get_environment("S625_COVEPIX") if OS.get_environment("S625_COVEPIX") != "" else "600,500;660,380;1310,680;1290,650;1280,710").split(";"):
		var parts := pair.split(",")
		if parts.size() >= 2:
			print("V625_COVEPIXEL (%s,%s)" % [parts[0], parts[1]])
			_ray_hit(cam, float(parts[0]), float(parts[1]))
	if OS.get_environment("S625_SCAN") != "":
		for sx in [1150.0, 1154.0, 1158.0, 1160.0, 1162.0, 1164.0, 1166.0, 1170.0, 1176.0]:
			print("V625_SCANX (%.0f,380)" % sx)
			_ray_hit(cam, sx, 380.0)
	# Plate box in 1920x1050.
	var r: Vector3 = cam.global_transform.basis.x
	var u: Vector3 = cam.global_transform.basis.y
	var p0 := _w2(cam, cove_c)
	var rx: float = absf(_w2(cam, cove_c + r * 5.63).x - p0.x)
	var ry: float = absf(_w2(cam, cove_c + u * 3.16).y - p0.y)
	print("V625_COVEPL box=[%.1f..%.1f, %.1f..%.1f]" % [p0.x - rx, p0.x + rx, p0.y - ry, p0.y + ry])
	var eye: Vector3 = cam.global_position
	if OS.get_environment("S625_ARCH") == "1":
		var st2: Array = [game]
		while not st2.is_empty():
			var c2: Node = st2.pop_back()
			for ch2 in c2.get_children():
				st2.append(ch2)
			if not (c2 is MeshInstance3D) or not String(c2.get_path()).contains("island-arch"):
				continue
			var m2 := c2 as MeshInstance3D
			var bb: AABB = m2.global_transform * m2.get_aabb()
			var sb0 := _w2(cam, Vector3(bb.position.x, bb.position.y, bb.position.z))
			print("V625_ARCH %s pos=(%.2f,%.2f,%.2f) scale=%s aabb=[%.2f..%.2f, %.2f..%.2f, %.2f..%.2f] d=%.1f top_screen=(%.0f,%.0f)" % [
				String(m2.get_path()), m2.global_position.x, m2.global_position.y, m2.global_position.z,
				str(m2.global_transform.basis.get_scale()),
				bb.position.x, bb.end.x, bb.position.y, bb.end.y, bb.position.z, bb.end.z,
				eye.distance_to(bb.get_center()), _w2(cam, Vector3(bb.get_center().x, bb.end.y, bb.get_center().z)).x, _w2(cam, Vector3(bb.get_center().x, bb.end.y, bb.get_center().z)).y])
	# Pines and world meshes near the line eye -> plate.
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if not (cur is MeshInstance3D or cur is MultiMeshInstance3D):
			continue
		var n3 := cur as Node3D
		if n3 == game.world or not n3.is_visible_in_tree():
			continue
		var box: AABB = n3.global_transform * (cur as VisualInstance3D).get_aabb()
		var ctr: Vector3 = box.get_center()
		var d: float = eye.distance_to(ctr)
		if d > 45.0 or box.size.length() > 20.0:
			continue
		var sp := _w2(cam, ctr)
		if sp.x > 250.0 and sp.x < 1500.0 and sp.y > 150.0 and sp.y < 900.0:
			var path := String(n3.get_path())
			if path.contains("Pine") or path.contains("PondBridgeRead") or path.contains("MeadowSunGate") or box.size.length() > 1.5:
				print("V625_CLOSE %s [%s] at=(%.2f,%.2f,%.2f) size=%.2f d=%.1f screen=(%.0f,%.0f)" % [
					path, cur.get_class(), ctr.x, ctr.y, ctr.z, box.size.length(), d, sp.x, sp.y])


func _shot_bridge(tree: Node, name: String) -> void:
	root.size = Vector2i(W, H)
	await _frames(4)
	var lantern: Node = game.find_child("BridgeLantern", true, false)
	if is_instance_valid(lantern):
		var ln: Node = lantern.get_parent().get_parent()
		ln._apply_bridge_lantern(true, false)
	var meadow_node: Node = game.world
	var gate: Vector3 = meadow_node.arch_point()
	var toward_deck := Vector3(PondBridgeFrame.CENTRE.x - gate.x, 0.0, PondBridgeFrame.CENTRE.z - gate.z).normalized()
	var stand: Vector3 = gate + toward_deck * 4.4 - Vector3(toward_deck.z, 0.0, -toward_deck.x) * 0.70
	var drop: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		Vector3(stand.x, stand.y + 8.0, stand.z), Vector3(stand.x, stand.y - 8.0, stand.z), 1)
	var floor: Dictionary = explorer.get_world_3d().direct_space_state.intersect_ray(drop)
	stand.y = (float(floor.position.y) if not floor.is_empty() else float(meadow_node.height_at(stand.x, stand.z))) + 0.06
	var eye_a: Vector3 = gate + toward_deck * 7.8
	eye_a.y = stand.y + 2.9
	var target_a := Vector3(gate.x, float(meadow_node.height_at(gate.x, gate.z)) + 1.1, gate.z)
	await _shot(tree, eye_a, target_a, "%s-170-09-bridge" % name, 72.0)
	print("V625_STILL %s-170-09-bridge gate=(%.3f,%.3f,%.3f)" % [name, gate.x, gate.y, gate.z])


func _shot_crowns(tree: Node, name: String, want: PackedStringArray) -> void:
	root.size = Vector2i(W, H)
	await _frames(4)
	if game.island.id != "words":
		if not await _go("words"):
			print("V625_FAIL words")
			return
		await _seconds(1.0)
		if is_instance_valid(game.hud):
			game.hud.visible = false
	var island = game.island
	if OS.get_environment("S625_CROWNDIAG") == "1":
		var ctr := Vector3(-14.0, float(game.world.height_at(-14.0, -30.0)) + 8.5, -30.0)
		var stack2: Array = [game]
		while not stack2.is_empty():
			var cur2: Node = stack2.pop_back()
			for ch3 in cur2.get_children():
				stack2.append(ch3)
			if not (cur2 is MeshInstance3D):
				continue
			var mi2 := cur2 as MeshInstance3D
			if mi2.mesh == null:
				continue
			var bb2: AABB = mi2.global_transform * mi2.get_aabb()
			if not String(mi2.get_path()).contains("words-puzzles") or not mi2.is_visible_in_tree():
				continue
			var mat2 := mi2.get_active_material(0) as StandardMaterial3D
			print("V625_CROWN %s vis=%s ctr=(%.2f,%.2f,%.2f) size=%.2f mat=%s albedo=%s em=%s em_on=%s par=%s" % [
				String(mi2.get_path()), str(mi2.is_visible_in_tree()), bb2.get_center().x, bb2.get_center().y, bb2.get_center().z, bb2.size.length(),
				("null" if mat2 == null else mat2.resource_name), ("null" if mat2 == null else str(mat2.albedo_color)),
				("null" if mat2 == null else str(mat2.emission)), ("null" if mat2 == null else str(mat2.emission_enabled)), String(mi2.get_parent().name)])
	var at := Vector2(-14, -30)
	var gy: float = float(game.world.height_at(at.x, at.y)) if game.world.has_method("height_at") else float(island._terrain_height(at.x, at.y))
	var fwd := Vector2(14, 30).normalized()
	if want.has("crown"):
		var eye := Vector3(at.x + fwd.x * 7.5, gy + 1.6, at.y + fwd.y * 7.5)
		await _shot(tree, eye, Vector3(at.x, gy + 6.6, at.y), "%s-hollow-tree-crown" % name, 58.0)
	if want.has("crownclose"):
		var eye2 := Vector3(at.x + fwd.x * 5.6, float(game.world.height_at(at.x + fwd.x * 5.6, at.y + fwd.y * 5.6)) + 1.6, at.y + fwd.y * 5.6)
		await _shot(tree, eye2, Vector3(at.x, gy + 6.9, at.y), "%s-hollow-tree-crown-close" % name, 58.0)
	await _go("meadow")
	await _seconds(0.8)


func _shot(tree: Node, eye: Vector3, target: Vector3, name: String, fov: float) -> void:
	var cam := Camera3D.new()
	cam.fov = fov
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.make_current()
	await _frames(6)
	await _capture(name)
	print("V625_STILL %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f) window=%s" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z, str(root.size)])
	cam.queue_free()
	await _frames(1)
