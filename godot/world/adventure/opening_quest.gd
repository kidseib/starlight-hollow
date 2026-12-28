class_name OpeningQuest
extends Node3D

signal found(id: String, line: Array)
signal completed
signal starling_found
signal rescue_cleared
signal rescue_hint
signal spark_hint

var catalog: AdventureContent
var save: AdventureSave
var player: Explorer
var sound: AdventureSound
var beams: Dictionary = {}
var burst: CPUParticles3D
var specs: Array = []
var total := 3
var marker: Node3D
var marker_light: OmniLight3D
## 579: the golden beam and ground ring at the opening vines (see
## `_build_vines_beacon`); null when the first sunbeam is already in the save.
var vines_beacon: Node3D
var starling: Node3D
# 508: the ground ring that shows the tickle reach while the Leafwhisk is out.
var range_ring: MeshInstance3D
var starling_taken := false
var spark_sapling: Node3D
var spark: Node3D
var spark_target: ZapTarget
var spark_data: Dictionary = {}
var spark_hinted := false
var spark_released := false
var tangles: Array[Node3D] = []
var rescue_ready := false
var rescue_warned := false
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
	_build_rescue()
	_build_starling()
	_build_spark()
	_build_burst()
	marker = Node3D.new()
	add_child(marker)
	var star := PrismMesh.new()
	star.size = Vector3(0.48, 0.64, 0.13)
	Scenery.place(marker, star, Vector3.ZERO, Scenery.material(Color("#ffe49a"), 1.7))
	var ring := Scenery.ring(marker, 0.52, 0.04, Vector3.ZERO, Scenery.material(Color("#fff0b5"), 1.0))
	ring.rotation_degrees.x = 90.0
	# 495: a soft veil shaft under the floating marker, so the next sunbeam
	# reads as a light column from the load-in spot and not only a small gem.
	var veil := Scenery.material(Color("#ffe6a6"), 1.06)
	veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	veil.albedo_color.a = 0.095
	var shaft := Scenery.column(marker, 0.22, 3.05, Vector3(0, -1.55, 0), veil)
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo := Scenery.orb(marker, 0.58, Vector3.ZERO, veil)
	halo.scale = Vector3(1.0, 1.35, 1.0)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker_light = OmniLight3D.new()
	marker_light.light_color = Color("#ffd77e")
	marker_light.light_energy = 1.0
	marker_light.omni_range = 3.8
	marker.add_child(marker_light)
	_build_vines_beacon()
	_update_marker()


## 579: a tall soft golden beam over the vine knot, plus a ground ring at its
## foot, so a fresh player can see the first task from the spawn across the hub
## (the floating marker is a small prism 7.8 m up and read as 1-2 px from
## there). Same warm gold, soft see-through shaft and glow as the sunbeam
## marker and the veil shafts. Built only while the first sunbeam is not in the
## save; hidden the moment the vines are free (the rescue clears) or the
## first sunbeam is taken, so nothing stays lit after the opening step.
func _build_vines_beacon() -> void:
	if save.discoveries.has("meadow-sunbeam-mossy"):
		return
	var spec := _spec("meadow-sunbeam-mossy")
	if spec.is_empty():
		return
	vines_beacon = Node3D.new()
	vines_beacon.name = "VinesBeacon"
	add_child(vines_beacon)
	var at := _beam_point(spec)
	vines_beacon.global_position = Vector3(at.x, _ground(at.x, at.z), at.z)
	var outer := Scenery.material(Color("#ffe6a6"), 1.05)
	outer.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outer.albedo_color.a = 0.15
	var shaft := Scenery.column(vines_beacon, 0.62, 15.0, Vector3(0, 7.5, 0), outer, 12)
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var core_mat := Scenery.material(Color("#fff4c8"), 1.25)
	core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core_mat.albedo_color.a = 0.30
	var core := Scenery.column(vines_beacon, 0.15, 15.0, Vector3(0, 7.5, 0), core_mat, 10)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring_mat := Scenery.material(Color("#fff0b5"), 1.35)
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.albedo_color.a = 0.80
	var ring := Scenery.ring(vines_beacon, 1.75, 0.10, Vector3(0, 0.09, 0), ring_mat)
	ring.name = "VinesRing"
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.name = "VinesLight"
	light.light_color = Color("#ffd77e")
	light.light_energy = 1.1
	light.omni_range = 5.5
	light.position = Vector3(0, 1.3, 0)
	vines_beacon.add_child(light)
	_update_vines_beacon()


