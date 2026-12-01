extends Node3D

const GUIDE := preload("res://assets/voice/call-site-3dd02333.wav")
const DESKTOP := preload("res://assets/voice/pip-line-3d7fb4d3.wav")
const TOUCH := preload("res://assets/voice/pip-line-d95988b4.wav")
const MOSSY_FACT := preload("res://assets/voice/creature-intro-44a7651a.wav")
const GUIDE_CAPTION := "Follow Pip to a glowing sign. Listen to the question, then zap the picture or word you choose."
const MOSSY_CAPTION := "This is a Mossy Puff. A Mossy Puff eats sunbeams for breakfast. Munch munch!"

@onready var explorer: Explorer = $Explorer
@onready var station: ShapeStation = $ShapeStation
@onready var hud = $Screen/HUD
@onready var voice: AudioStreamPlayer = $Explorer/Voice
@onready var pip: Node3D = $Pip
@onready var left_wing: Node3D = $Pip/Pip/LeftWing
@onready var right_wing: Node3D = $Pip/Pip/RightWing
@onready var mossy: Node3D = $Mossy
@onready var spawn: Transform3D = explorer.global_transform

var entered := false
var clock := 0.0
var cheer := 0.0
var puff_hop := 0.0


func _ready() -> void:
	_restore_vertex_colors()
	$Meadow.find_child("Walkable", true, false).create_trimesh_collision()
	var tree_block := StaticBody3D.new()
	var trunk := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 1.55
	cylinder.height = 6.0
	trunk.shape = cylinder
	tree_block.add_child(trunk)
	tree_block.position = Vector3(0, 2.0, 4)
	add_child(tree_block)
	_build_trail()
	hud.explorer = explorer
	hud.entered.connect(_enter)
	explorer.pause_requested.connect(_pause)
	explorer.narration_requested.connect(_replay)
	explorer.target_changed.connect(func(target: ZapTarget) -> void: hud.aiming = target != null)
	station.narrated.connect(_speak)
	station.completed.connect(_complete)
	var puff_target := ZapTarget.new(Vector3(2, 1.65, 2))
	mossy.add_child(puff_target)
	puff_target.position.y = 0.68
	puff_target.zapped.connect(func() -> void:
		puff_hop = 1.0
		_speak(MOSSY_FACT, MOSSY_CAPTION)
	)
	pip.position = Vector3(-2.8, 1.0, 26)


func _unhandled_input(event: InputEvent) -> void:
	if not explorer.active and (event.is_action_pressed("start") or (entered and event.is_action_pressed("pause"))):
		_enter()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and explorer.active:
		_pause()


func _enter() -> void:
	explorer.set_active(true)
	hud.hide_menu()
	voice.stream_paused = false
	if entered:
		return
	entered = true
	if explorer.touch_mode:
		_speak(TOUCH, "Move with the thumb pad, drag to look around, and tap the glowing zap button when you see a sign. Tap the speaker by your goal to hear what to do next!")
	elif Input.get_connected_joypads().is_empty():
		_speak(DESKTOP, "Walk with W A S D, look with the mouse, and hop with space. When you see a glowing sign, click to zap it!")
	else:
		_speak(GUIDE, GUIDE_CAPTION)


func _pause() -> void:
	explorer.set_active(false)
	voice.stream_paused = true
	hud.show_menu(true)


func _replay() -> void:
	if station.prompted or explorer.position.distance_to(station.position) < 11.0:
		station.replay()
	else:
		_speak(GUIDE, GUIDE_CAPTION)


func _speak(clip: AudioStream, caption: String) -> void:
	voice.stream = clip
	voice.play()
	hud.say(caption, clip.get_length())


