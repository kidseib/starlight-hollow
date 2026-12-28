#!/bin/bash
# 647b diagnostic copy of qa_third_person (prints only; checks untouched).
set -e
ROOT=/c/Users/error/freebuff/projects/StarlightHollow
D=/c/Users/error/freebuff/build/647b-diag/run
rm -rf "$D"; mkdir -p "$D"
cp "$ROOT/godot/tools/qa/qa_base.gd" "$D/qa_base.gd"
cp "$ROOT/godot/tools/qa/qa_third_person.gd" "$D/qa_third_person.gd"
sed -i 's|^extends "res://tools/qa/qa_base.gd"|extends "qa_base.gd"|' "$D/qa_third_person.gd"
# per-step print inside _assist_band
awk '
/^\t\tif not direct:$/ {
  print "\t\tprint(\"DIAG_BAND d=%.2f direct=%s assisted=%s pitch=%.4f yaw=%.4f third=%s whisk=%s assist=%s aim_pos=%s aim_hit=%s cur=%s\" % [d, str(direct), str(assisted), explorer.look_pitch, explorer.rotation.y, str(explorer.third_person), str(explorer.using_whisk), str(explorer.aim_assist), str(explorer.aim.global_position), str(explorer.aim.get_collider()), str(explorer.current_target)])"
  print
  next
}
{ print }
' "$D/qa_third_person.gd" > "$D/qa_third_person.tmp" && mv "$D/qa_third_person.tmp" "$D/qa_third_person.gd"
# print the aim state once before the band scan
awk '
/^\t\t\tvar third_band: float = await _assist_band\(clean, side\)/ {
  print "\t\t\tprint(\"DIAG_PRE third=%s pitch=%.4f yaw=%.4f player=%s cam=%s cam_fwd_pitch=%.4f candy=%s whisk=%s\" % [str(ex.third_person), ex.look_pitch, ex.rotation.y, str(ex.global_position), str(ex.camera.global_position), asin(clampf(-(-ex.camera.global_basis.z).y, -1.0, 1.0)), str(clean.global_position), str(ex.using_whisk)]"
  print
  next
}
{ print }
' "$D/qa_third_person.gd" > "$D/qa_third_person.tmp" && mv "$D/qa_third_person.tmp" "$D/qa_third_person.gd"
grep -c "DIAG_" "$D/qa_third_person.gd"
