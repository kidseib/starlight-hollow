class_name TreeWorkshop
extends Node3D

signal narrated(line: Array)
signal changed

var catalog: AdventureContent
var save: AdventureSave
var ornaments := {}
var hung_models := {}
var relics := {}
var lanterns: Array[Node3D] = []
var hooks: Array[ZapTarget] = []
var gate: StaticBody3D
var chamber: Node3D
var chest: ZapTarget
var water: MeshInstance3D


func setup(data: AdventureContent, progress: AdventureSave) -> void:
	catalog = data
	save = progress


func _ready() -> void:
	var wood := Scenery.material(Color("#83546a"))
	var bronze := Scenery.material(Color("#ffc487"), 0.21)
	var stone := Scenery.material(Color("#8a748e"))
	# 623b / 641: the hook board (5.5 m north of the trunk), the hung ornaments
	# (1.69 m north of it) and the lamp ring move with the Star Tree's own
	# MeadowWorld.STAR_TREE_X / STAR_TREE_Z.
	var base := Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z + 5.5)
	var models := preload("res://assets/models/ornaments.glb").instantiate() as Node3D
	add_child(models)
	for i in catalog.hub.ornaments.size():
		var item: Dictionary = catalog.hub.ornaments[i]
		var hook := ZapTarget.new(Vector3(1.09, 1.09, 0.64))
		# 557: explicitly marked small scenery, so the named-target line of sight
		# ignores the ornament board in front of the Star Seed (the D29 case).
		hook.add_to_group("named_small_scenery")
		add_child(hook)
		hook.position = base + Vector3((i - 2.5) * 1.10, 1.32, 0)
		hook.zapped.connect(hang.bind(item))
		hooks.append(hook)
		Scenery.column(self, 0.095, 1.62, hook.position - Vector3.UP * 0.77, wood, 8)
		var medallion := Scenery.column(hook, 0.50, 0.17, Vector3.ZERO, wood, 14)
		medallion.rotation.x = PI / 2
		var icon := Scenery.picture(hook, catalog.glyph(item.icon), 0.77, Vector3(0, 0, 0.195))
		ornaments[item.id] = icon
		var decoration := models.find_child("Ornament-%s" % item.id, true, false) as Node3D
		decoration.position = Vector3(MeadowWorld.STAR_TREE_X + (i - 2.5) * 0.72, 2.48 + 0.38 * (i % 2), MeadowWorld.STAR_TREE_Z + 1.69)
		decoration.scale *= 1.42
		hung_models[item.id] = decoration
	var shelf := Node3D.new()
	add_child(shelf)
	shelf.position = Vector3(13.5, 0.1, 16.0)
	shelf.rotation.y = -0.72
	shelf.scale = Vector3(0.76, 0.76, 0.76)
	var ground_ray := PhysicsRayQueryParameters3D.create(shelf.global_position + Vector3.UP * 8.0, shelf.global_position - Vector3.UP * 8.0, 1)
	var ground_hit := get_world_3d().direct_space_state.intersect_ray(ground_ray)
	if not ground_hit.is_empty():
		shelf.global_position.y = ground_hit.position.y + 0.1
	Scenery.box(shelf, Vector3(5.7, 0.17, 1.18), Vector3(0, 1.02, 0), wood)
	Scenery.box(shelf, Vector3(5.7, 0.16, 1.18), Vector3(0, 1.89, 0), wood)
	for side in [-2.68, 2.68]:
		Scenery.box(shelf, Vector3(0.20, 2.40, 0.94), Vector3(side, 1.1, 0), wood)
		Scenery.box(shelf, Vector3(0.54, 0.28, 0.54), Vector3(side, -0.08, 0), stone)
	var label_face := FaceCamera.new()
	shelf.add_child(label_face)
	label_face.position = Vector3(0, 2.47, 0)
	Scenery.box(label_face, Vector3(3.5, 0.82, 0.14), Vector3(0, 0, -0.12), wood)
	Scenery.box(label_face, Vector3(3.62, 0.08, 0.2), Vector3(0, 0.45, -0.1), bronze)
	# Pre-readers find their way by the shelf itself, not a floating title.
	label_face.visible = false
	for i in catalog.hub.keepsakes.size():
		var spec: Dictionary = catalog.hub.keepsakes[i]
		var color := Scenery.material(AdventureContent.color(int(spec.color)), 0.25)
		var at := Vector3((i % 7 - 3) * 0.71, 1.31 if i < 7 else 2.17, 0)
		var souvenir := Scenery.orb(shelf, 0.23, at, color)
		souvenir.scale = Vector3(0.8, 1.2, 0.7)
		relics[spec.id] = souvenir
		var angle: float = TAU * i / catalog.hub.keepsakes.size()
		var point := Vector3(MeadowWorld.STAR_TREE_X + cos(angle) * 7.1, 1.0, MeadowWorld.STAR_TREE_Z + sin(angle) * 7.1)
		var lamp := Node3D.new()
		add_child(lamp)
		lamp.position = point
		var lamp_ray := PhysicsRayQueryParameters3D.create(point + Vector3.UP * 5.0, point - Vector3.UP * 5.0, 1)
		var lamp_hit := get_world_3d().direct_space_state.intersect_ray(lamp_ray)
		if not lamp_hit.is_empty():
			lamp.global_position.y = lamp_hit.position.y + 1.275
		Scenery.column(lamp, 0.08, 1.29, Vector3.DOWN * 0.63, wood, 7)
		Scenery.orb(lamp, 0.19, Vector3.ZERO, bronze)
		Scenery.box(lamp, Vector3(0.30, 0.16, 0.30), Vector3(0, -1.22, 0), stone)
		lanterns.append(lamp)
	_build_grotto(wood, bronze)
	refresh()


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for hook in hooks:
		var offset: Vector3 = camera.global_position - hook.global_position
		hook.global_rotation = Vector3(0, atan2(offset.x, offset.z), 0)


