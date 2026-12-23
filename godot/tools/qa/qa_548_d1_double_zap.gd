# Piece 548 guard D1: two presses inside the 0.30 s window on a persistent
# target (Wick's bench, Falls) activate it once, not twice.
#
# The first press is made with the reticle off the target (no clickable target
# under the ray) so it leaves a live kept press (`zap_buffer`). The second
# press lands on the bench target inside that window. The bench's `activated`
# signal counts every zap: one press must never fire two actions.
#
# Run headless:
#   .toolchain/Godot_v4.7.2-stable_win64_console.exe --headless \
#     --audio-driver Dummy --path godot \
#     --script res://tools/qa/qa_548_d1_double_zap.gd
extends "res://tools/qa/qa_base.gd"

const WINDOW := 0.30

var hits := 0
var first_flags: Array[bool] = []

func _on_bench(first_time: bool) -> void:
	hits += 1
	first_flags.append(first_time)
	print("P548 bench activated first_time=%s n=%d" % [str(first_time), hits])


func _travel_to(id: String) -> bool:
	game.progress.zone = id
	game.progress.write()
	game._travel(id)
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == id and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	return is_instance_valid(game.island) and game.island.id == id


func _scenario() -> void:
	await _skip_cinematic()
	_ensure_playing()
	await _travel_to("grove")
	await _travel_to("falls")
	explorer.reduced_motion = true
	explorer.third_person = false
	explorer._apply_view()
	var bench: WickBench = game.island.wick_bench
	_check(bench != null and bench.target is ZapTarget and not bench.earned, "P548 Wick's bench is live and unearned at the Falls")
	if bench == null:
		_allow_early_exit()
		return
	var front: Vector3 = bench.global_position + bench.global_transform.basis.z * 2.0
	front.y = game.island._ground_at(front.x, front.z) + 0.08
	explorer.global_position = front
	explorer.velocity = Vector3.ZERO
	explorer.camera.make_current()
	await _frames(6)
	# Reticle off the bench: look straight down at the ground by the feet.
	_aim_at(Vector3(front.x, front.y - 1.6, front.z))
	await _frames(10)
	# Let any reach memory from the stand settle so only these two presses count.
	await _seconds(WINDOW + 0.15)
	_check(explorer.current_target == null, "P548 the reticle starts off the bench target")
	bench.activated.connect(_on_bench)
	_check(hits == 0 and explorer.zap_buffer <= 0.0, "P548 no activation and no live buffer before the presses")

	# Press 1, off the target: leaves a live kept press for the window.
	await _tap(KEY_E)
	_check(explorer.zap_buffer > 0.0 and explorer.zap_buffer < WINDOW, "P548 the off-target press leaves a live buffer (%.3f s)" % explorer.zap_buffer)
	_check(hits == 0, "P548 the off-target press activates nothing (%d)" % hits)

	# Press 2, on the target, inside the window: aim and press in the same frame.
	_aim_at(bench.target.global_position)
	_key(KEY_E, true)
	await _frames(1)
	_key(KEY_E, false)
	var on_target: bool = explorer.current_target == bench.target
	_check(on_target, "P548 the second press lands on the bench target (current=%s)" % str(explorer.current_target))
	var after_first: int = hits
	_check(after_first == 1, "P548 the second press activates the bench once (%d)" % after_first)
	_check(explorer.zap_buffer <= 0.0, "P548 the press spends the live buffer (buffer=%.3f s)" % explorer.zap_buffer)

	# No second zap on the next ticks or while the target stays under the reticle.
	await _frames(2)
	_check(hits == 1, "P548 the next tick adds no second activation (%d)" % hits)
	await _seconds(WINDOW + 0.35)
	_check(hits == 1, "P548 one press pair gives exactly one activation after the window (%d)" % hits)
	_check(first_flags.size() == 1 and first_flags[0], "P548 the one activation is the first-time one %s" % str(first_flags))

	# A single press on the now-earned persistent target also fires once.
	hits = 0
	first_flags.clear()
	_aim_at(bench.target.global_position)
	await _frames(8)
	await _tap(KEY_E)
	await _frames(2)
	await _seconds(WINDOW + 0.35)
	_check(hits == 1 and first_flags.size() == 1 and not first_flags[0], "P548 a single press on the persistent target activates it once (%d)" % hits)
	_complete()
