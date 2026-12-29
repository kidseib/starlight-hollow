#!/usr/bin/perl
# 665: patch a LF copy of godot/tools/qa/qa_opening_loop.gd into qa_665_payoff.gd:
# optional ring hide (QA665_HIDE_RING=1) for the ring-cost pair and an extra
# PAYOFF_FRAME_EXTRA line with average/p95/lit-sample count. No check or bar
# changed; the gate and the dev probe are untouched.
use strict; use warnings;
local $/;
my $s = <STDIN>;
my $n;

$n = ($s =~ s/var report_pending := false\n\tvar game: Node/var report_pending := false\n\tvar hide_ring := false\n\tvar game: Node/);
die "patch1" unless $n;

$n = ($s =~ s/var star_payoff := false\n\t\t\tif is_instance_valid\(game\) and is_instance_valid\(game\.star_lantern\):\n\t\t\t\tstar_lit = game\.star_lantern\.lit\n\t\t\t\tstar_payoff = game\.star_lantern\.payoff_started\n/var star_payoff := false\n\t\t\tif is_instance_valid(game) and is_instance_valid(game.star_lantern):\n\t\t\t\tstar_lit = game.star_lantern.lit\n\t\t\t\tstar_payoff = game.star_lantern.payoff_started\n\t\t\t\tif hide_ring:\n\t\t\t\t\tvar sl = game.star_lantern\n\t\t\t\t\tif is_instance_valid(sl.plinth_ring):\n\t\t\t\t\t\tsl.plinth_ring.visible = false\n\t\t\t\t\tfor hoop in sl.plinth_halo:\n\t\t\t\t\t\tif is_instance_valid(hoop):\n\t\t\t\t\t\t\thoop.visible = false\n/);
die "patch2" unless $n;

$n = ($s =~ s/## Honest cold-start measure for the 11\.19 opening loop\./\tfunc lit_samples() -> int:\n\t\tvar n := 0\n\t\tfor sample in samples:\n\t\t\tif bool(sample.lit):\n\t\t\t\tn += 1\n\t\treturn n\n\n\tfunc lit_avg_ms() -> float:\n\t\tvar sum := 0.0\n\t\tvar n := 0\n\t\tfor sample in samples:\n\t\t\tif bool(sample.lit):\n\t\t\t\tsum += float(sample.ms)\n\t\t\t\tn += 1\n\t\treturn sum \/ float(n) if n > 0 else 0.0\n\n\tfunc lit_p95_ms() -> float:\n\t\tvar vals: Array[float] = []\n\t\tfor sample in samples:\n\t\t\tif bool(sample.lit):\n\t\t\t\tvals.append(float(sample.ms))\n\t\tvals.sort()\n\t\tif vals.is_empty():\n\t\t\treturn 0.0\n\t\treturn vals[clampi(int(ceil(float(vals.size()) * 0.95)) - 1, 0, vals.size() - 1)]\n\n\n## Honest cold-start measure for the 11.19 opening loop./);
die "patch3" unless $n;

$n = ($s =~ s/\tframe_probe = FrameProbe\.new\(\)\n\tframe_probe\.game = game\n/\tframe_probe = FrameProbe.new()\n\tframe_probe.game = game\n\tframe_probe.hide_ring = OS.get_environment("QA665_HIDE_RING") == "1"\n/);
die "patch4" unless $n;

$n = ($s =~ s/(\tprint\("PAYOFF_FRAME max=%\.2f over_budget=%d over=\[%s\] samples=%d" % \[payoff_frame_max, payoff_over_budget, frame_probe\.lit_over_ms\(\), frame_probe\.samples\.size\(\)\]\)\n)/$1\tprint("PAYOFF_FRAME_EXTRA avg=%.2f p95=%.2f worst=%.2f over=%d lit_samples=%d all_samples=%d hide_ring=%s" % [frame_probe.lit_avg_ms(), frame_probe.lit_p95_ms(), payoff_frame_max, payoff_over_budget, frame_probe.lit_samples(), frame_probe.samples.size(), str(frame_probe.hide_ring)])\n/);
die "patch5" unless $n;

print $s;
