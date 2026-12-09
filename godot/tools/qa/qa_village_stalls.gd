extends "res://tools/qa/qa_base.gd"

## The Meadow village stalls, proved from the child's walked line.
##
## Every number comes from world/village_stalls.gd, the single owner of the set:
## four stalls (position, yaw, scale, cloth colour, special, lit) and eight prop
## placements. The probe walks the main path past the row by input, records every
## position the child takes, and prints the true nearest distance from that line
## to each stall's real mesh footprint (its world AABB in plan view, not a guessed
## radius). Then it shoots the row from 12, 8 and 4 m on the walked line and the
## special stall straight on, aimed from the owner's own coordinates.

const LINE_START := Vector2(1.30, 20.6)
const LINE_END_Z := 7.2
const BODY := 0.55
const SUNK_MAX := 0.30

var world: MeadowWorld


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(1.5)
	var found := root.find_children("*", "MeadowWorld", true, false)
	world = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		print("STALLS no world")
		return

	var stalls := game.get_tree().get_nodes_in_group("village_stall")
	var props := game.get_tree().get_nodes_in_group("village_prop")
	print("STALLS nodes=%d props=%d expected=%d expected_props=%d" % [
		stalls.size(), props.size(), VillageStalls.count(), VillageStalls.prop_count()])
	_check(stalls.size() == VillageStalls.count(),
		"The world builds every stall the owner lists (%d/%d)" % [stalls.size(), VillageStalls.count()])
	_check(props.size() == VillageStalls.prop_count(),
		"The world sets down every prop the owner lists (%d/%d)" % [props.size(), VillageStalls.prop_count()])

	var specials := 0
	var lits := 0
	var floating := 0
	var sunk := 0
	for node in stalls:
		var stall := node as Node3D
		if bool(stall.get_meta("special", false)):
			specials += 1
		if bool(stall.get_meta("lit", false)):
			lits += 1
		var p3 := stall.global_position
		var gap := p3.y - world.height_at(p3.x, p3.z)
		if gap > 0.02:
			floating += 1
		if gap < -SUNK_MAX:
			sunk += 1
		print("STALL %s at=%s gap=%.2f special=%s lit=%s" % [
			stall.name, str(p3.round()), gap, str(stall.get_meta("special", false)),
			str(stall.get_meta("lit", false))])
	_check(specials == VillageStalls.special_count(),
		"Exactly one stall is the special (%d/%d)" % [specials, VillageStalls.special_count()])
	_check(lits == VillageStalls.lit_count(),
		"The lit count matches the owner (%d/%d)" % [lits, VillageStalls.lit_count()])
	_check(floating == 0, "No stall floats over the ground (%d)" % floating)
	_check(sunk == 0, "No stall is sunk deeper than %.2f m (%d)" % [SUNK_MAX, sunk])

	# Walk the main path past the whole row, by input, and keep every position.
	var start := Vector3(LINE_START.x, world.height_at(LINE_START.x, LINE_START.y) + 0.05, LINE_START.y)
	game.explorer.global_position = start
	game.explorer.velocity = Vector3.ZERO
	game.explorer.rotation.y = atan2(-(1.1 - start.x), -(start.z - 2.0))
	if game.explorer.camera:
		game.explorer.camera.rotation.x = -0.05
	await _frames(10)
	var walked: Array[Vector2] = []
	var slow_run := 0
	var worst_slow := 0
	Input.action_press("forward")
	for i in 720:
		await physics_frame
		var p: Vector3 = game.explorer.global_position
		walked.append(Vector2(p.x, p.z))
		var speed := Vector2(game.explorer.velocity.x, game.explorer.velocity.z).length()
		if walked.size() > 40 and speed < 0.25:
			slow_run += 1
			worst_slow = maxi(worst_slow, slow_run)
		else:
			slow_run = 0
		if p.z < LINE_END_Z:
			break
	Input.action_release("forward")
	var end: Vector3 = game.explorer.global_position
	print("STALLS walk end=%s samples=%d longest_slow_run=%d" % [str(end.round()), walked.size(), worst_slow])
	_check(walked.size() > 60, "The child walked the row (%d samples)" % walked.size())
	_check(end.z < LINE_END_Z + 0.4, "The walk reached the south end of the row (z %.1f)" % end.z)
	_check(worst_slow < 22,
		"The child never stalled on the path beside the row (longest slow run %d frames)" % worst_slow)

	# True nearest distance from the walked line to each stall's real footprint:
	# the world AABB of its meshes, flattened to plan view.
	var min_clear := 99.0
	var nearest_at := ""
	var inside := 0
	for node in stalls:
		var stall := node as Node3D
		var rect := _footprint(stall)
		var nearest := 99.0
		for s in walked:
			var d := _rect_distance(s, rect)
			nearest = minf(nearest, d)
			if d <= 0.0:
				inside += 1
		print("STALL %s footprint=%.1fx%.1f m nearest=%.2f" % [
			stall.name, rect.size.x, rect.size.y, nearest])
		if nearest < min_clear:
			min_clear = nearest
			nearest_at = stall.name
	print("STALLS min_clearance=%.2f nearest=%s body=%.2f inside=%d" % [
		min_clear, nearest_at, BODY, inside])
	_check(inside == 0, "No walked position enters a stall footprint (%d)" % inside)
	_check(min_clear >= BODY,
		"No stall footprint comes within the child's body radius of the walked line (min %.2f m)" % min_clear)

	# Colliders: every stall is solid on its real parts, not a picture. The
	# counter, shelves and posts must sit inside the mesh footprint and cover a
	# real share of it; the walked line must not enter any of them.
	var with_body := 0
	var outside_mesh := 0
	var thin := 0
	var collider_inside := 0
	var collider_clear := 99.0
	for node in stalls:
		var stall := node as Node3D
		var body := stall.get_node_or_null("StallCollider") as StaticBody3D
		if body == null:
			continue
		with_body += 1
		var rect := _shape_rect(body)
		var foot := _footprint(stall)
		if not foot.grow(0.30).encloses(rect):
			outside_mesh += 1
			print("COLLIDER %s reaches outside its mesh footprint: %s vs %s" % [stall.name, str(rect), str(foot)])
		# Compare in the stall's own frame: a rotated stall's world AABB grows
		# while its collider does not, which read as "thin" after the stalls
		# turned to face the path. The local areas are rotation-invariant.
		var local_rect := _local_shape_rect(body, stall)
		var local_foot := _local_footprint(stall)
		if local_rect.get_area() < local_foot.get_area() * 0.35:
			thin += 1
			print("COLLIDER %s covers %.1f m2 of a %.1f m2 local footprint" % [stall.name, local_rect.get_area(), local_foot.get_area()])
		for s in walked:
			var d := _rect_distance(s, rect)
			collider_clear = minf(collider_clear, d)
			if d <= 0.0:
				collider_inside += 1
	print("STALLS colliders=%d/%d outside=%d thin=%d walked_inside=%d min_collider_clear=%.2f" % [
		with_body, stalls.size(), outside_mesh, thin, collider_inside, collider_clear])
	_check(with_body == stalls.size(), "Every stall has a collider (%d/%d)" % [with_body, stalls.size()])
	_check(outside_mesh == 0, "Every stall collider sits inside its mesh footprint (%d outside)" % outside_mesh)
	_check(thin == 0, "Every stall collider covers the solid parts, not a token box (%d thin)" % thin)
	_check(collider_inside == 0,
		"No walked position enters a stall collider (%d, min %.2f m)" % [collider_inside, collider_clear])

	# A hand on the counter: walk at the first ordinary stall from 2.2 m in front
	# and stop against it. The child must reach the counter face, not pass through.
	var counter_stall: Node3D = null
	for node in stalls:
		if not bool((node as Node3D).get_meta("special", false)):
			counter_stall = node as Node3D
			break
	if counter_stall != null:
		var counter := _counter_rect(counter_stall)
		# Which way is the counter's front? The owner's yaw turns local +z
		# toward the walk; use the stall's own basis and step 2.2 m along it.
		var out := counter_stall.global_transform.basis * Vector3(0.0, 0.0, 1.0)
		var stand := Vector2(counter_stall.global_position.x + out.x * 2.2,
			counter_stall.global_position.z + out.z * 2.2)
		await _stand_at(stand, counter.get_center())
		Input.action_press("forward")
		await _frames(90)
		Input.action_release("forward")
		var at: Vector3 = game.explorer.global_position
		var reach := _rect_distance(Vector2(at.x, at.z), counter)
		print("STALLS counter_reach=%.2f at=%s face=%s" % [reach, str(at.round()), str(counter)])
		_check(reach > 0.02 and reach < 0.75,
			"The child walks up to the counter and stops at its face (%.2f m)" % reach)
		_check(not counter.has_point(Vector2(at.x, at.z)),
			"The child does not pass through the counter")
		# The face at the distance a child actually stands: the probe's own stop
		# point, straight at the counter, not the 4 m corner shot.
		_name_pixels("stalls-counter")
		await _capture("stalls-counter")

	# Frame time while the market is in view, three samples of 90 frames.
	var market := _cluster_centre(stalls)
	var total := 0.0
	var worst := 0.0
	var over := 0
	var frames := 0
	for z: float in [14.0, 9.5, 5.5]:
		await _stand_at(Vector2(1.15, z), market)
		await _frames(20)
		var last := Time.get_ticks_usec()
		var sample := 0.0
		var sample_worst := 0.0
		for f in 90:
			await physics_frame
			var now := Time.get_ticks_usec()
			var ms := (now - last) / 1000.0
			last = now
			sample += ms
			sample_worst = maxf(sample_worst, ms)
			total += ms
			frames += 1
			worst = maxf(worst, ms)
			if ms > 22.2:
				over += 1
		print("STALLS frame z=%.1f avg=%.2f worst=%.2f" % [z, sample / 90.0, sample_worst])
	print("STALLS frames=%d avg=%.2f worst=%.2f over22=%d" % [frames, total / maxf(frames, 1), worst, over])

	# Stills from the child's own camera. The 4 m shot stands on the path west of
	# the square, so the fronts face the camera; the 8 m and 12 m shots look down
	# the path from the north, the way a child approaches. Each prints its true
	# distance to the square's centre.
	# All three shots look down the path from the north, the way a child walks to
	# the market. A square-on 4 m stand from the west is inside the Star Tree, so
	# it cannot show a counter face; the 4 m shot is the path view at 4 m.
	for pair in [[4.0, "stalls-4m"], [8.0, "stalls-8m"], [12.0, "stalls-12m"]]:
		var d: float = pair[0]
		var stand := Vector2(1.15, market.y + d - 0.2) if d > 5.0 else Vector2(1.15, market.y + 2.0)
		await _stand_at(stand, market)
		print("STALLS still %s stand=%s distance=%.2f" % [pair[1], str(stand), stand.distance_to(market)])
		_name_pixels(pair[1])
		await _capture(pair[1])
	var special: Vector2 = VillageStalls.STALLS[VillageStalls.special_index()]["at"]
	await _stand_at(Vector2(special.x - 6.4, special.y + 0.2), special)
	await _capture("stalls-special")


