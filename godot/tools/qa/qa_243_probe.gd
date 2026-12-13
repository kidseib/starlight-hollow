extends "res://tools/qa/qa_base.gd"

## Piece 243: the two faults audit 242 left open on 241.
##
## 1. The Falls sluice ramp's foot. A plain walk toward the gate stoped 2.1 m
##    short on a 0.45 m face. `bodies` names every collider at the approach and
##    the ground under it; `walk` walks from the path to the gate with no jump.
## 2. The Falls and Cove lips. `lip` flies one heading per run (the arg is
##    `<zone>:<index>`) from 3 m inside the lip, and prints the furthest radius
##    against the lip radius.
## `stills` takes the three review frames.
##
##   <godot> --headless --path godot --audio-driver Dummy \
##     --script res://tools/qa/qa_243_probe.gd -- <out-dir> [bodies|walk|lip falls:3|stills]

func _scenario() -> void:
	_settle_play()
	var args := OS.get_cmdline_user_args()
	var mode := "all"
	var heading := ""
	for arg in args:
		if arg in ["bodies", "walk", "lip", "skirt", "stills", "all"]:
			mode = arg
		elif arg.begins_with("falls:") or arg.begins_with("cove:") or arg in ["falls", "cove"]:
			heading = arg
	if mode == "stills":
		await _stills()
		return
	if mode == "bodies" or mode == "all":
		await _bodies()
	if mode == "walk" or mode == "all":
		await _walk_to_gate()
	if mode == "lip":
		await _lip_one(heading)
	if mode == "skirt":
		await _skirt(heading if heading in ["falls", "cove"] else "falls")


# --- 1. what stands at the ramp's foot --------------------------------------

