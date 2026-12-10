extends "res://tools/qa/qa_base.gd"

## Why does Rock_1 draw nothing? One known rock in open ground in front of the
## camera, four ways of building it, one pixel read each. Prints the real reason:
## missing file, wrong root, freed resource, zero size, hidden layer or culling.
##
## Run: qa.ps1 -Scenario tools/qa/qa_rock_kit.gd

const PATH := "res://assets/nature/Rock_1.glb"
const RECT := Rect2(0.34, 0.34, 0.32, 0.30)


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(1.0)
	var ex = game.explorer
	await _frames(20)
	# A fixed camera high over the meadow, looking level down -Z, with the rock
	# in the air 3 m in front of it: nothing can hide it and no ground is sampled.
	var cam := Camera3D.new()
	game.add_child(cam)
	cam.fov = 55.0
	cam.global_position = Vector3(0.0, 14.0, 40.0)
	cam.rotation = Vector3.ZERO
	cam.current = true
	await _frames(12)
	var ahead := Vector3(0.0, 13.6, 37.0)
	print("ROCK camera=%s ahead=%s" % [str(cam.global_position), str(ahead)])

	print("ROCK loaded=%s path=%s" % [str(ResourceLoader.exists(PATH)), PATH])
	var scene := load(PATH) as PackedScene
	_check(scene != null, "the Rock_1 scene loads")
	if scene == null:
		return
	var probe := scene.instantiate()
	probe.name = "RockProbe"
	game.island.add_child(probe)
	await _frames(2)
	var meshes := probe.find_children("*", "MeshInstance3D", true, false)
	print("ROCK root=%s children=%d meshes=%d" % [probe.get_class(), probe.get_child_count(), meshes.size()])
	for node in meshes:
		var mi := node as MeshInstance3D
		var mesh: Mesh = mi.mesh
		print("ROCK mesh name=%s surfaces=%d aabb=%s layers=%d visible=%s path=%s" % [
			mi.name, mesh.get_surface_count() if mesh != null else -1,
			str(mesh.get_aabb().size) if mesh != null else "none",
			mi.layers, str(mi.visible), mesh.resource_path if mesh != null else "none",
		])
	probe.free()

	var mesh_a := Scenery.rock_mesh(PATH)
	print("ROCK fixed aabb=%s surfaces=%d" % [
		str(mesh_a.get_aabb().size) if mesh_a != null else "none",
		mesh_a.get_surface_count() if mesh_a != null else -1,
	])
	var mesh_b := _mesh_after_free()
	print("ROCK raw_aabb=%s surfaces=%d" % [
		str(mesh_b.get_aabb().size) if mesh_b != null else "none",
		mesh_b.get_surface_count() if mesh_b != null else -1,
	])

	await _capture("rock-none")
	var none_lum := _lum("rock-none")
	print("ROCK none lum=%.4f" % none_lum)

	await _place_plain(mesh_b, ahead, "rock-raw")
	print("ROCK raw_mesh lum=%.4f delta=%+.4f" % [_lum("rock-raw"), _lum("rock-raw") - none_lum])
	await _place_multi(mesh_a, ahead, "rock-fixed")
	var fixed_lum := _lum("rock-fixed")
	var raw_changed := _changed("rock-none", "rock-raw")
	var fixed_changed := _changed("rock-none", "rock-fixed")
	print("ROCK fixed_mesh lum=%.4f delta=%+.4f" % [fixed_lum, fixed_lum - none_lum])
	print("ROCK changed_samples raw=%d fixed=%d of %d" % [raw_changed[0], fixed_changed[0], raw_changed[1]])
	_check(fixed_changed[0] > raw_changed[0] + 10, "the fixed mesh draws far more than the raw one (%d against %d samples)" % [fixed_changed[0], raw_changed[0]])


func _mesh_after_free() -> Mesh:
	var scene := load(PATH) as PackedScene
	var probe := scene.instantiate()
	var found: Mesh = null
	for node in probe.find_children("*", "MeshInstance3D", true, false):
		found = (node as MeshInstance3D).mesh
		break
	probe.free()
	return found


func _mesh_held() -> Mesh:
	var scene := load(PATH) as PackedScene
	var probe := scene.instantiate()
	var found: Mesh = null
	for node in probe.find_children("*", "MeshInstance3D", true, false):
		found = (node as MeshInstance3D).mesh
		break
	game.island.add_child(probe)
	probe.visible = false
	return found


func _place_plain(mesh: Mesh, at: Vector3, name: String) -> void:
	var node := MultiMeshInstance3D.new()
	node.name = name
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * 1.6), at))
	node.multimesh = mm
	var stone := Scenery.material(Color("#d8d2c4"), 0.95)
	node.material_override = stone
	game.island.add_child(node)
	await _frames(8)
	await _capture(name)
	node.queue_free()
	await _frames(4)


func _place_multi(mesh: Mesh, at: Vector3, name: String) -> void:
	await _place_plain(mesh, at, name)


func _lum(name: String) -> float:
	var image := _image(name)
	if image == null:
		return -1.0
	return _region(image, RECT)


## How many grid samples differ between two stills, and the total sampled.
func _changed(name_a: String, name_b: String) -> Array:
	var a := _image(name_a)
	var b := _image(name_b)
	if a == null or b == null:
		return [0, 1]
	var changed := 0
	var total := 0
	for y in 36:
		for x in 64:
			var u := (float(x) + 0.5) / 64.0
			var v := (float(y) + 0.5) / 36.0
			var pa := a.get_pixel(clampi(int(u * a.get_width()), 0, a.get_width() - 1), clampi(int(v * a.get_height()), 0, a.get_height() - 1))
			var pb := b.get_pixel(clampi(int(u * b.get_width()), 0, b.get_width() - 1), clampi(int(v * b.get_height()), 0, b.get_height() - 1))
			total += 1
			if absf(pa.r - pb.r) + absf(pa.g - pb.g) + absf(pa.b - pb.b) > 0.06:
				changed += 1
	return [changed, total]


## Mean luminance of a rectangle of a still, 10 by 12 samples.
func _region(image: Image, rect: Rect2) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := rect.position.x + rect.size.x * (float(x) + 0.5) / 12.0
			var v := rect.position.y + rect.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(clampi(int(u * w), 0, w - 1), clampi(int(v * h), 0, h - 1))
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(float(count), 1.0)


func _image(name: String) -> Image:
	var path := out_dir.path_join(name + ".png")
	if not FileAccess.file_exists(path):
		return null
	return Image.load_from_file(path)
