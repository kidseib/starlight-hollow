extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var base := "user://alpha5-tour-%d" % Time.get_ticks_usec()
var output := ""


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		output = args[0]
	DirAccess.make_dir_recursive_absolute(output)
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(8)
	game._enter()
	await _frames(8)
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.progress.ended = true
	game._travel("meadow")
	await _frames(20)
	_explorer_to(Vector3(0, 0, 22), Vector3(0, 1.5, 0))
	await _capture("meadow")
	_explorer_to(Vector3(0, 0, 13), Vector3(0, 3.0, 4))
	await _frames(5)
	await _capture("ending-tree")
	for id: String in game.catalog.star_order:
		game._travel(id)
		await _frames(24)
		var island = game.island
		var look_data: Variant = island.definition.get("landmark", {}).get("at", island.definition.center)
		var look: Vector3 = AdventureContent.vec(look_data) if look_data is Array else look_data
		look.y = island._ground_at(look.x, look.z) + 2.2
		var spawn_at: Vector3 = AdventureContent.vec(island.definition.get("spawn", [0, 0, 32]))
		_explorer_to(spawn_at + Vector3.UP * 0.05, look)
		await _frames(3)
		print("SHOT ", id, " player=", game.explorer.global_position, " landmark=", island.landmark.global_position if is_instance_valid(island.landmark) else "none", " cam=", game.explorer.camera.global_position, " island=", island.global_position)
		for child in island.landmark.find_children("*", "MeshInstance3D", true, false):
			print("MESH ", child.name, " pos=", child.global_position, " aabb=", child.get_aabb().size)
		print("SCREEN ", game.explorer.camera.unproject_position(island.landmark.global_position + Vector3.UP * 1.0))
		await _capture(id)
	game._travel("grove")
	await _frames(24)
	if is_instance_valid(game.island.return_lantern):
		_explorer_to(game.island.return_lantern.position + Vector3(0, 0, 9), game.island.return_lantern.position + Vector3.UP * 1.6)
		await _capture("postgame-lantern")
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	quit(0)


func _explorer_to(at: Vector3, look: Vector3) -> void:
	game.explorer.position = at
	game.explorer.velocity = Vector3.ZERO
	game.explorer.look_at(Vector3(look.x, at.y, look.z), Vector3.UP)
	game.explorer.camera.rotation.x = -0.12
	game.spawn = game.explorer.global_transform


func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		print("CAPTURE EMPTY: ", name)
		return
	var path := output.path_join(name + ".png")
	image.save_png(path)
	print("CAPTURE: ", path, " ", image.get_width(), "x", image.get_height())


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
