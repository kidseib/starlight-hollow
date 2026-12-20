extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var errors := 0
var game
var explorer: Explorer
var base := "user://quest-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        var catalog := AdventureContent.new()
        _check(catalog.quests.size() == 5, "Five island quests are loaded")
        for zone_id in ["grove", "falls", "peaks", "words", "cove"]:
                var quest: Dictionary = catalog.quests.get(zone_id, {})
                _check(not quest.is_empty(), "Quest data exists for " + zone_id)
                _check(quest.get("items", []).size() == 3, "Quest has three pieces in " + zone_id)
                _check(quest.get("target", {}).has("at"), "Quest has a meeting place in " + zone_id)
                for item: Dictionary in quest.get("items", []):
                        _check(FileAccess.file_exists(_model_for(quest.kind)), "Quest model exists for " + zone_id)
        _check(QuestRules.accepts({"kind": "wheel"}, {"order": 2}, {"one": true}), "Wheel accepts the next number")
        _check(not QuestRules.accepts({"kind": "wheel"}, {"order": 3}, {"one": true}), "Wheel refuses a skipped number")
        _check(QuestRules.accepts({"kind": "letters", "ordered": true}, {"order": 1}, {}), "Ordered letters accept the first letter")
        _check(not QuestRules.accepts({"kind": "letters", "ordered": true}, {"order": 2}, {}), "Ordered letters refuse a letter that is not next")
        _check(QuestRules.sequence_accepts({"sequence": ["a", "b"]}, "a", 0), "Pattern accepts the first step")
        _check(not QuestRules.sequence_accepts({"sequence": ["a", "b"]}, "b", 0), "Pattern refuses an out-of-order step")

        game = GAME.instantiate()
        game.save_base = base
        root.add_child(game)
        explorer = game.explorer
        game._enter()
        if is_instance_valid(game.cinematic) and game.cinematic.playing:
                game.cinematic.finish()
        await _frames(5)
        for id: String in game.catalog.star_order:
                game.progress.stars[id] = true
        game.island.refresh_portals()
        _cross_arch("grove")
        await _frames(18)
        var grove: IslandQuest = game.island.quest
        _check(grove != null and not grove.complete, "Grove starts its lost-letter quest")
        var first_node: Node3D = grove.item_nodes["grove-letter-s"]
        explorer.position = first_node.global_position + Vector3(0, 0.4, 4.5)
        await _frames(3)
        _aim(first_node.global_position + Vector3(0, 0.9, 0))
        await _frames(2)
        await _zap()
        _check(grove.carrying.is_empty(), "A letterling asleep in vines ignores the plain blaster")
        await _whisk(true)
        _aim(first_node.global_position + Vector3(0, 0.9, 0))
        await _frames(2)
        await _zap()
        _check(grove.carrying == "grove-letter-s", "The Leafwhisk frees the first letterling")
        await _whisk(false)
        var story: GroveStory = game.island.grove_story
        var early_treadle: Node3D = story.entries["grove-letter-u"].treadle
        explorer.position = early_treadle.global_position + Vector3.UP * 0.12
        await _frames(24)
        _check(grove.carrying == "grove-letter-s" and not grove.placed.has("grove-letter-u"), "Carrying S keeps the later U asleep")
        var arch := grove.target_node
        explorer.position = arch.global_position + Vector3(0, 0.4, 5.5)
        await _frames(3)
        _aim(arch.global_position + Vector3(0, 1.1, 0))
        await _frames(2)
        await _zap()
        _check(grove.placed.has("grove-letter-s"), "A real zap ray places the letter at the arch")
        var treadle: Node3D = story.entries["grove-letter-u"].treadle
        explorer.position = treadle.global_position + Vector3.UP * 0.12
        await _frames(30)
        _check(grove.carrying == "grove-letter-u", "Standing on the treadle lifts the log")
        grove.call("_on_target_zapped")
        _check(grove.placed.has("grove-letter-u"), "The arch accepts the rescued U")

        var spring: Node3D = story.entries["grove-letter-n"].spring
        explorer.position = spring.global_position + Vector3.UP * 0.06
        await _frames(25)
        _check(grove.carrying.is_empty(), "Standing still cannot bounce the spring cap")
        _key(KEY_SPACE, true)
        await _frames(7)
        _key(KEY_SPACE, false)
        await _frames(100)
        _check(grove.carrying == "grove-letter-n", "Landing on the spring cap frees N")
        var before: int = game.progress.sparkles()
        grove.call("_on_target_zapped")
        _check(grove.placed.has("grove-letter-n"), "The arch accepts the rescued N")
        _check(grove.complete, "The word arch completes the lost-letter quest")
        _check(game.progress.quests.has("grove-lost-letters"), "Quest completion is saved")
        _check(game.progress.sparkles() == before + 6, "Quest pays its sparkle reward once")
        await _frames(2)
        await _stop_game()

        game = GAME.instantiate()
        game.save_base = base
        root.add_child(game)
        explorer = game.explorer
        game._enter()
        if is_instance_valid(game.cinematic) and game.cinematic.playing:
                game.cinematic.finish()
        await _frames(5)
        for id: String in game.catalog.star_order:
                game.progress.stars[id] = true
        game.island.refresh_portals()
        if game.island.id != "grove":
                game._travel("grove")
                await _frames(18)
        _check(game.island.quest.complete, "Completed quest restores without replaying")
        var after_reload: int = game.progress.sparkles()
        _check(game.progress.quests.size() == 1 and after_reload >= 6, "Reload keeps the quest reward")

        game._travel("peaks")
        await _frames(18)
        var peaks: IslandQuest = game.island.quest
        _check(peaks != null and peaks.kind == "pattern", "Peaks starts the remembering-stone quest")
        for id: String in peaks.definition.sequence:
                peaks._on_pad_entered(explorer, id)
        _check(peaks.complete, "Stepping the stones in order completes the pattern")
        _check(game.progress.quests.has("peaks-step-pattern"), "Pattern completion is saved")

        game._travel("falls")
        await _frames(18)
        var falls: IslandQuest = game.island.quest
        const ONE := "falls-paddle-one"
        const TWO := "falls-paddle-two"
        const THREE := "falls-paddle-three"
        var next := falls.navigation_target(falls.item_nodes[TWO].global_position)
        _check(next.is_equal_approx(falls._ground_point(falls.item_spec(ONE).at)), "Honey directs the player to paddle one even when paddle two is closer")
        var initial_plate := falls.wheel.plaques[0].material_override
        falls._on_item_zapped(TWO)
        falls._on_target_zapped()
        _check(falls.carrying.is_empty() and not falls.placed.has(TWO), "A skipped number returns without a soft lock")
        _check(falls.item_nodes[TWO].visible, "The returned paddle can be picked up again")
        _check(falls.wheel.plaques[0].material_override != initial_plate, "Refusal marks the next numbered plaque")
        falls._on_item_zapped(ONE)
        falls._on_target_zapped()
        _check(falls.wheel.mounts[0].get_child_count() == 2, "Paddle one is physically fitted to its mount")
        _check(not falls.wheel.channel.visible, "One paddle leaves the channel dry")

        game._travel("meadow")
        await _frames(18)
        game._travel("falls")
        await _frames(18)
        falls = game.island.quest
        _check(falls.placed.has(ONE) and falls.wheel.mounts[0].get_child_count() == 2, "Returning restores the mounted paddle and partial count")
        _check(falls.objective_text().contains("paddle 2") and not falls.wheel.channel.visible, "Returning resumes at paddle two with a dry channel")
        for id: String in [TWO, THREE]:
                falls._on_item_zapped(id)
                falls._on_target_zapped()
        _check(falls.complete and game.progress.quests.has("falls-wheel-repair"), "Numbered paddles repair the counting wheel")
        _check(falls.wheel.channel.visible, "The repaired wheel fills the channel")
        await _frames(3)
        _check(game.island.landmark_water.visible, "The repaired wheel also restores the downstream flume")
        var wheel := falls.wheel
        var starting_angle := wheel.rotor.rotation.z
        wheel.tick(0.2, true, false, true)
        _check(is_equal_approx(wheel.rotor.rotation.z, starting_angle), "Reduced motion keeps the restored wheel still")
        wheel.tick(0.2, true, false, false)
        _check(not is_equal_approx(wheel.rotor.rotation.z, starting_angle), "The restored wheel visibly turns")
        var wheel_reward: int = game.progress.sparkles()
        game._travel("meadow")
        await _frames(18)
        game._travel("falls")
        await _frames(18)
        falls = game.island.quest
        _check(falls.complete and falls.wheel.channel.visible and falls.wheel.mounts[2].get_child_count() == 2, "Returning reconstructs the restored wheel and channel")
        _check(game.island.landmark_water.visible, "Returning restores water in the downstream flume")
        _check(game.progress.sparkles() == wheel_reward and not falls.target_node.has_node("WheelSpray"), "Returning neither repeats the reward nor plays the repair burst")

        game._travel("words")
        await _frames(18)
        var words: IslandQuest = game.island.quest
        for item: Dictionary in words.definition.items:
                words._on_item_zapped(item.id)
                words._on_target_zapped()
        _check(words.complete and game.progress.quests.has("words-story-pages"), "Story pages complete the glade story")
        game.progress.stars.erase("words")
        for spec: Dictionary in game.island.definition.stations:
                game.progress.solved[spec.id] = true
        _check(game.island.update_berry(), "The existing lesson route still reveals the Glade berry")
        var lesson_berry: Node3D = game.island.berry
        if is_instance_valid(lesson_berry):
                var old_site := lesson_berry.global_position
                game.island.regional_ending.choices[0].target.zap()
                _check(game.island.berry == lesson_berry and old_site.distance_to(lesson_berry.global_position) > 5.0, "The performance moves the existing berry without duplicating it")
        game.progress.stars["words"] = true


        game._travel("cove")
        await _frames(18)
        var cove: IslandQuest = game.island.quest
        explorer.using_whisk = true
        for item: Dictionary in cove.definition.items:
                cove._on_item_zapped(item.id)
                cove._on_target_zapped()
        _check(cove.complete and game.progress.quests.has("cove-treasure-dive"), "Shells fill the tidewreck chest")
        _check(game.progress.quests.size() == 5, "All five island quests are saved")
        _check(game.progress.sparkles() >= 30, "All five quests pay their sparkle rewards")

        var hostile := AdventureSave.new(catalog, base + "-hostile")
        hostile.quests["bogus-quest"] = true
        hostile.quest_items["bogus-item"] = true
        hostile.write()
        var recovered := AdventureSave.new(catalog, base + "-hostile")
        _check(recovered.quests.is_empty() and recovered.quest_items.is_empty(), "Hostile quest ids are rejected")
        for slot in 2:
                DirAccess.remove_absolute("%s-hostile-%d.json" % [base, slot])

        await _stop_game()
        for slot in 2:
                DirAccess.remove_absolute("%s-%d.json" % [base, slot])
        print("Quest smoke: %d failure(s)" % errors)
        quit(1 if errors else 0)