func _bodies() -> void:
	var ok := await _go("falls")
	_check(ok, "The child reaches the Falls")
	await _seconds(0.6)
	var sluice: Node3D = game.island.get("sluice")
	_check(is_instance_valid(sluice), "The Falls builds its sluice")
	if not is_instance_valid(sluice):
		return
	var spec0: Dictionary = sluice.spec
	var entry0 := AdventureContent.vec(spec0.crossing_entry)
	var exit0 := AdventureContent.vec(spec0.crossing_exit)
	print("S243_BODIES sluice_at=%s entry=%s exit=%s" % [str(sluice.global_position), str(entry0), str(exit0)])
	for body in _static_bodies(sluice):
		var box := _box_of(body)
		var aabb := _world_aabb(body, box)
		print("S243_BODY name=%s shape=%s size=%s pos=%s aabb_y=[%.3f,%.3f] aabb_z=[%.3f,%.3f]" % [
			str(body.get_path()).replace(str(sluice.get_path()) + "/", ""),
			str(box.size), str((aabb.position + aabb.size * 0.5).round()),
			str(aabb.position.round()), aabb.position.y, aabb.position.y + aabb.size.y,
			aabb.position.z, aabb.position.z + aabb.size.z])
	# The walkable surface at x=6.8: a ray straight down, which reports the top of
	# whatever she could stand on, step by step along the whole approach.
	for i in 24:
		var z: float = 18.6 - float(i) * 0.2
		var down := PhysicsRayQueryParameters3D.create(Vector3(6.8, 6.0, z), Vector3(6.8, -6.0, z), 1)
		var top: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(down)
		var who := "-"
		if not top.is_empty():
			who = str((top.get("collider") as Node).get_parent().name)
		print("S243_TOP z=%.2f y=%.3f body=%s" % [z, float((top.get("position") as Vector3).y) if not top.is_empty() else -99.0, who])
	for body in _static_bodies(sluice):
		if not str(body.get_path()).contains("3870") and not str(body.get_path()).contains("3874"):
			continue
		for child in body.get_children():
			var collider := child as CollisionShape3D
			if collider != null:
				print("S243_RAMP_XF body=%s at=%s rot=%s size=%s" % [
					str(body.get_path()).get_file(), str(collider.global_position),
					str(collider.global_rotation_degrees.round()), str((collider.shape as BoxShape3D).size)])
	# What stands at the ramp's foot: the sluice's own bodies out of the way, then
	# the terrain layer on its own, so a prop and the ground can be told apart.
	var foot := Vector3(entry0.x, 0.0, entry0.z + 1.3)
	var saved := {}
	for body in _static_bodies(sluice):
		saved[body] = body.collision_layer
		body.collision_layer = 0
	var down1 := PhysicsRayQueryParameters3D.create(Vector3(foot.x, 8.0, foot.z), Vector3(foot.x, -8.0, foot.z), 1)
	var any: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(down1)
	var terrain := float(game.island._terrain_height(foot.x, foot.z))
	for body in saved.keys():
		(body as StaticBody3D).collision_layer = int(saved[body])
	print("S243_FOOT at=%s prop_y=%.3f prop=%s terrain=%.3f" % [
		str(foot.round()),
		float((any.get("position") as Vector3).y) if not any.is_empty() else -99.0,
		str(((any.get("collider") as Node).get_parent() as Node).name) if not any.is_empty() else "-", terrain])
	# Every solid in the approach corridor, so a prop in the line is named.
	for node in game.island.find_children("*", "StaticBody3D", true, false):
		var body := node as StaticBody3D
		var box := _box_of(body)
		if box.size == Vector3.ZERO:
			continue
		var aabb := _world_aabb(body, box)
		if aabb.end.z < 15.0 or aabb.position.z > 19.0:
			continue
		if aabb.end.x < 4.6 or aabb.position.x > 9.0:
			continue
		if aabb.end.y < 0.3:
			continue
		print("S243_CORRIDOR body=%s owner=%s aabb_x=[%.2f,%.2f] y=[%.2f,%.2f] z=[%.2f,%.2f]" % [
			str(body.get_path()).get_file(), str(body.get_parent().name),
			aabb.position.x, aabb.end.x, aabb.position.y, aabb.end.y,
			aabb.position.z, aabb.end.z])
	# The stall whose edge the foot ray caught: its drawn AABB and its colliders.
	var poke := PhysicsRayQueryParameters3D.create(Vector3(entry0.x, 8.0, entry0.z + 1.3), Vector3(entry0.x, -8.0, entry0.z + 1.3), 1)
	var poke_hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(poke)
	if not poke_hit.is_empty():
		var chain := []
		var walk: Node = (poke_hit.get("collider") as Node)
		for i in 5:
			if walk == null:
				break
			chain.append(walk.name)
			walk = walk.get_parent()
		print("S243_AT_FOOT y=%.3f chain=%s" % [float((poke_hit.get("position") as Vector3).y), str(chain)])
	var stall := game.island.find_child("VillageStall3", true, false) as Node3D
	if stall != null:
		var box := AABB()
		var first := true
		for item in stall.find_children("*", "MeshInstance3D", true, false):
			var mesh := item as MeshInstance3D
			if mesh.mesh == null:
				continue
			var local: AABB = mesh.get_aabb()
			for i in 8:
				var p := local.get_endpoint(i)
				var w: Vector3 = mesh.global_transform * p
				if first:
					box = AABB(w, Vector3.ZERO)
					first = false
				else:
					box = box.expand(w)
		print("S243_STALL at=%s drawn_x=[%.2f,%.2f] y=[%.2f,%.2f] z=[%.2f,%.2f]" % [
			str(stall.global_position.round()), box.position.x, box.end.x,
			box.position.y, box.end.y, box.position.z, box.end.z])
		for child in stall.find_children("*", "StaticBody3D", true, false):
			var body := child as StaticBody3D
			var shape_list := []
			for piece in body.get_children():
				var collider := piece as CollisionShape3D
				if collider != null and collider.shape != null:
					shape_list.append(collider.shape.get_class())
			print("S243_STALL_BODY at=%s shapes=%s layer=%d" % [
				str(body.global_position.round()), str(shape_list), body.collision_layer])
	# The ground she stands on, every 0.5 m along the approach, and the top of
	# everything a knee ray meets at the same points.
	var entry := entry0
	var dir := (exit0 - entry0)
	dir.y = 0.0
	dir = dir.normalized()
	var x := entry.x
	for i in 14:
		var z: float = entry.z + 3.5 - float(i) * 0.5
		var g := float(GroundProbe.height(game.island, x, z, entry.y))
		var ray := PhysicsRayQueryParameters3D.create(Vector3(x, g + 0.45, z), Vector3(x + dir.x * 3.0, g + 0.45, z + dir.z * 3.0), 1)
		var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(ray)
		print("S243_GROUND z=%.2f ground=%.3f knee_hit=%s at=%.2f body=%s" % [
			z, g, str(not hit.is_empty()),
			float((hit.get("position") as Vector3).y) if not hit.is_empty() else -99.0,
			str((hit.get("collider") as Node).get_parent().name) if not hit.is_empty() else "-"])


