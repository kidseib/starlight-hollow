extends "res://tools/qa/qa_base.gd"

## Piece 212: the Words glade walked, not just stood in.
##
## 185 and 188 measured three stands near the arrival. This probe walks the zone
## the way a child does: it stands on the glade's own trails between the beats and
## scores each frame with `qa_look_play.gd`'s metric, line for line (32x18 grid,
## mean luminance, the spread of it, distinct 4-bit colours, the near band), at
## the zone's own hour.
##
## For each stand it also records three facts about the walk, not the look:
##   beat_gap   metres to the nearest authored thing to do
##   near       pieces of the glade's dress within NEAR_R pieces of the stand
##   ahead      pieces of that dress in the forward cone, within AHEAD_R pieces
## A stand with a big beat gap and no dress in front of it is a flat stretch: the
## child has nothing to walk toward and the frame has nothing in it.
##
## `STARLIGHT_QA_TAG` names the run, so the before and after stills sit side by
## side without either overwriting the other. Run windowed: the engine grab and
## the metric both need a real frame.

const GRID := Vector2i(32, 18)
const NEAR_RECT := Rect2(0.20, 0.88, 0.60, 0.10)
const NEAR_R := 14.0
const AHEAD_R := 26.0

## [tag, stand x, stand z, look x, look y, look z]. The look point is the next
## beat on that trail, so the frame is what the child is walking toward.
const STANDS := [
	["A-arrival", 0.0, 31.2, 0.0, 1.2, 12.0],
	["B-north", 1.0, -11.0, 2.0, 1.2, -36.0],
	["C-west", -15.0, 18.0, -30.2, 1.0, 23.1],
	["D-east", 15.0, -1.0, 30.7, 1.0, -15.8],
	["E-far", 0.0, -28.0, 0.0, 1.2, 14.0],
	["F-northeast", 26.0, 4.0, 29.5, 1.2, 24.3],
]

## The four longest trails out of the stage, as [name, x, z] pairs. The clearance
## check walks each of them and must read the same blocked count before and after.
const TRAILS := [
	["north", 0.0, 14.0, 2.0, -36.0],
	["west", 0.0, 14.0, -30.2, 23.1],
	["east", 0.0, 14.0, 30.7, -15.8],
	["northeast", 0.0, 14.0, 29.5, 24.3],
]


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the walk probe needs a window")
		return
	await _wait_control()
	if not await _go("words", true):
		_check(false, "the probe reaches the Words glade")
		return
	var hour = game.catalog.zones["words"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.8)
	var island = game.island
	var ex = game.explorer
	var tag := OS.get_environment("STARLIGHT_QA_TAG")
	if tag.is_empty():
		tag = "run"
	var beats := _beats(island)
	for beat: Dictionary in beats:
		print("W212_BEAT name=%s at=%s" % [str(beat.name), str((beat.at as Vector3).round())])
	_trail_spans(beats)
	var dress := _dress_count(island)
	print("W212_DRESS tag=%s draws=%d pieces=%d bodies=%d" % [tag, int(dress[0]), int(dress[1]), int(dress[2])])
	var rows: Array = []
	for stand: Array in STANDS:
		var sx: float = float(stand[1])
		var sz: float = float(stand[2])
		ex.global_position = Vector3(sx, island._ground_at(sx, sz) + 0.10, sz)
		ex.velocity = Vector3.ZERO
		await _frames(8)
		_aim_at(Vector3(float(stand[3]), float(stand[4]), float(stand[5])))
		await _seconds(1.1)
		await _frames(10)
		var name := "212-%s-%s" % [str(stand[0]), tag]
		await _capture(name)
		var image: Image = Image.load_from_file(out_dir.path_join(name + ".png"))
		if image == null:
			_check(false, "a still was saved for stand %s" % str(stand[0]))
			continue
		var got := _measure(image)
		var gap := _nearest(beats, ex.global_position)
		var near := _pieces_ahead(island, ex.global_position, ex.rotation.y, false)
		var ahead := _pieces_ahead(island, ex.global_position, ex.rotation.y, true)
		rows.append([str(stand[0]), got, gap])
		print("W212 stand=%s tag=%s structure=%.3f colours=%d mean=%.3f near_band=%.3f beat_gap=%.1f beat=%s near_pieces=%d ahead_pieces=%d at=%s" % [
			str(stand[0]), tag, got.structure, got.colours, got.mean, got.near,
			float(gap[0]), str(gap[1]), near, ahead, str(ex.global_position.round()),
		])
		_check(got.structure > 0.02, "stand %s is not a flat wash (structure %.3f)" % [str(stand[0]), got.structure])
	_clearance()
	if rows.size() == STANDS.size():
		var worst: Array = rows[0]
		for row: Array in rows:
			if float(row[2][0]) > float(worst[2][0]):
				worst = row
		print("W212_SUMMARY tag=%s stands=%d structure_mean=%.3f colours_mean=%.1f longest_gap=%.1f at=%s dress_draws=%d dress_pieces=%d" % [
			tag, rows.size(), _mean_structure(rows), _mean_colours(rows),
			float(worst[2][0]), str(worst[0]), int(dress[0]), int(dress[1]),
		])


