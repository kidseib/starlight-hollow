# Diagnostic: which merged island mesh owns the floating rock plates?
#
#   tools/qa/qa_run.sh res://tools/qa/qa_probe_mesh.gd build/qa/probe
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()
	game.island.unlock_hollow()
	_cross_arch("falls")
	await _frames(26)

	var quest: IslandQuest = game.island.quest
	explorer.position = quest.target_node.global_position + Vector3(6, 0.4, 9)
	_aim_at(quest.target_node.global_position + Vector3(7, 3.0, 0))
	await _frames(10)
	await _capture("a-baseline")

	var terrain: Node3D = game.island.get_node_or_null("falls")
	_note("terrain=%s stage_art=%s" % [terrain, game.island.stage_art])
	for name in ["Mesh2"]:
		var item := _big_mesh(name)
		if item:
			item.visible = false
	await _frames(4)
	await _capture("b-no-mesh2")

	for name in ["Mesh"]:
		var item := _big_mesh(name)
		if item:
			item.visible = false
	await _frames(4)
	await _capture("c-no-mesh")


func _big_mesh(name: String) -> MeshInstance3D:
	for node in game.island.get_node("falls").find_children(name, "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh != null and item.get_aabb().size.x > 50.0:
			return item
	return null
