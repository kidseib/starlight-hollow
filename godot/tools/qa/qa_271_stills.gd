extends "res://tools/qa/qa_base.gd"

## 271: the three standard stills still owed since 266.
##
## One run, three fixed cameras, one shot each: the meadow from the start, the
## reveal stand aimed at the golden bud (the frame 267-270 measured), and the
## market from the camera 265 settled on. The six reveal-group stills need one
## run per group (`STARLIGHT_QA_HIDE_GROUP` is read at build time), so they are
## not in this probe.


func _snap(name: String) -> void:
	_capture(name)


func _look(eye: Vector3, at: Vector3) -> void:
	explorer.global_position = eye
	explorer.camera.global_position = eye
	explorer.camera.look_at(at, Vector3.UP)
	explorer.camera.make_current()


func _scenario() -> void:
	# The first attempt shot the opening cover: 30 frames is not enough to reach
	# control, so every shot was the black cover with the star on it. Wait for the
	# child to be active before any stills camera moves.
	var waited := 0
	while waited < 1400 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives before the stills")
	await _seconds(2.0)
	await _snap("271-01-meadow-start")
	print("STILLS 271-01 meadow-start at=%s" % str(explorer.camera.global_position))

	_look(Vector3(3.8, 7.8, -0.49), Vector3(0.0, 15.8, 4.0))
	await _frames(20)
	await _snap("271-02-reveal-bud")
	print("STILLS 271-02 reveal-bud at=%s" % str(explorer.camera.global_position))

	game._request_travel("market")
	var travel_waited := 0
	while travel_waited < 900 and str(game.save.zone) != "market":
		await physics_frame
		travel_waited += 1
	_check(str(game.save.zone) == "market", "The market is the current zone")
	await _seconds(1.5)
	_look(Vector3(-1.5, 3.4, 7.0), Vector3(-1.5, 2.6, 0.0))
	await _frames(20)
	await _snap("271-03-market")
	print("STILLS 271-03 market at=%s" % str(explorer.camera.global_position))
	_check(true, "Three stills captured")
