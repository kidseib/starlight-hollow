extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0
var base := "user://moving-targets-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        game = GAME.instantiate()
        game.save_base = base
        root.add_child(game)
        await _frames(5)
        game._begin_play()
        await _frames(5)
        for zone in ["falls", "cove"]:
                game._travel(zone)
                await _frames(10)
                var lesson: LessonStation = null
                for item: LessonStation in game.island.lessons:
                        if bool(item.definition.get("moving", false)):
                                lesson = item
                                break
                _check(lesson != null, zone + " has a moving-target puzzle")
                if lesson == null:
                        continue
                # 11.16 converted Cove's tide-pool answer row to stepped pads. The
                # obstacle is still the moving-tide station, but its physical
                # mechanism is a fixed fan of pads, not a drifting answer target.
                if str(lesson.definition.get("id", "")) == "cove-tide":
                        _check(lesson.physical == "step" and lesson.step_pads.size() >= 2,
                                zone + " deliberate tide-pool conversion keeps its step pads")
                        var start: Vector3 = lesson.step_pads[0].position
                        await _frames(18)
                        _check(start.distance_to(lesson.step_pads[0].position) < 0.001,
                                zone + " step pads hold their landing spots")
                        continue
                if lesson.targets.is_empty():
                        _check(false, zone + " moving lesson has an answer target or is cove-tide")
                        continue
                var start := lesson.targets[0].position
                await _frames(18)
                var moved := start.distance_to(lesson.targets[0].position)
                _check(moved > 0.03, zone + " target visibly drifts (%.3f m)" % moved)
                _check(lesson.targets[0].collision_layer == 2, zone + " drifting target stays zappable")
        await _stop()
        print("Moving targets smoke: %d failure(s)" % errors)
        quit(1 if errors else 0)


func _frames(count: int) -> void:
        for i in count:
                await physics_frame


func _stop() -> void:
        if is_instance_valid(game):
                game.queue_free()
        await process_frame
        for slot in 2:
                DirAccess.remove_absolute("%s-%d.json" % [base, slot])


func _check(ok: bool, label: String) -> void:
        if ok:
                print("PASS: ", label)
        else:
                errors += 1
                printerr("FAIL: ", label)
