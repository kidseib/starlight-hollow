#!/bin/bash
# 647 diagnostic copy of qa_opening_loop (prints only; checks untouched).
set -e
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
D=/c/Users/error/freebuff/build/647-diag/run
rm -rf "$D"; mkdir -p "$D/out" "$D/data"
cp "$ROOT/godot/tools/qa/qa_base.gd" "$D/qa_base.gd"
cp "$ROOT/godot/tools/qa/qa_opening_loop.gd" "$D/qa_opening_loop.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$D/qa_opening_loop.gd"
# add diagnostic print just before the DESTINATION print
awk '
/^\tprint\("DESTINATION_%s: visible=/ {
  print "\tvar _p := explorer.look_pitch"
  print "\tvar _cam := camera.global_position"
  print "\tvar _to := DESTINATION - _cam"
  print "\tvar _elev := atan2(_to.y, Vector2(_to.x, _to.z).length())"
  print "\tvar _half: float = viewport_rect.size.y * 0.5"
  print "\tvar _top := camera.unproject_position(DESTINATION + Vector3(0, 7.7, 0))"
  print "\tvar _bot := camera.unproject_position(DESTINATION - Vector3(0, 5.9, 0))"
  print "\tvar _tan_half: float = tan(deg_to_rad(camera.fov * 0.5))"
  print "\tvar _level_y: float = _half + _half * tan(_elev - 0.02) / _tan_half"
  print "\tvar _top_elev: float = atan2((DESTINATION + Vector3(0, 7.7, 0)).y - _cam.y, Vector2(DESTINATION.x - _cam.x, DESTINATION.z - _cam.z).length())"
  print "\tvar _level_top: float = _half - _half * tan(_top_elev - 0.02) / _tan_half"
  print "\tvar _level_bot: float = _half - _half * tan(_elev - 0.02) / _tan_half"
  print "\tprint(\"DIAG_DEST label=%s look_pitch=%.3f pitch=%.3f third=%s reduced=%s player=%s cam=%s fov=%.1f view=%s dist=%.1f elev_deg=%.2f now_top_y=%.1f now_bot_y=%.1f level_center_y=%.1f level_top_y=%.1f level_bot_y=%.1f\" % [label, _p, -camera.rotation.x, str(explorer.third_person), str(explorer.reduced_motion), str(explorer.global_position.round()), str(_cam.round()), camera.fov, str(viewport_rect.size), _cam.distance_to(DESTINATION), rad_to_deg(_elev), _top.y, _bot.y, _level_y, _level_top, _level_bot])"
}
{ print }
' "$D/qa_opening_loop.gd" > "$D/qa_opening_loop.tmp" && mv "$D/qa_opening_loop.tmp" "$D/qa_opening_loop.gd"
# add a diagnostic print at the handoff
awk '
/^	var next_caption := str\(game.hud.caption.text\)/ {
  print "\tprint(\"DIAG_HANDOFF wall_ms=%d voice_len=%.3f voice_pos=%.3f voice_playing=%s stream_paused=%s queue=%d queued_recording=%s\" % [Time.get_ticks_msec() - route_start, (game.voice.stream.get_length() if game.voice.stream != null else -1.0), game.voice.get_playback_position(), str(game.voice.playing), str(game.voice.stream_paused), game.line_queue.size(), str(game.queued_recording)])"
  print
  next
}
{ print }
' "$D/qa_opening_loop.gd" > "$D/qa_opening_loop.tmp" && mv "$D/qa_opening_loop.tmp" "$D/qa_opening_loop.gd"
grep -c "DIAG_" "$D/qa_opening_loop.gd"
