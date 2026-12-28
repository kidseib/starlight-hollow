extends "res://tools/qa/qa_base.gd"

## Piece 652: hand-walk of the Cove jetty at the real window size.
##   godot --windowed --rendering-driver d3d12 --resolution WxH \
##         --script res://build/qa/652-work/qa_652_jetty_walk.gd -- <out_dir>
## (a byte copy of this file; res:// paths need the file inside the project).
##
## The deck is read from the jetty's own mesh, never typed in: the horizontal
## upward faces are grouped by height in 1 cm steps and the level with the
## largest upward area is the deck top; the faces at that level give the
## footprint. The land end is read from the Cove's own ground grid: the end
## on higher ground is the land end.
##
## Walks with real keys (`_walk_to`, `_jump`): shore -> land end of the deck ->
## along the length -> far end -> jump on the deck -> back along the deck ->
## off the side into the water -> up the shore slope -> back onto the deck.
## Every stance prints the child's feet height above the visible deck top and
## whether she stood on it. Collider count and draw cost are printed too.

const STAND_TOL := 0.06
const EDGE_MARGIN := 0.03

var _deck_top := 0.0
var _dx0 := 0.0
var _dx1 := 0.0
var _dz0 := 0.0
var _dz1 := 0.0
var _sea_y := 0.0
var _feet_off := 0.0


func _read_deck(jetty: Node3D) -> bool:
	var mi: MeshInstance3D = null
	for item in jetty.find_children("*", "MeshInstance3D", true, false):
		if (item as MeshInstance3D).mesh is ArrayMesh and (item as MeshInstance3D).mesh.get_surface_count() > 0:
			mi = item as MeshInstance3D
			break
	if mi == null:
		return false
	var mesh := mi.mesh as ArrayMesh
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var xf := mi.global_transform
	var levels := {}
	var tri_total: int = indices.size() / 3 if indices.size() > 0 else verts.size() / 3
	for t in tri_total:
		var i0: int = indices[t * 3] if indices.size() > 0 else t * 3
		var i1: int = indices[t * 3 + 1] if indices.size() > 0 else t * 3 + 1
		var i2: int = indices[t * 3 + 2] if indices.size() > 0 else t * 3 + 2
		var a := xf * verts[i0]
		var b := xf * verts[i1]
		var c := xf * verts[i2]
		var cross := (b - a).cross(c - a)
		var twice := cross.length()
		if twice < 1e-9:
			continue
		if cross.y / twice <= 0.9:
			continue
		var level := int(roundf(((a.y + b.y + c.y) / 3.0) * 100.0))
		var e: Dictionary = levels.get(level, {"area": 0.0, "x0": INF, "x1": -INF, "z0": INF, "z1": -INF})
		e.area = float(e.area) + twice * 0.5
		for p in [a, b, c]:
			e.x0 = minf(float(e.x0), p.x)
			e.x1 = maxf(float(e.x1), p.x)
			e.z0 = minf(float(e.z0), p.z)
			e.z1 = maxf(float(e.z1), p.z)
		levels[level] = e
	if levels.is_empty():
		return false
	var best_level := 0
	var best_area := -1.0
	for level in levels:
		if float(levels[level].area) > best_area:
			best_area = float(levels[level].area)
			best_level = int(level)
	var d: Dictionary = levels[best_level]
	_deck_top = float(best_level) / 100.0
	_dx0 = float(d.x0)
	_dx1 = float(d.x1)
	_dz0 = float(d.z0)
	_dz1 = float(d.z1)
	print("WALK_DECK mesh_surface=CoveJettyVertex faces_at_level=%d level_area=%.2f m2 world_top=%.3f world_x=[%.2f, %.2f] world_z=[%.2f, %.2f] length=%.2f width=%.2f" % [
		tri_total, best_area, _deck_top, _dx0, _dx1, _dz0, _dz1, absf(_dz1 - _dz0), absf(_dx1 - _dx0)])
	return true


func _read_feet_offset() -> void:
	_feet_off = 0.0
	for item in explorer.find_children("*", "CollisionShape3D", true, false):
		var cs := item as CollisionShape3D
		if cs.shape is CapsuleShape3D:
			_feet_off = cs.position.y - (cs.shape as CapsuleShape3D).height * 0.5
			break
		if cs.shape is CylinderShape3D:
			_feet_off = cs.position.y - (cs.shape as CylinderShape3D).height * 0.5
			break
		if cs.shape is BoxShape3D:
			_feet_off = cs.position.y - (cs.shape as BoxShape3D).size.y * 0.5
			break


func _in_rect(p: Vector3) -> bool:
	return p.x >= _dx0 - EDGE_MARGIN and p.x <= _dx1 + EDGE_MARGIN and p.z >= _dz0 - EDGE_MARGIN and p.z <= _dz1 + EDGE_MARGIN