func _update_vines_beacon() -> void:
	if not is_instance_valid(vines_beacon):
		return
	vines_beacon.visible = _current_id() == "meadow-sunbeam-mossy" and not rescue_ready \
			and not finished and not save.opening_ready()


## The terrain height under a point, and only the terrain. The first hit can be
## the Star Tree's collider under the bud at (0, 4), which put it 10 m above the
## tree; `GroundProbe` skips all but ground.
func _ground(x: float, z: float) -> float:
	return GroundProbe.height(self, x, z)


func _height(spec: Dictionary) -> float:
	if spec.get("kind", "") == "bud":
		# The root bud's rise is explicit so it never borrows a collider's height
		# again. The Star Tree's crown is about 10 m tall: at 6.2 m the bud's own
		# pixel read as leaves, so 16.2 m keeps it above the crown, where its line
		# ("look up and zap the golden bud") reads. 16.2 + ground is where it stood.
		return float(spec.get("rise", 6.2))
	if spec.get("jump", false):
		return float(spec.get("rise", 2.85))
	return 1.25


func _beam_point(spec: Dictionary) -> Vector3:
	var at := AdventureContent.vec(spec.at)
	at.y = _ground(at.x, at.z) + _height(spec)
	return at


func _build_sunbeam(spec: Dictionary) -> void:
	var at := _beam_point(spec)
	var node := Node3D.new()
	add_child(node)
	node.position = at
	node.set_meta("base", at)
	var kind: String = spec.get("kind", "wisp")
	var gold := Scenery.material(Color("#ffd672"), 1.25)
	var cream := Scenery.material(Color("#fff0bf"), 0.95)
	if kind == "mossy":
		Scenery.orb(node, 0.20, Vector3.ZERO, gold).scale.y = 1.3
		Scenery.ring(node, 0.44, 0.03, Vector3(0, -0.15, 0), cream).rotation_degrees.x = 90.0
		# 495: a soft column of light from the beam up to the floating marker,
		# so the first sunbeam is findable from the load-in behind the hub signs.
		var first_veil := gold.duplicate() as StandardMaterial3D
		first_veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		first_veil.albedo_color.a = 0.11
		var first_shaft := Scenery.column(node, 0.20, 7.6, Vector3(0, 3.8, 0), first_veil)
		first_shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var light := OmniLight3D.new()
		light.light_color = Color("#ffd77e")
		light.light_energy = 0.55
		light.omni_range = 3.0
		node.add_child(light)
	else:
		var core := Scenery.orb(node, 0.30, Vector3.ZERO, gold)
		core.scale.y = 1.3
		var star := PrismMesh.new()
		star.size = Vector3(0.72, 0.94, 0.22)
		Scenery.place(node, star, Vector3.ZERO, cream).rotation.z = PI
		Scenery.ring(node, 0.50, 0.04, Vector3.ZERO, cream).rotation.z = PI * 0.5
		var veil := gold.duplicate() as StandardMaterial3D
		veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		veil.albedo_color.a = 0.045
		var column := Scenery.column(node, 0.16, 5.0, Vector3(0, 2.4, 0), veil)
		column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var light := OmniLight3D.new()
		light.light_color = Color("#ffd77e")
		light.light_energy = 0.75
		light.omni_range = 4.0
		node.add_child(light)
		if kind == "bud":
			for i in 6:
				var angle := TAU * i / 6.0
				var petal := Scenery.orb(node, 0.16, Vector3(cos(angle) * 0.34, 0.0, sin(angle) * 0.34), cream)
				petal.scale = Vector3(1.0, 0.35, 0.75)
	if kind != "mossy" and not spec.get("jump", false):
		var target := ZapTarget.new(Vector3(3.4, 3.4, 3.4))
		add_child(target)
		target.global_position = at
		target.zapped.connect(collect.bind(spec.id))
		node.set_meta("target", target)
	var motes := CPUParticles3D.new()
	motes.amount = 24
	motes.lifetime = 1.5
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	motes.emission_sphere_radius = 0.42
	motes.direction = Vector3.UP
	motes.spread = 75.0
	motes.initial_velocity_min = 0.12
	motes.initial_velocity_max = 0.55
	motes.gravity = Vector3(0, 0.12, 0)
	motes.scale_amount_min = 0.35
	motes.scale_amount_max = 1.0
	motes.color = Color("#ffe9a8")
	var mote := SphereMesh.new()
	mote.radius = 0.04
	mote.height = 0.08
	# 481: a 3 cm mote does not need the 4,224-triangle default sphere; every
	# other mote in the game uses this 40-triangle form.
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#fff2b4"), 1.8)
	motes.mesh = mote
	node.add_child(motes)
	if spec.get("jump", false):
		_build_jump_ring(at)
		_build_jump_approach(at)
	beams[spec.id] = node


