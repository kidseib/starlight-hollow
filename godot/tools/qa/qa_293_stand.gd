extends "res://tools/qa/qa_base.gd"

## 293: the 170-09 still stand, measured before it is committed to. The shipped
## frame cuts the child to head and shoulder: she stands 4.30 m from the bridge
## centre, which is 0.20 m past the deck end on the stone way, and the way's lip
## and the hedge stand between the lens and her body.
##
## Each candidate is placed on the surface a child would stand on (a downward
## ray, not the terrain height), left to settle, and then measured three ways:
## her five body points against the lens (in the frustum, and clear of every
## collider on the sightline), the lit paper lantern and the gate in the frame,
## and her own chase camera from the same spot. Every candidate also gets a
## still, so the note quotes a picture rather than a hope.
##
##   qa.ps1 -Out build/qa/293/stand -Scenario tools/qa/qa_293_stand.gd

## `along` is metres from the bridge centre toward the gate, measured on the
## walking axis; the deck ends at 4.10 m. The shipped stand is 4.30. `across` is
## metres off that centre line; the deck half width is 1.68 m.
const CANDIDATES := [
	{"tag": "a-old", "along": 4.30, "across": 0.00, "back": 3.40, "up": 3.60, "fov": 76.0, "aim": 0.60},
	{"tag": "b-deck", "along": 3.10, "across": 0.00, "back": 3.40, "up": 3.60, "fov": 76.0, "aim": 0.60},
	{"tag": "c-deck-left", "along": 3.10, "across": -0.70, "back": 3.40, "up": 3.60, "fov": 76.0, "aim": 0.60},
	{"tag": "d-deck-right", "along": 3.10, "across": 0.70, "back": 3.40, "up": 3.60, "fov": 76.0, "aim": 0.60},
	{"tag": "e-deck-left-low", "along": 3.10, "across": -0.70, "back": 3.40, "up": 2.90, "fov": 72.0, "aim": 1.10},
	{"tag": "f-deck-right-low", "along": 3.10, "across": 0.70, "back": 3.40, "up": 2.90, "fov": 72.0, "aim": 1.10},
]

## Her body, as heights above her feet.
const BODY := [0.06, 0.42, 0.80, 1.15, 1.48]
const BODY_NAMES := ["feet", "knee", "hip", "chest", "head"]


## The surface a child stands on here: the first thing a downward ray meets,
## which over the way is the stone and over the planks is the deck.
func _surface(x: float, z: float) -> float:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(Vector3(x, 20.0, z), Vector3(x, -20.0, z), 1)
	# Her own body is not the ground: a candidate measured where the last one
	# stood must not read the child's shoulder as the surface.
	ray.exclude = [explorer.get_rid()]
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return float(game.world.height_at(x, z))
	return float(hit.position.y)


## What stops the lens seeing this point: her own body is excluded, everything
## else answers. "clear" means no collider stands between the camera and her.
func _sight(cam: Camera3D, point: Vector3) -> String:
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(cam.global_position, point)
	query.collision_mask = 1
	query.exclude = [explorer.get_rid()]
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return "clear"
	var reach: float = cam.global_position.distance_to(point)
	var stopped: float = cam.global_position.distance_to(hit.position)
	if stopped >= reach - 0.10:
		return "clear"
	var node: Node = hit.get("collider")
	return "blocked %.2f of %.2f by %s" % [stopped, reach, str(node.name) if is_instance_valid(node) else "?"]


## Meshes with no collider (the hedge, the way's lip, a sign board) never answer a
## physics ray, so the sightline is also tested against every mesh's own box. A
## name here is what actually stands in front of the lens.
func _mesh_blockers(cam: Camera3D, target: Vector3) -> Array:
	var reach: float = cam.global_position.distance_to(target)
	var names: Array = []
	var stack: Array = [game.world]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		var mesh := node as MeshInstance3D
		if mesh == null or not mesh.is_visible_in_tree() or mesh.get_aabb().has_volume() == false:
			continue
		var box: AABB = mesh.global_transform * mesh.get_aabb()
		if box.has_point(target):
			continue
		var hit: Variant = box.intersects_segment(cam.global_position, target)
		if hit != null and cam.global_position.distance_to(hit) < reach - 0.10:
			names.append("%s@%.2f" % [str(mesh.name), cam.global_position.distance_to(hit)])
	return names