func _model_for(kind: String) -> String:
        match kind:
                "letters": return "res://assets/models/quest/letterling.glb"
                "wheel": return "res://assets/models/quest/wheel_paddle.glb"
                "pattern": return "res://assets/models/quest/rune_stone.glb"
                "story": return "res://assets/models/quest/story_page.glb"
                "treasure": return "res://assets/models/quest/cove_shell.glb"
        return ""


func _cross_arch(destination: String) -> void:
        for portal: Node3D in game.island.portals:
                if portal.get_meta("destination") == destination:
                        explorer.position = portal.position + Vector3.UP * 0.14
                        return
        _check(false, "Missing arch to " + destination)


func _stop_game() -> void:
        game.explorer.set_active(false)
        game.voice.stop()
        game.sound.stop()
        await process_frame
        OS.delay_msec(140)
        await process_frame
        game.queue_free()
        await process_frame


func _zap() -> void:
        _key(KEY_E, true)
        await _frames(3)
        _key(KEY_E, false)
        await _frames(17)


func _whisk(on: bool) -> void:
        if explorer.using_whisk == on:
                return
        _key(KEY_Q, true)
        _key(KEY_Q, false)
        await _frames(2)


func _aim(point: Vector3) -> void:
        # 497: third-person shots travel on the chase camera's centre ray (491),
        # not the child's head-look ray. Solve the child yaw and look_pitch that
        # put the point on that centre ray, then snap the boom so the next tick
        # aims from the settled camera. First person keeps its eye ray.
        if not explorer.third_person:
                var eye: Vector3 = explorer.camera.global_position
                var offset := point - eye
                explorer.rotation.y = atan2(-offset.x, -offset.z)
                explorer.look_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())
                explorer.camera.rotation.x = explorer.look_pitch
                return
        var head: Vector3 = explorer.global_position + Vector3(0, 1.45 + explorer.landing_dip + explorer.pad_bob, 0)
        var want := point - head
        var yaw := atan2(-want.x, -want.z)
        var pitch: float = clampf(atan2(want.y, Vector2(want.x, want.z).length()), -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
        for i in 30:
                var orbit: Vector3 = Basis(Vector3.RIGHT, clampf(pitch, -explorer.CHASE_ORBIT_LIMIT, explorer.CHASE_ORBIT_LIMIT)) * Vector3(explorer.CAM_SIDE, explorer.CAM_HEIGHT, explorer.CAM_DISTANCE)
                var look: Vector3 = Basis(Vector3.RIGHT, pitch) * Vector3(0, 0, -explorer.AIM_REACH)
                var cam_off: Vector3 = Basis(Vector3.UP, yaw) * orbit
                var fwd: Vector3 = Basis(Vector3.UP, yaw) * look - cam_off
                var to_point: Vector3 = want - cam_off
                var yaw_err := atan2(-to_point.x, -to_point.z) - atan2(-fwd.x, -fwd.z)
                var elev_err := atan2(to_point.y, Vector2(to_point.x, to_point.z).length()) - atan2(fwd.y, Vector2(fwd.x, fwd.z).length())
                yaw += yaw_err
                pitch = clampf(pitch + elev_err, -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
                if absf(yaw_err) < 0.00001 and absf(elev_err) < 0.00001:
                        break
        explorer.rotation.y = yaw
        explorer.look_pitch = pitch
        explorer._chase_started = false


func _key(code: Key, pressed: bool) -> void:
        var event := InputEventKey.new()
        event.physical_keycode = code
        event.pressed = pressed
        Input.parse_input_event(event)
        Input.flush_buffered_events()


func _frames(count: int) -> void:
        for i in count:
                await physics_frame


func _check(result: bool, message: String) -> void:
        if result:
                print("PASS: ", message)
        else:
                errors += 1
                push_error("FAIL: " + message)
