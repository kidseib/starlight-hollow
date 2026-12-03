extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var errors := 0
var game
var explorer: Explorer
var base := "user://quest-campaign-%d" % Time.get_ticks_usec()


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    _boot()
    await _frames(5)
    await _wake_meadow()
    await _solve_shape()
    await _solve(game.island.lessons[0])
    _check(game.progress.island_unlocked("grove"), "Meadow signs open the normal campaign path")

    for id: String in game.catalog.star_order:
        _cross_arch(id)
        await _frames(18)
        _check(game.island.id == id, "Normal arch travel reaches " + id)
        var quest: IslandQuest = game.island.quest
        _check(quest != null, "Quest is present after normal travel to " + id)
        _check(quest.item_nodes.size() == 3, "Quest shows three pieces in " + id)
        _check(quest.target_node != null and quest.target_node.visible, "Quest target is visible in " + id)
        _check(not quest.objective_text().is_empty(), "Quest has a child-facing objective in " + id)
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
        for lesson: LessonStation in game.island.lessons:
            if lesson.definition.has("reward"):
                continue
            await _solve(lesson)
            _check(lesson.solved, "Lesson %s is solvable with controls" % lesson.definition.id)
        if is_instance_valid(game.island.berry):
            explorer.position = game.island.berry.position + Vector3.DOWN
            await _frames(4)
        _check(game.progress.stars.has(id), "Starberry is collected in " + id)
        _cross_arch("meadow")
        await _frames(6)
    _check(game.progress.stars.size() == 5, "Normal campaign reaches all five Starberries")

    var before: int = game.progress.sparkles()
    await _stop_game()
    _boot()
    await _frames(5)
    _check(game.progress.quests.size() == 5, "Reload keeps all five quest completions")
    _check(game.progress.sparkles() == before, "Reload does not pay quest rewards twice")
    for id: String in game.catalog.star_order:
        _cross_arch(id)
        await _frames(18)
        var quest: IslandQuest = game.island.quest
        _check(quest.complete and quest.carrying.is_empty(), "Reload restores completed " + id)
        _check(quest.placed.size() + quest.activated.size() > 0, "Reload restores quest pieces in " + id)
        _cross_arch("meadow")
        await _frames(6)

    await _stop_game()
    for slot in 2:
        DirAccess.remove_absolute("%s-%d.json" % [base, slot])
    print("Quest campaign smoke: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _complete(quest: IslandQuest) -> void:
    match quest.kind:
        "pattern":
            await _pattern(quest)
        "treasure":
            await _whisk_on()
            await _pieces(quest)
        "wheel":
            var wrong: Dictionary = quest.definition.items[1]
            await _pickup(quest, wrong)
            await _place(quest)
            _check(not quest.placed.has(wrong.id), "A skipped wheel number returns safely")
            await _pieces(quest)
        _:
            await _pieces(quest)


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
    # one with a clear line to the item.
    for i in 8:
        var angle := float(i) * TAU / 8.0
        explorer.position = node.global_position + Vector3(sin(angle), 0.0, cos(angle)) * 4.2 + Vector3(0, 0.4, 0)
        await _frames(2)
        _aim(node.global_position + Vector3(0, 0.9, 0))
        await _frames(2)
        explorer.aim.force_raycast_update()
        var hit: Object = explorer.aim.get_collider()
        if hit is ZapTarget:
            return


func _pickup(quest: IslandQuest, item: Dictionary) -> void:
    if item.get("whisk", false) and not explorer.using_whisk:
        await _whisk_on()
    var node: Node3D = quest.item_nodes[item.id]
    await _stance(node)
    await _frames(3)
    _check(not quest.nearby_prompt(explorer.position).is_empty(), "Quest prompt appears near " + str(item.id))
    await _zap(node.global_position + Vector3(0, 0.9, 0))


func _place(quest: IslandQuest) -> void:
    if explorer.using_whisk:
        await _whisk_off()
    var target := quest.target_node
    await _stance(target)
    await _frames(3)
    await _zap(target.global_position + Vector3(0, 1.1, 0))


func _pattern(quest: IslandQuest) -> void:
    for id: String in quest.definition.sequence:
        var pad: Node3D = quest.item_nodes[id]
        explorer.position = pad.global_position + Vector3(0, 0.3, 0)
        await _frames(5)
        _check(quest.activated.has(id), "Walking onto a remembering stone accepts " + id)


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
    explorer.position = lesson.to_global(Vector3(0, 0.35, 5.5))
    await _frames(4)
    var limit := 3000
    while lesson.watching and limit > 0:
        limit -= 1
        await physics_frame
    for answer: String in lesson.definition.answers:
        for i in lesson.choices.size():
            if lesson.choices[i].key == answer:
                await _zap(lesson.targets[i].global_position)
                break


func _boot() -> void:
    game = GAME.instantiate()
    game.save_base = base
    root.add_child(game)
    explorer = game.explorer
    game._enter()
    if is_instance_valid(game.cinematic) and game.cinematic.playing:
        game.cinematic.finish()


func _cross_arch(destination: String) -> void:
    for portal: Node3D in game.island.portals:
        if portal.get_meta("destination") == destination:
            _check(not portal.get_meta("locked"), "Arch to %s is awake" % destination)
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


func _zap(point: Vector3) -> void:
    _aim(point)
    _key(KEY_E, true)
    await _frames(3)
    _key(KEY_E, false)
    await _frames(17)


func _aim(point: Vector3) -> void:
    var offset := point - explorer.camera.global_position
    explorer.rotation.y = atan2(-offset.x, -offset.z)
    explorer.camera.rotation.x = atan2(offset.y, Vector2(offset.x, offset.z).length())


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