func hang(item: Dictionary) -> void:
	if save.placed.has(item.id):
		narrated.emit(item.hang)
		return
	if not save.shards.has(item.id) and not (item.id == "lantern" and save.upgrades.has("lantern")):
		return
	save.placed[item.id] = true
	save.write()
	refresh()
	narrated.emit(item.hang)
	changed.emit()


func refresh() -> void:
	for key: String in ornaments:
		var mesh: Sprite3D = ornaments[key]
		hung_models[key].visible = save.placed.has(key)
		mesh.modulate = Color.WHITE if save.placed.has(key) else Color("#a59bb0")
		if save.shards.has(key) or (key == "lantern" and save.upgrades.has(key)):
			mesh.modulate = Color.WHITE if save.placed.has(key) else Color("#ffe9aa")
	var total := 0
	for key: String in relics:
		relics[key].visible = save.discoveries.has(key)
		total += int(relics[key].visible)
	for i in lanterns.size():
		lanterns[i].visible = i < total
	var open := save.grotto_unlocked()
	gate.visible = not open
	gate.set_deferred("collision_layer", 0 if open else 1)
	chest.visible = open and not save.grotto
	chest.set_deferred("collision_layer", 2 if chest.visible else 0)


func _build_grotto(wood: Material, gold: Material) -> void:
	chamber = Node3D.new()
	add_child(chamber)
	chamber.position = AdventureContent.vec(catalog.hub.grotto.at)
	var rock := Scenery.material(Color("#475277"))
	for i in 13:
		var angle := (i + 1.5) * TAU / 16.0
		var boulder := Scenery.orb(chamber, 1.65, Vector3(sin(angle) * 4.3, 1.0, cos(angle) * 4.3), rock)
		boulder.scale = Vector3(0.90, 1.42 + 0.14 * sin(i), 0.72)
	Scenery.column(chamber, 3.18, 0.14, Vector3(0, 0.13, 0), rock)
	var pool := ShaderMaterial.new()
	pool.shader = preload("res://world/adventure/moonwater.gdshader")
	water = Scenery.column(chamber, 2.78, 0.10, Vector3(0, 0.20, 0), pool)
	Scenery.ring(chamber, 2.9, 0.09, Vector3(0, 0.251, 0), gold)
	gate = StaticBody3D.new()
	chamber.add_child(gate)
	gate.position = Vector3(0, 1.31, 4.03)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.95, 2.65, 0.50)
	collision.shape = shape
	gate.add_child(collision)
	Scenery.box(gate, shape.size, Vector3.ZERO, rock)
	for i in 5:
		Scenery.column(gate, 0.09, 2.37, Vector3((i - 2) * 0.61, 0, 0.31), gold, 6)
	chest = ZapTarget.new(Vector3(1.70, 1.35, 1.30))
	chamber.add_child(chest)
	chest.position = Vector3(0, 0.76, -1.4)
	Scenery.box(chest, Vector3(1.38, 0.76, 0.89), Vector3.ZERO, wood)
	Scenery.box(chest, Vector3(1.50, 0.13, 0.99), Vector3.UP * 0.40, gold)
	chest.zapped.connect(_take_treasure)


func _take_treasure() -> void:
	if save.grotto or not save.grotto_unlocked():
		return
	save.grotto = true
	save.write()
	refresh()
	narrated.emit(catalog.hub.grotto.line)
	changed.emit()