## Walk from the path to the gate, W only, no jump. Reports where she stops, how
## far that is from the gate's plane, the biggest ground rise she crossed in one
## frame, and the surface under her at the end.
func _walk_to_gate() -> void:
	var ok := await _go("falls")
	_check(ok, "The child reaches the Falls for the walk")
	await _seconds(0.6)
	var sluice: Node3D = game.island.get("sluice")
	var spec: Dictionary = sluice.spec
	var entry := AdventureContent.vec(spec.crossing_entry)
	var exit := AdventureContent.vec(spec.crossing_exit)
	var dir := (exit - entry)
	dir.y = 0.0
	dir = dir.normalized()
	var plane: Vector3 = (sluice.get("gate_blocker") as Node3D).global_position
	var from := entry - dir * 2.6
	from.y = float(GroundProbe.height(game.island, from.x, from.z, entry.y)) + 0.10
	# Face straight down the crossing: no steering, W only, and the aim through the
	# harness's own look path so the yaw is the one the walk uses.
	explorer.global_position = from
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(from + dir * 4.0)
	await _seconds(0.4)
	await _frames(6)
	var start: Vector3 = explorer.global_position
	var last: Vector3 = start
	var ymax := 0.0
	var still := 0
	var max_still := 0
	var frames := 0
	_key(KEY_W, true)
	while frames < 420:
		await physics_frame
		frames += 1
		var at: Vector3 = explorer.global_position
		ymax = maxf(ymax, at.y - last.y)
		var moved := Vector2(at.x - last.x, at.z - last.z).length()
		still = still + 1 if moved < 0.004 else 0
		max_still = maxi(max_still, still)
		if frames % 30 == 0:
			print("S243_WALK frame=%d at=%s along=%.2f ground=%.3f" % [
				frames, str(at.round()), _along(at, plane, dir),
				float(GroundProbe.height(game.island, at.x, at.z, at.y))])
		last = at
		if still > 40 and frames > 60:
			break
	_key(KEY_W, false)
	await _frames(6)
	var end: Vector3 = explorer.global_position
	var along := _along(end, plane, dir)
	var deck_top := _deck_top(sluice)
	print("S243_WALKIN frames=%d start=%s end=%s along=%.2f short=%.2f rise_max=%.3f still=%d feet=%.3f deck_top=%.3f" % [
		frames, str(start.round()), str(end.round()), along, -along if along < 0.0 else 0.0,
		ymax, max_still, end.y, deck_top])
	# She is on the deck and against the shut gate: her radius is what is left of
	# the distance, and a shut gate is not a route.
	_check(along > -0.6, "A plain walk reaches the deck's gate (%.2f m from its plane)" % along)
	_check(absf(end.y - deck_top) < 0.20, "A plain walk stands on the deck (feet %.2f, deck %.2f)" % [end.y, deck_top])
	_check(ymax < 0.35, "No frame on the way up rises more than a step (max %.3f m)" % ymax)
	# The gate's own path opens it; the same walk must now cross it on foot.
	sluice.quest.complete = true
	sluice._pull()
	await _frames(8)
	explorer.global_position = start
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(start + dir * 4.0)
	await _seconds(0.3)
	_key(KEY_W, true)
	var walk_frames := 0
	while walk_frames < 420:
		await physics_frame
		walk_frames += 1
		if _along(explorer.global_position, plane, dir) > 1.4:
			break
	_key(KEY_W, false)
	await _frames(4)
	var crossed := _along(explorer.global_position, plane, dir)
	print("S243_WALK_OPEN frames=%d end=%s past=%.2f open=%s" % [
		walk_frames, str(explorer.global_position.round()), crossed, str(sluice.is_open)])
	_check(crossed > 1.4, "With the gate open the same walk crosses it (%.2f m past)" % crossed)


