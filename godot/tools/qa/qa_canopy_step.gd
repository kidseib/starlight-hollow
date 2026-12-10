extends "res://tools/qa/qa_base.gd"

## The bridge canopy step, pinned to the stand that exposed the defect.
##
## The old band mask called a ray a leaf when it crossed a tree's canopy box, so
## a ray that went through a hole between leaf cards still counted as a leaf and
## carried the sky's brightness into the band mean. This probe shoots the same
## frame twice, once with the trees hidden: a band pixel that does not change is
## sky seen through the canopy, and only a changed pixel is a leaf. That splits
## the old 0.409 into real leaf pixels and holes without guessing.
##
## It then tries the material candidates on the live tree materials and prints
## the same split for each. The shipped fix is the one that moves the near
## leaves, not the sky.

const EYE := 1.45
const GRID := Vector2i(32, 18)
const NEAR_M := 6.0
const MID_M := 30.0
## The stand under CommonTree_2 that `qa_zone_look` chose: 18.6 m from the
## bridge centre, 1.45 m eye, looking up into the canopy.
const STAND := Vector3(-16.0, 0.0, 22.0)
const LOOK := Vector3(-17.0, 2.0, 26.0)
const CHANGED := 0.012

# One entry per tree: [canopy box in mesh space, mesh-to-world, path].
var trees: Array = []
var tree_nodes: Array[Node3D] = []
var leaf_mats: Array[StandardMaterial3D] = []
var sun_dir := Vector3.DOWN
var sun_energy := 0.0


func _scenario() -> void:
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing")
	_collect_trees()
	_check(trees.size() > 0, "Tree meshes found (%d)" % trees.size())
	_check(leaf_mats.size() > 0, "Leaf materials found (%d)" % leaf_mats.size())
	_read_sun()
	_check(sun_energy > 0.0, "The sun is on (energy %.2f)" % sun_energy)
	_stand()

	var shown := await _frame("canopy-shown")
	_hide_trees(true)
	var hidden := await _frame("canopy-hidden")
	_hide_trees(false)
	var before := _split("before", shown, hidden)
	_check(int(before["near_leaf_n"]) >= 40, "The near band holds real leaf pixels (%d)" % before["near_leaf_n"])
	_check(int(before["mid_leaf_n"]) >= 40, "The middle band holds real leaf pixels (%d)" % before["mid_leaf_n"])
	# The step that matters is between leaf pixels, not band means: the band also
	# holds sky seen through the crown, and at this stand that sky is over half
	# the near band, so a band check would grade the holes, not the tree.
	_check(float(before["near_leaf"]) < float(before["mid_leaf"]), "Near leaf pixels %.3f are darker than middle leaf pixels %.3f" % [before["near_leaf"], before["mid_leaf"]])

	# Candidate A: a leaf is not metal. The kit ships metallic 0.40 and
	# roughness 0.42, which turns a large share of the bright sky into specular
	# sheen on every card.
	for mat in leaf_mats:
		mat.metallic = 0.0
		mat.roughness = 0.95
	await _frames(6)
	var a := await _frame("canopy-metal0")
	_split("metal0", a, hidden)

	# Candidate B: A plus a darkening toward the trunk (a cheap ambient
	# occlusion stand-in), 18% on albedo.
	var saved: Array[Color] = []
	for mat in leaf_mats:
		saved.append(mat.albedo_color)
		mat.albedo_color = Color(mat.albedo_color.r * 0.82, mat.albedo_color.g * 0.82, mat.albedo_color.b * 0.82, 1.0)
	await _frames(6)
	var b := await _frame("canopy-ao")
	_split("metal0+ao", b, hidden)
	for i in leaf_mats.size():
		leaf_mats[i].albedo_color = saved[i]
		leaf_mats[i].metallic = 0.4
		leaf_mats[i].roughness = 0.42
	_hide_trees(false)
	print("CANOPY_FPS engine=%.1f" % Engine.get_frames_per_second())


func _read_sun() -> void:
	var best: DirectionalLight3D = null
	for node: Node in root.find_children("*", "DirectionalLight3D", true, false):
		var light := node as DirectionalLight3D
		if light == null or not light.visible or light.light_energy <= 0.0:
			continue
		if best == null or light.light_energy > best.light_energy:
			best = light
	if best == null:
		return
	sun_dir = -best.global_transform.basis.z.normalized()
	sun_energy = best.light_energy
	print("CANOPY_SUN path=%s dir=%s pitch=%.1f yaw=%.1f energy=%.2f shadows=%s" % [
		str(best.get_path()), str(sun_dir.snapped(Vector3(0.01, 0.01, 0.01))),
		rad_to_deg(asin(clampf(sun_dir.y, -1.0, 1.0))), rad_to_deg(atan2(sun_dir.x, sun_dir.z)),
		sun_energy, str(best.shadow_enabled)])


