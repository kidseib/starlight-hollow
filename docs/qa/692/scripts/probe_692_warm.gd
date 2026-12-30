extends "res://tools/qa/qa_base.gd"

## Piece 692 audit probe (read-only): the 690d lit-gold pre-warm quad in
## RollStand._ready. Loads the Grove directly (no travel veil, no waiting), so
## the 3-frame warm window is observed from frame 0.
## Prints QA692_WARM lines.

const FLAG := "roll-grove"

var stand = null


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	game.hud.hide_menu()
	explorer.set_active(true)


func _settle() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	for i in 120:
		if explorer.is_on_floor() and explorer.velocity.length() < 0.6:
			break
		await _frames(2)


func _quads_under(node: Node) -> Array:
	var found: Array = []
	var stack: Array = [node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		if n is MeshInstance3D and n.mesh is QuadMesh:
			found.append(n)
	return found


func _ray_ground(x: float, z: float, exclude: Array = []) -> float:
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60.0, z), Vector3(x, -40.0, z), 1)
	if not exclude.is_empty():
		ray.exclude = exclude
	var hit: Dictionary = space.intersect_ray(ray)
	return float(hit.position.y) if not hit.is_empty() else -999.0


func _stand_rids(node: Node) -> Array:
	var rids: Array = []
	var stack: Array = [node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		if n is CollisionObject3D:
			rids.append(n.get_rid())
	return rids


func _scenario() -> void:
	await _settle()
	# Load the Grove synchronously so the stand's _ready (and the warm await) starts here.
	game._load_island("grove")
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	_check(stand != null, "Grove roll stand is in the world right after _load_island(\"grove\")")
	if stand == null:
		_complete()
		return
	var gx: float = stand.from_at.x
	var gz: float = stand.from_at.z
	var gy: float = stand.from_at.y
	var ground := _ray_ground(gx, gz)
	print("QA692_WARM stand_at=(%.3f, %.3f, %.3f) ground_ray_y=%.3f" % [gx, gy, gz, ground])
	var first: Array = _quads_under(stand)
	_check(first.size() == 1, "frame 0 after build: exactly one QuadMesh under the stand (found %d)" % first.size())
	var w = first[0] if first.size() == 1 else null
	if w != null:
		var q: QuadMesh = w.mesh
		var m = w.material_override
		_check(q.size.is_equal_approx(Vector2(0.02, 0.02)), "warm quad is 0.02 m x 0.02 m (%s)" % str(q.size))
		_check(m is StandardMaterial3D and m.emission_enabled and m.albedo_color.is_equal_approx(Color("#ffd489").lightened(0.12)),
			"warm material is the lit gold: emission on, albedo %s, energy %.2f, emission %s" % [
				str(m.albedo_color) if m is StandardMaterial3D else "?", float(m.emission_energy_multiplier) if m is StandardMaterial3D else -1.0,
				str(m.emission) if m is StandardMaterial3D else "?"])
		_check(w.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "warm quad casts no shadow")
		var gp: Vector3 = w.global_position
		print("QA692_WARM quad_pos=(%.3f, %.3f, %.3f) local=%s below_stand_ground=%.3f terrain_above_quad=%.3f" % [
			gp.x, gp.y, gp.z, str(w.position), gy - gp.y, ground - gp.y])
		_check(absf(gp.x - gx) < 0.001 and absf(gp.z - gz) < 0.001, "warm quad xz is the stand origin xz")
		_check(absf((gy - gp.y) - 0.4) < 0.001, "warm quad sits 0.40 m under the stand ground (%.3f)" % (gy - gp.y))
		_check(ground > -900.0 and ground - gp.y > 0.35, "ray incl. stand bodies hits %.3f m above the quad (first hit is the stone body, top at stand ground + 0.55)" % (ground - gp.y))
		var terrain_y := _ray_ground(gx, gz, _stand_rids(stand))
		print("QA692_WARM terrain_ray_y=%.3f terrain_above_quad=%.3f" % [terrain_y, terrain_y - gp.y])
		_check(terrain_y > -900.0 and terrain_y - gp.y > 0.35 and absf(terrain_y - gy) < 0.05, "without the stand bodies the surface at the stand xz is %.3f m (stand ground %.3f), %.3f m above the quad: the quad is under the ground" % [terrain_y, gy, terrain_y - gp.y])
		var cam = game.get_viewport().get_camera_3d()
		if cam != null:
			var cam_ground := _ray_ground(cam.global_position.x, cam.global_position.z)
			print("QA692_WARM camera_y=%.3f ground_under_camera=%.3f" % [cam.global_position.y, cam_ground])
	# Frame-by-frame lifetime.
	var seen_frames: Array = []
	for f in 10:
		await process_frame
		var qs: Array = _quads_under(stand)
		seen_frames.append(qs.size())
		if qs.is_empty():
			break
	print("QA692_WARM quad_count_per_frame=%s" % str(seen_frames))
	var alive_after: bool = is_instance_valid(w) and w.is_inside_tree()
	_check(not alive_after, "warm quad is freed after its 3 frames (alive=%s, counts %s)" % [str(alive_after), str(seen_frames)])
	_check(is_instance_valid(stand) and not stand.lit, "the stand is still unlit first run")
	# Lets the new island settle so its warm-up finishes, then reads the stand cost.
	await _seconds(1.0)
	var mc: Dictionary = stand.mesh_cost()
	print("QA692_WARM mesh_after draws=%d tris=%d" % [int(mc.draws), int(mc.tris)])
	_check(int(mc.draws) == 8 and int(mc.tris) == 1308, "after the warm frames the stand is 8 draws / 1,308 tris (gate log value; got %d / %d)" % [int(mc.draws), int(mc.tris)])
	# Homed stand: _warm_lit_gold returns early, no quad at all.
	game.progress.story[FLAG] = true
	game.progress.write()
	var cache = game.get("island_cache")
	if cache is Array:
		for entry in cache:
			var node = entry.get("node") if entry is Dictionary else null
			if is_instance_valid(node):
				node.queue_free()
		cache.clear()
	# a homed stand: _load_island retires the live island and rebuilds it
	game._load_island("grove")
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	var qs_homed: Array = _quads_under(stand) if stand != null else []
	print("QA692_WARM homed=%s quads_at_frame0=%d" % [str(stand.homed if stand != null else false), qs_homed.size()])
	_check(stand != null and stand.homed and qs_homed.is_empty(), "a homed stand (lit) draws no warm quad")
	await _seconds(0.2)
	_complete()
