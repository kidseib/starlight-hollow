extends "res://tools/qa/qa_base.gd"

## The world-object sweep. It walks four zones in chapter 1 order, finds every
## prop the child can reach, and prints one line per prop with numbers, not
## looks: the union of its mesh parts as a world AABB, the gap from its base to
## the ground under it, and what a chest-height ray from outside its edge hits.
## A prop is the unit, not a mesh part: an awning above a counter is not a
## floating object. Print only; it changes nothing in the world.

const REACH := 12.0
const CHEST := 0.9
const CAP_PER_ZONE := 14

var world: MeadowWorld


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(1.0)
	var found := root.find_children("*", "MeadowWorld", true, false)
	world = found[0] as MeadowWorld if found.size() > 0 else null
	var zones := ["meadow", "grove", "words", "falls", "storysong", "pattern", "cove", "hollow"]
	for zone: String in zones:
		if game.island.id != zone:
			if not await _travel(zone):
				print("SWEEP zone=%s unreachable" % zone)
				continue
		await _seconds(0.8)
		await _sweep(zone)
	print("SWEEP_DONE")


func _travel(zone: String) -> bool:
	var island: Node = game.island
	if island == null or not island.has_signal("portal_reached"):
		return false
	island.portal_reached.emit(zone)
	for i in 600:
		if game.island.id == zone and game.explorer.active:
			await _seconds(0.4)
			return true
		await _frames(1)
	return false


func _sweep(zone: String) -> void:
	var here: Vector3 = game.explorer.global_position
	var samples: Array[Vector3] = [here]
	for portal: Node3D in game.island.portals:
		samples.append(portal.global_position)
	var centre := Vector3.ZERO
	for p in samples:
		centre += p
	centre /= float(samples.size())
	samples.append(centre)
	var groups := {}
	for sample: Vector3 in samples:
		for node: Node in game.island.find_children("*", "MeshInstance3D", true, false):
			var item := node as MeshInstance3D
			if item == null or item.mesh == null or not item.is_visible_in_tree():
				continue
			if item.name.to_lower().contains("ground"):
				continue
			var at := item.global_position
			if Vector2(at.x - sample.x, at.z - sample.z).length() > REACH:
				continue
			var parent := item.get_parent() as Node3D
			if parent == null:
				continue
			var key := parent.get_instance_id()
			if groups.has(key):
				continue
			groups[key] = parent
	var rows := 0
	for key: int in groups:
		var parent: Node3D = groups[key]
		var box := _union(parent)
		if box.size == Vector3.ZERO:
			continue
		rows += 1
		if rows > CAP_PER_ZONE:
			break
		_report(zone, parent, box)
	print("SWEEP zone=%s props=%d" % [zone, mini(rows, CAP_PER_ZONE)])


func _union(parent: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for node: Node in parent.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.is_visible_in_tree():
			continue
		var part := item.global_transform * item.get_aabb()
		if first:
			box = part
			first = false
		else:
			box = box.merge(part)
	return box


func _report(zone: String, parent: Node3D, box: AABB) -> void:
	var box_size: Vector3 = box.size
	var mid := box.get_center()
	# The ground line is the base of the prop's MAIN part, not the lowest vertex
	# of every part: a sign post, an arch leg and a paddle blade are meant to go
	# into the ground, and their buried feet must not read as a sunk prop.
	var base := box.position.y
	var main_volume := 0.0
	for node: Node in parent.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null:
			continue
		var part: AABB = item.global_transform * item.get_aabb()
		var volume: float = part.size.x * part.size.y * part.size.z
		if volume > main_volume:
			main_volume = volume
			base = part.position.y
	# The ground under the prop is the first thing a ray down from its base hits,
	# not the analytic height: on a slope those differ. Sample the centre and the
	# four footprint corners and take the LOWEST ground, so a prop on a slope is
	# judged by its downhill side and cannot read sunk just because the hill
	# rises under its middle.
	var own: Array[RID] = []
	for body: Node in parent.find_children("*", "StaticBody3D", true, false):
		own.append((body as StaticBody3D).get_rid())
	var ground := 99.0
	var probes: Array[Vector2] = [Vector2(mid.x, mid.z)]
	var hx := box_size.x * 0.5
	var hz := box_size.z * 0.5
	for corner: Vector2 in [Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(-hx, hz), Vector2(hx, hz)]:
		probes.append(Vector2(mid.x + corner.x, mid.z + corner.y))
	for point: Vector2 in probes:
		var down := PhysicsRayQueryParameters3D.create(Vector3(point.x, base + 1.0, point.y), Vector3(point.x, base - 6.0, point.y), 1)
		down.exclude = own
		var floor_hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(down)
		if not floor_hit.is_empty():
			ground = minf(ground, floor_hit.position.y)
	if ground > 90.0:
		ground = game.island._ground_at(mid.x, mid.z)
	var gap: float = base - ground
	var verdict := "fine"
	if gap > 0.06:
		verdict = "floating"
	elif gap < -0.06:
		verdict = "sunk"
	# Chest-height ray from 1.2 m outside the nearest face, aimed at the centre.
	var dir := Vector3(1, 0, 0)
	var half: float = box_size.x * 0.5
	if box_size.z > box_size.x:
		dir = Vector3(0, 0, 1)
		half = box_size.z * 0.5
	# The ray runs at the prop's own mid-height, capped at chest height: a 0.6 m
	# pot is below a 0.9 m chest ray and would read as no collider.
	var ray_y: float = minf(CHEST, base + box_size.y * 0.5)
	var from := Vector3(mid.x, ray_y, mid.z) + dir * (half + 1.2)
	var to := Vector3(mid.x, ray_y, mid.z)
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(query)
	var collider := "none"
	var edge := 1.2
	if not hit.is_empty():
		var d: float = from.distance_to(hit.position)
		edge = d - half
		if d < half + 0.95:
			collider = "inside"
		elif d > half + 1.35:
			collider = "oversize"
		else:
			collider = "ok"
	if verdict == "fine" and collider == "none":
		verdict = "walk-through"
	elif verdict == "fine" and collider == "inside":
		verdict = "collider-inside"
	elif verdict == "fine" and collider == "oversize":
		verdict = "collider-oversize"
	print("OBJ zone=%s name=%s at=(%.2f,%.2f,%.2f) size=(%.2f,%.2f,%.2f) gap=%.2f collider=%s edge=%.2f verdict=%s" % [
		zone, parent.name, mid.x, mid.y, mid.z, box_size.x, box_size.y, box_size.z, gap, collider, edge, verdict,
	])
