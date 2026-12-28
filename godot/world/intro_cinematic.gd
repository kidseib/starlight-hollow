class_name IntroCinematic
extends Node3D

signal finished

const TITLE_POS := Vector3(0.0, 3.5, 30.0)
const TITLE_LOOK := Vector3(MeadowWorld.STAR_TREE_X, 3.2, MeadowWorld.STAR_TREE_Z)
const REVEAL_POS := Vector3(2.2, 2.8, 21.0)
const REVEAL_LOOK := Vector3(MeadowWorld.STAR_TREE_X, 4.2, MeadowWorld.STAR_TREE_Z)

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
var cold_open: ColdOpen
var timeline: OpeningTimeline
var effects
var cold_open_start := 0.0
var cold_open_started := false
var cold_open_done := false
var finish_at := 0.0
## The ids of the opening lines this run actually spoke, in order. The schedule
## is `lines`; this is the evidence that the beat reached the child (piece 256).
var lines_spoken: Array[String] = []
var snore_time := 0.0
var honey_recoil := 0.0
## The opening's first seconds: black, wind and one star, with Moss speaking
## under it. The cover lifts on its own at `REVEAL_AT`, so the child is standing
## at the Meadow edge with the controls in hand long before the beat is over.
## The cover lifts inside the beat, so the Meadow is visible before the child
## can move; the pre-control beat itself ends at 4.8 s since 176.
const COVER_OPENS := 2.8
const COVER_FADE := 1.4
var cover: CanvasLayer
var shade: ColorRect
var star: Label


func setup(content: AdventureContent, meadow_world: MeadowWorld, explorer: Explorer, game_hud: Control, speech: AudioStreamPlayer, guide: Honey, sound_effects = null, beat: ColdOpen = null) -> void:
	catalog = content
	world = meadow_world
	player = explorer
	hud = game_hud
	voice = speech
	honey = guide
	effects = sound_effects
	timeline = OpeningTimeline.new()
	timeline.setup(content, beat)
	cold_open = timeline.cold_open
	cold_open_start = timeline.cold_open_start
	finish_at = timeline.finish_at
	if is_instance_valid(cold_open):
		cold_open.line_ready.connect(_speak_cold_open)
		cold_open.cue_fired.connect(_cold_open_cue)
		cold_open.finished.connect(func() -> void: cold_open_done = true)
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.near = 0.08
	camera.far = 220.0
	add_child(camera)
	camera.position = TITLE_POS
	camera.look_at(TITLE_LOOK, Vector3.UP)
	lines = timeline.cinematic_lines
	tree_glow = OmniLight3D.new()
	tree_glow.light_color = Color("#ffd18a")
	tree_glow.light_energy = 0.0
	tree_glow.omni_range = 15.0
	tree_glow.position = Vector3(MeadowWorld.STAR_TREE_X, 3.6, MeadowWorld.STAR_TREE_Z - 0.2)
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


## 517: puts the title camera down when Play starts without the cold open, so it
## cannot be the camera the warm-up restores at the handoff to control.
func release_title_camera() -> void:
	if is_instance_valid(camera):
		camera.current = false


func play() -> bool:
	if playing or finished_once or lines.is_empty():
		return false
	playing = true
	elapsed = 0.0
	next_line = 0
	lines_spoken.clear()
	cold_open_started = false
	cold_open_done = false
	snore_time = 0.0
	honey_recoil = 0.0
	if is_instance_valid(player):
		player.set_active(false)
	if is_instance_valid(hud):
		hud.hide_menu()
		hud.hold_captions()
		hud.say("", 0.1)
	camera.make_current()
	if is_instance_valid(honey):
		honey.target = null
		honey.set_process(false)
		honey.position = Vector3(4.0, 2.6, 15.5)
		honey.rotation = Vector3.ZERO
		honey.visible = true
	_build_cover()
	if is_instance_valid(effects):
		effects.wind_on(true)
	_speak_next()
	return true


## Black, one star. Built on the frame play begins, before the first line, and
## freed when the cover has fully lifted; it never blocks input.
func _build_cover() -> void:
	if is_instance_valid(cover):
		cover.queue_free()
	cover = CanvasLayer.new()
	# Under the HUD's own layer, not over it: the first two lines are spoken while
	# this cover is up, and their captions are the text a child reads (176 audit).
	cover.layer = 0
	add_child(cover)
	shade = ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 1.0)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.add_child(shade)
	star = Label.new()
	star.text = "✦"
	# The star needs the display font, exactly as the HUD title does: the default
	# theme font has no `✦` glyph, so the first stills came out pure black.
	var star_font := load("res://assets/fonts/Fredoka.ttf") as Font
	if star_font != null:
		star.add_theme_font_override("font", star_font)
	star.add_theme_font_size_override("font_size", 58)
	star.modulate = Color("#f7f2df")
	star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	star.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	star.set_anchors_preset(Control.PRESET_FULL_RECT)
	star.offset_top = -180.0
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.add_child(star)


