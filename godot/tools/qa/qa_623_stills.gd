extends "res://tools/qa/qa_base.gd"

## Piece 623 scratch capture: the Cove sign plate in the 170-06 boot camera,
## the spawn chase camera, the Cove arch path/walk views, the 170-09 bridge
## view and the Hollow crown. Windowed D3D12, HUD hidden. Evidence only; not
## guarded, not in the suite.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --qa-no-focus-pause --script res://tools/qa/qa_623_stills.gd -- <out dir>
## Prefix: env S623_PREFIX (default "623").
## Shots: env S623_SHOTS (comma list of 17006,spawn,archpath,archwalk,bridge,crown;
##   default all). Env S623_TAG appends a tag to every still name.
## Diagnostic only: env S623_HIDE (comma list; a world child whose name contains
##   one of these is hidden for the 170-06 shot).

const W := 1920
const H := 1050
const PLATE_W := 11.26
const PLATE_H := 6.32


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	var prefix := OS.get_environment("S623_PREFIX")
	if prefix.is_empty():
		prefix = "623"
	var tag := OS.get_environment("S623_TAG")
	var shots := OS.get_environment("S623_SHOTS")
	if shots.is_empty():
		shots = "17006,spawn,archpath,archwalk,bridge,crown"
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
	var suffix := "" if tag.is_empty() else ("-" + tag)
	if want.has("17006"):
		await _shot_17006(prefix + suffix)
	if want.has("spawn"):
		await _shot_spawn(prefix + suffix)
	if want.has("archpath"):
		await _shot_arch(tree, prefix + suffix, Vector2(-20.4, 2.0), Vector3(-31.2, 4.63, -6.3), 76.0, "cove-arch-path")
	if want.has("archwalk"):
		await _shot_arch(tree, prefix + suffix, Vector2(-23.5, 2.0), Vector3(-29.0, 1.25, 2.23), 70.0, "cove-arch-walk")
	if want.has("tree15"):
		await _shot_tree15(tree, prefix + suffix)
	if want.has("pick27"):
		await _shot_pick27(tree, prefix + suffix)
	if want.has("market"):
		await _shot_market(tree, prefix + suffix)
	if want.has("bridge"):
		await _shot_bridge(tree, prefix + suffix)
	if want.has("crown"):
		await _shot_crown(tree, prefix + suffix)
	print("V623_DONE")
	_complete()


func _world_list() -> void:
	var w: Node = game.world
	print("V623_WORLD children=%d" % w.get_child_count())
	for ch in w.get_children():
		var at := Vector3.ZERO
		if ch is Node3D:
			at = (ch as Node3D).global_position
		print("V623_NODE %s class=%s at=(%.2f,%.2f,%.2f)" % [String(ch.name), ch.get_class(), at.x, at.y, at.z])


func _apply_hide() -> void:
	var hide := OS.get_environment("S623_HIDE")
	if hide.is_empty():
		return
	var keys := hide.split(",")
	var stack: Array = [game.world]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if cur != game.world and cur is Node3D:
			for k in keys:
				if String(cur.name).contains(k):
					(cur as Node3D).visible = false
					print("V623_HIDE %s" % String(cur.get_path()))
					break
	if OS.get_environment("S623_HIDE_MM") == "1":
		for ch in game.world.get_children():
			if ch is MultiMeshInstance3D:
				var mm := (ch as MultiMeshInstance3D).multimesh
				if mm != null and (mm.instance_count == 22 or mm.instance_count == 12):
					(ch as Node3D).visible = false
					print("V623_HIDE_MM %s count=%d" % [String(ch.name), mm.instance_count])


