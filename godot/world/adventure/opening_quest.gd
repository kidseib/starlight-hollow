class_name OpeningQuest
extends Node3D

signal found(id: String, line: Array)
signal completed
signal starling_found

var catalog: AdventureContent
var save: AdventureSave
var player: Explorer
var sound: AdventureSound
var beams: Dictionary = {}
var specs: Array = []
var total := 3
var marker: Node3D
var marker_light: OmniLight3D
var starling: Node3D
var starling_taken := false
var time := 0.0
var finished := false


func setup(content: AdventureContent, checkpoint: AdventureSave, explorer: Explorer, audio: AdventureSound) -> void:
	catalog = content
	save = checkpoint
	player = explorer
	sound = audio
	specs = catalog.zones["meadow"].get("opening", {}).get("sunbeams", [])
	total = specs.size()


func _ready() -> void:
	for spec: Dictionary in specs:
		if save.discoveries.has(spec.id):
			continue
		_build_sunbeam(spec)
	_build_starling()
	marker = Node3D.new()
	add_child(marker)
	var star := PrismMesh.new()
	star.size = Vector3(0.42, 0.56, 0.12)
	Scenery.place(marker, star, Vector3.ZERO, Scenery.material(Color("#ffe49a"), 1.3))
	var ring := Scenery.ring(marker, 0.48, 0.035, Vector3.ZERO, Scenery.material(Color("#fff0b5"), 0.8))
	ring.rotation_degrees.x = 90.0
	marker_light = OmniLight3D.new()
	marker_light.light_color = Color("#ffd77e")
	marker_light.light_energy = 0.8
	marker_light.omni_range = 3.2
	marker.add_child(marker_light)
	_update_marker()


func _ground(x: float, z: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -60, z), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else 0.0


func _build_sunbeam(spec: Dictionary) -> void:
	var at := AdventureContent.vec(spec.at)
	at.y = _ground(at.x, at.z) + 1.25
	var node := Node3D.new()
	add_child(node)
	node.position = at
	var gold := Scenery.material(Color("#ffd672"), 1.15)
	var cream := Scenery.material(Color("#fff0bf"), 0.72)
	var core := Scenery.orb(node, 0.27, Vector3.ZERO, gold)
	core.scale.y = 1.25
	var star := PrismMesh.new()
	star.size = Vector3(0.62, 0.82, 0.20)
	Scenery.place(node, star, Vector3.ZERO, cream).rotation.z = PI
	Scenery.ring(node, 0.43, 0.035, Vector3.ZERO, cream).rotation.z = PI * 0.5
	var veil := gold.duplicate() as StandardMaterial3D
	veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	veil.albedo_color.a = 0.13
	var column := Scenery.column(node, 0.23, 8.0, Vector3(0, 3.8, 0), veil)
	column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var target := ZapTarget.new(Vector3(2.7, 2.9, 2.7))
	add_child(target)
	target.global_position = at
	target.zapped.connect(collect.bind(spec.id))
	node.set_meta("target", target)
	var motes := CPUParticles3D.new()
	motes.amount = 18
	motes.lifetime = 1.3
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	motes.emission_sphere_radius = 0.32
	motes.direction = Vector3.UP
	motes.spread = 70.0
	motes.initial_velocity_min = 0.12
	motes.initial_velocity_max = 0.48
	motes.gravity = Vector3(0, 0.18, 0)
	motes.scale_amount_min = 0.35
	motes.scale_amount_max = 0.9
	motes.color = Color("#ffe9a8")
	var mote := SphereMesh.new()
	mote.radius = 0.035
	mote.height = 0.07
	mote.material = Scenery.material(Color("#fff2b4"), 1.5)
	motes.mesh = mote
	node.add_child(motes)
	beams[spec.id] = node


func _build_starling() -> void:
	var opening: Dictionary = catalog.zones["meadow"].get("opening", {})
	var data: Dictionary = opening.get("starling", {})
	if data.is_empty() or save.discoveries.has(data.id):
		return
	var at := AdventureContent.vec(data.at)
	at.y = _ground(at.x, at.z) + 1.15
	starling = Node3D.new()
	add_child(starling)
	starling.position = at
	var blue := Scenery.material(Color("#7598d7"), 0.18)
	var pale := Scenery.material(Color("#c8ddff"), 0.28)
	var gold := Scenery.material(Color("#ffcf75"), 0.55)
	var dark := Scenery.material(Color("#31364f"))
	Scenery.orb(starling, 0.24, Vector3.ZERO, blue).scale = Vector3(1.0, 1.15, 1.25)
	Scenery.orb(starling, 0.19, Vector3(0, 0.25, 0.12), pale)
	Scenery.orb(starling, 0.055, Vector3(-0.09, 0.28, 0.27), dark)
	Scenery.orb(starling, 0.055, Vector3(0.09, 0.28, 0.27), dark)
	var beak := PrismMesh.new()
	beak.size = Vector3(0.12, 0.10, 0.22)
	var beak_mesh := Scenery.place(starling, beak, Vector3(0, 0.20, 0.34), gold)
	beak_mesh.rotation_degrees.z = PI
	for side in [-1.0, 1.0]:
		var wing := Scenery.orb(starling, 0.19, Vector3(0.23 * side, 0.04, 0.0), blue)
		wing.scale = Vector3(0.25, 0.72, 1.1)
		wing.rotation_degrees.z = 26.0 * side
	Scenery.column(starling, 0.025, 0.34, Vector3(0, -0.18, -0.20), gold, 5).rotation_degrees.x = -18.0
	var bush := Scenery.orb(starling, 0.72, Vector3(0, -0.12, -0.35), Scenery.material(Color("#668b62"), 0.0))
	bush.scale = Vector3(1.2, 0.82, 1.0)
	var sparkle := OmniLight3D.new()
	sparkle.light_color = Color("#a9c8ff")
	sparkle.light_energy = 0.38
	sparkle.omni_range = 2.5
	starling.add_child(sparkle)


