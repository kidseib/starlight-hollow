extends "res://tools/qa/qa_base.gd"

## Piece 632 evidence capture: 1920x1050 stills for the look pass (170-06 boot
## camera, 170-09 bridge view, Cove arch from the worn path at 1.5 m, Cove
## plate close-up, arrival spawn, Hollow crown at 7.5 m and 5.6 m) plus number
## prints for the record. Evidence only; not guarded, not in the suite.
##
## Run: godot --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
##   --path godot --script res://tools/qa/qa_632_stills.gd -- <out dir>
## Prefix: env S632_PREFIX (default "632").
## Shots: env S632_SHOTS (comma list of 17006,17009,covepath,coveclose,spawn,
##   crown,crownclose; default all).
## 170-09 camera: env S632_17009="d,h,fov,aim" (default after 632: 9.8,2.9,72,1.1;
##   the 621..625 stand was 7.8,2.9,72,1.1).
## Cove close-up stand: env S632_COVE="ox,oz,fov,aim_dy" (default after 632:
##   1.5,10.5,60,-0.4; the 621a..625 stand was 4.5,11.0,60,-0.4).

const W := 1920
const H := 1050


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	var prefix := OS.get_environment("S632_PREFIX")
	if prefix.is_empty():
		prefix = "632"
	var shots := OS.get_environment("S632_SHOTS")
	if shots.is_empty():
		shots = "17006,17009,covepath,coveclose,spawn,crown,crownclose"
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
	if want.has("17009"):
		await _shot_bridge(tree, prefix)
	if want.has("covepath"):
		await _shot_arch(tree, prefix, Vector2(-20.4, 2.0), Vector3(-31.2, 4.63, -6.3), 76.0, "cove-arch-path")
	if want.has("coveclose"):
		await _shot_cove_close(tree, prefix)
	if want.has("spawn"):
		await _shot_spawn(prefix)
	if want.has("crown") or want.has("crownclose"):
		await _shot_crowns(tree, prefix, want)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	print("V632_DONE")
	_complete()


func _pt(cam: Camera3D, wp: Vector3) -> Vector2:
	var vp: Vector2 = Vector2(root.get_visible_rect().size)
	var s: Vector2 = cam.unproject_position(wp)
	return Vector2(s.x * W / 1185.0, s.y * H / 648.0)


func _plate_box(cam: Camera3D, c: Vector3, hw: float, hh: float) -> Rect2:
	var r: Vector3 = cam.global_transform.basis.x
	var u: Vector3 = cam.global_transform.basis.y
	var x0 := 1e9
	var x1 := -1e9
	var y0 := 1e9
	var y1 := -1e9
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var s := _pt(cam, c + r * (sx * hw) + u * (sy * hh))
			x0 = minf(x0, s.x)
			x1 = maxf(x1, s.x)
			y0 = minf(y0, s.y)
			y1 = maxf(y1, s.y)
	return Rect2(x0, y0, x1 - x0, y1 - y0)


