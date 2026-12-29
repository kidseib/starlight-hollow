extends "res://tools/qa/qa_base.gd"

## Piece 652b: proves the rim-ribbon cut (652) is the only opening and that the
## strip beside the deck leads nowhere new. Real keys only.
##   godot --windowed --rendering-driver d3d12 --resolution 1200x690
##         --script res://build/qa/652-work/qa_652b_corridor.gd -- <out_dir>
##
## Reads the rim outline and the opening from the island (no typed numbers for
## the cut), takes the sea height from CoveSea, then pushes the child with W
## toward the rim at x 2.70 (left of the cut), 2.85 (inside the cut, deck edge),
## 6.40 (inside the cut, within the capsule radius of its right edge), 6.52
## (right of the cut), from the land side and from the water side, plus the
## passable centre of the strip beside the deck (x 5.95). Each push prints the
## end position, the feet height, whether she crossed the ribbon line and what
## stopped her.

var _feet_off := 0.0
var _sea_y := 0.0
var _ribbon_z := 0.0
var _opening := Rect2()
var _lip: Array[Vector2] = []


## The uncut lip line's z at x, interpolated along the outline points near the
## jetty (the ribbon follows this line; the opened part is cut out of it).
func _rim_z_at(x: float) -> float:
	for i in range(_lip.size() - 1):
		var a: Vector2 = _lip[i]
		var b: Vector2 = _lip[i + 1]
		if (x >= minf(a.x, b.x) and x <= maxf(a.x, b.x)) and absf(b.x - a.x) > 0.001:
			return lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))
	return _lip[0].y if not _lip.is_empty() else 0.0


func _read_feet_offset() -> void:
	_feet_off = 0.0
	for item in explorer.find_children("*", "CollisionShape3D", true, false):
		var cs := item as CollisionShape3D
		if cs.shape is CapsuleShape3D:
			_feet_off = cs.position.y - (cs.shape as CapsuleShape3D).height * 0.5
			break


func _blocker() -> String:
	var parts: Array[String] = []
	for i in explorer.get_slide_collision_count():
		var sc := explorer.get_slide_collision(i)
		var col: Node = sc.get_collider()
		parts.append("%s/%s n=(%.2f, %.2f, %.2f)" % [col.get_parent().name if col != null and col.get_parent() != null else "?", col.name if col != null else "?", sc.get_normal().x, sc.get_normal().y, sc.get_normal().z])
	return " + ".join(parts) if not parts.is_empty() else "none"


func _walk_straight(target: Vector3, tolerance: float, max_seconds: float) -> bool:
	var limit := int(max_seconds * 60.0)
	_key(KEY_W, true)
	var t := 0
	while t < limit:
		if not Input.is_action_pressed("forward"):
			Input.action_press("forward")
		if not explorer.active:
			_ensure_playing()
		var flat := target - explorer.global_position
		flat.y = 0.0
		if flat.length() <= tolerance:
			break
		await _turn_to(explorer.global_position + flat, 0.04)
		await physics_frame
		t += 1
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(8)
	var end := target - explorer.global_position
	end.y = 0.0
	return end.length() <= tolerance