## The ribbon's own bottom against the ground under it, all round the ring.
## `gap` is the ground height minus the ribbon's bottom: zero or more means the
## wall reaches below the walking surface and nothing can pass under it; less
## than zero is a hole to walk through.
func _skirt(zone: String) -> void:
	var ok := await _go(zone)
	_check(ok, "The child reaches %s for the skirt" % zone)
	await _seconds(0.6)
	var outline: PackedVector2Array = game.island.get("rim_outline")
	var wall := game.island.get_node_or_null("RimWall") as MeshInstance3D
	_check(wall != null and wall.mesh != null, "%s has a ribbon mesh to read" % zone)
	if wall == null or wall.mesh == null or outline.size() < 24:
		return
	var verts: PackedVector3Array = wall.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var mesh_box := wall.mesh.get_aabb()
	print("S243_WALLMESH zone=%s verts=%d aabb=%s" % [zone, verts.size(), str(mesh_box)])
	for child in wall.get_children():
		var body := child as StaticBody3D
		if body == null:
			continue
		print("S243_WALLBODY zone=%s layer=%d owners=%d disabled=%s" % [
			zone, body.collision_layer, body.get_shape_owners().size(), str(body.get_meta("disabled", false))])
		for piece in body.get_children():
			var collider := piece as CollisionShape3D
			if collider == null:
				continue
			print("S243_WALLSHAPE zone=%s disabled=%s aabb=%s" % [
				zone, str(collider.disabled), str((collider.shape as Shape3D).get_debug_mesh().get_aabb() if collider.shape is ConcavePolygonShape3D else AABB())])
	var worst := 99.0
	var worst_i := -1
	for i in 24:
		var idx := int(round(float(i) * float(outline.size()) / 24.0)) % outline.size()
		var p := outline[idx]
		var bottom := verts[idx * 2].y
		var top := verts[idx * 2 + 1].y
		var ground := float(GroundProbe.height(game.island, p.x, p.y, 0.0))
		var gap := ground - bottom
		if gap < worst:
			worst = gap
			worst_i = i
		print("S243_SKIRT zone=%s i=%d at=(%.1f,%.1f) ground=%.2f bottom=%.2f top=%.2f gap=%+.2f" % [
			zone, i, p.x, p.y, ground, bottom, top, gap])
	print("S243_SKIRT_WORST zone=%s i=%d gap=%+.2f" % [zone, worst_i, worst])
	_check(worst >= 0.0, "%s: the ribbon reaches the ground all round (worst %+.2f m)" % [zone, worst])


func _lip_one(arg: String) -> void:
	var parts := arg.split(":")
	if parts.size() != 2:
		_check(false, "The lip heading was named as <zone>:<index>")
		return
	var zone := parts[0]
	var index := int(parts[1])
	var ok := await _go(zone)
	_check(ok, "The child reaches %s for heading %d" % [zone, index])
	await _seconds(0.6)
	var walls: int = int(game.island.get("rim_walls"))
	var outline: PackedVector2Array = game.island.get("rim_outline")
	_check(walls > 0 and outline.size() >= 24, "%s carries its lip ring (%d points)" % [zone, outline.size()])
	if outline.size() < 24:
		return
	# Heading index i is the direction from the island centre: the ring point
	# furthest out along it, so the walk goes through the wall square on.
	var dir := Vector2(cos(TAU * float(index) / 24.0), sin(TAU * float(index) / 24.0))
	var lip := _pick_lip(outline, dir)
	var lip_radius := lip.length()
	var inward := (Vector2.ZERO - lip).normalized()
	var stand2 := lip + inward * 3.0
	var stand := Vector3(stand2.x, 0.0, stand2.y)
	stand.y = float(GroundProbe.height(game.island, stand.x, stand.z, lip.y)) + 0.10
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(stand + Vector3(-inward.x, 0.0, -inward.y) * 5.0)
	await _seconds(0.4)
	await _frames(8)
	var start: Vector3 = explorer.global_position
	var start_r := Vector2(start.x, start.z).length()
	# Is the ribbon itself there, ahead of her, at chest height?
	var chest := start + Vector3.UP * 0.9
	var out3 := Vector3(-inward.x, 0.0, -inward.y)
	var far: Vector3 = Vector3(lip.x, chest.y, lip.y) + out3 * 3.0
	var look := PhysicsRayQueryParameters3D.create(chest, far, 1)
	var wall_hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(look)
	var wall_dist := -1.0
	var wall_who := "-"
	if not wall_hit.is_empty():
		var p: Vector3 = wall_hit.get("position")
		wall_dist = Vector2(p.x - start.x, p.z - start.z).length()
		wall_who = str(((wall_hit.get("collider") as Node).get_parent() as Node).name)
	print("S243_WALLRAY zone=%s i=%d dist=%.2f body=%s" % [zone, index, wall_dist, wall_who])
	var far_r := start_r
	var low := 99.0
	var high := -99.0
	var snapped := false
	var prev: Vector3 = start
	_key(KEY_W, true)
	var frames := 0
	while frames < 240:
		await physics_frame
		frames += 1
		var at: Vector3 = explorer.global_position
		if prev.distance_to(at) > 5.0:
			snapped = true
		prev = at
		var r := Vector2(at.x, at.z).length()
		far_r = maxf(far_r, r)
		low = minf(low, at.y)
		high = maxf(high, at.y)
		if r > lip_radius + 0.02 or snapped:
			break
	_key(KEY_W, false)
	await _frames(4)
	var end: Vector3 = explorer.global_position
	var depth := _ring_depth(Vector2(end.x, end.z), outline)
	print("S243_LIP zone=%s i=%d heading=%.0f lip=(%.1f,%.1f) lip_r=%.2f stand_r=%.2f far_r=%.2f over=%+.2f depth=%+.2f y=[%.2f,%.2f] frames=%d snapped=%s end=%s" % [
		zone, index, float(index) * 15.0, lip.x, lip.y, lip_radius, start_r, far_r, far_r - lip_radius,
		depth, low, high, frames, str(snapped), str(end.round())])
	# Inside the ring is the only pass: a heading that ends on the sea side is out,
	# however far it got.
	_check(not snapped and depth > 0.0,
		"%s heading %d stays inside the lip (far_r %.2f of %.2f, depth %+.2f)" % [zone, index, far_r, lip_radius, depth])