func _footprint(stall: Node3D) -> Rect2:
	var box := AABB()
	var first := true
	for node in stall.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null:
			continue
		var world_box: AABB = item.global_transform * item.get_aabb()
		if first:
			box = world_box
			first = false
		else:
			box = box.merge(world_box)
	return Rect2(Vector2(box.position.x, box.position.z), Vector2(box.size.x, box.size.z))


func _rect_distance(p: Vector2, rect: Rect2) -> float:
	var dx := maxf(maxf(rect.position.x - p.x, 0.0), p.x - (rect.position.x + rect.size.x))
	var dz := maxf(maxf(rect.position.y - p.y, 0.0), p.y - (rect.position.y + rect.size.y))
	return sqrt(dx * dx + dz * dz)


## Name what a player actually sees at five screen points. For each point, cast
## the camera's own ray and intersect it with every mesh surface in the island,
## in the surface's own space, so the answer is a material name, not a guess.
## Prints: point, mesh path, surface material, distance.
func _name_pixels(tag: String) -> void:
	var camera: Camera3D = game.explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	var points := {
		"centre": Vector2(0.5, 0.5),
		"left": Vector2(0.25, 0.5),
		"right": Vector2(0.75, 0.5),
		"top": Vector2(0.5, 0.75),
		"bottom": Vector2(0.5, 0.25),
	}
	for label: String in points:
		var screen: Vector2 = points[label] * view
		var hit := _cast(camera.project_ray_origin(screen), camera.project_ray_normal(screen))
		print("PIXEL %s %s -> %s [%s] %.2f m" % [tag, label, hit[0], hit[1], hit[2]])
	# The goods have their own rays: each goods mesh's centre is projected and the
	# camera ray that lands on it is cast, so the answer is "this jar is in the
	# frame" or "a wall stands in front of it", by name.
	for stall: Node in world.find_children("VillageStall*", "Node3D", true, false):
		for goods: Node in stall.find_children("Goods", "Node3D", true, false):
			for node: Node in goods.find_children("*", "MeshInstance3D", true, false):
				var item := node as MeshInstance3D
				var centre := item.global_position
				if camera.is_position_behind(centre):
					print("GOODS %s %s behind" % [tag, item.name])
					continue
				var screen: Vector2 = camera.unproject_position(centre)
				var aimed := _cast(camera.project_ray_origin(screen), camera.project_ray_normal(screen))
				print("GOODS %s %s -> %s [%s] %.2f m" % [tag, item.name, aimed[0], aimed[1], aimed[2]])


