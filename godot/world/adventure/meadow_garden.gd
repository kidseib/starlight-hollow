class_name MeadowGarden
extends Node3D

signal narrated(line: Array)
signal wish_made
signal changed

const FAMILIES := ["petal", "dust", "mote"]
const TINT := {"petal": "#ff91b3", "dust": "#ffcb70", "mote": "#9ce8f4"}

var catalog: AdventureContent
var save: AdventureSave
var plants := {}
var lanterns: Array[Node3D] = []
var moon: MeshInstance3D
var moon_pivot: Node3D
var fireflies: Array[Node3D] = []


func setup(data: AdventureContent, progress: AdventureSave) -> void:
	catalog = data
	save = progress
	position = AdventureContent.vec(data.garden.at)
	rotation.y = data.garden.yaw


func _ready() -> void:
	var earth := Scenery.material(Color("#8a6258"))
	var bronze := Scenery.material(Color("#d79764"))
	for i in FAMILIES.size():
		var kind: String = FAMILIES[i]
		var x := (i - 1) * 2.24
		var mark := ZapTarget.new(Vector3(1.65, 1.65, 1.7))
		add_child(mark)
		mark.position = Vector3(x, 0.77, 0)
		mark.set_meta("whisk", true)  # 534: a Leafwhisk click gives a gift too.
		mark.zapped.connect(_give.bind(kind))
		Scenery.column(self, 0.89, 0.23, Vector3(x, 0.11, 0), earth)
		var glow := Scenery.material(Color(TINT[kind]), 0.37)
		Scenery.ring(self, 0.82, 0.078, Vector3(x, 0.25, 0), glow)
		Scenery.column(self, 0.13, 0.54, Vector3(x, 0.43, 0), bronze)
		Scenery.orb(self, 0.23, Vector3(x, 0.77, 0), glow)
		var garden: Array[Node3D] = []
		for j in 3:
			var sprout := Scenery.orb(self, 0.18, Vector3(x + (j - 1) * 0.42, 0.42 + j * 0.07, 0.38), glow)
			sprout.scale = Vector3(1.0, 1.52, 0.75)
			garden.append(sprout)
		plants[kind] = garden
	var wood := Scenery.material(Color("#806273"))
	var amber := Scenery.material(Color("#ffca7a"), 0.65)
	var arch := ZapTarget.new(Vector3(2.64, 2.76, 1.2))
	add_child(arch)
	arch.position = Vector3(0, 1.38, -3.37)
	arch.set_meta("whisk", true)  # 534: a Leafwhisk click offers a wish too.
	arch.zapped.connect(_offer)
	for side in [-1.0, 1.0]:
		Scenery.column(self, 0.19, 2.9, Vector3(side * 1.58, 1.4, -3.37), wood, 8)
		Scenery.ring(self, 0.32, 0.076, Vector3(side * 1.58, 0.35, -3.37), amber)
	for i in 11:
		var angle := PI * i / 10
		Scenery.orb(self, 0.25, Vector3(cos(angle) * 1.63, 2.66 + sin(angle) * 1.2, -3.37), wood)
	for i in 6:
		var angle := PI * (i + 1) / 7
		var at := Vector3(cos(angle) * 1.41, 2.45 + sin(angle) * 1.16, -3.05)
		lanterns.append(Scenery.orb(self, 0.16, at, amber))
	moon_pivot = Node3D.new()
	add_child(moon_pivot)
	moon_pivot.position = Vector3(0, 2.56, -3.06)
	moon = Scenery.orb(moon_pivot, 0.56, Vector3.ZERO, amber)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded;
uniform vec4 moon_color : source_color = vec4(1.0, 0.86, 0.57, 1.0);
uniform float phase = 0.0;
varying vec3 local_surface;
void vertex() { local_surface = normalize(VERTEX); }
void fragment() {
	float lit = smoothstep(-0.09, 0.10, dot(normalize(local_surface), vec3(sin(phase), 0.0, cos(phase))));
	ALBEDO = mix(vec3(0.21, 0.16, 0.27), moon_color.rgb, lit);
}
"""
	var phase_material := ShaderMaterial.new()
	phase_material.shader = shader
	moon.material_override = phase_material
	for i in 12:
		fireflies.append(Scenery.orb(self, 0.08, Vector3.ZERO, amber))
	_refresh()


func _process(_delta: float) -> void:
	var time := Time.get_ticks_msec() * 0.001
	for i in mini(save.wishes, fireflies.size()):
		var angle := i * TAU / 12.0 + time * 0.34
		fireflies[i].position = Vector3(cos(angle) * 2.18, 1.92 + sin(time * 1.7 + i) * 0.65, -3.37 + sin(angle) * 0.92)


func gather(kind: String) -> void:
	if kind not in FAMILIES:
		return
	save.bundles[kind] = mini(9, int(save.bundles[kind]) + 1)
	save.write()
	changed.emit()


func _give(kind: String) -> void:
	var lines: Dictionary = catalog.garden.gifts[kind]
	if save.garden_full():
		_offer(kind)
	elif save.bundles[kind] == 0:
		narrated.emit(lines.empty)
	elif save.gifts[kind] >= 3:
		narrated.emit(lines.full)
	else:
		save.bundles[kind] -= 1
		save.gifts[kind] += 1
		narrated.emit(catalog.garden.full if save.garden_full() else lines.filled[save.gifts[kind] - 1])
		_saved()


func _offer(preferred := "") -> void:
	if not save.garden_full():
		narrated.emit(catalog.garden.empty)
		return
	var kind := preferred
	if kind.is_empty() or save.bundles[kind] == 0:
		kind = ""
		for family in FAMILIES:
			if save.bundles[family] > 0:
				kind = family
				break
	if kind.is_empty():
		narrated.emit(catalog.garden.empty)
		return
	save.bundles[kind] -= 1
	if save.arbor < 6:
		save.arbor += 1
		narrated.emit(catalog.garden.arbor[save.arbor - 1])
	else:
		save.wishes = mini(999, save.wishes + 1)
		narrated.emit(catalog.garden.phases[save.wishes % catalog.garden.phases.size()].line)
		if save.wishes == 1:
			wish_made.emit()
	_saved()


func _saved() -> void:
	save.write()
	_refresh()
	changed.emit()


func _refresh() -> void:
	for kind: String in plants:
		for i in plants[kind].size():
			plants[kind][i].visible = i < save.gifts[kind]
	for i in lanterns.size():
		lanterns[i].visible = i < save.arbor
	for i in fireflies.size():
		fireflies[i].visible = i < save.wishes
	moon.visible = save.arbor == 6
	var phase: Dictionary = catalog.garden.phases[save.wishes % catalog.garden.phases.size()]
	var material := moon.material_override as ShaderMaterial
	material.set_shader_parameter("phase", phase.angle)
	material.set_shader_parameter("moon_color", AdventureContent.color(int(phase.glow)))
