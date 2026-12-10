extends "res://tools/qa/qa_base.gd"

## Measurement only. No look value is changed: this probe answers "where is the
## pale slab" and "what is actually sky" with rays, and gives the trunk a stand
## that can see its foot.
##
## 1. Slab and grass: unproject named screen points through the live camera, cast
##    a physics ray, print the node path, material name, albedo, shading mode and
##    distance.
## 2. Regions from rays, not from a screen band: a 32x18 grid of rays from the
##    camera; no hit = sky, a hit on the terrain body within 6 m = near ground,
##    past 6 m = far ground, anything else = scenery. The image brightness behind
##    each class is averaged with the pixel count.

const EYE := 1.45
const GRID := Vector2i(32, 18)
const NEAR_M := 6.0
const GROUND_RECT := Rect2(0.20, 0.88, 0.60, 0.10)

func _space() -> PhysicsDirectSpaceState3D:
	# A cached space state goes stale after a frame; fetch it per ray.
	return explorer.get_world_3d().direct_space_state


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game) and is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing (waited %d frames)" % waited)

	var spawn: Vector3 = explorer.global_position
	var forward := -explorer.global_transform.basis.z
	await _masked_shot("meadow-01-spawn", spawn, spawn + Vector3(forward.x, 0.0, forward.z) * 10.0 + Vector3(0, 0.1, 0), true)
	await _masked_shot("meadow-02-market-8m", Vector3(0.90, 0.0, 5.90), Vector3(6.60, 1.20, 0.20), false)
	await _masked_shot("meadow-03-market-4m", Vector3(1.15, 0.0, 5.40), Vector3(4.80, 1.10, 3.40), false)
	await _masked_shot("meadow-04-market-counter", Vector3(5.00, 0.0, 1.80), Vector3(6.60, 1.00, 0.20), false)
	var bridge := Vector3(PondBridgeFrame.CENTRE.x, 0.0, PondBridgeFrame.CENTRE.z)
	await _masked_shot("meadow-06-bridge-pond", bridge + Vector3(-9.0, 0.0, 5.0), bridge + Vector3(0.0, 0.9, 0.0), false)
	# The Star Tree stands at (0, 4). This stand is 8 m south of it and looks at
	# the trunk's middle; the distance is proved by a ray, not by the grid.
	await _masked_shot("meadow-07-trunk-8m", Vector3(0.0, 0.0, 12.0), Vector3(0.0, 3.2, 4.0), false)
	if await _travel("falls"):
		await _shot_ledge()


## Frames the view exactly as `qa_look._shot` does, then measures it.
func _masked_shot(name: String, stand: Vector3, look: Vector3, sample: bool) -> void:
	if not capture_enabled:
		print("MASK_SKIP name=%s (capture disabled)" % name)
		return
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
	var png := out_dir.path_join(name + ".png")
	var image: Image = root.get_texture().get_image()
	image.save_png(png)
	print("MASK_HASH name=%s md5=%s" % [name, _checksum(image)])
	if sample:
		_pixel_rays(image)
	_render_mask(name, image)
	if sample:
		await _sabotage()
		await _near_nodes()


## The slab pixels were picked by eye from the real spawn frame: a flat pale card
## fills the lower half. Grass is the green strip at the hedge line.
func _pixel_rays(image: Image) -> void:
	var w := image.get_width()
	var h := image.get_height()
	var point := Vector2(0.50, 0.70)
	_ray_pixel("slab-1", point, w, h)
	_ray_pixel("slab-2", Vector2(0.15, 0.80), w, h)
	_ray_pixel("slab-3", Vector2(0.85, 0.75), w, h)
	_ray_pixel("slab-4-top", Vector2(0.50, 0.45), w, h)
	# A real grass point: scan the frame for a pixel whose ray meets the terrain
	# and whose colour is green, then print that one instead of a guess.
	# The physics ray hits the collider, which may not be the drawn surface. Cast
	# the same points against the real triangles to name what the eye sees.
	for slab: Vector2 in [Vector2(0.50, 0.70), Vector2(0.15, 0.80), Vector2(0.85, 0.75), Vector2(0.50, 0.45), Vector2(0.663, 0.354)]:
		var camera: Camera3D = explorer.camera
		var view := camera.get_viewport().get_visible_rect().size
		var mesh_hit := _mesh_cast(camera.project_ray_origin(slab * view), camera.project_ray_normal(slab * view))
		print("MESH_PIXEL uv=(%.3f,%.3f) -> node=%s material=%s distance=%.2f" % [slab.x, slab.y, mesh_hit[0], mesh_hit[1], mesh_hit[2]])
	var grass := _find_grass(image)
	if grass != Vector2.ZERO:
		_ray_pixel("grass-found", grass, w, h)
	else:
		print("PIXEL grass-found none: no ray in the scan met the terrain on a green pixel")