## Every authored thing to do in the zone, in the one list the stretch check uses.
## The story pages and endings are read off the live quest, not the json, so the
## list is what the child can actually reach on this tree.
func _beats(island) -> Array:
	var out: Array = []
	var definition: Dictionary = game.catalog.zones["words"]
	for spec: Dictionary in definition.get("stations", []):
		out.append({"name": str(spec.get("id", "station")), "at": AdventureContent.vec(spec.get("at", [0, 0, 0]))})
	for spec: Dictionary in definition.get("puzzles", []):
		out.append({"name": str(spec.get("id", "puzzle")), "at": AdventureContent.vec(spec.get("at", [0, 0, 0]))})
	for spec: Dictionary in definition.get("friends", []):
		out.append({"name": "friend-" + str(spec.get("id", "?")), "at": AdventureContent.vec(spec.get("at", [0, 0, 0]))})
	var landmark: Dictionary = definition.get("landmark", {})
	if landmark.has("at"):
		out.append({"name": "stage", "at": AdventureContent.vec(landmark.at)})
	if is_instance_valid(island.quest) and not island.quest.definition.is_empty():
		var target: Dictionary = island.quest.definition.get("target", {})
		if target.has("at"):
			out.append({"name": "story-stage", "at": AdventureContent.vec(target.at)})
		for item: Dictionary in island.quest.definition.get("items", []):
			if item.has("at"):
				out.append({"name": "page-" + str(item.get("label", "?")), "at": AdventureContent.vec(item.at)})
	if is_instance_valid(island.zone_lantern):
		out.append({"name": "zone-lantern", "at": island.zone_lantern.global_position})
	if is_instance_valid(island.opening_lamp):
		out.append({"name": "opening-lamp", "at": island.opening_lamp.point()})
	if is_instance_valid(island.shard):
		out.append({"name": "shard", "at": island.shard.global_position})
	return out


## How far apart the beats are, measured from the stage along each of the zone's
## own trails: the number a child's legs pay for.
func _trail_spans(beats: Array) -> void:
	var stage := Vector3.ZERO
	for beat: Dictionary in beats:
		if str(beat.name) == "stage":
			stage = beat.at
	for beat: Dictionary in beats:
		var at: Vector3 = beat.at
		var span := Vector2(at.x - stage.x, at.z - stage.z).length()
		if span < 1.0:
			continue
		print("W212_TRAIL from=stage to=%s span=%.1f" % [str(beat.name), span])


func _nearest(beats: Array, at: Vector3) -> Array:
	var best := 1.0e9
	var name := "none"
	for beat: Dictionary in beats:
		var point: Vector3 = beat.at
		var flat := Vector2(point.x - at.x, point.z - at.z).length()
		if flat < best:
			best = flat
			name = str(beat.name)
	return [best, name]


func _dress_count(island) -> Array:
	var draws := 0
	var pieces := 0
	var bodies := 0
	if is_instance_valid(island.words_dress):
		for child in island.words_dress.get_children():
			var batch := child as MultiMeshInstance3D
			if batch == null or batch.multimesh == null:
				continue
			draws += 1
			pieces += batch.multimesh.instance_count
		bodies = island.words_dress.find_children("*", "CollisionObject3D", true, false).size()
	return [draws, pieces, bodies]


