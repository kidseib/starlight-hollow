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
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null or not item.visible:
			continue
		if visible_only and not item.is_visible_in_tree():
			continue
		var box: AABB = item.global_transform * item.get_aabb()
		var width := maxf(box.size.x, box.size.z)
		if box.size.y > PLATE_MAX_HEIGHT or width < PLATE_MIN_WIDTH or width > PLATE_MAX_WIDTH:
			continue
		# A plate is round; planks, docks and signboards are long, and they are left
		# exactly as authored.
		var roundness := minf(box.size.x, box.size.z) / maxf(box.size.x, box.size.z)
		if visible_only and roundness < 0.65:
			continue
		var center := box.get_center()
		var parent := item.get_parent() as Node3D
		if parent == null:
			continue
		item.visible = false
		replaced += 1
		var slab := Scenery.stone_slab(parent, width * 0.5, box.size.y, Vector3.ZERO, stone)
		slab.global_position = Vector3(center.x, box.position.y, center.z)
		_add_rim_stones(parent, center, width * 0.5, box.size.y, stone, rng)
	if replaced > 0 and OS.is_debug_build():
		print("StageDressing: %s replaced %d plate(s)" % [root.name, replaced])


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
