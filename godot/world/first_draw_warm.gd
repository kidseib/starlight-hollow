class_name FirstDrawWarm
extends Node
## 264: pays the first-draw cost of the props the walk has not drawn yet, in
## small batches, before the child reaches them and before they are revealed.
##
## 263 measured the second-pass stall at 1,125-1,224 ms on a frame that first
## draws 356-379 meshes and about 250 materials. They are not one station: they
## are every island prop the camera has not drawn yet (the fun pass, the curios,
## the return props, the hour). Merging cannot touch them because they are
## scripted and they must stay separate to react.
##
## The cost is paid when the frame that first draws them runs. This node draws
## them earlier, in batches, on frames of their own:
##
## - The batch is moved to a render layer the child's camera does not draw, and
##   drawn by a small off-screen viewport instead. Nothing of it can appear on
##   screen, even if it sits in front of the camera, so no flash is possible.
## - A hidden prop is unhidden only for the frames its group needs, and every
##   mesh in that group that is not in the current batch is held invisible, so
##   the child never sees a prop before the game reveals it.
## - Every visible flag and layer is recorded and put back, including the
##   child's camera mask, so the frame after the warm is the frame that would
##   have run anyway.
## - Batches grow and shrink to stay near `FRAME_BUDGET_MS`, so no warm frame
##   becomes the new stall. Every frame is printed.

## Render layer 20. Authored art is all on layer 1; the child's camera draws
## everything, so this bit is cleared from its mask for the frames that draw a
## batch and put back afterwards.
const WARM_LAYER := 1 << 19
const FRAME_BUDGET_MS := 45
const MAX_PER_FRAME := 18
const START_DELAY_MS := 700
const VIEW_SIZE := Vector2i(320, 180)

var eye: Camera3D
var batch_size := 6
var warmed := 0
var frames := 0
var spent_ms := 0
var worst_ms := 0
var groups := 0
var skipped_big := 0
var big_meshes := 0
var view: SubViewport
var warm_camera: Camera3D


func begin(camera: Camera3D) -> void:
	eye = camera
	_warm.call_deferred()


func _warm() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# Measurement only. 264 measured this and it does not work: the off-screen
	# viewport's own first draw compiled the world's shaders (4,864 ms in one
	# frame) and the stall it was meant to remove got worse. It never ships on.
	if OS.get_environment("STARLIGHT_QA_FIRST_DRAW_WARM") != "1":
		print("WARM264 skipped")
		return
	await get_tree().create_timer(START_DELAY_MS / 1000.0).timeout
	var started_all := Time.get_ticks_msec()
	view = SubViewport.new()
	view.name = "FirstDrawWarmView"
	view.size = VIEW_SIZE
	view.own_world_3d = false
	view.world_3d = get_viewport().world_3d
	view.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	warm_camera = Camera3D.new()
	warm_camera.fov = 70.0
	warm_camera.near = 0.05
	warm_camera.far = 400.0
	warm_camera.cull_mask = WARM_LAYER
	view.add_child(warm_camera)
	add_child(view)
	warm_camera.current = true

	var found := _groups()
	groups = found.size()
	# Smallest groups first: they finish inside one or two frames and are the
	# bulk of the count. A group bigger than `MAX_GROUP_MESHES` is left for its
	# own reveal, because holding that many props in one window would be the
	# stall with a different timestamp.
	var ordered: Array = []
	for anchor in found:
		ordered.append({"anchor": anchor, "items": found[anchor]})
	ordered.sort_custom(func(a, b): return a.items.size() < b.items.size())
	for entry in ordered:
		if not is_inside_tree():
			return
		var items: Array = entry.items
		if items.size() > MAX_GROUP_MESHES:
			skipped_big += 1
			big_meshes += items.size()
			print("WARM264 big=%s meshes=%d" % [String(entry.anchor.name), items.size()])
			continue
		await _warm_group(entry.anchor, items)
	print("WARM264 frames=%d warmed=%d groups=%d spent=%d worst=%d big_groups=%d big_meshes=%d total=%d" % [
		frames, warmed, groups, spent_ms, worst_ms, skipped_big, big_meshes,
		Time.get_ticks_msec() - started_all])
	view.queue_free()


