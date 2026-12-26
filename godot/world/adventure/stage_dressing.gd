class_name StageDressing
extends RefCounted

## The baked puzzle art ships flat grey discs and cold blue-grey rocks. At a
## child's eye height the discs read as slabs floating at the island rim
## (QA-008) and the rocks read as pale litter (QA-020). This warms the imported
## materials into the island palette and stands authored cut stone in the same
## footprint as each pancake plate. Nothing here is gameplay: visibility still
## belongs to IslandRuntime._stage_state().

## A plate is decorative if it is wide, thin and disc-like. Anything larger than
## the cap is backdrop or terrain art and is never touched.
const PLATE_MIN_WIDTH := 1.6
const PLATE_MAX_WIDTH := 9.0
const PLATE_MAX_HEIGHT := 1.0
## 464: every slab stands 4 mm above its authored plate's base plane. The
## Peaks measure bridge had a slab top 0.97 mm below the bridge stub/lip top
## (4,762.74 + 3,164.50 cm2 within 1 mm); the lift puts the slab top 2-5 mm
## clear of that plane. All slabs move together, so their own 4 mm separation
## is unchanged.
const SLAB_LIFT := 0.004


## Sweeps an imported layer the child can currently see: warms its materials and
## replaces round pancake plates that no mechanism grouping would catch. Only the
## visible tree is touched, so a hidden stage keeps its own dressing.
static func sweep(root: Node3D, palette: Dictionary, seed_value: int = 0) -> void:
	if root == null:
		return
	var stone := AdventureContent.color(int(palette.get("edge", 0xe0c793)))
	var grass := AdventureContent.color(int(palette.get("grassB", 0x527d60)))
	_warm_materials(root, stone, grass)
	_replace_plates(root, stone, seed_value, true)


## Dresses one attached mechanism. Both its closed and open groups are passed so
## the authored stone is there whichever state the child returns to.
static func dress(stage: Node3D, palette: Dictionary, seed_value: int = 0) -> void:
	if stage == null:
		return
	var stone := AdventureContent.color(int(palette.get("edge", 0xe0c793)))
	var grass := AdventureContent.color(int(palette.get("grassB", 0x527d60)))
	_warm_materials(stage, stone, grass)
	_replace_plates(stage, stone, seed_value)


## Imported stage albedo is cool and flat next to the terrain shader, so it reads
## as untextured placeholder. Pull it toward the island's stone and raise its
## roughness; emissive parts (lanterns, glows) keep their own colour.
static func _warm_materials(root: Node3D, stone: Color, grass: Color) -> void:
	var cache := {}
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null:
			continue
		for index in item.mesh.get_surface_count():
			var source := item.get_active_material(index) as StandardMaterial3D
			if source == null or source.emission_enabled:
				continue
			var key := source.get_instance_id()
			var warm: StandardMaterial3D = cache.get(key)
			if warm == null:
				warm = source.duplicate() as StandardMaterial3D
				var albedo := warm.albedo_color
				var grey := albedo.r * 0.299 + albedo.g * 0.587 + albedo.b * 0.114
				var quiet := albedo.lerp(Color(grey, grey, grey), 0.42)
				# Near-white, near-grey stone is the literal 'pale disc' look: a 24%
				# pull toward the island palette leaves it at 70% brightness under
				# sun. Desaturated light stone is pulled much further, into real
				# stone with a warm cast; coloured props keep the gentle pass.
				var pale := albedo.s < 0.16 and grey > 0.52
				var target := stone.lerp(grass, 0.35).darkened(0.18) if pale else stone.lerp(grass, 0.35)
				warm.albedo_color = quiet.lerp(target, 0.62 if pale else 0.24)
				warm.roughness = maxf(warm.roughness, 0.9)
				warm.metallic_specular = minf(warm.metallic_specular, 0.12)
				cache[key] = warm
			item.set_surface_override_material(index, warm)


