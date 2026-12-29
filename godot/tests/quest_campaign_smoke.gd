extends SceneTree

const GAME := preload("res://world/meadow.tscn")

## Any engine SCRIPT ERROR fails the run: a crash inside an awaited helper can
## otherwise leave this SceneTree alive with nothing that calls quit().
class ScriptErrorLogger extends Logger:
    var count := 0
    var first := ""

    func _log_error(function: String, file: String, line: int, code: String, rationale: String, editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
        if error_type == Logger.ERROR_TYPE_SCRIPT:
            count += 1
            if first.is_empty():
                first = "%s:%d %s" % [file, line, code]

    func _log_message(message: String, error: bool) -> void:
        pass

var errors := 0
var game
var explorer: Explorer
var base := "user://quest-campaign-%d" % Time.get_ticks_usec()
var script_error_logger: ScriptErrorLogger = ScriptErrorLogger.new()


func _initialize() -> void:
    OS.add_logger(script_error_logger)
    call_deferred("_run")
    call_deferred("_watch")


func _watch() -> void:
    while script_error_logger.count == 0:
        await process_frame
    print("Quest campaign smoke: aborted on engine SCRIPT ERROR (%s)" % script_error_logger.first)
    quit(1)


func _run() -> void:
    _boot()
    await _frames(5)
    await _wait_active()
    await _wake_meadow()

    await _solve_shape()
    await _solve(game.island.lessons[0])
    _check(game.progress.island_unlocked("grove"), "Meadow signs open the normal campaign path")

    for id: String in game.catalog.star_order:
        await _cross_arch(id)
        await _frames(18)
        _check(game.island.id == id, "Normal arch travel reaches " + id)
        var quest: IslandQuest = game.island.quest
        _check(quest != null, "Quest is present after normal travel to " + id)
        _check(quest.item_nodes.size() == 3, "Quest shows three pieces in " + id)
        _check(quest.target_node != null and quest.target_node.visible, "Quest target is visible in " + id)
        _check(not quest.objective_text().is_empty(), "Quest has a child-facing objective in " + id)
        if quest.definition.has("finale"):
            # 404: a playing story line plays whole before the arrival objective
            # (its Words look-ahead line), so wait up to 8 s for the guide clip.
            var guide_deadline := Time.get_ticks_msec() + 8000
            while Time.get_ticks_msec() < guide_deadline:
                if game.voice.stream != null and game.voice.stream.resource_path.get_file().get_basename() == quest.definition.guide[0]:
                    break
                await physics_frame
            _check(game.voice.stream.resource_path.get_file().get_basename() == quest.definition.guide[0], "Arrival speaks the adventure objective in " + id)
        var spoken := [0]
        var honey := [0]
        quest.narrated.connect(func(_line: Array) -> void: spoken[0] += 1)
        quest.honey_line.connect(func(_line: Array) -> void: honey[0] += 1)
        await _complete(quest)
        _check(quest.complete, "Actual controls complete " + id)
        _check(game.progress.quests.has(quest.quest_id), "Completion saves " + id)
        _check(spoken[0] > 0, "Quest speaks guidance in " + id)
        _check(honey[0] > 0, "Honey answers quest actions in " + id)
        _check(quest.objective_text() == "The island quest is complete", "HUD objective becomes complete in " + id)
        if id == "grove":
            var seed: Node3D = game.island.grove_story.star
            explorer.position = seed.global_position + Vector3(0, -0.65, 3.4)
            await _frames(7)
            await _zap(seed.global_position)
            _check(game.progress.story.has("star-shard"), "The completed word path gives the player the Grove Seed")
        else:
            for wait_berry in 20:
                if game.progress.adventure_berry_ready(id) and is_instance_valid(game.island.berry):
                    break
                await _frames(1)
            # The final quest piece can stand within the berry's pickup radius;
            # in that case the same frame reveals and collects it. Accept the
            # earned star as proof of the reveal instead of requiring the node
            # to survive a frame next to a child who just finished the quest.
            var berry_revealed: bool = is_instance_valid(game.island.berry) or game.progress.stars.has(id)
            _check(game.progress.adventure_berry_ready(id) and berry_revealed, "Completing the adventure reveals the Starberry in " + id)
            if is_instance_valid(game.island.berry):
                explorer.position = game.island.berry.position + Vector3.DOWN
                await _frames(4)
        if id != "grove" and not is_instance_valid(game.island.berry):
            # Test-only proof of the node path: with the reward star removed, the
            # finished quest must be able to rebuild its own Starberry node.
            game.progress.stars.erase(id)
            var rebuilt: bool = game.island.update_berry()
            _check(rebuilt and is_instance_valid(game.island.berry), "A finished adventure rebuilds its missing Starberry node in " + id)
            game.progress.stars[id] = true
            if is_instance_valid(game.island.berry):
                game.island.berry.queue_free()
                game.island.berry = null
        await _cross_arch("meadow")
        await _frames(6)
        if id == "grove":
            var returned_seed: Vector3 = game.star_reward.global_position + Vector3.UP * 1.25
            explorer.position = returned_seed + Vector3(0, -0.91, 3.8)
            await _frames(7)
            await _zap(returned_seed)
            _check(game.progress.story.has("star-planted"), "Planting the Grove Seed opens the next region")
        _check(game.progress.stars.has(id), "The adventure earns the campaign star for " + id)

    _check(game.progress.stars.size() == 5, "Normal campaign reaches all five Starberries")
    # 641: the Star Tree and its key moved to (-8, -5); stand 4.1 m south of the trunk.
    explorer.position = Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z + 4.1)
    await _frames(6)
    _finish_finale()
    _check(game.progress.ended and game.ending_bloom.visible, "The adventure-earned Starberries wake the final Star Tree")
    await _exercise_wishing_lights()

    var before: int = game.progress.sparkles()
    var profile := AdventureSave.new(game.catalog, base)
    _check(profile.stars.has("grove") and profile.ended, "Saved Grove Seed progress counts toward the full ending")
    await _stop_game()
    profile.stars.erase("grove")
    profile.write()
    _boot()
    await _frames(5)
    await _wait_active()
    _check(game.progress.quests.size() == 5 and game.progress.ended, "Reload keeps all five quests and the final restoration")
    _check(game.progress.stars.has("grove"), "Reload recovers a Grove star omitted by older builds")
    _check(game.progress.wishing_lights_complete(), "Reload preserves the completed Wishing Lights")
    await _cross_arch("hollow")
    await _frames(18)
    # With a real display, the arch travel can still be behind the travel veil
    # after 18 physics frames; wait (bounded) for the real island and its node.
    var return_deadline := Time.get_ticks_msec() + 15000
    while Time.get_ticks_msec() < return_deadline and not (game.island.id == "hollow" and is_instance_valid(game.island.wishing_lights)):
        await physics_frame
    var return_finale = game.island.wishing_lights
    _check(is_instance_valid(return_finale) and return_finale.book.visible and game.sound.zone == "wishing-lights", "Repeat visits restore the celebration book and music")
    if is_instance_valid(return_finale):
        await _world_action(return_finale.page_post)
    _check(game.hud.celebration_book_open(), "The celebration book stays replayable after reload")
    await _press_escape()
    await _cross_arch("meadow")
    await _frames(12)
    for id in ["falls", "peaks", "words", "cove"]:
        _check(game.progress.stars.has(id), "Reload retains the adventure Starberry in " + id)
    _check(game.progress.sparkles() == before, "Reload does not pay quest rewards twice")
    for id: String in game.catalog.star_order:
        await _cross_arch(id)
        await _frames(18)
        var quest: IslandQuest = game.island.quest
        _check(quest.complete and quest.carrying.is_empty(), "Reload restores completed " + id)
        _check(quest.placed.size() + quest.activated.size() > 0, "Reload restores quest pieces in " + id)
        if id == "falls":
            _check(game.island.sluice.is_open and game.island.sluice.diverted_water.visible, "Reload preserves the opened crossing and flowing water")
        if id == "peaks":
            _check(quest.pattern_trail.visible and quest.pattern_preview < 0.0, "Reload lights the Peaks trail without replaying the motif")
        if id == "words":
            _check(game.island.regional_ending.selected == "words-ending-shade" and game.island.regional_ending.shade.visible, "Reload restores the selected stage ending without replay")
        if id == "cove":
            _check(game.island.beacon_active and game.island.regional_ending.shore_lights.visible, "Reload restores the lighthouse and shore lights")
        await _cross_arch("meadow")
        await _frames(6)

    await _stop_game()
    for slot in 2:
        DirAccess.remove_absolute("%s-%d.json" % [base, slot])
    print("Quest campaign smoke: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _exercise_wishing_lights() -> void:
    _check(game.progress.wishes == 0 and game.progress.island_unlocked("hollow") and game.moon_trail.visible, "Restoration lights the way to Hollow without a garden wish")
    await _cross_arch("hollow")
    await _frames(18)
    var finale = game.island.wishing_lights
    _check(game.island.gate_items.has("hollow-ferns"), "The original Hollow discoveries stay available")
    _check(not finale.book.visible and finale.lanterns[1].target.collision_layer == 0, "The wish and credits wait for the playable finale")
    await _world_action(finale.lanterns[0].target)
    _check(game.progress.gates.has(finale.data.welcome.id), "Normal use lights the welcome lantern")

    var ids := [1, 0, 2]
    for i in ids:
        var bell: Dictionary = finale.bells[i]
        var step_at: Vector3 = bell.node.global_position
        explorer.position = step_at + Vector3(0, 0.25, 1.90)
        explorer.rotation.y = 0.0
        await _frames(5)
        _key(KEY_W, true)
        await _frames(21)
        _key(KEY_W, false)
        _check(game.progress.gates.has(bell.spec.id), "Walking onto a bell sounds its note")
        if i == 1:
            var partial := AdventureSave.new(game.catalog, base)
            _check(partial.gates.has(bell.spec.id) and not partial.wishing_lights_complete(), "One bell is saved immediately")
    var pattern: LessonStation = null
    for lesson: LessonStation in game.island.lessons:
        if str(lesson.definition.get("id", "")) == "hollow-lantern-pattern":
            pattern = lesson
            break
    _check(pattern != null, "The Hollow chapter builds its lantern-pattern gate")
    if pattern != null:
        await _solve(pattern)
    _check(game.progress.solved.has("hollow-lantern-pattern"), "The lantern pattern is solved on foot before the wish")
    await _world_action(finale.lanterns[1].target)
    _check(game.progress.wishing_lights_complete() and finale.constellations.visible and finale.garland.visible, "The wish finishes the celebration and transforms the Hollow")
    _check(game.sound.zone == "wishing-lights", "The finale starts the celebration reprise")
    await _world_action(finale.page_post)
    _check(game.hud.celebration_book_open() and not explorer.active, "The book opens the credits and pauses movement")
    await _press_escape()
    _check(explorer.active and not game.hud.celebration_book_open(), "Closing the book returns player control")
    await _cross_arch("meadow")
    await _frames(12)


func _world_action(target: ZapTarget) -> void:
    explorer.position = target.global_position + Vector3(0.1, -1.05, 3.0)
    await _frames(5)
    await _zap(target.global_position)


func _press_escape() -> void:
    _key(KEY_ESCAPE, true)
    await _frames(2)
    _key(KEY_ESCAPE, false)
    await _frames(4)


func _complete(quest: IslandQuest) -> void:
    match quest.kind:
        "pattern":
            await _pattern(quest)
        "treasure":
            _check(not game.island.beacon_active and not game.island.regional_ending.choices[0].post.visible, "The light and lens action begin dormant")
            await _whisk_on()
            await _pieces(quest)
            _check(not is_instance_valid(game.island.berry), "The shell chest still needs the lighthouse lens action")
            await _whisk_off()
            await _use_ending(0)
            _check(game.island.beacon_active and game.island.landmark_beam.visible, "The player lights the Cove beacon")
            explorer.position = Vector3(9.5, 1.20, 22.0)
            await _frames(14)
            _check(game.voice.stream.resource_path.ends_with("chapter93-cove-lit.ogg"), "Nearby lessons leave the lighthouse narration audible")
        "story":
            var wrong: Dictionary = quest.definition.items[2]
            _check(QuestRules.next_story_page(quest.definition, {"words-page-hat": true}) == "words-page-sun", "An older out-of-order page remains compatible")
            await _pickup(quest, wrong)
            await _place(quest)
            _check(quest.placed.is_empty() and quest.item_nodes[wrong.id].visible, "An out-of-order page returns safely")
            await _pieces(quest)
            _check(not is_instance_valid(game.island.berry), "The restored pages wait for a story choice")
            _check(game.island.regional_ending.choices[0].post.visible and game.island.regional_ending.choices[1].post.visible, "Both finishes are available")
            await _use_ending(1)
            var ending = game.island.regional_ending
            _check(ending.selected == "words-ending-shade" and ending.shade.visible and not ending.hat.visible, "The audience choice changes the scene")
            var sparkle_count: int = game.progress.sparkles()
            await _use_ending(1)
            _check(ending.selected == "words-ending-shade" and game.progress.sparkles() == sparkle_count, "Replaying the chosen ending grants no duplicate reward")
        "wheel":
            await _operate_sluice(false)
            var wrong: Dictionary = quest.definition.items[1]
            await _pickup(quest, wrong)
            await _place(quest)
            _check(not quest.placed.has(wrong.id), "A skipped wheel number returns safely")
            await _pieces(quest)
            _check(not is_instance_valid(game.island.berry), "The wheel needs the sluice to reveal the Falls Starberry")
            await _operate_sluice(true)
        _:
            await _pieces(quest)


func _use_ending(index: int) -> void:
    var target: ZapTarget = game.island.regional_ending.choices[index].target
    explorer.position = target.global_position + Vector3(0.2, -1.08, 3.05)
    await _frames(4)
    # 671: gate attempt 2 on 56fe522 had one failure in six runs of this file:
    # the first E press right after the teleport did nothing (the ray was on the
    # target in 4/4 traced runs; the second press selected the ending). Press
    # again, bounded, only while nothing is selected yet, as _zap(point, owner)
    # already does for a collectible orb across the line. The replay call still
    # presses once because its ending is already selected.
    for attempt in 3:
        await _zap(target.global_position)
        if not game.island.regional_ending.selected.is_empty():
            return


func _pieces(quest: IslandQuest) -> void:
    for item: Dictionary in quest.definition.items:
        if quest.placed.has(item.id):
            continue
        await _pickup(quest, item)
        _check(quest.carrying == item.id, "A real zap picks up " + str(item.id))
        await _place(quest)
        _check(quest.placed.has(item.id), "A real zap places " + str(item.id))


func _stance(node: Node3D) -> void:
    # A player walks around an obstacle; try eight approaches and keep the first
    # one whose aim ray lands on this node's own target, not on a nearer
    # collectible orb that floats across the line to it.
    for i in 8:
        var angle := float(i) * TAU / 8.0
        explorer.position = node.global_position + Vector3(sin(angle), 0.0, cos(angle)) * 4.2 + Vector3(0, 0.4, 0)
        await _frames(2)
        _aim(node.global_position + Vector3(0, 0.9, 0))
        await _frames(2)
        explorer.aim.force_raycast_update()
        var hit: Object = explorer.aim.get_collider()
        if hit is ZapTarget and hit.get_parent() == node:
            return


func _pickup(quest: IslandQuest, item: Dictionary) -> void:
    if item.get("whisk", false) and not explorer.using_whisk:
        await _whisk_on()
    var node: Node3D = quest.item_nodes[item.id]
    await _stance(node)
    await _frames(3)
    _check(not quest.nearby_prompt(explorer.position).is_empty(), "Quest prompt appears near " + str(item.id))
    await _zap(node.global_position + Vector3(0, 0.9, 0), node, func() -> bool: return quest.carrying == item.id)


func _place(quest: IslandQuest) -> void:
    if explorer.using_whisk:
        await _whisk_off()
    var target := quest.target_node
    await _stance(target)
    await _frames(3)
    await _zap(target.global_position + Vector3(0, 1.1, 0), target, func() -> bool: return quest.carrying.is_empty())


func _operate_sluice(expected_open: bool) -> void:
    var sluice = game.island.sluice
    var target: ZapTarget = game.island.sluice.target
    explorer.position = target.global_position + Vector3(0.4, -1.2, 3.1)
    await _frames(4)
    await _zap(target.global_position)
    _check(game.island.sluice.is_open == expected_open, "The sluice responds to the wheel's repair state")
    _check(game.island.sluice.gate_blocker.collision_layer == (0 if expected_open else 1), "Crossing collision matches the gate")
    _check(game.island.sluice.diverted_water.visible == expected_open, "Diverted water matches the gate")
    if expected_open:
        var entry: Vector3 = AdventureContent.vec(sluice.spec.crossing_entry)
        explorer.position = Vector3(entry.x, game.island._ground_at(entry.x, entry.z + 0.75) + 0.34, entry.z + 0.75)
        explorer.rotation.y = 0.0
        await _frames(12)
        _key(KEY_W, true)
        await _frames(90)
        var contacts: Array[String] = []
        for i in explorer.get_slide_collision_count():
            var hit := explorer.get_slide_collision(i)
            contacts.append("%s %s" % [hit.get_collider().get_path(), hit.get_normal()])
        _key(KEY_W, false)
        await _frames(8)
        _check(explorer.position.z < entry.z - 4.4 and explorer.is_on_floor(), "The explorer can walk through the open gate (%s, %s)" % [explorer.position, contacts])


func _pattern(quest: IslandQuest) -> void:
    var sounded: Array[String] = []
    quest.cue.connect(func(key: String) -> void: sounded.append(key))
    var board := quest.target_node
    explorer.position = board.global_position + Vector3(0, 0.35, 3.0)
    await _frames(4)
    await _zap(board.global_position + Vector3.UP * 1.48)
    _check(sounded == ["trail-motif"] and quest.pattern_preview >= 0.0, "The board demonstrates the pattern through the interaction ray")
    var wrong_id: String = quest.definition.sequence[1]
    var wrong: Node3D = quest.item_nodes[wrong_id]
    explorer.position = wrong.global_position + Vector3.UP * 0.3
    await _frames(5)
    _check(quest.activated.is_empty() and not quest.pattern_trail.visible, "A wrong stone never clears progress or opens the trail")
    for id: String in quest.definition.sequence:
        var pad: Node3D = quest.item_nodes[id]
        # Leave the wrong stone's area before trying it again in sequence.
        explorer.position = pad.global_position + Vector3(0, 0.3, 2.35)
        explorer.rotation.y = 0.0
        await _frames(3)
        _key(KEY_W, true)
        await _frames(26)
        _key(KEY_W, false)
        _check(quest.activated.has(id), "Walking onto a remembering stone accepts " + id)
    await _frames(25)
    _check(sounded == ["trail-motif", "trail-sun", "trail-star", "trail-leaf", "trail-motif"], "Correct steps sound distinct notes and finish with the full motif")
    _check(quest.pattern_trail.visible, "Finishing the sequence lights the trail")


func _whisk_on() -> void:
    if explorer.using_whisk:
        return
    _key(KEY_Q, true)
    await _frames(3)
    _key(KEY_Q, false)
    await _frames(8)
    _check(explorer.using_whisk, "Q switches to the Leafwhisk")


func _whisk_off() -> void:
    if not explorer.using_whisk:
        return
    _key(KEY_Q, true)
    await _frames(3)
    _key(KEY_Q, false)
    await _frames(8)
    _check(not explorer.using_whisk, "Q switches back to the star bolt")


func _wake_meadow() -> void:
    # This fixture deliberately starts the normal campaign, not the lantern
    # opening; the campaign arrival assertions are about the normal guides.
    game.progress.story.erase("opening-lantern-ask")
    game.opening.rescue_ready = true
    for beam: String in ["meadow-sunbeam-mossy", "meadow-sunbeam-trail", "meadow-sunbeam-root"]:
        game.opening.collect(beam)
    game._set_opening_visibility()
    await _frames(4)


func _solve_shape() -> void:
    explorer.position = game.station.to_global(Vector3(0, 0.35, 5.5))
    await _frames(4)
    for i in game.station.lesson.choices.size():
        if game.station.lesson.choices[i] == game.station.lesson.answer:
            await _zap(game.station.pads[i].global_position)
            break
    _check(game.station.solved and game.progress.solved.has("meadow-shape"), "Solved the meadow shape sign with controls")


func _solve(lesson: LessonStation) -> void:
    # Stand clear of the loose-stone ring: the old 5.5 m approach was on top of
    # the centre stone, so the test could auto-pick a wrong rune before choosing.
    explorer.position = lesson.to_global(Vector3(2.4, 0.35, 3.6))
    await _frames(4)
    # A station plays its demo before accepting a carry or step. Waiting here
    # keeps a slower boot from turning the campaign into a timing test.
    while lesson.watching:
        await physics_frame
    if not lesson.physical.is_empty():
        if lesson.carrying >= 0:
            lesson._reset_physical()
        for answer: String in lesson.definition.answers:
            var index := -1
            for i in lesson.choices.size():
                if lesson.choices[i].key == answer:
                    index = i
                    break
            if index < 0:
                continue
            if lesson.physical == "step":
                explorer.position = lesson.step_pads[index].global_position + Vector3.UP * 0.12
                await _frames(9)
                continue
            explorer.position = lesson.item_nodes[index].global_position + Vector3.UP * 0.15
            await _frames(7)
            explorer.position = lesson.fixture.global_position + Vector3(0, 0.15, 1.1)
            await _frames(10)
        _check(lesson.solved, "Physical practice %s is solved on foot" % lesson.definition.id)
        return
    var limit := 3000
    while lesson.watching and limit > 0:
        limit -= 1
        await physics_frame
    for answer: String in lesson.definition.answers:
        for i in lesson.choices.size():
            if lesson.choices[i].key == answer:
                await _zap(lesson.targets[i].global_position)
                break


## Wait for real player control after a boot. Headless returns at once; a real
## display warms the hidden views before _begin_play() makes the explorer active.
func _wait_active(max_ms: int = 30000) -> void:
    var deadline := Time.get_ticks_msec() + max_ms
    while not explorer.active and Time.get_ticks_msec() < deadline:
        await physics_frame


func _boot() -> void:
    game = GAME.instantiate()
    game.save_base = base
    root.add_child(game)
    explorer = game.explorer
    game._enter()
    if is_instance_valid(game.cinematic) and game.cinematic.playing:
        game.cinematic.finish()


func _cross_arch(destination: String) -> void:
    var from: String = game.island.id
    for portal: Node3D in game.island.portals:
        if portal.get_meta("destination") == destination:
            _check(not portal.get_meta("locked"), "Arch to %s is awake" % destination)
            explorer.position = portal.position + Vector3.UP * 0.14
            # 671: while an ending owns the channel the arch refuses travel until
            # the ending's own lines finish; the portal emits every tick the child
            # stands in it, so the move runs on the first tick after release. These
            # runs use --fixed-fps 60, so frames alone pass in milliseconds of real
            # time; wait in real time, bounded, for the move.
            var deadline := Time.get_ticks_msec() + 40000
            while game.island.id == from and Time.get_ticks_msec() < deadline:
                await physics_frame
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


func _zap(point: Vector3, owner: Node = null, done: Callable = Callable()) -> void:
    if owner == null:
        _aim(point)
        _key(KEY_E, true)
        await _frames(3)
        _key(KEY_E, false)
        await _frames(17)
        return
    # A collectible orb bobs across the line to a page for part of its cycle
    # (fun_pass.gd: sin(_time * 2.7 + i * 1.13) * 0.11). Wait, bounded, for a
    # frame whose aim ray lands on this node's own ZapTarget, then press E. If
    # the orb still took the press, press again once the ray is clear. The
    # caller's check on the real quest state is unchanged.
    for attempt in 3:
        for wait in 150:
            _aim(point)
            await _frames(1)
            explorer.aim.force_raycast_update()
            var hit: Object = explorer.aim.get_collider()
            if hit is ZapTarget and hit.get_parent() == owner:
                break
        _aim(point)
        _key(KEY_E, true)
        await _frames(3)
        _key(KEY_E, false)
        await _frames(17)
        if done.call():
            return


func _aim(point: Vector3) -> void:
    # 497: in third person the shot travels on the chase camera's centre ray
    # (491), so solve the child yaw and look_pitch that put the point on that
    # ray and snap the boom so the next tick aims from the settled camera. First
    # person keeps its eye ray.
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


## The key at the Star Tree is the last action of the campaign. The gate takes
## it rather than asserting that proximity alone finishes the game.
func _finish_finale() -> void:
    var finale: StarFinale = game.star_finale
    _check(is_instance_valid(finale), "The Star Tree finale exists")
    if not is_instance_valid(finale):
        return
    finale.approach(explorer.position, false)
    for i in 700:
        if finale.stage == 3:
            break
        finale.tick(0.05)
    _check(finale.stage == 3, "Honey puts the key on the lock")
    if finale.stage != 3:
        return
    finale.turn()
    for i in 400:
        if game.progress.ended:
            break
        finale.tick(0.05)


func _check(result: bool, message: String) -> void:
    if result:
        print("PASS: ", message)
    else:
        errors += 1
        push_error("FAIL: " + message)
