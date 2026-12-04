# Diagnostic: which layer owns the grey plates near the falls rim and the pale
# band on the horizon? Capture the same view with single layers removed.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_probe_layers.gd -- build/qa/probe-layers
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()
	game.island.unlock_hollow()
	_cross_arch("falls")
	await _frames(30)

	explorer.global_position = Vector3(0, 5.0, 34)
	_aim_at(Vector3(0, 2.0, -40))
	await _frames(10)
	await _capture("a-all")

	var islands: Array[Node3D] = []
	for child in game.island.get_children():
		if child is Node3D:
			islands.append(child)
	var scenery: Node3D = null
	for child in islands:
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			scenery = child
	_note("children=%d scenery=%s stage_art=%s" % [islands.size(), scenery, game.island.stage_art])

	if game.island.stage_art != null:
		game.island.stage_art.visible = false
		await _frames(6)
		await _capture("b-no-stage-art")
		game.island.stage_art.visible = true

	if scenery != null:
		scenery.visible = false
		await _frames(6)
		await _capture("c-no-scenery")
		scenery.visible = true

	# The imported island mesh without the storybook layer, to see the baked art.
	var terrain: Node3D = game.island.get_node_or_null("falls")
	_note("terrain=%s" % terrain)
	for multi in game.island.find_children("*", "MultiMeshInstance3D", true, false):
		(multi as MultiMeshInstance3D).visible = false
	await _frames(6)
	await _capture("d-no-multimesh")
	for multi in game.island.find_children("*", "MultiMeshInstance3D", true, false):
		(multi as MultiMeshInstance3D).visible = true

	# The island underside: any imported mesh that lives mostly below the surface.
	var hidden: Array[Node] = []
	for node in game.island.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null or not item.visible:
			continue
		var box: AABB = item.global_transform * item.get_aabb()
		if box.position.y + box.size.y < -1.5:
			item.visible = false
			hidden.append(item)
	_note("underside meshes hidden=%d" % hidden.size())
	await _frames(6)
	await _capture("e-no-underside")
	_note("probe complete")
