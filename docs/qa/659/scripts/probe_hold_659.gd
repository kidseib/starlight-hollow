extends SceneTree

# 659 headless probe: drives the real godot/ui/hud.gd caption card and the real
# godot/world/meadow.gd hold rules (arm on caption_time > 0.50, release at the
# 0.35 s tail, no re-arm in the same call, pause/modal clear + re-arm on resume).
# No game is run and no game file is changed.

func _initialize() -> void:
	var r := HoldProbe.new()
	root.add_child(r)


class StubIsland extends Node:
	var id := "meadow"


class StubProgress extends RefCounted:
	var story := {"star-lantern-lit": true}


class HoldProbe extends Node:
	var hud
	var ex
	var meadow
	var fails := 0

	func _check(ok: bool, what: String) -> void:
		if not ok:
			fails += 1
		print("HOLD659 CHECK %s: %s" % ["PASS" if ok else "FAIL", what])

	func _state(label: String) -> void:
		print("HOLD659 %-26s card=%s ct=%.2f hold=%s owed=%s active=%s queue=%d rec=%d captions=%s modal=%s" % [
			label, str(hud.caption_card.visible), float(hud.caption_time),
			str(meadow.caption_hold_pending), str(meadow.caption_hold_owed),
			str(ex.active), meadow.line_queue.size(), meadow.queued_recording.size(), str(hud.captions_enabled), str(hud.modal_open())])

	func _ready() -> void:
		await get_tree().process_frame
		ex = load("res://player/explorer.gd").new()
		ex.active = true
		hud = load("res://ui/hud.gd").new()
		add_child(hud)
		hud.explorer = ex
		meadow = load("res://world/meadow.gd").new()
		meadow.hud = hud
		meadow.explorer = ex
		meadow.line_queue = []
		await get_tree().process_frame
		await get_tree().process_frame
		print("HOLD659 boot hud_ready=%s active=%s captions=%s" % [str(hud.is_node_ready()), str(ex.active), str(hud.captions_enabled)])

		# 1. normal finish: caption drawn, caption_time at the 0.35 tail -> no hold.
		hud.say("Words line", 5.34)
		await get_tree().process_frame
		hud.caption_time = 0.40
		meadow.line_queue = [[], []]
		_check(not meadow.caption_hold_needed(), "normal finish (caption_time 0.40) does not arm the hold")
		# 2. the 658 audit case: caption drawn once, caption_time still 5.67, line queued.
		hud.say("Words line", 5.34)
		await get_tree().process_frame
		hud.caption_time = 5.67
		_check(meadow.caption_hold_needed(), "drawn caption with 5.67 s left and a queued line arms the hold")
		_check(meadow.caption_hold_pending, "caption_hold_pending is set")
		# 3. margin boundary: 0.50 does not arm; 0.51 does.
		meadow.caption_hold_pending = false
		hud.caption_time = 0.50
		_check(not meadow.caption_hold_needed(), "caption_time 0.50 (tail + margin) does not arm")
		hud.caption_time = 0.51
		_check(meadow.caption_hold_needed(), "caption_time 0.51 arms")
		meadow.caption_hold_pending = false
		# 4. no line queued -> no hold; cut_line alone arms.
		hud.caption_time = 5.67
		meadow.line_queue = []
		_check(not meadow.caption_hold_needed(), "no queued line -> no hold")
		meadow.cut_line = ["opening-x", "cut caption"]
		meadow.cut_clip = "next"
		_check(meadow.caption_hold_needed(), "cut_line alone arms the hold")
		meadow.cut_line = []
		meadow.cut_clip = ""
		meadow.caption_hold_pending = false
		# 5. hidden card / captions off -> no hold.
		meadow.queued_recording = [[]]
		meadow.caption_hold_pending = false
		hud.captions_enabled = false
		await get_tree().process_frame
		_check(not hud.caption_card.visible and not meadow.caption_hold_needed(), "captions off: hidden card never arms the hold")
		hud.captions_enabled = true
		await get_tree().process_frame
		# 6. release at the 0.35 tail: pops the queue once, does not re-arm.
		hud.say("Words line", 5.34)
		await get_tree().process_frame
		hud.caption_time = 5.0
		meadow.queued_recording = [[]]
		_check(meadow.caption_hold_needed(), "hold armed for release test")
		hud.caption_time = 0.34
		meadow._caption_hold_process()
		_state("after_release")
		_check(not meadow.caption_hold_pending and not meadow.caption_hold_owed, "release at 0.34 clears the hold")
		_check(meadow.queued_recording.is_empty(), "release popped the queued line once")
		# 6b. release forced by a hidden card while caption_time is still high:
		# the release call must not re-arm in the same call.
		hud.say("Words line", 5.34)
		await get_tree().process_frame
		hud.caption_time = 5.0
		meadow.queued_recording = [[]]
		_check(meadow.caption_hold_needed(), "hold armed for hidden-card release test")
		hud.caption_card.visible = false
		meadow._caption_hold_process()
		_state("hidden_card_release")
		_check(not meadow.caption_hold_pending and not meadow.caption_hold_owed, "hidden-card release does not re-arm in the same call")
		_check(meadow.queued_recording.is_empty(), "hidden-card release popped the queued line")
		await get_tree().process_frame
		# 7. pause during the hold: clears to owed, no pop; resume re-arms; release at tail.
		hud.say("Words line", 5.34)
		await get_tree().process_frame
		hud.caption_time = 5.0
		meadow.queued_recording = [[]]
		_check(meadow.caption_hold_needed(), "hold armed before pause")
		ex.active = false
		await get_tree().process_frame
		meadow._caption_hold_process()
		_state("paused")
		_check(not meadow.caption_hold_pending and meadow.caption_hold_owed, "pause clears the hold to owed")
		_check(meadow.queued_recording.size() == 1, "pause does not pop the queued line")
		meadow._caption_hold_process()
		_check(not meadow.caption_hold_pending and meadow.caption_hold_owed and meadow.queued_recording.size() == 1, "owed hold stays clear while inactive")
		ex.active = true
		await get_tree().process_frame
		await get_tree().process_frame
		meadow._caption_hold_process()
		_state("resumed_rearmed")
		_check(meadow.caption_hold_pending and not meadow.caption_hold_owed, "resume re-arms the hold while the caption still has its time")
		hud.caption_time = 0.30
		meadow._caption_hold_process()
		_state("resumed_release")
		_check(not meadow.caption_hold_pending and meadow.queued_recording.is_empty(), "release after resume pops the queued line at the tail")
		# 8. resume with the caption already at its tail: releases after resume.
		hud.say("Words line", 5.34)
		await get_tree().process_frame
		hud.caption_time = 5.0
		meadow.queued_recording = [[]]
		meadow.caption_hold_needed()
		ex.active = false
		await get_tree().process_frame
		meadow._caption_hold_process()
		hud.caption_time = 0.20
		ex.active = true
		await get_tree().process_frame
		await get_tree().process_frame
		meadow._caption_hold_process()
		_state("resume_at_tail")
		_check(not meadow.caption_hold_pending and not meadow.caption_hold_owed and meadow.queued_recording.is_empty(), "resume with the caption already at its tail releases at once")
		# 9. a modal open blocks the release too, and closing it re-arms.
		hud.say("Words line", 5.34)
		await get_tree().process_frame
		hud.caption_time = 5.0
		meadow.queued_recording = [[]]
		meadow.caption_hold_needed()
		hud.import_window.show()
		await get_tree().process_frame
		meadow._caption_hold_process()
		_state("modal")
		_check(hud.modal_open() and not meadow.caption_hold_pending and meadow.caption_hold_owed and meadow.queued_recording.size() == 1, "modal open clears the hold to owed and does not pop")
		hud.import_window.hide()
		await get_tree().process_frame
		await get_tree().process_frame
		meadow._caption_hold_process()
		_state("modal_closed")
		_check(meadow.caption_hold_pending and not meadow.caption_hold_owed, "closing the modal re-arms the hold")
		hud.caption_time = 0.30
		meadow._caption_hold_process()
		_check(meadow.queued_recording.is_empty(), "modal-close hold releases at the tail")
		print("HOLD659 done fails=%d" % fails)
		get_tree().quit(0 if fails == 0 else 1)