func _diag(tag: String) -> void:
	var cam: Camera3D = explorer.camera
	if not cam.is_current():
		return
	var plate: MeshInstance3D = null
	var arch: Node3D = null
	for a in game.island.portals:
		if String(a.get_meta("destination", "")) == "cove":
			arch = a
			plate = a.get_meta("title_plate", null) as MeshInstance3D
	print("V623_CAM %s pos=(%.3f,%.3f,%.3f) fov=%.1f" % [tag, cam.global_position.x, cam.global_position.y,
		cam.global_position.z, cam.fov])
	if plate != null:
		var c: Vector3 = plate.global_position
		var right: Vector3 = cam.global_transform.basis.x
		var up: Vector3 = cam.global_transform.basis.y
		var p0: Vector2 = cam.unproject_position(c)
		var rx: float = cam.unproject_position(c + right * 5.63).x - p0.x
		var ry: float = cam.unproject_position(c + up * 3.16).y - p0.y
		print("V623_PLATE centre=(%.3f,%.3f,%.3f) screen=(%.1f,%.1f) half_w_px=%.1f half_h_px=%.1f box=[%.1f..%.1f,%.1f..%.1f]" % [
			c.x, c.y, c.z, p0.x, p0.y, absf(rx), absf(ry),
			p0.x - absf(rx), p0.x + absf(rx), p0.y - absf(ry), p0.y + absf(ry)])
	if arch != null:
		print("V623_ARCH at=(%.3f,%.3f,%.3f) titleshift=(%.3f,%.3f)" % [arch.global_position.x,
			arch.global_position.y, arch.global_position.z,
			(arch.get_meta("title_plate") as MeshInstance3D).global_position.x - arch.global_position.x,
			(arch.get_meta("title_plate") as MeshInstance3D).global_position.z - arch.global_position.z])
	var spire: Node3D = game.world.find_child("MarketLanternSpire", false, false) as Node3D
	if spire != null:
		_bbox_screen(cam, "SPIRE", spire, Vector3(-1.33, -0.14, -1.34), Vector3(1.33, 9.26, 1.34))
	var st: Node3D = game.world.find_child("star_tree_alpha8", false, false) as Node3D
	if st != null:
		var trunk := st.find_child("trunk", true, false) as MeshInstance3D
		if trunk != null:
			var bb: AABB = trunk.mesh.get_aabb()
			_bbox_screen(cam, "TRUNK", trunk, bb.position, bb.end)
		var mn := Vector3(1e9, 1e9, 1e9)
		var mx := Vector3(-1e9, -1e9, -1e9)
		for m in st.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			if mi.mesh == null or not mi.is_visible_in_tree():
				continue
			var b: AABB = mi.global_transform * mi.mesh.get_aabb()
			mn = Vector3(minf(mn.x, b.position.x), minf(mn.y, b.position.y), minf(mn.z, b.position.z))
			mx = Vector3(maxf(mx.x, b.end.x), maxf(mx.y, b.end.y), maxf(mx.z, b.end.z))
		_bbox_screen(cam, "STARTREE_ALL", st, mn - st.global_position, mx - st.global_position)
	var pw: Node3D = game.world.find_child("PondBridgeRead", false, false) as Node3D
	if pw != null:
		print("V623_GATE pondbridge at=(%.2f,%.2f,%.2f)" % [pw.global_position.x, pw.global_position.y, pw.global_position.z])
	var w: Node = game.world
	if w.has_method("arch_point"):
		var gp: Vector3 = w.arch_point()
		var sp: Vector2 = cam.unproject_position(gp)
		print("V623_GATE arch_point=(%.3f,%.3f,%.3f) screen=(%.1f,%.1f)" % [gp.x, gp.y, gp.z, sp.x, sp.y])
	if OS.get_environment("S623_DIAG") == "1":
		# Every world descendant that projects into the plate area on screen
		# (canvas coordinates: 1185x648, plate dark field [516..607, 222..273]).
		var stack: Array = [w]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			for ch in cur.get_children():
				stack.append(ch)
			if cur == w or not (cur is Node3D):
				continue
			var n3 := cur as Node3D
			if not n3.is_visible_in_tree():
				continue
			var is_mesh := cur is MeshInstance3D or cur is MultiMeshInstance3D or cur is Label3D
			if not is_mesh:
				continue
			var wp: Vector3 = n3.global_position
			if cam.is_position_behind(wp):
				continue
			var sp: Vector2 = cam.unproject_position(wp)
			if sp.x > 490.0 and sp.x < 700.0 and sp.y > 190.0 and sp.y < 320.0:
				var d: float = cam.global_position.distance_to(wp)
				if d < 70.0:
					print("V623_NEAR %s [%s/%s] at=(%.2f,%.2f,%.2f) screen=(%.1f,%.1f) dist=%.1f" % [
						String(n3.get_path()), String(cur.get_parent().name), cur.get_class(),
						wp.x, wp.y, wp.z, sp.x, sp.y, d])


func _w2(cam: Camera3D, wp: Vector3) -> Vector2:
	var s: Vector2 = cam.unproject_position(wp)
	return Vector2(s.x * 1920.0 / 1185.0, s.y * 1050.0 / 648.0)