func _build_jump_ring(at: Vector3) -> void:
	var ring := Node3D.new()
	add_child(ring)
	ring.position = Vector3(at.x, _ground(at.x, at.z) + 0.12, at.z)
	var gold := Scenery.material(Color("#ffe29a"), 0.8)
	Scenery.ring(ring, 0.82, 0.06, Vector3.ZERO, gold).rotation_degrees.x = 90.0
	var line := Scenery.column(ring, 0.025, at.y - ring.position.y, Vector3(0, (at.y - ring.position.y) * 0.5, 0), gold)
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_jump_approach(at: Vector3) -> void:
	var path := Node3D.new()
	add_child(path)
	var sandstone := Scenery.material(Color("#c9a881"))
	var grass := Scenery.material(Color("#719965"))
	# Flat paired footsteps lead to the clearing while leaving a broad
	# approach for a child who steers outside the painted route.
	for i in 5:
		var x := at.x - 0.6 + sin(i * 0.9) * 0.35
		var z := at.z + 1.5 + i * 1.05
		var point := Vector3(x, _ground(x, z) + 0.045, z)
		var slab := Scenery.column(path, 0.43, 0.085, point, sandstone, 9)
		slab.scale.z = 0.71
		slab.rotation.y = i * 0.6
	for side in [-1.0, 1.0]:
		var x: float = at.x + side * 1.36
		var z := at.z + 0.84
		var cairn := Vector3(x, _ground(x, z), z)
		Scenery.orb(path, 0.41, cairn + Vector3.UP * 0.19, sandstone).scale = Vector3(0.9, 0.56, 0.78)
		Scenery.orb(path, 0.29, cairn + Vector3.UP * 0.41, grass).scale.y = 0.49