## Pieces of the glade's dress near the stand, or in the cone the child is looking
## down. Batched ground still counts per instance: a drift of straw in front of
## the camera is something to look at whether or not it is one draw call.
func _pieces_ahead(island, at: Vector3, yaw: float, cone: bool) -> int:
	if not is_instance_valid(island.words_dress):
		return 0
	var forward := Vector2(-sin(yaw), -cos(yaw))
	var count := 0
	for child in island.words_dress.get_children():
		var batch := child as MultiMeshInstance3D
		if batch == null or batch.multimesh == null:
			continue
		for i in batch.multimesh.instance_count:
			var origin: Vector3 = batch.multimesh.get_instance_transform(i).origin
			var offset := Vector2(origin.x - at.x, origin.z - at.z)
			var distance := offset.length()
			if distance > AHEAD_R:
				continue
			if not cone:
				if distance <= NEAR_R:
					count += 1
				continue
			if distance < 0.5:
				count += 1
				continue
			if offset.normalized().dot(forward) >= 0.5:
				count += 1
	return count


## The way stays clear: a ray at ankle and waist height down each long trail. The
## count must not rise, and no piece of the dress has a body to hit.
func _clearance() -> void:
	var island = game.island
	var space: PhysicsDirectSpaceState3D = island.get_world_3d().direct_space_state
	var blocked := 0
	var samples := 0
	for trail: Array in TRAILS:
		var from := Vector2(float(trail[1]), float(trail[2]))
		var to := Vector2(float(trail[3]), float(trail[4]))
		var direction := (to - from).normalized()
		for step in 20:
			var t := float(step) / 19.0
			var point := from.lerp(to, t)
			var ground: float = island._ground_at(point.x, point.y)
			for height: float in [0.35, 1.05]:
				var origin := Vector3(point.x, ground + height, point.y)
				var query := PhysicsRayQueryParameters3D.create(
					origin, origin + Vector3(direction.x, 0.0, direction.y) * 0.6, 1,
				)
				samples += 1
				if not space.intersect_ray(query).is_empty():
					blocked += 1
	print("W212_CLEAR trails=%d samples=%d blocked=%d" % [TRAILS.size(), samples, blocked])
	# Two of these already hit terrain on this tree before piece 212 (the 0.6 m ray
	# at ankle height runs into ground that rises across the trail). The check is
	# that the count does not rise: nothing added here may block the walk, and no
	# piece of the glade's dress has a body to hit in the first place.
	_check(blocked <= 2, "the four long trails hold the pre-212 count at ankle and waist height (%d of %d blocked)" % [blocked, samples])


func _mean_structure(rows: Array) -> float:
	var total := 0.0
	for row: Array in rows:
		total += float(row[1].structure)
	return total / maxf(float(rows.size()), 1.0)


func _mean_colours(rows: Array) -> float:
	var total := 0.0
	for row: Array in rows:
		total += float(row[1].colours)
	return total / maxf(float(rows.size()), 1.0)


func _measure(image: Image) -> Dictionary:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var total_sq := 0.0
	var seen := {}
	for y in GRID.y:
		for x in GRID.x:
			var c := image.get_pixel(clampi(int((float(x) + 0.5) / GRID.x * w), 0, w - 1), clampi(int((float(y) + 0.5) / GRID.y * h), 0, h - 1))
			var lum := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			total += lum
			total_sq += lum * lum
			seen[Vector3i(int(c.r * 15.0), int(c.g * 15.0), int(c.b * 15.0))] = true
	var n := float(GRID.x * GRID.y)
	var mean := total / n
	return {
		"mean": mean,
		"structure": sqrt(maxf(0.0, total_sq / n - mean * mean)),
		"colours": seen.size(),
		"near": _region(image, NEAR_RECT),
	}


func _region(image: Image, rect: Rect2) -> float:
	var w := image.get_width()
	var h := image.get_height()
	var total := 0.0
	var count := 0
	for y in 10:
		for x in 12:
			var u := rect.position.x + rect.size.x * (float(x) + 0.5) / 12.0
			var v := rect.position.y + rect.size.y * (float(y) + 0.5) / 10.0
			var c := image.get_pixel(clampi(int(u * w), 0, w - 1), clampi(int(v * h), 0, h - 1))
			total += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			count += 1
	return total / maxf(float(count), 1.0)
