extends SceneTree

const GAME := preload("res://world/meadow.tscn")

## 308: the look limits, written here as absolute numbers and never read from
## RenderStyle. The ceiling and the fog density the game writes used to live in
## the same module, so one edit could raise both and this check would still pass.
## These two pins are the limit on their own: exposure 0.86 on the shipped grade
## and 0.96 on Forward+, fog 0.0010 and 0.0015. The two checks at the foot of
## `_run` compare the module against them, so a change to the module shows up as
## a diff in this file instead of passing quietly.
const LOOK_EXPOSURE_GL := 0.86
const LOOK_EXPOSURE_FORWARD := 0.96
const LOOK_FOG_GL := 0.0010
const LOOK_FOG_FORWARD := 0.0015

var game
var errors := 0
var base := "user://art-style-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        game = GAME.instantiate()
        game.save_base = base
        root.add_child(game)
        await _frames(5)
        game._begin_play()
        await _frames(5)
        for zone in ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]:
                game._travel(zone)
                await _frames(10)
                var environment: Environment = game.get_node("Air").environment
                _check(not environment.glow_enabled, zone + " has no bloom")
                _check(not environment.ssao_enabled and not environment.ssil_enabled, zone + " has no heavy screen-space effects")
                # 306 gave each backend its own grade, GL 0.86 / 0.0010 and
                # Forward+ 0.96 / 0.0015. 308 moved the numbers the check
                # compares against out of RenderStyle and into the pins at the
                # top of this file, so the module cannot raise its ceiling and
                # its density together unseen.
                _check(environment.fog_density <= _look_fog(), zone + " keeps fog light")
                var shadows: Array = game.island.find_children("ContactShadow", "MeshInstance3D", true, false)
                _check(shadows.size() > 0, zone + " has a contact shadow")
                _check(is_equal_approx(environment.tonemap_exposure, _look_exposure()),
                        zone + " uses the shared exposure baseline")
                _check(RenderStyle.EXPOSURE <= 1.05, "The shared exposure stays near neutral")
        # 308: the module is compared against the same pins, so a change to
        # RenderStyle's ceiling or exposure fails here as a diff in this file.
        _check(is_equal_approx(RenderStyle.fog_ceiling_for(), _look_fog()),
                "RenderStyle's fog ceiling is the limit this test holds")
        _check(is_equal_approx(RenderStyle.exposure_for(), _look_exposure()),
                "RenderStyle's exposure is the limit this test holds")
        await _stop()
        print("Art style smoke: %d failure(s)" % errors)
        quit(1 if errors else 0)


func _look_fog() -> float:
        return LOOK_FOG_FORWARD if RenderStyle.is_forward_plus() else LOOK_FOG_GL


func _look_exposure() -> float:
        return LOOK_EXPOSURE_FORWARD if RenderStyle.is_forward_plus() else LOOK_EXPOSURE_GL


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