## Hides each wide, thin decorative plate and stands a chamfered slab plus a ring
## of stones in the same place, so the silhouette is stone rather than a disc.
static func _replace_plates(root: Node3D, stone: Color, seed_value: int, visible_only := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(root.name) + str(seed_value))
	# Every mechanism in the shipped art is a Puzzle* group, and the plates are
	# its mesh descendants, so the meshes are collected per group and replaced
	# inside that group: the authored stone then toggles with the stage state.
	var replaced := 0
	# 462: a stage can carry two or more round plates stacked on the same spot
	# (a rim disc and an inner disc). Replacing each one separately stood two
	# chamfered slabs in the same footprint with exactly coplanar faces (the
	# Grove measured 956,511 cm2 at 0.00 mm). Collect the plates per parent,
	# group the ones that share a footprint, and stand one slab per group.
	var groups: Array = []
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.visible:
			continue
		if item.get_parent() != null and item.get_parent().has_meta("stage_slab"):
			continue
		if visible_only and not item.is_visible_in_tree():
			continue
		var box: AABB = item.global_transform * item.get_aabb()
		var width := maxf(box.size.x, box.size.z)
		if box.size.y > PLATE_MAX_HEIGHT or width < PLATE_MIN_WIDTH or width > PLATE_MAX_WIDTH:
			continue
		# A plate is round; planks, docks and signboards are long, and they are left
		# exactly as authored. 498: this rule now holds for dress() too. Before,
		# dress() skipped it, so long horizontal beams under Puzzle* groups (the
		# 6 m arch lintels, the bridge boxes) became 3 m round slabs that crossed
		# the posts, caps and every stone near them.
		# 616: the world box is not enough. A long plank set diagonally (the Humming
		# Lift lintel, bridge and rail) has a square world box, so the old box test
		# called it round and stood a slab on it; that slab crossed the shelf slab,
		# the shelf cone and the other new slabs. Measure the spread of the mesh's
		# own vertices in the ground plane instead: a disc or ring has an even
		# spread in every direction (variance ratio near 1), a plank is long in one.
		if not _is_round_plate(item):
			continue
		var parent := item.get_parent() as Node3D
		if parent == null:
			continue
		var center := box.get_center()
		var group = null
		for candidate in groups:
			var other: AABB = candidate["box"]
			var other_center := other.get_center()
			var apart := Vector2(center.x - other_center.x, center.z - other_center.z).length()
			var other_width: float = candidate["width"]
			if apart > maxf(0.35, minf(width, other_width) * 0.12):
				continue
			if absf(box.position.y - other.position.y) > 0.30:
				continue
			if maxf(width, other_width) > minf(width, other_width) * 1.45:
				continue
			group = candidate
			break
		if group == null:
			group = {"items": [], "box": box, "width": width}
			groups.append(group)
		group["items"].append(item)
		group["box"] = (group["box"] as AABB).merge(box)
		group["width"] = maxf(group["width"], width)
	# 462: sweep() may already have stood a slab on the visible state of this
	# stage; dress() then walks the hidden open/closed twin whose authored plate
	# sits on the same footprint. Standing a second slab there left two slab tops
	# 0.00 mm apart (words measured 0.34 m2). A group already covered by a slab
	# only hides its authored plate.
	var existing: Array = []
	var scope: Node = root
	for _up in 3:
		if scope.get_parent() == null:
			break
		scope = scope.get_parent()
	for node in scope.find_children("*", "Node3D", true, false):
		var holder := node as Node3D
		if holder == null or not holder.has_meta("stage_slab"):
			continue
		var hp := holder.global_position
		existing.append({"pos": Vector2(hp.x, hp.z), "base": hp.y})
	var placed: Array = []
	for group in groups:
		var parent: Node3D = (group["items"][0] as MeshInstance3D).get_parent()
		var union: AABB = group["box"]
		var center := union.get_center()
		var width: float = maxf(group["width"], maxf(union.size.x, union.size.z))
		var height: float = maxf(union.size.y, 0.18)
		var radius := minf(width * 0.5, PLATE_MAX_WIDTH * 0.5)
		var base_y: float = union.position.y + SLAB_LIFT
		var covered := false
		for other_slab in existing:
			var od: float = Vector2(center.x - float(other_slab["pos"].x), center.z - float(other_slab["pos"].y)).length()
			if od < 0.45 and absf(base_y - float(other_slab["base"])) < 0.45:
				covered = true
				break
		if covered:
			for item in group["items"]:
				(item as MeshInstance3D).visible = false
				replaced += 1
			continue
		# 462: two separate plates can overlap in footprint (the Falls stage
		# measured 354,361 cm2 at 0.00 mm between two 5.8 m discs). If two slabs
		# would share a top plane or a side radius, separate them by 4 mm of top
		# height and 1.5% of radius so no faces are coplanar; neither is visible.
		var foot_h := maxf(height * 0.34, 0.1)
		for attempt in 12:
			var clash := false
			for other in placed:
				var apart := Vector2(center.x - other["center"].x, center.z - other["center"].z).length()
				if apart > radius + float(other["radius"]) + 0.05:
					continue
				# Compare all three horizontal planes of a slab (base, foot top,
				# body top) against the other slab's planes; words had one slab's
				# body top land on another slab's foot top (0.34 m2 at 0.00 mm).
				var planes: Array = [base_y, base_y + foot_h, base_y + height]
				var other_planes: Array = [float(other["base"]), float(other["base"]) + float(other["foot"]), float(other["top"])]
				var hit := false
				for p in planes:
					for q in other_planes:
						if absf(float(p) - float(q)) < 0.004:
							hit = true
				if hit:
					base_y = float(other["top"]) + 0.004
					clash = true
				if absf(radius - float(other["radius"])) < 0.012:
					radius *= 0.985
					clash = true
			if not clash:
				break
		placed.append({"center": center, "radius": radius, "top": base_y + height, "base": base_y, "foot": foot_h})
		for item in group["items"]:
			(item as MeshInstance3D).visible = false
			replaced += 1
		var slab := Scenery.stone_slab(parent, radius, height, Vector3.ZERO, stone)
		slab.set_meta("stage_slab", true)
		slab.global_position = Vector3(center.x, base_y, center.z)
		_add_rim_stones(parent, Vector3(center.x, base_y, center.z), radius, height, stone, rng)
	if replaced > 0 and OS.is_debug_build():
		print("StageDressing: %s replaced %d plate(s)" % [root.name, replaced])