func _build_rescue() -> void:
	var mossy := _spec("meadow-sunbeam-mossy")
	if mossy.is_empty() or save.discoveries.has(mossy.id):
		rescue_ready = true
		return
	var at := _beam_point(mossy)
	var offsets := [Vector3(-1.7, 0.1, 0.3), Vector3(1.5, 0.05, 1.15), Vector3(0.25, 0.0, -1.55)]
	for i in offsets.size():
		var tangle := Node3D.new()
		add_child(tangle)
		tangle.position = at + offsets[i]
		tangle.set_meta("base", tangle.position)
		tangle.set_meta("progress", 0.0)
		var vine := Scenery.material(Color("#557c56"), 0.02)
		var leaf := Scenery.material(Color("#84b967"), 0.04)
		var stem := Scenery.column(tangle, 0.075, 1.0, Vector3(0, 0.48, 0), vine, 7)
		stem.rotation_degrees.z = 18.0 * (i - 1)
		for j in 4:
			var angle := TAU * j / 4.0 + i
			var leaf_mesh := Scenery.orb(tangle, 0.20, Vector3(cos(angle) * 0.24, 0.35 + j * 0.16, sin(angle) * 0.24), leaf)
			leaf_mesh.scale = Vector3(1.0, 0.38, 0.7)
		var glow := OmniLight3D.new()
		glow.light_color = Color("#b6e58b")
		glow.light_energy = 0.3
		glow.omni_range = 2.2
		tangle.add_child(glow)
		tangles.append(tangle)
	# 508: the reach, drawn on the ground under the child while the Leafwhisk is
	# out. One rule: with the Leafwhisk out, a child inside this ring tickles the
	# nearest vine free; no click. 5.7 m on the ground matches the 5.8 m camera
	# reach used by _rescue_tick.
	var range_mat := Scenery.material(Color("#d9f2a8"), 0.9)
	range_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	range_mat.albedo_color.a = 0.55
	range_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	range_ring = Scenery.ring(self, 5.0, 0.09, Vector3.ZERO, range_mat)
	range_ring.name = "VineRangeRing"
	range_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	range_ring.visible = false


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
	var blue := Scenery.material(Color("#7598d7"), 0.22)
	var pale := Scenery.material(Color("#c8ddff"), 0.32)
	var gold := Scenery.material(Color("#ffcf75"), 0.6)
	var dark := Scenery.material(Color("#31364f"))
	Scenery.orb(starling, 0.24, Vector3.ZERO, blue).scale = Vector3(1.0, 1.15, 1.25)
	Scenery.orb(starling, 0.19, Vector3(0, 0.25, 0.12), pale)
	Scenery.orb(starling, 0.055, Vector3(-0.09, 0.28, 0.27), dark)
	Scenery.orb(starling, 0.055, Vector3(0.09, 0.28, 0.27), dark)
	var beak := PrismMesh.new()
	beak.size = Vector3(0.12, 0.10, 0.22)
	Scenery.place(starling, beak, Vector3(0, 0.20, 0.34), gold).rotation_degrees.z = PI
	for side in [-1.0, 1.0]:
		var wing := Scenery.orb(starling, 0.19, Vector3(0.23 * side, 0.04, 0.0), blue)
		wing.scale = Vector3(0.25, 0.72, 1.1)
		wing.rotation_degrees.z = 26.0 * side
	Scenery.column(starling, 0.025, 0.34, Vector3(0, -0.18, -0.20), gold, 5).rotation_degrees.x = -18.0
	Scenery.orb(starling, 0.72, Vector3(0, -0.12, -0.35), Scenery.material(Color("#668b62"))).scale = Vector3(1.2, 0.82, 1.0)
	var sparkle := OmniLight3D.new()
	sparkle.light_color = Color("#a9c8ff")
	sparkle.light_energy = 0.55
	sparkle.omni_range = 3.0
	starling.add_child(sparkle)


