extends SceneTree

## 287: what the puff costs, in microseconds of script time. This is not a
## windowed frame capture: it measures the two calls the game makes every frame
## the puff is alive — one blast over the whole group, and one advance for each
## prop — with 20 loose leaves moving, and prints the worst and the mean.
##
##   Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
##     --script res://tools/qa/qa_287_puff_cost.gd

const PROPS := 20
const FRAMES := 600


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var puff := WindPuff.new()
	root.add_child(puff)
	var props: Array[WindProp] = []
	for i in PROPS:
		var leaf := WindProp.new()
		leaf.kind = WindProp.LEAF
		leaf.weight = 1.0
		leaf.name = "CostLeaf%d" % i
		leaf.position = Vector3(float(i % 5) * 0.6 - 1.2, 0.0, -2.0 - float(i / 5) * 0.5)
		root.add_child(leaf)
		props.append(leaf)
	var player := Node3D.new()
	player.position = Vector3(0, 0, 0)
	root.add_child(player)
	await process_frame

	var adv_total := 0
	var adv_worst := 0
	var blast_total := 0
	var blast_worst := 0
	var hits := 0
	for frame in FRAMES:
		var start := Time.get_ticks_usec()
		for prop in props:
			prop.puff_near(0.8)
			prop.advance(1.0 / 60.0)
		var adv_us := Time.get_ticks_usec() - start
		adv_total += adv_us
		adv_worst = maxi(adv_worst, adv_us)
		if frame % 20 == 0:
			var bstart := Time.get_ticks_usec()
			hits += puff.blast(Vector3(0, 1.0, 0), Vector3(0, 0, -1))
			var blast_us := Time.get_ticks_usec() - bstart
			blast_total += blast_us
			blast_worst = maxi(blast_worst, blast_us)
	print("PUFF287_COST props=%d frames=%d advance_mean_us=%.1f advance_worst_us=%d blast_calls=%d blast_mean_us=%.1f blast_worst_us=%d hits=%d" % [
		PROPS, FRAMES, float(adv_total) / FRAMES, adv_worst,
		FRAMES / 20, float(blast_total) / float(FRAMES / 20), blast_worst, hits,
	])
	for prop in props:
		prop.free()
	puff.free()
	player.free()
	await process_frame
	quit(0)
