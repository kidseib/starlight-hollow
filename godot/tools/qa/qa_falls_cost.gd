extends "res://tools/qa/qa_base.gd"

## What the new terrain layers cost. Stands the child where the falls look probe
## stands, then samples frame time with the layers at the zone's strengths and
## with every strength at zero, twice each, and quotes both figures.
##
## Run: qa.ps1 -Scenario tools/qa/qa_falls_cost.gd

const ZONE := "falls"
const SAMPLES := 180
const TAG := "FALLS_COST"


func _scenario() -> void:
	await _wait_control()
	if not await _go(ZONE, true):
		_check(false, "the probe reaches the falls")
		return
	await _seconds(1.6)
	var material := _terrain()
	if material == null:
		_check(false, "the falls terrain carries the layered shader")
		return
	_check(true, "the falls terrain carries the layered shader")
	var on := Vector2(float(material.get_shader_parameter("scree_strength")), float(material.get_shader_parameter("runoff_strength")))
	print("%s strengths scree=%.2f runoff=%.2f" % [TAG, on.x, on.y])
	var lit: Array[float] = []
	var bare: Array[float] = []
	for pass_index in 2:
		material.set_shader_parameter("scree_strength", on.x)
		material.set_shader_parameter("runoff_strength", on.y)
		lit.append(await _sample())
		material.set_shader_parameter("scree_strength", 0.0)
		material.set_shader_parameter("runoff_strength", 0.0)
		bare.append(await _sample())
	material.set_shader_parameter("scree_strength", on.x)
	material.set_shader_parameter("runoff_strength", on.y)
	var with_ms := (lit[0] + lit[1]) * 0.5
	var without_ms := (bare[0] + bare[1]) * 0.5
	var drop := (1000.0 / without_ms) - (1000.0 / with_ms)
	print("%s on_ms=%.2f on_fps=%.1f off_ms=%.2f off_fps=%.1f fps_gain_if_off=%.1f" % [
		TAG, with_ms, 1000.0 / with_ms, without_ms, 1000.0 / without_ms, drop,
	])
	_check(drop < 2.0, "the layers cost less than 2 fps at this stand (%.1f)" % drop)


func _sample() -> float:
	for i in 12:
		await process_frame
	var start := Time.get_ticks_usec()
	for i in SAMPLES:
		await process_frame
	var elapsed := float(Time.get_ticks_usec() - start) / 1000.0
	return elapsed / float(SAMPLES)


## The one material in the island that carries the layers, found by the uniform
## itself so the probe does not depend on a node name.
func _terrain() -> ShaderMaterial:
	var stack: Array[Node] = [game.island]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		var mesh := node as MeshInstance3D
		if mesh == null:
			continue
		for index in mesh.get_surface_override_material_count():
			var shader := mesh.get_surface_override_material(index) as ShaderMaterial
			if shader != null and shader.get_shader_parameter("scree_strength") != null:
				return shader
	return null
