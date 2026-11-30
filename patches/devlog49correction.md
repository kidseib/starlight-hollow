# Iteration 49 cleanup correction

The iteration 49 entry above was appended before the cleanup finished, so two
details need correcting. The scratch files removed from `main` were
`patches/d49_00`…`d49_04` and the stale `patches/p49css`; there were no
`p49_00..04` files. Five helper workflows were removed — `land49.yml`,
`land49fix.yml`, `land49css.yml`, `land49css2.yml` and `land49docs.yml` — leaving
only `release.yml` and `append-devlog.yml`. The cleanup commit carried
`[skip release]`; it created no release.
