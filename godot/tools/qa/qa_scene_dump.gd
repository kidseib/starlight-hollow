extends "res://tools/qa/qa_base.gd"

## Dumps every mesh under the meadow root with its material so a look pass can
## name what the camera actually sees instead of guessing from a node name.


func _scenario() -> void:
	await _seconds(2.5)
	var lines: Array[String] = []
	var path := "res://tools/qa/../../docs/qa/140-scene-tree.txt"
	var abs_path := ProjectSettings.globalize_path(path)
	var root_node := game.get_tree().root.find_child("SunbeamMeadow", false, false)
	if root_node == null:
		lines.append("no SunbeamMeadow")
	else:
		_dump(root_node, lines, 0)
	var file := FileAccess.open(abs_path, FileAccess.WRITE)
	if file != null:
		for line in lines:
			file.store_line(line)
		file.close()
	print("SCENE_DUMP lines=%d file=%s" % [lines.size(), abs_path])
	for line in lines:
		if line.contains("Ground"):
			print("SCENE_GROUND ", line)
	_check(lines.size() > 50, "The dump lists the meadow's meshes (%d lines)" % lines.size())


func _dump(node: Node, lines: Array[String], depth: int) -> void:
	var pad := "  ".repeat(depth)
	if node is MeshInstance3D:
		var item := node as MeshInstance3D
		var mat: Material = item.material_override
		if mat == null and item.mesh != null and item.mesh.get_surface_count() > 0:
			mat = item.mesh.surface_get_material(0)
		var albedo := "-"
		var kind := "none"
		if mat is StandardMaterial3D:
			var std := mat as StandardMaterial3D
			albedo = str(std.albedo_color)
			kind = "Standard shade=%s unshaded=%s" % [str(std.shading_mode), str(std.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED)]
		elif mat is ShaderMaterial:
			var sm := mat as ShaderMaterial
			kind = "Shader %s" % (sm.shader.resource_path if sm.shader != null else "?")
		elif mat != null:
			kind = str(mat.get_class())
		lines.append("%s%s | mesh=%s | %s | albedo=%s | name=%s" % [
			pad, str(item.get_path()), item.mesh.resource_path if item.mesh != null else "?", kind, albedo, str(mat.resource_name) if mat != null else "-"])
	else:
		lines.append("%s%s (%s)" % [pad, str(node.get_path()), node.get_class()])
	for child in node.get_children():
		_dump(child, lines, depth + 1)
