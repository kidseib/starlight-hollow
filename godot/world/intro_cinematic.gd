class_name IntroCinematic
extends Node3D

signal finished

const TITLE_POS := Vector3(0.0, 3.5, 30.0)
const TITLE_LOOK := Vector3(0.0, 3.2, 4.0)
const REVEAL_POS := Vector3(2.2, 2.8, 21.0)
const REVEAL_LOOK := Vector3(0.0, 4.2, 4.0)

var camera: Camera3D
var catalog: AdventureContent
var world: MeadowWorld
var player: Explorer
var hud: Control
var voice: AudioStreamPlayer
var honey: Honey
var playing := false
var finished_once := false
var elapsed := 0.0
var next_line := 0
var lines: Array = []
var tree_glow: OmniLight3D


func setup(content: AdventureContent, meadow_world: MeadowWorld, explorer: Explorer, game_hud: Control, speech: AudioStreamPlayer, guide: Honey) -> void:
	catalog = content
	world = meadow_world
	player = explorer
	hud = game_hud
	voice = speech
	honey = guide
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.near = 0.08
	camera.far = 220.0
	add_child(camera)
	camera.position = TITLE_POS
	camera.look_at(TITLE_LOOK, Vector3.UP)
	lines = content.cinematic
	tree_glow = OmniLight3D.new()
	tree_glow.light_color = Color("#ffd18a")
	tree_glow.light_energy = 0.0
	tree_glow.omni_range = 15.0
	tree_glow.position = Vector3(0, 3.6, 5.2)
	add_child(tree_glow)
	title_shot()


func title_shot() -> void:
	playing = false
	if not is_instance_valid(camera):
		return
	camera.make_current()
	camera.position = TITLE_POS
	camera.look_at(TITLE_LOOK, Vector3.UP)
	tree_glow.light_energy = 0.35
	if is_instance_valid(honey):
		honey.target = null
		honey.set_process(false)
		honey.position = Vector3(3.2, 2.6, 23.5)
		honey.rotation = Vector3.ZERO
		honey.visible = true


func play() -> bool:
	if playing or finished_once or lines.is_empty():
		return false
	playing = true
	elapsed = 0.0
	next_line = 0
	if is_instance_valid(player):
		player.set_active(false)
	if is_instance_valid(hud):
		hud.hide_menu()
		hud.say("", 0.1)
	camera.make_current()
	if is_instance_valid(honey):
		honey.target = null
		honey.set_process(false)
		honey.position = Vector3(4.0, 2.6, 15.5)
		honey.rotation = Vector3.ZERO
		honey.visible = true
	_speak_next()
	return true


func finish() -> void:
	if not playing:
		return
	playing = false
	finished_once = true
	if is_instance_valid(voice):
		voice.stop()
	if is_instance_valid(camera):
		camera.current = false
	if is_instance_valid(honey) and is_instance_valid(player):
		honey.follow(player)
		honey.set_process(true)
	finished.emit()


func _process(delta: float) -> void:
	if not playing:
		return
	elapsed += delta
	var t := clampf(elapsed / 11.5, 0.0, 1.0)
	var eased := smoothstep(0.0, 1.0, t)
	camera.position = TITLE_POS.lerp(REVEAL_POS, eased)
	var look := TITLE_LOOK.lerp(REVEAL_LOOK, eased)
	look.y += sin(elapsed * 0.55) * 0.10
	camera.look_at(look, Vector3.UP)
	tree_glow.light_energy = 0.35 + eased * 1.0
	if is_instance_valid(honey):
		honey.visible = true
		honey.position.y = 2.6 + sin(elapsed * 2.2) * 0.08
	if next_line < lines.size() and elapsed >= [0.35, 4.8, 9.2][next_line]:
		_speak_next()
	if elapsed > 13.4:
		finish()


func _speak_next() -> void:
	if next_line >= lines.size():
		return
	var line: Array = lines[next_line]
	next_line += 1
	if line.is_empty():
		return
	var clip := catalog.clip(line[0])
	if clip and is_instance_valid(voice):
		voice.stream = clip
		voice.play()
		if is_instance_valid(hud):
			hud.say(line[1], clip.get_length())
	elif is_instance_valid(hud):
		hud.say(line[1], 4.5)


func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	if event.is_action_pressed("zap") or event.is_action_pressed("start") or event.is_action_pressed("pause") or (event is InputEventMouseButton and event.pressed):
		finish()
		get_viewport().set_input_as_handled()