func _ray_pixel(label: String, uv: Vector2, w: int, h: int) -> void:
	var camera: Camera3D = explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	var origin := camera.project_ray_origin(uv * view)
	var dir := camera.project_ray_normal(uv * view)
	var hit := _physics(origin, dir)
	var image_px := Vector2i(int(uv.x * w), int(uv.y * h))
	print("PIXEL %s uv=(%.2f,%.2f) -> %s" % [label, uv.x, uv.y, hit])
	print("PIXEL_MAT %s path=%s material=%s albedo=%s shading=%s distance=%.2f" % [
		label, hit["path"], hit["material"], hit["albedo"], hit["shading"], hit["distance"]])


## A measurement that cannot fail is not a measurement. Hide the terrain and the
## near rays must fall to zero; if they do not, the probe is reading a stale
## picture or a stale mask.
func _sabotage() -> void:
	var ground: MeshInstance3D = null
	for node: Node in root.find_children("Ground", "MeshInstance3D", true, false):
		ground = node as MeshInstance3D
		break
	if ground == null:
		print("SABOTAGE no Ground mesh found")
		return
	ground.visible = false
	await _frames(6)
	for i in 10:
		await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(out_dir.path_join("sabotage-no-ground.png"))
	print("SABOTAGE ground_hidden md5=%s" % _checksum(image))
	_render_mask("sabotage-no-ground", image)
	ground.visible = true
	await _frames(6)


## Every node within 3 m of the camera, hidden one at a time, with the image
## checksum after each. The first hide that moves the near mean is the card.
func _near_nodes() -> void:
	var eye: Vector3 = explorer.camera.global_position
	var pool: Array[Node3D] = []
	for node: Node in root.find_children("*", "Node3D", true, false):
		var item := node as Node3D
		if item == null or not item.is_visible_in_tree():
			continue
		if item.global_position.distance_to(eye) > 3.0:
			continue
		pool.append(item)
		print("NEAR path=%s class=%s distance=%.2f" % [str(item.get_path()), item.get_class(), item.global_position.distance_to(eye)])
	print("NEAR count=%d" % pool.size())
	for i in pool.size():
		var was := pool[i].visible
		pool[i].visible = false
		await _frames(6)
		for j in 10:
			await RenderingServer.frame_post_draw
		var image: Image = root.get_texture().get_image()
		var value := _region(image, GROUND_RECT)
		print("NEAR_HIDE %d %s %s near=%.3f md5=%s" % [i, pool[i].get_class(), pool[i].name, value, _checksum(image)])
		pool[i].visible = was


## The first mesh surface a ray meets: node path, surface material, distance.
func _mesh_cast(from: Vector3, dir: Vector3) -> Array:
	var best := INF
	var best_name := "sky"
	var best_mat := ""
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null or not item.is_visible_in_tree():
			continue
		var inv := item.global_transform.affine_inverse()
		var local_from := inv * from
		var local_dir := ((inv * (from + dir)) - local_from).normalized()
		for s in item.mesh.get_surface_count():
			var arrays: Array = item.mesh.surface_get_arrays(s)
			if arrays.size() <= Mesh.ARRAY_INDEX:
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			if verts.is_empty() or indices.is_empty():
				continue
			for i in range(0, indices.size(), 3):
				var hit = Geometry3D.ray_intersects_triangle(local_from, local_dir, verts[indices[i]], verts[indices[i + 1]], verts[indices[i + 2]])
				if hit == null:
					continue
				var d: float = from.distance_to(hit)
				if d < best:
					best = d
					best_name = str(item.get_path())
					var mat := item.mesh.surface_get_material(s)
					if item.material_override != null:
						mat = item.material_override
					best_mat = "" if mat == null else String(mat.resource_name) if mat.resource_name != "" else mat.get_class()
	return [best_name, best_mat, best]


## The first green pixel whose ray meets the terrain, or ZERO when none does.
func _find_grass(image: Image) -> Vector2:
	var camera: Camera3D = explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	var w := image.get_width()
	var h := image.get_height()
	for y in 24:
		for x in 40:
			var uv := Vector2((float(x) + 0.5) / 40.0, (float(y) + 0.5) / 24.0)
			var origin := camera.project_ray_origin(uv * view)
			var dir := camera.project_ray_normal(uv * view)
			var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 60.0, 1)
			query.exclude = [explorer.get_rid()]
			var hit := _space().intersect_ray(query)
			if hit.is_empty():
				continue
			var collider := hit["collider"] as Node
			var path := str(collider.get_path()) if collider != null else ""
			if not (path.contains("Ground") or path.contains("terrain")):
				continue
			var c := image.get_pixelv(Vector2i(int(uv.x * w), int(uv.y * h)))
			if c.g > c.r and c.g > c.b and origin.distance_to(hit["position"]) < 25.0:
				print("PIXEL_GRASS_FOUND uv=(%.3f,%.3f) distance=%.2f rgb=%s" % [uv.x, uv.y, origin.distance_to(hit["position"]), str(c)])
				return uv
	return Vector2.ZERO


