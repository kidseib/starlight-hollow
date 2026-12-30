#!/usr/bin/perl
# Piece 686: apply the Wind Glide changes to godot/player/explorer.gd (CRLF kept).
use strict; use warnings;
my $path = shift @ARGV;
local $/;
open my $fh, '<:raw', $path or die $!;
my $s = <$fh>; close $fh;
my $n = 0;

sub patch {
    my ($name, $old, $new) = @_;
    my $i = index($s, $old);
    die "MISS $name\n" if $i < 0;
    substr($s, $i, length($old)) = $new;
    print "ok $name\n";
}

# E1: the time limit constant.
patch('const', "const GLIDE_HINT_ROOM := 0.90\r\n",
"const GLIDE_HINT_ROOM := 0.90\r\n".
"## 686: the Wind Glide holds a gentle sink and a forward carry for at most\r\n".
"## GLIDE_MAX_TIME seconds of glide per air time. 2.4 s x 7.8 m/s = 18.7 m of\r\n".
"## carry from the apex at most; the arc is measured by tools/qa/qa_glide.gd.\r\n".
"## Release, the limit and landing all close the leaf for the rest of that air\r\n".
"## time. After the limit the ordinary fall takes over.\r\n".
"const GLIDE_MAX_TIME := 2.4\r\n".
"## 686: the leaf under her feet and its leaf motes (one MultiMesh, one draw\r\n".
"## call). Both hidden under reduced motion except the leaf itself.\r\n".
"const GLIDE_MOTES := 12\r\n");

# E2: state vars.
patch('vars', "var glide_time := 0.0\r\n",
"var glide_time := 0.0\r\n".
"## 686: seconds of glide used since the last landing or pad launch, and true\r\n".
"## once the leaf is closed for this air time (release, the limit, or a beat).\r\n".
"var glide_held := 0.0\r\n".
"var glide_spent := false\r\n".
"## 686: the flat leaf under her feet and the one-MultiMesh mote trail.\r\n".
"var glide_leaf: Node3D\r\n".
"var glide_motes: MultiMeshInstance3D\r\n".
"var _glide_leaf_t := 0.0\r\n");

# E3: build in _ready.
patch('ready', "\t_build_sail()\r\n",
"\t_build_sail()\r\n\t_build_glide_leaf()\r\n");

# E4: hide on losing the hand.
patch('active', "\tif is_instance_valid(sail):\r\n\t\tsail.visible = false\r\n\t_apply_view()\r\n",
"\tif is_instance_valid(sail):\r\n\t\tsail.visible = false\r\n\t_hide_glide_leaf()\r\n\t_apply_view()\r\n");

# E5a: release and spent close the leaf before anything else in the air.
patch('release', "\t\tvar holding_jump := jump_hold or Input.is_action_pressed(\"jump\")\r\n\t\tvar column: Node3D = _wind_at(global_position)\r\n",
"\t\tvar holding_jump := jump_hold or Input.is_action_pressed(\"jump\")\r\n".
"\t\t# 686: letting go of jump ends the glide, and so does a spent one; the\r\n".
"\t\t# leaf stays closed until she lands (or a pad launches her again).\r\n".
"\t\tif not holding_jump or glide_spent:\r\n".
"\t\t\tif gliding:\r\n".
"\t\t\t\tglide_spent = true\r\n".
"\t\t\tgliding = false\r\n".
"\t\tvar column: Node3D = _wind_at(global_position)\r\n");

# E5b: the glide branch with the time limit.
patch('limit', "\t\telif velocity.y <= 0.0 and holding_jump and not spring_air and not glide_blocked and glide_time >= GLIDE_MIN_AIR:\r\n\t\t\tgliding = true\r\n\t\t\tvelocity.y = move_toward(velocity.y, GLIDE_FALL, GLIDE_GRAVITY * delta)\r\n\t\t\t_glide_carry(direction, delta)\r\n",
"\t\telif velocity.y <= 0.0 and holding_jump and not spring_air and not glide_blocked and glide_time >= GLIDE_MIN_AIR and not glide_spent:\r\n".
"\t\t\tgliding = true\r\n".
"\t\t\tvelocity.y = move_toward(velocity.y, GLIDE_FALL, GLIDE_GRAVITY * delta)\r\n".
"\t\t\t_glide_carry(direction, delta)\r\n".
"\t\t\t# 686: the time limit. Once GLIDE_MAX_TIME is used the leaf folds and\r\n".
"\t\t\t# the ordinary fall takes over for this air time.\r\n".
"\t\t\tglide_held += delta\r\n".
"\t\t\tif glide_held >= GLIDE_MAX_TIME:\r\n".
"\t\t\t\tglide_spent = true\r\n");