func _stance(tag: String, expect_on_deck: bool) -> void:
	var p: Vector3 = explorer.global_position
	var feet := p.y + _feet_off
	var above := feet - _deck_top
	var rect := _in_rect(p)
	var on_deck := rect and absf(above) <= STAND_TOL
	var floor_text := "-"
	var hit := _floor_hit(p)
	if not hit.is_empty():
		var col: Node = hit.collider
		floor_text = "%s/%s@%.3f" % [col.get_parent().name if col != null and col.get_parent() != null else "?", col.name if col != null else "?", hit.position.y]
	print("WALK_STANCE %s pos=(%.2f, %.3f, %.2f) feet_y=%.3f deck_top=%.3f above_deck=%+.3f above_sea=%+.3f in_deck_rect=%s on_floor=%s floor=%s stood_on_jetty=%s" % [
		tag, p.x, p.y, p.z, feet, _deck_top, above, feet - _sea_y, str(rect), str(explorer.is_on_floor()), floor_text, str(on_deck)])
	if expect_on_deck:
		_check(on_deck, "652 %s: feet %.3f m above the deck top, on the deck" % [tag, above])


## Straight walk along a line: hold W and face the target every physics frame.
## No dodges: the deck is 2.36 m wide, so a 26-frame sidestep would step off it.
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
		if t % 60 == 0:
			var slide := "none"
			if explorer.get_slide_collision_count() > 0:
				var sc := explorer.get_slide_collision(0)
				var col: Node = sc.get_collider()
				slide = "%s/%s n=(%.2f, %.2f, %.2f)" % [col.get_parent().name if col != null and col.get_parent() != null else "?", col.name if col != null else "?", sc.get_normal().x, sc.get_normal().y, sc.get_normal().z]
			print("WALK_DBG t=%d pos=(%.2f, %.3f, %.2f) yaw=%.3f want=%.3f vel=%.2f floor=%s slide=%s active=%s" % [
				t, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z, explorer.rotation.y, _yaw_to(target), explorer.velocity.length(), str(explorer.is_on_floor()), slide, str(explorer.active)])
		await _turn_to(explorer.global_position + flat, 0.04)
		await physics_frame
		t += 1
	_key(KEY_W, false)
	Input.action_release("forward")
	await _frames(6)
	var end := target - explorer.global_position
	end.y = 0.0
	var ok := end.length() <= tolerance
	print("WALK_STEP target=(%.2f, %.2f) end=(%.2f, %.3f, %.2f) left=%.2f frames=%d ok=%s" % [
		target.x, target.z, explorer.global_position.x, explorer.global_position.y, explorer.global_position.z, end.length(), t, str(ok)])
	return ok


func _floor_hit(p: Vector3, up := 1.6, down := 4.0) -> Dictionary:
	var space := explorer.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, p.y + up, p.z), Vector3(p.x, p.y - down, p.z), explorer.collision_mask, [explorer.get_rid()])
	return space.intersect_ray(q)


