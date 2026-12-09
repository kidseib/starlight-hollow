extends "res://tools/qa/qa_base.gd"

## The one capture probe for look work. Each view is a name, a stand point and a
## look point. The probe makes sure the world is really playing, puts the child's
## eye at 1.45 m on the stand, waits ten drawn frames, reads the window texture
## and refuses to save a frame that is flat or black: a uniform image is a failed
## capture, printed as LOOK_FLAT and counted as an error, never a picture.
##
## Run:
##   STARLIGHT_QA_GRABBER=0 godot --path godot --script res://tools/qa/qa_look.gd -- <outdir>

const EYE := 1.45
const DRAWN_FRAMES := 10
## A real frame has a brightness range and many colours; a black frame or a
## flat card has almost none.
const MIN_RANGE := 0.03
const MIN_COLOURS := 8


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	# Readiness is not a frame count. The first-view warmup veil is a full-screen
	# `ColorRect` (#111321) over the HUD for 14-16 s; a capture during it is a
	# flat dark frame, and that is what the old `art_meadow.gd` took. Wait until
	# the veil is gone and the child is in control, then let two real seconds run.
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game) and is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	var ready := is_instance_valid(explorer) and explorer.active
	_check(ready, "The world is playing before the first capture (waited %d frames)" % waited)

	var spawn: Vector3 = explorer.global_position
	var forward := -explorer.global_transform.basis.z
	await _shot("meadow-01-spawn", spawn, spawn + Vector3(forward.x, 0.0, forward.z) * 10.0 + Vector3(0, 0.1, 0))
	# The market from the walked path, north-west of the pavilion, so a counter
	# faces the camera.
	await _shot("meadow-02-market-8m", Vector3(0.90, 0.0, 5.90), Vector3(6.60, 1.20, 0.20))
	await _shot("meadow-03-market-4m", Vector3(1.15, 0.0, 5.40), Vector3(4.80, 1.10, 3.40))
	await _shot("meadow-04-market-counter", Vector3(5.00, 0.0, 1.80), Vector3(6.60, 1.00, 0.20))
	# From the pond's edge, off the bridge's own parapet: the first stand was
	# inside the arch and photographed its inside.
	var bridge := Vector3(PondBridgeFrame.CENTRE.x, 0.0, PondBridgeFrame.CENTRE.z)
	await _shot("meadow-06-bridge-pond", bridge + Vector3(-9.0, 0.0, 5.0), bridge + Vector3(0.0, 0.9, 0.0))
	# The shelf is not in the Meadow; it is an island prop, so travel to the Falls
	# and read its real place and facing from the node itself.
	if await _travel("falls"):
		await _shot_ledge()
	else:
		_check(false, "The capture probe reached the Falls for the ledge view")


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


## The shelf's own node says where it is and which way it faces; the stand is
## 7 m out along that face, so the shot is its front, seen from below.
func _shot_ledge() -> void:
	var found := root.find_children("*", "LedgeShelf", true, false)
	if found.is_empty():
		_check(false, "The world has a LedgeShelf to photograph")
		return
	var ledge := found[0] as LedgeShelf
	var at := ledge.global_position
	var face: Vector3 = ledge.face if ledge.face.length() > 0.1 else Vector3(0, 0, 1)
	# The answer sign stands south of the shelf, so the clear line is the north.
	var stand := at + face * 6.5 + Vector3(5.5, 0.0, 0.0)
	print("LOOK_LEDGE at=%s face=%s stand=%s top=%.2f" % [str(at.round()), str(face), str(stand.round()), ledge.top])
	await _shot("meadow-05-ledge-below", stand, at + Vector3(0.0, 2.30, 0.0))