# E5c: landing resets the budget.
patch('land', "\tif was_grounded:\r\n\t\tgliding = false\r\n\t\tglide_time = 0.0\r\n\t\tpuff_air_used = false\r\n",
"\tif was_grounded:\r\n\t\tgliding = false\r\n\t\tglide_time = 0.0\r\n\t\tglide_held = 0.0\r\n\t\tglide_spent = false\r\n\t\tpuff_air_used = false\r\n");

# E5d: a pad launch resets it too.
patch('bounce', "\tgliding = false\r\n\tglide_time = 0.0\r\n\tjumped_since_land = true\r\n",
"\tgliding = false\r\n\tglide_time = 0.0\r\n\tglide_held = 0.0\r\n\tglide_spent = false\r\n\tjumped_since_land = true\r\n");

# E6: reduced motion lean and bank, plus the leaf call.
patch('lean', "\tvar lean := -0.24 if on else 0.0\r\n\tvar bank := clampf(-velocity.dot(basis.x) * 0.055, -0.42, 0.42) if on else 0.0\r\n",
"\t# 686: reduced motion keeps the glide (same sink, same carry) with no lean\r\n".
"\t# and no bank, so the body and the camera stay level.\r\n".
"\tvar lean := -0.24 if on and not reduced_motion else 0.0\r\n".
"\tvar bank := clampf(-velocity.dot(basis.x) * 0.055, -0.42, 0.42) if on and not reduced_motion else 0.0\r\n");

patch('leafcall', "\tif not is_instance_valid(body):\r\n\t\treturn\r\n\t# The fall pose is the clip; this is the shape it is held in.",
"\t_update_glide_leaf(on, delta)\r\n".
"\tif not is_instance_valid(body):\r\n\t\treturn\r\n\t# The fall pose is the clip; this is the shape it is held in.");