## Hold W toward `target` for up to `seconds`; no dodges, no steering around.
func _push(tag: String, target: Vector3, seconds: float) -> Dictionary:
	var start: Vector3 = explorer.global_position
	var want := Vector3(target.x, 0.0, target.z) - Vector3(start.x, 0.0, start.z)
	var dir_sign := signf(want.z) if absf(want.z) > 0.01 else 0.0
	_key(KEY_W, true)
	var blocker := "none"
	var t := 0
	var limit := int(seconds * 60.0)
	while t < limit:
		if not Input.is_action_pressed("forward"):
			Input.action_press("forward")
		if not explorer.active:
			_ensure_playing()
		var flat := Vector3(target.x, 0.0, target.z) - Vector3(explorer.global_position.x, 0.0, explorer.global_position.z)
		if flat.length() <= 0.2:
			break
		await _turn_to(explorer.global_position + Vector3(flat.x, 0.0, flat.z), 0.04)
		await physics_frame
		if explorer.get_slide_collision_count() > 0:
			blocker = _blocker()
		t += 1
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(8)
	var p: Vector3 = explorer.global_position
	var feet := p.y + _feet_off
	var rim_end := _rim_z_at(p.x)
	var rim_start := _rim_z_at(start.x)
	var side_end := p.z - rim_end
	var side_start := start.z - rim_start
	var crossed := dir_sign != 0.0 and absf(side_end) > 0.05 and side_end * side_start < 0.0
	var in_water := feet < _sea_y - 0.05
	print("CORRIDOR %s x=%.2f start_z=%.2f target_z=%.1f end=(%.2f, %.3f, %.2f) feet=%.3f above_sea=%+.3f rim_z_at_end_x=%.2f to_rim=%+.2f crossed_rim_line=%s in_water=%s time_ran_out=%s blocker=%s frames=%d" % [
		tag, p.x, start.z, target.z, p.x, p.y, p.z, feet, feet - _sea_y, rim_end, side_end, str(crossed), str(in_water), str(t >= limit - 1), blocker, t])
	return {"x": p.x, "z": p.z, "feet": feet, "crossed": crossed, "in_water": in_water, "blocker": blocker}


func _stance(tag: String) -> void:
	var p: Vector3 = explorer.global_position
	var feet := p.y + _feet_off
	var hit := explorer.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, p.y + 1.2, p.z), Vector3(p.x, p.y - 1.0, p.z), explorer.collision_mask, [explorer.get_rid()]))
	var floor_text := "none"
	if not hit.is_empty():
		var col: Node = hit.collider
		floor_text = "%s/%s@%.3f" % [col.get_parent().name if col != null and col.get_parent() != null else "?", col.name if col != null else "?", hit.position.y]
	print("STRIP %s pos=(%.2f, %.3f, %.2f) feet=%.3f above_sea=%+.3f in_water=%s on_floor=%s floor=%s" % [
		tag, p.x, p.y, p.z, feet, feet - _sea_y, str(feet < _sea_y - 0.05), str(explorer.is_on_floor()), floor_text])


