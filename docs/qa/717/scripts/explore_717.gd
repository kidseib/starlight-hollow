extends "res://tools/qa/qa_base.gd"

## Piece 717 exploration: dump the Meadow runtime and arrival frame contributors.
## Args: <still_dir>. Env: STARLIGHT_QA_717_TAG.

var still_dir := ""
var tag := "explore"


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_717_TAG")
	if tag.is_empty():
		tag = "explore"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	var world: Node = game.world
	print("X717 island=%s version=%s" % [str(island.id), str(ProjectSettings.get_setting("application/config/version", "?"))])
	var def: Dictionary = island.definition
	for kind in ["stations", "puzzles", "friends", "portals", "finds", "pads"]:
		var items: Array = def.get(kind, [])
		var txt: Array = []
		for spec in items:
			if spec is Dictionary:
				var at = spec.get("at", [0, 0, 0])
				txt.append("%s@(%s,%s)" % [str(spec.get("id", spec.get("to", "?"))), str(at[0]), str(at[2])])
		print("X717 def %s n=%d %s" % [kind, items.size(), " ".join(txt)])
	# Arrival camera exactly as 351-01: stand 2 m inside spawn, look at centre + 2.11.
	explorer.third_person = true
	_force_play()
	var sy: float = float(island._ground_at(0.0, 28.0))
	explorer.global_position = Vector3(0.0, sy + 0.12, 28.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 0.0)) + 2.4, 0.0))
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(12)
	game.hud.visible = false
	var cam: Camera3D = explorer.camera
	var draws := 0.0
	var prims := 0.0
	for i in 6:
		await RenderingServer.frame_post_draw
		draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	print("X717 arrival351 draws=%.1f prims=%.1f cam=(%.2f,%.2f,%.2f)" % [draws / 6.0, prims / 6.0, cam.global_position.x, cam.global_position.y, cam.global_position.z])
	# Which top-level branches of the game hold visible mesh nodes, total and in frustum.
	var branch := {}
	for node: Node in game.find_children("*", "GeometryInstance3D", true, false):
		var gi := node as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		var top := node
		while top.get_parent() != null and top.get_parent() != game:
			top = top.get_parent()
		var key := String(top.name)
		if key.begins_with("@"):
			key = "%s<%s>" % [key, String(node.get_parent().name)]
		var entry: Array = branch.get(key, [0, 0, 0])
		entry[0] += 1
		var c: Vector3 = gi.global_transform * (gi.get_aabb().get_center() if gi is VisualInstance3D else Vector3.ZERO)
		if cam.is_position_in_frustum(c):
			entry[1] += 1
			entry[2] += gi.get_aabb().size.x * gi.get_aabb().size.z if gi is VisualInstance3D else 0.0
		branch[key] = entry
	for k in branch:
		var e: Array = branch[k]
		print("X717 branch %s total=%d infrustum=%d" % [k, e[0], e[1]])
	# World direct children visible in the arrival frustum, by type/count.
	var vis_world := 0
	var vis_world_in := 0
	for child in world.get_children():
		var c3 := child as Node3D
		if c3 == null or not c3.is_visible_in_tree():
			continue
		var count := 0
		var stack: Array = [child]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			for c in cur.get_children():
				stack.append(c)
			if cur is GeometryInstance3D and (cur as GeometryInstance3D).is_visible_in_tree():
				count += 1
		if count > 0:
			vis_world += count
			if cam.is_position_in_frustum(c3.global_position) or String(child.name).begins_with("StaticBatch"):
				vis_world_in += count
	print("X717 world_visible_geoms=%d (of which near/in frustum=%d)" % [vis_world, vis_world_in])
	# All lights under world.
	var lights := 0
	for node: Node in world.find_children("*", "Light3D", true, false):
		var l := node as Light3D
		lights += 1
		print("X717 light %s parent=%s at=(%.1f,%.1f,%.1f) energy=%.2f" % [str(node.name), str(node.get_parent().name), l.global_position.x, l.global_position.y, l.global_position.z, l.light_energy])
	print("X717 lights=%d" % lights)
	# Counts by family.
	print("X717 counts grass=%d flowers=%d daisies=%d" % [
		_mm(world.find_child("Grass", true, false)), _mm(world.find_child("Flowers", true, false)), _mm(world.find_child("MeadowSunDaisies", true, false))])
	print("X717 counts hanging lanterns=%d strips=%d fruit=%d valance=%d pennants=%d" % [
		_mm(world.find_child("MarketHangingLanterns", true, false)), _mm(world.find_child("MarketHangingStrips", true, false)),
		_mm(world.find_child("MarketHangingFruit", true, false)), _mm(world.find_child("MarketValance", true, false)), _mm(world.find_child("MarketPennants", true, false))])
	var path_lanterns := game.get_tree().get_nodes_in_group("path_lantern").size()
	var posts := 0
	for node in world.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh is CylinderMesh and mi.is_visible_in_tree():
			var cm := mi.mesh as CylinderMesh
			if absf(cm.height - 1.9) < 0.01 and absf(cm.bottom_radius - 0.09) < 0.01:
				posts += 1
	print("X717 counts path_lantern_group=%d detail_lantern_posts=%d" % [path_lanterns, posts])
	var slabs := 0
	var chips := 0
	for node in world.get_children():
		var mi := node as MeshInstance3D
		if mi == null or not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		if mi.mesh is CylinderMesh and absf((mi.mesh as CylinderMesh).height - 0.07) < 0.005:
			slabs += 1
		if mi.mesh is SphereMesh and (mi.mesh as SphereMesh).radius < 0.13:
			chips += 1
	print("X717 counts visible_loose_slabs=%d loose_chips=%d" % [slabs, chips])
	# Colliders: Solid bodies in world excluding camera occluders; and island bodies.
	var solids := 0
	var camera_occ := 0
	for node: Node in world.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder"):
			camera_occ += 1
		else:
			solids += 1
	var island_bodies: int = island.find_children("*", "StaticBody3D", true, false).size()
	print("X717 colliders world_solids=%d camera_occ=%d island_bodies=%d" % [solids, camera_occ, island_bodies])
	var fun = island.get("fun_pass")
	if fun != null:
		print("X717 pickups=%d crouch=%d covers=%d pads=%d pots=%d puffs=%d" % [fun.pickups.size(), fun.covers.size(), fun.pads.size(), fun.pots.size(), fun.puffs.size()])
	_complete()


func _mm(node: Node) -> int:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return 0


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)