func _print_plates(cam: Camera3D, tag: String) -> void:
	for a in game.island.portals:
		if String(a.get_meta("destination", "")) in ["cove", "grove"]:
			var pl: MeshInstance3D = a.get_meta("title_plate", null) as MeshInstance3D
			if pl != null:
				var b := _plate_box(cam, pl.global_position, 5.94, 3.16)
				print("V632_PL %s %s=[%.1f..%.1f, %.1f..%.1f] top_margin=%.1f" % [
					tag, String(a.get_meta("destination")), b.position.x, b.end.x, b.position.y, b.end.y, b.position.y])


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
	_print_plates(explorer.camera, "17006")
	var lantern: Node = game.find_child("RouteLure", true, false)
	if lantern == null:
		lantern = game.find_child("MeadowRouteLure", true, false)
	if is_instance_valid(lantern) and lantern.has_method("beacon_point"):
		var bp: Vector3 = lantern.beacon_point()
		var s := _pt(explorer.camera, bp)
		print("V632_BEACON at=(%.2f,%.2f,%.2f) screen=(%.1f,%.1f)" % [bp.x, bp.y, bp.z, s.x, s.y])
	var st := _find_tree("SunTree")
	if st != null:
		var bb: AABB = st.global_transform * (st as VisualInstance3D).get_aabb()
		var s2 := _pt(explorer.camera, Vector3(bb.get_center().x, bb.end.y, bb.get_center().z))
		print("V632_SUNTREE top_y=%.2f screen_top=(%.1f,%.1f)" % [bb.end.y, s2.x, s2.y])
	await _capture(name + "-170-06")
	print("V632_STILL %s-170-06 cam=(%.5f,%.5f,%.5f) child=(%.4f,%.4f,%.4f) fov=%.1f" % [
		name, explorer.camera.global_position.x, explorer.camera.global_position.y,
		explorer.camera.global_position.z, explorer.global_position.x, explorer.global_position.y,
		explorer.global_position.z, explorer.camera.fov])


func _find_tree(key: String) -> Node3D:
	var stack: Array = [game.world]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if cur is Node3D and String(cur.name).contains(key):
			return cur as Node3D
	return null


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
	print("V632_STILL %s-arrival-spawn" % name)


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
	root.size = Vector2i(W, H)
	await _frames(4)
	var spec := OS.get_environment("S632_COVE")
	if spec.is_empty():
		spec = "1.5,10.5,60,-0.4"
	var p := spec.split(",")
	var ox := float(p[0])
	var oz := float(p[1])
	var fov := float(p[2])
	var aim_dy := float(p[3])
	var cove_c := _cove_plate_pos()
	var ex := cove_c.x + ox
	var ez := cove_c.z + oz
	var eye := Vector3(ex, float(game.world.height_at(ex, ez)) + 1.5, ez)
	var target := cove_c + Vector3(0, aim_dy, 0)
	var cam := Camera3D.new()
	cam.fov = fov
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.make_current()
	await _frames(3)
	_print_plates(cam, "coveclose")
	cam.queue_free()
	await _frames(1)
	await _shot(tree, eye, target, "%s-sign-cove-plate" % name, fov)
	print("V632_STILL %s-sign-cove-plate eye=(%.3f,%.3f,%.3f) target=(%.3f,%.3f,%.3f) fov=%.0f" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z, fov])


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
	# Same stand as the 170-09 boot still: she is on the planks, facing the gate.
	explorer.set_active(true)
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = stand
	explorer.rotation.y = atan2(-(gate.x - stand.x), -(gate.z - stand.z))
	await _seconds(0.8)
	explorer.velocity = Vector3.ZERO
	var spec := OS.get_environment("S632_17009")
	if spec.is_empty():
		spec = "9.8,2.9,72,1.1"
	var p := spec.split(",")
	var d := float(p[0])
	var h := float(p[1])
	var fov := float(p[2])
	var aim := float(p[3])
	var eye_a: Vector3 = gate + toward_deck * d
	eye_a.y = stand.y + h
	var target_a := Vector3(gate.x, float(meadow_node.height_at(gate.x, gate.z)) + aim, gate.z)
	var cam := Camera3D.new()
	cam.fov = fov
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = eye_a
	cam.look_at(target_a, Vector3.UP)
	cam.make_current()
	await _frames(3)
	_print_plates(cam, "17009")
	var child := _pt(cam, explorer.global_position + Vector3(0, 1.0, 0))
	var child_feet := _pt(cam, explorer.global_position)
	print("V632_BRIDGE d=%.1f h=%.1f fov=%.0f aim=%.1f child_at=(%.2f,%.2f,%.2f) head=(%.1f,%.1f) feet=(%.1f,%.1f)" % [d, h, fov, aim, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z, child.x, child.y, child_feet.x, child_feet.y])
	cam.queue_free()
	await _frames(1)
	await _shot(tree, eye_a, target_a, "%s-170-09-bridge" % name, fov)
	print("V632_STILL %s-170-09-bridge gate=(%.3f,%.3f,%.3f) cam=(%.2f,%.2f,%.2f)" % [name, gate.x, gate.y, gate.z, eye_a.x, eye_a.y, eye_a.z])


