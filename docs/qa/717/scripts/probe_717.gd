extends "res://tools/qa/qa_base.gd"

## Piece 717 probe: Sunbeam Meadow opened up. Measures the Meadow dress and
## shared scatter (Grass/Flowers) separately, the visible mesh/draw/triangle/
## material counts at arrival (the 351-01 stand), mid, edge and one stop, takes
## stills at dawn (day) and green-noon (noon), checks the 717 targets and the
## 441 bars against the real runtime, checks grounded dress and core overlaps,
## checks pickups against solid bodies, and walks arrival, the far side, both
## edges and every stop with injected W. Prints QA717 lines.
## Args: <still_dir>. Env: STARLIGHT_QA_717_TAG.

const VIEWS := [
	["arrival", 0.0, 28.0, 0.0, 2.4, 0.0],
	["mid", 0.0, 20.0, 0.0, 2.4, 0.0],
	["edge", 18.0, 26.0, 0.0, 2.4, 0.0],
	["stop", -8.0, 21.6, -13.0, 1.4, 20.0],
]
const HOURS_SHOW := ["dawn", "green-noon"]
const LABEL_HOUR := {"dawn": "day", "green-noon": "noon"}
const PATHS_LANE := [
	Vector2(0.0, 34.0), Vector2(1.2, 31.0), Vector2(0.2, 28.0), Vector2(-2.2, 25.0),
	Vector2(-3.2, 22.0), Vector2(-2.4, 19.0), Vector2(0.8, 17.0), Vector2(1.8, 14.0),
	Vector2(1.1, 11.0), Vector2(0.0, 8.0), Vector2(0.0, 5.0),
]
const CORE_GROUPS := ["MarketRead346", "MarketFocal334", "MarketBell", "MarketLanternSpire",
	"MarketSpiceJars", "HoneyNest", "MeadowSunGate", "MeadowSunDaisies", "PondBridgeRead"]

