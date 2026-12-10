extends "res://tools/qa/qa_base.gd"

## Two questions, one run:
##   1. Is a world prop sitting proud at the bridge, the way the worn-path disc
##      sat at the spawn? List and hide every node within 3 m of the camera.
##   2. How far does the Meadow's look rig carry into the Grove? Three frames from
##      the arrival point, measured with the same ray mask. No restyling.

const EYE := 1.45
const GRID := Vector2i(32, 18)
const NEAR_M := 6.0
const RECT := Rect2(0.20, 0.88, 0.60, 0.10)


func _scenario() -> void:
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing (waited %d frames)" % waited)

	var bridge := Vector3(PondBridgeFrame.CENTRE.x, 0.0, PondBridgeFrame.CENTRE.z)
	await _shot("bridge-near", bridge + Vector3(-9.0, 0.0, 5.0), bridge + Vector3(0.0, 0.9, 0.0))
	await _near_sweep("bridge")

	if await _travel("grove"):
		var at: Vector3 = explorer.global_position
		var forward := -explorer.global_transform.basis.z
		for i in 3:
			var yaw := (float(i) - 1.0) * 0.7
			var dir := forward.rotated(Vector3.UP, yaw)
			await _shot("grove-%d" % (i + 1), at, at + Vector3(dir.x, 0.0, dir.z) * 12.0 + Vector3(0, 0.6, 0))
	else:
		_check(false, "The probe reached the Grove")


func _shot(name: String, stand: Vector3, look: Vector3) -> void:
	var ground: float = game.island._ground_at(stand.x, stand.z)
	explorer.global_position = Vector3(stand.x, ground + 0.05, stand.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(look)
	explorer.camera.global_position = Vector3(stand.x, ground + EYE, stand.z)
	explorer.camera.look_at(look, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in 10:
		await RenderingServer.frame_post_draw
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(out_dir.path_join(name + ".png"))
	_mask(name, image)


func _mask(name: String, image: Image) -> void:
	var camera: Camera3D = explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	var w := image.get_width()
	var h := image.get_height()
	var groups := {}
	for y in GRID.y:
		for x in GRID.x:
			var uv := Vector2((float(x) + 0.5) / GRID.x, (float(y) + 0.5) / GRID.y)
			var origin := camera.project_ray_origin(uv * view)
			var dir := camera.project_ray_normal(uv * view)
			# Island terrain bodies sit on layer 4 (`island_runtime.gd`), so a
			# layer-1-only query reports every island floor as scenery. Ask for
			# both, and classify the terrain by its layer, not by its name.
			var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 400.0, 1 | 4)
			query.exclude = [explorer.get_rid()]
			var hit := explorer.get_world_3d().direct_space_state.intersect_ray(query)
			var kind := "sky"
			if not hit.is_empty():
				var collider := hit["collider"] as Node
				var path := str(collider.get_path()) if collider != null else ""
				var body := collider as CollisionObject3D
				var on_terrain := body != null and (body.collision_layer & 4) != 0
				var distance: float = origin.distance_to(hit["position"])
				if on_terrain or path.contains("Ground") or path.contains("terrain"):
					kind = "near" if distance <= NEAR_M else "far"
				else:
					kind = "scenery"
			var c := image.get_pixelv(Vector2i(clampi(int(uv.x * w), 0, w - 1), clampi(int(uv.y * h), 0, h - 1)))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			if not groups.has(kind):
				groups[kind] = [0.0, 0]
			groups[kind][0] += lum
			groups[kind][1] += 1
	var line := ""
	for kind: String in ["near", "far", "sky", "scenery"]:
		line += "%s=%.3f/%d " % [kind, groups[kind][0] / maxf(groups[kind][1], 1), groups[kind][1]] if groups.has(kind) else "%s=none/0 " % kind
	var near_mean: float = (groups["near"][0] / groups["near"][1]) if groups.has("near") else 0.0
	var sky_mean: float = (groups["sky"][0] / groups["sky"][1]) if groups.has("sky") else 0.0
	print("ZONE name=%s %s near_sky=%.2f file=%s" % [name, line, near_mean / maxf(sky_mean, 0.001), name + ".png"])


## Every node within 3 m of the camera, hidden one at a time, with the near mean.
func _near_sweep(tag: String) -> void:
	var eye: Vector3 = explorer.camera.global_position
	var pool: Array[Node3D] = []
	for node: Node in root.find_children("*", "Node3D", true, false):
		var item := node as Node3D
		if item == null or not item.is_visible_in_tree():
			continue
		if item.global_position.distance_to(eye) > 3.0:
			continue
		pool.append(item)
		print("ZONE_NEAR %s path=%s class=%s distance=%.2f" % [tag, str(item.get_path()), item.get_class(), item.global_position.distance_to(eye)])
	print("ZONE_NEAR %s count=%d" % [tag, pool.size()])
	for i in pool.size():
		var was := pool[i].visible
		pool[i].visible = false
		await _frames(6)
		for j in 10:
			await RenderingServer.frame_post_draw
		var image: Image = root.get_texture().get_image()
		var value := _region(image, RECT)
		print("ZONE_HIDE %s %d %s %s near=%.3f" % [tag, i, pool[i].get_class(), pool[i].name, value])
		pool[i].visible = was


func _region(image: Image, rect: Rect2) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := rect.position.x + rect.size.x * (float(x) + 0.5) / 12.0
			var v := rect.position.y + rect.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(int(u * w) % w, int(v * h) % h)
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(count, 1)


func _travel(zone: String) -> bool:
	if game.island.id == zone:
		return true
	game.island.portal_reached.emit(zone)
	for i in 600:
		if game.island.id == zone:
			await _frames(90)
			return true
		await physics_frame
	return false