func _build_spark() -> void:
	var data: Dictionary = catalog.zones["meadow"].get("opening", {}).get("spark", {})
	if data.is_empty():
		return
	spark_data = data
	var at := AdventureContent.vec(data.at)
	at.y = _ground(at.x, at.z)
	spark_sapling = Node3D.new()
	spark_sapling.name = "FirstSparkSapling"
	add_child(spark_sapling)
	spark_sapling.position = at
	var bark := Scenery.material(Color("#7f6042"))
	var leaf := Scenery.material(Color("#86ad63"), 0.02)
	var young := Scenery.material(Color("#a9cd7c"), 0.04)
	var trunk := Scenery.column(spark_sapling, 0.10, 3.2, Vector3(0, 1.6, 0), bark, 7)
	trunk.rotation_degrees.z = 5.0
	var body := StaticBody3D.new()
	body.name = "TrunkBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.20
	shape.height = 3.2
	collider.shape = shape
	collider.position.y = 1.6
	body.add_child(collider)
	spark_sapling.add_child(body)
	var branch := Scenery.column(spark_sapling, 0.055, 1.2, Vector3(0.32, 2.72, 0.08), bark, 6)
	branch.rotation_degrees.z = -48.0
	branch.rotation_degrees.y = 24.0
	var twig := Scenery.column(spark_sapling, 0.04, 0.72, Vector3(-0.10, 3.48, 0.0), bark, 5)
	twig.rotation_degrees.z = 16.0
	Scenery.orb(spark_sapling, 0.58, Vector3(-0.16, 3.08, 0.0), leaf).scale = Vector3(1.2, 0.72, 1.0)
	Scenery.orb(spark_sapling, 0.44, Vector3(0.52, 2.96, 0.12), young).scale = Vector3(1.05, 0.66, 0.9)
	Scenery.orb(spark_sapling, 0.34, Vector3(0.12, 3.42, -0.16), young)
	Scenery.orb(spark_sapling, 0.36, Vector3(-0.48, 3.24, 0.02), young).scale = Vector3(0.9, 0.6, 0.9)
	Scenery.orb(spark_sapling, 0.30, Vector3(0.46, 3.34, -0.02), leaf)
	var base := Scenery.ring(spark_sapling, 0.62, 0.03, Vector3(0, 0.04, 0), leaf)
	base.rotation_degrees.x = 90.0
	if save.discoveries.has(String(data.id)):
		return
	spark = Node3D.new()
	spark.name = "FirstSpark"
	add_child(spark)
	spark.position = at + Vector3(0.0, 3.55, 0.42)
	spark.set_meta("base", spark.position)
	var gold := Scenery.material(Color("#ffd66e"), 1.35)
	var cream := Scenery.material(Color("#fff0bf"), 0.95)
	var core := Scenery.orb(spark, 0.32, Vector3.ZERO, gold)
	core.scale.y = 1.2
	for i in 2:
		var star := PrismMesh.new()
		star.size = Vector3(0.88, 1.02, 0.12)
		var face := Scenery.place(spark, star, Vector3.ZERO, cream)
		face.rotation_degrees.z = 18.0
		face.rotation_degrees.y = 90.0 * i
	var halo := Scenery.ring(spark, 0.62, 0.03, Vector3.ZERO, cream)
	halo.rotation_degrees.x = 90.0
	var light := OmniLight3D.new()
	light.light_color = Color("#ffd98a")
	light.light_energy = 1.05
	light.omni_range = 4.6
	spark.add_child(light)
	var motes := CPUParticles3D.new()
	motes.amount = 18
	motes.lifetime = 1.3
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	motes.emission_sphere_radius = 0.26
	motes.direction = Vector3.UP
	motes.spread = 70.0
	motes.initial_velocity_min = 0.10
	motes.initial_velocity_max = 0.38
	motes.gravity = Vector3(0, 0.10, 0)
	motes.scale_amount_min = 0.3
	motes.scale_amount_max = 0.8
	motes.color = Color("#ffe9a8")
	var mote := SphereMesh.new()
	mote.radius = 0.032
	mote.height = 0.064
	# 481: 40-triangle mote, as every other mote in the game.
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#fff2b4"), 1.8)
	motes.mesh = mote
	spark.add_child(motes)
	spark_target = ZapTarget.new(Vector3(1.5, 1.7, 1.5))
	add_child(spark_target)
	spark_target.global_position = spark.global_position
	spark_target.zapped.connect(_collect_spark)


func _tick_spark(delta: float) -> void:
	if spark_released:
		return
	if is_instance_valid(spark):
		spark.rotation.y += delta * 1.2
		var base: Vector3 = spark.get_meta("base", spark.position)
		spark.position.y = base.y + sin(time * 2.0) * 0.12
	if spark_hinted or not is_instance_valid(spark_sapling) or not is_instance_valid(player):
		return
	if save.discoveries.has(String(spark_data.get("id", ""))):
		return
	if player.global_position.distance_to(spark_sapling.global_position) < 6.5:
		spark_hinted = true
		spark_hint.emit()


func spark_hint_line() -> Array:
	return spark_data.get("hint", [])