func _proj(cam: Camera3D) -> void:
	# S623_PROJ="x,z;x,z;..." (plan positions): projected window box of the
	# market lantern spire there (local half-width 1.30 at the eave y 5.52,
	# 1.16 at the eave drops y 5.04, 0.915 at the banner hem y 4.19, 0.25 at
	# the shaft). Window coordinates are 1920x1050.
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
				print("V623_PL %s at=(%.3f,%.3f,%.3f) box=[%.1f..%.1f, %.1f..%.1f]" % [
					String(a.get_meta("destination")), c.x, c.y, c.z, p0.x - rx, p0.x + rx, p0.y - ry, p0.y + ry])
	var proj := OS.get_environment("S623_PROJ")
	if proj.is_empty():
		return
	for pair in proj.split(";"):
		var parts := pair.split(",")
		if parts.size() < 2:
			continue
		var sx := float(parts[0])
		var sz := float(parts[1])
		var gy: float = float(game.world.height_at(sx, sz))
		var txt := ""
		for band in [[1.30, 5.52, 6.56, "roof"], [1.16, 5.04, 5.20, "drop"], [0.915, 4.13, 5.49, "banner"], [0.25, 0.0, 4.90, "shaft"]]:
			var hw: float = float(band[0])
			var y0: float = float(band[1])
			var y1: float = float(band[2])
			var x0 := 1e9
			var x1 := -1e9
			var r0 := 1e9
			var r1 := -1e9
			for szs in [-1.0, 1.0]:
				for sxs in [-1.0, 0.0, 1.0]:
					for yy in [y0, y1]:
						var p := _w2(cam, Vector3(sx + sxs * hw, gy + yy, sz + szs * hw))
						x0 = minf(x0, p.x)
						x1 = maxf(x1, p.x)
						r0 = minf(r0, p.y)
						r1 = maxf(r1, p.y)
			txt += " %s x=%.0f..%.0f rows=%.0f..%.0f" % [String(band[3]), x0, x1, r0, r1]
		print("V623_SP (%.2f,%.2f) ground=%.3f%s" % [sx, sz, gy, txt])


func _bbox_screen(cam: Camera3D, tag: String, node: Node3D, mn: Vector3, mx: Vector3) -> void:
	var x0 := 1e9
	var x1 := -1e9
	var y0 := 1e9
	var y1 := -1e9
	for i in 8:
		var p := Vector3(mx.x if (i & 1) != 0 else mn.x, mx.y if (i & 2) != 0 else mn.y, mx.z if (i & 4) != 0 else mn.z)
		var wp: Vector3 = node.global_transform * p
		var sp: Vector2 = cam.unproject_position(wp)
		x0 = minf(x0, sp.x)
		x1 = maxf(x1, sp.x)
		y0 = minf(y0, sp.y)
		y1 = maxf(y1, sp.y)
	print("V623_BBOX %s screen=[%.1f..%.1f, %.1f..%.1f]" % [tag, x0, x1, y0, y1])


func _shot_17006(name: String) -> void:
	# The boot still 170-06 camera from godot/world/qa_170_build.gd: child at the
	# hub return point (21, -1, 2), faces the hub middle (0, 0, 0), third-person
	# chase camera, fov 70, 1920x1050.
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
	if OS.get_environment("S623_DIAG") == "1":
		_world_list()
		_diag("17006")
		_dump_pickups()
	_proj(explorer.camera)
	_apply_hide()
	await _capture(name + "-170-06")
	print("V623_STILL %s-170-06 window=%s cam=(%.5f,%.5f,%.5f) child=(%.4f,%.4f,%.4f) fov=%.1f yaw=%.4f" % [
		name, str(root.size), explorer.camera.global_position.x, explorer.camera.global_position.y,
		explorer.camera.global_position.z, explorer.global_position.x, explorer.global_position.y,
		explorer.global_position.z, explorer.camera.fov, explorer.rotation.y])


func _shot_spawn(name: String) -> void:
	# The spawn chase camera (622-arrival-spawn): the child on the arrival path,
	# third person, fov 70, 1920x1050.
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
	print("V623_STILL %s-arrival-spawn cam=(%.5f,%.5f,%.5f) child=(%.4f,%.4f,%.4f) fov=%.1f" % [
		name, explorer.camera.global_position.x, explorer.camera.global_position.y,
		explorer.camera.global_position.z, explorer.global_position.x, explorer.global_position.y,
		explorer.global_position.z, explorer.camera.fov])


func _shot_arch(tree: Node, name: String, at: Vector2, target: Vector3, fov: float, key: String) -> void:
	root.size = Vector2i(W, H)
	await _frames(4)
	var eye := Vector3(at.x, float(game.world.height_at(at.x, at.y)) + 1.5, at.y)
	await _shot(tree, eye, target, "%s-%s" % [name, key], fov)


func _shot_bridge(tree: Node, name: String) -> void:
	# Same free camera as boot still 170-09 (621a-bridge): from the bridge deck
	# toward the far-bank gate, fov 72, 1920x1050.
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