# --- 3. the stills ----------------------------------------------------------

func _stills() -> void:
	# The first grab of a windowed run comes back as the clear colour before the 3D
	# frame is presented: 243 got a black ramp still twice, at two different camera
	# stands, while the second and third stills of the same run were fine. Spend the
	# first grab on nothing.
	await _capture("243-warmup")
	DirAccess.remove_absolute(out_dir.path_join("243-warmup.png"))
	for spec in [["falls", "ramp"], ["falls", "gate"], ["cove", "edge"]]:
		var zone: String = spec[0]
		var which: String = spec[1]
		var ok := await _go(zone)
		_check(ok, "The child reaches %s for the %s still" % [zone, which])
		await _seconds(0.6)
		if which == "ramp":
			await _ramp_still()
		elif which == "gate":
			await _gate_still()
		else:
			await _lip_still(zone)
		await _capture("243-%s-%s" % [zone, which])
		print("S243_STILL zone=%s what=%s file=%s" % [zone, which, out_dir.path_join("243-%s-%s.png" % [zone, which])])


func _ramp_still() -> void:
	# From the path, looking at the foot of the ramp: the frame a child has as she
	# walks up. Low and close so the slope is the subject.
	var sluice: Node3D = game.island.get("sluice")
	var entry := AdventureContent.vec(sluice.spec.crossing_entry)
	var exit := AdventureContent.vec(sluice.spec.crossing_exit)
	var dir := (exit - entry)
	dir.y = 0.0
	dir = dir.normalized()
	# The same ground as the gate still, which renders cleanly: 5.5 m and 1.9 m back
	# both put the chase camera inside the village geometry and the frame came out
	# black. The aim is what differs — through the ramp to the deck past it.
	var at := entry - dir * 1.7
	at.y = float(GroundProbe.height(game.island, at.x, at.z, entry.y)) + 0.10
	var look := entry + dir * 1.6 + Vector3(0.0, 0.15, 0.0)
	await _stand_at(at, look)


func _gate_still() -> void:
	var sluice: Node3D = game.island.get("sluice")
	var blocker: Node3D = sluice.get("gate_blocker")
	var at: Vector3 = blocker.global_position
	var entry := AdventureContent.vec(sluice.spec.crossing_entry)
	var exit := AdventureContent.vec(sluice.spec.crossing_exit)
	var dir := (exit - entry)
	dir.y = 0.0
	dir = dir.normalized()
	var stand := at - dir * 3.4
	stand.y = float(GroundProbe.height(game.island, stand.x, stand.z, entry.y)) + 0.10
	await _stand_at(stand, at + Vector3(0.0, 0.6, 0.0))