func _collect_spark() -> void:
	var id := String(spark_data.get("id", ""))
	if id.is_empty() or save.discoveries.has(id):
		return
	save.discoveries[id] = true
	save.write()
	if is_instance_valid(sound):
		sound.effect("coin")
	var at := spark.global_position if is_instance_valid(spark) else spark_sapling.global_position + Vector3.UP * 4.2
	spark_released = true
	_burst(at)
	if is_instance_valid(spark_target):
		spark_target.queue_free()
	if is_instance_valid(spark):
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(spark, "global_position", Vector3(0, 7.2, 0), 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(spark, "scale", Vector3(0.35, 0.35, 0.35), 1.5)
		tween.chain().tween_callback(spark.queue_free)
	found.emit(id, spark_data.get("found", []))


func collect(id: String) -> void:
	if save.discoveries.has(id):
		return
	if id == "meadow-sunbeam-mossy" and not rescue_ready:
		rescue_hint.emit()
		return
	save.discoveries[id] = true
	save.write()
	if is_instance_valid(sound):
		sound.effect("coin")
	var node: Node3D = beams.get(id)
	var at := global_position
	if is_instance_valid(node):
		at = node.global_position
		if node.has_meta("target"):
			var target: Node3D = node.get_meta("target")
			if is_instance_valid(target):
				target.queue_free()
		node.queue_free()
		beams.erase(id)
	_burst(at)
	found.emit(id, line_for(id))
	if not finished and save.sunbeam_count() >= total:
		finished = true
		marker.hide()
		completed.emit()
	_update_marker()


func _build_burst() -> void:
	burst = CPUParticles3D.new()
	burst.name = "SunbeamBurst"
	burst.amount = 34
	burst.lifetime = 1.2
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.local_coords = false
	burst.direction = Vector3.UP
	burst.spread = 70.0
	burst.initial_velocity_min = 1.2
	burst.initial_velocity_max = 3.2
	burst.gravity = Vector3(0, -2.0, 0)
	burst.scale_amount_min = 0.35
	burst.scale_amount_max = 0.9
	burst.color = Color("#ffe5a2")
	var spark := SphereMesh.new()
	spark.radius = 0.05
	spark.height = 0.10
	spark.radial_segments = 5
	spark.rings = 3
	spark.material = Scenery.material(Color("#fff1b8"), 1.9)
	burst.mesh = spark
	add_child(burst)
	burst.emitting = false


func warm_visuals(at: Vector3) -> void:
	if not is_instance_valid(burst):
		return
	burst.visible = true
	burst.global_position = at
	burst.restart()
	burst.emitting = true


func warm_stop() -> void:
	if is_instance_valid(burst):
		burst.emitting = false
		burst.visible = false


func _burst(at: Vector3) -> void:
	if not is_instance_valid(burst):
		_build_burst()
	burst.visible = true
	burst.global_position = at
	burst.restart()
	burst.emitting = true


func line_for(id: String) -> Array:
	var opening: Dictionary = catalog.zones["meadow"].get("opening", {})
	match id:
		"meadow-sunbeam-mossy": return opening.get("one", [])
		"meadow-sunbeam-trail": return opening.get("two", [])
		"meadow-sunbeam-root": return opening.get("three", [])
		_: return opening.get("starling", {}).get("found", [])


func intro_line() -> Array:
	return catalog.zones["meadow"].get("opening", {}).get("intro", [])


func guide_line() -> Array:
	var opening: Dictionary = catalog.zones["meadow"].get("opening", {})
	var count := save.sunbeam_count()
	if count == 0:
		return opening.get("mossy" if rescue_ready else "rescue", opening.get("intro", []))
	if count == 1:
		return opening.get("jump", opening.get("two", []))
	if count == 2:
		return opening.get("bud", opening.get("three", []))
	return opening.get("grove", opening.get("return", []))


func objective_text() -> String:
	var count := save.sunbeam_count()
	if count == 0:
		return "Zap Mossy Puff" if rescue_ready else "Tickle the vines with the Leafwhisk"
	if count == 1:
		return "Jump into the floating sunbeam"
	if count == 2:
		return "Look up • zap the golden bud"
	return "The first branch is awake! Find the Grove Arch"


## 495: the hub guide's plain-language lines. The old objective_text() above
## stays for the adventure card and older probes.
func guide_objective() -> String:
	var count := save.sunbeam_count()
	if count == 0:
		return "Zap Mossy Puff to wake the sunbeam" if rescue_ready else "Free Mossy Puff from the sleepy vines"
	if count == 1:
		return "Catch the floating sunbeam"
	if count == 2:
		return "Look up and zap the golden bud"
	return "The lands are open! Follow an arch"


func guide_step_text() -> String:
	return "☀ %d of %d sunbeams lit" % [save.sunbeam_count(), total]


func guide_prompt() -> String:
	var count := save.sunbeam_count()
	if count == 0:
		if rescue_ready:
			return "WASD Move • Mouse Look • Click: zap Mossy"
		# 508: one rule, said plainly. Q brings out the Leafwhisk; standing inside
		# the shown ring tickles the nearest vine free, with no click.
		return "WASD Move • Mouse Look • Q: tickle the vines"
	if count == 1:
		return "WASD Move • Mouse Look • Space: jump"
	if count == 2:
		return "WASD Move • Mouse Look • Click: zap the golden bud"
	return "Walk through the Grove arch"


## 636: the one-time controls line now tells step 0's real action (Q on the
## vines), not the old "click to fire at the sunbeam". The HUD's _device_words
## turns WASD, Mouse and Q: into the pad or touch words; it is HUD text, not a
## voiced clip.
func guide_intro_line() -> String:
	return "Move with WASD, look with the mouse, and Q: tickle the vines!"


func lands_open_line() -> String:
	return "The lands are open! Follow an arch to a new land."


## 512: optional live target for the current step. The first sunbeam's target
## is the empty rise point at the vines; once Mossy Puff is free the step asks
## for him at his home, so the meadow sets this to return his position and the
## guide arrow and marker follow him instead of pointing at the vines.
var guide_live_target := Callable()


func _live_point() -> Vector3:
	if guide_live_target.is_valid():
		var point: Vector3 = guide_live_target.call()
		if point.is_finite():
			return point
	return Vector3.INF


func current_position() -> Vector3:
	for spec: Dictionary in specs:
		if save.discoveries.has(spec.id):
			continue
		if spec.id == "meadow-sunbeam-mossy":
			var live := _live_point()
			if live.is_finite():
				return live
		var node: Node3D = beams.get(spec.id)
		if is_instance_valid(node):
			return node.global_position
		return _beam_point(spec)
	return Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)