func collect(id: String) -> void:
	if save.discoveries.has(id):
		return
	save.discoveries[id] = true
	save.write()
	if is_instance_valid(sound):
		sound.effect("coin")
	var node: Node3D = beams.get(id)
	if is_instance_valid(node):
		var target: Node3D = node.get_meta("target")
		if is_instance_valid(target):
			target.queue_free()
		node.queue_free()
		beams.erase(id)
	_burst(global_position if not is_instance_valid(node) else node.global_position)
	found.emit(id, line_for(id))
	if not finished and save.sunbeam_count() >= total:
		finished = true
		marker.hide()
		completed.emit()
	_update_marker()


func _burst(at: Vector3) -> void:
	var burst := CPUParticles3D.new()
	burst.amount = 24
	burst.lifetime = 1.1
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.local_coords = false
	burst.direction = Vector3.UP
	burst.spread = 65.0
	burst.initial_velocity_min = 1.0
	burst.initial_velocity_max = 2.8
	burst.gravity = Vector3(0, -2.0, 0)
	burst.scale_amount_min = 0.35
	burst.scale_amount_max = 0.9
	burst.color = Color("#ffe5a2")
	var spark := SphereMesh.new()
	spark.radius = 0.045
	spark.height = 0.09
	spark.radial_segments = 5
	spark.rings = 3
	spark.material = Scenery.material(Color("#fff1b8"), 1.6)
	burst.mesh = spark
	add_child(burst)
	burst.global_position = at
	burst.emitting = true
	burst.finished.connect(burst.queue_free)


func line_for(id: String) -> Array:
	var opening: Dictionary = catalog.zones["meadow"].get("opening", {})
	match id:
		"meadow-sunbeam-mossy":
			return opening.get("one", [])
		"meadow-sunbeam-trail":
			return opening.get("two", [])
		"meadow-sunbeam-root":
			return opening.get("three", [])
		_:
			var data: Dictionary = opening.get("starling", {})
			return data.get("found", [])


func intro_line() -> Array:
	var opening: Dictionary = catalog.zones["meadow"].get("opening", {})
	return opening.get("intro", [])


func guide_line() -> Array:
	var opening: Dictionary = catalog.zones["meadow"].get("opening", {})
	if save.sunbeam_count() == 0:
		return opening.get("mossy", opening.get("intro", []))
	var count := save.sunbeam_count()
	if count == 1:
		return opening.get("two", opening.get("one", []))
	if count == 2:
		return opening.get("three", opening.get("two", []))
	return opening.get("grove", opening.get("return", []))


func current_position() -> Vector3:
	for spec: Dictionary in specs:
		if save.discoveries.has(spec.id):
			continue
		var node: Node3D = beams.get(spec.id)
		if is_instance_valid(node):
			return node.global_position
		return AdventureContent.vec(spec.at)
	return Vector3(0, 0, 4)


func _update_marker() -> void:
	if not is_instance_valid(marker):
		return
	var at := current_position()
	marker.visible = not finished and not save.opening_ready()
	marker.global_position = at + Vector3.UP * 3.15


func tick(delta: float) -> void:
	time += delta
	if is_instance_valid(marker):
		marker.rotation.y += delta * 1.4
		marker.position.y = (current_position().y + 3.15) + sin(time * 2.8) * 0.18
	for key: String in beams:
		var node: Node3D = beams[key]
		if not is_instance_valid(node):
			continue
		node.rotation.y += delta * 0.8
		node.position.y = AdventureContent.vec(_spec(key).at).y + _ground(node.position.x, node.position.z) + 1.25 + sin(time * 2.2 + float(key.length())) * 0.16
		for child in node.get_children():
			if child is CPUParticles3D:
				child.emitting = true
	if is_instance_valid(player):
		for spec: Dictionary in specs:
			if save.discoveries.has(spec.id) or spec.get("kind", "") == "mossy":
				continue
			var node: Node3D = beams.get(spec.id)
			if is_instance_valid(node) and player.global_position.distance_to(node.global_position) < 1.8:
				collect(spec.id)
				break
		if is_instance_valid(starling) and not starling_taken and player.global_position.distance_to(starling.global_position) < 2.3:
			starling_taken = true
			save.discoveries[catalog.zones["meadow"].opening.starling.id] = true
			save.write()
			if is_instance_valid(sound):
				sound.effect("coin")
			starling_found.emit()
			_fly_starling()


func _spec(id: String) -> Dictionary:
	for spec: Dictionary in specs:
		if spec.id == id:
			return spec
	return {}


func _fly_starling() -> void:
	if not is_instance_valid(starling):
		return
	var home := Vector3(0, 5.4, 4.2)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(starling, "global_position", home, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(starling, "scale", Vector3(0.85, 0.85, 0.85), 2.4)
	tween.chain().tween_callback(func() -> void:
		if is_instance_valid(starling):
			starling.rotation.y = 0.0
	)