## True when the mesh's world vertices spread almost evenly in the ground
## plane (both covariance eigenvalues alike), which is what a round plate does
## from any rotation. A box or plank, even turned diagonally, has one small one.
static func _is_round_plate(item: MeshInstance3D) -> bool:
	var faces := item.mesh.get_faces()
	if faces.size() < 3:
		return false
	var xf := item.global_transform
	var n := 0.0
	var sx := 0.0
	var sz := 0.0
	for v in faces:
		var w := xf * v
		sx += w.x
		sz += w.z
		n += 1.0
	var mx := sx / n
	var mz := sz / n
	var cxx := 0.0
	var czz := 0.0
	var cxz := 0.0
	for v in faces:
		var w := xf * v
		var dx := w.x - mx
		var dz := w.z - mz
		cxx += dx * dx
		czz += dz * dz
		cxz += dx * dz
	cxx /= n
	czz /= n
	cxz /= n
	var trace := cxx + czz
	var root := sqrt(maxf(0.0, trace * trace * 0.25 - (cxx * czz - cxz * cxz)))
	var big := trace * 0.5 + root
	var small := trace * 0.5 - root
	if big <= 1e-12:
		return false
	return small / big >= 0.65


## A loose ring of bedded stones around the slab edge stops it reading as a
## perfect circle, which is most of why the baked plates looked manufactured.
static func _add_rim_stones(parent: Node3D, center: Vector3, radius: float, top: float, stone: Color, rng: RandomNumberGenerator) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = Scenery.boulder_mesh(rng, 7)
	var count := 9
	multi.instance_count = count
	for i in count:
		var angle := TAU * float(i) / float(count) + rng.randf_range(-0.18, 0.18)
		var distance := radius * rng.randf_range(0.96, 1.12)
		var size := rng.randf_range(0.16, 0.34)
		var at := center + Vector3(cos(angle) * distance, top * rng.randf_range(0.5, 0.9), sin(angle) * distance)
		var basis := Basis(Vector3.UP, rng.randf_range(0, TAU)) \
			* Basis().scaled(Vector3(size * rng.randf_range(0.9, 1.3), size * rng.randf_range(0.7, 1.0), size))
		multi.set_instance_transform(i, Transform3D(basis, at))
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = Scenery.material(stone.darkened(0.12))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	# Instance transforms above are already in world space, so the node itself
	# must not inherit the parent's rotation or scale.
	node.global_transform = Transform3D.IDENTITY