func _marker_lift() -> float:
	# 495: the first (mossy) beam is raised high enough to clear the hub signs
	# at load-in; the floating trail beam keeps its close marker.
	if _current_id() == "meadow-sunbeam-mossy":
		# 512: over Mossy himself the marker floats just above his head.
		return 2.4 if _live_point().is_finite() else 7.8
	return 1.0 if _current_jump() else 3.15


func _update_marker() -> void:
	_update_vines_beacon()
	if not is_instance_valid(marker):
		return
	var at := current_position()
	marker.visible = not finished and not save.opening_ready()
	marker.global_position = at + Vector3.UP * _marker_lift()


func _current_jump() -> bool:
	return _spec(_current_id()).get("jump", false)


func _current_id() -> String:
	for spec: Dictionary in specs:
		if not save.discoveries.has(spec.id):
			return spec.id
	return ""


func tick(delta: float) -> void:
	time += delta
	if is_instance_valid(marker):
		marker.rotation.y += delta * 1.6
		# 512: follow the live target in x and z too, so the marker walks with
		# Mossy Puff to his home instead of staying over the vines.
		var at := current_position()
		marker.position = Vector3(at.x, at.y + _marker_lift() + sin(time * 2.8) * 0.20, at.z)
	if is_instance_valid(vines_beacon) and vines_beacon.visible:
		var light := vines_beacon.get_node_or_null("VinesLight") as OmniLight3D
		if light != null:
			light.light_energy = 0.95 + 0.30 * sin(time * 2.6)
		var vines_ring := vines_beacon.get_node_or_null("VinesRing") as Node3D
		if vines_ring != null:
			var pulse := 1.0 + 0.05 * sin(time * 2.2)
			vines_ring.scale = Vector3(pulse, 1.0, pulse)
	for key: String in beams:
		var node: Node3D = beams[key]
		if not is_instance_valid(node):
			continue
		var base: Vector3 = node.get_meta("base", node.position)
		node.rotation.y += delta * 0.8
		node.position.y = base.y + sin(time * 2.2 + float(key.length())) * 0.16
		for child in node.get_children():
			if child is CPUParticles3D:
				child.emitting = true
	_rescue_tick(delta)
	_tick_spark(delta)
	if is_instance_valid(player):
		for spec: Dictionary in specs:
			if save.discoveries.has(spec.id) or spec.get("kind", "") != "wisp":
				continue
			var node: Node3D = beams.get(spec.id)
			if is_instance_valid(node) and player.global_position.distance_to(node.global_position) < 2.35:
				collect(spec.id)
				break
		if is_instance_valid(starling) and not starling_taken and player.global_position.distance_to(starling.global_position) < 2.4:
			starling_taken = true
			save.discoveries[catalog.zones["meadow"].opening.starling.id] = true
			save.write()
			if is_instance_valid(sound):
				sound.effect("coin")
			starling_found.emit()
			_fly_starling()