func _shot_crowns(tree: Node, name: String, want: PackedStringArray) -> void:
	root.size = Vector2i(W, H)
	await _frames(4)
	if game.island.id != "words":
		if not await _go("words"):
			print("V632_FAIL words")
			return
		await _seconds(1.0)
		if is_instance_valid(game.hud):
			game.hud.visible = false
	var island = game.island
	var at := Vector2(-14, -30)
	var gy: float = float(game.world.height_at(at.x, at.y)) if game.world.has_method("height_at") else float(island._terrain_height(at.x, at.y))
	var fwd := Vector2(14, 30).normalized()
	# Crown silhouette rows: every visible vertex of the words-puzzles meshes.
	if want.has("crown"):
		var eye := Vector3(at.x + fwd.x * 7.5, gy + 1.6, at.y + fwd.y * 7.5)
		var cam := Camera3D.new()
		cam.fov = 58.0
		cam.near = 0.05
		cam.far = 600.0
		tree.add_child(cam)
		cam.global_position = eye
		cam.look_at(Vector3(at.x, gy + 6.6, at.y), Vector3.UP)
		cam.make_current()
		await _frames(3)
		_crown_rows(cam, "crown7.5")
		cam.queue_free()
		await _frames(1)
		await _shot(tree, eye, Vector3(at.x, gy + 6.6, at.y), "%s-hollow-tree-crown" % name, 58.0)
	if want.has("crownclose"):
		var eye2 := Vector3(at.x + fwd.x * 5.6, float(game.world.height_at(at.x + fwd.x * 5.6, at.y + fwd.y * 5.6)) + 1.6, at.y + fwd.y * 5.6)
		var cam2 := Camera3D.new()
		cam2.fov = 58.0
		cam2.near = 0.05
		cam2.far = 600.0
		tree.add_child(cam2)
		cam2.global_position = eye2
		cam2.look_at(Vector3(at.x, gy + 6.9, at.y), Vector3.UP)
		cam2.make_current()
		await _frames(3)
		_crown_rows(cam2, "crown5.6")
		cam2.queue_free()
		await _frames(1)
		await _shot(tree, eye2, Vector3(at.x, gy + 6.9, at.y), "%s-hollow-tree-crown-close" % name, 58.0)
	await _go("meadow")
	await _seconds(0.8)


func _crown_rows(cam: Camera3D, tag: String) -> void:
	var tris := 0
	var top := 1e9
	var left := 1e9
	var right := -1e9
	var bottom := -1e9
	var stack: Array = [game]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			stack.append(ch)
		if not (cur is MeshInstance3D):
			continue
		var mi := cur as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree() or not String(mi.get_path()).contains("words-puzzles"):
			continue
		var xf: Transform3D = mi.global_transform
		for si in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null and (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0 else PackedInt32Array()
			tris += (idx.size() if idx.size() > 0 else verts.size()) / 3
			for v in verts:
				var wp: Vector3 = xf * v
				# crown only: above the trunk top (y > trunk top 6.4 + ground)
				if wp.y < 6.5:
					continue
				var s := _pt(cam, wp)
				top = minf(top, s.y)
				bottom = maxf(bottom, s.y)
				left = minf(left, s.x)
				right = maxf(right, s.x)
	print("V632_CROWN %s words-puzzles tris=%d crown_screen y=%.1f..%.1f x=%.1f..%.1f top_margin=%.1f" % [tag, tris, top, bottom, left, right, top])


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
	print("V632_STILL %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f) window=%s" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z, str(root.size)])
	cam.queue_free()
	await _frames(1)