## A prop that is not drawn yet is hidden by some ancestor. Unhiding the
## topmost hidden ancestor of a mesh is what makes that mesh drawable, so the
## topmost hidden ancestor is the group: the smallest set of flags to move.
func _groups() -> Dictionary:
	var found := {}
	if not is_inside_tree() or get_tree().current_scene == null:
		return found
	for node in get_tree().current_scene.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or item.is_visible_in_tree():
			continue
		var anchor := _top_hidden(item)
		if anchor == null:
			continue
		if not found.has(anchor):
			found[anchor] = []
		found[anchor].append(item)
	return found


func _top_hidden(item: Node3D) -> Node3D:
	var anchor: Node3D = null
	var node: Node = item
	while node != null and node is Node3D:
		if not (node as Node3D).visible:
			anchor = node
		node = node.get_parent()
	return anchor


func _chain(anchor: Node3D) -> Array:
	var out: Array = []
	var node: Node = anchor
	while node != null and node is Node3D:
		out.append(node)
		node = node.get_parent()
	return out


func _warm_group(anchor: Node3D, items: Array) -> void:
	if not is_instance_valid(anchor):
		return
	var leaves: Array[MeshInstance3D] = []
	for node in anchor.find_children("*", "MeshInstance3D", true, false):
		var leaf := node as MeshInstance3D
		if leaf != null and leaf.mesh != null:
			leaves.append(leaf)
	if leaves.is_empty():
		return
	var chain := _chain(anchor)
	var was_visible := {}
	var was_layer := {}
	for leaf in leaves:
		was_visible[leaf] = leaf.visible
		was_layer[leaf] = leaf.layers
	var chain_visible := {}
	for node in chain:
		chain_visible[node] = node.visible
		node.visible = true
	var index := 0
	while index < leaves.size() and is_inside_tree():
		var batch := leaves.slice(index, mini(index + batch_size, leaves.size()))
		index += batch.size()
		for leaf in leaves:
			leaf.visible = batch.has(leaf)
		for leaf in batch:
			leaf.layers = WARM_LAYER
		var camera := get_viewport().get_camera_3d()
		var mask := 0
		if camera != null:
			mask = camera.cull_mask
			camera.cull_mask = mask & ~WARM_LAYER
		var centre := Vector3.ZERO
		for leaf in batch:
			centre += leaf.global_position
		centre /= float(batch.size())
		warm_camera.global_position = centre + Vector3(0.0, 2.2, 6.0)
		warm_camera.look_at(centre, Vector3.UP)
		await _draw_once()
		if camera != null and is_instance_valid(camera):
			camera.cull_mask = mask
		# The batch is drawn. Put it back exactly as found; the next batch of
		# this group is swapped in by the loop above.
		for leaf in batch:
			leaf.layers = was_layer[leaf]
		warmed += batch.size()
	for leaf in leaves:
		leaf.visible = was_visible[leaf]
		leaf.layers = was_layer[leaf]
	for node in chain:
		node.visible = chain_visible[node]


func _draw_once() -> void:
	var started := Time.get_ticks_msec()
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var elapsed := Time.get_ticks_msec() - started
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	frames += 1
	spent_ms += elapsed
	worst_ms = maxi(worst_ms, elapsed)
	print("WARM264 frame=%d batch=%d ms=%d warmed=%d" % [frames, batch_size, elapsed, warmed])
	# Stay near the budget: the cost is per object prepared, so the count is the
	# lever. A batch that runs long shrinks the next one by half; a cheap batch
	# grows by two.
	if elapsed > FRAME_BUDGET_MS * 2:
		batch_size = maxi(1, batch_size / 2)
	elif elapsed > FRAME_BUDGET_MS:
		batch_size = maxi(1, batch_size - 2)
	elif elapsed < FRAME_BUDGET_MS / 2 and batch_size < MAX_PER_FRAME:
		batch_size += 2


const MAX_GROUP_MESHES := 60