func _shot(name: String, stand: Vector3, look: Vector3) -> void:
	if not capture_enabled:
		print("LOOK_SKIP name=%s (capture disabled, headless)" % name)
		return
	var ground: float = game.island._ground_at(stand.x, stand.z)
	explorer.global_position = Vector3(stand.x, ground + 0.05, stand.z)
	explorer.velocity = Vector3.ZERO
	_aim_at(look)
	explorer.camera.global_position = Vector3(stand.x, ground + EYE, stand.z)
	explorer.camera.look_at(look, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in DRAWN_FRAMES:
		await RenderingServer.frame_post_draw
	_ensure_playing()
	for i in 3:
		await RenderingServer.frame_post_draw
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	var image: Image = root.get_texture().get_image()
	var stats := _stats(image)
	var flat: bool = stats[0] < MIN_RANGE or stats[1] < MIN_COLOURS
	if flat:
		push_error("LOOK_FLAT %s range=%.3f colours=%d mean=%.3f" % [name, stats[0], stats[1], stats[2]])
		errors += 1
		print("LOOK_FLAT name=%s range=%.3f colours=%d mean=%.3f (NOT saved)" % [name, stats[0], stats[1], stats[2]])
		return
	image.save_png(png)
	# Regions, not the whole frame: the claim is "the floor is no longer the
	# brightest thing", and it needs the near ground, the middle distance and the
	# sky measured apart, plus their ratio.
	var near_ground := _region(image, Rect2(0.20, 0.88, 0.60, 0.10))
	var middle := _region(image, Rect2(0.20, 0.40, 0.60, 0.10))
	# The sky band is found from the camera, not guessed: the horizon is the
	# screen row of a far point at eye height, and the band sits just above it.
	var horizon := _horizon_row(explorer.camera)
	var sky_rect := Rect2(0.20, maxf(0.01, horizon - 0.13), 0.60, 0.10)
	var sky := _region(image, sky_rect)
	var ratio := near_ground / maxf(sky, 0.001)
	print("LOOK name=%s at=%s look=%s range=%.3f colours=%d mean=%.3f ground=%.3f middle=%.3f sky=%.3f ground_sky=%.2f horizon=%.3f skyrect=(%.2f,%.2f,%.2f,%.2f) file=%s" % [
		name, str(stand.round()), str(look.round()), stats[0], stats[1], stats[2], near_ground, middle, sky, ratio, horizon, sky_rect.position.x, sky_rect.position.y, sky_rect.size.x, sky_rect.size.y, png.get_file()])
	# Name what fills five points of the frame, so a look note says what the eye
	# meets and not what it was expected to meet.
	var camera: Camera3D = explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	for label: String in ["centre", "left", "right", "top", "bottom"]:
		var uv := {"centre": Vector2(0.5, 0.5), "left": Vector2(0.12, 0.5), "right": Vector2(0.88, 0.5), "top": Vector2(0.5, 0.82), "bottom": Vector2(0.5, 0.18)}[label] as Vector2
		var hit := _cast(camera.project_ray_origin(uv * view), camera.project_ray_normal(uv * view))
		print("LOOK_PIXEL %s %s -> %s [%s] %.2f m" % [name, label, hit[0], hit[1], hit[2]])


## The first mesh surface a ray meets: name, surface material, distance.
func _cast(from: Vector3, dir: Vector3) -> Array:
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


## The screen row of the horizon: project a far point at the camera's height.
func _horizon_row(camera: Camera3D) -> float:
	var at := camera.global_position
	var far := at + Vector3(-camera.global_transform.basis.z.x, 0.0, -camera.global_transform.basis.z.z).normalized() * 500.0
	var row := camera.unproject_position(far).y / maxf(1.0, camera.get_viewport().get_visible_rect().size.y)
	return clampf(row, 0.0, 1.0)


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


## [brightness range, distinct quantised colours, mean brightness] over a 64x36 grid.
func _stats(image: Image) -> Array:
	if image.is_empty():
		return [0.0, 0, 0.0]
	var lo := 1.0
	var hi := 0.0
	var total := 0.0
	var seen := {}
	var w := image.get_width()
	var h := image.get_height()
	for y in 36:
		for x in 64:
			var px: Vector2i = Vector2i(int(float(x) / 64.0 * w), int(float(y) / 36.0 * h))
			var c := image.get_pixelv(px)
			var lum: float = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			lo = minf(lo, lum)
			hi = maxf(hi, lum)
			total += lum
			seen[Vector3i(int(c.r * 12.0), int(c.g * 12.0), int(c.b * 12.0))] = true
	return [hi - lo, seen.size(), total / (64.0 * 36.0)]
