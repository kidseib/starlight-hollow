class_name SkyWriter
extends Node3D

signal narrated(line: Array)
signal completed

const PANEL_CENTER := Vector3(0, 2.03, 0.29)
const STROKE_SCALE := 1.14

var definition: Dictionary
var explorer: Explorer
var catalog: AdventureContent
var ink: Node3D
var hover_star: MeshInstance3D
var idle_material: Material
var ready_material: Material
var finish_material: Material
var round_index := 0
var stroke_index := 0
var progress := 0.0
var prompted := false
var finished := false
var holding := false
var require_release := false
var next_line: Array = []
var narration_delay := 0.0
var active_line: MeshInstance3D
var guide_line: MeshInstance3D
var active_start := Vector2.ZERO
var active_end := Vector2.ZERO


func setup(content: AdventureContent, player: Explorer, saved: AdventureSave) -> void:
	catalog = content
	explorer = player
	definition = catalog.sky_writer
	position = AdventureContent.vec(definition.at)
	rotation.y = definition.yaw
	finished = saved.solved.has(definition.id)
	if finished:
		round_index = definition.rounds.size() - 1


func _ready() -> void:
	var stone := Scenery.material(Color("#a396cc"))
	var sheet := Scenery.material(Color("#30284e"))
	idle_material = Scenery.material(Color("#6d78a0"), 0.18)
	ready_material = Scenery.material(Color("#ffde95"), 0.76)
	finish_material = Scenery.material(Color("#b3f9cb"), 0.52)
	Scenery.column(self, 1.84, 0.19, Vector3(0, 0.08, 0), stone, 10)
	for x in [-1.02, 1.02]:
		Scenery.column(self, 0.15, 2.5, Vector3(x, 1.29, 0), stone, 8)
	Scenery.box(self, Vector3(2.85, 2.54, 0.42), Vector3(0, 2.03, 0), stone)
	Scenery.box(self, Vector3(2.63, 2.32, 0.14), Vector3(0, 2.03, 0.23), sheet)
	var target := ZapTarget.new(Vector3(2.65, 2.33, 0.33))
	add_child(target)
	target.position = PANEL_CENTER + Vector3(0, 0, 0.13)
	target.set_meta("whisk", true)  # 534: a Leafwhisk click grabs the panel and writes.
	target.zapped.connect(_grab)
	ink = Node3D.new()
	add_child(ink)
	ink.position = PANEL_CENTER + Vector3(0, 0, 0.15)
	_draw_round()


func approach() -> void:
	if not prompted and not finished:
		prompted = true
		_queue(definition.prompt, definition.rounds[round_index].turn)


func replay() -> void:
	narrated.emit(definition.complete if finished else definition.rounds[round_index].hint)


func tick(delta: float) -> void:
	if not next_line.is_empty():
		narration_delay -= delta
		if narration_delay <= 0.0:
			var line := next_line
			next_line = []
			narrated.emit(line)
	if finished:
		return
	hover_star.rotation.y += delta * 2.5
	# 534: holding the zap with the Leafwhisk out writes too (the panel target
	# carries the `whisk` meta, so the swing starts the round).
	if not explorer.zap_held():
		holding = false
		require_release = false
		return
	if not holding or require_release:
		return
	var basis := global_transform.basis
	if absf(basis.determinant()) < 0.000001:
		return
	var from := to_local(explorer.camera.global_position)
	var direction := basis.inverse() * -explorer.camera.global_basis.z
	var hit: Variant = Plane(Vector3.BACK, PANEL_CENTER.z).intersects_ray(from, direction)
	if hit == null:
		return
	var point := (Vector2(hit.x, hit.y) - Vector2(PANEL_CENTER.x, PANEL_CENTER.y)) / STROKE_SCALE
	var line := active_end - active_start
	var t := (point - active_start).dot(line) / line.length_squared()
	var closest := active_start + line * clampf(t, 0.0, 1.0)
	if point.distance_to(closest) > 0.24 or t < progress - 0.18 or t > progress + 0.23:
		return
	progress = clampf(maxf(t, progress), 0.0, 1.0)
	_render_progress()
	if progress >= 0.94:
		_step()


func _grab() -> void:
	if finished:
		replay()
		return
	approach()
	holding = true


func _draw_round() -> void:
	for child in ink.get_children():
		ink.remove_child(child)
		child.queue_free()
	var strokes: Array = definition.rounds[round_index].strokes
	for i in strokes.size():
		var start := _point(strokes[i][0])
		var stop := _point(strokes[i][1])
		var stroke := _segment(start, stop, 0.086, finish_material if finished or i < stroke_index else idle_material)
		if i == stroke_index:
			guide_line = stroke
			active_start = start
			active_end = stop
	if finished:
		return
	active_line = _segment(active_start, active_start, 0.086, ready_material)
	hover_star = Scenery.orb(ink, 0.105, Vector3.ZERO, ready_material)
	_render_progress()


func _step() -> void:
	progress = 0.0
	stroke_index += 1
	require_release = true
	var round_data: Dictionary = definition.rounds[round_index]
	if stroke_index >= round_data.strokes.size():
		if round_index + 1 >= definition.rounds.size():
			finished = true
			narrated.emit(definition.complete)
			completed.emit()
		else:
			round_index += 1
			stroke_index = 0
			_queue(round_data.praise, definition.rounds[round_index].turn)
	_draw_round()


func _render_progress() -> void:
	var tip := active_start.lerp(active_end, progress)
	var midpoint := (active_start + tip) * 0.5 * STROKE_SCALE
	active_line.position = Vector3(midpoint.x, midpoint.y, 0.04)
	active_line.rotation.z = (active_end - active_start).angle()
	active_line.scale.x = maxf(0.02, active_start.distance_to(tip) * STROKE_SCALE)
	hover_star.position = Vector3(tip.x * STROKE_SCALE, tip.y * STROKE_SCALE, 0.11)


func _segment(start: Vector2, stop: Vector2, width: float, surface: Material) -> MeshInstance3D:
	var center := (start + stop) * 0.5 * STROKE_SCALE
	var item := Scenery.box(ink, Vector3(1.0, width, 0.06), Vector3(center.x, center.y, 0), surface)
	item.rotation.z = (stop - start).angle()
	item.scale.x = maxf(0.02, start.distance_to(stop) * STROKE_SCALE)
	return item


func _point(value: Array) -> Vector2:
	return Vector2(value[0], value[1])


func _queue(first: Array, second: Array) -> void:
	narrated.emit(first)
	next_line = second
	narration_delay = catalog.clip(first[0]).get_length() + 0.10