func _shot_tree15(tree: Node, name: String) -> void:
	# Player eye height (1.5 m) on the worn path south of the Star Tree, looking
	# at the tree: shows the trunk, face, workshop board/ornaments and vines.
	root.size = Vector2i(W, H)
	await _frames(4)
	var at := Vector2(1.1, 11.0)
	var eye := Vector3(at.x, float(game.world.height_at(at.x, at.y)) + 1.5, at.y)
	var target := Vector3(0.0, float(game.world.height_at(0.0, 5.4)) + 3.1, 5.4)
	await _shot(tree, eye, target, "%s-sun-tree-path-1p5m" % name, 70.0)


func _pickup_at(n: int) -> Vector3:
	var fp: Node = null
	if game.island != null:
		fp = game.island.get("fun_pass") as Node
	if fp == null:
		fp = game.world.find_child("FunPass", true, false)
	if fp == null:
		return Vector3.ZERO
	for ch in fp.get_children():
		if String(ch.name) == "FunPickup%d" % n and ch is Node3D:
			return (ch as Node3D).global_position
	return Vector3.ZERO


func _dump_pickups() -> void:
	# 623c: measured FunPass pickup positions (pickup27 + pickup33 trace).
	for n in [14, 27, 33, 39]:
		var p := _pickup_at(n)
		print("V623_PICK %d at=(%.4f,%.4f,%.4f)" % [n, p.x, p.y, p.z])


func _shot_pick27(tree: Node, name: String) -> void:
	# 623c: pickup27 (the pickup the spire hides from the PATH5 arrival camera)
	# seen at player eye height (1.5 m) from the worn path at (0.9, 2.0)
	# (PATHS[4] (0,5)->(1.5,0)) and again from the market lane at (5.5, 3.2)
	# (PATHS[4] (1.5,0)->(0.5,-7)).
	root.size = Vector2i(W, H)
	await _frames(4)
	var p := _pickup_at(27)
	for stand in [["path", Vector2(0.9, 2.0)], ["south", Vector2(1.36, -1.0)]]:
		var at: Vector2 = stand[1]
		var eye := Vector3(at.x, float(game.world.height_at(at.x, at.y)) + 1.5, at.y)
		print("V623_PICKUP27 at=(%.4f,%.4f,%.4f) stand=%s eye=(%.3f,%.3f,%.3f) dist=%.2f" % [
			p.x, p.y, p.z, String(stand[0]), eye.x, eye.y, eye.z, eye.distance_to(p)])
		await _shot(tree, eye, p, "%s-pickup27-%s-1p5m" % [name, String(stand[0])], 70.0)


func _shot_market(tree: Node, name: String) -> void:
	# 623c: the market lane and the Market Lantern Spire at player eye height
	# (1.5 m) from the north end of the worn bowed lane (x~7.05, z 10.2), looking
	# south down the aisle at the spire, fov 74.
	root.size = Vector2i(W, H)
	await _frames(4)
	var spire: Node3D = game.world.find_child("MarketLanternSpire", false, false) as Node3D
	var at := Vector2(7.08, 10.2)
	var eye := Vector3(at.x, float(game.world.height_at(at.x, at.y)) + 1.5, at.y)
	var sp := spire.global_position if spire != null else Vector3(4.6, 0.0, -1.4)
	var target := Vector3(sp.x, sp.y + 2.6, sp.z)
	print("V623_MARKET spire=(%.4f,%.4f,%.4f) eye=(%.3f,%.3f,%.3f) dist=%.2f" % [sp.x, sp.y, sp.z, eye.x, eye.y, eye.z, eye.distance_to(target)])
	await _shot(tree, eye, target, "%s-market-lane-1p5m" % name, 74.0)


func _shot_crown(tree: Node, name: String) -> void:
	root.size = Vector2i(1280, 720)
	await _frames(4)
	if game.island.id != "words":
		if not await _go("words"):
			print("V623_FAIL words")
			return
		await _seconds(1.0)
		if is_instance_valid(game.hud):
			game.hud.visible = false
	var island = game.island
	var at := Vector2(-14, -30)
	var gy: float = float(game.world.height_at(at.x, at.y)) if game.world.has_method("height_at") else float(island._terrain_height(at.x, at.y))
	var fwd := Vector2(0, -30) - at
	# Same stand as 621a-hollow-tree-crown: at (-14,-30) facing (0,0), 7.5 m.
	fwd = Vector2(14, 30).normalized()
	var eye := Vector3(at.x + fwd.x * 7.5, gy + 1.6, at.y + fwd.y * 7.5)
	var target := Vector3(at.x, gy + 6.6, at.y)
	await _shot(tree, eye, target, "%s-hollow-tree-crown" % name, 58.0)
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
	print("V623_STILL %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f) window=%s" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z, str(root.size)])
	cam.queue_free()
	await _frames(1)
