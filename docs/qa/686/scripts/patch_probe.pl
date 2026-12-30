#!/usr/bin/perl
# 686: measure the walk speed in the engine's own m/s on ten physics frames
# (a wall-clock distance drifts on a windowed run when a frame hitches).
use strict; use warnings;
local $/;
open my $fh, '<:raw', 'godot/tools/qa/qa_glide.gd' or die $!;
my $s = <$fh>; close $fh;
my $old = "\t_key(KEY_W, true)\n\tawait _seconds(0.35)\n\tvar p0 := explorer.global_position\n\tvar t0 := Time.get_ticks_usec()\n\tawait _seconds(0.40)\n\tvar walked := _flat(explorer.global_position, p0) / maxf((Time.get_ticks_usec() - t0) / 1000000.0, 0.0001)\n\t_key(KEY_W, false)\n";
my $new = "\t_key(KEY_W, true)\n\tawait _seconds(0.50)\n\t# Steady horizontal speed in the engine own m/s over ten physics frames.\n\tvar walked := 0.0\n\tfor i in 10:\n\t\tawait physics_frame\n\t\twalked += Vector2(explorer.velocity.x, explorer.velocity.z).length()\n\twalked /= 10.0\n\t_key(KEY_W, false)\n";
my $i = index($s, $old);
die "MISS walk\n" if $i < 0;
substr($s, $i, length($old)) = $new;
open my $out, '>:raw', 'godot/tools/qa/qa_glide.gd' or die $!;
print $out $s; close $out;
print "walk patched\n";