func _go_to(target: Vector3, tolerance: float, seconds: float) -> void:
	await _walk_straight(target, tolerance, seconds)


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	var vp: Vector2 = root.get_visible_rect().size
	print("CORRIDOR_VIEW viewport=%dx%d root=%dx%d window=%dx%d" % [int(vp.x), int(vp.y), root.size.x, root.size.y, DisplayServer.window_get_size().x, DisplayServer.window_get_size().y])
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("cove"):
		_check(false, "the probe reaches the Cove")
		return
	await _seconds(1.2)
	var island = game.island
	_read_feet_offset()
	var sea := island.find_child("CoveSea", true, false) as Node3D
	_sea_y = sea.global_position.y if sea != null else 0.0
	_opening = island.get("rim_opening") if island.get("rim_opening") != null else Rect2()
	print("CORRIDOR_OPENING x=[%.2f, %.2f] z=[%.2f, %.2f] child_radius=0.33 passable_centres_x=[%.2f, %.2f]" % [
		_opening.position.x, _opening.end.x, _opening.position.y, _opening.end.y, _opening.position.x + 0.33, _opening.end.x - 0.33])
	var outline: PackedVector2Array = island.get("rim_outline")
	var cut_z := 0.0
	var cut_n := 0
	var text := ""
	for i in outline.size():
		var p: Vector2 = outline[i]
		if absf(p.x - 4.0) < 12.0 and p.y < -40.0:
			var in_cut := _opening.has_point(p)
			text += " #%d(%.2f,%.2f)%s" % [i, p.x, p.y, "CUT" if in_cut else "kept"]
			_lip.append(p)
			if in_cut:
				cut_z += p.y
				cut_n += 1
	if cut_n > 0:
		_ribbon_z = cut_z / float(cut_n)
	print("CORRIDOR_RIBBON outline_points_near_jetty=%s mean_ribbon_z_inside_cut=%.2f cut_points=%d" % [text, _ribbon_z, cut_n])
	for zz in [-43.0, -44.0, -45.0, -46.0, -47.0, -48.0, -49.0, -50.0]:
		print("CORRIDOR_GROUND z=%.1f h(2.70)=%.2f h(5.95)=%.2f h(6.40)=%.2f h(6.52)=%.2f" % [
			zz, island._cove_ground(2.70, zz), island._cove_ground(5.95, zz), island._cove_ground(6.40, zz), island._cove_ground(6.52, zz)])

	# Shore start, landward of the rim on the jetty side.
	var got := await _walk_to(Vector3(5.95, 0.0, -42.0), 0.45, 45.0)
	_check(got, "the child reaches the shore beside the jetty")

	# --- Land side: walk seaward into the rim at each x. ---
	await _go_to(Vector3(2.70, 0.0, -42.0), 0.20, 14.0)
	_stance("land_start_2.70")
	await _push("land_2.70", Vector3(2.70, 0.0, -50.0), 2.5)
	await _go_to(Vector3(6.52, 0.0, -42.0), 0.20, 14.0)
	_stance("land_start_6.52")
	await _push("land_6.52", Vector3(6.52, 0.0, -50.0), 2.5)
	await _go_to(Vector3(6.40, 0.0, -42.0), 0.20, 10.0)
	_stance("land_start_6.40")
	await _push("land_6.40", Vector3(6.40, 0.0, -50.0), 2.5)
	await _go_to(Vector3(5.95, 0.0, -42.0), 0.20, 10.0)
	_stance("land_start_5.95")
	var strip_down: Dictionary = await _push("strip_land_to_water_5.95", Vector3(5.95, 0.0, -50.0), 2.6)
	var strip_up: Dictionary = await _push("strip_water_to_land_5.95", Vector3(5.95, 0.0, -42.0), 2.8)
	_check(bool(strip_down["in_water"]) and bool(strip_down["crossed"]), "652b strip x 5.95: the child walks down the strip from the shore into the water")
	_check(not bool(strip_up["in_water"]) and bool(strip_up["crossed"]), "652b strip x 5.95: the child walks back up the strip onto the shore")
	await _go_to(Vector3(2.85, 0.0, -42.0), 0.20, 14.0)
	_stance("land_start_2.85")
	await _push("land_2.85", Vector3(2.85, 0.0, -49.0), 2.2)

	# --- Water side: get into the water through the strip, then push landward. ---
	await _go_to(Vector3(5.95, 0.0, -45.5), 0.30, 10.0)
	await _go_to(Vector3(5.95, 0.0, -49.4), 0.30, 10.0)
	_stance("water_start_5.95")
	await _go_to(Vector3(2.70, 0.0, -49.3), 0.25, 14.0)
	_stance("water_start_2.70")
	await _push("water_2.70", Vector3(2.70, 0.0, -44.0), 6.0)
	await _go_to(Vector3(2.85, 0.0, -49.3), 0.15, 8.0)
	_stance("water_start_2.85")
	await _push("water_2.85", Vector3(2.85, 0.0, -44.0), 6.0)
	await _go_to(Vector3(6.05, 0.0, -49.3), 0.20, 14.0)
	_stance("water_start_6.05")
	await _push("water_6.05", Vector3(6.05, 0.0, -42.0), 3.0)
	await _go_to(Vector3(5.95, 0.0, -49.4), 0.30, 10.0)
	await _go_to(Vector3(6.52, 0.0, -49.3), 0.15, 8.0)
	_stance("water_start_6.52")
	await _push("water_6.52", Vector3(6.52, 0.0, -44.0), 6.0)
	await _go_to(Vector3(6.40, 0.0, -49.3), 0.15, 8.0)
	_stance("water_start_6.40")
	await _push("water_6.40", Vector3(6.40, 0.0, -44.0), 5.0)

	# --- Can the strip reach the rim to the right of the cut, or a ledge? ---
	await _go_to(Vector3(5.95, 0.0, -42.0), 0.30, 16.0)
	_stance("shore_back_5.95")
	await _push("shore_right_of_strip", Vector3(7.6, 0.0, -45.5), 2.2)
	await _go_to(Vector3(5.95, 0.0, -42.0), 0.25, 10.0)
	await _push("shore_left_of_strip", Vector3(4.6, 0.0, -46.2), 2.2)
	_stance("after_shore_left")
	_complete()