## The first mesh surface a ray meets: name, surface material, distance.
func _cast(from: Vector3, dir: Vector3) -> Array:
	var best := INF
	var best_name := "sky"
	var best_mat := ""
	for node: Node in world.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null or not item.is_visible_in_tree():
			continue
		var inv := item.global_transform.affine_inverse()
		var local_from := inv * from
		var local_dir := ((inv * (from + dir)) - local_from).normalized()
		for s in item.mesh.get_surface_count():
			var arrays := item.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			if indices.is_empty():
				continue
			for i in range(0, indices.size(), 3):
				var hit = Geometry3D.ray_intersects_triangle(local_from, local_dir,
					verts[indices[i]], verts[indices[i + 1]], verts[indices[i + 2]])
				if hit == null:
					continue
				var d: float = from.distance_to(hit)
				if d < best:
					best = d
					best_name = str(item.get_path())
					var mat := item.mesh.surface_get_material(s)
					best_mat = "" if mat == null else String(mat.resource_name)
	return [best_name, best_mat, best]


## The collider's plan rect in the stall's own frame.
func _local_shape_rect(body: StaticBody3D, stall: Node3D) -> Rect2:
	var box := AABB()
	var first := true
	for node in body.find_children("*", "CollisionShape3D", true, false):
		var shape := node as CollisionShape3D
		var b: BoxShape3D = shape.shape as BoxShape3D
		if b == null:
			continue
		var local := shape.transform * AABB(-b.size * 0.5, b.size)
		box = local if first else box.merge(local)
		first = false
	return Rect2(Vector2(box.position.x, box.position.z), Vector2(box.size.x, box.size.z))


