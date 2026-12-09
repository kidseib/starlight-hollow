extends "res://tools/qa/qa_base.gd"

## The Falls ledge beat, proved twice with the same real jump input.
##
## The shelf is a sheer stone block: its top is 2.9 m over the ground, the
## jump's feet peak at 2.31 m and the floor snap reaches 0.35 m, so no jump and
## no ground walk can put the child on top. Phase 1 disables the grab
## (`STARLIGHT_QA_NO_LEDGE=1`): the jump comes back down and the stone stays
## unpaid. Phase 2 enables it: the same jump catches the lip, the pull-up lands
## the child on top, the stone pays and its caption plays. The press-to-catch
## latency is printed in milliseconds.

const BASE := Vector3(6.5, 0.0, 26.3)
const STONE := "falls-ledge-stone"
const CAPTION := "Up on the ledge"


func _scenario() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	game._travel("falls")
	await _seconds(1.8)
	await _frames(10)
	var shelf = game.island.ledge
	print("LEDGE shelf=%s" % str(shelf))
	_check(shelf != null, "The Falls carries a ledge shelf")
	if shelf == null:
		return
	var top: float = shelf.top
	var base_y: float = game.island._ground_at(BASE.x, BASE.z)
	# No walkable ground reaches the top: the block's own mesh is sheer and the
	# approach in all four directions is at the base height.
	var flats := 0
	for d in [Vector3(2.6, 0, 0), Vector3(-2.6, 0, 0), Vector3(0, 0, 2.6)]:
		if absf(game.island._ground_at(BASE.x + d.x, BASE.z + d.z) - base_y) < 0.6:
			flats += 1
	_check(flats == 3, "The ground round the shelf is flat and no bank reaches the top")
	print("LEDGE top=%.2f base=%.2f jump_reach=%.2f" % [top, base_y, base_y + 2.31])

	# Phase 1: the verb off. A real jump, the same one as phase 2.
	OS.set_environment("STARLIGHT_QA_NO_LEDGE", "1")
	await _stand_at(Vector3(BASE.x, base_y + 0.05, BASE.z), shelf.position + Vector3.UP * 1.2)
	await _capture("ledge-01-before")
	var peak := 0.0
	var pressed := Time.get_ticks_usec()
	_key(KEY_SPACE, true)
	for i in 70:
		await physics_frame
		peak = maxf(peak, game.explorer.global_position.y)
	_key(KEY_SPACE, false)
	print("LEDGE disabled peak=%.2f state=%d paid=%s" % [peak, game.explorer.grab_state, str(game.progress.discoveries.has(STONE))])
	_check(peak < top - 0.4, "Without the verb the jump peaks under the top (%.2f < %.2f)" % [peak, top - 0.4])
	_check(game.explorer.grab_state == 0, "Without the verb the lip is never caught")
	_check(not game.progress.discoveries.has(STONE), "Without the verb the ledge stone is not paid")

	# Phase 2: the verb on. The identical jump, then the pull-up.
	OS.set_environment("STARLIGHT_QA_NO_LEDGE", "0")
	await _stand_at(Vector3(BASE.x, base_y + 0.05, BASE.z), shelf.position + Vector3.UP * 1.2)
	await _capture("ledge-02-jump")
	pressed = Time.get_ticks_usec()
	_key(KEY_SPACE, true)
	var caught := false
	for i in 40:
		await physics_frame
		if game.explorer.grab_state > 0:
			caught = true
			break
	var latency := (Time.get_ticks_usec() - pressed) / 1000.0
	_key(KEY_SPACE, false)
	print("LEDGE enabled caught=%s latency_ms=%.1f reported=%.1f" % [str(caught), latency, game.explorer.grab_latency_ms])
	_check(caught, "The same jump catches the lip with the verb on")
	_check(latency < 350.0, "The catch answers within 350 ms (%.0f ms)" % latency)
	var caption := ""
	for i in 150:
		await physics_frame
		if game.progress.discoveries.has(STONE):
			caption = str(game.hud.caption.text)
			break
	await _seconds(0.6)
	var on_top: float = game.explorer.global_position.y
	print("LEDGE top=%.2f feet=%.2f caption=%s" % [top, on_top, caption])
	_check(absf(on_top - top) < 0.35 and game.explorer.grab_state == 0, "The pull-up lands the child on the top (%.2f vs %.2f)" % [on_top, top])
	_check(game.progress.discoveries.has(STONE), "The ledge stone pays once the child is up")
	_check(caption.contains(CAPTION), "The ledge stone's caption reaches the HUD")
	await _seconds(0.4)
	await _capture("ledge-03-after")


func _stand_at(feet: Vector3, look_at: Vector3) -> void:
	game.explorer.global_position = feet
	game.explorer.velocity = Vector3.ZERO
	await _frames(3)
	await _turn_to(look_at, 0.03)
	await _frames(4)