func _still(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	var bytes := 0
	if result == OK:
		var f := FileAccess.open(png, FileAccess.READ)
		if f != null:
			bytes = f.get_length()
			f.close()
	print("SHOT293 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
	_check(result == OK and bytes > 20000, "%s saved (%d bytes)" % [name, bytes])


func _report(cam: Camera3D, tag: String, feet: Vector3, gate: Vector3, globe: Vector3) -> void:
	var size := root.get_visible_rect().size
	var shown: Array = []
	for i in BODY.size():
		var point := feet + Vector3(0, float(BODY[i]), 0)
		var x := cam.unproject_position(point).x / maxf(size.x, 1.0)
		shown.append("%s in=%s x=%.2f %s" % [
			BODY_NAMES[i], str(cam.is_position_in_frustum(point)), x, _sight(cam, point),
		])
		if i == 3:
			print("STAND293 %s chest_meshes=%s" % [tag, str(_mesh_blockers(cam, point))])
	print("STAND293 %s body=%s" % [tag, str(shown)])
	var lamp_low := globe - Vector3(0, 0.40, 0)
	var lamp_high := globe + Vector3(0, 0.42, 0)
	var gate_top := gate + Vector3(0, 3.2, 0)
	print("STAND293 %s frame lantern_in=%s/%s lantern_x=%.2f gate_in=%s/%s gate_x=%.2f cam=%s dist=%.2f" % [
		tag,
		str(cam.is_position_in_frustum(lamp_low)), str(cam.is_position_in_frustum(lamp_high)),
		cam.unproject_position(globe).x / maxf(size.x, 1.0),
		str(cam.is_position_in_frustum(gate)), str(cam.is_position_in_frustum(gate_top)),
		cam.unproject_position(gate).x / maxf(size.x, 1.0),
		str(cam.global_position.round()), cam.global_position.distance_to(feet),
	])


func _candidate(c: Dictionary, centre: Vector3, along: Vector3, across: Vector3, gate: Vector3, globe: Vector3) -> void:
	var tag := String(c.tag)
	var stand := centre - along * float(c.along) + across * float(c.across)
	var terrain := float(game.world.height_at(stand.x, stand.z))
	var surface := _surface(stand.x, stand.z)
	stand.y = surface + 0.06
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.global_position = stand
	explorer.rotation.y = atan2(-(gate.x - stand.x), -(gate.z - stand.z))
	explorer.look_pitch = -0.05
	await _seconds(0.9)
	var feet: Vector3 = explorer.global_position
	var on_along := PondBridgeFrame.along_of(feet)
	var on_across := PondBridgeFrame.across_of(feet)
	print("STAND293 %s stand=(%.2f, %.3f, %.2f) terrain=%.2f surface=%.2f settled=%.3f along_of=%.2f across_of=%.2f on_deck=%s deck_room=%.2f m" % [
		tag, feet.x, feet.y, feet.z, terrain, surface, feet.y, on_along, on_across,
		str(absf(on_along) <= PondBridgeFrame.DECK_HALF and absf(on_across) <= PondBridgeFrame.DECK_HALF_WIDTH),
		PondBridgeFrame.DECK_HALF_WIDTH - absf(on_across),
	])
	var cam := Camera3D.new()
	cam.fov = float(c.fov)
	cam.far = 310.0
	game.add_child(cam)
	var at := centre - along * (float(c.along) - float(c.back))
	at.y = feet.y + float(c.up)
	cam.global_position = at
	cam.look_at(Vector3(gate.x, float(game.world.height_at(gate.x, gate.z)) + float(c.aim), gate.z), Vector3.UP)
	cam.make_current()
	await _frames(8)
	_report(cam, tag, feet, gate, globe)
	await _still("293-stand-" + tag)
	cam.queue_free()
	# Her own chase camera from the same spot: what play sees here.
	explorer.camera.make_current()
	await _frames(12)
	_report(explorer.camera, tag + "-play", feet, gate, globe)
	await _still("293-play-" + tag)


func _scenario() -> void:
	while not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
	await _seconds(0.8)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _go("meadow")
	await _seconds(1.0)
	var lantern: Node = game.find_child("BridgeLantern", true, false)
	_check(is_instance_valid(lantern), "the far-bank lantern is in the scene")
	if not is_instance_valid(lantern):
		return
	var meadow_node: Node = lantern.get_parent().get_parent()
	meadow_node._apply_bridge_lantern(true, false)
	await _frames(4)
	var globe: Vector3 = meadow_node.bridge_lantern_paper.global_position
	var gate: Vector3 = game.world.arch_point()
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var centre := PondBridgeFrame.CENTRE
	var deck_end := centre - along * PondBridgeFrame.DECK_HALF
	print("STAND293 gate=%s deck_end=%s centre=%s lantern=%s" % [
		str(gate.round()), str(deck_end.round()), str(centre.round()), str(globe.round()),
	])
	for c in CANDIDATES:
		await _candidate(c, centre, along, across, gate, globe)