## The mesh's plan rect in the stall's own frame.
func _local_footprint(stall: Node3D) -> Rect2:
	var box := AABB()
	var first := true
	for node in stall.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null:
			continue
		var local: AABB = (stall.global_transform.affine_inverse() * item.global_transform) * item.get_aabb()
		box = local if first else box.merge(local)
		first = false
	return Rect2(Vector2(box.position.x, box.position.z), Vector2(box.size.x, box.size.z))


## The plan view of every shape under a body, merged into one rect.
func _shape_rect(body: StaticBody3D) -> Rect2:
	var box := AABB()
	var first := true
	for node in body.find_children("*", "CollisionShape3D", true, false):
		var shape := node as CollisionShape3D
		var b: BoxShape3D = shape.shape as BoxShape3D
		if b == null:
			continue
		var local := shape.transform * AABB(-b.size * 0.5, b.size)
		var world_box: AABB = body.global_transform * local
		box = world_box if first else box.merge(world_box)
		first = false
	return Rect2(Vector2(box.position.x, box.position.z), Vector2(box.size.x, box.size.z))


## The counter: the first low box shape, which is the chest-height panel.
func _counter_rect(stall: Node3D) -> Rect2:
	var body := stall.get_node_or_null("StallCollider") as StaticBody3D
	if body == null:
		return Rect2()
	for node in body.find_children("*", "CollisionShape3D", true, false):
		var shape := node as CollisionShape3D
		var b: BoxShape3D = shape.shape as BoxShape3D
		if b == null or b.size.y > 1.2:
			continue
		var local := shape.transform * AABB(-b.size * 0.5, b.size)
		var world_box: AABB = body.global_transform * local
		return Rect2(Vector2(world_box.position.x, world_box.position.z),
			Vector2(world_box.size.x, world_box.size.z))
	return Rect2()




## Centre of the three stalls that form the square (the special and two
## neighbours); the straggler up the trail is not part of the still.
func _cluster_centre(stalls: Array) -> Vector2:
	var centre := Vector2.ZERO
	var n := mini(3, stalls.size())
	for i in n:
		var p := (stalls[i] as Node3D).global_position
		centre += Vector2(p.x, p.z)
	return centre / float(maxi(n, 1))


func _stand_at(at: Vector2, look: Vector2) -> void:
	var eye_y := world.height_at(at.x, at.y) + 0.05
	game.explorer.global_position = Vector3(at.x, eye_y, at.y)
	game.explorer.velocity = Vector3.ZERO
	game.explorer.rotation.y = atan2(-(look.x - at.x), -(look.y - at.y))
	if game.explorer.camera:
		game.explorer.camera.rotation.x = -0.06
	await _frames(14)