func _complete() -> void:
	hud.complete = true
	cheer = 1.65
	var confetti := GPUParticles3D.new()
	confetti.amount = 28
	confetti.lifetime = 1.2
	confetti.one_shot = true
	confetti.explosiveness = 1.0
	confetti.emitting = false
	var motion := ParticleProcessMaterial.new()
	motion.direction = Vector3.UP
	motion.spread = 52
	motion.initial_velocity_min = 2.0
	motion.initial_velocity_max = 4.3
	motion.gravity = Vector3(0, -4, 0)
	confetti.process_material = motion
	var sparkle := PrismMesh.new()
	sparkle.size = Vector3(0.11, 0.18, 0.08)
	sparkle.material = Scenery.material(Color("#ffe18d"), 0.8)
	confetti.draw_pass_1 = sparkle
	station.add_child(confetti)
	confetti.position.y = 2.2
	confetti.finished.connect(confetti.queue_free)
	confetti.emitting = true


func _physics_process(_delta: float) -> void:
	if not explorer.active:
		return
	if explorer.position.y < -18 or Vector2(explorer.position.x, explorer.position.z).length() > 59:
		explorer.global_transform = spawn
		explorer.camera.rotation.x = -0.02
		explorer.velocity = Vector3.ZERO
	if explorer.position.distance_to(station.position) < 8.8:
		station.approach()


func _process(delta: float) -> void:
	clock += delta
	cheer = maxf(0.0, cheer - delta)
	puff_hop = maxf(0.0, puff_hop - delta * 1.5)
	if explorer.active:
		var offset := explorer.basis * Vector3(-1.12, 1.6 + sin(clock * 4) * 0.15, -2.85)
		pip.position = pip.position.lerp(explorer.position + offset + Vector3.UP * sin(cheer * 3.8) * 0.22, 1.0 - exp(-delta * 5.0))
	pip.look_at(explorer.camera.global_position + Vector3.UP * 0.04)
	left_wing.rotation.z = sin(clock * 24) * 0.62
	right_wing.rotation.z = -left_wing.rotation.z
	mossy.position.y = -0.79 + absf(sin(clock * 2.0)) * 0.06 + sin(PI * puff_hop) * 0.64
	mossy.look_at(Vector3(explorer.position.x, mossy.position.y, explorer.position.z))


func _build_trail() -> void:
	var path := Node3D.new()
	add_child(path)
	var stone := Scenery.material(Color("#d7ad86"))
	var bronze := Scenery.material(Color("#ab6447"))
	var lamp := Scenery.material(Color("#ffdb9e"), 0.75)
	var ray := PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.ZERO, 1)
	# Build the trail after the static terrain has registered in physics.
	await get_tree().physics_frame
	for i in range(1, 16):
		var t := i / 16.0
		var point := Vector3(-13 * t + sin(t * PI) * 1.15, 0, lerpf(30, 21.6, t))
		ray.from = point + Vector3.UP * 3
		ray.to = point - Vector3.UP * 4
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty():
			continue
		point.y = hit.position.y
		var slab := Scenery.column(path, 0.63, 0.09, point + Vector3.UP * 0.021, stone, 7)
		slab.scale.z = 0.78
		slab.rotation.y = i * 0.8
		if i % 4 == 0:
			var side := -1.35 if i % 8 == 0 else 1.35
			var post := point + Vector3(side, 0, -side * 0.5)
			Scenery.column(path, 0.10, 0.76, post + Vector3.UP * 0.36, bronze, 7)
			Scenery.column(path, 0.21, 0.1, post + Vector3.UP * 0.78, bronze, 7)
			Scenery.orb(path, 0.16, post + Vector3.UP * 0.95, lamp)
			Scenery.column(path, 0.21, 0.08, post + Vector3.UP * 1.11, bronze, 7)


func _restore_vertex_colors() -> void:
	# The imported glTF arrays retain the original meadow and flower colors.
	# Some importer versions omit the material flag needed to display them.
	for item: MeshInstance3D in $Meadow.find_children("*", "MeshInstance3D", true, false):
		for index in item.mesh.get_surface_count():
			var surface := item.mesh.surface_get_material(index) as StandardMaterial3D
			if surface and not surface.vertex_color_use_as_albedo and item.mesh.surface_get_format(index) & Mesh.ARRAY_FORMAT_COLOR:
				var colored := surface.duplicate() as StandardMaterial3D
				colored.vertex_color_use_as_albedo = true
				item.set_surface_override_material(index, colored)