## The material of the mesh that shares the collider's parent: the terrain body
## and its Ground mesh are siblings, so a parent climb alone finds nothing.
func _sibling_mesh(collider: Node) -> MeshInstance3D:
	var parent := collider.get_parent()
	if parent == null:
		return null
	for child: Node in parent.get_children():
		var item := child as MeshInstance3D
		if item != null and ("Ground" in str(item.name) or "terrain" in str(item.name)):
			return item
	return null


## The nearest physics hit, with the material of the mesh the collider owns.
func _physics(origin: Vector3, dir: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 400.0, 1)
	query.exclude = [explorer.get_rid()]
	var hit := _space().intersect_ray(query)
	if hit.is_empty():
		return {"path": "sky (no hit)", "material": "-", "albedo": "-", "shading": "-", "distance": -1.0}
	var collider := hit["collider"] as Node
	var path := str(collider.get_path()) if collider != null else "?"
	var distance: float = origin.distance_to(hit["position"])
	var material := "-"
	var albedo := "-"
	var shading := "-"
	var owner_path := path
	var node: Node = collider
	while node != null and not (node is MeshInstance3D):
		node = node.get_parent()
	var mesh_item := node as MeshInstance3D
	if mesh_item == null and collider != null:
		mesh_item = _sibling_mesh(collider)
	if mesh_item != null:
		owner_path = str(mesh_item.get_path())
		if mesh_item.mesh != null and mesh_item.mesh.get_surface_count() > 0:
			var mat := mesh_item.mesh.surface_get_material(0)
			if mesh_item.material_override != null:
				mat = mesh_item.material_override
			if mat != null:
				material = String(mat.resource_name) if mat.resource_name != "" else mat.get_class()
				if mat is StandardMaterial3D:
					albedo = str((mat as StandardMaterial3D).albedo_color)
					shading = str((mat as StandardMaterial3D).shading_mode)
				elif mat is ShaderMaterial:
					albedo = "shader"
					shading = "shader"
	return {"path": owner_path, "material": material, "albedo": albedo, "shading": shading, "distance": distance}


func _render_mask(name: String, image: Image) -> void:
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
			var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 400.0, 1)
			query.exclude = [explorer.get_rid()]
			var hit := _space().intersect_ray(query)
			var kind := "sky"
			if not hit.is_empty():
				var collider := hit["collider"] as Node
				var path := str(collider.get_path()) if collider != null else ""
				var distance: float = origin.distance_to(hit["position"])
				if path.contains("Ground") or path.contains("terrain"):
					kind = "near" if distance <= NEAR_M else "far"
				else:
					kind = "scenery"
			var px := Vector2i(clampi(int(uv.x * w), 0, w - 1), clampi(int(uv.y * h), 0, h - 1))
			var c := image.get_pixelv(px)
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			if not groups.has(kind):
				groups[kind] = [0.0, 0]
			groups[kind][0] += lum
			groups[kind][1] += 1
	var line := ""
	for kind: String in ["near", "far", "sky", "scenery"]:
		if groups.has(kind):
			line += "%s=%.3f/%d " % [kind, groups[kind][0] / maxf(groups[kind][1], 1), groups[kind][1]]
		else:
			line += "%s=none/0 " % kind
	var near_mean: float = (groups["near"][0] / groups["near"][1]) if groups.has("near") else 0.0
	var sky_mean: float = (groups["sky"][0] / groups["sky"][1]) if groups.has("sky") else 0.0
	var ratio: float = near_mean / maxf(sky_mean, 0.001)
	print("MASK name=%s grid=%dx%d %s near_sky=%.2f file=%s" % [name, GRID.x, GRID.y, line, ratio, name + ".png"])
	# On the trunk stand, measure the distance to the trunk by a ray, not by grid
	# arithmetic.
	if name.contains("trunk"):
		var eye := explorer.camera.global_position
		var to := Vector3(0.0, 3.2, 4.0) - eye
		var trunk_hit := _physics(eye, to.normalized())
		print("MASK_TRUNK stand=%s trunk_hit=%s material=%s distance=%.3f straight_line=%.3f" % [
			str(eye.round()), trunk_hit["path"], trunk_hit["material"], trunk_hit["distance"], eye.distance_to(Vector3(0.0, 3.2, 4.0))])


func _shot_ledge() -> void:
	var found := root.find_children("*", "LedgeShelf", true, false)
	if found.is_empty():
		return
	var ledge := found[0] as LedgeShelf
	var at := ledge.global_position
	var face: Vector3 = ledge.face if ledge.face.length() > 0.1 else Vector3(0, 0, 1)
	var stand := at + face * 6.5 + Vector3(5.5, 0.0, 0.0)
	await _masked_shot("meadow-05-ledge-below", stand, at + Vector3(0.0, 2.30, 0.0), false)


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


## A cheap, stable checksum of the pixels, so two captures can be shown to differ.
func _checksum(image: Image) -> String:
	var data := image.get_data()
	var total := 0
	for i in range(0, data.size(), 97):
		total = (total * 31 + data[i]) % 2147483647
	return "%d/%d" % [total, data.size()]


## Mean brightness inside a rectangle given in 0-1 frame coordinates.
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
