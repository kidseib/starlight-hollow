extends SceneTree
## Counts what the Meadow actually owns, so "reduce the first-view set" starts
## from an inventory rather than a guess. Run it with:
##   godot --headless --path godot --script tools/qa/inventory_audit.gd


func _initialize() -> void:
	var packed: PackedScene = load("res://world/meadow.tscn")
	if packed == null:
		print("INV no scene")
		quit(1)
		return
	var root := packed.instantiate()
	get_root().add_child(root)
	for i in 4:
		await process_frame
	var meshes := 0
	var unique_meshes := {}
	var materials := {}
	var labels := 0
	var label_chars := {}
	var emitters := 0
	var sprites := 0
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh == null or mesh.mesh == null:
			continue
		meshes += 1
		unique_meshes[mesh.mesh.get_instance_id()] = mesh.mesh
		var material: Material = mesh.material_override
		if material == null and mesh.mesh.get_surface_count() > 0:
			material = mesh.get_active_material(0)
		var key := "none"
		if material != null:
			key = str(material.get_instance_id())
		if not materials.has(key):
			materials[key] = {"count": 0, "color": "", "class": ""}
		materials[key].count += 1
		if material is BaseMaterial3D:
			materials[key].color = (material as BaseMaterial3D).albedo_color.to_html(false)
			materials[key].class = material.get_class()
	for node: Node in root.find_children("*", "Label3D", true, false):
		var label := node as Label3D
		if label == null:
			continue
		labels += 1
		for ch in label.text:
			label_chars[ch] = true
	for node: Node in root.find_children("*", "CPUParticles3D", true, false):
		emitters += 1
	for node: Node in root.find_children("*", "Sprite3D", true, false):
		sprites += 1
	# How many meshes are duplicates of another (same class + same parameters is
	# expensive to test; shared resource id is the honest lower bound).
	var by_class := {}
	for id: int in unique_meshes:
		var mesh: Mesh = unique_meshes[id]
		var cls := mesh.get_class()
		by_class[cls] = int(by_class.get(cls, 0)) + 1
	var colors := {}
	for key: String in materials:
		var color: String = materials[key].color
		if color.is_empty():
			continue
		colors[color] = int(colors.get(color, 0)) + 1
	print("INV mesh_instances=%d unique_meshes=%d materials=%d unique_colors=%d labels=%d label_chars=%d emitters=%d sprites=%d" % [meshes, unique_meshes.size(), materials.size(), colors.size(), labels, label_chars.size(), emitters, sprites])
	print("INV mesh_classes=%s" % [by_class])
	var top: Array = []
	for key: String in materials:
		top.append({"color": materials[key].color, "count": materials[key].count, "class": materials[key].class})
	top.sort_custom(func(a, b): return int(a.count) > int(b.count))
	for i in mini(12, top.size()):
		print("INV top color=%s count=%d class=%s" % [top[i].color, top[i].count, top[i].class])
	quit(0)