func _lip_still(zone: String) -> void:
	var outline: PackedVector2Array = game.island.get("rim_outline")
	var lip := _pick_lip(outline, Vector2(-1.0, 0.0))
	var inward := (Vector2.ZERO - lip).normalized()
	# 2 m inside the lip, level look over it: the first frame looked at the grass at
	# her feet and the crest hid the drop, so it showed nothing about the edge.
	var at := lip + inward * 2.0
	var stand := Vector3(at.x, 0.0, at.y)
	stand.y = float(GroundProbe.height(game.island, stand.x, stand.z, lip.y)) + 0.10
	await _stand_at(stand, Vector3(lip.x, stand.y + 1.35, lip.y))


func _stand_at(spot: Vector3, look: Vector3) -> void:
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	# Long enough for the first zone build to finish drawing, so the first still of
	# a run is not a black frame (243: it was).
	await _seconds(0.6)
	await _frames(14)


# --- helpers ----------------------------------------------------------------

## The deck's walked surface in world space: its own body plus the plank over it.
func _deck_top(sluice: Node3D) -> float:
	var body := sluice.find_child("CrossingDeck", true, false) as Node3D
	if body == null:
		return -99.0
	return body.global_position.y + float(sluice.get("DECK_SURFACE"))


func _along(at: Vector3, plane: Vector3, dir: Vector3) -> float:
	return Vector2(at.x - plane.x, at.z - plane.z).dot(Vector2(dir.x, dir.z))


func _static_bodies(node: Node) -> Array[StaticBody3D]:
	var out: Array[StaticBody3D] = []
	for child in node.find_children("*", "StaticBody3D", true, false):
		out.append(child as StaticBody3D)
	return out


func _box_of(body: StaticBody3D) -> BoxShape3D:
	for child in body.get_children():
		var collider := child as CollisionShape3D
		if collider != null and collider.shape is BoxShape3D:
			return collider.shape as BoxShape3D
	return BoxShape3D.new()


func _world_aabb(body: StaticBody3D, box: BoxShape3D) -> AABB:
	var collider: CollisionShape3D = null
	for child in body.get_children():
		if child is CollisionShape3D:
			collider = child as CollisionShape3D
			break
	if collider == null:
		return AABB(body.global_position, Vector3.ZERO)
	var xf := collider.global_transform
	var half := box.size * 0.5
	var out := AABB(xf * Vector3(-half.x, -half.y, -half.z), Vector3.ZERO)
	for i in 8:
		var p := Vector3(half.x if i & 1 else -half.x, half.y if i & 2 else -half.y, half.z if i & 4 else -half.z)
		out = out.expand(xf * p)
	return out


## Signed distance from a point to the lip ring: positive inside, negative out.
## The ring is a polyline, so a straight radius test can call a point outside
## while it is still inside the wall; this measures the wall itself.
func _ring_depth(p: Vector2, poly: PackedVector2Array) -> float:
	var best := 1.0e9
	var n := poly.size()
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var ab := b - a
		var t := 0.0 if ab.length_squared() < 0.000001 else clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best if _inside_ring(p, poly) else -best


func _inside_ring(p: Vector2, poly: PackedVector2Array) -> bool:
	var inside := false
	var n := poly.size()
	var j := n - 1
	for i in n:
		var a := poly[i]
		var b := poly[j]
		if ((a.y > p.y) != (b.y > p.y)) \
				and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x):
			inside = not inside
		j = i
	return inside


func _pick_lip(outline: PackedVector2Array, dir: Vector2) -> Vector2:
	var best := outline[0]
	var best_dot := -1.0e9
	for p in outline:
		var d := p.normalized().dot(dir)
		if d > best_dot:
			best_dot = d
			best = p
	return best


func _settle_play() -> void:
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		if is_instance_valid(game.cinematic) and game.cinematic.playing:
			game.cinematic.finish()
		game.hud.hide_menu()
		paused = false
		explorer.set_active(true)
		await _frames(2)
	var start := Vector3(0.0, 0.0, 30.0)
	await _stand_at(Vector3(start.x, float(GroundProbe.height(game.island, start.x, start.z, start.y)) + 0.10, start.z), start + Vector3.FORWARD)