func finish() -> void:
	if not playing:
		return
	playing = false
	if is_instance_valid(effects):
		effects.wind_on(false)
	if is_instance_valid(cover):
		cover.queue_free()
		cover = null
	finished_once = true
	if is_instance_valid(voice):
		voice.stop()
	if is_instance_valid(hud):
		hud.release_captions()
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
	# The cover lifts on the clock, not on the voice, so a slow line can never
	# hold the child on the black screen.
	if is_instance_valid(shade):
		var lifted := clampf((elapsed - COVER_OPENS) / COVER_FADE, 0.0, 1.0)
		shade.color.a = 1.0 - lifted
		if is_instance_valid(star):
			star.modulate.a = 1.0 - lifted
	if snore_time > 0.0:
		snore_time = maxf(0.0, snore_time - delta)
		tree_glow.light_energy += sin((0.55 - snore_time) * 28.0) * 0.9
	if is_instance_valid(honey):
		honey.visible = true
		honey.position.y = 2.6 + sin(elapsed * 2.2) * 0.08
		if honey_recoil > 0.0:
			honey_recoil = maxf(0.0, honey_recoil - delta)
			honey.position.x = 4.0 + sin((0.55 - honey_recoil) * 24.0) * 0.18
	if next_line < lines.size() and elapsed >= float(lines[next_line]["at"]):
		_speak_next()
	if is_instance_valid(cold_open) and not cold_open_started and elapsed >= cold_open_start:
		cold_open.start()
		cold_open_started = true
	if cold_open_started and not cold_open_done:
		cold_open.tick(delta)
	if cold_open_done:
		finish()
	elif elapsed > finish_at:
		if cold_open_started and is_instance_valid(cold_open):
			cold_open.complete()
		finish()


func _speak_next() -> void:
	if next_line >= lines.size():
		return
	var row: Dictionary = lines[next_line]
	var line: Array = row["line"]
	next_line += 1
	_speak_cold_open(line)


func _speak_cold_open(line: Array) -> void:
	if line.size() < 2:
		return
	lines_spoken.append(str(line[0]))
	var clip := catalog.clip(line[0])
	if clip and is_instance_valid(voice):
		voice.stream = clip
		voice.play()
		if is_instance_valid(hud):
			hud.say(line[1], clip.get_length())
	elif is_instance_valid(hud):
		hud.say(line[1], 4.5)


func _cold_open_cue(kind: String) -> void:
	match kind:
		"snore":
			snore_time = 0.55
			honey_recoil = 0.55
			if is_instance_valid(effects):
				effects.effect("sneeze")
			_show_snore()
		"leaf":
			if is_instance_valid(effects):
				effects.effect("rustle")
			_drop_leaf()


func _show_snore() -> void:
	var label := Label3D.new()
	label.text = "z z z"
	label.font_size = 120
	label.modulate = Color("#f2fbff")
	label.outline_size = 14
	label.outline_modulate = Color("#2b3347")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.position = Vector3(MeadowWorld.STAR_TREE_X + 0.8, 7.4, MeadowWorld.STAR_TREE_Z + 0.6)
	add_child(label)
	var lift := create_tween()
	lift.set_parallel(true)
	lift.tween_property(label, "position", label.position + Vector3(0, 0.8, 0), 0.9)
	lift.tween_property(label, "modulate:a", 0.0, 0.9)
	lift.chain().tween_callback(label.queue_free)


func _drop_leaf() -> void:
	var leaf := MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(0.48, 0.06, 0.28)
	leaf.mesh = prism
	leaf.material_override = Scenery.material(Color("#d8f28a"))
	add_child(leaf)
	leaf.position = Vector3(MeadowWorld.STAR_TREE_X + 1.1, 4.5, MeadowWorld.STAR_TREE_Z + 5.4)
	var fall := create_tween()
	fall.set_parallel(true)
	fall.tween_property(leaf, "position", Vector3(MeadowWorld.STAR_TREE_X + 3.7, 2.15, MeadowWorld.STAR_TREE_Z + 9.7), 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fall.tween_property(leaf, "rotation", Vector3(2.4, 2.1, 1.2), 1.5)
	fall.chain().tween_callback(leaf.queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	if event.is_action_pressed("zap") or event.is_action_pressed("start") or event.is_action_pressed("pause") or (event is InputEventMouseButton and event.pressed):
		finish()
		get_viewport().set_input_as_handled()
