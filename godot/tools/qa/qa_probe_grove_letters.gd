extends SceneTree

## Diagnostic: report what a player standing behind each grove letter
## actually sees with a zap ray.

const GAME := preload("res://world/meadow.tscn")

var base := "user://grove-letter-probe-%d" % Time.get_ticks_usec()
var game: Node
var explorer: Explorer


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(4)
	game._enter()
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _frames(5)
	for id: String in game.catalog.star_order:
		game.progress.stars[id] = true
	game.progress.story["star-planted"] = true
	game.island.refresh_portals()
	for portal: Node3D in game.island.portals:
		if portal.get_meta("destination") == "grove":
			explorer.position = portal.position + Vector3.UP * 0.14
			break
	await _frames(20)
	var quest: IslandQuest = game.island.quest
	print("QUEST kind=%s items=%s" % [quest.kind, quest.item_nodes.keys()])
	for id: String in quest.item_nodes.keys():
		var node: Node3D = quest.item_nodes[id]
		print("ITEM %s at %s visible=%s" % [id, node.global_position, node.visible])
		var layers: Array[int] = []
		for child in node.get_children():
			if child is ZapTarget:
				layers.append(child.collision_layer)
		print("   zap targets=%d layers=%s" % [layers.size(), layers])
		var spot: Vector3 = node.global_position + Vector3(0, 0.4, 4.5)
		explorer.position = spot
		await _frames(3)
		var point: Vector3 = node.global_position + Vector3(0, 0.9, 0)
		var offset: Vector3 = point - explorer.camera.global_position
		explorer.rotation.y = atan2(-offset.x, -offset.z)
		explorer.camera.rotation.x = atan2(offset.y, Vector2(offset.x, offset.z).length())
		await _frames(2)
		var from: Vector3 = explorer.camera.global_position
		var query := PhysicsRayQueryParameters3D.create(from, from + -explorer.camera.global_transform.basis.z * 8.0, 1 | 2)
		var hit := explorer.get_world_3d().direct_space_state.intersect_ray(query)
		print("   ray from %s hit=%s" % [from, hit.get("collider")])
	game.explorer.set_active(false)
	game.voice.stop()
	game.queue_free()
	await _frames(3)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(base))
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
