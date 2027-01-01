extends "res://tools/qa/qa_base.gd"

## Piece 743 audit scan: lists visible props and StaticBody3D bodies in Hollow
## (around the court), the Grove roll stand area and Peaks, so the audit can
## choose its own solid-prop walk list.

func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_play()
		await _frames(2)
	_play()
	await _seconds(0.4)
	game.hud.visible = false
	await _frames(6)
	print("QA743 scan start display=%s version=%s" % [DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?"))])
	await _scan_zone("hollow", Vector3(10.0, 0.0, 23.0), 18.0)
	await _scan_zone("grove", Vector3(34.0, 0.0, -5.0), 10.0)
	await _scan_zone("peaks", Vector3(0.0, 0.0, 0.0), 0.0)
	await _scan_zone("falls", Vector3(14.0, 0.0, 24.0), 4.0)
	_check(true, "743 scan finished")
	_complete()


func _play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_play()
	game.hud.visible = false


func _to_zone(id: String) -> bool:
	if is_instance_valid(game.island) and game.island.id == id:
		return true
	game._load_island(id)
	await _wait_island(id)
	return is_instance_valid(game.island) and game.island.id == id


func _aabb_text(box: AABB) -> String:
	return "min=(%.2f,%.2f,%.2f) max=(%.2f,%.2f,%.2f) size=(%.2f,%.2f,%.2f)" % [
		box.position.x, box.position.y, box.position.z,
		box.end.x, box.end.y, box.end.z, box.size.x, box.size.y, box.size.z]


func _scan_zone(id: String, centre: Vector3, radius: float) -> void:
	if not await _to_zone(id):
		print("QA743 scan zone=%s LOAD FAILED" % id)
		return
	var island = game.island
	print("QA743 scan zone=%s loaded" % id)
	var bodies: Array = island.find_children("*", "StaticBody3D", true, false)
	print("QA743 scan zone=%s bodies=%d" % [id, bodies.size()])
	for b in bodies:
		var body := b as StaticBody3D
		var shapes := body.find_children("*", "CollisionShape3D", true, false)
		var shapes_on: Array = []
		for s in shapes:
			if s is CollisionShape3D and not (s as CollisionShape3D).disabled:
				shapes_on.append(s)
		var box := AABB()
		var first := true
		for s2 in shapes:
			var cs := s2 as CollisionShape3D
			if cs == null or cs.shape == null:
				continue
			var sb: AABB = cs.global_transform * cs.shape.get_debug_mesh().get_aabb()
			if first:
				box = sb
				first = false
			else:
				box = box.merge(sb)
		var near := true
		if radius > 0.0:
			near = Vector2(body.global_position.x - centre.x, body.global_position.z - centre.z).length() <= radius + 6.0
		if near and (id != "hollow" or _relevant_body(String(body.name))):
			print("QA743 body zone=%s name=%s layer=%d shapes=%d enabled=%d pos=(%.2f,%.2f,%.2f) aabb=%s parent=%s" % [
				id, String(body.name), body.collision_layer, shapes.size(), shapes_on.size(),
				body.global_position.x, body.global_position.y, body.global_position.z, _aabb_text(box),
				String(body.get_parent().name) if body.get_parent() != null else "-"])
	# Visible props (mesh or multimesh) with a real size, near the focus point.
	if radius > 0.0:
		var stack: Array = [island]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			for ch in cur.get_children():
				stack.append(ch)
			if cur is MultiMeshInstance3D:
				var mmi := cur as MultiMeshInstance3D
				if mmi.multimesh == null or not mmi.is_visible_in_tree():
					continue
				var mmbox: AABB = mmi.global_transform * mmi.multimesh.get_aabb()
				_report_visible(id, mmi, mmbox, centre, radius, mmi.multimesh.instance_count)
			elif cur is MeshInstance3D:
				var mi := cur as MeshInstance3D
				if mi.mesh == null or not mi.is_visible_in_tree():
					continue
				var mbox: AABB = mi.global_transform * mi.mesh.get_aabb()
				_report_visible(id, mi, mbox, centre, radius, 1)


func _relevant_body(n: String) -> bool:
	if n.begins_with("MoonSolid") or n.begins_with("Hollow") or n.begins_with("Wish") or n.begins_with("Court") or n.begins_with("Orb"):
		return true
	if n == "WindPerchBody" or n == "LandmarkBody" or n == "Arch" or n.contains("Solid") or n.contains("Body"):
		return true
	return n == "Terrain" or n == "Ground" or n == "GroundBody" or n == "CourtBody"


func _report_visible(id: String, node: Node, box: AABB, centre: Vector3, radius: float, instances: int) -> void:
	if box.size.x > 30.0 or box.size.z > 30.0:
		return
	if box.size.y < 0.30:
		return
	var c := box.get_center()
	if Vector2(c.x - centre.x, c.z - centre.z).length() > radius:
		return
	var gname := String(node.name)
	print("QA743 vis zone=%s node=%s class=%s parent=%s instances=%d centre=(%.2f,%.2f,%.2f) aabb=%s" % [
		id, gname, node.get_class(), String(node.get_parent().name) if node.get_parent() != null else "-",
		instances, c.x, c.y, c.z, _aabb_text(box)])