func _collect_trees() -> void:
	trees.clear()
	tree_nodes.clear()
	leaf_mats.clear()
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.is_visible_in_tree():
			continue
		if not str(item.mesh.resource_path).contains("Tree"):
			continue
		var local := item.mesh.get_aabb()
		if local.size == Vector3.ZERO:
			continue
		var trim := local.size.y * 0.30
		var box := AABB(local.position + Vector3(0.0, trim, 0.0), local.size - Vector3(0.0, trim, 0.0))
		trees.append([box, item.global_transform, str(item.get_path())])
		tree_nodes.append(item)
		for s in item.mesh.get_surface_count():
			var mat := item.mesh.surface_get_material(s) as StandardMaterial3D
			if mat != null and mat.albedo_color.g >= mat.albedo_color.r * 0.95 and not leaf_mats.has(mat):
				leaf_mats.append(mat)
	print("CANOPY_TREES meshes=%d materials=%d" % [trees.size(), leaf_mats.size()])
	for mat in leaf_mats:
		print("CANOPY_MAT albedo=%s metallic=%.2f roughness=%.2f cull=%d shade=%d" % [
			str(mat.albedo_color), mat.metallic, mat.roughness, mat.cull_mode, mat.shading_mode])


func _stand() -> void:
	var ground: float = game.island._ground_at(STAND.x, STAND.z)
	explorer.global_position = Vector3(STAND.x, ground + 0.05, STAND.z)
	explorer.velocity = Vector3.ZERO
	# Aim the player first: the game's camera follows the player's head, so a
	# camera set alone snaps back to wherever the child was facing.
	_aim_at(LOOK)
	await _frames(6)
	explorer.camera.global_position = Vector3(STAND.x, ground + EYE, STAND.z)
	explorer.camera.look_at(LOOK, Vector3.UP)
	explorer.camera.make_current()
	await _frames(20)
	for i in 10:
		await RenderingServer.frame_post_draw


func _frame(name: String) -> Image:
	for i in 4:
		await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(out_dir.path_join(name + ".png"))
	return image


func _hide_trees(shut: bool) -> void:
	for node in tree_nodes:
		node.visible = not shut
	# The inner crowns are children of the tree root, not of the mesh nodes, so
	# they must go too: a frame that hides the leaves but keeps the occluder
	# reads the occluder as sky and reports a false hole.
	for node: Node in root.find_children("InnerCrown", "MeshInstance3D", true, false):
		(node as MeshInstance3D).visible = not shut


## Split one band by the paired frame: changed pixels are leaves, unchanged
## pixels are the sky (or the far view) that the canopy let through.
func _split(tag: String, shown: Image, hidden: Image) -> Dictionary:
	var camera: Camera3D = explorer.camera
	var view := camera.get_viewport().get_visible_rect().size
	var w := shown.get_width()
	var h := shown.get_height()
	var near := {"band": 0.0, "leaf": 0.0, "gap": 0.0, "leaf_n": 0, "gap_n": 0, "sky": 0.0, "sky_n": 0}
	var mid := {"band": 0.0, "leaf": 0.0, "gap": 0.0, "leaf_n": 0, "gap_n": 0, "sky": 0.0, "sky_n": 0}
	for y in GRID.y:
		for x in GRID.x:
			var uv := Vector2((float(x) + 0.5) / GRID.x, (float(y) + 0.5) / GRID.y)
			var origin := camera.project_ray_origin(uv * view)
			var far := origin + camera.project_ray_normal(uv * view) * 400.0
			# The cheapest band test stays the canopy box: same as the old mask.
			var gap := INF
			for entry in trees:
				var local_hit: Variant = (entry[0] as AABB).intersects_segment((entry[1] as Transform3D).affine_inverse() * origin, (entry[1] as Transform3D).affine_inverse() * far)
				if local_hit == null:
					continue
				var point: Vector3 = (entry[1] as Transform3D) * (local_hit as Vector3)
				gap = minf(gap, origin.distance_to(point))
			var kind := "sky"
			if gap <= NEAR_M:
				kind = "near"
			elif gap <= MID_M:
				kind = "mid"
			var px := Vector2i(clampi(int(uv.x * w), 0, w - 1), clampi(int(uv.y * h), 0, h - 1))
			var c := shown.get_pixelv(px)
			var d := hidden.get_pixelv(px)
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			var delta := absf(c.r - d.r) + absf(c.g - d.g) + absf(c.b - d.b)
			var band: Dictionary = near if kind == "near" else mid
			if kind == "sky":
				near["sky"] += lum
				near["sky_n"] += 1
				mid["sky"] += lum
				mid["sky_n"] += 1
				continue
			band["band"] += lum
			if delta > CHANGED:
				band["leaf"] += lum
				band["leaf_n"] += 1
			else:
				band["gap"] += lum
				band["gap_n"] += 1
	var out := {}
	for pair in [["near", near], ["mid", mid]]:
		var name: String = pair[0]
		var b: Dictionary = pair[1]
		var n: int = int(b["leaf_n"]) + int(b["gap_n"])
		var band := float(b["band"]) / maxf(float(n), 1.0)
		var leaf := float(b["leaf"]) / maxf(float(b["leaf_n"]), 1.0)
		var hole := float(b["gap"]) / maxf(float(b["gap_n"]), 1.0)
		var share := float(b["gap_n"]) / maxf(float(n), 1.0)
		print("CANOPY_SPLIT %s %s band=%.3f leaf=%.3f gap=%.3f gap_share=%.2f leaf_n=%d gap_n=%d" % [
			tag, name, band, leaf, hole, share, int(b["leaf_n"]), int(b["gap_n"])])
		out[name + "_band"] = band
		out[name + "_leaf"] = leaf
		out[name + "_gap"] = hole
		out[name + "_share"] = share
		out[name + "_leaf_n"] = int(b["leaf_n"])
	return out