var still_dir := ""
var tag := "run"


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		still_dir = args[0]
	tag = OS.get_environment("STARLIGHT_QA_717_TAG")
	if tag.is_empty():
		tag = "run"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	_check(game.island != null and game.island.id == "meadow", "717 loaded Sunbeam Meadow (%s)" % str(game.island.id if game.island != null else "none"))
	game.hud.visible = false
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var vps: Vector2 = root.get_visible_rect().size
	print("QA717 window tag=%s image=%dx%d logical=%.0fx%.0f display=%s version=%s" % [
		tag, root.get_texture().get_width(), root.get_texture().get_height(),
		vps.x, vps.y, DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?"))])
	var island = game.island
	_dress_counts(island)
	_targets(island)
	_solids_list(island)
	_stop_room(island)
	_ground_check(island)
	_overlap_check(island)
	_pickup_check(island)
	for view: Array in VIEWS:
		var vtag: String = str(view[0])
		var sx: float = float(view[1])
		var sz: float = float(view[2])
		for hour: String in HOURS_SHOW:
			game.island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, Vector3(float(view[3]), float(island._ground_at(float(view[3]), float(view[5]))) + float(view[4]), float(view[5])))
			if hour == "dawn":
				await _mesh_stats(island, vtag)
				if vtag == "arrival":
					_arrival_breakdown(island)
			await _capture_still(vtag, hour)
	game.island.hour.apply_hour("dawn", false)
	await _walk_all(island)
	_complete()


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _place_shot(island, sx: float, sz: float, look: Vector3) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	explorer.third_person = true
	_aim_shot_at(look)
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(10)
	game.hud.visible = false


func _capture_still(vtag: String, hour: String) -> void:
	if still_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var name_text := "717-%s-%s-%s.png" % [tag, vtag, str(LABEL_HOUR.get(hour, hour))]
	img.save_png(still_dir.path_join(name_text))


func _mm_visible(node: Node) -> int:
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
		return mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
	return 0


func _mm_named(world, nm: String) -> int:
	return _mm_visible(world.find_child(nm, true, false))


func _count_path_lanterns(world) -> Dictionary:
	var trail := game.get_tree().get_nodes_in_group("path_lantern").size()
	var lane := 0
	var lit := 0
	# Source nodes, hidden or not: _batch_static_art keeps the merged lane-lantern
	# sources in the tree hidden, so visibility is not the measure of the build.
	for node in world.get_children():
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		if mi.mesh is CylinderMesh and absf((mi.mesh as CylinderMesh).height - 1.9) < 0.01 and absf((mi.mesh as CylinderMesh).bottom_radius - 0.09) < 0.01:
			lane += 1
	for post in game.get_tree().get_nodes_in_group("path_lantern"):
		for kid in post.get_children():
			if kid is OmniLight3D:
				lit += 1
	return {"trail": trail, "trail_lit": lit, "lane": lane}


func _dress_counts(island) -> void:
	var world = game.world
	var grass := _mm_named(world, "Grass")
	var flowers := _mm_named(world, "Flowers")
	var scatter := grass + flowers
	var daisies := _mm_named(world, "MeadowSunDaisies")
	var hang := _mm_named(world, "MarketHangingLanterns")
	var strips := _mm_named(world, "MarketHangingStrips")
	var fruit := _mm_named(world, "MarketHangingFruit")
	var valance := _mm_named(world, "MarketValance")
	var pennants := _mm_named(world, "MarketPennants")
	var pl := _count_path_lanterns(world)
	var stalls := game.get_tree().get_nodes_in_group("village_stall").size()
	var props := game.get_tree().get_nodes_in_group("village_prop").size()
	var lights: int = world.find_children("*", "Light3D", true, false).size()
	var solids := 0
	var occ := 0
	for node: Node in world.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder"):
			occ += 1
		else:
			solids += 1
	var island_bodies: int = island.find_children("*", "StaticBody3D", true, false).size()
	var fun = island.get("fun_pass")
	var pickups := 0 if fun == null else int(fun.pickups.size())
	var crouch := 0
	if fun != null:
		for p in fun.pickups:
			if bool(p.get("crouch_only", false)):
				crouch += 1
	var covers := 0 if fun == null else int(fun.covers.size())
	var pads := 0 if fun == null else int(fun.pads.size())
	var pots := 0 if fun == null else int(fun.pots.size())
	var puffs := 0 if fun == null else int(fun.puffs.size())
	var trees := 0
	for node in world.get_children():
		if node is Node3D and String(node.name).begins_with("@Node3D") and node.find_children("*", "StaticBody3D", true, false).size() > 0:
			trees += 1
	var gate_meshes := 0
	var gate: Node = world.find_child("MeadowSunGate", true, false)
	if gate != null:
		gate_meshes = gate.find_children("*", "MeshInstance3D", true, false).size()
	var arch_meshes := 0
	var arch: Node = world.find_child("MeadowWelcomeArch", true, false)
	if arch != null:
		arch_meshes = arch.find_children("*", "MeshInstance3D", true, false).size()
	print("QA717 dress tag=%s scatter_grass=%d scatter_flowers=%d scatter=%d dress_fixed daisies=%d hang_lanterns=%d hang_strips=%d hang_fruit=%d valance=%d pennants=%d trail_lanterns=%d(lit=%d) lane_lanterns=%d light_nodes=%d" % [
		tag, grass, flowers, scatter, daisies, hang, strips, fruit, valance, pennants,
		pl.trail, pl.trail_lit, pl.lane, lights])
	print("QA717 world tag=%s stalls=%d props=%d sun_gate=%s(meshes=%d) welcome_arch=%s(meshes=%d) tree_colliders=%d solids=%d camera_occ=%d island_bodies=%d" % [
		tag, stalls, props, str(gate != null), gate_meshes, str(arch != null), arch_meshes, trees, solids, occ, island_bodies])
	print("QA717 pickups tag=%s pickups=%d crouch_only=%d covers=%d pads=%d pots=%d puffs=%d" % [
		tag, pickups, crouch, covers, pads, pots, puffs])


func _seg_dist(px: float, pz: float, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((Vector2(px, pz) - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return Vector2(px, pz).distance_to(a + ab * t)


func _lane_dist(px: float, pz: float) -> float:
	var best := 99.0
	var p := Vector2(px, pz)
	for i in range(PATHS_LANE.size() - 1):
		best = minf(best, _seg_dist(px, pz, PATHS_LANE[i], PATHS_LANE[i + 1]))
	return best


func _bounds_2d(node: Node) -> Array:
	# World-space plan bounds of every visible mesh under this node: [centre, radius, bottom_y, centre3].
	var lo := Vector3(1.0e9, 1.0e9, 1.0e9)
	var hi := Vector3(-1.0e9, -1.0e9, -1.0e9)
	var found := false
	var stack: Array = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for child in cur.get_children():
			stack.append(child)
		if not (cur is MeshInstance3D):
			continue
		var mi := cur as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var xf: Transform3D = mi.global_transform
		var box: AABB = mi.mesh.get_aabb()
		for i in 8:
			var corner: Vector3 = xf * (box.position + Vector3(box.size.x if i & 1 else 0.0, box.size.y if i & 2 else 0.0, box.size.z if i & 4 else 0.0))
			lo = Vector3(minf(lo.x, corner.x), minf(lo.y, corner.y), minf(lo.z, corner.z))
			hi = Vector3(maxf(hi.x, corner.x), maxf(hi.y, corner.y), maxf(hi.z, corner.z))
			found = true
	if not found:
		return []
	var c := (lo + hi) * 0.5
	return [Vector2(c.x, c.z), maxf(hi.x - lo.x, hi.z - lo.z) * 0.5, lo.y, c]


func _dress_points(world) -> Array:
	# Ground-plane circles of the drawn non-collider dress that can crowd a lane.
	var out: Array = []
	for spec in [["VillageStall", "stall"], ["VillageProp_", "prop"], ["MarketRead346", "market_read"], ["MarketFocal334", "market_focal"],
			["MarketBell", "bell"], ["MarketLanternSpire", "spire"], ["MeadowSunGate", "sun_gate"],
			["BridgeLantern", "bridge_lantern"], ["BridgeArchLantern", "bridge_arch_lantern"]]:
		for node in world.find_children(str(spec[0]) + "*", "Node3D", true, false):
			if node is MeshInstance3D or not (node as Node3D).is_visible_in_tree():
				continue
			if str(spec[1]) in ["stall", "prop"] and not String(node.name).begins_with((str(spec[0]) + ("_" if str(spec[0]) == "VillageProp_" else ""))):
				continue
			var b: Array = _bounds_2d(node)
			if b.is_empty():
				continue
			out.append(["%s:%s" % [str(spec[1]), String(node.name)], b[0], b[1]])
	return out


func _solid_points(world, island) -> Array:
	var out: Array = []
	for node: Node in world.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder"):
			continue
		var b := node as Node3D
		var nm := String(b.name)
		if nm.begins_with("@"):
			nm = "%s<%s>" % [nm, String(b.get_parent().name)]
		out.append([nm, Vector2(b.global_position.x, b.global_position.z)])
	return out


func _targets(island) -> void:
	var world = game.world
	var gate: Node3D = world.find_child("MeadowSunGate", true, false) as Node3D
	var arch: Node = world.find_child("MeadowWelcomeArch", true, false)
	var tree: Node3D = world.find_child("star_tree_alpha8", true, false) as Node3D
	var eye := Vector3(0.0, float(island._ground_at(0.0, 30.0)) + 1.55, 30.0)
	var target := tree.global_position + Vector3(0.0, 2.2, 0.0) if tree != null else Vector3(0.0, 2.0, 14.0)
	var hit := _sight_line(island, eye, target)
	var on_tree := _hit_under(hit, tree)
	var lane_discs := 0
	for n in game.get_tree().get_nodes_in_group("market_read"):
		var mi := n as MeshInstance3D
		if mi != null and mi.mesh is CylinderMesh and absf((mi.mesh as CylinderMesh).height - 0.035) < 0.002:
			lane_discs += 1
	var def: Dictionary = island.definition
	var stops: Array = []
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append([str(spec.get("id", "?")), Vector2(at.x, at.z)])
	var friends: Array = []
	for spec: Dictionary in def.get("friends", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		friends.append([str(spec.get("id", "?")), Vector2(at.x, at.z)])
	var axis_min := 99.0
	var axis_who := ""
	for s: Array in stops + friends:
		var d := _lane_dist((s[1] as Vector2).x, (s[1] as Vector2).y)
		if d < axis_min:
			axis_min = d
			axis_who = str(s[0])
	# Open ground: nearest drawn dress and nearest solid to the centre (0,0) and to the arrival lane.
	var centre_min_solid := 99.0
	var centre_who := ""
	for sp: Array in _solid_points(world, island):
		if String(sp[0]).to_lower().contains("ground"):
			continue
		var p2: Vector2 = sp[1]
		var d := p2.length()
		if d < centre_min_solid:
			centre_min_solid = d
			centre_who = "%s@(%.1f,%.1f)" % [str(sp[0]), p2.x, p2.y]
	var centre_min_dress := 99.0
	var centre_dress_who := ""
	var lane_min_dress := 99.0
	var lane_dress_who := ""
	var lane_min_solid := 99.0
	var lane_solid_who := ""
	for dp: Array in _dress_points(world):
		var p2: Vector2 = dp[1]
		if float(dp[2]) <= 0.0:
			continue
		var dc: float = p2.length() - float(dp[2])
		if dc < centre_min_dress:
			centre_min_dress = dc
			centre_dress_who = "%s@(%.1f,%.1f)r=%.1f" % [str(dp[0]), p2.x, p2.y, float(dp[2])]
		if str(dp[0]).begins_with("sun_gate"):
			continue
		var dl: float = _lane_dist(p2.x, p2.y) - float(dp[2])
		if dl < lane_min_dress:
			lane_min_dress = dl
			lane_dress_who = "%s@(%.1f,%.1f)r=%.1f" % [str(dp[0]), p2.x, p2.y, float(dp[2])]
	for sp: Array in _solid_points(world, island):
		if String(sp[0]).to_lower().contains("ground"):
			continue
		var p2: Vector2 = sp[1]
		var dl := _lane_dist(p2.x, p2.y)
		if dl < lane_min_solid:
			lane_min_solid = dl
			lane_solid_who = "%s@(%.1f,%.1f)" % [str(sp[0]), p2.x, p2.y]
	# Count solid bodies within 4 m of the centre and within 2.5 m of the arrival lane.
	var solids_near_centre := 0
	var solids_near_lane := 0
	for sp: Array in _solid_points(world, island):
		if String(sp[0]).to_lower().contains("ground"):
			continue
		var p2: Vector2 = sp[1]
		if p2.length() <= 4.0:
			solids_near_centre += 1
		if _lane_dist(p2.x, p2.y) <= 2.5:
			solids_near_lane += 1
	var hit_name := "none"
	if not hit.is_empty():
		var hn: Node = hit.collider as Node
		hit_name = String(hn.name) + "<" + String(hn.get_parent().name) + ">"
	print("QA717 targets tag=%s gate=%s(%.2f,%.2f) welcome_arch=%s star_tree=%s sight_hit=%s sight_on_tree=%s lane_discs=%d stops=%d friends=%d axis_min=%.1f(%s)" % [
		tag, str(gate != null), gate.global_position.x if gate != null else -99.0, gate.global_position.z if gate != null else -99.0,
		str(arch != null), str(tree != null), hit_name, str(on_tree), lane_discs, stops.size(), friends.size(), axis_min, axis_who])
	print("QA717 open tag=%s centre_nearest_solid=%.2f(%s) centre_nearest_dress=%.2f(%s) lane_nearest_dress=%.2f(%s) lane_nearest_solid=%.2f(%s) solids_within4m_of_centre=%d solids_within2.5m_of_lane=%d" % [
		tag, centre_min_solid, centre_who, centre_min_dress, centre_dress_who, lane_min_dress, lane_dress_who, lane_min_solid, lane_solid_who, solids_near_centre, solids_near_lane])
	_check(arch == null and gate != null and tree != null, "717 one arrival gate: Sun Gate kept, welcome arch absent, Star Tree kept")
	_check(on_tree, "717 the arrival eye sees the Star Tree with no other prop in the way")
	_check(lane_discs == 0, "717 the lane has no worked-earth disc (got %d)" % lane_discs)


func _sight_line(island, eye: Vector3, target: Vector3) -> Dictionary:
	var space := (game.get_world_3d() as World3D).direct_space_state
	var query := PhysicsRayQueryParameters3D.create(eye, target)
	query.collide_with_areas = false
	query.collision_mask = 0xFFFFFFFF ^ (1 << 7)
	return space.intersect_ray(query)


func _hit_under(hit: Dictionary, root: Node) -> bool:
	if hit.is_empty() or root == null:
		return false
	var node: Node = hit.collider as Node
	var depth := 0
	while node != null and depth < 6:
		if node == root:
			return true
		node = node.get_parent()
		depth += 1
	return false


func _solids_list(island) -> void:
	var world = game.world
	# Solids an injected-W walk or a child can touch in the Meadow hub, written one
	# per line so the before and after logs can be diffed to name what changed.
	var rows: Array[String] = []
	for sp: Array in _solid_points(world, island):
		var p2: Vector2 = sp[1]
		rows.append("SOLID717 %s @(%.2f,%.2f)" % [str(sp[0]), p2.x, p2.y])
	rows.sort()
	for row in rows:
		print(row)
	# Colliders with no visible drawn mesh within 2.5 m of their centre in the hub.
	var drawn: Array = []
	for node: Node in world.find_children("*", "GeometryInstance3D", true, false):
		var gi := node as GeometryInstance3D
		if gi.is_visible_in_tree():
			drawn.append(Vector2(gi.global_position.x, gi.global_position.z))
	var orphan := 0
	for sp: Array in _solid_points(world, island):
		var p2: Vector2 = sp[1]
		if p2.length() > 45.0:
			continue
		var best := 99.0
		for d: Vector2 in drawn:
			best = minf(best, d.distance_to(p2))
		if best > 2.5:
			orphan += 1
			print("ORPHAN717 %s @(%.1f,%.1f) nearest_mesh=%.1f" % [str(sp[0]), p2.x, p2.y, best])
	print("QA717 solids tag=%s world_solids=%d orphan_solids=%d" % [tag, rows.size(), orphan])


func _stop_room(island) -> void:
	var world = game.world
	var stops: Array[Vector2] = []
	var def: Dictionary = island.definition
	for spec: Dictionary in def.get("stations", []) + def.get("puzzles", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append(Vector2(at.x, at.z))
	for spec: Dictionary in def.get("friends", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		stops.append(Vector2(at.x, at.z))
	var pts: Array = []
	for nm in ["Grass", "Flowers"]:
		var sn: Node = world.find_child(nm, true, false)
		if sn is MultiMeshInstance3D and (sn as MultiMeshInstance3D).multimesh != null:
			var smm: MultiMesh = (sn as MultiMeshInstance3D).multimesh
			for i in smm.instance_count:
				var sxf: Transform3D = (sn as Node3D).global_transform * smm.get_instance_transform(i)
				pts.append(Vector2(sxf.origin.x, sxf.origin.z))
	for sp: Array in _solid_points(world, island):
		pts.append(sp[1])
	var min_d := 1.0e9
	var within2 := 0
	for pt: Vector2 in pts:
		var best := 1.0e9
		for stop: Vector2 in stops:
			best = minf(best, pt.distance_to(stop))
		min_d = minf(min_d, best)
		if best < 2.0:
			within2 += 1
	print("QA717 stops tag=%s points=%d nearest_stop_dist=%.2f within2m=%d" % [tag, pts.size(), min_d, within2])


func _aabb_bottom(xf: Transform3D, box: AABB) -> float:
	var lo := 1.0e20
	for i in 8:
		var corner := box.position + Vector3(
			box.size.x if i & 1 else 0.0,
			box.size.y if i & 2 else 0.0,
			box.size.z if i & 4 else 0.0)
		lo = minf(lo, float((xf * corner).y))
	return lo


func _ground_check(island) -> void:
	var world = game.world
	var checked := 0
	var float_count := 0
	var sink_count := 0
	var worst := -999.0
	var worst_at := ""
	var lowest := 999.0
	var lowest_at := ""
	for spec in [["VillageStall", "stall"], ["VillageProp_", "prop"], ["MarketRead346", "market_read"],
			["MarketBell", "bell"], ["MarketLanternSpire", "spire"], ["MeadowSunGate", "sun_gate"],
			["MeadowSunDaisies", "daisies"]]:
		for node in world.find_children(str(spec[0]) + "*", "Node3D", true, false):
			if node is MeshInstance3D or not (node as Node3D).is_visible_in_tree():
				continue
			if str(spec[0]) == "VillageProp_" and not String(node.name).begins_with("VillageProp_"):
				continue
			var b: Array = _bounds_2d(node)
			if b.is_empty():
				continue
			var c3: Vector3 = b[3]
			var gy: float = float(world.height_at(c3.x, c3.z))
			var gap: float = float(b[2]) - gy
			checked += 1
			if gap > worst:
				worst = gap
				worst_at = "%s:%s@(%.1f,%.1f)" % [str(spec[1]), String(node.name), c3.x, c3.z]
			if gap < lowest:
				lowest = gap
				lowest_at = "%s:%s@(%.1f,%.1f)" % [str(spec[1]), String(node.name), c3.x, c3.z]
			if gap > 0.30:
				float_count += 1
				print("FLOAT717 %s:%s bottom=%.2f ground=%.2f gap=%.2f at=(%.1f,%.1f)" % [str(spec[1]), String(node.name), float(b[2]), gy, gap, c3.x, c3.z])
			if gap < -1.20:
				sink_count += 1
	# The 4 trail lanterns and the Sun Gate stand on the owner's ground function.
	for post in game.get_tree().get_nodes_in_group("path_lantern"):
		var p3: Vector3 = (post as Node3D).global_position
		var pgy: float = float(world.height_at(p3.x, p3.z))
		checked += 1
		if p3.y - pgy > worst:
			worst = p3.y - pgy
			worst_at = "%s@(%.1f,%.1f)" % [String(post.name), p3.x, p3.z]
		if p3.y - pgy > 0.02:
			float_count += 1
			print("FLOAT717 %s gap=%.2f" % [String(post.name), p3.y - pgy])
	print("QA717 ground tag=%s checked=%d floating_gt_0.30=%d sink_lt_-1.20=%d worst_gap=%.2f at=%s lowest_gap=%.2f at=%s" % [
		tag, checked, float_count, sink_count, worst, worst_at, lowest, lowest_at])


func _mesh_radius(mesh: Mesh, basis: Basis) -> float:
	var box := mesh.get_aabb()
	var sc := maxf(absf(basis.get_scale().x), absf(basis.get_scale().z))
	return maxf(box.size.x, box.size.z) * 0.5 * sc


func _shape_rects(body: StaticBody3D) -> Array:
	# World-space plan rectangles of every CollisionShape3D under this body.
	var out: Array = []
	for child in body.get_children():
		var cs := child as CollisionShape3D
		if cs == null or cs.disabled or cs.shape == null:
			continue
		var xf: Transform3D = cs.global_transform
		var lo := Vector2(1.0e9, 1.0e9)
		var hi := Vector2(-1.0e9, -1.0e9)
		if cs.shape is BoxShape3D:
			var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
			for i in 8:
				var c: Vector3 = xf * Vector3(half.x if i & 1 else -half.x, half.y if i & 2 else -half.y, half.z if i & 4 else -half.z)
				lo = Vector2(minf(lo.x, c.x), minf(lo.y, c.z))
				hi = Vector2(maxf(hi.x, c.x), maxf(hi.y, c.z))
		elif cs.shape is CylinderShape3D:
			var r := (cs.shape as CylinderShape3D).radius
			var o := Vector2(xf.origin.x, xf.origin.z)
			lo = o - Vector2(r, r)
			hi = o + Vector2(r, r)
		elif cs.shape is SphereShape3D:
			var r2 := (cs.shape as SphereShape3D).radius
			var o2 := Vector2(xf.origin.x, xf.origin.z)
			lo = o2 - Vector2(r2, r2)
			hi = o2 + Vector2(r2, r2)
		elif cs.shape is CapsuleShape3D:
			var r3 := (cs.shape as CapsuleShape3D).radius
			var o3 := Vector2(xf.origin.x, xf.origin.z)
			lo = o3 - Vector2(r3, r3)
			hi = o3 + Vector2(r3, r3)
		else:
			continue
		out.append(Rect2(lo, hi - lo))
	return out


func _overlap_check(island) -> void:
	# Solid bodies against each other, one plan rectangle per body (union of its
	# own shapes). Ground, pond, bridge and camera-occluder bodies are not part
	# of the hub's prop collision, and anything over 12 m a side is terrain.
	var world = game.world
	var rects: Array = []
	for node: Node in world.find_children("*", "StaticBody3D", true, false):
		if node.has_meta("camera_occluder"):
			continue
		var body := node as StaticBody3D
		var nm := String(body.name)
		if nm.begins_with("@"):
			nm = "%s<%s>" % [nm, String(body.get_parent().name)]
		var lower := (nm + "<" + String(body.get_parent().name) + ">").to_lower()
		if lower.contains("ground") or lower.contains("boundary") or lower.contains("water") or lower.contains("pond") or lower.contains("bridge") or lower.contains("rim") or lower.contains("deck"):
			continue
		var shapes: Array = _shape_rects(body)
		if shapes.is_empty():
			continue
		var r: Rect2 = shapes[0]
		for k in range(1, shapes.size()):
			r = r.merge(shapes[k])
		if r.size.x > 12.0 or r.size.y > 12.0:
			continue
		var parent_nm := String(body.get_parent().name)
		if nm.begins_with("PropCollider") or nm.begins_with("StallCollider") or nm == "SpireFoot" or nm.begins_with("GatePostFoot") or nm.begins_with("ThresholdPostFoot") or nm.begins_with("Bridge") or nm == "PondBridge" or nm.begins_with("ContactShadow") or nm.begins_with("Meadow"):
			pass
		rects.append([nm + "<" + parent_nm + ">", r])
	var overlaps := 0
	var area_sum := 0.0
	var hub_only := 0
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			var a: Rect2 = rects[i][1]
			var b: Rect2 = rects[j][1]
			var inter := a.intersection(b)
			var area := inter.size.x * inter.size.y
			if area > 0.05:
				overlaps += 1
				area_sum += area
				if inter.get_center().x > -6.0 and inter.get_center().x < 17.0 and inter.get_center().y > -3.0 and inter.get_center().y < 13.0:
					hub_only += 1
				print("QA717 overlap_pair tag=%s area=%.2f a=%s rect=%s b=%s rect=%s" % [
					tag, area, str(rects[i][0]), str(a), str(rects[j][0]), str(b)])
	print("QA717 overlap tag=%s colliders=%d overlaps=%.0f overlap_area=%.2f hub_market_overlaps=%d" % [tag, rects.size(), overlaps, area_sum, hub_only])


func _pickup_check(island) -> void:
	var fun = island.get("fun_pass")
	if fun == null:
		return
	var world = game.world
	var space := (game.get_world_3d() as World3D).direct_space_state
	var blocks: Array = []
	for spec in [["VillageStall", "stall"], ["VillageProp_", "prop"], ["MarketRead346", "market_read"], ["MarketBell", "bell"], ["MarketLanternSpire", "spire"]]:
		for node in world.find_children(str(spec[0]) + "*", "Node3D", true, false):
			if node is MeshInstance3D or not (node as Node3D).is_visible_in_tree():
				continue
			if str(spec[0]) == "VillageProp_" and not String(node.name).begins_with("VillageProp_"):
				continue
			var b: Array = _bounds_2d(node)
			if b.is_empty():
				continue
			blocks.append(["%s:%s" % [str(spec[1]), String(node.name)], b[0], b[1]])
	var inside := 0
	var near := 0
	var inside_list: Array[String] = []
	var nearest := 99.0
	for item: Dictionary in fun.pickups:
		var node: Node3D = item.get("node") as Node3D
		if node == null:
			continue
		var at: Vector3 = node.global_position
		var key := str(item.get("key", "?"))
		for blk: Array in blocks:
			var p2: Vector2 = blk[1]
			var d: float = Vector2(at.x - p2.x, at.z - p2.y).length() - float(blk[2])
			if d < nearest:
				nearest = d
			if d < 0.05:
				inside += 1
				inside_list.append("%s in %s (d=%.2f)" % [key, str(blk[0]), d])
		# Standing room: a walk-in pickup is taken inside a 1.45 m circle. Sample
		# 12 stand points on that circle at the child's ground height; a point is
		# free when a 0.32 m sphere at ankle/waist/eye meets no foreign solid.
		var free := 0
		for k in 12:
			var ang := TAU * float(k) / 12.0
			var px: float = at.x + cos(ang) * 1.20
			var pz: float = at.z + sin(ang) * 1.20
			var gy: float = float(world.height_at(px, pz))
			var ok := true
			for lift in [0.35, 1.0, 1.5]:
				var shape := SphereShape3D.new()
				shape.radius = 0.26
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = shape
				q.transform = Transform3D(Basis(), Vector3(px, gy + lift, pz))
				q.collision_mask = 1
				q.collide_with_areas = false
				q.exclude = [node.get_rid()] if node is CollisionObject3D else []
				for hit in space.intersect_shape(q, 8):
					var col = hit.get("collider")
					if col == null or not (col is Node):
						continue
					var cn := col as Node
					if cn == node or node.is_ancestor_of(cn) or cn.is_ancestor_of(node):
						continue
					var nmc := (String(cn.name) + "<" + String(cn.get_parent().name) + ">").to_lower()
					if nmc.contains("ground") or nmc.contains("boundary") or nmc.contains("water") or nmc.contains("floor") or nmc.contains("check") or nmc.contains("pickup") or nmc.contains("funpickup"):
						continue
					ok = false
					break
				if not ok:
					break
			if ok:
				free += 1
		if free == 0:
			near += 1
			inside_list.append("%s has no free stand point" % key)
	print("QA717 pickups_clear tag=%s pickups=%d in_prop_plan=%d no_free_stand_point=%d nearest_prop_gap=%.2f list=%s" % [
		tag, fun.pickups.size(), inside, near, nearest, "|".join(inside_list)])


func _mat_key(material: Material) -> String:
	if material == null:
		return "none"
	if material is ShaderMaterial:
		return "shader:" + str((material as ShaderMaterial).shader.resource_path)
	if material is BaseMaterial3D:
		var m := material as BaseMaterial3D
		return "%s|%s|%s|%.2f|%.2f|%d|%d|%d" % [
			m.get_class(), str(m.albedo_color), str(m.emission), m.emission_energy_multiplier,
			m.roughness, m.transparency, m.shading_mode, int(m.rim_enabled)]
	return material.get_class() + ":" + material.resource_path


func _mesh_stats(island, vtag: String) -> Dictionary:
	var nodes := 0
	var surfaces := 0
	var instances := 0
	var tris := 0
	var active := {}
	var keys := {}
	var stack: Array = [island]
	if game.world != null and game.world != island:
		stack.append(game.world)
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for child in cur.get_children():
			stack.append(child)
		if cur is MultiMeshInstance3D:
			var item := cur as MultiMeshInstance3D
			if not item.is_visible_in_tree() or item.multimesh == null or item.multimesh.mesh == null:
				continue
			var mm: MultiMesh = item.multimesh
			var n: int = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
			if n <= 0:
				continue
			nodes += 1
			instances += n
			var m: Mesh = mm.mesh
			surfaces += m.get_surface_count()
			tris += (m.get_faces().size() / 3) * n
			for s in m.get_surface_count():
				var mat: Material = item.material_override
				if mat == null:
					mat = m.surface_get_material(s)
				if mat != null:
					active[mat.get_instance_id()] = true
					keys[_mat_key(mat)] = true
			continue
		if cur is MeshInstance3D:
			var item := cur as MeshInstance3D
			if not item.is_visible_in_tree() or item.mesh == null:
				continue
			nodes += 1
			instances += 1
			surfaces += item.mesh.get_surface_count()
			tris += item.mesh.get_faces().size() / 3
			for s in item.mesh.get_surface_count():
				var mat: Material = item.get_active_material(s)
				if mat != null:
					active[mat.get_instance_id()] = true
					keys[_mat_key(mat)] = true
	var frame_draws := 0.0
	var frame_prims := 0.0
	for i in 6:
		await RenderingServer.frame_post_draw
		frame_draws += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		frame_prims += float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	frame_draws /= 6.0
	frame_prims /= 6.0
	print("QA717 stats tag=%s view=%s hour=dawn nodes=%d surfaces=%d instances=%d tris=%d materials=%d material_keys=%d frame_draws=%.1f frame_prims=%.1f" % [
		tag, vtag, nodes, surfaces, instances, tris, active.size(), keys.size(), frame_draws, frame_prims])
	return {"nodes": nodes, "surfaces": surfaces, "instances": instances, "tris": tris,
		"materials": active.size(), "keys": keys.size(), "frame_draws": frame_draws, "frame_prims": frame_prims}


func _arrival_breakdown(island) -> void:
	# Visible mesh nodes in the arrival camera's frustum, grouped by the branch of
	# the game they belong to, so the draw count can be read per family.
	var cam: Camera3D = explorer.camera
	var world = game.world
	var groups := {}
	var stack: Array = [game]
	var total := 0
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for child in cur.get_children():
			stack.append(child)
		if not (cur is GeometryInstance3D):
			continue
		var gi := cur as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		var c: Vector3 = gi.global_transform * gi.get_aabb().get_center()
		if not cam.is_position_in_frustum(c):
			continue
		total += 1
		var key := "other"
		if world != null and world.is_ancestor_of(cur):
			key = "meadow_world"
			if gi is MultiMeshInstance3D:
				key = "meadow_world_mm_" + String(cur.name)
			else:
				var p := cur.get_parent()
				if p == world:
					key = "meadow_world_loose"
				elif p != null and world.is_ancestor_of(p):
					key = "meadow_world:" + String(p.name)
		else:
			var n := cur
			var branch := ""
			var isl = game.get("island")
			while n.get_parent() != null and n.get_parent() != game:
				if n.get_parent() == isl:
					branch = String(cur.name).rstrip("0123456789")
					if not (cur is MultiMeshInstance3D) and cur.get_parent() != isl:
						branch = String(n.name)
				n = n.get_parent()
			if n == world:
				key = "meadow_world_loose"
			elif n == isl:
				key = "island:" + branch
			else:
				key = String(n.name)
		groups[key] = int(groups.get(key, 0)) + 1
	var parts: Array[String] = []
	var mat_rows: Array = []
	for k in groups:
		mat_rows.append([int(groups[k]), str(k)])
	mat_rows.sort_custom(func(a, b): return a[0] > b[0])
	for row in mat_rows:
		parts.append("%s=%d" % [str(row[1]), int(row[0])])
	print("QA717 arrival_geoms tag=%s frustum_geoms=%d groups=%s" % [tag, total, " ".join(parts)])


func _lane_floor(island, x: float, z: float) -> float:
	return float(game.world.height_at(x, z))


func _walk_segment(island, label: String, sx: float, sz: float, tx: float, tz: float, stop_radius: float, max_frames: int) -> void:
	_force_play()
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	var sy: float = _lane_floor(island, sx, sz)
	explorer.global_position = Vector3(sx, sy + 0.08, sz)
	_aim_at(Vector3(tx, _lane_floor(island, tx, tz) + 1.1, tz))
	await _seconds(0.35)
	_force_play()
	var start: Vector3 = explorer.global_position
	var prev := Vector2(start.x, start.z)
	var prev_y := start.y
	var min_clear := 99.0
	var max_clear := -99.0
	var below := 0
	var holes := 0
	var max_drop := 0.0
	var stall_frames := 0
	var max_stall_far := 0
	var frames := 0
	var reached := false
	_key(KEY_W, true)
	while frames < max_frames:
		await physics_frame
		frames += 1
		if not explorer.active:
			_force_play()
		var p: Vector3 = explorer.global_position
		var gy: float = _lane_floor(island, p.x, p.z)
		if not is_finite(gy) or gy == INF:
			holes += 1
			gy = p.y
		var clear := p.y - gy
		min_clear = minf(min_clear, clear)
		max_clear = maxf(max_clear, clear)
		if clear < -0.45:
			below += 1
		var drop := prev_y - p.y
		if drop > max_drop:
			max_drop = drop
		var cur := Vector2(p.x, p.z)
		var moved := cur.distance_to(prev)
		var remain := cur.distance_to(Vector2(tx, tz))
		if remain <= stop_radius:
			reached = true
			break
		if moved < 0.002 and remain > stop_radius + 0.3 and frames > 10:
			stall_frames += 1
			if stall_frames > max_stall_far:
				max_stall_far = stall_frames
		else:
			stall_frames = 0
		prev = cur
		prev_y = p.y
	_key(KEY_W, false)
	await _seconds(0.2)
	_force_play()
	var endp: Vector3 = explorer.global_position
	var end_gy: float = _lane_floor(island, endp.x, endp.z)
	var walked := Vector2(endp.x - start.x, endp.z - start.z).length()
	var remain_end := Vector2(endp.x - tx, endp.z - tz).length()
	print("QA717 walk tag=%s seg=%s frames=%d start=(%.2f,%.2f,%.2f) end=(%.2f,%.2f,%.2f) walked=%.2f remain=%.2f reached=%s end_clear=%.2f min_clear=%.2f max_clear=%.2f max_drop=%.2f holes=%d below=%d max_stall_far=%d floor=%s" % [
		tag, label, frames, start.x, start.y, start.z, endp.x, endp.y, endp.z, walked, remain_end, str(reached),
		endp.y - end_gy, min_clear, max_clear, max_drop, holes, below, max_stall_far, str(explorer.is_on_floor())])
	_check(holes == 0 and below == 0 and max_drop < 0.45,
		"717 walk %s has no hole and no fall-through (holes %d, below %d, max drop %.2f)" % [label, holes, below, max_drop])
	_check(reached and max_stall_far < 45,
		"717 walk %s reaches its target with no snag (reached %s, remain %.2f m, max stall far %d frames)" % [label, str(reached), remain_end, max_stall_far])
	if label.begins_with("stop:"):
		_check(absf(endp.y - end_gy) <= 0.60, "717 walk %s ends on the floor (clearance %.2f)" % [label, endp.y - end_gy])


func _walk_all(island) -> void:
	await _walk_segment(island, "arrival_to_gate", 0.0, 31.2, 0.0, 16.6, 0.6, 480)
	await _walk_segment(island, "far_side", 0.0, 11.0, 0.0, -6.0, 0.6, 480)
	await _walk_segment(island, "edge_left", -19.5, 31.0, -19.5, 17.0, 0.9, 480)
	await _walk_segment(island, "edge_right", 19.0, 31.0, 19.0, 11.0, 0.9, 480)
	var def: Dictionary = island.definition
	var stage := Vector2(0.0, 20.0)
	# The shape station sits inside the stone circle, so its walk enters by the
	# open gap at 80 degrees (between the 65 and 95 degree stones), not through a rock.
	var approach := {"meadow-shape": Vector2(0.174, 0.985)}
	var specs: Array = []
	specs.append_array(def.get("stations", []))
	specs.append_array(def.get("puzzles", []))
	for spec: Dictionary in specs:
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var stop := Vector2(at.x, at.z)
		var dir: Vector2 = approach.get(str(spec.get("id", "?")), (stage - stop).normalized())
		var start := stop + dir * 6.0
		await _walk_segment(island, "stop:" + str(spec.get("id", "?")), start.x, start.y, stop.x, stop.y, 3.0, 240)
	for spec: Dictionary in def.get("friends", []):
		var at := AdventureContent.vec(spec.get("at", [0, 0, 0]))
		var stop := Vector2(at.x, at.z)
		var dir := (stage - stop).normalized()
		var start := stop + dir * 6.0
		await _walk_segment(island, "friend:" + str(spec.get("id", "?")), start.x, start.y, stop.x, stop.y, 3.0, 240)