func _rescue_tick(delta: float) -> void:
	if is_instance_valid(range_ring):
		range_ring.visible = not rescue_ready and not tangles.is_empty() and is_instance_valid(player) and player.using_whisk
		if range_ring.visible:
			var foot := player.global_position
			range_ring.global_position = Vector3(foot.x, _ground(foot.x, foot.z) + 0.08, foot.z)
	if rescue_ready or tangles.is_empty() or not is_instance_valid(player):
		return
	var near := false
	var best: Node3D = null
	var best_distance := INF
	for tangle in tangles:
		if not is_instance_valid(tangle):
			continue
		# 636: the reach is measured from the child, not from the camera 3.5 m
		# behind them, and it is 5.0 m: standing at the vines tickles all three
		# vines without shuffling. The gold ring is drawn at the same 5.0 m.
		var distance := tangle.global_position.distance_to(player.global_position)
		if distance > 5.0:
			continue
		near = true
		if distance < best_distance:
			best = tangle
			best_distance = distance
	if near and not player.using_whisk and not rescue_warned:
		rescue_warned = true
		rescue_hint.emit()
	for tangle in tangles:
		if not is_instance_valid(tangle):
			continue
		var progress: float = tangle.get_meta("progress", 0.0)
		if tangle == best and player.using_whisk:
			progress = minf(1.0, progress + delta * 1.35)
			var base: Vector3 = tangle.get_meta("base", tangle.position)
			var toward := player.global_position + Vector3.UP * 1.0 - tangle.global_position
			tangle.position = base + toward.normalized() * progress * 0.45
			tangle.scale = Vector3.ONE * lerpf(1.0, 0.55, progress)
		else:
			progress = maxf(0.0, progress - delta * 0.45)
		tangle.set_meta("progress", progress)
		if progress >= 1.0:
			_clear_tangle(tangle)
	if tangles.is_empty():
		rescue_ready = true
		rescue_cleared.emit()
		_update_marker()


func _clear_tangle(tangle: Node3D) -> void:
	tangles.erase(tangle)
	if is_instance_valid(sound):
		sound.effect("rustle")
	_burst(tangle.global_position)
	tangle.queue_free()
	_update_marker()


func _spec(id: String) -> Dictionary:
	for spec: Dictionary in specs:
		if spec.id == id:
			return spec
	return {}


func _fly_starling() -> void:
	if not is_instance_valid(starling):
		return
	var home := Vector3(MeadowWorld.STAR_TREE_X, 5.4, MeadowWorld.STAR_TREE_Z - 1.2)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(starling, "global_position", home, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(starling, "scale", Vector3(0.85, 0.85, 0.85), 2.4)