# E7: new functions at the end.
$s =~ s/\r?\n\z/\r\n/;
$s .= "\r\n\r\n".
"## 686: the Wind Glide's leaf and its motes. The leaf is a flat leaf pad built\r\n".
"## from one squashed sphere, one rib and one stem, under her feet as a child of\r\n".
"## the body so it leans with her. The motes are one MultiMesh (12 small orbs,\r\n".
"## one draw call) trailing behind the leaf. Reduced motion keeps the leaf and\r\n".
"## the glide but draws no motes and no flutter.\r\n".
"func _build_glide_leaf() -> void:\r\n".
"\tglide_leaf = Node3D.new()\r\n".
"\tglide_leaf.name = \"GlideLeaf\"\r\n".
"\tglide_leaf.visible = false\r\n".
"\tif is_instance_valid(body):\r\n".
"\t\tbody.add_child(glide_leaf)\r\n".
"\telse:\r\n".
"\t\tadd_child(glide_leaf)\r\n".
"\tvar blade := SphereMesh.new()\r\n".
"\tblade.radius = 0.5\r\n".
"\tblade.height = 1.0\r\n".
"\tblade.radial_segments = 12\r\n".
"\tblade.rings = 6\r\n".
"\tvar leaf_mat := Scenery.material(Color(\"#6cbf5a\"), 0.20)\r\n".
"\tvar pad := Scenery.place(glide_leaf, blade, Vector3(0.0, 0.085, 0.0), leaf_mat)\r\n".
"\tpad.scale = Vector3(0.74, 0.075, 0.46)\r\n".
"\tpad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF\r\n".
"\tvar rib_mat := Scenery.material(Color(\"#2f6b3a\"), 0.0)\r\n".
"\tvar rib := Scenery.box(glide_leaf, Vector3(0.045, 0.03, 0.78), Vector3(0.0, 0.118, 0.0), rib_mat)\r\n".
"\trib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF\r\n".
"\tvar stem := Scenery.box(glide_leaf, Vector3(0.03, 0.025, 0.22), Vector3(0.0, 0.114, 0.50), rib_mat)\r\n".
"\tstem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF\r\n".
"\tglide_motes = MultiMeshInstance3D.new()\r\n".
"\tglide_motes.name = \"GlideMotes\"\r\n".
"\tvar mm := MultiMesh.new()\r\n".
"\tmm.transform_format = MultiMesh.TRANSFORM_3D\r\n".
"\tvar mote := SphereMesh.new()\r\n".
"\tmote.radius = 0.045\r\n".
"\tmote.height = 0.09\r\n".
"\tmote.radial_segments = 5\r\n".
"\tmote.rings = 3\r\n".
"\tmote.material = Scenery.material(Color(\"#fff0a8\"), 1.6)\r\n".
"\tmm.mesh = mote\r\n".
"\tmm.instance_count = GLIDE_MOTES\r\n".
"\tfor i in GLIDE_MOTES:\r\n".
"\t\tmm.set_instance_transform(i, Transform3D(Basis(), Vector3(0.0, -100.0, 0.0)))\r\n".
"\tglide_motes.multimesh = mm\r\n".
"\tglide_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF\r\n".
"\tglide_motes.visible = false\r\n".
"\tadd_child(glide_motes)\r\n".
"\r\n".
"\r\n".
"func _hide_glide_leaf() -> void:\r\n".
"\tif is_instance_valid(glide_leaf):\r\n".
"\t\tglide_leaf.visible = false\r\n".
"\t\tglide_leaf.rotation = Vector3.ZERO\r\n".
"\tif is_instance_valid(glide_motes):\r\n".
"\t\tglide_motes.visible = false\r\n".
"\r\n".
"\r\n".
"func _update_glide_leaf(on: bool, delta: float) -> void:\r\n".
"\tif is_instance_valid(glide_leaf):\r\n".
"\t\tglide_leaf.visible = on and third_person\r\n".
"\t\tif glide_leaf.visible and not reduced_motion:\r\n".
"\t\t\t_glide_leaf_t += delta\r\n".
"\t\t\tglide_leaf.rotation.z = sin(_glide_leaf_t * 9.0) * 0.07\r\n".
"\t\t\tglide_leaf.rotation.x = sin(_glide_leaf_t * 7.0 + 0.6) * 0.05\r\n".
"\t\telse:\r\n".
"\t\t\tglide_leaf.rotation = Vector3.ZERO\r\n".
"\tif is_instance_valid(glide_motes):\r\n".
"\t\tvar trail := on and third_person and not reduced_motion and is_instance_valid(glide_leaf)\r\n".
"\t\tglide_motes.visible = trail\r\n".
"\t\tif trail:\r\n".
"\t\t\tvar mm := glide_motes.multimesh\r\n".
"\t\t\tvar origin := glide_leaf.global_position + Vector3(0.0, 0.30, 0.0)\r\n".
"\t\t\tvar flat := Vector3(velocity.x, 0.0, velocity.z)\r\n".
"\t\t\tvar back := -flat.normalized() if flat.length() > 0.1 else basis.z\r\n".
"\t\t\tvar side := back.cross(Vector3.UP).normalized()\r\n".
"\t\t\tfor i in GLIDE_MOTES:\r\n".
"\t\t\t\tvar phase := fmod(_glide_leaf_t * 1.15 + float(i) / float(GLIDE_MOTES), 1.0)\r\n".
"\t\t\t\tvar at := origin + back * (0.35 + phase * 3.0) + side * sin(phase * 6.283 + float(i) * 1.7) * (0.22 + 0.32 * phase) + Vector3.UP * ((1.0 - phase) * 0.26 - phase * 0.34)\r\n".
"\t\t\t\tvar size := maxf((1.0 - phase) * 0.9, 0.05)\r\n".
"\t\t\t\tmm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * size), at))\r\n";

open my $out, '>:raw', $path or die $!;
print $out $s; close $out;
print "written $path\n";
