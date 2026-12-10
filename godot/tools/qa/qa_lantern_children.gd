extends "res://tools/qa/qa_base.gd"

## The pale slab at the spawn hides the meadow, and hiding the whole
## `StarlightLanternSky` group clears it. This probe hides one child at a time,
## captures the spawn after each, and prints the child's index, name, class, AABB
## size and how far the near-ground region fell. The child that clears the slab
## is the culprit, by evidence, not by name.

const GROUND_RECT := Rect2(0.20, 0.88, 0.60, 0.10)


func _scenario() -> void:
	# The 0.228 baseline of the first run was the FirstViewWarmupVeil, not the
	# meadow. Wait exactly as `qa_look` does, or the table measures a dark card.
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	print("CHILD ready waited=%d active=%s" % [waited, str(explorer.active)])
	var sky := game.get_tree().root.find_child("StarlightLanternSky", true, false)
	if sky == null:
		_check(false, "The lantern's sky group exists")
		return
	var spawn_at: Vector3 = explorer.global_position
	# The defective frame is the level look at (-5, -1, 21), not the default
	# view: aim the same way, or the table has nothing to do with the slab.
	# Same camera as `qa_look`'s spawn frame: placed at eye height and looked at
	# the same point, held current, so the slab is in the picture.
	var ground: float = game.island._ground_at(spawn_at.x, spawn_at.z)
	explorer.camera.global_position = Vector3(spawn_at.x, ground + 1.45, spawn_at.z)
	explorer.camera.look_at(Vector3(-5.0, -1.0, 21.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	var baseline := await _shot_ground("children-00-none", sky)
	print("CHILD baseline ground=%.3f at=%s children=%d rects=ground(0.20,0.88,0.60,0.10) middle(0.20,0.40,0.60,0.10)" % [baseline, str(spawn_at.round()), sky.get_child_count()])
	var rows: Array[String] = []
	rows.append("| index | name | class | AABB size (m) | near-ground mean | fall |")
	rows.append("|---|---|---|---|---|---|")
	rows.append("| - | (all visible) | - | - | %.3f | - |" % baseline)
	var order := _order(sky)
	for i in order:
		var child := sky.get_child(i) as Node3D
		if child == null:
			continue
		var was := child.visible
		child.visible = false
		var value := await _shot_ground("children-%02d" % i, sky)
		child.visible = was
		var size := _aabb_text(child)
		var fall := baseline - value
		rows.append("| %d | %s | %s | %s | %.3f | %+.3f |" % [i, child.name, child.get_class(), size, value, fall])
		print("CHILD index=%d name=%s class=%s size=%s ground=%.3f fall=%+.3f" % [i, child.name, child.get_class(), size, value, fall])
	# `NextReturnLanterns` re-shows itself every frame, so hiding it proves nothing.
	# Hide its own meshes one at a time: the slab must be one of them.
	for i: Node in sky.get_children():
		var inner := i as Node3D
		if inner == null or inner.get_child_count() == 0:
			continue
		for j in inner.get_child_count():
			var leaf := inner.get_child(j) as Node3D
			if leaf == null:
				continue
			var was := leaf.visible
			leaf.visible = false
			var value := await _shot_ground("leaf-%s-%02d" % [inner.name, j], sky)
			leaf.visible = was
			print("CHILD_LEAF parent=%s index=%d name=%s class=%s size=%s in_tree=%s ground=%.3f fall=%+.3f" % [
				inner.name, j, leaf.name, leaf.get_class(), _aabb_text(leaf), str(leaf.is_visible_in_tree()), value, baseline - value])
	var abs_path := ProjectSettings.globalize_path("res://../docs/qa/141-lantern-children.md")
	var file := FileAccess.open(abs_path, FileAccess.WRITE)
	if file != null:
		for row in rows:
			file.store_line(row)
		file.close()
	print("CHILD table=%s" % abs_path)
	_check(rows.size() > 3, "The child table lists the sky group (%d rows)" % rows.size())


## The child the bottom ray named comes first, then the rest in tree order.
func _order(sky: Node) -> Array[int]:
	var out: Array[int] = []
	for i in sky.get_child_count():
		var child := sky.get_child(i)
		if str(child.name).contains("1867") or ("MeshInstance3D" in str(child.name) and out.is_empty() and i < 3):
			out.append(i)
	for i in sky.get_child_count():
		if not out.has(i):
			out.append(i)
	return out


func _aabb_text(node: Node3D) -> String:
	var box := AABB()
	var first := true
	var own := node as MeshInstance3D
	if own != null and own.mesh != null:
		box = own.global_transform * own.get_aabb()
		first = false
	for item: Node in node.find_children("*", "MeshInstance3D", true, false):
		var mesh_item := item as MeshInstance3D
		if mesh_item == null or mesh_item.mesh == null:
			continue
		var world_box: AABB = mesh_item.global_transform * mesh_item.get_aabb()
		box = world_box if first else box.merge(world_box)
		first = false
	return "%.1f x %.1f x %.1f" % [box.size.x, box.size.y, box.size.z] if not first else "-"


func _shot_ground(_tag: String, _sky: Node) -> float:
	await _frames(6)
	for i in 6:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	return _region(image, GROUND_RECT)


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