func _draw_cost(tag: String) -> void:
	await _frames(3)
	var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prim := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var objs := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
	print("WALK_DRAW %s draw_calls=%d primitives=%d objects_in_frame=%d fps=%.1f" % [
		tag, dc, prim, objs, Engine.get_frames_per_second()])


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
	print("WALK_VIEW viewport=%dx%d root=%dx%d window=%dx%d" % [
		int(vp.x), int(vp.y), root.size.x, root.size.y, DisplayServer.window_get_size().x, DisplayServer.window_get_size().y])
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("cove"):
		_check(false, "the probe reaches the Cove")
		return
	await _seconds(1.2)
	var island = game.island
	var jetty := island.find_child("CoveJetty", true, false) as Node3D
	_check(jetty != null, "the Cove jetty exists")
	if jetty == null:
		return
	_read_feet_offset()
	var bodies := jetty.find_children("*", "CollisionObject3D", true, false)
	var shapes := jetty.find_children("*", "CollisionShape3D", true, false)
	var island_bodies: Array = island.find_children("*", "CollisionObject3D", true, false)
	var island_shapes: Array = island.find_children("*", "CollisionShape3D", true, false)
	var body_names: Array[String] = []
	for b in bodies:
		body_names.append("%s[%s]" % [b.name, b.get_class()])
	var shape_text := "-"
	if shapes.size() > 0:
		var sh: Shape3D = (shapes[0] as CollisionShape3D).shape
		if sh is BoxShape3D:
			shape_text = "Box %.3f x %.3f x %.3f" % [(sh as BoxShape3D).size.x, (sh as BoxShape3D).size.y, (sh as BoxShape3D).size.z]
		else:
			shape_text = sh.get_class() if sh != null else "null"
	var deck_body: StaticBody3D = null
	var other_bodies: Array[String] = []
	for b in bodies:
		if b.name == "CoveJettyDeck" and b is StaticBody3D and b.collision_layer == 1:
			deck_body = b as StaticBody3D
		else:
			other_bodies.append("%s(layer %d)" % [b.name, b.collision_layer])
	print("WALK_COLLIDER jetty_bodies=%d jetty_shapes=%d names=%s island_collision_objects=%d island_shapes=%d deck_body=%s other_bodies=%s" % [
		bodies.size(), shapes.size(), str(body_names), island_bodies.size(), island_shapes.size(), str(deck_body != null), str(other_bodies)])
	var deck_ok := deck_body != null and deck_body.find_children("*", "CollisionShape3D", true, false).size() == 1
	var others_ok := true
	for b in bodies:
		if b != deck_body and not (b.has_meta("camera_occluder") and b.collision_layer == 128):
			others_ok = false
	_check(deck_ok and others_ok, "the jetty carries one deck collider (layer 1, one shape) and no other walk collider")
	var opening: Rect2 = island.get("rim_opening") if island.get("rim_opening") != null else Rect2()
	print("WALK_RIM opening x=[%.2f, %.2f] z=[%.2f, %.2f]" % [opening.position.x, opening.end.x, opening.position.y, opening.end.y])
	if deck_body != null:
		var dcs := deck_body.get_child(0) as CollisionShape3D
		if dcs != null and dcs.shape is BoxShape3D:
			var bx := dcs.shape as BoxShape3D
			var gxf := dcs.global_transform
			var wtop := gxf.origin.y + bx.size.y * 0.5 * gxf.basis.get_scale().y
			print("WALK_COLLIDER_BOX shape=Box size=(%.3f, %.3f, %.3f) world_centre=(%.3f, %.3f, %.3f) world_top=%.3f world_x=[%.3f, %.3f] world_z=[%.3f, %.3f] layer=%d mask=%d" % [
				bx.size.x, bx.size.y, bx.size.z, gxf.origin.x, gxf.origin.y, gxf.origin.z, wtop,
				gxf.origin.x - bx.size.z * 0.5, gxf.origin.x + bx.size.z * 0.5,
				gxf.origin.z - bx.size.x * 0.5, gxf.origin.z + bx.size.x * 0.5, deck_body.collision_layer, deck_body.collision_mask])
	var sea := island.find_child("CoveSea", true, false) as Node3D
	_sea_y = sea.global_position.y if sea != null else 0.0
	if not _read_deck(jetty):
		_check(false, "the jetty deck could be read from its mesh")
		return
	_check(true, "the jetty deck was read from its mesh")
	var cx := (_dx0 + _dx1) * 0.5
	var z_a := _dz0
	var z_b := _dz1
	var g_a: float = island._cove_ground(cx, z_b + 1.5)
	var g_b: float = island._cove_ground(cx, z_a - 1.5)
	var land_z := z_b if g_a >= g_b else z_a
	var far_z := z_a if land_z == z_b else z_b
	var inward := signf(far_z - land_z)
	var outward := -inward
	var land_stance_z := land_z + inward * 0.8
	var far_stance_z := far_z - inward * 0.9
	var mid_z := (land_z + far_z) * 0.5
	var approach_z := land_z + outward * 2.0
	print("WALK_GEOM land_z=%.2f far_z=%.2f inward=%+.0f ground_land_side=%.2f ground_sea_side=%.2f sea_y=%.3f deck_above_sea=%.3f feet_offset=%.3f" % [
		land_z, far_z, inward, g_a, g_b, _sea_y, _deck_top - _sea_y, _feet_off])
	for zz in [-42.0, -44.0, -45.0, -46.0, -47.0, -48.0, -49.0, -49.2, -50.0, -52.0, -55.0]:
		print("WALK_GROUND x=%.1f z=%.1f ground=%.2f" % [cx, zz, island._cove_ground(cx, zz)])
	print("WALK_MASK child_collision_mask=%d" % explorer.collision_mask)
	for zz in range(-41, -58, -1):
		var q := explorer.get_world_3d().direct_space_state
		var rq := PhysicsRayQueryParameters3D.create(Vector3(cx, 3.0, float(zz)), Vector3(cx, -14.0, float(zz)), explorer.collision_mask, [explorer.get_rid()])
		var rh := q.intersect_ray(rq)
		if rh.is_empty():
			print("WALK_PROFILE x=%.2f z=%d floor=none" % [cx, zz])
		else:
			var c: Node = rh.collider
			print("WALK_PROFILE x=%.2f z=%d floor=%s/%s y=%.3f" % [cx, zz, c.get_parent().name if c.get_parent() != null else "?", c.name, rh.position.y])

	# 1. Shore, just landward of the land end, facing along the jetty.
	var ok_walk := await _walk_to(Vector3(cx, 0.0, approach_z), 0.40, 45.0)
	_check(ok_walk, "the child walks to the shore beside the jetty land end")
	await _turn_to(Vector3(cx, explorer.global_position.y, far_z))
	await _seconds(0.4)
	_stance("shore_approach", false)

	# 2. Land end of the deck.
	_check(await _walk_straight(Vector3(cx, 0.0, land_stance_z), 0.20, 12.0), "the child walks from the shore onto the deck land end")
	await _seconds(0.6)
	await _turn_to(Vector3(cx, explorer.global_position.y, far_z))
	await _seconds(0.3)
	_stance("land_end", true)
	await _draw_cost("land_end")
	if capture_enabled:
		_ensure_playing()
		await _capture("jetty-land-end")

	# 3. Along the deck, mid.
	_check(await _walk_straight(Vector3(cx, 0.0, mid_z), 0.30, 12.0), "the child walks along the deck to its middle")
	await _seconds(0.5)
	_stance("mid", true)

	# 4. Far end.
	_check(await _walk_straight(Vector3(cx, 0.0, far_stance_z), 0.20, 12.0), "the child walks along the deck to the far end")
	await _seconds(0.6)
	_stance("far_end", true)
	await _draw_cost("far_end")
	# Still from the far end, looking back along the jetty to the land.
	await _turn_to(Vector3(cx, explorer.global_position.y, land_z))
	await _seconds(0.5)
	if capture_enabled:
		_ensure_playing()
		await _capture("jetty-far-end")

	# 5. Jump on the deck at the far end.
	await _turn_to(Vector3(cx, explorer.global_position.y, far_z))
	await _seconds(0.3)
	var feet_before := explorer.global_position.y + _feet_off
	var apex := -INF
	_key(KEY_SPACE, true)
	for i in 4:
		await _frames(1)
		apex = maxf(apex, explorer.global_position.y + _feet_off)
	_key(KEY_SPACE, false)
	for i in 90:
		await _frames(1)
		apex = maxf(apex, explorer.global_position.y + _feet_off)
		if i > 12 and explorer.is_on_floor():
			break
	await _seconds(0.3)
	var feet_landed := explorer.global_position.y + _feet_off
	print("WALK_JUMP takeoff_feet=%.3f apex_feet=%.3f apex_above_deck=%+.3f landed_feet=%.3f landed_above_deck=%+.3f" % [
		feet_before, apex, apex - _deck_top, feet_landed, feet_landed - _deck_top])
	_check(apex - _deck_top >= 0.35, "652 jump: the child leaves the deck (apex %+.3f m above it)" % (apex - _deck_top))
	_stance("after_jump", true)

	# 6. Step off the side into the water, then back up the shore and onto the deck.
	# The step-off side is the one the sea guard leaves free beside the deck (its
	# corridor on the jetty line, 652): the rim ribbon is cut over the same span.
	var off_z := -49.2
	var corridor_x := opening.end.x - 0.55
	var return_x := corridor_x - 0.25
	_check(await _walk_straight(Vector3(cx, 0.0, off_z), 0.20, 12.0), "the child walks back along the deck to the step-off point")
	await _seconds(0.4)
	_stance("step_off_launch", true)
	# Stepping off is a fall: the walk clears the deck edge, so its own arrival
	# check is not the test here. The water stance below is.
	await _walk_straight(Vector3(corridor_x, 0.0, off_z), 0.30, 10.0)
	await _seconds(2.4)
	var pw: Vector3 = explorer.global_position
	var water_feet := pw.y + _feet_off
	print("WALK_WATER pos=(%.2f, %.3f, %.2f) feet=%.3f sea_y=%.3f depth_below_sea=%.3f above_deck=%+.3f in_water=%s" % [
		pw.x, pw.y, pw.z, water_feet, _sea_y, _sea_y - water_feet, water_feet - _deck_top, str(water_feet < _sea_y - 0.05)])
	_check(water_feet < _sea_y - 0.05, "652 off the deck: the child is in the water (feet %.2f m below the sea surface)" % (_sea_y - water_feet))
	await _walk_straight(Vector3(return_x, 0.0, off_z), 0.35, 12.0)
	var ok_back := await _walk_straight(Vector3(return_x, 0.0, -44.3), 0.50, 40.0)
	_check(ok_back, "the child climbs out of the water to the shore beside the jetty")
	await _walk_straight(Vector3(cx, 0.0, approach_z), 0.50, 15.0)
	await _walk_straight(Vector3(cx, 0.0, land_stance_z), 0.20, 14.0)
	await _seconds(0.6)
	_stance("back_on_deck", true)
	_complete()
